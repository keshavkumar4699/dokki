/// `KeyRotationJob` (§8.6 step 4): rewrites every retired-epoch blob
/// header under the active epoch.
///
/// It is resumable by construction: each blob is an independent file +
/// row, and the epoch-scoped query naturally skips finished ones, so a
/// process kill mid-job simply continues next launch. It is also cheap:
/// DEKs are rewrapped, bodies are never re-encrypted (M9) — except for
/// legacy alg-1 envelopes, which the store re-seals once (their chunks
/// were bound to the header tag) and reports back with a new digest.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:vault_domain/vault_domain.dart';

import '../error_boundary.dart';

/// What a run did.
final class KeyRotationReport {
  const KeyRotationReport({required this.rewrapped, required this.remaining});

  /// Headers rewritten in this run.
  final int rewrapped;

  /// Blobs still on retired epochs (0 ⇒ the job is done and the DB can
  /// be rekeyed).
  final int remaining;
}

final class KeyRotationJob {
  const KeyRotationJob({
    required this.keyManager,
    required this.epochBlobs,
    required this.blobStore,
    required this.activeKeyEpoch,
    this.batchSize = 200,
  });

  final KeyManager keyManager;
  final BlobEpochRepository epochBlobs;
  final RotationBlobStore blobStore;
  final int Function() activeKeyEpoch;
  final int batchSize;

  /// Rewraps up to [batchSize] blob headers toward the active epoch.
  /// Call repeatedly (on charge+idle, or right after `rotate()`) until
  /// [KeyRotationReport.remaining] is 0.
  Future<Result<KeyRotationReport, VaultFailure>> run() =>
      guardUseCase(() async {
        final target = activeKeyEpoch();
        final batch = await epochBlobs.listBelowEpoch(target, limit: batchSize);
        if (batch.isErr) {
          return Err(batch.errOrNull!);
        }
        var done = 0;
        for (final blob in batch.okOrNull!) {
          // Rewrap the DEK once; the SAME bytes go into the file header
          // and the `blobs` row (§6.2 "duplicate of file header"). The
          // old wrapped DEK arrives via the store's callback; what ended
          // up in the file comes back in the result. A key-backend
          // failure comes back typed through the store's own guard.
          final rewritten = await blobStore.rewrapBlobHeader(
            blob.id,
            toEpoch: target,
            rewrapDek:
                (oldWrapped, {required fromEpoch, required purpose}) async {
                  final result = await keyManager.rewrapDek(
                    wrappedDek: oldWrapped,
                    fromEpoch: fromEpoch,
                    toEpoch: target,
                    purpose: purpose,
                  );
                  return result.map(Uint8List.fromList);
                },
          );
          if (rewritten.isErr) {
            // Which epoch the blob sat on says where the job stopped; the
            // cause says why. Nothing on disk changed for this blob.
            return Err(
              KeyRotationFailed(
                blob.keyEpoch,
                target,
                cause: rewritten.errOrNull,
              ),
            );
          }
          final outcome = rewritten.okOrNull!;
          final updated = await epochBlobs.updateBlobEpoch(
            blob.id,
            toEpoch: target,
            wrappedDek: outcome.wrappedDek,
            ciphertextSha256: outcome.ciphertextSha256,
            ciphertextSize: outcome.ciphertextSize,
          );
          if (updated.isErr) {
            return Err(updated.errOrNull!);
          }
          done++;
        }
        final remaining = await epochBlobs.countBelowEpoch(target);
        return remaining.map(
          (count) => KeyRotationReport(rewrapped: done, remaining: count),
        );
      });
}

/// Runs a [KeyRotationJob] to completion in the background and publishes
/// how many blobs still sit on retired epochs, so the UI can say
/// "re-wrapping N files" instead of blocking on it (§8.6: "without
/// user-visible disruption"). One drain at a time; a second request
/// while one runs shares it. A failure (lock mid-way, storage) ends the
/// drain and is reported; the next vault open resumes from where the
/// epoch-scoped query left off.
final class KeyRotationDriver {
  KeyRotationDriver();

  final _remaining = StreamController<int>.broadcast();
  Future<Result<void, VaultFailure>>? _draining;
  int? _last;

  /// Blobs still on retired epochs after the last batch; `null` before
  /// the first count of this session.
  int? get lastRemaining => _last;

  Stream<int> get remaining => _remaining.stream;

  Future<Result<void, VaultFailure>> drain(KeyRotationJob job) {
    final running = _draining;
    if (running != null) {
      return running;
    }
    final future = _drain(job);
    _draining = future;
    return future.whenComplete(() => _draining = null);
  }

  Future<Result<void, VaultFailure>> _drain(KeyRotationJob job) async {
    while (true) {
      final run = await job.run();
      if (run.isErr) {
        return Err(run.errOrNull!);
      }
      final report = run.okOrNull!;
      _publish(report.remaining);
      if (report.remaining == 0) {
        return const Ok(null);
      }
    }
  }

  /// A count without rewrapping anything (what an open finds).
  Future<void> observe(BlobEpochRepository epochBlobs, int activeEpoch) async {
    final count = await epochBlobs.countBelowEpoch(activeEpoch);
    count.fold(_publish, (_) {});
  }

  void _publish(int remaining) {
    _last = remaining;
    if (!_remaining.isClosed) {
      _remaining.add(remaining);
    }
  }

  void dispose() => _remaining.close();
}
