/// `SyncStateRepository`: the persistence surface the sync engine needs
/// (§3 rule 3, §6.4).
///
/// `vault_sync` never imports Drift. Everything it must read or write —
/// queue rows, log segments, cursors, conflicts, tombstones, cloud-object
/// pointers, devices — goes through this port, implemented by
/// `vault_persistence`.
library;

import '../failures/vault_failure.dart';
import '../ids.dart';
import '../result.dart';
import '../sync/conflict.dart';
import '../sync/hlc.dart';
import '../sync/remote_deletion.dart';
import '../sync/sync_op.dart';
import '../sync/tombstone.dart';
import 'blob_store.dart';
import 'sync_queue_port.dart';

enum SyncQueueState {
  pending('PENDING'),
  inflight('INFLIGHT'),
  done('DONE'),
  failed('FAILED'),
  dead('DEAD');

  const SyncQueueState(this.dbValue);

  final String dbValue;
}

/// One row of `sync_queue` (§6.4).
final class SyncQueueItem {
  const SyncQueueItem({
    required this.id,
    required this.opType,
    required this.targetKind,
    required this.targetId,
    required this.idempotencyKey,
    required this.priority,
    required this.state,
    required this.attempts,
    required this.nextAttemptAt,
    required this.createdAt,
    this.lastErrorCode,
    this.resumeToken,
    this.bytesDone,
    this.bytesTotal,
    this.leaseOwner,
    this.leaseExpiresAt,
  });

  final int id;
  final SyncQueueOpType opType;
  final String targetKind;
  final String targetId;
  final String idempotencyKey;
  final int priority;
  final SyncQueueState state;
  final int attempts;
  final DateTime nextAttemptAt;
  final DateTime createdAt;
  final String? lastErrorCode;
  final String? resumeToken;
  final int? bytesDone;
  final int? bytesTotal;
  final String? leaseOwner;
  final DateTime? leaseExpiresAt;
}

enum CloudObjectState {
  localOnly('LOCAL_ONLY'),
  uploading('UPLOADING'),
  uploaded('UPLOADED'),
  remoteOnly('REMOTE_ONLY'),
  missing('MISSING'),
  tampered('TAMPERED');

  const CloudObjectState(this.dbValue);

  final String dbValue;
}

/// One row of `cloud_objects` (§6.4).
final class CloudObjectRecord {
  const CloudObjectRecord({
    required this.blobId,
    required this.remoteName,
    required this.ciphertextSha256,
    required this.keyEpoch,
    required this.state,
    this.remoteId,
    this.remoteSize,
    this.uploadedAt,
    this.verifiedAt,
  });

  final BlobId blobId;
  final String? remoteId;
  final String remoteName;
  final String ciphertextSha256;
  final int keyEpoch;
  final CloudObjectState state;
  final int? remoteSize;
  final DateTime? uploadedAt;
  final DateTime? verifiedAt;
}

/// One row of `sync_log_segments` (§6.4).
final class LogSegmentRecord {
  const LogSegmentRecord({
    required this.deviceId,
    required this.seq,
    required this.remoteName,
    required this.opCount,
    this.remoteId,
    this.blobId,
    this.hlcLow,
    this.hlcHigh,
    this.sealedAt,
    this.uploadedAt,
    this.appliedAt,
  });

  final DeviceId deviceId;
  final int seq;
  final String remoteName;
  final int opCount;
  final String? remoteId;

  /// The sealed segment blob (present once sealed).
  final BlobId? blobId;

  final String? hlcLow;
  final String? hlcHigh;

  /// `null` = still being appended to locally.
  final DateTime? sealedAt;

  final DateTime? uploadedAt;

  /// `null` = fetched but not yet replayed.
  final DateTime? appliedAt;
}

/// One row of `devices` (§6.1).
final class DeviceRecord {
  const DeviceRecord({
    required this.id,
    required this.label,
    required this.isSelf,
    required this.createdAt,
    this.lastSeenHlc,
    this.lastSyncedAt,
    this.forgottenAt,
  });

  final DeviceId id;

  /// What the phone calls itself; empty until it has said so.
  final String label;
  final bool isSelf;
  final DateTime createdAt;
  final Hlc? lastSeenHlc;

  /// This phone's last cycle; for another phone, the time of its newest
  /// log segment in the cloud.
  final DateTime? lastSyncedAt;

  /// When the user removed this phone from the backup. It has no say any
  /// more in what may be deleted from the cloud (§9.8).
  final DateTime? forgottenAt;

  bool get isForgotten => forgottenAt != null;
}

/// How a fetched log segment was sealed: what its `blobs` row records.
typedef SealedSegmentFile = ({
  int keyEpoch,
  List<int> wrappedDek,
  int plaintextSize,
  int ciphertextSize,
  String ciphertextSha256,
});

abstract interface class SyncStateRepository {
  // ── Devices ────────────────────────────────────────────────────────────

  Future<Result<void, VaultFailure>> ensureSelfDevice({
    required DeviceId id,
    required String label,
    required DateTime now,
  });

