/// §8.6 end to end: create vault → rotate → rewrap every blob header →
/// the vault still opens its bytes, now under the new epoch.
///
/// Uses the dev (pure-Dart) key backend so the whole rotation runs
/// in-process; the native path shares the same `KeyManager` contract.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_crypto/vault_crypto.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_storage/vault_storage.dart';

final class _Ids implements IdGenerator {
  int _n = 0;

  @override
  String newEntityId() => 'e${++_n}';

  @override
  String newBlobId() => 'ab${(++_n).toString().padLeft(6, '0')}-blob';
}

final class _Random implements RandomSource {
  int _seed = 99;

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

final class _FixedClock implements Clock {
  DateTime _now = DateTime.utc(2026);

  @override
  DateTime now() => _now;

  void advance(Duration by) => _now = _now.add(by);
}

/// In-memory `BlobEpochRepository` over the written refs.
final class _EpochBlobs implements BlobEpochRepository {
  final Map<String, BlobEpochRef> rows = {};
  final Map<String, List<int>> wrapped = {};

  @override
  Future<Result<int, VaultFailure>> countBelowEpoch(int epoch) async =>
      Ok(rows.values.where((r) => r.keyEpoch < epoch).length);

  @override
  Future<Result<List<BlobEpochRef>, VaultFailure>> listBelowEpoch(
    int epoch, {
    int limit = 200,
  }) async => Ok(
    [
      for (final ref in rows.values)
        if (ref.keyEpoch < epoch) ref,
    ].take(limit).toList(),
  );

  final Map<String, String> resealedSha = {};

