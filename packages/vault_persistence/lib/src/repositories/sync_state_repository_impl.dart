/// `SyncStateRepository` implementation over Drift (§6.4).
///
/// The local device's op log is buffered durably in `sync_log_ops`
/// (documented deviation) so a crash between "op accepted" and "segment
/// sealed+uploaded" loses nothing.
library;

import 'package:convert/convert.dart' show hex;
import 'package:drift/drift.dart';
import 'package:vault_domain/vault_domain.dart';

import '../daos/devices_dao.dart';
import '../daos/entries_dao.dart';
import '../daos/sync_dao.dart';
import '../daos/versions_dao.dart';
import '../database/app_database.dart';
import '../error_boundary.dart';
import 'op_log_append.dart';
import 'sealed_file_path.dart';

/// Drift-backed [SyncStateRepository].
final class SyncStateRepositoryImpl implements SyncStateRepository {
  SyncStateRepositoryImpl(this._db);

  final AppDatabase _db;

  SyncDao get _sync => _db.syncDao;
  DevicesDao get _devices => _db.devicesDao;
  VersionsDao get _versions => _db.versionsDao;
  EntriesDao get _entries => _db.entriesDao;

  // ── Devices ────────────────────────────────────────────────────────────

  @override
  Future<Result<void, VaultFailure>> ensureSelfDevice({
    required DeviceId id,
    required String label,
    required DateTime now,
  }) => guardDb(
    'ensureSelfDevice',
    () => _devices.upsertDeviceRow(
      DevicesCompanion.insert(
        id: id,
        label: Value(label),
        isSelf: const Value(true),
        createdAt: now,
      ),
      promoteToSelf: true,
    ),
  );

  @override
  Future<Result<void, VaultFailure>> upsertPeerDevice({
    required DeviceId id,
    required String label,
    required DateTime now,
  }) => guardDb(
    'upsertPeerDevice',
    () => _devices.upsertDeviceRow(
      DevicesCompanion.insert(
        id: id,
        label: Value(label),
        isSelf: const Value(false),
        createdAt: now,
      ),
      promoteToSelf: false,
    ),
  );

  @override
  Future<Result<List<DeviceRecord>, VaultFailure>> listDevices() =>
      guardDb('listDevices', () async {
        final rows = await _devices.allDevices();
        return rows.map(_deviceFrom).toList(growable: false);
      });

  @override
  Future<Result<void, VaultFailure>> forgetDevice(
    DeviceId id, {
    required DateTime now,
  }) => guardDb('forgetDevice', () => _devices.forgetDeviceRow(id, now));

  @override
  Future<Result<void, VaultFailure>> updateDeviceCursor({
    required DeviceId id,
    required Hlc? lastSeenHlc,
    required DateTime? lastSyncedAt,
  }) => guardDb(
    'updateDeviceCursor',
    () => _devices.updateDeviceCursorRow(
      id,
      lastSeenHlc: lastSeenHlc?.toSortableString(),
      lastSyncedAt: lastSyncedAt,
    ),
  );

  // ── Queue ──────────────────────────────────────────────────────────────

  @override
  Future<Result<SyncQueueItem?, VaultFailure>> claimNext({
    required String workerId,
    required DateTime now,
    required Duration lease,
  }) => guardDb(
    'claimNext',
    () => _db.transaction(() async {
      final candidate = await _sync.nextPendingRow(now);
      if (candidate == null) {
        return null;
      }
      final claimed = await _sync.tryClaim(
        candidate.id,
        workerId,
        now.add(lease),
        candidate.attempts,
        now: now,
      );
      if (claimed == 0) {
        return null;
      }
      final row = await _sync.queueRowById(candidate.id);
      return row == null ? null : _itemFrom(row);
    }),
  );

  @override
  Future<Result<void, VaultFailure>> completeOp(int opId) =>
      guardDb('completeOp', () => _sync.completeQueueOp(opId));

  @override
  Future<Result<void, VaultFailure>> failOp(
    int opId, {
    required String errorCode,
    required DateTime retryAt,
    String? resumeToken,
  }) => guardDb('failOp', () async {
    final row = await _sync.queueRowById(opId);
    if (row == null) {
      throw PersistenceException(DatabaseFailure('failOp: no queue row $opId'));
    }
    await _sync.failQueueOp(
      opId,
      errorCode: errorCode,
      retryAt: retryAt,
      resumeToken: resumeToken,
    );
  });

