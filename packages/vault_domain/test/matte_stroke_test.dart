/// `MatteStroke`: what the finger drew over a cut-out, stored with the
/// picture's recipe — short, and the same line.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';

void main() {
  /// Every place a phone reports for a line through [corners], a little
  /// unsteady.
  List<double> drawn(List<(double, double)> corners, {int steps = 40}) {
    final shake = math.Random(4);
    return [
      for (var k = 0; k + 1 < corners.length; k++)
        for (var i = 0; i < steps; i++) ...[
          corners[k].$1 +
              (corners[k + 1].$1 - corners[k].$1) * i / steps +
              (shake.nextDouble() - 0.5) * 0.001,
          corners[k].$2 +
              (corners[k + 1].$2 - corners[k].$2) * i / steps +
              (shake.nextDouble() - 0.5) * 0.001,
        ],
      corners.last.$1,
      corners.last.$2,
    ];
  }

  test('a drawn stroke keeps the places that shape it', () {
    final stroke = MatteStroke.drawn(
      keep: true,
      radius: 0.0301234,
      points: drawn([(0.1, 0.1), (0.8, 0.1), (0.8, 0.9)]),
      aspect: 0.75,
    );
    expect(stroke.points, hasLength(6), reason: '${stroke.points}');
    expect(stroke.points[2], closeTo(0.8, 0.01));
    expect(stroke.points[3], closeTo(0.1, 0.01));
    expect(stroke.radius, 0.0301);
    for (final v in stroke.points) {
      expect((v * 10000).roundToDouble() / 10000, v);
    }
  });

  test('a finer brush keeps a finer line', () {
    final circle = [
      for (var i = 0; i <= 200; i++) ...[
        0.5 + 0.3 * math.cos(i * math.pi / 100),
        0.5 + 0.3 * math.sin(i * math.pi / 100),
      ],
    ];
    int places(double radius) => MatteStroke.drawn(
      keep: false,
      radius: radius,
      points: circle,
      aspect: 1,
    ).points.length;
    expect(places(0.005), greaterThan(places(0.05)));
    expect(places(0.05), lessThan(40));
  });

  test('a tap is one place, twice the same is still a stroke', () {
    final tap = MatteStroke.drawn(
      keep: true,
      radius: 0.02,
      points: const [0.5, 0.4],
      aspect: 1.5,
    );
    expect(tap.points, const [0.5, 0.4]);
    final still = MatteStroke.drawn(
      keep: true,
      radius: 0.02,
      points: const [0.5, 0.4, 0.5, 0.4, 0.5, 0.4],
      aspect: 1.5,
    );
    expect(still.points, const [0.5, 0.4, 0.5, 0.4]);
  });

  test('a backdrop carries its strokes through the recipe', () {
    const op = BackgroundOp(
      BackgroundSpec(
        color: 0xFFADD8E6,
        method: BackgroundMethod.segment,
        strokes: [
          MatteStroke(keep: false, radius: 0.02, points: [0.1, 0.2, 0.3, 0.4]),
          MatteStroke(keep: true, radius: 0.05, points: [1.02, 0.5]),
        ],
      ),
    );
    final json = jsonEncode([op.toJson()]);
    expect(ImageOp.listFromJson(json).single, op);
    expect(op.deterministic, isFalse);
    expect(
      op,
      isNot(BackgroundOp(op.spec.copyWith(strokes: [op.spec.strokes.first]))),
    );
    // Without any, a recipe reads as it always did.
    const plain = BackgroundSpec(color: 1, method: BackgroundMethod.segment);
    expect(plain.toJson().containsKey('strokes'), isFalse);
    expect(BackgroundSpec.fromJson(plain.toJson()), plain);
  });

  test('only what moves pixels reframes', () {
    const whole = RectN(0, 0, 1, 1);
    for (final op in const <ImageOp>[
      CropOp(whole),
      RotateOp(1),
      PerspectiveOp(Quad.fullFrame),
      ResizeOp(width: 10, fit: FitMode.contain),
      FilterOp('thumb'),
    ]) {
      expect(op.reframes, isTrue, reason: op.opType);
    }
    for (final op in const <ImageOp>[
      BrightnessOp(0.1),
      SharpenOp(0.1),
      FilterOp('grayscale'),
      AdjustOp(warmth: 0.1),
      BackgroundOp(BackgroundSpec(color: 0)),
    ]) {
      expect(op.reframes, isFalse, reason: op.opType);
    }
  });
}
