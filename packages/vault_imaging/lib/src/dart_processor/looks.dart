/// The looks a photographed page, a card, ink on paper or a photo can be
/// given (`FilterOp('page.…')`, `'card.…'`, `'ink.…'`, `'photo.…'`): the same
/// integer arithmetic as Kotlin `Looks`, line for line, so that a version
/// evicted on one side can be made again on the other (§10.3).
///
/// Those for paper start from the page's own light: how bright it is at
/// every place. A shadow, a lamp on one side or a yellow bulb is then a
/// matter of dividing by it. What is not paper (a portrait on a certificate,
/// a dark band, a stamp) has no say in it, so it keeps its own tones instead
/// of being bleached.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// The look [id] on [image]; null when there is no such look.
img.Image? applyLook(img.Image image, String id) {
  final w = image.width;
  final h = image.height;
  final px = Uint32List(w * h);
  var i = 0;
  for (final p in image) {
    px[i++] =
        (p.a.toInt() << 24) |
        (p.r.toInt() << 16) |
        (p.g.toInt() << 8) |
        p.b.toInt();
  }
  if (!applyLookToPixels(px, w, h, id)) {
    return null;
  }
  final out = img.Image(width: w, height: h, numChannels: 4);
  i = 0;
  for (final p in out) {
    final c = px[i++];
    p.setRgba((c >> 16) & 0xFF, (c >> 8) & 0xFF, c & 0xFF, c >> 24);
  }
  return out;
}

/// The look [id] on the ARGB pixels [px], in place; false when there is no
/// such look.
bool applyLookToPixels(Uint32List px, int w, int h, String id) {
  switch (id) {
    case 'page.magic':
      _magic(px, w, h, card: false);
    case 'card.magic':
      _magic(px, w, h, card: true);
    case 'page.clear':
      _clear(px, w, h);
    case 'page.grey':
      _grey(px, w, h);
    case 'page.bw':
      _print(px, w, h, cut: 140, soft: 24);
    case 'page.bold':
      _print(px, w, h, cut: 190, soft: 24);
    case 'page.eco':
      _eco(px, w, h);
    case 'ink.own':
      _ink(px, w, h, null);
    case 'ink.black':
      _ink(px, w, h, 0x101014);
    case 'ink.blue':
      _ink(px, w, h, 0x12309A);
    case 'photo.auto':
      _auto(px);
    default:
      return false;
  }
  return true;
}

// ── The page's light ──────────────────────────────────────────────────────

/// The paper's colour over the page, a value for every [cell] × [cell] px.
final class _Light {
  _Light(this.cell, this.gw, this.gh)
    : r = Int32List(gw * gh),
      g = Int32List(gw * gh),
      b = Int32List(gw * gh),
      picture = Int32List(gw * gh);

  final int cell;
  final int gw;
  final int gh;
  final Int32List r;
  final Int32List g;
  final Int32List b;

  /// Where there is a picture on the page, 0 to 255.
  final Int32List picture;

  /// The colour most of the paper has, and how bright that is.
  int pageR = 255;
  int pageG = 255;
  int pageB = 255;
  int get page => _lum(pageR, pageG, pageB);
}

_Light _lightOf(Uint32List px, int w, int h) {
  final cell = math.max(1, (math.min(w, h) + _cells ~/ 2) ~/ _cells);
  final gw = (w + cell - 1) ~/ cell;
  final gh = (h + cell - 1) ~/ cell;
  final n = gw * gh;
  final light = _Light(cell, gw, gh);
  final squares = _brightest(px, w, h, light);
  // Paper closes over what is narrower than this: letters, lines.
  for (final map in [light.r, light.g, light.b]) {
    _slide(map, gw, gh, _reach, up: true);
    _slide(map, gw, gh, _reach, up: false);
  }
  final l = Int32List(n);
  for (var i = 0; i < n; i++) {
    l[i] = _lum(light.r[i], light.g[i], light.b[i]);
  }
  final bright = _percentile(l, 80);
  var sr = 0;
  var sg = 0;
  var sb = 0;
  var count = 0;
  for (var i = 0; i < n; i++) {
    if (l[i] * 8 >= bright * 7) {
      sr += light.r[i];
      sg += light.g[i];
      sb += light.b[i];
      count++;
    }
  }
  count = math.max(1, count);
  light
    ..pageR = math.max(1, sr ~/ count)
    ..pageG = math.max(1, sg ~/ count)
    ..pageB = math.max(1, sb ~/ count);
  final paper = _paper(light, l);
  _bridge(light, paper);
  for (final map in [light.r, light.g, light.b]) {
    _smooth(map, gw, gh);
    _smooth(map, gw, gh);
  }
  _settle(light, squares);
  _blur(light.picture, gw, gh);
  _blur(light.picture, gw, gh);
  return light;
}

/// Brings the light down to what the paper shows on average. It was read off
/// the brightest spots, and noise makes some of them brighter than the paper
/// is: the less light there was, the more. Left like that, a shadow would
/// come out a little grey, with specks.
void _settle(_Light light, Uint32List squares) {
  final gw = light.gw;
  final gh = light.gh;
  final n = gw * gh;
  final each = squares.length ~/ n;
  final count = Int32List(n);
  final maps = [light.r, light.g, light.b];
  final sums = [Int32List(n), Int32List(n), Int32List(n)];
  for (var i = 0; i < n; i++) {
    if (light.picture[i] != 0) {
      continue;
    }
    final least = math.max(
      1,
      _lum(light.r[i], light.g[i], light.b[i]) * _plain ~/ 100,
    );
    for (var k = i * each; k < (i + 1) * each; k++) {
      final c = squares[k];
      if (_lumOf(c) < least) {
        continue;
      }
      sums[0][i] += c >> 16;
      sums[1][i] += (c >> 8) & 0xFF;
      sums[2][i] += c & 0xFF;
      count[i]++;
    }
  }
  for (var m = 0; m < 3; m++) {
    final map = maps[m];
    final own = Int32List(n);
    for (var i = 0; i < n; i++) {
      own[i] = map[i] * count[i];
    }
    for (var round = 0; round < 2; round++) {
      _gather(sums[m], gw, gh);
      _gather(own, gw, gh);
    }
    for (var i = 0; i < n; i++) {
      if (own[i] == 0) {
        continue;
      }
      final share = math.max(
        _lowest,
        math.min(256, sums[m][i] * 256 ~/ own[i]),
      );
      map[i] = math.max(1, (map[i] * share + 128) >> 8);
    }
  }
}

