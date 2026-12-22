/// Home (2026-12-22): what you were looking at, and what came in last —
/// the two things a document vault is opened for. On top, a greeting with
/// the vault's state and the search bar; Lock and Settings in the corner.
///
/// 1. **Recently opened** — a row of what this phone opened lately (its
///    own visit log, never synced), newest first. One tap reopens it.
/// 2. **Recently added** — the newest items, a "See all" away from Files.
///
/// A new vault shows a welcome instead, with one tap to the camera for
/// each kind (the paved path: nothing to learn first).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/backup_copy.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/thumbnail_image.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../capture_import/capture_flow.dart';
import '../shell/app_shell.dart' show TabTop;
import '../vault_list/entry_card.dart';
import '../vault_list/files_tab.dart' show newestFirst;
import '../vault_list/search_screen.dart' show searchHeroTag;

/// How many of the newest items Home shows before "See all".
const homeAddedShown = 8;

/// Home's "Recently opened" row (for tests to look inside).
const homeOpenedRowKey = ValueKey('home-recently-opened');

/// What this phone opened lately, newest first, without repeats or gone
/// items: the entries behind [visits] (a person's folder visit is not an
/// item, and is skipped).
List<VaultEntrySummary> recentlyOpened(
  List<RecentVisit> visits,
  List<VaultEntrySummary> entries, {
  int limit = 10,
}) {
  final byId = {for (final e in entries) e.id: e};
  final seen = <String>{};
  final out = <VaultEntrySummary>[];
  for (final visit in visits) {
    if (visit.kind != RecentKind.entry || !seen.add(visit.id)) {
      continue;
    }
    if (byId[visit.id] case final entry?) {
      out.add(entry);
      if (out.length == limit) {
        break;
      }
    }
  }
  return out;
}

class HomeTab extends ConsumerStatefulWidget {
  const HomeTab({super.key});

