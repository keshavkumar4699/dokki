/// The merge reducer (§9.3, §9.5): replays remote ops against local state.
///
/// Determinism is the whole point: two devices that have seen the same
/// set of segments arrive at the same state. The rules:
///
/// - **Upserts** are last-writer-wins by HLC (the persistence layer
///   compares), idempotent by construction.
/// - **SetCurrent** distinguishes a fast-forward from a fork by walking
///   the incoming version's lineage: if our current pointer is an
///   ancestor of the remote version, the remote writer saw our state and
///   went ahead of it (apply, no conflict). Otherwise both devices moved
///   the pointer from the same parent in different directions — that is a
///   conflict, with a deterministic provisional winner (higher HLC) and
///   both versions pinned (§9.5). One phone's own moves are never a fork:
///   it went back to an older version, or edited one.
/// - **Tombstones** lose to a newer edit by a phone that still has the
///   item: deleting someone's unseen edit silently is worse than an
///   unexpected undelete (§9.5 `TOMBSTONE_VS_EDIT`). A phone that hears of
///   the edit first, or of both at once, judges as the one that made it.
/// - **Purged items** stay gone: an op about one does nothing.
/// - **Unknown ops** are skipped, preserved in the stored segment (§9.6).
///
/// Who has a deletion too is noted here, for §9.8: a phone that writes a
/// tombstone has let go of the item, and so has one that acknowledges it.
///
/// Replay is idempotent (P6): every rule converges to a no-op when the
/// same op arrives twice.
library;

import 'dart:collection';
import 'dart:convert';

import 'package:vault_domain/vault_domain.dart';

import 'error_boundary.dart';

/// What replay did with one batch of ops.
final class ReplayReport {
  const ReplayReport({
    required this.applied,
    required this.skipped,
    required this.conflictsRaised,
    this.evictedBlobIds = const [],
    this.deferred = const [],
  });

  final int applied;
  final int skipped;
  final int conflictsRaised;

  /// Blobs whose versions a peer evicted (§10.3 replicated retention):
  /// their local files are the engine's to drop.
  final List<BlobId> evictedBlobIds;

  /// Ops about an entry, asset or version that no op here has created yet:
  /// the log segment that does has not arrived. Nothing was done with
  /// them, so they are due again next time.
  final List<SyncOp> deferred;
}

final class MergeReducer {
  const MergeReducer({
    required this.apply,
    required this.syncState,
    required this.ids,
    required this.clock,
  });

  final SyncApplyPort apply;
  final SyncStateRepository syncState;
  final IdGenerator ids;
  final Clock clock;

  /// Replays [ops] in HLC order. Idempotent: a second pass is all no-ops.
  ///
  /// An op can stand before the one that creates what it is about: the ops
  /// of one commit share a timestamp, and the clocks of two phones differ.
  /// It waits, and follows right after that one.
  Future<Result<ReplayReport, VaultFailure>> replay(
    List<SyncOp> ops, {
    CancellationToken? cancel,
  }) => guardSync('replay', () async {
    final next = Queue.of(_inHlcOrder(ops));
    final news = _EntryNews.of(ops);
    final waiting = <String, List<SyncOp>>{};
    var applied = 0;
    var skipped = 0;
    var conflicts = 0;
    final evicted = <BlobId>[];
    while (next.isNotEmpty) {
      cancel?.throwIfCancelled();
      final op = next.removeFirst();
      if (await _awaitedBy(op) case final missing?) {
        waiting.putIfAbsent(missing, () => []).add(op);
        continue;
      }
      switch (await _applyOp(op, news, evicted)) {
        case _Outcome.applied:
          applied++;
        case _Outcome.skipped:
          skipped++;
        case _Outcome.conflict:
          applied++;
          conflicts++;
      }
      waiting.remove(_createdBy(op))?.reversed.forEach(next.addFirst);
    }
    return ReplayReport(
      applied: applied,
      skipped: skipped,
      conflictsRaised: conflicts,
      evictedBlobIds: evicted,
      deferred: [
        for (final op in waiting.values.expand((ops) => ops))
          // The version never got here, or is gone: nothing to evict.
          if (op is! EvictVersionOp) op,
      ],
    );
  });

  /// By HLC; ops that share one stay in the order they were written.
  static List<SyncOp> _inHlcOrder(List<SyncOp> ops) => [
    for (final (_, op)
        in [...ops.indexed]..sort((a, b) {
          final byHlc = a.$2.hlc.compareTo(b.$2.hlc);
          return byHlc != 0 ? byHlc : a.$1.compareTo(b.$1);
        }))
      op,
  ];

