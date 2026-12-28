/// The whole "add" in one call: dokki's camera (or the phone's gallery or
/// files), the editor with the picture, and — once saved — the new entry
/// opened.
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
import '../intake/pick_files.dart';
import '../kit/kit_providers.dart';
import 'scanner_screen.dart';

export 'scan_outcome.dart' show AddFrom;

/// The kind the Add button's camera opened on last; a document first.
final lastAddKindProvider = StateProvider<EntryType>((_) => EntryType.document);

/// Where something is being added from, taken down at the start: the place
/// on the screen may be gone by the time the item is saved.
final class AddPlace {
  AddPlace.of(BuildContext context)
    : container = ProviderScope.containerOf(context, listen: false),
      // Full screen, over the tabs' bar, wherever it is called from.
      navigator = Navigator.of(context, rootNavigator: true),
      router = GoRouter.of(context),
      messenger = ScaffoldMessenger.of(context);

  final ProviderContainer container;
  final NavigatorState navigator;
  final GoRouter router;
  final ScaffoldMessengerState messenger;

  /// Opens the page of what was [saved]: it says that it is in the vault,
  /// and offers the next step (see `EntryDetailScreen`).
  void show(EditorResult saved, {FolderId? folderId}) => unawaited(
    router.push(
      Routes.entry(saved.entryId),
      extra: JustSaved(saved.message, folderId: folderId),
    ),
  );

  /// Says that it is [saved], where the user is.
  void tell(EditorResult saved) => showDone(messenger, saved.message);
}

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
  final place = AddPlace.of(context);
  final AddPlace(:container, :navigator) = place;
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
    AddFrom.files => await pickFromFiles(
      navigator,
      type: start,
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
  open ? place.show(saved, folderId: folderId) : place.tell(saved);
  return saved.entryId;
}
