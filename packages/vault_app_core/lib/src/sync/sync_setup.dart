/// `SyncSetup` (§9.9): the keyring's cloud round trip.
///
/// The keyring is what makes a new device possible: it carries every
/// epoch's master key in its RECOVERY form — AES-GCM under
/// Argon2id(recovery passphrase) — plus the KDF parameters. That wrap IS
/// its encryption: a wiped device has no key to open an envelope with,
/// so `keyring.bin` is not sealed under `K_cloud` the way blobs are
/// (§9.2 "MK wrapped under KEK_recovery + epoch metadata"). Device-form
/// wraps and Keystore aliases never leave the device.
///
/// Publication is tracked against the active epoch: after a rotation or
/// a passphrase change the cloud copy is stale, and a stale keyring makes
/// a wiped device unrecoverable, so every cycle re-checks it.
library;

import 'dart:convert';

import 'package:vault_domain/vault_domain.dart';

import '../error_boundary.dart';

final class SyncSetup {
  const SyncSetup({
    required this.keyManager,
    required this.cloud,
    required this.activeKeyEpoch,
    this.syncState,
    this.keyringRemoteName = 'v1/keyring.bin',
  });

  final KeyManager keyManager;
  final CloudProvider cloud;
  final int Function() activeKeyEpoch;

  /// Where the device announces itself (§9.9 step 5) and remembers what
  /// it published; optional for the pre-unlock restore path, which has
  /// no open database yet.
  final SyncStateRepository? syncState;

  /// §9.2 layout: the keyring sits next to `blobs/` and `logs/`.
  final String keyringRemoteName;

  /// §9.9 step 2 (and after every rotation): the current keyring, in
  /// recovery form, uploaded under its fixed name. Overwrites
  /// idempotently; records the epoch it was published for.
  Future<Result<void, VaultFailure>> publishKeyring({
    required DeviceId deviceId,
  }) => guardUseCase(() async {
    final exported = await keyManager.exportKeyring(deviceId: deviceId);
    if (exported.isErr) {
      return Err(exported.errOrNull!);
    }
    final bytes = utf8.encode(keyringToJson(exported.okOrNull!));
    final put = await cloud.put(
      keyringRemoteName,
      Stream.value(bytes),
      totalBytes: bytes.length,
    );
    if (put.isErr) {
      return Err(put.errOrNull!);
    }
    final state = syncState;
    if (state != null) {
      return state.setKeyringCloudEpoch(activeKeyEpoch());
    }
    return const Ok(null);
  });

  /// Publishes only when the cloud copy is not the one for the active
  /// epoch (never published, or the keys moved on since). Cheap when
  /// nothing changed: one metadata read.
  Future<Result<void, VaultFailure>> ensureKeyringPublished({
    required DeviceId deviceId,
  }) => guardUseCase(() async {
    final state = syncState;
    if (state == null) {
      return publishKeyring(deviceId: deviceId);
    }
    final published = await state.keyringCloudEpoch();
    if (published.isErr) {
      return Err(published.errOrNull!);
    }
    if (published.okOrNull == activeKeyEpoch()) {
      return const Ok(null);
    }
    return publishKeyring(deviceId: deviceId);
  });

  /// §9.9 step 5: `DeviceJoinedOp` in this device's own log, so every
  /// peer learns the device exists (the `devices` table is what tombstone
  /// GC consults before anything remote is ever deleted, §9.8). Once per
  /// connect; idempotent on replay (upsert by id).
  Future<Result<void, VaultFailure>> announceDevice({
    required DeviceId deviceId,
    required String label,
    required Hlc hlc,
    required DateTime now,
  }) async {
    final state = syncState;
    if (state == null) {
      return const Ok(null);
    }
    return state.appendLogOp(
      DeviceJoinedOp(
        hlc: hlc,
        origin: deviceId,
        deviceId: deviceId,
        label: label,
      ),
      now: now,
    );
  }

  /// The keyring on the cloud, or [RemoteObjectMissing] when this account
  /// holds no vault.
  Future<Result<RecoveryKeyringBlob, VaultFailure>> fetchCloudKeyring() =>
      guardUseCase(() async {
        final listed = await cloud.list(namePrefix: keyringRemoteName);
        if (listed.isErr) {
          return Err(listed.errOrNull!);
        }
        final remote = listed.okOrNull!
            .where((o) => o.name == keyringRemoteName)
            .firstOrNull;
        if (remote == null) {
          return Err(RemoteObjectMissing(keyringRemoteName));
        }
        final got = await cloud.get(remote.remoteId);
        if (got.isErr) {
          return Err(got.errOrNull!);
        }
        final bytes = <int>[];
        await got.okOrNull!.forEach(bytes.addAll);
        return Ok(keyringFromJson(utf8.decode(bytes)));
      });

