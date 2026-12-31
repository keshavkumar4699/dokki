import 'package:test/test.dart';
import 'package:vault_domain/src/imaging/brush_stroke.dart';
import 'package:vault_domain/src/imaging/geometry.dart';
import 'package:vault_domain/src/imaging/image_op.dart';
import 'package:vault_domain/src/versions/edit_recipe.dart';

void main() {
  group('geometry', () {
    test('RectN validates normalisation', () {
      expect(() => RectN(-0.1, 0, 1, 1), throwsA(isA<AssertionError>()));
      expect(() => RectN(0, 0, 1.1, 1), throwsA(isA<AssertionError>()));
      expect(() => RectN(0.5, 0, 0.4, 1), throwsA(isA<AssertionError>()));
      const ok = RectN(0.1, 0.2, 0.9, 0.8);
      expect(ok.width, closeTo(0.8, 1e-9));
      expect(ok.height, closeTo(0.6, 1e-9));
    });

    test('PointN validates range', () {
      expect(() => PointN(1.01, 0), throwsA(isA<AssertionError>()));
    });

    test('Quad.fullFrame is identity', () {
      const quad = Quad.fullFrame;
      expect(quad.topLeft, const PointN(0, 0));
      expect(quad.bottomRight, const PointN(1, 1));
      expect(quad.corners, hasLength(4));
    });
  });

  group('ImageOp serialisation', () {
    test('every op round-trips through JSON', () {
      const ops = <ImageOp>[
        CropOp(RectN(0.1, 0.2, 0.8, 0.9)),
        PerspectiveOp(
          Quad(
            PointN(0.05, 0.1),
            PointN(0.95, 0.05),
            PointN(0.9, 0.95),
            PointN(0.1, 0.9),
          ),
        ),
        RotateOp(3),
        BrightnessOp(0.25),
        ContrastOp(1.4),
        ExposureOp(0.7),
        SharpenOp(0.5),
        DenoiseOp(DenoiseStrength.medium),
        ResizeOp(width: 800, fit: FitMode.contain),
        FilterOp('grayscale'),
        BackgroundOp(BackgroundSpec(color: 0xFFFFFFFF, blurRadius: 2.5)),
        AdjustOp(
          brightness: 0.2,
          contrast: -0.1,
          exposure: 0.3,
          highlights: -0.4,
          shadows: 0.5,
          saturation: 0.25,
          warmth: -0.15,
          sharpness: 0.6,
        ),
      ];
      const recipe = EditRecipe(ops);
      final decoded = EditRecipe.fromJson(recipe.toJson());
      expect(decoded, recipe);
    });

    test('an AdjustOp missing fields reads them as untouched', () {
      final op = ImageOp.fromJson(const {'op': 'adjust', 'shadows': 0.3});
      expect(op, const AdjustOp(shadows: 0.3));
      expect((op as AdjustOp).isIdentity, isFalse);
      expect(const AdjustOp().isIdentity, isTrue);
    });

    test('the eraser is written down as a filter that older apps can read', () {
      const op = EraseOp([
        BrushStroke(keep: false, radius: 0.02, points: [0.1, 0.2, 0.3, 0.4]),
        BrushStroke(keep: true, radius: 0.05, points: [0.5, 0.5]),
      ]);
      const recipe = EditRecipe([op, FilterOp('page.magic')]);
      expect(EditRecipe.fromJson(recipe.toJson()), recipe);
      final json = op.toJson();
      expect((json['op'], json['id']), ('filter', 'erase'));
      // What an app from before the eraser makes of it.
      expect(FilterOp.fromJson(json), const FilterOp('erase'));
      expect(
        (op.deterministic, op.reframes, op.opType),
        (true, false, 'erase'),
      );
      expect(op, isNot(const EraseOp([])));
    });

    test('unknown op types throw FormatException', () {
      expect(
        () => EditRecipe.fromJson('[{"op":"magic"}]'),
        throwsFormatException,
      );
    });

    test('a learned matte is the only non-deterministic op; the border '
        'fill is arithmetic', () {
      const ops = <ImageOp>[CropOp(RectN(0, 0, 0.5, 0.5)), RotateOp(1)];
      expect(const EditRecipe(ops).isDeterministic, isTrue);
      expect(
        const EditRecipe([
          BackgroundOp(
            BackgroundSpec(color: 0xFF000000, method: BackgroundMethod.segment),
          ),
        ]).isDeterministic,
        isFalse,
      );
      // The default is the flood fill: same pixels in, same pixels out,
      // so an evicted version carrying it can be rebuilt (§10.3).
      expect(
        const EditRecipe([
          BackgroundOp(BackgroundSpec(color: 0xFF000000)),
        ]).isDeterministic,
        isTrue,
      );
    });

    test('normalised coordinates hold across resolutions', () {
      // The same recipe applied at 4000 px and 400 px must produce the same
      // framing (§5.3).
      const crop = CropOp(RectN(0.25, 0.25, 0.75, 0.75));
      const big = (w: 4000, h: 3000);
      const small = (w: 400, h: 300);
      expect(crop.rect.left * big.w, 1000);
      expect(crop.rect.left * small.w, 100);
      expect(crop.rect.top * big.h, 750);
      expect(crop.rect.top * small.h, 75);
    });
  });

  group('EditRecipe', () {
    test('append and compose preserve order', () {
      const first = EditRecipe([RotateOp(1)]);
      const second = EditRecipe([BrightnessOp(0.1)]);
      final combined = first.compose(second);
      expect(combined.ops, hasLength(2));
      expect(combined.ops.first, isA<RotateOp>());
      expect(combined.ops.last, isA<BrightnessOp>());
    });

    test('empty recipe is deterministic and serialisable', () {
      const empty = EditRecipe.empty();
      expect(empty.isEmpty, isTrue);
      expect(empty.isDeterministic, isTrue);
      expect(EditRecipe.fromJson(empty.toJson()), empty);
    });
  });
}
