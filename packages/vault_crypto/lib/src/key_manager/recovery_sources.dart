/// Which epochs a phone whose hardware key is gone is set up again from:
/// its own keyring, or the copy another phone of the vault put in Drive.
library;

import 'package:vault_domain/vault_domain.dart';

import '../error_boundary.dart';

/// The epochs to re-wrap: [local], or [keyring]'s when it is handed in.
///
/// A keyring that belongs to another vault, or lacks an epoch this phone
/// has files under, cannot set it up again: `AuthenticationFailed`, the
/// same answer as a secret that does not fit.
List<KeyEpoch> recoverySources(
  List<KeyEpoch> local,
  RecoveryKeyringBlob? keyring,
) {
  if (keyring == null) {
    if (!local.any((e) => e.isActive)) {
      throw const PersistenceException(
        KeyUnavailable(KeyUnavailableReason.keystoreInvalidated),
      );
    }
    return local;
  }
  final ours = RecoveryKeyringBlob(
    formatVersion: keyring.formatVersion,
    deviceId: keyring.deviceId,
    createdAt: keyring.createdAt,
    epochs: local,
  );
  final theirs = {for (final e in keyring.epochs) e.epoch};
  if (!keyring.isSameVaultAs(ours) ||
      !local.every((e) => theirs.contains(e.epoch)) ||
      !keyring.epochs.any((e) => e.isActive)) {
    throw const PersistenceException(AuthenticationFailed(-1));
  }
  return keyring.epochs;
}
