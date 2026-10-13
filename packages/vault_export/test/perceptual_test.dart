/// Perceptual assertions (§13.7, §17 Phase 5): the real pipeline over the
/// Dart reference raster engine, judged by SSIM against the source rather
/// than by byte-exact goldens, which JPEG encoders never honour across
/// versions. Catches "the image is upside down", "the crop was ignored"
/// and "the size solver crushed it to mush".
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_export/vault_export.dart';
import 'package:vault_imaging/vault_imaging.dart';

import 'support/fakes.dart';

void main() {
  late MemBlobStore store;
  late RecordingEntries entries;
  late img.Image source;
  late String sourceBlobId;

  ExportEngineImpl engine() => ExportEngineImpl(
    entries: entries,
    blobStore: store,
    raster: DartRasterEngine(source: _MemPlaintext(store)),
    resolver: CannedResolver([
      resolved(
        blobId: sourceBlobId,
        width: source.width,
        height: source.height,
      ),
    ]),
    clock: FixedClock(DateTime.utc(2026, 9, 16, 13)),
    ids: SequenceIds(),
    deviceId: 'device-a',
  );

  setUp(() async {
    store = MemBlobStore();
    entries = RecordingEntries();
    source = _synthetic(800, 600, seed: 7);
    final written = await store.write(
      Stream.value(img.encodePng(source)),
      storageClass: StorageClass.asset,
      expectedSize: 0,
    );
    sourceBlobId = written.okOrNull!.id;
  });

  Future<img.Image> exported(ExportResult result) async =>
      img.decodeImage(Uint8List.fromList(store.blobs[result.artifactBlobId]!))!;

  test('full-quality JPEG keeps SSIM ≥ 0.95 against the source', () async {
    final result = await engine().run(
      const ExportRequest(
        source: CurrentOfEntrySource('entry-1'),
        format: OutputFormat.jpeg,
        quality: QualitySpec(quality: 92),
      ),
    );
    final ok = result.okOrNull!;
    expect((ok.outWidth, ok.outHeight), (800, 600));
    final out = await exported(ok);
    expect(ssim(source, out), greaterThanOrEqualTo(0.95));
  });

  test('a lossless PNG round-trips the source exactly', () async {
    final result = await engine().run(
      const ExportRequest(
        source: CurrentOfEntrySource('entry-1'),
        format: OutputFormat.png,
        quality: QualitySpec(),
      ),
    );
    final out = await exported(result.okOrNull!);
    expect(ssim(source, out), closeTo(1.0, 1e-9));
  });

  test('a byte target on a busy source lands within 10 % or says why, '
      'and still resembles the source', () async {
    // The synthetic image is noisy on purpose: ~4× the target at q85.
    const target = 60 * 1024;
    final result = await engine().run(
      const ExportRequest(
        source: CurrentOfEntrySource('entry-1'),
        format: OutputFormat.jpeg,
        quality: QualitySpec(targetBytes: target),
      ),
    );
    final ok = result.okOrNull!;
    final within = ok.actualBytes <= target && ok.actualBytes >= target * 0.9;
    expect(
      within || ok.warnings.contains(ExportWarning.targetSizeMissed),
      isTrue,
      reason: '${ok.actualBytes} B for a $target B target, ${ok.warnings}',
    );
    // Whatever the solver did (quality search, downscale rounds), the
    // output is still recognisably this image: compare at output size.
    final out = await exported(ok);
    final reference = img.copyResize(
      source,
      width: out.width,
      height: out.height,
      interpolation: img.Interpolation.cubic,
    );
    expect(ssim(reference, out), greaterThanOrEqualTo(0.80));
  });

  test(
    'a resized raster is the source scaled, not cropped or flipped',
    () async {
      final result = await engine().run(
        const ExportRequest(
          source: CurrentOfEntrySource('entry-1'),
          format: OutputFormat.jpeg,
          quality: QualitySpec(quality: 95),
          raster: RasterSpec(width: 400, fit: FitMode.contain),
        ),
      );
      final ok = result.okOrNull!;
      expect((ok.outWidth, ok.outHeight), (400, 300));
      final out = await exported(ok);
      final reference = img.copyResize(
        source,
        width: 400,
        height: 300,
        interpolation: img.Interpolation.cubic,
      );
      expect(ssim(reference, out), greaterThanOrEqualTo(0.95));
      // Sanity: a flipped reference is clearly worse.
      expect(ssim(img.flipVertical(reference.clone()), out), lessThan(0.7));
    },
  );
}

