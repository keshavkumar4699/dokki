/// The other phones in this backup, under the backup itself (§9.8).
///
/// What is deleted here leaves Google Drive only when each of them has
/// deleted it too, so one that is lost, sold or replaced has to come off
/// the list. The user does that; dokki cannot tell a phone that is gone
/// from one in a drawer. With one phone, the usual case, nothing shows.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';
import 'backup_actions.dart';

class BackupPhonesSection extends ConsumerWidget {
  const BackupPhonesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn =
        ref.watch(syncAuthStateProvider).value == CloudAuthState.signedIn;
    final phones = ref.watch(backupPhonesProvider).valueOrNull ?? const [];
    if (!signedIn || phones.isEmpty) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    final theme = Theme.of(context);
    final now = ref.read(appGraphProvider).context.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l.backupPhonesTitle),
        ListGroup(
          children: [
            for (final phone in phones)
              _Phone(
                // The name that phone gives itself at the foot of its own
                // Settings.
                name: l.settingsDevice(shortDeviceId(phone.id)),
                last: l.backupPhoneLast(
                  relativeTime(l, BackupPhones.lastSeen(phone), now),
                ),
                onRemove: () => removeBackupPhone(context, ref, phone),
              ),
            ListTile(
              leading: const TileIcon(Icons.auto_delete_rounded),
              title: Text(
                l.backupPhonesNote(tombstoneTtl.inDays),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Phone extends StatelessWidget {
  const _Phone({
    required this.name,
    required this.last,
    required this.onRemove,
  });

  final String name;
  final String last;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return ListTile(
      leading: const TileIcon(Icons.smartphone_rounded),
      // The button stands beside the words; where a long language or large
      // text leaves no room for both, under them.
      title: OverflowBar(
        alignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name),
              Text(
                last,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: onRemove,
            child: Text(
              l.detailRemove,
              // Which one, for whoever hears the list instead of seeing it.
              semanticsLabel: '${l.detailRemove}: $name',
            ),
          ),
        ],
      ),
    );
  }
}
