/// Home (2026-12-22): everything a form asks for, one tap away.
///
/// On top, the search for papers and people alike, and Lock.
///
/// People open dokki in the middle of filling a form, so the first thing
/// on it is the form kit — photo, signature, thumb impression, ID,
/// marksheets, certificate — each already in the size forms want, with
/// Download and Share right on the card. Below it: the tools for what else
/// a form may ask, the people whose papers are here, whether everything is
/// backed up, how complete the kit is, and what was used last.
///
/// The kit is the welcome as well: in a new vault its cards are empty
/// places, each one tap from the camera.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/backup_copy.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/search_query.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../core_ui/widgets/tight_label.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../capture_import/capture_flow.dart';
import '../copies/copy_tools_card.dart';
import '../folders/own_face.dart';
import '../folders/person_avatar.dart';
import '../folders/person_card.dart';
import '../folders/person_sheet.dart';
import '../kit/kit_carousel.dart';
import '../kit/kit_progress_card.dart';
import '../kit/kit_providers.dart';
import '../settings/backup_actions.dart';
import '../shell/search_tab.dart';
import '../vault_list/entry_card.dart';
import '../vault_list/entry_search.dart';
import '../vault_list/files_tab.dart' show filesFilterProvider, newestFirst;

/// How many items Home shows before "All files".
const homeRecentShown = 6;

/// What was used last: the items this phone opened lately, then the
/// newest ones, without repeats.
List<VaultEntrySummary> recentFiles(
  List<RecentVisit> visits,
  List<VaultEntrySummary> entries, {
  int limit = homeRecentShown,
}) {
  final byId = {for (final e in entries) e.id: e};
  final out = <EntryId, VaultEntrySummary>{};
  for (final visit in visits) {
    // A visit to a person's page is not an item.
    if (visit.kind == RecentKind.entry && out.length < limit) {
      if (byId[visit.id] case final entry?) {
        out[entry.id] = entry;
      }
    }
  }
  for (final entry in newestFirst(entries)) {
    if (out.length >= limit) {
      break;
    }
    out[entry.id] = entry;
  }
  return out.values.toList();
}

class HomeTab extends ConsumerStatefulWidget {
  const HomeTab({super.key});

