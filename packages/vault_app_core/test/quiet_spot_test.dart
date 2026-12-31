/// Where a signature goes on a paper by itself.
library;

import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

void main() {
  const width = 100;
  const height = 140;

  /// White paper with print — every other pixel black — over [print].
  Uint8List paper(List<RectN> print) {
    final luma = Uint8List(width * height)..fillRange(0, width * height, 250);
    for (final area in print) {
      for (var y = (area.top * height).round(); y < area.bottom * height; y++) {
        for (var x = (area.left * width).round(); x < area.right * width; x++) {
          if ((x + y).isEven) {
            luma[y * width + x] = 20;
          }
        }
      }
    }
    return luma;
  }

  ({double left, double top}) spot(
    Uint8List luma, {
    double boxWidth = 0.25,
    double boxHeight = 0.1,
    RectN within = const RectN(0.04, 0.04, 0.96, 0.96),
  }) => quietSpot(
    luma,
    width: width,
    height: height,
    boxWidth: boxWidth,
    boxHeight: boxHeight,
    within: within,
  );

  test('on an empty page: the bottom-right corner', () {
    final at = spot(paper(const []));
    expect(at.left, closeTo(0.71, 1e-9));
    expect(at.top, closeTo(0.86, 1e-9));
  });

  test('print down the right side sends it to the left of it', () {
    final at = spot(paper(const [RectN(0.6, 0.3, 1, 1)]));
    expect(at.left + 0.25, lessThanOrEqualTo(0.61));
    expect(at.top, closeTo(0.86, 1e-9));
  });

  test('a seal in the corner: the place above it is nearer', () {
    final at = spot(paper(const [RectN(0.6, 0.75, 1, 1)]));
    expect(at.left, closeTo(0.71, 1e-9));
    expect(at.top + 0.1, lessThanOrEqualTo(0.76));
    expect(at.top, greaterThan(0.6));
  });

  test('a page printed to the foot has it above the print', () {
    final at = spot(paper(const [RectN(0, 0.4, 1, 1)]));
    expect(at.top + 0.1, lessThanOrEqualTo(0.41));
    // Still on the right.
    expect(at.left, closeTo(0.71, 1e-9));
  });

  test('goes round a single thin line rather than over it', () {
    // Print down to three quarters, and under it on the right a pale line
    // to sign on.
    final luma = paper(const [RectN(0, 0, 1, 0.75)]);
    for (var x = width ~/ 2; x < width; x++) {
      luma[(0.86 * height).round() * width + x] = 220;
    }
    final at = spot(luma, boxHeight: 0.13);
    expect(at.left + 0.25, lessThanOrEqualTo(0.51));
    expect(at.left, greaterThan(0.2), reason: 'no further than it has to');
    expect(at.top, greaterThan(0.75));
  });

  test('a dark band is no place for ink, however even', () {
    final luma = paper(const []);
    for (var i = (0.8 * height).round() * width; i < luma.length; i++) {
      luma[i] = 60;
    }
    final at = spot(luma);
    expect(at.top + 0.1, lessThanOrEqualTo(0.81));
  });

  test('a page full of print still gets it, in the corner', () {
    final at = spot(paper(const [RectN(0, 0, 1, 1)]));
    expect(at.left, closeTo(0.71, 0.03));
    expect(at.top, closeTo(0.86, 0.03));
  });

  test('stays inside the room it is given', () {
    final at = spot(
      paper(const []),
      boxHeight: 0.2,
      within: const RectN(0, 0.6, 1, 1),
    );
    expect(at.left, closeTo(0.75, 1e-9));
    expect(at.top, closeTo(0.8, 1e-9));
    // Too tall for it: the foot of the picture, never past it.
    final tall = spot(
      paper(const []),
      boxHeight: 0.7,
      within: const RectN(0, 0.6, 1, 1),
    );
    expect(tall.top, closeTo(0.3, 1e-9));
  });
}
