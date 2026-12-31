/// The eraser (`EraseOp`): the same integer arithmetic as Kotlin `Eraser`,
/// line for line, so that a version evicted on one side can be made again
/// on the other (§10.3).
///
/// The paper is taken from around the brush, never from under it: every
/// place asks in sixteen directions what the paper is like where the brush
/// ends, and believes the answers that agree. Its shade then runs on
/// through the wiped place, and so does the edge of a shadow or of a
/// coloured band, where inpainting would drag the nearest letters in.
///
/// A stroke that keeps the writing takes the stain and leaves the ink: what
/// is under it is measured against its own ground, stain and all, and put
/// on the clean paper. Where there is no stain it changes nothing, or the
/// palest strokes of a pen would go with it. Coffee, tea and rust are told
/// from ink by their red ([_asInk]).
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:vault_domain/vault_domain.dart';

/// [image] with [strokes] wiped clean.
img.Image erase(img.Image image, List<BrushStroke> strokes) {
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
  wipePixels(px, w, h, strokes);
  final out = img.Image(width: w, height: h, numChannels: 4);
  i = 0;
  for (final p in out) {
    final c = px[i++];
    p.setRgba((c >> 16) & 0xFF, (c >> 8) & 0xFF, c & 0xFF, c >> 24);
  }
  return out;
}

/// The ARGB pixels [px] with [strokes] wiped clean, in place.
void wipePixels(Uint32List px, int w, int h, List<BrushStroke> strokes) {
  final all = _cover(w, h, strokes.where((s) => !s.keep));
  final stains = _cover(w, h, strokes.where((s) => s.keep));
  if (all == null && stains == null) {
    return;
  }
  final map = _Paper(px, w, h, all, stains);
  if (stains != null) {
    _unstain(px, w, h, stains, map);
  }
  if (all != null) {
    map.across(w, h, all, (i, c, r, g, b) => px[i] = _blend(px[i], r, g, b, c));
  }
}

// ── The brush ─────────────────────────────────────────────────────────────

/// How much of every pixel [strokes] cover, 0 to 255; null when they cover
/// nothing.
Uint8List? _cover(int w, int h, Iterable<BrushStroke> strokes) {
  final out = Uint8List(w * h);
  // Kotlin holds places in 32 bits.
  final single = Float32List(1);
  // Quarters of a pixel, to the nearest and a half up, as `Math.round`.
  int quarters(double share, int side) {
    single[0] = share;
    final v = single[0] * side * 4;
    final down = v.floor();
    return v - down >= 0.5 ? down + 1 : down;
  }

  var met = false;
  for (final stroke in strokes) {
    final n = stroke.points.length ~/ 2;
    final firm = math.max(3, quarters(stroke.radius, math.max(w, h)));
    final reach = math.max(firm + 4, firm * 6 ~/ 5);
    for (var k = 0; k < math.max(1, n - 1) && n > 0; k++) {
      final to = math.min(k + 1, n - 1);
      met |= _line(
        out,
        w,
        h,
        quarters(stroke.points[2 * k], w),
        quarters(stroke.points[2 * k + 1], h),
        quarters(stroke.points[2 * to], w),
        quarters(stroke.points[2 * to + 1], h),
        firm * firm,
        reach,
      );
    }
  }
  return met ? out : null;
}

/// One straight piece: whole up to its radius, gone at [reach]; both on
/// squares, so no root is taken.
bool _line(
  Uint8List out,
  int w,
  int h,
  int x0,
  int y0,
  int x1,
  int y1,
  int firm2,
  int reach,
) {
  final dx = x1 - x0;
  final dy = y1 - y0;
  final length2 = dx * dx + dy * dy;
  final reach2 = reach * reach;
  final left = math.max(0, (math.min(x0, x1) - reach) >> 2);
  final right = math.min(w - 1, (math.max(x0, x1) + reach) >> 2);
  final top = math.max(0, (math.min(y0, y1) - reach) >> 2);
  final bottom = math.min(h - 1, (math.max(y0, y1) + reach) >> 2);
  var met = false;
  for (var y = top; y <= bottom; y++) {
    final py = y * 4 + 2 - y0;
    for (var x = left; x <= right; x++) {
      final px = x * 4 + 2 - x0;
      final along = px * dx + py * dy;
      final int far2;
      if (along <= 0) {
        far2 = px * px + py * py;
      } else if (along >= length2) {
        far2 = (px - dx) * (px - dx) + (py - dy) * (py - dy);
      } else {
        final off = px * dy - py * dx;
        far2 = off * off ~/ length2;
      }
      if (far2 >= reach2) {
        continue;
      }
      final c = far2 <= firm2 ? 255 : (reach2 - far2) * 255 ~/ (reach2 - firm2);
      final i = y * w + x;
      if (c > out[i]) {
        out[i] = c;
      }
      met = true;
    }
  }
  return met;
}

