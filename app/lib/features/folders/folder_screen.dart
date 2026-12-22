/// One person's page (2026-12-22): their face and name on cream, then
/// their own form kit — what is ready, what is missing, all of it into
/// Downloads at once — and everything filed under them, the first of it
/// in view without scrolling. Whatever is added here is filed here.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/theme.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/action_dock.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/item_cover.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../capture_import/capture_flow.dart';
import '../kit/kit_progress_card.dart';
import '../kit/kit_providers.dart';
import '../vault_list/entry_card.dart';
import '../vault_list/kind_chips.dart';
import 'person_avatar.dart';
import 'person_card.dart';
import 'person_sheet.dart';

class FolderScreen extends ConsumerStatefulWidget {
  const FolderScreen({required this.folderId, super.key});

  final FolderId folderId;

  @override
  ConsumerState<FolderScreen> createState() => _FolderScreenState();
}

class _FolderScreenState extends ConsumerState<FolderScreen> {
  /// The person as last seen, so the screen keeps its face while it
  /// closes after a delete.
  Folder? _last;
  bool _leaving = false;

  /// The kind in view; `null` is All.
  EntryType? _filter;

  @override
  void initState() {
    super.initState();
    // For what was used last on Home.
    unawaited(ref.read(appGraphProvider).recents.openedFolder(widget.folderId));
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
        return const Scaffold(
          body: DokkiGround(child: Center(child: CircularProgressIndicator())),
        );
      }
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(),
        body: DokkiGround(
          child: EmptyState(
            icon: Icons.person_off_outlined,
            title: l.folderGoneTitle,
            message: l.folderGoneMessage,
            action: FilledButton(
              onPressed: () => context.go(Routes.vault),
              child: Text(l.commonBackToVault),
            ),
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
    // Straight to the camera, on the kind in view.
    void add() =>
        unawaited(addAnything(context, folderId: folder.id, kind: filter));
    final kit = ref.watch(personKitProvider(folder.id));
    const gutter = EdgeInsets.symmetric(horizontal: DokkiSpace.gutter);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The status bar sits on cream.
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        extendBody: true,
        body: DokkiGround(
          child: Builder(
            builder: (context) => CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _Top(
                    folder: folder,
                    face: facesFor(all)[folder.id],
                    items: all.length,
                    leaving: _leaving,
                    onEdit: () =>
                        unawaited(showPersonSheet(context, existing: folder)),
                    onDelete: () => _delete(folder),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: gutter.copyWith(top: DokkiSpace.lg),
                    child: FadeSlideIn.staggered(
                      2,
                      child: KitProgressCard(
                        kit: kit,
                        folderId: folder.id,
                        onReady: (slot) => unawaited(
                          context.push(
                            Routes.entry(kit[slot]!.id),
                            extra: folder.id,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Every kind, always: an empty one is where that kind of
                // item is added for this person.
                if (all.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: gutter.copyWith(
                        top: DokkiSpace.xl,
                        bottom: DokkiSpace.xl,
                      ),
                      child: FadeSlideIn.staggered(
                        3,
                        child: KindChips(
                          selected: filter,
                          onSelect: (kind) => setState(() => _filter = kind),
                        ),
                      ),
                    ),
                  ),
                if (mine.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: gutter.copyWith(top: DokkiSpace.xl),
                      child: entries.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : _Nothing(
                              key: ValueKey(filter),
                              name: folder.name,
                              filter: filter,
                              onAdd: add,
                            ),
                    ),
                  )
                else
                  EntryGrid(
                    // Keyed on the kind so a new one re-runs the entrance.
                    key: ValueKey(filter),
                    entries: mine,
                    fromFolder: folder.id,
                  ),
                // Clear of the dock (the scaffold's padding counts it).
                SliverToBoxAdapter(
                  child: SizedBox(
                    height:
                        DokkiSpace.xxl + MediaQuery.paddingOf(context).bottom,
                  ),
                ),
              ],
            ),
          ),
        ),
        // With nothing here yet, the button is in the middle of the page.
        bottomNavigationBar: mine.isEmpty
            ? null
            : ActionDock(
                children: [
                  Expanded(
                    child: PressScale(
                      child: FilledButton.icon(
                        onPressed: _leaving ? null : add,
                        icon: const Icon(Icons.photo_camera_rounded),
                        label: Text(
                          l.folderAddFor(
                            folder.name.trim().split(RegExp(r'\s+')).first,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// The cream part: back, edit and remove, the face with the name beside
/// it, how they relate, and how much is filed here. Low, so that what is
/// filed here shows on the first screen.
class _Top extends StatelessWidget {
  const _Top({
    required this.folder,
    required this.face,
    required this.items,
    required this.leaving,
    required this.onEdit,
    required this.onDelete,
  });

  final Folder folder;
  final VersionId? face;
  final int items;
  final bool leaving;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  static const _face = Size(92, 110);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final details = personDetails(context, folder);
    const quiet = Color(0xFF5E595F);
    return CreamZone(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(DokkiRadius.bar),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          DokkiSpace.md,
          MediaQuery.paddingOf(context).top + DokkiSpace.sm,
          DokkiSpace.md,
          DokkiSpace.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CreamBar(
              backLabel: l.commonBack,
              onBack: () =>
                  context.canPop() ? context.pop() : context.go(Routes.people),
              actions: [
                RoundButton(
                  icon: Icons.edit_rounded,
                  tooltip: l.folderEdit,
                  size: 38,
                  outlined: true,
                  onPressed: leaving ? null : onEdit,
                ),
                RoundButton(
                  icon: Icons.person_remove_rounded,
                  tooltip: l.folderDelete,
                  size: 38,
                  outlined: true,
                  color: DokkiTheme.cream().colorScheme.error,
                  onPressed: leaving ? null : onDelete,
                ),
              ],
            ),
            const SizedBox(height: DokkiSpace.md),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DokkiSpace.gutter - DokkiSpace.md,
              ),
              child: Row(
                children: [
                  SizedBox.fromSize(
                    size: _face,
                    child: CoverHero(
                      tag: personHeroTag(folder.id),
                      child: PersonCover(
                        folder: folder,
                        fallback: face,
                        radius: DokkiRadius.tile,
                      ),
                    ),
                  ),
                  const SizedBox(width: DokkiSpace.xl),
                  Expanded(
                    child: FadeSlideIn.staggered(
                      1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            folder.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.headlineSmall?.copyWith(
                              color: DokkiColors.ink,
                            ),
                          ),
                          if (details != null)
                            Text(
                              details,
                              style: text.bodyMedium?.copyWith(color: quiet),
                            ),
                          const SizedBox(height: DokkiSpace.sm),
                          Row(
                            children: [
                              const Icon(
                                Icons.auto_awesome_motion_rounded,
                                size: 16,
                                color: DokkiColors.ink,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  l.peopleItemCount(items),
                                  style: text.titleSmall?.copyWith(
                                    color: DokkiColors.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nothing here yet — for this person, or of the kind in view — with the
/// camera one tap away on exactly that.
class _Nothing extends StatelessWidget {
  const _Nothing({
    required this.name,
    required this.filter,
    required this.onAdd,
    super.key,
  });

  final String name;
  final EntryType? filter;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final kind = filter;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return FadeSlideIn(
      child: Column(
        children: [
          Text(
            kind == null
                ? l.folderEmptyTitle(name)
                : l.homeEmptyFiltered(kind.name),
            textAlign: TextAlign.center,
            style: text.titleMedium,
          ),
          const SizedBox(height: DokkiSpace.xs),
          Text(
            kind == null
                ? l.folderEmptyMessage
                : EntryTypeStyle.of(kind).hint(l),
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: DokkiSpace.lg),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.photo_camera_rounded),
            label: Text(l.kitScan),
          ),
        ],
      ),
    );
  }
}
