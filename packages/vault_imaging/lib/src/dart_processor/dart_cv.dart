/// Reference kernels for the Phase 8 deterministic CV ops, in Dart over
/// `package:image` (§13 "each `ImageOp` against the deterministic
/// reference"): the same maths as the Kotlin `CvOps` — a DLT homography
/// solved by Gaussian elimination, an inverse-mapped bilinear warp whose
/// output follows the quad's edge lengths, and a bilateral denoise with
/// `sigmaS = radius`, `sigmaR = 0.12` on Rec.601 luminance.
///
/// Slow by design (Dart, per pixel); this is the oracle and the fallback,
/// never the production path (R2, M10).
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:vault_domain/vault_domain.dart';

/// Output size for a warp: the quad's mean horizontal and vertical edge
/// lengths in source pixels, so a recipe recorded at any decode scale
/// yields a proportional rectangle.
({int width, int height}) warpOutputSize(Quad quad, int w, int h) {
  final c = quad.corners;
  double dist(int i, int j) {
    final dx = (c[j].x - c[i].x) * w;
    final dy = (c[j].y - c[i].y) * h;
    return math.sqrt(dx * dx + dy * dy);
  }

  final width = (dist(0, 1) + dist(3, 2)) / 2;
  final height = (dist(0, 3) + dist(1, 2)) / 2;
  return (
    width: math.max(1, width.round()),
    height: math.max(1, height.round()),
  );
}

/// Solves the homography mapping four `src` points onto four `dst`
/// points (row-major 3×3, `h[8] == 1`).
List<double> homography(List<double> src, List<double> dst) {
  final a = List.generate(8, (_) => List<double>.filled(9, 0));
  for (var i = 0; i < 4; i++) {
    final x = src[i * 2];
    final y = src[i * 2 + 1];
    final u = dst[i * 2];
    final v = dst[i * 2 + 1];
    a[i * 2] = [x, y, 1, 0, 0, 0, -u * x, -u * y, u];
    a[i * 2 + 1] = [0, 0, 0, x, y, 1, -v * x, -v * y, v];
  }
  for (var col = 0; col < 8; col++) {
    var pivot = col;
    for (var row = col + 1; row < 8; row++) {
      if (a[row][col].abs() > a[pivot][col].abs()) {
        pivot = row;
      }
    }
    final tmp = a[col];
    a[col] = a[pivot];
    a[pivot] = tmp;
    final div = a[col][col];
    if (div.abs() <= 1e-12) {
      throw const FormatException('degenerate point configuration');
    }
    for (var j = col; j < 9; j++) {
      a[col][j] /= div;
    }
    for (var row = 0; row < 8; row++) {
      if (row == col) {
        continue;
      }
      final f = a[row][col];
      for (var j = col; j < 9; j++) {
        a[row][j] -= f * a[col][j];
      }
    }
  }
  return [for (var i = 0; i < 8; i++) a[i][8], 1];
}

/// Perspective-corrects [image] to [quad] (normalised, clockwise from
/// top-left). Out-of-frame samples are opaque white, like the native
/// warp.
img.Image perspective(img.Image image, Quad quad) {
  final w = image.width;
  final h = image.height;
  final quadPx = <double>[
    for (final p in quad.corners) ...[p.x * w, p.y * h],
  ];
  final out = warpOutputSize(quad, w, h);
  final dst = <double>[
    0,
    0,
    out.width.toDouble(),
    0,
    out.width.toDouble(),
    out.height.toDouble(),
    0,
    out.height.toDouble(),
  ];
  final hInv = homography(dst, quadPx);
  final result = img.Image(width: out.width, height: out.height);
  for (var y = 0; y < out.height; y++) {
    for (var x = 0; x < out.width; x++) {
      final dx = x + 0.5;
      final dy = y + 0.5;
      final denom = hInv[6] * dx + hInv[7] * dy + hInv[8];
      final sx = (hInv[0] * dx + hInv[1] * dy + hInv[2]) / denom;
      final sy = (hInv[3] * dx + hInv[4] * dy + hInv[5]) / denom;
      final (r, g, b, a) = _bilinear(image, sx - 0.5, sy - 0.5);
      result.setPixelRgba(x, y, r, g, b, a);
    }
  }
  return result;
}

