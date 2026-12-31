/// One key epoch: a generation of the master key (§8.1).
///
/// The master key itself never leaves the native side; this row carries the
/// wrapped forms and metadata needed to unwrap it later.
library;

import '../ids.dart';

final class KeyEpoch {
  const KeyEpoch({
    required this.epoch,
    required this.createdAt,
    required this.wrapAlgorithm,
    required this.wrappedMkDevice,
    required this.keystoreAlias,
    required this.strongbox,
    this.retiredAt,
    this.wrappedMkRecovery,
    this.kdfParamsJson,
  });

  /// Monotonic, starts at 1.
  final int epoch;

  final DateTime createdAt;

  /// `NULL` means this is the active epoch.
  final DateTime? retiredAt;

  /// e.g. `KEYSTORE_AES_GCM_V1`.
  final String wrapAlgorithm;

  /// MK wrapped by the Keystore KEK. Opaque bytes.
  final List<int> wrappedMkDevice;

  /// MK wrapped by Argon2id(recovery passphrase). Opaque bytes.
  final List<int>? wrappedMkRecovery;

  /// `{alg, m, t, p, salt}` for the recovery KDF.
  final String? kdfParamsJson;

  final String keystoreAlias;

  /// Whether the KEK lives in StrongBox.
  final bool strongbox;

  bool get isActive => retiredAt == null;
}

/// Parameters for the Argon2id KDF used on the recovery path (§8.1).
final class Argon2Params {
  const Argon2Params({
    required this.memoryKiB,
    required this.iterations,
    required this.parallelism,
    required this.saltBase64,
  });

  /// Memory cost in KiB (64 MiB for PIN path, 256 MiB for recovery).
  final int memoryKiB;

  final int iterations;

  final int parallelism;

  final String saltBase64;
}

/// The recovery keyring blob, uploaded to Drive and kept locally (§8.1).
///
/// The master keys inside are wrapped; the KDF parameters and epoch
/// metadata are plain. Since 2026-12-22 the copy in Drive also carries
/// [recoverySecret], the key that opens those wraps, so signing in to the
/// Google account is all a restore needs (ADR 0011).
final class RecoveryKeyringBlob {
  const RecoveryKeyringBlob({
    required this.formatVersion,
    required this.deviceId,
    required this.createdAt,
    required this.epochs,
    this.recoverySecret,
  });

  final int formatVersion;
  final DeviceId deviceId;
  final DateTime createdAt;
  final List<KeyEpoch> epochs;

  /// What every epoch's recovery wrap opens with, when dokki made it
  /// itself. `null` for a backup made with a vault PIN or six recovery
  /// words: only the person who chose them can open that one.
  final String? recoverySecret;

  RecoveryKeyringBlob withRecoverySecret(String secret) => RecoveryKeyringBlob(
    formatVersion: formatVersion,
    deviceId: deviceId,
    createdAt: createdAt,
    epochs: epochs,
    recoverySecret: secret,
  );

  /// The newest epoch in the keyring; 0 when it holds none.
  int get newestEpoch =>
      epochs.fold(0, (newest, e) => e.epoch > newest ? e.epoch : newest);

  /// Whether this keyring belongs to the same vault as [other]. A vault is
  /// known by the moment its first epoch was made, which no rotation or
  /// new recovery secret changes. Compared to the millisecond: that is
  /// what the stored forms keep.
  bool isSameVaultAs(RecoveryKeyringBlob other) {
    final ours = _origin;
    final theirs = other._origin;
    return ours == null || theirs == null || ours == theirs;
  }

  int? get _origin {
    KeyEpoch? first;
    for (final epoch in epochs) {
      if (first == null || epoch.epoch < first.epoch) {
        first = epoch;
      }
    }
    return first?.createdAt.millisecondsSinceEpoch;
  }
}

/// The key that opens a vault's recovery wraps, as the vault itself keeps
/// it (inside the encrypted database).
final class RecoverySecret {
  const RecoverySecret(this.value, {required this.applied});

  final String value;

  /// Every epoch's recovery wrap opens with [value]. `false` while the
  /// wraps are being moved onto it: a crash in between is finished by
  /// doing it again.
  final bool applied;
}
