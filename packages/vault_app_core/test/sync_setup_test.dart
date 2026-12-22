/// `SyncSetup` (§9.9): the keyring's cloud round trip — published in
/// recovery form only, republished when the active epoch moves on, fetched
/// and imported/merged with the passphrase.
library;

import 'dart:convert';

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

final class _Cloud implements CloudProvider {
  final Map<String, List<int>> objects = {};
  int puts = 0;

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
    puts++;
    final bytes = <int>[];
    await ciphertext.forEach(bytes.addAll);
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
    return Ok(Stream.value(bytes));
  }

  @override
  Future<Result<List<RemoteObject>, VaultFailure>> list({
    String? namePrefix,
    String? pageToken,
  }) async => Ok([
    for (final name in objects.keys)
      if (namePrefix == null || name.startsWith(namePrefix))
        RemoteObject(remoteId: 'id:$name', name: name),
  ]);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

final class _Keys implements KeyManager {
  _Keys(this.epochs);

  List<KeyEpoch> epochs;
  int active = 1;
  RecoveryKeyringBlob? merged;
  RecoveryKeyringBlob? imported;
  String? mergePassphrase;

  @override
  int? get activeKeyEpoch => active;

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
  Future<Result<void, VaultFailure>> importKeyring({
    required RecoveryKeyringBlob keyring,
    required String recoveryPassphrase,
  }) async {
    imported = keyring;
    return const Ok(null);
  }

  @override
  Future<Result<int, VaultFailure>> mergeKeyring({
    required RecoveryKeyringBlob keyring,
    required String recoveryPassphrase,
  }) async {
    merged = keyring;
    mergePassphrase = recoveryPassphrase;
    final known = {for (final e in epochs) e.epoch};
    return Ok(keyring.epochs.where((e) => !known.contains(e.epoch)).length);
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
  Future<Result<void, VaultFailure>> setKeyringCloudEpoch(int epoch) async {
    published = epoch;
    return const Ok(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

KeyEpoch _epoch(int n, {bool active = true}) => KeyEpoch(
  epoch: n,
  createdAt: DateTime.utc(2026, 1, n),
  retiredAt: active ? null : DateTime.utc(2026, 2, n),
  wrapAlgorithm: 'KEYSTORE_AES_GCM_V1',
  wrappedMkDevice: [0xDE, 0xAD, n],
  wrappedMkRecovery: [0xBE, 0xEF, n],
  kdfParamsJson: '{"salt":"s$n"}',
  keystoreAlias: 'vault.kek.$n',
  strongbox: true,
);

void main() {
  late _Cloud cloud;
  late _Keys keys;
  late _State state;
  late SyncSetup setup;

  setUp(() {
    cloud = _Cloud();
    keys = _Keys([_epoch(1)]);
    state = _State();
    setup = SyncSetup(
      keyManager: keys,
      cloud: cloud,
      activeKeyEpoch: () => keys.active,
      syncState: state,
    );
  });

  test('the published keyring carries recovery wraps only', () async {
    expect((await setup.publishKeyring(deviceId: 'd1')).isOk, isTrue);
    final json =
        jsonDecode(utf8.decode(cloud.objects['v1/keyring.bin']!))
            as Map<String, Object?>;
    final epoch = (json['epochs']! as List).single as Map<String, Object?>;
    expect(epoch['wrappedMkRecovery'], base64Encode([0xBE, 0xEF, 1]));
    expect(epoch['kdfParamsJson'], '{"salt":"s1"}');
    // Device-only material never leaves the device.
    expect(epoch.containsKey('wrappedMkDevice'), isFalse);
    expect(epoch.containsKey('keystoreAlias'), isFalse);
    expect(json.toString(), isNot(contains('vault.kek')));
    expect(state.published, 1);
  });

  test(
    'ensureKeyringPublished uploads once, then again after a rotation',
    () async {
      await setup.ensureKeyringPublished(deviceId: 'd1');
      await setup.ensureKeyringPublished(deviceId: 'd1');
      expect(cloud.puts, 1);
      // Rotation: a new active epoch → the cloud copy is stale.
      keys
        ..epochs = [_epoch(1, active: false), _epoch(2)]
        ..active = 2;
      await setup.ensureKeyringPublished(deviceId: 'd1');
      expect(cloud.puts, 2);
      expect(state.published, 2);
      final json =
          jsonDecode(utf8.decode(cloud.objects['v1/keyring.bin']!))
              as Map<String, Object?>;
      expect((json['epochs']! as List).length, 2);
    },
  );

  test('restoreKeyring imports the cloud keyring, every epoch', () async {
    keys
      ..epochs = [_epoch(1, active: false), _epoch(2)]
      ..active = 2;
    await setup.publishKeyring(deviceId: 'd1');
    final fresh = _Keys([]);
    final restoring = SyncSetup(
      keyManager: fresh,
      cloud: cloud,
      activeKeyEpoch: () => 1,
    );
    final result = await restoring.restoreKeyring(recoveryPassphrase: 'words');
    expect(result.isOk, isTrue);
    expect(fresh.imported!.epochs.map((e) => e.epoch), [1, 2]);
    expect(fresh.imported!.epochs.first.isActive, isFalse);
    expect(fresh.imported!.epochs.last.isActive, isTrue);
  });

  test('no keyring on the cloud is RemoteObjectMissing', () async {
    final result = await setup.restoreKeyring(recoveryPassphrase: 'words');
    expect(result.errOrNull, isA<RemoteObjectMissing>());
  });

  test(
    'mergeKeyringFromCloud hands the newer epochs to the key manager',
    () async {
      // The cloud holds epochs 1 and 2 (a peer rotated); this device has 1.
      final peer = _Keys([_epoch(1, active: false), _epoch(2)])..active = 2;
      await SyncSetup(
        keyManager: peer,
        cloud: cloud,
        activeKeyEpoch: () => 2,
      ).publishKeyring(deviceId: 'peer');
      final added = await setup.mergeKeyringFromCloud(
        recoveryPassphrase: 'the six words',
      );
      expect(added.okOrNull, 1);
      expect(keys.merged!.epochs.map((e) => e.epoch), [1, 2]);
      expect(keys.mergePassphrase, 'the six words');
    },
  );

  group('cloudHoldsOtherVault', () {
    test('an empty account holds nothing', () async {
      expect(
        (await setup.cloudHoldsOtherVault(deviceId: 'd1')).okOrNull,
        isFalse,
      );
    });

    test('this vault, even rotated since, is not another one', () async {
      await setup.publishKeyring(deviceId: 'd1');
      keys
        ..epochs = [_epoch(1, active: false), _epoch(2)]
        ..active = 2;
      expect(
        (await setup.cloudHoldsOtherVault(deviceId: 'd1')).okOrNull,
        isFalse,
      );
    });

    test('a keyring born at another moment is another vault', () async {
      await SyncSetup(
        keyManager: _Keys([_epoch(7)]),
        cloud: cloud,
        activeKeyEpoch: () => 7,
      ).publishKeyring(deviceId: 'elsewhere');
      expect(
        (await setup.cloudHoldsOtherVault(deviceId: 'd1')).okOrNull,
        isTrue,
      );
    });
  });
}
