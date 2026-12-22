/// `KeyManager` implementation over the Kotlin Keystore bridge (§8).
///
/// The master key never leaves Kotlin. This class owns the *bookkeeping*:
/// it persists wrapped blobs and KDF parameters through `KeyEpochRepository`
/// (the keyring file), hands them back to the bridge for every unwrap, and
/// tracks lock state. `wrap_alg` is `KEYSTORE_AES_GCM_V2`: the device wrap
/// is the Keystore key alone, opened after the phone's own authentication
/// (no app PIN). A V1 keyring (PIN-salted) reads as an invalidated key and
/// is recovered with the passphrase ([recoverOnThisDevice]).
library;

import 'dart:typed_data';

import 'package:platform_android/platform_android.dart'
    show EpochMaterial, NativeKeyManagerBridge;
import 'package:vault_domain/vault_domain.dart';

import '../error_boundary.dart';
import 'recovery_sources.dart';

final class KeyManagerImpl implements KeyManager {
  KeyManagerImpl({
    required this.bridge,
    required this.epochs,
    required this.clock,
  });

  static const wrapAlgorithm = 'KEYSTORE_AES_GCM_V2';

  /// Earlier native wraps this class still recognises as its own.
  static const legacyWrapAlgorithms = {'KEYSTORE_AES_GCM_V1'};

  final NativeKeyManagerBridge bridge;
  final KeyEpochRepository epochs;
  final Clock clock;

  List<KeyEpoch> _epochs = const [];
  bool _unlocked = false;
  bool _restored = false;

  @override
  bool get isUnlocked => _unlocked;

  @override
  LockState get lockState => _unlocked ? LockState.unlocked : LockState.locked;

  @override
  int? get activeKeyEpoch =>
      _epochs.where((e) => e.isActive).map((e) => e.epoch).firstOrNull;

  /// Loads the keyring and asks the native session whether it still holds
  /// keys (it does not after process death; the rows survive).
  Future<Result<void, VaultFailure>> restoreState() =>
      guardCrypto('restoreKeyState', () async {
        await _reload();
        _unlocked = await bridge.isUnlocked();
        _restored = true;
      });

  @override
  Future<Result<void, VaultFailure>> createVault({
    required String recoveryPassphrase,
  }) => guardCrypto('createVault', () async {
    await _ensureRestored();
    if (_epochs.isNotEmpty) {
      throw const PersistenceException(
        InvalidAsset('a vault already exists on this device'),
      );
    }
    final created = await bridge.createVault(
      recoveryPassphrase: recoveryPassphrase,
      epoch: 1,
    );
    await _store(
      KeyEpoch(
        epoch: 1,
        createdAt: clock.now(),
        wrapAlgorithm: wrapAlgorithm,
        wrappedMkDevice: created.wrappedMkDevice,
        wrappedMkRecovery: created.wrappedMkRecovery,
        kdfParamsJson: created.kdfParamsJson,
        keystoreAlias: created.keystoreAlias,
        strongbox: created.strongbox,
      ),
    );
    _unlocked = true;
  });

  @override
  Future<Result<void, VaultFailure>> unlock() =>
      guardCrypto('unlock', () async {
        await _ensureRestored();
        if (_epochs.isEmpty ||
            _epochs.any((e) => e.wrapAlgorithm != wrapAlgorithm)) {
          // No device wrap this build can open (a pre-V2 keyring): only the
          // recovery words get back in.
          throw const PersistenceException(
            KeyUnavailable(KeyUnavailableReason.keystoreInvalidated),
          );
        }
        await bridge.unlock(epochs: _epochs.map(_material).toList());
        _unlocked = true;
      });

  @override
  Future<Result<void, VaultFailure>> recoverOnThisDevice({
    required String recoveryPassphrase,
    RecoveryKeyringBlob? keyring,
  }) => guardCrypto('recoverOnThisDevice', () async {
    await _ensureRestored();
    // The local keyring's recovery wraps are intact; only the device
    // wraps died with the old hardware key. Re-wrap every epoch — from
    // the keyring handed in, when there is one.
    final sources = recoverySources(_epochs, keyring);
    final active = sources.firstWhere((e) => e.isActive);
    if (!await bridge.verifyRecoveryPassphrase(
      recoveryPassphrase,
      _material(active),
    )) {
      throw const PersistenceException(AuthenticationFailed(-1));
    }
    await _importEpochs(
      sources,
      recoveryPassphrase: recoveryPassphrase,
      activeEpoch: active.epoch,
    );
    _unlocked = true;
  });

  @override
  Future<Result<void, VaultFailure>> lock() => guardCrypto('lock', () async {
    await bridge.lock();
    _unlocked = false;
  });

