/// `Quad` geometry: area, convexity, and what counts as a proper quad for
/// a perspective warp (Phase 8).
library;

import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';

void main() {
  test('the full frame has area 1, is convex and proper', () {
    expect(Quad.fullFrame.signedArea, 1);
    expect(Quad.fullFrame.isConvex, isTrue);
    expect(Quad.fullFrame.isProper(), isTrue);
  });

  test('a skewed document quad is proper', () {
    const quad = Quad(
      PointN(0.12, 0.08),
      PointN(0.91, 0.14),
      PointN(0.86, 0.93),
      PointN(0.07, 0.88),
    );
    expect(quad.isConvex, isTrue);
    expect(quad.area, closeTo(0.62, 0.02));
    expect(quad.isProper(), isTrue);
  });

  test('taken in, a quad loses the same share on every side and keeps its '
      'shape', () {
    final frame = Quad.fullFrame.inset(0.1);
    expect(frame.topLeft.x, closeTo(0.1, 1e-9));
    expect(frame.topLeft.y, closeTo(0.1, 1e-9));
    expect(frame.bottomRight.x, closeTo(0.9, 1e-9));
    expect(frame.bottomLeft.y, closeTo(0.9, 1e-9));
    const quad = Quad(
      PointN(0.12, 0.08),
      PointN(0.91, 0.14),
      PointN(0.86, 0.93),
      PointN(0.07, 0.88),
    );
    final taken = quad.inset(0.005);
    expect(taken.isProper(), isTrue);
    expect(taken.area / quad.area, closeTo(0.99 * 0.99, 1e-3));
    expect(taken.sheetAspect(3 / 4), closeTo(quad.sheetAspect(3 / 4), 1e-3));
    expect(quad.inset(0), quad);
  });

  test('a bow-tie (crossed corners) is not convex', () {
    const crossed = Quad(
      PointN(0, 0),
      PointN(1, 1),
      PointN(1, 0),
      PointN(0, 1),
    );
    expect(crossed.isConvex, isFalse);
    expect(crossed.isProper(), isFalse);
  });

  test('a counter-clockwise quad has negative area and is not proper', () {
    const ccw = Quad(PointN(0, 0), PointN(0, 1), PointN(1, 1), PointN(1, 0));
    expect(ccw.signedArea, -1);
    expect(ccw.isConvex, isTrue);
    expect(ccw.isProper(), isFalse);
  });

  test('a collinear or tiny quad is not proper', () {
    const line = Quad(
      PointN(0, 0),
      PointN(0.5, 0),
      PointN(1, 0),
      PointN(0, 0.5),
    );
    expect(line.isConvex, isFalse);
    const tiny = Quad(
      PointN(0.5, 0.5),
      PointN(0.55, 0.5),
      PointN(0.55, 0.55),
      PointN(0.5, 0.55),
    );
    expect(tiny.isConvex, isTrue);
    expect(tiny.isProper(), isFalse);
    expect(tiny.isProper(minArea: 0.001), isTrue);
  });

  group('the shape of the sheet behind a slanted picture', () {
    const a4 = 210 / 297;
    const card = 85.6 / 54;

    /// A camera with a lens of [lens] (in long edges) looks at a sheet of
    /// [aspect], turned [roll] on the table, from [tilt] off straight
    /// above towards [side]; the picture is [frame] wide for each high.
    Quad seen(
      double aspect, {
      required double tilt,
      double side = 0,
      double roll = 0,
      double lens = 0.76,
      double frame = 3 / 4,
    }) {
      final long = math.max<double>(frame, 1);
      final f = lens * long;
      PointN at(double x, double y) {
        final (cr, sr) = (math.cos(roll), math.sin(roll));
        final (u, v) = (x * cr - y * sr, x * sr + y * cr);
        // Tilt about the axis lying at [side] in the table's plane.
        final (ca, sa) = (math.cos(side), math.sin(side));
        final along = u * ca + v * sa;
        final off = -u * sa + v * ca;
        final flat = off * math.cos(tilt);
        final depth = 3 + off * math.sin(tilt);
        final px = along * ca - flat * sa;
        final py = along * sa + flat * ca;
        return PointN(px / depth * f / frame + 0.5, py / depth * f + 0.5);
      }

      final h = 0.62 / math.sqrt(aspect);
      final w = h * aspect;
      return Quad(at(-w, -h), at(w, -h), at(w, h), at(-w, h));
    }

    double sides(Quad q, double frame) {
      double d(PointN a, PointN b) =>
          math.sqrt(math.pow((b.x - a.x) * frame, 2) + math.pow(b.y - a.y, 2));
      return (d(q.topLeft, q.topRight) + d(q.bottomLeft, q.bottomRight)) /
          (d(q.topLeft, q.bottomLeft) + d(q.topRight, q.bottomRight));
    }

    test('straight from above, it is the sides themselves', () {
      final quad = seen(a4, tilt: 0);
      expect(quad.sheetAspect(3 / 4), closeTo(a4, 1e-6));
      expect(sides(quad, 3 / 4), closeTo(a4, 1e-6));
    });

    test('at a slant the true shape comes out, where the sides mislead', () {
      var worst = 0.0;
      var misled = 0.0;
      for (final aspect in [a4, 1 / a4, card, 1.0]) {
        for (final tilt in [0.2, 0.4, 0.6]) {
          for (final side in [0.0, 0.7, math.pi / 2]) {
            for (final roll in [0.0, 0.15]) {
              final quad = seen(aspect, tilt: tilt, side: side, roll: roll);
              expect(quad.isProper(), isTrue);
              final got = quad.sheetAspect(3 / 4);
              worst = math.max(worst, (got / aspect - 1).abs());
              misled = math.max(
                misled,
                (sides(quad, 3 / 4) / aspect - 1).abs(),
              );
            }
          }
        }
      }
      expect(worst, lessThan(0.005));
      expect(misled, greaterThan(0.15));
    });

    test('another phone\'s lens changes little', () {
      for (final lens in [0.68, 0.86]) {
        final quad = seen(a4, tilt: 0.45, side: 0.3, lens: lens);
        expect(
          quad.sheetAspect(3 / 4),
          closeTo(a4, a4 * 0.05),
          reason: '$lens',
        );
      }
    });

    test('close to a standard shape, it is that shape, either way up', () {
      for (final (aspect, want) in [
        (a4 * 1.03, a4),
        (1 / a4 * 0.97, 1 / a4),
        (card * 1.04, card),
      ]) {
        expect(
          seen(aspect, tilt: 0.3).sheetAspect(3 / 4, likely: [a4, card]),
          want,
        );
      }
      // A receipt is not an A4 page.
      expect(
        seen(0.4, tilt: 0.1).sheetAspect(3 / 4, likely: [a4, card]),
        closeTo(0.4, 0.004),
      );
    });

    test('corners that make no sense fall back to the sides', () {
      const odd = Quad(
        PointN(0.1, 0.1),
        PointN(0.9, 0.48),
        PointN(0.9, 0.52),
        PointN(0.1, 0.9),
      );
      expect(odd.sheetAspect(1), closeTo(sides(odd, 1), sides(odd, 1) * 0.55));
      expect(odd.sheetAspect(1).isFinite, isTrue);
    });
  });
}