  /// The id [op] is about and this phone has never heard of, if any.
  Future<String?> _awaitedBy(SyncOp op) async => switch (op) {
    UpsertAssetOp(:final entryId) ||
    ReorderPagesOp(:final entryId) => await _unknownEntry(entryId),
    AddVersionOp() => await _unknownPart(op.assetId, op.parentVersionId),
    SetCurrentOp() => await _unknownPart(op.assetId, op.versionId),
    EvictVersionOp(:final versionId) => await _unknownVersion(versionId),
    _ => null,
  };

  Future<EntryId?> _unknownEntry(EntryId id) async =>
      unwrapSync(await apply.entryStanding(id)) == EntityStanding.unknown
      ? id
      : null;

  Future<String?> _unknownPart(AssetId assetId, VersionId? versionId) async =>
      switch (unwrapSync(await apply.assetStanding(assetId))) {
        EntityStanding.unknown => assetId,
        EntityStanding.present when versionId != null => await _unknownVersion(
          versionId,
        ),
        EntityStanding.present || EntityStanding.purged => null,
      };

  Future<VersionId?> _unknownVersion(VersionId id) async =>
      unwrapSync(await apply.versionExists(id)) ? null : id;

  String? _createdBy(SyncOp op) => switch (op) {
    UpsertEntryOp(:final id) ||
    UpsertAssetOp(:final id) ||
    AddVersionOp(:final id) => id,
    _ => null,
  };

  Future<_Outcome> _applyOp(SyncOp op, _EntryNews news, List<BlobId> evicted) =>
      switch (op) {
        UnknownSyncOp() => Future.value(_Outcome.skipped),
        UpsertEntryOp() => _upsertEntry(op),
        UpsertAssetOp() => _upsertAsset(op),
        AddVersionOp() => _addVersion(op),
        SetCurrentOp() => _setCurrent(op),
        ReorderPagesOp() => _reorderPages(op),
        EvictVersionOp() => _evictVersion(op, evicted),
        TombstoneOp() => _tombstone(op, news),
        ResolveConflictOp() => _resolveConflict(op),
        AckTombstonesOp() => _ackTombstones(op),
        DeviceJoinedOp() => _deviceJoined(op),
        UpsertFolderOp() => _upsertFolder(op),
      };

  Future<_Outcome> _upsertEntry(UpsertEntryOp op) async {
    final changed = unwrapSync(
      await apply.upsertEntryRemote(
        id: op.id,
        type: op.type,
        sealedTitle: _b64(op.sealedTitleBase64),
        sealedNote: _b64(op.sealedNoteBase64),
        sealedTags: _b64(op.sealedTagsBase64),
        createdAt: _at(op.createdAtMillis),
        deletedAt: op.deletedAtMillis == null ? null : _at(op.deletedAtMillis!),
        updatedHlc: op.hlc,
        originDevice: op.origin,
        folderId: op.folderId,
      ),
    );
    return changed ? _Outcome.applied : _Outcome.skipped;
  }

  /// A person's folder: last-writer-wins like an entry's metadata.
  Future<_Outcome> _upsertFolder(UpsertFolderOp op) async {
    final changed = unwrapSync(
      await apply.upsertFolderRemote(
        id: op.id,
        sealedName: _b64(op.sealedNameBase64),
        sealedRelation: _b64(op.sealedRelationBase64),
        sealedBirthDate: _b64(op.sealedBirthDateBase64),
        sealedPhoto: _b64(op.sealedPhotoBase64),
        createdAt: _at(op.createdAtMillis),
        deletedAt: op.deletedAtMillis == null ? null : _at(op.deletedAtMillis!),
        updatedHlc: op.hlc,
        originDevice: op.origin,
      ),
    );
    return changed ? _Outcome.applied : _Outcome.skipped;
  }

  Future<_Outcome> _upsertAsset(UpsertAssetOp op) async {
    final changed = unwrapSync(
      await apply.upsertAssetRemote(
        id: op.id,
        entryId: op.entryId,
        role: op.role,
        ordinal: op.ordinal,
        createdAt: _at(op.createdAtMillis),
        deletedAt: op.deletedAtMillis == null ? null : _at(op.deletedAtMillis!),
        updatedHlc: op.hlc,
        originDevice: op.origin,
      ),
    );
    return changed ? _Outcome.applied : _Outcome.skipped;
  }

