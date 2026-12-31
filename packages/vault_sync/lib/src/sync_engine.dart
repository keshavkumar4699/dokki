/// `SyncEngine`: one full sync cycle (§9.3–§9.8).
///
/// ```
/// say that this phone exists (once) → seal due local segment
///   → drain uploads → list remote segments → fetch + register new ones
///   → replay all of them together → mark applied
///   → queue what is missing here, and what no phone needs in the cloud
///   → acknowledge the other phones' deletions → drain again
/// ```
///
/// The engine moves ciphertext exclusively: it never needs the master
/// key, which is why the whole cycle can run in a background WorkManager
/// job without the user present (§7.2, §9.7).
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:vault_crypto/vault_crypto.dart' show EnvelopeHeader;
import 'package:vault_domain/vault_domain.dart';

import 'error_boundary.dart';
import 'merge_reducer.dart';
import 'op_codec.dart';
import 'segment_sealer.dart';
import 'sync_executor.dart';

/// The outcome of one cycle, for status surfaces.
final class SyncCycleReport {
  const SyncCycleReport({
    required this.sealedSegment,
    required this.uploads,
    required this.paused,
    this.downloads = 0,
    this.remoteDeletions = 0,
    this.segmentsApplied = 0,
    this.conflictsRaised = 0,
    this.more = false,
  });

  final bool sealedSegment;
  final int uploads;
  final int downloads;

  /// Files of deleted items that went from the cloud (§9.8).
  final int remoteDeletions;
  final int segmentsApplied;
  final int conflictsRaised;
  final bool paused;

  /// Files are still waiting: one cycle moves only so many.
  final bool more;
}

final class SyncEngine {
  const SyncEngine({
    required this.deviceId,
    required this.syncState,
    required this.apply,
    required this.blobStore,
    required this.cloud,
    required this.crypto,
    required this.ids,
    required this.clock,
    required this.random,
    required this.nextHlc,
    this.retry = const RetryPolicy(),
  });

  final DeviceId deviceId;
  final SyncStateRepository syncState;
  final SyncApplyPort apply;
  final BlobStore blobStore;
  final CloudProvider cloud;
  final CryptoEngine crypto;
  final IdGenerator ids;
  final Clock clock;
  final RandomSource random;

  /// The vault's own clock, for the ops the engine writes itself.
  final Hlc Function() nextHlc;
  final RetryPolicy retry;

  /// The remote layout is FLAT inside `appDataFolder` (§9.2 names are
  /// opaque; folders would add nothing but query cost). Segments are
  /// `l_<dev>_<seq>.bin`, blobs `b_<uuid>.bin`; the format version lives
  /// in the sealed payload header, not in names.
  static const _logsPrefix = 'l_';

  /// Runs one full cycle. A rate-limit or auth failure ends the cycle
  /// early but is not an error of the cycle itself — the queue just
  /// resumes on the next kick.
  Future<Result<SyncCycleReport, VaultFailure>> syncNow({
    CancellationToken? cancel,
    bool sealNow = false,
  }) => guardSync('syncNow', () async {
    final sealer = SegmentSealer(
      syncState: syncState,
      blobStore: blobStore,
      clock: clock,
    );
    final executor = SyncExecutor(
      syncState: syncState,
      cloud: cloud,
      blobStore: blobStore,
      retry: retry,
      clock: clock,
      random: random,
    );

    final isNew = await _introduceSelf();
    final sealed =
        unwrapSync(await sealer.sealIfDue(deviceId, force: sealNow || isNew)) !=
        null;
    final up = unwrapSync(await executor.drain(cancel: cancel));
    if (up.paused) {
      return SyncCycleReport(
        sealedSegment: sealed,
        uploads: up.done[SyncQueueOpType.uploadBlob] ?? 0,
        paused: true,
      );
    }

    final listed = unwrapSync(await cloud.list(namePrefix: _logsPrefix));
    final log = await _catchUp(listed, cancel);
    unwrapSync(await syncState.reconcileTransfers(now: clock.now()));
    if (log.failure == null) {
      await _queueRemoteDeletions({for (final object in listed) object.name});
    }
    await _acknowledgeDeletions(sealer);
    final rest = unwrapSync(await executor.drain(cancel: cancel));

    unwrapSync(
      await syncState.updateDeviceCursor(
        id: deviceId,
        lastSeenHlc: null,
        lastSyncedAt: clock.now(),
      ),
    );
    // Whatever could be applied was; a segment that could not be fetched
    // or read still makes this an unfinished cycle, and the status surface
    // must say so rather than "up to date".
    if (log.failure case final failure?) {
      throw SyncException(failure);
    }
    int moved(SyncQueueOpType type) =>
        (up.done[type] ?? 0) + (rest.done[type] ?? 0);
    return SyncCycleReport(
      sealedSegment: sealed,
      uploads: moved(SyncQueueOpType.uploadBlob),
      downloads: moved(SyncQueueOpType.downloadBlob),
      remoteDeletions: moved(SyncQueueOpType.deleteRemote),
      segmentsApplied: log.segmentsApplied,
      conflictsRaised: log.conflictsRaised,
      paused: rest.paused,
      more: rest.more,
    );
  });

