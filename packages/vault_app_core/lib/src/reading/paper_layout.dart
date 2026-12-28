/// Where the lines of a paper stand to each other: which one is a value's
/// label, to its left or above it.
library;

import 'dart:math' as math;

import 'package:vault_domain/vault_domain.dart';

/// A line and its box as seen when the writing is upright and level, in
/// shares of the paper.
final class LayoutCell {
  LayoutCell._(this.line, this.left, this.top, this.right, this.bottom);

  final PaperLine line;
  final double left;
  final double top;
  final double right;
  final double bottom;

  String get text => line.text;

  double get height => bottom - top;

  double get middle => (top + bottom) / 2;

  /// Stands on one line with [other].
  bool besides(LayoutCell other) =>
      (middle - other.middle).abs() < math.min(height, other.height) * 0.6;
}

final class PaperLayout {
  PaperLayout(Iterable<PaperLine> lines) {
    final read = lines.toList();
    final quarter = _turned(read);
    final placed = [
      for (final line in read)
        (line, [for (final p in line.place.corners) _upright(p, quarter)]),
    ];
    // A paper is rarely held quite level. Over its width that is easily
    // more than a line, so it is taken out before lines are compared.
    final slope = _slope(placed.map((e) => e.$2));
    cells = [
      for (final (line, corners) in placed)
        () {
          final ys = [for (final (x, y) in corners) y - slope * x];
          final xs = [for (final (x, _) in corners) x];
          return LayoutCell._(
            line,
            xs.reduce(math.min),
            // The mean of both ends: a tilted line is no higher for it.
            (ys[0] + ys[1]) / 2,
            xs.reduce(math.max),
            (ys[2] + ys[3]) / 2,
          );
        }(),
    ];
  }

  /// In the order they were read.
  late final List<LayoutCell> cells;

  /// [cells] from top to bottom, each row from left to right.
  late final List<List<LayoutCell>> rows = () {
    final sorted = [...cells]..sort((a, b) => a.middle.compareTo(b.middle));
    final rows = <List<LayoutCell>>[];
    for (final cell in sorted) {
      if (rows.isNotEmpty && rows.last.last.besides(cell)) {
        rows.last.add(cell);
      } else {
        rows.add([cell]);
      }
    }
    for (final row in rows) {
      row.sort((a, b) => a.left.compareTo(b.left));
    }
    return rows;
  }();

  /// The next line to the left of [cell].
  LayoutCell? leftOf(LayoutCell cell) => _nearest(
    (other) => other.besides(cell) && other.right <= cell.left + cell.height,
    (other) => cell.left - other.right,
  );

  /// The next line to the right of [cell].
  LayoutCell? rightOf(LayoutCell cell) => _nearest(
    (other) => other.besides(cell) && other.left >= cell.right - cell.height,
    (other) => other.left - cell.right,
  );

  /// The next line above [cell], close to it and over it.
  LayoutCell? above(LayoutCell cell) => _nearest(
    (other) =>
        other.middle < cell.top &&
        cell.top - other.bottom < math.max(cell.height, other.height) * 1.6 &&
        _over(other, cell),
    (other) => cell.top - other.bottom,
  );

  /// The next line below [cell], close to it and under it.
  LayoutCell? below(LayoutCell cell) => _nearest(
    (other) =>
        other.middle > cell.bottom &&
        other.top - cell.bottom < math.max(cell.height, other.height) * 1.6 &&
        _over(other, cell),
    (other) => other.top - cell.bottom,
  );

  /// They begin at about the same place, or one lies over the other's
  /// middle.
  static bool _over(LayoutCell a, LayoutCell b) {
    final shared = math.min(a.right, b.right) - math.max(a.left, b.left);
    return shared > math.min(a.right - a.left, b.right - b.left) * 0.5;
  }

  LayoutCell? _nearest(
    bool Function(LayoutCell) fits,
    double Function(LayoutCell) distance,
  ) {
    LayoutCell? best;
    for (final cell in cells) {
      if (fits(cell) && (best == null || distance(cell) < distance(best))) {
        best = cell;
      }
    }
    return best;
  }

  /// How many quarter turns clockwise the writing is off, going by most
  /// of it.
  static int _turned(List<PaperLine> lines) {
    final votes = [0, 0, 0, 0];
    for (final line in lines) {
      final dx = line.place.topRight.x - line.place.topLeft.x;
      final dy = line.place.topRight.y - line.place.topLeft.y;
      final way = dx.abs() >= dy.abs() ? (dx >= 0 ? 0 : 2) : (dy >= 0 ? 1 : 3);
      votes[way] += line.text.length;
    }
    return votes.indexOf(votes.reduce(math.max));
  }

  static (double, double) _upright(PointN p, int quarter) => switch (quarter) {
    1 => (p.y, 1 - p.x),
    2 => (1 - p.x, 1 - p.y),
    3 => (1 - p.y, p.x),
    _ => (p.x, p.y),
  };

  /// How far lines fall on their way to the right: the middle value of all
  /// of them, long ones counting more.
  static double _slope(Iterable<List<(double, double)>> quads) {
    final slopes = <({double slope, double weight})>[
      for (final q in quads)
        if (q[1].$1 - q[0].$1 > 0.05)
          (
            slope: (q[1].$2 - q[0].$2) / (q[1].$1 - q[0].$1),
            weight: q[1].$1 - q[0].$1,
          ),
    ]..sort((a, b) => a.slope.compareTo(b.slope));
    var left = slopes.fold<double>(0, (sum, s) => sum + s.weight) / 2;
    for (final s in slopes) {
      left -= s.weight;
      if (left <= 0) {
        return s.slope;
      }
    }
    return 0;
  }
}
