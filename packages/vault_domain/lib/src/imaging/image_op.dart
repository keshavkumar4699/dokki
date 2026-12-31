/// The declarative image op set (`EditRecipe` elements, §5.3).
///
/// Ops are serialisable and deterministic unless stated otherwise.
/// Detection is separate from application: an `EdgeDetector` produces a
/// `Quad`, which becomes a `PerspectiveOp`.
library;

import 'dart:convert';

import 'brush_stroke.dart';
import 'geometry.dart';

/// Denoise strength levels.
enum DenoiseStrength { light, medium, strong }

/// How an image is fitted into a target box.
enum FitMode {
  /// Scale to cover the box; crop overflow.
  cover,

  /// Scale to fit inside the box; leave letterbox space.
  contain,

  /// Ignore aspect ratio and fill the box exactly.
  stretch,

  /// Scale the shorter edge to fit; pad the longer with background.
  pad,
}

/// A named filter preset.
typedef FilterId = String;

/// How the background was told apart from the subject — and with it,
/// whether the op can be re-run to the same pixels (§10.3).
enum BackgroundMethod {
  /// Grow a region inward from the frame's border while the colour
  /// stays within [BackgroundSpec.tolerance] of the border's average.
  /// Plain arithmetic on the pixels that are there: the same input and
  /// the same parameters always give the same output, so an evicted
  /// version carrying it can be rebuilt.
  floodFill,

  /// A learned matte: networks on the phone are asked which pixels are
  /// the person, and everything else takes the new colour. It is the only
  /// method that copes with a busy background, because it recognises the
  /// person rather than guessing from the border inward. What they got
  /// wrong is put right by hand, with [BackgroundSpec.strokes].
  ///
  /// A model is not arithmetic — another device or model revision may
  /// answer slightly differently — so a version carrying this can never
  /// be rebuilt from its recipe, and the retention policy refuses to
  /// evict it (§10.2, §10.3).
  segment,
}

/// Parameters for background removal/replacement.
final class BackgroundSpec {
  const BackgroundSpec({
    required this.color,
    this.blurRadius = 0,
    this.tolerance = 0.18,
    this.method = BackgroundMethod.floodFill,
    this.strokes = const [],
  });

  /// Fill color as ARGB.
  final int color;

  /// Optional edge blur in pixels (0 = hard edge). Only
  /// [BackgroundMethod.floodFill] reads it: a matte has soft edges.
  final double blurRadius;

  /// How far a pixel's colour may sit from the border's average and
  /// still count as background, as a fraction of the full channel
  /// range. Only [BackgroundMethod.floodFill] reads it.
  final double tolerance;

  final BackgroundMethod method;

  /// The brush over the matte, in the order it was painted. Only
  /// [BackgroundMethod.segment] reads them.
  final List<BrushStroke> strokes;

  BackgroundSpec copyWith({int? color, List<BrushStroke>? strokes}) =>
      BackgroundSpec(
        color: color ?? this.color,
        blurRadius: blurRadius,
        tolerance: tolerance,
        method: method,
        strokes: strokes ?? this.strokes,
      );

  Map<String, Object?> toJson() => {
    'color': color,
    'blurRadius': blurRadius,
    'tolerance': tolerance,
    'method': method.name,
    if (strokes.isNotEmpty) 'strokes': [for (final s in strokes) s.toJson()],
  };

  static BackgroundSpec fromJson(Map<String, Object?> json) => BackgroundSpec(
    color: (json['color'] as num).toInt(),
    blurRadius: (json['blurRadius'] as num).toDouble(),
    tolerance: (json['tolerance'] as num?)?.toDouble() ?? 0.18,
    method:
        BackgroundMethod.values.asNameMap()[json['method']] ??
        BackgroundMethod.floodFill,
    strokes: [
      for (final s in json['strokes'] as List<Object?>? ?? const [])
        BrushStroke.fromJson((s! as Map<Object?, Object?>).cast()),
    ],
  );

