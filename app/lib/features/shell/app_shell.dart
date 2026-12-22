/// The app's frame (2026-12-22): three tabs — Home, People, Files — in a
/// floating bar at the thumb, and Add right beside it. Entries, people's
/// folders, Search and Settings open full-screen above the frame.
///
/// Why three and why here (docs/DESIGN.md, "Navigation"): Android's own
/// guidance is three to five destinations in a bottom bar, and about half
/// of people use a phone with one hand — the bottom of the screen is the
/// part a thumb reaches. The bar floats and blurs what scrolls under it,
/// so the content keeps the whole screen.
library;

import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';
import '../capture_import/capture_flow.dart';

class AppShell extends ConsumerWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Scaffold(
      // The tabs scroll under the floating bar; their own bottom padding
      // (MediaQuery) already counts the bar's height.
      extendBody: true,
      body: shell,
      bottomNavigationBar: _Dock(
        index: shell.currentIndex,
        tabs: [
          (l.tabHome, Icons.home_outlined, Icons.home_rounded),
          (l.tabPeople, Icons.people_outline_rounded, Icons.people_rounded),
          (l.tabFiles, Icons.folder_open_rounded, Icons.folder_rounded),
        ],
        onSelect: (i) {
          unawaited(HapticFeedback.selectionClick());
          final again = i == shell.currentIndex;
          if (again) {
            // The tab in front, tapped again: back to its top.
            ref
                .read(tabRetapProvider.notifier)
                .update((last) => (tab: i, times: last.times + 1));
          }
          shell.goBranch(i, initialLocation: again);
        },
        onAdd: () => addAnything(context),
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

typedef _Tab = (String label, IconData icon, IconData selectedIcon);

/// The floating bar and the Add button, side by side at the thumb.
class _Dock extends StatelessWidget {
  const _Dock({
    required this.index,
    required this.tabs,
    required this.onSelect,
    required this.onAdd,
  });

  final int index;
  final List<_Tab> tabs;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;

  static const height = 68.0;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        DokkiSpace.lg,
        DokkiSpace.sm,
        DokkiSpace.lg,
        DokkiSpace.md + bottom,
      ),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            Expanded(
              child: _TabBar(index: index, tabs: tabs, onSelect: onSelect),
            ),
            const SizedBox(width: DokkiSpace.md),
            _AddButton(onPressed: onAdd),
          ],
        ),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({
    required this.index,
    required this.tabs,
    required this.onSelect,
  });

  final int index;
  final List<_Tab> tabs;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(DokkiRadius.bar);
    final still = reduceMotion(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.45 : 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.surfaceContainer.withValues(alpha: 0.86),
              borderRadius: radius,
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth / tabs.length;
                  return Stack(
                    children: [
                      // The indicator glides to the chosen tab on a spring.
                      AnimatedPositioned(
                        duration: still ? Duration.zero : DokkiDuration.slow,
                        curve: DokkiSprings.snappy,
                        left: width * index,
                        top: 0,
                        bottom: 0,
                        width: width,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(
                              DokkiRadius.bar - 6,
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (final (i, tab) in tabs.indexed)
                            Expanded(
                              child: _TabButton(
                                tab: tab,
                                selected: i == index,
                                onTap: () => onSelect(i),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final _Tab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final color = selected
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;
    final (label, icon, selectedIcon) = tab;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(DokkiRadius.bar - 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.08 : 1,
                duration: DokkiDuration.normal,
                curve: DokkiSprings.bouncy,
                child: Icon(selected ? selectedIcon : icon, color: color),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium?.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Add: the one primary action, always one tap away at the thumb. Opens
/// the camera straight away (Photo, ID or Document is picked there).
class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = context.l10n.homeAdd;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: PressScale(
          scale: 0.9,
          child: SizedBox.square(
            dimension: _Dock.height,
            child: Material(
              color: scheme.primary,
              elevation: 4,
              shadowColor: scheme.primary.withValues(alpha: 0.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(DokkiRadius.fab),
              ),
              child: InkWell(
                onTap: onPressed,
                customBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(DokkiRadius.fab),
                ),
                child: Icon(
                  Icons.add_rounded,
                  size: 32,
                  color: scheme.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
