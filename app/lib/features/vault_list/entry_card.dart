/// One item on the shelf (2026-12-22): its cover, leaning, standing up out
/// of a light stone card with the name, whose it is and Share on it. Also
/// the same item as a slim row, and the grid both live in.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/item_cover.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../kit/kit_actions.dart';
import '../kit/kit_copy.dart';

/// Shared by the card and the item's page, so the cover flies between
/// them.
String coverHeroTag(EntryId id) => 'cover-$id';

/// Cards past the first screenful appear without an entrance.
const _animatedCards = 12;

/// Items as cards, two across on a phone and more on a wider screen, or —
/// with [asRows] — one under the other. Opens the item it is tapped on.
class EntryGrid extends StatelessWidget {
  const EntryGrid({
    required this.entries,
    this.people = const {},
    this.asRows = false,
    this.fromFolder,
    this.flying = true,
    super.key,
  });

  final List<VaultEntrySummary> entries;

  /// Who the items are filed under, where several people's mix.
  final Map<FolderId, Folder> people;
  final bool asRows;

  /// The person whose page this is on: the item's page then goes back
  /// there.
  final FolderId? fromFolder;

  /// Covers fly to the item's page. Off where the same item is on the
  /// screen twice.
  final bool flying;

  static const _gap = 14.0;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.gutter),
    sliver: asRows
        ? SliverList.separated(
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(height: DokkiSpace.sm),
            findItemIndexCallback: _whereIs,
            itemBuilder: _item,
          )
        : SliverLayoutBuilder(
            builder: (context, box) => SliverGrid.builder(
              gridDelegate: _delegate(context, box),
              itemCount: entries.length,
              findChildIndexCallback: _whereIs,
              itemBuilder: _item,
            ),
          ),
  );

  /// Where an item is now, so that its card moves along with its picture
  /// when one before it comes or goes.
  int? _whereIs(Key key) {
    final id = (key as ValueKey<EntryId>).value;
    final at = entries.indexWhere((entry) => entry.id == id);
    return at < 0 ? null : at;
  }

  SliverGridDelegate _delegate(BuildContext context, SliverConstraints box) {
    final across = math.max(2, box.crossAxisExtent ~/ 175);
    final width = (box.crossAxisExtent - _gap * (across - 1)) / across;
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: across,
      crossAxisSpacing: _gap,
      mainAxisSpacing: DokkiSpace.xl,
      mainAxisExtent: EntryCard.heightFor(
        width,
        MediaQuery.textScalerOf(context).clamp(maxScaleFactor: cardTextScale),
      ),
    );
  }

  Widget _item(BuildContext context, int index) {
    final entry = entries[index];
    void open() =>
        unawaited(context.push(Routes.entry(entry.id), extra: fromFolder));
    final key = ValueKey(entry.id);
    return asRows
        ? EntryRow(
            key: key,
            summary: entry,
            person: people[entry.folderId],
            index: index,
            flying: flying,
            onTap: open,
          )
        // The key goes on a widget of its own: withClampedTextScaling takes
        // one and drops it, and a card would then pass its state on to the
        // item that moves into its place.
        : KeyedSubtree(
            key: key,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: cardTextScale,
              child: EntryCard(
                summary: entry,
                person: people[entry.folderId],
                index: index,
                flying: flying,
                onTap: open,
              ),
            ),
          );
  }
}

class EntryCard extends ConsumerWidget {
  const EntryCard({
    required this.summary,
    required this.onTap,
    this.index = 0,
    this.person,
    this.flying = true,
    super.key,
  });

  final VaultEntrySummary summary;
  final VoidCallback onTap;

  /// The person it is filed under, set where several people's items mix.
  final Folder? person;

  /// Position in the grid; drives the entrance.
  final int index;
  final bool flying;

  /// The cover's width, as a share of the card's.
  static const _coverShare = 0.6;

  /// How much of the cover stands above the card.
  static const _rise = 0.38;

  static double _coverHeight(double width) => width * _coverShare * coverRatio;

  /// The name's lines, second line and the bottom row, at the user's text
  /// size.
  static double _wordsHeight(TextScaler scaler) =>
      scaler.scale(15) * 1.3 * cardNameLines(scaler) +
      scaler.scale(13) * 1.3 +
      50;

  static double heightFor(double width, TextScaler scaler) =>
      _coverHeight(width) + 12 + _wordsHeight(scaler);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final title = titleOf(l, summary);
    final style = EntryTypeStyle.of(summary.type);
    final card = Semantics(
      button: true,
      label: '$title, ${person?.name ?? style.label(l)}',
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, box) {
            final cover = _coverHeight(box.maxWidth);
            return Stack(
              children: [
                Positioned.fill(
                  top: cover * _rise,
                  child: DokkiPanel(
                    tone: PanelTone.stone,
                    radius: DokkiRadius.tile,
                    padding: EdgeInsets.fromLTRB(
                      14,
                      cover * (1 - _rise) + 12,
                      8,
                      6,
                    ),
                    onTap: onTap,
                    child: _Words(
                      title: title,
                      summary: summary,
                      person: person,
                    ),
                  ),
                ),
                Positioned(
                  top: 3,
                  left: box.maxWidth * (1 - _coverShare) / 2,
                  width: box.maxWidth * _coverShare,
                  height: cover - 3,
                  child: IgnorePointer(
                    child: ItemCover(
                      type: summary.type,
                      versionId: summary.coverVersionId,
                      tilt: coverTilt,
                      heroTag: flying ? coverHeroTag(summary.id) : null,
                    ),
                  ),
                ),
                if (summary.hasOpenConflict)
                  Positioned(
                    right: DokkiSpace.sm,
                    top: cover * _rise + DokkiSpace.sm,
                    child: const _ConflictMark(),
                  ),
              ],
            );
          },
        ),
      ),
    );
    return _Entrance(
      index: index,
      child: PressScale(scale: 0.96, child: card),
    );
  }
}