/// The sum over every cell and the eight around it.
void _gather(Int32List map, int gw, int gh) {
  final pass = Int32List(map.length);
  for (var y = 0; y < gh; y++) {
    for (var x = 0; x < gw; x++) {
      final i = y * gw + x;
      pass[i] =
          map[i] + (x > 0 ? map[i - 1] : 0) + (x < gw - 1 ? map[i + 1] : 0);
    }
  }
  for (var y = 0; y < gh; y++) {
    for (var x = 0; x < gw; x++) {
      final i = y * gw + x;
      map[i] =
          pass[i] +
          (y > 0 ? pass[i - gw] : 0) +
          (y < gh - 1 ? pass[i + gw] : 0);
    }
  }
}

/// Which cells show the page's paper (1), in full light or in a shadow, and
/// which show something on it (2).
///
/// Light changes gradually over a sheet, so cells are put together into
/// areas without a step in them. The areas as bright as the page are its
/// paper. Any other lies behind an edge: either the edge of a shadow, and
/// then it is all one tone, or that of a portrait, a logo or a printed box,
/// and then it is one part of several, or a neat rectangle.
Int32List _paper(_Light light, Int32List l) {
  final gw = light.gw;
  final gh = light.gh;
  final n = gw * gh;
  final page = light.page;
  final area = Int32List(n)..fillRange(0, n, -1);
  final size = Int32List(n);
  final bright = Int32List(n);
  final edge = Int32List(n);
  final queue = Int32List(n);
  var areas = 0;
  // Only through cells without a step on any side: where a photo's edge is
  // lost in one spot, its inside is not reached through that spot.
  final even = Int32List(n);
  for (var i = 0; i < n; i++) {
    even[i] = _isPaper(light, l[i], i) && _isEven(light, l, i) ? 1 : 0;
  }
  for (var start = 0; start < n; start++) {
    if (area[start] >= 0 || even[start] == 0) {
      continue;
    }
    var head = 0;
    var tail = 0;
    queue[tail++] = start;
    area[start] = areas;
    while (head < tail) {
      final i = queue[head++];
      final x = i % gw;
      final y = i ~/ gw;
      size[areas]++;
      if (l[i] * 10 >= page * 9) {
        bright[areas]++;
      }
      if (x == 0 || y == 0 || x == gw - 1 || y == gh - 1) {
        edge[areas]++;
      }
      for (var d = 0; d < 4; d++) {
        final xx = x + _dx[d];
        final yy = y + _dy[d];
        if (xx < 0 || yy < 0 || xx >= gw || yy >= gh) {
          continue;
        }
        final j = yy * gw + xx;
        if (area[j] >= 0 || even[j] == 0) {
          continue;
        }
        area[j] = areas;
        queue[tail++] = j;
      }
    }
    areas++;
  }
  // As bright as the page, but skin or a beige wall: that is a photo.
  final lit = Int32List(areas);
  final sumR = Int64List(areas);
  final sumL = Int64List(areas);
  final sumB = Int64List(areas);
  var most = 0;
  for (var i = 0; i < n; i++) {
    final a = area[i];
    if (a < 0) {
      continue;
    }
    sumR[a] += light.r[i];
    sumL[a] += l[i];
    sumB[a] += light.b[i];
    if (size[a] > size[most] && bright[a] * 5 >= size[a]) {
      most = a;
    }
  }
  for (var a = 0; a < areas; a++) {
    if (bright[a] * 5 < size[a]) {
      continue;
    }
    final whole = sumL[a] ~/ size[a];
    final paper = sumL[most] ~/ size[most];
    final red = _alike(
      sumR[a] ~/ size[a],
      whole,
      sumR[most] ~/ size[most],
      paper,
      _tintLit,
    );
    final blue = _alike(
      sumB[a] ~/ size[a],
      whole,
      sumB[most] ~/ size[most],
      paper,
      _tintLit,
    );
    if (red && blue) {
      lit[a] = 1;
    }
  }
  // Large and without straight sides: no photo is like that, a shadow is.
  final cast = Int32List(areas);
  for (var a = 0; a < areas; a++) {
    if (lit[a] == 1 || size[a] * 100 < n * _large) {
      continue;
    }
    var count = 0;
    for (var i = 0; i < n; i++) {
      if (area[i] == a) {
        queue[count++] = i;
      }
    }
    if (_sides(queue, count, gw, gh) < 2) {
      cast[a] = 1;
    }
  }
  final kind = Int32List(n);
  for (var i = 0; i < n; i++) {
    final a = area[i];
    kind[i] = a >= 0 ? math.max(lit[a], cast[a]) : 0;
  }
  // Behind an edge there may be another: a portrait within a shadow.
  for (var round = 1; round <= _rounds; round++) {
    final seen = Int32List(n);
    for (var start = 0; start < n; start++) {
      if (kind[start] != 0 || seen[start] != 0) {
        continue;
      }
      var head = 0;
      var tail = 0;
      queue[tail++] = start;
      seen[start] = 1;
      var x0 = gw;
      var x1 = 0;
      var y0 = gh;
      var y1 = 0;
      while (head < tail) {
        final i = queue[head++];
        final x = i % gw;
        final y = i ~/ gw;
        x0 = math.min(x0, x);
        x1 = math.max(x1, x);
        y0 = math.min(y0, y);
        y1 = math.max(y1, y);
        for (var d = 0; d < 4; d++) {
          final xx = x + _dx[d];
          final yy = y + _dy[d];
          if (xx < 0 || yy < 0 || xx >= gw || yy >= gh) {
            continue;
          }
          final j = yy * gw + xx;
          if (kind[j] != 0 || seen[j] != 0) {
            continue;
          }
          seen[j] = 1;
          queue[tail++] = j;
        }
      }
      final box = _sides(queue, tail, gw, gh) >= 2;
      var found = false;
      if (!box && round < _rounds) {
        for (var k = 0; k < tail; k++) {
          final a = area[queue[k]];
          if (a < 0 || size[a] < _smallest) {
            continue;
          }
          final across = math.max(1, math.min(x1 - x0, y1 - y0) + 1);
          final share = edge[a] * 8 >= size[a] ~/ across
              ? _oneToneEdge
              : _oneTone;
          if (size[a] * 100 >= tail * share) {
            kind[queue[k]] = 1;
            found = true;
          }
        }
      }
      if (found) {
        continue;
      }
      for (var k = 0; k < tail; k++) {
        kind[queue[k]] = 2;
        if (tail >= _smallest) {
          light.picture[queue[k]] = 255;
        }
      }
      // A light shirt at the edge of a photo is no paper either.
      if (box && tail >= _smallest && (x1 - x0) * (y1 - y0) * 3 < n) {
        for (var y = y0; y <= y1; y++) {
          for (var x = x0; x <= x1; x++) {
            kind[y * gw + x] = 2;
            light.picture[y * gw + x] = 255;
          }
        }
      }
    }
  }
  // What is left between the areas and only a few cells wide is the edge of
  // a shadow: paper, too. A picture has a middle.
  final solid = Int32List(n);
  for (var i = 0; i < n; i++) {
    solid[i] = kind[i] == 2 ? 1 : 0;
  }
  _slide(solid, gw, gh, _thin, up: false);
  _slide(solid, gw, gh, _thin, up: true);
  for (var i = 0; i < n; i++) {
    if (solid[i] == 1) {
      continue;
    }
    light.picture[i] = 0;
    if (_isPaper(light, l[i], i)) {
      kind[i] = 1;
    }
  }
  return kind;
}

