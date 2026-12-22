/// The lock, drawn over the app instead of routed to (2026-12-22: "the
/// previous screen on which I was working gets lost").
///
/// The screens underneath stay mounted while the vault is shut — their
/// route stack, scroll positions, half-typed text, an open sheet — but
/// hidden and frozen: not painted, no animations, no taps, no focus,
/// nothing read out by TalkBack. Decrypted previews let go of their
/// pixels (`ThumbnailImage`), and `AppLifecycle` empties the image cache.
/// When the vault opens again the lock fades away over the same screen.
///
/// Before a vault has opened in this process there is nothing to keep,
/// and the screens are not built at all: they would need a graph that
/// does not exist yet. Without a vault the onboarding route runs as is.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import 'opening_screen.dart';
import 'unlock_screen.dart';

class LockGate extends ConsumerStatefulWidget {
  const LockGate({required this.child, super.key});

  /// The app's own screens (the router).
  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate> {
  /// Whether a vault has opened in this process, so the screens exist.
  bool _opened = false;

  @override
  Widget build(BuildContext context) {
    ref.watch(lockStateProvider);
    final session = ref.watch(sessionProvider);
    final open = ref.watch(vaultOpenProvider);
    if (open) {
      _opened = true;
    }
    if (!session.hasVault) {
      return widget.child;
    }
    final locked = !open;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_opened) _Frozen(frozen: locked, child: widget.child),
        AnimatedSwitcher(
          // The lock covers at once; it fades away only on the way out,
          // over the screen that was kept for it.
          duration: Duration.zero,
          reverseDuration: reduceMotion(context)
              ? Duration.zero
              : DokkiDuration.normal,
          child: locked
              ? const _Gate(key: ValueKey('gate'))
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// The kept screens while the lock is up: laid out (so their state and
/// scroll positions stay as they were) but never painted or reachable.
class _Frozen extends StatelessWidget {
  const _Frozen({required this.frozen, required this.child});

  final bool frozen;
  final Widget child;

  @override
  Widget build(BuildContext context) => Offstage(
    offstage: frozen,
    child: TickerMode(
      enabled: !frozen,
      child: ExcludeFocus(
        excluding: frozen,
        child: ExcludeSemantics(
          excluding: frozen,
          child: IgnorePointer(ignoring: frozen, child: child),
        ),
      ),
    ),
  );
}

/// The lock's own messenger and navigator: the kept screens keep theirs,
/// and nothing shown there (a snack bar, a sheet) shows up here.
class _Gate extends StatelessWidget {
  const _Gate({super.key});

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
    child: Navigator(
      onGenerateRoute: (_) => PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const _GateScreens(),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    ),
  );
}

/// Unlock while the keys are shut; opening the database once they are.
class _GateScreens extends ConsumerWidget {
  const _GateScreens();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlocked = ref.watch(isUnlockedProvider);
    return AnimatedSwitcher(
      duration: reduceMotion(context) ? Duration.zero : DokkiDuration.normal,
      switchInCurve: DokkiCurves.enter,
      switchOutCurve: DokkiCurves.exit,
      child: unlocked
          ? const OpeningScreen(key: ValueKey('opening'))
          : const UnlockScreen(key: ValueKey('unlock')),
    );
  }
}
