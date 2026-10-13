/// Two full `SyncEngine` instances over one `FakeCloudProvider` (§13.5
/// lite): real crypto, real sealer/reducer/executor, two devices. The
/// capstone of Phase 7: offline divergence, convergence, deterministic
/// conflict winner, and nothing lost.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart' show sha256;
import 'package:cryptography/cryptography.dart';
import 'package:test/test.dart';
import 'package:vault_crypto/vault_crypto.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_sync/vault_sync.dart';

import 'support/fakes.dart';

/// A blob store that really seals/opens Envelope v1 via the dev
/// primitive, so segments move as ciphertext exactly as in production.
final class _SealedMemBlobStore implements BlobStore {
  _SealedMemBlobStore(this.crypto, this.ids);

  final CryptoEngine crypto;
  final SequenceIds ids;
  final Map<String, List<int>> blobs = {};

  @override
  Future<Result<BlobRef, VaultFailure>> write(
    Stream<List<int>> source, {
    required StorageClass storageClass,
    required int expectedSize,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) async {
    final id = ids.newBlobId();
    final bytes = <int>[];
    await crypto
        .sealStream(source, keyEpoch: 1, purpose: _purposeOf(storageClass))
        .forEach(bytes.addAll);
    blobs[id] = bytes;
    return Ok(
      BlobRef(
        id: id,
        storageClass: storageClass,
        relPath: 'mem/$id',
        keyEpoch: 1,
        wrappedDek: const [1],
        plaintextSize: expectedSize,
        ciphertextSize: bytes.length,
        ciphertextSha256: 'ab' * 32,
        plaintextSha256: 'cd' * 32,
      ),
    );
  }

  @override
  Future<Result<BlobHandle, VaultFailure>> openRead(BlobId id) async =>
      blobs.containsKey(id) ? Ok(_Handle(id)) : Err(CorruptFile(id));

  @override
  Stream<List<int>>? ciphertextStream(BlobHandle handle) =>
      blobs[handle.token] == null ? null : Stream.value(blobs[handle.token]!);

  @override
  Future<Result<({int ciphertextSize, String ciphertextSha256}), VaultFailure>>
  writeSealed(
    BlobId id,
    Stream<List<int>> ciphertext, {
    StorageClass storageClass = StorageClass.asset,
    required String expectedCiphertextSha256,
    CancellationToken? cancel,
  }) async {
    final bytes = <int>[];
    await ciphertext.forEach(bytes.addAll);
    blobs[id] = bytes;
    return Ok((ciphertextSize: bytes.length, ciphertextSha256: ''));
  }

  /// Opens and decrypts a stored blob (test helper).
  Future<List<int>> openPlaintext(BlobId id) async {
    final bytes = <int>[];
    await crypto
        .openStream(
          Stream.value(blobs[id]!),
          expectedPurpose: EnvelopePurpose.logSegment,
        )
        .forEach(bytes.addAll);
    return bytes;
  }

  EnvelopePurpose _purposeOf(StorageClass cls) => switch (cls) {
    StorageClass.asset => EnvelopePurpose.asset,
    StorageClass.thumbnail => EnvelopePurpose.thumbnail,
    StorageClass.exportArtifact => EnvelopePurpose.exportArtifact,
    StorageClass.syncLog => EnvelopePurpose.logSegment,
  };

  @override
  Future<Result<List<int>, VaultFailure>> readSmall(
    BlobId id, {
    int maxBytes = 256 * 1024,
  }) async => Ok(blobs[id]!);

  @override
  Future<Result<void, VaultFailure>> verify(BlobId id) async => const Ok(null);

  @override
  Future<Result<void, VaultFailure>> evict(BlobId id) => purge(id);

  @override
  Future<Result<void, VaultFailure>> purge(BlobId id) async {
    blobs.remove(id);
    return const Ok(null);
  }

  @override
  Future<Result<bool, VaultFailure>> exists(BlobId id) async =>
      Ok(blobs.containsKey(id));
}

final class _Handle implements BlobHandle {
  const _Handle(this.token);

