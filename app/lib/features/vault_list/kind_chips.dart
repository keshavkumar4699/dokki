/// All, and one chip for each kind of item: three across, two rows, every
/// one in reach without scrolling sideways.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/tight_label.dart';
import '../../l10n/l10n.dart';

class KindChips extends StatelessWidget {
  const KindChips({required this.selected, required this.onSelect, super.key});

  /// `null` is All.
  final EntryType? selected;
  final ValueChanged<EntryType?> onSelect;

  static const _across = 3;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final kinds = <EntryType?>[null, ...EntryType.values];
    return Column(
      children: [
        for (var row = 0; row < kinds.length; row += _across) ...[
          if (row > 0) const SizedBox(height: DokkiSpace.sm),
          Row(
            children: [
              for (var i = row; i < row + _across; i++) ...[
                if (i > row) const SizedBox(width: DokkiSpace.sm),
                Expanded(
                  child: _KindChip(
                    label: kinds[i] == null
                        ? l.homeFilterAll
                        : EntryTypeStyle.of(kinds[i]!).pluralLabel(l),
                    selected: kinds[i] == selected,
                    onTap: () {
                      unawaited(HapticFeedback.selectionClick());
                      // The one in front, tapped again: back to All.
                      onSelect(kinds[i] == selected ? null : kinds[i]);
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ToggleTile(
    selected: selected,
    onTap: onTap,
    // Two lines tall: the six are even whatever the words.
    minHeight: MediaQuery.textScalerOf(context).scale(_size) * 2.6 + 6,
    child: TightLabel(label, style: const TextStyle(fontSize: _size)),
  );

  static const _size = 13.5;
}

/// Cream until it is chosen; then it sinks into the panel and lights up.
class ToggleTile extends StatelessWidget {
  const ToggleTile({
    required this.selected,
    required this.onTap,
    required this.child,
    this.minHeight = 0,
    super.key,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(DokkiRadius.chip);
    final on = selected ? DokkiColors.cream : DokkiColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: PressScale(
        scale: 0.94,
        child: AnimatedContainer(
          duration: DokkiDuration.normal,
          curve: DokkiCurves.standard,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF3A363A) : DokkiColors.cream,
            borderRadius: corners,
            border: Border.all(
              color: selected ? const Color(0xFF77717A) : DokkiColors.cream,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: corners,
              onTap: onTap,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: math.max(42, minHeight)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: DokkiDuration.normal,
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge!.copyWith(color: on),
                      child: IconTheme.merge(
                        data: IconThemeData(color: on, size: 18),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