// ── The paper around it ───────────────────────────────────────────────────

typedef _Each = void Function(int i, int c, int r, int g, int b);

/// The clean paper's colour under the brush, a value for every cell; 16ths
/// of a level.
final class _Paper {
  _Paper(Uint32List px, int w, int h, Uint8List? all, Uint8List? stains)
    : cell = math.max(1, (math.max(w, h) + _cells ~/ 2) ~/ _cells) {
    gw = (w + cell - 1) ~/ cell;
    gh = (h + cell - 1) ~/ cell;
    final n = gw * gh;
    r = Int32List(n);
    g = Int32List(n);
    b = Int32List(n);
    place = _Place(cell, gw, gh);
    final under = Uint8List(n);
    for (var y = 0; y < h; y++) {
      final row = y ~/ cell * gw;
      for (var x = 0; x < w; x++) {
        if (_isCovered(all, stains, y * w + x)) {
          under[row + x ~/ cell] = 1;
        }
      }
    }
    final near = _grow(under, gw, gh, _around + 2);
    final known = Uint8List(n);
    // What the cells away from the brush are like.
    final cr = Int32List(n);
    final cg = Int32List(n);
    final cb = Int32List(n);
    final bright = Int32List(256);
    for (var i = 0; i < n; i++) {
      if (near[i] == 0) {
        continue;
      }
      final x0 = i % gw * cell;
      final y0 = i ~/ gw * cell;
      final x1 = math.min(w, x0 + cell);
      final y1 = math.min(h, y0 + cell);
      bright.fillRange(0, 256, 0);
      var count = 0;
      for (var y = y0; y < y1; y++) {
        for (var x = x0; x < x1; x++) {
          final at = y * w + x;
          if (_isCovered(all, stains, at)) {
            continue;
          }
          bright[_lum(px[at])]++;
          count++;
        }
      }
      if (count * 10 < cell * cell * 3 &&
          count * 10 < (x1 - x0) * (y1 - y0) * 7) {
        continue;
      }
      known[i] = 1;
      final from = _paperFrom(bright, count);
      var sr = 0;
      var sg = 0;
      var sb = 0;
      var sum = 0;
      for (var y = y0; y < y1; y++) {
        for (var x = x0; x < x1; x++) {
          final at = y * w + x;
          if (_isCovered(all, stains, at) || _lum(px[at]) < from) {
            continue;
          }
          final c = px[at];
          sr += (c >> 16) & 0xFF;
          sg += (c >> 8) & 0xFF;
          sb += c & 0xFF;
          sum++;
        }
      }
      cr[i] = (sr * 16 + sum ~/ 2) ~/ sum;
      cg[i] = (sg * 16 + sum ~/ 2) ~/ sum;
      cb[i] = (sb * 16 + sum ~/ 2) ~/ sum;
    }
    if (stains != null) {
      ink = _inkAround(px, w, h, all, stains, known, cr, cg, cb);
    }
    _fill(under, known, cr, cg, cb);
  }

  final int cell;
  late final int gw;
  late final int gh;
  late final Int32List r;
  late final Int32List g;
  late final Int32List b;
  late final _Place place;

  /// How dark the writing around the brush is, of 255 for the paper itself.
  int ink = _ink;

