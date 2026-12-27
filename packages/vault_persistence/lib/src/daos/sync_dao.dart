/// DAO for the sync tables: `sync_queue`, `cloud_objects`,
/// `sync_log_segments`, `sync_log_ops`, `sync_cursor`, `conflicts`,
/// `tombstones`, `tombstone_acks`, `purged_assets`, `remote_garbage`.
library;

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/tables.dart';

part 'sync_dao.g.dart';

@DriftAccessor(
  tables: [
    SyncQueue,
    CloudObjects,
    SyncLogSegments,
    SyncLogOps,
    SyncCursor,
    Conflicts,
    Tombstones,
    TombstoneAcks,
    PurgedAssets,
    RemoteGarbageBlobs,
  ],
)
class SyncDao extends DatabaseAccessor<AppDatabase> with _$SyncDaoMixin {
  SyncDao(super.db);

  // ── sync_queue ─────────────────────────────────────────────────────────

  Future<void> insertQueueRow(SyncQueueCompanion companion) =>
      into(syncQueue).insert(companion, mode: InsertMode.insertOrIgnore);

  /// The next op a worker may take: PENDING and due, or INFLIGHT under a
  /// lease that expired (§9.7) — the worker that held it died mid-op, so
  /// the op is not lost, it is retried.
  Future<SyncQueueData?> nextPendingRow(DateTime now) {
    final nowMs = now.millisecondsSinceEpoch;
    final query = select(syncQueue)
      ..where(
        (t) =>
            (t.state.equals('PENDING') &
                t.nextAttemptAt.isSmallerOrEqualValue(nowMs)) |
            (t.state.equals('INFLIGHT') &
                t.leaseExpiresAt.isSmallerOrEqualValue(nowMs)),
      )
      ..orderBy([
        (t) => OrderingTerm.asc(t.priority),
        (t) => OrderingTerm.asc(t.id),
      ])
      ..limit(1);
    return query.getSingleOrNull();
  }

  /// Conditional claim: only succeeds while the row is still claimable
  /// (PENDING, or INFLIGHT with an expired lease). The attempt is counted
  /// here and nowhere else.
  Future<int> tryClaim(
    int id,
    String workerId,
    DateTime leaseExpiresAt,
    int attempts, {
    required DateTime now,
  }) =>
      (update(syncQueue)..where(
            (t) =>
                t.id.equals(id) &
                (t.state.equals('PENDING') |
                    (t.state.equals('INFLIGHT') &
                        t.leaseExpiresAt.isSmallerOrEqualValue(
                          now.millisecondsSinceEpoch,
                        ))),
          ))
          .write(
            SyncQueueCompanion(
              state: const Value('INFLIGHT'),
              leaseOwner: Value(workerId),
              leaseExpiresAt: Value(leaseExpiresAt),
              attempts: Value(attempts + 1),
            ),
          );

