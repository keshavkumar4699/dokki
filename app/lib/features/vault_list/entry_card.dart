/// One tile in the vault grid: the cover, and under it the title and a
/// single quiet line of type and freshness.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/thumbnail_image.dart';
import '../../l10n/l10n.dart';
import '../folders/person_avatar.dart';

/// Shared by the grid tile and the detail viewer so the cover flies
/// between them.
String coverHeroTag(EntryId id) => 'cover-$id';

class EntryCard extends ConsumerWidget {
  const EntryCard({
    required this.summary,
    required this.onTap,
    this.index = 0,
    this.person,
    super.key,
  });

  final VaultEntrySummary summary;
  final VoidCallback onTap;

  /// The person the entry is filed under, shown as a small face on the
  /// cover — set where entries from many folders mix (search results).
  final Folder? person;

  /// Position in the grid; drives the entrance stagger. Tiles past the
  /// first screenful appear without one.
  final int index;

  static const _animatedTiles = 12;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final style = EntryTypeStyle.of(summary.type);
    final now = ref.read(appGraphProvider).context.now();
    final cover = summary.coverVersionId;
    final title = summary.title?.isNotEmpty ?? false
        ? summary.title!
        : context.l10n.entryUntitled(summary.type.name);
    final radius = BorderRadius.circular(DokkiRadius.card - 2);

    final tile = Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Material(
                color: style.tintOn(scheme),
                borderRadius: radius,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (cover != null)
                        Hero(
                          tag: coverHeroTag(summary.id),
                          child: ThumbnailImage(
                            versionId: cover,
                            size: ThumbnailSizeClass.m,
                            type: summary.type,
                          ),
                        )
                      else
                        Center(
                          child: Icon(
                            style.icon,
                            size: 36,
                            color: style.foregroundOn(scheme),
                          ),
                        ),
                      // A hairline keeps a white page from melting into
                      // the paper behind it.
                      IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: radius,
                            border: Border.all(
                              color: scheme.onSurface.withValues(alpha: 0.06),
                            ),
                          ),
                        ),
                      ),
                      if (summary.assetCount > 1)
                        Positioned(
                          right: DokkiSpace.sm,
                          top: DokkiSpace.sm,
                          child: _CountPill(
                            label: summary.type == EntryType.document
                                ? context.l10n.entryPageCount(
                                    summary.assetCount,
                                  )
                                : context.l10n.entrySideCount(
                                    summary.assetCount,
                                  ),
                          ),
                        ),
                      if (person case final person?)
                        Positioned(
                          left: DokkiSpace.sm,
                          bottom: DokkiSpace.sm,
                          child: PersonAvatar(folder: person, size: 28),
                        ),
                      if (summary.hasOpenConflict)
                        Positioned(
                          right: DokkiSpace.sm,
                          bottom: DokkiSpace.sm,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: scheme.errorContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(5),
                              child: Icon(
                                Icons.call_split_rounded,
                                size: 14,
                                color: scheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DokkiSpace.xs,
                DokkiSpace.sm + 2,
                DokkiSpace.xs,
                0,
              ),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DokkiSpace.xs,
                2,
                DokkiSpace.xs,
                0,
              ),
              child: Row(
                children: [
                  Icon(style.icon, size: 13, color: style.foregroundOn(scheme)),
                  const SizedBox(width: DokkiSpace.xs),
                  Expanded(
                    child: Text(
                      '${style.label(context.l10n)} · '
                      '${relativeTime(context.l10n, summary.updatedAt, now)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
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

    final pressable = PressScale(scale: 0.96, child: tile);
    if (index >= _animatedTiles) {
      return pressable;
    }
    return FadeSlideIn.staggered(index, child: pressable);
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.label});

  /// Already counted and worded: "3 pages", in the current language.
  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: Colors.black.withValues(alpha: 0.55),
      shape: const StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
