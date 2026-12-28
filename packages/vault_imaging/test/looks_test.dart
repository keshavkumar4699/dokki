/// The looks (`FilterOp('page.…')` and the others) on a drawn page. The same
/// page and the same checksums stand in `LooksTest.kt` of platform_android: a
/// version evicted on the phone may be made again by either side (§10.3).
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:test/test.dart';
import 'package:vault_imaging/src/dart_processor/looks.dart';

const _w = 512;
const _h = 640;

bool _isPrint(int x, int y) =>
    x >= 50 &&
    x <= 461 &&
    y >= 60 &&
    y <= 379 &&
    y % 32 < 12 &&
    (x ~/ 7 + y ~/ 32 * 3) % 4 != 0 &&
    (x + y) % 5 != 0;

bool _isPhoto(int x, int y) => x >= 330 && x <= 449 && y >= 440 && y <= 589;

/// Warm white paper, less and less light to the right, a shadow over the
/// lower left corner: lines of print, a red stamp's ring, a photo.
Uint32List _sheet() {
  final px = Uint32List(_w * _h);
  for (var y = 0; y < _h; y++) {
    for (var x = 0; x < _w; x++) {
      var (r, g, b) = (236, 228, 206);
      if (_isPrint(x, y)) {
        (r, g, b) = (52, 50, 58);
      }
      final d = (x - 130) * (x - 130) + (y - 520) * (y - 520);
      if (d >= 3000 && d <= 4200) {
        (r, g, b) = (190, 40, 60);
      }
      if (_isPhoto(x, y)) {
        r = 200 - (y - 440) ~/ 2 + (x - 330) ~/ 4;
        g = 130 - (y - 440) ~/ 3 + (x * y) % 9;
        b = 90 + (x - 330) ~/ 3;
      }
      var light = 256 - x * 50 ~/ _w;
      if (y * 2 > x * 3 + 700) {
        light = light * 5 ~/ 9;
      }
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

/// The same numbers as in `LooksTest.kt`; one that changes breaks every
/// recipe saved with that look.
const _sums = {
  'page.magic': 3036561243,
  'card.magic': 2345671604,
  'page.clear': 2319080647,
  'page.grey': 3920847738,
  'page.bw': 626738023,
  'page.bold': 3230875381,
  'page.eco': 2372322853,
  'ink.own': 4143507924,
  'ink.black': 325770664,
  'ink.blue': 3462632959,
  'photo.auto': 184998831,
};

void main() {
  final sheet = _sheet();

  for (final MapEntry(key: id, value: sum) in _sums.entries) {
    test('$id gives the pixels the phone gives', () {
      final px = Uint32List.fromList(sheet);
      expect(applyLookToPixels(px, _w, _h, id), isTrue);
      expect(_checksum(px), sum);
    });
  }

  test('an image comes back in its size, whatever its channels', () {
    for (final channels in [3, 4]) {
      final image = img.Image(width: 60, height: 40, numChannels: channels);
      for (final p in image) {
        p.setRgba(210, 200, 170, 255);
      }
      final out = applyLook(image, 'page.magic')!;
      expect((out.width, out.height), (60, 40));
      final p = out.getPixel(30, 20);
      expect((p.r, p.g, p.b, p.a), (255, 255, 255, 255));
    }
  });

  test('tiny pictures are no trouble', () {
    for (final id in _sums.keys) {
      for (final (w, h) in [(1, 1), (3, 2), (1, 400), (40, 40)]) {
        final px = Uint32List(w * h)..fillRange(0, w * h, 0xFF7F1020);
        expect(applyLookToPixels(px, w, h, id), isTrue);
        expect(px.every((c) => c >> 24 == 0xFF), isTrue, reason: '$id $w × $h');
      }
    }
  });

  test('an unknown look is refused', () {
    expect(applyLookToPixels(Uint32List(4), 2, 2, 'page.sparkle'), isFalse);
    expect(applyLook(img.Image(width: 2, height: 2), 'page.sparkle'), isNull);
  });
}