  @override
  Future<Result<void, VaultFailure>> updateOpProgress(
    int opId, {
    required int bytesDone,
    int? bytesTotal,
    String? resumeToken,
  }) => guardDb(
    'updateOpProgress',
    () => _sync.updateQueueProgress(
      opId,
      bytesDone: bytesDone,
      bytesTotal: bytesTotal,
      resumeToken: resumeToken,
    ),
  );

  @override
  Future<Result<List<SyncQueueItem>, VaultFailure>> pendingOps() =>
      guardDb('pendingOps', () async {
        final rows = await _sync.pendingQueueRows();
        return rows.map(_itemFrom).toList(growable: false);
      });

  @override
  Future<Result<void, VaultFailure>> enqueueUploadBlob({
    required BlobId blobId,
    required String remoteName,
    required String idempotencyKey,
    required int priority,
    required DateTime now,
  }) => guardDb(
    'enqueueUploadBlob',
    () => _sync.insertQueueRow(
      SyncQueueCompanion.insert(
        opType: SyncQueueOpType.uploadBlob.dbValue,
        targetKind: 'BLOB',
        targetId: blobId,
        idempotencyKey: idempotencyKey,
        priority: Value(priority),
        nextAttemptAt: now,
        createdAt: now,
      ),
    ),
  );

  @override
  Future<Result<void, VaultFailure>> enqueueDeleteRemote({
    required String remoteId,
    required String idempotencyKey,
    required DateTime now,
  }) => guardDb(
    'enqueueDeleteRemote',
    () => _sync.insertQueueRow(
      SyncQueueCompanion.insert(
        opType: SyncQueueOpType.deleteRemote.dbValue,
        targetKind: 'BLOB',
        targetId: remoteId,
        idempotencyKey: idempotencyKey,
        nextAttemptAt: now,
        createdAt: now,
      ),
    ),
  );

  // ── Cloud objects ──────────────────────────────────────────────────────

  @override
  Future<Result<CloudObjectRecord?, VaultFailure>> findCloudObject(
    BlobId blobId,
  ) => guardDb('findCloudObject', () async {
    final row = await _sync.cloudObjectRow(blobId);
    return row == null ? null : _cloudFrom(row);
  });

  @override
  Future<Result<void, VaultFailure>> upsertCloudObject(
    CloudObjectRecord record,
  ) => guardDb(
    'upsertCloudObject',
    () => _sync.upsertCloudObjectRow(
      CloudObjectsCompanion.insert(
        blobId: record.blobId,
        remoteId: Value(record.remoteId),
        remoteName: record.remoteName,
        remoteSize: Value(record.remoteSize),
        ciphertextSha256: Uint8List.fromList(
          hex.decode(record.ciphertextSha256),
        ),
        keyEpoch: record.keyEpoch,
        state: record.state.dbValue,
        uploadedAt: Value(record.uploadedAt),
        verifiedAt: Value(record.verifiedAt),
      ),
    ),
  );

  @override
  Future<Result<void, VaultFailure>> markCloudObjectState(
    BlobId blobId,
    CloudObjectState state, {
    String? remoteId,
    DateTime? uploadedAt,
    DateTime? verifiedAt,
  }) => guardDb(
    'markCloudObjectState',
    () => _sync.updateCloudState(
      blobId,
      CloudObjectsCompanion(
        state: Value(state.dbValue),
        remoteId: remoteId == null ? const Value.absent() : Value(remoteId),
        uploadedAt: uploadedAt == null
            ? const Value.absent()
            : Value(uploadedAt),
        verifiedAt: verifiedAt == null
            ? const Value.absent()
            : Value(verifiedAt),
      ),
    ),
  );

  // ── Log segments ───────────────────────────────────────────────────────

  @override
  Future<Result<void, VaultFailure>> appendLogOp(
    SyncOp op, {
    required DateTime now,
  }) => guardDb(
    'appendLogOp',
    () => _db.transaction(() => appendOpRows(_sync, op)),
  );

  @override
  Future<Result<LogSegmentRecord?, VaultFailure>> openSegment(
    DeviceId deviceId,
  ) => guardDb('openSegment', () async {
    final row = await _sync.openSegmentRow(deviceId);
    return row == null ? null : _segmentFrom(row);
  });

