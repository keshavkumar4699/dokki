/// Key-management channel: `dokki/vault_keymanager`.
///
/// The master key never crosses the channel. Kotlin generates it, wraps it
/// under the Keystore key (opened only after the phone's own
/// authentication — there is no app PIN) and under Argon2id(recovery
/// passphrase), and holds the unwrapped MK in a native session. Dart
/// persists only the wrapped blobs and KDF parameters (`KeyEpochRepository`)
/// and hands them back for every unwrap — Kotlin stores nothing itself.
///
/// Every call that may show the system prompt also carries `promptTitle`
/// and `promptSubtitle`, in the app's language ([authPrompt]).
///
/// Protocol (byte arrays base64):
///   createVault {recoveryPassphrase, epoch}
///     → { wrappedMkDevice, wrappedMkRecovery, kdfParamsJson, alias,
///         strongbox }
///   unlock {epochs: [{epoch, alias, wrappedMkDevice, kdfParamsJson}]}
///     → {}       (always prompts; binds every epoch's MK in the session)
///   lock                                       → {}
///   isUnlocked                                 → bool
///   verifyRecoveryPassphrase {passphrase, wrappedMkRecovery, kdfParamsJson}
///     → bool
///   changeRecovery {epoch, newPassphrase, kdfParamsJson}
///     → { wrappedMkRecovery, kdfParamsJson }
///   deriveDbKey {epoch?}                       → { key }
///   importUnwrapped {epoch, wrappedMkRecovery, kdfParamsJson, passphrase,
///                    active}
///     → { wrappedMkDevice, wrappedMkRecovery, kdfParamsJson, alias,
///         strongbox }
///
/// Error codes: NO_DEVICE_LOCK, KEY_INVALIDATED (screen lock removed or
/// changed, or a pre-V2 wrap), AUTH_FAILED (wrong recovery passphrase),
/// USER_CANCELLED (system prompt dismissed), LOCKED.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

import 'error_boundary.dart';

/// The wrapped material for one epoch, as Kotlin needs it to unwrap.
final class EpochMaterial {
  const EpochMaterial({
    required this.epoch,
    required this.keystoreAlias,
    required this.wrappedMkDevice,
    required this.wrappedMkRecovery,
    required this.kdfParamsJson,
  });

  final int epoch;
  final String keystoreAlias;
  final Uint8List wrappedMkDevice;
  final Uint8List? wrappedMkRecovery;
  final String kdfParamsJson;

  Map<String, Object?> toJson() => {
    'epoch': epoch,
    'alias': keystoreAlias,
    'wrappedMkDevice': base64Encode(wrappedMkDevice),
    'wrappedMkRecovery': wrappedMkRecovery == null
        ? null
        : base64Encode(wrappedMkRecovery!),
    'kdfParamsJson': kdfParamsJson,
  };
}

/// The system prompt's wording.
typedef AuthPromptText = ({String title, String? subtitle});

final class NativeKeyManagerBridge {
  const NativeKeyManagerBridge();

  static const MethodChannel _channel = MethodChannel('dokki/vault_keymanager');

  /// What the system prompt says, in the app's current language. The app
  /// sets it whenever the language changes; the key manager itself knows
  /// nothing about wording.
  static AuthPromptText authPrompt = (title: 'dokki', subtitle: null);

  static Map<String, Object?> get _prompt => {
    'promptTitle': authPrompt.title,
    'promptSubtitle': authPrompt.subtitle,
  };

  /// Whether the Kotlin side implements this channel at all. The
  /// composition root uses it to choose between the native and the
  /// software (dev) key backend.
  Future<bool> isAvailable() async {
    try {
      await _channel.invokeMethod<bool>('isUnlocked');
      return true;
    } on MissingPluginException {
      return false;
    }
  }

