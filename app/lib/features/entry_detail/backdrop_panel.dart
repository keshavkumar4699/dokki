/// The editor's Backdrop tool (2026-12-28): the colours forms ask for, one
/// the user mixes, and — once somebody has been cut out — the brush over
/// the cut-out and the way back to the photo's own background.
library;

import 'package:flutter/gestures.dart'
    show DragStartBehavior, GestureDisposition, PanGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsProperties;

import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/tight_label.dart';
import '../../l10n/l10n.dart';

/// A colour behind a person.
final class Backdrop {
  const Backdrop(this.id, this.color);

  /// One the user mixed.
  const Backdrop.own(this.color) : id = 'own';

  /// Key for the colour's name in the translations.
  final String id;

  /// As ARGB.
  final int color;

  bool get isOwn => id == 'own';

  String label(AppLocalizations l) => l.backdropColor(id);

  /// What a passport-style photo is asked to sit on. Light blue first: it
  /// is what most forms want.
  static const usual = [
    Backdrop('lightBlue', 0xFFADD8E6),
    Backdrop('white', 0xFFFFFFFF),
    Backdrop('offWhite', 0xFFF2F2F2),
    Backdrop('grey', 0xFFBFBFBF),
    Backdrop('red', 0xFFD64545),
  ];

  @override
  bool operator ==(Object other) =>
      other is Backdrop && other.id == id && other.color == color;

  @override
  int get hashCode => Object.hash(id, color);
}

class BackdropPanel extends StatefulWidget {
  const BackdropPanel({
    required this.on,
    required this.enabled,
    required this.onPick,
    required this.onTouchUp,
    required this.onRemove,
    super.key,
  });

  /// What is behind the person now; `null`: what was there.
  final Backdrop? on;
  final bool enabled;

  /// A colour to paint. While a finger is still choosing one ([moving]),
  /// many come one after the other, and the last again when it lifts.
  final void Function(Backdrop backdrop, {bool moving}) onPick;
  final VoidCallback onTouchUp;
  final VoidCallback onRemove;

  @override
  State<BackdropPanel> createState() => _BackdropPanelState();
}

class _BackdropPanelState extends State<BackdropPanel> {
  /// Where on the pad the user's own colour is; a studio blue to begin.
  late Offset _spot;
  bool _mixing = false;

  @override
  void initState() {
    super.initState();
    final on = widget.on;
    _mixing = on?.isOwn ?? false;
    _spot = _mixing
        ? ColorPad.spotOf(Color(on!.color))
        : const Offset(0.6, 0.62);
  }

  @override
  void didUpdateWidget(BackdropPanel old) {
    super.didUpdateWidget(old);
    final on = widget.on;
    if (on == old.on) {
      return;
    }
    // Undo can go back to any of them.
    if (on == null || !on.isOwn) {
      _mixing = false;
    } else if (on.color != ColorPad.colorAt(_spot).toARGB32()) {
      _mixing = true;
      _spot = ColorPad.spotOf(Color(on.color));
    }
  }

  void _own({bool moving = false}) => widget.onPick(
    Backdrop.own(ColorPad.colorAt(_spot).toARGB32()),
    moving: moving,
  );

