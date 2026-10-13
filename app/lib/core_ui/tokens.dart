/// Design tokens for dokki.
///
/// The visual language: a vault should feel calm, precise and quiet —
/// ink on paper. The chrome is monochrome (near-black ink on a warm
/// off-white in light mode, the inverse in dark) so the documents
/// themselves own the colour. One restrained brass accent is reserved
/// for security affordances (locks, keys, the recovery passphrase) so it
/// always means "this is about your keys"; each entry type adds a muted
/// hue, used only in small marks.
library;

import 'package:flutter/material.dart';
import 'package:vault_domain/vault_domain.dart';
import '../l10n/l10n.dart';

abstract final class DokkiColors {
  /// The ink: primary actions and text in light mode.
  static const ink = Color(0xFF15171B);

  /// Reserved for security affordances only.
  static const brass = Color(0xFFB8862B);

  /// Light "paper" ground and the surfaces stacked on it.
  static const paper = Color(0xFFF6F5F2);
  static const paperLow = Color(0xFFEFEEEA);
  static const paperMid = Color(0xFFE9E8E3);
  static const paperHigh = Color(0xFFFFFFFF);

  /// Dark "slate" ground.
  static const slate = Color(0xFF0E0F11);
  static const slateLow = Color(0xFF17191C);
  static const slateMid = Color(0xFF1E2024);
  static const slateHigh = Color(0xFF272A2F);

  /// Light ink for dark mode: primary actions and text.
  static const chalk = Color(0xFFF1F0ED);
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
  static const double chip = 12;
  static const double tile = 16;
  static const double card = 22;
  static const double sheet = 32;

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

  /// A brand-neutral hue; tinted onto the current scheme at low alpha.
  final Color hue;

  /// The type's name ("Photo"), in the current language.
  String label(AppLocalizations l) => l.entryTypeName(type.name);

  /// The plural ("Photos"), for filter chips.
  String pluralLabel(AppLocalizations l) => l.entryTypePlural(type.name);

  /// One line of copy for the "add" sheet.
  String hint(AppLocalizations l) => l.entryTypeHint(type.name);

  static EntryTypeStyle of(EntryType type) => switch (type) {
    EntryType.photo => const EntryTypeStyle(
      type: EntryType.photo,
      icon: Icons.photo_outlined,
      hue: Color(0xFF3B6EA5),
    ),
    EntryType.id => const EntryTypeStyle(
      type: EntryType.id,
      icon: Icons.badge_outlined,
      hue: Color(0xFF6D4FA3),
    ),
    EntryType.signature => const EntryTypeStyle(
      type: EntryType.signature,
      icon: Icons.draw_outlined,
      hue: Color(0xFF2B8A7E),
    ),
    EntryType.thumbprint => const EntryTypeStyle(
      type: EntryType.thumbprint,
      icon: Icons.fingerprint,
      hue: Color(0xFFB8862B),
    ),
    EntryType.document => const EntryTypeStyle(
      type: EntryType.document,
      icon: Icons.description_outlined,
      hue: Color(0xFF4E8A3E),
    ),
  };

  /// Tint for badges and empty tiles: the hue blended into the surface.
  Color tintOn(ColorScheme scheme) => Color.alphaBlend(
    hue.withValues(alpha: scheme.brightness == Brightness.dark ? 0.22 : 0.12),
    scheme.surfaceContainer,
  );

  Color foregroundOn(ColorScheme scheme) => scheme.brightness == Brightness.dark
      ? Color.lerp(hue, Colors.white, 0.35)!
      : Color.lerp(hue, Colors.black, 0.15)!;
}