  Future<CreateVaultResult> createVault({
    required String recoveryPassphrase,
    required int epoch,
  }) async {
    final result = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('createVault', {
        'recoveryPassphrase': recoveryPassphrase,
        'epoch': epoch,
        ..._prompt,
      }),
    );
    return CreateVaultResult.fromJson(result!);
  }

  /// Shows the system prompt (always) and binds every epoch's MK.
  Future<void> unlock({required List<EpochMaterial> epochs}) => guardChannel(
    () => _channel.invokeMethod<void>('unlock', {
      'epochs': epochs.map((e) => e.toJson()).toList(growable: false),
      ..._prompt,
    }),
  );

  Future<void> lock() =>
      guardChannel(() => _channel.invokeMethod<void>('lock'));

  Future<bool> isUnlocked() async {
    final result = await guardChannel(
      () => _channel.invokeMethod<bool>('isUnlocked'),
    );
    return result ?? false;
  }

  Future<bool> verifyRecoveryPassphrase(
    String passphrase,
    EpochMaterial epoch,
  ) async {
    final wrapped = epoch.wrappedMkRecovery;
    if (wrapped == null) {
      return false;
    }
    final result = await guardChannel(
      () => _channel.invokeMethod<bool>('verifyRecoveryPassphrase', {
        'passphrase': passphrase,
        'wrappedMkRecovery': base64Encode(wrapped),
        'kdfParamsJson': epoch.kdfParamsJson,
      }),
    );
    return result ?? false;
  }

  /// `K_db = HKDF(MK, 'dokki/vault/kdb/v1')` for SQLCipher — the one
  /// derived key that must reach the Dart heap (§8.4). The caller passes
  /// it to `PRAGMA key` and drops it.
  Future<Uint8List> deriveDbKey({int? epoch}) async {
    final result = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('deriveDbKey', {
        'epoch': epoch,
      }),
    );
    return base64Decode(result!['key']! as String);
  }

  Future<RewrapResult> changeRecovery({
    required int epoch,
    required String newPassphrase,
    required String kdfParamsJson,
  }) async {
    final result = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('changeRecovery', {
        'epoch': epoch,
        'newPassphrase': newPassphrase,
        'kdfParamsJson': kdfParamsJson,
      }),
    );
    return RewrapResult.fromJson(result!);
  }

  /// Bootstrap step 3 (§9.9), and recovery after the screen lock changed:
  /// unwrap one epoch's MK from its recovery blob, wrap it under a fresh
  /// Keystore key on this device, and bind it in the session — as the
  /// active epoch when [active], readable otherwise. Called once per epoch.
  Future<CreateVaultResult> importUnwrapped({
    required EpochMaterial epoch,
    required String passphrase,
    bool active = true,
  }) async {
    final result = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('importUnwrapped', {
        'epoch': epoch.epoch,
        'wrappedMkRecovery': base64Encode(epoch.wrappedMkRecovery ?? const []),
        'kdfParamsJson': epoch.kdfParamsJson,
        'passphrase': passphrase,
        'active': active,
        ..._prompt,
      }),
    );
    return CreateVaultResult.fromJson(result!);
  }

  /// §8.6 steps 1–3: a NEW master key under a NEW epoch alias, bound
  /// active while every older epoch stays readable for the rewrap job.
  Future<CreateVaultResult> rotateMaster({
    required int newEpoch,
    required String recoveryPassphrase,
  }) async {
    final result = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('rotateMaster', {
        'epoch': newEpoch,
        'recoveryPassphrase': recoveryPassphrase,
        ..._prompt,
      }),
    );
    return CreateVaultResult.fromJson(result!);
  }

  /// §8.6 step 4: rewrap one DEK from [fromEpoch] to [toEpoch] under the
  /// same purpose key. The DEK itself never leaves Kotlin.
  Future<Uint8List> rewrapDek({
    required Uint8List wrappedDek,
    required int fromEpoch,
    required int toEpoch,
    required int purpose,
  }) async {
    final result = await guardChannel(
      () => _channel.invokeMapMethod<String, Object?>('rewrapDek', {
        'wrappedDek': base64Encode(wrappedDek),
        'fromEpoch': fromEpoch,
        'toEpoch': toEpoch,
        'purpose': purpose,
      }),
    );
    return base64Decode(result!['wrappedDek']! as String);
  }
}

/// `createVault` / `importUnwrapped` output.
final class CreateVaultResult {
  const CreateVaultResult({
    required this.wrappedMkDevice,
    required this.wrappedMkRecovery,
    required this.kdfParamsJson,
    required this.keystoreAlias,
    required this.strongbox,
  });

  factory CreateVaultResult.fromJson(Map<String, Object?> json) =>
      CreateVaultResult(
        wrappedMkDevice: base64Decode(json['wrappedMkDevice']! as String),
        wrappedMkRecovery: base64Decode(json['wrappedMkRecovery']! as String),
        kdfParamsJson: json['kdfParamsJson']! as String,
        keystoreAlias: json['alias']! as String,
        strongbox: json['strongbox'] as bool? ?? false,
      );

  final Uint8List wrappedMkDevice;
  final Uint8List wrappedMkRecovery;
  final String kdfParamsJson;
  final String keystoreAlias;
  final bool strongbox;
}

/// `changeRecovery` output.
final class RewrapResult {
  const RewrapResult({
    required this.wrappedMkRecovery,
    required this.kdfParamsJson,
  });

  factory RewrapResult.fromJson(Map<String, Object?> json) => RewrapResult(
    wrappedMkRecovery: base64Decode(json['wrappedMkRecovery']! as String),
    kdfParamsJson: json['kdfParamsJson']! as String,
  );

  final Uint8List wrappedMkRecovery;
  final String kdfParamsJson;
}
