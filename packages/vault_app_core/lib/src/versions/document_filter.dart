/// The basic filters document scanners offer, as recipes over the
/// deterministic op set (§5.3) — every one re-materializes after eviction
/// and both pipelines agree. A thumbprint's Sharpen is the one with a
/// kernel of its own (`FilterOp('thumb')`, Kotlin `CvOps` and Dart
/// `dart_cv`, the same integer arithmetic).
library;

import 'package:vault_domain/vault_domain.dart';

enum DocumentFilter {
  magicColor(
    'Magic color',
    'Brighter, punchier colours and sharper text.',
    DocumentFilterOps.magicColor,
  ),
  lighten('Lighten', 'Lifts a dim photo of a page.', DocumentFilterOps.lighten),
  grayscale(
    'Grayscale',
    'Drops the colour, keeps the shading.',
    DocumentFilterOps.grayscale,
  ),
  blackAndWhite(
    'Black & white',
    'Crisp black on white, like a fax.',
    DocumentFilterOps.blackAndWhite,
  ),

  /// "Sharpen", for a photographed ink thumb impression: the paper's
  /// light is flattened to pure white, the ridges come out crisp in the
  /// ink's own colour, and the print is cropped square
  /// (`FilterOp('thumb')`, a kernel in both pipelines). Offered, never
  /// applied by itself.
  sharpen(
    'Sharpen',
    'Crisp ridges in the ink’s colour on pure white, cropped square.',
    DocumentFilterOps.sharpen,
  );

  const DocumentFilter(this.label, this.hint, this.ops);

  final String label;
  final String hint;
  final List<ImageOp> ops;

  /// The filters worth offering for [type]: Sharpen only for a
  /// thumbprint, where it is also the first choice.
  static List<DocumentFilter> forType(EntryType type) =>
      type == EntryType.thumbprint
      ? const [sharpen, grayscale, blackAndWhite, lighten]
      : const [magicColor, lighten, grayscale, blackAndWhite];
}

/// The recipes themselves, `const` so a session can add them by value.
abstract final class DocumentFilterOps {
  static const magicColor = <ImageOp>[
    ContrastOp(1.3),
    BrightnessOp(0.06),
    SharpenOp(0.25),
  ];
  static const lighten = <ImageOp>[BrightnessOp(0.15), ContrastOp(1.1)];
  static const grayscale = <ImageOp>[FilterOp('grayscale')];
  static const blackAndWhite = <ImageOp>[FilterOp('bw')];
  static const sharpen = <ImageOp>[FilterOp('thumb')];
}