  /// Every cell under the brush, from the paper seen in sixteen directions.
  void _fill(
    Uint8List under,
    Uint8List known,
    Int32List cr,
    Int32List cg,
    Int32List cb,
  ) {
    final n = gw * gh;
    // 1: under the brush, to be filled; 2: at its edge, the paper as it is
    // there.
    final kind = Uint8List(n);
    final edge = _grow(under, gw, gh, 2);
    for (var i = 0; i < n; i++) {
      if (edge[i] == 1) {
        kind[i] = known[i] == 1 ? 2 : 1;
      }
    }
    final seen = Uint8List(n);
    final cells = Int32List((2 * _around + 1) * (2 * _around + 1));
    void look(int i) {
      if (seen[i] == 1) {
        return;
      }
      seen[i] = 1;
      final count = _alike(i, known, cr, cg, cb, cells);
      r[i] = _middle(cr, cells, count);
      g[i] = _middle(cg, cells, count);
      b[i] = _middle(cb, cells, count);
    }

    final fr = Int32List(n);
    final fg = Int32List(n);
    final fb = Int32List(n);
    final vr = Int32List(8);
    final vg = Int32List(8);
    final vb = Int32List(8);
    final weight = Int64List(8);
    var blind = false;
    for (var i = 0; i < n; i++) {
      if (kind[i] != 1) {
        continue;
      }
      final x = i % gw;
      final y = i ~/ gw;
      var count = 0;
      for (var d = 0; d < 8; d++) {
        final step = _step[d];
        final a = _first(known, x, y, _dx[d], _dy[d]);
        final z = _first(known, x, y, -_dx[d], -_dy[d]);
        if (a == 0 && z == 0) {
          continue;
        }
        final from = i + a * (_dy[d] * gw + _dx[d]);
        final to = i - z * (_dy[d] * gw + _dx[d]);
        if (a != 0) {
          look(from);
        }
        if (z != 0) {
          look(to);
        }
        final int away;
        final int apart;
        if (a != 0 && z != 0) {
          vr[count] = (r[from] * z + r[to] * a) ~/ (a + z);
          vg[count] = (g[from] * z + g[to] * a) ~/ (a + z);
          vb[count] = (b[from] * z + b[to] * a) ~/ (a + z);
          away = math.max(1, 2 * a * z * step ~/ (a + z));
          apart =
              math.max(
                (r[from] - r[to]).abs(),
                math.max((g[from] - g[to]).abs(), (b[from] - b[to]).abs()),
              ) ~/
              16;
        } else {
          final only = a != 0 ? from : to;
          vr[count] = r[only];
          vg[count] = g[only];
          vb[count] = b[only];
          away = math.max(a, z) * step;
          apart = _oneSide;
        }
        weight[count] = (1 << 40) ~/ (away * (apart * apart + 36));
        count++;
      }
      if (count == 0) {
        kind[i] = 3;
        blind = true;
        continue;
      }
      // The answer most of the others agree with, and the mean of those.
      var best = 0;
      var most = -1;
      for (var k = 0; k < count; k++) {
        var sum = 0;
        for (var m = 0; m < count; m++) {
          if (_isNear(vr[k], vg[k], vb[k], vr[m], vg[m], vb[m])) {
            sum += weight[m];
          }
        }
        if (sum > most) {
          most = sum;
          best = k;
        }
      }
      var sr = 0;
      var sg = 0;
      var sb = 0;
      for (var m = 0; m < count; m++) {
        if (!_isNear(vr[best], vg[best], vb[best], vr[m], vg[m], vb[m])) {
          continue;
        }
        sr += vr[m] * weight[m];
        sg += vg[m] * weight[m];
        sb += vb[m] * weight[m];
      }
      fr[i] = sr ~/ most;
      fg[i] = sg ~/ most;
      fb[i] = sb ~/ most;
    }
    for (var i = 0; i < n; i++) {
      if (kind[i] == 2) {
        look(i);
      }
    }
    if (blind) {
      _blank(kind, seen, fr, fg, fb);
    }
    for (var i = 0; i < n; i++) {
      if (kind[i] != 1) {
        continue;
      }
      r[i] = fr[i];
      g[i] = fg[i];
      b[i] = fb[i];
    }
    _smooth(kind, steps: true);
    _smooth(kind, steps: false);
    _smooth(kind, steps: false);
  }

  /// Nothing to be seen from here: the paper as it mostly is, or white when
  /// there is none at all.
  void _blank(
    Uint8List kind,
    Uint8List seen,
    Int32List fr,
    Int32List fg,
    Int32List fb,
  ) {
    var sr = 0;
    var sg = 0;
    var sb = 0;
    var count = 0;
    for (var i = 0; i < kind.length; i++) {
      if (seen[i] == 0) {
        continue;
      }
      sr += r[i];
      sg += g[i];
      sb += b[i];
      count++;
    }
    for (var i = 0; i < kind.length; i++) {
      if (kind[i] != 3) {
        continue;
      }
      kind[i] = 1;
      fr[i] = count > 0 ? sr ~/ count : 255 * 16;
      fg[i] = count > 0 ? sg ~/ count : 255 * 16;
      fb[i] = count > 0 ? sb ~/ count : 255 * 16;
    }
  }

  /// How many steps it is to the first [known] cell that way; 0 when the
  /// picture ends before.
  int _first(Uint8List known, int x, int y, int dx, int dy) {
    var xx = x + dx;
    var yy = y + dy;
    var k = 1;
    while (xx >= 0 && xx < gw && yy >= 0 && yy < gh) {
      if (known[yy * gw + xx] == 1) {
        return k;
      }
      xx += dx;
      yy += dy;
      k++;
    }
    return 0;
  }