/// Whether there is no step between cell [i] and any around it.
bool _isEven(_Light light, Int32List l, int i) {
  final x = i % light.gw;
  final y = i ~/ light.gw;
  for (var d = 0; d < 8; d++) {
    final xx = x + _dx[d];
    final yy = y + _dy[d];
    if (xx < 0 || yy < 0 || xx >= light.gw || yy >= light.gh) {
      continue;
    }
    if (!_isNear(light, l, i, yy * light.gw + xx)) {
      return false;
    }
  }
  return true;
}

bool _isNear(_Light light, Int32List l, int i, int j) =>
    (l[i] - l[j]).abs() * 100 <= _step * math.max(l[i], l[j]) &&
    _alike(light.r[i], l[i], light.r[j], l[j], _tintStep) &&
    _alike(light.b[i], l[i], light.b[j], l[j], _tintStep);

/// How many sides of their frame the first [count] cells of [cells] follow;
/// the page's own border is none.
int _sides(Int32List cells, int count, int gw, int gh) {
  var x0 = gw;
  var x1 = 0;
  var y0 = gh;
  var y1 = 0;
  for (var k = 0; k < count; k++) {
    x0 = math.min(x0, cells[k] % gw);
    x1 = math.max(x1, cells[k] % gw);
    y0 = math.min(y0, cells[k] ~/ gw);
    y1 = math.max(y1, cells[k] ~/ gw);
  }
  final top = Int32List(gw);
  final bottom = Int32List(gw);
  final left = Int32List(gh);
  final right = Int32List(gh);
  for (var k = 0; k < count; k++) {
    final x = cells[k] % gw;
    final y = cells[k] ~/ gw;
    if (y <= y0 + 2) {
      top[x] = 1;
    }
    if (y >= y1 - 2) {
      bottom[x] = 1;
    }
    if (x <= x0 + 2) {
      left[y] = 1;
    }
    if (x >= x1 - 2) {
      right[y] = 1;
    }
  }
  int sum(Int32List side) => side.fold(0, (a, b) => a + b);
  final wide = (x1 - x0 + 1) * _straight;
  final high = (y1 - y0 + 1) * _straight;
  return (y0 > 0 && sum(top) * 100 >= wide ? 1 : 0) +
      (y1 < gh - 1 && sum(bottom) * 100 >= wide ? 1 : 0) +
      (x0 > 0 && sum(left) * 100 >= high ? 1 : 0) +
      (x1 < gw - 1 && sum(right) * 100 >= high ? 1 : 0);
}

bool _isPaper(_Light light, int l, int i) =>
    l * 100 >= light.page * _darkest &&
    _alike(light.r[i], l, light.pageR, light.page, _tint) &&
    _alike(light.b[i], l, light.pageB, light.page, _tint);

/// Whether channel [c] stands to its luminance [l] as [d] does to [m],
/// [percent] more or less.
bool _alike(int c, int l, int d, int m, int percent) =>
    (c * m - d * l).abs() * 100 <= percent * l * m;

/// The brightest spot in every cell: means of small squares, so that noise
/// does not count. Returns those of all squares, cell by cell.
Uint32List _brightest(Uint32List px, int w, int h, _Light light) {
  final cell = light.cell;
  final s = math.max(1, (cell + 1) ~/ 3);
  final each = (cell + s - 1) ~/ s * ((cell + s - 1) ~/ s);
  final squares = Uint32List(light.gw * light.gh * each);
  for (var gy = 0; gy < light.gh; gy++) {
    final y1 = math.min(h, (gy + 1) * cell);
    for (var gx = 0; gx < light.gw; gx++) {
      final x1 = math.min(w, (gx + 1) * cell);
      var best = -1;
      final i = gy * light.gw + gx;
      var k = i * each;
      var y = gy * cell;
      while (y < y1) {
        final ye = math.min(y1, y + s);
        var x = gx * cell;
        while (x < x1) {
          final xe = math.min(x1, x + s);
          var r = 0;
          var g = 0;
          var b = 0;
          for (var yy = y; yy < ye; yy++) {
            for (var n = yy * w + x; n < yy * w + xe; n++) {
              final c = px[n];
              r += (c >> 16) & 0xFF;
              g += (c >> 8) & 0xFF;
              b += c & 0xFF;
            }
          }
          final m = (ye - y) * (xe - x);
          r ~/= m;
          g ~/= m;
          b ~/= m;
          squares[k++] = (r << 16) | (g << 8) | b;
          final l = _lum(r, g, b);
          if (l > best) {
            best = l;
            light.r[i] = r;
            light.g[i] = g;
            light.b[i] = b;
          }
          x = xe;
        }
        y = ye;
      }
    }
  }
  return squares;
}

