/// The eraser (`EraseOp`) on a drawn page with dirt on it. The same page and
/// the same checksums stand in `EraserTest.kt` of platform_android: a
/// version evicted on the phone may be made again by either side (§10.3).
/// What the eraser does to a page is asked there; this is about the twin.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_imaging/src/dart_processor/eraser.dart';

const _w = 512;
const _h = 640;

bool _isPrint(int x, int y) =>
    x >= 120 &&
    x <= 461 &&
    y >= 160 &&
    y <= 609 &&
    y % 32 < 12 &&
    (x ~/ 7 + y ~/ 32 * 3) % 4 != 0 &&
    (x + y) % 5 != 0;

bool _inThumb(int x, int y) => x * x + (y - 420) * (y - 420) * 4 < 90 * 90;

bool _inStain(int x, int y) =>
    (x - 300) * (x - 300) + (y - 300) * (y - 300) < 46 * 46;

bool _inScribble(int x, int y) =>
    x >= 330 && x <= 470 && (y - 620 - (x % 40 - 20) ~/ 4).abs() <= 2;

/// Warm white paper, less and less light to the right, a blue band across
/// the top and lines of print; a thumb over the left edge, a brown stain on
/// the print and a stroke of the pen.
Uint32List _sheet() {
  final px = Uint32List(_w * _h);
  for (var y = 0; y < _h; y++) {
    for (var x = 0; x < _w; x++) {
      var (r, g, b) = (236, 228, 206);
      if (y >= 80 && y <= 119) {
        (r, g, b) = (60, 90, 170);
      }
      if (_isPrint(x, y)) {
        (r, g, b) = (52, 50, 58);
      }
      if (_inStain(x, y)) {
        (r, g, b) = (r * 7 ~/ 10, g * 6 ~/ 10, b ~/ 2);
      }
      if (_inThumb(x, y)) {
        (r, g, b) = (205 - (x + y) % 9, 150 - x ~/ 2, 120);
      }
      if (_inScribble(x, y)) {
        (r, g, b) = (30, 60, 190);
      }
      final light = 256 - x * 50 ~/ _w;
      final noise = (x * 7919 + y * 104729) % 7 - 3;
      int level(int c) => math.min(255, math.max(0, c * light ~/ 256 + noise));
      px[y * _w + x] =
          0xFF000000 | (level(r) << 16) | (level(g) << 8) | level(b);
    }
  }
  return px;
}

int _checksum(Uint32List px) {
  var sum = 17;
  for (final c in px) {
    sum = (sum * 31 + c) & 0xFFFFFFFF;
  }
  return sum;
}

BrushStroke _stroke(bool keep, double radius, List<double> points) =>
    BrushStroke(keep: keep, radius: radius, points: points);

void main() {
  final sheet = _sheet();
  final overThumb = _stroke(false, 0.09, [0.02, 0.58, 0.08, 0.66, 0.03, 0.74]);
  final overScribble = _stroke(false, 0.02, [0.63, 0.97, 0.94, 0.97]);
  final overEdge = _stroke(false, 0.025, [0.35, 0.186, 0.65, 0.186]);
  final onStain = _stroke(true, 0.07, [
    0.54, 0.43, 0.63, 0.43, 0.63, 0.5, 0.54, 0.5, //
  ]);

  for (final (name, strokes, sum) in [
    ('all of it', [overThumb, overScribble, overEdge], 615121575),
    ('only the stain', [onStain], 881807620),
    (
      'both, and past the rim',
      [
        overThumb,
        onStain,
        overEdge,
        _stroke(true, 0.03, [1.02, -0.01]),
      ],
      564569700,
    ),
  ]) {
    test('$name: the pixels the phone gives', () {
      final px = Uint32List.fromList(sheet);
      wipePixels(px, _w, _h, strokes);
      expect(_checksum(px), sum);
    });
  }

  test('an image comes back in its size, whatever its channels', () {
    for (final channels in [3, 4]) {
      final image = img.Image(width: 60, height: 40, numChannels: channels);
      for (final p in image) {
        p.setRgba(210, 200, 170, 255);
      }
      for (var x = 20; x < 40; x++) {
        image.setPixelRgba(x, 20, 20, 20, 90, 255);
      }
      final out = erase(image, [
        _stroke(false, 0.05, [0.3, 0.5, 0.7, 0.5]),
      ]);
      expect((out.width, out.height), (60, 40));
      for (var x = 18; x < 42; x++) {
        final p = out.getPixel(x, 20);
        expect((p.r, p.g, p.b, p.a), (210, 200, 170, 255), reason: '$x');
      }
    }
  });

  test('strokes that meet nothing do nothing, and tiny pictures are no '
      'trouble', () {
    final px = Uint32List.fromList(sheet);
    wipePixels(px, _w, _h, const []);
    wipePixels(px, _w, _h, [
      _stroke(false, 0.05, []),
      _stroke(true, 0.05, [-0.4, 0.5]),
    ]);
    expect(px, sheet);
    for (final (w, h) in [(1, 1), (3, 2), (1, 400), (40, 40), (300, 200)]) {
      // A dark page stays what it is for the brush that keeps the writing.
      for (final (keep, color, after) in [
        (false, 0xFF7F1020, 0xFFFFFFFF),
        (true, 0xFFD8CBA8, 0xFFFFFFFF),
        (true, 0xFF7F1020, 0xFF7F1020),
      ]) {
        final px = Uint32List(w * h)..fillRange(0, w * h, color);
        wipePixels(px, w, h, [
          _stroke(keep, 2, [0, 0, 1, 1]),
        ]);
        expect(px.toSet(), {after}, reason: '$w × $h');
      }
    }
  });
}
