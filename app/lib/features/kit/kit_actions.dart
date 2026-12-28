/// One tap from an item to the file a form wants — made in the size picked
/// for it, named as the user named it, in Downloads or in the share
/// sheet — and what fills the kit: the camera, the phone's gallery, or an
/// item that is in dokki already.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final done = await fetchForForm(
    context,
    ref,
    id,
    title: title,
    size: size,
    onRetry: () =>
        unawaited(downloadForForm(context, ref, id, title: title, size: size)),
  );
  if (done == null || !context.mounted) {
    return false;
  }
  sayDownloaded(
    context,
    done.names,
    onShare: () =>
        unawaited(shareExport(context, ref, done.exports, title: title)),
  );
  return true;
}

/// A download that is done: the files' names in Downloads, and the exports
/// they are copies of.
typedef Fetched = ({List<ExportId> exports, List<String> names});

/// [downloadForForm] that keeps its success to itself, for one of several
/// in a row. `null`: it did not work, which has been said.
Future<Fetched?> fetchForForm(
  BuildContext context,
  WidgetRef ref,
  EntryId id, {
  required String title,
  required KitSize size,
  required VoidCallback onRetry,
}) async {
  final made = await _make(context, ref, id, size, onRetry: onRetry);
  if (made == null || !context.mounted) {
    return null;
  }
  final names = await writeToDownloads(
    context,
    ref,
    made,
    title: title,
    onRetry: onRetry,
  );
  return names == null ? null : (exports: made, names: names);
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
    onRetry: () =>
        unawaited(shareForForm(context, ref, id, title: title, size: size)),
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

Future<List<ExportId>?> _make(
  BuildContext context,
  WidgetRef ref,
  EntryId id,
  KitSize size, {
  required VoidCallback onRetry,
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
      showFailureSnack(context, error, onRetry: onRetry);
      return null;
  }
}

// ── Filling a kit ───────────────────────────────────────────────────────

/// Gets something new for [slot] of [person]'s kit (the user's own for
/// `null`) from the camera or the gallery. Once saved it is in the kit;
/// its page then opens, unless [open] is off.
Future<void> addForKit(
  BuildContext context,
  KitSlot slot, {
  FolderId? person,
  AddFrom from = AddFrom.camera,
  bool open = true,
}) => addAnything(
  context,
  folderId: person,
  kind: slot.type,
  slot: slot,
  from: from,
  open: open,
);

/// Puts item [id] into [slot] of [person]'s kit and says so, with Undo.
Future<void> putInKit(
  BuildContext context,
  WidgetRef ref,
  EntryId id,
  KitSlot slot, {
  FolderId? person,
}) => _changeKit(
  context,
  ref,
  slot,
  person,
  message: context.l10n.kitPut(slot.label(context.l10n)),
  icon: Icons.check_circle_outline_rounded,
  to: id,
);

/// Empties [slot] of [person]'s kit and says so, with Undo. The item stays
/// among the files.
Future<void> takeOutOfKit(
  BuildContext context,
  WidgetRef ref,
  KitSlot slot, {
  FolderId? person,
}) => _changeKit(
  context,
  ref,
  slot,
  person,
  message: context.l10n.kitTakenOut,
  icon: Icons.remove_circle_outline_rounded,
  to: null,
);

Future<void> _changeKit(
  BuildContext context,
  WidgetRef ref,
  KitSlot slot,
  FolderId? person, {
  required String message,
  required IconData icon,
  required EntryId? to,
}) async {
  // Undo may come after the page it was done on has closed.
  final l = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final openSettings = openSettingsFrom(context);
  final places = ref.read(appGraphProvider).kitPlaces;
  final own = ref.read(ownFoldersProvider);
  final before = ref.read(kitProvider(person))[slot]?.id;

  Future<Result<void, VaultFailure>> hold(EntryId? id) => id == null
      ? places.clear(slot, person: person, own: own)
      : places.put(id, slot, person: person, own: own);

  Future<void> run() async {
    final done = await hold(to);
    if (done case Err(:final error)) {
      showFailure(
        messenger,
        l,
        error,
        onRetry: () => unawaited(run()),
        openSettings: openSettings,
      );
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    showDone(
      messenger,
      message,
      icon: icon,
      nextLabel: l.commonUndo,
      onNext: () async {
        final back = await hold(before);
        if (back case Err(:final error)) {
          showFailure(messenger, l, error, openSettings: openSettings);
        }
      },
    );
  }

  await run();
}
