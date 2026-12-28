/// A round magnifying glass over a picture: what is under a finger can be
/// seen beside it.
library;

import 'package:flutter/material.dart';

class Loupe extends StatelessWidget {
  const Loupe({
    required this.target,
    required this.centre,
    this.size = usualSize,
    this.magnification = 2.5,
    this.child,
    super.key,
  });

  /// What is looked at, and where the glass is, both in the [Stack] this
  /// stands in.
  final Offset target;
  final Offset centre;
  final double size;
  static const usualSize = 104.0;
  final double magnification;

  /// Drawn over the middle of the glass.
  final Widget? child;

  @override
  Widget build(BuildContext context) => Positioned(
    left: centre.dx - size / 2,
    top: centre.dy - size / 2,
    child: IgnorePointer(
      child: RawMagnifier(
        size: Size.square(size),
        magnificationScale: magnification,
        focalPointOffset: target - centre,
        decoration: MagnifierDecoration(
          shape: CircleBorder(
            side: BorderSide(
              color: Theme.of(context).colorScheme.tertiary,
              width: 2,
            ),
          ),
          // Around the glass only: a shadow inside would darken the colours
          // that are looked at.
          shadows: const [
            BoxShadow(
              blurRadius: 8,
              color: Color(0x40000000),
              blurStyle: BlurStyle.outer,
            ),
          ],
        ),
        child: child,
      ),
    ),
  );
}