  @override
  final String token;

  @override
  int? get plaintextSize => null;
}

/// One simulated device: engine + full in-memory port stack.
final class _Device {
  _Device(this.id, this.crypto, this.cloud) {
    clock = FakeClock();
    final ids = SequenceIds();
    syncState = InMemorySyncState();
    apply = InMemoryApplyPort();
    blobStore = _SealedMemBlobStore(crypto, ids);
    engine = SyncEngine(
      deviceId: id,
      syncState: syncState,
      apply: apply,
      blobStore: blobStore,
      cloud: cloud,
      crypto: crypto,
      ids: ids,
      clock: clock,
      random: SeededRandom(),
    );
  }

  final String id;
  final CryptoEngine crypto;
  final FakeCloudProvider cloud;
  late final FakeClock clock;
  late final InMemorySyncState syncState;
  late final InMemoryApplyPort apply;
  late final _SealedMemBlobStore blobStore;
  late final SyncEngine engine;

  int _hlcCounter = 0;

  Hlc nextHlc() => Hlc(clock.now().millisecondsSinceEpoch, _hlcCounter++, id);

  /// Emits the create-entry op set into the local log (what
  /// `EntryRepositoryImpl` does in production). With [withBlob], the
  /// version's sealed bytes exist locally and their upload is queued, so
  /// a peer can really fetch them.
  Future<void> createEntry(
    String entryId,
    String assetId, {
    bool withBlob = false,
  }) async {
    final hlc = nextHlc();
    var ciphertextSha = 'ab' * 32;
    if (withBlob) {
      final sealed = <int>[];
      await crypto
          .sealStream(
            Stream.value(utf8.encode('pixels-of-$assetId')),
            keyEpoch: 1,
            purpose: EnvelopePurpose.asset,
          )
          .forEach(sealed.addAll);
      ciphertextSha = shaHex(sealed);
      await blobStore.writeSealed(
        'blob-v0-$assetId',
        Stream.value(sealed),
        expectedCiphertextSha256: ciphertextSha,
      );
      await syncState.enqueueUploadBlob(
        blobId: 'blob-v0-$assetId',
        remoteName: 'b_blob-v0-$assetId.bin',
        idempotencyKey: 'upload:blob-v0-$assetId',
        priority: 100,
        now: clock.now(),
      );
    }
    for (final op in <SyncOp>[
      UpsertEntryOp(
        hlc: hlc,
        origin: id,
        id: entryId,
        type: 'PHOTO',
        sealedTitleBase64: base64Encode(utf8.encode('doc-$entryId')),
        sealedNoteBase64: null,
        sealedTagsBase64: null,
        createdAtMillis: hlc.physicalMillis,
        deletedAtMillis: null,
      ),
      UpsertAssetOp(
        hlc: hlc,
        origin: id,
        id: assetId,
        entryId: entryId,
        role: 'PRIMARY',
        ordinal: 0,
        createdAtMillis: hlc.physicalMillis,
      ),
      AddVersionOp(
        hlc: hlc,
        origin: id,
        id: 'v0-$assetId',
        assetId: assetId,
        parentVersionId: null,
        kind: 'ORIGINAL',
        seq: 0,
        blobId: 'blob-v0-$assetId',
        recipeJson: null,
        recipeDeterministic: true,
        meta: ImageMeta(
          width: 10,
          height: 10,
          mime: 'image/jpeg',
          plaintextSha256: 'cd' * 32,
          byteSize: 100,
        ),
        createdAtMillis: hlc.physicalMillis,
        blobKeyEpoch: 1,
        blobWrappedDekBase64: base64Encode(const [1, 2, 3]),
        blobCiphertextSha256: ciphertextSha,
        blobCiphertextSize: 160,
      ),
      SetCurrentOp(
        hlc: hlc,
        origin: id,
        assetId: assetId,
        versionId: 'v0-$assetId',
      ),
    ]) {
      await syncState.appendLogOp(op, now: clock.now());
    }
  }

