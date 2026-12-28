/// Home (2026-12-22): everything a form asks for, one tap away.
///
/// People open dokki in the middle of filling a form, so the first thing
/// on it is the form kit — photo, signature, thumb impression, ID,
/// marksheets, certificate — each already in the size forms want, with
/// Download and Share right on the card. Below it: the people whose
/// papers are here, whether everything is backed up, how complete the kit
/// is, and what was used last.
///
/// The kit is the welcome as well: in a new vault its cards are empty
/// places, each one tap from the camera.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/backup_copy.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../core_ui/widgets/thumbnail_image.dart';
import '../../core_ui/widgets/tight_label.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../folders/person_avatar.dart';
import '../folders/person_sheet.dart';
import '../kit/kit_carousel.dart';
import '../kit/kit_progress_card.dart';
import '../kit/kit_providers.dart';
import '../settings/backup_actions.dart';
import '../shell/app_shell.dart' show TabTop;
import '../vault_list/entry_card.dart';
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
    final failed = everything is AsyncError && !everything.hasValue;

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

    return TabTop(
      index: 0,
      controller: _scroll,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: CustomScrollView(
            controller: _scroll,
            slivers: [
              row(
                0,
                _Greeting(kit: kit),
                top: DokkiSpace.lg + MediaQuery.paddingOf(context).top,
              ),
              row(1, const _Shortcuts(), top: DokkiSpace.xl),
              if (failed)
                SliverToBoxAdapter(
                  child: FailureState(
                    copy: describeError(l, everything.error!),
                    onRetry: () => ref.invalidate(entriesStreamProvider),
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: DokkiSpace.lg),
                    child: FadeSlideIn.staggered(
                      2,
                      child: KitCarousel(kit: kit),
                    ),
                  ),
                ),
                row(3, _PeopleRow(folders: folders)),
                row(4, _BackupCard(items: entries.length)),
                row(5, KitProgressCard(kit: kit, onReady: _showSlot)),
                if (recent.isNotEmpty) ...[
                  row(
                    6,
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
                  const SliverToBoxAdapter(
                    child: SizedBox(height: DokkiSpace.lg),
                  ),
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
        ),
      ),
    );
  }
}

/// Who it is, the question dokki answers, and in the corner Lock and
/// Settings.
class _Greeting extends ConsumerWidget {
  const _Greeting({required this.kit});

  final FormKit kit;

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
        _Me(folder: me, face: kit[KitSlot.photo]?.coverVersionId),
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
        CornerButtons(
          children: [
            RoundButton(
              icon: Icons.lock_rounded,
              tooltip: l.homeLockNow,
              size: 38,
              fill: Colors.transparent,
              color: DokkiColors.cream,
              outlined: true,
              onPressed: () => unawaited(ref.read(sessionProvider).lock()),
            ),
            RoundButton(
              icon: Icons.settings_rounded,
              tooltip: l.homeSettings,
              size: 38,
              onPressed: () => context.push(Routes.settings),
            ),
          ],
        ),
      ],
    );
  }
}

/// The user's own face — the photo they put in their kit, never one dokki
/// picked — and the way to their own page.
class _Me extends StatelessWidget {
  const _Me({required this.folder, required this.face});

  final Folder? folder;
  final VersionId? face;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final folder = this.folder;
    final photo = folder?.photo;
    void open() => folder == null
        ? unawaited(showPersonSheet(context, self: true))
        : unawaited(context.push(Routes.folder(folder.id)));
    return Semantics(
      button: true,
      label: context.l10n.homeMe,
      excludeSemantics: true,
      onTap: open,
      child: PressScale(
        scale: 0.92,
        child: GestureDetector(
          onTap: open,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(DokkiRadius.tile),
            child: SizedBox.square(
              dimension: 62,
              child: photo != null
                  ? Image.memory(photo, fit: BoxFit.cover)
                  : face != null
                  ? ThumbnailImage(
                      versionId: face!,
                      size: ThumbnailSizeClass.s,
                      type: EntryType.photo,
                    )
                  : ColoredBox(
                      color: DokkiColors.sky,
                      child: folder == null
                          ? const Icon(
                              Icons.person_add_alt_1_rounded,
                              color: DokkiColors.ink,
                              size: 28,
                            )
                          : Center(
                              child: Text(
                                PersonAvatar.initials(folder.name),
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(color: scheme.onSecondary),
                              ),
                            ),
                    ),
            ),
          ),
        ),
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
        : unawaited(context.push(Routes.settings));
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
