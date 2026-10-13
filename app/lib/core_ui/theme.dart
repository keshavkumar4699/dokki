/// The Material 3 theme built from the tokens. One place; no per-screen
/// colour literals.
///
/// The scheme is built by hand rather than seeded: a seeded scheme tints
/// every surface with the seed's hue, and dokki's chrome is meant to be
/// colourless so the documents carry the colour.
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'tokens.dart';

abstract final class DokkiTheme {
  static ThemeData light() => _build(_light);

  static ThemeData dark() => _build(_dark);

  static const _light = ColorScheme(
    brightness: Brightness.light,
    primary: DokkiColors.ink,
    onPrimary: Colors.white,
    primaryContainer: DokkiColors.paperMid,
    onPrimaryContainer: DokkiColors.ink,
    secondary: Color(0xFF5B606A),
    onSecondary: Colors.white,
    secondaryContainer: DokkiColors.paperMid,
    onSecondaryContainer: DokkiColors.ink,
    tertiary: DokkiColors.brass,
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFF5E8C8),
    onTertiaryContainer: Color(0xFF3E2E0A),
    error: Color(0xFFC0392B),
    onError: Colors.white,
    errorContainer: Color(0xFFFBE5E1),
    onErrorContainer: Color(0xFF5C140F),
    surface: DokkiColors.paper,
    onSurface: DokkiColors.ink,
    onSurfaceVariant: Color(0xFF6B7079),
    surfaceDim: Color(0xFFE3E2DD),
    surfaceBright: DokkiColors.paperHigh,
    surfaceContainerLowest: DokkiColors.paperHigh,
    surfaceContainerLow: DokkiColors.paperLow,
    surfaceContainer: DokkiColors.paperMid,
    surfaceContainerHigh: Color(0xFFE3E2DD),
    surfaceContainerHighest: Color(0xFFDCDBD5),
    outline: Color(0xFF9A9EA6),
    outlineVariant: Color(0xFFE0DFD9),
    inverseSurface: Color(0xFF1C1E22),
    onInverseSurface: DokkiColors.chalk,
    inversePrimary: DokkiColors.chalk,
    shadow: Colors.black,
    scrim: Colors.black,
    surfaceTint: Colors.transparent,
  );

  static const _dark = ColorScheme(
    brightness: Brightness.dark,
    primary: DokkiColors.chalk,
    onPrimary: DokkiColors.ink,
    primaryContainer: DokkiColors.slateHigh,
    onPrimaryContainer: DokkiColors.chalk,
    secondary: Color(0xFFB3B7BF),
    onSecondary: Color(0xFF1A1C20),
    secondaryContainer: DokkiColors.slateHigh,
    onSecondaryContainer: DokkiColors.chalk,
    tertiary: Color(0xFFDDAB4E),
    onTertiary: Color(0xFF2B1E04),
    tertiaryContainer: Color(0xFF3A2B0C),
    onTertiaryContainer: Color(0xFFF5E8C8),
    error: Color(0xFFFF8A7E),
    onError: Color(0xFF3B0906),
    errorContainer: Color(0xFF4A1712),
    onErrorContainer: Color(0xFFFFDAD5),
    surface: DokkiColors.slate,
    onSurface: Color(0xFFECEBE8),
    onSurfaceVariant: Color(0xFF9B9FA7),
    surfaceDim: DokkiColors.slate,
    surfaceBright: Color(0xFF2E3136),
    surfaceContainerLowest: Color(0xFF0A0B0C),
    surfaceContainerLow: DokkiColors.slateLow,
    surfaceContainer: DokkiColors.slateMid,
    surfaceContainerHigh: DokkiColors.slateHigh,
    surfaceContainerHighest: Color(0xFF30333A),
    outline: Color(0xFF6F737B),
    outlineVariant: Color(0xFF2B2E34),
    inverseSurface: Color(0xFFECEBE8),
    onInverseSurface: Color(0xFF1A1C20),
    inversePrimary: DokkiColors.ink,
    shadow: Colors.black,
    scrim: Colors.black,
    surfaceTint: Colors.transparent,
  );

  static ThemeData _build(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    // Cards sit on the paper; in the dark the paper is the darker one.
    final card = isDark
        ? scheme.surfaceContainerLow
        : scheme.surfaceContainerLowest;
    final base = ThemeData(
      colorScheme: scheme,
      brightness: scheme.brightness,
      useMaterial3: true,
      visualDensity: VisualDensity.standard,
    );
    final t = base.textTheme;
    final text = t.copyWith(
      displaySmall: t.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -1.2,
        height: 1.1,
      ),
      headlineLarge: t.headlineLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -1,
      ),
      headlineMedium: t.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
      ),
      headlineSmall: t.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
      ),
      titleLarge: t.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
      titleMedium: t.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
      ),
      titleSmall: t.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      bodyLarge: t.bodyLarge?.copyWith(height: 1.45),
      bodyMedium: t.bodyMedium?.copyWith(height: 1.45),
      bodySmall: t.bodySmall?.copyWith(height: 1.4),
      labelLarge: t.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
    );
    const pill = StadiumBorder();
    WidgetStateProperty<Color?> selected(Color on, Color off) =>
        WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? on : off,
        );

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        // No titleTextStyle: it would also replace the large app bars'
        // expanded headline, which must stay headline-sized.
      ),
      cardTheme: CardThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.card),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: pill,
        side: WidgetStateBorderSide.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BorderSide.none
              : BorderSide(color: scheme.outlineVariant),
        ),
        color: selected(scheme.primary, card),
        // Chips resolve the label's *colour* against their state (not a
        // state-dependent text style), so the colour is what must vary.
        labelStyle: text.labelLarge!.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? scheme.onSurface.withValues(alpha: 0.38)
                : states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurface,
          ),
        ),
        iconTheme: IconThemeData(size: 16, color: scheme.onSurfaceVariant),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(pill),
          backgroundColor: selected(scheme.primary, Colors.transparent),
          foregroundColor: selected(scheme.onPrimary, scheme.onSurface),
          iconColor: selected(scheme.onPrimary, scheme.onSurfaceVariant),
          side: WidgetStatePropertyAll(
            BorderSide(color: scheme.outlineVariant),
          ),
          textStyle: WidgetStatePropertyAll(text.labelLarge),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: Colors.black.withValues(alpha: isDark ? 0.6 : 0.32),
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: scheme.outline.withValues(alpha: 0.4),
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(DokkiRadius.sheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.card + 6),
        ),
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? scheme.surfaceContainer
            : scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DokkiSpace.lg,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.xl),
          shape: pill,
          textStyle: text.labelLarge?.copyWith(fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.xl),
          shape: pill,
          side: BorderSide(color: scheme.outlineVariant),
          foregroundColor: scheme.onSurface,
          textStyle: text.labelLarge?.copyWith(fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: pill,
          foregroundColor: scheme.onSurface,
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: scheme.onSurface),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        extendedTextStyle: text.labelLarge?.copyWith(fontSize: 15),
        extendedPadding: const EdgeInsets.symmetric(horizontal: 26),
        shape: pill,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(
          DokkiSpace.lg,
          0,
          DokkiSpace.lg,
          DokkiSpace.lg,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: DokkiSpace.lg),
        iconColor: scheme.onSurfaceVariant,
        titleTextStyle: text.bodyLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
        subtitleTextStyle: text.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: Colors.black.withValues(alpha: 0.25),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : scheme.outline,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.08),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: Colors.transparent,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: scheme.primary,
        textColor: scheme.onPrimary,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(DokkiRadius.chip),
        ),
        textStyle: text.bodySmall?.copyWith(color: scheme.onInverseSurface),
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(
            fallbackColor: scheme.surface,
          ),
          TargetPlatform.iOS: const CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(
            backgroundColor: scheme.surface,
          ),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(
            backgroundColor: scheme.surface,
          ),
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(
            backgroundColor: scheme.surface,
          ),
        },
      ),
    );
  }
}
