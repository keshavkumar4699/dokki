/// The Add pill: a screen's one primary action, at the bottom centre.
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../motion.dart';
import '../tokens.dart';

/// The one primary action, as a pill at the bottom centre. Slides down
/// out of the way (and stops taking taps) while the grid scrolls down.
class AddPill extends StatelessWidget {
  const AddPill({required this.visible, required this.onPressed, super.key});

  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 2),
        duration: visible ? DokkiDuration.slow : DokkiDuration.normal,
        curve: visible ? DokkiCurves.spring : DokkiCurves.exit,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: DokkiDuration.normal,
          child: PressScale(
            scale: 0.94,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(DokkiRadius.pill),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: scheme.brightness == Brightness.dark ? 0.5 : 0.18,
                    ),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: FloatingActionButton.extended(
                onPressed: onPressed,
                icon: const Icon(Icons.add_rounded),
                label: Text(context.l10n.homeAdd),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
