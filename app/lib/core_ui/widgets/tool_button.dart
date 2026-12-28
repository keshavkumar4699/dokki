/// The tools under a picture: the editor's, and those of a copy.
library;

import 'package:flutter/material.dart';

import '../motion.dart';
import '../tokens.dart';

/// A round tool with its name under it, for the panel under a picture;
/// [active] while it is on, or what it opens is open.
class ToolButton extends StatelessWidget {
  const ToolButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Thumb-sized: 60 dp round, like a photo editor's. On a low screen the
    // picture needs some of it.
    final low = MediaQuery.sizeOf(context).height < 640;
    final size = low ? 48.0 : 60.0;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      excludeSemantics: true,
      child: PressScale(
        scale: 0.9,
        enabled: onTap != null,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: DokkiSpace.xs),
            child: AnimatedOpacity(
              duration: DokkiDuration.fast,
              opacity: onTap == null ? 0.4 : 1,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: DokkiDuration.normal,
                    curve: DokkiSprings.snappy,
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: active
                          ? scheme.primary
                          : scheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: low ? 24 : 28,
                      color: active ? scheme.onPrimary : scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: DokkiSpace.xs),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              fontWeight: active
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                        maxLines: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
