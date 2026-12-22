/// The sizes these documents are actually asked for: a passport photo at
/// 35 × 45 mm, a signature and a thumb impression in the same wide
/// 35 × 15 mm box. One catalogue, used three times — the crop presets in the
/// editor, the output dimensions of a raster export, and the size each
/// copy prints at on a sheet.
///
/// Millimetres are the source of truth because that is how forms specify
/// them; pixels follow from a DPI, not the other way round.
library;

import 'package:vault_domain/vault_domain.dart';

final class PrintSize {
  const PrintSize(this.id, this.label, this.widthMm, this.heightMm);

  /// Stable key for this size, independent of language — the app looks
  /// its name up by it.
  final String id;

  /// The English name, for logs and tests; the UI shows a translation.
  final String label;
  final double widthMm;
  final double heightMm;

  /// Width ÷ height — what a crop must match for the print to come out
  /// at exactly [widthMm] × [heightMm] with nothing cut off.
  double get aspectRatio => widthMm / heightMm;

  /// `35 × 45 mm`.
  String get dimensions => '${_mm(widthMm)} × ${_mm(heightMm)} mm';

  /// The pixels this size needs at [dpi] (300 for print, §11.1).
  ({int width, int height}) pixelsAt(int dpi) => (
    width: (widthMm / 25.4 * dpi).round(),
    height: (heightMm / 25.4 * dpi).round(),
  );

  static String _mm(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
}

/// The common sizes for [type], most-used first — [defaultPrintSizeFor]
/// is the head of this list. A document keeps its scan's own shape, so
/// its list is empty: paper size, not content size, is what it has.
List<PrintSize> printSizesFor(EntryType type) => switch (type) {
  EntryType.photo => _photoSizes,
  EntryType.signature => _signatureSizes,
  EntryType.thumbprint => _thumbprintSizes,
  EntryType.id => _idSizes,
  EntryType.document => const [],
};

/// What this type is usually for — offered first, and pre-selected.
PrintSize? defaultPrintSizeFor(EntryType type) =>
    printSizesFor(type).firstOrNull;

const _photoSizes = [
  PrintSize('passport', 'Passport 35 × 45', 35, 45),
  PrintSize('stamp', 'Stamp 20 × 25', 20, 25),
  PrintSize('visa', 'Visa 2 × 2 in', 50.8, 50.8),
  PrintSize('square', 'Square 1:1', 40, 40),
  PrintSize('postcard', 'Postcard 4 × 6 in', 101.6, 152.4),
];

const _signatureSizes = [
  PrintSize('formBox', 'Form box 35 × 15', 35, 15),
  PrintSize('wide', 'Wide 50 × 20', 50, 20),
  PrintSize('cheque', 'Cheque 60 × 15', 60, 15),
];

const _thumbprintSizes = [
  PrintSize('formBox', 'Form box 35 × 15', 35, 15),
  PrintSize('impression', 'Impression 30 × 30', 30, 30),
  PrintSize('small', 'Small 20 × 20', 20, 20),
  PrintSize('box', 'Box 35 × 35', 35, 35),
];

const _idSizes = [
  PrintSize('card', 'Card 85.6 × 54', 85.6, 54),
  PrintSize('halfCard', 'Half card 43 × 54', 42.8, 54),
];
