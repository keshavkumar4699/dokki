/// `DartKeyManager` + `DartEnvelopePrimitive`: the dev key path round-trips,
/// a dismissed "phone prompt" never yields a usable key, and a wrong
/// recovery passphrase never re-creates one.
library;

import 'package:test/test.dart';
import 'package:vault_crypto/vault_crypto.dart';
import 'package:vault_domain/vault_domain.dart';

final class _MemoryEpochs implements KeyEpochRepository {
  final Map<int, KeyEpoch> rows = {};

  @override
  Future<Result<List<KeyEpoch>, VaultFailure>> loadEpochs() async =>
      Ok(rows.values.toList());

  @override
  Future<Result<KeyEpoch?, VaultFailure>> activeEpoch() async =>
      Ok(rows.values.where((e) => e.isActive).firstOrNull);

  @override
  Future<Result<void, VaultFailure>> insertEpoch(KeyEpoch epoch) async {
    rows[epoch.epoch] = epoch;
    return const Ok(null);
  }

  @override
  Future<Result<void, VaultFailure>> retireEpoch(
    int epoch,
    DateTime retiredAt,
  ) async => const Ok(null);
}

final class _FixedClock implements Clock {
  @override
  DateTime now() => DateTime.utc(2026);
}

final class _SeededRandom implements RandomSource {
  int _seed = 7;

  @override
  void fillBytes(List<int> out) {
    for (var i = 0; i < out.length; i++) {
      _seed = (_seed * 1103515245 + 12345) & 0x7FFFFFFF;
      out[i] = _seed & 0xFF;
    }
  }

  @override
  int nextInt(int max) =>
      (_seed = (_seed * 1103515245 + 12345) & 0x7FFFFFFF) % max;
}

// Tiny costs: these tests exercise the wiring, not the KDF's strength.
const _costs = DevKdfCosts(recoveryMemoryKiB: 256, recoveryIterations: 1);