  Future<_Outcome> _addVersion(AddVersionOp op) async {
    if (unwrapSync(await apply.versionExists(op.id))) {
      return _Outcome.skipped;
    }
    final blobId = op.blobId;
    if (await _isPurged(op.assetId)) {
      if (blobId != null) {
        unwrapSync(
          await apply.noteOrphanBlob(assetId: op.assetId, blobId: blobId),
        );
      }
      return _Outcome.skipped;
    }
    // The blob stays remote until the download pass fetches it (§9.9
    // step 7): register the REMOTE_ONLY row FIRST — the version row's
    // `blob_id` foreign key demands it exists.
    if (blobId != null && op.evictedAtMillis == null) {
      // The blob row's epoch is a foreign key into `key_epochs`: a peer
      // that rotated keys seals under an epoch this device may not hold
      // yet. Say so (the UI merges the cloud keyring) rather than fail
      // the cycle on a constraint the user cannot read.
      final epoch = op.blobKeyEpoch ?? 1;
      if (!unwrapSync(await apply.keyEpochKnown(epoch))) {
        throw SyncException(KeyEpochUnknown(epoch));
      }
      unwrapSync(
        await apply.markBlobRemoteOnly(
          blobId: blobId,
          assetId: op.assetId,
          keyEpoch: epoch,
          plaintextSize: op.meta.byteSize,
          plaintextSha256: op.meta.plaintextSha256,
          ciphertextSha256: op.blobCiphertextSha256 ?? '',
          now: clock.now(),
        ),
      );
    }
    unwrapSync(
      await apply.addVersionRemote(
        id: op.id,
        assetId: op.assetId,
        parentVersionId: op.parentVersionId,
        kind: op.kind,
        seq: op.seq,
        blobId: op.blobId,
        recipeJson: op.recipeJson,
        recipeDeterministic: op.recipeDeterministic,
        width: op.meta.width,
        height: op.meta.height,
        mime: op.meta.mime,
        plaintextSha256: op.meta.plaintextSha256,
        plaintextSize: op.meta.byteSize,
        createdAt: _at(op.createdAtMillis),
        createdHlc: op.hlc,
        originDevice: op.origin,
        evictedAt: op.evictedAtMillis == null ? null : _at(op.evictedAtMillis!),
      ),
    );
    return _Outcome.applied;
  }

  /// The §9.5 pointer arbitration, lineage-aware:
  ///
  /// - our pointer is inside the remote version's ancestry → the remote
  ///   writer saw our state: fast-forward, no conflict;
  /// - same version → agreement, no-op;
  /// - both moves by one phone → its later one counts, no conflict;
  /// - anything else → a fork: conflict row, both versions pinned,
  ///   deterministic provisional winner = higher HLC (both devices pick
  ///   the same winner with zero round trips).
  Future<_Outcome> _setCurrent(SetCurrentOp op) async {
    if (await _isPurged(op.assetId)) {
      return _Outcome.skipped;
    }
    final pointer = unwrapSync(await apply.currentPointer(op.assetId));
    if (pointer == null) {
      // A known asset's first pointer move: nothing to conflict with.
      unwrapSync(
        await apply.setCurrentRemote(
          assetId: op.assetId,
          versionId: op.versionId,
          hlc: op.hlc,
        ),
      );
      return _Outcome.applied;
    }
    if (pointer.versionId == op.versionId) {
      return _Outcome.skipped;
    }
    if (op.hlc.isBySameDeviceAs(pointer.hlc)) {
      if (!op.hlc.isAfter(pointer.hlc)) {
        return _Outcome.skipped;
      }
      unwrapSync(
        await apply.setCurrentRemote(
          assetId: op.assetId,
          versionId: op.versionId,
          hlc: op.hlc,
        ),
      );
      return _Outcome.applied;
    }
    // The remote version is an ancestor of where we already are: a stale
    // echo of a state this device moved past (its own edit built on the
    // remote's). Not a fork — nothing to raise.
    final ours = unwrapSync(await apply.versionLineage(pointer.versionId));
    if (ours.contains(op.versionId)) {
      return _Outcome.skipped;
    }
    final lineage = unwrapSync(await apply.versionLineage(op.versionId));
    final fastForward = lineage.contains(pointer.versionId);
    if (fastForward && op.hlc.isAfter(pointer.hlc)) {
      unwrapSync(
        await apply.setCurrentRemote(
          assetId: op.assetId,
          versionId: op.versionId,
          hlc: op.hlc,
        ),
      );
      return _Outcome.applied;
    }
    if (fastForward) {
      // Our pointer is inside the remote ancestry AND newer in total
      // order: a stale echo of a state we already passed.
      return _Outcome.skipped;
    }
    // A fork. The deterministic winner is the higher HLC; BOTH versions
    // are pinned so eviction cannot eat a side of the conflict.
    final remoteWins = op.hlc.isAfter(pointer.hlc);
    unwrapSync(
      await _recordConflict(
        kind: ConflictKind.assetCurrent,
        entityId: op.assetId,
        localStateJson: jsonEncode({
          'versionId': pointer.versionId,
          'hlc': pointer.hlc.toSortableString(),
        }),
        remoteStateJson: jsonEncode({
          'versionId': op.versionId,
          'hlc': op.hlc.toSortableString(),
        }),
        remoteWins: remoteWins,
        detectedHlc: op.hlc,
      ),
    );
    unwrapSync(
      await apply.pinVersion(
        versionId: pointer.versionId,
        reason: 'CONFLICT',
        refId: op.assetId,
      ),
    );
    unwrapSync(
      await apply.pinVersion(
        versionId: op.versionId,
        reason: 'CONFLICT',
        refId: op.assetId,
      ),
    );
    if (remoteWins) {
      unwrapSync(
        await apply.setCurrentRemote(
          assetId: op.assetId,
          versionId: op.versionId,
          hlc: op.hlc,
        ),
      );
    }
    return _Outcome.conflict;
  }