/// The highest ([up]) or lowest value within [radius] cells, across and then
/// down.
void _slide(Int32List map, int gw, int gh, int radius, {required bool up}) {
  final pass = Int32List(map.length);
  for (var y = 0; y < gh; y++) {
    for (var x = 0; x < gw; x++) {
      var v = map[y * gw + x];
      final to = math.min(gw - 1, x + radius);
      for (var xx = math.max(0, x - radius); xx <= to; xx++) {
        final o = map[y * gw + xx];
        if (up ? o > v : o < v) {
          v = o;
        }
      }
      pass[y * gw + x] = v;
    }
  }
  for (var y = 0; y < gh; y++) {
    for (var x = 0; x < gw; x++) {
      var v = pass[y * gw + x];
      final to = math.min(gh - 1, y + radius);
      for (var yy = math.max(0, y - radius); yy <= to; yy++) {
        final o = pass[yy * gw + x];
        if (up ? o > v : o < v) {
          v = o;
        }
      }
      map[y * gw + x] = v;
    }
  }
}

/// Carries the light of the [paper] (1) across everything else, from the
/// paper seen in eight directions.
void _bridge(_Light light, Int32List paper) {
  final gw = light.gw;
  final gh = light.gh;
  final n = gw * gh;
  if (paper.every((v) => v == 1)) {
    return;
  }
  final sr = Int32List(n);
  final sg = Int32List(n);
  final sb = Int32List(n);
  final sw = Int32List(n);
  final seen = Int32List(n);
  for (var d = 0; d < 8; d++) {
    final dx = _dx[d];
    final dy = _dy[d];
    final step = dx != 0 && dy != 0 ? 14 : 10;
    for (var row = 0; row < gh; row++) {
      final y = dy > 0 ? row : gh - 1 - row;
      for (var col = 0; col < gw; col++) {
        final x = dx > 0 ? col : gw - 1 - col;
        final i = y * gw + x;
        if (paper[i] == 1) {
          seen[i] = i;
          continue;
        }
        final px = x - dx;
        final py = y - dy;
        final from = px < 0 || py < 0 || px >= gw || py >= gh
            ? -1
            : seen[py * gw + px];
        seen[i] = from;
        if (from < 0) {
          continue;
        }
        final away =
            math.max((x - from % gw).abs(), (y - from ~/ gw).abs()) * step;
        final weight = 40960 ~/ away;
        sr[i] += light.r[from] * weight;
        sg[i] += light.g[from] * weight;
        sb[i] += light.b[from] * weight;
        sw[i] += weight;
      }
    }
  }
  for (var i = 0; i < n; i++) {
    if (paper[i] == 1) {
      continue;
    }
    final weight = sw[i];
    light.r[i] = weight > 0 ? sr[i] ~/ weight : light.pageR;
    light.g[i] = weight > 0 ? sg[i] ~/ weight : light.pageG;
    light.b[i] = weight > 0 ? sb[i] ~/ weight : light.pageB;
  }
}

/// The mean of the neighbours no further off than a step: grain goes, the
/// edge of a shadow stays.
void _smooth(Int32List map, int gw, int gh) {
  final from = Int32List.fromList(map);
  for (var y = 0; y < gh; y++) {
    for (var x = 0; x < gw; x++) {
      final v = from[y * gw + x];
      var sum = 0;
      var count = 0;
      for (var yy = math.max(0, y - 1); yy <= math.min(gh - 1, y + 1); yy++) {
        for (var xx = math.max(0, x - 1); xx <= math.min(gw - 1, x + 1); xx++) {
          final o = from[yy * gw + xx];
          if ((o - v).abs() * 100 > _step * math.max(o, v)) {
            continue;
          }
          sum += o;
          count++;
        }
      }
      map[y * gw + x] = (sum + count ~/ 2) ~/ count;
    }
  }
}

/// 3 × 3 box mean, edges clamped.
void _blur(Int32List map, int gw, int gh) {
  final pass = Int32List(map.length);
  for (var y = 0; y < gh; y++) {
    for (var x = 0; x < gw; x++) {
      pass[y * gw + x] =
          map[y * gw + math.max(0, x - 1)] +
          map[y * gw + x] +
          map[y * gw + math.min(gw - 1, x + 1)];
    }
  }
  for (var y = 0; y < gh; y++) {
    for (var x = 0; x < gw; x++) {
      map[y * gw + x] =
          (pass[math.max(0, y - 1) * gw + x] +
              pass[y * gw + x] +
              pass[math.min(gh - 1, y + 1) * gw + x] +
              4) ~/
          9;
    }
  }
}

/// Runs [each] over every pixel with [maps] read at its place, between the
/// middles of the light's cells; the values are 256ths.
void _across(
  int w,
  int h,
  _Light light,
  List<Int32List> maps,
  void Function(int i, Int32List at) each,
) => _over(
  w,
  h,
  light.cell,
  light.gw,
  light.gh,
  maps,
  (x, y, at) => each(y * w + x, at),
);

/// [_across] for maps with a value for every [cell] × [cell] px.
void _over(
  int w,
  int h,
  int cell,
  int gw,
  int gh,
  List<Int32List> maps,
  void Function(int x, int y, Int32List at) each,
) {
  final rows = [for (final _ in maps) Int32List(gw)];
  final at = Int32List(maps.length);
  for (var y = 0; y < h; y++) {
    final fy = math.max(0, (y * 2 + 1 - cell) * 128 ~/ cell);
    final y0 = math.min(fy >> 8, gh - 1);
    final y1 = math.min(y0 + 1, gh - 1);
    final ty = fy & 255;
    for (var m = 0; m < maps.length; m++) {
      final map = maps[m];
      for (var gx = 0; gx < gw; gx++) {
        rows[m][gx] = map[y0 * gw + gx] * (256 - ty) + map[y1 * gw + gx] * ty;
      }
    }
    for (var x = 0; x < w; x++) {
      final fx = math.max(0, (x * 2 + 1 - cell) * 128 ~/ cell);
      final x0 = math.min(fx >> 8, gw - 1);
      final x1 = math.min(x0 + 1, gw - 1);
      final tx = fx & 255;
      for (var m = 0; m < maps.length; m++) {
        at[m] = (rows[m][x0] * (256 - tx) + rows[m][x1] * tx) >> 8;
      }
      each(x, y, at);
    }
  }
}

