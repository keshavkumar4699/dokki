/// A short burst of rays and dots around something that has just come
/// right: a place in the kit filled, a file saved. It answers what the
/// user did and is gone in under a second.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../motion.dart';
import '../tokens.dart';

class Sparkle extends StatefulWidget {
  const Sparkle({required this.trigger, required this.child, super.key});

  /// The burst plays whenever this changes to something else that is not
  /// null — not for the value it starts with.
  final Object? trigger;
  final Widget child;

  @override
  State<Sparkle> createState() => _SparkleState();
}

class _SparkleState extends State<Sparkle> with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 760),
  );

  @override
  void didUpdateWidget(Sparkle old) {
    super.didUpdateWidget(old);
    if (widget.trigger != old.trigger &&
        widget.trigger != null &&
        !reduceMotion(context)) {
      unawaited(_burst.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _SparklePainter(_burst),
    child: widget.child,
  );
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.burst) : super(repaint: burst);

  final Animation<double> burst;

  static const _colors = [
    DokkiColors.sky,
    DokkiColors.cream,
    Color(0xFFF9B9C6),
    Color(0xFFF4C98B),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = burst.value;
    if (t <= 0 || t >= 1) {
      return;
    }
    final center = size.center(Offset.zero);
    final reach = size.shortestSide * 0.5 + 26;
    final out = Curves.easeOutCubic.transform(t);
    final fade = 1 - Curves.easeInQuad.transform(t);
    for (var i = 0; i < 12; i++) {
      final color = _colors[i % _colors.length].withValues(alpha: fade);
      final ray = Offset.fromDirection(i * math.pi / 6 + 0.2);
      final far = reach * (i.isEven ? 1 : 0.86);
      if (i.isEven) {
        // Round-ended strokes that shoot out and shorten.
        canvas.drawLine(
          center + ray * far * (0.55 + 0.45 * out),
          center + ray * far * (0.62 + 0.52 * out),
          Paint()
            ..color = color
            ..strokeWidth = 4
            ..strokeCap = StrokeCap.round,
        );
      } else {
        canvas.drawCircle(
          center + ray * far * (0.5 + 0.6 * out),
          3.2 * (1 - 0.5 * t),
          Paint()..color = color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) => oldDelegate.burst != burst;
}