  @override
  Future<Result<LogSegmentRecord, VaultFailure>> sealSegment({
    required DeviceId deviceId,
    required BlobRef blob,
    required int opCount,
    required String hlcLow,
    required String hlcHigh,
    required DateTime now,
  }) => guardDb(
    'sealSegment',
    () => _db.transaction(() async {
      final openSegment = await _sync.openSegmentRow(deviceId);
      if (openSegment == null) {
        throw PersistenceException(
          DatabaseFailure('sealSegment: no open segment for $deviceId'),
        );
      }
      await _versions.insertBlob(
        BlobsCompanion.insert(
          id: blob.id,
          storageClass: StorageClass.syncLog.dbValue,
          relPath: blob.relPath,
          envelopeVersion: Value(blob.envelopeVersion),
          keyEpoch: blob.keyEpoch,
          wrappedDek: Uint8List.fromList(blob.wrappedDek),
          ciphertextSize: blob.ciphertextSize,
          plaintextSize: blob.plaintextSize,
          ciphertextSha256: Uint8List.fromList(
            hex.decode(blob.ciphertextSha256),
          ),
          localState: 'PRESENT',
          createdAt: now,
        ),
      );
      await _sync.sealSegmentRow(
        deviceId,
        blobId: blob.id,
        opCount: opCount,
        hlcLow: hlcLow,
        hlcHigh: hlcHigh,
        now: now,
      );
      await refileLateOps(
        _sync,
        deviceId,
        openSegment.seq,
        sealedCount: opCount,
      );
      await _enqueueSegmentUpload(deviceId, openSegment.seq, blob.id, now);
      final sealed = await _sync.segmentRow(deviceId, openSegment.seq);
      if (sealed == null) {
        throw const PersistenceException(
          DatabaseFailure('sealSegment: segment row vanished'),
        );
      }
      return _segmentFrom(sealed);
    }),
  );

  @override
  Future<Result<List<LogSegmentRecord>, VaultFailure>> unuploadedSegments() =>
      guardDb('unuploadedSegments', () async {
        final rows = await _sync.sealedUnuploadedSegments();
        return rows.map(_segmentFrom).toList(growable: false);
      });

  @override
  Future<Result<void, VaultFailure>> markSegmentUploaded(
    int deviceSeq, {
    required DeviceId deviceId,
    required String remoteId,
    required DateTime now,
  }) => guardDb(
    'markSegmentUploaded',
    () => _sync.markSegmentUploadedRow(
      deviceId,
      deviceSeq,
      remoteId: remoteId,
      now: now,
    ),
  );

  @override
  Future<Result<LogSegmentRecord?, VaultFailure>> segmentForBlob(
    BlobId blobId,
  ) => guardDb('segmentForBlob', () async {
    final query = _db.select(_db.syncLogSegments)
      ..where((t) => t.blobId.equals(blobId));
    final row = await query.getSingleOrNull();
    return row == null ? null : _segmentFrom(row);
  });

  @override
  Future<Result<List<LogSegmentRecord>, VaultFailure>> sealedSegments() =>
      guardDb('sealedSegments', () async {
        final rows = await _sync.sealedSegments();
        return rows.map(_segmentFrom).toList(growable: false);
      });

  @override
  Future<Result<List<SyncOp>, VaultFailure>> segmentOps(
    LogSegmentRecord segment,
  ) => guardDb('segmentOps', () async {
    final rows = await _sync.opsForSegment(segment.deviceId, segment.seq);
    return rows.map((row) => decodeSyncOp(row.opJson)).toList(growable: false);
  });

  @override
  Future<Result<void, VaultFailure>> markSegmentApplied(
    LogSegmentRecord segment, {
    required DateTime now,
  }) => guardDb(
    'markSegmentApplied',
    () => _sync.markSegmentAppliedRow(segment.deviceId, segment.seq, now: now),
  );

  @override
  Future<Result<List<SyncOp>, VaultFailure>> openSegmentOps(
    DeviceId deviceId,
  ) => guardDb('openSegmentOps', () async {
    final openSegment = await _sync.openSegmentRow(deviceId);
    if (openSegment == null) {
      return const <SyncOp>[];
    }
    final rows = await _sync.opsForSegment(deviceId, openSegment.seq);
    return rows.map((row) => decodeSyncOp(row.opJson)).toList(growable: false);
  });

  // ── Cursors ────────────────────────────────────────────────────────────

  @override
  Future<Result<int, VaultFailure>> lastAppliedSeq(DeviceId deviceId) =>
      guardDb('lastAppliedSeq', () async {
        final row = await _sync.cursorRow(deviceId);
        return row?.lastAppliedSeq ?? 0;
      });

  @override
  Future<Result<void, VaultFailure>> setLastAppliedSeq(
    DeviceId deviceId,
    int seq, {
    required Hlc hlc,
  }) => guardDb(
    'setLastAppliedSeq',
    () => _sync.setCursorRow(
      SyncCursorCompanion.insert(
        deviceId: deviceId,
        lastAppliedSeq: Value(seq),
        lastAppliedHlc: Value(hlc.toSortableString()),
      ),
    ),
  );