  /// Whether the signed-in account's Drive already backs up a vault
  /// other than this one — the check before moving the backup to another
  /// account. A vault is known by its first epoch's creation time, which
  /// no rotation or passphrase change touches; an account with no
  /// keyring at all holds nothing and is `false`.
  Future<Result<bool, VaultFailure>> cloudHoldsOtherVault({
    required DeviceId deviceId,
  }) => guardUseCase(() async {
    final cloud = await fetchCloudKeyring();
    if (cloud case Err(:final error)) {
      return error is RemoteObjectMissing ? const Ok(false) : Err(error);
    }
    final local = await keyManager.exportKeyring(deviceId: deviceId);
    if (local case Err(:final error)) {
      return Err(error);
    }
    DateTime? origin(RecoveryKeyringBlob keyring) {
      final epochs = [...keyring.epochs]
        ..sort((a, b) => a.epoch.compareTo(b.epoch));
      return epochs.firstOrNull?.createdAt;
    }

    final theirs = origin(cloud.okOrNull!);
    final ours = origin(local.okOrNull!);
    return Ok(theirs != null && ours != null && theirs != ours);
  });

  /// §9.9 steps 2–4 for a wiped or new device: find the keyring, open
  /// every epoch with the recovery passphrase, rewrap under this device's
  /// Keystore (behind the phone's own authentication).
  Future<Result<void, VaultFailure>> restoreKeyring({
    required String recoveryPassphrase,
  }) => fetchCloudKeyring().asyncFlatMap(
    (keyring) => keyManager.importKeyring(
      keyring: keyring,
      recoveryPassphrase: recoveryPassphrase,
    ),
  );

  /// Keys were rotated on a peer (`KeyEpochUnknown` from a cycle): add
  /// the epochs this device lacks from the cloud keyring. Returns how
  /// many were added. The caller mirrors them into `key_epochs` and, if
  /// the active epoch moved, rekeys the database.
  Future<Result<int, VaultFailure>> mergeKeyringFromCloud({
    required String recoveryPassphrase,
  }) => fetchCloudKeyring().asyncFlatMap(
    (keyring) => keyManager.mergeKeyring(
      keyring: keyring,
      recoveryPassphrase: recoveryPassphrase,
    ),
  );
}

// ── Keyring JSON codec ────────────────────────────────────────────────────

/// Recovery form only: the device-KEK wrap and the Keystore alias are
/// meaningless on any other device and say something about this one.
String keyringToJson(RecoveryKeyringBlob keyring) => jsonEncode({
  'formatVersion': keyring.formatVersion,
  'deviceId': keyring.deviceId,
  'createdAt': keyring.createdAt.millisecondsSinceEpoch,
  'epochs': [
    for (final epoch in keyring.epochs)
      {
        'epoch': epoch.epoch,
        'createdAt': epoch.createdAt.millisecondsSinceEpoch,
        'retiredAt': epoch.retiredAt?.millisecondsSinceEpoch,
        'wrapAlgorithm': epoch.wrapAlgorithm,
        'wrappedMkRecovery': epoch.wrappedMkRecovery == null
            ? null
            : base64Encode(epoch.wrappedMkRecovery!),
        'kdfParamsJson': epoch.kdfParamsJson,
      },
  ],
});

RecoveryKeyringBlob keyringFromJson(String json) {
  final map = (jsonDecode(json) as Map<Object?, Object?>)
      .cast<String, Object?>();
  DateTime at(int ms) => DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  DateTime? atOrNull(int? ms) => ms == null ? null : at(ms);
  return RecoveryKeyringBlob(
    formatVersion: (map['formatVersion'] as num).toInt(),
    deviceId: map['deviceId']! as String,
    createdAt: at((map['createdAt'] as num).toInt()),
    epochs: [
      for (final e
          in (map['epochs']! as List<Object?>).cast<Map<Object?, Object?>>())
        KeyEpoch(
          epoch: (e['epoch'] as num).toInt(),
          createdAt: at((e['createdAt'] as num).toInt()),
          retiredAt: atOrNull((e['retiredAt'] as num?)?.toInt()),
          wrapAlgorithm: e['wrapAlgorithm']! as String,
          // Device form is never on the cloud; the importer rewraps.
          wrappedMkDevice: const [],
          wrappedMkRecovery: (e['wrappedMkRecovery'] as String?) == null
              ? null
              : base64Decode(e['wrappedMkRecovery']! as String),
          kdfParamsJson: e['kdfParamsJson'] as String?,
          keystoreAlias: '',
          strongbox: false,
        ),
    ],
  );
}
