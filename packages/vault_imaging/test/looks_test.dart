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
  'page.magic': 1931928886,
  'card.magic': 1057016437,
  'page.clear': 4024923316,
  'page.grey': 1905924472,
  'page.bw': 957048648,
  'page.bold': 2618054821,
  'page.eco': 991441680,
  'ink.own': 2868810432,
  'ink.black': 3899588363,
  'ink.blue': 3878558170,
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

  test('a faint rule is as dark in a shadow as beside it, and the paper there '
      'is clean', () {
    bool isShaded(int x, int y) => x * 4 + y > 1500;
    bool isRule(int y) => y % 40 == 20 || y % 40 == 21;
    var seed = 7;
    final page = Uint32List(_w * _h);
    for (var i = 0; i < page.length; i++) {
      final (x, y) = (i % _w, i ~/ _w);
      seed = (seed * 1103515245 + 12345) & 0xFFFFFFFF;
      final noise = ((seed >> 16) & 7) + ((seed >> 20) & 7) - 7;
      final light = (isShaded(x, y) ? 84 : 212) * (isRule(y) ? 78 : 100) ~/ 100;
      final v = math.min(255, math.max(0, light + noise));
      page[i] =
          0xFF000000 | (v << 16) | ((v * 98 ~/ 100) << 8) | (v * 90 ~/ 100);
    }
    for (final (id, most) in [('page.magic', 100), ('page.bw', 5)]) {
      final px = Uint32List.fromList(page);
      applyLookToPixels(px, _w, _h, id);
      final rule = [0, 0];
      final rules = [0, 0];
      final spots = [0, 0];
      final paper = [0, 0];
      for (var y = 40; y < _h - 40; y++) {
        for (var x = 20; x < _w - 20; x++) {
          if ((x * 4 + y - 1500).abs() < 80) {
            continue;
          }
          final side = isShaded(x, y) ? 1 : 0;
          final v = (px[y * _w + x] >> 16) & 0xFF;
          if (isRule(y)) {
            rule[side] += 255 - v;
            rules[side]++;
          } else if (y % 40 < 16 || y % 40 > 25) {
            spots[side] += v < 235 ? 1 : 0;
            paper[side]++;
          }
        }
      }
      final lit = rule[0] ~/ rules[0];
      expect(lit, greaterThan(150), reason: id);
      expect(rule[1] ~/ rules[1], closeTo(lit, 12), reason: id);
      expect(spots[0] * 1000, lessThanOrEqualTo(paper[0]), reason: id);
      expect(spots[1] * 1000, lessThanOrEqualTo(paper[1] * most), reason: id);
    }
  });

  test('a faint rule goes on beside bold print', () {
    final page = Uint32List(_w * _h);
    for (var i = 0; i < page.length; i++) {
      final (x, y) = (i % _w, i ~/ _w);
      final v = x >= 100 && x <= 300 && y % 40 >= 2 && y % 40 <= 6
          ? 40
          : (y % 40 == 20 || y % 40 == 21 ? 170 : 215);
      page[i] = 0xFF000000 | (v * 0x010101);
    }
    for (final id in ['page.bw', 'page.magic']) {
      final px = Uint32List.fromList(page);
      applyLookToPixels(px, _w, _h, id);
      var beside = 0;
      var alone = 0;
      for (var x = 150; x < 250; x++) {
        beside += 255 - ((px[260 * _w + x] >> 16) & 0xFF);
        alone += 255 - ((px[260 * _w + x + 200] >> 16) & 0xFF);
      }
      expect(alone, greaterThan(12000), reason: id);
      expect(beside * 10, greaterThan(alone * 9), reason: id);
    }
  });

  test('a page in poor light is saved as clean as its preview shows it', () {
    const times = 3;
    const bw = _w * times;
    const bh = _h * times;
    bool isLine(int x, int y) =>
        x >= 60 && x <= 450 && y % 40 >= 20 && y % 40 <= 23 && x ~/ 9 % 5 != 0;
    var seed = 11;
    final full = Uint32List(bw * bh);
    for (var i = 0; i < full.length; i++) {
      final (x, y) = (i % bw ~/ times, i ~/ bw ~/ times);
      seed = (seed * 1103515245 + 12345) & 0xFFFFFFFF;
      final noise =
          ((seed >> 16) & 15) + ((seed >> 20) & 15) + ((seed >> 24) & 15) - 22;
      final light = (x * 2 + y > 830 ? 92 : 170) * (isLine(x, y) ? 45 : 100);
      final v = math.min(255, math.max(0, light ~/ 100 + noise));
      full[i] = 0xFF000000 | (v * 0x010101);
    }
    final small = Uint32List(_w * _h);
    for (var i = 0; i < small.length; i++) {
      var sum = 0;
      for (var y = 0; y < times; y++) {
        for (var x = 0; x < times; x++) {
          final at = (i ~/ _w * times + y) * bw + i % _w * times + x;
          sum += full[at] & 0xFF;
        }
      }
      small[i] = 0xFF000000 | (sum ~/ (times * times) * 0x010101);
    }
    for (final id in ['page.magic', 'page.grey', 'page.bw', 'ink.black']) {
      final saved = Uint32List.fromList(full);
      final shown = Uint32List.fromList(small);
      applyLookToPixels(saved, bw, bh, id);
      applyLookToPixels(shown, _w, _h, id);
      final grey = [0, 0];
      var paper = 0;
      var ink = 0;
      var print = 0;
      for (var y = 24; y < _h - 24; y++) {
        for (var x = 24; x < _w - 24; x++) {
          if ((x * 2 + y - 830).abs() < 40) {
            continue;
          }
          final c = (saved[(y * times + 1) * bw + x * times + 1] >> 16) & 0xFF;
          if (isLine(x, y)) {
            print++;
            ink += c < 128 ? 1 : 0;
          } else if (y % 40 < 14 || y % 40 > 29) {
            paper++;
            grey[0] += c < 235 ? 1 : 0;
            grey[1] += ((shown[y * _w + x] >> 16) & 0xFF) < 235 ? 1 : 0;
          }
        }
      }
      expect(grey[0] * 200, lessThanOrEqualTo(paper), reason: '$id saved');
      expect(grey[1] * 200, lessThanOrEqualTo(paper), reason: '$id shown');
      expect(ink * 10, greaterThanOrEqualTo(print * 9), reason: '$id print');
    }
  });

  test('a pale field stays as even as it was printed', () {
    bool isField(int i, int edge) =>
        i % _w >= 40 + edge &&
        i % _w <= 470 - edge &&
        i ~/ _w % 160 >= 60 + edge &&
        i ~/ _w % 160 <= 140 - edge;
    final page = Uint32List(_w * _h);
    for (var i = 0; i < page.length; i++) {
      page[i] = 0xFF000000 | ((isField(i, 0) ? 188 : 220) * 0x010101);
    }
    for (final id in ['page.magic', 'page.grey', 'page.bw', 'page.clear']) {
      final px = Uint32List.fromList(page);
      applyLookToPixels(px, _w, _h, id);
      final inside = [
        for (var i = 0; i < px.length; i++)
          if (isField(i, 12)) (px[i] >> 16) & 0xFF,
      ]..sort();
      expect(inside.last - inside.first, lessThanOrEqualTo(12), reason: id);
    }
  });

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
