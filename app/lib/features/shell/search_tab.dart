/// A tab under its search bar (2026-12-28).
///
/// Every tab has the same bar in the same place, and it looks through what
/// the tab holds: papers and people on Home, files on Files, people on
/// People, settings on Settings. The answers take the page's place while
/// the user types; the arrow, Back or the tab itself brings the page back
/// as it was.
///
/// Going down a page the bar makes room; at the first move up it is there
/// again.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/search_query.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../core_ui/widgets/tight_label.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';

/// Bumped when the tab in front is tapped again (see [SearchTab]).
final tabRetapProvider = StateProvider<({int tab, int times})>(
  (_) => (tab: -1, times: 0),
);

/// Whether a tab (its route) is being searched: the keyboard is up, or
/// something is typed. Back ends that first (AppShell) — by setting this
/// to false.
final tabSearchedProvider = StateProvider.family<bool, String>(
  (_, route) => false,
);

/// Whether the tab around a page is the one in front. The others stay
/// built, out of sight.
class TabInFront extends InheritedWidget {
  const TabInFront({required this.inFront, required super.child, super.key});

  final bool inFront;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TabInFront>()?.inFront ?? true;

  @override
  bool updateShouldNotify(TabInFront old) => old.inFront != inFront;
}

class SearchTab extends ConsumerStatefulWidget {
  const SearchTab({
    required this.route,
    required this.hint,
    required this.page,
    required this.results,
    this.action,
    this.controller,
    super.key,
  });

  /// Which of [Routes.tabs] this is.
  final String route;

  /// What the bar finds here: "Search files".
  final String hint;

  /// The tab while nothing is typed. The top padding around it
  /// (MediaQuery) counts the bar.
  final WidgetBuilder page;

  /// What answers the query.
  final Widget Function(BuildContext context, SearchQuery query) results;

  /// The tab's own button, beside the bar.
  final Widget? action;

  /// The page's, where it has one of its own; its primary one otherwise.
  final ScrollController? controller;

