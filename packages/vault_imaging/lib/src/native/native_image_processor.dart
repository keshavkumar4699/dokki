/// `NativeImageProcessor`: the production `ImageProcessor` (§17 Phase 4).
///
/// Every call is one channel round trip: Kotlin decrypts the sealed source
/// into native memory, decodes at the smallest sufficient `inSampleSize`,
/// applies the ops, encodes, and seals the result to a `.part` file that
/// the blob store then commits. No decoded pixel and no full-resolution
/// plaintext ever enters the Dart heap (§8.4, R2).
library;

import 'dart:convert';

import 'package:platform_android/platform_android.dart';
import 'package:vault_domain/vault_domain.dart';

import '../error_boundary.dart';
import 'sealed_files.dart';

final class NativeImageProcessor implements ImageProcessor {
  NativeImageProcessor({
    required this.bridge,
    required this.files,
    this.maxDecodedPixels = 40 * 1024 * 1024,
    this.jpegQuality = 92,
  });

  final ImagingBridge bridge;
  final SealedBlobFiles files;

  /// Hard ceiling on decoded pixels after subsampling (R2, 40 MP). The
  /// native side lowers it further to what the device's RAM allows.
  final int maxDecodedPixels;

  /// Quality for re-encoded JPEG output.
  final int jpegQuality;

  /// A preview of edge `e` is resampled from at least `1.5·e²` pixels: the
  /// next power-of-two subsample down would land under the target edge,
  /// while decoding more is waste (a 12 MP source for a 1024 px preview
  /// decodes at 1/2, not full size).
  static int previewDecodeTarget(int maxEdge) => (maxEdge * maxEdge * 3) ~/ 2;

  int _nextJobId = 1;

  @override
  Future<Result<ImageInfo, VaultFailure>> inspect(BlobHandle source) =>
      guardImaging('inspect', () async {
        final input = await files.resolve(source);
        final info = await bridge.inspect(
          inputPath: input.path,
          purpose: input.purpose,
        );
        return ImageInfo(
          width: info.width,
          height: info.height,
          mime: info.mime,
        );
      });

  @override
  Future<Result<ProcessedImage, VaultFailure>> apply(
    BlobHandle source, {
    required List<ImageOp> ops,
    DecodeSpec? decode,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => _run(
    source,
    chain: [ops],
    // Applying an edit the user just asked for is the one moment a
    // non-deterministic op is allowed to run: the bytes it produces are
    // about to be stored, and the version is marked so they are never
    // thrown away (§5.3, §10.2).
    replay: false,
    decode: decode,
    progress: progress,
    cancel: cancel,
  );

  @override
  Future<Result<ProcessedImage, VaultFailure>> applyChain(
    BlobHandle original, {
    required List<List<ImageOp>> chain,
    DecodeSpec? decode,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => _run(
    original,
    chain: chain,
    replay: true,
    decode: decode,
    progress: progress,
    cancel: cancel,
  );

  Future<Result<ProcessedImage, VaultFailure>> _run(
    BlobHandle original, {
    required List<List<ImageOp>> chain,
    required bool replay,
    DecodeSpec? decode,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => guardImaging(replay ? 'applyChain' : 'apply', () async {
    final ops = [for (final step in chain) ...step];
    if (replay && ops.any((op) => !op.deterministic)) {
      // Replaying a chain exists to reproduce bytes that were evicted.
      // A learned matte cannot promise the same answer twice, so the
      // caller must not have got here — `VersionGraph.isReplayable`
      // says so first, and this is the backstop.
      throw const ImagingException(ImageProcessingFailed('non-deterministic'));
    }
    if (ops.any((op) => op is PerspectiveOp && !op.quad.isProper())) {
      throw const ImagingException(
        ImageProcessingFailed('perspective: degenerate quad'),
      );
    }
    cancel?.throwIfCancelled();
    final target =
        decode?.targetMaxPixels ?? DecodeSpec.fullResolution.targetMaxPixels;
    return _process(
      original,
      storageClass: StorageClass.asset,
      opsJson: jsonEncode([for (final op in ops) op.toJson()]),
      decodeTargetPixels: target,
      preferredMime: decode?.preferredMime,
      quality: jpegQuality,
      progress: progress,
      total: ops.length,
      cancel: cancel,
    );
  });

  @override
  Future<Result<ProcessedImage, VaultFailure>> preview(
    BlobHandle source, {
    int maxEdge = 1024,
    String preferredMime = 'image/jpeg',
    int quality = 85,
    StorageClass storageClass = StorageClass.thumbnail,
  }) => guardImaging('preview', () async {
    return _process(
      source,
      storageClass: storageClass,
      opsJson: '[]',
      decodeTargetPixels: previewDecodeTarget(maxEdge),
      maxEdge: maxEdge,
      preferredMime: preferredMime,
      quality: quality,
    );
  });

  Future<ProcessedImage> _process(
    BlobHandle source, {
    required StorageClass storageClass,
    required String opsJson,
    required int decodeTargetPixels,
    required int quality,
    int maxEdge = 0,
    String? preferredMime,
    ProgressSink? progress,
    int total = 0,
    CancellationToken? cancel,
  }) async {
    final input = await files.resolve(source);
    final pending = await files.allocate(storageClass);
    // Cancellation mid-pipeline: the native job stops at its next stage
    // boundary when told to, so a cancel during a 40 MP edit does not wait
    // for the edit to finish.
    final jobId = _nextJobId++;
    final unregister = cancel?.onCancel(() => bridge.cancelJob(jobId).ignore());
    ProcessedImageResult? result;
    try {
      result = await bridge.process(
        inputPath: input.path,
        purpose: input.purpose,
        outputPath: pending.partPath,
        outputPurpose: pending.purpose,
        keyEpoch: pending.keyEpoch,
        opsJson: opsJson,
        decodeTargetPixels: decodeTargetPixels,
        maxDecodedPixels: maxDecodedPixels,
        maxEdge: maxEdge,
        preferredMime: preferredMime,
        quality: quality,
        jobId: jobId,
      );
      // A cancellation that arrives after the native work finished still
      // wins: the caller asked for nothing to change.
      cancel?.throwIfCancelled();
    } finally {
      unregister?.call();
      // Any exception (translated by the boundary) or a cancellation
      // leaves no half-written `.part` behind.
      if (result == null || (cancel?.isCancelled ?? false)) {
        await files.abandon(pending);
      }
    }
    progress?.call(total, total);
    final blob = await files.commit(
      pending,
      SealedFileInfo(
        keyEpoch: result.keyEpoch,
        wrappedDek: result.wrappedDek,
        plaintextSize: result.plaintextSize,
        ciphertextSize: result.ciphertextSize,
        plaintextSha256: result.plaintextSha256,
        ciphertextSha256: result.ciphertextSha256,
      ),
    );
    return ProcessedImage(
      blobRef: blob,
      meta: ImageMeta(
        width: result.width,
        height: result.height,
        mime: result.mime,
        plaintextSha256: result.plaintextSha256,
        byteSize: result.plaintextSize,
      ),
    );
  }
}