  /// Makes sure another phone has its row. An empty [label] (it has not
  /// said what it is called yet) never replaces one that is known.
  Future<Result<void, VaultFailure>> upsertPeerDevice({
    required DeviceId id,
    required String label,
    required DateTime now,
  });

  /// Every phone this one has ever heard of, itself included.
  Future<Result<List<DeviceRecord>, VaultFailure>> listDevices();

  /// The user says another phone is gone for good: it has no say any more
  /// in what may be deleted from the cloud (§9.8). Never done by itself,
  /// however long that phone has been silent. A new log segment from it
  /// takes this back.
  Future<Result<void, VaultFailure>> forgetDevice(
    DeviceId id, {
    required DateTime now,
  });

  Future<Result<void, VaultFailure>> updateDeviceCursor({
    required DeviceId id,
    required Hlc? lastSeenHlc,
    required DateTime? lastSyncedAt,
  });

  // ── Queue ──────────────────────────────────────────────────────────────

  /// Claims one ready op with a lease (§9.7). Conditional UPDATE inside a
  /// transaction, so two workers can never process the same op.
  Future<Result<SyncQueueItem?, VaultFailure>> claimNext({
    required String workerId,
    required DateTime now,
    required Duration lease,
  });

  Future<Result<void, VaultFailure>> completeOp(int opId);

  Future<Result<void, VaultFailure>> failOp(
    int opId, {
    required String errorCode,
    required DateTime retryAt,
    String? resumeToken,
  });

  Future<Result<void, VaultFailure>> updateOpProgress(
    int opId, {
    required int bytesDone,
    int? bytesTotal,
    String? resumeToken,
  });

  Future<Result<List<SyncQueueItem>, VaultFailure>> pendingOps();

  Future<Result<void, VaultFailure>> enqueueUploadBlob({
    required BlobId blobId,
    required String remoteName,
    required String idempotencyKey,
    required int priority,
    required DateTime now,
  });

  /// Enqueues a DELETE_REMOTE op for one object in the cloud. There is no
  /// way back: only [SharedLogView.mayDelete] says when it is safe (§9.8).
  Future<Result<void, VaultFailure>> enqueueDeleteRemote({
    required String remoteId,
    required String idempotencyKey,
    required DateTime now,
  });

  /// Enqueues a DOWNLOAD_BLOB op: a REMOTE_ONLY blob to fetch (§9.8).
  Future<Result<void, VaultFailure>> enqueueDownloadBlob({
    required BlobId blobId,
    required String remoteName,
    required String idempotencyKey,
    required int priority,
    required DateTime now,
  });

  /// Registers a peer's fetched segment (§9.3) with the rows it leans on:
  /// the phone that wrote it and the sealed [file] it is stored as.
  /// Idempotent by (deviceId, seq).
  Future<Result<void, VaultFailure>> registerRemoteSegment(
    LogSegmentRecord segment, {
    required SealedSegmentFile file,
    required DateTime now,
  });

  /// Flips `blobs.local_state` to PRESENT after a verified download.
  Future<Result<void, VaultFailure>> markBlobPresent(BlobId blobId);

  /// Brings the queued transfers in step with what this phone has and
  /// shows, so that none waits for something that cannot come any more.
  ///
  /// Every file only the cloud has that something visible here still uses
  /// gets a download (§9.9 step 7): the versions in use before older ones,
  /// the newest documents first. A download that nothing here needs any
  /// more is taken back: the item was deleted since, and its file may be
  /// gone from the cloud for good (§9.8). So is the upload of an old
  /// version whose file this phone has dropped in the meantime (§10.3).
  Future<Result<void, VaultFailure>> reconcileTransfers({
    required DateTime now,
  });

  // ── Cloud objects ──────────────────────────────────────────────────────

  Future<Result<CloudObjectRecord?, VaultFailure>> findCloudObject(
    BlobId blobId,
  );

  Future<Result<void, VaultFailure>> upsertCloudObject(
    CloudObjectRecord record,
  );

  Future<Result<void, VaultFailure>> markCloudObjectState(
    BlobId blobId,
    CloudObjectState state, {
    String? remoteId,
    DateTime? uploadedAt,
    DateTime? verifiedAt,
  });

  // ── Log segments ───────────────────────────────────────────────────────

  /// Appends [op] to the local device's open segment. The caller (sync
  /// engine) seals and uploads segments; this persists the op durably.
  Future<Result<void, VaultFailure>> appendLogOp(
    SyncOp op, {
    required DateTime now,
  });

  /// The current open (unsealed) segment for [deviceId], if any.
  Future<Result<LogSegmentRecord?, VaultFailure>> openSegment(
    DeviceId deviceId,
  );

  /// Seals the open segment and queues its upload, in one step: one that
  /// is sealed but never uploaded is a hole no other phone reads past.
  ///
  /// [blob] is the file the `BlobStore` has already written, and
  /// [opCount] how many ops are in it, counted from the oldest. Ops that
  /// were added while the file was being written start the next segment.
  Future<Result<LogSegmentRecord, VaultFailure>> sealSegment({
    required DeviceId deviceId,
    required BlobRef blob,
    required int opCount,
    required String hlcLow,
    required String hlcHigh,
    required DateTime now,
  });

