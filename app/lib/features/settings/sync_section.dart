/// The Sync section of Settings: the Google Drive the vault backs up to, honest
/// status (pending, conflicts, last cycle), and a manual "Sync now".
/// The copy never claims more than the design delivers: ciphertext only,
/// freshness limits included (§8.7 T5/T13).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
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
    final pending = status.value?.pendingOps ?? 0;
    final conflicts = status.value?.openConflicts ?? 0;
    final lastCycle = status.value?.lastCycleAt;
    final lastError = status.value?.lastError;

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
                // one every upload goes to.
                title: Text(account ?? context.l10n.syncConnected),
                subtitle: AnimatedSwitcher(
                  duration: DokkiDuration.normal,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.centerLeft,
                    children: [...previous, ?current],
                  ),
                  child: Text(
                    key: ValueKey((syncing, pending, conflicts, lastCycle)),
                    switch ((syncing, pending, conflicts)) {
                      (true, _, _) => context.l10n.syncSyncing,
                      (_, final p, final c) when p > 0 && c > 0 =>
                        context.l10n.syncPendingConflicts(p, c),
                      (_, final p, _) when p > 0 => context.l10n.syncPending(p),
                      (_, _, final c) when c > 0 => context.l10n.syncConflicts(
                        c,
                      ),
                      _ =>
                        lastCycle == null
                            ? context.l10n.syncWaitingFirst
                            : context.l10n.syncUpToDate(
                                relativeTime(
                                  context.l10n,
                                  lastCycle,
                                  ref.read(appGraphProvider).context.now(),
                                ),
                              ),
                    },
                  ),
                ),
              ),
              // Keys were rotated on another device: sync stops here until
              // this phone holds the newer epochs (§8.6 with sync).
              if (lastError is KeyEpochUnknown)
                ListTile(
                  leading: TileIcon(
                    Icons.key_outlined,
                    color: scheme.onErrorContainer,
                    background: scheme.errorContainer,
                  ),
                  title: Text(context.l10n.syncKeysRotatedTitle),
                  subtitle: Text(context.l10n.syncKeysRotatedBody),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showMergeKeysSheet(context),
                )
              else if (lastError != null)
                ListTile(
                  leading: TileIcon(
                    Icons.error_outline_rounded,
                    color: scheme.onErrorContainer,
                    background: scheme.errorContainer,
                  ),
                  title: Text(
                    describeFailure(context.l10n, lastError).detail,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: scheme.error),
                  ),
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
