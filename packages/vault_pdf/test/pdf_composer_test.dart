/// `PdfComposerImpl` tests (§13, Phase 6): structural assertions, the
/// metadata-leak sweep, page-scoped encoder failure, size/dpi/quality
/// behaviour, and a 100-page smoke run. No brittle goldens (§13.7):
/// encoders are not byte-reproducible, so we assert structure and
/// monotonicity instead. Rasters come from the Dart reference engine the
/// way the export engine prepares them: sized to the frame at the
/// effective DPI, so the composer itself never decodes a pixel.
library;

import 'dart:convert';

import 'package:image/image.dart' as img;
import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_imaging/vault_imaging.dart';
import 'package:vault_pdf/vault_pdf.dart';

final class _Handle implements BlobHandle {
  const _Handle(this.token);

  @override
  final String token;

  @override
  int? get plaintextSize => null;
}

final class _MapSource implements BlobPlaintextSource {
  _MapSource(this.blobs);

  final Map<String, List<int>> blobs;

  @override
  Stream<List<int>> openPlaintext(BlobHandle handle) {
    final bytes = blobs[handle.token];
    if (bytes == null) {
      throw StateError('no blob ${handle.token}');
    }
    return Stream.value(bytes);
  }
}

/// A solid-colour JPEG with a marker comment that must NOT survive
/// re-encoding into the PDF.
List<int> jpegBytes(int w, int h, {int r = 200, int g = 120, int b = 40}) {
  final image = img.Image(width: w, height: h)..clear(img.ColorRgb8(r, g, b));
  return img.encodeJpg(image, quality: 90);
}

const a4 = PageLayoutSpec(paper: PaperSize.a4);

/// A raster whose encoder always fails, for the page-scoped failure path.
final class _BrokenRaster implements PreparedRaster {
  const _BrokenRaster();

  @override
  int get width => 8;
  @override
  int get height => 8;
  @override
  int get sourceWidth => 8;
  @override
  int get sourceHeight => 8;

  @override
  Future<int> measure(OutputFormat format, int quality) async =>
      throw const ImagingException(UnsupportedFormat('broken'));

  @override
  Future<EncodedRaster> encode(OutputFormat format, int quality) async =>
      throw const ImagingException(UnsupportedFormat('broken'));

  @override
  Future<PreparedRaster> downscale(double factor) async => this;

  @override
  void dispose() {}
}