  // ── This phone's own log ───────────────────────────────────────────────

  /// A phone that has written nothing yet says that it exists, before it
  /// reads anything (§9.9 step 5). From then on no other phone deletes a
  /// file from the cloud without having heard from this one (§9.8).
  Future<bool> _introduceSelf() async {
    final open = unwrapSync(await syncState.openSegment(deviceId));
    final sealed = unwrapSync(await syncState.sealedSegments());
    if (open != null || sealed.any((s) => s.deviceId == deviceId)) {
      return false;
    }
    final devices = unwrapSync(await syncState.listDevices());
    final self = devices.where((d) => d.id == deviceId).firstOrNull;
    unwrapSync(
      await syncState.appendLogOp(
        DeviceJoinedOp(
          hlc: nextHlc(),
          origin: deviceId,
          deviceId: deviceId,
          label: self?.label ?? '',
        ),
        now: clock.now(),
      ),
    );
    return true;
  }

  /// Tells the other phones which of their deletions hold here as well.
  /// Until they know, they keep the files in the cloud (§9.8).
  Future<void> _acknowledgeDeletions(SegmentSealer sealer) async {
    final entities = unwrapSync(
      await syncState.unacknowledgedTombstones(deviceId),
    );
    if (entities.isEmpty) {
      return;
    }
    unwrapSync(
      await syncState.appendLogOp(
        AckTombstonesOp(hlc: nextHlc(), origin: deviceId, entities: entities),
        now: clock.now(),
      ),
    );
    unwrapSync(await syncState.recordTombstoneAcks(deviceId, entities));
    unwrapSync(await sealer.sealIfDue(deviceId, force: true));
  }

  // ── The other phones' logs ─────────────────────────────────────────────

  /// Brings in the [listed] segments this phone does not hold yet and
  /// replays them together with the ones an earlier cycle left behind.
  ///
  /// Together, not one after the other: a phone's log refers to what other
  /// phones wrote. What still builds on a segment that is not here stays
  /// unapplied, and one that cannot be fetched or read holds up no other.
  Future<_CatchUp> _catchUp(
    List<RemoteObject> listed,
    CancellationToken? cancel,
  ) async {
    final remotes = {for (final object in listed) object.name: object};
    final held = {
      for (final segment in unwrapSync(await syncState.sealedSegments()))
        segment.remoteName: segment,
    };
    final due = <String>{
      for (final segment in held.values)
        if (segment.appliedAt == null) segment.remoteName,
      for (final name in remotes.keys)
        if (!held.containsKey(name)) name,
    }.toList()..sort(); // by phone, then in the order it wrote them

    VaultFailure? failure;
    final opened = <_OpenedSegment>[];
    for (final name in due) {
      cancel?.throwIfCancelled();
      final known = held[name];
      if (known?.deviceId == deviceId) {
        // Written here: what it says is this phone's own state already.
        unwrapSync(
          await syncState.markSegmentApplied(known!, now: clock.now()),
        );
        continue;
      }
      final parsed = _parseSegmentName(name);
      if (parsed == null || parsed.deviceShort == shortDeviceId(deviceId)) {
        continue;
      }
      final read = await _openSegment(
        name,
        blobId: 'seg-${parsed.deviceShort}-${parsed.seq}',
        known: known,
        remote: remotes[name],
        cancel: cancel,
      );
      read.fold(opened.add, (f) {
        // Missing keys can be fetched (`SyncController.repair`): that one
        // must not hide behind another.
        if (failure == null || f is KeyEpochUnknown) {
          failure = f;
        }
      });
    }

    final reducer = MergeReducer(
      apply: apply,
      syncState: syncState,
      ids: ids,
      clock: clock,
    );
    final report = unwrapSync(
      await reducer.replay([
        for (final segment in opened) ...segment.ops,
      ], cancel: cancel),
    );
    // A peer evicted these versions' binaries (§10.3 replicated
    // retention): the rows are marked, the files go.
    for (final blobId in report.evictedBlobIds) {
      await blobStore.purge(blobId);
    }
    final deferred = Set<SyncOp>.identity()..addAll(report.deferred);
    var applied = 0;
    for (final (:record, :ops) in opened) {
      if (ops.any(deferred.contains)) {
        continue;
      }
      unwrapSync(await syncState.markSegmentApplied(record, now: clock.now()));
      final cursor = unwrapSync(
        await syncState.lastAppliedSeq(record.deviceId),
      );
      if (record.seq > cursor) {
        unwrapSync(
          await syncState.setLastAppliedSeq(
            record.deviceId,
            record.seq,
            hlc: ops.isEmpty ? Hlc(0, 0, record.deviceId) : ops.last.hlc,
          ),
        );
      }
      applied++;
    }
    return _CatchUp(
      segmentsApplied: applied,
      conflictsRaised: report.conflictsRaised,
      failure: failure,
    );
  }