  /// `app_meta` key: the active epoch whose keyring is on the cloud.
  static const keyringCloudEpochKey = 'keyring_cloud_epoch';

  @override
  Future<Result<int?, VaultFailure>> keyringCloudEpoch() =>
      guardDb('keyringCloudEpoch', () async {
        final row = await _devices.appMetaGet(keyringCloudEpochKey);
        if (row == null) {
          return null;
        }
        return int.tryParse(String.fromCharCodes(row.value));
      });

  @override
  Future<Result<void, VaultFailure>> setKeyringCloudEpoch(int? epoch) =>
      guardDb(
        'setKeyringCloudEpoch',
        () => epoch == null
            ? _devices.appMetaDelete(keyringCloudEpochKey)
            : _devices.appMetaSet(
                keyringCloudEpochKey,
                Uint8List.fromList('$epoch'.codeUnits),
              ),
      );

  // ── Moving to another account ───────────────────────────────────────────

  /// Vault files in use here that exist only on the current remote (never
  /// downloaded). Moving the backup to another account would leave them
  /// behind, so a switch waits until this is 0. Files of deleted items do
  /// not count: nothing will ever fetch them.
  Future<Result<int, VaultFailure>> remoteOnlyBlobCount() =>
      guardDb('remoteOnlyBlobCount', _sync.wantedFileCount);

  /// Forgets the current remote so the next cycles rebuild the backup on
  /// a new one (another Google account): the queue and every
  /// `cloud_objects` pointer go, sealed log segments — this device's and
  /// the peers' it holds — become un-uploaded again, the keyring counts
  /// as never published, and an upload is queued for every segment and
  /// every vault file present here. Nothing local is touched: the
  /// entries, versions, cursors, conflicts and tombstones stay exactly as
  /// they are. Returns how many uploads were queued.
  Future<Result<int, VaultFailure>> rebindToNewRemote({
    required DateTime now,
  }) => guardDb(
    'rebindToNewRemote',
    () => _db.transaction(() async {
      await _db.customStatement('DELETE FROM sync_queue');
      await _db.customStatement('DELETE FROM cloud_objects');
      await _db.customStatement(
        'UPDATE sync_log_segments SET remote_id = NULL, uploaded_at = NULL '
        'WHERE sealed_at IS NOT NULL',
      );
      // The new account may hold a deleted item's file too, put there by
      // another phone — but under another id.
      await _db.customStatement('UPDATE remote_garbage SET remote_id = NULL');
      await _devices.appMetaDelete(keyringCloudEpochKey);
      var queued = 0;
      final segments = await _db
          .customSelect(
            'SELECT device_id, seq, blob_id FROM sync_log_segments '
            'WHERE sealed_at IS NOT NULL AND blob_id IS NOT NULL',
          )
          .get();
      for (final row in segments) {
        await _enqueueSegmentUpload(
          row.read<String>('device_id'),
          row.read<int>('seq'),
          row.read<String>('blob_id'),
          now,
        );
        queued++;
      }
      final blobs = await _db
          .customSelect(
            'SELECT DISTINCT b.id AS id FROM blobs b '
            'JOIN asset_versions v ON v.blob_id = b.id '
            "WHERE b.storage_class = 'ASSET' AND b.local_state = 'PRESENT'",
          )
          .get();
      for (final row in blobs) {
        final id = row.read<String>('id');
        await _sync.insertQueueRow(
          SyncQueueCompanion.insert(
            opType: SyncQueueOpType.uploadBlob.dbValue,
            targetKind: 'BLOB',
            targetId: id,
            idempotencyKey: 'blob:$id',
            nextAttemptAt: now,
            createdAt: now,
          ),
        );
        queued++;
      }
      return queued;
    }),
  );

  // ── Conflicts ──────────────────────────────────────────────────────────

  @override
  Future<Result<void, VaultFailure>> recordConflict(Conflict conflict) =>
      guardDb(
        'recordConflict',
        () => _sync.insertConflictRow(
          ConflictsCompanion.insert(
            id: conflict.id,
            entityKind: conflict.kind.dbValue,
            entityId: conflict.entityId,
            localStateJson: conflict.localStateJson,
            remoteStateJson: conflict.remoteStateJson,
            provisionalWinner: conflict.provisionalWinner.name.toUpperCase(),
            detectedAt: conflict.detectedAt,
            detectedHlc: conflict.detectedHlc.toSortableString(),
            resolvedAt: Value(conflict.resolvedAt),
            resolution: Value(conflict.resolution?.name.toUpperCase()),
            resolvedByDevice: Value(conflict.resolvedByDevice),
          ),
        ),
      );

