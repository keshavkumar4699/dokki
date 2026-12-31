/// `UnlockSession` (§5.5): the one object that knows whether the vault is
/// unlocked, and is what the presentation layer watches to gate every
/// route.
///
/// The vault opens with the phone's own authentication (no app PIN) and
/// stays open — through backgrounding, other apps, the share sheet, even
/// Android stopping the app's process — until the phone itself locks
/// ([platformLockSignal]) or the user taps Lock. A screen that only went
/// dark is not a locked phone. There is no timer (2026-12-22).
///
/// Key material never lives here — the [KeyManager] holds only a native
/// session token. This class holds *state about* the session.
library;

import 'dart:async';

import 'package:vault_domain/vault_domain.dart';

/// Why the vault became locked; drives the copy on the unlock screen.
enum LockReason {
  /// App start, or nothing has happened yet.
  initial,

  /// The user tapped "Lock".
  user,

  /// The phone itself locked (power button, screen timeout plus the
  /// phone's lock delay).
  phoneLocked,
}

final class UnlockSession {
  UnlockSession({required KeyManager keyManager}) : _keyManager = keyManager;

  final KeyManager _keyManager;

  final StreamController<LockState> _states =
      StreamController<LockState>.broadcast();

  LockReason _lastReason = LockReason.initial;

  /// The current state. Mirrors the key manager; never cached separately.
  LockState get state => _keyManager.lockState;

  bool get isUnlocked => _keyManager.isUnlocked;

  /// Whether a vault exists on this device at all (an epoch is stored).
  bool get hasVault => _keyManager.activeKeyEpoch != null;

  LockReason get lastLockReason => _lastReason;

  /// Emits on every transition. Late subscribers should read [state] first.
  Stream<LockState> get states => _states.stream;

  // ── Vault lifecycle ────────────────────────────────────────────────────

  /// Creates a brand-new vault and leaves it unlocked. The recovery
  /// passphrase is one dokki made itself (`SyncSetup.newRecoverySecret`):
  /// nobody is asked for anything but the phone's own lock.
  Future<Result<void, VaultFailure>> createVault({
    required String recoveryPassphrase,
  }) async {
    final result = await _keyManager.createVault(
      recoveryPassphrase: recoveryPassphrase,
    );
    if (result.isOk) {
      _emit();
    }
    return result;
  }

  /// Asks for the phone's authentication and opens the vault.
  Future<Result<void, VaultFailure>> unlock() => _unlock(_keyManager.unlock);

  /// After the phone's screen lock changed (its hardware key is gone):
  /// re-creates this phone's key from the vault's recovery secret and
  /// opens. [keyring] is the copy in Drive, for when this phone's own
  /// copy opens with an older secret.
  Future<Result<void, VaultFailure>> recover(
    String recoveryPassphrase, {
    RecoveryKeyringBlob? keyring,
  }) => _unlock(
    () => _keyManager.recoverOnThisDevice(
      recoveryPassphrase: recoveryPassphrase,
      keyring: keyring,
    ),
  );

  Future<Result<void, VaultFailure>> _unlock(
    Future<Result<void, VaultFailure>> Function() attempt,
  ) async {
    final result = await attempt();
    _emit();
    return result;
  }

  Future<Result<void, VaultFailure>> lock({
    LockReason reason = LockReason.user,
  }) async {
    if (!isUnlocked) {
      return const Ok(null);
    }
    _lastReason = reason;
    final result = await _keyManager.lock();
    _emit();
    return result;
  }

  /// Something outside the session opened the keys (a restore from the
  /// cloud): tell the listeners so the router moves on.
  void refresh() => _emit();

  /// The phone locked: lock now (§8.4).
  void platformLockSignal() => unawaited(lock(reason: LockReason.phoneLocked));

  void _emit() {
    if (!_states.isClosed) {
      _states.add(state);
    }
  }

  Future<void> dispose() async {
    await _states.close();
  }
}
