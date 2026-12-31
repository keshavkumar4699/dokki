/// Where a vault keeps its own recovery secret (ADR 0011): the long random
/// key dokki makes at setup, which opens the keyring's recovery wraps.
///
/// It lives inside the encrypted database, so only an open vault can read
/// it, and never in the op log: every phone of the vault reads it from the
/// keyring in Drive instead.
library;

import '../failures/vault_failure.dart';
import '../result.dart';
import '../security/key_epoch.dart';

abstract interface class RecoverySecretStore {
  /// `Ok(null)` until this vault has one: it was made with a PIN or
  /// recovery words, or setup was cut short.
  Future<Result<RecoverySecret?, VaultFailure>> load();

  Future<Result<void, VaultFailure>> save(RecoverySecret secret);
}