(int, int, int, int) _bilinear(img.Image src, double fx, double fy) {
  final x0 = fx.floor();
  final y0 = fy.floor();
  if (x0 < -1 || y0 < -1 || x0 >= src.width || y0 >= src.height) {
    return (255, 255, 255, 255);
  }
  final tx = fx - x0;
  final ty = fy - y0;
  (int, int, int, int) px(int x, int y) {
    if (x < 0 || y < 0 || x >= src.width || y >= src.height) {
      return (255, 255, 255, 255);
    }
    final p = src.getPixel(x, y);
    return (p.r.toInt(), p.g.toInt(), p.b.toInt(), p.a.toInt());
  }

  final c00 = px(x0, y0);
  final c10 = px(x0 + 1, y0);
  final c01 = px(x0, y0 + 1);
  final c11 = px(x0 + 1, y0 + 1);
  int channel(int v00, int v10, int v01, int v11) {
    final top = v00 + (v10 - v00) * tx;
    final bottom = v01 + (v11 - v01) * tx;
    return (top + (bottom - top) * ty).round().clamp(0, 255);
  }

  return (
    channel(c00.$1, c10.$1, c01.$1, c11.$1),
    channel(c00.$2, c10.$2, c01.$2, c11.$2),
    channel(c00.$3, c10.$3, c01.$3, c11.$3),
    channel(c00.$4, c10.$4, c01.$4, c11.$4),
  );
}

/// The kernel radius a strength stands for (1 / 2 / 3).
int denoiseRadius(DenoiseStrength strength) => switch (strength) {
  DenoiseStrength.light => 1,
  DenoiseStrength.medium => 2,
  DenoiseStrength.strong => 3,
};

/// Bilateral filter: spatial Gaussian × range Gaussian on the luminance
/// difference, alpha carried through untouched.
img.Image denoise(img.Image image, DenoiseStrength strength) {
  final radius = denoiseRadius(strength);
  final w = image.width;
  final h = image.height;
  final sigmaS = radius.toDouble();
  const sigmaR = 0.12;
  final spatial = [
    for (var d = 0; d <= radius; d++)
      math.exp(-(d * d) / (2 * sigmaS * sigmaS)),
  ];
  final range = [
    for (var d = 0; d < 256; d++)
      math.exp(-((d / 255) * (d / 255)) / (2 * sigmaR * sigmaR)),
  ];
  final lum = List<int>.filled(w * h, 0);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = image.getPixel(x, y);
      lum[y * w + x] = (0.299 * p.r + 0.587 * p.g + 0.114 * p.b).round();
    }
  }
  final result = img.Image(width: w, height: h, numChannels: 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final centerLum = lum[y * w + x];
      var wSum = 0.0;
      var r = 0.0;
      var g = 0.0;
      var b = 0.0;
      for (var dy = -radius; dy <= radius; dy++) {
        final yy = (y + dy).clamp(0, h - 1);
        for (var dx = -radius; dx <= radius; dx++) {
          final xx = (x + dx).clamp(0, w - 1);
          final p = image.getPixel(xx, yy);
          final weight =
              spatial[dx.abs()] *
              spatial[dy.abs()] *
              range[(lum[yy * w + xx] - centerLum).abs()];
          wSum += weight;
          r += p.r * weight;
          g += p.g * weight;
          b += p.b * weight;
        }
      }
      result.setPixelRgba(
        x,
        y,
        (r / wSum).round().clamp(0, 255),
        (g / wSum).round().clamp(0, 255),
        (b / wSum).round().clamp(0, 255),
        image.getPixel(x, y).a.toInt(),
      );
    }
  }
  return result;
}

// ── Background replacement (border flood fill) ─────────────────────────

/// Replaces the background with [spec]'s colour, the reference kernel for
/// `BackgroundOp` with [BackgroundMethod.floodFill] — the same integer
/// arithmetic as the Kotlin `CvOps.replaceBackground`, so a version made
/// on either pipeline re-materializes on the other:
///
///  1. the seed is the integer mean of the frame's border pixels;
///  2. a 4-connected region grows inward from every border pixel whose
///     squared RGB distance to the seed is within
///     `3 * t²`, `t = round(tolerance * 255)`;
///  3. that mask is box-blurred by `round(blurRadius)` (separable,
///     integer means) so the cut-out edge is not a staircase;
///  4. each pixel is mixed toward the new colour by the blurred mask:
///     `(orig * (255 - a) + colour * a) ~/ 255`.
///
/// A subject touching the border keeps whatever the fill reaches — the
/// op is honest about being arithmetic, not understanding.
img.Image replaceBackground(img.Image image, BackgroundSpec spec) {
  final w = image.width;
  final h = image.height;
  if (w < 2 || h < 2) {
    return image;
  }
  final px = Int32List(w * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = image.getPixel(x, y);
      px[y * w + x] = (p.r.toInt() << 16) | (p.g.toInt() << 8) | p.b.toInt();
    }
  }
  final mask = backgroundMask(px, w, h, spec.tolerance);
  final blurred = boxBlurMask(mask, w, h, spec.blurRadius.round());
  final cr = (spec.color >> 16) & 0xFF;
  final cg = (spec.color >> 8) & 0xFF;
  final cb = spec.color & 0xFF;
  final result = img.Image(width: w, height: h, numChannels: 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = y * w + x;
      final a = blurred[i];
      final rgb = px[i];
      result.setPixelRgba(
        x,
        y,
        (((rgb >> 16) & 0xFF) * (255 - a) + cr * a) ~/ 255,
        (((rgb >> 8) & 0xFF) * (255 - a) + cg * a) ~/ 255,
        ((rgb & 0xFF) * (255 - a) + cb * a) ~/ 255,
        image.getPixel(x, y).a.toInt(),
      );
    }
  }
  return result;
}

