/// `SyncController` (§5.5, §9): the application-layer owner of sync
/// cycles. Implements `SyncQueuePort` so persistence can wake it after
/// every commit without ever calling the engine (§3 rule 3).
///
/// Kicks are debounced: a burst of edits produces one cycle, not forty.
/// A cycle is never overlapped; a kick that lands mid-cycle is remembered
/// and runs right after.
library;

import 'dart:async';

import 'package:vault_domain/vault_domain.dart';

import '../context/vault_context.dart';

/// Coarse status for UI surfaces (last cycle, pending work, conflicts).
final class SyncStatus {
  const SyncStatus({
    required this.enabled,
    required this.running,
    required this.pendingOps,
    required this.openConflicts,
    this.lastCycleAt,
    this.lastError,
  });

  final bool enabled;
  final bool running;

  /// Files on their way up or down. A deletion in the cloud is not one:
  /// nothing the user has is waiting for it.
  final int pendingOps;
  final int openConflicts;
  final DateTime? lastCycleAt;
  final VaultFailure? lastError;
}

final class SyncController implements SyncQueuePort {
  SyncController({
    required this.runner,
    required this.syncState,
    required this.context,
    this.beforeCycle,
    this.repair,
    this.analytics = const NoopAnalytics(),
    this.debounce = const Duration(seconds: 5),
  });

  final SyncRunner runner;
  final SyncStateRepository syncState;
  final VaultContext context;
  final Duration debounce;

  /// Runs at the start of every cycle, before the engine: the keyring
  /// publication check (a rotation makes the cloud keyring stale, and a
  /// stale keyring makes a wiped device unrecoverable). Its failure is
  /// the cycle's failure — nothing is uploaded on top of a keyring the
  /// cloud does not have.
  final Future<Result<void, VaultFailure>> Function()? beforeCycle;

  /// Asked once when a cycle fails: fixes what stopped it if it can (keys
  /// rotated on another phone — its keyring is in the same Drive) and
  /// answers whether the cycle is worth running again.
  final Future<bool> Function(VaultFailure failure)? repair;

  /// §8.5 allowlisted, content-free events (`syncCycleCompleted`).
  final AnalyticsPort analytics;

  final _status = StreamController<SyncStatus>.broadcast();
  Timer? _scheduled;
  Future<Result<SyncCycleOutcome, VaultFailure>>? _inFlight;
  bool _kickDuringRun = false;
  bool _paused = false;
  bool _enabled = false;
  DateTime? _lastCycleAt;
  VaultFailure? _lastError;

  bool get _running => _inFlight != null;

  /// Whether a cloud account is connected. Off, kicks are ignored: an
  /// edit on a device that never connected must not start cycles that
  /// can only fail with "sign in" (§9.7 auth class).
  bool get enabled => _enabled;

  set enabled(bool value) {
    _enabled = value;
    if (!value) {
      _scheduled?.cancel();
      _scheduled = null;
    }
    unawaited(_emit());
  }

  /// Turns cycles off and waits for one already running to finish — the
  /// moment before the remote changes underneath (an account switch), so
  /// no upload lands on the old account after its pointers are forgotten.
  Future<void> stopAndSettle() async {
    enabled = false;
    _kickDuringRun = false;
    final running = _inFlight;
    if (running != null) {
      await running;
    }
  }

  // ── Status ─────────────────────────────────────────────────────────────

  Stream<SyncStatus> watchStatus() async* {
    yield await _snapshot();
    yield* _status.stream;
  }

  Future<SyncStatus> _snapshot() async {
    final pending = (await pendingCount()).getOrElse((_) => 0);
    final conflicts = (await syncState.openConflicts()).getOrElse(
      (_) => const [],
    );
    return SyncStatus(
      enabled: _enabled,
      running: _running,
      pendingOps: pending,
      openConflicts: conflicts.length,
      lastCycleAt: _lastCycleAt,
      lastError: _lastError,
    );
  }

