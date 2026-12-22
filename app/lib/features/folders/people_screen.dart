/// The People tab (2026-12-22): everyone whose papers are in the vault,
/// each face standing out of its card like a cover, with how much of a
/// form's kit is ready for them. The first card adds someone.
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
import '../shell/app_shell.dart' show TabTop;
import 'person_avatar.dart' show facesFor;
import 'person_card.dart';

class PeopleTab extends ConsumerWidget {
  const PeopleTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final read = ref.watch(foldersProvider);
    final folders = read.valueOrNull ?? const <Folder>[];
    final entries =
        ref.watch(entriesProvider(null)).valueOrNull ??
        const <VaultEntrySummary>[];
    return TabTop(
      index: 1,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                DokkiSpace.gutter,
                DokkiSpace.lg + MediaQuery.paddingOf(context).top,
                DokkiSpace.gutter,
                DokkiSpace.xl,
              ),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PageTitle(l.peopleTitle),
                          Text(
                            l.peopleBody,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: DokkiSpace.md),
                    CornerButtons(
                      children: [
                        RoundButton(
                          icon: Icons.person_add_alt_1_rounded,
                          tooltip: l.peopleAdd,
                          size: 38,
                          onPressed: () => unawaited(addPerson(context)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // People that could not be read are said so, never shown as
            // nobody (which would invite adding them again).
            if (read case AsyncError(:final error) when !read.hasValue)
              SliverToBoxAdapter(
                child: FailureState(
                  copy: describeError(l, error),
                  onRetry: () => ref.invalidate(foldersStreamProvider),
                ),
              )
            else
              PeopleGrid(folders: folders, faces: facesFor(entries)),
            // Clear of the bar (the shell's padding counts it).
            SliverToBoxAdapter(
              child: SizedBox(
                height: DokkiSpace.xxl + MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
