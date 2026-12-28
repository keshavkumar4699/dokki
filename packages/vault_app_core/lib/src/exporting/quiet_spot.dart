/// Finds room on a paper for a signature (2026-12-28): the emptiest place
/// it fits in, and among equally empty ones the one nearest to the
/// bottom-right corner, where people sign.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:vault_domain/vault_domain.dart';

/// Where to put a box of [boxWidth] × [boxHeight] — shares of the picture —
/// on a picture given as [luma]: one byte a pixel, 0 black to 255 white,
/// row by row. It stays inside [within].
///
/// A place with print, lines or dark colour under it is a bad one: ink on
/// it could not be read.
({double left, double top}) quietSpot(
  Uint8List luma, {
  required int width,
  required int height,
  required double boxWidth,
  required double boxHeight,
  RectN within = const RectN(_margin, _margin, 1 - _margin, 1 - _margin),
}) {
  assert(luma.length >= width * height, 'a byte for every pixel');
  // What is under the box, for every box at once.
  final sums = Uint32List((width + 1) * (height + 1));
  for (var y = 0; y < height; y++) {
    var row = 0;
    for (var x = 0; x < width; x++) {
      final i = y * width + x;
      final here = luma[i];
      final right = x + 1 < width ? luma[i + 1] : here;
      final below = y + 1 < height ? luma[i + width] : here;
      if (here < _dark || (here - right).abs() + (here - below).abs() > _edge) {
        row++;
      }
      sums[(y + 1) * (width + 1) + x + 1] = sums[y * (width + 1) + x + 1] + row;
    }
  }
  double busy(double left, double top) {
    final x0 = (left * width).floor().clamp(0, width);
    final y0 = (top * height).floor().clamp(0, height);
    final x1 = ((left + boxWidth) * width).ceil().clamp(x0, width);
    final y1 = ((top + boxHeight) * height).ceil().clamp(y0, height);
    final area = (x1 - x0) * (y1 - y0);
    if (area == 0) {
      return 1;
    }
    final w = width + 1;
    return (sums[y1 * w + x1] -
            sums[y0 * w + x1] -
            sums[y1 * w + x0] +
            sums[y0 * w + x0]) /
        area;
  }

  // Too large for the room there is: as far to the right and down as it
  // goes.
  final lastLeft = math.max<double>(0, within.right - boxWidth);
  final lastTop = math.max<double>(0, within.bottom - boxHeight);
  final firstLeft = math.min(within.left, lastLeft);
  final firstTop = math.min(within.top, lastTop);
  var best = (left: lastLeft, top: lastTop);
  var least = double.infinity;
  for (var i = 0; i <= _steps; i++) {
    for (var j = 0; j <= _steps; j++) {
      final left = lastLeft - (lastLeft - firstLeft) * i / _steps;
      final top = lastTop - (lastTop - firstTop) * j / _steps;
      final away = math.sqrt(i * i + j * j) / _steps;
      final cost = math.max<double>(0, busy(left, top) - _grain) + away * _pull;
      if (cost < least - 1e-9) {
        least = cost;
        best = (left: left, top: top);
      }
    }
  }
  return best;
}

/// Kept free along the edges: a printer does not reach them.
const _margin = 0.04;

/// Darker than this, ink does not show.
const _dark = 110;

/// So much of a step between neighbours is print, or a line.
const _edge = 16;

/// So much of a box is let go as the grain of the paper.
const _grain = 0.003;

/// Places tried each way.
const _steps = 40;

/// What the whole way across the page counts for, as a share of the box
/// covered with print: little, or it would rather lie on a line of the
/// table than go round it.
const _pull = 0.008;