  @override
  bool operator ==(Object other) =>
      other is BackgroundSpec &&
      other.color == color &&
      other.blurRadius == blurRadius &&
      other.tolerance == tolerance &&
      other.method == method &&
      other.strokes.length == strokes.length &&
      strokes.indexed.every((s) => other.strokes[s.$1] == s.$2);

  @override
  int get hashCode => Object.hash(
    color,
    blurRadius,
    tolerance,
    method,
    Object.hashAll(strokes),
  );
}

/// One declarative image operation.
sealed class ImageOp {
  const ImageOp();

  /// Non-deterministic ops (ML) cannot be re-materialized (§5.3).
  bool get deterministic => true;

  /// Whether pixels move: a crop, a turn. Everything else only changes
  /// what they look like, and a place on the picture stays that place.
  bool get reframes => false;

  /// Stable op tag: what the version history calls the step, and — for all
  /// but [EraseOp] — its name in serialisation.
  String get opType;

  Map<String, Object?> toJson() => {'op': opType};

  static ImageOp fromJson(Map<String, Object?> json) {
    final op = json['op'] as String?;
    return switch (op) {
      'crop' => CropOp.fromJson(json),
      'perspective' => PerspectiveOp.fromJson(json),
      'rotate' => RotateOp.fromJson(json),
      'brightness' => BrightnessOp.fromJson(json),
      'contrast' => ContrastOp.fromJson(json),
      'exposure' => ExposureOp.fromJson(json),
      'sharpen' => SharpenOp.fromJson(json),
      'denoise' => DenoiseOp.fromJson(json),
      'resize' => ResizeOp.fromJson(json),
      'filter' when json['id'] == EraseOp.id => EraseOp.fromJson(json),
      'filter' => FilterOp.fromJson(json),
      'background' => BackgroundOp.fromJson(json),
      'adjust' => AdjustOp.fromJson(json),
      _ => throw FormatException('Unknown ImageOp type: $op'),
    };
  }

  /// Parses a serialised recipe; throws [FormatException] on corrupt data.
  static List<ImageOp> listFromJson(String json) =>
      (jsonDecode(json) as List<Object?>)
          .map(
            (Object? item) => ImageOp.fromJson(
              (item as Map<Object?, Object?>).cast<String, Object?>(),
            ),
          )
          .toList(growable: false);
}

/// Crops to a normalised rectangle.
final class CropOp extends ImageOp {
  const CropOp(this.rect);

  @override
  String get opType => 'crop';

  @override
  bool get reframes => true;

  final RectN rect;

  @override
  Map<String, Object?> toJson() => {
    'op': opType,
    'rect': {
      'left': rect.left,
      'top': rect.top,
      'right': rect.right,
      'bottom': rect.bottom,
    },
  };

  static CropOp fromJson(Map<String, Object?> json) {
    final rect = (json['rect'] as Map<Object?, Object?>)
        .cast<String, Object?>();
    return CropOp(
      RectN(
        (rect['left'] as num).toDouble(),
        (rect['top'] as num).toDouble(),
        (rect['right'] as num).toDouble(),
        (rect['bottom'] as num).toDouble(),
      ),
    );
  }

  @override
  bool operator ==(Object other) => other is CropOp && other.rect == rect;

  @override
  int get hashCode => Object.hash(opType, rect);
}

/// Perspective-corrects to the given quadrilateral.
final class PerspectiveOp extends ImageOp {
  const PerspectiveOp(this.quad, {this.aspect});

  @override
  String get opType => 'perspective';

  @override
  bool get reframes => true;

  final Quad quad;

  /// Width ÷ height of the picture that comes out ([Quad.sheetAspect]);
  /// `null` takes the lengths of the quad's sides as they are, as every
  /// recipe before 2026-12-28 did.
  final double? aspect;

