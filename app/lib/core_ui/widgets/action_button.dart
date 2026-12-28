/// A button for something that takes a moment and then is done: it shows
/// the work, then a tick, then is ready again — so nobody wonders whether
/// the tap was taken, or taps twice.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../motion.dart';
import '../tokens.dart';
import 'sparkle.dart';
import 'tight_label.dart';

enum _Phase { idle, busy, done }

class ActionButton extends StatefulWidget {
  const ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.doneLabel,
    this.compact = false,
    this.quiet = false,
    super.key,
  });

  final String label;

  /// Shown instead of [label] beside the tick.
  final String? doneLabel;
  final IconData icon;

  /// `true` when it worked; anything that went wrong has been said by
  /// then. `null` turns the button off.
  final Future<bool> Function()? onPressed;

  /// A small one inside a card, instead of the full-width one.
  final bool compact;

  /// The second choice beside a filled one.
  final bool quiet;

  /// The width a [compact] one takes with [label] at its full size.
  static double compactWidth(BuildContext context, String label) =>
      2 * _compactInset +
      _compactIcon +
      DokkiSpace.sm +
      lineWidth(context, label, Theme.of(context).textTheme.labelLarge);

  static const _compactInset = 14.0;
  static const _compactIcon = 18.0;

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  _Phase _phase = _Phase.idle;
  int _times = 0;
  Timer? _back;

  @override
  void dispose() {
    _back?.cancel();
    super.dispose();
  }

  Future<void> _run() async {
    final work = widget.onPressed;
    if (work == null || _phase == _Phase.busy) {
      return;
    }
    _back?.cancel();
    unawaited(HapticFeedback.selectionClick());
    setState(() => _phase = _Phase.busy);
    final worked = await work();
    if (!mounted) {
      return;
    }
    setState(() {
      _phase = worked ? _Phase.done : _Phase.idle;
      if (worked) {
        _times++;
      }
    });
    if (worked) {
      _back = Timer(const Duration(milliseconds: 1800), () {
        if (mounted) {
          setState(() => _phase = _Phase.idle);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final compact = widget.compact;
    final fill = widget.quiet ? scheme.secondaryContainer : scheme.primary;
    final on = widget.quiet ? scheme.onSecondaryContainer : scheme.onPrimary;
    final size = compact ? ActionButton._compactIcon : 20.0;
    final style = FilledButton.styleFrom(
      backgroundColor: fill,
      foregroundColor: on,
      minimumSize: compact ? const Size(0, 44) : const Size.fromHeight(54),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? ActionButton._compactInset : DokkiSpace.xl,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          compact ? DokkiRadius.chip : DokkiRadius.button,
        ),
      ),
      textStyle: compact ? text.labelLarge : null,
    );
    final label = _phase == _Phase.done
        ? widget.doneLabel ?? widget.label
        : widget.label;
    return Sparkle(
      trigger: _times == 0 ? null : _times,
      child: PressScale(
        enabled: widget.onPressed != null,
        child: FilledButton(
          style: style,
          onPressed: widget.onPressed == null ? null : _run,
          child: Row(
            mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: DokkiDuration.fast,
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: SizedBox.square(
                  key: ValueKey(_phase),
                  dimension: size,
                  child: switch (_phase) {
                    _Phase.idle => Icon(widget.icon, size: size),
                    _Phase.busy => Padding(
                      padding: const EdgeInsets.all(1),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: on,
                      ),
                    ),
                    _Phase.done => Icon(Icons.check_rounded, size: size),
                  },
                ),
              ),
              const SizedBox(width: DokkiSpace.sm),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, maxLines: 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
