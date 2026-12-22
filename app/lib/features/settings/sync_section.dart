/// The Sync section of Settings: the Google Drive the vault backs up to, honest
/// status (pending, conflicts, last cycle), and a manual "Sync now". Tapping
/// the account moves the backup to another Google account.
/// The copy never claims more than the design delivers: ciphertext only,
/// freshness limits included (§8.7 T5/T13).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/backup_copy.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';
import 'merge_keys_sheet.dart';

class SyncSection extends ConsumerWidget {
  const SyncSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(syncAuthStateProvider);
    final account = ref.watch(syncAccountProvider).valueOrNull;
    final status = ref.watch(syncStatusProvider);
    final scheme = Theme.of(context).colorScheme;

    final signedIn = auth.value == CloudAuthState.signedIn;
    final syncing = status.value?.running ?? false;
    final conflicts = status.value?.openConflicts ?? 0;
    final lastError = status.value?.lastError;
    final fix = lastError == null ? null : backupFixFor(lastError);
    // The same words as the home screen's status line.
    final backup = describeBackup(
      context.l10n,
      status.valueOrNull,
      ref.read(appGraphProvider).context.now(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(context.l10n.syncTitle),
        if (!signedIn)
          // Signed in at setup, so this shows only when that grant is gone
          // (revoked or expired), or on a dev vault made without one.
          ListGroup(
            children: [
              ListTile(
                leading: const TileIcon(Icons.cloud_outlined),
                title: Text(context.l10n.syncConnect),
                subtitle: Text(context.l10n.syncConnectBody),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _connect(context, ref),
              ),
            ],
          )
        else
          ListGroup(
            children: [
              ListTile(
                leading: TileIcon(
                  syncing
                      ? Icons.cloud_sync_outlined
                      : Icons.cloud_done_outlined,
                ),
                // Whose Drive: the account chosen at first launch, and the
                // one every upload goes to. Tap to pick another.
                title: Text(account ?? context.l10n.syncConnected),
                trailing: Text(
                  context.l10n.syncSwitchAccount,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: scheme.primary),
                ),
                onTap: syncing ? null : () => _switch(context, ref, account),
                subtitle: AnimatedSwitcher(
                  duration: DokkiDuration.normal,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.centerLeft,
                    children: [...previous, ?current],
                  ),
                  child: Text(
                    key: ValueKey((backup.label, conflicts)),
                    [
                      backup.label,
                      if (conflicts > 0) context.l10n.syncConflicts(conflicts),
                    ].join(' · '),
                  ),
                ),
              ),
              // Stuck: why, what is still safe, and the one thing that
              // gets it going again.
              if (lastError != null)
                ListTile(
                  leading: TileIcon(
                    lastError is KeyEpochUnknown
                        ? Icons.key_outlined
                        : Icons.error_outline_rounded,
                    color: scheme.onErrorContainer,
                    background: scheme.errorContainer,
                  ),
                  title: Text(
                    lastError is KeyEpochUnknown
                        ? context.l10n.syncKeysRotatedTitle
                        : describeFailure(context.l10n, lastError).title,
                  ),
                  subtitle: Text(
                    lastError is KeyEpochUnknown
                        ? context.l10n.syncKeysRotatedBody
                        : [
                            describeFailure(context.l10n, lastError).detail,
                            ?describeFailure(context.l10n, lastError).safe,
                          ].join(' '),
                  ),
                  trailing: switch (fix) {
                    null => null,
                    BackupFix.mergeKeys => const Icon(
                      Icons.chevron_right_rounded,
                    ),
                    final fix => TextButton(
                      onPressed: syncing ? null : () => _fix(context, ref, fix),
                      child: Text(
                        fix == BackupFix.signIn
                            ? context.l10n.failureActionSignIn
                            : context.l10n.failureActionRetry,
                      ),
                    ),
                  },
                  onTap: fix == BackupFix.mergeKeys
                      ? () => showMergeKeysSheet(context)
                      : null,
                ),
              ListTile(
                leading: const TileIcon(Icons.sync_rounded),
                title: Text(context.l10n.syncNow),
                subtitle: Text(context.l10n.syncNowBody),
                enabled: !syncing,
                onTap: () =>
                    ref.read(appGraphProvider).sync.syncNow(sealNow: true),
              ),
            ],
          ),
      ],
    );
  }

  /// What gets a stuck backup going: sign in again, or simply try now.
  Future<void> _fix(BuildContext context, WidgetRef ref, BackupFix fix) =>
      switch (fix) {
        BackupFix.signIn => _connect(context, ref),
        BackupFix.mergeKeys => showMergeKeysSheet(context),
        BackupFix.retry =>
          ref.read(appGraphProvider).sync.syncNow(sealNow: true).then((_) {}),
      };

  /// Asks first — the whole vault goes up to the account picked, and the
  /// old account's backup is left as it is — then opens the chooser.
  Future<void> _switch(
    BuildContext context,
    WidgetRef ref,
    String? current,
  ) async {
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.syncSwitchTitle),
        content: Text(
          current == null
              ? context.l10n.syncSwitchBodyUnknown
              : context.l10n.syncSwitchBody(current),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.syncSwitchChoose),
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
    ref
      ..invalidate(syncAuthStateProvider)
      ..invalidate(syncAccountProvider);
    if (!context.mounted) {
      return;
    }
    result.fold(
      (email) {
        showDone(
          ScaffoldMessenger.of(context),
          context.l10n.syncSwitchedTo(email),
          icon: Icons.cloud_done_outlined,
        );
        // The new account starts empty: carry everything up now.
        graph.sync.syncNow(sealNow: true);
      },
      (failure) {
        if (failure is! OperationCancelled) {
          showFailureSnack(context, failure);
        }
      },
    );
  }

  Future<void> _connect(BuildContext context, WidgetRef ref) async {
    final graph = ref.read(appGraphProvider);
    final result = await graph.syncLink.connect(
      deviceId: graph.context.deviceId,
    );
    ref
      ..invalidate(syncAuthStateProvider)
      ..invalidate(syncAccountProvider);
    if (!context.mounted) {
      return;
    }
    result.fold(
      (_) {
        // The first cycle carries the vault's whole history up: seal the
        // open segment now rather than in five minutes.
        graph.sync.syncNow(sealNow: true);
      },
      (failure) {
        // Backing out of the account chooser is not an error.
        if (failure is! OperationCancelled) {
          showFailureSnack(context, failure);
        }
      },
    );
  }
}
