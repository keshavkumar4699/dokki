/// `TextReaderImpl` (2026-12-28): the `TextReader` port over the Kotlin
/// reader. The picture is decrypted, looked at and forgotten in Kotlin;
/// only the words come back.
library;

import 'package:platform_android/platform_android.dart';
import 'package:vault_domain/vault_domain.dart';

import '../error_boundary.dart';
import 'sealed_files.dart';

final class TextReaderImpl implements TextReader {
  TextReaderImpl({required this.bridge, required this.files});

  final ImagingBridge bridge;
  final SealedBlobFiles files;

  /// Kotlin keeps one list of jobs to stop. `NativeImageProcessor` counts
  /// its own up from 1, so these count down.
  int _nextJobId = -1;

  @override
  Future<Result<List<PaperLine>, VaultFailure>> read(
    BlobHandle source, {
    CancellationToken? cancel,
  }) => guardImaging('read', () async {
    cancel?.throwIfCancelled();
    final input = await files.resolve(source);
    final jobId = _nextJobId--;
    final unregister = cancel?.onCancel(() => bridge.cancelJob(jobId).ignore());
    try {
      final lines = await bridge.readText(
        inputPath: input.path,
        purpose: input.purpose,
        jobId: jobId,
      );
      cancel?.throwIfCancelled();
      return [
        for (final line in lines)
          PaperLine(
            text: line.text,
            sure: line.sure,
            rivals: line.rivals,
            rivalSure: line.rivalSure,
            at: line.at,
            place: Quad(
              PointN(line.place[0], line.place[1]),
              PointN(line.place[2], line.place[3]),
              PointN(line.place[4], line.place[5]),
              PointN(line.place[6], line.place[7]),
            ),
          ),
      ];
    } finally {
      unregister?.call();
    }
  });
}
