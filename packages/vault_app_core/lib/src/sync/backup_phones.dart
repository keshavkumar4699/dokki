/// `BackupPhones` — the other phones that share this backup (§9.8).
///
/// A deleted item's copy goes from the cloud only when each of them has the
/// deletion too. One that is gone for good would keep all those copies there
/// for ever, so the user can remove it. dokki never does that by itself: a
/// phone that has only been switched off may still need a file.
library;

import 'package:vault_domain/vault_domain.dart';

import '../context/vault_context.dart';

final class BackupPhones {
  const BackupPhones({
    required this.context,
    required this.syncState,
    required this.queue,
  });

  final VaultContext context;
  final SyncStateRepository syncState;

  /// Woken after a removal: deletions may have been waiting for that phone.
  final SyncQueuePort queue;

  /// The other phones that have a say, the one heard from last first.
  Future<Result<List<DeviceRecord>, VaultFailure>> others() =>
      syncState.listDevices().map(
        (devices) => [
          for (final device in devices)
            if (!device.isSelf && !device.isForgotten) device,
        ]..sort((a, b) => lastSeen(b).compareTo(lastSeen(a))),
      );

  /// When a phone last put something in the backup.
  static DateTime lastSeen(DeviceRecord phone) =>
      phone.lastSyncedAt ?? phone.createdAt;

  /// The user says that phone is not coming back. Should it write to the
  /// backup again after all, it is on the list again.
  Future<Result<void, VaultFailure>> remove(DeviceId id) => syncState
      .forgetDevice(id, now: context.now())
      .asyncFlatMap((_) => queue.kick());
}
