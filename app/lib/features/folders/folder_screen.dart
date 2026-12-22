/// One person's folder: their face and details at the top, type tabs
/// (Photos, IDs, Signatures, Thumbprints, Documents) over every entry
/// filed under them, and Add, which files the new entry straight into
/// this folder — as the type in view.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/add_pill.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../capture_import/capture_flow.dart';
import '../vault_list/entry_card.dart';
import '../vault_list/type_filter_bar.dart';
import 'person_avatar.dart';
import 'person_sheet.dart';

class FolderScreen extends ConsumerStatefulWidget {
  const FolderScreen({required this.folderId, super.key});

  final FolderId folderId;

  @override
  ConsumerState<FolderScreen> createState() => _FolderScreenState();
}

class _FolderScreenState extends ConsumerState<FolderScreen> {
  final _scroll = ScrollController();

  /// The name moves into the app bar once the header has scrolled away.
  bool _titleShown = false;

  /// The person as last seen, so the screen keeps its face while it
  /// closes after a delete.
  Folder? _last;
  bool _leaving = false;

  /// The type tab in view; `null` is All.
  EntryType? _filter;

  @override
  void initState() {
    super.initState();
    // For Recent on the home screen.
    unawaited(ref.read(appGraphProvider).recents.openedFolder(widget.folderId));
    _scroll.addListener(() {
      final shown = _scroll.hasClients && _scroll.offset > 150;
      if (shown != _titleShown) {
        setState(() => _titleShown = shown);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _edit(Folder folder) async {
    await showPersonSheet(context, existing: folder);
  }

  /// The person goes at once — their items stay in the vault, in no
  /// folder — with Undo; they are removed for real when the snackbar goes.
  void _delete(Folder folder) {
    final l = context.l10n;
    final folders = ref.read(appGraphProvider).folders;
    setState(() => _leaving = true);
    showRemoved(
      messenger: ScaffoldMessenger.of(context),
      l: l,
      removals: ref.read(pendingRemovalsProvider.notifier),
      id: folder.id,
      commit: () => folders.delete(folder.id),
      message: l.folderDeleted(folder.name),
      openSettings: openSettingsFrom(context),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final folders = ref.watch(foldersProvider);
    final entries = ref.watch(entriesProvider(null));
    final found = folders.valueOrNull
        ?.where((f) => f.id == widget.folderId)
        .firstOrNull;
    if (found != null) {
      _last = found;
    }
    final folder = found ?? (_leaving ? _last : null);
    if (folder == null) {
      if (folders.isLoading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.person_off_outlined,
          title: l.folderGoneTitle,
          message: l.folderGoneMessage,
          action: FilledButton.tonal(
            onPressed: () => context.go(Routes.vault),
            child: Text(l.commonBackToVault),
          ),
        ),
      );
    }
    final all = [
      for (final entry in entries.valueOrNull ?? const <VaultEntrySummary>[])
        if (entry.folderId == folder.id) entry,
    ];
    final filter = _filter;
    final mine = filter == null
        ? all
        : [
            for (final entry in all)
              if (entry.type == filter) entry,
          ];
    // Straight to the camera, on the kind of the tab in view.
    void add() => addAnything(context, folderId: folder.id, kind: filter);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final details = personDetails(context, folder);

    return Scaffold(
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverAppBar(
            pinned: true,
            title: AnimatedOpacity(
              duration: DokkiDuration.fast,
              opacity: _titleShown ? 1 : 0,
              child: Text(folder.name),
            ),
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz_rounded),
                enabled: !_leaving,
                onSelected: (value) => switch (value) {
                  'edit' => _edit(folder),
                  'delete' => _delete(folder),
                  _ => null,
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.edit_outlined),
                      title: Text(l.folderEdit),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.person_remove_outlined,
                        color: scheme.error,
                      ),
                      title: Text(
                        l.folderDelete,
                        style: TextStyle(color: scheme.error),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: DokkiSpace.xs),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                DokkiSpace.gutter,
                DokkiSpace.sm,
                DokkiSpace.gutter,
                DokkiSpace.xl,
              ),
              child: Column(
                children: [
                  Hero(
                    tag: personHeroTag(folder.id),
                    child: PersonAvatar(
                      folder: folder,
                      size: 112,
                      fallback: facesFor(all)[folder.id],
                    ),
                  ),
                  const SizedBox(height: DokkiSpace.lg),
                  FadeSlideIn.staggered(
                    1,
                    child: Text(
                      folder.name,
                      textAlign: TextAlign.center,
                      style: text.headlineSmall,
                    ),
                  ),
                  if (details != null) ...[
                    const SizedBox(height: DokkiSpace.xs),
                    FadeSlideIn.staggered(
                      2,
                      child: Text(
                        details,
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: DokkiSpace.md),
                  FadeSlideIn.staggered(
                    3,
                    child: AnimatedSwitcher(
                      duration: DokkiDuration.normal,
                      child: DecoratedBox(
                        key: ValueKey(all.length),
                        decoration: ShapeDecoration(
                          color: scheme.surfaceContainer,
                          shape: const StadiumBorder(),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DokkiSpace.md,
                            vertical: 6,
                          ),
                          child: Text(
                            l.peopleItemCount(all.length),
                            style: text.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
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
          // Every type, always: an empty tab is where that kind of item
          // is added for this person.
          if (all.isNotEmpty)
            SliverToBoxAdapter(
              child: TypeFilterBar(
                types: EntryType.values,
                selected: filter,
                onSelect: (type) => setState(() => _filter = type),
              ),
            ),
          if (mine.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: entries.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filter == null
                  ? EmptyState(
                      icon: Icons.folder_open_rounded,
                      title: l.folderEmptyTitle(folder.name),
                      message: l.folderEmptyMessage,
                      action: FilledButton.icon(
                        onPressed: add,
                        icon: const Icon(Icons.add_rounded),
                        label: Text(l.homeAdd),
                      ),
                    )
                  : EmptyState(
                      key: ValueKey(filter),
                      icon: EntryTypeStyle.of(filter).icon,
                      title: l.homeEmptyFiltered(filter.name),
                      message: EntryTypeStyle.of(filter).hint(l),
                      action: FilledButton.icon(
                        onPressed: add,
                        icon: const Icon(Icons.add_rounded),
                        label: Text(l.homeAdd),
                      ),
                    ),
            )
          else
            SliverPadding(
              // Keyed on the tab so a new one re-runs the tiles' entrance.
              key: ValueKey(filter),
              // Room under the last row for the Add pill, above a
              // three-button navigation bar when there is one.
              padding: EdgeInsets.fromLTRB(
                DokkiSpace.lg,
                DokkiSpace.sm,
                DokkiSpace.lg,
                120 + MediaQuery.paddingOf(context).bottom,
              ),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisSpacing: DokkiSpace.xl,
                  crossAxisSpacing: DokkiSpace.md,
                  childAspectRatio: 0.72,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => EntryCard(
                    key: ValueKey(mine[index].id),
                    summary: mine[index],
                    index: index,
                    onTap: () => context.push(
                      Routes.entry(mine[index].id),
                      extra: folder.id,
                    ),
                  ),
                  childCount: mine.length,
                ),
              ),
            ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: mine.isEmpty
          ? null
          : AddPill(visible: !_leaving, onPressed: add),
    );
  }
}