  /// The cells that tell what the paper is like at [i], the brush's edge:
  /// those around it that are like it. When hardly any is, there is a
  /// letter in it, and all of them have a say.
  int _alike(
    int i,
    Uint8List known,
    Int32List cr,
    Int32List cg,
    Int32List cb,
    Int32List cells,
  ) {
    final x = i % gw;
    final y = i ~/ gw;
    var around = 0;
    var count = 0;
    for (var round = 0; round < 2; round++) {
      for (
        var yy = math.max(0, y - _around);
        yy <= math.min(gh - 1, y + _around);
        yy++
      ) {
        for (
          var xx = math.max(0, x - _around);
          xx <= math.min(gw - 1, x + _around);
          xx++
        ) {
          final j = yy * gw + xx;
          if (known[j] == 0) {
            continue;
          }
          if (round == 0) {
            around++;
          }
          if (round == 1 || _isNear(cr[i], cg[i], cb[i], cr[j], cg[j], cb[j])) {
            cells[count++] = j;
          }
        }
      }
      if (round == 0) {
        if (count * 100 >= around * _support) {
          break;
        }
        count = 0;
      }
    }
    return count;
  }

  /// The middle one of what [map] says in the first [count] of [cells].
  static int _middle(Int32List map, Int32List cells, int count) {
    final sample = Int32List(count);
    for (var k = 0; k < count; k++) {
      sample[k] = map[cells[k]];
    }
    sample.sort();
    return sample[count ~/ 2];
  }

  /// The mean of the cells around: with [steps] only of those alike, so
  /// that an edge stays one.
  void _smooth(Uint8List kind, {required bool steps}) {
    final or = Int32List.fromList(r);
    final og = Int32List.fromList(g);
    final ob = Int32List.fromList(b);
    for (var i = 0; i < kind.length; i++) {
      if (kind[i] != 1) {
        continue;
      }
      final x = i % gw;
      final y = i ~/ gw;
      var sr = 0;
      var sg = 0;
      var sb = 0;
      var count = 0;
      for (var yy = math.max(0, y - 1); yy <= math.min(gh - 1, y + 1); yy++) {
        for (var xx = math.max(0, x - 1); xx <= math.min(gw - 1, x + 1); xx++) {
          final j = yy * gw + xx;
          if (kind[j] == 0) {
            continue;
          }
          if (steps && !_isNear(or[i], og[i], ob[i], or[j], og[j], ob[j])) {
            continue;
          }
          sr += or[j];
          sg += og[j];
          sb += ob[j];
          count++;
        }
      }
      r[i] = sr ~/ count;
      g[i] = sg ~/ count;
      b[i] = sb ~/ count;
    }
  }

  /// How dark the ink beside the stains is against its paper, of 255.
  int _inkAround(
    Uint32List px,
    int w,
    int h,
    Uint8List? all,
    Uint8List stains,
    Uint8List known,
    Int32List cr,
    Int32List cg,
    Int32List cb,
  ) {
    final dark = Int32List(256);
    var written = 0;
    var seen = 0;
    for (var i = 0; i < known.length; i++) {
      if (known[i] == 0) {
        continue;
      }
      final x0 = i % gw * cell;
      final y0 = i ~/ gw * cell;
      for (var y = y0; y < math.min(h, y0 + cell); y++) {
        for (var x = x0; x < math.min(w, x0 + cell); x++) {
          final at = y * w + x;
          if (_isCovered(all, stains, at)) {
            continue;
          }
          final s = _share(px[at], cr[i], cg[i], cb[i]);
          seen++;
          if (s < _written) {
            dark[s]++;
            written++;
          }
        }
      }
    }
    if (written * 200 < seen) {
      return _ink;
    }
    var left = written ~/ 4;
    for (var s = 0; s < _written; s++) {
      left -= dark[s];
      if (left < 0) {
        return s.clamp(_darkest, _palest);
      }
    }
    return _ink;
  }

  /// Runs [each] over every pixel that [cover] touches, with the paper's
  /// colour there.
  void across(int w, int h, Uint8List cover, _Each each) {
    for (var y = 0; y < h; y++) {
      place.row(y);
      for (var x = 0; x < w; x++) {
        final i = y * w + x;
        final c = cover[i];
        if (c == 0) {
          continue;
        }
        place.column(x);
        each(i, c, place.read(r), place.read(g), place.read(b));
      }
    }
  }
}

/// A pixel's place among cells, whose [read] mixes the four around it.
final class _Place {
  _Place(this._cell, this._gw, this._gh);

  final int _cell;
  final int _gw;
  final int _gh;
  int _y0 = 0;
  int _y1 = 0;
  int _ty = 0;
  int _x0 = 0;
  int _x1 = 0;
  int _tx = 0;

  void row(int y) {
    final f = math.max(0, (y * 2 + 1 - _cell) * 128 ~/ _cell);
    _y0 = math.min(f >> 8, _gh - 1) * _gw;
    _y1 = math.min((f >> 8) + 1, _gh - 1) * _gw;
    _ty = f & 255;
  }

