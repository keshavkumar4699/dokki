/// The whole "add" in one call: dokki's camera (or the phone's gallery),
/// the editor with the picture, and — once saved — the new entry opened.
/// Shared by the Add button, the form kits and a person's folder.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/feedback.dart';
import '../../routing/routes.dart';
import '../entry_detail/edit_screen.dart';
import '../kit/kit_providers.dart';
import 'scanner_screen.dart';

/// The kind the Add button's camera opened on last; a document first.
final lastAddKindProvider = StateProvider<EntryType>((_) => EntryType.document);

/// Where a new item comes from. The camera has the gallery on it as well;
/// this is the way straight there.
enum AddFrom { camera, gallery }

/// Add, from anywhere (2026-12-22): the camera opens at once — two taps
/// from any tab to a shot — then the editor, then the new entry, filed
/// under [folderId] if given.
///
/// With no [kind], the camera opens on the kind added last, and says so,
/// with Document, ID and Photo to change it above the picture (a signature
/// and a thumb impression are two more frames under Photo). A [kind] the context
/// already settled — a place in the form kit ([slot]), a person's
/// Signatures tab — opens on that kind alone.
///
/// What is added for a [slot] is in that place of the kit — [folderId]'s,
/// or the user's own — once saved: the one way in, beside choosing an item
/// that is there already. With [open] off, the user is back where they
/// started, instead of on the new entry's page.
///
/// The new entry, or `null` when nothing was added.
Future<EntryId?> addAnything(
  BuildContext context, {
  FolderId? folderId,
  EntryType? kind,
  KitSlot? slot,
  AddFrom from = AddFrom.camera,
  bool open = true,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  // Full screen, over the tabs' bar, wherever it is called from.
  final navigator = Navigator.of(context, rootNavigator: true);
  final router = GoRouter.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final start = kind ?? container.read<EntryType>(lastAddKindProvider);
  final outcome = switch (from) {
    AddFrom.camera => await showScanner(
      navigator,
      type: start,
      several: start == EntryType.document || start == EntryType.id,
      chooseKind: kind == null,
    ),
    AddFrom.gallery => await pickFromGallery(
      container.read(imageSourcePickerProvider),
      most: mostPicturesOf(start),
    ),
  };
  if (outcome == null || outcome.shots.isEmpty) {
    return null;
  }
  final chosen = outcome.type ?? start;
  if (outcome.type != null) {
    container.read(lastAddKindProvider.notifier).state = chosen;
  }
  if (!navigator.mounted) {
    await outcome.discard?.call();
    return null;
  }
  final saved = await showEntryEditor(
    navigator,
    EditNew(chosen, outcome, folderId: folderId, slot: slot),
  );
  if (saved == null) {
    return null;
  }
  if (slot != null) {
    // The one that had this place leaves it, or it would be back by itself
    // when the new one is deleted. The new one counts either way.
    unawaited(
      container
          .read(appGraphProvider)
          .kitPlaces
          .clear(
            slot,
            person: folderId,
            own: container.read(ownFoldersProvider),
            except: saved.entryId,
          ),
    );
  }
  if (!open) {
    showDone(messenger, saved.message);
    return saved.entryId;
  }
  // The new entry says it is in the vault and offers the next step (see
  // `EntryDetailScreen`).
  unawaited(
    router.push(
      Routes.entry(saved.entryId),
      extra: JustSaved(saved.message, folderId: folderId),
    ),
  );
  return saved.entryId;
}
