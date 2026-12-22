/// The sizes online application forms ask for (2026-12-22): exact pixels,
/// a file-size window, JPG only. The figures are the ones printed in the
/// forms' own upload instructions — Indian bank recruitment notices of
/// 2024–2025 publish the same four (docs/DESIGN.md, "Export").
///
/// The pixel size is what the form calls "preferred" and the file size
/// is what it enforces, so an export at one of these sizes keeps the
/// exact pixels and, if the best-quality JPEG is still too small, pads
/// the file up to the minimum (`exportPadToMinimumBytes`).
library;

import 'package:vault_domain/vault_domain.dart';

final class FormSize {
  const FormSize({
    required this.id,
    required this.widthPx,
    required this.heightPx,
    required this.minKB,
    required this.maxKB,
  });

  /// Key for the size's name in the translations ("formPhoto").
  final String id;
  final int widthPx;
  final int heightPx;
  final int minKB;
  final int maxKB;

  /// width ÷ height, for a crop frame of the same shape.
  double get aspectRatio => widthPx / heightPx;

  /// Exactly these pixels; the source is cropped to the shape if it
  /// differs (`FitMode.cover`).
  RasterSpec get raster => RasterSpec(width: widthPx, height: heightPx);

  /// The window, enforced at the top; the pixels never shrink to meet it.
  QualitySpec get quality => QualitySpec(
    minBytes: minKB * 1024,
    maxBytes: maxKB * 1024,
    allowDownscale: false,
  );

  Map<String, Object?> get extensions => const {exportPadToMinimumBytes: true};

  /// `200 × 230 px`.
  String get pixelLabel => '$widthPx × $heightPx px';

  /// `20–50 KB`.
  String get sizeLabel => '$minKB–$maxKB KB';
}

/// A passport-style photo: 4.5 × 3.5 cm, 200 × 230 px, 20–50 KB.
const formPhoto = FormSize(
  id: 'formPhoto',
  widthPx: 200,
  heightPx: 230,
  minKB: 20,
  maxKB: 50,
);

/// A signature box: 140 × 60 px, 10–20 KB.
const formSignature = FormSize(
  id: 'formSignature',
  widthPx: 140,
  heightPx: 60,
  minKB: 10,
  maxKB: 20,
);

/// A left-thumb impression: 3 × 3 cm, 240 × 240 px, 20–50 KB.
const formThumb = FormSize(
  id: 'formThumb',
  widthPx: 240,
  heightPx: 240,
  minKB: 20,
  maxKB: 50,
);

/// A handwritten declaration: 10 × 5 cm, 800 × 400 px, 50–100 KB.
const formDeclaration = FormSize(
  id: 'formDeclaration',
  widthPx: 800,
  heightPx: 400,
  minKB: 50,
  maxKB: 100,
);

/// The form sizes offered for an entry of [type], the one it is most
/// likely for first. A photo, signature or thumbprint is offered all
/// three — they are one kind, "Photo", to the user (2026-12-22); an ID
/// leaves as a card, so it has none.
List<FormSize> formSizesFor(EntryType type) => switch (type) {
  EntryType.photo => const [formPhoto, formSignature, formThumb],
  EntryType.signature => const [formSignature, formPhoto, formThumb],
  EntryType.thumbprint => const [formThumb, formSignature, formPhoto],
  EntryType.document => const [formDeclaration],
  EntryType.id => const [],
};