  void column(int x) {
    final f = math.max(0, (x * 2 + 1 - _cell) * 128 ~/ _cell);
    _x0 = math.min(f >> 8, _gw - 1);
    _x1 = math.min((f >> 8) + 1, _gw - 1);
    _tx = f & 255;
  }

  int read(Int32List map) {
    final above = map[_y0 + _x0] * (256 - _tx) + map[_y0 + _x1] * _tx;
    final below = map[_y1 + _x0] * (256 - _tx) + map[_y1 + _x1] * _tx;
    return (above * (256 - _ty) + below * _ty) >> 16;
  }
}

// ── Stains ────────────────────────────────────────────────────────────────

/// What is written under [stains] on the clean paper of [map], without the
/// stain.
void _unstain(Uint32List px, int w, int h, Uint8List stains, _Paper map) {
  final ground = _Ground(px, w, h, stains, map);
  // Darker than this is ink, lighter than that is stain; in between, some
  // of each.
  final dark = map.ink + (255 - map.ink) * 30 ~/ 100;
  final light = map.ink + (255 - map.ink) * 65 ~/ 100;
  map.across(w, h, stains, (i, c, pr, pg, pb) {
    ground.at(i % w, i ~/ w);
    if (ground.stained == 0) {
      return;
    }
    final o = px[i];
    final r = math.min(
      255,
      ((o >> 16) & 0xFF) * 255 * 16 ~/ math.max(16, ground.r),
    );
    final g = math.min(
      255,
      ((o >> 8) & 0xFF) * 255 * 16 ~/ math.max(16, ground.g),
    );
    final b = math.min(255, (o & 0xFF) * 255 * 16 ~/ math.max(16, ground.b));
    final s = _asInk(r, g, b, ground.tinted);
    // As dark as the writing around here is writing, and stays as it is.
    final written =
        256 - ((s - map.ink) * 256 ~/ (dark - map.ink)).clamp(0, 256);
    if (written == 256) {
      return;
    }
    // How much of it is paper after all, of 256.
    final t = ((s - dark) * 256 ~/ (light - dark)).clamp(0, 256);
    final clean = t * t ~/ 256 * (768 - 2 * t) ~/ 256;
    // A stain only darkens. Where the paper is said to be darker than what
    // is there, something else at the brush's edge said so: it is what is
    // there.
    final share = _against(ground.r, ground.g, ground.b, pr, pg, pb);
    final own = ((share - 256) * 10).clamp(0, 256);
    int paper(int p, int there) => (p * (256 - own) + there * own) ~/ 256;
    px[i] = _blend(
      o,
      paper(pr, ground.r) * (r + (255 - r) * clean ~/ 256) ~/ 255,
      paper(pg, ground.g) * (g + (255 - g) * clean ~/ 256) ~/ 255,
      paper(pb, ground.b) * (b + (255 - b) * clean ~/ 256) ~/ 255,
      c * ground.stained ~/ 256 * (256 - written) ~/ 256,
    );
  });
}

