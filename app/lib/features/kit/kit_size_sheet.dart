/// The size a thing leaves the vault in: the sizes forms usually ask for,
/// one tap each, and below them the user's own — any width and height, in
/// pixels or centimetres, and any file size (2026-12-22).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/insets.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/tight_label.dart';
import '../../l10n/l10n.dart';
import 'kit_copy.dart';
import 'kit_providers.dart';

/// Opens the sizes for [slot]; what is picked is remembered for it.
Future<void> showKitSizeSheet(BuildContext context, KitSlot slot) =>
    showModalBottomSheet<void>(
      context: context,
      // Over the bar at the foot of the tabs, not above it.
      useRootNavigator: true,
      sheetAnimationStyle: DokkiMotion.sheet,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _KitSizeSheet(slot: slot),
    );

/// The largest side offered, in pixels: far past any form, still a
/// picture the phone can make.
const _maxPixels = 6000;

/// The largest file offered, in KB (20 MB).
const _maxFileKB = 20480;

class _KitSizeSheet extends ConsumerStatefulWidget {
  const _KitSizeSheet({required this.slot});

  final KitSlot slot;

  @override
  ConsumerState<_KitSizeSheet> createState() => _KitSizeSheetState();
}

class _KitSizeSheetState extends ConsumerState<_KitSizeSheet> {
  late final KitSize _now = ref.readKitSize(widget.slot);

  /// The user's own size is open: it was picked last time, or just now.
  late bool _own = _now.form?.id == FormSize.customId;

  /// The two sides are in centimetres, the way notices print them.
  late bool _cm = _now.form?.widthCm != null || _now.form == null;

  late final _width = TextEditingController(
    text: _side(_now.form?.widthCm, _now.form?.widthPx),
  );
  late final _height = TextEditingController(
    text: _side(_now.form?.heightCm, _now.form?.heightPx),
  );
  late final _min = TextEditingController(
    text: (_now.form?.minKB ?? 0) == 0 ? '' : '${_now.form!.minKB}',
  );
  late final _max = TextEditingController(text: '${_now.maxKB}');

  /// Say what is wrong only once the user has tried.
  bool _tried = false;

  bool get _isImage => _now.format == KitFormat.image;

  static String _side(double? cm, int? px) => cm != null
      ? _plain(cm)
      : px != null
      ? '$px'
      : '';

