/// Search (2026-12-22): by name, by what it is ("signature", "10th"), or
/// by whose it is — a matching person comes with everything filed under
/// them. Before anything is typed, the kit and the people are one tap
/// away, which is what most searches are for.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../capture_import/capture_flow.dart';
import '../folders/person_avatar.dart';
import '../folders/person_card.dart';
import '../kit/kit_copy.dart';
import '../kit/kit_providers.dart';
import 'entry_card.dart';

/// Whether [entry] is what [query] (lower case, trimmed) asks for: its
/// name, its kind, its place in the kit or one of its tags — however the
/// word is spelt.
bool entryMatches(AppLocalizations l, VaultEntrySummary entry, String query) {
  final kind = EntryTypeStyle.of(entry.type);
  final loose = _loose(query);
  return [
        entry.title ?? '',
        kind.label(l),
        kind.pluralLabel(l),
        ?KitSlot.of(entry)?.label(l),
        ...visibleTags(entry.tags),
      ]
      .map((words) => words.toLowerCase())
      .any(
        (words) =>
            words.contains(query) ||
            // One letter is no spelling: it would be in nearly everything.
            loose.length > 1 && _loose(words).contains(loose),
      );
}

/// What the spellings of a word have in common: "aadhar", "adhaar" and
/// "aadhaar"; "mark sheet" and "marksheet".
String _loose(String words) => words
    .replaceAll(RegExp(r'[\s._-]+'), '')
    .replaceAllMapped(RegExp(r'([a-z])\1+'), (match) => match[1]!);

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

  void _clear() => setState(_controller.clear);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final query = _controller.text.trim();
    final search = query.toLowerCase();
    final everything =
        ref.watch(entriesProvider(null)).valueOrNull ??
        const <VaultEntrySummary>[];
    final folders = ref.watch(foldersProvider).valueOrNull ?? const <Folder>[];
    final byId = {for (final f in folders) f.id: f};
    final faces = ref.watch(facesProvider);
    final people = [
      for (final f in folders)
        if (search.isNotEmpty && f.matches(query)) f,
    ];
    final items = [
      for (final e in everything)
        if (search.isNotEmpty &&
            (entryMatches(l, e, search) ||
                (byId[e.folderId]?.matches(query) ?? false)))
          e,
    ];

    return Scaffold(
      body: DokkiGround(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                DokkiSpace.md,
                MediaQuery.paddingOf(context).top + DokkiSpace.sm,
                DokkiSpace.gutter,
                DokkiSpace.sm,
              ),
              child: Row(
                children: [
                  KeyButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: l.commonBack,
                    size: const Size(48, 48),
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go(Routes.vault),
                  ),
                  const SizedBox(width: DokkiSpace.sm),
                  Expanded(
                    child: _Field(
                      controller: _controller,
                      onChanged: () => setState(() {}),
                      onClear: _clear,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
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
                        // Not a dead end: add it now, or start over with
                        // the shortcuts.
                        action: Column(
                          children: [
                            FilledButton.icon(
                              onPressed: () => unawaited(addAnything(context)),
                              icon: const Icon(Icons.photo_camera_rounded),
                              label: Text(l.kitScan),
                            ),
                            const SizedBox(height: DokkiSpace.sm),
                            TextButton(
                              onPressed: _clear,
                              child: Text(l.searchClear),
                            ),
                          ],
                        ),
                      )
                    : CustomScrollView(
                        key: const ValueKey('results'),
                        slivers: [
                          if (people.isNotEmpty) ...[
                            SliverToBoxAdapter(
                              child: SectionTitle(
                                l.peopleTitle,
                                note: '${people.length}',
                              ),
                            ),
                            PeopleGrid(
                              folders: people,
                              faces: faces,
                              showAdd: false,
                            ),
                          ],
                          if (items.isNotEmpty) ...[
                            SliverToBoxAdapter(
                              child: SectionTitle(
                                l.searchItems,
                                note: '${items.length}',
                              ),
                            ),
                            EntryGrid(entries: items, people: byId),
                          ],
                          SliverToBoxAdapter(
                            child: SizedBox(
                              height:
                                  DokkiSpace.xxl +
                                  MediaQuery.paddingOf(context).bottom,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The cream field; the keyboard is up before a finger moves.
class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final VoidCallback onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => CreamZone(
    borderRadius: BorderRadius.circular(DokkiRadius.button),
    child: Builder(
      builder: (context) => TextField(
        controller: controller,
        autofocus: true,
        textInputAction: TextInputAction.search,
        onChanged: (_) => onChanged(),
        decoration: InputDecoration(
          // The long hint would lose its end.
          hintText: largeText(MediaQuery.textScalerOf(context))
              ? context.l10n.homeSearch
              : context.l10n.homeSearchHint,
          prefixIcon: const Icon(Icons.search_rounded),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: context.l10n.commonClear,
                  onPressed: onClear,
                  icon: const Icon(Icons.cancel_rounded, size: 20),
                ),
        ),
      ),
    ),
  );
}

/// Before anything is typed: what is ready in the kit, and the people, as
/// shortcuts.
class _Start extends ConsumerWidget {
  const _Start({required this.folders, required this.faces, super.key});

  final List<Folder> folders;
  final Map<FolderId, VersionId> faces;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final kit = ref.watch(kitProvider(null));
    final ready = [
      for (final slot in KitSlot.values)
        if (kit[slot] case final entry?) (slot, entry),
    ];
    Widget chips(List<Widget> children) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.gutter),
      child: ChipRows(
        children: [
          for (final (i, child) in children.indexed)
            FadeSlideIn.staggered(i, child: child),
        ],
      ),
    );
    return ListView(
      padding: const EdgeInsets.only(bottom: DokkiSpace.xxl),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            DokkiSpace.gutter,
            DokkiSpace.md,
            DokkiSpace.gutter,
            0,
          ),
          child: Text(
            l.searchStartHint,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        if (ready.isNotEmpty) ...[
          SectionTitle(l.kitTitle),
          chips([
            for (final (slot, entry) in ready)
              ActionChip(
                avatar: Icon(EntryTypeStyle.of(slot.type).icon, size: 18),
                label: Text(slot.label(l)),
                onPressed: () =>
                    unawaited(context.push(Routes.entry(entry.id))),
              ),
          ]),
        ],
        if (folders.isNotEmpty) ...[
          SectionTitle(l.peopleTitle),
          chips([
            for (final folder in folders)
              ActionChip(
                avatar: PersonAvatar(
                  folder: folder,
                  size: 24,
                  fallback: faces[folder.id],
                ),
                label: Text(folder.name),
                onPressed: () =>
                    unawaited(context.push(Routes.folder(folder.id))),
              ),
          ]),
        ],
      ],
    );
  }
}
