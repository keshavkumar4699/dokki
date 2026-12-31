/// DEVELOPMENT-ONLY `KeyManager` over `package:cryptography`.
///
/// ⚠ There is no hardware here: the device wrap is opened by a random key
/// stored right beside it in the keyring, so anyone holding the files can
/// open the vault. Production uses `KeyManagerImpl` over the Keystore
/// bridge, where the device wrap needs the hardware key and the phone's
/// own authentication (§8.3). This class exists so the app runs on hosts
/// and in tests without Kotlin, and it advertises itself through
/// [KeyEpoch.wrapAlgorithm] = `DART_AES_GCM_DEV` so the UI can show a
/// "software keys" warning.
///
/// [confirmUser] stands in for the system prompt: `false` (dismissed) is
/// `OperationCancelled`. Default: always confirmed.
///
/// The recovery path is honest, though: the passphrase wraps MK with a
/// stronger Argon2id cost, exactly as in production.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:vault_domain/vault_domain.dart';

import '../error_boundary.dart';
import '../key_manager/recovery_sources.dart';
import 'dart_envelope_primitive.dart';

/// Argon2id costs for the recovery wrap. Pure-Dart Argon2 is ~50× slower
/// than native, so these are lighter than production, but still real: the
/// recovery wrap is the only defence against a stolen dataset (§8.2).
final class DevKdfCosts {
  const DevKdfCosts({
    this.recoveryMemoryKiB = 32 * 1024,
    this.recoveryIterations = 3,
    this.parallelism = 1,
  });

  final int recoveryMemoryKiB;
  final int recoveryIterations;
  final int parallelism;
}

final class DartKeyManager implements KeyManager {
  DartKeyManager({
    required this.epochs,
    required this.primitive,
    required this.clock,
    required this.random,
    this.costs = const DevKdfCosts(),
    this.confirmUser,
  });

  static const wrapAlgorithm = 'DART_AES_GCM_DEV';

  final KeyEpochRepository epochs;
  final DartEnvelopePrimitive primitive;
  final Clock clock;
  final RandomSource random;
  final DevKdfCosts costs;

  /// The stand-in for the phone's authentication prompt.
  final Future<bool> Function()? confirmUser;

  static final AesGcm _gcm = AesGcm.with256bits();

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

  /// Loads the stored epochs. Must run once before anything else so
  /// `activeKeyEpoch` reflects the database rather than fresh memory.
  Future<Result<void, VaultFailure>> restoreState() =>
      guardCrypto('restoreKeyState', () async {
        final stored = await epochs.loadEpochs();
        _epochs = stored.fold(
          (rows) => rows,
          (failure) => throw PersistenceException(failure),
        );
        _restored = true;
      });

  // ── Vault lifecycle ────────────────────────────────────────────────────

  @override
  Future<Result<void, VaultFailure>> createVault({
    required String recoveryPassphrase,
  }) => guardCrypto('createVault', () async {
    if (!_restored) {
      await restoreState();
    }
    if (_epochs.isNotEmpty) {
      throw const PersistenceException(
        InvalidAsset('a vault already exists on this device'),
      );
    }
    final master = await _gcm.newSecretKey();
    final epoch = await _wrapEpoch(
      epochNumber: 1,
      master: master,
      passphrase: recoveryPassphrase,
    );
    await _store(epoch);
    primitive.bindMasterKey(1, master);
    _masters[1] = master;
    _unlocked = true;
  });

  @override
  Future<Result<void, VaultFailure>> unlock() =>
      guardCrypto('unlock', () async {
        if (!_restored) {
          await restoreState();
        }
        if (_epochs.isEmpty ||
            _epochs.any((e) => e.wrapAlgorithm != wrapAlgorithm)) {
          throw const PersistenceException(
            KeyUnavailable(KeyUnavailableReason.keystoreInvalidated),
          );
        }
        await _confirm();
        final keys = <int, SecretKey>{};
        for (final epoch in _epochs) {
          final params = _DevKdfParams.decode(epoch.kdfParamsJson);
          final master = await _unwrap(
            epoch.wrappedMkDevice,
            SecretKey(params.deviceKey),
          );
          if (master == null) {
            throw const PersistenceException(
              KeyUnavailable(KeyUnavailableReason.keystoreInvalidated),
            );
          }
          keys[epoch.epoch] = master;
        }
        keys.forEach(primitive.bindMasterKey);
        _masters
          ..clear()
          ..addAll(keys);
        _unlocked = true;
      });

