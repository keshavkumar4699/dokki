/// `DartImageProcessor` over an in-memory store: op semantics, normalised
/// coordinates, determinism, the Phase 8 reference kernels, and refusal
/// of the non-deterministic op.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_imaging/vault_imaging.dart';
import 'package:vault_imaging/vault_imaging.dart' as cv;

final class _Handle implements BlobHandle {
  const _Handle(this.token);

  @override
  final String token;

  @override
  int? get plaintextSize => null;
}

final class _MemoryStore implements BlobStore, BlobPlaintextSource {
  final Map<String, Uint8List> blobs = {};
  int _n = 0;

  String put(List<int> bytes) {
    final id = 'blob${++_n}';
    blobs[id] = Uint8List.fromList(bytes);
    return id;
  }

  @override
  Stream<List<int>> openPlaintext(BlobHandle handle) =>
      Stream.value(blobs[handle.token]!);

  @override
  Future<Result<BlobHandle, VaultFailure>> openRead(BlobId id) async =>
      Ok(_Handle(id));

  @override
  Future<Result<BlobRef, VaultFailure>> write(
    Stream<List<int>> source, {
    required StorageClass storageClass,
    required int expectedSize,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) async {
    final bytes = <int>[];
    await source.forEach(bytes.addAll);
    final id = put(bytes);
    return Ok(
      BlobRef(
        id: id,
        storageClass: storageClass,
        relPath: 'x/$id',
        keyEpoch: 1,
        wrappedDek: const [],
        plaintextSize: bytes.length,
        ciphertextSize: bytes.length,
        ciphertextSha256: '',
        plaintextSha256: _fnv(bytes),
      ),
    );
  }

  static String _fnv(List<int> bytes) {
    var h = 0x811c9dc5;
    for (final b in bytes) {
      h = ((h ^ b) * 0x01000193) & 0xFFFFFFFF;
    }
    return h.toRadixString(16);
  }

  @override
  Future<Result<List<int>, VaultFailure>> readSmall(
    BlobId id, {
    int maxBytes = 256 * 1024,
  }) async => Ok(blobs[id]!);

  @override
  Future<Result<void, VaultFailure>> verify(BlobId id) async => const Ok(null);

  @override
  Stream<List<int>>? ciphertextStream(BlobHandle handle) =>
      Stream.value(blobs[handle.token]!);

  @override
  Future<Result<({int ciphertextSize, String ciphertextSha256}), VaultFailure>>
  writeSealed(
    BlobId id,
    Stream<List<int>> ciphertext, {
    StorageClass storageClass = StorageClass.asset,
    required String expectedCiphertextSha256,
    CancellationToken? cancel,
  }) async {
    final bytes = <int>[];
    await ciphertext.forEach(bytes.addAll);
    blobs[id] = Uint8List.fromList(bytes);
    return Ok((ciphertextSize: bytes.length, ciphertextSha256: _fnv(bytes)));
  }

  @override
  Future<Result<void, VaultFailure>> evict(BlobId id) async => const Ok(null);

  @override
  Future<Result<void, VaultFailure>> purge(BlobId id) async {
    blobs.remove(id);
    return const Ok(null);
  }

  @override
  Future<Result<bool, VaultFailure>> exists(BlobId id) async =>
      Ok(blobs.containsKey(id));
}

/// A w×h PNG whose top-left quadrant is red and the rest blue, so crops
/// and rotations are visible in pixel assertions.
Uint8List _testImage(int w, int h) {
  final image = img.Image(width: w, height: h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final red = x < w ~/ 2 && y < h ~/ 2;
      image.setPixelRgb(x, y, red ? 255 : 0, 0, red ? 0 : 255);
    }
  }
  return img.encodePng(image);
}

img.Image _decode(_MemoryStore store, BlobRef ref) =>
    img.decodeImage(store.blobs[ref.id]!)!;

