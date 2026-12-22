/// The type tabs over a grid of entries: All, then one tab per type, with
/// a selection pill that glides between them. Shared by the vault and a
/// person's folder.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';

/// "All" plus one tab per type. The selection is a pill
/// that glides between tabs on a spring, rather than each tab lighting
/// up on its own.
class TypeFilterBar extends StatefulWidget {
  const TypeFilterBar({
    required this.types,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  /// Called with the tab tapped; `null` is All.
  final ValueChanged<EntryType?> onSelect;

  final List<EntryType> types;
  final EntryType? selected;

  @override
  State<TypeFilterBar> createState() => _TypeFilterBarState();
}

class _TypeFilterBarState extends State<TypeFilterBar> {
  final _stack = GlobalKey();
  final Map<EntryType?, GlobalKey> _keys = {};

  /// Where the selected tab is, relative to the row; `null` until the
  /// first layout has been measured.
  Rect? _pill;

  /// The first placement snaps; every later one glides.
  bool _placed = false;

  GlobalKey _keyFor(EntryType? type) => _keys.putIfAbsent(type, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void didUpdateWidget(TypeFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A language or text-size change re-measures every tab.
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted) {
      return;
    }
    final row = _stack.currentContext?.findRenderObject() as RenderBox?;
    final tab =
        _keyFor(widget.selected).currentContext?.findRenderObject()
            as RenderBox?;
    if (row == null || tab == null || !row.hasSize || !tab.hasSize) {
      return;
    }
    final origin = tab.localToGlobal(Offset.zero, ancestor: row);
    final rect = origin & tab.size;
    if (rect != _pill) {
      setState(() {
        _placed = _pill != null;
        _pill = rect;
      });
    }
  }

  void _select(EntryType? type) {
    unawaited(HapticFeedback.selectionClick());
    widget.onSelect(type);
    final tab = _keyFor(type).currentContext;
    if (tab != null) {
      unawaited(
        Scrollable.ensureVisible(
          tab,
          alignment: 0.5,
          duration: DokkiDuration.normal,
          curve: DokkiCurves.standard,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pill = _pill;
    final tabs = <(EntryType?, String)>[
      (null, context.l10n.homeFilterAll),
      for (final type in widget.types)
        (type, EntryTypeStyle.of(type).pluralLabel(context.l10n)),
    ];
    return SizedBox(
      height: 56,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: DokkiSpace.lg,
          vertical: DokkiSpace.sm,
        ),
        child: Stack(
          key: _stack,
          children: [
            if (pill != null)
              AnimatedPositioned.fromRect(
                rect: pill,
                duration: _placed ? DokkiDuration.slow : Duration.zero,
                curve: DokkiCurves.spring,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: scheme.primary,
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            Row(
              children: [
                for (final (type, label) in tabs)
                  _FilterTab(
                    key: _keyFor(type),
                    type: type,
                    label: label,
                    // Until the pill is measured, the tab paints its own
                    // fill so the first frame is never blank.
                    selected: widget.selected == type,
                    filled: pill == null && widget.selected == type,
                    onTap: () => _select(
                      widget.selected == type && type != null ? null : type,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.type,
    required this.label,
    required this.selected,
    required this.filled,
    required this.onTap,
    super.key,
  });

  final EntryType? type;
  final String label;
  final bool selected;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: DokkiDuration.normal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: filled ? scheme.primary : Colors.transparent,
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (type != null) ...[
                TweenAnimationBuilder<Color?>(
                  tween: ColorTween(
                    end: selected
                        ? scheme.onPrimary
                        : EntryTypeStyle.of(type!).foregroundOn(scheme),
                  ),
                  duration: DokkiDuration.normal,
                  builder: (context, color, _) => Icon(
                    EntryTypeStyle.of(type!).icon,
                    size: 16,
                    color: color,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              AnimatedDefaultTextStyle(
                duration: DokkiDuration.normal,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge!.copyWith(color: fg),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