  @override
  Future<Result<List<Conflict>, VaultFailure>> openConflicts() =>
      guardDb('openConflicts', () async {
        final rows = await _sync.openConflictRows();
        return rows.map(_conflictFrom).toList(growable: false);
      });

  @override
  Future<Result<List<Conflict>, VaultFailure>> conflictsFor(
    String entityId, {
    ConflictKind? kind,
  }) => guardDb('conflictsFor', () async {
    final rows = await _sync.conflictsForEntity(entityId, kind: kind?.dbValue);
    return rows.map(_conflictFrom).toList(growable: false);
  });

  @override
  Future<Result<void, VaultFailure>> resolveConflict(
    ConflictId id, {
    required ConflictResolution resolution,
    required DateTime at,
    required DeviceId byDevice,
  }) => guardDb(
    'resolveConflict',
    () => _sync.resolveConflictRow(
      id,
      resolution: resolution.name.toUpperCase(),
      at: at,
      byDevice: byDevice,
    ),
  );

  // ── Tombstones ─────────────────────────────────────────────────────────

  @override
  Future<Result<void, VaultFailure>> recordTombstone(Tombstone tombstone) =>
      guardDb(
        'recordTombstone',
        () => _sync.insertTombstoneRow(
          TombstonesCompanion.insert(
            entityKind: tombstone.entityKind.dbValue,
            entityId: tombstone.entityId,
            deletedHlc: tombstone.deletedHlc.toSortableString(),
            originDevice: tombstone.originDevice,
            purgeAfter: tombstone.purgeAfter,
          ),
          mode: InsertMode.insertOrIgnore,
        ),
      );

  @override
  Future<Result<Tombstone?, VaultFailure>> findTombstone(
    TombstoneEntityKind kind,
    String entityId,
  ) => guardDb('findTombstone', () async {
    final row = await _sync.tombstoneRow(kind.dbValue, entityId);
    return row == null ? null : _tombstoneFrom(row);
  });

  @override
  Future<Result<List<Tombstone>, VaultFailure>> expiredTombstones(
    DateTime now,
  ) => guardDb('expiredTombstones', () async {
    final rows = await _sync.expiredTombstoneRows(now);
    return rows.map(_tombstoneFrom).toList(growable: false);
  });

  @override
  Future<Result<List<BlobId>, VaultFailure>> purgeTombstonedEntity(
    TombstoneEntityKind kind,
    String entityId, {
    required DateTime now,
  }) => guardDb(
    'purgeTombstonedEntity',
    () => _db.transaction(() async {
      final released = <BlobId>[];
      switch (kind) {
        case TombstoneEntityKind.entry:
          final entry = await _entries.entryById(entityId);
          if (entry != null && entry.deletedAt == null) {
            return released; // alive here, whatever the tombstone says
          }
          final assets = await _entries.assetsForEntry(
            entityId,
            includeDeleted: true,
          );
          // Export history first: its sources RESTRICT on the versions.
          released.addAll(await _purgeExportRows(entityId));
          for (final asset in assets) {
            released.addAll(await _purgeAssetRows(asset.id, entityId));
          }
          await _sync.deleteConflictsOf(entityId);
          await _entries.deleteEntryRow(entityId);
        case TombstoneEntityKind.asset:
          final asset = await _entries.assetById(entityId);
          if (asset != null && asset.deletedAt == null) {
            return released;
          }
          released.addAll(await _purgeAssetRows(entityId, asset?.entryId));
          await _entries.deleteAssetRow(entityId);
        case TombstoneEntityKind.version || TombstoneEntityKind.export:
          break; // never tombstoned as such in v1; the row is all there is
      }
      await _sync.markTombstonePurged(kind.dbValue, entityId, now);
      return released;
    }),
  );