// ── The looks ─────────────────────────────────────────────────────────────

/// White paper under even light, dark print, colours that stand out. A
/// [card] is often printed on a coloured ground: that stays, though only
/// half as strong, since a yellow lamp has its share in it.
void _magic(Uint32List px, int w, int h, {required bool card}) {
  final light = _lightOf(px, w, h);
  _whiten(px, w, h, light);
  final faint = _faint(px, w, h, light);
  final curve = _curve(px, white: 238, darkest: 1, deepest: 96);
  final top = math.max(light.pageR, math.max(light.pageG, light.pageB));
  final groundR = card ? (255 + 255 * light.pageR ~/ top) ~/ 2 : 255;
  final groundG = card ? (255 + 255 * light.pageG ~/ top) ~/ 2 : 255;
  final groundB = card ? (255 + 255 * light.pageB ~/ top) ~/ 2 : 255;
  _across(w, h, light, [light.picture, faint], (i, at) {
    final c = px[i];
    final r0 = (c >> 16) & 0xFF;
    final g0 = (c >> 8) & 0xFF;
    final b0 = c & 0xFF;
    final gain = at[1] >> 8;
    var r = curve[math.max(0, 255 - ((255 - r0) * gain >> 6))];
    var g = curve[math.max(0, 255 - ((255 - g0) * gain >> 6))];
    var b = curve[math.max(0, 255 - ((255 - b0) * gain >> 6))];
    // More colour where there is some; none is made up on grey print.
    final l = _lum(r, g, b);
    final high = math.max(r, math.max(g, b));
    final low = math.min(r, math.min(g, b));
    final k = 256 + math.min<int>(110, math.max(0, high - low - 12) * 4);
    r = _clamp(l + ((r - l) * k >> 8));
    g = _clamp(l + ((g - l) * k >> 8));
    b = _clamp(l + ((b - l) * k >> 8));
    // A face keeps its own colours.
    final face = at[0] >> 8;
    r += (r0 - r) * face ~/ 255;
    g += (g0 - g) * face ~/ 255;
    b += (b0 - b) * face ~/ 255;
    px[i] =
        (c & _alpha) |
        (r * groundR ~/ 255 << 16) |
        (g * groundG ~/ 255 << 8) |
        (b * groundB ~/ 255);
  });
}

/// Shadows and uneven light gone, and half of the lamp's colour; everything
/// else as it was.
void _clear(Uint32List px, int w, int h) {
  final light = _lightOf(px, w, h);
  final to = math.max(light.page, 236);
  _flatten(
    px,
    w,
    h,
    light,
    math.min(255, (light.pageR * to ~/ light.page + to) ~/ 2),
    math.min(255, (light.pageG * to ~/ light.page + to) ~/ 2),
    math.min(255, (light.pageB * to ~/ light.page + to) ~/ 2),
  );
}

/// Shades of grey on white paper.
void _grey(Uint32List px, int w, int h) {
  final light = _lightOf(px, w, h);
  _whiten(px, w, h, light);
  final faint = _faint(px, w, h, light);
  final curve = _curve(px, white: 244, darkest: 1, deepest: 70);
  _across(w, h, light, [light.picture, faint], (i, at) {
    final c = px[i];
    final l = _lumOf(c);
    final v = curve[math.max(0, 255 - ((255 - l) * (at[1] >> 8) >> 6))];
    px[i] = (c & _alpha) | ((v + (l - v) * (at[0] >> 8) ~/ 255) * 0x010101);
  });
}

/// How much darker print has to become to be read easily, in 64ths: more
/// than 64 only where it is faint.
Int32List _faint(Uint32List px, int w, int h, _Light light) {
  final ink = _darkestAround(px, w, h, light, none: 0);
  for (var i = 0; i < ink.length; i++) {
    final much = math.max(1, 255 - ink[i]);
    ink[i] = math.max(64, math.min(142, 64 * _readable ~/ much));
  }
  for (var k = 0; k < 3; k++) {
    _blur(ink, light.gw, light.gh);
  }
  return ink;
}

/// Brings the paper to ([toR], [toG], [toB]) everywhere.
void _flatten(
  Uint32List px,
  int w,
  int h,
  _Light light,
  int toR,
  int toG,
  int toB,
) {
  _across(w, h, light, [light.r, light.g, light.b], (i, at) {
    final c = px[i];
    final r = math.min(
      255,
      ((c >> 16) & 0xFF) * toR * 256 ~/ math.max(256, at[0]),
    );
    final g = math.min(
      255,
      ((c >> 8) & 0xFF) * toG * 256 ~/ math.max(256, at[1]),
    );
    final b = math.min(255, (c & 0xFF) * toB * 256 ~/ math.max(256, at[2]));
    px[i] = (c & _alpha) | (r << 16) | (g << 8) | b;
  });
}

