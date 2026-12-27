/// `SyncController` tests: debounce, overlap protection, pause/resume,
/// and the pending/conflict status surface.
library;

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';

final class _FakeRunner implements SyncRunner {
  int calls = 0;
  int forced = 0;
  SyncCycleOutcome outcome = SyncCycleOutcome.done;
  VaultFailure? failure;
  Duration delay = Duration.zero;

  @override
  Future<Result<SyncCycleOutcome, VaultFailure>> syncNow({
    CancellationToken? cancel,
    bool sealNow = false,
  }) async {
    calls++;
    if (sealNow) {
      forced++;
    }
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    final failure = this.failure;
    if (failure != null) {
      return Err(failure);
    }
    return Ok(outcome);
  }
}

final class _FakeSyncState implements SyncStateRepository {
  int pending = 0;

  /// Copies in the cloud that wait to be deleted.
  int deletions = 0;
  List<Conflict> conflicts = [];

  @override
  Future<Result<List<SyncQueueItem>, VaultFailure>> pendingOps() async => Ok([
    for (var i = 0; i < pending + deletions; i++)
      SyncQueueItem(
        id: i,
        opType: i < pending
            ? SyncQueueOpType.uploadBlob
            : SyncQueueOpType.deleteRemote,
        targetKind: 'BLOB',
        targetId: 'b$i',
        idempotencyKey: 'k$i',
        priority: 100,
        state: SyncQueueState.pending,
        attempts: 0,
        nextAttemptAt: DateTime.utc(2026),
        createdAt: DateTime.utc(2026),
      ),
  ]);

  @override
  Future<Result<List<Conflict>, VaultFailure>> openConflicts() async =>
      Ok(conflicts);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  late _FakeRunner runner;
  late _FakeSyncState syncState;
  late SyncController controller;

  setUp(() {
    runner = _FakeRunner();
    syncState = _FakeSyncState();
    controller = SyncController(
      runner: runner,
      syncState: syncState,
      context: testContext(),
      debounce: const Duration(milliseconds: 20),
    )..enabled = true;
  });

  tearDown(() => controller.dispose());

  test('a burst of kicks produces one debounced cycle', () async {
    await controller.kick();
    await controller.kick();
    await controller.kick();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(runner.calls, 1);
  });

  test('syncNow runs immediately and reports the outcome', () async {
    final result = await controller.syncNow();
    expect(result.isOk, isTrue);
    expect(runner.calls, 1);
  });

  test('a manual sync seals now; a kick does not', () async {
    await controller.syncNow(sealNow: true);
    expect(runner.forced, 1);
    await controller.kick();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(runner.calls, 2);
    expect(runner.forced, 1);
  });

  test('a second syncNow during a run shares the in-flight result', () async {
    runner.delay = const Duration(milliseconds: 40);
    final first = controller.syncNow();
    final second = await controller.syncNow();
    expect(second.isOk, isTrue);
    expect(runner.calls, 1);
    await first;
  });

  test('kicks are ignored while no cloud account is connected', () async {
    controller.enabled = false;
    await controller.kick();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(runner.calls, 0);
    final status = await controller.watchStatus().first;
    expect(status.enabled, isFalse);
  });

  test('status says running while a cycle is in flight', () async {
    runner.delay = const Duration(milliseconds: 60);
    final run = controller.syncNow();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    final during = await controller.watchStatus().first;
    expect(during.running, isTrue);
    await run;
    final after = await controller.watchStatus().first;
    expect(after.running, isFalse);
  });

  test('a kick mid-cycle schedules exactly one follow-up', () async {
    runner.delay = const Duration(milliseconds: 40);
    final first = controller.syncNow();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await controller.kick();
    await first;
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(runner.calls, 2);
  });

  test('a paused outcome backs the queue off', () async {
    runner.outcome = SyncCycleOutcome.paused;
    await controller.syncNow();
    await controller.kick();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(runner.calls, 1, reason: 'kick ignored while paused');
  });

  test('a cycle that left files waiting is followed by the next one, until '
      'none are left', () async {
    runner.outcome = SyncCycleOutcome.more;
    await controller.syncNow();
    expect(runner.calls, 1);
    runner.outcome = SyncCycleOutcome.done;
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(runner.calls, 2);
  });

  test('resume re-enables scheduling', () async {
    await controller.pause(const Duration(days: 1));
    await controller.resume();
    await controller.kick();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(runner.calls, 1);
  });

  test('status exposes pending ops, conflicts and the last error', () async {
    syncState
      ..pending = 3
      ..conflicts = [
        Conflict(
          id: 'ASSET_CURRENT:a1',
          kind: ConflictKind.assetCurrent,
          entityId: 'a1',
          localStateJson: '{}',
          remoteStateJson: '{}',
          provisionalWinner: ConflictWinner.local,
          detectedAt: DateTime.utc(2026),
          detectedHlc: const Hlc(1, 0, 'd'),
        ),
      ];
    runner.failure = const SyncTransportFailure(httpStatus: 500);
    await controller.syncNow();
    final status = await controller.watchStatus().first.timeout(
      const Duration(seconds: 5),
    );
    expect(status.pendingOps, 3);
    expect(status.openConflicts, 1);
    expect(status.lastError, isA<SyncTransportFailure>());
  });

  test('beforeCycle runs first; its failure is the cycle failure', () async {
    var hooks = 0;
    VaultFailure? fail;
    final hooked = SyncController(
      runner: runner,
      syncState: syncState,
      context: testContext(),
      debounce: const Duration(milliseconds: 20),
      beforeCycle: () async {
        hooks++;
        final failure = fail;
        return failure == null ? const Ok(null) : Err(failure);
      },
    )..enabled = true;
    addTearDown(hooked.dispose);
    expect((await hooked.syncNow()).isOk, isTrue);
    expect(hooks, 1);
    expect(runner.calls, 1);
    // A stale keyring that cannot be republished stops the cycle before
    // the engine runs: nothing goes up on top of it.
    fail = const SyncTransportFailure();
    final result = await hooked.syncNow();
    expect(result.errOrNull, isA<SyncTransportFailure>());
    expect(hooks, 2);
    expect(runner.calls, 1);
    final status = await hooked.watchStatus().first;
    expect(status.lastError, isA<SyncTransportFailure>());
  });

  test('pendingCount reads the queue length', () async {
    syncState.pending = 7;
    expect((await controller.pendingCount()).okOrNull, 7);
  });

  test('a copy waiting to be deleted in the cloud is no change waiting to be '
      'backed up', () async {
    syncState
      ..pending = 2
      ..deletions = 5;
    expect((await controller.pendingCount()).okOrNull, 2);
    expect((await controller.watchStatus().first).pendingOps, 2);
  });
}
