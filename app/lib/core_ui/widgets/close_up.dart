/// A paper as close as the eye wants it (2026-12-28): the whole screen for
/// one page, and two fingers or a double tap to go nearer — for reading a
/// number off a card while the form waits next door.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../motion.dart';
import '../tokens.dart';

/// Something else a picture seen up close can be used for, besides looking:
/// switched on and off at its foot.
final class CloseUpMode {
  const CloseUpMode({
    required this.icon,
    required this.label,
    required this.over,
    required this.hint,
    this.action,
    this.on = false,
  });

  final IconData icon;

  /// What it does, on the button that switches it on.
  final String label;

  /// Lies on picture `i`, as large as that, and moves with it. While it
  /// does, a tap is for it, and a double tap no longer goes nearer.
  final IndexedWidgetBuilder over;

  /// What to do now, in place of how to look closer.
  final IndexedWidgetBuilder hint;

  /// A button for the whole picture, beside the switch; the room between
  /// them is the button's.
  final IndexedWidgetBuilder? action;

  /// On from the start.
  final bool on;
}

/// Opens [count] pictures from the one at [index] on. [picture] builds one
/// to fill a space of its shape, [aspectOf] (width ÷ height); [labelOf]
/// says which it is, and [mode] is what else to do with it.
Future<void> showCloseUp(
  BuildContext context, {
  required int count,
  required IndexedWidgetBuilder picture,
  required double Function(int i) aspectOf,
  String Function(int i)? labelOf,
  CloseUpMode? mode,
  int index = 0,
}) => Navigator.of(context, rootNavigator: true).push<void>(
  PageRouteBuilder(
    fullscreenDialog: true,
    transitionDuration: DokkiDuration.normal,
    reverseTransitionDuration: DokkiDuration.fast,
    pageBuilder: (_, _, _) => CloseUp(
      count: count,
      picture: picture,
      aspectOf: aspectOf,
      labelOf: labelOf,
      mode: mode,
      index: index,
    ),
    transitionsBuilder: (context, animation, _, child) {
      final nearer = CurvedAnimation(
        parent: animation,
        curve: DokkiCurves.enter,
        reverseCurve: DokkiCurves.exit,
      );
      return FadeTransition(
        opacity: animation,
        child: reduceMotion(context)
            ? child
            : ScaleTransition(
                scale: Tween<double>(begin: 0.94, end: 1).animate(nearer),
                child: child,
              ),
      );
    },
  ),
);

class CloseUp extends StatefulWidget {
  const CloseUp({
    required this.count,
    required this.picture,
    required this.aspectOf,
    this.labelOf,
    this.mode,
    this.index = 0,
    super.key,
  });

  final int count;
  final IndexedWidgetBuilder picture;
  final double Function(int i) aspectOf;
  final String Function(int i)? labelOf;
  final CloseUpMode? mode;
  final int index;

  /// How near two fingers get, and how near a double tap goes.
  static const nearest = 6.0;
  static const tapped = 2.6;

  @override
  State<CloseUp> createState() => _CloseUpState();
}

class _CloseUpState extends State<CloseUp> {
  late final _pager = PageController(initialPage: widget.index);
  late int _index = widget.index;

  /// Near enough that a finger moves the picture instead of turning it.
  bool _near = false;

