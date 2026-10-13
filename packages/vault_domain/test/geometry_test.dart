/// `Quad` geometry: area, convexity, and what counts as a proper quad for
/// a perspective warp (Phase 8).
library;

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
}
