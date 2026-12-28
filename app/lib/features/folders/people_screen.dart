/// The People tab (2026-12-22): everyone whose papers are in the vault,
/// each face standing out of its card like a cover, with how much of a
/// form's kit is ready for them. The first card adds someone; the search
/// on top finds them by name, or by what they are to the user.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../kit/kit_providers.dart' show facesProvider;
import '../shell/search_tab.dart';
import '../vault_list/entry_search.dart' show searchPeople;
import 'person_card.dart';

class PeopleTab extends ConsumerWidget {
  const PeopleTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final read = ref.watch(foldersProvider);
    final folders = read.valueOrNull ?? const <Folder>[];
    final faces = ref.watch(facesProvider);
    // People that could not be read are said so, never shown as nobody
    // (which would invite adding them again).
    final failure = read is AsyncError && !read.hasValue
        ? SliverToBoxAdapter(
            child: FailureState(
              copy: describeError(l, read.error!),
              onRetry: () => ref.invalidate(foldersStreamProvider),
            ),
          )
        : null;
    return SearchTab(
      route: Routes.people,
      hint: l.searchPeople,
      action: RoundButton(
        icon: Icons.person_add_alt_1_rounded,
        tooltip: l.peopleAdd,
        onPressed: () => unawaited(addPerson(context)),
      ),
      results: (context, query) {
        final found = searchPeople(query, folders);
        return SearchResults(
          slivers: [
            if (failure != null)
              failure
            else if (found.isEmpty)
              NothingFound(
                // Not a dead end: they can be added now.
                action: FilledButton.icon(
                  onPressed: () => unawaited(addPerson(context)),
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: Text(l.peopleAdd),
                ),
              )
            else ...[
              const SliverToBoxAdapter(child: SizedBox(height: DokkiSpace.lg)),
              PeopleGrid(folders: found, faces: faces, showAdd: false),
            ],
          ],
        );
      },
      page: (context) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              DokkiSpace.gutter,
              DokkiSpace.sm + MediaQuery.paddingOf(context).top,
              DokkiSpace.gutter,
              DokkiSpace.xl,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageTitle(l.peopleTitle),
                  Text(
                    l.peopleBody,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          failure ?? PeopleGrid(folders: folders, faces: faces),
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
