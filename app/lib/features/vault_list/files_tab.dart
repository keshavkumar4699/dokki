/// The Files tab (2026-12-22): every item in the vault — whoever's folder
/// it is in — narrowed by kind with one tap, as cards or as a list, newest
/// first or by name. Its search finds files by what they are called, what
/// they are and whose they are.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/item_cover.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../capture_import/capture_flow.dart';
import '../kit/kit_copy.dart';
import '../shell/search_tab.dart';
import 'entry_card.dart';
import 'entry_search.dart';
import 'kind_chips.dart';

/// The kind chip in front on Files. `null` = everything.
final filesFilterProvider = StateProvider<EntryType?>((_) => null);

/// One under the other instead of cards.
final filesAsRowsProvider = StateProvider<bool>((_) => false);

enum FilesOrder { newest, name }

/// Newest first, or A to Z.
final filesOrderProvider = StateProvider<FilesOrder>((_) => FilesOrder.newest);

/// [entries] in [order]: newest first, or A to Z by [nameOf]. Stable:
/// ties keep the order they came in.
List<VaultEntrySummary> orderFiles(
  List<VaultEntrySummary> entries,
  FilesOrder order,
  String Function(VaultEntrySummary) nameOf,
) {
  final rows = [...entries.indexed]
    ..sort((a, b) {
      final by = switch (order) {
        FilesOrder.newest => b.$2.createdAt.compareTo(a.$2.createdAt),
        FilesOrder.name => nameOf(
          a.$2,
        ).toLowerCase().compareTo(nameOf(b.$2).toLowerCase()),
      };
      return by != 0 ? by : a.$1.compareTo(b.$1);
    });
  return [for (final (_, entry) in rows) entry];
}

/// [entries], newest first (ties keep their order).
List<VaultEntrySummary> newestFirst(List<VaultEntrySummary> entries) =>
    orderFiles(entries, FilesOrder.newest, (_) => '');

class FilesTab extends ConsumerWidget {
  const FilesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final filter = ref.watch(filesFilterProvider);
    final order = ref.watch(filesOrderProvider);
    final asRows = ref.watch(filesAsRowsProvider);
    final all = ref.watch(entriesProvider(null));
    final folders = ref.watch(foldersProvider).valueOrNull ?? const <Folder>[];
    final everything = all.valueOrNull ?? const <VaultEntrySummary>[];
    final shown = orderFiles(
      [
        for (final e in everything)
          if (filter == null || e.type == filter) e,
      ],
      order,
      (e) => titleOf(l, e),
    );
    final newest = order == FilesOrder.newest;

    final byId = {for (final f in folders) f.id: f};
    final failure = all is AsyncError && !all.hasValue
        ? SliverToBoxAdapter(
            child: FailureState(
              copy: describeError(l, all.error!),
              onRetry: () => ref.invalidate(entriesStreamProvider),
            ),
          )
        : null;

    return SearchTab(
      route: Routes.files,
      hint: l.searchFiles,
      action: RoundButton(
        icon: newest ? Icons.sort_by_alpha_rounded : Icons.schedule_rounded,
        tooltip: newest ? l.filesSortByName : l.filesSortNewest,
        onPressed: () => ref.read(filesOrderProvider.notifier).state = newest
            ? FilesOrder.name
            : FilesOrder.newest,
      ),
      results: (context, query) => _Answers(
        found: searchEntries(l, query, everything, people: byId),
        people: byId,
        failure: failure,
      ),
      page: (context) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              DokkiSpace.gutter,
              DokkiSpace.sm + MediaQuery.paddingOf(context).top,
              DokkiSpace.gutter,
              0,
            ),
            sliver: SliverList.list(
              children: [
                PageTitle(l.tabFiles),
                const SizedBox(height: DokkiSpace.lg),
                FadeSlideIn(
                  child: _Panel(count: shown.length, asRows: asRows),
                ),
                const SizedBox(height: DokkiSpace.xl),
              ],
            ),
          ),
          ...switch (failure) {
            final failure? => [failure],
            _ when !all.hasValue => [
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(DokkiSpace.xxl),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
            ],
            _ when shown.isEmpty => [
              SliverToBoxAdapter(
                child: _Nothing(filter: filter, vaultEmpty: everything.isEmpty),
              ),
            ],
            _ => [
              EntryGrid(
                // Keyed on the chip, order and layout so a change
                // re-runs the cards' entrance.
                key: ValueKey((filter, order, asRows)),
                entries: shown,
                people: byId,
                asRows: asRows,
              ),
            ],
          },
          // Clear of the bar (the shell's padding counts it).
          SliverToBoxAdapter(
            child: SizedBox(
              height: DokkiSpace.xxl + MediaQuery.paddingOf(context).bottom,
            ),
          ),
        ],
      ),
    );
  }
}

