/// The Material 3 theme built from the tokens. One place; no per-screen
/// colour literals.
///
/// Two schemes of one look: [DokkiTheme.dark] is the app — cream on
/// charcoal — in both system modes, and [DokkiTheme.cream] is the light
/// side of it, for the cream areas inside a screen (`CreamZone`).
///
/// The roles, in both: `primary` is what to press (cream on the ground,
/// ink on cream), `secondary` is progress (sky), `secondaryContainer` a
/// quieter button.
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'tokens.dart';

abstract final class DokkiTheme {
  static ThemeData dark() => _dark;

  static ThemeData cream() => _cream;

  static final ThemeData _dark = _build(_darkScheme);
  static final ThemeData _cream = _build(_creamScheme);

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: DokkiColors.cream,
    onPrimary: DokkiColors.ink,
    primaryContainer: Color(0xFF4F4A4E),
    onPrimaryContainer: DokkiColors.cream,
    secondary: DokkiColors.sky,
    onSecondary: DokkiColors.ink,
    secondaryContainer: Color(0xFF4F4A4E),
    onSecondaryContainer: DokkiColors.cream,
    tertiary: DokkiColors.sky,
    onTertiary: DokkiColors.ink,
    tertiaryContainer: Color(0xFF3B4A64),
    onTertiaryContainer: Color(0xFFDCE8FD),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF56100B),
    errorContainer: Color(0xFF6E2A27),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: DokkiColors.ground,
    onSurface: DokkiColors.cream,
    onSurfaceVariant: Color(0xFFDAD6DB),
    surfaceContainerLowest: Color(0xFF141416),
    surfaceContainerLow: Color(0xFF2B292D),
    surfaceContainer: Color(0xFF353236),
    surfaceContainerHigh: DokkiColors.smoke,
    surfaceContainerHighest: Color(0xFF4F4A4E),
    outline: Color(0xFF9A949B),
    outlineVariant: Color(0xFF5C565D),
    inverseSurface: DokkiColors.cream,
    onInverseSurface: DokkiColors.ink,
    inversePrimary: Color(0xFF2F5DA8),
    surfaceTint: Colors.transparent,
  );

  static const _creamScheme = ColorScheme(
    brightness: Brightness.light,
    primary: DokkiColors.ink,
    onPrimary: DokkiColors.cream,
    primaryContainer: DokkiColors.stone,
    onPrimaryContainer: DokkiColors.ink,
    secondary: DokkiColors.sky,
    onSecondary: DokkiColors.ink,
    secondaryContainer: Color(0xFFECE7DE),
    onSecondaryContainer: DokkiColors.ink,
    tertiary: Color(0xFF2F5DA8),
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFD6E4FB),
    onTertiaryContainer: Color(0xFF14305E),
    error: Color(0xFFB3261E),
    onError: Colors.white,
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: DokkiColors.cream,
    onSurface: DokkiColors.ink,
    onSurfaceVariant: Color(0xFF5E595F),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Color(0xFFF7F2E8),
    surfaceContainer: Color(0xFFF1ECE2),
    surfaceContainerHigh: Color(0xFFEAE5DB),
    surfaceContainerHighest: DokkiColors.stone,
    outline: Color(0xFF8B858C),
    outlineVariant: Color(0xFFD5D0C6),
    inverseSurface: DokkiColors.ink,
    onInverseSurface: DokkiColors.cream,
    inversePrimary: DokkiColors.sky,
    surfaceTint: Colors.transparent,
  );

  /// The Material roles over Outfit: light on weight, close-set when
  /// large, generous between lines so no Indian script is clipped.
  static TextTheme _text(TextTheme t) {
    TextStyle? style(
      TextStyle? s,
      FontWeight weight, {
      double? size,
      double height = 1.35,
      double spacing = 0,
    }) => s?.copyWith(
      fontWeight: weight,
      fontSize: size,
      height: height,
      letterSpacing: spacing,
    );
    const w400 = FontWeight.w400;
    const w500 = FontWeight.w500;
    return t.copyWith(
      displaySmall: style(
        t.displaySmall,
        w500,
        size: 38,
        height: 1.15,
        spacing: -0.8,
      ),
      headlineLarge: style(
        t.headlineLarge,
        w500,
        size: 32,
        height: 1.2,
        spacing: -0.5,
      ),
      headlineMedium: style(
        t.headlineMedium,
        w400,
        size: 27,
        height: 1.25,
        spacing: -0.3,
      ),
      headlineSmall: style(
        t.headlineSmall,
        w400,
        size: 23,
        height: 1.25,
        spacing: -0.2,
      ),
      titleLarge: style(t.titleLarge, w400, size: 20, height: 1.3),
      titleMedium: style(t.titleMedium, w500, size: 17, height: 1.3),
      titleSmall: style(t.titleSmall, w500, size: 15, height: 1.3),
      bodyLarge: style(t.bodyLarge, w400, size: 16, height: 1.45),
      bodyMedium: style(t.bodyMedium, w400, size: 14.5, height: 1.45),
      bodySmall: style(t.bodySmall, w400, size: 13, height: 1.4),
      labelLarge: style(t.labelLarge, w500, size: 15, height: 1.3),
      labelMedium: style(t.labelMedium, w500, size: 13, height: 1.3),
      labelSmall: style(t.labelSmall, w500, size: 11.5, height: 1.3),
    );
  }

  static ThemeData _build(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    final card = isDark
        ? scheme.surfaceContainerLow
        : scheme.surfaceContainerLowest;
    final base = ThemeData(
      colorScheme: scheme,
      brightness: scheme.brightness,
      useMaterial3: true,
      visualDensity: VisualDensity.standard,
      fontFamily: DokkiFont.family,
    );
    final text = _text(base.textTheme);
    final button = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(DokkiRadius.button),
    );
    final chip = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(DokkiRadius.chip),
    );
    WidgetStateProperty<Color?> selected(Color on, Color off) =>
        WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? on : off,
        );
    // A chip is cream until it is chosen, then it sinks into the panel.
    final chipOn = isDark ? DokkiColors.smoke : DokkiColors.ink;
    final chipOff = isDark ? DokkiColors.cream : Colors.white;
    WidgetStateColor onChip() => WidgetStateColor.resolveWith((states) {
      final color = states.contains(WidgetState.selected)
          ? DokkiColors.cream
          : DokkiColors.ink;
      return states.contains(WidgetState.disabled)
          ? color.withValues(alpha: 0.45)
          : color;
    });

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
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
        shape: chip,
        side: WidgetStateBorderSide.resolveWith(
          (states) => isDark && states.contains(WidgetState.selected)
              ? BorderSide(color: scheme.outline)
              : BorderSide.none,
        ),
        color: selected(chipOn, chipOff),
        // Chips resolve the label's *colour* against their state (not a
        // state-dependent text style), so the colour is what must vary.
        labelStyle: text.labelLarge!.copyWith(color: onChip()),
        secondaryLabelStyle: text.labelLarge!.copyWith(color: onChip()),
        iconTheme: IconThemeData(size: 16, color: onChip()),
        checkmarkColor: DokkiColors.cream,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(button),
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
        modalBarrierColor: Colors.black.withValues(alpha: 0.62),
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: scheme.outline.withValues(alpha: 0.6),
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
          borderRadius: BorderRadius.circular(DokkiRadius.sheet),
        ),
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? scheme.surfaceContainerHigh
            : scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.fromLTRB(
          DokkiSpace.lg,
          DokkiSpace.sm,
          DokkiSpace.lg,
          10,
        ),
        border: FieldBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
          borderSide: BorderSide.none,
        ),
        enabledBorder: FieldBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
          borderSide: BorderSide.none,
        ),
        focusedBorder: FieldBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
          borderSide: BorderSide(color: scheme.secondary, width: 1.5),
        ),
        errorBorder: FieldBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: FieldBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.secondary,
        selectionColor: scheme.secondary.withValues(alpha: 0.35),
        selectionHandleColor: scheme.secondary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          foregroundBuilder: _centred,
          minimumSize: const Size.fromHeight(54),
          padding: _buttonPadding,
          shape: button,
          textStyle: text.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundBuilder: _centred,
          minimumSize: const Size.fromHeight(54),
          padding: _buttonPadding,
          shape: button,
          side: BorderSide(color: scheme.outline),
          foregroundColor: scheme.onSurface,
          textStyle: text.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundBuilder: _centred,
          shape: button,
          foregroundColor: scheme.onSurface,
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: scheme.onSurface),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.secondary,
        foregroundColor: scheme.onSecondary,
        elevation: 3,
        focusElevation: 3,
        hoverElevation: 4,
        highlightElevation: 1,
        extendedTextStyle: text.labelLarge?.copyWith(fontSize: 15),
        extendedPadding: const EdgeInsets.symmetric(horizontal: 26),
        shape: const StadiumBorder(),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        // The next step stays beside the words, not on a line of its own.
        actionOverflowThreshold: 0.5,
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
        titleTextStyle: text.bodyLarge?.copyWith(color: scheme.onSurface),
        subtitleTextStyle: text.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: isDark ? scheme.surfaceContainerHigh : card,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: Colors.black.withValues(alpha: 0.35),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: selected(DokkiColors.ink, scheme.outline),
        trackColor: selected(
          DokkiColors.sky,
          isDark ? scheme.surfaceContainerHighest : scheme.surfaceContainerHigh,
        ),
        trackOutlineColor: selected(Colors.transparent, scheme.outline),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 9,
        activeTrackColor: DokkiColors.sky,
        inactiveTrackColor: isDark
            ? scheme.surfaceContainerHigh
            : scheme.surfaceContainerHighest,
        thumbColor: DokkiColors.sky,
        overlayColor: DokkiColors.sky.withValues(alpha: 0.12),
        valueIndicatorColor: DokkiColors.sky,
        valueIndicatorTextStyle: text.labelMedium?.copyWith(
          color: DokkiColors.ink,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: DokkiColors.sky,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: Colors.transparent,
      ),
      badgeTheme: const BadgeThemeData(
        backgroundColor: DokkiColors.sky,
        textColor: DokkiColors.ink,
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

/// Above and below only a label of two lines needs it: one line stands free
/// in the button's height.
const _buttonPadding = EdgeInsets.symmetric(
  horizontal: DokkiSpace.xl,
  vertical: DokkiSpace.sm,
);

/// A label that takes two lines (a long language, large text) keeps them in
/// the middle of the button.
Widget _centred(BuildContext context, Set<WidgetState> states, Widget? label) =>
    DefaultTextStyle.merge(
      textAlign: TextAlign.center,
      child: label ?? const SizedBox.shrink(),
    );

/// A field's outline with the label inside the box, above the words: the
/// boxes are filled and mostly have no line, so a label on the edge would
/// hang half outside.
class FieldBorder extends OutlineInputBorder {
  const FieldBorder({super.borderSide, super.borderRadius});

  @override
  bool get isOutline => false;

  @override
  FieldBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) => FieldBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  FieldBorder scale(double t) => FieldBorder(
    borderSide: borderSide.scale(t),
    borderRadius: borderRadius * t,
  );

  static FieldBorder _lerp(FieldBorder a, FieldBorder b, double t) =>
      FieldBorder(
        borderSide: BorderSide.lerp(a.borderSide, b.borderSide, t),
        borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t)!,
      );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is FieldBorder ? _lerp(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is FieldBorder ? _lerp(this, b, t) : super.lerpTo(b, t);

  /// The line runs all the way round: there is no label on it to leave a
  /// gap for.
  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) => super.paint(canvas, rect, textDirection: textDirection);
}
