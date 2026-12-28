/// The looks the editor offers (§5.3): recipes over the deterministic op
/// set, so every version made with one re-materializes after eviction and
/// both pipelines agree. A version keeps the recipe, not the look's name:
/// what stands here can change without touching a version saved before.
library;

import 'package:vault_domain/vault_domain.dart';

enum DocumentFilter {
  // ── Pages and cards ──

  /// A page as a good scanner gives it: white paper under even light, dark
  /// print, colours that stand out.
  magicColor([FilterOp('page.magic'), SharpenOp(0.25)]),

  /// The same for a card, which keeps the colour it is printed on.
  magicCard([FilterOp('card.magic'), SharpenOp(0.25)]),

  /// The hand's or the phone's shadow and uneven light gone; everything else
  /// as it was photographed.
  noShadow([FilterOp('page.clear')]),

  /// Lifts a dim photo of a page.
  lighten([BrightnessOp(0.15), ContrastOp(1.1)]),

  /// Shades of grey on white.
  grayscale([FilterOp('page.grey')]),

  /// Black on white, like a good photocopy.
  blackAndWhite([FilterOp('page.bw')]),

  /// Black on white with faint print made as dark as the rest.
  boldPrint([FilterOp('page.bold')]),

  /// Light grey print, and of dark areas the outline: for the printer.
  inkSaver([FilterOp('page.eco')]),

  // ── Ink on paper: a signature, a thumb impression ──

  /// The ink in its own colour on pure white.
  cleanInk([FilterOp('ink.own')]),
  blackInk([FilterOp('ink.black')]),
  blueInk([FilterOp('ink.blue')]),

  /// "Sharpen", for a photographed ink thumb impression: the ridges crisp in
  /// the ink's own colour on pure white, and the print cropped square.
  sharpen([FilterOp('thumb')]),

  // ── Photos ──

  /// The photo's full range, and white that is white: a lamp's yellow, haze
  /// and dimness go.
  auto([FilterOp('photo.auto')]),
  bright([
    AdjustOp(brightness: 0.3, contrast: 0.1, exposure: 0.15, saturation: 0.05),
  ]),
  vivid([AdjustOp(contrast: 0.15, saturation: 0.25)]),

  /// For a photo a little out of focus.
  crisp([AdjustOp(contrast: 0.08, saturation: 0.05, sharpness: 1)]),
  warm([AdjustOp(warmth: 0.35)]),
  cool([AdjustOp(warmth: -0.35)]),
  monochrome([FilterOp('grayscale')]);

  const DocumentFilter(this.ops);

  final List<ImageOp> ops;

  /// The looks worth offering for [type], the one most people want first.
  /// None is ever put on by itself.
  static List<DocumentFilter> forType(EntryType type) => switch (type) {
    EntryType.document => const [
      magicColor,
      noShadow,
      lighten,
      grayscale,
      blackAndWhite,
      boldPrint,
      inkSaver,
    ],
    EntryType.id => const [
      magicCard,
      noShadow,
      lighten,
      grayscale,
      blackAndWhite,
      boldPrint,
    ],
    EntryType.photo => const [
      auto,
      bright,
      vivid,
      crisp,
      warm,
      cool,
      monochrome,
    ],
    EntryType.signature => const [
      cleanInk,
      blackInk,
      blueInk,
      grayscale,
      blackAndWhite,
    ],
    EntryType.thumbprint => const [
      sharpen,
      cleanInk,
      blackInk,
      blueInk,
      grayscale,
      blackAndWhite,
      lighten,
    ],
  };
}
