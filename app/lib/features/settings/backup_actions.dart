/// Turning the backup on, getting a stuck one going, moving it to another
/// account — the same few steps from Home and from Settings — and taking a
/// phone off it.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/backup_copy.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';
import 'merge_keys_sheet.dart';

/// One tap: the Google account chooser, and then the whole vault starts
/// going up.
Future<void> connectBackup(BuildContext context, WidgetRef ref) async {
  final graph = ref.read(appGraphProvider);
  final result = await graph.syncLink.connect(deviceId: graph.context.deviceId);
  _refresh(ref);
  if (!context.mounted) {
    return;
  }
  result.fold(
    // The first cycle carries the vault's whole history up: seal the open
    // segment now rather than in five minutes.
    (_) => unawaited(graph.sync.syncNow(sealNow: true)),
    (failure) => _say(context, failure),
  );
}

/// What gets a stuck backup going: sign in again, bring the keys up to
/// date, pick another account, or simply try now.
Future<void> fixBackup(
  BuildContext context,
  WidgetRef ref,
  BackupFix fix,
) async {
  switch (fix) {
    case BackupFix.signIn:
      await connectBackup(context, ref);
    case BackupFix.mergeKeys:
      await showMergeKeysSheet(context);
    case BackupFix.otherAccount:
      await switchBackupAccount(
        context,
        ref,
        ref.read(syncAccountProvider).valueOrNull,
      );
    case BackupFix.retry:
      await ref.read(appGraphProvider).sync.syncNow(sealNow: true);
  }
}

/// Asks first — the whole vault goes up to the account picked, and the
/// old account's backup is left as it is — then opens the chooser.
Future<void> switchBackupAccount(
  BuildContext context,
  WidgetRef ref,
  String? current,
) async {
  final l = context.l10n;
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => QuestionDialog(
      title: l.syncSwitchTitle,
      message: current == null
          ? l.syncSwitchBodyUnknown
          : l.syncSwitchBody(current),
      answers: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.syncSwitchChoose),
        ),
      ],
    ),
  );
  if (!(go ?? false) || !context.mounted) {
    return;
  }
  final graph = ref.read(appGraphProvider);
  final result = await graph.syncLink.switchAccount(
    deviceId: graph.context.deviceId,
  );
  _refresh(ref);
  if (!context.mounted) {
    return;
  }
  result.fold((email) {
    showDone(
      ScaffoldMessenger.of(context),
      l.syncSwitchedTo(email),
      icon: Icons.cloud_done_outlined,
    );
    // The new account starts empty: carry everything up now.
    unawaited(graph.sync.syncNow(sealNow: true));
  }, (failure) => _say(context, failure));
}

/// Asks first — only the user knows that a phone is not coming back —
/// then takes it off the list: what is deleted here no longer waits for
/// it before leaving Google Drive (§9.8).
Future<void> removeBackupPhone(
  BuildContext context,
  WidgetRef ref,
  DeviceRecord phone,
) async {
  final l = context.l10n;
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => QuestionDialog(
      title: l.backupPhoneRemoveTitle,
      message: l.backupPhoneRemoveBody,
      answers: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.detailRemove),
        ),
      ],
    ),
  );
  if (!(go ?? false) || !context.mounted) {
    return;
  }
  final result = await ref.read(appGraphProvider).backupPhones.remove(phone.id);
  if (!context.mounted) {
    return;
  }
  ref.invalidate(backupPhonesProvider);
  result.fold(
    (_) => showDone(ScaffoldMessenger.of(context), l.backupPhoneRemoved),
    (failure) => showFailureSnack(context, failure),
  );
}

void _refresh(WidgetRef ref) => ref
  ..invalidate(syncAuthStateProvider)
  ..invalidate(syncAccountProvider);

/// Backing out of the account chooser is not an error.
void _say(BuildContext context, VaultFailure failure) {
  if (failure is! OperationCancelled) {
    showFailureSnack(context, failure);
  }
}