  late bool _on = widget.mode?.on ?? false;

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final label = widget.labelOf;
    final mode = widget.mode;
    final using = _on ? mode : null;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: DokkiColors.bar,
        body: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pager,
              physics: _near ? const NeverScrollableScrollPhysics() : null,
              itemCount: widget.count,
              onPageChanged: (i) => setState(() {
                _index = i;
                _near = false;
              }),
              itemBuilder: (context, i) => _Nearer(
                key: ValueKey(i),
                aspectRatio: widget.aspectOf(i),
                jumps: using == null,
                onNear: (near) {
                  if (near != _near) {
                    setState(() => _near = near);
                  }
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    widget.picture(context, i),
                    if (mode != null)
                      AnimatedSwitcher(
                        duration: DokkiDuration.normal,
                        child: using == null
                            ? const SizedBox.shrink()
                            : using.over(context, i),
                      ),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(DokkiSpace.md),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: l.commonClose,
                          onPressed: () => Navigator.of(context).pop(),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black45,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.close_rounded),
                        ),
                        Expanded(
                          child: label == null
                              ? const SizedBox.shrink()
                              : Center(
                                  child: CloseUpHint(
                                    label(_index),
                                    style: text.titleMedium,
                                  ),
                                ),
                        ),
                        // As wide as the button: the words are in the
                        // middle of the screen.
                        const SizedBox(width: 48),
                      ],
                    ),
                    const Spacer(),
                    if (using == null)
                      IgnorePointer(
                        child: AnimatedOpacity(
                          duration: DokkiDuration.normal,
                          opacity: _near ? 0 : 1,
                          child: CloseUpHint(l.closeUpHint),
                        ),
                      )
                    else
                      using.hint(context, _index),
                    if (mode != null) ...[
                      const SizedBox(height: DokkiSpace.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (using?.action case final action?)
                            Flexible(child: action(context, _index)),
                          // On, it is small, and the room is the action's.
                          Flexible(
                            key: const ValueKey('switch'),
                            flex: using == null ? 1 : 0,
                            child: _ModeSwitch(
                              mode: mode,
                              on: _on,
                              onTap: () => setState(() => _on = !_on),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A line over the page, at its head or its foot. A tall page reaches up
/// and down there, so it brings its own ground.
class CloseUpHint extends StatelessWidget {
  const CloseUpHint(this.words, {this.leading, this.style, super.key});

  final String words;
  final Widget? leading;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.black54,
      borderRadius: BorderRadius.circular(DokkiRadius.button),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading case final leading?) ...[
            leading,
            const SizedBox(width: DokkiSpace.sm),
          ],
          Flexible(
            child: Text(
              words,
              textAlign: TextAlign.center,
              style: (style ?? Theme.of(context).textTheme.bodyMedium)
                  ?.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Says what it does while it is off; on, it is only its icon, lit.
class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({
    required this.mode,
    required this.on,
    required this.onTap,
  });

  final CloseUpMode mode;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = on ? DokkiColors.ink : Colors.white;
    return Semantics(
      button: true,
      toggled: on,
      label: mode.label,
      excludeSemantics: true,
      onTap: onTap,
      child: PressScale(
        child: Material(
          color: on ? DokkiColors.sky : Colors.black54,
          shape: StadiumBorder(
            side: on
                ? BorderSide.none
                : const BorderSide(color: Colors.white38),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              onTap();
            },
            child: AnimatedSize(
              duration: DokkiDuration.normal,
              curve: DokkiCurves.enter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: on ? 14 : DokkiSpace.lg,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(mode.icon, size: 20, color: color),
                      if (!on) ...[
                        const SizedBox(width: DokkiSpace.sm),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              mode.label,
                              maxLines: 1,
                              style: Theme.of(
                                context,
                              ).textTheme.labelLarge?.copyWith(color: color),
                            ),
                          ),
                        ),
                      ],
                    ],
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

/// One picture two fingers can pull nearer. A double tap goes to the place
/// under the finger, and back.
class _Nearer extends StatefulWidget {
  const _Nearer({
    required this.aspectRatio,
    required this.jumps,
    required this.onNear,
    required this.child,
    super.key,
  });

  final double aspectRatio;

  /// Whether a double tap goes nearer. A single one has to wait for it.
  final bool jumps;
  final ValueChanged<bool> onNear;
  final Widget child;

  @override
  State<_Nearer> createState() => _NearerState();
}

class _NearerState extends State<_Nearer> with SingleTickerProviderStateMixin {
  final _view = TransformationController();
  late final _way = AnimationController(
    vsync: this,
    duration: DokkiDuration.normal,
  );
  Animation<Matrix4>? _going;
  Offset _finger = Offset.zero;

  @override
  void initState() {
    super.initState();
    _view.addListener(
      () => widget.onNear(_view.value.getMaxScaleOnAxis() > 1.01),
    );
    _way.addListener(() {
      if (_going case final going?) {
        _view.value = going.value;
      }
    });
  }

  @override
  void dispose() {
    _way.dispose();
    _view.dispose();
    super.dispose();
  }

  void _jump() {
    unawaited(HapticFeedback.selectionClick());
    final near = _view.value.getMaxScaleOnAxis() > 1.01;
    // What is under the finger stays under it.
    const by = CloseUp.tapped;
    final to = near
        ? Matrix4.identity()
        : (Matrix4.identity()
            ..translateByDouble(
              _finger.dx * (1 - by),
              _finger.dy * (1 - by),
              0,
              1,
            )
            ..scaleByDouble(by, by, 1, 1));
    if (reduceMotion(context)) {
      _view.value = to;
      return;
    }
    _going = Matrix4Tween(
      begin: _view.value,
      end: to,
    ).animate(CurvedAnimation(parent: _way, curve: DokkiCurves.enter));
    unawaited(_way.forward(from: 0));
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onDoubleTapDown: widget.jumps ? (tap) => _finger = tap.localPosition : null,
    onDoubleTap: widget.jumps ? _jump : null,
    child: InteractiveViewer(
      transformationController: _view,
      maxScale: CloseUp.nearest,
      minScale: 1,
      onInteractionStart: (_) => _way.stop(),
      child: Center(
        child: AspectRatio(
          aspectRatio: widget.aspectRatio <= 0 ? 1 : widget.aspectRatio,
          child: widget.child,
        ),
      ),
    ),
  );
}