  @override
  ConsumerState<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<HomeTab> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Brings the card for [slot] to the front, back at the top.
  void _showSlot(KitSlot slot) {
    ref.read(kitFrontProvider.notifier).state = slot;
    if (_scroll.hasClients && _scroll.offset > 0) {
      if (reduceMotion(context)) {
        _scroll.jumpTo(0);
      } else {
        unawaited(
          _scroll.animateTo(
            0,
            duration: DokkiDuration.page,
            curve: DokkiCurves.enter,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final everything = ref.watch(entriesProvider(null));
    final entries = everything.valueOrNull ?? const <VaultEntrySummary>[];
    final folders = ref.watch(foldersProvider).valueOrNull ?? const <Folder>[];
    final visits =
        ref.watch(recentsProvider).valueOrNull ?? const <RecentVisit>[];
    final kit = ref.watch(kitProvider(null));
    final recent = recentFiles(visits, entries);
    // A list that could not be read is said so, never shown as an empty
    // vault (which would invite adding everything again).
    final failure = everything is AsyncError && !everything.hasValue
        ? SliverToBoxAdapter(
            child: FailureState(
              copy: describeError(l, everything.error!),
              onRetry: () => ref.invalidate(entriesStreamProvider),
            ),
          )
        : null;

    Widget row(int i, Widget child, {double top = DokkiSpace.lg}) =>
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              DokkiSpace.gutter,
              top,
              DokkiSpace.gutter,
              0,
            ),
            child: FadeSlideIn.staggered(i, child: child),
          ),
        );

    return SearchTab(
      route: Routes.vault,
      hint: l.searchHome,
      controller: _scroll,
      action: RoundButton(
        icon: Icons.lock_rounded,
        tooltip: l.homeLockNow,
        // Not see-through: the page goes by under it.
        fill: DokkiColors.groundTop,
        color: DokkiColors.cream,
        outlined: true,
        onPressed: () => unawaited(ref.read(sessionProvider).lock()),
      ),
      results: (context, query) => _Answers(
        query: query,
        entries: entries,
        folders: folders,
        failure: failure,
      ),
      page: (context) => CustomScrollView(
        controller: _scroll,
        slivers: [
          row(
            0,
            const _Greeting(),
            top: DokkiSpace.sm + MediaQuery.paddingOf(context).top,
          ),
          row(1, const _Shortcuts(), top: DokkiSpace.xl),
          if (failure != null)
            failure
          else ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: DokkiSpace.lg),
                child: FadeSlideIn.staggered(2, child: KitCarousel(kit: kit)),
              ),
            ),
            row(3, const CopyToolsCard(), top: DokkiSpace.xl),
            row(4, _PeopleRow(folders: folders), top: DokkiSpace.xl),
            row(5, _BackupCard(items: entries.length)),
            row(6, KitProgressCard(kit: kit, onReady: _showSlot)),
            if (recent.isNotEmpty) ...[
              row(
                7,
                _Heading(
                  title: l.homeRecent,
                  action: l.homeAllFiles,
                  onAction: () {
                    ref.read(filesFilterProvider.notifier).state = null;
                    context.go(Routes.files);
                  },
                ),
                top: DokkiSpace.xl,
              ),
              const SliverToBoxAdapter(child: SizedBox(height: DokkiSpace.lg)),
              EntryGrid(
                entries: recent,
                people: {for (final f in folders) f.id: f},
                // The card in front of the kit flies; the same item
                // must not fly from here too.
                flying: false,
              ),
            ],
          ],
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

/// The people and the papers that answer a search on Home.
class _Answers extends ConsumerWidget {
  const _Answers({
    required this.query,
    required this.entries,
    required this.folders,
    required this.failure,
  });

  final SearchQuery query;
  final List<VaultEntrySummary> entries;
  final List<Folder> folders;

  /// Why [entries] could not be read.
  final Widget? failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final byId = {for (final f in folders) f.id: f};
    final people = searchPeople(query, folders);
    final items = searchEntries(l, query, newestFirst(entries), people: byId);
    return SearchResults(
      slivers: [
        if (people.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: SectionTitle(l.peopleTitle, note: '${people.length}'),
          ),
          PeopleGrid(
            folders: people,
            faces: ref.watch(facesProvider),
            showAdd: false,
          ),
        ],
        if (items.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: SectionTitle(l.searchItems, note: '${items.length}'),
          ),
          EntryGrid(entries: items, people: byId),
        ],
        if (failure case final failure?)
          failure
        else if (people.isEmpty && items.isEmpty)
          NothingFound(
            // Not a dead end: add it now.
            action: FilledButton.icon(
              onPressed: () => unawaited(addAnything(context)),
              icon: const Icon(Icons.photo_camera_rounded),
              label: Text(l.kitScan),
            ),
          ),
      ],
    );
  }
}

/// Who it is, and the question dokki answers.
class _Greeting extends ConsumerWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // The graph this page was built with — kept, unchanged, while the
    // page waits under the lock (LockGate).
    final hour = ref.watch(appGraphProvider).context.now().toLocal().hour;
    final part = hour < 12
        ? 'morning'
        : hour < 17
        ? 'afternoon'
        : 'evening';
    final me = ref.watch(ownFolderProvider);
    final name = me == null ? null : firstNameOf(me);
    return Row(
      children: [
        const _Me(),
        const SizedBox(width: DokkiSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  name == null ? l.homeGreeting(part) : l.homeHello(name),
                  maxLines: 1,
                  style: text.headlineSmall,
                ),
              ),
              Text(
                l.homeQuestion,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The user's own face, and the way to their own page.
class _Me extends ConsumerWidget {
  const _Me();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void open() => openOwnPage(context, ref);
    return Semantics(
      button: true,
      label: context.l10n.homeMe,
      excludeSemantics: true,
      onTap: open,
      child: PressScale(
        scale: 0.92,
        child: GestureDetector(onTap: open, child: const OwnFace()),
      ),
    );
  }
}

/// Photos, IDs, Documents: straight to that kind in Files.
class _Shortcuts extends ConsumerWidget {
  const _Shortcuts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    const kinds = [EntryType.photo, EntryType.id, EntryType.document];
    // On a narrow phone or with large text, the words matter more.
    final each =
        (MediaQuery.sizeOf(context).width -
            2 * DokkiSpace.gutter -
            2 * DokkiSpace.sm) /
        kinds.length;
    final roomy = each / MediaQuery.textScalerOf(context).scale(1) >= 96;
    return Row(
      children: [
        for (final (i, kind) in kinds.indexed) ...[
          if (i > 0) const SizedBox(width: DokkiSpace.sm),
          Expanded(
            child: CreamPill(
              label: EntryTypeStyle.of(kind).pluralLabel(l),
              icon: EntryTypeStyle.of(kind).icon,
              showIcon: roomy,
              onPressed: () {
                ref.read(filesFilterProvider.notifier).state = kind;
                context.go(Routes.files);
              },
            ),
          ),
        ],
      ],
    );
  }
}