  @override
  Map<String, Object?> toJson() => {
    'op': opType,
    'quad': {
      for (var i = 0; i < 4; i++)
        'p$i': {'x': quad.corners[i].x, 'y': quad.corners[i].y},
    },
    'aspect': ?aspect,
  };

  static PerspectiveOp fromJson(Map<String, Object?> json) {
    final quad = (json['quad'] as Map<Object?, Object?>)
        .cast<String, Object?>();
    PointN point(String key) {
      final p = (quad[key] as Map<Object?, Object?>).cast<String, Object?>();
      return PointN((p['x'] as num).toDouble(), (p['y'] as num).toDouble());
    }

    return PerspectiveOp(
      Quad(point('p0'), point('p1'), point('p2'), point('p3')),
      aspect: (json['aspect'] as num?)?.toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PerspectiveOp && other.quad == quad && other.aspect == aspect;

  @override
  int get hashCode => Object.hash(opType, quad, aspect);
}

/// Rotates by a number of 90° turns, clockwise.
final class RotateOp extends ImageOp {
  const RotateOp(this.quarterTurns);

  @override
  String get opType => 'rotate';

  @override
  bool get reframes => true;

  final int quarterTurns;

  @override
  Map<String, Object?> toJson() => {'op': opType, 'quarterTurns': quarterTurns};

  static RotateOp fromJson(Map<String, Object?> json) =>
      RotateOp((json['quarterTurns'] as num).toInt());

  @override
  bool operator ==(Object other) =>
      other is RotateOp && other.quarterTurns == quarterTurns;

  @override
  int get hashCode => Object.hash(opType, quarterTurns);
}

/// Adds a brightness delta in `[-1, 1]`.
final class BrightnessOp extends ImageOp {
  const BrightnessOp(this.delta);

  @override
  String get opType => 'brightness';

  final double delta;

  @override
  Map<String, Object?> toJson() => {'op': opType, 'delta': delta};

  static BrightnessOp fromJson(Map<String, Object?> json) =>
      BrightnessOp((json['delta'] as num).toDouble());

  @override
  bool operator ==(Object other) =>
      other is BrightnessOp && other.delta == delta;

  @override
  int get hashCode => Object.hash(opType, delta);
}

/// Multiplies contrast by a factor (1.0 = unchanged).
final class ContrastOp extends ImageOp {
  const ContrastOp(this.factor);

  @override
  String get opType => 'contrast';

  final double factor;

  @override
  Map<String, Object?> toJson() => {'op': opType, 'factor': factor};

  static ContrastOp fromJson(Map<String, Object?> json) =>
      ContrastOp((json['factor'] as num).toDouble());

  @override
  bool operator ==(Object other) =>
      other is ContrastOp && other.factor == factor;

  @override
  int get hashCode => Object.hash(opType, factor);
}

/// Adjusts exposure in EV stops.
final class ExposureOp extends ImageOp {
  const ExposureOp(this.ev);

  @override
  String get opType => 'exposure';

  final double ev;

  @override
  Map<String, Object?> toJson() => {'op': opType, 'ev': ev};

  static ExposureOp fromJson(Map<String, Object?> json) =>
      ExposureOp((json['ev'] as num).toDouble());

  @override
  bool operator ==(Object other) => other is ExposureOp && other.ev == ev;

  @override
  int get hashCode => Object.hash(opType, ev);
}

/// Sharpens by an amount in `[0, 1]`.
final class SharpenOp extends ImageOp {
  const SharpenOp(this.amount);

  @override
  String get opType => 'sharpen';

  final double amount;

  @override
  Map<String, Object?> toJson() => {'op': opType, 'amount': amount};

  static SharpenOp fromJson(Map<String, Object?> json) =>
      SharpenOp((json['amount'] as num).toDouble());

  @override
  bool operator ==(Object other) =>
      other is SharpenOp && other.amount == amount;

  @override
  int get hashCode => Object.hash(opType, amount);
}

/// The editor's sliders in one op: tone, colour and sharpness, each `0`
/// when untouched. Tone and colour run per pixel in a fixed order —
/// exposure (±1 stop), brightness (a gamma curve, so black and white
/// stay put), contrast (around mid-grey), highlights and shadows (lifted
/// or pulled where the luminance is bright or dark), saturation, warmth
/// — then sharpness, the 3×3 kernel of [SharpenOp]. Deterministic; the
/// Kotlin kernel (`PixelOps.adjust`) and the Dart reference agree.
///
/// Every field is in `[-1, 1]` except [sharpness], in `[0, 1]`.
final class AdjustOp extends ImageOp {
  const AdjustOp({
    this.brightness = 0,
    this.contrast = 0,
    this.exposure = 0,
    this.highlights = 0,
    this.shadows = 0,
    this.saturation = 0,
    this.warmth = 0,
    this.sharpness = 0,
  });

  @override
  String get opType => 'adjust';

  final double brightness;
  final double contrast;
  final double exposure;
  final double highlights;
  final double shadows;
  final double saturation;
  final double warmth;
  final double sharpness;

  /// Nothing moved: the op would leave every pixel as it is.
  bool get isIdentity =>
      brightness == 0 &&
      contrast == 0 &&
      exposure == 0 &&
      highlights == 0 &&
      shadows == 0 &&
      saturation == 0 &&
      warmth == 0 &&
      sharpness == 0;

  AdjustOp copyWith({
    double? brightness,
    double? contrast,
    double? exposure,
    double? highlights,
    double? shadows,
    double? saturation,
    double? warmth,
    double? sharpness,
  }) => AdjustOp(
    brightness: brightness ?? this.brightness,
    contrast: contrast ?? this.contrast,
    exposure: exposure ?? this.exposure,
    highlights: highlights ?? this.highlights,
    shadows: shadows ?? this.shadows,
    saturation: saturation ?? this.saturation,
    warmth: warmth ?? this.warmth,
    sharpness: sharpness ?? this.sharpness,
  );

  @override
  Map<String, Object?> toJson() => {
    'op': opType,
    'brightness': brightness,
    'contrast': contrast,
    'exposure': exposure,
    'highlights': highlights,
    'shadows': shadows,
    'saturation': saturation,
    'warmth': warmth,
    'sharpness': sharpness,
  };

  static AdjustOp fromJson(Map<String, Object?> json) {
    double read(String key) => (json[key] as num?)?.toDouble() ?? 0;
    return AdjustOp(
      brightness: read('brightness'),
      contrast: read('contrast'),
      exposure: read('exposure'),
      highlights: read('highlights'),
      shadows: read('shadows'),
      saturation: read('saturation'),
      warmth: read('warmth'),
      sharpness: read('sharpness'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AdjustOp &&
      other.brightness == brightness &&
      other.contrast == contrast &&
      other.exposure == exposure &&
      other.highlights == highlights &&
      other.shadows == shadows &&
      other.saturation == saturation &&
      other.warmth == warmth &&
      other.sharpness == sharpness;

  @override
  int get hashCode => Object.hash(
    opType,
    brightness,
    contrast,
    exposure,
    highlights,
    shadows,
    saturation,
    warmth,
    sharpness,
  );
}

/// Denoises at a strength level.
final class DenoiseOp extends ImageOp {
  const DenoiseOp(this.strength);

  @override
  String get opType => 'denoise';

  final DenoiseStrength strength;

  @override
  Map<String, Object?> toJson() => {'op': opType, 'strength': strength.name};

  static DenoiseOp fromJson(Map<String, Object?> json) => DenoiseOp(
    DenoiseStrength.values.firstWhere(
      (DenoiseStrength s) => s.name == json['strength'],
    ),
  );

  @override
  bool operator ==(Object other) =>
      other is DenoiseOp && other.strength == strength;

  @override
  int get hashCode => Object.hash(opType, strength);
}

/// Resizes; at most one dimension may be null (aspect preserved).
final class ResizeOp extends ImageOp {
  const ResizeOp({this.width, this.height, required this.fit});

  @override
  String get opType => 'resize';

  @override
  bool get reframes => true;

  final int? width;
  final int? height;
  final FitMode fit;

  @override
  Map<String, Object?> toJson() => {
    'op': opType,
    'width': width,
    'height': height,
    'fit': fit.name,
  };

  static ResizeOp fromJson(Map<String, Object?> json) => ResizeOp(
    width: (json['width'] as num?)?.toInt(),
    height: (json['height'] as num?)?.toInt(),
    fit: FitMode.values.firstWhere((FitMode f) => f.name == json['fit']),
  );

  @override
  bool operator ==(Object other) =>
      other is ResizeOp &&
      other.width == width &&
      other.height == height &&
      other.fit == fit;

  @override
  int get hashCode => Object.hash(opType, width, height, fit);
}

/// Applies a named filter preset.
final class FilterOp extends ImageOp {
  const FilterOp(this.id);

  @override
  String get opType => 'filter';

  /// A thumb impression is also cut square.
  @override
  bool get reframes => id == 'thumb';

  final FilterId id;

  @override
  Map<String, Object?> toJson() => {'op': opType, 'id': id};

  static FilterOp fromJson(Map<String, Object?> json) =>
      FilterOp(json['id'] as String);

  @override
  bool operator ==(Object other) => other is FilterOp && other.id == id;

  @override
  int get hashCode => Object.hash(opType, id);
}

/// The eraser: what the brush went over is clean paper again, in the
/// paper's own colours — a finger, a punch hole, a stray mark. Where a
/// stroke keeps the writing ([BrushStroke.keep]), only the stain on it
/// goes. Nothing is ever added.
///
/// It is written down as a filter with strokes
/// (`{"op":"filter","id":"erase","strokes":[…]}`): an app from before it
/// cannot open an entry that has an op it does not know, while a filter it
/// does not know only keeps it from making the picture again.
final class EraseOp extends ImageOp {
  const EraseOp(this.strokes);

  static const FilterId id = 'erase';

  @override
  String get opType => 'erase';

  /// In the order they were painted; a stroke that keeps nothing wins over
  /// one that keeps the writing, whichever came first.
  final List<BrushStroke> strokes;

  @override
  Map<String, Object?> toJson() => {
    'op': 'filter',
    'id': id,
    'strokes': [for (final s in strokes) s.toJson()],
  };

  static EraseOp fromJson(Map<String, Object?> json) => EraseOp([
    for (final s in json['strokes'] as List<Object?>? ?? const [])
      BrushStroke.fromJson((s! as Map<Object?, Object?>).cast()),
  ]);

  @override
  bool operator ==(Object other) =>
      other is EraseOp &&
      other.strokes.length == strokes.length &&
      strokes.indexed.every((s) => other.strokes[s.$1] == s.$2);

  @override
  int get hashCode => Object.hash(opType, Object.hashAll(strokes));
}

/// Background removal/replacement. Deterministic when the mask comes
/// from the border flood fill; a learned matte is not, and an evicted
/// version carrying one cannot be re-materialized (§10.3).
final class BackgroundOp extends ImageOp {
  const BackgroundOp(this.spec);

  @override
  String get opType => 'background';

  @override
  bool get deterministic => spec.method == BackgroundMethod.floodFill;

  final BackgroundSpec spec;

  @override
  Map<String, Object?> toJson() => {'op': opType, 'spec': spec.toJson()};

  static BackgroundOp fromJson(Map<String, Object?> json) => BackgroundOp(
    BackgroundSpec.fromJson(
      (json['spec'] as Map<Object?, Object?>).cast<String, Object?>(),
    ),
  );

  @override
  bool operator ==(Object other) => other is BackgroundOp && other.spec == spec;

  @override
  int get hashCode => Object.hash(opType, spec);
}