/// The paper as it is under the stains, stain and all: how bright small
/// cells are, closed over the letters.
final class _Ground {
  _Ground(Uint32List px, this.w, this.h, Uint8List stains, _Paper paper)
    : cell = math.max(1, (math.max(w, h) + _fine ~/ 2) ~/ _fine) {
    gw = (w + cell - 1) ~/ cell;
    gh = (h + cell - 1) ~/ cell;
    final n = gw * gh;
    _maps = [Int32List(n), Int32List(n), Int32List(n)];
    _place = _Place(cell, gw, gh);
    final under = Uint8List(n);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        if (stains[y * w + x] != 0) {
          under[y ~/ cell * gw + x ~/ cell] = 1;
        }
      }
    }
    final near = _grow(under, gw, gh, 2 * _letters + 1);
    final bright = Int32List(256);
    for (var i = 0; i < n; i++) {
      if (near[i] == 0) {
        continue;
      }
      final x0 = i % gw * cell;
      final y0 = i ~/ gw * cell;
      final x1 = math.min(w, x0 + cell);
      final y1 = math.min(h, y0 + cell);
      bright.fillRange(0, 256, 0);
      for (var y = y0; y < y1; y++) {
        for (var x = x0; x < x1; x++) {
          bright[_lum(px[y * w + x])]++;
        }
      }
      final from = _paperFrom(bright, (x1 - x0) * (y1 - y0));
      var sr = 0;
      var sg = 0;
      var sb = 0;
      var sum = 0;
      for (var y = y0; y < y1; y++) {
        for (var x = x0; x < x1; x++) {
          final c = px[y * w + x];
          if (_lum(c) < from) {
            continue;
          }
          sr += (c >> 16) & 0xFF;
          sg += (c >> 8) & 0xFF;
          sb += c & 0xFF;
          sum++;
        }
      }
      _maps[0][i] = (sr * 16 + sum ~/ 2) ~/ sum;
      _maps[1][i] = (sg * 16 + sum ~/ 2) ~/ sum;
      _maps[2][i] = (sb * 16 + sum ~/ 2) ~/ sum;
    }
    // Whole colours, not channel by channel: paper has less blue in it than
    // a blue stamp.
    final light = Int32List(n);
    for (var i = 0; i < n; i++) {
      light[i] = 299 * _maps[0][i] + 587 * _maps[1][i] + 114 * _maps[2][i];
    }
    // The rim of a coffee stain and its drops are no wider than letters, and
    // ground all the same.
    final from = _closed(light, near, _letters);
    final brown = Uint8List(n);
    _stain = _stains(_closed(light, near, _stroke), near, paper, from, brown);
    final beside = _grow(brown, gw, gh, 1);
    _tint = Int32List.fromList([for (final here in beside) here * 256]);
    for (var k = 0; k < 3; k++) {
      final map = _maps[k];
      _maps[k] = Int32List.fromList([for (final i in from) map[i]]);
    }
  }

  final int w;
  final int h;
  final int cell;
  late final int gw;
  late final int gh;
  late final List<Int32List> _maps;
  late final Int32List _stain;
  late final Int32List _tint;
  late final _Place _place;
  int _row = -1;
  int r = 0;
  int g = 0;
  int b = 0;

  /// Whether there is a stain, or one close by, of 256 …
  int stained = 0;

  /// … and whether it is brown right here.
  int tinted = 0;

  /// Where there is a stain, or one close by, of 256 for every cell: it is
  /// wider than a stroke of the pen ([narrow] is the ground without those),
  /// lighter than ink, and not the soft rim of a letter.
  ///
  /// Marks the [brown] ones, whose colour is the ground there ([from]). A
  /// brown line is one of them when it runs along a stain, as the rim of a
  /// coffee stain does; the golden frame of a certificate has paper on
  /// either side.
  ///
  /// What is as dark as ink and wider than letters is a coloured heading,
  /// and keeps its colour even beside a stain.
  Int32List _stains(
    Int32List narrow,
    Uint8List near,
    _Paper paper,
    Int32List from,
    Uint8List brown,
  ) {
    final n = near.length;
    final found = Int32List(n);
    final ink = Uint8List(n);
    final line = Uint8List(n);
    final pale = Uint8List(n);
    final solid = Uint8List(n);
    final sheet = [Int32List(n), Int32List(n), Int32List(n)];
    final light = Int32List(n);
    for (var i = 0; i < n; i++) {
      if (near[i] == 0) {
        continue;
      }
      paper.place
        ..row(math.min(h - 1, i ~/ gw * cell + cell ~/ 2))
        ..column(math.min(w - 1, i % gw * cell + cell ~/ 2));
      sheet[0][i] = math.max(1, paper.place.read(paper.r));
      sheet[1][i] = math.max(1, paper.place.read(paper.g));
      sheet[2][i] = math.max(1, paper.place.read(paper.b));
      light[i] = 299 * sheet[0][i] + 587 * sheet[1][i] + 114 * sheet[2][i];
    }
    // Where the brush ends on a coloured heading, the paper is said to be
    // half of its colour: what is ink shows against the lightest paper close
    // by.
    final lit = Int32List.fromList([for (var i = 0; i < n; i++) i]);
    _slide(lit, light, near, _far, up: true);
    int share(int j, int k, int i) => _maps[k][j] * 256 ~/ sheet[k][i];
    bool isInk(int j, int i) =>
        _asInk(share(j, 0, i), share(j, 1, i), share(j, 2, i), 256) < _inky;
    for (var i = 0; i < n; i++) {
      if (near[i] == 0) {
        continue;
      }
      if (isInk(from[i], lit[i])) {
        solid[i] = 1;
      }
      if (isInk(i, lit[i])) {
        ink[i] = 1;
      } else if (_brown(share(i, 0, i), share(i, 1, i), share(i, 2, i)) >=
          128) {
        line[i] = 1;
      }
      final j = narrow[i];
      if (isInk(j, lit[i])) {
        continue;
      }
      final r = share(j, 0, i);
      final g = share(j, 1, i);
      final b = share(j, 2, i);
      final left = math.min(r, math.min(g, b));
      found[i] = ((_stained - left) * 32).clamp(0, 256);
      if (found[i] > 0) {
        pale[i] = 1;
      }
      if (_brown(r, g, b) < 128) {
        continue;
      }
      brown[i] = 1;
      from[i] = j;
    }
    final along = _grow(pale, gw, gh, 1);
    for (var i = 0; i < n; i++) {
      if (brown[i] == 1 || line[i] == 0 || along[i] == 0) {
        continue;
      }
      brown[i] = 1;
      from[i] = i;
    }
    final rim = _grow(ink, gw, gh, _rim);
    for (var i = 0; i < n; i++) {
      if (rim[i] == 1) {
        found[i] = 0;
      }
    }
    final most = Int32List.fromList([for (var i = 0; i < n; i++) i]);
    _slide(most, found, near, _beside, up: true);
    final heading = _grow(solid, gw, gh, 1);
    // The mean of the cells around, so that it ends softly.
    final out = Int32List(n);
    for (var i = 0; i < n; i++) {
      if (near[i] == 0) {
        continue;
      }
      final row = i ~/ gw;
      final column = i % gw;
      var sum = 0;
      var count = 0;
      for (var y = math.max(0, row - 1); y <= math.min(gh - 1, row + 1); y++) {
        for (
          var x = math.max(0, column - 1);
          x <= math.min(gw - 1, column + 1);
          x++
        ) {
          if (heading[y * gw + x] == 0) {
            sum += found[most[y * gw + x]];
          }
          count++;
        }
      }
      out[i] = sum ~/ count;
    }
    return out;
  }

  /// Which cell each takes its colour from, once what is dark and no wider
  /// than [by] cells to either side is closed over.
  Int32List _closed(Int32List light, Uint8List near, int by) {
    final from = Int32List.fromList([for (var i = 0; i < light.length; i++) i]);
    _slide(from, light, near, by, up: true);
    _slide(from, light, near, by, up: false);
    return from;
  }

  /// Which cell has the most ([up]) or the least [light] of those [near]
  /// within [by] cells, across and then down.
  void _slide(
    Int32List from,
    Int32List light,
    Uint8List near,
    int by, {
    required bool up,
  }) {
    bool beats(int i, int v) => up ? light[i] > light[v] : light[i] < light[v];
    final pass = Int32List.fromList(from);
    for (var i = 0; i < from.length; i++) {
      if (near[i] == 0) {
        continue;
      }
      var v = from[i];
      final end = i + math.min<int>(by, gw - 1 - i % gw);
      for (var j = i - math.min<int>(by, i % gw); j <= end; j++) {
        if (near[j] != 0 && beats(from[j], v)) {
          v = from[j];
        }
      }
      pass[i] = v;
    }
    for (var i = 0; i < from.length; i++) {
      if (near[i] == 0) {
        continue;
      }
      var v = pass[i];
      final end = math.min(by, gh - 1 - i ~/ gw);
      for (var k = -math.min(by, i ~/ gw); k <= end; k++) {
        final j = i + k * gw;
        if (near[j] != 0 && beats(pass[j], v)) {
          v = pass[j];
        }
      }
      from[i] = v;
    }
  }

  /// Reads the ground at a pixel into [r], [g] and [b], 16ths of a level,
  /// [stained] and [tinted].
  void at(int x, int y) {
    if (y != _row) {
      _place.row(y);
      _row = y;
    }
    _place.column(x);
    stained = _place.read(_stain);
    if (stained == 0) {
      return;
    }
    tinted = _place.read(_tint);
    r = _place.read(_maps[0]);
    g = _place.read(_maps[1]);
    b = _place.read(_maps[2]);
  }
}

