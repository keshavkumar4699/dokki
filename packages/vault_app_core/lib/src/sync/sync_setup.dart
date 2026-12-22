/// `SyncSetup` (§9.9): the keyring's cloud round trip.
///
/// The keyring is what makes a new device possible: it carries every
/// epoch's master key in its RECOVERY form — AES-GCM under
/// Argon2id(recovery secret) — plus the KDF parameters. Device-form wraps
/// and Keystore aliases never leave the device.
///
/// Signing in to the Google account is all a restore asks for (2026-12-22,
/// ADR 0011): dokki makes the recovery secret itself and keeps it in the
/// same file, in the app's own hidden Drive folder. A keyring without one
/// was made with a vault PIN or six recovery words, and only those open
/// it — until this phone's next backup puts a secret in their place.
///
/// Publication is tracked against the active epoch: after a rotation or a
/// new secret the cloud copy is stale, and a stale keyring makes a wiped
/// device unrecoverable, so every cycle re-checks it.
library;

import 'dart:convert';

import 'package:vault_domain/vault_domain.dart';

import '../error_boundary.dart';

/// A new recovery secret: 32 random bytes in lower-case hex. Nobody sees
/// or types it; it only has to survive the keyring's JSON.
String newRecoverySecret(RandomSource random) {
  final bytes = List<int>.filled(32, 0);
  random.fillBytes(bytes);
  return [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();
}

final class SyncSetup {
  const SyncSetup({
    required this.keyManager,
    required this.cloud,
    required this.activeKeyEpoch,
    required this.random,
    this.syncState,
    this.secrets,
    this.onEpochsAdded,
    this.keyringRemoteName = 'v1/keyring.bin',
  });

  final KeyManager keyManager;
  final CloudProvider cloud;
  final int Function() activeKeyEpoch;
  final RandomSource random;

  /// Where the device announces itself (§9.9 step 5) and remembers what
  /// it published; optional for the pre-unlock restore path, which has
  /// no open database yet.
  final SyncStateRepository? syncState;

  /// This vault's own recovery secret, inside the open database; `null`
  /// on the pre-unlock path like [syncState].
  final RecoverySecretStore? secrets;

  /// Epochs from another phone just joined the keyring, [previousActive]
  /// being the epoch that was active until now: the app lets its database
  /// follow (new rows, a rekey, the rewrap).
  final Future<Result<void, VaultFailure>> Function(int previousActive)?
  onEpochsAdded;

  /// §9.2 layout: the keyring sits next to `blobs/` and `logs/`.
  final String keyringRemoteName;

  // ── The vault's own secret ─────────────────────────────────────────────

  /// The secret every epoch's recovery wrap opens with, making one first
  /// when the vault has none (it was made with a PIN or words). Nothing is
  /// asked: re-wrapping needs only the open vault.
  ///
  /// [preferred] is the secret the copy in Drive opens with. Every phone
  /// of the vault settles on that one, so whichever phone publishes last,
  /// the others can still use it.
  Future<Result<String, VaultFailure>> ensureRecoverySecret({
    String? preferred,
  }) => guardUseCase(() async {
    final store = secrets;
    if (store == null) {
      return const Err(KeyUnavailable(KeyUnavailableReason.vaultLocked));
    }
    final loaded = await store.load();
    if (loaded case Err(:final error)) {
      return Err(error);
    }
    final current = loaded.okOrNull;
    final wanted = preferred ?? current?.value ?? newRecoverySecret(random);
    if (current != null && current.applied && current.value == wanted) {
      return Ok(wanted);
    }
    // Written down before the first wrap changes: cut short anywhere
    // below, the next call does all of it again with the same secret.
    final noted = await store.save(RecoverySecret(wanted, applied: false));
    if (noted case Err(:final error)) {
      return Err(error);
    }
    final rewrapped = await keyManager.changeRecoveryPassphrase(wanted);
    if (rewrapped case Err(:final error)) {
      return Err(error);
    }
    // What Drive holds opens with the old secret: due again.
    final forgotten = await syncState?.setKeyringCloudEpoch(null);
    if (forgotten case Err(:final error)) {
      return Err(error);
    }
    final applied = await store.save(RecoverySecret(wanted, applied: true));
    return applied.map((_) => wanted);
  });

  /// Some wraps were just made with [passphrase]: unless that is the
  /// vault's own secret, all of them are due for it again.
  Future<Result<void, VaultFailure>> _noteWrappedWith(String passphrase) async {
    final store = secrets;
    if (store == null) {
      return const Ok(null);
    }
    final loaded = await store.load();
    return loaded.asyncFlatMap((current) async {
      if (current == null || current.value == passphrase) {
        return const Ok(null);
      }
      return store.save(RecoverySecret(current.value, applied: false));
    });
  }

  // ── Publishing ─────────────────────────────────────────────────────────

  /// §9.9 step 2 (and after every rotation): the current keyring, in
  /// recovery form together with its secret, under its fixed name.
  ///
  /// Reads what is there first. Another vault's keyring is never written
  /// over ([AccountSwitchRefused]); epochs another phone added since are
  /// taken in before this phone's copy replaces them; and the secret that
  /// is already there is the one that stays.
  Future<Result<void, VaultFailure>> publishKeyring({
    required DeviceId deviceId,
  }) => guardUseCase(() async {
    final fetched = await fetchCloudKeyring();
    final there = fetched.okOrNull;
    if (fetched case Err(:final error) when error is! RemoteObjectMissing) {
      return Err(error);
    }
    if (there != null) {
      final ours = await keyManager.exportKeyring(deviceId: deviceId);
      if (ours case Err(:final error)) {
        return Err(error);
      }
      if (!there.isSameVaultAs(ours.okOrNull!)) {
        return const Err(AccountSwitchRefused(AccountSwitchBlock.otherVault));
      }
      final merged = await _merge(there, deviceId: deviceId);
      if (merged case Err(:final error)) {
        return Err(error);
      }
    }
    final secret = await ensureRecoverySecret(preferred: there?.recoverySecret);
    if (secret case Err(:final error)) {
      return Err(error);
    }
    final exported = await keyManager.exportKeyring(deviceId: deviceId);
    if (exported case Err(:final error)) {
      return Err(error);
    }
    final keyring = exported.okOrNull!.withRecoverySecret(secret.okOrNull!);
    if (there == null || !_saysTheSame(there, keyring)) {
      final put = await cloud.replace(
        keyringRemoteName,
        utf8.encode(keyringToJson(keyring)),
      );
      if (put case Err(:final error)) {
        return Err(error);
      }
    }
    return await syncState?.setKeyringCloudEpoch(activeKeyEpoch()) ??
        const Ok(null);
  });

  /// Whether replacing [there] with [ours] would change nothing for a
  /// phone that restores from it.
  static bool _saysTheSame(
    RecoveryKeyringBlob there,
    RecoveryKeyringBlob ours,
  ) {
    Set<(int, bool)> epochs(RecoveryKeyringBlob k) => {
      for (final e in k.epochs) (e.epoch, e.isActive),
    };
    final theirs = epochs(there);
    return there.recoverySecret == ours.recoverySecret &&
        theirs.length == ours.epochs.length &&
        theirs.containsAll(epochs(ours));
  }

  /// Publishes only when the cloud copy is out of date: never published,
  /// the keys moved on since, or the vault still opens with a PIN or words
  /// from before. Cheap when nothing changed: two metadata reads.
  Future<Result<void, VaultFailure>> ensureKeyringPublished({
    required DeviceId deviceId,
  }) => guardUseCase(() async {
    final published = await syncState?.keyringCloudEpoch() ?? const Ok(null);
    if (published case Err(:final error)) {
      return Err(error);
    }
    final secret = await secrets?.load() ?? const Ok(null);
    if (secret case Err(:final error)) {
      return Err(error);
    }
    if (published.okOrNull == activeKeyEpoch() &&
        (secret.okOrNull?.applied ?? false)) {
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

  // ── Fetching ───────────────────────────────────────────────────────────

  /// The keyring on the cloud, or [RemoteObjectMissing] when this account
  /// holds no vault. The newest, should there ever be two.
  Future<Result<RecoveryKeyringBlob, VaultFailure>> fetchCloudKeyring() =>
      guardUseCase(() async {
        final listed = await cloud.list(namePrefix: keyringRemoteName);
        if (listed.isErr) {
          return Err(listed.errOrNull!);
        }
        final never = DateTime.utc(1970);
        final remote = listed.okOrNull!
            .where((o) => o.name == keyringRemoteName)
            .fold<RemoteObject?>(
              null,
              (newest, o) =>
                  newest == null ||
                      (o.modifiedAt ?? never).isAfter(
                        newest.modifiedAt ?? never,
                      )
                  ? o
                  : newest,
            );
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
  /// account. An account with no keyring at all holds nothing and is
  /// `false`.
  Future<Result<bool, VaultFailure>> cloudHoldsOtherVault({
    required DeviceId deviceId,
  }) => guardUseCase(() async {
    final cloud = await fetchCloudKeyring();
    if (cloud case Err(:final error)) {
      return error is RemoteObjectMissing ? const Ok(false) : Err(error);
    }
    final local = await keyManager.exportKeyring(deviceId: deviceId);
    return local.map((ours) => !cloud.okOrNull!.isSameVaultAs(ours));
  });

  /// §9.9 steps 2–4 for a wiped or new device: find the keyring, open
  /// every epoch with its own secret, rewrap under this device's Keystore
  /// (behind the phone's own authentication).
  ///
  /// [recoveryPassphrase] is the PIN or words of a backup that has no
  /// secret yet; leaving it out for such a backup is
  /// [AuthenticationFailed]. Answers with the vault's own secret for the
  /// database to keep, or `null` when it was opened with a PIN or words
  /// (the first backup gives it one).
  Future<Result<String?, VaultFailure>> restoreKeyring({
    String? recoveryPassphrase,
  }) => fetchCloudKeyring().asyncFlatMap((keyring) async {
    final secret = keyring.recoverySecret;
    final passphrase = secret ?? recoveryPassphrase;
    if (passphrase == null) {
      return const Err(AuthenticationFailed(-1));
    }
    final imported = await keyManager.importKeyring(
      keyring: keyring,
      recoveryPassphrase: passphrase,
    );
    return imported.map((_) => secret);
  });

  /// Keys were rotated on a peer (`KeyEpochUnknown` from a cycle): add
  /// the epochs this device lacks from the cloud keyring. Returns how
  /// many were added. Nothing is typed unless the keyring was made with a
  /// PIN or words ([recoveryPassphrase]); without them that one is
  /// [KeyEpochUnknown] again.
  Future<Result<int, VaultFailure>> mergeKeyringFromCloud({
    required DeviceId deviceId,
    String? recoveryPassphrase,
  }) => fetchCloudKeyring().asyncFlatMap(
    (keyring) => _merge(
      keyring,
      deviceId: deviceId,
      recoveryPassphrase: recoveryPassphrase,
    ),
  );

  Future<Result<int, VaultFailure>> _merge(
    RecoveryKeyringBlob there, {
    required DeviceId deviceId,
    String? recoveryPassphrase,
  }) async {
    final ours = await keyManager.exportKeyring(deviceId: deviceId);
    if (ours case Err(:final error)) {
      return Err(error);
    }
    final known = {for (final e in ours.okOrNull!.epochs) e.epoch};
    if (there.epochs.every((e) => known.contains(e.epoch))) {
      return const Ok(0);
    }
    final passphrase = there.recoverySecret ?? recoveryPassphrase;
    if (passphrase == null) {
      return Err(KeyEpochUnknown(there.newestEpoch));
    }
    final previous = activeKeyEpoch();
    final merged = await keyManager.mergeKeyring(
      keyring: there,
      recoveryPassphrase: passphrase,
    );
    if (merged.isErr) {
      return merged;
    }
    final noted = await _noteWrappedWith(passphrase);
    if (noted case Err(:final error)) {
      return Err(error);
    }
    final followed = await onEpochsAdded?.call(previous) ?? const Ok(null);
    return followed.fold((_) => merged, Err.new);
  }
}

// ── Keyring JSON codec ────────────────────────────────────────────────────

/// Recovery form only: the device-KEK wrap and the Keystore alias are
/// meaningless on any other device and say something about this one.
String keyringToJson(RecoveryKeyringBlob keyring) => jsonEncode({
  'formatVersion': keyring.formatVersion,
  'deviceId': keyring.deviceId,
  'createdAt': keyring.createdAt.millisecondsSinceEpoch,
  // App versions from before 2026-12-22 skip fields they do not know.
  'recoverySecret': ?keyring.recoverySecret,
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
    recoverySecret: map['recoverySecret'] as String?,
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
