/// What the reference raster engine draws on a picture as it leaves, and
/// how it puts several on one sheet. The phone does the same in Kotlin
/// (`Patch`, `NativeImaging.prepareSheet`); PatchesTest.kt has the same
/// cases for where an area falls on the pixels.
library;

import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_imaging/vault_imaging.dart';

void main() {
  final red = _plain(100, 80, 200, 0, 0);
  final green = _plain(60, 120, 0, 160, 0);
  final engine = DartRasterEngine(
    source: _Pictures({
      'red': red,
      'green': green,
      'clear': _seeThrough(40, 40),
    }),
  );

  Future<img.Image> out(
    Future<Result<PreparedRaster, VaultFailure>> made,
  ) async {
    final raster = (await made).okOrNull!;
    // PNG: what is checked here is the pixels, not a JPEG of them.
    final encoded = await raster.encode(OutputFormat.png, 100);
    return img.decodePng(Uint8List.fromList(encoded.bytes))!;
  }

  (int, int, int) at(img.Image image, int x, int y) {
    final p = image.getPixel(x, y);
    return (p.r.toInt(), p.g.toInt(), p.b.toInt());
  }

  group('an area on the pixels', () {
    test('a bar reaches out to whole pixels', () {
      // 10.4 .. 29.6 across, 5.2 .. 9.9 down.
      expect(pixelsOf(const RectN(0.104, 0.052, 0.296, 0.099), 100, 100), (
        left: 10,
        top: 5,
        right: 30,
        bottom: 10,
      ));
    });

    test('a bar that ends on a pixel ends there', () {
      expect(pixelsOf(const RectN(0.25, 0.5, 0.75, 1), 100, 100), (
        left: 25,
        top: 50,
        right: 75,
        bottom: 100,
      ));
    });

    test('the thinnest bar is a pixel, at the far edge too', () {
      expect(pixelsOf(const RectN(0.9999, 0.9999, 1, 1), 10, 10), (
        left: 9,
        top: 9,
        right: 10,
        bottom: 10,
      ));
    });
  });

  group('marks', () {
    test('a bar hides everything under it and nothing beside it', () async {
      final image = await out(
        engine.prepare(
          const _Handle('red'),
          plan: const RasterPlan(
            patches: [
              RasterPatch.filled(RectN(0.1, 0.25, 0.5, 0.5), 0xFF000000),
            ],
          ),
        ),
      );
      for (var y = 0; y < 80; y++) {
        for (var x = 0; x < 100; x++) {
          final under = x >= 10 && x < 50 && y >= 20 && y < 40;
          expect(at(image, x, y), under ? (0, 0, 0) : (200, 0, 0));
        }
      }
    });

    test('a drawing is stretched over its area and see-through where it '
        'is', () async {
      // Blue on the left half, nothing on the right.
      final drawing = img.Image(width: 2, height: 1, numChannels: 4)
        ..setPixelRgba(0, 0, 0, 0, 255, 255)
        ..setPixelRgba(1, 0, 0, 0, 0, 0);
      final image = await out(
        engine.prepare(
          const _Handle('red'),
          plan: RasterPlan(
            patches: [
              RasterPatch.drawn(
                const RectN(0.5, 0.5, 0.9, 1),
                img.encodePng(drawing),
              ),
            ],
          ),
        ),
      );
      expect(at(image, 52, 60), (0, 0, 255));
      expect(at(image, 88, 60), (200, 0, 0));
      expect(at(image, 40, 60), (200, 0, 0));
      expect(at(image, 60, 30), (200, 0, 0));
    });

    test('are laid in their order, after size and colour', () async {
      final image = await out(
        engine.prepare(
          const _Handle('red'),
          plan: const RasterPlan(
            width: 50,
            color: ColorSpec(grayscale: true),
            patches: [
              RasterPatch.filled(RectN(0, 0, 0.5, 1), 0xFF0000FF),
              RasterPatch.filled(RectN(0, 0, 0.25, 1), 0xFFFFFF00),
            ],
          ),
        ),
      );
      expect((image.width, image.height), (50, 40));
      expect(at(image, 5, 20), (255, 255, 0));
      expect(at(image, 20, 20), (0, 0, 255));
      final (r, g, b) = at(image, 40, 20);
      expect(r, g);
      expect(g, b);
    });

    test('on a see-through picture lie on white', () async {
      final image = await out(
        engine.prepare(
          const _Handle('clear'),
          plan: const RasterPlan(
            patches: [RasterPatch.filled(RectN(0, 0, 0.5, 0.5), 0xFF000000)],
          ),
        ),
      );
      expect(at(image, 5, 5), (0, 0, 0));
      expect(at(image, 30, 30), (255, 255, 255));
    });
  });

  group('a sheet', () {
    test('holds each picture whole in its place, on white', () async {
      final image = await out(
        engine.prepareSheet(
          const [_Handle('red'), _Handle('green')],
          plan: const SheetPlan(
            width: 220,
            height: 150,
            cells: [
              SheetPlanCell(left: 0, top: 0, right: 100, bottom: 100),
              SheetPlanCell(left: 120, top: 0, right: 220, bottom: 100),
            ],
          ),
        ),
      );
      expect((image.width, image.height), (220, 150));
      // 100 × 80 in 100 × 100: white above and below.
      expect(at(image, 50, 4), (255, 255, 255));
      expect(at(image, 50, 50), (200, 0, 0));
      expect(at(image, 50, 96), (255, 255, 255));
      // 60 × 120 in 100 × 100: 50 wide, in the middle.
      expect(at(image, 125, 50), (255, 255, 255));
      expect(at(image, 170, 50), (0, 160, 0));
      expect(at(image, 215, 50), (255, 255, 255));
      // Between them and below.
      expect(at(image, 110, 50), (255, 255, 255));
      expect(at(image, 50, 140), (255, 255, 255));
    });

    test('cuts a picture to its place when that is asked for', () async {
      final image = await out(
        engine.prepareSheet(
          const [_Handle('green')],
          plan: const SheetPlan(
            width: 100,
            height: 100,
            cells: [
              SheetPlanCell(
                left: 0,
                top: 0,
                right: 100,
                bottom: 60,
                fit: FitMode.cover,
              ),
            ],
          ),
        ),
      );
      expect(at(image, 1, 1), (0, 160, 0));
      expect(at(image, 98, 58), (0, 160, 0));
      expect(at(image, 50, 61), (255, 255, 255));
    });

    test('carries marks over all of it', () async {
      final image = await out(
        engine.prepareSheet(
          const [_Handle('red')],
          plan: const SheetPlan(
            width: 100,
            height: 160,
            cells: [SheetPlanCell(left: 0, top: 0, right: 100, bottom: 80)],
            patches: [RasterPatch.filled(RectN(0, 0.25, 1, 0.75), 0xFF0000FF)],
          ),
        ),
      );
      expect(at(image, 50, 20), (200, 0, 0));
      expect(at(image, 50, 60), (0, 0, 255));
      expect(at(image, 50, 110), (0, 0, 255));
      expect(at(image, 50, 140), (255, 255, 255));
    });
  });
}

Uint8List _plain(int width, int height, int r, int g, int b) => img.encodePng(
  img.Image(width: width, height: height)..clear(img.ColorRgb8(r, g, b)),
);

Uint8List _seeThrough(int width, int height) => img.encodePng(
  img.Image(width: width, height: height, numChannels: 4)
    ..clear(img.ColorRgba8(0, 0, 0, 0)),
);

final class _Handle implements BlobHandle {
  const _Handle(this.token);

  @override
  final String token;

  @override
  int? get plaintextSize => null;
}

final class _Pictures implements BlobPlaintextSource {
  const _Pictures(this.bytes);

  final Map<String, Uint8List> bytes;

  @override
  Stream<List<int>> openPlaintext(BlobHandle handle) =>
      Stream.value(bytes[handle.token]!);
}