/// The card's words: name, whose or what it is, how much, and Share.
class _Words extends ConsumerWidget {
  const _Words({
    required this.title,
    required this.summary,
    required this.person,
  });

  final String title;
  final VaultEntrySummary summary;
  final Folder? person;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final quiet = Theme.of(context).colorScheme.onSurfaceVariant;
    // The card says the words itself; only Share speaks here.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: CardName(title)),
        ExcludeSemantics(
          child: Text(
            person?.name ?? EntryTypeStyle.of(summary.type).label(l),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: quiet, height: 1.3),
          ),
        ),
        const Spacer(),
        Row(
          children: [
            Icon(EntryTypeStyle.of(summary.type).icon, size: 15, color: quiet),
            const SizedBox(width: 5),
            Expanded(
              child: ExcludeSemantics(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    _measure(context, ref, summary),
                    maxLines: 1,
                    style: text.labelMedium?.copyWith(color: quiet),
                  ),
                ),
              ),
            ),
            ShareButton(entry: summary),
          ],
        ),
      ],
    );
  }
}

/// "3 pages", or how long ago it was last touched.
String _measure(BuildContext context, WidgetRef ref, VaultEntrySummary entry) {
  final l = context.l10n;
  return switch (entry.type) {
    EntryType.document when entry.assetCount > 1 => l.entryPageCount(
      entry.assetCount,
    ),
    EntryType.id when entry.assetCount > 1 => l.entrySideCount(
      entry.assetCount,
    ),
    _ => relativeTime(
      l,
      entry.updatedAt,
      ref.read(appGraphProvider).context.now(),
    ),
  };
}

/// Shares the item at once, in the size picked for its kind.
class ShareButton extends ConsumerStatefulWidget {
  const ShareButton({required this.entry, super.key});

  final VaultEntrySummary entry;

  @override
  ConsumerState<ShareButton> createState() => _ShareButtonState();
}

class _ShareButtonState extends ConsumerState<ShareButton> {
  bool _busy = false;

  Future<void> _share() async {
    setState(() => _busy = true);
    await shareEntry(context, ref, widget.entry);
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => _busy
      ? const SizedBox.square(
          dimension: 40,
          child: Padding(
            padding: EdgeInsets.all(11),
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: DokkiColors.ink,
            ),
          ),
        )
      : IconButton(
          tooltip: context.l10n.commonShare,
          onPressed: _share,
          constraints: const BoxConstraints.tightFor(width: 40, height: 40),
          padding: EdgeInsets.zero,
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: const Icon(Icons.ios_share_rounded, size: 19),
        );
}

/// The same item as a row: more of them on the screen at once.
class EntryRow extends ConsumerWidget {
  const EntryRow({
    required this.summary,
    required this.onTap,
    this.person,
    this.index = 0,
    this.flying = true,
    super.key,
  });

  final VaultEntrySummary summary;
  final VoidCallback onTap;
  final Folder? person;
  final int index;
  final bool flying;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final kind = EntryTypeStyle.of(summary.type).label(l);
    return _Entrance(
      index: index,
      child: DokkiPanel(
        radius: DokkiRadius.tile,
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        onTap: onTap,
        child: Row(
          children: [
            SizedBox(
              width: 44,
              height: 44 * coverRatio,
              child: ItemCover(
                type: summary.type,
                versionId: summary.coverVersionId,
                size: ThumbnailSizeClass.s,
                tilt: coverTilt,
                radius: 8,
                heroTag: flying ? coverHeroTag(summary.id) : null,
              ),
            ),
            const SizedBox(width: DokkiSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titleOf(l, summary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${person?.name ?? kind} · '
                    '${_measure(context, ref, summary)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (summary.hasOpenConflict) const _ConflictMark(),
            IconTheme.merge(
              data: IconThemeData(color: scheme.onSurface),
              child: ShareButton(entry: summary),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConflictMark extends StatelessWidget {
  const _ConflictMark();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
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
    );
  }
}

/// Cards of the first screenful rise in one after another.
class _Entrance extends StatefulWidget {
  const _Entrance({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<_Entrance> {
  /// Settled when the card is made: one that moves up the list later is
  /// already there.
  late final _comesIn = widget.index < _animatedCards;

  @override
  Widget build(BuildContext context) => _comesIn
      ? FadeSlideIn.staggered(
          widget.index,
          offset: const Offset(0, 0.12),
          curve: DokkiSprings.snappy,
          child: widget.child,
        )
      : widget.child;
}
