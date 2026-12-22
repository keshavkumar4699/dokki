/// What dokki is, before a word is read: the things a form asks for —
/// photo, signature, thumb impression, ID, marksheet — dealt out like a
/// hand of cards. Drawn, not photographed: nobody's face or papers.
///
/// The cards come in one after another on a spring and then rest; a
/// finger tilts the hand, a tap deals it again.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/item_cover.dart';

class KitFan extends StatefulWidget {
  const KitFan({this.height = 250, super.key});

  final double height;

  @override
  State<KitFan> createState() => _KitFanState();
}

class _KitFanState extends State<KitFan> with TickerProviderStateMixin {
  late final _deal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  /// How far the finger has leaned the hand, −1 to 1; springs back.
  late final _lean = AnimationController.unbounded(vsync: this);

  /// Back to front: where each card ends up, as shares of the card's
  /// width, and how it leans.
  static const _cards = [
    (_Drawing.marksheet, -1.18, 0.06, -0.30),
    (_Drawing.thumb, 1.18, 0.08, 0.30),
    (_Drawing.id, -0.62, -0.05, -0.15),
    (_Drawing.signature, 0.62, -0.04, 0.16),
    (_Drawing.photo, 0.0, -0.10, 0.02),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _deal.value = 1;
    } else if (!_deal.isAnimating && _deal.value == 0) {
      unawaited(_deal.forward());
    }
  }

  @override
  void dispose() {
    _deal.dispose();
    _lean.dispose();
    super.dispose();
  }

  void _again() {
    if (reduceMotion(context)) {
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    unawaited(_deal.forward(from: 0.18));
  }

  void _settle() => unawaited(
    _lean.animateTo(
      0,
      duration: DokkiDuration.page,
      curve: DokkiSprings.bouncy,
    ),
  );

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _again,
      onHorizontalDragUpdate: reduceMotion(context)
          ? null
          : (drag) => _lean.value = (_lean.value + drag.delta.dx / 180).clamp(
              -1.0,
              1.0,
            ),
      onHorizontalDragEnd: (_) => _settle(),
      onHorizontalDragCancel: _settle,
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, box) {
            final tall = widget.height * 0.74;
            final wide = tall / coverRatio;
            // The outer cards stay on the screen on a narrow phone.
            final spread = math.min<double>(
              1,
              (box.maxWidth / 2 - 8) / (wide * (1.18 + 0.62)),
            );
            return AnimatedBuilder(
              animation: Listenable.merge([_deal, _lean]),
              builder: (context, _) => Stack(
                alignment: Alignment.center,
                children: [
                  for (final (i, (drawing, x, y, angle)) in _cards.indexed)
                    _place(
                      i,
                      Offset(x * wide * spread, y * tall),
                      angle,
                      SizedBox(
                        width: wide,
                        height: tall,
                        child: _Card(drawing),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );

  Widget _place(int i, Offset to, double angle, Widget card) {
    // Each card starts a beat after the one behind it.
    final from = i * 0.1;
    final t = Interval(
      from,
      math.min(from + 0.58, 1),
      curve: DokkiSprings.gentle,
    ).transform(_deal.value);
    // Nearer cards move more: that is the depth.
    final depth = 0.4 + i * 0.15;
    return Transform.translate(
      offset:
          Offset(to.dx * t, to.dy + (1 - t) * widget.height) +
          Offset(_lean.value * 26 * depth, 0),
      child: Transform.rotate(
        angle: angle * t + _lean.value * 0.07 * depth,
        child: Opacity(opacity: t.clamp(0, 1), child: card),
      ),
    );
  }
}

enum _Drawing {
  photo(EntryType.photo),
  signature(EntryType.signature),
  thumb(EntryType.thumbprint),
  id(EntryType.id),
  marksheet(EntryType.document);

  const _Drawing(this.type);

  final EntryType type;
}

/// One card: the kind's colour with the thing itself drawn on it.
class _Card extends StatelessWidget {
  const _Card(this.drawing);

  final _Drawing drawing;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(DokkiRadius.tile),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.34),
          blurRadius: 18,
          offset: const Offset(-2, 8),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(DokkiRadius.tile),
      child: CustomPaint(
        painter: _DrawingPainter(drawing),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

class _DrawingPainter extends CustomPainter {
  const _DrawingPainter(this.drawing);

  final _Drawing drawing;

  static const _ink = DokkiColors.ink;

  @override
  void paint(Canvas canvas, Size size) {
    final hue = EntryTypeStyle.of(drawing.type).hue;
    canvas.drawRect(Offset.zero & size, Paint()..color = hue);
    switch (drawing) {
      case _Drawing.photo:
        _photo(canvas, size);
      case _Drawing.signature:
        _signature(canvas, size);
      case _Drawing.thumb:
        _thumb(canvas, size);
      case _Drawing.id:
        _id(canvas, size);
      case _Drawing.marksheet:
        _marksheet(canvas, size);
    }
  }

  Paint _fill(Color color) => Paint()..color = color;

  Paint _line(double width, [double alpha = 0.85]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = _ink.withValues(alpha: alpha);

  /// A passport photo: head and shoulders on a pale backdrop.
  void _photo(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas
      ..drawRect(Offset.zero & size, _fill(const Color(0xFFE7F0FD)))
      // Shoulders.
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          w * 0.12,
          h * 0.68,
          w * 0.88,
          h * 1.1,
          topLeft: Radius.circular(w * 0.3),
          topRight: Radius.circular(w * 0.3),
        ),
        _fill(const Color(0xFF3F5E94)),
      )
      // Collar and neck.
      ..drawPath(
        Path()
          ..moveTo(w * 0.36, h * 0.68)
          ..lineTo(w * 0.5, h * 0.82)
          ..lineTo(w * 0.64, h * 0.68)
          ..close(),
        _fill(Colors.white),
      )
      ..drawRRect(
        RRect.fromLTRBR(
          w * 0.41,
          h * 0.54,
          w * 0.59,
          h * 0.74,
          Radius.circular(w * 0.09),
        ),
        _fill(const Color(0xFFC98F67)),
      )
      // Face, then hair over it.
      ..drawOval(
        Rect.fromLTRB(w * 0.29, h * 0.23, w * 0.71, h * 0.63),
        _fill(const Color(0xFFDDA57C)),
      )
      ..drawPath(
        Path()
          ..moveTo(w * 0.27, h * 0.43)
          ..cubicTo(w * 0.22, h * 0.14, w * 0.78, h * 0.14, w * 0.73, h * 0.43)
          ..cubicTo(w * 0.68, h * 0.32, w * 0.56, h * 0.3, w * 0.48, h * 0.31)
          ..cubicTo(w * 0.38, h * 0.32, w * 0.31, h * 0.34, w * 0.27, h * 0.43)
          ..close(),
        _fill(const Color(0xFF2B2320)),
      );
  }

  /// White paper with a name dashed off on it.
  void _signature(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _paper(canvas, size, Rect.fromLTRB(w * 0.08, h * 0.31, w * 0.92, h * 0.67));
    canvas
      ..drawPath(
        Path()
          ..moveTo(w * 0.17, h * 0.55)
          ..cubicTo(w * 0.24, h * 0.3, w * 0.33, h * 0.33, w * 0.29, h * 0.52)
          ..cubicTo(w * 0.27, h * 0.62, w * 0.4, h * 0.46, w * 0.43, h * 0.47)
          ..cubicTo(w * 0.47, h * 0.48, w * 0.4, h * 0.57, w * 0.48, h * 0.55)
          ..cubicTo(w * 0.56, h * 0.53, w * 0.55, h * 0.4, w * 0.61, h * 0.43)
          ..cubicTo(w * 0.66, h * 0.46, w * 0.57, h * 0.57, w * 0.67, h * 0.54)
          ..cubicTo(w * 0.74, h * 0.52, w * 0.78, h * 0.45, w * 0.84, h * 0.43),
        _line(w * 0.022)..color = const Color(0xFF1F3F86),
      )
      ..drawLine(
        Offset(w * 0.2, h * 0.61),
        Offset(w * 0.8, h * 0.59),
        _line(w * 0.014)..color = const Color(0xFF1F3F86),
      );
  }

  /// A thumb impression: ridges round a core, clipped to a fingertip.
  void _thumb(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _paper(canvas, size, Rect.fromLTRB(w * 0.08, h * 0.26, w * 0.92, h * 0.74));
    final tip = Rect.fromLTRB(w * 0.31, h * 0.3, w * 0.69, h * 0.7);
    canvas
      ..save()
      ..clipPath(Path()..addOval(tip));
    final ridge = _line(w * 0.021)..color = const Color(0xFF4C3F8F);
    final core = Offset(w * 0.5, h * 0.52);
    for (var i = 0; i < 9; i++) {
      final r = w * (0.03 + i * 0.036);
      canvas.drawArc(
        Rect.fromCenter(center: core, width: r * 2, height: r * 2.5),
        math.pi * (0.86 - i * 0.012),
        math.pi * 1.32,
        false,
        ridge,
      );
    }
    canvas.restore();
  }

  /// A card: a small portrait, a name, numbers.
  void _id(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final card = Rect.fromLTRB(w * 0.08, h * 0.3, w * 0.92, h * 0.7);
    _paper(canvas, size, card);
    canvas
      ..drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(card.left, card.top, card.right, card.top + h * 0.07),
          topLeft: Radius.circular(w * 0.05),
          topRight: Radius.circular(w * 0.05),
        ),
        _fill(const Color(0xFFF2A65A)),
      )
      ..drawRRect(
        RRect.fromLTRBR(
          w * 0.14,
          h * 0.41,
          w * 0.36,
          h * 0.62,
          Radius.circular(w * 0.03),
        ),
        _fill(const Color(0xFFDCE8FB)),
      )
      ..drawCircle(Offset(w * 0.25, h * 0.48), w * 0.055, _fill(_ink))
      ..drawArc(
        Rect.fromLTRB(w * 0.17, h * 0.535, w * 0.33, h * 0.7),
        math.pi,
        math.pi,
        true,
        _fill(_ink),
      );
    for (final (y, to, thick) in const [
      (0.44, 0.84, 0.03),
      (0.495, 0.72, 0.02),
      (0.54, 0.78, 0.02),
      (0.61, 0.84, 0.035),
    ]) {
      canvas.drawLine(
        Offset(w * 0.43, h * y),
        Offset(w * to, h * y),
        _line(w * thick, 0.6),
      );
    }
  }

  /// A marksheet: a seal, a table, a signature line.
  void _marksheet(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _paper(canvas, size, Rect.fromLTRB(w * 0.1, h * 0.09, w * 0.9, h * 0.91));
    canvas
      ..drawCircle(
        Offset(w * 0.5, h * 0.2),
        w * 0.075,
        _fill(const Color(0xFF8C9A3E)),
      )
      ..drawLine(
        Offset(w * 0.28, h * 0.31),
        Offset(w * 0.72, h * 0.31),
        _line(w * 0.03, 0.75),
      );
    for (var row = 0; row < 5; row++) {
      final y = h * (0.42 + row * 0.075);
      canvas
        ..drawLine(
          Offset(w * 0.2, y),
          Offset(w * (0.5 + (row % 3) * 0.05), y),
          _line(w * 0.018, 0.45),
        )
        ..drawLine(
          Offset(w * 0.72, y),
          Offset(w * 0.8, y),
          _line(w * 0.018, 0.8),
        );
    }
    canvas.drawLine(
      Offset(w * 0.56, h * 0.83),
      Offset(w * 0.8, h * 0.83),
      _line(w * 0.014, 0.6),
    );
  }

  void _paper(Canvas canvas, Size size, Rect paper) => canvas
    ..drawRRect(
      RRect.fromRectAndRadius(
        paper.shift(Offset(0, size.width * 0.012)),
        Radius.circular(size.width * 0.05),
      ),
      Paint()
        ..color = _ink.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    )
    ..drawRRect(
      RRect.fromRectAndRadius(paper, Radius.circular(size.width * 0.05)),
      _fill(Colors.white),
    );

  @override
  bool shouldRepaint(_DrawingPainter oldDelegate) =>
      oldDelegate.drawing != drawing;
}
