/// The whole "add" in one call: dokki's camera, the editor with the shot,
/// and — once saved — the new entry opened. Shared by the Add button, a
/// new vault's welcome and a person's folder.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../routing/routes.dart';
import '../entry_detail/edit_screen.dart';
import 'scanner_screen.dart';

/// The kind the Add button's camera opened on last; a document first.
final lastAddKindProvider = StateProvider<EntryType>((_) => EntryType.document);

/// Add, from anywhere (2026-12-22): the camera opens at once — two taps
/// from any tab to a shot — then the editor, then the new entry, filed
/// under [folderId] if given.
///
/// With no [kind], the camera opens on the kind added last, and says so,
/// with Document, ID and Photo to change it above the picture (a signature
/// and a thumb impression are two more frames under Photo). A [kind] the context
/// already settled — a place in the form kit ([slot]), a person's
/// Signatures tab — opens on that kind alone.
Future<void> addAnything(
  BuildContext context, {
  FolderId? folderId,
  EntryType? kind,
  KitSlot? slot,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  // Full screen, over the tabs' bar, wherever it is called from.
  final navigator = Navigator.of(context, rootNavigator: true);
  final router = GoRouter.of(context);
  final start = kind ?? container.read<EntryType>(lastAddKindProvider);
  final outcome = await showScanner(
    navigator,
    type: start,
    several: start == EntryType.document || start == EntryType.id,
    chooseKind: kind == null,
  );
  final chosen = outcome?.type ?? start;
  if (outcome?.type != null) {
    container.read(lastAddKindProvider.notifier).state = chosen;
  }
  await editAndOpen(
    navigator: navigator,
    router: router,
    type: chosen,
    outcome: outcome,
    folderId: folderId,
    slot: slot,
  );
}

/// The editor on [outcome]'s images; once saved, the entry opens, says
/// it is in the vault and offers the next step (see `EntryDetailScreen`).
/// Nothing happens for a cancelled pick.
Future<void> editAndOpen({
  required NavigatorState navigator,
  required GoRouter router,
  required EntryType type,
  required ScanOutcome? outcome,
  FolderId? folderId,
  KitSlot? slot,
}) async {
  if (outcome == null || outcome.shots.isEmpty) {
    return;
  }
  final saved = await showEntryEditor(
    navigator,
    EditNew(type, outcome, folderId: folderId, slot: slot),
  );
  if (saved == null) {
    return;
  }
  unawaited(
    router.push(
      Routes.entry(saved.entryId),
      extra: JustSaved(saved.message, folderId: folderId),
    ),
  );
}
