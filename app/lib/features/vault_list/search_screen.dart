/// Search, on its own page (opened from the home screen's search bar):
/// titles anywhere in the vault, and people by name — a matching person
/// comes with everything filed under them. Before anything is typed, the
/// people are there as one-tap shortcuts.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../folders/people_strip.dart';
import '../folders/person_avatar.dart';
import 'entry_card.dart';

/// The hero the home screen's search bar flies under into this page.
const searchHeroTag = 'vault-search';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final query = _controller.text.trim();
    final search = query.toLowerCase();
    final everything =
        ref.watch(entriesProvider(null)).valueOrNull ??
        const <VaultEntrySummary>[];
    final folders = ref.watch(foldersProvider).valueOrNull ?? const <Folder>[];
    final byId = {for (final f in folders) f.id: f};
    final counts = <FolderId, int>{};
    for (final e in everything) {
      if (e.folderId case final id?) {
        counts[id] = (counts[id] ?? 0) + 1;
      }
    }
    final faces = facesFor(everything);
    final people = [
      for (final f in folders)
        if (f.matches(query)) f,
    ];
    final items = [
      for (final e in everything)
        if (search.isNotEmpty &&
            ((e.title ?? '').toLowerCase().contains(search) ||
                (byId[e.folderId]?.matches(query) ?? false)))
          e,
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Hero(
          tag: searchHeroTag,
          child: Material(
            color: scheme.surfaceContainerHigh,
            shape: const StadiumBorder(),
            child: TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l.homeSearchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l.commonClear,
                        onPressed: () => setState(_controller.clear),
                        icon: const Icon(Icons.cancel_rounded, size: 20),
                      ),
              ),
            ),
          ),
        ),
        actions: const [SizedBox(width: DokkiSpace.md)],
      ),
      body: AnimatedSwitcher(
        duration: DokkiDuration.normal,
        child: query.isEmpty
            ? _Start(
                key: const ValueKey('start'),
                folders: folders,
                faces: faces,
              )
            : people.isEmpty && items.isEmpty
            ? EmptyState(
                key: const ValueKey('none'),
                icon: Icons.search_off_rounded,
                title: l.homeNoMatches,
                message: l.homeNoMatchesMessage,
                // Not a dead end: back to the start, with people as
                // shortcuts.
                action: FilledButton.tonal(
                  onPressed: () => setState(_controller.clear),
                  child: Text(l.searchClear),
                ),
              )
            : CustomScrollView(
                key: const ValueKey('results'),
                slivers: [
                  if (people.isNotEmpty)
                    SliverToBoxAdapter(
                      child: PeopleStrip(
                        folders: people,
                        counts: counts,
                        faces: faces,
                        showAdd: false,
                      ),
                    ),
                  if (items.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: SectionTitle(
                        l.searchItems,
                        note: '${items.length}',
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        DokkiSpace.lg,
                        0,
                        DokkiSpace.lg,
                        DokkiSpace.xxl + MediaQuery.paddingOf(context).bottom,
                      ),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 220,
                              mainAxisSpacing: DokkiSpace.xl,
                              crossAxisSpacing: DokkiSpace.md,
                              childAspectRatio: 0.72,
                            ),
                        delegate: SliverChildBuilderDelegate(
                          (context, i) => EntryCard(
                            key: ValueKey(items[i].id),
                            summary: items[i],
                            index: i,
                            person: byId[items[i].folderId],
                            onTap: () =>
                                context.push(Routes.entry(items[i].id)),
                          ),
                          childCount: items.length,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

/// Before anything is typed: what can be searched, and the people as
/// shortcuts to their folders.
class _Start extends StatelessWidget {
  const _Start({required this.folders, required this.faces, super.key});

  final List<Folder> folders;
  final Map<FolderId, VersionId> faces;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.only(bottom: DokkiSpace.xxl),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            DokkiSpace.gutter,
            DokkiSpace.lg,
            DokkiSpace.gutter,
            0,
          ),
          child: Text(
            l.searchStartHint,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        if (folders.isNotEmpty) ...[
          SectionTitle(l.peopleTitle),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.lg),
            child: Wrap(
              spacing: DokkiSpace.sm,
              runSpacing: DokkiSpace.sm,
              children: [
                for (final (i, folder) in folders.indexed)
                  FadeSlideIn.staggered(
                    i,
                    child: ActionChip(
                      avatar: PersonAvatar(
                        folder: folder,
                        size: 24,
                        fallback: faces[folder.id],
                      ),
                      label: Text(folder.name),
                      onPressed: () => context.push(Routes.folder(folder.id)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
