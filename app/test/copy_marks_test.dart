/// The marks on a copy as pixels (2026-12-28): what is drawn into the file
/// that leaves, by the code that also draws them on the screen.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dokki/bootstrap/mark_painter.dart';
import 'package:dokki/core_ui/copy_marks.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';
import 'support/fonts.dart';

/// A picture's pixels, not multiplied by their opacity.
typedef Pixels = ({Uint8List rgba, int width, int height});

void main() {
  setUpAll(loadDokkiFonts);

  Future<Pixels> decode(List<int> png) async {
    final codec = await ui.instantiateImageCodec(Uint8List.fromList(png));
    final image = (await codec.getNextFrame()).image;
    final raw = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    final size = (width: image.width, height: image.height);
    image.dispose();
    codec.dispose();
    return (
      rgba: raw!.buffer.asUint8List(),
      width: size.width,
      height: size.height,
    );
  }

  Future<Uint8List> png(
    int width,
    int height,
    void Function(Canvas canvas) paint,
  ) async {
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder));
    final image = await recorder.endRecording().toImage(width, height);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return bytes!.buffer.asUint8List();
  }

  /// Blue ink on white paper, 300 x 200, with the stroke from 100 to 200
  /// across and from 80 to 120 down.
  Future<Uint8List> signature() => png(300, 200, (canvas) {
    canvas
      ..drawColor(const Color(0xFFFFFFFF), BlendMode.src)
      ..drawRect(
        const Rect.fromLTRB(100, 80, 200, 120),
        Paint()..color = const Color(0xFF1034A6),
      );
  });

  CopyMarkPainter painter([Future<Uint8List> Function()? ink]) =>
      CopyMarkPainter(ink: (_) async => Ok(await (ink ?? signature)()));

  /// The share of pixels in [area] (shares of the picture) that are more
  /// than a trace.
  double drawn(Pixels px, [Rect area = const Rect.fromLTRB(0, 0, 1, 1)]) {
    var some = 0;
    var all = 0;
    for (
      var y = (area.top * px.height).floor();
      y < (area.bottom * px.height).floor();
      y++
    ) {
      for (
        var x = (area.left * px.width).floor();
        x < (area.right * px.width).floor();
        x++
      ) {
        all++;
        if (px.rgba[(y * px.width + x) * 4 + 3] > 20) {
          some++;
        }
      }
    }
    return some / all;
  }

  group('the ink of a signature', () {
    testWidgets('is cut to the strokes, and the paper around them is '
        'see-through', (tester) async {
      final px = await tester.runAsync(() async {
        final ink = await InkPicture.decode(await signature());
        final image = ink!.image;
        expect(ink.aspect, closeTo(104 / 44, 0.05));
        final raw = await image.toByteData();
        final size = (width: image.width, height: image.height);
        ink.dispose();
        return (
          rgba: raw!.buffer.asUint8List(),
          width: size.width,
          height: size.height,
        );
      });
      final at = (px!.height ~/ 2 * px.width + px.width ~/ 2) * 4;
      // Laid on white it is the blue it was.
      final white = 255 - px.rgba[at + 3];
      expect(px.rgba[at] + white, closeTo(0x10, 2));
      expect(px.rgba[at + 1] + white, closeTo(0x34, 2));
      expect(px.rgba[at + 2] + white, closeTo(0xA6, 2));
      expect(px.rgba[3], 0, reason: 'the corner is paper');
    });

    testWidgets('of a blank page, or of no picture, is none', (tester) async {
      await tester.runAsync(() async {
        final blank = await png(60, 40, (canvas) {
          canvas.drawColor(const Color(0xFFFFFFFF), BlendMode.src);
        });
        expect(await InkPicture.decode(blank), isNull);
        final clear = await png(60, 40, (_) {});
        expect(await InkPicture.decode(clear), isNull);
        // What a JPEG leaves around a stroke is no stroke.
        final faint = await png(60, 40, (canvas) {
          canvas.drawColor(const Color(0xFFF6F6F6), BlendMode.src);
        });
        expect(await InkPicture.decode(faint), isNull);
        expect(await InkPicture.decode(Uint8List.fromList([1, 2, 3])), isNull);
      });
    });
  });

  testWidgets('a bar is solid black over the whole of its place', (
    tester,
  ) async {
    const area = RectN(0.1, 0.2, 0.5, 0.25);
    final patch = unwrap(
      await painter().paint(const [CoverMark(area)], width: 1000, height: 1400),
    ).single;
    expect(patch.png, isNull);
    expect(patch.area, area);
    expect(patch.color, 0xFF000000);
  });

  testWidgets('a signature is where the screen has it, with its words '
      'under it', (tester) async {
    const mark = StampMark(
      left: 0.6,
      top: 0.7,
      width: 0.25,
      signature: 'v',
      lines: ['Self attested', '01-01-2026'],
    );
    await tester.runAsync(() async {
      final patch = unwrap(
        await painter().paint([mark], width: 1000, height: 1400),
      ).single;
      final ink = await InkPicture.decode(await signature());
      final art = StampArt(lines: mark.lines, ink: ink);
      final box = art.boxOf(mark, const Size(1000, 1400));
      expect(box.left, 600);
      expect(box.top, closeTo(980, 1e-6));
      expect(box.width, 250);
      // The same place, out to whole pixels.
      expect(patch.area.left * 1000, box.left);
      expect(patch.area.top * 1400, closeTo(box.top, 1.001));
      expect(patch.area.right * 1000, box.right);
      expect(patch.area.bottom * 1400, closeTo(box.bottom, 1));
      final px = await decode(patch.png!);
      expect(px.width, 250);

      // The signature on top, blue; the words below, nearly black.
      Color at(double x, double y) {
        final i =
            ((y * px.height).floor() * px.width + (x * px.width).floor()) * 4;
        return Color.fromARGB(
          px.rgba[i + 3],
          px.rgba[i],
          px.rgba[i + 1],
          px.rgba[i + 2],
        );
      }

      final middle = at(0.5, 0.25);
      expect(middle.b, greaterThan(middle.r + 0.2));
      final signed = 100 / ink!.aspect / (art.ratio * 100);
      // All of its box but the soft edge around the stroke.
      expect(drawn(px, Rect.fromLTRB(0, 0, 1, signed)), greaterThan(0.85));
      expect(
        drawn(px, Rect.fromLTRB(0, signed + 0.05, 1, 1)),
        inInclusiveRange(0.05, 0.5),
      );
      art.dispose();
      ink.dispose();
    });
  });

  testWidgets('no copy says it is signed when there is no signature on it', (
    tester,
  ) async {
    const mark = StampMark(
      left: 0.6,
      top: 0.7,
      width: 0.25,
      signature: 'v',
      lines: ['Self attested'],
    );
    await tester.runAsync(() async {
      final blank = await painter(
        () => png(60, 40, (canvas) {
          canvas.drawColor(const Color(0xFFFFFFFF), BlendMode.src);
        }),
      ).paint([mark], width: 1000, height: 1400);
      expect(blank, isA<Err<List<RasterPatch>, VaultFailure>>());
      final gone = await CopyMarkPainter(
        ink: (_) async => const Err(MissingVersion('v')),
      ).paint([mark], width: 1000, height: 1400);
      expect(gone.errOrNull, isA<MissingVersion>());
    });
  });

  testWidgets('what a copy is for goes all over it, faint enough to read '
      'through', (tester) async {
    await tester.runAsync(() async {
      for (final (width, height) in [(2480, 3508), (1721, 540)]) {
        final patch = unwrap(
          await painter().paint(
            const [AcrossMark('Only for KYC · 01-01-2026')],
            width: width,
            height: height,
          ),
        ).single;
        expect(patch.area, const RectN(0, 0, 1, 1));
        final px = await decode(patch.png!);
        // Small, and stretched: it is only a tint.
        expect(math.max(px.width, px.height), lessThanOrEqualTo(1600));
        expect(px.width / px.height, closeTo(width / height, 0.01));
        // Nowhere on the copy can a piece be cut out without it.
        for (var i = 0; i < 9; i++) {
          final piece = Rect.fromLTWH(i % 3 / 3, i ~/ 3 / 3, 1 / 3, 1 / 3);
          expect(drawn(px, piece), greaterThan(0.01), reason: '$piece');
        }
        var darkest = 0;
        for (var i = 3; i < px.rgba.length; i += 4) {
          darkest = math.max(darkest, px.rgba[i]);
        }
        expect(darkest, inInclusiveRange(40, 80));
      }
    });
  });

  testWidgets('the name and the date stand on a white strip at the foot of '
      'the photo, or above the signature under it', (tester) async {
    await tester.runAsync(() async {
      for (final foot in [1.0, 0.75]) {
        final patch = unwrap(
          await painter().paint(
            [
              StripMark(const ['KEYA SHARMA', '01-01-2026'], foot: foot),
            ],
            width: 413,
            height: 531,
          ),
        ).single;
        expect(patch.area.left, 0);
        expect(patch.area.right, 1);
        expect(patch.area.bottom, closeTo(foot, 0.003));
        final high = patch.area.bottom - patch.area.top;
        // Enough to read, and not over the chin.
        expect(high, inInclusiveRange(0.12, 0.25));
        final px = await decode(patch.png!);
        expect(drawn(px), greaterThan(0.97));
        var dark = 0;
        for (var i = 0; i < px.rgba.length; i += 4) {
          dark += px.rgba[i] < 100 ? 1 : 0;
        }
        expect(dark / (px.rgba.length / 4), inInclusiveRange(0.05, 0.4));
      }
    });
  });

  testWidgets('a long name gets smaller, not cut', (tester) async {
    final short = StripArt(const ['KEYA', '01-01-2026']);
    final long = StripArt(const [
      'VENKATANARASIMHARAJUVARIPETA SUBRAHMANYAM',
      '01-01-2026',
    ]);
    expect(long.ratio, lessThan(short.ratio));
    short.dispose();
    long.dispose();
  });

  testWidgets('marks with nothing on them leave nothing', (tester) async {
    await tester.runAsync(() async {
      final patches = unwrap(
        await painter().paint(
          const [
            StampMark(left: 0.5, top: 0.5, width: 0.2, lines: [' ']),
            StripMark(['', ' ']),
          ],
          width: 1000,
          height: 1000,
        ),
      );
      expect(patches, isEmpty);
    });
  });

  testWidgets('the marks come out in the order they were given: a bar never '
      'covers the signature', (tester) async {
    await tester.runAsync(() async {
      final patches = unwrap(
        await painter().paint(
          const [
            CoverMark(RectN(0, 0.6, 1, 0.8)),
            StampMark(left: 0.6, top: 0.7, width: 0.25, signature: 'v'),
          ],
          width: 1000,
          height: 1400,
        ),
      );
      expect(patches.first.png, isNull);
      expect(patches.last.png, isNotNull);
    });
  });
}
