/// A person as a card: the face leaning out of it like a cover, the name,
/// how they relate, and how much of the form kit is ready for them.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/item_cover.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../core_ui/widgets/thumbnail_image.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../kit/kit_providers.dart';
import 'person_avatar.dart';
import 'person_sheet.dart';

/// Asks who it is and opens their page.
Future<void> addPerson(BuildContext context) async {
  final created = await showPersonSheet(context);
  if (created != null && context.mounted) {
    await context.push(Routes.folder(created.id));
  }
}

/// People as cards, two across on a phone; the first one adds someone.
class PeopleGrid extends StatelessWidget {
  const PeopleGrid({
    required this.folders,
    required this.faces,
    this.showAdd = true,
    super.key,
  });

  final List<Folder> folders;

  /// For people without a photo of their own: their newest photo's cover.
  final Map<FolderId, VersionId> faces;
  final bool showAdd;

  static const _gap = 14.0;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.gutter),
    sliver: SliverLayoutBuilder(
      builder: (context, box) {
        final across = math.max(2, box.crossAxisExtent ~/ 175);
        final width = (box.crossAxisExtent - _gap * (across - 1)) / across;
        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: across,
            crossAxisSpacing: _gap,
            mainAxisSpacing: DokkiSpace.xl,
            mainAxisExtent: PersonCard.heightFor(
              width,
              MediaQuery.textScalerOf(
                context,
              ).clamp(maxScaleFactor: cardTextScale),
            ),
          ),
          itemCount: folders.length + (showAdd ? 1 : 0),
          // A card moves along when one before it comes or goes.
          findChildIndexCallback: (key) {
            final at = folders.indexWhere((f) => ValueKey(f.id) == key);
            return at < 0 ? null : at + (showAdd ? 1 : 0);
          },
          itemBuilder: (context, i) {
            final at = i - (showAdd ? 1 : 0);
            return FadeSlideIn.staggered(
              i,
              key: ValueKey(at < 0 ? 'add' : folders[at].id),
              offset: const Offset(0, 0.12),
              curve: DokkiSprings.snappy,
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: cardTextScale,
                child: at < 0
                    ? const NewPersonCard()
                    : PersonCard(
                        folder: folders[at],
                        face: faces[folders[at].id],
                      ),
              ),
            );
          },
        );
      },
    ),
  );
}

/// The card's shape, for a person and for the one that adds a person.
class _Standing extends StatelessWidget {
  const _Standing({
    required this.label,
    required this.onTap,
    required this.cover,
    required this.words,
    required this.tone,
  });

  final String label;
  final VoidCallback onTap;
  final Widget cover;
  final Widget words;
  final PanelTone tone;

  static const _coverShare = 0.56;
  static const _rise = 0.38;

  static double coverHeight(double width) => width * _coverShare * 1.15;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: PressScale(
      scale: 0.96,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, box) {
            final tall = coverHeight(box.maxWidth);
            return Stack(
              children: [
                Positioned.fill(
                  top: tall * _rise,
                  child: DokkiPanel(
                    tone: tone,
                    radius: DokkiRadius.tile,
                    padding: EdgeInsets.fromLTRB(
                      14,
                      tall * (1 - _rise) + 12,
                      14,
                      12,
                    ),
                    onTap: onTap,
                    child: words,
                  ),
                ),
                Positioned(
                  top: 3,
                  left: box.maxWidth * (1 - _coverShare) / 2,
                  width: box.maxWidth * _coverShare,
                  height: tall - 3,
                  child: IgnorePointer(child: cover),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

class PersonCard extends ConsumerWidget {
  const PersonCard({required this.folder, this.face, super.key});

  final Folder folder;
  final VersionId? face;

  static double heightFor(double width, TextScaler scaler) =>
      _Standing.coverHeight(width) +
      12 +
      scaler.scale(15) * 1.3 * cardNameLines(scaler) +
      scaler.scale(13) * 1.3 +
      scaler.scale(13) * 1.3 +
      34;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    const quiet = Color(0xFF5E595F);
    final kit = ref.watch(personKitProvider(folder.id));
    final relation = folder.relation ?? '';
    return _Standing(
      label: '${folder.name}, $relation, ${l.kitReady(kit.ready, kit.total)}',
      tone: PanelTone.stone,
      onTap: () => unawaited(context.push(Routes.folder(folder.id))),
      cover: Hero(
        tag: personHeroTag(folder.id),
        child: TiltedCover(
          angle: coverTilt,
          child: PersonCover(folder: folder, fallback: face),
        ),
      ),
      words: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardName(folder.name),
          Text(
            relation,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: quiet, height: 1.3),
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l.kitReady(kit.ready, kit.total),
              maxLines: 1,
              style: text.labelMedium?.copyWith(color: quiet),
            ),
          ),
          const SizedBox(height: 5),
          _KitLine(value: kit.ready / kit.total),
        ],
      ),
    );
  }
}

/// How far their kit is, as a thin blue line that grows in.
class _KitLine extends StatelessWidget {
  const _KitLine({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(4),
    child: ColoredBox(
      color: Colors.black.withValues(alpha: 0.1),
      child: SizedBox(
        height: 7,
        width: double.infinity,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: reduceMotion(context) ? value : 0, end: value),
          duration: const Duration(milliseconds: 900),
          curve: DokkiSprings.gentle,
          builder: (_, t, _) => FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: t.clamp(0, 1),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xFF7FA9EE),
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The face as a cover: the person's own photo, else their newest one in
/// the vault, else their initials on a colour of their own.
class PersonCover extends StatelessWidget {
  const PersonCover({
    required this.folder,
    this.fallback,
    this.radius = 14,
    super.key,
  });

  final Folder folder;
  final VersionId? fallback;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final photo = folder.photo;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 14,
            offset: const Offset(-2, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox.expand(
          child: photo != null
              ? Image.memory(photo, fit: BoxFit.cover, gaplessPlayback: true)
              : fallback != null
              ? ThumbnailImage(
                  versionId: fallback!,
                  size: ThumbnailSizeClass.m,
                  type: EntryType.photo,
                )
              : ColoredBox(
                  color: PersonAvatar.colorFor(folder.name),
                  child: LayoutBuilder(
                    builder: (context, box) => Center(
                      child: Text(
                        PersonAvatar.initials(folder.name),
                        style: TextStyle(
                          fontFamily: DokkiFont.family,
                          fontSize: box.maxWidth * 0.36,
                          fontWeight: FontWeight.w500,
                          color: DokkiColors.ink,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// The card that adds a person and opens their new page.
class NewPersonCard extends StatelessWidget {
  const NewPersonCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return _Standing(
      label: l.peopleAdd,
      tone: PanelTone.smoke,
      onTap: () => unawaited(addPerson(context)),
      cover: const TiltedCover(
        angle: coverTilt,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: DokkiColors.sky,
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
          child: SizedBox.expand(
            child: Icon(
              Icons.person_add_alt_1_rounded,
              size: 40,
              color: DokkiColors.ink,
            ),
          ),
        ),
      ),
      words: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(l.peopleAdd, maxLines: 1, style: text.titleSmall),
          ),
          Text(
            l.peopleAddHint,
            maxLines: largeText(MediaQuery.textScalerOf(context)) ? 3 : 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