/// Makes the paper white everywhere, and takes the sensor's noise off it.
///
/// Whether there is anything on the paper is asked of squares about as large
/// as a preview's pixels, whatever the size of the picture. A small picture
/// has little noise left and the full one has all of it, so this is what
/// makes a preview show what will be saved. Where there is print, its pixels
/// stay as they are.
void _whiten(Uint32List px, int w, int h, _Light light) {
  final s = math.max(1, light.cell ~/ _squares);
  final gw = (w + s - 1) ~/ s;
  final gh = (h + s - 1) ~/ s;
  final dark = Int32List(gw * gh);
  _over(w, h, light.cell, light.gw, light.gh, [light.r, light.g, light.b], (
    x,
    y,
    at,
  ) {
    final c = px[y * w + x];
    final r = ((c >> 16) & 0xFF) * 65280 ~/ math.max(256, at[0]);
    final g = ((c >> 8) & 0xFF) * 65280 ~/ math.max(256, at[1]);
    final b = (c & 0xFF) * 65280 ~/ math.max(256, at[2]);
    // Brighter than the paper counts, too, or noise would add up.
    dark[y ~/ s * gw + x ~/ s] += 255 - _lum(r, g, b);
    px[y * w + x] =
        (c & _alpha) |
        (math.min(255, r) << 16) |
        (math.min(255, g) << 8) |
        math.min(255, b);
  });
  for (var y = 0; y < gh; y++) {
    final rows = math.min(h, (y + 1) * s) - y * s;
    for (var x = 0; x < gw; x++) {
      final cols = math.min(w, (x + 1) * s) - x * s;
      dark[y * gw + x] = dark[y * gw + x] * 16 ~/ (rows * cols);
    }
  }
  _weigh(dark, gw, gh);
  final open = _opened(dark, s, gw, gh, light);
  _over(w, h, s, gw, gh, [open], (x, y, at) {
    final share = at[0] >> 8;
    if (share < 255) {
      final c = px[y * w + x];
      final r = 255 - (255 - ((c >> 16) & 0xFF)) * share ~/ 255;
      final g = 255 - (255 - ((c >> 8) & 0xFF)) * share ~/ 255;
      final b = 255 - (255 - (c & 0xFF)) * share ~/ 255;
      px[y * w + x] = (c & _alpha) | (r << 16) | (g << 8) | b;
    }
  });
}

/// How much there is on the paper, 0 to 255, for squares of [s] px that are
/// [dark] (16ths of a level): 0 where it is no more than noise.
Int32List _opened(Int32List dark, int s, int gw, int gh, _Light light) {
  final n = gw * gh;
  // The light's cell at every square, and how bright that is.
  final cell = Int32List(n);
  final bright = Int32List(n);
  for (var i = 0; i < n; i++) {
    final y = math.min(light.gh - 1, i ~/ gw * s ~/ light.cell);
    final x = math.min(light.gw - 1, i % gw * s ~/ light.cell);
    final j = y * light.gw + x;
    cell[i] = j;
    bright[i] = math.max(1, _lum(light.r[j], light.g[j], light.b[j]));
  }
  // Noise makes neighbours differ, and everywhere. Print does so only where
  // it is, and a tinted field nowhere but at its edge.
  const t = _tile * _squares;
  final tw = (gw + t - 1) ~/ t;
  final th = (gh + t - 1) ~/ t;
  final noise = Int32List(tw * th);
  final tone = Int32List(tw * th);
  for (var ty = 0; ty < th; ty++) {
    for (var tx = 0; tx < tw; tx++) {
      final spreads = Int32List(1024);
      final tones = Int32List(1024);
      var groups = 0;
      var count = 0;
      for (var y = ty * t; y < math.min(gh, (ty + 1) * t); y += _squares) {
        for (var x = tx * t; x < math.min(gw, (tx + 1) * t); x += _squares) {
          var least = dark[y * gw + x];
          var most = least;
          for (var yy = y; yy < math.min(gh, y + _squares); yy++) {
            for (var xx = x; xx < math.min(gw, x + _squares); xx++) {
              final v = dark[yy * gw + xx];
              least = math.min(least, v);
              most = math.max(most, v);
              tones[math.max(0, math.min(1023, v))]++;
              count++;
            }
          }
          // As the sensor gave it, before the light was divided out.
          final spread = (most - least) * bright[y * gw + x] ~/ 255;
          spreads[math.min(1023, spread)]++;
          groups++;
        }
      }
      noise[ty * tw + tx] = _level(spreads, groups, 25);
      tone[ty * tw + tx] = _level(tones, count, 35);
    }
  }
  final limit = Int32List(n);
  _over(gw, gh, t, tw, th, [noise, tone], (x, y, at) {
    final i = y * gw + x;
    final grain = at[0] ~/ bright[i];
    // The more noise, the less exact is the light, too.
    limit[i] = math.max(
      16,
      math.min(at[1] >> 8, grain * 3 ~/ 2) + grain * _differ ~/ 10,
    );
  });
  final open = Int32List(n);
  for (var i = 0; i < n; i++) {
    open[i] = _here(dark[i], limit[i]);
  }
  // Close to print, less is enough: letters stay in one piece.
  final near = Int32List.fromList(open);
  _weigh(near, gw, gh);
  _weigh(near, gw, gh);
  for (var i = 0; i < n; i++) {
    open[i] = math.max(
      light.picture[cell[i]],
      _here(dark[i], limit[i] * (320 - near[i]) ~/ 320),
    );
  }
  return open;
}

/// 0 up to [limit], 255 from 1.8 times as much.
int _here(int dark, int limit) =>
    _clamp((dark - limit) * 255 ~/ math.max(1, limit * 4 ~/ 5));

/// Weighs every value 2 against 1 for its neighbours, across and down.
void _weigh(Int32List map, int gw, int gh) {
  final pass = Int32List(map.length);
  for (var y = 0; y < gh; y++) {
    for (var x = 0; x < gw; x++) {
      pass[y * gw + x] =
          map[y * gw + math.max(0, x - 1)] +
          2 * map[y * gw + x] +
          map[y * gw + math.min(gw - 1, x + 1)];
    }
  }
  for (var y = 0; y < gh; y++) {
    for (var x = 0; x < gw; x++) {
      map[y * gw + x] =
          (pass[math.max(0, y - 1) * gw + x] +
              2 * pass[y * gw + x] +
              pass[math.min(gh - 1, y + 1) * gw + x] +
              8) >>
          4;
    }
  }
}

