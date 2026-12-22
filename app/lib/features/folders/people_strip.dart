/// The people row at the top of the vault: a card to add someone first,
/// where the thumb starts, then one card per person — their face, name and
/// how they relate. Cards stagger in and lift under the finger.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import 'person_avatar.dart';
import 'person_sheet.dart';

class PeopleStrip extends StatelessWidget {
  const PeopleStrip({
    required this.folders,
    required this.counts,
    this.faces = const {},
    this.showAdd = true,
    this.onSeeAll,
    super.key,
  });

  final List<Folder> folders;

  /// Documents per person.
  final Map<FolderId, int> counts;

  /// For people without a photo of their own: their newest photo entry's
  /// cover.
  final Map<FolderId, VersionId> faces;
  final bool showAdd;

  /// Shows "See all" in the heading (the People page).
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cards = <Widget>[
      if (showAdd)
        FadeSlideIn.staggered(
          0,
          key: const ValueKey('add'),
          offset: const Offset(0.2, 0),
          child: const NewPersonCard(),
        ),
      for (final (i, folder) in folders.indexed)
        FadeSlideIn.staggered(
          i + (showAdd ? 1 : 0),
          // Keyed by person, so a card new to the row (a search narrowing
          // or widening) plays its entrance.
          key: ValueKey(folder.id),
          offset: const Offset(0.2, 0),
          child: PersonCard(
            folder: folder,
            count: counts[folder.id] ?? 0,
            face: faces[folder.id],
          ),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          l.peopleTitle,
          note: folders.isEmpty ? null : '${folders.length}',
          action: l.peopleSeeAll,
          onAction: onSeeAll,
        ),
        SizedBox(
          height: 164,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: DokkiSpace.lg,
              vertical: DokkiSpace.xs,
            ),
            itemCount: cards.length,
            separatorBuilder: (_, _) => const SizedBox(width: DokkiSpace.sm),
            itemBuilder: (_, i) => cards[i],
          ),
        ),
      ],
    );
  }
}

/// One person: face, name and relation (or how many items); opens
/// their folder.
class PersonCard extends StatelessWidget {
  const PersonCard({
    required this.folder,
    required this.count,
    this.face,
    super.key,
  });

  final Folder folder;
  final int count;
  final VersionId? face;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(DokkiRadius.card);
    return SizedBox(
      width: 112,
      child: PressScale(
        child: Material(
          color: scheme.surfaceContainerLow,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: () => context.push(Routes.folder(folder.id)),
            child: Padding(
              padding: const EdgeInsets.all(DokkiSpace.sm),
              child: Column(
                children: [
                  Hero(
                    tag: personHeroTag(folder.id),
                    child: PersonAvatar(
                      folder: folder,
                      size: 80,
                      fallback: face,
                    ),
                  ),
                  const SizedBox(height: DokkiSpace.sm),
                  Text(
                    folder.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelLarge,
                  ),
                  Text(
                    folder.relation ?? context.l10n.peopleItemCount(count),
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
      ),
    );
  }
}

/// The card that adds a person and opens their new folder.
class NewPersonCard extends StatelessWidget {
  const NewPersonCard({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(DokkiRadius.card);
    return SizedBox(
      width: 112,
      child: PressScale(
        child: Material(
          color: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: () async {
              final created = await showPersonSheet(context);
              if (created != null && context.mounted) {
                await context.push(Routes.folder(created.id));
              }
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.surfaceContainerHighest,
                  ),
                  child: Icon(
                    Icons.person_add_alt_1_rounded,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: DokkiSpace.sm),
                Text(
                  context.l10n.peopleAdd,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
