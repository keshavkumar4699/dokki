/// The app's frame (2026-12-22): three tabs — Home, Files, People — with
/// Search and the big round Add between them on one bar at the thumb
/// ([DokkiBar]). Entries, people's folders, Search and Settings open
/// full-screen above the frame.
///
/// Why three and why here (docs/DESIGN.md, "Navigation"): Android's own
/// guidance is three to five destinations in a bottom bar, and about half
/// of people use a phone with one hand — the bottom of the screen is the
/// part a thumb reaches.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../capture_import/capture_flow.dart';
import 'dokki_bar.dart';

class AppShell extends ConsumerWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    BarItem tab(String route, String label, IconData icon) {
      final index = Routes.tabs.indexOf(route);
      final again = index == shell.currentIndex;
      return BarItem(
        label: label,
        icon: icon,
        selected: again,
        onTap: () {
          if (again) {
            // The tab in front, tapped again: back to its top.
            ref
                .read(tabRetapProvider.notifier)
                .update((last) => (tab: index, times: last.times + 1));
          }
          shell.goBranch(index, initialLocation: again);
        },
      );
    }

    return Scaffold(
      // The tabs scroll under the bar's rounded corners; their own bottom
      // padding (MediaQuery) already counts its height.
      extendBody: true,
      body: DokkiGround(child: shell),
      bottomNavigationBar: DokkiBar(
        start: [
          tab(Routes.vault, l.tabHome, Icons.home_rounded),
          tab(Routes.files, l.tabFiles, Icons.auto_awesome_motion_rounded),
        ],
        end: [
          BarItem(
            label: l.homeSearch,
            icon: Icons.search_rounded,
            onTap: () => unawaited(context.push(Routes.search)),
          ),
          tab(Routes.people, l.tabPeople, Icons.person_rounded),
        ],
        addLabel: l.homeAdd,
        onAdd: () => unawaited(addAnything(context)),
      ),
    );
  }
}

/// Bumped when the tab in front is tapped again (see [TabTop]).
final tabRetapProvider = StateProvider<({int tab, int times})>(
  (_) => (tab: -1, times: 0),
);

/// Tab [index]'s page: tapping its tab while it is in front scrolls it
/// back to the top — [controller], or the page's primary one.
class TabTop extends ConsumerWidget {
  const TabTop({
    required this.index,
    required this.child,
    this.controller,
    super.key,
  });

  final int index;
  final ScrollController? controller;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(tabRetapProvider, (_, next) {
      if (next.tab != index) {
        return;
      }
      final scroll = controller ?? PrimaryScrollController.maybeOf(context);
      if (scroll == null || !scroll.hasClients || scroll.offset == 0) {
        return;
      }
      if (reduceMotion(context)) {
        scroll.jumpTo(0);
      } else {
        unawaited(
          scroll.animateTo(
            0,
            duration: DokkiDuration.slow,
            curve: DokkiCurves.enter,
          ),
        );
      }
    });
    return child;
  }
}

/// The tabs' navigators, one in front. The others stay built (their
/// stacks and scroll positions are kept) but offstage, frozen and out of
/// reach. Switching is Material's fade-through: the old tab fades out
/// quickly, then the new one fades in as it settles from a touch smaller.
class ShellBranches extends StatelessWidget {
  const ShellBranches({required this.index, required this.children, super.key});

  final int index;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final still = reduceMotion(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final (i, child) in children.indexed)
          _Branch(active: i == index, still: still, child: child),
      ],
    );
  }
}

class _Branch extends StatefulWidget {
  const _Branch({
    required this.active,
    required this.still,
    required this.child,
  });

  final bool active;
  final bool still;
  final Widget child;

  @override
  State<_Branch> createState() => _BranchState();
}

class _BranchState extends State<_Branch> with SingleTickerProviderStateMixin {
  late final _shown = AnimationController(
    vsync: this,
    duration: DokkiDuration.normal,
    value: widget.active ? 1 : 0,
  );

  // Out in the first third of the switch; in over the rest of it.
  late final _opacity = CurvedAnimation(
    parent: _shown,
    curve: const Interval(0.35, 1, curve: Curves.easeOutCubic),
    reverseCurve: const Interval(0.65, 1, curve: Curves.easeInCubic),
  );
  late final _scale = Tween<double>(begin: 0.96, end: 1).animate(
    CurvedAnimation(
      parent: _shown,
      curve: const Interval(0.35, 1, curve: DokkiCurves.enter),
    ),
  );

  @override
  void didUpdateWidget(_Branch old) {
    super.didUpdateWidget(old);
    if (widget.active == old.active) {
      return;
    }
    if (widget.still) {
      _shown.value = widget.active ? 1 : 0;
    } else if (widget.active) {
      unawaited(_shown.forward());
    } else {
      unawaited(_shown.reverse());
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.active;
    return AnimatedBuilder(
      animation: _shown,
      builder: (context, child) => Offstage(
        // Gone once faded out: not painted, not found, not hit.
        offstage: !active && _shown.isDismissed,
        child: child,
      ),
      child: FadeTransition(
        opacity: _opacity,
        child: ScaleTransition(
          scale: _scale,
          child: TickerMode(
            enabled: active,
            // Covers fly from the tab in front only: the hidden tabs show
            // some of the same items.
            child: HeroMode(
              enabled: active,
              child: ExcludeFocus(
                excluding: !active,
                child: ExcludeSemantics(
                  excluding: !active,
                  child: IgnorePointer(ignoring: !active, child: widget.child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