  static String _plain(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');

  @override
  void dispose() {
    _width.dispose();
    _height.dispose();
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _pick(KitSize size) {
    unawaited(HapticFeedback.selectionClick());
    unawaited(ref.read(kitSizesProvider.notifier).choose(widget.slot, size));
    Navigator.of(context).pop();
  }

  /// "3,5" is how half of the world writes it.
  static double? _number(TextEditingController field) =>
      double.tryParse(field.text.trim().replaceAll(',', '.'));

  int? _pixels(TextEditingController field) {
    final value = _number(field);
    if (value == null || value <= 0) {
      return null;
    }
    final px = _cm ? FormSize.pixelsFor(value) : value.round();
    return px >= 10 && px <= _maxPixels ? px : null;
  }

  int? get _maxKB {
    final value = _number(_max)?.round();
    return value != null && value >= 2 && value <= _maxFileKB ? value : null;
  }

  int? get _minKB {
    if (_min.text.trim().isEmpty) {
      return 0;
    }
    final value = _number(_min)?.round();
    final max = _maxKB;
    return value != null && value >= 0 && max != null && value < max
        ? value
        : null;
  }

  /// The size as typed, or `null` while something in it is off.
  KitSize? get _typed {
    final w = _pixels(_width);
    final h = _pixels(_height);
    final max = _maxKB;
    final min = _minKB;
    if (w == null || h == null || max == null || min == null) {
      return null;
    }
    // Only a photo may be cut to fit; a signature never is.
    final fit = widget.slot == KitSlot.photo ? FitMode.cover : FitMode.pad;
    return KitSize.image(
      _cm
          ? FormSize.centimetres(
              _number(_width)!,
              _number(_height)!,
              maxKB: max,
              minKB: min,
              fit: fit,
            )
          : FormSize.custom(
              widthPx: w,
              heightPx: h,
              maxKB: max,
              minKB: min,
              fit: fit,
            ),
    );
  }

  /// Keeps the size when the unit changes: 3.5 cm becomes 413 px.
  void _unit({required bool cm}) {
    if (cm == _cm) {
      return;
    }
    for (final field in [_width, _height]) {
      final value = _number(field);
      if (value != null && value > 0) {
        field.text = cm
            ? _plain(value * 2.54 / 300)
            : '${FormSize.pixelsFor(value)}';
      }
    }
    setState(() => _cm = cm);
  }

  void _useTyped() {
    final typed = _typed;
    if (typed == null) {
      unawaited(HapticFeedback.heavyImpact());
      setState(() => _tried = true);
      return;
    }
    _pick(typed);
  }

  void _useLimit() {
    final max = _maxKB;
    if (max == null) {
      unawaited(HapticFeedback.heavyImpact());
      setState(() => _tried = true);
      return;
    }
    _pick(ref.readKitSize(widget.slot).withMaxKB(max));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final now = ref.watchKitSize(widget.slot);
    final choices = KitSize.choicesFor(widget.slot);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        DokkiSpace.gutter,
        0,
        DokkiSpace.gutter,
        DokkiSpace.lg + sheetBottomInset(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.kitSizeTitle, style: text.headlineSmall),
          const SizedBox(height: 2),
          Text(
            l.kitSizeBody(widget.slot.label(l)),
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: DokkiSpace.lg),
          for (final (i, choice) in choices.indexed)
            FadeSlideIn.staggered(
              i,
              child: Padding(
                padding: const EdgeInsets.only(bottom: DokkiSpace.sm),
                child: _Choice(
                  size: choice,
                  selected: !_own && _sameKind(choice, now),
                  onTap: () => _pick(choice),
                ),
              ),
            ),
          if (_isImage)
            FadeSlideIn.staggered(
              choices.length,
              child: _OwnSize(
                open: _own,
                onOpen: () => setState(() => _own = true),
                child: _fields(l, text, scheme),
              ),
            )
          else ...[
            const SizedBox(height: DokkiSpace.sm),
            _NumberField(
              controller: _max,
              label: l.exportMaxKb,
              error: _tried && _maxKB == null ? l.kitSizeCheck : null,
              onChanged: () => setState(() {}),
            ),
            const SizedBox(height: DokkiSpace.md),
            FilledButton(onPressed: _useLimit, child: Text(l.kitSizeUse)),
          ],
        ],
      ),
    );
  }

  /// The same choice, whatever the slider did to its limit.
  static bool _sameKind(KitSize a, KitSize b) =>
      a.format == b.format && a.form?.id == b.form?.id;

  Widget _fields(AppLocalizations l, TextTheme text, ColorScheme scheme) {
    final typed = _typed;
    void redraw() => setState(() {});
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: true,
              label: SegmentLabel(l.dimensionMode('cm')),
            ),
            ButtonSegment(
              value: false,
              label: SegmentLabel(l.dimensionMode('pixels')),
            ),
          ],
          selected: {_cm},
          onSelectionChanged: (picked) => _unit(cm: picked.single),
        ),
        const SizedBox(height: DokkiSpace.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _NumberField(
                controller: _width,
                label: l.exportWidth,
                suffix: _cm ? 'cm' : 'px',
                decimals: _cm,
                error: _tried && _pixels(_width) == null
                    ? l.kitSizeCheck
                    : null,
                onChanged: redraw,
              ),
            ),
            const SizedBox(width: DokkiSpace.md),
            Expanded(
              child: _NumberField(
                controller: _height,
                label: l.exportHeight,
                suffix: _cm ? 'cm' : 'px',
                decimals: _cm,
                error: _tried && _pixels(_height) == null
                    ? l.kitSizeCheck
                    : null,
                onChanged: redraw,
              ),
            ),
          ],
        ),
        const SizedBox(height: DokkiSpace.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _NumberField(
                controller: _min,
                label: l.exportMinKb,
                hint: l.exportNoFloor,
                error: _tried && _maxKB != null && _minKB == null
                    ? l.kitSizeCheck
                    : null,
                onChanged: redraw,
              ),
            ),
            const SizedBox(width: DokkiSpace.md),
            Expanded(
              child: _NumberField(
                controller: _max,
                label: l.exportMaxKb,
                error: _tried && _maxKB == null ? l.kitSizeCheck : null,
                onChanged: redraw,
                onDone: _useTyped,
              ),
            ),
          ],
        ),
        const SizedBox(height: DokkiSpace.md),
        AnimatedSwitcher(
          duration: DokkiDuration.fast,
          child: Text(
            typed == null
                ? ''
                : '${typed.form!.pixelLabel} · ${typed.limitLabel(l)}',
            key: ValueKey(typed == null),
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: DokkiSpace.sm),
        FilledButton(onPressed: _useTyped, child: Text(l.kitSizeUse)),
      ],
    );
  }
}