  /// Fetches a segment, unless its file is here, and opens it. One that is
  /// new is registered. A file that does not open is dropped, so the next
  /// cycle fetches it again.
  Future<Result<_OpenedSegment, VaultFailure>> _openSegment(
    String name, {
    required BlobId blobId,
    required LogSegmentRecord? known,
    required RemoteObject? remote,
    required CancellationToken? cancel,
  }) async {
    final result = await guardSync('openSegment', () async {
      ({int ciphertextSize, String ciphertextSha256})? fetched;
      if (known == null || !unwrapSync(await blobStore.exists(blobId))) {
        final remoteId = remote?.remoteId;
        if (remoteId == null) {
          throw SyncException(RemoteObjectMissing(name));
        }
        // No hash check here: the provider's checksum is advisory (§9.2);
        // the authoritative integrity check is the envelope's AEAD
        // verification below (T12).
        fetched = unwrapSync(
          await blobStore.writeSealed(
            blobId,
            unwrapSync(await cloud.get(remoteId)),
            storageClass: StorageClass.syncLog,
            expectedCiphertextSha256: '',
            cancel: cancel,
          ),
        );
      }
      final sealed = await _sealedBytes(blobId);
      final header = EnvelopeHeader.parse(sealed);
      // Keys were rotated on another phone. Say so (its keyring is in the
      // same cloud) rather than fail on a file this phone cannot open.
      if (!unwrapSync(await apply.keyEpochKnown(header.keyEpoch))) {
        throw SyncException(KeyEpochUnknown(header.keyEpoch));
      }
      final plaintext = unwrapSync(
        await crypto.openSmall(
          sealed,
          expectedPurpose: EnvelopePurpose.logSegment,
        ),
      );
      final payload = decodeSegmentPayload(utf8.decode(plaintext));
      if (segmentRemoteName(payload.deviceId, payload.seq) != name) {
        throw SyncException(RemoteObjectTampered(name));
      }
      if (known != null) {
        return (record: known, ops: payload.ops);
      }
      final record = LogSegmentRecord(
        deviceId: payload.deviceId,
        seq: payload.seq,
        remoteName: name,
        remoteId: remote?.remoteId,
        blobId: blobId,
        opCount: payload.ops.length,
        hlcLow: payload.ops.firstOrNull?.hlc.toSortableString(),
        hlcHigh: payload.ops.lastOrNull?.hlc.toSortableString(),
        sealedAt: remote?.modifiedAt,
        uploadedAt: remote?.modifiedAt,
      );
      unwrapSync(
        await syncState.registerRemoteSegment(
          record,
          file: (
            keyEpoch: header.keyEpoch,
            wrappedDek: header.wrappedDek,
            plaintextSize: plaintext.length,
            ciphertextSize: fetched!.ciphertextSize,
            ciphertextSha256: fetched.ciphertextSha256,
          ),
          now: clock.now(),
        ),
      );
      return (record: record, ops: payload.ops);
    });
    if (result.errOrNull case DecryptionFailed() || RemoteObjectTampered()) {
      await blobStore.purge(blobId);
    }
    return result;
  }