  /// Drops an asset's versions (children first — the parent link is
  /// RESTRICT), their pins and thumbnails, then the blob rows nothing
  /// references any more, and remembers that the asset is gone.
  Future<List<BlobId>> _purgeAssetRows(
    AssetId assetId,
    EntryId? entryId,
  ) async {
    final versions = await _versions.versionsForAsset(assetId);
    final versionIds = [for (final v in versions) v.id];
    final blobIds = <BlobId>{
      for (final v in versions) ?v.blobId,
      ...await _versions.blobIdsOfAsset(assetId),
      ...await _versions.thumbnailBlobIdsFor(versionIds),
    };
    await _entries.clearCurrentVersion(assetId);
    for (final id in versionIds) {
      await _versions.deletePinsForVersion(id);
    }
    // A page that was exported leaves its export history with the entry;
    // only the pointer to its version goes (RESTRICT).
    await _db.exportsDao.deleteSourcesOf(versionIds);
    // Leaves first: a parent row cannot go while a child names it (I4
    // also forbids blanking the link), so peel the graph from the tips.
    var remaining = versions;
    while (remaining.isNotEmpty) {
      final parents = {for (final v in remaining) ?v.parentVersionId};
      final leaves = [
        for (final v in remaining)
          if (!parents.contains(v.id)) v.id,
      ];
      if (leaves.isEmpty) {
        break; // a cycle cannot exist (I4); defensive only
      }
      await _versions.deleteVersionRows(leaves); // thumbnails cascade
      remaining = remaining
          .where((v) => !leaves.contains(v.id))
          .toList(growable: false);
    }
    await _sync.deleteConflictsOf(assetId);
    await _sync.insertPurgedAsset(assetId, entryId);
    return _releaseBlobs(blobIds, assetId: assetId);
  }

  /// An entry's export history goes with it (I5 only guards live rows);
  /// retained artifacts are blobs too.
  Future<List<BlobId>> _purgeExportRows(EntryId entryId) async {
    final records = await _db.exportsDao.exportRowsForEntry(entryId);
    final artifacts = <BlobId>[for (final r in records) ?r.artifactBlobId];
    for (final record in records) {
      await _versions.deletePinsByRef(
        PinReason.exportRetained.dbValue,
        record.id,
      );
      await _db.exportsDao.deleteExportRow(record.id); // sources cascade
    }
    return _releaseBlobs(artifacts);
  }

  /// Drops the rows of the blobs nothing here references any more and
  /// returns their ids: only their files may go. One that several assets
  /// share stays, row, file and copy in the cloud alike.
  ///
  /// What the cloud may still hold of [assetId] is noted while its remote
  /// id is still known; whether it may go there too is decided later, by
  /// what the other phones say ([SharedLogView.mayDelete], §9.8).
  Future<List<BlobId>> _releaseBlobs(
    Iterable<BlobId> blobIds, {
    AssetId? assetId,
  }) async {
    final released = <BlobId>[];
    for (final blobId in blobIds) {
      if (await _versions.isBlobInUse(blobId, purged: assetId)) {
        if (assetId != null) {
          await _versions.passOnBlob(blobId, from: assetId);
        }
        continue;
      }
      final blob = await _versions.blobById(blobId);
      if (assetId != null && blob?.storageClass == StorageClass.asset.dbValue) {
        final remote = await _sync.cloudObjectRow(blobId);
        await _sync.insertRemoteGarbage(
          blobId,
          assetId: assetId,
          remoteId: remote?.remoteId,
        );
      }
      await _sync.deleteTransfersOf(blobId);
      await _sync.deleteCloudObjectRow(blobId);
      await _versions.deleteBlobRow(blobId);
      released.add(blobId);
    }
    return released;
  }

  // ── Deletions in the cloud (§9.8) ──────────────────────────────────────

  @override
  Future<Result<void, VaultFailure>> recordTombstoneAcks(
    DeviceId device,
    List<DeletedEntity> entities,
  ) => guardDb(
    'recordTombstoneAcks',
    () => _db.transaction(() async {
      for (final entity in entities) {
        await _sync.insertTombstoneAck(entity.kind.dbValue, entity.id, device);
      }
    }),
  );

  @override
  Future<Result<List<DeletedEntity>, VaultFailure>> unacknowledgedTombstones(
    DeviceId self,
  ) => guardDb('unacknowledgedTombstones', () async {
    final rows = await _sync.unacknowledgedTombstoneIds(self);
    return [
      for (final row in rows)
        (kind: TombstoneEntityKind.fromDbValue(row.kind), id: row.id),
    ];
  });

  @override
  Future<Result<List<RemoteGarbage>, VaultFailure>> remoteGarbage() =>
      guardDb('remoteGarbage', () async {
        final rows = await _sync.remoteGarbageRows();
        if (rows.isEmpty) {
          return const <RemoteGarbage>[];
        }
        final acks = await _sync.tombstoneAcksByEntity();
        Set<DeviceId> ackedBy(TombstoneEntityKind kind, String? id) =>
            id == null
            ? const {}
            : acks[(kind: kind.dbValue, id: id)] ?? const {};
        return [
          for (final (:garbage, :entryId) in rows)
            RemoteGarbage(
              blobId: garbage.blobId,
              assetId: garbage.assetId,
              entryId: entryId,
              remoteId: garbage.remoteId,
              confirmedBy: {
                ...ackedBy(TombstoneEntityKind.asset, garbage.assetId),
                ...ackedBy(TombstoneEntityKind.entry, entryId),
              },
            ),
        ];
      });