  /// Emits a retention eviction of [versionId] (§10.3 replicated).
  Future<void> evict(String versionId) async {
    await syncState.appendLogOp(
      EvictVersionOp(hlc: nextHlc(), origin: id, versionId: versionId),
      now: clock.now(),
    );
  }

  /// What `EntryRepositoryImpl` does alongside emitting: the device's own
  /// state moves too. Replaying its own ops through the reducer is the
  /// cheapest faithful stand-in.
  Future<void> applyOwnLog() async {
    final ops = (await syncState.openSegmentOps(id)).okOrNull!;
    await MergeReducer(
      apply: apply,
      syncState: syncState,
      ids: SequenceIds(),
      clock: clock,
    ).replay(ops);
  }

  /// Seals whatever is in the open segment right now.
  Future<void> seal() async {
    final sealer = SegmentSealer(
      syncState: syncState,
      blobStore: blobStore,
      clock: clock,
      maxAge: Duration.zero,
    );
    (await sealer.sealIfDue(id)).fold((_) {}, (f) => throw StateError('$f'));
  }

  /// Emits an edit (new version + pointer move), the §9.5 v7/v8 shape.
  Future<void> edit(String assetId, String versionId, String parentId) async {
    final hlc = nextHlc();
    for (final op in <SyncOp>[
      AddVersionOp(
        hlc: hlc,
        origin: id,
        id: versionId,
        assetId: assetId,
        parentVersionId: parentId,
        kind: 'DERIVED',
        seq: 1,
        blobId: 'blob-$versionId',
        recipeJson: '[{"op":"rotate","quarterTurns":1}]',
        recipeDeterministic: true,
        meta: ImageMeta(
          width: 10,
          height: 10,
          mime: 'image/jpeg',
          plaintextSha256: 'cd' * 32,
          byteSize: 100,
        ),
        createdAtMillis: hlc.physicalMillis,
        blobKeyEpoch: 1,
        blobWrappedDekBase64: base64Encode(const [1, 2, 3]),
        blobCiphertextSha256: 'ab' * 32,
        blobCiphertextSize: 160,
      ),
      SetCurrentOp(
        hlc: hlc,
        origin: id,
        assetId: assetId,
        versionId: versionId,
      ),
    ]) {
      await syncState.appendLogOp(op, now: clock.now());
    }
  }