  @override
  Future<Result<bool, VaultFailure>> verifyRecoveryPassphrase(
    String passphrase,
  ) => guardCrypto('verifyRecoveryPassphrase', () async {
    await _ensureRestored();
    return bridge.verifyRecoveryPassphrase(
      passphrase,
      _material(_activeOrThrow()),
    );
  });

  @override
  Future<Result<void, VaultFailure>> changeRecoveryPassphrase(
    String newPassphrase,
  ) => guardCrypto('changeRecoveryPassphrase', () async {
    _requireUnlocked();
    await _ensureRestored();
    // Every epoch, not just the active one: a wiped device restores the
    // retired epochs too (their blobs are still on the cloud), and it
    // will only know the passphrase the user has now.
    for (final epoch in [..._epochs]) {
      final rewrapped = await bridge.changeRecovery(
        epoch: epoch.epoch,
        newPassphrase: newPassphrase,
        kdfParamsJson: epoch.kdfParamsJson ?? '{}',
      );
      await _store(
        KeyEpoch(
          epoch: epoch.epoch,
          createdAt: epoch.createdAt,
          retiredAt: epoch.retiredAt,
          wrapAlgorithm: epoch.wrapAlgorithm,
          wrappedMkDevice: epoch.wrappedMkDevice,
          wrappedMkRecovery: rewrapped.wrappedMkRecovery,
          kdfParamsJson: rewrapped.kdfParamsJson,
          keystoreAlias: epoch.keystoreAlias,
          strongbox: epoch.strongbox,
        ),
      );
    }
  });

  @override
  Future<Result<void, VaultFailure>> rotate({
    required String recoveryPassphrase,
  }) => guardCrypto('rotate', () async {
    _requireUnlocked();
    await _ensureRestored();
    final active = _activeOrThrow();
    // A mistyped passphrase would make the new epoch recoverable only
    // with a passphrase nobody knows: verify it against the current
    // epoch first (§8.6).
    if (!await bridge.verifyRecoveryPassphrase(
      recoveryPassphrase,
      _material(active),
    )) {
      throw const PersistenceException(AuthenticationFailed(-1));
    }
    final newEpoch = active.epoch + 1;
    final created = await bridge.rotateMaster(
      newEpoch: newEpoch,
      recoveryPassphrase: recoveryPassphrase,
    );
    await _store(
      KeyEpoch(
        epoch: active.epoch,
        createdAt: active.createdAt,
        retiredAt: clock.now(),
        wrapAlgorithm: active.wrapAlgorithm,
        wrappedMkDevice: active.wrappedMkDevice,
        wrappedMkRecovery: active.wrappedMkRecovery,
        kdfParamsJson: active.kdfParamsJson,
        keystoreAlias: active.keystoreAlias,
        strongbox: active.strongbox,
      ),
    );
    await _store(
      KeyEpoch(
        epoch: newEpoch,
        createdAt: clock.now(),
        wrapAlgorithm: wrapAlgorithm,
        wrappedMkDevice: created.wrappedMkDevice,
        wrappedMkRecovery: created.wrappedMkRecovery,
        kdfParamsJson: created.kdfParamsJson,
        keystoreAlias: created.keystoreAlias,
        strongbox: created.strongbox,
      ),
    );
  });

  @override
  Future<Result<List<int>, VaultFailure>> rewrapDek({
    required List<int> wrappedDek,
    required int fromEpoch,
    required int toEpoch,
    required int purpose,
  }) => guardCrypto('rewrapDek', () async {
    _requireUnlocked();
    return bridge.rewrapDek(
      wrappedDek: Uint8List.fromList(wrappedDek),
      fromEpoch: fromEpoch,
      toEpoch: toEpoch,
      purpose: purpose,
    );
  });

  @override
  Future<Result<RecoveryKeyringBlob, VaultFailure>> exportKeyring({
    required DeviceId deviceId,
  }) => guardCrypto('exportKeyring', () async {
    await _ensureRestored();
    return RecoveryKeyringBlob(
      formatVersion: 1,
      deviceId: deviceId,
      createdAt: clock.now(),
      epochs: _epochs,
    );
  });

  @override
  Future<Result<void, VaultFailure>> importKeyring({
    required RecoveryKeyringBlob keyring,
    required String recoveryPassphrase,
  }) => guardCrypto('importKeyring', () async {
    await _ensureRestored();
    if (_epochs.isNotEmpty) {
      throw const PersistenceException(
        InvalidAsset('a vault already exists on this device'),
      );
    }
    if (!keyring.epochs.any((e) => e.isActive)) {
      throw const FormatException('keyring has no active epoch');
    }
    await _importEpochs(keyring.epochs, recoveryPassphrase: recoveryPassphrase);
    _unlocked = true;
  });

