/// The People tab (2026-12-22): everyone in the vault — a card to add
/// someone first (no scrolling to the end to add a person), then each
/// person's face, name and how much they hold. A person opens their
/// folder, with their items by kind.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';
import '../shell/app_shell.dart' show TabTop;
import 'people_strip.dart';
import 'person_avatar.dart' show facesFor;

class PeopleTab extends ConsumerWidget {
  const PeopleTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final read = ref.watch(foldersProvider);
    final folders = read.valueOrNull ?? const <Folder>[];
    final everything =
        ref.watch(entriesProvider(null)).valueOrNull ??
        const <VaultEntrySummary>[];
    final counts = <FolderId, int>{};
    for (final e in everything) {
      if (e.folderId case final id?) {
        counts[id] = (counts[id] ?? 0) + 1;
      }
    }
    final faces = facesFor(everything);
    final cards = <Widget>[
      const NewPersonCard(),
      for (final folder in folders)
        PersonCard(
          key: ValueKey(folder.id),
          folder: folder,
          count: counts[folder.id] ?? 0,
          face: faces[folder.id],
        ),
    ];
    return TabTop(
      index: 1,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar.large(title: Text(context.l10n.peopleTitle)),
            // People that could not be read are said so, never shown as
            // nobody (which would invite adding them again).
            if (read case AsyncError(:final error) when !read.hasValue)
              SliverToBoxAdapter(
                child: FailureState(
                  copy: describeError(context.l10n, error),
                  onRetry: () => ref.invalidate(foldersStreamProvider),
                ),
              )
            else
              SliverPadding(
                // Clear of the floating tab bar (the shell's padding counts it).
                padding: EdgeInsets.fromLTRB(
                  DokkiSpace.lg,
                  DokkiSpace.sm,
                  DokkiSpace.lg,
                  DokkiSpace.xl + MediaQuery.paddingOf(context).bottom,
                ),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 160,
                    mainAxisSpacing: DokkiSpace.md,
                    crossAxisSpacing: DokkiSpace.md,
                    childAspectRatio: 0.72,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => FadeSlideIn.staggered(i, child: cards[i]),
                    childCount: cards.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