  @override
  Future<Result<void, VaultFailure>> dropRemoteGarbage(BlobId blobId) =>
      guardDb('dropRemoteGarbage', () => _sync.deleteRemoteGarbage(blobId));

  @override
  Future<Result<void, VaultFailure>> enqueueDownloadBlob({
    required BlobId blobId,
    required String remoteName,
    required String idempotencyKey,
    required int priority,
    required DateTime now,
  }) => guardDb(
    'enqueueDownloadBlob',
    () => _sync.insertQueueRow(
      SyncQueueCompanion.insert(
        opType: SyncQueueOpType.downloadBlob.dbValue,
        targetKind: 'BLOB',
        targetId: blobId,
        idempotencyKey: idempotencyKey,
        priority: Value(priority),
        nextAttemptAt: now,
        createdAt: now,
      ),
    ),
  );

  @override
  Future<Result<void, VaultFailure>> reconcileTransfers({
    required DateTime now,
  }) => guardDb(
    'reconcileTransfers',
    () => _db.transaction(() async {
      await _sync.deleteUploadsOfEvictedFiles();
      await _sync.deleteSettledDownloads();
      for (final blobId in await _sync.unqueuedWantedFileIds()) {
        // What the download is checked against (T12) is known from the op
        // that registered the file.
        final blob = (await _versions.blobById(blobId))!;
        await _sync.upsertCloudObjectRow(
          CloudObjectsCompanion.insert(
            blobId: blobId,
            remoteName: blobRemoteName(blobId),
            ciphertextSha256: blob.ciphertextSha256,
            keyEpoch: blob.keyEpoch,
            state: CloudObjectState.remoteOnly.dbValue,
          ),
          mode: InsertMode.insertOrIgnore,
        );
        await _sync.insertQueueRow(
          SyncQueueCompanion.insert(
            opType: SyncQueueOpType.downloadBlob.dbValue,
            targetKind: 'BLOB',
            targetId: blobId,
            idempotencyKey: 'download:$blobId',
            nextAttemptAt: now,
            createdAt: now,
          ),
        );
      }
    }),
  );

  @override
  Future<Result<void, VaultFailure>> markBlobPresent(BlobId blobId) =>
      guardDb('markBlobPresent', () => _versions.markBlobPresentRow(blobId));

  // ── Remote segment registration ──────────────────────────────────────

  @override
  Future<Result<void, VaultFailure>> registerRemoteSegment(
    LogSegmentRecord segment, {
    required SealedSegmentFile file,
    required DateTime now,
  }) => guardDb(
    'registerRemoteSegment',
    () => _db.transaction(() async {
      final blobId = segment.blobId!;
      await _versions.upsertBlob(
        BlobsCompanion.insert(
          id: blobId,
          storageClass: StorageClass.syncLog.dbValue,
          relPath: sealedFileRelPath('logs', blobId),
          keyEpoch: file.keyEpoch,
          wrappedDek: Uint8List.fromList(file.wrappedDek),
          ciphertextSize: file.ciphertextSize,
          plaintextSize: file.plaintextSize,
          ciphertextSha256: Uint8List.fromList(
            hex.decode(file.ciphertextSha256),
          ),
          localState: 'PRESENT',
          createdAt: now,
        ),
      );
      final known = await _sync.segmentRow(segment.deviceId, segment.seq);
      if (known != null) {
        return;
      }
      await _devices.noteDeviceActivity(
        segment.deviceId,
        writtenAt: segment.uploadedAt,
        now: now,
      );
      await _sync.insertSegmentRow(
        SyncLogSegmentsCompanion.insert(
          deviceId: segment.deviceId,
          seq: segment.seq,
          remoteId: Value(segment.remoteId),
          remoteName: segment.remoteName,
          blobId: Value(blobId),
          opCount: Value(segment.opCount),
          hlcLow: Value(segment.hlcLow),
          hlcHigh: Value(segment.hlcHigh),
          sealedAt: Value(segment.sealedAt ?? segment.uploadedAt ?? now),
          uploadedAt: Value(segment.uploadedAt),
          appliedAt: Value(segment.appliedAt),
        ),
      );
    }),
  );

