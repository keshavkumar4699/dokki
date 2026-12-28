/// The vault's items to pick from: shown with their pictures, because a
/// name does not say whose face is on a photo.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/item_cover.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../core_ui/widgets/tight_label.dart';
import '../../l10n/l10n.dart';
import '../capture_import/scan_outcome.dart' show AddFrom;
import '../kit/kit_copy.dart';

/// As many beside each other as the screen has room for, at least three.
class PickGrid extends StatelessWidget {
  const PickGrid({
    required this.entries,
    required this.people,
    required this.isChosen,
    required this.onTap,
    this.placeOf,
    super.key,
  });

  final List<VaultEntrySummary> entries;
  final Map<FolderId, Folder> people;
  final bool Function(VaultEntrySummary entry) isChosen;
  final ValueChanged<VaultEntrySummary> onTap;

  /// Where a chosen one comes among several, from 1.
  final int? Function(VaultEntrySummary entry)? placeOf;

  static const _gap = DokkiSpace.md;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: cardTextScale);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.gutter),
      sliver: SliverLayoutBuilder(
        builder: (context, box) {
          final across = math.max(3, box.crossAxisExtent ~/ 130);
          final width = (box.crossAxisExtent - _gap * (across - 1)) / across;
          return SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: across,
              crossAxisSpacing: _gap,
              mainAxisSpacing: DokkiSpace.lg,
              mainAxisExtent: PickCard.heightFor(width, scaler),
            ),
            itemCount: entries.length,
            itemBuilder: (context, i) {
              final entry = entries[i];
              final chosen = isChosen(entry);
              return MediaQuery.withClampedTextScaling(
                maxScaleFactor: cardTextScale,
                child: PickCard(
                  entry: entry,
                  person: people[entry.folderId],
                  chosen: chosen,
                  place: chosen ? placeOf?.call(entry) : null,
                  onTap: () => onTap(entry),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// One of them: its cover, its name, and whose it is.
class PickCard extends StatelessWidget {
  const PickCard({
    required this.entry,
    required this.person,
    required this.chosen,
    required this.onTap,
    this.place,
    super.key,
  });

  final VaultEntrySummary entry;
  final Folder? person;

  /// It is the one, or one of those, that are picked.
  final bool chosen;

  /// Where it comes among several picked ones, from 1.
  final int? place;
  final VoidCallback onTap;

  static double heightFor(double width, TextScaler scaler) =>
      width * coverRatio +
      DokkiSpace.sm +
      scaler.scale(15) * 1.3 * cardNameLines(scaler) +
      scaler.scale(13) * 1.3 +
      4;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final whose = person?.name ?? EntryTypeStyle.of(entry.type).label(l);
    final title = titleOf(l, entry);
    final place = this.place;
    return Semantics(
      button: true,
      selected: chosen,
      label: [?place?.toString(), title, whose].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: PressScale(
        scale: 0.95,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1 / coverRatio,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ItemCover(
                      type: entry.type,
                      versionId: entry.coverVersionId,
                      shadow: false,
                    ),
                    if (chosen) ...[
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: DokkiColors.sky, width: 3),
                        ),
                      ),
                      Positioned(
                        right: 6,
                        top: 6,
                        child: PopIn(
                          // Counted anew where the one before it goes.
                          key: ValueKey(place),
                          child: place == null
                              ? const Icon(
                                  Icons.check_circle_rounded,
                                  size: 26,
                                  color: DokkiColors.sky,
                                  shadows: [
                                    Shadow(
                                      color: DokkiColors.ink,
                                      blurRadius: 6,
                                    ),
                                  ],
                                )
                              : PlaceBadge(place),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: DokkiSpace.sm),
              CardName(title),
              Text(
                whose,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "2": the second of several.
class PlaceBadge extends StatelessWidget {
  const PlaceBadge(this.place, {this.size = 28, super.key});

  final int place;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minWidth: size),
    height: size,
    padding: const EdgeInsets.symmetric(horizontal: 5),
    decoration: BoxDecoration(
      color: DokkiColors.sky,
      borderRadius: BorderRadius.circular(size / 2),
      boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 6)],
    ),
    // As wide as the number, whatever room there is.
    child: Center(
      widthFactor: 1,
      child: Text(
        '$place',
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          color: DokkiColors.ink,
          fontSize: size * 0.54,
          height: 1.1,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

/// Camera, Gallery and — for [papers], as a face is no PDF — PDF, beside
/// each other: something new instead of what is there.
class SourceButtons extends StatelessWidget {
  const SourceButtons({required this.papers, required this.onPick, super.key});

  final bool papers;
  final ValueChanged<AddFrom> onPick;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Row(
      spacing: DokkiSpace.md,
      children: [
        for (final (from, label, icon) in [
          (AddFrom.camera, l.sourceCamera, Icons.photo_camera_rounded),
          (AddFrom.gallery, l.sourceGallery, Icons.photo_library_rounded),
          if (papers)
            (AddFrom.files, l.sourcePdf, Icons.picture_as_pdf_rounded),
        ])
          Expanded(
            child: SourceButton(
              label: label,
              icon: icon,
              onTap: () => onPick(from),
            ),
          ),
      ],
    );
  }
}

/// One large button of a few beside each other: an icon over a word.
class SourceButton extends StatelessWidget {
  const SourceButton({
    required this.label,
    required this.icon,
    required this.onTap,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => DokkiPanel(
    tone: PanelTone.haze,
    radius: DokkiRadius.tile,
    padding: const EdgeInsets.symmetric(
      horizontal: DokkiSpace.md,
      vertical: DokkiSpace.lg,
    ),
    onTap: onTap,
    semanticLabel: label,
    child: Column(
      children: [
        Icon(icon, size: 28, color: DokkiColors.sky),
        const SizedBox(height: DokkiSpace.sm),
        TightLabel(label, style: Theme.of(context).textTheme.titleSmall),
      ],
    ),
  );
}