  @override
  ConsumerState<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends ConsumerState<SearchTab> {
  final _words = TextEditingController();
  final _focus = FocusNode();
  bool _inFront = true;

  /// The bar is on the page, not above it.
  bool _down = true;

  /// How far the page went since it last turned round.
  double _run = 0;

  bool get _open => _focus.hasFocus || _words.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final inFront = TabInFront.of(context);
    if (inFront && !_inFront) {
      // Coming back to a tab is coming back to its page.
      _words.clear();
      _down = true;
      // Not in the middle of a build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _changed();
        }
      });
    }
    _inFront = inFront;
  }

  @override
  void dispose() {
    _focus.dispose();
    _words.dispose();
    super.dispose();
  }

  /// The words or the focus did: the answers, the magnifier that turns
  /// into the way back, and what Back does next.
  void _changed() {
    setState(() {});
    ref.read(tabSearchedProvider(widget.route).notifier).state = _open;
  }

  void _close() {
    _focus.unfocus();
    _words.clear();
    _changed();
  }

  void _toTop() {
    _close();
    final scroll =
        widget.controller ?? PrimaryScrollController.maybeOf(context);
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
  }

  bool _onScroll(ScrollNotification moved) {
    if (moved is! ScrollUpdateNotification ||
        moved.depth != 0 ||
        moved.metrics.axis != Axis.vertical) {
      return false;
    }
    final by = moved.scrollDelta ?? 0;
    _run = by.sign == _run.sign ? _run + by : by;
    final down =
        moved.metrics.pixels < _Bar.heightOf(context) ||
        // A finger is never quite still.
        (_run.abs() < 16 ? _down : _run < 0);
    if (down != _down) {
      setState(() => _down = down);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(tabRetapProvider, (_, next) {
        if (next.tab == Routes.tabs.indexOf(widget.route)) {
          _toTop();
        }
      })
      ..listen(tabSearchedProvider(widget.route), (_, searched) {
        if (!searched && _open) {
          _close();
        }
      });
    final media = MediaQuery.of(context);
    final query = SearchQuery(_words.text);
    final searching = !query.isEmpty;
    final shown =
        _down ||
        _open ||
        // A screen reader finds what is on the screen.
        media.accessibleNavigation;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          fit: StackFit.expand,
          children: [
            MediaQuery(
              data: media.copyWith(
                padding: media.padding.copyWith(
                  top: media.padding.top + _Bar.heightOf(context),
                ),
              ),
              child: Listener(
                // Whatever is touched next, the keyboard has done its part;
                // and it stays away on the way back here.
                onPointerDown: (_) => _focus.unfocus(),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Offstage(
                      offstage: searching,
                      child: TickerMode(
                        enabled: !searching,
                        child: HeroMode(
                          // The answers may hold the same covers.
                          enabled: !searching,
                          child: ExcludeFocus(
                            excluding: searching,
                            child: NotificationListener<ScrollNotification>(
                              onNotification: _onScroll,
                              child: Builder(builder: widget.page),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (searching)
                      FadeSlideIn(
                        key: const ValueKey('results'),
                        offset: const Offset(0, 0.02),
                        child: Builder(
                          builder: (context) => widget.results(context, query),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: AnimatedSlide(
                offset: Offset(0, shown ? 0 : -1),
                duration: reduceMotion(context)
                    ? Duration.zero
                    : DokkiDuration.normal,
                curve: DokkiCurves.enter,
                child: _Bar(
                  hint: widget.hint,
                  words: _words,
                  focus: _focus,
                  open: _open,
                  onChanged: _changed,
                  onClose: _close,
                  action: widget.action,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The cream field and the tab's own button, and what lies under them
/// fading out towards the clock.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.hint,
    required this.words,
    required this.focus,
    required this.open,
    required this.onChanged,
    required this.onClose,
    required this.action,
  });

  final String hint;
  final TextEditingController words;
  final FocusNode focus;

  /// In use: the magnifier is an arrow back.
  final bool open;
  final VoidCallback onChanged;
  final VoidCallback onClose;
  final Widget? action;

  static const _above = DokkiSpace.sm;
  static const _below = DokkiSpace.md;

  static double _fieldHeight(BuildContext context) =>
      math.max(50, 26 + MediaQuery.textScalerOf(context).scale(24));

  /// Without the status bar.
  static double heightOf(BuildContext context) =>
      _above + _fieldHeight(context) + _below;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final action = this.action;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    DokkiColors.groundTop,
                    DokkiColors.groundTop,
                    DokkiColors.groundTop.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.7, 1],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            DokkiSpace.gutter,
            MediaQuery.paddingOf(context).top + _above,
            // The button's circle stands on the margin, in line with the
            // cards; only its touch area reaches past it.
            DokkiSpace.gutter - (action == null ? 0 : 2),
            _below,
          ),
          child: Row(
            children: [
              Expanded(
                child: CreamZone(
                  borderRadius: BorderRadius.circular(DokkiRadius.button),
                  child: SizedBox(
                    height: _fieldHeight(context),
                    child: Center(
                      child: Builder(builder: (context) => _field(context, l)),
                    ),
                  ),
                ),
              ),
              if (action != null) ...[
                const SizedBox(width: DokkiSpace.sm),
                action,
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _field(BuildContext context, AppLocalizations l) => TextField(
    controller: words,
    focusNode: focus,
    textInputAction: TextInputAction.search,
    // Names of papers and people are nobody else's to learn.
    enableIMEPersonalizedLearning: false,
    onChanged: (_) => onChanged(),
    decoration: InputDecoration(
      // Made smaller where it has to be, but in the middle of its line.
      hint: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [const Text(' '), FieldLabel(hint)],
      ),
      isDense: true,
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      contentPadding: const EdgeInsetsDirectional.only(
        top: DokkiSpace.md,
        bottom: DokkiSpace.md,
        end: DokkiSpace.lg,
      ),
      prefixIcon: AnimatedSwitcher(
        duration: DokkiDuration.fast,
        child: open
            ? IconButton(
                key: const ValueKey('back'),
                tooltip: l.commonBack,
                onPressed: onClose,
                icon: const Icon(Icons.arrow_back_rounded),
              )
            : const Icon(Icons.search_rounded, key: ValueKey('search')),
      ),
      suffixIcon: words.text.isEmpty
          ? null
          : IconButton(
              tooltip: l.commonClear,
              onPressed: () {
                words.clear();
                focus.requestFocus();
                onChanged();
              },
              icon: const Icon(Icons.cancel_rounded, size: 20),
            ),
    ),
  );
}

/// The answers, one below the other, clear of the bar above and the tabs
/// below.
class SearchResults extends StatelessWidget {
  const SearchResults({required this.slivers, super.key});

  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) {
    final around = MediaQuery.paddingOf(context);
    return CustomScrollView(
      // The page keeps the primary one, and its place.
      primary: false,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: around.top)),
        ...slivers,
        SliverToBoxAdapter(
          child: SizedBox(height: DokkiSpace.xxl + around.bottom),
        ),
      ],
    );
  }
}

/// Nothing answers — and what to do about it.
class NothingFound extends StatelessWidget {
  const NothingFound({this.action, super.key});

  final Widget? action;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: DokkiSpace.lg),
      child: EmptyState(
        icon: Icons.search_off_rounded,
        title: context.l10n.homeNoMatches,
        message: context.l10n.homeNoMatchesMessage,
        action: action,
      ),
    ),
  );
}
