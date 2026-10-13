/// The vault: a filterable grid of entries with a single "Add" action.
///
/// Kept deliberately quiet: the title collapses as the grid scrolls,
/// search opens only when asked for, the type filter lists only the
/// types the vault actually holds, and the one primary action — Add —
/// sits where the thumb is, stepping aside while the user scrolls down.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import 'add_entry_sheet.dart';
import 'entry_card.dart';

/// The active type filter for the grid. `null` = everything.
final vaultFilterProvider = StateProvider<EntryType?>((_) => null);

/// Free-text search over titles; matched client-side on the summary list.
final vaultSearchProvider = StateProvider<String>((_) => '');

class VaultHomeScreen extends ConsumerStatefulWidget {
  const VaultHomeScreen({super.key});

  @override
  ConsumerState<VaultHomeScreen> createState() => _VaultHomeScreenState();
}

class _VaultHomeScreenState extends ConsumerState<VaultHomeScreen> {
  /// The Add pill steps aside while the user scrolls down through the
  /// grid and comes back on the way up, so it never covers the last row.
  bool _addVisible = true;
  bool _searching = false;

  bool _onScroll(UserScrollNotification notification) {
    // Only the vertical grid counts (not the filter row), and hiding only
    // makes sense while there is more below to read: at the end, or in a
    // grid too short to scroll, the pill stays — the grid's bottom padding
    // keeps the last row clear of it.
    if (notification.metrics.axis != Axis.vertical) {
      return false;
    }
    final more = notification.metrics.extentAfter > 0;
    final visible = switch (notification.direction) {
      ScrollDirection.reverse => !more,
      ScrollDirection.forward => true,
      ScrollDirection.idle => _addVisible || !more,
    };
    if (visible != _addVisible) {
      setState(() => _addVisible = visible);
    }
    return false;
  }

