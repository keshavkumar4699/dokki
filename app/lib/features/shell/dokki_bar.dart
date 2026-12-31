/// The bar at the foot of the app: Home, Files, the big round Add,
/// People, Settings — five things in the thumb's reach, Add in the middle
/// because it is the one that is not a place.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';

/// One button on the bar.
final class BarItem {
  const BarItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  /// The tab in front.
  final bool selected;
}

class DokkiBar extends StatelessWidget {
  const DokkiBar({
    required this.start,
    required this.end,
    required this.addLabel,
    required this.onAdd,
    super.key,
  });

  /// Left and right of Add.
  final List<BarItem> start;
  final List<BarItem> end;
  final String addLabel;
  final VoidCallback onAdd;

  static const height = 80.0;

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
        DokkiSpace.sm,
        0,
        DokkiSpace.sm,
        MediaQuery.paddingOf(context).bottom,
      ),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            for (final item in start) Expanded(child: _BarButton(item)),
            _AddButton(label: addLabel, onPressed: onAdd),
            for (final item in end) Expanded(child: _BarButton(item)),
          ],
        ),
      ),
    ),
  );
}

class _BarButton extends StatelessWidget {
  const _BarButton(this.item);

  final BarItem item;

  @override
  Widget build(BuildContext context) {
    final still = reduceMotion(context);
    final selected = item.selected;
    void tap() {
      unawaited(HapticFeedback.selectionClick());
      item.onTap();
    }

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      onTap: tap,
      child: Tooltip(
        message: item.label,
        child: PressScale(
          scale: 0.86,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: tap,
            child: SizedBox(
              height: DokkiBar.height,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedScale(
                    scale: selected ? 1.12 : 1,
                    duration: still ? Duration.zero : DokkiDuration.slow,
                    curve: DokkiSprings.bouncy,
                    child: AnimatedOpacity(
                      opacity: selected ? 1 : 0.62,
                      duration: DokkiDuration.normal,
                      child: Icon(item.icon, size: 27, color: Colors.white),
                    ),
                  ),
                  // The place you are in is named; the rest say what they
                  // are when held.
                  AnimatedSize(
                    duration: still ? Duration.zero : DokkiDuration.normal,
                    curve: DokkiCurves.enter,
                    child: selected
                        ? Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                item.label,
                                maxLines: 1,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(color: Colors.white),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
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

/// Add: the camera opens at once. It lands with a small bounce when the
/// bar first shows, and turns a little under the finger.
class _AddButton extends StatefulWidget {
  const _AddButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  State<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<_AddButton> {
  bool _down = false;

  static const _size = 66.0;

  void _press({required bool down}) => setState(() => _down = down);

  @override
  Widget build(BuildContext context) {
    final still = reduceMotion(context);
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: Tooltip(
        message: widget.label,
        child: PopIn(
          duration: const Duration(milliseconds: 620),
          from: 0.3,
          child: PressScale(
            scale: 0.88,
            child: GestureDetector(
              onTapDown: (_) => _press(down: true),
              onTapUp: (_) => _press(down: false),
              onTapCancel: () => _press(down: false),
              onTap: () {
                unawaited(HapticFeedback.mediumImpact());
                widget.onPressed();
              },
              child: Container(
                width: _size,
                height: _size,
                decoration: const BoxDecoration(
                  color: DokkiColors.sky,
                  shape: BoxShape.circle,
                ),
                child: AnimatedRotation(
                  turns: _down && !still ? 0.125 : 0,
                  duration: DokkiDuration.normal,
                  curve: DokkiSprings.snappy,
                  child: const Icon(
                    Icons.add_rounded,
                    size: 40,
                    color: DokkiColors.ink,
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
