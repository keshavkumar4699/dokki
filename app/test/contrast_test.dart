/// Words must be readable on whatever they are put on: every pair of text
/// and surface the look is built from reaches 4.5:1, the least Android asks
/// for body text (docs/DESIGN.md, "Accessibility").
library;

import 'package:dokki/core_ui/theme.dart';
import 'package:dokki/core_ui/tokens.dart';
import 'package:dokki/core_ui/widgets/surfaces.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_domain/vault_domain.dart';

double _contrast(Color words, Color surface) {
  final a = Color.alphaBlend(words, surface).computeLuminance();
  final b = surface.computeLuminance();
  final (light, dark) = a > b ? (a, b) : (b, a);
  return (light + 0.05) / (dark + 0.05);
}

void main() {
  final onDark = DokkiTheme.dark().colorScheme;
  final onCream = DokkiTheme.cream().colorScheme;

  void readable(String what, Color words, Iterable<Color> surfaces) {
    for (final surface in surfaces) {
      expect(
        _contrast(words, surface),
        greaterThanOrEqualTo(4.5),
        reason: '$what on $surface',
      );
    }
  }

  test('the ground and what a screen is built on', () {
    const ground = [
      DokkiColors.groundTop,
      DokkiColors.ground,
      DokkiColors.groundBottom,
      DokkiColors.bar,
    ];
    readable('words', DokkiColors.cream, ground);
    readable('quiet words', onDark.onSurfaceVariant, ground);
    readable('an error', onDark.error, ground);
  });

  test('panels, light and dark', () {
    for (final tone in PanelTone.values) {
      readable('words on ${tone.name}', tone.on, tone.fill);
      // The people row is the one panel with nothing quiet on it.
      if (tone != PanelTone.mist) {
        final scheme = tone.on == DokkiColors.cream ? onDark : onCream;
        readable('quiet words', scheme.onSurfaceVariant, tone.fill);
      }
    }
  });

  test('sheets, cards and fields in both schemes', () {
    for (final scheme in [onDark, onCream]) {
      final surfaces = [
        scheme.surface,
        scheme.surfaceContainerLowest,
        scheme.surfaceContainerLow,
        scheme.surfaceContainer,
        scheme.surfaceContainerHigh,
        scheme.surfaceContainerHighest,
      ];
      readable('words', scheme.onSurface, surfaces);
      readable('quiet words', scheme.onSurfaceVariant, surfaces);
      readable('primary', scheme.onPrimary, [scheme.primary]);
      readable('secondary', scheme.onSecondary, [scheme.secondary]);
      readable('quieter button', scheme.onSecondaryContainer, [
        scheme.secondaryContainer,
      ]);
      readable('a note', scheme.onTertiaryContainer, [
        scheme.tertiaryContainer,
      ]);
      readable('a warning', scheme.onErrorContainer, [scheme.errorContainer]);
      readable('a snackbar', scheme.onInverseSurface, [scheme.inverseSurface]);
    }
  });

  test('ink on cream, on the blue and on every cover', () {
    readable('ink', DokkiColors.ink, [
      DokkiColors.cream,
      DokkiColors.stone,
      DokkiColors.sky,
      for (final type in EntryType.values) EntryTypeStyle.of(type).hue,
    ]);
  });
}