  @override
  Future<Result<void, VaultFailure>> updateBlobEpoch(
    BlobId blobId, {
    required int toEpoch,
    required List<int> wrappedDek,
    String? ciphertextSha256,
    int? ciphertextSize,
  }) async {
    final existing = rows[blobId]!;
    rows[blobId] = BlobEpochRef(
      id: blobId,
      purpose: existing.purpose,
      keyEpoch: toEpoch,
    );
    wrapped[blobId] = wrappedDek;
    if (ciphertextSha256 != null) {
      resealedSha[blobId] = ciphertextSha256;
    }
    return const Ok(null);
  }
}

void main() {
  late Directory root;
  late KeyringFile keyring;
  late DartKeyManager keyManager;
  late FileBlobStore store;
  late _EpochBlobs epochBlobs;
  late KeyRotationJob job;
  late EnvelopeCipher cipher;
  final clock = _FixedClock();

  setUp(() async {
    root = await Directory.systemTemp.createTemp('dokki_rotate_');
    keyring = KeyringFile(rootDir: root.path);
    final primitive = DartEnvelopePrimitive();
    keyManager = DartKeyManager(
      epochs: keyring,
      primitive: primitive,
      clock: clock,
      random: _Random(),
    );
    await keyManager.createVault(
      recoveryPassphrase: 'correct horse battery staple',
    );
    epochBlobs = _EpochBlobs();
    cipher = EnvelopeCipher(primitive: primitive, random: _Random());
    store = FileBlobStore(
      rootDir: root.path,
      crypto: CryptoEngineImpl(
        cipher: cipher,
        activeKeyEpoch: () => keyManager.activeKeyEpoch ?? 1,
      ),
      ids: _Ids(),
      activeKeyEpoch: () => keyManager.activeKeyEpoch ?? 1,
      headerRewriter: EnvelopeHeaderRewriter(primitive),
    );
    job = KeyRotationJob(
      keyManager: keyManager,
      epochBlobs: epochBlobs,
      blobStore: store,
      activeKeyEpoch: () => keyManager.activeKeyEpoch ?? 1,
    );
  });

  tearDown(() => root.delete(recursive: true));

  Future<BlobRef> writeSecret(List<int> bytes) async {
    final result = await store.write(
      Stream.value(bytes),
      storageClass: StorageClass.asset,
      expectedSize: bytes.length,
    );
    return result.fold((ref) {
      epochBlobs.rows[ref.id] = BlobEpochRef(
        id: ref.id,
        purpose: EnvelopePurpose.asset,
        keyEpoch: ref.keyEpoch,
      );
      epochBlobs.wrapped[ref.id] = ref.wrappedDek;
      return ref;
    }, (f) => throw StateError('$f ${f.cause}'));
  }

  test(
    'rotation rewraps every header; bytes still open under the new epoch',
    () async {
      final secrets = [
        utf8.encode('passport-front ' * 100),
        utf8.encode('passport-back ' * 100),
        utf8.encode('signature ' * 100),
      ];
      final refs = [for (final s in secrets) await writeSecret(s)];
      expect(refs.every((r) => r.keyEpoch == 1), isTrue);

      // §8.6 steps 1–3: new master key, old epoch retired but readable.
      final rotated = await keyManager.rotate(
        recoveryPassphrase: 'correct horse battery staple',
      );
      expect(rotated.isOk, isTrue, reason: '${rotated.errOrNull}');
      expect(keyManager.activeKeyEpoch, 2);

      // §8.6 step 4: the job rewrites every header.
      final report = (await job.run()).okOrNull!;
      expect(report.rewrapped, 3);
      expect(report.remaining, 0);
      expect(
        epochBlobs.rows.values.every((r) => r.keyEpoch == 2),
        isTrue,
        reason: 'every blob row moved to the new epoch',
      );

      // The bytes still open — the DEK is the same, rewrapped (§8.6 M9).
      for (var i = 0; i < refs.length; i++) {
        final read = await store.readSmall(refs[i].id, maxBytes: 64 * 1024);
        expect(read.okOrNull, secrets[i], reason: refs[i].id);
        // The row's wrapped DEK matches the file header's.
        final headerBytes = await File(
          p.join(root.path, refs[i].relPath.replaceAll('/', p.separator)),
        ).openRead(0, 512).fold<List<int>>([], (b, c) => b..addAll(c));
        final header = EnvelopeHeader.parse(Uint8List.fromList(headerBytes));
        expect(header.keyEpoch, 2);
        expect(header.wrappedDek, epochBlobs.wrapped[refs[i].id]);
      }

      // A new blob seals under epoch 2 from here on.
      final fresh = await writeSecret(utf8.encode('new scan ' * 100));
      expect(fresh.keyEpoch, 2);
    },
  );

  test('a header-only rewrap keeps ciphertext_sha256: what the op log '
      'carried still verifies a download of the rotated file', () async {
    final secret = utf8.encode('driving licence ' * 300);
    final ref = await writeSecret(secret);
    final path = p.join(root.path, ref.relPath.replaceAll('/', p.separator));
    final before = await File(path).readAsBytes();
    expect(EnvelopeBodyDigest.of(before), ref.ciphertextSha256);

    await keyManager.rotate(recoveryPassphrase: 'correct horse battery staple');
    final report = (await job.run()).okOrNull!;
    expect(report.rewrapped, 1);
    // Header-only: no new digest was reported for the row.
    expect(epochBlobs.resealedSha, isEmpty);

    final after = await File(path).readAsBytes();
    expect(after, isNot(before), reason: 'the header did change');
    expect(EnvelopeBodyDigest.of(after), ref.ciphertextSha256);
    // The digest the AddVersionOp carried at commit time still accepts
    // the rotated bytes (§9.8 download verification, T12).
    final downloaded = await store.writeSealed(
      'ab000077-peer',
      Stream.value(after),
      expectedCiphertextSha256: ref.ciphertextSha256,
    );
    expect(downloaded.isOk, isTrue, reason: '${downloaded.errOrNull}');
    expect(
      (await store.readSmall('ab000077-peer', maxBytes: 64 * 1024)).okOrNull,
      secret,
    );
    // …and a body that was tampered with is still caught.
    final tampered = Uint8List.fromList(after);
    tampered[tampered.length - 40] ^= 0x01;
    final rejected = await store.writeSealed(
      'ab000078-peer',
      Stream.value(tampered),
      expectedCiphertextSha256: ref.ciphertextSha256,
    );
    expect(rejected.errOrNull, isA<RemoteObjectTampered>());
  });

  test(
    'an interrupted rewrap resumes: a fresh job over the same rows finishes '
    'the rest, and the database opens under the retired epoch meanwhile',
    () async {
      final secrets = [
        for (var i = 0; i < 5; i++) utf8.encode('page $i ' * 100),
      ];
      final refs = [for (final s in secrets) await writeSecret(s)];
      final k1 = (await keyManager.deriveDbKey()).okOrNull!;
      await keyManager.rotate(
        recoveryPassphrase: 'correct horse battery staple',
      );
      // Two blobs per batch; the "process" dies after the first batch.
      final small = KeyRotationJob(
        keyManager: keyManager,
        epochBlobs: epochBlobs,
        blobStore: store,
        activeKeyEpoch: () => keyManager.activeKeyEpoch ?? 1,
        batchSize: 2,
      );
      final first = (await small.run()).okOrNull!;
      expect(first.rewrapped, 2);
      expect(first.remaining, 3);
      // Every blob still opens, whichever epoch it sits on (§8.6: old
      // epochs stay readable until the job finishes).
      for (var i = 0; i < refs.length; i++) {
        expect(
          (await store.readSmall(refs[i].id, maxBytes: 64 * 1024)).okOrNull,
          secrets[i],
        );
      }
      // The database key of the retired epoch is still derivable — what
      // the open path needs when the crash landed before the rekey.
      expect((await keyManager.deriveDbKey(epoch: 1)).okOrNull, k1);
      expect((await keyManager.deriveDbKey()).okOrNull, isNot(k1));

      // "Next launch": a new driver over the same store/rows.
      final driver = KeyRotationDriver();
      final seen = <int>[];
      final sub = driver.remaining.listen(seen.add);
      final drained = await driver.drain(small);
      expect(drained.isOk, isTrue);
      // Broadcast events are delivered a turn later than they are added.
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(seen, [1, 0]);
      expect(driver.lastRemaining, 0);
      expect(epochBlobs.rows.values.every((r) => r.keyEpoch == 2), isTrue);
      // Idempotent: nothing left to do.
      expect((await job.run()).okOrNull!.rewrapped, 0);
      driver.dispose();
    },
  );

  test('a legacy alg-1 blob is re-sealed on rotation, and its row gets the '
      'new digest', () async {
    // A file from before Phase 9, sealed with the chunk AAD bound to the
    // header tag — the header cannot be rewritten in place.
    final secret = utf8.encode('old passport ' * 200);
    // The store only writes current-format files; the legacy bytes come
    // straight from the cipher, under the same keys.
    final legacySealed = <int>[];
    await cipher
        .sealStream(
          Stream.value(secret),
          keyEpoch: 1,
          purpose: EnvelopePurpose.asset,
          algorithmId: algIdLegacy,
        )
        .forEach(legacySealed.addAll);
    expect(legacySealed[6], algIdLegacy);
    const id = 'ab000099-legacy';
    final relPath = BlobPaths.relPathFor(StorageClass.asset, id);
    final file = File(store.paths.absolute(relPath));
    await file.parent.create(recursive: true);
    await file.writeAsBytes(legacySealed);
    final legacyHeader = EnvelopeHeader.parse(Uint8List.fromList(legacySealed));
    epochBlobs.rows[id] = const BlobEpochRef(
      id: id,
      purpose: EnvelopePurpose.asset,
      keyEpoch: 1,
    );
    epochBlobs.wrapped[id] = legacyHeader.wrappedDek;
    // It opens as-is: the format change never stranded it.
    expect((await store.readSmall(id, maxBytes: 64 * 1024)).okOrNull, secret);

    final rotated = await keyManager.rotate(
      recoveryPassphrase: 'correct horse battery staple',
    );
    expect(rotated.isOk, isTrue, reason: '${rotated.errOrNull}');
    final report = (await job.run()).okOrNull!;
    expect(report.rewrapped, 1);
    expect(report.remaining, 0);

    final bytes = await file.readAsBytes();
    final header = EnvelopeHeader.parse(bytes);
    expect(header.algorithmId, algIdCurrent, reason: 'upgraded on the way');
    expect(header.keyEpoch, 2);
    expect(header.wrappedDek, isNot(legacyHeader.wrappedDek));
    expect(epochBlobs.wrapped[id], header.wrappedDek);
    expect(epochBlobs.rows[id]!.keyEpoch, 2);
    // The body changed, so the row learned the new digest and size.
    expect(epochBlobs.resealedSha[id], hasLength(64));
    expect((await store.readSmall(id, maxBytes: 64 * 1024)).okOrNull, secret);
    expect(File('${file.path}.part').existsSync(), isFalse);
  });

  test('a key-backend refusal during rewrap is a typed failure and leaves '
      'the file untouched', () async {
    final secret = utf8.encode('visa ' * 100);
    final ref = await writeSecret(secret);
    final path = p.join(root.path, ref.relPath.replaceAll('/', p.separator));
    final before = await File(path).readAsBytes();
    final result = await store.rewrapBlobHeader(
      ref.id,
      toEpoch: 2,
      rewrapDek: (_, {required fromEpoch, required purpose}) async =>
          const Err(KeyUnavailable(KeyUnavailableReason.vaultLocked)),
    );
    expect(result.errOrNull, isA<KeyUnavailable>());
    expect(await File(path).readAsBytes(), before);
    expect(File('$path.part').existsSync(), isFalse);
    // The job reports it the same way — a lock mid-job, say — and
    // rewraps nothing; the next open resumes.
    await keyManager.rotate(recoveryPassphrase: 'correct horse battery staple');
    await keyManager.lock();
    final run = await job.run();
    final failure = run.errOrNull;
    expect(failure, isA<KeyRotationFailed>());
    expect((failure! as KeyRotationFailed).fromEpoch, 1);
    expect(failure.cause, isA<KeyUnavailable>());
    expect(epochBlobs.rows[ref.id]!.keyEpoch, 1);
    expect(await File(path).readAsBytes(), before);
  });

  test('a file already rewritten before the row caught up is not rewrapped '
      'again: the header epoch is the truth', () async {
    final secret = utf8.encode('deed ' * 100);
    final ref = await writeSecret(secret);
    await keyManager.rotate(recoveryPassphrase: 'correct horse battery staple');
    // First pass rewrites the file…
    final first = (await job.run()).okOrNull!;
    expect(first.rewrapped, 1);
    // …and "the process died" before the row update landed.
    epochBlobs.rows[ref.id] = BlobEpochRef(
      id: ref.id,
      purpose: EnvelopePurpose.asset,
      keyEpoch: 1,
    );
    final path = p.join(root.path, ref.relPath.replaceAll('/', p.separator));
    final onDisk = await File(path).readAsBytes();
    // The old code asked the key backend to unwrap the epoch-2 DEK under
    // epoch 1 and failed forever; now the row simply catches up.
    final second = (await job.run()).okOrNull!;
    expect(second.rewrapped, 1);
    expect(second.remaining, 0);
    expect(epochBlobs.rows[ref.id]!.keyEpoch, 2);
    expect(await File(path).readAsBytes(), onDisk, reason: 'untouched');
    expect(epochBlobs.wrapped[ref.id], EnvelopeHeader.parse(onDisk).wrappedDek);
    expect(
      (await store.readSmall(ref.id, maxBytes: 64 * 1024)).okOrNull,
      secret,
    );
  });

  test('rotation with a wrong passphrase stores nothing', () async {
    final before = (await keyring.loadEpochs()).okOrNull!;
    final wrongWords = await keyManager.rotate(
      recoveryPassphrase: 'correct horse battery stapler',
    );
    expect(wrongWords.errOrNull, isA<AuthenticationFailed>());
    expect(
      (await keyring.loadEpochs()).okOrNull,
      hasLength(before.length),
      reason: 'no partial epoch survives a wrong passphrase',
    );
    expect(keyManager.activeKeyEpoch, 1);
  });
}