  @override
  Future<Result<void, VaultFailure>> recoverOnThisDevice({
    required String recoveryPassphrase,
    RecoveryKeyringBlob? keyring,
  }) => guardCrypto('recoverOnThisDevice', () async {
    if (!_restored) {
      await restoreState();
    }
    final sources = recoverySources(_epochs, keyring);
    await _importEpochs(
      sources,
      recoveryPassphrase: recoveryPassphrase,
      activeEpoch: sources.firstWhere((e) => e.isActive).epoch,
    );
    _unlocked = true;
  });

  Future<void> _confirm() async {
    final confirm = confirmUser;
    if (confirm != null && !await confirm()) {
      throw const PersistenceException(OperationCancelled());
    }
  }

  @override
  Future<Result<void, VaultFailure>> lock() async {
    primitive.clear();
    _masters.clear();
    _unlocked = false;
    return const Ok(null);
  }

  @override
  Future<Result<bool, VaultFailure>> verifyRecoveryPassphrase(
    String passphrase,
  ) => guardCrypto('verifyRecoveryPassphrase', () async {
    final active = _activeEpochOrThrow();
    final wrapped = active.wrappedMkRecovery;
    if (wrapped == null) {
      return false;
    }
    final params = _DevKdfParams.decode(active.kdfParamsJson);
    final master = await _unwrap(
      wrapped,
      await _derive(passphrase, params.recoverySalt, params.recovery),
    );
    return master != null;
  });

  @override
  Future<Result<void, VaultFailure>> changeRecoveryPassphrase(
    String newPassphrase,
  ) => guardCrypto('changeRecoveryPassphrase', () async {
    _requireUnlocked();
    // Every epoch: a restored device needs the retired ones too, and it
    // will only know the passphrase the user has now.
    for (final epoch in [..._epochs]) {
      final master = _masterFor(epoch.epoch);
      final params = _DevKdfParams.decode(epoch.kdfParamsJson);
      final salt = _randomBytes(16);
      final wrapped = await _wrap(
        master,
        await _derive(newPassphrase, salt, params.recovery),
      );
      await _store(
        KeyEpoch(
          epoch: epoch.epoch,
          createdAt: epoch.createdAt,
          retiredAt: epoch.retiredAt,
          wrapAlgorithm: epoch.wrapAlgorithm,
          wrappedMkDevice: epoch.wrappedMkDevice,
          wrappedMkRecovery: wrapped,
          kdfParamsJson: params.copyWith(recoverySalt: salt).encode(),
          keystoreAlias: epoch.keystoreAlias,
          strongbox: false,
        ),
      );
    }
  });