  // ── Internals ──────────────────────────────────────────────────────────

  /// Idempotent by the segment's identity.
  Future<void> _enqueueSegmentUpload(
    DeviceId deviceId,
    int seq,
    BlobId blobId,
    DateTime now,
  ) => _sync.insertQueueRow(
    SyncQueueCompanion.insert(
      opType: SyncQueueOpType.uploadBlob.dbValue,
      targetKind: 'BLOB',
      targetId: blobId,
      idempotencyKey: 'segment:$deviceId:$seq',
      // Segments outrank blob bodies: metadata first.
      priority: const Value(50),
      nextAttemptAt: now,
      createdAt: now,
    ),
  );

  SyncQueueItem _itemFrom(SyncQueueData row) => SyncQueueItem(
    id: row.id,
    opType: SyncQueueOpType.values.firstWhere(
      (type) => type.dbValue == row.opType,
      orElse: () => SyncQueueOpType.uploadBlob,
    ),
    targetKind: row.targetKind,
    targetId: row.targetId,
    idempotencyKey: row.idempotencyKey,
    priority: row.priority,
    state: SyncQueueState.values.firstWhere(
      (state) => state.dbValue == row.state,
      orElse: () => SyncQueueState.pending,
    ),
    attempts: row.attempts,
    nextAttemptAt: row.nextAttemptAt,
    createdAt: row.createdAt,
    lastErrorCode: row.lastErrorCode,
    resumeToken: row.resumeToken,
    bytesDone: row.bytesDone,
    bytesTotal: row.bytesTotal,
    leaseOwner: row.leaseOwner,
    leaseExpiresAt: row.leaseExpiresAt,
  );

  CloudObjectRecord _cloudFrom(CloudObjectData row) => CloudObjectRecord(
    blobId: row.blobId,
    remoteId: row.remoteId,
    remoteName: row.remoteName,
    ciphertextSha256: hex.encode(row.ciphertextSha256),
    keyEpoch: row.keyEpoch,
    state: CloudObjectState.values.firstWhere(
      (state) => state.dbValue == row.state,
      orElse: () => CloudObjectState.localOnly,
    ),
    remoteSize: row.remoteSize,
    uploadedAt: row.uploadedAt,
    verifiedAt: row.verifiedAt,
  );

  LogSegmentRecord _segmentFrom(SyncLogSegmentData row) => LogSegmentRecord(
    deviceId: row.deviceId,
    seq: row.seq,
    remoteName: row.remoteName,
    opCount: row.opCount,
    remoteId: row.remoteId,
    blobId: row.blobId,
    hlcLow: row.hlcLow,
    hlcHigh: row.hlcHigh,
    sealedAt: row.sealedAt,
    uploadedAt: row.uploadedAt,
    appliedAt: row.appliedAt,
  );

  DeviceRecord _deviceFrom(DeviceData row) => DeviceRecord(
    id: row.id,
    label: row.label ?? '',
    isSelf: row.isSelf,
    createdAt: row.createdAt,
    lastSeenHlc: row.lastSeenHlc == null ? null : Hlc.parse(row.lastSeenHlc!),
    lastSyncedAt: row.lastSyncedAt,
    forgottenAt: row.forgottenAt,
  );

  Conflict _conflictFrom(ConflictData row) => Conflict(
    id: row.id,
    kind: ConflictKind.fromDbValue(row.entityKind) ?? ConflictKind.assetCurrent,
    entityId: row.entityId,
    localStateJson: row.localStateJson,
    remoteStateJson: row.remoteStateJson,
    provisionalWinner: row.provisionalWinner.toLowerCase() == 'local'
        ? ConflictWinner.local
        : ConflictWinner.remote,
    detectedAt: row.detectedAt,
    detectedHlc: Hlc.parse(row.detectedHlc),
    resolvedAt: row.resolvedAt,
    resolution: row.resolution == null
        ? null
        : ConflictResolution.values.firstWhere(
            (r) => r.name == row.resolution!.toLowerCase(),
            orElse: () => ConflictResolution.auto,
          ),
    resolvedByDevice: row.resolvedByDevice,
  );

  Tombstone _tombstoneFrom(TombstoneData row) => Tombstone(
    entityKind: TombstoneEntityKind.fromDbValue(row.entityKind),
    entityId: row.entityId,
    deletedHlc: Hlc.parse(row.deletedHlc),
    originDevice: row.originDevice,
    purgeAfter: row.purgeAfter,
  );
}