/// From the [darkest] hundredth of [px] (at most [deepest]) to [white]:
/// black to white, a little steeper in the middle.
Int32List _curve(
  Uint32List px, {
  required int white,
  required int darkest,
  required int deepest,
}) {
  final hist = Int32List(256);
  for (final c in px) {
    hist[_lumOf(c)]++;
  }
  final need = px.length ~/ 100 * darkest;
  var black = 0;
  var seen = 0;
  while (black < deepest && seen + hist[black] <= need) {
    seen += hist[black];
    black++;
  }
  final curve = Int32List(256);
  for (var v = 0; v < 256; v++) {
    final t = _clamp((v - black) * 255 ~/ (white - black));
    // Half of the way to 3t² − 2t³.
    final s = (3 * 255 - 2 * t) * t ~/ 255 * t ~/ 255;
    curve[v] = (t + s) ~/ 2;
  }
  return curve;
}

/// Black on white. How dark print is differs from place to place, so the
/// line is drawn at [cut] (of 255) between the ink around and the paper;
/// [soft] keeps edges from turning to stairs. A portrait stays in grey.
void _print(
  Uint32List px,
  int w,
  int h, {
  required int cut,
  required int soft,
}) {
  final light = _lightOf(px, w, h);
  _whiten(px, w, h, light);
  final ink = _inkAround(px, w, h, light);
  _across(w, h, light, [ink, light.picture, _grain(light)], (i, at) {
    final c = px[i];
    final dark = at[0] >> 8;
    final l = _lumOf(c);
    final line = math.min(
      cut,
      (255 - (at[2] >> 8) - dark) * 255 ~/ (255 - dark),
    );
    var v = _clamp(
      ((l - dark) * 255 ~/ (255 - dark) - line + soft) * 255 ~/ (2 * soft),
    );
    // Of a face, black and white would leave a blot.
    v += (l - v) * (at[1] >> 8) ~/ 255;
    px[i] = (c & _alpha) | (v * 0x010101);
  });
}

/// How dark the print around every cell is; where there is none, a level the
/// paper's grain does not reach.
Int32List _inkAround(Uint32List px, int w, int h, _Light light) {
  final ink = _darkestAround(px, w, h, light, none: 120);
  for (var k = 0; k < 3; k++) {
    _blur(ink, light.gw, light.gh);
  }
  return ink;
}

/// How dark the sensor's noise alone can make the paper: the less light
/// there was, the darker.
Int32List _grain(_Light light) {
  final grain = Int32List(light.r.length);
  for (var i = 0; i < grain.length; i++) {
    final l = math.max(1, _lum(light.r[i], light.g[i], light.b[i]));
    grain[i] = math.max(16, math.min(96, _noise ~/ l));
  }
  return grain;
}

/// The darkest print at every cell, [none] where there is no print. What is
/// [_close] counts first: a faint rule is to be seen beside bold print, too.
/// Where nothing is, the wider surroundings tell print from the paper's
/// grain. Four pixels at a time: a single dark one is grain.
Int32List _darkestAround(
  Uint32List px,
  int w,
  int h,
  _Light light, {
  required int none,
}) {
  final gw = light.gw;
  final ink = Int32List(gw * light.gh)..fillRange(0, gw * light.gh, 255);
  for (var y = 0; y < h; y++) {
    final row = y ~/ light.cell * gw;
    final down = y + 1 < h ? w : 0;
    for (var x = 0; x < w; x++) {
      final k = y * w + x;
      final right = x + 1 < w ? 1 : 0;
      final l =
          (_lumOf(px[k]) +
              _lumOf(px[k + right]) +
              _lumOf(px[k + down]) +
              _lumOf(px[k + down + right])) >>
          2;
      final i = row + x ~/ light.cell;
      if (l < ink[i]) {
        ink[i] = l;
      }
    }
  }
  _slide(ink, gw, light.gh, _close, up: false);
  final wide = Int32List.fromList(ink);
  _slide(wide, gw, light.gh, _around - _close, up: false);
  final grain = _grain(light);
  for (var i = 0; i < ink.length; i++) {
    final least = math.max(_faintest, grain[i]);
    if (255 - ink[i] < least) {
      ink[i] = 255 - wide[i] < least ? none : wide[i];
    }
  }
  return ink;
}

/// Print in grey, and of large dark areas only the outline.
void _eco(Uint32List px, int w, int h) {
  final light = _lightOf(px, w, h);
  _whiten(px, w, h, light);
  final gw = light.gw;
  final sum = Int32List(gw * light.gh);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      sum[y ~/ light.cell * gw + x ~/ light.cell] += _lumOf(px[y * w + x]);
    }
  }
  for (var gy = 0; gy < light.gh; gy++) {
    final rows = math.min(h, (gy + 1) * light.cell) - gy * light.cell;
    for (var gx = 0; gx < gw; gx++) {
      final cols = math.min(w, (gx + 1) * light.cell) - gx * light.cell;
      sum[gy * gw + gx] = sum[gy * gw + gx] ~/ (rows * cols);
    }
  }
  for (var k = 0; k < 4; k++) {
    _blur(sum, gw, light.gh);
  }
  _across(w, h, light, [sum], (i, at) {
    final c = px[i];
    final darker = math.max(0, (at[0] >> 8) - _lumOf(c) - 10);
    px[i] = (c & _alpha) | (math.max(112, 255 - darker * 2) * 0x010101);
  });
}

/// Ink on pure white, in its own colour or in [color]: a signature, a thumb
/// impression. A pen that hardly wrote is brought to full strength.
void _ink(Uint32List px, int w, int h, int? color) {
  final light = _lightOf(px, w, h);
  _whiten(px, w, h, light);
  _across(w, h, light, [_inkAround(px, w, h, light)], (i, at) {
    final c = px[i];
    final full = 255 - (at[0] >> 8);
    // 0 on the paper, 255 in the middle of a stroke.
    final here = _clamp(((255 - _lumOf(c)) * 255 ~/ full - 56) * 255 ~/ 114);
    if (color == null) {
      final gain = math.max(256, 256 * 205 ~/ full);
      px[i] =
          (c & _alpha) |
          (_stroke((c >> 16) & 0xFF, gain, here) << 16) |
          (_stroke((c >> 8) & 0xFF, gain, here) << 8) |
          _stroke(c & 0xFF, gain, here);
    } else {
      px[i] =
          (c & _alpha) |
          (_mix((color >> 16) & 0xFF, 255 - here) << 16) |
          (_mix((color >> 8) & 0xFF, 255 - here) << 8) |
          _mix(color & 0xFF, 255 - here);
    }
  });
}