/// 255 where the border flood fill reached, 0 elsewhere.
Uint8List backgroundMask(Int32List px, int w, int h, double tolerance) {
  var sumR = 0;
  var sumG = 0;
  var sumB = 0;
  var count = 0;
  void sample(int i) {
    final c = px[i];
    sumR += (c >> 16) & 0xFF;
    sumG += (c >> 8) & 0xFF;
    sumB += c & 0xFF;
    count++;
  }

  for (var x = 0; x < w; x++) {
    sample(x);
    sample((h - 1) * w + x);
  }
  for (var y = 1; y < h - 1; y++) {
    sample(y * w);
    sample(y * w + w - 1);
  }
  final seedR = sumR ~/ count;
  final seedG = sumG ~/ count;
  final seedB = sumB ~/ count;
  final t = (tolerance.clamp(0.0, 1.0) * 255).round();
  final maxSq = 3 * t * t;

  bool near(int i) {
    final c = px[i];
    final dr = ((c >> 16) & 0xFF) - seedR;
    final dg = ((c >> 8) & 0xFF) - seedG;
    final db = (c & 0xFF) - seedB;
    return dr * dr + dg * dg + db * db <= maxSq;
  }

  final mask = Uint8List(w * h);
  // A FIFO over indices: a plain list with a read cursor, so the order
  // is the same everywhere and nothing is visited twice.
  final queue = Int32List(w * h);
  var head = 0;
  var tail = 0;
  void push(int i) {
    if (mask[i] == 0 && near(i)) {
      mask[i] = 255;
      queue[tail++] = i;
    }
  }

  for (var x = 0; x < w; x++) {
    push(x);
    push((h - 1) * w + x);
  }
  for (var y = 1; y < h - 1; y++) {
    push(y * w);
    push(y * w + w - 1);
  }
  while (head < tail) {
    final i = queue[head++];
    final x = i % w;
    final y = i ~/ w;
    if (x > 0) {
      push(i - 1);
    }
    if (x < w - 1) {
      push(i + 1);
    }
    if (y > 0) {
      push(i - w);
    }
    if (y < h - 1) {
      push(i + w);
    }
  }
  return mask;
}

/// Separable box blur over a 0..255 mask, integer means (truncated), so
/// both pipelines land on the same byte.
Uint8List boxBlurMask(Uint8List mask, int w, int h, int radius) {
  if (radius <= 0) {
    return mask;
  }
  final r = radius.clamp(1, 16);
  final pass = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      var sum = 0;
      var n = 0;
      for (var dx = -r; dx <= r; dx++) {
        final xx = (x + dx).clamp(0, w - 1);
        sum += mask[y * w + xx];
        n++;
      }
      pass[y * w + x] = sum ~/ n;
    }
  }
  final out = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      var sum = 0;
      var n = 0;
      for (var dy = -r; dy <= r; dy++) {
        final yy = (y + dy).clamp(0, h - 1);
        sum += pass[yy * w + x];
        n++;
      }
      out[y * w + x] = sum ~/ n;
    }
  }
  return out;
}

// ── Thumb impression cleanup ───────────────────────────────────────────

/// Paper level at or above this is pure white (`CvOps.PAPER`).
const thumbPaper = 230;

/// Output darker than this counts as ink for the crop (`CvOps.INK`).
const thumbInk = 160;

/// The paper-estimate block: about 1/48 of the shorter side, ≥ 8 px.
int thumbBlockFor(int w, int h) => math.max(8, math.min(w, h) ~/ 48);

