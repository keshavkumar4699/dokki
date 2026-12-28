/// What goes in a place of a form kit: a new picture from the camera or
/// the phone's gallery, or anything that is in dokki already (2026-12-28).
///
/// Shown with their pictures, because a name does not say whose face is
/// on a photo — and only the user knows. Nothing is picked beforehand.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/insets.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../capture_import/capture_flow.dart';
import '../vault_list/pick_card.dart';
import 'kit_actions.dart';
import 'kit_copy.dart';
import 'kit_providers.dart';

/// Lets the user fill [slot] of [person]'s kit (their own for `null`), and
/// does what they chose. A new picture's page opens unless [open] is off.
Future<void> chooseForKit(
  BuildContext context,
  WidgetRef ref,
  KitSlot slot, {
  FolderId? person,
  bool open = true,
}) async {
  final now = ref.read(kitProvider(person))[slot]?.id;
  final picked = await askForItem(
    context,
    slot,
    person: person,
    now: now,
    question: context.l10n.kitChooseBody,
  );
  if (!context.mounted) {
    return;
  }
  switch (picked) {
    case final AddFrom from:
      await addForKit(context, slot, person: person, from: from, open: open);
    case final EntryId id when id != now:
      await putInKit(context, ref, id, slot, person: person);
  }
}

/// Shows what would suit [slot], those of [person] first, under
/// [question]. An item's id, or where the user wants a new one from
/// ([AddFrom]); `null` when they thought better of it.
Future<Object?> askForItem(
  BuildContext context,
  KitSlot slot, {
  required String question,
  FolderId? person,
  EntryId? now,
}) => showModalBottomSheet<Object>(
  context: context,
  // Over the bar at the foot of the tabs, not above it.
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  sheetAnimationStyle: DokkiMotion.sheet,
  builder: (_) =>
      _ChooseSheet(slot: slot, person: person, now: now, question: question),
);

/// The button beside the camera, on an empty place: choosing among the
/// items that would suit it — or, while there is none, straight to the
/// phone's gallery, with one tap less.
Future<void> chooseOrPick(
  BuildContext context,
  WidgetRef ref,
  KitSlot slot, {
  FolderId? person,
  bool open = true,
}) => ref.read(kitOfferProvider((slot, person))).suiting.isEmpty
    ? addForKit(
        context,
        slot,
        person: person,
        from: AddFrom.gallery,
        open: open,
      )
    : chooseForKit(context, ref, slot, person: person, open: open);

class _ChooseSheet extends ConsumerStatefulWidget {
  const _ChooseSheet({
    required this.slot,
    required this.person,
    required this.now,
    required this.question,
  });

  final KitSlot slot;
  final FolderId? person;

  /// The one there is.
  final EntryId? now;
  final String question;

  @override
  ConsumerState<_ChooseSheet> createState() => _ChooseSheetState();
}

class _ChooseSheetState extends ConsumerState<_ChooseSheet> {
  static const _gap = DokkiSpace.md;

  /// Everything is listed, not only what would suit the place.
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final offer = ref.watch(kitOfferProvider((widget.slot, widget.person)));
    final people = {
      for (final folder in ref.watch(foldersProvider).valueOrNull ?? <Folder>[])
        folder.id: folder,
    };
    final shown = [...offer.suiting, if (_all) ...offer.others];
    Widget row(Widget child, {double bottom = 0}) => SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          DokkiSpace.gutter,
          0,
          DokkiSpace.gutter,
          bottom,
        ),
        child: child,
      ),
    );

    return CustomScrollView(
      shrinkWrap: true,
      slivers: [
        row(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.slot.label(l), style: text.headlineSmall),
              const SizedBox(height: 2),
              Text(
                // With nothing to choose from: how to get a good one.
                offer.suiting.isEmpty ? widget.slot.tip(l) : widget.question,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          bottom: DokkiSpace.lg,
        ),
        row(
          Row(
            children: [
              Expanded(
                child: SourceButton(
                  label: l.sourceCamera,
                  icon: Icons.photo_camera_rounded,
                  onTap: () => Navigator.of(context).pop(AddFrom.camera),
                ),
              ),
              const SizedBox(width: _gap),
              Expanded(
                child: SourceButton(
                  label: l.sourceGallery,
                  icon: Icons.photo_library_rounded,
                  onTap: () => Navigator.of(context).pop(AddFrom.gallery),
                ),
              ),
            ],
          ),
          bottom: DokkiSpace.lg,
        ),
        if (offer.suiting.isNotEmpty || offer.others.isNotEmpty)
          row(
            Text(l.kitChooseFiles, style: text.titleMedium),
            bottom: DokkiSpace.md,
          ),
        if (shown.isNotEmpty)
          PickGrid(
            entries: shown,
            people: people,
            isChosen: (entry) => entry.id == widget.now,
            onTap: (entry) => Navigator.of(context).pop(entry.id),
          ),
        if (!_all && offer.others.isNotEmpty)
          row(
            Padding(
              padding: EdgeInsets.only(top: shown.isEmpty ? 0 : DokkiSpace.lg),
              child: OutlinedButton(
                onPressed: () => setState(() => _all = true),
                child: Text(l.kitChooseAll),
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: SizedBox(height: DokkiSpace.lg + sheetBottomInset(context)),
        ),
      ],
    );
  }
}

/// Asks which paper item [entry] is for a form, where neither its kind nor
/// its name says so. `null`: the user thought better of it.
Future<KitSlot?> askKitPlace(BuildContext context) =>
    showModalBottomSheet<KitSlot>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: DokkiMotion.sheet,
      builder: (_) => const _PlaceSheet(),
    );

class _PlaceSheet extends StatelessWidget {
  const _PlaceSheet();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: DokkiSpace.lg + sheetBottomInset(context),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DokkiSpace.gutter,
              0,
              DokkiSpace.gutter,
              DokkiSpace.sm,
            ),
            child: Text(
              l.kitWhichPlace,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          for (final (i, slot) in const [
            KitSlot.marks10,
            KitSlot.marks12,
            KitSlot.certificate,
            KitSlot.id,
          ].indexed)
            FadeSlideIn.staggered(
              i,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: DokkiSpace.gutter,
                ),
                leading: TileIcon(EntryTypeStyle.of(slot.type).icon),
                title: Text(slot.label(l)),
                onTap: () => Navigator.of(context).pop(slot),
              ),
            ),
        ],
      ),
    );
  }
}