  Future<_Outcome> _reorderPages(ReorderPagesOp op) async {
    final entryHlc = unwrapSync(await apply.entryHlc(op.entryId));
    if (entryHlc == null || !op.hlc.isAfter(entryHlc)) {
      return _Outcome.skipped; // purged here, or stale
    }
    unwrapSync(
      await apply.reorderPagesRemote(
        entryId: op.entryId,
        order: op.assetIds,
        hlc: op.hlc,
      ),
    );
    return _Outcome.applied;
  }

  Future<_Outcome> _evictVersion(
    EvictVersionOp op,
    List<BlobId> evicted,
  ) async {
    if (!unwrapSync(await apply.versionExists(op.versionId))) {
      return _Outcome.skipped;
    }
    final blobId = unwrapSync(
      await apply.evictVersionRemote(op.versionId, evictedAt: clock.now()),
    );
    if (blobId == null) {
      return _Outcome.skipped;
    }
    evicted.add(blobId);
    return _Outcome.applied;
  }

  /// `TOMBSTONE_VS_EDIT` (§9.5): an edit the tombstone could not have
  /// seen wins; the delete becomes a conflict instead of a silent
  /// deletion. Otherwise the tombstone applies (stage one, §6.5).
  Future<_Outcome> _tombstone(TombstoneOp op, _EntryNews news) async {
    // Whatever becomes of the item here: the phone that wrote this has let
    // go of it.
    unwrapSync(
      await syncState.recordTombstoneAcks(op.origin, [
        (kind: op.entityKind, id: op.entityId),
      ]),
    );
    final known = unwrapSync(
      await syncState.findTombstone(op.entityKind, op.entityId),
    );
    if (known != null) {
      return _Outcome.skipped; // deleted here already
    }
    if (op.entityKind == TombstoneEntityKind.entry) {
      final edited = news.newestEdit(
        op.entityId,
        after: op.hlc,
        here: unwrapSync(await apply.entryEdits(op.entityId)),
      );
      if (edited != null) {
        unwrapSync(
          await _recordConflict(
            kind: ConflictKind.tombstoneVsEdit,
            entityId: op.entityId,
            localStateJson: jsonEncode({
              'editedHlc': edited.toSortableString(),
            }),
            remoteStateJson: jsonEncode({
              'tombstoneHlc': op.hlc.toSortableString(),
            }),
            remoteWins: false,
            detectedHlc: op.hlc,
          ),
        );
        return _Outcome.conflict;
      }
    }
    unwrapSync(
      await apply.applyTombstoneRemote(
        entityKind: op.entityKind,
        entityId: op.entityId,
        deletedHlc: op.hlc,
        originDevice: op.origin,
        purgeAfter: _defaultPurgeAfter(),
      ),
    );
    return _Outcome.applied;
  }