  void _pick(Backdrop backdrop) {
    setState(() => _mixing = false);
    widget.onPick(backdrop);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final on = widget.on;
    return Padding(
      padding: const EdgeInsets.only(top: DokkiSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Whatever comes and goes does so above the colours: they stay
          // under the finger that is trying them out.
          _Comes(
            child: on == null
                ? Text(
                    l.editBackdropSubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  )
                : Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(
                              horizontal: DokkiSpace.md,
                            ),
                          ),
                          onPressed: widget.enabled ? widget.onTouchUp : null,
                          icon: const Icon(Icons.brush_outlined, size: 20),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(l.backdropTouchUp, maxLines: 1),
                          ),
                        ),
                      ),
                      const SizedBox(width: DokkiSpace.sm),
                      TextButton(
                        onPressed: widget.enabled ? widget.onRemove : null,
                        child: Text(l.backdropRemove),
                      ),
                    ],
                  ),
          ),
          _Comes(
            child: _mixing
                ? ColorPad(
                    spot: _spot,
                    label: l.backdropColor('own'),
                    onMove: widget.enabled
                        ? (spot) {
                            setState(() => _spot = spot);
                            _own(moving: true);
                          }
                        : null,
                    onEnd: _own,
                  )
                : null,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final backdrop in Backdrop.usual)
                Expanded(
                  child: _Swatch(
                    color: Color(backdrop.color),
                    label: backdrop.label(l),
                    on: backdrop == on,
                    onTap: widget.enabled ? () => _pick(backdrop) : null,
                  ),
                ),
              Expanded(
                child: _Swatch(
                  // Every colour, until it is one.
                  color: on != null && on.isOwn ? Color(on.color) : null,
                  label: l.backdropColor('own'),
                  on: on?.isOwn ?? false,
                  onTap: widget.enabled
                      ? () {
                          setState(() => _mixing = true);
                          _own();
                        }
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A part of the panel that is not always there.
class _Comes extends StatelessWidget {
  const _Comes({required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: DokkiDuration.normal,
    curve: DokkiCurves.standard,
    alignment: Alignment.bottomCenter,
    child: child == null
        ? const SizedBox(width: double.infinity)
        : Padding(
            padding: const EdgeInsets.only(bottom: DokkiSpace.md),
            child: child,
          ),
  );
}

/// A colour to put behind a person, with its name: white and off-white
/// look the same on many a phone.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.label,
    required this.on,
    required this.onTap,
  });

  /// `null`: any.
  final Color? color;
  final String label;

  /// It is the one behind the person now.
  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = this.color;
    return Semantics(
      button: true,
      selected: on,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: PressScale(
        scale: 0.9,
        enabled: onTap != null,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 2,
              vertical: DokkiSpace.xs,
            ),
            child: Column(
              children: [
                // The chosen one draws in a little, inside a ring. Six in a
                // row are a touch smaller on a narrow phone.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedContainer(
                    duration: DokkiDuration.normal,
                    curve: DokkiCurves.standard,
                    width: 48,
                    height: 48,
                    padding: EdgeInsets.all(on ? 3 : 0),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: on ? scheme.onSurface : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: color,
                        gradient: color == null
                            ? SweepGradient(colors: ColorPad.hues)
                            : null,
                        shape: BoxShape.circle,
                        border: Border.all(color: scheme.outline),
                      ),
                      child: Center(
                        child: on
                            ? Icon(
                                Icons.check_rounded,
                                size: 20,
                                color: color == null || _isLight(color)
                                    ? DokkiColors.ink
                                    : DokkiColors.cream,
                              )
                            : color == null
                            ? const Icon(
                                Icons.colorize_rounded,
                                size: 20,
                                color: DokkiColors.ink,
                              )
                            : const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: DokkiSpace.xs),
                TightLabel(
                  label,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static bool _isLight(Color color) => color.computeLuminance() > 0.25;
}

/// A drag that begins with the touch itself: the panel around the pad
/// scrolls on small phones, and must not take the finger over.
class _Now extends PanGestureRecognizer {
  _Now() {
    dragStartBehavior = DragStartBehavior.down;
  }

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

/// Every colour in one field: the hues from left to right, from white at
/// the top through the colour itself to nearly black at the foot. One
/// finger finds the one a form asks for.
class ColorPad extends StatelessWidget {
  const ColorPad({
    required this.spot,
    required this.label,
    required this.onMove,
    required this.onEnd,
    super.key,
  });

  /// Where the colour is, both 0…1.
  final Offset spot;
  final String label;
  final ValueChanged<Offset>? onMove;
  final VoidCallback onEnd;

  static const height = 88.0;

  /// How dark the foot is.
  static const _black = 0.88;

  /// A hue as studios paint it: clear, but no neon.
  static Color _hue(double turn) =>
      HSLColor.fromAHSL(1, (turn % 1) * 360, 0.75, 0.5).toColor();

  /// All of them, red to red.
  static final List<Color> hues = [for (var i = 0; i <= 6; i++) _hue(i / 6)];

  static Color colorAt(Offset spot) {
    final hue = _hue(spot.dx.clamp(0, 1));
    final t = spot.dy.clamp(0.0, 1.0);
    return t < 0.5
        ? Color.lerp(Colors.white, hue, t * 2)!
        : Color.lerp(hue, Colors.black, (t - 0.5) * 2 * _black)!;
  }

  /// Where [color] is on the pad, or its nearest.
  static Offset spotOf(Color color) {
    final hsl = HSLColor.fromColor(color);
    var best = Offset(hsl.hue / 360, 0);
    var least = double.infinity;
    for (var i = 0; i <= 100; i++) {
      final spot = Offset(hsl.hue / 360, i / 100);
      final c = colorAt(spot);
      final d =
          (c.r - color.r) * (c.r - color.r) +
          (c.g - color.g) * (c.g - color.g) +
          (c.b - color.b) * (c.b - color.b);
      if (d < least) {
        least = d;
        best = spot;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth;
      final move = onMove;
      void to(Offset at) => move!(
        Offset((at.dx / width).clamp(0, 1), (at.dy / height).clamp(0, 1)),
      );
      void step(double by) {
        move!(Offset((spot.dx + by) % 1, spot.dy));
        onEnd();
      }

      return Semantics.fromProperties(
        properties: SemanticsProperties(
          slider: true,
          label: label,
          enabled: move != null,
          value: '${(spot.dx * 100).round()}%',
          increasedValue: '${(((spot.dx + 0.05) % 1) * 100).round()}%',
          decreasedValue: '${(((spot.dx - 0.05) % 1) * 100).round()}%',
          onIncrease: move == null ? null : () => step(0.05),
          onDecrease: move == null ? null : () => step(-0.05),
        ),
        child: RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          gestures: {
            if (move != null)
              _Now: GestureRecognizerFactoryWithHandlers<_Now>(
                _Now.new,
                (now) => now
                  ..onStart = ((details) => to(details.localPosition))
                  ..onUpdate = ((details) => to(details.localPosition))
                  ..onEnd = ((_) => onEnd())
                  ..onCancel = onEnd,
              ),
          },
          child: SizedBox(
            height: height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(DokkiRadius.tile),
                      gradient: LinearGradient(colors: hues),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(DokkiRadius.tile),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0, 0.5, 0.5, 1],
                          colors: [
                            Colors.white,
                            Colors.white.withValues(alpha: 0),
                            Colors.black.withValues(alpha: 0),
                            Colors.black.withValues(alpha: _black),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: spot.dx * width - 14,
                  top: spot.dy * height - 14,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorAt(spot),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: const [
                        BoxShadow(blurRadius: 4, color: Color(0x80000000)),
                      ],
                    ),
                    child: const SizedBox.square(dimension: 28),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
