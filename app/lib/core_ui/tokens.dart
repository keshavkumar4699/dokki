/// Design tokens for dokki.
///
/// The visual language (2026-12-22, docs/DESIGN.md "Visual design"): calm
/// and trustworthy, but alive. One cobalt seed gives the Material 3
/// scheme — tinted surfaces, a vivid primary for the one thing to do on
/// each screen. Brass stays reserved for security affordances (locks,
/// keys, the vault PIN) so it always means "this is about your keys".
/// Each kind of item has its own clear hue — coral photos, violet IDs,
/// teal documents — used on its marks, tiles and placeholders so a list
/// reads at a glance. Shapes are generous (cards 26, sheets 32) and
/// buttons are pills.
library;

import 'package:flutter/material.dart';
import 'package:vault_domain/vault_domain.dart';
import '../l10n/l10n.dart';

abstract final class DokkiColors {
  /// The seed of the whole scheme: a confident cobalt.
  static const seed = Color(0xFF2B59E8);

  /// The primary, vivid in both modes (the seeded tone is a little
  /// grey for the one button that matters on a screen).
  static const primaryLight = Color(0xFF2B55E0);
  static const primaryDark = Color(0xFFB7C6FF);

  /// Reserved for security affordances only.
  static const brass = Color(0xFFB8862B);
  static const brassLight = Color(0xFF8F6310);
  static const brassDark = Color(0xFFF0BE62);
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
  static const double gutter = 20;
}

abstract final class DokkiRadius {
  static const double chip = 14;
  static const double tile = 20;
  static const double card = 26;
  static const double sheet = 32;

  /// The Add button: a rounded square, not a circle (M3 Expressive).
  static const double fab = 22;

  /// The floating tab bar.
  static const double bar = 32;

  /// Fully rounded ends: buttons, chips, the add pill.
  static const double pill = 999;
}

abstract final class DokkiDuration {
  static const fast = Duration(milliseconds: 160);
  static const normal = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 420);

  /// Route changes and sheets: long enough to read as one motion.
  static const page = Duration(milliseconds: 480);
}

/// Each entry type carries a fixed icon and hue so a grid is scannable at
/// a glance. Hues are muted so thumbnails, not chrome, own the colour.
final class EntryTypeStyle {
  const EntryTypeStyle({
    required this.type,
    required this.icon,
    required this.hue,
  });

  final EntryType type;
  final IconData icon;

  /// The kind's own colour; tinted onto the current scheme for tiles.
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
      hue: Color(0xFFE2603F),
    ),
    EntryType.signature => const EntryTypeStyle(
      type: EntryType.signature,
      icon: Icons.draw_rounded,
      hue: Color(0xFFD04578),
    ),
    EntryType.thumbprint => const EntryTypeStyle(
      type: EntryType.thumbprint,
      icon: Icons.fingerprint_rounded,
      hue: Color(0xFFD7821A),
    ),
    EntryType.id => const EntryTypeStyle(
      type: EntryType.id,
      icon: Icons.badge_rounded,
      hue: Color(0xFF7652DE),
    ),
    EntryType.document => const EntryTypeStyle(
      type: EntryType.document,
      icon: Icons.description_rounded,
      hue: Color(0xFF0F9480),
    ),
  };

  /// Tint for badges and empty tiles: the hue blended into the surface.
  Color tintOn(ColorScheme scheme) => Color.alphaBlend(
    hue.withValues(alpha: scheme.brightness == Brightness.dark ? 0.26 : 0.14),
    scheme.surfaceContainerLow,
  );

  Color foregroundOn(ColorScheme scheme) => scheme.brightness == Brightness.dark
      ? Color.lerp(hue, Colors.white, 0.35)!
      : Color.lerp(hue, Colors.black, 0.15)!;
}