/// One usual size: its shape drawn to scale, its name, its numbers.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final KitSize size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final on = selected ? DokkiColors.ink : scheme.onSurface;
    final form = size.form;
    return PressScale(
      scale: 0.98,
      child: AnimatedContainer(
        duration: DokkiDuration.normal,
        decoration: BoxDecoration(
          color: selected ? DokkiColors.sky : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(DokkiRadius.tile),
            onTap: onTap,
            child: Semantics(
              selected: selected,
              button: true,
              child: Padding(
                padding: const EdgeInsets.all(DokkiSpace.md),
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: 44,
                      child: Center(
                        child: form == null
                            ? Icon(
                                size.format == KitFormat.pdf
                                    ? Icons.picture_as_pdf_rounded
                                    : Icons.collections_rounded,
                                color: on,
                              )
                            : _Shape(ratio: form.aspectRatio, color: on),
                      ),
                    ),
                    const SizedBox(width: DokkiSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            size.label(l),
                            style: text.titleSmall?.copyWith(color: on),
                          ),
                          Text(
                            form == null
                                ? size.limitLabel(l)
                                : '${form.shapeLabel} · ${form.limitLabel(l)}',
                            style: text.bodySmall?.copyWith(
                              color: on.withValues(alpha: 0.75),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected)
                      PopIn(child: Icon(Icons.check_rounded, color: on)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A picture's outline, to scale.
class _Shape extends StatelessWidget {
  const _Shape({required this.ratio, required this.color});

  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: ratio.clamp(0.3, 3.4),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color, width: 1.8),
        borderRadius: BorderRadius.circular(4),
      ),
    ),
  );
}

/// "Your own size", folded until it is wanted.
class _OwnSize extends StatelessWidget {
  const _OwnSize({
    required this.open,
    required this.onOpen,
    required this.child,
  });

  final bool open;
  final VoidCallback onOpen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Material(
      color: scheme.surfaceContainerHigh.withValues(alpha: open ? 0.55 : 1),
      borderRadius: BorderRadius.circular(DokkiRadius.tile),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: open ? null : onOpen,
            child: Padding(
              padding: const EdgeInsets.all(DokkiSpace.md),
              child: Row(
                children: [
                  const SizedBox.square(
                    dimension: 44,
                    child: Icon(Icons.tune_rounded),
                  ),
                  const SizedBox(width: DokkiSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.kitSizeOwn, style: text.titleSmall),
                        Text(
                          l.kitSizeOwnHint,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!open) const Icon(Icons.expand_more_rounded),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: reduceMotion(context)
                ? Duration.zero
                : DokkiDuration.normal,
            curve: DokkiCurves.enter,
            alignment: Alignment.topCenter,
            child: open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DokkiSpace.md,
                      0,
                      DokkiSpace.md,
                      DokkiSpace.md,
                    ),
                    child: child,
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.onChanged,
    this.suffix,
    this.hint,
    this.error,
    this.decimals = false,
    this.onDone,
  });

  final TextEditingController controller;
  final String label;
  final String? suffix;
  final String? hint;
  final String? error;
  final bool decimals;
  final VoidCallback onChanged;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: TextInputType.numberWithOptions(decimal: decimals),
    inputFormatters: [
      FilteringTextInputFormatter.allow(
        decimals ? RegExp('[0-9.,]') : RegExp('[0-9]'),
      ),
      LengthLimitingTextInputFormatter(6),
    ],
    textInputAction: onDone == null
        ? TextInputAction.next
        : TextInputAction.done,
    onChanged: (_) => onChanged(),
    onSubmitted: onDone == null ? null : (_) => onDone!(),
    decoration: InputDecoration(
      label: FieldLabel(label),
      suffixText: suffix,
      hintText: hint,
      errorText: error,
    ),
  );
}