// ── Small things ──────────────────────────────────────────────────────────

bool _isCovered(Uint8List? all, Uint8List? stains, int i) =>
    (all != null && all[i] != 0) || (stains != null && stains[i] != 0);

/// [c] of 255 the colour ([r], [g], [b]; 16ths of a level), the rest [old].
int _blend(int old, int r, int g, int b, int c) {
  int mix(int was, int now) =>
      (was * 16 * (255 - c) + math.min(now, 255 * 16) * c + 2040) ~/ 4080;
  return (old & 0xFF000000) |
      (mix((old >> 16) & 0xFF, r) << 16) |
      (mix((old >> 8) & 0xFF, g) << 8) |
      mix(old & 0xFF, b);
}

/// The luminance from which a pixel is the paper of its cell: a step under
/// the bright quarter.
int _paperFrom(Int32List bright, int count) {
  var left = count ~/ 4;
  var l = 255;
  while (l > 0) {
    left -= bright[l];
    if (left < 0) {
      break;
    }
    l--;
  }
  return l - math.max(8, l ~/ 10);
}

/// The channel of [c] that is furthest below the paper ([r], [g], [b]; 16ths
/// of a level), of 255.
int _share(int c, int r, int g, int b) => math.min(
  255,
  math.min(
    ((c >> 16) & 0xFF) * 255 * 16 ~/ math.max(16, r),
    math.min(
      ((c >> 8) & 0xFF) * 255 * 16 ~/ math.max(16, g),
      (c & 0xFF) * 255 * 16 ~/ math.max(16, b),
    ),
  ),
);