  @override
  ConsumerState<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<HomeTab> {
  final _scroll = ScrollController();

  /// The app bar's title, once the greeting has scrolled under it.
  bool _titled = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final titled = _scroll.hasClients && _scroll.offset > 90;
      if (titled != _titled) {
        setState(() => _titled = titled);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final everything = ref.watch(entriesProvider(null));
    final entries = everything.valueOrNull ?? const <VaultEntrySummary>[];
    final folders = ref.watch(foldersProvider).valueOrNull ?? const <Folder>[];
    final people = {for (final f in folders) f.id: f};
    final visits =
        ref.watch(recentsProvider).valueOrNull ?? const <RecentVisit>[];
    final opened = recentlyOpened(visits, entries);
    final added = newestFirst(entries);
    final latest = added.take(homeAddedShown).toList();
    final noItems = everything.hasValue && entries.isEmpty;
    // A list that could not be read is said so, never shown as an empty
    // vault (which would invite adding everything again).
    final failed = everything is AsyncError && !everything.hasValue;

    return TabTop(
      index: 0,
      controller: _scroll,
      child: Scaffold(
        body: CustomScrollView(
          controller: _scroll,
          slivers: [
            SliverAppBar(
              pinned: true,
              title: AnimatedOpacity(
                duration: DokkiDuration.fast,
                opacity: _titled ? 1 : 0,
                child: Text(l.appTitle),
              ),
              actions: [
                IconButton(
                  onPressed: () => ref.read(sessionProvider).lock(),
                  icon: const Icon(Icons.lock_outline_rounded),
                  tooltip: l.homeLockNow,
                ),
                IconButton(
                  onPressed: () => context.push(Routes.settings),
                  icon: const Icon(Icons.settings_outlined),
                  tooltip: l.homeSettings,
                ),
                const SizedBox(width: DokkiSpace.sm),
              ],
            ),
            SliverToBoxAdapter(
              child: _Greeting(
                items: entries.length,
                people: folders.length,
                showSearch: !noItems || folders.isNotEmpty,
              ),
            ),
            if (failed)
              SliverToBoxAdapter(
                child: FailureState(
                  copy: describeError(l, everything.error!),
                  onRetry: () => ref.invalidate(entriesStreamProvider),
                ),
              )
            else if (noItems)
              const SliverToBoxAdapter(child: _Welcome())
            else ...[
              if (opened.isNotEmpty) ...[
                SliverToBoxAdapter(child: SectionTitle(l.homeRecentlyOpened)),
                SliverToBoxAdapter(
                  child: _OpenedRow(entries: opened, people: people),
                ),
              ],
              SliverToBoxAdapter(
                child: SectionTitle(
                  l.homeRecentlyAdded,
                  action: added.length > latest.length ? l.peopleSeeAll : null,
                  onAction: () => context.go(Routes.files),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  DokkiSpace.lg,
                  DokkiSpace.sm,
                  DokkiSpace.lg,
                  0,
                ),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    mainAxisSpacing: DokkiSpace.xl,
                    crossAxisSpacing: DokkiSpace.md,
                    childAspectRatio: 0.72,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => EntryCard(
                      key: ValueKey(latest[index].id),
                      summary: latest[index],
                      index: index,
                      person: people[latest[index].folderId],
                      onTap: () => context.push(Routes.entry(latest[index].id)),
                    ),
                    childCount: latest.length,
                  ),
                ),
              ),
            ],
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

/// "Recently opened": a row of covers, newest first; one tap reopens.
class _OpenedRow extends StatelessWidget {
  const _OpenedRow({required this.entries, required this.people});

  final List<VaultEntrySummary> entries;
  final Map<FolderId, Folder> people;

  @override
  Widget build(BuildContext context) => SizedBox(
    key: homeOpenedRowKey,
    height: 188,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.lg),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(width: DokkiSpace.md),
      itemBuilder: (context, i) => FadeSlideIn.staggered(
        i,
        child: _OpenedCard(
          summary: entries[i],
          person: people[entries[i].folderId],
        ),
      ),
    ),
  );
}

class _OpenedCard extends StatelessWidget {
  const _OpenedCard({required this.summary, this.person});

  final VaultEntrySummary summary;
  final Folder? person;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final style = EntryTypeStyle.of(summary.type);
    final cover = summary.coverVersionId;
    final title = summary.title?.isNotEmpty ?? false
        ? summary.title!
        : l.entryUntitled(summary.type.name);
    final radius = BorderRadius.circular(DokkiRadius.tile);
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: PressScale(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.push(Routes.entry(summary.id)),
          child: SizedBox(
            width: 124,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Material(
                    color: style.tintOn(scheme),
                    borderRadius: radius,
                    clipBehavior: Clip.antiAlias,
                    child: cover == null
                        ? Center(
                            child: Icon(
                              style.icon,
                              size: 32,
                              color: style.foregroundOn(scheme),
                            ),
                          )
                        // No hero here: the same item may sit in the grid
                        // below, and that one flies.
                        : ThumbnailImage(
                            versionId: cover,
                            size: ThumbnailSizeClass.s,
                            type: summary.type,
                          ),
                  ),
                ),
                const SizedBox(height: DokkiSpace.sm),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelLarge,
                ),
                Text(
                  person?.name ?? l.entryTypeName(summary.type.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall?.copyWith(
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

/// The top of the page: a greeting, "Your vault", the search bar, and one
/// line of state — how much is here and whether it is backed up.
class _Greeting extends ConsumerWidget {
  const _Greeting({
    required this.items,
    required this.people,
    required this.showSearch,
  });

  final int items;
  final int people;
  final bool showSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // The graph this page was built with — kept, unchanged, while the
    // page waits under the lock (LockGate).
    final now = ref.watch(appGraphProvider).context.now();
    final hour = now.toLocal().hour;
    final part = hour < 12
        ? 'morning'
        : hour < 17
        ? 'afternoon'
        : 'evening';
    // The same words Settings uses for the backup, numbers included.
    final backup = describeBackup(
      l,
      ref.watch(syncStatusProvider).valueOrNull,
      now,
    );
    final stuck = backup.tone == BackupTone.blocked;
    final status = [
      l.peopleItemCount(items),
      if (people > 0) l.homeStatusPeople(people),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DokkiSpace.gutter,
        0,
        DokkiSpace.gutter,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeSlideIn(
            child: Text(
              l.homeGreeting(part),
              style: text.titleMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          FadeSlideIn.staggered(
            1,
            child: Text(
              l.homeVaultTitle,
              style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (showSearch) ...[
            const SizedBox(height: DokkiSpace.lg),
            FadeSlideIn.staggered(2, child: const _SearchBar()),
          ],
          const SizedBox(height: DokkiSpace.md),
          FadeSlideIn.staggered(
            3,
            child: Padding(
              padding: const EdgeInsets.only(top: DokkiSpace.xs),
              child: Text(
                status,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          // The backup, on a line of its own: what is waiting, when it
          // last went up, or — tinted — what is stopping it. Opens
          // Settings, where the fix is.
          FadeSlideIn.staggered(
            4,
            child: Padding(
              padding: const EdgeInsets.only(top: DokkiSpace.xs),
              child: Material(
                color: stuck ? scheme.errorContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(DokkiRadius.chip),
                child: InkWell(
                  borderRadius: BorderRadius.circular(DokkiRadius.chip),
                  onTap: () => context.push(Routes.settings),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: stuck ? DokkiSpace.sm : 0,
                      vertical: DokkiSpace.xs,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          backup.icon,
                          size: 16,
                          color: stuck
                              ? scheme.onErrorContainer
                              : backup.colorOn(scheme),
                        ),
                        const SizedBox(width: DokkiSpace.sm),
                        Expanded(
                          child: Text(
                            backup.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelMedium?.copyWith(
                              color: stuck
                                  ? scheme.onErrorContainer
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (stuck)
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: scheme.onErrorContainer,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The search bar: tap to open Search (it flies there).
class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Hero(
      tag: searchHeroTag,
      child: Material(
        color: scheme.surfaceContainerHigh,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(Routes.search),
          child: SizedBox(
            height: 56,
            child: Row(
              children: [
                const SizedBox(width: DokkiSpace.lg),
                Icon(Icons.search_rounded, color: scheme.onSurfaceVariant),
                const SizedBox(width: DokkiSpace.md),
                Expanded(
                  child: Text(
                    context.l10n.homeSearchHint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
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

/// A brand-new vault: what this place is, and one tap to the camera for
/// each kind of thing it holds.
class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DokkiSpace.lg,
        DokkiSpace.xl,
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
              const _EmptyVaultArt(),
              const SizedBox(height: DokkiSpace.lg),
              Text(
                l.homeEmptyTitle,
                textAlign: TextAlign.center,
                style: text.titleLarge,
              ),
              const SizedBox(height: DokkiSpace.sm),
              Text(
                l.homeWelcomeMessage,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: DokkiSpace.xl),
              Row(
                children: [
                  for (final (i, kind) in const [
                    EntryType.photo,
                    EntryType.id,
                    EntryType.document,
                  ].indexed) ...[
                    if (i > 0) const SizedBox(width: DokkiSpace.sm),
                    Expanded(
                      child: FadeSlideIn.staggered(
                        i + 2,
                        child: _StartTile(kind: kind),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One way in for a new vault: the kind's mark and name; one tap opens
/// the camera on it.
class _StartTile extends StatelessWidget {
  const _StartTile({required this.kind});

  final EntryType kind;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final style = EntryTypeStyle.of(kind);
    final radius = BorderRadius.circular(DokkiRadius.tile);
    final label = context.l10n.addKindName(kind.name);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: PressScale(
        scale: 0.94,
        child: Material(
          color: style.tintOn(scheme),
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              unawaited(addAnything(context, kind: kind));
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: DokkiSpace.lg),
              child: Column(
                children: [
                  Icon(style.icon, size: 28, color: style.foregroundOn(scheme)),
                  const SizedBox(height: DokkiSpace.sm),
                  Text(label, style: text.labelLarge),
                ],
              ),
            ),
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