/// The files that answer a search: of every kind, or of the chosen one,
/// which stays in sight and can be changed here.
class _Answers extends ConsumerWidget {
  const _Answers({
    required this.found,
    required this.people,
    required this.failure,
  });

  final List<VaultEntrySummary> found;
  final Map<FolderId, Folder> people;

  /// Why there is nothing to search.
  final Widget? failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final filter = ref.watch(filesFilterProvider);
    final asRows = ref.watch(filesAsRowsProvider);
    final shown = [
      for (final e in found)
        if (filter == null || e.type == filter) e,
    ];
    return SearchResults(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            DokkiSpace.gutter,
            DokkiSpace.sm,
            DokkiSpace.gutter,
            DokkiSpace.lg,
          ),
          sliver: SliverToBoxAdapter(
            child: KindChips(
              selected: filter,
              onSelect: (kind) =>
                  ref.read(filesFilterProvider.notifier).state = kind,
            ),
          ),
        ),
        if (failure case final failure?)
          failure
        else if (shown.isEmpty)
          NothingFound(
            action: found.isEmpty
                ? FilledButton.icon(
                    onPressed: () =>
                        unawaited(addAnything(context, kind: filter)),
                    icon: const Icon(Icons.photo_camera_rounded),
                    label: Text(l.kitScan),
                  )
                // Something does answer: it is of another kind.
                : FilledButton(
                    onPressed: () =>
                        ref.read(filesFilterProvider.notifier).state = null,
                    child: Text(l.kitChooseAll),
                  ),
          )
        else
          EntryGrid(entries: shown, people: people, asRows: asRows),
      ],
    );
  }
}

/// How many there are, cards or list, and the kinds.
class _Panel extends ConsumerWidget {
  const _Panel({required this.count, required this.asRows});

  final int count;
  final bool asRows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    void layout({required bool rows}) =>
        ref.read(filesAsRowsProvider.notifier).state = rows;
    return DokkiPanel(
      tone: PanelTone.haze,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.filesPanelTitle, style: text.titleLarge),
          AnimatedSwitcher(
            duration: DokkiDuration.normal,
            layoutBuilder: (current, previous) => Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [...previous, ?current],
            ),
            child: Text(
              l.peopleItemCount(count),
              key: ValueKey(count),
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: DokkiSpace.lg),
          Row(
            children: [
              Expanded(
                child: ToggleTile(
                  selected: !asRows,
                  onTap: () => layout(rows: false),
                  child: _LayoutLabel(Icons.grid_view_rounded, l.filesGrid),
                ),
              ),
              const SizedBox(width: DokkiSpace.sm),
              Expanded(
                child: ToggleTile(
                  selected: asRows,
                  onTap: () => layout(rows: true),
                  child: _LayoutLabel(Icons.view_list_rounded, l.filesList),
                ),
              ),
            ],
          ),
          const SizedBox(height: DokkiSpace.lg),
          KindChips(
            selected: ref.watch(filesFilterProvider),
            onSelect: (kind) =>
                ref.read(filesFilterProvider.notifier).state = kind,
          ),
        ],
      ),
    );
  }
}

class _LayoutLabel extends StatelessWidget {
  const _LayoutLabel(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, maxLines: 1),
        ),
      ),
      const SizedBox(width: DokkiSpace.sm),
      Icon(icon),
    ],
  );
}

/// Nothing to show — an empty vault, or nothing of the chosen kind — and
/// the camera one tap away on exactly that.
class _Nothing extends StatelessWidget {
  const _Nothing({required this.filter, required this.vaultEmpty});

  final EntryType? filter;
  final bool vaultEmpty;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final kind = filter;
    final (title, message) = kind == null
        ? (l.homeEmptyTitle, l.homeEmptyMessage)
        : (l.homeEmptyFiltered(kind.name), EntryTypeStyle.of(kind).hint(l));
    return FadeSlideIn(
      key: ValueKey((filter, vaultEmpty)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.gutter),
        child: DokkiPanel(
          padding: const EdgeInsets.all(DokkiSpace.xl),
          child: Column(
            children: [
              PopIn(
                child: Transform.rotate(
                  angle: coverTilt,
                  child: SizedBox(
                    width: 84,
                    height: 84 * coverRatio,
                    child: CoverGap(type: kind ?? EntryType.document),
                  ),
                ),
              ),
              const SizedBox(height: DokkiSpace.lg),
              Text(title, style: text.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: DokkiSpace.xs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: DokkiSpace.lg),
              FilledButton.icon(
                onPressed: () => unawaited(addAnything(context, kind: kind)),
                icon: const Icon(Icons.photo_camera_rounded),
                label: Text(l.kitScan),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