/// "3 people", and their faces; a face opens that person.
class _PeopleRow extends ConsumerWidget {
  const _PeopleRow({required this.folders});

  final List<Folder> folders;

  static const _shown = 4;
  static const _face = 42.0;
  static const _step = 28.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final faces = ref.watch(facesProvider);
    final shown = folders.take(_shown).toList();
    void open() => folders.isEmpty
        ? unawaited(showPersonSheet(context))
        : context.go(Routes.people);
    return DokkiPanel(
      tone: PanelTone.mist,
      radius: DokkiRadius.bar,
      padding: const EdgeInsets.fromLTRB(DokkiSpace.xl, 9, DokkiSpace.md, 9),
      onTap: open,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 46),
        child: Row(
          children: [
            Expanded(
              child: Text(
                folders.isEmpty
                    ? l.homeAddFamily
                    : l.homeStatusPeople(folders.length),
                maxLines: largeText(MediaQuery.textScalerOf(context)) ? 4 : 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall?.copyWith(
                  fontSize: 16,
                  color: PanelTone.mist.on,
                ),
              ),
            ),
            if (folders.isEmpty)
              const Padding(
                padding: EdgeInsets.only(right: DokkiSpace.sm),
                child: Icon(Icons.group_add_rounded),
              )
            else
              SizedBox(
                width: _face + _step * (shown.length - 1),
                height: 46,
                child: Stack(
                  children: [
                    for (final (i, folder) in shown.indexed)
                      Positioned(
                        left: _step * i,
                        top: (46 - _face) / 2,
                        child: Semantics(
                          button: true,
                          label: folder.name,
                          excludeSemantics: true,
                          child: PressScale(
                            scale: 0.86,
                            child: GestureDetector(
                              onTap: () =>
                                  context.push(Routes.folder(folder.id)),
                              child: PersonAvatar(
                                folder: folder,
                                size: _face,
                                fallback: faces[folder.id],
                              ),
                            ),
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

/// Whether everything is safe in the user's Google Drive: full and blue
/// when it is, and otherwise what is missing and the one tap that gets it
/// going.
class _BackupCard extends ConsumerWidget {
  const _BackupCard({required this.items});

  final int items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final now = ref.watch(appGraphProvider).context.now();
    final status = ref.watch(syncStatusProvider).valueOrNull;
    final backup = describeBackup(l, status, now);
    final safe = backup.tone == BackupTone.ok;
    final off = backup.tone == BackupTone.off;
    final value = switch (backup.tone) {
      BackupTone.ok => 1.0,
      // On its way: the words need this much of the blue under them.
      BackupTone.busy || BackupTone.waiting => math.max<double>(
        0.74,
        items / math.max(1, items + (status?.pendingOps ?? 0)),
      ),
      BackupTone.off || BackupTone.blocked => 0.0,
    };
    final on = value > 0 ? DokkiColors.ink : DokkiColors.cream;
    final fix = backup.fix;
    void act() => off
        ? unawaited(connectBackup(context, ref))
        : fix != null
        ? unawaited(fixBackup(context, ref, fix))
        : context.go(Routes.settings);
    return FillCard(
      value: value,
      height: 84,
      onTap: act,
      semanticLabel: '${l.homeBackupTitle}. ${backup.label}',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        child: Row(
          children: [
            AnimatedSwitcher(
              duration: DokkiDuration.normal,
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                safe ? Icons.verified_rounded : backup.icon,
                key: ValueKey(backup.tone),
                size: 30,
                color: on,
              ),
            ),
            const SizedBox(width: DokkiSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.homeBackupTitle,
                    style: text.titleSmall?.copyWith(color: on, fontSize: 16),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    off ? l.homeBackupTurnOn : backup.label,
                    maxLines: largeText(MediaQuery.textScalerOf(context))
                        ? 6
                        : 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: on.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: DokkiSpace.sm),
            if (safe)
              Text(
                '$items/$items',
                style: text.titleMedium?.copyWith(color: on),
              )
            else if (off || fix != null)
              const Icon(Icons.chevron_right_rounded, color: DokkiColors.cream),
          ],
        ),
      ),
    );
  }
}

/// "Recent files" and the way to all of them.
class _Heading extends StatelessWidget {
  const _Heading({
    required this.title,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: TightLabel(
          title,
          textAlign: TextAlign.start,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      const SizedBox(width: DokkiSpace.sm),
      OutlinePill(label: action, onPressed: onAction),
    ],
  );
}