  Future<SyncCycleReport> sync() => engine.syncNow().then(
    (r) => r.fold((v) => v, (f) => throw StateError('$f')),
  );
}

String shaHex(List<int> bytes) => sha256
    .convert(bytes)
    .bytes
    .map((b) => b.toRadixString(16).padLeft(2, '0'))
    .join();

void main() {
  late FakeCloudProvider cloud;
  late CryptoEngine crypto;
  late _Device a;
  late _Device b;

  setUp(() {
    cloud = FakeCloudProvider();
    final primitive = DartEnvelopePrimitive()
      ..bindMasterKey(1, SecretKey(List<int>.filled(32, 7)));
    crypto = CryptoEngineImpl(
      cipher: EnvelopeCipher(primitive: primitive, random: SeededRandom()),
      activeKeyEpoch: () => 1,
    );
    a = _Device('device-a', crypto, cloud);
    b = _Device('device-b', crypto, cloud);
  });

  test('a sealed segment reaches the peer and converges state', () async {
    await a.createEntry('entry-1', 'asset-1');
    // Force the segment to seal now (default 5-minute age would defer).
    final sealer = SegmentSealer(
      syncState: a.syncState,
      blobStore: a.blobStore,
      clock: a.clock,
      maxAge: Duration.zero,
    );
    expect((await sealer.sealIfDue(a.id)).okOrNull, isNotNull);
    await a.sync();

    // The segment is on the "cloud" as ciphertext.
    expect(cloud.objects.values, isNotEmpty);
    final uploaded = cloud.putPayloads.first;
    expect(
      utf8.decode(uploaded, allowMalformed: true),
      isNot(contains('upsertEntry')),
      reason: 'segments travel sealed, never as readable JSON (T5)',
    );

    await b.sync();
    expect(b.apply.entries, contains('entry-1'));
    expect(b.apply.assets, contains('asset-1'));
    expect(b.apply.versions, contains('v0-asset-1'));
    final pointer = (await b.apply.currentPointer('asset-1')).okOrNull!;
    expect(pointer.versionId, 'v0-asset-1');
    // Downloads were queued for the remote-only blob.
    expect(
      (await b.syncState.pendingOps()).okOrNull!.map((op) => op.opType),
      contains(SyncQueueOpType.downloadBlob),
    );
  });

  test('a peer\'s blob lands on the other device: fetched by name, verified, '
      'flipped to PRESENT, and the version is materialized', () async {
    await a.createEntry('entry-1', 'asset-1', withBlob: true);
    await a.seal();
    await a.sync(); // uploads the segment AND the blob
    expect(
      cloud.objects.values.map((o) => o.name),
      containsAll(['b_blob-v0-asset-1.bin']),
    );

    final report = await b.sync();
    expect(report.segmentsApplied, 1);
    expect(report.downloads, 1, reason: 'the download ran in this cycle');
    expect(b.blobStore.blobs, contains('blob-v0-asset-1'));
    expect(b.syncState.presentBlobs, contains('blob-v0-asset-1'));
    final cloudObject = b.syncState.cloudObjects['blob-v0-asset-1']!;
    expect(cloudObject.remoteId, isNotNull);
    expect(cloudObject.state, CloudObjectState.uploaded);
    // The bytes are the uploader's, byte for byte.
    expect(
      b.blobStore.blobs['blob-v0-asset-1'],
      a.blobStore.blobs['blob-v0-asset-1'],
    );
    // Nothing pending: no dead-lettered download row left behind.
    expect((await b.syncState.pendingOps()).okOrNull, isEmpty);
  });

  test(
    'a blob whose upload has not landed yet is retried, not dead-lettered',
    () async {
      await a.createEntry('entry-1', 'asset-1', withBlob: true);
      await a.seal();
      // Only the segment reaches the cloud this time: the blob's bytes
      // are briefly unreadable (transient), so the peer sees the op
      // before the bytes.
      final stashed = a.blobStore.blobs.remove('blob-v0-asset-1')!;
      await a.sync();
      a.blobStore.blobs['blob-v0-asset-1'] = stashed;
      expect(
        cloud.objects.values.map((o) => o.name),
        isNot(contains('b_blob-v0-asset-1.bin')),
      );

      final first = await b.sync();
      expect(first.downloads, 0);
      expect(b.syncState.presentBlobs, isNot(contains('blob-v0-asset-1')));
      final pending = (await b.syncState.pendingOps()).okOrNull!;
      expect(
        pending.map((op) => op.opType),
        contains(SyncQueueOpType.downloadBlob),
      );
      expect(pending.single.attempts, 1);

      // The uploader recovers; the download row is due again.
      a.clock.advance(const Duration(hours: 1));
      await a.sync();
      expect(
        cloud.objects.values.map((o) => o.name),
        contains('b_blob-v0-asset-1.bin'),
      );
      b.clock.advance(const Duration(hours: 1));
      await b.sync();
      expect(b.syncState.presentBlobs, contains('blob-v0-asset-1'));
      expect((await b.syncState.pendingOps()).okOrNull, isEmpty);
    },
  );

  test('a stale pointer echo is not a fork', () async {
    await a.createEntry('entry-1', 'asset-1');
    await a.seal();
    await a.sync();
    await b.sync();
    // B edits on top of A's v0, syncs; A applies it (fast-forward).
    await b.edit('asset-1', 'v8', 'v0-asset-1');
    await b.applyOwnLog();
    await b.seal();
    await b.sync();
    await a.sync();
    expect((await a.apply.currentPointer('asset-1')).okOrNull!.versionId, 'v8');
    // A edits on top of v8. Then a late echo of "current = v8" from B's
    // next segment must be a no-op, not a conflict against v9.
    a.clock.advance(const Duration(minutes: 1));
    await a.edit('asset-1', 'v9', 'v8');
    await a.applyOwnLog();
    await b.syncState.appendLogOp(
      SetCurrentOp(
        hlc: b.nextHlc(),
        origin: b.id,
        assetId: 'asset-1',
        versionId: 'v8',
      ),
      now: b.clock.now(),
    );
    await b.seal();
    await b.sync();
    await a.sync();
    expect((await a.apply.currentPointer('asset-1')).okOrNull!.versionId, 'v9');
    expect(a.syncState.conflicts, isEmpty);
  });

  test('a peer\'s eviction drops the local file too', () async {
    await a.createEntry('entry-1', 'asset-1', withBlob: true);
    await a.seal();
    await a.sync();
    await b.sync();
    expect(b.blobStore.blobs, contains('blob-v0-asset-1'));
    await a.edit('asset-1', 'v1', 'v0-asset-1');
    await a.evict('v0-asset-1');
    await a.seal();
    await a.sync();
    await b.sync();
    expect(b.apply.versions['v0-asset-1']!.evicted, isTrue);
    expect(b.blobStore.blobs, isNot(contains('blob-v0-asset-1')));
  });

  test('a listing failure is the cycle\'s outcome, not "up to date"', () async {
    cloud.listFailure = const SyncTransportFailure(httpStatus: 503);
    final result = await a.engine.syncNow();
    expect(result.errOrNull, isA<SyncTransportFailure>());
  });

  test('sealNow uploads an open segment younger than the seal age', () async {
    await a.createEntry('entry-1', 'asset-1');
    final lazy = await a.sync();
    expect(lazy.sealedSegment, isFalse);
    final forced = (await a.engine.syncNow(sealNow: true)).okOrNull!;
    expect(forced.sealedSegment, isTrue);
    expect(cloud.objects.values.map((o) => o.name), contains(startsWith('l_')));
  });

  test(
    'offline divergence: both edits survive, one deterministic winner',
    () async {
      await a.createEntry('entry-1', 'asset-1');
      final sealer = SegmentSealer(
        syncState: a.syncState,
        blobStore: a.blobStore,
        clock: a.clock,
        maxAge: Duration.zero,
      );
      await sealer.sealIfDue(a.id);
      await a.sync();
      await b.sync();
      // Partition. A writes v7 (newer), B writes v8 (older).
      a.clock.advance(const Duration(minutes: 2));
      await a.edit('asset-1', 'v7', 'v0-asset-1');
      await b.edit('asset-1', 'v8', 'v0-asset-1');
      // Heal: two rounds to quiesce.
      final sealerB = SegmentSealer(
        syncState: b.syncState,
        blobStore: b.blobStore,
        clock: b.clock,
        maxAge: Duration.zero,
      );
      await sealer.sealIfDue(a.id);
      await sealerB.sealIfDue(b.id);
      await a.sync();
      await b.sync();
      await a.sync();
      await b.sync();

      final pa = (await a.apply.currentPointer('asset-1')).okOrNull!;
      final pb = (await b.apply.currentPointer('asset-1')).okOrNull!;
      expect(pa.versionId, pb.versionId, reason: 'pointers converge');
      expect(pa.versionId, 'v7', reason: 'higher HLC wins on both devices');
      // Both versions exist on both devices — nothing was overwritten (M2).
      for (final d in [a, b]) {
        expect(d.apply.versions.keys, containsAll(['v7', 'v8']));
      }
      // Exactly one conflict, same provisional winner on both.
      expect(
        a.syncState.conflicts.values.single.provisionalWinner,
        b.syncState.conflicts.values.single.provisionalWinner,
      );
    },
  );
}
