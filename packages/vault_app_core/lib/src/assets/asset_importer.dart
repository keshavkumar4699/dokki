/// The shared "bytes → sealed ORIGINAL version" pipeline used by
/// `CreateEntry` and `AddAsset` (§2.1, §7.3).
///
/// 1. Stream the source into the `BlobStore` (sealed on the way in).
/// 2. Inspect the sealed blob for dimensions and format (native decode
///    of the header only; no full bitmap).
/// 3. Compact a camera-sized photo (see [ImportCompaction]): a 50 MP
///    shot is ~15 MB, and every byte of it would go up to Drive.
/// 4. Build the `NewAsset` value. The caller commits it; on any failure
///    the orphan blob is purged so a failed import leaves nothing behind.
library;

import 'package:vault_domain/vault_domain.dart';

import '../context/vault_context.dart';
import 'import_source.dart';

/// A sealed blob plus everything needed to describe it as a version.
final class ImportedBlob {
  const ImportedBlob({required this.blob, required this.info});

  final BlobRef blob;
  final ImageInfo info;

  ImageMeta get meta => ImageMeta(
    width: info.width,
    height: info.height,
    mime: info.mime,
    plaintextSha256: blob.plaintextSha256,
    byteSize: blob.plaintextSize,
  );
}

/// How an import is compacted. A document or ID needs no more than A4 at
/// 300 dpi — 3508 px on the long edge, print quality for a full page and
/// far more than any form upload asks for — and a JPEG at 88 keeps text
/// edges and skin tones clean while weighing a third of a phone camera's
/// own ~95. Anything larger, or heavier than [maxBytesAsIs], is
/// re-encoded once on the way in; the smaller of the two is kept, so a
/// photo that was already lean is never made worse. A PNG stays a PNG
/// (a signature's transparency) and is only scaled when it is too large.
final class ImportCompaction {
  const ImportCompaction({
    this.maxEdge = 3508,
    this.jpegQuality = 88,
    this.maxBytesAsIs = 1536 * 1024,
  });

  /// Imports are kept exactly as picked.
  static const off = ImportCompaction(maxEdge: 0);

  final int maxEdge;
  final int jpegQuality;
  final int maxBytesAsIs;

  bool get enabled => maxEdge > 0;

  bool worthIt(ImageInfo info, int byteSize) {
    if (!enabled) {
      return false;
    }
    final longest = info.width > info.height ? info.width : info.height;
    if (longest > maxEdge) {
      return true;
    }
    return info.mime != 'image/png' && byteSize > maxBytesAsIs;
  }
}

final class AssetImporter {
  const AssetImporter({
    required this.context,
    required this.blobStore,
    required this.images,
    this.budget,
    this.compaction = const ImportCompaction(),
  });

  final VaultContext context;
  final BlobStore blobStore;
  final ImageProcessor images;

  /// Applied to every import; [ImportCompaction.off] keeps the bytes.
  final ImportCompaction compaction;

  /// §7.6: when present, imports are refused BEFORE writing if free space
  /// is below the floor. Checking after writing 40 MB is how you end up
  /// with corrupt partial blobs.
  final StorageBudget? budget;

  /// Seals [source] and inspects it. Purges the blob if inspection fails.
  Future<Result<ImportedBlob, VaultFailure>> seal(
    ImportSource source, {
    ProgressSink? progress,
    CancellationToken? cancel,
  }) async {
    final budget = this.budget;
    if (budget != null) {
      final pressure = await budget.check();
      final report = pressure.okOrNull;
      if (report != null && report.underPressure) {
        return Err(InsufficientStorage(source.byteSize, report.freeBytes ?? 0));
      }
    }
    final written = await blobStore.write(
      source.open(),
      storageClass: StorageClass.asset,
      expectedSize: source.byteSize,
      progress: progress,
      cancel: cancel,
    );
    return written.asyncFlatMap((blob) async {
      final inspected = await blobStore
          .openRead(blob.id)
          .asyncFlatMap(images.inspect);
      return switch (inspected) {
        Ok(:final value) => Ok(
          await _compact(ImportedBlob(blob: blob, info: value)),
        ),
        Err(:final error) => await _discard(blob, error),
      };
    });
  }

  /// The compacted copy when it is worth having, [imported] otherwise —
  /// a failed or larger re-encode is thrown away and the import goes on
  /// with the bytes as picked.
  Future<ImportedBlob> _compact(ImportedBlob imported) async {
    final info = imported.info;
    final size = imported.blob.plaintextSize;
    if (!compaction.worthIt(info, size)) {
      return imported;
    }
    final compacted = await blobStore
        .openRead(imported.blob.id)
        .asyncFlatMap(
          (handle) => images.preview(
            handle,
            maxEdge: compaction.maxEdge,
            preferredMime: info.mime == 'image/png'
                ? 'image/png'
                : 'image/jpeg',
            quality: compaction.jpegQuality,
            storageClass: StorageClass.asset,
          ),
        );
    final image = compacted.okOrNull;
    if (image == null) {
      return imported;
    }
    if (image.blobRef.plaintextSize >= size) {
      await blobStore.purge(image.blobRef.id);
      return imported;
    }
    await blobStore.purge(imported.blob.id);
    return ImportedBlob(
      blob: image.blobRef,
      info: ImageInfo(
        width: image.meta.width,
        height: image.meta.height,
        mime: image.meta.mime,
      ),
    );
  }

  /// Describes [imported] as a `NewAsset` with its ORIGINAL version.
  NewAsset describe(
    ImportedBlob imported, {
    required EntryId entryId,
    required AssetRole role,
    required int ordinal,
  }) {
    final now = context.now();
    final hlc = context.nextHlc();
    final assetId = context.ids.newEntityId();
    return NewAsset(
      id: assetId,
      entryId: entryId,
      role: role,
      ordinal: ordinal,
      hlc: hlc,
      originDevice: context.deviceId,
      createdAt: now,
      blob: imported.blob,
      originalVersion: originalVersion(
        id: context.ids.newEntityId(),
        assetId: assetId,
        seq: 0,
        blobId: imported.blob.id,
        meta: imported.meta,
        hlc: hlc,
        originDevice: context.deviceId,
        createdAt: now,
      ),
    );
  }

  /// Removes a blob whose DB commit never happened (§7.3 step 8: an orphan
  /// file is harmless, but there is no reason to wait for the GC sweep).
  Future<Result<T, VaultFailure>> discard<T>(
    BlobRef blob,
    VaultFailure because,
  ) => _discard(blob, because);

  Future<Result<T, VaultFailure>> _discard<T>(
    BlobRef blob,
    VaultFailure because,
  ) async {
    await blobStore.purge(blob.id);
    return Err(because);
  }
}
