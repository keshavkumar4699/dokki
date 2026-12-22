/// The backup, at the top of Settings: whose Google Drive it goes to, how
/// far along it is, what is stuck and the one thing that gets it going,
/// and "Back up now".
///
/// The copy never claims more than the design delivers (ADR 0011):
/// everything goes up encrypted, and the Google account is what opens it
/// again — so that account is worth protecting, and dokki says so.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/backup_copy.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/action_button.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/google_mark.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import 'backup_actions.dart';

class SyncSection extends ConsumerWidget {
  const SyncSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn =
        ref.watch(syncAuthStateProvider).value == CloudAuthState.signedIn;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.gutter),
      child: AnimatedSize(
        duration: DokkiDuration.normal,
        alignment: Alignment.topCenter,
        child: signedIn ? const _Connected() : const _Off(),
      ),
    );
  }
}

/// Signed in at setup, so this shows only when that grant is gone (revoked
/// or expired), or on a dev vault made without one.
class _Off extends ConsumerWidget {
  const _Off();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return DokkiPanel(
      tone: PanelTone.haze,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.syncConnect, style: text.titleLarge),
          const SizedBox(height: DokkiSpace.xs),
          Text(
            l.syncConnectBody,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: DokkiSpace.lg),
          FilledButton.icon(
            onPressed: () => connectBackup(context, ref),
            icon: const GoogleMark(),
            label: Text(l.onboardingContinueWithGoogle),
          ),
        ],
      ),
    );
  }
}

class _Connected extends ConsumerWidget {
  const _Connected();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final account = ref.watch(syncAccountProvider).valueOrNull;
    final status = ref.watch(syncStatusProvider).valueOrNull;
    final syncing = status?.running ?? false;
    final conflicts = status?.openConflicts ?? 0;
    final lastError = status?.lastError;
    // The same words as Home.
    final backup = describeBackup(
      l,
      status,
      ref.read(appGraphProvider).context.now(),
    );
    return DokkiPanel(
      tone: PanelTone.haze,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PageTitle(l.homeBackupTitle, style: text.titleLarge),
                    const SizedBox(height: 2),
                    // Whose Drive: the account chosen at first launch, and
                    // the one every upload goes to.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        account ?? l.syncConnected,
                        maxLines: 1,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: syncing
                    ? null
                    : () => switchBackupAccount(context, ref, account),
                child: Text(l.syncSwitchAccount),
              ),
            ],
          ),
          const SizedBox(height: DokkiSpace.md),
          Row(
            children: [
              Icon(
                backup.icon,
                size: 22,
                color: backup.tone == BackupTone.blocked
                    ? scheme.error
                    : DokkiColors.sky,
              ),
              const SizedBox(width: DokkiSpace.md),
              Expanded(
                child: AnimatedSwitcher(
                  duration: DokkiDuration.normal,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: AlignmentDirectional.centerStart,
                    children: [...previous, ?current],
                  ),
                  child: Text(
                    key: ValueKey((backup.label, conflicts)),
                    [
                      backup.label,
                      if (conflicts > 0) l.syncConflicts(conflicts),
                    ].join(' · '),
                    style: text.bodyMedium,
                  ),
                ),
              ),
            ],
          ),
          // Stuck: why, what is still safe, and the one thing that gets it
          // going again.
          if (lastError != null) ...[
            const SizedBox(height: DokkiSpace.md),
            _Stuck(error: lastError, busy: syncing),
          ],
          const SizedBox(height: DokkiSpace.lg),
          ActionButton(
            label: l.syncNow,
            icon: Icons.cloud_upload_rounded,
            doneLabel: l.backupJustNow,
            onPressed: syncing
                ? null
                : () async {
                    final done = await ref
                        .read(appGraphProvider)
                        .sync
                        .syncNow(sealNow: true);
                    return done.okOrNull == SyncCycleOutcome.done;
                  },
          ),
          const SizedBox(height: DokkiSpace.md),
          Text(
            l.syncRestoreNote,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _Stuck extends ConsumerWidget {
  const _Stuck({required this.error, required this.busy});

  final VaultFailure error;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final rotated = error is KeyEpochUnknown;
    final copy = describeFailure(l, error);
    final fix = backupFixFor(error);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(DokkiRadius.tile),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rotated ? l.syncKeysRotatedTitle : copy.title,
                    style: text.titleSmall?.copyWith(
                      color: scheme.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    rotated
                        ? l.syncKeysRotatedBody
                        : [copy.detail, ?copy.safe].join(' '),
                    style: text.bodySmall?.copyWith(
                      color: scheme.onErrorContainer,
                    ),
                  ),
                ],
              ),
            ),
            if (fix != null)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: scheme.onErrorContainer,
                ),
                onPressed: busy ? null : () => fixBackup(context, ref, fix),
                child: Text(switch (fix) {
                  BackupFix.signIn => l.failureActionSignIn,
                  BackupFix.mergeKeys => l.mergeKeysUpdate,
                  BackupFix.otherAccount => l.syncSwitchChoose,
                  BackupFix.retry => l.failureActionRetry,
                }),
              ),
          ],
        ),
      ),
    );
  }
}
