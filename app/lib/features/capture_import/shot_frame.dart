/// The frame over the camera's picture, in the shape a form wants
/// (2026-12-22): an upright passport photo, a wide box for a signature or
/// a thumb impression, a card for an ID. What is inside it is what the
/// item becomes — no cropping afterwards.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';

enum ShotFrame {
  /// 3.5 × 4.5 cm.
  passport(35 / 45),

  /// 3.5 × 1.5 cm, lying: signature and thumb impression.
  box(35 / 15),

  /// A bank card's shape.
  card(85.6 / 54);

  const ShotFrame(this.ratio);

  /// width ÷ height.
  final double ratio;

  /// The frame for [type]; a document's page is found by its corners.
  static ShotFrame? of(EntryType type) => switch (type) {
    EntryType.photo => passport,
    EntryType.signature || EntryType.thumbprint => box,
    EntryType.id => card,
    EntryType.document => null,
  };

  /// Where it lies in a picture of [aspect] (width ÷ height), 0–1.
  RectN within(double aspect) {
    // As wide as leaves a margin, unless that makes it too tall.
    final width = math.min(0.88, 0.8 * ratio / aspect);
    final height = width * aspect / ratio;
    return RectN(
      (1 - width) / 2,
      (1 - height) / 2,
      (1 + width) / 2,
      (1 + height) / 2,
    );
  }
}

/// Dims everything outside [frame] and draws its corners. Changing the
/// frame morphs it from one shape into the other.
class ShotFrameOverlay extends StatelessWidget {
  const ShotFrameOverlay({
    required this.frame,
    required this.aspect,
    super.key,
  });

  final ShotFrame frame;
  final double aspect;

  @override
  Widget build(BuildContext context) {
    final at = frame.within(aspect);
    return IgnorePointer(
      child: TweenAnimationBuilder<Rect?>(
        tween: RectTween(
          end: Rect.fromLTRB(at.left, at.top, at.right, at.bottom),
        ),
        duration: reduceMotion(context) ? Duration.zero : DokkiDuration.slow,
        curve: DokkiSprings.snappy,
        builder: (_, rect, _) => CustomPaint(
          painter: _FramePainter(rect!, face: frame == ShotFrame.passport),
        ),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter(this.rect, {required this.face});

  /// 0–1 of the picture.
  final Rect rect;

  /// A faint head and shoulders, to stand the right distance away.
  final bool face;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = Rect.fromLTRB(
      rect.left * size.width,
      rect.top * size.height,
      rect.right * size.width,
      rect.bottom * size.height,
    );
    final shape = RRect.fromRectAndRadius(frame, const Radius.circular(18));
    canvas
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addRRect(shape),
        Paint()..color = Colors.black.withValues(alpha: 0.55),
      )
      ..drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = DokkiColors.cream.withValues(alpha: 0.5),
      );
    // The corners, bold.
    final reach = frame.shortestSide * 0.22;
    canvas
      ..save()
      ..clipPath(
        Path()
          ..addRect(Rect.fromLTWH(frame.left - 4, frame.top - 4, reach, reach))
          ..addRect(
            Rect.fromLTWH(frame.right + 4 - reach, frame.top - 4, reach, reach),
          )
          ..addRect(
            Rect.fromLTWH(
              frame.left - 4,
              frame.bottom + 4 - reach,
              reach,
              reach,
            ),
          )
          ..addRect(
            Rect.fromLTWH(
              frame.right + 4 - reach,
              frame.bottom + 4 - reach,
              reach,
              reach,
            ),
          ),
      )
      ..drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = DokkiColors.cream,
      )
      ..restore();
    if (!face) {
      return;
    }
    final guide = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = DokkiColors.cream.withValues(alpha: 0.45);
    final head = Rect.fromCenter(
      center: Offset(frame.center.dx, frame.top + frame.height * 0.42),
      width: frame.width * 0.5,
      height: frame.height * 0.54,
    );
    canvas
      ..save()
      ..clipRRect(shape)
      ..drawOval(head, guide)
      ..drawArc(
        Rect.fromCenter(
          center: Offset(frame.center.dx, frame.bottom + frame.height * 0.02),
          width: frame.width * 0.94,
          height: frame.height * 0.5,
        ),
        math.pi * 1.08,
        math.pi * 0.84,
        false,
        guide,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.rect != rect || old.face != face;
}