/// `FilterOp('thumb')`: a photo of an inked thumb pressed on paper becomes
/// dark ridges on pure white, cropped to a square around the print. The
/// same integer arithmetic as Kotlin `CvOps.thumbImpression`, line for
/// line: luminance → per-block paper maximum, smoothed twice and read back
/// bilinearly → divide (flattens shadows) → stretch the darkest 2 % to
/// black and paper to white → a square 1.3× the inked rows/columns'
/// extent, white beyond the photo. No ink found → no crop.
img.Image thumbImpression(img.Image image) {
  final w = image.width;
  final h = image.height;
  final n = w * h;
  final lum = Int32List(n);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = image.getPixel(x, y);
      lum[y * w + x] =
          (299 * p.r.toInt() + 587 * p.g.toInt() + 114 * p.b.toInt()) ~/ 1000;
    }
  }
  final b = thumbBlockFor(w, h);
  final gw = (w + b - 1) ~/ b;
  final gh = (h + b - 1) ~/ b;
  var grid = Int32List(gw * gh);
  for (var y = 0; y < h; y++) {
    final gy = y ~/ b;
    for (var x = 0; x < w; x++) {
      final gi = gy * gw + x ~/ b;
      final v = lum[y * w + x];
      if (v > grid[gi]) {
        grid[gi] = v;
      }
    }
  }
  for (var k = 0; k < 2; k++) {
    grid = _boxBlurGrid(grid, gw, gh);
  }
  final norm = Int32List(n);
  final hist = Int32List(256);
  for (var y = 0; y < h; y++) {
    var fy = ((y * 2 - b + 1) * 128) ~/ b;
    if (fy < 0) {
      fy = 0;
    }
    var iy = fy >> 8;
    final ty = fy & 255;
    if (iy > gh - 1) {
      iy = gh - 1;
    }
    final iy1 = math.min(iy + 1, gh - 1);
    for (var x = 0; x < w; x++) {
      var fx = ((x * 2 - b + 1) * 128) ~/ b;
      if (fx < 0) {
        fx = 0;
      }
      var ix = fx >> 8;
      final tx = fx & 255;
      if (ix > gw - 1) {
        ix = gw - 1;
      }
      final ix1 = math.min(ix + 1, gw - 1);
      final top = grid[iy * gw + ix] * (256 - tx) + grid[iy * gw + ix1] * tx;
      final bottom =
          grid[iy1 * gw + ix] * (256 - tx) + grid[iy1 * gw + ix1] * tx;
      final paper = math.max(1, (top * (256 - ty) + bottom * ty) >> 16);
      final v = math.min(255, lum[y * w + x] * 255 ~/ paper);
      norm[y * w + x] = v;
      hist[v]++;
    }
  }
  final cut = n * 2 ~/ 100;
  var lo = 0;
  var seen = 0;
  while (lo < 255 && seen + hist[lo] <= cut) {
    seen += hist[lo];
    lo++;
  }
  if (lo > thumbPaper - 20) {
    lo = thumbPaper - 20;
  }
  final out = Uint8List(n);
  final inkRows = Int32List(h);
  final inkCols = Int32List(w);
  for (var i = 0; i < n; i++) {
    final v = norm[i];
    final g = v >= thumbPaper
        ? 255
        : v <= lo
        ? 0
        : (v - lo) * 255 ~/ (thumbPaper - lo);
    out[i] = g;
    if (g < thumbInk) {
      inkRows[i ~/ w]++;
      inkCols[i % w]++;
    }
  }
  final rowNeed = math.max(2, w ~/ 200);
  final colNeed = math.max(2, h ~/ 200);
  final top = inkRows.indexWhere((c) => c >= rowNeed);
  final left = inkCols.indexWhere((c) => c >= colNeed);
  if (top < 0 || left < 0) {
    return _grey(out, w, h);
  }
  final bottom = inkRows.lastIndexWhere((c) => c >= rowNeed);
  final right = inkCols.lastIndexWhere((c) => c >= colNeed);
  final side = math.max(
    32,
    math.max(right - left + 1, bottom - top + 1) * 13 ~/ 10,
  );
  final cx = (left + right) ~/ 2;
  final cy = (top + bottom) ~/ 2;
  final x0 = cx - side ~/ 2;
  final y0 = cy - side ~/ 2;
  final square = Uint8List(side * side)..fillRange(0, side * side, 255);
  for (var y = 0; y < side; y++) {
    final sy = y0 + y;
    if (sy < 0 || sy >= h) {
      continue;
    }
    for (var x = 0; x < side; x++) {
      final sx = x0 + x;
      if (sx < 0 || sx >= w) {
        continue;
      }
      square[y * side + x] = out[sy * w + sx];
    }
  }
  return _grey(square, side, side);
}

img.Image _grey(Uint8List values, int w, int h) {
  final result = img.Image(width: w, height: h, numChannels: 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final v = values[y * w + x];
      result.setPixelRgba(x, y, v, v, v, 255);
    }
  }
  return result;
}

/// 3×3 box mean over a grid, edges clamped (`CvOps.boxBlurGrid`).
Int32List _boxBlurGrid(Int32List g, int gw, int gh) {
  final out = Int32List(g.length);
  for (var y = 0; y < gh; y++) {
    for (var x = 0; x < gw; x++) {
      var sum = 0;
      for (var dy = -1; dy <= 1; dy++) {
        final yy = math.min(gh - 1, math.max(0, y + dy));
        for (var dx = -1; dx <= 1; dx++) {
          final xx = math.min(gw - 1, math.max(0, x + dx));
          sum += g[yy * gw + xx];
        }
      }
      out[y * gw + x] = sum ~/ 9;
    }
  }
  return out;
}
