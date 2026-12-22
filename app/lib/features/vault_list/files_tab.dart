/// The Files tab (2026-12-22): every item in the vault — whoever's folder
/// it is in — newest first or by name, narrowed by kind with one tap.
/// Search sits in the corner; a person's face on a cover says whose it is.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../shell/app_shell.dart' show TabTop;
import 'entry_card.dart';
import 'type_filter_bar.dart';

/// The kind chip in front on Files. `null` = everything.
final filesFilterProvider = StateProvider<EntryType?>((_) => null);

enum FilesOrder { newest, name }

/// Newest first, or A to Z.
final filesOrderProvider = StateProvider<FilesOrder>((_) => FilesOrder.newest);

/// [entries] in [order]: newest first, or A to Z by [titleOf]. Stable:
/// ties keep the order they came in.
List<VaultEntrySummary> orderFiles(
  List<VaultEntrySummary> entries,
  FilesOrder order,
  String Function(VaultEntrySummary) titleOf,
) {
  final rows = [...entries.indexed]
    ..sort((a, b) {
      final by = switch (order) {
        FilesOrder.newest => b.$2.createdAt.compareTo(a.$2.createdAt),
        FilesOrder.name => titleOf(
          a.$2,
        ).toLowerCase().compareTo(titleOf(b.$2).toLowerCase()),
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
    final all = ref.watch(entriesProvider(null));
    final folders = ref.watch(foldersProvider).valueOrNull ?? const <Folder>[];
    final people = {for (final f in folders) f.id: f};
    final everything = all.valueOrNull ?? const <VaultEntrySummary>[];
    final present = {for (final e in everything) e.type};
    final types = [
      for (final type in EntryType.values)
        if (present.contains(type) || type == filter) type,
    ];
    String titleOf(VaultEntrySummary e) =>
        e.title?.isNotEmpty ?? false ? e.title! : l.entryUntitled(e.type.name);
    final shown = orderFiles(
      [
        for (final e in everything)
          if (filter == null || e.type == filter) e,
      ],
      order,
      titleOf,
    );

    return TabTop(
      index: 2,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar.large(
              title: Text(l.tabFiles),
              actions: [
                IconButton(
                  tooltip: order == FilesOrder.newest
                      ? l.filesSortByName
                      : l.filesSortNewest,
                  onPressed: () => ref.read(filesOrderProvider.notifier).state =
                      order == FilesOrder.newest
                      ? FilesOrder.name
                      : FilesOrder.newest,
                  icon: AnimatedSwitcher(
                    duration: DokkiDuration.fast,
                    child: Icon(
                      order == FilesOrder.newest
                          ? Icons.sort_by_alpha_rounded
                          : Icons.schedule_rounded,
                      key: ValueKey(order),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l.homeSearchHint,
                  onPressed: () => context.push(Routes.search),
                  icon: const Icon(Icons.search_rounded),
                ),
                const SizedBox(width: DokkiSpace.sm),
              ],
            ),
            // One kind has nothing to narrow.
            if (types.length > 1)
              SliverToBoxAdapter(
                child: TypeFilterBar(
                  types: types,
                  selected: filter,
                  onSelect: (type) =>
                      ref.read(filesFilterProvider.notifier).state = type,
                ),
              ),
            ...switch (all) {
              AsyncError(:final error) => [
                SliverToBoxAdapter(
                  child: FailureState(
                    copy: describeError(l, error),
                    onRetry: () => ref.invalidate(entriesStreamProvider),
                  ),
                ),
              ],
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
                  child: _Nothing(
                    filter: filter,
                    vaultEmpty: everything.isEmpty,
                  ),
                ),
              ],
              _ => [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    DokkiSpace.lg,
                    DokkiSpace.md,
                    DokkiSpace.lg,
                    0,
                  ),
                  // Keyed on the chip and order so a change re-runs the
                  // tiles' entrance.
                  key: ValueKey((filter, order)),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 200,
                          mainAxisSpacing: DokkiSpace.xl,
                          crossAxisSpacing: DokkiSpace.md,
                          childAspectRatio: 0.72,
                        ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => EntryCard(
                        key: ValueKey(shown[index].id),
                        summary: shown[index],
                        index: index,
                        person: people[shown[index].folderId],
                        onTap: () =>
                            context.push(Routes.entry(shown[index].id)),
                      ),
                      childCount: shown.length,
                    ),
                  ),
                ),
              ],
            },
            // Clear of the floating tab bar (the shell's padding counts it).
            SliverToBoxAdapter(
              child: SizedBox(
                height: DokkiSpace.xl + MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nothing to show: an empty vault, or nothing of the chosen kind.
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
    final (icon, title, message) = kind == null || vaultEmpty
        ? (Icons.inventory_2_outlined, l.homeEmptyTitle, l.homeEmptyMessage)
        : (
            EntryTypeStyle.of(kind).icon,
            l.homeEmptyFiltered(kind.name),
            EntryTypeStyle.of(kind).hint(l),
          );
    return FadeSlideIn(
      key: ValueKey((filter, vaultEmpty)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          DokkiSpace.lg,
          DokkiSpace.md,
          DokkiSpace.lg,
          0,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(DokkiRadius.card),
          ),
          child: Padding(
            padding: const EdgeInsets.all(DokkiSpace.xl),
            child: Column(
              children: [
                Icon(icon, size: 36, color: scheme.onSurfaceVariant),
                const SizedBox(height: DokkiSpace.md),
                Text(
                  title,
                  style: text.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: DokkiSpace.xs),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
