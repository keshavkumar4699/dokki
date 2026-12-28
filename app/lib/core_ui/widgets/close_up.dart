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

/// Opens [count] pictures from the one at [index] on. [picture] builds one
/// to fill a space of its shape, [aspectOf] (width ÷ height); [labelOf]
/// says which it is.
Future<void> showCloseUp(
  BuildContext context, {
  required int count,
  required IndexedWidgetBuilder picture,
  required double Function(int i) aspectOf,
  String Function(int i)? labelOf,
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
    this.index = 0,
    super.key,
  });

  final int count;
  final IndexedWidgetBuilder picture;
  final double Function(int i) aspectOf;
  final String Function(int i)? labelOf;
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
                onNear: (near) {
                  if (near != _near) {
                    setState(() => _near = near);
                  }
                },
                child: widget.picture(context, i),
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
                              : Text(
                                  label(_index),
                                  textAlign: TextAlign.center,
                                  style: text.titleMedium?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                        // As wide as the button: the words are in the
                        // middle of the screen.
                        const SizedBox(width: 48),
                      ],
                    ),
                    const Spacer(),
                    IgnorePointer(
                      child: AnimatedOpacity(
                        duration: DokkiDuration.normal,
                        opacity: _near ? 0 : 1,
                        child: Text(
                          l.closeUpHint,
                          textAlign: TextAlign.center,
                          style: text.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ),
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

/// One picture two fingers can pull nearer. A double tap goes to the place
/// under the finger, and back.
class _Nearer extends StatefulWidget {
  const _Nearer({
    required this.aspectRatio,
    required this.onNear,
    required this.child,
    super.key,
  });

  final double aspectRatio;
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
    onDoubleTapDown: (tap) => _finger = tap.localPosition,
    onDoubleTap: _jump,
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