  @override
  Future<Result<void, VaultFailure>> rotate({
    required String recoveryPassphrase,
  }) => guardCrypto('rotate', () async {
    _requireUnlocked();
    // A mistyped passphrase would make the new epoch recoverable only
    // with a passphrase nobody knows: checked against the current epoch
    // first (§8.6).
    final passphraseOk = await verifyRecoveryPassphrase(recoveryPassphrase);
    if (passphraseOk.isErr || passphraseOk.okOrNull! != true) {
      throw const PersistenceException(AuthenticationFailed(-1));
    }
    await _confirm();
    final active = _activeEpochOrThrow();
    // §8.6 step 1: MK' is new. Re-wrapping the same key would make
    // rotation theatre — a compromised MK would still open everything.
    final master = await _gcm.newSecretKey();
    final newEpoch = active.epoch + 1;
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
        strongbox: false,
      ),
    );
    final epoch = await _wrapEpoch(
      epochNumber: newEpoch,
      master: master,
      passphrase: recoveryPassphrase,
    );
    await _store(epoch);
    primitive.bindMasterKey(newEpoch, master);
    _masters[newEpoch] = master;
  });

  @override
  Future<Result<List<int>, VaultFailure>> rewrapDek({
    required List<int> wrappedDek,
    required int fromEpoch,
    required int toEpoch,
    required int purpose,
  }) => guardCrypto('rewrapDek', () async {
    _requireUnlocked();
    return primitive.rewrap(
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
    if (!_restored) {
      await restoreState();
    }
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
    if (!_restored) {
      await restoreState();
    }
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
    final known = {for (final e in _epochs) e.epoch};
    final missing = keyring.epochs
        .where((e) => !known.contains(e.epoch))
        .toList(growable: false);
    if (missing.isEmpty) {
      return 0;
    }
    final newest = keyring.epochs
        .map((e) => e.epoch)
        .reduce((a, b) => a > b ? a : b);
    final localActive = _activeEpochOrThrow();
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
          strongbox: false,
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

  /// Bootstrap §9.9 step 4 for each epoch: the same MK, re-wrapped under
  /// a fresh device key. Retired epochs stay retired (the cloud still
  /// holds blobs sealed under them); [activeEpoch] is the one left open.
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
      final wrapped = source.wrappedMkRecovery;
      if (wrapped == null) {
        throw FormatException('epoch ${source.epoch} has no recovery wrap');
      }
      final params = _DevKdfParams.decode(source.kdfParamsJson);
      final master = await _unwrap(
        wrapped,
        await _derive(recoveryPassphrase, params.recoverySalt, params.recovery),
      );
      if (master == null) {
        throw const PersistenceException(AuthenticationFailed(-1));
      }
      final epoch = await _wrapEpoch(
        epochNumber: source.epoch,
        master: master,
        passphrase: recoveryPassphrase,
      );
      await _store(
        KeyEpoch(
          epoch: epoch.epoch,
          createdAt: source.createdAt,
          retiredAt: source.epoch == active
              ? null
              : source.retiredAt ?? clock.now(),
          wrapAlgorithm: epoch.wrapAlgorithm,
          wrappedMkDevice: epoch.wrappedMkDevice,
          wrappedMkRecovery: epoch.wrappedMkRecovery,
          kdfParamsJson: epoch.kdfParamsJson,
          keystoreAlias: epoch.keystoreAlias,
          strongbox: false,
        ),
      );
      primitive.bindMasterKey(epoch.epoch, master);
      _masters[epoch.epoch] = master;
    }
  }

  @override
  Future<Result<List<int>, VaultFailure>> deriveDbKey({int? epoch}) =>
      guardCrypto('deriveDbKey', () async {
        _requireUnlocked();
        final master = _masterFor(epoch ?? _activeEpochOrThrow().epoch);
        final key = await Hkdf(
          hmac: Hmac.sha256(),
          outputLength: 32,
        ).deriveKey(secretKey: master, info: 'dokki/vault/kdb/v1'.codeUnits);
        return key.extractBytes();
      });

  // ── Internals ──────────────────────────────────────────────────────────

  Future<KeyEpoch> _wrapEpoch({
    required int epochNumber,
    required SecretKey master,
    required String passphrase,
  }) async {
    final params = _DevKdfParams(
      recovery: Argon2Params(
        memoryKiB: costs.recoveryMemoryKiB,
        iterations: costs.recoveryIterations,
        parallelism: costs.parallelism,
        saltBase64: '',
      ),
      deviceKey: _randomBytes(32),
      recoverySalt: _randomBytes(16),
    );
    final wrappedDevice = await _wrap(master, SecretKey(params.deviceKey));
    final wrappedRecovery = await _wrap(
      master,
      await _derive(passphrase, params.recoverySalt, params.recovery),
    );
    return KeyEpoch(
      epoch: epochNumber,
      createdAt: clock.now(),
      wrapAlgorithm: wrapAlgorithm,
      wrappedMkDevice: wrappedDevice,
      wrappedMkRecovery: wrappedRecovery,
      kdfParamsJson: params.encode(),
      keystoreAlias: 'dev.software.$epochNumber',
      strongbox: false,
    );
  }

  Future<SecretKey> _derive(
    String secret,
    List<int> salt,
    Argon2Params params,
  ) => Argon2id(
    parallelism: params.parallelism,
    memory: params.memoryKiB,
    iterations: params.iterations,
    hashLength: 32,
  ).deriveKeyFromPassword(password: secret, nonce: salt);

  Future<List<int>> _wrap(SecretKey master, SecretKey kek) async {
    final box = await _gcm.encrypt(
      await master.extractBytes(),
      secretKey: kek,
      nonce: _randomBytes(12),
    );
    return [...box.nonce, ...box.cipherText, ...box.mac.bytes];
  }

  /// `null` means the KEK was wrong (a wrong passphrase).
  Future<SecretKey?> _unwrap(List<int> wrapped, SecretKey kek) async {
    if (wrapped.length < 28) {
      return null;
    }
    try {
      final bytes = await _gcm.decrypt(
        SecretBox(
          wrapped.sublist(12, wrapped.length - 16),
          nonce: wrapped.sublist(0, 12),
          mac: Mac(wrapped.sublist(wrapped.length - 16)),
        ),
        secretKey: kek,
      );
      return SecretKey(bytes);
    } on SecretBoxAuthenticationError {
      return null;
    }
  }

  /// Every unlocked epoch's master key (the active one and the retired
  /// ones still readable, §8.6), kept only while unlocked.
  final Map<int, SecretKey> _masters = {};

  SecretKey _masterFor(int epoch) {
    final key = _masters[epoch];
    if (key == null) {
      throw const PersistenceException(
        KeyUnavailable(KeyUnavailableReason.vaultLocked),
      );
    }
    return key;
  }

  void _requireUnlocked() {
    if (!_unlocked) {
      throw const PersistenceException(
        KeyUnavailable(KeyUnavailableReason.vaultLocked),
      );
    }
  }

  KeyEpoch _activeEpochOrThrow() {
    final active = _epochs.where((e) => e.isActive).firstOrNull;
    if (active == null) {
      throw const PersistenceException(
        KeyUnavailable(KeyUnavailableReason.keystoreInvalidated),
      );
    }
    return active;
  }

  Future<void> _store(KeyEpoch epoch) async {
    final stored = await epochs.insertEpoch(epoch);
    if (stored.isErr) {
      throw PersistenceException(stored.errOrNull!);
    }
    _epochs = [..._epochs.where((e) => e.epoch != epoch.epoch), epoch];
  }

  Uint8List _randomBytes(int length) {
    final bytes = Uint8List(length);
    random.fillBytes(bytes);
    return bytes;
  }
}

