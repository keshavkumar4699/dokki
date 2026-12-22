/// `AssetImporter` compaction: a camera-sized or heavy photo is
/// re-encoded once on the way in (≤ 3508 px, JPEG 88) and only kept when
/// it came out smaller; a lean photo goes in exactly as picked.
library;

import 'dart:convert';

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';

/// The fake processor, except that `preview` really shrinks: it drops the
/// padding a "camera" file carries and scales to the requested edge, and
/// records what it was asked for.
final class _ShrinkingProcessor implements ImageProcessor {
  _ShrinkingProcessor(this.store) : inner = FakeImageProcessor(store);

  final InMemoryBlobStore store;
  final FakeImageProcessor inner;
  final List<(int, String, int, StorageClass)> previews = [];

  @override
  Future<Result<ImageInfo, VaultFailure>> inspect(BlobHandle source) =>
      inner.inspect(source);

  @override
  Future<Result<ProcessedImage, VaultFailure>> apply(
    BlobHandle source, {
    required List<ImageOp> ops,
    DecodeSpec? decode,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => inner.apply(source, ops: ops);

  @override
  Future<Result<ProcessedImage, VaultFailure>> applyChain(
    BlobHandle original, {
    required List<List<ImageOp>> chain,
    DecodeSpec? decode,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => inner.applyChain(original, chain: chain);

  @override
  Future<Result<ProcessedImage, VaultFailure>> preview(
    BlobHandle source, {
    int maxEdge = 1024,
    String preferredMime = 'image/jpeg',
    int quality = 85,
    StorageClass storageClass = StorageClass.thumbnail,
  }) async {
    previews.add((maxEdge, preferredMime, quality, storageClass));
    var (w, h, _) = FakeImageProcessor.decode(store.blobs[source.token]!);
    final longest = w > h ? w : h;
    if (longest > maxEdge) {
      w = w * maxEdge ~/ longest;
      h = h * maxEdge ~/ longest;
    }
    final written = await store.write(
      Stream.value(FakeImageProcessor.encode(w, h)),
      storageClass: storageClass,
      expectedSize: 0,
    );
    return written.map(
      (blob) => ProcessedImage(
        blobRef: blob,
        meta: ImageMeta(
          width: w,
          height: h,
          mime: preferredMime,
          plaintextSha256: blob.plaintextSha256,
          byteSize: blob.plaintextSize,
        ),
      ),
    );
  }
}

/// A "camera file": the fake's `<w>x<h>|` header plus [padding] bytes of
/// EXIF-and-noise weight.
ImportSource _camera(int w, int h, {int padding = 0}) {
  final bytes = utf8.encode('${w}x$h|${'#' * padding}');
  return ImportSource(
    open: () => Stream.value(bytes),
    byteSize: bytes.length,
    mimeHint: 'image/jpeg',
  );
}

void main() {
  late InMemoryBlobStore store;
  late _ShrinkingProcessor images;
  late AssetImporter importer;

  setUp(() {
    store = InMemoryBlobStore(ids: SequenceIds());
    images = _ShrinkingProcessor(store);
    importer = AssetImporter(
      context: testContext(),
      blobStore: store,
      images: images,
    );
  });

  test('a 50 MP photo comes in at A4-at-300-dpi size, the raw bytes '
      'gone', () async {
    final imported = unwrap(
      await importer.seal(_camera(8160, 6120, padding: 4000)),
    );
    expect((imported.info.width, imported.info.height), (3508, 2631));
    expect(images.previews.single, (
      3508,
      'image/jpeg',
      88,
      StorageClass.asset,
    ));
    // Only the compacted blob is left.
    expect(store.blobs.keys, [imported.blob.id]);
  });

  test('a heavy photo within size is re-encoded only if that is '
      'smaller', () async {
    final heavy = unwrap(
      await importer.seal(_camera(3000, 2000, padding: 2 * 1024 * 1024)),
    );
    expect(images.previews, hasLength(1));
    expect(heavy.blob.plaintextSize, lessThan(100));
    expect((heavy.info.width, heavy.info.height), (3000, 2000));
  });

  test('a lean photo goes in as picked', () async {
    final lean = unwrap(await importer.seal(_camera(1600, 1200, padding: 10)));
    expect(images.previews, isEmpty);
    expect((lean.info.width, lean.info.height), (1600, 1200));
  });

  test('compaction can be switched off', () async {
    final kept = unwrap(
      await AssetImporter(
        context: testContext(),
        blobStore: store,
        images: images,
        compaction: ImportCompaction.off,
      ).seal(_camera(8160, 6120, padding: 4000)),
    );
    expect(images.previews, isEmpty);
    expect(kept.info.width, 8160);
  });
}