/// One channel [c] of a stroke, its darkness times [gain] (of 256), as far as
/// there is ink [here].
int _stroke(int c, int gain, int here) =>
    255 - math.min(255, (255 - c) * gain >> 8) * here ~/ 255;

/// [ink] where [v] is 0, white where it is 255.
int _mix(int ink, int v) => ink + (255 - ink) * v ~/ 255;

/// A photo's full range, and white that is white: a lamp's yellow goes, grey
/// haze goes, a dark picture is lifted. It looks at the picture as a whole,
/// never at the face: nobody's skin is to be made lighter.
void _auto(Uint32List px) {
  final n = px.length;
  final hist = [Int32List(256), Int32List(256), Int32List(256)];
  for (final c in px) {
    hist[0][(c >> 16) & 0xFF]++;
    hist[1][(c >> 8) & 0xFF]++;
    hist[2][c & 0xFF]++;
  }
  final white = [for (final h in hist) math.max(1, _level(h, n, 99))];
  final top = math.max(white[0], math.max(white[1], white[2]));
  final low = math.min(white[0], math.min(white[1], white[2]));
  // Strongly coloured where it is brightest: a red curtain, not a lamp. And
  // blue is more often a wall than a light.
  final most = low * 100 < top * 62
      ? 256
      : white[2] == top
      ? 268
      : 400;
  final gain = [
    for (final v in white)
      math.min(most, 256 + (top * 256 ~/ v - 256) * 7 ~/ 8),
  ];
  final lums = Int32List(256);
  for (final c in px) {
    lums[_balanced(c, gain)]++;
  }
  final black = math.min(40, _level(lums, n * 2, 1));
  final bright = math.max(150, _level(lums, n, 99));
  var sum = 0;
  for (var v = 0; v < 256; v++) {
    sum += lums[v] * _clamp((v - black) * 255 ~/ (bright - black));
  }
  final lift = math.max(0, math.min(80, 100 - sum ~/ math.max(1, n)));
  final curve = Int32List(256);
  for (var i = 0; i < 256; i++) {
    final v = _clamp((i - black) * 255 ~/ (bright - black));
    curve[i] = v + lift * v ~/ 255 * (255 - v) ~/ 255;
  }
  for (var i = 0; i < n; i++) {
    final c = px[i];
    final r = curve[math.min(255, ((c >> 16) & 0xFF) * gain[0] >> 8)];
    final g = curve[math.min(255, ((c >> 8) & 0xFF) * gain[1] >> 8)];
    final b = curve[math.min(255, (c & 0xFF) * gain[2] >> 8)];
    px[i] = (c & _alpha) | (r << 16) | (g << 8) | b;
  }
}

int _balanced(int c, List<int> gain) => _lum(
  math.min(255, ((c >> 16) & 0xFF) * gain[0] >> 8),
  math.min(255, ((c >> 8) & 0xFF) * gain[1] >> 8),
  math.min(255, (c & 0xFF) * gain[2] >> 8),
);

// ── Small parts ───────────────────────────────────────────────────────────

int _lum(int r, int g, int b) => (299 * r + 587 * g + 114 * b) ~/ 1000;

int _lumOf(int c) => _lum((c >> 16) & 0xFF, (c >> 8) & 0xFF, c & 0xFF);

int _clamp(int v) => v < 0
    ? 0
    : v > 255
    ? 255
    : v;

/// The value [percent] of [values] are at or below.
int _percentile(Int32List values, int percent) {
  final hist = Int32List(256);
  for (final v in values) {
    hist[v]++;
  }
  return _level(hist, values.length, percent);
}

int _level(Int32List hist, int count, int percent) {
  final need = count * percent ~/ 100;
  var seen = 0;
  for (var v = 0; v < hist.length; v++) {
    seen += hist[v];
    if (seen >= need) {
      return v;
    }
  }
  return hist.length - 1;
}

const _alpha = 0xFF000000;

/// Cells along the shorter side: under a millimetre of an A4 page each.
const _cells = 256;

/// Half the width, in cells, of what the paper closes over.
const _reach = 3;

/// Light changing by more than this (%) from one cell to the next is an edge.
const _step = 7;

/// Behind an edge, this share (%) in one tone is a shadow …
const _oneTone = 64;

/// … and this much where it comes in from the page's border.
const _oneToneEdge = 30;

/// Following a side of its frame for this much (%) of it, two sides at least:
/// a photo or a printed box.
const _straight = 75;

/// An area this large (% of the page) is judged by its own outline.
const _large = 5;

/// Half the width, in cells, of what is only an edge.
const _thin = 2;

/// The fewest cells a shadow or a picture has.
const _smallest = 60;

/// How often to look behind an edge for another one.
const _rounds = 5;

/// What has at least this share (%) of the light is the paper itself, and not
/// print.
const _plain = 88;

/// Noise makes paper look brighter than it is by no more than this (of 256).
const _lowest = 218;

/// Squares along a cell in which [_whiten] looks for print.
const _squares = 3;

/// Cells along an area whose noise is measured by itself.
const _tile = 16;

/// Print is darker than paper by more than this many tenths of what noise
/// makes neighbours differ.
const _differ = 17;

/// How far, in cells, print looks for its darkest neighbour first …
const _close = 3;

/// … and how far when there is no print that close.
const _around = 10;

/// Paper in a shadow keeps at least this share (%) of the page's light.
const _darkest = 30;

/// How much (%) a channel may stray from the paper's colour in a shadow …
const _tint = 18;

/// … on paper in full light …
const _tintLit = 7;

/// … and from one cell to the next.
const _tintStep = 5;

/// What is not at least this much darker than the paper is no print.
const _faintest = 36;

/// Of paper photographed this bright, one level of 255 may be noise.
const _noise = 2100;

/// Print this much darker than the paper is easy to read.
const _readable = 175;

const _dx = [1, -1, 0, 0, 1, -1, 1, -1];
const _dy = [0, 0, 1, -1, 1, -1, -1, 1];