void main() {
  late _MemoryEpochs epochs;
  late DartEnvelopePrimitive primitive;
  late DartKeyManager keys;

  /// What the stand-in for the phone's prompt answers.
  var promptAnswer = true;

  DartKeyManager manager() => DartKeyManager(
    epochs: epochs,
    primitive: primitive,
    clock: _FixedClock(),
    random: _SeededRandom(),
    costs: _costs,
    confirmUser: () async => promptAnswer,
  );

  setUp(() {
    promptAnswer = true;
    epochs = _MemoryEpochs();
    primitive = DartEnvelopePrimitive();
    keys = manager();
  });

  test('createVault stores epoch 1 and unlocks', () async {
    expect(keys.activeKeyEpoch, isNull);
    final created = await keys.createVault(
      recoveryPassphrase: 'correct horse battery staple six',
    );
    expect(created.isOk, isTrue);
    expect(keys.isUnlocked, isTrue);
    expect(keys.activeKeyEpoch, 1);
    final row = epochs.rows[1]!;
    expect(row.wrapAlgorithm, DartKeyManager.wrapAlgorithm);
    expect(row.wrappedMkRecovery, isNotNull);
    expect(primitive.isBound, isTrue);
  });

  test('a second createVault is refused', () async {
    await keys.createVault(recoveryPassphrase: 'p');
    final again = await keys.createVault(recoveryPassphrase: 'q');
    expect(again.errOrNull, isA<InvalidAsset>());
  });

  test('lock clears keys; unlock after the prompt restores them', () async {
    await keys.createVault(recoveryPassphrase: 'p');
    final cipher = EnvelopeCipher(
      primitive: primitive,
      random: _SeededRandom(),
    );
    final sealed = await cipher.sealSmall(
      [1, 2, 3, 4],
      keyEpoch: 1,
      purpose: EnvelopePurpose.meta,
    );

    await keys.lock();
    expect(keys.isUnlocked, isFalse);
    expect(primitive.isBound, isFalse);

    // A fresh manager (process restart) with the same rows.
    final restarted = manager();
    expect((await restarted.restoreState()).isOk, isTrue);
    expect(restarted.activeKeyEpoch, 1);
    expect(restarted.isUnlocked, isFalse);

    final unlocked = await restarted.unlock();
    expect(unlocked.isOk, isTrue);
    final opened = await cipher.openSmall(
      sealed.ciphertext,
      expectedPurpose: EnvelopePurpose.meta,
    );
    expect(opened, [1, 2, 3, 4]);
  });

  test('a dismissed prompt is OperationCancelled and binds nothing', () async {
    await keys.createVault(recoveryPassphrase: 'p');
    await keys.lock();
    promptAnswer = false;
    expect((await keys.unlock()).errOrNull, isA<OperationCancelled>());
    expect(keys.isUnlocked, isFalse);
    expect(primitive.isBound, isFalse);
  });

  test('verifyRecoveryPassphrase does not change state', () async {
    await keys.createVault(recoveryPassphrase: 'open sesame');
    await keys.lock();
    expect(
      (await keys.verifyRecoveryPassphrase('open sesame')).okOrNull,
      isTrue,
    );
    expect((await keys.verifyRecoveryPassphrase('nope')).okOrNull, isFalse);
    expect(keys.isUnlocked, isFalse);
  });

  test('changeRecoveryPassphrase re-wraps under the new passphrase', () async {
    await keys.createVault(recoveryPassphrase: 'old one');
    expect((await keys.changeRecoveryPassphrase('new one')).isOk, isTrue);
    expect((await keys.verifyRecoveryPassphrase('old one')).okOrNull, isFalse);
    expect((await keys.verifyRecoveryPassphrase('new one')).okOrNull, isTrue);
    // The device wrap is untouched.
    await keys.lock();
    expect((await keys.unlock()).isOk, isTrue);
  });

  DartKeyManager freshManager(_MemoryEpochs rows) => DartKeyManager(
    epochs: rows,
    primitive: DartEnvelopePrimitive(),
    clock: _FixedClock(),
    random: _SeededRandom(),
    costs: _costs,
  );

  group('rotation (§8.6)', () {
    test('rotate makes a NEW master key under a new epoch', () async {
      await keys.createVault(recoveryPassphrase: 'words');
      final before = (await keys.deriveDbKey()).okOrNull!;
      expect((await keys.rotate(recoveryPassphrase: 'words')).isOk, isTrue);
      expect(keys.activeKeyEpoch, 2);
      expect(epochs.rows[1]!.isActive, isFalse);
      final after = (await keys.deriveDbKey()).okOrNull!;
      // Re-wrapping the same key would make rotation theatre.
      expect(after, isNot(equals(before)));
      // The retired epoch stays readable for the rewrap job and for the
      // open path after a crash before the database rekey.
      expect((await keys.deriveDbKey(epoch: 1)).okOrNull, before);
    });

    test('rotate refuses a wrong passphrase, storing nothing', () async {
      await keys.createVault(recoveryPassphrase: 'words');
      expect(
        (await keys.rotate(recoveryPassphrase: 'typo')).errOrNull,
        isA<AuthenticationFailed>(),
      );
      expect(epochs.rows.keys, [1]);
      expect(keys.activeKeyEpoch, 1);
    });

    test('unlock after rotation binds both epochs', () async {
      await keys.createVault(recoveryPassphrase: 'words');
      await keys.rotate(recoveryPassphrase: 'words');
      final k1 = (await keys.deriveDbKey(epoch: 1)).okOrNull!;
      final k2 = (await keys.deriveDbKey(epoch: 2)).okOrNull!;
      await keys.lock();
      final again = manager();
      expect((await again.unlock()).isOk, isTrue);
      expect((await again.deriveDbKey(epoch: 1)).okOrNull, k1);
      expect((await again.deriveDbKey()).okOrNull, k2);
    });

    test('changeRecoveryPassphrase re-wraps EVERY epoch', () async {
      await keys.createVault(recoveryPassphrase: 'old one');
      await keys.rotate(recoveryPassphrase: 'old one');
      await keys.changeRecoveryPassphrase('new one');
      // A restored device imports every epoch with the passphrase the
      // user has now — so the retired epoch must open with it too.
      final exported = (await keys.exportKeyring(deviceId: 'd1')).okOrNull!;
      final fresh = freshManager(_MemoryEpochs());
      expect(
        (await fresh.importKeyring(
          keyring: exported,
          recoveryPassphrase: 'new one',
        )).isOk,
        isTrue,
      );
      expect((await fresh.deriveDbKey(epoch: 1)).isOk, isTrue);
      expect((await fresh.deriveDbKey(epoch: 2)).isOk, isTrue);
    });
  });

  group('keyring import (§9.9) and merge', () {
    test('importKeyring brings every epoch, retired ones retired', () async {
      await keys.createVault(recoveryPassphrase: 'words');
      final k1 = (await keys.deriveDbKey()).okOrNull!;
      await keys.rotate(recoveryPassphrase: 'words');
      final k2 = (await keys.deriveDbKey()).okOrNull!;
      final exported = (await keys.exportKeyring(deviceId: 'd1')).okOrNull!;

      final other = _MemoryEpochs();
      final restored = freshManager(other);
      expect(
        (await restored.importKeyring(
          keyring: exported,
          recoveryPassphrase: 'words',
        )).isOk,
        isTrue,
      );
      expect(other.rows.keys.toList()..sort(), [1, 2]);
      expect(other.rows[1]!.isActive, isFalse);
      expect(other.rows[2]!.isActive, isTrue);
      expect(restored.isUnlocked, isTrue);
      // Same master keys, so the same K_db per epoch: a blob sealed under
      // epoch 1 on the old device opens here.
      expect((await restored.deriveDbKey(epoch: 1)).okOrNull, k1);
      expect((await restored.deriveDbKey()).okOrNull, k2);
      // …and with this device's own key after a lock.
      await restored.lock();
      expect((await restored.unlock()).isOk, isTrue);
    });

    test('importKeyring with the wrong passphrase stores nothing', () async {
      await keys.createVault(recoveryPassphrase: 'words');
      final exported = (await keys.exportKeyring(deviceId: 'd1')).okOrNull!;
      final other = _MemoryEpochs();
      final restored = freshManager(other);
      expect(
        (await restored.importKeyring(
          keyring: exported,
          recoveryPassphrase: 'nope',
        )).errOrNull,
        isA<AuthenticationFailed>(),
      );
      expect(other.rows, isEmpty);
      expect(restored.isUnlocked, isFalse);
    });

    test('mergeKeyring adds the epochs a peer rotated to', () async {
      // Device A creates the vault; device B restores it (epoch 1 only).
      await keys.createVault(recoveryPassphrase: 'words');
      final exported1 = (await keys.exportKeyring(deviceId: 'a')).okOrNull!;
      final bRows = _MemoryEpochs();
      final b = freshManager(bRows);
      await b.importKeyring(keyring: exported1, recoveryPassphrase: 'words');
      // A rotates; B merges the newer keyring.
      await keys.rotate(recoveryPassphrase: 'words');
      final exported2 = (await keys.exportKeyring(deviceId: 'a')).okOrNull!;
      final k2 = (await keys.deriveDbKey()).okOrNull!;
      final added = await b.mergeKeyring(
        keyring: exported2,
        recoveryPassphrase: 'words',
      );
      expect(added.okOrNull, 1);
      expect(b.activeKeyEpoch, 2);
      expect(bRows.rows[1]!.isActive, isFalse);
      expect((await b.deriveDbKey()).okOrNull, k2);
      // Idempotent.
      final again = await b.mergeKeyring(
        keyring: exported2,
        recoveryPassphrase: 'words',
      );
      expect(again.okOrNull, 0);
      // And B still unlocks with its own key, both epochs bound.
      await b.lock();
      expect((await b.unlock()).isOk, isTrue);
      expect((await b.deriveDbKey(epoch: 1)).isOk, isTrue);
    });
  });

  test('a keyring from another wrap (a pre-V2 vault) asks for the words, '
      'and the words bring it back', () async {
    await keys.createVault(recoveryPassphrase: 'words');
    final k1 = (await keys.deriveDbKey()).okOrNull!;
    await keys.lock();
    final row = epochs.rows[1]!;
    epochs.rows[1] = KeyEpoch(
      epoch: row.epoch,
      createdAt: row.createdAt,
      wrapAlgorithm: 'KEYSTORE_AES_GCM_V1',
      wrappedMkDevice: row.wrappedMkDevice,
      wrappedMkRecovery: row.wrappedMkRecovery,
      kdfParamsJson: row.kdfParamsJson,
      keystoreAlias: row.keystoreAlias,
      strongbox: false,
    );
    final again = manager();
    expect(
      (await again.unlock()).errOrNull,
      const KeyUnavailable(KeyUnavailableReason.keystoreInvalidated),
    );
    expect(
      (await again.recoverOnThisDevice(recoveryPassphrase: 'nope')).errOrNull,
      isA<AuthenticationFailed>(),
    );
    expect(
      (await again.recoverOnThisDevice(recoveryPassphrase: 'words')).isOk,
      isTrue,
    );
    expect((await again.deriveDbKey()).okOrNull, k1);
    expect(epochs.rows[1]!.wrapAlgorithm, DartKeyManager.wrapAlgorithm);
  });

  group('the copy in Drive opens with another secret than this phone', () {
    late RecoveryKeyringBlob published;
    late List<int> k1;

    setUp(() async {
      await keys.createVault(recoveryPassphrase: 'mine');
      k1 = (await keys.deriveDbKey()).okOrNull!;
      // Another phone of the vault put its own secret in place last.
      final other = DartKeyManager(
        epochs: _MemoryEpochs(),
        primitive: DartEnvelopePrimitive(),
        clock: _FixedClock(),
        random: _SeededRandom(),
        costs: _costs,
      );
      await other.importKeyring(
        keyring: (await keys.exportKeyring(deviceId: 'a')).okOrNull!,
        recoveryPassphrase: 'mine',
      );
      await other.changeRecoveryPassphrase('theirs');
      published = (await other.exportKeyring(deviceId: 'b')).okOrNull!;
      await keys.lock();
    });

    test('the copy itself sets this phone up again', () async {
      expect(
        (await keys.recoverOnThisDevice(
          recoveryPassphrase: 'theirs',
        )).errOrNull,
        isA<AuthenticationFailed>(),
      );
      expect(
        (await keys.recoverOnThisDevice(
          recoveryPassphrase: 'theirs',
          keyring: published,
        )).isOk,
        isTrue,
      );
      expect((await keys.deriveDbKey()).okOrNull, k1);
      // This phone's own keyring now opens with it too.
      expect((await keys.verifyRecoveryPassphrase('theirs')).okOrNull, isTrue);
    });

    test("another vault's keyring is refused", () async {
      final stranger = RecoveryKeyringBlob(
        formatVersion: 1,
        deviceId: 'x',
        createdAt: DateTime.utc(2026),
        epochs: [
          for (final e in published.epochs)
            KeyEpoch(
              epoch: e.epoch,
              createdAt: e.createdAt.add(const Duration(days: 3)),
              wrapAlgorithm: e.wrapAlgorithm,
              wrappedMkDevice: e.wrappedMkDevice,
              wrappedMkRecovery: e.wrappedMkRecovery,
              kdfParamsJson: e.kdfParamsJson,
              keystoreAlias: e.keystoreAlias,
              strongbox: false,
            ),
        ],
      );
      expect(
        (await keys.recoverOnThisDevice(
          recoveryPassphrase: 'theirs',
          keyring: stranger,
        )).errOrNull,
        isA<AuthenticationFailed>(),
      );
    });
  });
}