  Future<_Outcome> _ackTombstones(AckTombstonesOp op) async {
    unwrapSync(await syncState.recordTombstoneAcks(op.origin, op.entities));
    return _Outcome.applied;
  }

  Future<bool> _isPurged(AssetId id) async =>
      unwrapSync(await apply.assetStanding(id)) == EntityStanding.purged;

  Future<_Outcome> _resolveConflict(ResolveConflictOp op) async {
    unwrapSync(
      await syncState.resolveConflict(
        op.conflictId,
        resolution: op.resolution,
        at: clock.now(),
        byDevice: op.origin,
      ),
    );
    return _Outcome.applied;
  }

  Future<_Outcome> _deviceJoined(DeviceJoinedOp op) async {
    unwrapSync(
      await syncState.upsertPeerDevice(
        id: op.deviceId,
        label: op.label,
        now: clock.now(),
      ),
    );
    return _Outcome.applied;
  }

  /// Conflict ids are deterministic (`<kind>:<entityId>`), so replaying
  /// the same fork twice cannot mint a second row (P6), and both devices
  /// name the same conflict.
  Future<Result<void, VaultFailure>> _recordConflict({
    required ConflictKind kind,
    required String entityId,
    required String localStateJson,
    required String remoteStateJson,
    required bool remoteWins,
    required Hlc detectedHlc,
  }) => syncState.recordConflict(
    Conflict(
      id: '${kind.dbValue}:$entityId',
      kind: kind,
      entityId: entityId,
      localStateJson: localStateJson,
      remoteStateJson: remoteStateJson,
      provisionalWinner: remoteWins
          ? ConflictWinner.remote
          : ConflictWinner.local,
      detectedAt: clock.now(),
      detectedHlc: detectedHlc,
    ),
  );

  DateTime _defaultPurgeAfter() => clock.now().add(tombstoneTtl);

  DateTime _at(int millis) =>
      DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);

  List<int>? _b64(String? value) => value == null ? null : base64Decode(value);
}

enum _Outcome { applied, skipped, conflict }

/// What one batch of ops says about the entries in it, wherever in the
/// batch it stands: when they were edited, and which phones let go of them.
final class _EntryNews {
  _EntryNews.of(List<SyncOp> ops) {
    final entryOf = {
      for (final op in ops)
        if (op is UpsertAssetOp) op.id: op.entryId,
    };
    // A page that is not new in this batch is noted under its own id.
    String ownerOf(AssetId page) => entryOf[page] ?? page;
    for (final op in ops) {
      // The same changes count that mark the entry as edited on the phone
      // that makes them.
      final edited = switch (op) {
        UpsertEntryOp(:final id, deletedAtMillis: null) => id,
        UpsertAssetOp(:final entryId) ||
        ReorderPagesOp(:final entryId) => entryId,
        AddVersionOp(:final assetId) ||
        SetCurrentOp(:final assetId) => ownerOf(assetId),
        TombstoneOp(entityKind: TombstoneEntityKind.asset, :final entityId) =>
          ownerOf(entityId),
        _ => null,
      };
      if (edited != null) {
        (_edits[edited] ??= []).add(op.hlc);
      }
      final letGo = switch (op) {
        TombstoneOp(entityKind: TombstoneEntityKind.entry, :final entityId) => [
          entityId,
        ],
        AckTombstonesOp(:final entities) => [
          for (final entity in entities)
            if (entity.kind == TombstoneEntityKind.entry) entity.id,
        ],
        _ => const <EntryId>[],
      };
      for (final id in letGo) {
        (_letGoBy[id] ??= {}).add(shortDeviceId(op.origin));
      }
    }
  }

  /// By entry, or by page (see `ownerOf`).
  final _edits = <String, List<Hlc>>{};
  final _letGoBy = <EntryId, Set<String>>{};

  /// The newest edit of [id] since a deletion at [after] by a phone that
  /// has not let go of the entry; [here] is what this phone noted before.
  Hlc? newestEdit(EntryId id, {required Hlc after, required EntryEdits here}) {
    final letGo = {shortDeviceId(after.deviceId), ...?_letGoBy[id]};
    Hlc? newest;
    for (final edit in [
      ...here.stamps,
      for (final owner in [id, ...here.assets]) ...?_edits[owner],
    ]) {
      if (edit.isAfter(newest ?? after) &&
          !letGo.contains(shortDeviceId(edit.deviceId))) {
        newest = edit;
      }
    }
    return newest;
  }
}
