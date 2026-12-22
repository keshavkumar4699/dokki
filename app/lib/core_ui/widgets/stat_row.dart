/// Two to four small facts side by side with hairlines between them: a
/// quiet label, and under it an icon and the figure.
library;

import 'package:flutter/material.dart';

import '../tokens.dart';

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
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, stat) in stats.indexed) ...[
            if (i > 0)
              VerticalDivider(
                width: 1,
                indent: 4,
                endIndent: 4,
                color: scheme.outlineVariant,
              ),
            Expanded(
              child: MergeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DokkiSpace.sm,
                  ),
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
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(stat.icon, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              stat.value,
                              maxLines: 1,
                              style: text.titleSmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
