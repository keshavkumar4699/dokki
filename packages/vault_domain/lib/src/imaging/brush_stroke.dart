/// The brush: over a cut-out, and as an eraser on a paper (2026-12-28).
library;

import 'dart:math' as math;

/// One pull of the brush over a picture: what is under it goes, or stays
/// ([keep]). Over a cut-out ([BackgroundSpec.strokes]) that is the person,
/// who else goes with the old background; on a paper ([EraseOp]) it is the
/// writing, while the stain on it goes either way.
///
/// Places are shares of the picture's width and height as it is where the
/// op stands in its recipe, and [radius] is a share of its longer
/// edge — so a stroke made on the preview lies exactly there in the
/// full-size picture. A stroke may run past the picture's rim.
final class BrushStroke {
  const BrushStroke({
    required this.keep,
    required this.radius,
    required this.points,
  });

  /// A stroke as the finger drew it over a picture of [aspect] (width ÷
  /// height). Of the hundred places a phone reports only those are kept
  /// that shape the line, and all are rounded: a recipe is stored and
  /// backed up with its picture.
  factory BrushStroke.drawn({
    required bool keep,
    required double radius,
    required List<double> points,
    required double aspect,
  }) {
    double tidy(double v) => (v * 10000).roundToDouble() / 10000;
    final long = math.max<double>(aspect, 1);
    // In shares of the longer edge, so a slip is the same up and across.
    final line = [
      for (var i = 0; i + 1 < points.length; i += 2)
        (points[i] * aspect / long, points[i + 1] / long),
    ];
    return BrushStroke(
      keep: keep,
      radius: tidy(radius),
      points: [
        for (final i in _shaping(line, radius / 8)) ...[
          tidy(points[i * 2]),
          tidy(points[i * 2 + 1]),
        ],
      ],
    );
  }

  final bool keep;
  final double radius;

  /// `x0, y0, x1, y1, …`
  final List<double> points;

  Map<String, Object?> toJson() => {
    'keep': keep,
    'radius': radius,
    'points': points,
  };

  static BrushStroke fromJson(Map<String, Object?> json) => BrushStroke(
    keep: json['keep'] as bool,
    radius: (json['radius'] as num).toDouble(),
    points: [
      for (final v in json['points'] as List<Object?>) (v as num).toDouble(),
    ],
  );

  @override
  bool operator ==(Object other) {
    if (other is! BrushStroke ||
        other.keep != keep ||
        other.radius != radius ||
        other.points.length != points.length) {
      return false;
    }
    for (var i = 0; i < points.length; i++) {
      if (other.points[i] != points[i]) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(keep, radius, Object.hashAll(points));
}

/// The indexes of [line]'s points that are needed to stay within [slack]
/// of all of them (Ramer, Douglas and Peucker).
List<int> _shaping(List<(double, double)> line, double slack) {
  if (line.length < 3) {
    return [for (var i = 0; i < line.length; i++) i];
  }
  final kept = <int>{0, line.length - 1};
  final open = [(0, line.length - 1)];
  while (open.isNotEmpty) {
    final (a, b) = open.removeLast();
    var worst = slack;
    var at = -1;
    for (var i = a + 1; i < b; i++) {
      final d = _distance(line[i], line[a], line[b]);
      if (d > worst) {
        worst = d;
        at = i;
      }
    }
    if (at >= 0) {
      kept.add(at);
      open
        ..add((a, at))
        ..add((at, b));
    }
  }
  return kept.toList()..sort();
}

double _distance((double, double) p, (double, double) a, (double, double) b) {
  final dx = b.$1 - a.$1;
  final dy = b.$2 - a.$2;
  final length = dx * dx + dy * dy;
  final t = length == 0
      ? 0.0
      : (((p.$1 - a.$1) * dx + (p.$2 - a.$2) * dy) / length).clamp(0.0, 1.0);
  final ex = p.$1 - a.$1 - t * dx;
  final ey = p.$2 - a.$2 - t * dy;
  return math.sqrt(ex * ex + ey * ey);
}