  Future<Uint8List> _sealedBytes(BlobId blobId) async {
    final handle = unwrapSync(await blobStore.openRead(blobId));
    final bytes = BytesBuilder(copy: false);
    await blobStore.ciphertextStream(handle)!.forEach(bytes.add);
    return bytes.takeBytes();
  }

  // ── Deletions in the cloud ─────────────────────────────────────────────

  /// Queues the deletion of the files no phone needs any more (§9.8).
  /// [SharedLogView] says which those are, from logs that this very cycle
  /// read to the end: this must not run after one that failed.
  Future<void> _queueRemoteDeletions(Set<String> listedSegmentNames) async {
    final garbage = unwrapSync(await syncState.remoteGarbage());
    if (garbage.isEmpty) {
      return;
    }
    final unsent = unwrapSync(await syncState.openSegmentOps(deviceId));
    final view = SharedLogView(
      self: deviceId,
      devices: unwrapSync(await syncState.listDevices()),
      segments: unwrapSync(await syncState.sealedSegments()),
      listedSegmentNames: listedSegmentNames,
      unsentDeletions: {
        for (final op in unsent)
          if (op is TombstoneOp) (kind: op.entityKind, id: op.entityId),
      },
    );
    final released = garbage.where(view.mayDelete).toList();
    if (released.isEmpty) {
      return;
    }
    // By name as well as by id: another phone may have uploaded the file,
    // and two that did so at once left it there twice.
    final listed = await cloud.list();
    if (listed.isErr) {
      return; // the next cycle asks again
    }
    final idsByName = <String, List<String>>{};
    for (final object in listed.okOrNull!) {
      idsByName.putIfAbsent(object.name, () => []).add(object.remoteId);
    }
    for (final file in released) {
      final remoteIds = {
        ?file.remoteId,
        ...?idsByName[blobRemoteName(file.blobId)],
      };
      for (final remoteId in remoteIds) {
        unwrapSync(
          await syncState.enqueueDeleteRemote(
            remoteId: remoteId,
            idempotencyKey: 'delete:$remoteId',
            now: clock.now(),
          ),
        );
      }
      unwrapSync(await syncState.dropRemoteGarbage(file.blobId));
    }
  }

  /// `l_<devShort>_<seq7>.bin` → (deviceShort, seq) (§9.2 opaque names).
  /// Device ids are UUIDs — the short form keeps hyphens.
  ({String deviceShort, int seq})? _parseSegmentName(String name) {
    final match = RegExp(r'^l_([A-Za-z0-9-]+)_(\d+)\.bin$').firstMatch(name);
    if (match == null) {
      return null;
    }
    return (deviceShort: match[1]!, seq: int.tryParse(match[2]!) ?? 0);
  }
}

typedef _OpenedSegment = ({LogSegmentRecord record, List<SyncOp> ops});

/// What the fetch+replay phase did.
final class _CatchUp {
  const _CatchUp({
    required this.segmentsApplied,
    required this.conflictsRaised,
    required this.failure,
  });

  final int segmentsApplied;
  final int conflictsRaised;

  /// What kept a segment from being fetched or read, if anything: reported
  /// as the cycle's outcome once everything that could be applied was.
  final VaultFailure? failure;
}

/// Adapts the engine to the domain's `SyncRunner` port, so the
/// application layer can drive cycles without importing this package
/// (§3).
final class SyncEngineRunner implements SyncRunner {
  const SyncEngineRunner(this._engine);

  final SyncEngine _engine;

  @override
  Future<Result<SyncCycleOutcome, VaultFailure>> syncNow({
    CancellationToken? cancel,
    bool sealNow = false,
  }) => _engine
      .syncNow(cancel: cancel, sealNow: sealNow)
      .map(
        (report) => report.paused
            ? SyncCycleOutcome.paused
            : report.more
            ? SyncCycleOutcome.more
            : SyncCycleOutcome.done,
      );
}
