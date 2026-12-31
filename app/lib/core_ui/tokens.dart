/// Design tokens for dokki.
///
/// The visual language (2026-12-22, docs/DESIGN.md "Visual design"): a
/// charcoal ground with cream on it. Cream is what you can press; sky is
/// how far along something is, and the one round Add button; light stone
/// cards hold the vault's items, and the items themselves — tilted, like
/// covers on a shelf — are the only other colour on a screen. Corners are
/// round, type is one geometric family ([DokkiFont]).
///
/// One look, day and night: the ground is dark in both system modes, and
/// cream areas ([DokkiTheme.cream]) carry the light side of it.
library;

import 'package:flutter/material.dart';
import 'package:vault_domain/vault_domain.dart';
import '../l10n/l10n.dart';

abstract final class DokkiColors {
  /// The ground, top to bottom: charcoal with a breath of violet at both
  /// ends.
  static const groundTop = Color(0xFF2E2D35);
  static const ground = Color(0xFF1B1B1C);
  static const groundBottom = Color(0xFF26252C);

  /// The bottom bar, and the canvas behind a picture that is judged.
  static const bar = Color(0xFF111113);

  /// Panels on the ground: the lighter one for what a screen is about,
  /// the darker one for what sits beside it.
  static const haze = Color(0xFF585659);
  static const smoke = Color(0xFF413C40);

  /// Everything to press, and the words on the ground.
  static const cream = Color(0xFFFFFBF2);

  /// The cards that hold the vault's items.
  static const stone = Color(0xFFDAD7D2);

  /// Progress, and the Add button.
  static const sky = Color(0xFFB5CFF7);

  /// Words on cream, stone and sky.
  static const ink = Color(0xFF1B1B1C);
}

/// The app's one typeface: Outfit (SIL OFL 1.1, `assets/fonts/OFL.txt`).
/// Scripts it does not draw — every Indian one — come from the phone.
abstract final class DokkiFont {
  static const family = 'Outfit';
}

abstract final class DokkiSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// The side margin of every screen.
  static const double gutter = 24;
}

abstract final class DokkiRadius {
  static const double chip = 14;

  /// Cream buttons: a rounded rectangle, not a pill.
  static const double button = 18;
  static const double tile = 18;
  static const double card = 24;
  static const double sheet = 30;

  /// The bottom bar's upper corners, and the foot of a cream area.
  static const double bar = 28;

  /// Fully rounded ends: the grey people row, count bubbles.
  static const double pill = 999;
}

abstract final class DokkiDuration {
  static const fast = Duration(milliseconds: 160);
  static const normal = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 420);

  /// Route changes and sheets: long enough to read as one motion.
  static const page = Duration(milliseconds: 480);
}

/// Each entry type carries a fixed icon and a cover colour. The colour
/// stands in for a cover until there is one, and marks the type wherever
/// a cover is not shown — a shelf's worth of them reads at a glance.
final class EntryTypeStyle {
  const EntryTypeStyle({
    required this.type,
    required this.icon,
    required this.hue,
  });

  final EntryType type;
  final IconData icon;

  /// The kind's cover colour; ink reads on every one of them.
  final Color hue;

  /// The type's name ("Photo"), in the current language.
  String label(AppLocalizations l) => l.entryTypeName(type.name);

  /// The plural ("Photos"), for filter chips.
  String pluralLabel(AppLocalizations l) => l.entryTypePlural(type.name);

  /// One line of copy for the "add" sheet.
  String hint(AppLocalizations l) => l.entryTypeHint(type.name);

  static EntryTypeStyle of(EntryType type) => switch (type) {
    // Photo, signature and thumbprint are one "Photo" when adding
    // (2026-12-22): warm neighbours of one family.
    EntryType.photo => const EntryTypeStyle(
      type: EntryType.photo,
      icon: Icons.portrait_rounded,
      hue: Color(0xFFF9B9C6),
    ),
    EntryType.signature => const EntryTypeStyle(
      type: EntryType.signature,
      icon: Icons.draw_rounded,
      hue: Color(0xFFF4C98B),
    ),
    EntryType.thumbprint => const EntryTypeStyle(
      type: EntryType.thumbprint,
      icon: Icons.fingerprint_rounded,
      hue: Color(0xFFCBB8F0),
    ),
    EntryType.id => const EntryTypeStyle(
      type: EntryType.id,
      icon: Icons.badge_rounded,
      hue: Color(0xFF9CC0F5),
    ),
    EntryType.document => const EntryTypeStyle(
      type: EntryType.document,
      icon: Icons.description_rounded,
      hue: Color(0xFFC9D38A),
    ),
  };

  /// What badges and stand-in covers are painted with. The same on the
  /// dark ground and on cream, like a real cover.
  Color tintOn(ColorScheme scheme) => hue;

  Color foregroundOn(ColorScheme scheme) => DokkiColors.ink;
}
