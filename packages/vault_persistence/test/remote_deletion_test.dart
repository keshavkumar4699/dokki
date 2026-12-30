/// What the purge (§6.5 stage two) leaves for the deletions in the cloud
/// (§9.8), over a real database: which files, whose word there is that the
/// item is gone, and that a file something still uses is never among them.
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_persistence/vault_persistence.dart';

import 'support/fixtures.dart';

const deviceB = 'device-bbbbbbbb';
const deviceC = 'device-cccccccc';

void main() {
  late AppDatabase db;
  late Fixtures fx;
  late EntryRepositoryImpl entries;
  late SyncStateRepositoryImpl sync;
  late SyncApplyRepositoryImpl apply;

  void openRepositories() {
    entries = EntryRepositoryImpl(db, activeKeyEpoch: () => 1);
    sync = SyncStateRepositoryImpl(db);
    apply = SyncApplyRepositoryImpl(db);
  }

  setUp(() async {
    db = await openTestDb();
    fx = Fixtures();
    openRepositories();
  });

  tearDown(() => db.close());

  Tombstone tombstone(TombstoneEntityKind kind, String id) => Tombstone.of(
    entityKind: kind,
    entityId: id,
    deletedHlc: fx.nextHlc(),
    originDevice: deviceA,
    deletedAt: fx.clock.now(),
  );

  Future<VaultEntry> create([EntryType type = EntryType.photo]) async =>
      unwrap(await entries.createEntry(fx.newEntry(type)));

  Future<void> deleteEntry(EntryId id) async => unwrap(
    await entries.deleteEntry(
      id,
      tombstone(TombstoneEntityKind.entry, id),
      now: fx.clock.now(),
    ),
  );

  Future<void> deletePage(AssetId id) async => unwrap(
    await entries.deleteAsset(
      id,
      tombstone(TombstoneEntityKind.asset, id),
      now: fx.clock.now(),
    ),
  );

  Future<List<BlobId>> purge(TombstoneEntityKind kind, String id) async =>
      unwrap(await sync.purgeTombstonedEntity(kind, id, now: fx.clock.now()));

  Future<void> uploaded(BlobId blobId, {required String remoteId}) async {
    unwrap(
      await sync.upsertCloudObject(
        CloudObjectRecord(
          blobId: blobId,
          remoteName: blobRemoteName(blobId),
          remoteId: remoteId,
          ciphertextSha256: '',
          keyEpoch: 1,
          state: CloudObjectState.uploaded,
        ),
      ),
    );
    for (final row in await db.syncDao.pendingQueueRows()) {
      if (row.targetId == blobId) {
        await db.syncDao.completeQueueOp(row.id);
      }
    }
  }

  /// Commits one more edit of [asset]; its parent loses its file if
  /// [evictParent].
  Future<Asset> edit(Asset asset, {bool evictParent = false}) async {
    final (version, blob) = fx.derived(
      assetId: asset.id,
      parentId: asset.currentVersionId,
      seq: asset.versions.length,
    );
    return unwrap(
      await entries.commitVersion(
        VersionCommit(
          assetId: asset.id,
          version: version,
          blob: blob,
          hlc: fx.nextHlc(),
          now: fx.clock.now(),
          pinsToAdd: const [],
          pinsToRemove: const [],
          evictable: {if (evictParent) asset.currentVersionId},
        ),
      ),
    ).asset;
  }

  LogSegmentRecord segment(DeviceId device, int seq, {DateTime? writtenAt}) =>
      LogSegmentRecord(
        deviceId: device,
        seq: seq,
        remoteName: segmentRemoteName(device, seq),
        remoteId: 'remote-$device-$seq',
        blobId: 'seg-${shortDeviceId(device)}-$seq',
        opCount: 1,
        hlcLow: fx.nextHlc().toSortableString(),
        hlcHigh: fx.nextHlc().toSortableString(),
        sealedAt: writtenAt,
        uploadedAt: writtenAt,
      );

  Future<void> register(LogSegmentRecord segment) async => unwrap(
    await sync.registerRemoteSegment(
      segment,
      file: (
        keyEpoch: 1,
        wrappedDek: List<int>.filled(60, 7),
        plaintextSize: 100,
        ciphertextSize: 228,
        ciphertextSha256: 'ab' * 32,
      ),
      now: fx.clock.now(),
    ),
  );

  group("another phone's log", () {
    test('its first segment also makes the phone and the file known', () async {
      final writtenAt = DateTime.utc(2026, 2, 3);
      await register(segment(deviceB, 1, writtenAt: writtenAt));
      await register(segment(deviceB, 1, writtenAt: writtenAt)); // no-op

      final held = unwrap(await sync.sealedSegments()).single;
      expect(held.remoteName, 'l_device-b_0000001.bin');
      expect(held.appliedAt, isNull);
      final phone = unwrap(
        await sync.listDevices(),
      ).singleWhere((d) => d.id == deviceB);
      expect(phone.isSelf, isFalse);
      expect(phone.lastSyncedAt, writtenAt);

      // And everything that refers to the phone holds.
      unwrap(await sync.markSegmentApplied(held, now: fx.clock.now()));
      unwrap(await sync.setLastAppliedSeq(deviceB, 1, hlc: fx.nextHlc()));
      expect(
        unwrap(await sync.sealedSegments()).single.appliedAt,
        fx.clock.now(),
      );
    });

    test('a removed phone is back with its next segment, not with one that '
        'is here already', () async {
      Future<DeviceRecord> phone() async =>
          unwrap(await sync.listDevices()).singleWhere((d) => d.id == deviceB);

      await register(segment(deviceB, 1));
      unwrap(await sync.forgetDevice(deviceB, now: fx.clock.now()));
      expect((await phone()).forgottenAt, fx.clock.now());
      await register(segment(deviceB, 1));
      expect((await phone()).isForgotten, isTrue);
      await register(segment(deviceB, 2));
      expect((await phone()).isForgotten, isFalse);
    });

    test('this phone itself cannot be removed', () async {
      unwrap(await sync.forgetDevice(deviceA, now: fx.clock.now()));
      expect(unwrap(await sync.listDevices()).single.isForgotten, isFalse);
    });

    test('a name replaces an empty one, never the other way round', () async {
      Future<void> hear(String label) async => unwrap(
        await sync.upsertPeerDevice(
          id: deviceB,
          label: label,
          now: fx.clock.now(),
        ),
      );
      await hear('');
      await hear('Pixel 9');
      await hear('');
      expect(
        unwrap(
          await sync.listDevices(),
        ).singleWhere((d) => d.id == deviceB).label,
        'Pixel 9',
      );
    });
  });

  group('the purge', () {
    test('notes every file of the item, those of evicted versions too, with '
        'the remote id it knows', () async {
      final entry = await create();
      var asset = entry.assets.single;
      final original = asset.currentVersion!.blobId!;
      asset = await edit(asset);
      final evicted = asset.currentVersion!.blobId!;
      asset = await edit(asset, evictParent: true);
      final current = asset.currentVersion!.blobId!;
      await uploaded(original, remoteId: 'remote-original');
      await uploaded(evicted, remoteId: 'remote-evicted');
      // `current` never went up.

      await deleteEntry(entry.id);
      expect(unwrap(await sync.remoteGarbage()), isEmpty);
      final released = await purge(TombstoneEntityKind.entry, entry.id);
      expect(released.toSet(), {original, evicted, current});

      final garbage = unwrap(await sync.remoteGarbage());
      expect(
        {for (final file in garbage) file.blobId: file.remoteId},
        {original: 'remote-original', evicted: 'remote-evicted', current: null},
      );
      expect(garbage.map((f) => f.assetId).toSet(), {asset.id});
      expect(garbage.map((f) => f.entryId).toSet(), {entry.id});
      // Nothing about the files is left to upload or to look up.
      expect(await db.syncDao.pendingQueueRows(), isEmpty);
      expect(unwrap(await sync.findCloudObject(original)), isNull);

      unwrap(await sync.dropRemoteGarbage(original));
      expect(unwrap(await sync.remoteGarbage()), hasLength(2));
    });

    test('keeps the tombstone, and does not come back to it', () async {
      final entry = await create();
      await deleteEntry(entry.id);
      fx.clock.advance(tombstoneTtl);
      expect(
        unwrap(await sync.expiredTombstones(fx.clock.now())),
        hasLength(1),
      );
      await purge(TombstoneEntityKind.entry, entry.id);
      expect(unwrap(await sync.expiredTombstones(fx.clock.now())), isEmpty);
      expect(
        unwrap(await sync.findTombstone(TombstoneEntityKind.entry, entry.id)),
        isNotNull,
      );
    });

    test('a file that another item still uses stays, with its copy in the '
        'cloud; the last one takes it along', () async {
      final first = await create();
      final second = await create();
      final shared = first.assets.single.currentVersion!.blobId!;
      await uploaded(shared, remoteId: 'remote-shared');
      final other = second.assets.single;
      unwrap(
        await apply.addVersionRemote(
          id: 'v-shared',
          assetId: other.id,
          parentVersionId: other.currentVersionId,
          kind: VersionKind.derived.dbValue,
          seq: 1,
          blobId: shared,
          recipeJson: '[]',
          recipeDeterministic: true,
          width: 1,
          height: 1,
          mime: 'image/jpeg',
          plaintextSha256: 'cd' * 32,
          plaintextSize: 1,
          createdAt: fx.clock.now(),
          createdHlc: fx.nextHlc(),
          originDevice: deviceA,
          evictedAt: null,
        ),
      );

      await deleteEntry(first.id);
      expect(await purge(TombstoneEntityKind.entry, first.id), isEmpty);
      expect(unwrap(await sync.remoteGarbage()), isEmpty);
      expect(
        unwrap(await sync.findCloudObject(shared))?.remoteId,
        'remote-shared',
      );
      expect(await db.versionsDao.blobById(shared), isNotNull);

      await deleteEntry(second.id);
      expect(
        await purge(TombstoneEntityKind.entry, second.id),
        contains(shared),
      );
      final file = unwrap(
        await sync.remoteGarbage(),
      ).singleWhere((f) => f.blobId == shared);
      expect(file.remoteId, 'remote-shared');
      expect(file.entryId, second.id);
    });

    test('leaves an item alone that is alive here', () async {
      final entry = await create();
      final page = entry.assets.single;
      // A deletion that lost against an edit made here (§9.5).
      unwrap(
        await sync.recordTombstone(
          tombstone(TombstoneEntityKind.entry, entry.id),
        ),
      );
      unwrap(
        await sync.recordTombstone(
          tombstone(TombstoneEntityKind.asset, page.id),
        ),
      );
      expect(await purge(TombstoneEntityKind.entry, entry.id), isEmpty);
      expect(await purge(TombstoneEntityKind.asset, page.id), isEmpty);
      expect(unwrap(await entries.findEntry(entry.id)).assets, hasLength(1));
      expect(unwrap(await sync.remoteGarbage()), isEmpty);
    });

    test('takes one page out of a document that was exported', () async {
      final entry = await create(EntryType.document);
      final page = unwrap(
        await entries.addAsset(
          fx.newAsset(entryId: entry.id, role: AssetRole.page, ordinal: 1),
        ),
      );
      unwrap(
        await entries.recordExport(
          ExportRecord(
            id: 'exp-1',
            entryId: entry.id,
            request: ExportRequest(
              source: CurrentOfEntrySource(entry.id),
              format: OutputFormat.pdf,
              quality: const QualitySpec(quality: 85),
            ),
            format: 'PDF',
            status: 'SUCCESS',
            createdAt: fx.clock.now(),
            originDevice: deviceA,
            sources: [
              (versionId: entry.assets.single.currentVersionId, ordinal: 0),
              (versionId: page.currentVersionId, ordinal: 1),
            ],
          ),
        ),
      );
      await deletePage(page.id);
      expect(await purge(TombstoneEntityKind.asset, page.id), [
        page.currentVersion!.blobId,
      ]);
      // The document, its first page and the record of the export stay.
      expect(unwrap(await entries.findEntry(entry.id)).assets, hasLength(1));
      expect(unwrap(await entries.findExportRecord('exp-1')), isNotNull);
      final file = unwrap(await sync.remoteGarbage()).single;
      expect(file.assetId, page.id);
      expect(file.entryId, entry.id);
    });
  });

  group('who has a deletion too', () {
    test('every phone that made it or acknowledged it, of the page or of its '
        'document', () async {
      final entry = await create(EntryType.document);
      final page = entry.assets.single;
      await deletePage(page.id);
      await deleteEntry(entry.id);
      await purge(TombstoneEntityKind.entry, entry.id);
      expect(unwrap(await sync.remoteGarbage()).single.confirmedBy, isEmpty);

      unwrap(
        await sync.recordTombstoneAcks(deviceB, [
          (kind: TombstoneEntityKind.asset, id: page.id),
        ]),
      );
      unwrap(
        await sync.recordTombstoneAcks(deviceC, [
          (kind: TombstoneEntityKind.entry, id: entry.id),
          (kind: TombstoneEntityKind.entry, id: entry.id), // twice is once
        ]),
      );
      expect(unwrap(await sync.remoteGarbage()).single.confirmedBy, {
        deviceB,
        deviceC,
      });
    });

    test("another phone's deletion is due an acknowledgement, once, and only "
        'when it holds here', () async {
      await register(segment(deviceB, 1));
      final gone = await create();
      final kept = await create();
      final mine = await create();
      await deleteEntry(mine.id);
      unwrap(
        await apply.applyTombstoneRemote(
          entityKind: TombstoneEntityKind.entry,
          entityId: gone.id,
          deletedHlc: fx.nextHlc(),
          originDevice: deviceB,
          purgeAfter: fx.clock.now(),
        ),
      );
      unwrap(
        await sync.recordTombstone(
          Tombstone(
            entityKind: TombstoneEntityKind.entry,
            entityId: kept.id,
            deletedHlc: fx.nextHlc(),
            originDevice: deviceB,
            purgeAfter: fx.clock.now(),
          ),
        ),
      );
      final due = unwrap(await sync.unacknowledgedTombstones(deviceA));
      expect(due, [(kind: TombstoneEntityKind.entry, id: gone.id)]);
      unwrap(await sync.recordTombstoneAcks(deviceA, due));
      expect(unwrap(await sync.unacknowledgedTombstones(deviceA)), isEmpty);
    });

    test('the first deletion counts: the wait never starts again', () async {
      final first = tombstone(TombstoneEntityKind.entry, 'entry-1');
      unwrap(await sync.recordTombstone(first));
      fx.clock.advance(const Duration(days: 30));
      unwrap(
        await sync.recordTombstone(
          tombstone(TombstoneEntityKind.entry, 'entry-1'),
        ),
      );
      expect(
        unwrap(
          await sync.findTombstone(TombstoneEntityKind.entry, 'entry-1'),
        )!.purgeAfter,
        first.purgeAfter,
      );
    });
  });

  test('the upload of a version that was evicted before its turn came is '
      'taken back: its file is gone', () async {
    var photo = (await create()).assets.single;
    final original = photo.currentVersion!.blobId!;
    photo = await edit(photo);
    final evicted = photo.currentVersion!.blobId!;
    photo = await edit(photo, evictParent: true);
    Future<List<String>> uploads() async => [
      for (final op in unwrap(await sync.pendingOps()))
        if (op.opType == SyncQueueOpType.uploadBlob) op.targetId,
    ];
    expect(await uploads(), contains(evicted));
    unwrap(await sync.reconcileTransfers(now: fx.clock.now()));
    expect(await uploads(), [original, photo.currentVersion!.blobId]);
  });

  group('downloads', () {
    /// Another phone's photo whose file is in the cloud only.
    Future<void> hearOf(String id, {bool edited = false}) async {
      await register(segment(deviceB, 1));
      unwrap(
        await apply.upsertEntryRemote(
          id: id,
          type: 'PHOTO',
          sealedTitle: null,
          sealedNote: null,
          sealedTags: null,
          createdAt: fx.clock.now(),
          deletedAt: null,
          updatedHlc: fx.nextHlc(),
          originDevice: deviceB,
        ),
      );
      unwrap(
        await apply.upsertAssetRemote(
          id: 'asset-$id',
          entryId: id,
          role: AssetRole.primary.dbValue,
          ordinal: 0,
          createdAt: fx.clock.now(),
          deletedAt: null,
          updatedHlc: fx.nextHlc(),
          originDevice: deviceB,
        ),
      );
      for (final seq in [0, if (edited) 1]) {
        unwrap(
          await apply.markBlobRemoteOnly(
            blobId: 'blob-$id-$seq',
            assetId: 'asset-$id',
            keyEpoch: 1,
            plaintextSize: 10,
            plaintextSha256: 'cd' * 32,
            ciphertextSha256: '0$seq' * 32,
            now: fx.clock.now(),
          ),
        );
        unwrap(
          await apply.addVersionRemote(
            id: 'v$seq-$id',
            assetId: 'asset-$id',
            parentVersionId: seq == 0 ? null : 'v0-$id',
            kind:
                (seq == 0 ? VersionKind.original : VersionKind.derived).dbValue,
            seq: seq,
            blobId: 'blob-$id-$seq',
            recipeJson: seq == 0 ? null : '[]',
            recipeDeterministic: true,
            width: 1,
            height: 1,
            mime: 'image/jpeg',
            plaintextSha256: 'cd' * 32,
            plaintextSize: 10,
            createdAt: fx.clock.now(),
            createdHlc: fx.nextHlc(),
            originDevice: deviceB,
            evictedAt: null,
          ),
        );
        unwrap(
          await apply.setCurrentRemote(
            assetId: 'asset-$id',
            versionId: 'v$seq-$id',
            hlc: fx.nextHlc(),
          ),
        );
      }
    }

    Future<List<String>> queued() async => [
      for (final op in unwrap(await sync.pendingOps()))
        if (op.opType == SyncQueueOpType.downloadBlob) op.targetId,
    ];

    Future<void> reconcile() async =>
        unwrap(await sync.reconcileTransfers(now: fx.clock.now()));

    test('are queued for every file in use: the versions that show first, '
        'the newest document before older ones', () async {
      await hearOf('old', edited: true);
      fx.clock.advance(const Duration(days: 1));
      await hearOf('new');
      expect(unwrap(await sync.remoteOnlyBlobCount()), 3);
      await reconcile();
      await reconcile(); // nothing twice
      expect(await queued(), ['blob-new-0', 'blob-old-1', 'blob-old-0']);
      // Each is checked against what the log says about it (T12).
      final expected = unwrap(await sync.findCloudObject('blob-old-1'))!;
      expect(expected.ciphertextSha256, '01' * 32);
      expect(expected.remoteName, 'b_blob-old-1.bin');
      expect(expected.state, CloudObjectState.remoteOnly);
    });

    test('are taken back once nothing here needs them: the item was deleted, '
        'or the version evicted', () async {
      await hearOf('doomed');
      await hearOf('edited', edited: true);
      await reconcile();
      expect(await queued(), hasLength(3));
      unwrap(
        await apply.applyTombstoneRemote(
          entityKind: TombstoneEntityKind.entry,
          entityId: 'doomed',
          deletedHlc: fx.nextHlc(),
          originDevice: deviceB,
          purgeAfter: fx.clock.now(),
        ),
      );
      // The original's file always stays (I2); evicting it does nothing.
      expect(
        unwrap(
          await apply.evictVersionRemote(
            'v0-edited',
            evictedAt: fx.clock.now(),
          ),
        ),
        isNull,
      );
      await reconcile();
      expect(await queued(), ['blob-edited-1', 'blob-edited-0']);
      expect(unwrap(await sync.remoteOnlyBlobCount()), 2);
    });

    test('that are done do not keep a file from being fetched again', () async {
      await hearOf('one');
      await reconcile();
      final op = unwrap(await sync.pendingOps()).single;
      unwrap(await sync.completeOp(op.id));
      unwrap(await sync.markBlobPresent('blob-one-0'));
      await reconcile();
      expect(await queued(), isEmpty);
      // Say the file got lost here: the row says so, and it is due again.
      await db.customStatement(
        "UPDATE blobs SET local_state = 'REMOTE_ONLY' "
        "WHERE id = 'blob-one-0'",
      );
      await reconcile();
      expect(await queued(), ['blob-one-0']);
    });
  });

  group('the log this phone writes', () {
    Future<List<SyncOp>> open() async =>
        unwrap(await sync.openSegmentOps(deviceA));

    Future<LogSegmentRecord> seal({required int opCount}) async => unwrap(
      await sync.sealSegment(
        deviceId: deviceA,
        blob: fx.blob(),
        opCount: opCount,
        hlcLow: fx.nextHlc().toSortableString(),
        hlcHigh: fx.nextHlc().toSortableString(),
        now: fx.clock.now(),
      ),
    );

    test('loses nothing that is added while a segment is being sealed: it '
        'starts the next one', () async {
      final entry = await create();
      final written = await open(); // the sealer writes these to the file
      await deleteEntry(entry.id);
      final sealed = await seal(opCount: written.length);
      expect(sealed.opCount, written.length);
      final next = await open();
      expect((next.single as TombstoneOp).entityId, entry.id);
      expect(unwrap(await sync.openSegment(deviceA))!.seq, sealed.seq + 1);
      expect(unwrap(await sync.segmentOps(sealed)), hasLength(written.length));
    });

    test('is queued for upload with the seal, before the files', () async {
      await create();
      final sealed = await seal(opCount: (await open()).length);
      final pending = unwrap(await sync.pendingOps());
      expect(pending.first.targetId, sealed.blobId);
      expect(pending, hasLength(2));
    });
  });

  test('moving to another account forgets the ids of the old one', () async {
    final entry = await create();
    final blobId = entry.assets.single.currentVersion!.blobId!;
    await uploaded(blobId, remoteId: 'remote-old-account');
    await deleteEntry(entry.id);
    await purge(TombstoneEntityKind.entry, entry.id);
    unwrap(await sync.rebindToNewRemote(now: fx.clock.now()));
    expect(unwrap(await sync.remoteGarbage()).single.remoteId, isNull);
  });

  test('what was deleted under the old, longer wait goes 30 days after the '
      'update at the latest', () async {
    await db.close();
    final dir = await Directory.systemTemp.createTemp('dokki_wait_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/vault.db');
    db = AppDatabase(NativeDatabase(file));
    await registerTestVault(db);
    // The upgrade goes by the phone's own clock.
    final today = DateTime.now();
    final waits = {'yesterday': 179, 'in spring': 3, 'long ago': -10};
    for (final MapEntry(key: id, value: days) in waits.entries) {
      await db.customStatement(
        'INSERT INTO tombstones (entity_kind, entity_id, deleted_hlc, '
        "origin_device, purge_after) VALUES ('ENTRY', ?, 'h', ?, ?)",
        [id, deviceA, today.add(Duration(days: days)).millisecondsSinceEpoch],
      );
    }
    await db.customStatement('PRAGMA user_version = 2');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    final left = {
      for (final row in await db.select(db.tombstones).get())
        row.entityId: (row.purgeAfter.difference(today).inHours / 24).round(),
    };
    expect(left, {'yesterday': 30, 'in spring': 3, 'long ago': -10});
  });

  test('a v2 database learns whose deletions it has and which files belong '
      'to an item, and sends what never left', () async {
    await db.close();
    final dir = await Directory.systemTemp.createTemp('dokki_v2_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/vault.db');
    db = AppDatabase(NativeDatabase(file));
    await registerTestVault(db);
    openRepositories();
    final entry = await create();
    var asset = entry.assets.single;
    asset = await edit(asset);
    asset = await edit(asset, evictParent: true);
    final made = (await db.versionsDao.blobIdsOfAsset(asset.id)).toSet();
    expect(made, hasLength(3), reason: 'one of them is evicted');
    await deleteEntry(entry.id);
    // Today's schema, then rolled back to what v2 was.
    await db.customStatement('DROP INDEX ix_blobs_asset');
    await db.customStatement('ALTER TABLE blobs DROP COLUMN asset_id');
    await db.customStatement('ALTER TABLE devices DROP COLUMN forgotten_at');
    await db.customStatement('ALTER TABLE tombstones DROP COLUMN purged_at');
    for (final table in ['tombstone_acks', 'purged_assets', 'remote_garbage']) {
      await db.customStatement('DROP TABLE $table');
    }
    // The deletion was added while the segment was being sealed, and the
    // app was closed before the upload of that segment was queued.
    final ops = unwrap(await sync.openSegmentOps(deviceA));
    expect(ops.last, isA<TombstoneOp>());
    final log = fx.blob();
    unwrap(
      await sync.sealSegment(
        deviceId: deviceA,
        blob: log,
        opCount: ops.length,
        hlcLow: ops.first.hlc.toSortableString(),
        hlcHigh: ops.last.hlc.toSortableString(),
        now: fx.clock.now(),
      ),
    );
    await db.customStatement(
      'UPDATE sync_log_segments SET op_count = op_count - 1',
    );
    await db.customStatement(
      "DELETE FROM sync_queue WHERE target_id = '${log.id}'",
    );
    // The other uploads were given up on.
    await db.customStatement(
      'UPDATE sync_queue SET attempts = 12, '
      'next_attempt_at = created_at + 86400000 * 3650',
    );
    await db.customStatement('PRAGMA user_version = 2');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    openRepositories();
    expect((await db.versionsDao.blobIdsOfAsset(asset.id)).toSet(), made);
    expect(
      (await db.select(db.tombstoneAcks).getSingle()).deviceId,
      deviceA,
      reason: 'who made a deletion has it',
    );
    final due = <String>{};
    for (;;) {
      final op = unwrap(
        await sync.claimNext(
          workerId: 'w',
          now: fx.clock.now(),
          lease: const Duration(minutes: 2),
        ),
      );
      if (op == null) {
        break;
      }
      due.add(op.targetId);
    }
    expect(due, containsAll([log.id, asset.currentVersion!.blobId]));
    final unsent = unwrap(await sync.openSegmentOps(deviceA));
    expect((unsent.single as TombstoneOp).entityId, entry.id);
    await purge(TombstoneEntityKind.entry, entry.id);
    expect(
      unwrap(await sync.remoteGarbage()).map((f) => f.blobId).toSet(),
      made,
    );
  });
}