  Future<Result<List<LogSegmentRecord>, VaultFailure>> unuploadedSegments();

  Future<Result<void, VaultFailure>> markSegmentUploaded(
    int deviceSeq, {
    required DeviceId deviceId,
    required String remoteId,
    required DateTime now,
  });

  /// The segment row sealed into [blobId], if any — the executor uses
  /// this to upload a segment under its `l_<dev>_<seq>.bin` name rather
  /// than the generic blob name (§9.2).
  Future<Result<LogSegmentRecord?, VaultFailure>> segmentForBlob(BlobId blobId);

  /// Every sealed segment this phone holds, its own and the peers', in
  /// (deviceId, seq) order.
  Future<Result<List<LogSegmentRecord>, VaultFailure>> sealedSegments();

  /// Ops of a segment, HLC-sorted.
  Future<Result<List<SyncOp>, VaultFailure>> segmentOps(
    LogSegmentRecord segment,
  );

  Future<Result<void, VaultFailure>> markSegmentApplied(
    LogSegmentRecord segment, {
    required DateTime now,
  });

  /// The ops of the open segment, HLC-sorted: what the cloud has not heard
  /// of yet.
  Future<Result<List<SyncOp>, VaultFailure>> openSegmentOps(DeviceId deviceId);

  // ── Cursors ────────────────────────────────────────────────────────────

  Future<Result<int, VaultFailure>> lastAppliedSeq(DeviceId deviceId);

  /// The active key epoch whose keyring this device last uploaded to the
  /// cloud, or null when it never has. Compared against the active epoch
  /// before every cycle: a rotation (or passphrase change) makes the
  /// cloud keyring stale, and a stale keyring makes a wiped device
  /// unrecoverable (§9.9 step 2, §8.6).
  Future<Result<int?, VaultFailure>> keyringCloudEpoch();

  /// `null` forgets the publication: the cloud's keyring is out of date
  /// (its recovery secret changed) and goes up again.
  Future<Result<void, VaultFailure>> setKeyringCloudEpoch(int? epoch);

  Future<Result<void, VaultFailure>> setLastAppliedSeq(
    DeviceId deviceId,
    int seq, {
    required Hlc hlc,
  });

  // ── Conflicts ──────────────────────────────────────────────────────────

  Future<Result<void, VaultFailure>> recordConflict(Conflict conflict);

  Future<Result<List<Conflict>, VaultFailure>> openConflicts();

  Future<Result<List<Conflict>, VaultFailure>> conflictsFor(
    String entityId, {
    ConflictKind? kind,
  });

  Future<Result<void, VaultFailure>> resolveConflict(
    ConflictId id, {
    required ConflictResolution resolution,
    required DateTime at,
    required DeviceId byDevice,
  });

  // ── Tombstones ─────────────────────────────────────────────────────────

  /// Records a deletion. The first one counts: another for the same entity
  /// changes nothing, so the wait before the purge never starts again.
  Future<Result<void, VaultFailure>> recordTombstone(Tombstone tombstone);

  Future<Result<Tombstone?, VaultFailure>> findTombstone(
    TombstoneEntityKind kind,
    String entityId,
  );

  /// The tombstones that are due and whose rows are still here.
  Future<Result<List<Tombstone>, VaultFailure>> expiredTombstones(DateTime now);

  /// Stage two of two-stage deletion (§6.5): hard-deletes a tombstoned
  /// entry or asset — its versions, pins, thumbnails, export history,
  /// cloud-object pointers and blob rows. Returns the blob ids whose files
  /// the caller must now drop; a file that something else here still uses
  /// is not among them.
  ///
  /// What the cloud may still hold of the item is noted first, in the same
  /// transaction ([remoteGarbage]). The tombstone itself stays, marked as
  /// purged: a peer's late op must not bring the item back.
  ///
  /// Safe to call for an entity that is already gone (returns nothing).
  /// One that is not deleted here is left alone.
  Future<Result<List<BlobId>, VaultFailure>> purgeTombstonedEntity(
    TombstoneEntityKind kind,
    String entityId, {
    required DateTime now,
  });

  // ── Deletions in the cloud (§9.8) ──────────────────────────────────────

  /// Notes that [device] has these deletions too: it made them, or it
  /// acknowledged them in its log. Idempotent.
  Future<Result<void, VaultFailure>> recordTombstoneAcks(
    DeviceId device,
    List<DeletedEntity> entities,
  );

  /// Other phones' deletions that hold on this phone and that [self] has
  /// not acknowledged in its log yet.
  Future<Result<List<DeletedEntity>, VaultFailure>> unacknowledgedTombstones(
    DeviceId self,
  );

  /// The files of purged items the cloud may still hold, each with the
  /// phones that have let go of it. A file that something here uses again
  /// is left out.
  Future<Result<List<RemoteGarbage>, VaultFailure>> remoteGarbage();

  /// Forgets a file of [remoteGarbage]: its deletion is in the queue, or
  /// the cloud never had it.
  Future<Result<void, VaultFailure>> dropRemoteGarbage(BlobId blobId);
}
