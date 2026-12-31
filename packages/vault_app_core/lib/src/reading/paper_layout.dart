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
    cells = _withWholeNumbers([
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
    ]);
  }

  static final _fours = RegExp(r'^[0-9OoQIlSB]{4}(?: [0-9OoQIlSB]{4})*$');

  /// [cells] with the groups of four of one number put together: printed
  /// large and far apart, as on an Aadhaar card, they may have been read as
  /// a line each.
  static List<LayoutCell> _withWholeNumbers(List<LayoutCell> cells) {
    final groups = [
      for (final cell in cells)
        if (_fours.hasMatch(cell.text)) cell,
    ]..sort((a, b) => a.left.compareTo(b.left));
    final whole = [...cells];
    while (groups.isNotEmpty) {
      var number = groups.removeAt(0);
      for (final next in [...groups]) {
        if (number.text.length + next.text.length < 20 &&
            number.besides(next) &&
            next.left >= number.right - number.height * 0.5 &&
            next.left - number.right < number.height * 2) {
          groups.remove(next);
          whole.remove(next);
          final both = _together(number, next);
          whole[whole.indexOf(number)] = both;
          number = both;
        }
      }
    }
    return whole;
  }

  /// [a] and, to its right, [b] as one line.
  static LayoutCell _together(LayoutCell a, LayoutCell b) {
    final (from, to) = (a.line.place, b.line.place);
    double along(PointN p) => math.sqrt(
      math.pow(p.x - from.topLeft.x, 2) + math.pow(p.y - from.topLeft.y, 2),
    );
    final length = along(to.topRight);
    final (gap, next) = (
      along(from.topRight) / length,
      along(to.topLeft) / length,
    );
    return LayoutCell._(
      PaperLine(
        text: '${a.text} ${b.text}',
        sure: [...a.line.sure, 1, ...b.line.sure],
        rivals: '${a.line.rivals} ${b.line.rivals}',
        rivalSure: [...a.line.rivalSure, 0, ...b.line.rivalSure],
        at: [
          for (final at in a.line.at) at * gap,
          (gap + next) / 2,
          for (final at in b.line.at) next + at * (1 - next),
        ],
        place: Quad(from.topLeft, to.topRight, to.bottomRight, from.bottomLeft),
      ),
      a.left,
      math.min(a.top, b.top),
      math.max(a.right, b.right),
      math.max(a.bottom, b.bottom),
    );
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

  /// The rows of a block of text that begins at [cell] or right after it,
  /// from [cell]'s own row on: pieces close together, in rows close to each
  /// other, and nothing of the column beside them.
  Iterable<List<LayoutCell>> block(LayoutCell cell) sync* {
    var last = cell;
    var left = cell.left;
    for (final row in rows.skip(rows.indexWhere((row) => row.contains(cell)))) {
      final first = row.contains(cell);
      final size = cell.height;
      if (row.first.top - last.bottom > size * 1.6) {
        return;
      }
      final pieces = <LayoutCell>[];
      for (final piece in row) {
        final before = pieces.lastOrNull;
        if (first
            ? piece.left >= cell.left
            : piece.left >= left - size * 1.5 &&
                  (before != null || piece.left < cell.right + size * 6)) {
          if (before != null && piece.left - before.right > size * 2) {
            break;
          }
          pieces.add(piece);
        }
      }
      if (pieces.isEmpty) {
        continue;
      }
      if (!first) {
        left = math.min(left, pieces.first.left);
      }
      last = pieces.first;
      yield pieces;
    }
  }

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
