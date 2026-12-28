/// Getting an exported file out of the vault: into the phone's Downloads,
/// or through the share sheet (2026-12-22).
///
/// Either way the file carries the name the user gave the item, and every
/// share takes a line along that says where dokki can be had.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/sounds.dart';
import '../../l10n/l10n.dart';

/// dokki's own page in the Play Store.
const playStoreUrl =
    'https://play.google.com/store/apps/details?id=com.sweatik2.dokki';

/// Writes exports into the phone's Downloads under their items' names and
/// says where they went, with Share as the next step. The copy is
/// plaintext from then on — the button that calls this says so — and the
/// share cache is swept as usual afterwards.
///
/// `true` once the files are there.
Future<bool> saveExportToDownloads(
  BuildContext context,
  WidgetRef ref,
  List<ExportId> exportIds, {
  String? title,
}) async {
  final names = await writeToDownloads(
    context,
    ref,
    exportIds,
    title: title,
    onRetry: () =>
        unawaited(saveExportToDownloads(context, ref, exportIds, title: title)),
  );
  if (names == null || !context.mounted) {
    return false;
  }
  sayDownloaded(
    context,
    names,
    onShare: () =>
        unawaited(shareExport(context, ref, exportIds, title: title)),
  );
  return true;
}

/// The writing alone: the files' names, or `null` when it did not work —
/// which has been said by then, with [onRetry] as the way on.
Future<List<String>?> writeToDownloads(
  BuildContext context,
  WidgetRef ref,
  List<ExportId> exportIds, {
  required VoidCallback onRetry,
  String? title,
}) async {
  final prepared = await ref
      .read(appGraphProvider)
      .prepareShare(exportIds, title: title);
  if (!context.mounted) {
    return null;
  }
  if (prepared case Err(:final error)) {
    showFailureSnack(context, error, onRetry: onRetry);
    return null;
  }
  final handle = prepared.okOrNull!;
  final save = handle.saveToDownloads;
  if (save == null) {
    await handle.discard();
    if (context.mounted) {
      showDone(
        ScaffoldMessenger.of(context),
        context.l10n.downloadsUnavailable,
        icon: Icons.info_outline_rounded,
        nextLabel: context.l10n.exportShareInstead,
        onNext: () =>
            unawaited(shareExport(context, ref, exportIds, title: title)),
      );
    }
    return null;
  }
  final saved = await save();
  // The file is in Downloads now; the share-cache copy has done its job
  // either way.
  await handle.discard();
  if (!context.mounted) {
    return null;
  }
  switch (saved) {
    case Ok(value: final names):
      return names;
    case Err(:final error):
      showFailureSnack(context, error, onRetry: onRetry);
      return null;
  }
}

/// Says that [names] are in Downloads: a sound, a message, and Share as
/// the next step.
void sayDownloaded(
  BuildContext context,
  List<String> names, {
  required VoidCallback onShare,
}) {
  unawaited(HapticFeedback.mediumImpact());
  playSound(context, DokkiSound.done);
  showDone(
    ScaffoldMessenger.of(context),
    names.length == 1
        ? context.l10n.downloadsSaved(names.single)
        : context.l10n.downloadsSavedMany(names.length),
    icon: Icons.download_done_rounded,
    nextLabel: context.l10n.commonShare,
    onNext: onShare,
  );
}

/// Decrypts exports into the share cache and hands them to the system
/// share sheet, under their items' names and with dokki's Play Store link
/// as the caption. A file nobody took is discarded at once; a delivered
/// one is left for the lifecycle sweep, since the receiver may still be
/// reading it when the sheet closes (§7.1).
///
/// `true` once an app took them.
Future<bool> shareExport(
  BuildContext context,
  WidgetRef ref,
  List<ExportId> exportIds, {
  String? title,
  Map<ExportId, String>? titles,
}) async {
  void again() => unawaited(
    shareExport(context, ref, exportIds, title: title, titles: titles),
  );
  final prepared = await ref
      .read(appGraphProvider)
      .prepareShare(exportIds, title: title, titles: titles);
  if (!context.mounted) {
    return false;
  }
  if (prepared case Err(:final error)) {
    showFailureSnack(context, error, onRetry: again);
    return false;
  }
  final handle = prepared.okOrNull!;
  final shown = await handle.present(
    text: context.l10n.shareCaption(playStoreUrl),
  );
  final delivered = shown.okOrNull ?? false;
  if (!delivered) {
    await handle.discard();
  }
  if (!context.mounted) {
    return delivered;
  }
  if (shown case Err(:final error)) {
    showFailureSnack(context, error, onRetry: again);
  } else if (delivered) {
    playSound(context, DokkiSound.done);
  }
  return delivered;
}

/// Tells someone about dokki: words and the Play Store link, through the
/// same share sheet.
Future<void> shareDokki(BuildContext context, WidgetRef ref) async {
  final shown = await ref
      .read(appBootProvider)
      .shareText(context.l10n.shareAppText(playStoreUrl));
  if (!context.mounted) {
    return;
  }
  if (shown case Err(:final error)) {
    showFailureSnack(
      context,
      error,
      onRetry: () => unawaited(shareDokki(context, ref)),
    );
  }
}
