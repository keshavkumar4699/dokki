/// The whole "add" in one call: dokki's camera, the editor with the shot,
/// and — once saved — the new entry opened. Shared by the Add button, a
/// new vault's welcome and a person's folder.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
/// With no [kind], the camera opens on the kind added last, with Photo,
/// ID and Document one tap apart on its strip (a signature or a thumb
/// impression is a Photo there: its size is picked when cropping or
/// exporting). A [kind] the context already settled — a welcome tile, a
/// person's Signatures tab — opens on that kind alone.
Future<void> addAnything(
  BuildContext context, {
  FolderId? folderId,
  EntryType? kind,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final navigator = Navigator.of(context);
  final router = GoRouter.of(context);
  final start = kind ?? container.read<EntryType>(lastAddKindProvider);
  final outcome = await showScanner(
    navigator,
    type: start,
    pickMany: start == EntryType.document,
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
}) async {
  if (outcome == null || outcome.sources.isEmpty) {
    return;
  }
  final saved = await showEntryEditor(
    navigator,
    EditNew(type, outcome, folderId: folderId),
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
