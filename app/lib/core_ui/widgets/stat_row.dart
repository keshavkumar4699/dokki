/// Two to four small facts side by side with hairlines between them: a
/// quiet label, and under it an icon and the figure.
library;

import 'package:flutter/material.dart';

import '../tokens.dart';
import 'tight_label.dart';

final class Stat {
  const Stat(this.label, this.icon, this.value);

  final String label;
  final IconData icon;
  final String value;
}

class StatRow extends StatelessWidget {
  const StatRow(this.stats, {super.key});

  final List<Stat> stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return Row(
      children: [
        for (final (i, stat) in stats.indexed) ...[
          if (i > 0)
            SizedBox(
              height: 34 * scale,
              child: VerticalDivider(width: 1, color: scheme.outlineVariant),
            ),
          Expanded(
            child: MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.sm),
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        stat.label,
                        maxLines: 1,
                        style: text.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    _Value(stat),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The figure behind its icon. In a narrow column with a long word it goes
/// without the icon, and on two lines, before it gets hard to read.
class _Value extends StatelessWidget {
  const _Value(this.stat);

  final Stat stat;

  static const _icon = 18.0;
  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleSmall;
    final wide = lineWidth(context, stat.value, style) + _icon + _gap;
    return LayoutBuilder(
      builder: (context, box) => wide * 0.86 > box.maxWidth
          ? TightLabel(stat.value, style: style)
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(stat.icon, size: _icon),
                  const SizedBox(width: _gap),
                  Text(stat.value, maxLines: 1, style: style),
                ],
              ),
            ),
    );
  }
}