  @override
  Future<Result<int, VaultFailure>> mergeKeyring({
    required RecoveryKeyringBlob keyring,
    required String recoveryPassphrase,
  }) => guardCrypto('mergeKeyring', () async {
    _requireUnlocked();
    await _ensureRestored();
    final known = {for (final e in _epochs) e.epoch};
    final missing = keyring.epochs
        .where((e) => !known.contains(e.epoch))
        .toList(growable: false);
    if (missing.isEmpty) {
      return 0;
    }
    // The newest epoch anywhere becomes the active one; whatever was
    // active here retires if the keyring has moved past it.
    final newest = keyring.epochs
        .map((e) => e.epoch)
        .reduce((a, b) => a > b ? a : b);
    final localActive = _activeOrThrow();
    if (newest > localActive.epoch) {
      await _store(
        KeyEpoch(
          epoch: localActive.epoch,
          createdAt: localActive.createdAt,
          retiredAt: clock.now(),
          wrapAlgorithm: localActive.wrapAlgorithm,
          wrappedMkDevice: localActive.wrappedMkDevice,
          wrappedMkRecovery: localActive.wrappedMkRecovery,
          kdfParamsJson: localActive.kdfParamsJson,
          keystoreAlias: localActive.keystoreAlias,
          strongbox: localActive.strongbox,
        ),
      );
    }
    await _importEpochs(
      missing,
      recoveryPassphrase: recoveryPassphrase,
      activeEpoch: newest > localActive.epoch ? newest : localActive.epoch,
    );
    return missing.length;
  });

  /// Unwraps each epoch with the passphrase and rewraps it for this
  /// device, oldest first; [activeEpoch] (default: the keyring's active
  /// one) is bound active, the rest readable. Retired epochs stay
  /// retired: the cloud still holds blobs sealed under them.
  Future<void> _importEpochs(
    List<KeyEpoch> sources, {
    required String recoveryPassphrase,
    int? activeEpoch,
  }) async {
    final ordered = [...sources]..sort((a, b) => a.epoch.compareTo(b.epoch));
    final active =
        activeEpoch ??
        ordered.where((e) => e.isActive).map((e) => e.epoch).firstOrNull;
    for (final source in ordered) {
      if (source.wrappedMkRecovery == null) {
        throw FormatException('epoch ${source.epoch} has no recovery wrap');
      }
      final wrapped = await bridge.importUnwrapped(
        epoch: _material(source),
        passphrase: recoveryPassphrase,
        active: source.epoch == active,
      );
      await _store(
        KeyEpoch(
          epoch: source.epoch,
          createdAt: source.createdAt,
          retiredAt: source.epoch == active
              ? null
              : source.retiredAt ?? clock.now(),
          wrapAlgorithm: wrapAlgorithm,
          wrappedMkDevice: wrapped.wrappedMkDevice,
          wrappedMkRecovery: wrapped.wrappedMkRecovery,
          kdfParamsJson: wrapped.kdfParamsJson,
          keystoreAlias: wrapped.keystoreAlias,
          strongbox: wrapped.strongbox,
        ),
      );
    }
  }

  @override
  Future<Result<List<int>, VaultFailure>> deriveDbKey({int? epoch}) =>
      guardCrypto('deriveDbKey', () async {
        _requireUnlocked();
        return bridge.deriveDbKey(epoch: epoch);
      });

  // ── Internals ──────────────────────────────────────────────────────────

  Future<void> _ensureRestored() async {
    if (!_restored) {
      await _reload();
      _restored = true;
    }
  }

  Future<void> _reload() async {
    final stored = await epochs.loadEpochs();
    _epochs = stored.fold(
      (rows) => rows,
      (failure) => throw PersistenceException(failure),
    );
  }

  KeyEpoch _activeOrThrow() {
    final active = _epochs.where((e) => e.isActive).firstOrNull;
    if (active == null) {
      throw const PersistenceException(
        KeyUnavailable(KeyUnavailableReason.keystoreInvalidated),
      );
    }
    return active;
  }

  void _requireUnlocked() {
    if (!_unlocked) {
      throw const PersistenceException(
        KeyUnavailable(KeyUnavailableReason.vaultLocked),
      );
    }
  }

  Future<void> _store(KeyEpoch epoch) async {
    final stored = await epochs.insertEpoch(epoch);
    if (stored.isErr) {
      throw PersistenceException(stored.errOrNull!);
    }
    _epochs = [..._epochs.where((e) => e.epoch != epoch.epoch), epoch];
  }

  static EpochMaterial _material(KeyEpoch e) => EpochMaterial(
    epoch: e.epoch,
    keystoreAlias: e.keystoreAlias,
    wrappedMkDevice: Uint8List.fromList(e.wrappedMkDevice),
    wrappedMkRecovery: e.wrappedMkRecovery == null
        ? null
        : Uint8List.fromList(e.wrappedMkRecovery!),
    kdfParamsJson: e.kdfParamsJson ?? '{}',
  );
}