/// How light a ground ([r], [g], [b]) is against the paper around the brush,
/// of 256: its darkest channel.
int _against(int r, int g, int b, int pr, int pg, int pb) => math.min(
  r * 256 ~/ math.max(1, pr),
  math.min(g * 256 ~/ math.max(1, pg), b * 256 ~/ math.max(1, pb)),
);

/// How light a colour is if it is ink: its darkest channel. Where there may
/// be a brown stain ([tinted], of 256) it is the red of a brown one: coffee
/// takes as much blue from the paper as ink, and hardly any red. Elsewhere
/// brown is print, the golden frame of a certificate.
int _asInk(int r, int g, int b, int tinted) {
  final s = math.min(r, math.min(g, b));
  return tinted == 0 ? s : s + (r - s) * _brown(r, g, b) ~/ 256 * tinted ~/ 256;
}

/// How brown or yellow a colour is, of 256: more red than blue, too much
/// green in it for red ink, and a little red gone too, which orange print
/// leaves as it is, but not much of it, as in brown print.
int _brown(int r, int g, int b) {
  final warm = ((r - b - _warm) * 10).clamp(0, 256);
  final red = ((4 * (r - g) - 3 * (r - b)) * 8).clamp(0, 256);
  final orange = ((r - g - _orange - 3 * (256 - r)) * 8).clamp(0, 256);
  final pale = ((r - _deep) * 10).clamp(0, 256);
  return warm * (256 - red) ~/ 256 * (256 - orange) ~/ 256 * pale ~/ 256;
}

/// Whether two colours (16ths of a level) are the same paper, a little
/// shade aside.
bool _isNear(int r, int g, int b, int rr, int gg, int bb) {
  final top = math.max(
    math.max(r, math.max(g, b)),
    math.max(rr, math.max(gg, bb)),
  );
  return math.max((r - rr).abs(), math.max((g - gg).abs(), (b - bb).abs())) <=
      math.max(6 * 16, top * 6 ~/ 100);
}

/// [map] with every 1 in it grown by [by] cells to all sides.
Uint8List _grow(Uint8List map, int gw, int gh, int by) {
  final pass = Uint8List(map.length);
  for (var i = 0; i < map.length; i++) {
    if (map[i] != 1) {
      continue;
    }
    final end = i + math.min<int>(by, gw - 1 - i % gw);
    for (var j = i - math.min<int>(by, i % gw); j <= end; j++) {
      pass[j] = 1;
    }
  }
  final out = Uint8List(map.length);
  for (var i = 0; i < map.length; i++) {
    if (pass[i] != 1) {
      continue;
    }
    final end = math.min(by, gh - 1 - i ~/ gw);
    for (var k = -math.min(by, i ~/ gw); k <= end; k++) {
      out[i + k * gw] = 1;
    }
  }
  return out;
}

int _lum(int c) =>
    (299 * ((c >> 16) & 0xFF) + 587 * ((c >> 8) & 0xFF) + 114 * (c & 0xFF)) ~/
    1000;

/// Along the longer edge: the paper's cells, and the finer ones a stain is
/// read with.
const _cells = 192;
const _fine = 384;

/// How many cells around the brush's edge tell what the paper is like there.
const _around = 5;

/// Percent of those cells that have to be like the one at the edge.
const _support = 10;

/// Fine cells a letter or a line can be wide on either side of its middle …
const _letters = 4;

/// … and a stroke of the pen.
const _stroke = 1;

/// Of 256: a ground lighter than this against the paper around the brush is
/// no stain …
const _stained = 243;

/// … one darker than this is ink, and so are this many cells beside it.
const _inky = 115;
const _rim = 2;

/// So much more red than blue is brown, not the shade of a lamp.
const _warm = 26;

/// So much more red than green is orange, unless red is missing as well.
const _orange = 46;

/// Coffee, tea and rust leave more than this of the paper's red.
const _deep = 155;

/// Fine cells within which paper is looked for that no heading has tinted.
const _far = 6;

/// Fine cells a stain reaches further than it shows.
const _beside = 5;

/// An answer from one side only counts as if two had been this far apart.
const _oneSide = 12;

/// Of 255: writing is darker than this against its paper …
const _written = 209;

/// … as dark as this when there is none around …
const _ink = 76;

/// … and believed within these.
const _darkest = 38;
const _palest = 191;

/// Eight lines through a cell, and how long a step on each is, in tenths.
const _dx = [1, 0, 1, 1, 2, 1, 2, 1];
const _dy = [0, 1, 1, -1, 1, 2, -1, -2];
const _step = [10, 10, 14, 14, 22, 22, 22, 22];
