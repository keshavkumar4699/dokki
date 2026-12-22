/// One tap from an item to the file a form wants: made in the size picked
/// for it, named as the user named it, in Downloads or in the share sheet.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/feedback.dart';
import '../../l10n/l10n.dart';
import '../capture_import/capture_flow.dart';
import '../exporting/deliver.dart';
import 'kit_copy.dart';
import 'kit_providers.dart';

/// Makes item [id]'s file in [size] and saves it to Downloads as [title].
/// `true` once it is there; a failure has been said by then, with its way
/// out.
Future<bool> downloadForForm(
  BuildContext context,
  WidgetRef ref,
  EntryId id, {
  required String title,
  required KitSize size,
}) async {
  final made = await _make(
    context,
    ref,
    id,
    size,
    again: () => downloadForForm(context, ref, id, title: title, size: size),
  );
  return made != null &&
      context.mounted &&
      await saveExportToDownloads(context, ref, made, title: title);
}

/// Makes item [id]'s file in [size] and opens the share sheet on it.
Future<bool> shareForForm(
  BuildContext context,
  WidgetRef ref,
  EntryId id, {
  required String title,
  required KitSize size,
}) async {
  final made = await _make(
    context,
    ref,
    id,
    size,
    again: () => shareForForm(context, ref, id, title: title, size: size),
  );
  return made != null &&
      context.mounted &&
      await shareExport(context, ref, made, title: title);
}

/// Shares [entry] in the size picked for its kind — the Share button on a
/// card, where there is no size on show.
Future<bool> shareEntry(
  BuildContext context,
  WidgetRef ref,
  VaultEntrySummary entry,
) => shareForForm(
  context,
  ref,
  entry.id,
  title: titleOf(context.l10n, entry),
  size: ref.readKitSize(sizeSlotOf(entry.type, entry.title, entry.tags)),
);

/// Everything in [kit] at once, each in its own size and under its own
/// name.
Future<bool> downloadKit(
  BuildContext context,
  WidgetRef ref,
  FormKit kit,
) async {
  final l = context.l10n;
  final titles = <ExportId, String>{};
  for (final slot in KitSlot.values) {
    final entry = kit[slot];
    if (entry == null) {
      continue;
    }
    final made = await _make(
      context,
      ref,
      entry.id,
      ref.readKitSize(slot),
      again: () => downloadKit(context, ref, kit),
    );
    if (made == null || !context.mounted) {
      return false;
    }
    for (final id in made) {
      titles[id] = titleOf(l, entry);
    }
  }
  return titles.isNotEmpty &&
      await saveExportToDownloads(
        context,
        ref,
        titles.keys.toList(),
        titles: titles,
      );
}

/// Opens the camera on what [slot] needs; the item is saved for that
/// place, and for [folderId]'s person if given.
Future<void> scanForKit(
  BuildContext context,
  KitSlot slot, {
  FolderId? folderId,
}) => addAnything(context, folderId: folderId, kind: slot.type, slot: slot);

Future<List<ExportId>?> _make(
  BuildContext context,
  WidgetRef ref,
  EntryId id,
  KitSize size, {
  required Future<bool> Function() again,
}) async {
  final made = await ref.read(appGraphProvider).exports.forKit(id, size);
  if (!context.mounted) {
    return null;
  }
  ref.invalidate(exportHistoryProvider(id));
  switch (made) {
    case Ok(:final value):
      return [for (final result in value) result.id];
    case Err(:final error):
      showFailureSnack(context, error, onRetry: () => unawaited(again()));
      return null;
  }
}
