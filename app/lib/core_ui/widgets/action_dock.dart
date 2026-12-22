/// The bar at the foot of a page with one thing to do: near-black, round
/// at the top like the app's own bar, with the page's main button taking
/// whatever width the small ones leave.
library;

import 'package:flutter/material.dart';

import '../motion.dart';
import '../tokens.dart';

class ActionDock extends StatelessWidget {
  const ActionDock({required this.children, super.key});

  /// [DockButton]s, and the main button in an [Expanded].
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: DokkiColors.bar,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(DokkiRadius.bar),
      ),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 24),
      ],
    ),
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        DokkiSpace.md,
        DokkiSpace.md,
        DokkiSpace.md,
        DokkiSpace.md + MediaQuery.paddingOf(context).bottom,
      ),
      child: Row(children: children),
    ),
  );
}

/// A small action on the dock: an icon with its name under it.
class DockButton extends StatelessWidget {
  const DockButton({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return PressScale(
      scale: 0.9,
      enabled: enabled,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DokkiRadius.tile),
        child: AnimatedOpacity(
          duration: DokkiDuration.fast,
          opacity: enabled ? 1 : 0.4,
          child: ConstrainedBox(
            // Taller than this only for the phone's largest text.
            constraints: const BoxConstraints(
              minWidth: 66,
              maxWidth: 66,
              minHeight: 54,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: Colors.white),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
