/// `SyncSetup` (§9.9): the keyring's cloud round trip — published in
/// recovery form with the secret that opens it, replaced when the active
/// epoch or the secret moves on, merged when another phone was there
/// first, and restored with nothing but the account.
library;

import 'dart:convert';

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

/// Like Drive: `put` leaves an object that is already there alone, only
/// `replace` changes it.
final class _Cloud implements CloudProvider {
  final Map<String, List<int>> objects = {};
  int replaces = 0;
  VaultFailure? failNextList;
  bool dropDownloads = false;

  @override
  Future<Result<RemoteObject, VaultFailure>> put(
    String opaqueName,
    Stream<List<int>> ciphertext, {
    required int totalBytes,
    Map<String, String> routingProps = const {},
    String? resumeToken,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) async {
    final bytes = <int>[];
    await ciphertext.forEach(bytes.addAll);
    objects.putIfAbsent(opaqueName, () => bytes);
    return Ok(RemoteObject(remoteId: 'id:$opaqueName', name: opaqueName));
  }

  @override
  Future<Result<RemoteObject, VaultFailure>> replace(
    String opaqueName,
    List<int> bytes,
  ) async {
    replaces++;
    objects[opaqueName] = bytes;
    return Ok(RemoteObject(remoteId: 'id:$opaqueName', name: opaqueName));
  }

  @override
  Future<Result<Stream<List<int>>, VaultFailure>> get(
    String remoteId, {
    ByteRange? range,
  }) async {
    final name = remoteId.substring(3);
    final bytes = objects[name];
    if (bytes == null) {
      return Err(RemoteObjectMissing(name));
    }
    if (dropDownloads) {
      return Ok(
        Stream.error(
          const TransferInterruptedException(SyncTransportFailure()),
        ),
      );
    }
    return Ok(Stream.value(bytes));
  }

  @override
  Future<Result<List<RemoteObject>, VaultFailure>> list({
    String? namePrefix,
  }) async {
    if (failNextList case final failure?) {
      failNextList = null;
      return Err(failure);
    }
    return Ok([
      for (final name in objects.keys)
        if (namePrefix == null || name.startsWith(namePrefix))
          RemoteObject(remoteId: 'id:$name', name: name),
    ]);
  }

  Map<String, Object?> get keyring =>
      jsonDecode(utf8.decode(objects['v1/keyring.bin']!))
          as Map<String, Object?>;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// A wrap that says what it opens with, so a test can see it.
List<int> _wrap(int epoch, String passphrase) =>
    utf8.encode('mk$epoch under $passphrase');

/// Wraps and unwraps like the real key manager, minus the cryptography:
/// an epoch joins only when the passphrase opens it.
final class _Keys implements KeyManager {
  _Keys(this.epochs);

  List<KeyEpoch> epochs;

  /// The next re-wrap stops after this many epochs, as a crash would.
  int? stopRewrapAfter;

  @override
  int? get activeKeyEpoch =>
      epochs.where((e) => e.isActive).map((e) => e.epoch).firstOrNull;

  /// What every epoch's recovery wrap opens with; more than one is a
  /// keyring nobody can restore in full.
  Set<String> get opensWith => {
    for (final e in epochs)
      utf8.decode(e.wrappedMkRecovery!).split(' under ').last,
  };

  void rotateUnder(String passphrase) {
    final next = activeKeyEpoch! + 1;
    epochs = [
      for (final e in epochs)
        _epoch(e.epoch, opens: _opens(e), active: false, born: e.createdAt),
      _epoch(next, opens: passphrase),
    ];
  }

  static String _opens(KeyEpoch e) =>
      utf8.decode(e.wrappedMkRecovery!).split(' under ').last;

  @override
  Future<Result<RecoveryKeyringBlob, VaultFailure>> exportKeyring({
    required DeviceId deviceId,
  }) async => Ok(
    RecoveryKeyringBlob(
      formatVersion: 1,
      deviceId: deviceId,
      createdAt: DateTime.utc(2026),
      epochs: epochs,
    ),
  );

  @override
  Future<Result<void, VaultFailure>> changeRecoveryPassphrase(
    String newPassphrase,
  ) async {
    final stopAfter = stopRewrapAfter ?? epochs.length;
    epochs = [
      for (final (i, e) in epochs.indexed)
        if (i < stopAfter)
          _epoch(
            e.epoch,
            opens: newPassphrase,
            active: e.isActive,
            born: e.createdAt,
          )
        else
          e,
    ];
    if (stopRewrapAfter != null) {
      stopRewrapAfter = null;
      return const Err(OperationCancelled());
    }
    return const Ok(null);
  }

  @override
  Future<Result<void, VaultFailure>> importKeyring({
    required RecoveryKeyringBlob keyring,
    required String recoveryPassphrase,
  }) async {
    if (keyring.epochs.any((e) => _opens(e) != recoveryPassphrase)) {
      return const Err(AuthenticationFailed(-1));
    }
    epochs = keyring.epochs;
    return const Ok(null);
  }

  @override
  Future<Result<int, VaultFailure>> mergeKeyring({
    required RecoveryKeyringBlob keyring,
    required String recoveryPassphrase,
  }) async {
    final known = {for (final e in epochs) e.epoch};
    final missing = [
      for (final e in keyring.epochs)
        if (!known.contains(e.epoch)) e,
    ];
    if (missing.any((e) => _opens(e) != recoveryPassphrase)) {
      return const Err(AuthenticationFailed(-1));
    }
    final newest = keyring.newestEpoch;
    epochs = [
      for (final e in epochs)
        _epoch(
          e.epoch,
          opens: _opens(e),
          active: e.isActive && e.epoch > newest,
          born: e.createdAt,
        ),
      ...missing,
    ];
    return Ok(missing.length);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

final class _State implements SyncStateRepository {
  int? published;

  @override
  Future<Result<int?, VaultFailure>> keyringCloudEpoch() async => Ok(published);

  @override
  Future<Result<void, VaultFailure>> setKeyringCloudEpoch(int? epoch) async {
    published = epoch;
    return const Ok(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

final class _Secrets implements RecoverySecretStore {
  _Secrets([this.secret]);

  RecoverySecret? secret;

  @override
  Future<Result<RecoverySecret?, VaultFailure>> load() async => Ok(secret);

  @override
  Future<Result<void, VaultFailure>> save(RecoverySecret secret) async {
    this.secret = secret;
    return const Ok(null);
  }
}

final class _Random implements RandomSource {
  _Random(this._next);

  int _next;

  @override
  void fillBytes(List<int> out) {
    for (var i = 0; i < out.length; i++) {
      out[i] = _next++ & 0xFF;
    }
  }

  @override
  int nextInt(int max) => _next++ % max;
}

KeyEpoch _epoch(
  int n, {
  required String opens,
  bool active = true,
  DateTime? born,
}) => KeyEpoch(
  epoch: n,
  createdAt: born ?? DateTime.utc(2026, 1, n),
  retiredAt: active ? null : DateTime.utc(2026, 2, n),
  wrapAlgorithm: 'KEYSTORE_AES_GCM_V2',
  wrappedMkDevice: [0xDE, 0xAD, n],
  wrappedMkRecovery: _wrap(n, opens),
  kdfParamsJson: '{"salt":"s$n"}',
  keystoreAlias: 'vault.kek.$n',
  strongbox: true,
);

/// One phone of a vault.
final class _Phone {
  _Phone(
    _Cloud cloud, {
    required List<KeyEpoch> epochs,
    RecoverySecret? secret,
    int seed = 1,
  }) : keys = _Keys(epochs),
       secrets = _Secrets(secret) {
    setup = SyncSetup(
      keyManager: keys,
      cloud: cloud,
      activeKeyEpoch: () => keys.activeKeyEpoch ?? 1,
      random: _Random(seed),
      syncState: state,
      secrets: secrets,
      onEpochsAdded: (previous) async {
        followedFrom.add(previous);
        return const Ok(null);
      },
    );
  }

  final _Keys keys;
  final _State state = _State();
  final _Secrets secrets;
  final List<int> followedFrom = [];
  late final SyncSetup setup;
}

void main() {
  late _Cloud cloud;

  /// A vault made today: its secret is known from the start.
  _Phone fresh() => _Phone(
    cloud,
    epochs: [_epoch(1, opens: 'secret-a')],
    secret: const RecoverySecret('secret-a', applied: true),
  );

  /// A vault from before: made with a PIN, no secret of its own.
  _Phone old({int seed = 1}) => _Phone(
    cloud,
    epochs: [_epoch(1, opens: '482915')],
    seed: seed,
  );

  setUp(() => cloud = _Cloud());

  test('a new secret is 32 random bytes in lower-case hex', () {
    final secret = newRecoverySecret(_Random(0));
    expect(secret, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(newRecoverySecret(_Random(9)), isNot(secret));
  });

  test('the published keyring carries recovery wraps and their secret, '
      'nothing of this device', () async {
    final phone = fresh();
    expect((await phone.setup.publishKeyring(deviceId: 'd1')).isOk, isTrue);
    expect(cloud.keyring['recoverySecret'], 'secret-a');
    final epoch =
        (cloud.keyring['epochs']! as List).single as Map<String, Object?>;
    expect(epoch['wrappedMkRecovery'], base64Encode(_wrap(1, 'secret-a')));
    expect(epoch['kdfParamsJson'], '{"salt":"s1"}');
    expect(epoch.containsKey('wrappedMkDevice'), isFalse);
    expect(epoch.containsKey('keystoreAlias'), isFalse);
    expect(cloud.keyring.toString(), isNot(contains('vault.kek')));
    expect(phone.state.published, 1);
  });

  test('a keyring from before reads back without a secret', () {
    final keyring = keyringFromJson(
      '{"formatVersion":1,"deviceId":"d1","createdAt":0,"epochs":[]}',
    );
    expect(keyring.recoverySecret, isNull);
  });

  test('ensureKeyringPublished uploads once, then replaces the copy after '
      'a rotation', () async {
    final phone = fresh();
    await phone.setup.ensureKeyringPublished(deviceId: 'd1');
    await phone.setup.ensureKeyringPublished(deviceId: 'd1');
    expect(cloud.replaces, 1);
    phone.keys.rotateUnder('secret-a');
    await phone.setup.ensureKeyringPublished(deviceId: 'd1');
    expect(cloud.replaces, 2);
    expect(phone.state.published, 2);
    expect((cloud.keyring['epochs']! as List).length, 2);
  });

  test('an unreachable Drive publishes nothing', () async {
    final phone = fresh();
    cloud.failNextList = const SyncTransportFailure();
    final result = await phone.setup.publishKeyring(deviceId: 'd1');
    expect(result.errOrNull, isA<SyncTransportFailure>());
    expect(cloud.objects, isEmpty);
    expect(phone.state.published, isNull);
  });

  group('a vault made with a PIN', () {
    test('gets its own secret at the next backup, and Drive the new '
        'keyring in place of the old', () async {
      final phone = old()..state.published = 1;
      // What the older app left in Drive: opened by the PIN, no secret.
      cloud.objects['v1/keyring.bin'] = utf8.encode(
        keyringToJson(
          (await phone.keys.exportKeyring(deviceId: 'd1')).okOrNull!,
        ),
      );
      expect(cloud.keyring.containsKey('recoverySecret'), isFalse);

      expect(
        (await phone.setup.ensureKeyringPublished(deviceId: 'd1')).isOk,
        isTrue,
      );
      final secret = phone.secrets.secret!;
      expect(secret.applied, isTrue);
      expect(phone.keys.opensWith, {secret.value});
      expect(cloud.keyring['recoverySecret'], secret.value);

      // From here on the account alone restores it.
      final wiped = _Keys([]);
      final restored = await SyncSetup(
        keyManager: wiped,
        cloud: cloud,
        activeKeyEpoch: () => 1,
        random: _Random(0),
      ).restoreKeyring();
      expect(restored.okOrNull, secret.value);
      expect(wiped.epochs.single.epoch, 1);
    });

    test('cut short half way, the next backup finishes with the same '
        'secret', () async {
      final phone = _Phone(
        cloud,
        epochs: [
          _epoch(1, opens: '482915', active: false),
          _epoch(2, opens: '482915'),
        ],
      );
      phone.keys.stopRewrapAfter = 1;
      expect(
        (await phone.setup.ensureKeyringPublished(deviceId: 'd1')).isErr,
        isTrue,
      );
      final noted = phone.secrets.secret!;
      expect(noted.applied, isFalse);
      expect(phone.keys.opensWith, hasLength(2));
      expect(cloud.objects, isEmpty);

      expect(
        (await phone.setup.ensureKeyringPublished(deviceId: 'd1')).isOk,
        isTrue,
      );
      expect(phone.secrets.secret!.value, noted.value);
      expect(phone.keys.opensWith, {noted.value});
      expect(cloud.keyring['recoverySecret'], noted.value);
    });

    test('its second phone settles on the secret already in Drive', () async {
      final first = old();
      final second = old(seed: 90);
      await first.setup.ensureKeyringPublished(deviceId: 'd1');
      await second.setup.ensureKeyringPublished(deviceId: 'd2');
      expect(second.secrets.secret!.value, first.secrets.secret!.value);
      expect(second.keys.opensWith, first.keys.opensWith);
      // Nothing to add to what the first phone put there.
      expect(cloud.replaces, 1);
      expect(second.state.published, 1);
    });

    test('still restores with that PIN, and only with it', () async {
      final phone = old();
      cloud.objects['v1/keyring.bin'] = utf8.encode(
        keyringToJson(
          (await phone.keys.exportKeyring(deviceId: 'd1')).okOrNull!,
        ),
      );
      final wiped = _Keys([]);
      final setup = SyncSetup(
        keyManager: wiped,
        cloud: cloud,
        activeKeyEpoch: () => 1,
        random: _Random(0),
      );
      expect(
        (await setup.restoreKeyring()).errOrNull,
        isA<AuthenticationFailed>(),
      );
      expect(
        (await setup.restoreKeyring(recoveryPassphrase: '111111')).errOrNull,
        isA<AuthenticationFailed>(),
      );
      final restored = await setup.restoreKeyring(recoveryPassphrase: '482915');
      expect(restored.isOk, isTrue);
      // No secret to keep yet: the first backup makes one.
      expect(restored.okOrNull, isNull);
      expect(wiped.epochs, hasLength(1));
    });
  });

  test('restoreKeyring brings every epoch', () async {
    final phone = fresh();
    phone.keys.rotateUnder('secret-a');
    await phone.setup.publishKeyring(deviceId: 'd1');
    final wiped = _Keys([]);
    final result = await SyncSetup(
      keyManager: wiped,
      cloud: cloud,
      activeKeyEpoch: () => 1,
      random: _Random(0),
    ).restoreKeyring();
    expect(result.okOrNull, 'secret-a');
    expect(wiped.epochs.map((e) => e.epoch), [1, 2]);
    expect(wiped.epochs.first.isActive, isFalse);
    expect(wiped.epochs.last.isActive, isTrue);
  });

  test('no keyring on the cloud is RemoteObjectMissing', () async {
    final result = await fresh().setup.restoreKeyring();
    expect(result.errOrNull, isA<RemoteObjectMissing>());
  });

  test('a connection lost while the keyring comes down is something to try '
      'again, not a crash', () async {
    await fresh().setup.publishKeyring(deviceId: 'd1');
    cloud.dropDownloads = true;
    final wiped = fresh();
    expect(
      (await wiped.setup.restoreKeyring()).errOrNull,
      isA<SyncTransportFailure>(),
    );
    cloud.dropDownloads = false;
    expect((await wiped.setup.restoreKeyring()).isOk, isTrue);
  });

  group('two phones', () {
    test('keys rotated on one join the other, without typing', () async {
      final a = fresh();
      final b = fresh();
      await a.setup.publishKeyring(deviceId: 'a');
      a.keys.rotateUnder('secret-a');
      await a.setup.ensureKeyringPublished(deviceId: 'a');

      final added = await b.setup.mergeKeyringFromCloud(deviceId: 'b');
      expect(added.okOrNull, 1);
      expect(b.keys.activeKeyEpoch, 2);
      expect(b.followedFrom, [1]);
      expect(b.keys.opensWith, {'secret-a'});
      // Asked again, there is nothing left to take in.
      expect((await b.setup.mergeKeyringFromCloud(deviceId: 'b')).okOrNull, 0);
      expect(b.followedFrom, [1]);
    });

    test('publishing never drops an epoch the other one added', () async {
      final a = fresh();
      final b = fresh();
      a.keys.rotateUnder('secret-a');
      await a.setup.publishKeyring(deviceId: 'a');
      // B has never seen epoch 2 and publishes for the first time.
      expect((await b.setup.publishKeyring(deviceId: 'b')).isOk, isTrue);
      expect((cloud.keyring['epochs']! as List).length, 2);
      expect(b.keys.epochs.map((e) => e.epoch), [1, 2]);
      expect(b.followedFrom, [1]);
      expect(b.state.published, 2);
    });

    test('an epoch made with a PIN asks for it, once', () async {
      final a = old();
      a.keys.rotateUnder('482915');
      cloud.objects['v1/keyring.bin'] = utf8.encode(
        keyringToJson((await a.keys.exportKeyring(deviceId: 'a')).okOrNull!),
      );
      final b = fresh();
      expect(
        (await b.setup.mergeKeyringFromCloud(deviceId: 'b')).errOrNull,
        isA<KeyEpochUnknown>(),
      );
      expect(
        (await b.setup.mergeKeyringFromCloud(
          deviceId: 'b',
          recoveryPassphrase: '482915',
        )).okOrNull,
        1,
      );
      // One wrap opens with the PIN, the other with the secret: due again,
      // and the next backup makes them one.
      expect(b.keys.opensWith, hasLength(2));
      expect(b.secrets.secret!.applied, isFalse);
      await b.setup.ensureKeyringPublished(deviceId: 'b');
      expect(b.keys.opensWith, {'secret-a'});
      expect(cloud.keyring['recoverySecret'], 'secret-a');
    });
  });

  group('another vault in the same account', () {
    late _Phone other;

    setUp(() async {
      other = _Phone(
        cloud,
        epochs: [_epoch(7, opens: 'secret-z')],
        secret: const RecoverySecret('secret-z', applied: true),
      );
      await other.setup.publishKeyring(deviceId: 'elsewhere');
    });

    test('is seen before the backup moves there', () async {
      final phone = fresh();
      expect(
        (await phone.setup.cloudHoldsOtherVault(deviceId: 'd1')).okOrNull,
        isTrue,
      );
    });

    test('is never written over', () async {
      final before = cloud.objects['v1/keyring.bin'];
      final result = await fresh().setup.publishKeyring(deviceId: 'd1');
      expect(
        result.errOrNull,
        const AccountSwitchRefused(AccountSwitchBlock.otherVault),
      );
      expect(cloud.objects['v1/keyring.bin'], same(before));
    });
  });

  group('cloudHoldsOtherVault', () {
    test('an empty account holds nothing', () async {
      expect(
        (await fresh().setup.cloudHoldsOtherVault(deviceId: 'd1')).okOrNull,
        isFalse,
      );
    });

    test('this vault, even rotated since, is not another one', () async {
      final phone = fresh();
      await phone.setup.publishKeyring(deviceId: 'd1');
      phone.keys.rotateUnder('secret-a');
      expect(
        (await phone.setup.cloudHoldsOtherVault(deviceId: 'd1')).okOrNull,
        isFalse,
      );
    });
  });
}
