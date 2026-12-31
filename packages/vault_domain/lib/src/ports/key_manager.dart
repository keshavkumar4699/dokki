/// `KeyManager` port (§8).
///
/// The master key NEVER leaves the native side. This interface exposes
/// `unlock()`, `lock()`, `isUnlocked`, `rotate()` — and nothing that
/// returns bytes.
///
/// There is no app PIN: the device wrap opens only after the phone's own
/// authentication (fingerprint, face, or the screen-lock PIN / pattern /
/// password), which the backend asks for itself. The recovery passphrase
/// is the second way in, for a new phone or a changed screen lock. dokki
/// makes it itself and keeps it with the backup (ADR 0011); in a vault
/// from before that it is a PIN or six words the user chose.
library;

import '../failures/vault_failure.dart';
import '../ids.dart';
import '../result.dart';
import '../security/key_epoch.dart';
import '../security/lock_state.dart';

abstract interface class KeyManager {
  bool get isUnlocked;

  LockState get lockState;

  /// The active key epoch, or `null` before the vault exists.
  int? get activeKeyEpoch;

  /// Creates a fresh vault: generates MK, wraps it under the device key
  /// (Keystore, behind the phone's authentication) and under the recovery
  /// passphrase (Argon2id), stores epoch 1, and unlocks.
  Future<Result<void, VaultFailure>> createVault({
    required String recoveryPassphrase,
  });

  /// Unlocks after the phone's own authentication, which the backend
  /// always asks for. A dismissed prompt is `OperationCancelled`; a
  /// device key the phone has thrown away (screen lock removed or changed)
  /// is `KeystoreInvalidated` — answered with [recoverOnThisDevice].
  Future<Result<void, VaultFailure>> unlock();

  /// Re-creates this phone's device wrap from the local keyring's
  /// recovery form, after the hardware key was invalidated, and unlocks.
  /// A wrong passphrase is `AuthenticationFailed`.
  ///
  /// With [keyring] the recovery forms come from there instead: the copy
  /// in Drive, when another phone published it last and its secret is not
  /// the one this phone's own copy opens with. It must be this vault's and
  /// hold every epoch this phone has, or it is `AuthenticationFailed` too.
  Future<Result<void, VaultFailure>> recoverOnThisDevice({
    required String recoveryPassphrase,
    RecoveryKeyringBlob? keyring,
  });

  /// Locks immediately: the native session zeroes the MK.
  Future<Result<void, VaultFailure>> lock();

  /// Verifies the recovery passphrase against the stored recovery blob.
  Future<Result<bool, VaultFailure>> verifyRecoveryPassphrase(
    String passphrase,
  );

  /// Rewraps the recovery blob with a NEW passphrase (requires unlocked).
  Future<Result<void, VaultFailure>> changeRecoveryPassphrase(
    String newPassphrase,
  );

  /// §8.6 steps 1–3: a new master key under a new epoch. Every older
  /// epoch stays readable until the rewrap job finishes (it rewrites
  /// DEKs, not bodies, so rotation is a metadata pass, not a re-encrypt).
  ///
  /// The passphrase wraps MK' under a fresh recovery salt and is verified
  /// against the current epoch BEFORE anything is stored: a mistyped one
  /// would leave the new epoch recoverable only with a passphrase the user
  /// never knew. The device wrap needs the phone's authentication.
  Future<Result<void, VaultFailure>> rotate({
    required String recoveryPassphrase,
  });

  /// §8.6 step 4: rewrap a blob DEK from [fromEpoch] to [toEpoch] under
  /// the same purpose key. Used only by the rotation job; the DEK never
  /// leaves the key backend.
  Future<Result<List<int>, VaultFailure>> rewrapDek({
    required List<int> wrappedDek,
    required int fromEpoch,
    required int toEpoch,
    required int purpose,
  });

  /// The keyring blob for cloud backup / new-device bootstrap (§9.9).
  Future<Result<RecoveryKeyringBlob, VaultFailure>> exportKeyring({
    required DeviceId deviceId,
  });

  /// Imports a keyring from another device using the recovery passphrase
  /// (bootstrap step 3), rewrapping EVERY epoch's MK under this device's
  /// Keystore — retired epochs included, because blobs on the cloud stay
  /// sealed under the epoch they were uploaded with. Only for a device
  /// with no vault; see [mergeKeyring] otherwise.
  Future<Result<void, VaultFailure>> importKeyring({
    required RecoveryKeyringBlob keyring,
    required String recoveryPassphrase,
  });

  /// Adds the epochs of [keyring] this device does not hold yet (keys
  /// were rotated on a peer), rewrapped under this device's Keystore.
  /// Requires unlocked. Returns how many epochs were added; the newest
  /// becomes active if it is newer than the local active one.
  Future<Result<int, VaultFailure>> mergeKeyring({
    required RecoveryKeyringBlob keyring,
    required String recoveryPassphrase,
  });

  /// `K_db = HKDF(MK, 'dokki/vault/kdb/v1')` for SQLCipher (§8.1).
  ///
  /// The ONE deliberate exception to "no key crosses the boundary":
  /// SQLCipher's key API takes raw bytes. The caller passes them straight
  /// to `PRAGMA key` and drops the reference (§8.4). Requires unlocked.
  ///
  /// [epoch] defaults to the active one. A retired epoch is only asked
  /// for by the open path when a crash between `rotate()` and the
  /// database rekey left the file keyed under the previous master key
  /// (§8.6 step 5) — it is rekeyed to the active epoch at once.
  Future<Result<List<int>, VaultFailure>> deriveDbKey({int? epoch});
}