  Future<void> _emit() async {
    if (_status.isClosed) {
      return;
    }
    final snapshot = await _snapshot();
    if (!_status.isClosed) {
      _status.add(snapshot);
    }
  }

  // ── Cycles ─────────────────────────────────────────────────────────────

  /// Runs one full cycle now. Concurrent callers share the in-flight run
  /// and get its result. [sealNow] uploads the open segment regardless
  /// of age: a manual sync means "everything, now".
  Future<Result<SyncCycleOutcome, VaultFailure>> syncNow({
    bool sealNow = false,
  }) async {
    final running = _inFlight;
    if (running != null) {
      _kickDuringRun = true;
      return running;
    }
    final completer = Completer<Result<SyncCycleOutcome, VaultFailure>>();
    _inFlight = completer.future;
    try {
      completer.complete(await _runCycle(sealNow: sealNow));
    } finally {
      _inFlight = null;
      await _afterCycle();
    }
    return completer.future;
  }

  Future<Result<SyncCycleOutcome, VaultFailure>> _runCycle({
    required bool sealNow,
  }) async {
    _scheduled?.cancel();
    _scheduled = null;
    await _emit();
    final hook = beforeCycle;
    if (hook != null) {
      final prepared = await hook();
      if (prepared.isErr) {
        _lastError = prepared.errOrNull;
        return Err(prepared.errOrNull!);
      }
    }
    var report = await runner.syncNow(sealNow: sealNow);
    if (report case Err(:final error)) {
      if (await repair?.call(error) ?? false) {
        report = await runner.syncNow(sealNow: sealNow);
      }
    }
    report.fold((outcome) {
      _lastCycleAt = context.now();
      _lastError = null;
      analytics.report(VaultEvent.syncCycleCompleted);
      switch (outcome) {
        case SyncCycleOutcome.done:
          break;
        case SyncCycleOutcome.more:
          _kickDuringRun = true; // the next one follows right after
        case SyncCycleOutcome.paused:
          // The cloud asked for a back-off: hold kicks for a beat (§9.7).
          unawaited(pause(const Duration(minutes: 1)));
      }
    }, (f) => _lastError = f);
    return report;
  }

  /// After a cycle: publish the settled status and honour a kick that
  /// landed mid-run.
  Future<void> _afterCycle() async {
    await _emit();
    if (_kickDuringRun && !_paused && _enabled) {
      _kickDuringRun = false;
      _schedule();
    }
  }

  void _schedule() {
    _scheduled?.cancel();
    _scheduled = Timer(debounce, () => unawaited(syncNow()));
  }

  // ── SyncQueuePort ──────────────────────────────────────────────────────

  /// Persistence calls this after every commit (§10.5). Debounced; never
  /// throws; safe from any isolate boundary.
  @override
  Future<Result<void, VaultFailure>> kick() async {
    if (_paused || !_enabled) {
      return const Ok(null);
    }
    if (_running) {
      _kickDuringRun = true;
      return const Ok(null);
    }
    _schedule();
    return const Ok(null);
  }

  @override
  Future<Result<int, VaultFailure>> pendingCount() =>
      syncState.pendingOps().map(
        (ops) =>
            ops.where((op) => op.opType != SyncQueueOpType.deleteRemote).length,
      );

  /// Pauses the queue (rate limit, auth failure). Kicks are ignored
  /// until [resume].
  @override
  Future<Result<void, VaultFailure>> pause(Duration until) async {
    _paused = true;
    _scheduled?.cancel();
    Timer(until, resume);
    return const Ok(null);
  }

  @override
  Future<Result<void, VaultFailure>> resume() async {
    _paused = false;
    if (_enabled) {
      _schedule();
    }
    return const Ok(null);
  }

  Future<void> dispose() async {
    _scheduled?.cancel();
    await _status.close();
  }
}