  void _toggleSearch() {
    unawaited(HapticFeedback.selectionClick());
    setState(() => _searching = !_searching);
    if (!_searching) {
      ref.read(vaultSearchProvider.notifier).state = '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(vaultFilterProvider);
    final search = ref.watch(vaultSearchProvider).trim().toLowerCase();
    final entries = ref.watch(entriesProvider(filter));
    // The whole vault, for which types exist at all; the filtered list
    // above is what the grid shows.
    final everything = ref.watch(entriesProvider(null)).valueOrNull;
    final present = <EntryType>{
      for (final e in everything ?? const <VaultEntrySummary>[]) e.type,
    };
    final types = [
      for (final type in EntryType.values)
        if (present.contains(type) || type == filter) type,
    ];
    final vaultEmpty = everything?.isEmpty ?? true;
    final l = context.l10n;

    return Scaffold(
      body: NotificationListener<UserScrollNotification>(
        onNotification: _onScroll,
        child: CustomScrollView(
          slivers: [
            SliverAppBar.large(
              title: Text(l.appTitle),
              actions: [
                if (!vaultEmpty)
                  IconButton(
                    onPressed: _toggleSearch,
                    tooltip: _searching ? l.commonClose : l.homeSearchHint,
                    icon: AnimatedSwitcher(
                      duration: DokkiDuration.normal,
                      transitionBuilder: (child, animation) =>
                          RotationTransition(
                            turns: Tween<double>(
                              begin: 0.75,
                              end: 1,
                            ).animate(animation),
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          ),
                      child: Icon(
                        _searching ? Icons.close_rounded : Icons.search_rounded,
                        key: ValueKey(_searching),
                      ),
                    ),
                  ),
                IconButton(
                  onPressed: () => ref.read(sessionProvider).lock(),
                  icon: const Icon(Icons.lock_outline_rounded),
                  tooltip: l.homeLockNow,
                ),
                // Settings sits in the corner, where the hand expects it.
                IconButton(
                  onPressed: () => context.push(Routes.settings),
                  icon: const Icon(Icons.settings_outlined),
                  tooltip: l.homeSettings,
                ),
                const SizedBox(width: DokkiSpace.sm),
              ],
            ),
            SliverToBoxAdapter(
              child: AnimatedSize(
                duration: DokkiDuration.normal,
                curve: DokkiCurves.enter,
                alignment: Alignment.topCenter,
                child: _searching
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(
                          DokkiSpace.lg,
                          0,
                          DokkiSpace.lg,
                          DokkiSpace.md,
                        ),
                        child: FadeSlideIn(
                          offset: const Offset(0, -0.3),
                          duration: DokkiDuration.normal,
                          child: _SearchField(
                            onChanged: (v) =>
                                ref.read(vaultSearchProvider.notifier).state =
                                    v,
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ),
            // One type has nothing to filter; an empty vault has nothing
            // to show. The bar appears once there is a choice to make.
            if (types.length > 1)
              SliverToBoxAdapter(
                child: _TypeFilterBar(types: types, selected: filter),
              ),
            entries.when(
              data: (items) {
                final visible = search.isEmpty
                    ? items
                    : items
                          .where(
                            (e) =>
                                (e.title ?? '').toLowerCase().contains(search),
                          )
                          .toList();
                if (visible.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: items.isEmpty
                        ? EmptyState(
                            key: ValueKey(filter),
                            icon: filter == null
                                ? Icons.inventory_2_outlined
                                : EntryTypeStyle.of(filter).icon,
                            art: filter == null ? const _EmptyVaultArt() : null,
                            title: filter == null
                                ? l.homeEmptyTitle
                                : l.homeEmptyFiltered(filter.name),
                            message: filter == null
                                ? l.homeEmptyMessage
                                : EntryTypeStyle.of(filter).hint(l),
                            action: FilledButton.icon(
                              onPressed: () => showAddEntrySheet(
                                context,
                                preselected: filter,
                              ),
                              icon: const Icon(Icons.add_rounded),
                              label: Text(l.homeAdd),
                            ),
                          )
                        : EmptyState(
                            icon: Icons.search_off_rounded,
                            title: l.homeNoMatches,
                            message: l.homeNoMatchesMessage,
                          ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    DokkiSpace.lg,
                    DokkiSpace.sm,
                    DokkiSpace.lg,
                    120,
                  ),
                  // Keyed on the filter so a new selection re-runs the
                  // tiles' entrance; typing in search does not.
                  key: ValueKey(filter),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          mainAxisSpacing: DokkiSpace.xl,
                          crossAxisSpacing: DokkiSpace.md,
                          childAspectRatio: 0.72,
                        ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => EntryCard(
                        key: ValueKey(visible[index].id),
                        summary: visible[index],
                        index: index,
                        onTap: () =>
                            context.push(Routes.entry(visible[index].id)),
                      ),
                      childCount: visible.length,
                    ),
                  ),
                );
              },
              loading: () => const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: describeError(l, error).title,
                  message: describeError(l, error).detail,
                  action: OutlinedButton(
                    onPressed: () => ref.invalidate(entriesProvider),
                    child: Text(l.commonRetry),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      // The empty state carries its own CTA; two "Add" buttons is noise.
      floatingActionButton: entries.valueOrNull?.isEmpty ?? true
          ? null
          : _AddPill(
              // Typing a search needs the space above the keyboard.
              visible:
                  _addVisible &&
                  // Only the search field's own keyboard: an inset left over
                  // from another screen's field must not hide the pill.
                  !(_searching && MediaQuery.viewInsetsOf(context).bottom > 0),
              onPressed: () => showAddEntrySheet(context, preselected: filter),
            ),
    );
  }
}

/// The one primary action, as a pill at the bottom centre. Slides down
/// out of the way (and stops taking taps) while the grid scrolls down.
class _AddPill extends StatelessWidget {
  const _AddPill({required this.visible, required this.onPressed});

  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 2),
        duration: visible ? DokkiDuration.slow : DokkiDuration.normal,
        curve: visible ? DokkiCurves.spring : DokkiCurves.exit,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: DokkiDuration.normal,
          child: PressScale(
            scale: 0.94,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(DokkiRadius.pill),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: scheme.brightness == Brightness.dark ? 0.5 : 0.18,
                    ),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: FloatingActionButton.extended(
                onPressed: onPressed,
                icon: const Icon(Icons.add_rounded),
                label: Text(context.l10n.homeAdd),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    autofocus: true,
    onChanged: (v) {
      widget.onChanged(v);
      setState(() {});
    },
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      hintText: context.l10n.homeSearchHint,
      prefixIcon: const Icon(Icons.search_rounded),
      suffixIcon: AnimatedSwitcher(
        duration: DokkiDuration.fast,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: _controller.text.isEmpty
            ? const SizedBox.shrink()
            : IconButton(
                key: const ValueKey('clear'),
                onPressed: _clear,
                icon: const Icon(Icons.cancel_rounded, size: 20),
                tooltip: context.l10n.commonClear,
              ),
      ),
    ),
  );
}

/// "All" plus one tab per type the vault holds. The selection is a pill
/// that glides between tabs on a spring, rather than each tab lighting
/// up on its own.
class _TypeFilterBar extends ConsumerStatefulWidget {
  const _TypeFilterBar({required this.types, required this.selected});

  final List<EntryType> types;
  final EntryType? selected;

  @override
  ConsumerState<_TypeFilterBar> createState() => _TypeFilterBarState();
}

class _TypeFilterBarState extends ConsumerState<_TypeFilterBar> {
  final _stack = GlobalKey();
  final Map<EntryType?, GlobalKey> _keys = {};

  /// Where the selected tab is, relative to the row; `null` until the
  /// first layout has been measured.
  Rect? _pill;

  /// The first placement snaps; every later one glides.
  bool _placed = false;

  GlobalKey _keyFor(EntryType? type) => _keys.putIfAbsent(type, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void didUpdateWidget(_TypeFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A language or text-size change re-measures every tab.
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted) {
      return;
    }
    final row = _stack.currentContext?.findRenderObject() as RenderBox?;
    final tab =
        _keyFor(widget.selected).currentContext?.findRenderObject()
            as RenderBox?;
    if (row == null || tab == null || !row.hasSize || !tab.hasSize) {
      return;
    }
    final origin = tab.localToGlobal(Offset.zero, ancestor: row);
    final rect = origin & tab.size;
    if (rect != _pill) {
      setState(() {
        _placed = _pill != null;
        _pill = rect;
      });
    }
  }

  void _select(EntryType? type) {
    unawaited(HapticFeedback.selectionClick());
    ref.read(vaultFilterProvider.notifier).state = type;
    final tab = _keyFor(type).currentContext;
    if (tab != null) {
      unawaited(
        Scrollable.ensureVisible(
          tab,
          alignment: 0.5,
          duration: DokkiDuration.normal,
          curve: DokkiCurves.standard,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pill = _pill;
    final tabs = <(EntryType?, String)>[
      (null, context.l10n.homeFilterAll),
      for (final type in widget.types)
        (type, EntryTypeStyle.of(type).pluralLabel(context.l10n)),
    ];
    return SizedBox(
      height: 56,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: DokkiSpace.lg,
          vertical: DokkiSpace.sm,
        ),
        child: Stack(
          key: _stack,
          children: [
            if (pill != null)
              AnimatedPositioned.fromRect(
                rect: pill,
                duration: _placed ? DokkiDuration.slow : Duration.zero,
                curve: DokkiCurves.spring,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: scheme.primary,
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            Row(
              children: [
                for (final (type, label) in tabs)
                  _FilterTab(
                    key: _keyFor(type),
                    type: type,
                    label: label,
                    // Until the pill is measured, the tab paints its own
                    // fill so the first frame is never blank.
                    selected: widget.selected == type,
                    filled: pill == null && widget.selected == type,
                    onTap: () => _select(
                      widget.selected == type && type != null ? null : type,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.type,
    required this.label,
    required this.selected,
    required this.filled,
    required this.onTap,
    super.key,
  });

  final EntryType? type;
  final String label;
  final bool selected;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: DokkiDuration.normal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: filled ? scheme.primary : Colors.transparent,
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (type != null) ...[
                TweenAnimationBuilder<Color?>(
                  tween: ColorTween(
                    end: selected
                        ? scheme.onPrimary
                        : EntryTypeStyle.of(type!).foregroundOn(scheme),
                  ),
                  duration: DokkiDuration.normal,
                  builder: (context, color, _) => Icon(
                    EntryTypeStyle.of(type!).icon,
                    size: 16,
                    color: color,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              AnimatedDefaultTextStyle(
                duration: DokkiDuration.normal,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge!.copyWith(color: fg),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Three blank cards fanning out of a stack — photo, ID, document — for
/// the empty vault. Plays once; nothing loops while the screen is idle.
class _EmptyVaultArt extends StatelessWidget {
  const _EmptyVaultArt();

  @override
  Widget build(BuildContext context) {
    const cards = [
      (EntryType.photo, -0.16, Offset(-46, 8)),
      (EntryType.document, 0.16, Offset(46, 8)),
      (EntryType.id, 0.0, Offset.zero),
    ];
    final still = reduceMotion(context);
    return SizedBox(
      width: 220,
      height: 132,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final (i, (type, angle, offset)) in cards.indexed)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: still ? 1 : 0, end: 1),
              duration: DokkiDuration.slow + DokkiStagger.step * (i * 3),
              curve: DokkiCurves.spring,
              builder: (context, t, child) => Opacity(
                opacity: t.clamp(0, 1),
                child: Transform.translate(
                  offset: offset * t,
                  child: Transform.rotate(angle: angle * t, child: child),
                ),
              ),
              child: _ArtCard(type: type),
            ),
        ],
      ),
    );
  }
}

class _ArtCard extends StatelessWidget {
  const _ArtCard({required this.type});

  final EntryType type;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    return Container(
      width: 92,
      height: 116,
      padding: const EdgeInsets.all(DokkiSpace.md),
      decoration: BoxDecoration(
        color: dark
            ? scheme.surfaceContainerHigh
            : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(DokkiRadius.tile),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.4 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EntryTypeMark(type, size: 30),
          const Spacer(),
          for (final width in const [56.0, 38.0]) ...[
            Container(
              width: width,
              height: 6,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}