/// The Dart raster engine reads plaintext through this seam; in memory
/// here, so the test never touches a file or a key.
final class _MemPlaintext implements BlobPlaintextSource {
  const _MemPlaintext(this.store);

  final MemBlobStore store;

  @override
  Stream<List<int>> openPlaintext(BlobHandle handle) =>
      Stream.value(store.blobs[handle.token]!);
}

/// A deterministic "document-like" image: a soft gradient, a grid of
/// coloured blocks, thin dark lines and per-pixel noise so JPEG has real
/// work to do.
img.Image _synthetic(int width, int height, {required int seed}) {
  final rng = math.Random(seed);
  final image = img.Image(width: width, height: height);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final base = 200 + (40 * x / width).round();
      final noise = rng.nextInt(24) - 12;
      image.setPixelRgb(
        x,
        y,
        base + noise,
        base - 10 + noise,
        base - 30 + noise,
      );
    }
  }
  for (var by = 0; by < 6; by++) {
    for (var bx = 0; bx < 8; bx++) {
      if ((bx + by).isOdd) {
        img.fillRect(
          image,
          x1: bx * 100 + 10,
          y1: by * 100 + 10,
          x2: bx * 100 + 80,
          y2: by * 100 + 70,
          color: img.ColorRgb8(
            40 + rng.nextInt(160),
            40 + rng.nextInt(160),
            40 + rng.nextInt(160),
          ),
        );
      }
    }
  }
  for (var y = 30; y < height; y += 60) {
    img.drawLine(
      image,
      x1: 20,
      y1: y,
      x2: width - 20,
      y2: y + 5,
      color: img.ColorRgb8(20, 20, 20),
      thickness: 2,
    );
  }
  return image;
}

/// Mean SSIM over 8×8 luminance windows (Wang et al. 2004, box window):
/// enough to tell "same picture, different codec" from "different
/// picture", which is all a regression gate needs.
double ssim(img.Image a, img.Image b) {
  if (a.width != b.width || a.height != b.height) {
    throw ArgumentError(
      'size mismatch ${a.width}×${a.height} vs '
      '${b.width}×${b.height}',
    );
  }
  const c1 = (0.01 * 255) * (0.01 * 255);
  const c2 = (0.03 * 255) * (0.03 * 255);
  const window = 8;
  final la = _luma(a);
  final lb = _luma(b);
  var total = 0.0;
  var windows = 0;
  for (var y = 0; y + window <= a.height; y += window) {
    for (var x = 0; x + window <= a.width; x += window) {
      var meanA = 0.0;
      var meanB = 0.0;
      for (var j = 0; j < window; j++) {
        for (var i = 0; i < window; i++) {
          meanA += la[(y + j) * a.width + x + i];
          meanB += lb[(y + j) * a.width + x + i];
        }
      }
      const n = window * window;
      meanA /= n;
      meanB /= n;
      var varA = 0.0;
      var varB = 0.0;
      var cov = 0.0;
      for (var j = 0; j < window; j++) {
        for (var i = 0; i < window; i++) {
          final da = la[(y + j) * a.width + x + i] - meanA;
          final db = lb[(y + j) * a.width + x + i] - meanB;
          varA += da * da;
          varB += db * db;
          cov += da * db;
        }
      }
      varA /= n - 1;
      varB /= n - 1;
      cov /= n - 1;
      total +=
          ((2 * meanA * meanB + c1) * (2 * cov + c2)) /
          ((meanA * meanA + meanB * meanB + c1) * (varA + varB + c2));
      windows++;
    }
  }
  return total / windows;
}

List<double> _luma(img.Image image) => [
  for (final p in image) 0.299 * p.r + 0.587 * p.g + 0.114 * p.b,
];