void main() {
  late _MemoryStore store;
  late DartImageProcessor processor;

  setUp(() {
    store = _MemoryStore();
    processor = DartImageProcessor(source: store, blobStore: store);
  });

  test('inspect reports dimensions and mime without full decode', () async {
    final id = store.put(_testImage(640, 480));
    final info = (await processor.inspect(_Handle(id))).okOrNull!;
    expect(info.width, 640);
    expect(info.height, 480);
    expect(info.mime, 'image/png');
  });

  test('inspect reports upright dimensions for an EXIF-rotated JPEG', () async {
    // A landscape-stored phone photo tagged "rotate 90": every decode
    // bakes the orientation, so the version must record it as portrait.
    final image = img.Image(width: 640, height: 480)
      ..exif.imageIfd.orientation = 6;
    final id = store.put(img.encodeJpg(image));
    final info = (await processor.inspect(_Handle(id))).okOrNull!;
    expect(info.width, 480);
    expect(info.height, 640);
    expect(info.mime, 'image/jpeg');
    // And the pixels agree: a preview of it comes out portrait.
    final preview = (await processor.preview(_Handle(id))).okOrNull!;
    expect(preview.meta.width, 480);
    expect(preview.meta.height, 640);
  });

  test('inspect of non-image bytes is UnsupportedFormat', () async {
    final id = store.put([1, 2, 3, 4, 5]);
    expect(
      (await processor.inspect(_Handle(id))).errOrNull,
      isA<UnsupportedFormat>(),
    );
  });

  test('rotate 90° swaps dimensions and moves the red quadrant', () async {
    final id = store.put(_testImage(400, 200));
    final out = (await processor.apply(
      _Handle(id),
      ops: const [RotateOp(1)],
    )).okOrNull!;
    expect(out.meta.width, 200);
    expect(out.meta.height, 400);
    expect(out.meta.mime, 'image/png');
    final image = _decode(store, out.blobRef);
    // Top-left quadrant rotated clockwise lands top-right.
    expect(image.getPixel(190, 10).r, 255);
    expect(image.getPixel(10, 10).b, 255);
  });

  test('crop uses normalised coordinates (same recipe, two scales)', () async {
    const recipe = [CropOp(RectN(0, 0, 0.5, 0.5))];
    final big = store.put(_testImage(800, 800));
    final small = store.put(_testImage(80, 80));
    final bigOut = (await processor.apply(_Handle(big), ops: recipe)).okOrNull!;
    final smallOut = (await processor.apply(
      _Handle(small),
      ops: recipe,
    )).okOrNull!;
    expect((bigOut.meta.width, bigOut.meta.height), (400, 400));
    expect((smallOut.meta.width, smallOut.meta.height), (40, 40));
    // Both crops contain only the red quadrant.
    for (final out in [bigOut, smallOut]) {
      final image = _decode(store, out.blobRef);
      expect(image.getPixel(image.width - 1, image.height - 1).r, 255);
    }
  });

  test('applyChain is deterministic: same ops, same bytes', () async {
    final id = store.put(_testImage(300, 200));
    const chain = [
      [RotateOp(1)],
      [CropOp(RectN(0.1, 0.1, 0.9, 0.9))],
      [BrightnessOp(0.1)],
    ];
    final a = (await processor.applyChain(_Handle(id), chain: chain)).okOrNull!;
    final b = (await processor.applyChain(_Handle(id), chain: chain)).okOrNull!;
    expect(a.meta.plaintextSha256, b.meta.plaintextSha256);
    expect(store.blobs[a.blobRef.id], store.blobs[b.blobRef.id]);
  });

  test('preview fits the longest edge and re-encodes as JPEG', () async {
    final id = store.put(_testImage(2000, 1000));
    final out = (await processor.preview(_Handle(id), maxEdge: 384)).okOrNull!;
    expect(out.meta.width, 384);
    expect(out.meta.height, 192);
    expect(out.meta.mime, 'image/jpeg');
    expect(out.blobRef.storageClass, StorageClass.thumbnail);
    expect(store.blobs[out.blobRef.id]!.sublist(0, 2), [0xFF, 0xD8]);
  });

  test('preview never upscales', () async {
    final id = store.put(_testImage(100, 50));
    final out = (await processor.preview(_Handle(id))).okOrNull!;
    expect((out.meta.width, out.meta.height), (100, 50));
  });

  test('resize honours fit modes', () async {
    final id = store.put(_testImage(400, 200));
    Future<(int, int)> dims(FitMode fit) async {
      final out = (await processor.apply(
        _Handle(id),
        ops: [ResizeOp(width: 100, height: 100, fit: fit)],
      )).okOrNull!;
      return (out.meta.width, out.meta.height);
    }

    expect(await dims(FitMode.stretch), (100, 100));
    expect(await dims(FitMode.contain), (100, 50));
    expect(await dims(FitMode.pad), (100, 100));
    expect(await dims(FitMode.cover), (100, 100));
  });

  // ── Phase 8 reference kernels ─────────────────────────────────────────

  test('perspective to the full frame is the identity', () async {
    final id = store.put(_testImage(40, 30));
    final out = (await processor.apply(
      _Handle(id),
      ops: const [PerspectiveOp(Quad.fullFrame)],
      decode: const DecodeSpec(
        targetMaxPixels: 1 << 20,
        preferredMime: 'image/png',
      ),
    )).okOrNull!;
    expect((out.meta.width, out.meta.height), (40, 30));
    final image = _decode(store, out.blobRef);
    // Same quadrant colouring, sampled away from the seam.
    expect(image.getPixel(5, 5).r, 255);
    expect(image.getPixel(30, 20).b, 255);
    expect(image.getPixel(30, 20).r, 0);
  });

  test('perspective warps the red quadrant to fill the output', () async {
    // The red quadrant is the top-left 20×15 of a 40×30 image; a quad on
    // it (in normalised coordinates) must come out all red, sized by the
    // quad's edge lengths in source pixels.
    final id = store.put(_testImage(40, 30));
    final out = (await processor.apply(
      _Handle(id),
      ops: const [
        PerspectiveOp(
          Quad(PointN(0, 0), PointN(0.5, 0), PointN(0.5, 0.5), PointN(0, 0.5)),
        ),
      ],
      decode: const DecodeSpec(
        targetMaxPixels: 1 << 20,
        preferredMime: 'image/png',
      ),
    )).okOrNull!;
    expect((out.meta.width, out.meta.height), (20, 15));
    final image = _decode(store, out.blobRef);
    for (final (x, y) in [(2, 2), (10, 7), (17, 12)]) {
      expect(image.getPixel(x, y).r, 255, reason: 'red at $x,$y');
      expect(image.getPixel(x, y).b, 0, reason: 'no blue at $x,$y');
    }
  });

  test('perspective output size follows the quad at any decode scale', () {
    const quad = Quad(
      PointN(0.1, 0.1),
      PointN(0.9, 0.1),
      PointN(0.9, 0.7),
      PointN(0.1, 0.7),
    );
    final big = warpOutputSize(quad, 4000, 3000);
    final small = warpOutputSize(quad, 400, 300);
    expect(big, (width: 3200, height: 1800));
    expect(small, (width: 320, height: 180));
    // The sheet's true shape, when the recipe knows it: the edge that is
    // too short for it grows.
    expect(warpOutputSize(quad, 400, 300, aspect: 2), (
      width: 360,
      height: 180,
    ));
    expect(warpOutputSize(quad, 400, 300, aspect: 1), (
      width: 320,
      height: 320,
    ));
  });

  test('a degenerate quad is an ImageProcessingFailed, not a crash', () async {
    final id = store.put(_testImage(10, 10));
    const bowTie = Quad(PointN(0, 0), PointN(1, 1), PointN(1, 0), PointN(0, 1));
    final failure = (await processor.apply(
      _Handle(id),
      ops: const [PerspectiveOp(bowTie)],
    )).errOrNull;
    expect(failure, isA<ImageProcessingFailed>());
  });

  test('denoise is a no-op on a flat field and keeps a step edge', () async {
    final image = img.Image(width: 20, height: 10);
    for (var y = 0; y < 10; y++) {
      for (var x = 0; x < 20; x++) {
        final v = x < 10 ? 40 : 220;
        image.setPixelRgb(x, y, v, v, v);
      }
    }
    final id = store.put(img.encodePng(image));
    final out = (await processor.apply(
      _Handle(id),
      ops: const [DenoiseOp(DenoiseStrength.strong)],
      decode: const DecodeSpec(
        targetMaxPixels: 1 << 20,
        preferredMime: 'image/png',
      ),
    )).okOrNull!;
    final result = _decode(store, out.blobRef);
    expect(result.getPixel(3, 5).r, 40);
    expect(result.getPixel(16, 5).r, 220);
    // Right at the seam the edge-aware kernel stays on its side.
    expect(result.getPixel(9, 5).r, lessThan(100));
    expect(result.getPixel(10, 5).r, greaterThan(160));
  });

  test('denoise pulls grain toward the local mean', () async {
    final image = img.Image(width: 16, height: 16);
    var seed = 7;
    for (var y = 0; y < 16; y++) {
      for (var x = 0; x < 16; x++) {
        seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF;
        final v = 100 + (seed % 51) - 25;
        image.setPixelRgb(x, y, v, v, v);
      }
    }
    double variance(img.Image im) {
      final values = [
        for (var y = 0; y < im.height; y++)
          for (var x = 0; x < im.width; x++) im.getPixel(x, y).r.toDouble(),
      ];
      final mean = values.reduce((a, b) => a + b) / values.length;
      return values
              .map((v) => (v - mean) * (v - mean))
              .reduce((a, b) => a + b) /
          values.length;
    }

    final id = store.put(img.encodePng(image));
    final out = (await processor.apply(
      _Handle(id),
      ops: const [DenoiseOp(DenoiseStrength.light)],
      decode: const DecodeSpec(
        targetMaxPixels: 1 << 20,
        preferredMime: 'image/png',
      ),
    )).okOrNull!;
    final result = _decode(store, out.blobRef);
    expect(variance(result), lessThan(variance(image) * 0.8));
  });

  test('a learned matte is refused, not silently skipped', () async {
    final id = store.put(_testImage(10, 10));
    final failure = (await processor.apply(
      _Handle(id),
      ops: const [
        BackgroundOp(
          BackgroundSpec(color: 0xFFFFFFFF, method: BackgroundMethod.segment),
        ),
      ],
    )).errOrNull;
    expect(failure, isA<ImageProcessingFailed>());
  });

  group('background replacement (border flood fill)', () {
    /// A [w] × [h] frame of [bg] with a [fg] rectangle inset by [inset].
    img.Image subjectOnPlain(int w, int h, int bg, int fg, {int inset = 4}) {
      final image = img.Image(width: w, height: h, numChannels: 4);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final inside =
              x >= inset && x < w - inset && y >= inset && y < h - inset;
          final c = inside ? fg : bg;
          image.setPixelRgba(
            x,
            y,
            (c >> 16) & 0xFF,
            (c >> 8) & 0xFF,
            c & 0xFF,
            255,
          );
        }
      }
      return image;
    }

    test('the border becomes the new colour, the subject does not', () {
      const lightBlue = 0xFFADD8E6;
      final out = cv.replaceBackground(
        subjectOnPlain(16, 16, 0xFF202020, 0xFFEE1122),
        const BackgroundSpec(color: lightBlue),
      );
      int at(int x, int y) {
        final p = out.getPixel(x, y);
        return (p.r.toInt() << 16) | (p.g.toInt() << 8) | p.b.toInt();
      }

      expect(at(0, 0), lightBlue & 0xFFFFFF);
      expect(at(15, 0), lightBlue & 0xFFFFFF);
      expect(at(8, 8), 0xEE1122);
    });

    test('the mask matches the Kotlin kernel\'s integer arithmetic', () {
      // The same expectations `CvOpsTest` asserts natively: corners in,
      // subject out, and the kept area is exactly the rectangle.
      const w = 24;
      const h = 20;
      final px = Int32List(w * h);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final inside = x >= 5 && x < w - 5 && y >= 5 && y < h - 5;
          px[y * w + x] = inside ? 0x203040 : 0xEFEFEF;
        }
      }
      final mask = cv.backgroundMask(px, w, h, 0.18);
      expect(mask[0], 255);
      expect(mask[w - 1], 255);
      expect(mask[(h - 1) * w], 255);
      expect(mask[(h ~/ 2) * w + w ~/ 2], 0);
      expect(mask.where((m) => m == 0).length, (w - 10) * (h - 10));
    });

    test('a blurred edge is a ramp, and nothing bleeds into the subject', () {
      const w = 20;
      const h = 20;
      final px = Int32List(w * h);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final inside = x >= 6 && x < w - 6 && y >= 6 && y < h - 6;
          px[y * w + x] = inside ? 0x101010 : 0xF0F0F0;
        }
      }
      final mask = cv.boxBlurMask(cv.backgroundMask(px, w, h, 0.18), w, h, 2);
      const row = (h ~/ 2) * w;
      final across = [for (var x = 4; x < 10; x++) mask[row + x]];
      expect(across.any((v) => v > 0 && v < 255), isTrue, reason: '$across');
      expect(mask[row + w ~/ 2], 0);
    });

    test('a frame with no plain border is left alone', () {
      final image = img.Image(width: 8, height: 8, numChannels: 4);
      for (var y = 0; y < 8; y++) {
        for (var x = 0; x < 8; x++) {
          final black = (y * 8 + x).isEven;
          final v = black ? 0 : 255;
          image.setPixelRgba(x, y, v, v, v, 255);
        }
      }
      final out = cv.replaceBackground(
        image,
        const BackgroundSpec(color: 0xFF00FF00, tolerance: 0.02),
      );
      for (var y = 0; y < 8; y++) {
        for (var x = 0; x < 8; x++) {
          expect(out.getPixel(x, y).r, image.getPixel(x, y).r);
          expect(out.getPixel(x, y).g, image.getPixel(x, y).g);
        }
      }
    });
  });

  test('oversized decodes are refused up front (R2)', () async {
    final tiny = DartImageProcessor(
      source: store,
      blobStore: store,
      maxDecodedPixels: 1000,
    );
    final id = store.put(_testImage(100, 100));
    final failure = (await tiny.apply(
      _Handle(id),
      ops: const [RotateOp(1)],
    )).errOrNull;
    expect(failure, isA<ImageProcessingFailed>());
  });

  test('cancellation between ops is OperationCancelled', () async {
    final id = store.put(_testImage(50, 50));
    final token = CancellationToken();
    var calls = 0;
    final result = await processor.apply(
      _Handle(id),
      ops: const [RotateOp(1), RotateOp(1), RotateOp(1)],
      progress: (done, total) {
        if (++calls == 1) {
          token.cancel();
        }
      },
      cancel: token,
    );
    expect(result.errOrNull, isA<OperationCancelled>());
  });

  group('thumb impression Sharpen (FilterOp thumb)', () {
    /// The Kotlin test's fixture: unevenly lit paper (bright left, a shadow
    /// to the right) with concentric ink ridges around ([cx], [cy]).
    img.Image inkedPhoto(int w, int h, int cx, int cy, int r) {
      final image = img.Image(width: w, height: h, numChannels: 4);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final paper = 240 - 90 * x ~/ w;
          final d = math.sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy));
          final ridge = d < r && (d.round() ~/ 4).isEven;
          final v = ridge ? paper * 30 ~/ 100 : paper;
          image.setPixelRgba(x, y, v, v, v, 255);
        }
      }
      return image;
    }

    int lum(img.Image image, int x, int y) => image.getPixel(x, y).r.toInt();

    test('a thumb photo becomes a white square around the print', () {
      final out = cv.thumbImpression(inkedPhoto(400, 300, 250, 150, 60));
      expect(out.width, out.height);
      expect(out.width, inInclusiveRange(140, 170));
      final s = out.width;
      for (final (x, y) in [(0, 0), (s - 1, 0), (0, s - 1), (s - 1, s - 1)]) {
        expect(lum(out, x, y), 255, reason: 'corner $x,$y');
      }
      var dark = 0;
      for (var y = s ~/ 2 - 10; y < s ~/ 2 + 10; y++) {
        for (var x = s ~/ 2 - 10; x < s ~/ 2 + 10; x++) {
          if (lum(out, x, y) < 100) {
            dark++;
          }
        }
      }
      expect(dark, greaterThan(60));
    });

    test('blue ink on warm paper stays blue; the paper turns white', () {
      // The Kotlin fixture: a yellowish lamp, blue ballpoint ridges.
      final photo = img.Image(width: 300, height: 300, numChannels: 4);
      for (var y = 0; y < 300; y++) {
        for (var x = 0; x < 300; x++) {
          final d = math.sqrt((x - 150) * (x - 150) + (y - 150) * (y - 150));
          final ridge = d < 60 && (d.round() ~/ 4).isEven;
          if (ridge) {
            photo.setPixelRgba(x, y, 40, 50, 120, 255);
          } else {
            photo.setPixelRgba(x, y, 235, 225, 190, 255);
          }
        }
      }
      final out = cv.thumbImpression(photo);
      final corner = out.getPixel(0, 0);
      expect((corner.r, corner.g, corner.b), (255, 255, 255));
      final s = out.width;
      var darkest = (r: 255, b: 255, sum: 765);
      for (var y = s ~/ 2 - 12; y < s ~/ 2 + 12; y++) {
        for (var x = s ~/ 2 - 12; x < s ~/ 2 + 12; x++) {
          final p = out.getPixel(x, y);
          final sum = (p.r + p.g + p.b).toInt();
          if (sum < darkest.sum) {
            darkest = (r: p.r.toInt(), b: p.b.toInt(), sum: sum);
          }
        }
      }
      expect(darkest.b, greaterThan(darkest.r + 30));
    });

    test('shadowed paper with no ink stays its size and turns white', () {
      final blank = img.Image(width: 200, height: 120, numChannels: 4);
      for (var y = 0; y < 120; y++) {
        for (var x = 0; x < 200; x++) {
          final v = 240 - 100 * x ~/ 200;
          blank.setPixelRgba(x, y, v, v, v, 255);
        }
      }
      final out = cv.thumbImpression(blank);
      expect((out.width, out.height), (200, 120));
      for (var x = 0; x < 200; x += 7) {
        expect(lum(out, x, 60), greaterThanOrEqualTo(250));
      }
    });
  });

  group('editor sliders (AdjustOp), as the Kotlin kernel', () {
    img.Image one(int r, int g, int b) =>
        img.Image(width: 1, height: 1, numChannels: 4)
          ..setPixelRgba(0, 0, r, g, b, 255);
    (int, int, int) rgb(img.Image image) {
      final p = image.getPixel(0, 0);
      return (p.r.toInt(), p.g.toInt(), p.b.toInt());
    }

    test('untouched sliders change nothing', () {
      expect(rgb(cv.adjustImage(one(12, 200, 99), const AdjustOp())), (
        12,
        200,
        99,
      ));
    });

    test('exposure is stops; brightness keeps black and white', () {
      expect(
        rgb(cv.adjustImage(one(64, 64, 64), const AdjustOp(exposure: 1))),
        (128, 128, 128),
      );
      const bright = AdjustOp(brightness: 1);
      expect(rgb(cv.adjustImage(one(0, 0, 0), bright)), (0, 0, 0));
      expect(rgb(cv.adjustImage(one(255, 255, 255), bright)), (255, 255, 255));
    });

    test('shadows lift dark only; saturation −1 is grey; warmth', () {
      final lifted = rgb(
        cv.adjustImage(one(30, 30, 30), const AdjustOp(shadows: 1)),
      );
      expect(lifted.$1 - 30, greaterThan(40));
      expect(
        rgb(cv.adjustImage(one(230, 230, 230), const AdjustOp(shadows: 1))),
        (230, 230, 230),
      );
      final grey = rgb(
        cv.adjustImage(one(200, 60, 40), const AdjustOp(saturation: -1)),
      );
      expect(grey.$1, grey.$2);
      expect(grey.$2, grey.$3);
      final warm = rgb(
        cv.adjustImage(one(128, 128, 128), const AdjustOp(warmth: 1)),
      );
      expect(warm.$1, ((128 / 255 + 0.1) * 255).round());
      expect(warm.$2, 128);
      expect(warm.$3, ((128 / 255 - 0.1) * 255).round());
    });

    test('the processor runs it from a recipe', () async {
      final id = store.put(_testImage(40, 20));
      final out = (await processor.apply(
        _Handle(id),
        ops: const [AdjustOp(saturation: -1)],
      )).okOrNull!;
      final image = _decode(store, out.blobRef);
      final p = image.getPixel(5, 5); // the red quadrant, now grey
      expect(p.r, p.g);
      expect(p.g, p.b);
    });
  });
}