void main() {
  late _MapSource source;
  late DartRasterEngine rasters;
  const composer = PdfComposerImpl();

  setUp(() {
    source = _MapSource({
      'a': jpegBytes(800, 600),
      'b': jpegBytes(600, 900, r: 30, g: 90, b: 200),
      'huge': jpegBytes(2400, 1800),
    });
    rasters = DartRasterEngine(source: source);
  });

  /// What the export engine does per image: shrink-only to the frame's
  /// pixel need at [effectiveDpi], colour-treated.
  Future<PreparedRaster> prepare(
    String id,
    RectMm frame, {
    int effectiveDpi = 300,
    ColorSpec color = const ColorSpec(),
  }) async {
    // Shrink only, exactly like the engine's `embeddedPixels`: a small
    // fixture is never blown up to the frame.
    final (sourceW, sourceH) = switch (id) {
      'a' => (800, 600),
      'b' => (600, 900),
      'huge' => (2400, 1800),
      _ => (64, 48),
    };
    final wantW = (frame.width / 25.4 * effectiveDpi).round();
    final wantH = (frame.height / 25.4 * effectiveDpi).round();
    final scale = sourceW <= wantW && sourceH <= wantH
        ? 1.0
        : (wantW / sourceW < wantH / sourceH
              ? wantW / sourceW
              : wantH / sourceH);
    final result = await rasters.prepare(
      _Handle(id),
      plan: RasterPlan(
        width: (sourceW * scale).round(),
        height: (sourceH * scale).round(),
        color: color,
      ),
    );
    return result.fold((r) => r, (failure) => fail('Err: $failure'));
  }

  Future<PdfComposeRequest> requestFor(
    List<({String id, RectMm frame})> items, {
    PageLayoutSpec spec = a4,
    int quality = 85,
    int effectiveDpi = 300,
    ColorSpec color = const ColorSpec(),
    List<PreparedRaster>? images,
  }) async => PdfComposeRequest(
    spec: spec,
    placements: [
      for (var i = 0; i < items.length; i++)
        PlacedCell(
          pageIndex: items[i].frame.left < 0 ? 1 : 0,
          frame: items[i].frame,
          contentIndex: i,
        ),
    ],
    images:
        images ??
        [
          for (final item in items)
            await prepare(
              item.id,
              item.frame,
              effectiveDpi: effectiveDpi,
              color: color,
            ),
        ],
    quality: quality,
    effectiveDpi: effectiveDpi,
    color: color,
  );

  Future<List<int>> compose(Future<PdfComposeRequest> request) async {
    final result = await composer.compose(await request);
    return result.fold((bytes) => bytes, (failure) => fail('Err: $failure'));
  }

  String asLatin1(List<int> bytes) => latin1.decode(bytes, allowInvalid: true);

  group('compose', () {
    test('a single page comes out as a bare, valid PDF', () async {
      final bytes = await compose(
        requestFor([(id: 'a', frame: const RectMm(10, 10, 100, 75))]),
      );
      expect(utf8.decode(bytes.sublist(0, 8)), '%PDF-1.5');
      expect(asLatin1(bytes.sublist(bytes.length - 16)), contains('%%EOF'));
    });

    test('two placements on two pages produce a larger document', () async {
      final one = await compose(
        requestFor([(id: 'a', frame: const RectMm(10, 10, 100, 75))]),
      );
      final two = await compose(
        requestFor([
          (id: 'a', frame: const RectMm(10, 10, 100, 75)),
          // Negative left marks page 2 in the fixture helper.
          (id: 'b', frame: const RectMm(-1, 10, 80, 120)),
        ]),
      );
      expect(two.length, greaterThan(one.length));
    });

    test(
      'no metadata leaks: no /Info, no producer, no names (§15.6)',
      () async {
        final bytes = await compose(
          requestFor([(id: 'a', frame: const RectMm(10, 10, 100, 75))]),
        );
        final text = asLatin1(bytes);
        for (final forbidden in [
          '/Producer',
          '/Author',
          '/Creator',
          '/Title',
          '/Subject',
          '/Keywords',
          '/CreationDate',
          'dokki',
          'vault',
        ]) {
          expect(text, isNot(contains(forbidden)), reason: forbidden);
        }
      },
    );

    test(
      'an encoder failure fails with PdfGenerationFailed naming the page',
      () async {
        final result = await composer.compose(
          await requestFor(
            [
              (id: 'a', frame: const RectMm(10, 10, 100, 75)),
              (id: 'a', frame: const RectMm(-1, 10, 100, 75)),
            ],
            images: [
              await prepare('a', const RectMm(10, 10, 100, 75)),
              const _BrokenRaster(),
            ],
          ),
        );
        final failure = result.fold((_) => null, (f) => f);
        expect(failure, isA<PdfGenerationFailed>());
        expect((failure! as PdfGenerationFailed).pageIndex, 1);
      },
    );

    test('higher quality embeds more bytes', () async {
      final lo = await compose(
        requestFor([
          (id: 'huge', frame: const RectMm(10, 10, 180, 135)),
        ], quality: 40),
      );
      final hi = await compose(
        requestFor([
          (id: 'huge', frame: const RectMm(10, 10, 180, 135)),
        ], quality: 95),
      );
      expect(hi.length, greaterThan(lo.length));
    });

    test('a higher effective dpi embeds more bytes', () async {
      final lo = await compose(
        requestFor([
          (id: 'huge', frame: const RectMm(10, 10, 180, 135)),
        ], effectiveDpi: 150),
      );
      final hi = await compose(
        requestFor([
          (id: 'huge', frame: const RectMm(10, 10, 180, 135)),
        ], effectiveDpi: 600),
      );
      expect(hi.length, greaterThan(lo.length));
    });

    test('grayscale and bw compose and differ from colour', () async {
      RectMm frame(double l) => RectMm(l, 10, 100, 75);
      final colour = await compose(requestFor([(id: 'a', frame: frame(10))]));
      final gray = await compose(
        requestFor([
          (id: 'a', frame: frame(10)),
        ], color: const ColorSpec(grayscale: true)),
      );
      final bw = await compose(
        requestFor([
          (id: 'a', frame: frame(10)),
        ], color: const ColorSpec(bw: true)),
      );
      expect(gray, isNot(equals(colour)));
      expect(bw, isNot(equals(gray)));
    });

    test('landscape A4 produces a wider page box', () async {
      final portrait = await compose(
        requestFor([(id: 'a', frame: const RectMm(10, 10, 100, 75))]),
      );
      final landscape = await compose(
        requestFor(
          [(id: 'a', frame: const RectMm(10, 10, 100, 75))],
          spec: const PageLayoutSpec(
            paper: PaperSize.a4,
            orientation: Orientation.landscape,
          ),
        ),
      );
      // /MediaBox [ 0 0 W H ] is uncompressed in the page object.
      final box = RegExp(r'/MediaBox\s*\[\s*0\s+0\s+([\d.]+)\s+([\d.]+)\s*\]');
      final p = box.firstMatch(asLatin1(portrait))!;
      final l = box.firstMatch(asLatin1(landscape))!;
      expect(double.parse(p[1]!), lessThan(double.parse(p[2]!)));
      expect(double.parse(l[1]!), greaterThan(double.parse(l[2]!)));
    });

    test('cancellation before composing is OperationCancelled', () async {
      final token = CancellationToken()..cancel();
      final result = await composer.compose(
        await requestFor([(id: 'a', frame: const RectMm(10, 10, 100, 75))]),
        cancel: token,
      );
      expect(result.fold((_) => null, (f) => f), isA<OperationCancelled>());
    });

    test(
      'a 100-page document composes (smoke; device suites assert RSS)',
      () async {
        source = _MapSource({
          for (var i = 0; i < 100; i++) 'p$i': jpegBytes(64, 48),
        });
        rasters = DartRasterEngine(source: source);
        final result = await composer.compose(
          PdfComposeRequest(
            spec: a4,
            placements: [
              for (var i = 0; i < 100; i++)
                PlacedCell(
                  pageIndex: i,
                  frame: const RectMm(10, 10, 190, 142),
                  contentIndex: i,
                ),
            ],
            images: [
              for (var i = 0; i < 100; i++)
                await prepare('p$i', const RectMm(10, 10, 190, 142)),
            ],
          ),
        );
        final bytes = result.fold((b) => b, (f) => fail('Err: $f'));
        expect(utf8.decode(bytes.sublist(0, 8)), '%PDF-1.5');
      },
    );
  });
}
