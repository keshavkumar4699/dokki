/// The surfaces every screen is built from: the charcoal ground with its
/// sunburst, the grey panels on it, cream areas and cream buttons, and
/// the blue fill that says how far along something is.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../motion.dart';
import '../theme.dart';
import '../tokens.dart';
import 'common.dart' show largeText;
import 'tight_label.dart';

/// The ground of a full screen: charcoal, violet at both ends, with a
/// faint sunburst or two. Still — the content moves over it.
class DokkiGround extends StatelessWidget {
  const DokkiGround({required this.child, this.burst = true, super.key});

  final Widget child;

  /// Off where the screen is a picture of its own (camera, editor).
  final bool burst;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          DokkiColors.groundTop,
          DokkiColors.ground,
          DokkiColors.groundBottom,
        ],
        stops: [0, 0.45, 1],
      ),
    ),
    child: Stack(
      fit: StackFit.passthrough,
      children: [
        if (burst)
          const Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: _SunburstPainter()),
              ),
            ),
          ),
        child,
      ],
    ),
  );
}

/// Eight round-ended rays from a point off to the left, eight more from
/// the lower right.
class _SunburstPainter extends CustomPainter {
  const _SunburstPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final reach = size.shortestSide;
    _burst(canvas, Offset(reach * 0.12, size.height * 0.46), reach * 0.42);
    _burst(canvas, Offset(reach * 1.02, size.height * 0.92), reach * 0.5);
  }

  void _burst(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..color = const Color(0x0BC9C4FF)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = radius * 0.17;
    for (var i = 0; i < 8; i++) {
      final ray = Offset.fromDirection(i * math.pi / 4 + 0.12);
      canvas.drawLine(
        center + ray * radius * 0.3,
        center + ray * radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SunburstPainter oldDelegate) => false;
}

/// How a [DokkiPanel] is filled.
enum PanelTone {
  /// Light grey glass: what the screen is about.
  haze([Color(0xFF5E5C5F), Color(0xFF545255)], DokkiColors.cream),

  /// Dark: what sits beside it.
  smoke([Color(0xFF454044), Color(0xFF3D393D)], DokkiColors.cream),

  /// The vault's items.
  stone([Color(0xFFDEDBD6), Color(0xFFD5D2CC)], DokkiColors.ink),

  /// The one pale-grey row (people).
  mist([Color(0xFFA6A5A7), Color(0xFF8D8B8E)], DokkiColors.ink);

  const PanelTone(this.fill, this.on);

  final List<Color> fill;

  /// Words and icons on it.
  final Color on;
}

/// A panel on the ground: a soft fill with a hairline that catches the
/// light at the top. With [onTap] it is one large button.
class DokkiPanel extends StatelessWidget {
  const DokkiPanel({
    required this.child,
    this.tone = PanelTone.smoke,
    this.padding = const EdgeInsets.all(DokkiSpace.lg),
    this.radius = DokkiRadius.card,
    this.onTap,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final PanelTone tone;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final inner = BorderRadius.circular(radius - 1);
    final onDark = tone.on == DokkiColors.cream;
    final words = onDark ? DokkiTheme.dark() : DokkiTheme.cream();
    final panel = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: onDark ? 0.42 : 0.7),
            Colors.white.withValues(alpha: onDark ? 0.08 : 0.25),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: Material(
          type: MaterialType.transparency,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: inner,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: tone.fill,
              ),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: inner,
              child: Padding(
                padding: padding,
                child: Theme(
                  data: words,
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: tone.on),
                    child: IconTheme.merge(
                      data: IconThemeData(color: tone.on),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (onTap == null) {
      return panel;
    }
    final button = PressScale(scale: 0.98, child: panel);
    return semanticLabel == null
        ? button
        : Semantics(
            button: true,
            label: semanticLabel,
            excludeSemantics: true,
            onTap: onTap,
            child: button,
          );
  }
}

/// A cream area: ink on cream for everything inside, whatever is around.
class CreamZone extends StatelessWidget {
  const CreamZone({
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.color,
    super.key,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = DokkiTheme.cream();
    return Theme(
      data: theme,
      child: Material(
        color: color ?? theme.colorScheme.surface,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: DefaultTextStyle.merge(
          style: TextStyle(color: theme.colorScheme.onSurface),
          child: child,
        ),
      ),
    );
  }
}

/// A small cream button with its icon at the end — the shortcuts under
/// the greeting.
class CreamPill extends StatelessWidget {
  const CreamPill({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.showIcon = true,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  /// Off where the word needs the room.
  final bool showIcon;

  @override
  Widget build(BuildContext context) => PressScale(
    child: Material(
      color: DokkiColors.cream,
      borderRadius: BorderRadius.circular(DokkiRadius.button),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick().ignore();
          onPressed();
        },
        borderRadius: BorderRadius.circular(DokkiRadius.button),
        child: ConstrainedBox(
          // Two lines tall, so that a row of them is even whatever the
          // words and the text size.
          constraints: BoxConstraints(
            minHeight: math.max(
              48,
              MediaQuery.textScalerOf(context).scale(13) * 2.6 + 10,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: TightLabel(
                    label,
                    style: Theme.of(
                      context,
                    ).textTheme.labelMedium?.copyWith(color: DokkiColors.ink),
                  ),
                ),
                if (showIcon) ...[
                  const SizedBox(width: 6),
                  Icon(icon, size: 17, color: DokkiColors.ink),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A round button on a filled disc: cream in a corner of the ground, sky
/// on a panel, outlined white on cream.
class RoundButton extends StatelessWidget {
  const RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 44,
    this.fill = DokkiColors.cream,
    this.color = DokkiColors.ink,
    this.outlined = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final Color fill;
  final Color color;
  final bool outlined;

  @override
  Widget build(BuildContext context) => _SolidButton(
    icon: icon,
    tooltip: tooltip,
    onPressed: onPressed,
    size: Size.square(size),
    fill: fill,
    color: color,
    shape: CircleBorder(
      side: outlined
          ? BorderSide(color: color.withValues(alpha: 0.28))
          : BorderSide.none,
    ),
  );
}

/// The round buttons at the end of a tab's first line. Their circles stand
/// on the page margin, in line with the cards below; only the touch area
/// around them reaches past it.
class CornerButtons extends StatelessWidget {
  const CornerButtons({required this.children, super.key});

  final List<Widget> children;

  /// How far a circle of 38 stands inside its touch area.
  static const inset = 5.0;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: const Offset(inset, 0),
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  );
}

/// The top of a cream page ([DokkiSpace.md] in from the edges): the white
/// back pill on the left page margin, the page's round buttons on the
/// right one.
class CreamBar extends StatelessWidget {
  const CreamBar({
    required this.backLabel,
    required this.onBack,
    required this.actions,
    super.key,
  });

  final String backLabel;
  final VoidCallback onBack;
  final List<Widget> actions;

  static const _in = DokkiSpace.gutter - DokkiSpace.md;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: _in, right: _in - CornerButtons.inset),
    child: Row(
      children: [
        KeyButton(
          icon: Icons.arrow_back_rounded,
          tooltip: backLabel,
          fill: Colors.white,
          size: const Size(62, 40),
          raised: true,
          onPressed: onBack,
        ),
        const Spacer(),
        ...actions,
      ],
    ),
  );
}

/// The wider rounded-rectangle one: Search on the Files panel, Back on a
/// cream area, "+" beside a heading.
class KeyButton extends StatelessWidget {
  const KeyButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = const Size(52, 42),
    this.fill = DokkiColors.cream,
    this.color = DokkiColors.ink,
    this.raised = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Size size;
  final Color fill;
  final Color color;

  /// Lifts it off a cream area with a soft shadow.
  final bool raised;

  @override
  Widget build(BuildContext context) => _SolidButton(
    icon: icon,
    tooltip: tooltip,
    onPressed: onPressed,
    size: size,
    fill: fill,
    color: color,
    elevation: raised ? 3 : 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(size.height * 0.4),
    ),
  );
}

class _SolidButton extends StatelessWidget {
  const _SolidButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.size,
    required this.fill,
    required this.color,
    required this.shape,
    this.elevation = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Size size;
  final Color fill;
  final Color color;
  final OutlinedBorder shape;
  final double elevation;

  /// The smallest thing a finger is asked to hit, whatever is painted.
  static const _reach = 48.0;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onPressed != null,
    label: tooltip,
    excludeSemantics: true,
    onTap: onPressed,
    child: Tooltip(
      message: tooltip,
      child: PressScale(
        scale: 0.9,
        enabled: onPressed != null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: SizedBox(
            width: math.max(size.width, _reach),
            height: math.max(size.height, _reach),
            child: Center(
              child: SizedBox.fromSize(
                size: size,
                child: Material(
                  color: onPressed == null ? fill.withValues(alpha: 0.5) : fill,
                  shape: shape,
                  elevation: elevation,
                  shadowColor: Colors.black.withValues(alpha: 0.5),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onPressed,
                    child: Icon(
                      icon,
                      size: size.height * 0.5,
                      color: onPressed == null
                          ? color.withValues(alpha: 0.5)
                          : color,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// "All files >": a quiet outlined button at the end of a heading.
class OutlinePill extends StatelessWidget {
  const OutlinePill({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback onPressed;

  static const _padding = EdgeInsets.fromLTRB(DokkiSpace.lg, 0, 10, 0);
  static const _arrow = 22.0;

  /// The width it takes with [label] at its full size.
  static double widthOf(BuildContext context, String label) =>
      _padding.horizontal +
      DokkiSpace.md +
      _arrow +
      lineWidth(context, label, Theme.of(context).textTheme.labelMedium);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PressScale(
      child: Material(
        color: Colors.black.withValues(alpha: 0.18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DokkiRadius.button),
          side: BorderSide(color: scheme.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: _padding,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: scheme.onSurface),
                      ),
                    ),
                  ),
                  const SizedBox(width: DokkiSpace.md),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: _arrow,
                    color: scheme.onSurface,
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

/// A heading with a quiet line under it, and an [OutlinePill] beside the
/// two — or below them, with large text or where a long word would have to
/// be cut in two.
class PillHeading extends StatelessWidget {
  const PillHeading({
    required this.title,
    required this.detail,
    required this.action,
    required this.onAction,
    this.style,
    super.key,
  });

  final String title;
  final String detail;
  final String action;
  final VoidCallback onAction;

  /// The title's.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final style = this.style ?? text.titleMedium;
    final quiet = text.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: style),
        const SizedBox(height: 2),
        AnimatedSwitcher(
          duration: DokkiDuration.normal,
          layoutBuilder: (current, previous) => Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [...previous, ?current],
          ),
          child: Text(detail, key: ValueKey(detail), style: quiet),
        ),
      ],
    );
    final pill = OutlinePill(label: action, onPressed: onAction);
    final needed =
        math.max(
          longestWord(context, title, style),
          longestWord(context, detail, quiet),
        ) +
        DokkiSpace.md +
        OutlinePill.widthOf(context, action);
    return LayoutBuilder(
      builder: (context, box) =>
          largeText(MediaQuery.textScalerOf(context)) || needed > box.maxWidth
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                words,
                const SizedBox(height: DokkiSpace.md),
                pill,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: words),
                const SizedBox(width: DokkiSpace.md),
                pill,
              ],
            ),
    );
  }
}

/// A card that fills with sky as far as [value] says (0–1), its words on
/// top: the goal card on Home, "Backing up" in Settings. The fill grows
/// on a spring whenever the value moves.
class FillCard extends StatelessWidget {
  const FillCard({
    required this.value,
    required this.child,
    this.height = 92,
    this.onTap,
    this.semanticLabel,
    super.key,
  });

  final double value;
  final Widget child;
  final double height;
  final VoidCallback? onTap;
  final String? semanticLabel;

  /// Below this the fill would not hold the words on it.
  static const _least = 0.0;

  @override
  Widget build(BuildContext context) {
    final still = reduceMotion(context);
    return DokkiPanel(
      padding: EdgeInsets.zero,
      radius: DokkiRadius.tile,
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: still ? value : 0, end: value),
          duration: still ? Duration.zero : const Duration(milliseconds: 1100),
          curve: DokkiSprings.gentle,
          builder: (context, t, child) => CustomPaint(
            painter: _FillPainter(t.clamp(_least, 1)),
            child: child,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _FillPainter extends CustomPainter {
  const _FillPainter(this.value);

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    if (value <= 0) {
      return;
    }
    const radius = Radius.circular(DokkiRadius.tile - 1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          0,
          0,
          math.max(size.width * value, radius.x * 2),
          size.height,
        ),
        radius,
      ),
      Paint()..color = DokkiColors.sky,
    );
  }

  @override
  bool shouldRepaint(_FillPainter oldDelegate) => oldDelegate.value != value;
}

/// The slim bar under the kit: how far along, with the figure in a small
/// bubble hanging from the knob. With [onChanged] the knob is the user's.
class BubbleSlider extends StatelessWidget {
  const BubbleSlider({
    required this.value,
    required this.label,
    this.onChanged,
    this.onChangeEnd,
    this.divisions,
    this.semanticLabel,
    super.key,
  });

  /// 0–1.
  final double value;

  /// What the bubble says.
  final String label;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final int? divisions;
  final String? semanticLabel;

  static const _track = 9.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final still = reduceMotion(context);
    return Semantics(
      slider: onChanged != null,
      label: semanticLabel,
      value: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 36,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: _track,
                trackShape: const _EdgeToEdgeTrack(),
                thumbShape: const RoundSliderThumbShape(
                  elevation: 0,
                  pressedElevation: 0,
                ),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
                tickMarkShape: SliderTickMarkShape.noTickMark,
                disabledActiveTrackColor: DokkiColors.sky,
                disabledInactiveTrackColor: DokkiColors.smoke,
                disabledThumbColor: DokkiColors.sky,
              ),
              child: ExcludeSemantics(
                excluding: onChanged == null,
                child: Slider(
                  value: value.clamp(0, 1),
                  divisions: divisions,
                  onChanged: onChanged,
                  onChangeEnd: onChangeEnd,
                ),
              ),
            ),
          ),
          ExcludeSemantics(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: value.clamp(0, 1)),
              duration: still || onChanged != null
                  ? Duration.zero
                  : DokkiDuration.slow,
              curve: DokkiSprings.snappy,
              builder: (context, at, child) =>
                  _Bubble(at: at, inset: _track / 2, child: child),
              child: Text(
                label,
                maxLines: 1,
                style: text.labelMedium?.copyWith(color: DokkiColors.ink),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A track as wide as the panel above it; the knob stays inside.
class _EdgeToEdgeTrack extends RoundedRectSliderTrackShape {
  const _EdgeToEdgeTrack();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    Offset offset = Offset.zero,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final height = sliderTheme.trackHeight!;
    return Rect.fromLTWH(
      offset.dx,
      offset.dy + (parentBox.size.height - height) / 2,
      parentBox.size.width,
      height,
    );
  }
}

/// The bubble under the knob: centred on it, kept inside the slider's
/// width, with its tip on the knob either way.
class _Bubble extends SingleChildRenderObjectWidget {
  const _Bubble({required this.at, required this.inset, required super.child});

  /// Where the knob is, 0–1.
  final double at;

  /// How far the knob stops short of either end.
  final double inset;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBubble(at, inset);

  @override
  void updateRenderObject(BuildContext context, _RenderBubble renderObject) =>
      renderObject.move(at, inset);
}

class _RenderBubble extends RenderShiftedBox {
  _RenderBubble(this._at, this._inset) : super(null);

  double _at;
  double _inset;

  static const _tip = 5.0;
  static const _pad = EdgeInsets.fromLTRB(10, _tip + 4, 10, 4);

  void move(double at, double inset) {
    if (at != _at || inset != _inset) {
      _at = at;
      _inset = inset;
      markNeedsLayout();
    }
  }

  double get _knob => _inset + _at * (size.width - 2 * _inset);

  @override
  double computeMinIntrinsicHeight(double width) =>
      (child?.getMinIntrinsicHeight(double.infinity) ?? 0) + _pad.vertical;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final words = child?.getDryLayout(const BoxConstraints()) ?? Size.zero;
    return constraints.constrain(
      Size(constraints.maxWidth, words.height + _pad.vertical),
    );
  }

  @override
  void performLayout() {
    final child = this.child!
      ..layout(const BoxConstraints(), parentUsesSize: true);
    size = constraints.constrain(
      Size(constraints.maxWidth, child.size.height + _pad.vertical),
    );
    final width = child.size.width + _pad.horizontal;
    final left = (_knob - width / 2).clamp(
      0.0,
      math.max<double>(0, size.width - width),
    );
    (child.parentData! as BoxParentData).offset = Offset(
      left + _pad.left,
      _pad.top,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child!;
    final at = (child.parentData! as BoxParentData).offset;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        at.dx - _pad.left,
        _tip,
        at.dx + child.size.width + _pad.right,
        size.height,
      ).shift(offset),
      const Radius.circular(8),
    );
    // Never off the round corners, even when the knob is at the very end.
    final x = (offset.dx + _knob).clamp(body.left + 12, body.right - 12);
    context.canvas
      ..drawRRect(body, Paint()..color = DokkiColors.sky)
      ..drawPath(
        Path()
          ..moveTo(x - 6, body.top + 1)
          ..lineTo(x, offset.dy)
          ..lineTo(x + 6, body.top + 1)
          ..close(),
        Paint()..color = DokkiColors.sky,
      );
    context.paintChild(child, at + offset);
  }
}