  Future<SyncQueueData?> queueRowById(int id) =>
      (select(syncQueue)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> completeQueueOp(int id) =>
      (update(syncQueue)..where((t) => t.id.equals(id))).write(
        const SyncQueueCompanion(
          state: Value('DONE'),
          leaseOwner: Value(null),
          leaseExpiresAt: Value(null),
        ),
      );

  /// Releases a claimed op for a later retry. The attempt was already
  /// counted by [tryClaim]; counting it again here would halve the retry
  /// budget and double the backoff.
  Future<void> failQueueOp(
    int id, {
    required String errorCode,
    required DateTime retryAt,
    String? resumeToken,
  }) => (update(syncQueue)..where((t) => t.id.equals(id))).write(
    SyncQueueCompanion(
      state: const Value('PENDING'),
      nextAttemptAt: Value(retryAt),
      lastErrorCode: Value(errorCode),
      lastErrorAt: Value(retryAt),
      resumeToken: Value(resumeToken),
      leaseOwner: const Value(null),
      leaseExpiresAt: const Value(null),
    ),
  );

  Future<void> updateQueueProgress(
    int id, {
    required int bytesDone,
    int? bytesTotal,
    String? resumeToken,
  }) => (update(syncQueue)..where((t) => t.id.equals(id))).write(
    SyncQueueCompanion(
      bytesDone: Value(bytesDone),
      bytesTotal: Value(bytesTotal),
      resumeToken: Value(resumeToken),
    ),
  );

  /// Everything not yet done: PENDING rows and in-flight ones (a stuck
  /// lease still counts as pending work for the status surface).
  Future<List<SyncQueueData>> pendingQueueRows() {
    final query = select(syncQueue)
      ..where((t) => t.state.equals('PENDING') | t.state.equals('INFLIGHT'))
      ..orderBy([
        (t) => OrderingTerm.asc(t.priority),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query.get();
  }

  /// Takes back whatever is queued for a file that is going away.
  Future<void> deleteTransfersOf(String blobId) =>
      (delete(syncQueue)..where(
            (t) =>
                t.targetId.equals(blobId) &
                t.opType.isIn(const ['UPLOAD_BLOB', 'DOWNLOAD_BLOB']),
          ))
          .go();

  /// The files only the cloud has that something visible here still uses.
  /// An evicted version names no file, and nothing of a deleted item is
  /// visible.
  static const _wantedFiles =
      'FROM blobs b '
      'JOIN asset_versions v ON v.blob_id = b.id '
      'JOIN assets a ON a.id = v.asset_id AND a.deleted_at IS NULL '
      'JOIN vault_entries e ON e.id = a.entry_id AND e.deleted_at IS NULL '
      "WHERE b.storage_class = 'ASSET' AND b.local_state = 'REMOTE_ONLY'";

  Future<int> wantedFileCount() async {
    final row = await customSelect(
      'SELECT COUNT(DISTINCT b.id) AS n $_wantedFiles',
    ).getSingle();
    return row.read<int>('n');
  }

  /// The wanted files with no download in the queue: the versions in use
  /// before older ones, the newest documents first.
  Future<List<String>> unqueuedWantedFileIds() async {
    final rows = await customSelect(
      'SELECT b.id AS id $_wantedFiles '
      'AND NOT EXISTS (SELECT 1 FROM sync_queue q '
      "WHERE q.op_type = 'DOWNLOAD_BLOB' AND q.target_id = b.id) "
      'GROUP BY b.id '
      'ORDER BY MAX(a.current_version_id = v.id) DESC, '
      'MAX(e.updated_at) DESC, MIN(a.ordinal), b.id',
    ).get();
    return [for (final row in rows) row.read<String>('id')];
  }

  /// Forgets the downloads that are done, and the waiting ones nothing
  /// here needs any more.
  Future<void> deleteSettledDownloads() => customStatement(
    "DELETE FROM sync_queue WHERE op_type = 'DOWNLOAD_BLOB' "
    "AND (state = 'DONE' OR (state = 'PENDING' "
    'AND target_id NOT IN (SELECT b.id $_wantedFiles)))',
  );

  /// Forgets the uploads that can no longer happen: the version was
  /// evicted before its turn came, and its file is gone (§10.3).
  Future<void> deleteUploadsOfEvictedFiles() => customStatement(
    "DELETE FROM sync_queue WHERE op_type = 'UPLOAD_BLOB' "
    "AND state = 'PENDING' AND target_id IN "
    "(SELECT id FROM blobs WHERE local_state = 'EVICTED')",
  );

  // ── cloud_objects ──────────────────────────────────────────────────────

  Future<CloudObjectData?> cloudObjectRow(String blobId) => (select(
    cloudObjects,
  )..where((t) => t.blobId.equals(blobId))).getSingleOrNull();

  Future<void> upsertCloudObjectRow(
    CloudObjectsCompanion companion, {
    InsertMode mode = InsertMode.insertOrReplace,
  }) => into(cloudObjects).insert(companion, mode: mode);

  Future<void> deleteCloudObjectRow(String blobId) =>
      (delete(cloudObjects)..where((t) => t.blobId.equals(blobId))).go();

  Future<void> updateCloudState(
    String blobId,
    CloudObjectsCompanion companion,
  ) => (update(
    cloudObjects,
  )..where((t) => t.blobId.equals(blobId))).write(companion);

  // ── sync_log_segments / sync_log_ops ───────────────────────────────────

  Future<SyncLogSegmentData?> openSegmentRow(String deviceId) =>
      (select(syncLogSegments)
            ..where((t) => t.deviceId.equals(deviceId) & t.sealedAt.isNull()))
          .getSingleOrNull();

  Future<int> maxSegmentSeq(String deviceId) async {
    final seq = syncLogSegments.seq.max();
    final query = selectOnly(syncLogSegments)
      ..addColumns([seq])
      ..where(syncLogSegments.deviceId.equals(deviceId));
    final row = await query.getSingleOrNull();
    return row?.read(seq) ?? 0;
  }

  Future<void> insertSegmentRow(
    SyncLogSegmentsCompanion companion, {
    InsertMode mode = InsertMode.insert,
  }) => into(syncLogSegments).insert(companion, mode: mode);

  /// Appends one op to the open segment: bumps the HLC high-water mark and
  /// the op count.
  Future<void> appendToOpenSegment(
    String deviceId, {
    required String hlcHigh,
    required int opCount,
  }) =>
      (update(
        syncLogSegments,
      )..where((t) => t.deviceId.equals(deviceId) & t.sealedAt.isNull())).write(
        SyncLogSegmentsCompanion(
          hlcHigh: Value(hlcHigh),
          opCount: Value(opCount),
        ),
      );

  Future<void> sealSegmentRow(
    String deviceId, {
    required String blobId,
    required int opCount,
    required String hlcLow,
    required String hlcHigh,
    required DateTime now,
  }) =>
      (update(
        syncLogSegments,
      )..where((t) => t.deviceId.equals(deviceId) & t.sealedAt.isNull())).write(
        SyncLogSegmentsCompanion(
          blobId: Value(blobId),
          opCount: Value(opCount),
          hlcLow: Value(hlcLow),
          hlcHigh: Value(hlcHigh),
          sealedAt: Value(now),
        ),
      );

  Future<SyncLogSegmentData?> segmentRow(String deviceId, int seq) =>
      (select(syncLogSegments)
            ..where((t) => t.deviceId.equals(deviceId) & t.seq.equals(seq)))
          .getSingleOrNull();

  Future<List<SyncLogSegmentData>> sealedSegments() {
    final query = select(syncLogSegments)
      ..where((t) => t.sealedAt.isNotNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.deviceId),
        (t) => OrderingTerm.asc(t.seq),
      ]);
    return query.get();
  }

  Future<List<SyncLogSegmentData>> sealedUnuploadedSegments() {
    final query = select(syncLogSegments)
      ..where((t) => t.sealedAt.isNotNull() & t.uploadedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.deviceId),
        (t) => OrderingTerm.asc(t.seq),
      ]);
    return query.get();
  }

  Future<void> markSegmentUploadedRow(
    String deviceId,
    int seq, {
    required String remoteId,
    required DateTime now,
  }) =>
      (update(
        syncLogSegments,
      )..where((t) => t.deviceId.equals(deviceId) & t.seq.equals(seq))).write(
        SyncLogSegmentsCompanion(
          remoteId: Value(remoteId),
          uploadedAt: Value(now),
        ),
      );

  Future<void> markSegmentAppliedRow(
    String deviceId,
    int seq, {
    required DateTime now,
  }) =>
      (update(syncLogSegments)
            ..where((t) => t.deviceId.equals(deviceId) & t.seq.equals(seq)))
          .write(SyncLogSegmentsCompanion(appliedAt: Value(now)));

  Future<void> insertOpRow(SyncLogOpsCompanion companion) =>
      into(syncLogOps).insert(companion);

  /// Ops of one segment, HLC-sorted.
  Future<List<SyncLogOpData>> opsForSegment(String deviceId, int seq) {
    final query = select(syncLogOps)
      ..where((t) => t.deviceId.equals(deviceId) & t.seq.equals(seq))
      ..orderBy([
        (t) => OrderingTerm.asc(t.hlc),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query.get();
  }

  /// The ops that were filed under a segment after its first [count].
  Future<List<SyncLogOpData>> opsAfterFirst(
    int count,
    String deviceId,
    int seq,
  ) {
    final query = select(syncLogOps)
      ..where((t) => t.deviceId.equals(deviceId) & t.seq.equals(seq))
      ..orderBy([(t) => OrderingTerm.asc(t.id)])
      ..limit(-1, offset: count);
    return query.get();
  }

  Future<void> deleteOpRow(int id) =>
      (delete(syncLogOps)..where((t) => t.id.equals(id))).go();

  // ── sync_cursor ────────────────────────────────────────────────────────

  Future<SyncCursorData?> cursorRow(String deviceId) => (select(
    syncCursor,
  )..where((t) => t.deviceId.equals(deviceId))).getSingleOrNull();

  Future<void> setCursorRow(SyncCursorCompanion companion) =>
      into(syncCursor).insert(companion, mode: InsertMode.insertOrReplace);

  // ── conflicts ──────────────────────────────────────────────────────────

  Future<void> insertConflictRow(ConflictsCompanion companion) =>
      into(conflicts).insert(companion, mode: InsertMode.insertOrIgnore);

  Future<ConflictData?> conflictRowById(String id) =>
      (select(conflicts)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<ConflictData>> openConflictRows() {
    final query = select(conflicts)
      ..where((t) => t.resolvedAt.isNull())
      ..orderBy([(t) => OrderingTerm.asc(t.detectedAt)]);
    return query.get();
  }

  Future<List<ConflictData>> conflictsForEntity(
    String entityId, {
    String? kind,
  }) {
    final query = select(conflicts)
      ..where((t) => t.entityId.equals(entityId) & t.resolvedAt.isNull());
    if (kind != null) {
      query.where((t) => t.entityKind.equals(kind));
    }
    query.orderBy([(t) => OrderingTerm.asc(t.detectedAt)]);
    return query.get();
  }

  /// Stage-two purge helper (§6.5): a conflict about an item that is gone
  /// has nothing left to decide.
  Future<void> deleteConflictsOf(String entityId) =>
      (delete(conflicts)..where((t) => t.entityId.equals(entityId))).go();

  Future<bool> hasOpenConflict(String entityId, {String? kind}) async {
    final query = selectOnly(conflicts)
      ..addColumns([conflicts.id.count()])
      ..where(
        conflicts.entityId.equals(entityId) & conflicts.resolvedAt.isNull(),
      );
    if (kind != null) {
      query.where(conflicts.entityKind.equals(kind));
    }
    final row = await query.getSingle();
    return row.read(conflicts.id.count())! > 0;
  }

  Future<void> resolveConflictRow(
    String id, {
    required String resolution,
    required DateTime at,
    required String byDevice,
  }) =>
      (update(
        conflicts,
      )..where((t) => t.id.equals(id) & t.resolvedAt.isNull())).write(
        ConflictsCompanion(
          resolution: Value(resolution),
          resolvedAt: Value(at),
          resolvedByDevice: Value(byDevice),
        ),
      );

  // ── tombstones ─────────────────────────────────────────────────────────

  Future<void> insertTombstoneRow(
    TombstonesCompanion companion, {
    InsertMode mode = InsertMode.insertOrReplace,
  }) => into(tombstones).insert(companion, mode: mode);

  Future<TombstoneData?> tombstoneRow(String entityKind, String entityId) =>
      (select(tombstones)..where(
            (t) =>
                t.entityKind.equals(entityKind) & t.entityId.equals(entityId),
          ))
          .getSingleOrNull();

  Future<List<TombstoneData>> expiredTombstoneRows(DateTime now) {
    final query = select(tombstones)
      ..where(
        (t) =>
            t.purgedAt.isNull() &
            t.purgeAfter.isSmallerOrEqualValue(now.millisecondsSinceEpoch),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.purgeAfter)]);
    return query.get();
  }

  Future<void> markTombstonePurged(
    String entityKind,
    String entityId,
    DateTime at,
  ) =>
      (update(tombstones)..where(
            (t) =>
                t.entityKind.equals(entityKind) & t.entityId.equals(entityId),
          ))
          .write(TombstonesCompanion(purgedAt: Value(at)));

  // ── deletions in the cloud (§9.8) ──────────────────────────────────────

  Future<void> insertTombstoneAck(
    String entityKind,
    String entityId,
    String deviceId,
  ) => into(tombstoneAcks).insert(
    TombstoneAcksCompanion.insert(
      entityKind: entityKind,
      entityId: entityId,
      deviceId: deviceId,
    ),
    mode: InsertMode.insertOrIgnore,
  );

  /// Other phones' deletions that hold here and that [self] has not
  /// acknowledged. "Hold" is read from the rows themselves: an item that
  /// is alive here, for whatever reason, is never among them.
  Future<List<({String kind, String id})>> unacknowledgedTombstoneIds(
    String self,
  ) async {
    final rows = await customSelect(
      'SELECT t.entity_kind AS kind, t.entity_id AS id FROM tombstones t '
      'WHERE t.origin_device <> ?1 '
      'AND NOT EXISTS (SELECT 1 FROM tombstone_acks k '
      'WHERE k.entity_kind = t.entity_kind AND k.entity_id = t.entity_id '
      'AND k.device_id = ?1) '
      "AND ((t.entity_kind = 'ENTRY' AND NOT EXISTS ( "
      'SELECT 1 FROM vault_entries e '
      'WHERE e.id = t.entity_id AND e.deleted_at IS NULL)) '
      "OR (t.entity_kind = 'ASSET' AND NOT EXISTS ( "
      'SELECT 1 FROM assets a '
      'WHERE a.id = t.entity_id AND a.deleted_at IS NULL))) '
      'ORDER BY t.deleted_hlc, t.entity_id',
      variables: [Variable.withString(self)],
    ).get();
    return [
      for (final row in rows)
        (kind: row.read<String>('kind'), id: row.read<String>('id')),
    ];
  }

  Future<PurgedAssetData?> purgedAssetRow(String assetId) => (select(
    purgedAssets,
  )..where((t) => t.assetId.equals(assetId))).getSingleOrNull();

  Future<void> insertPurgedAsset(String assetId, String? entryId) =>
      into(purgedAssets).insert(
        PurgedAssetsCompanion.insert(assetId: assetId, entryId: Value(entryId)),
        mode: InsertMode.insertOrIgnore,
      );

  Future<void> insertRemoteGarbage(
    String blobId, {
    required String assetId,
    String? remoteId,
  }) => into(remoteGarbageBlobs).insert(
    RemoteGarbageBlobsCompanion.insert(
      blobId: blobId,
      assetId: assetId,
      remoteId: Value(remoteId),
    ),
    mode: InsertMode.insertOrIgnore,
  );

  Future<void> deleteRemoteGarbage(String blobId) =>
      (delete(remoteGarbageBlobs)..where((t) => t.blobId.equals(blobId))).go();

  /// The garbage rows with their entry, except files that have a row here
  /// again: something uses them.
  Future<List<({RemoteGarbageData garbage, String? entryId})>>
  remoteGarbageRows() {
    final query =
        select(remoteGarbageBlobs).join([
          leftOuterJoin(
            purgedAssets,
            purgedAssets.assetId.equalsExp(remoteGarbageBlobs.assetId),
          ),
        ])..where(
          const CustomExpression<bool>(
            'NOT EXISTS (SELECT 1 FROM blobs b '
            'WHERE b.id = remote_garbage.blob_id)',
          ),
        );
    return query
        .map(
          (row) => (
            garbage: row.readTable(remoteGarbageBlobs),
            entryId: row.readTableOrNull(purgedAssets)?.entryId,
          ),
        )
        .get();
  }

  /// The phones that have a deletion too, by the entity they have it of.
  Future<Map<({String kind, String id}), Set<String>>>
  tombstoneAcksByEntity() async {
    final acks = <({String kind, String id}), Set<String>>{};
    for (final row in await select(tombstoneAcks).get()) {
      acks
          .putIfAbsent((kind: row.entityKind, id: row.entityId), () => {})
          .add(row.deviceId);
    }
    return acks;
  }
}
