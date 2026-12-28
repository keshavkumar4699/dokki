/// The kit at a glance: one bar for each thing a form asks for. A filled
/// place is blue with a tick, an empty one is cream with a plus. A bar
/// fills in front of the user — with a small burst and a sound — when
/// they come back from adding what it was waiting for.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/sounds.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/sparkle.dart';
import '../../l10n/l10n.dart';
import 'kit_copy.dart';
import 'kit_providers.dart';

class KitBars extends ConsumerStatefulWidget {
  const KitBars({
    required this.kit,
    required this.onTap,
    this.height = 132,
    super.key,
  });

  final FormKit kit;
  final ValueChanged<KitSlot> onTap;
  final double height;

  @override
  ConsumerState<KitBars> createState() => _KitBarsState();
}

class _KitBarsState extends ConsumerState<KitBars> {
  /// What the bars show as filled. Lags the kit until the bars can be
  /// seen, so a place filled on another screen fills here on the way back.
  late Set<KitSlot> _shown = widget.kit.items.keys.toSet();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _catchUp();
  }

  @override
  void didUpdateWidget(KitBars old) {
    super.didUpdateWidget(old);
    _catchUp();
  }

  void _catchUp() {
    final now = widget.kit.items.keys.toSet();
    // Under another screen, or in a tab that is not in front.
    if (!TickerMode.valuesOf(context).enabled ||
        (now.length == _shown.length && now.containsAll(_shown))) {
      return;
    }
    final cheers = ref.read(kitCheersProvider);
    final news = [
      for (final slot in now.difference(_shown))
        if (cheers.isNews((slot, widget.kit[slot]!.id))) slot,
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      setState(() => _shown = now);
      if (news.isNotEmpty) {
        unawaited(HapticFeedback.mediumImpact());
        playSound(context, DokkiSound.ready);
      }
    });
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: widget.height,
    child: Row(
      children: [
        for (final (i, slot) in KitSlot.values.indexed) ...[
          if (i > 0) const SizedBox(width: DokkiSpace.xs),
          Expanded(
            child: FadeSlideIn.staggered(
              i,
              offset: const Offset(0, 0.3),
              curve: DokkiSprings.snappy,
              child: _Bar(
                slot: slot,
                filled: _shown.contains(slot),
                height: widget.height,
                onTap: () {
                  unawaited(HapticFeedback.selectionClick());
                  widget.onTap(slot);
                },
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.slot,
    required this.filled,
    required this.height,
    required this.onTap,
  });

  final KitSlot slot;
  final bool filled;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final still = reduceMotion(context);
    final corners = BorderRadius.circular(DokkiRadius.chip);
    return Semantics(
      button: true,
      label: filled
          ? l.kitBarReady(slot.label(l))
          : l.kitBarMissing(slot.label(l)),
      excludeSemantics: true,
      onTap: onTap,
      child: PressScale(
        scale: 0.94,
        child: Sparkle(
          trigger: filled ? slot : null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: ClipRRect(
              borderRadius: corners,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: DokkiColors.cream),
                  // The blue rises from the foot of the bar.
                  AnimatedAlign(
                    duration: still
                        ? Duration.zero
                        : const Duration(milliseconds: 700),
                    curve: DokkiSprings.gentle,
                    alignment: Alignment.bottomCenter,
                    heightFactor: 1,
                    child: AnimatedContainer(
                      duration: still
                          ? Duration.zero
                          : const Duration(milliseconds: 700),
                      curve: DokkiSprings.gentle,
                      height: filled ? height : 0,
                      color: DokkiColors.sky,
                    ),
                  ),
                  Positioned(
                    top: DokkiSpace.sm,
                    left: 0,
                    right: 0,
                    child: AnimatedSwitcher(
                      duration: still ? Duration.zero : DokkiDuration.slow,
                      switchInCurve: DokkiSprings.bouncy,
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        filled ? Icons.check_rounded : Icons.add_rounded,
                        key: ValueKey(filled),
                        size: 22,
                        // Ink on the blue too: white would be the one
                        // thing here that is hard to see.
                        color: DokkiColors.ink,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    top: 34,
                    bottom: DokkiSpace.sm,
                    child: RotatedBox(
                      quarterTurns: 3,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            slot.shortLabel(l),
                            maxLines: 1,
                            style: text.titleSmall?.copyWith(
                              color: DokkiColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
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