/// The `kdf_params_json` column for the dev wrap: the recovery Argon2id
/// parameters and salt, and the device key itself (dev only — see the
/// library comment).
final class _DevKdfParams {
  const _DevKdfParams({
    required this.recovery,
    required this.deviceKey,
    required this.recoverySalt,
  });

  factory _DevKdfParams.decode(String? json) {
    if (json == null) {
      throw const FormatException('missing kdf params');
    }
    final map = (jsonDecode(json) as Map).cast<String, Object?>();
    final m = (map['recovery'] as Map).cast<String, Object?>();
    final deviceKey = map['deviceKey'] as String?;
    return _DevKdfParams(
      recovery: Argon2Params(
        memoryKiB: m['m'] as int,
        iterations: m['t'] as int,
        parallelism: m['p'] as int,
        saltBase64: '',
      ),
      deviceKey: deviceKey == null ? const [] : base64Decode(deviceKey),
      recoverySalt: base64Decode(map['recoverySalt'] as String),
    );
  }

  final Argon2Params recovery;
  final List<int> deviceKey;
  final List<int> recoverySalt;

  String encode() => jsonEncode({
    'alg': DartKeyManager.wrapAlgorithm,
    'recovery': {
      'm': recovery.memoryKiB,
      't': recovery.iterations,
      'p': recovery.parallelism,
    },
    'deviceKey': base64Encode(deviceKey),
    'recoverySalt': base64Encode(recoverySalt),
  });

  _DevKdfParams copyWith({List<int>? recoverySalt}) => _DevKdfParams(
    recovery: recovery,
    deviceKey: deviceKey,
    recoverySalt: recoverySalt ?? this.recoverySalt,
  );
}
