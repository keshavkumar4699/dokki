/// `SyncApplyPort` implementation over Drift: the write surface the merge
/// reducer replays remote ops against (§9.5).
///
/// Every method is idempotent — replaying the same op twice is a no-op
/// (P6). LWW decisions compare the stored `updated_hlc` against the op's
/// HLC inside one transaction, so a replay racing a local edit cannot
/// interleave.
///
/// What a deletion took stays gone, whatever order the ops arrive in: an
/// item whose tombstone is here first is inserted as deleted, and one that
/// is already purged is not inserted at all. And no peer op may trip one
/// of this database's own rules (I3, I6): that would fail the same cycle
/// again and again, so each such case has an answer here.
library;

import 'package:convert/convert.dart' show hex;
import 'package:drift/drift.dart';
import 'package:vault_domain/vault_domain.dart';

import '../daos/entries_dao.dart';
import '../daos/sync_dao.dart';
import '../daos/versions_dao.dart';
import '../database/app_database.dart';
import '../error_boundary.dart';
import 'sealed_file_path.dart';

/// Two-pass reorder parking offset, matching `EntryRepositoryImpl` (kept
/// identical so a local reorder and a replayed one interleave safely).
const _reorderParkingOffset = 1 << 20;

final class SyncApplyRepositoryImpl implements SyncApplyPort {
  SyncApplyRepositoryImpl(this._db);

  final AppDatabase _db;

  EntriesDao get _entries => _db.entriesDao;
  VersionsDao get _versions => _db.versionsDao;
  SyncDao get _sync => _db.syncDao;

  // ── Reads ────────────────────────────────────────────────────────────

  @override
  Future<Result<Hlc?, VaultFailure>> entryHlc(EntryId id) =>
      guardDb('entryHlc', () async {
        final row = await _entries.entryById(id);
        return row == null ? null : Hlc.parse(row.updatedHlc);
      });

  @override
  Future<Result<EntryEdits, VaultFailure>> entryEdits(EntryId id) => guardDb(
    'entryEdits',
    () async => (
      assets: {
        for (final asset in await _entries.assetsForEntry(
          id,
          includeDeleted: true,
        ))
          asset.id,
      },
      stamps: [for (final hlc in await _entries.editStamps(id)) Hlc.parse(hlc)],
    ),
  );

  @override
  Future<Result<PointerState?, VaultFailure>> currentPointer(AssetId id) =>
      guardDb('currentPointer', () async {
        final row = await _entries.assetById(id);
        final versionId = row?.currentVersionId;
        if (row == null || versionId == null) {
          return null;
        }
        return PointerState(
          versionId: versionId,
          hlc: Hlc.parse(row.updatedHlc),
        );
      });

  @override
  Future<Result<bool, VaultFailure>> versionExists(VersionId id) => guardDb(
    'versionExists',
    () async => await _versions.versionById(id) != null,
  );

  @override
  Future<Result<List<VersionId>, VaultFailure>> versionLineage(VersionId id) =>
      guardDb('versionLineage', () async {
        final lineage = <VersionId>[];
        var current = id;
        for (var hops = 0; hops < 64; hops++) {
          final row = await _versions.versionById(current);
          if (row == null) {
            break;
          }
          lineage.add(row.id);
          final parent = row.parentVersionId;
          if (parent == null) {
            break;
          }
          current = parent;
        }
        return lineage;
      });

  @override
  Future<Result<EntityStanding, VaultFailure>> entryStanding(EntryId id) =>
      guardDb('entryStanding', () => _entryStanding(id));

  @override
  Future<Result<EntityStanding, VaultFailure>> assetStanding(AssetId id) =>
      guardDb('assetStanding', () => _assetStanding(id));

  Future<EntityStanding> _entryStanding(EntryId id) async {
    if (await _entries.entryById(id) != null) {
      return EntityStanding.present;
    }
    final tombstone = await _tombstoneOf(TombstoneEntityKind.entry, id);
    return tombstone?.purgedAt == null
        ? EntityStanding.unknown
        : EntityStanding.purged;
  }

  Future<EntityStanding> _assetStanding(AssetId id) async {
    if (await _entries.assetById(id) != null) {
      return EntityStanding.present;
    }
    if (await _sync.purgedAssetRow(id) != null) {
      return EntityStanding.purged;
    }
    final tombstone = await _tombstoneOf(TombstoneEntityKind.asset, id);
    return tombstone?.purgedAt == null
        ? EntityStanding.unknown
        : EntityStanding.purged;
  }

  Future<TombstoneData?> _tombstoneOf(TombstoneEntityKind kind, String id) =>
      _sync.tombstoneRow(kind.dbValue, id);

  /// When an entity whose tombstone is already here was deleted.
  DateTime? _deletedAtOf(TombstoneData? tombstone) =>
      tombstone == null ? null : Hlc.parse(tombstone.deletedHlc).toDateTime();

  // ── Application ──────────────────────────────────────────────────────

  @override
  Future<Result<bool, VaultFailure>> upsertEntryRemote({
    required EntryId id,
    required String type,
    required List<int>? sealedTitle,
    required List<int>? sealedNote,
    required List<int>? sealedTags,
    required DateTime createdAt,
    required DateTime? deletedAt,
    required Hlc updatedHlc,
    required DeviceId originDevice,
    String? folderId,
  }) => guardDb(
    'upsertEntryRemote',
    () => _db.transaction(() async {
      final existing = await _entries.entryById(id);
      if (existing == null) {
        final tombstone = await _tombstoneOf(TombstoneEntityKind.entry, id);
        if (tombstone?.purgedAt != null) {
          return false; // gone for good
        }
        await _entries.insertEntry(
          VaultEntriesCompanion.insert(
            id: id,
            type: type,
            titleEnc: Value(_blobOrNull(sealedTitle)),
            noteEnc: Value(_blobOrNull(sealedNote)),
            tagsEnc: Value(_blobOrNull(sealedTags)),
            createdAt: createdAt,
            updatedAt: createdAt,
            updatedHlc: updatedHlc.toSortableString(),
            originDevice: originDevice,
            deletedAt: Value(deletedAt ?? _deletedAtOf(tombstone)),
            folderId: Value(
              folderId == null || folderId.isEmpty ? null : folderId,
            ),
          ),
        );
        return true;
      }
      final localHlc = Hlc.parse(existing.updatedHlc);
      if (!updatedHlc.isAfter(localHlc)) {
        return false; // stale or replayed (P6)
      }
      await _entries.updateEntryRow(
        id,
        VaultEntriesCompanion(
          titleEnc: sealedTitle == null
              ? const Value.absent()
              : Value(_blobOrNull(sealedTitle)),
          noteEnc: sealedNote == null
              ? const Value.absent()
              : Value(_blobOrNull(sealedNote)),
          tagsEnc: sealedTags == null
              ? const Value.absent()
              : Value(_blobOrNull(sealedTags)),
          folderId: folderId == null
              ? const Value.absent()
              : Value(folderId.isEmpty ? null : folderId),
          updatedAt: Value(createdAt),
          updatedHlc: Value(updatedHlc.toSortableString()),
          // An upsert without an explicit tombstone must NOT resurrect a
          // locally deleted entry (deletion flows through TombstoneOp).
          deletedAt: deletedAt == null
              ? const Value.absent()
              : Value(deletedAt),
        ),
      );
      return true;
    }),
  );

  @override
  Future<Result<bool, VaultFailure>> upsertFolderRemote({
    required FolderId id,
    required List<int>? sealedName,
    required List<int>? sealedRelation,
    required List<int>? sealedBirthDate,
    required List<int>? sealedPhoto,
    required DateTime createdAt,
    required DateTime? deletedAt,
    required Hlc updatedHlc,
    required DeviceId originDevice,
  }) => guardDb(
    'upsertFolderRemote',
    () => _db.transaction(() async {
      final existing = await (_db.select(
        _db.folders,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing == null) {
        await _db
            .into(_db.folders)
            .insert(
              FoldersCompanion.insert(
                id: id,
                nameEnc: Value(_blobOrNull(sealedName)),
                relationEnc: Value(_blobOrNull(sealedRelation)),
                birthDateEnc: Value(_blobOrNull(sealedBirthDate)),
                photoEnc: Value(_blobOrNull(sealedPhoto)),
                createdAt: createdAt,
                updatedAt: createdAt,
                updatedHlc: updatedHlc.toSortableString(),
                originDevice: originDevice,
                deletedAt: Value(deletedAt),
              ),
            );
        return true;
      }
      if (!updatedHlc.isAfter(Hlc.parse(existing.updatedHlc))) {
        return false; // stale or replayed (P6)
      }
      Value<Uint8List?> field(List<int>? sealed) =>
          sealed == null ? const Value.absent() : Value(_blobOrNull(sealed));
      await (_db.update(_db.folders)..where((t) => t.id.equals(id))).write(
        FoldersCompanion(
          nameEnc: field(sealedName),
          relationEnc: field(sealedRelation),
          birthDateEnc: field(sealedBirthDate),
          photoEnc: field(sealedPhoto),
          updatedAt: Value(createdAt),
          updatedHlc: Value(updatedHlc.toSortableString()),
          // Like entries: an update never resurrects a deleted folder.
          deletedAt: deletedAt == null
              ? const Value.absent()
              : Value(deletedAt),
        ),
      );
      return true;
    }),
  );

  @override
  Future<Result<bool, VaultFailure>> upsertAssetRemote({
    required AssetId id,
    required EntryId entryId,
    required String role,
    required int ordinal,
    required DateTime createdAt,
    required DateTime? deletedAt,
    required Hlc updatedHlc,
    required DeviceId originDevice,
  }) => guardDb(
    'upsertAssetRemote',
    () => _db.transaction(() async {
      final existing = await _entries.assetById(id);
      if (existing == null) {
        if (await _assetStanding(id) == EntityStanding.purged) {
          return false;
        }
        if (await _entryStanding(entryId) == EntityStanding.purged) {
          // Added by a phone that had not heard of the deletion yet. The
          // page is gone with its document, and so is what follows for it.
          await _sync.insertPurgedAsset(id, entryId);
          return false;
        }
        final gone =
            deletedAt ??
            _deletedAtOf(await _tombstoneOf(TombstoneEntityKind.asset, id));
        final slot = gone != null
            ? (ordinal: ordinal, deletedAt: gone)
            : await _slotFor(entryId, role, ordinal, id, createdAt);
        await _entries.insertAsset(
          AssetsCompanion.insert(
            id: id,
            entryId: entryId,
            role: role,
            ordinal: Value(slot.ordinal),
            createdAt: createdAt,
            updatedAt: createdAt,
            updatedHlc: updatedHlc.toSortableString(),
            originDevice: originDevice,
            deletedAt: Value(slot.deletedAt),
          ),
        );
        return true;
      }
      final localHlc = Hlc.parse(existing.updatedHlc);
      if (!updatedHlc.isAfter(localHlc)) {
        return false;
      }
      await _entries.updateAsset(
        id,
        AssetsCompanion(
          updatedAt: Value(createdAt),
          updatedHlc: Value(updatedHlc.toSortableString()),
          deletedAt: deletedAt == null
              ? const Value.absent()
              : Value(deletedAt),
        ),
      );
      return true;
    }),
  );

  /// Where a peer's new asset goes when this phone filled the same slot
  /// itself (I6). A page moves to the end. Of two front or back sides only
  /// one can show: the newer one, on every phone alike; the other keeps
  /// its rows and files.
  Future<({int ordinal, DateTime? deletedAt})> _slotFor(
    EntryId entryId,
    String role,
    int ordinal,
    AssetId id,
    DateTime createdAt,
  ) async {
    final rivals = [
      for (final asset in await _entries.assetsForEntry(entryId))
        if (asset.role == role) asset,
    ];
    if (role == AssetRole.page.dbValue) {
      final taken = {for (final asset in rivals) asset.ordinal};
      return (
        ordinal: taken.contains(ordinal)
            ? taken.reduce((a, b) => a > b ? a : b) + 1
            : ordinal,
        deletedAt: null,
      );
    }
    for (final rival in rivals) {
      final byAge = createdAt.compareTo(rival.createdAt);
      final wins = byAge != 0 ? byAge > 0 : id.compareTo(rival.id) > 0;
      if (!wins) {
        return (ordinal: ordinal, deletedAt: createdAt);
      }
      await _entries.markAssetDeleted(rival.id, createdAt);
    }
    return (ordinal: ordinal, deletedAt: null);
  }

  @override
  Future<Result<void, VaultFailure>> addVersionRemote({
    required VersionId id,
    required AssetId assetId,
    required VersionId? parentVersionId,
    required String kind,
    required int seq,
    required String? blobId,
    required String? recipeJson,
    required bool recipeDeterministic,
    required int width,
    required int height,
    required String mime,
    required String plaintextSha256,
    required int plaintextSize,
    required DateTime createdAt,
    required Hlc createdHlc,
    required DeviceId originDevice,
    required DateTime? evictedAt,
  }) => guardDb(
    'addVersionRemote',
    () => _versions.insertVersionOrIgnore(
      AssetVersionsCompanion.insert(
        id: id,
        assetId: assetId,
        parentVersionId: Value(parentVersionId),
        kind: kind,
        seq: seq,
        blobId: Value(blobId),
        recipeJson: Value(recipeJson),
        recipeDeterministic: Value(recipeDeterministic),
        width: width,
        height: height,
        mime: mime,
        plaintextSha256: _hexToBytes(plaintextSha256),
        plaintextSize: plaintextSize,
        createdAt: createdAt,
        createdHlc: createdHlc.toSortableString(),
        originDevice: originDevice,
        evictedAt: Value(evictedAt),
      ),
    ),
  );

  @override
  Future<Result<void, VaultFailure>> setCurrentRemote({
    required AssetId assetId,
    required VersionId versionId,
    required Hlc hlc,
  }) => guardDb(
    'setCurrentRemote',
    () => _db.transaction(() async {
      final version = await _versions.versionById(versionId);
      if (version?.assetId != assetId || version?.blobId == null) {
        return; // I3: only a version with a file can be current
      }
      await _entries.updateAsset(
        assetId,
        AssetsCompanion(
          currentVersionId: Value(versionId),
          updatedAt: Value(hlc.toDateTime()),
          updatedHlc: Value(hlc.toSortableString()),
        ),
      );
    }),
  );

  @override
  Future<Result<void, VaultFailure>> reorderPagesRemote({
    required EntryId entryId,
    required List<AssetId> order,
    required Hlc hlc,
  }) => guardDb(
    'reorderPagesRemote',
    () => _db.transaction(() async {
      final live = [
        for (final asset in await _entries.assetsForEntry(entryId)) asset.id,
      ];
      final pages = [
        for (final id in order)
          if (live.contains(id)) id,
        for (final id in live)
          if (!order.contains(id)) id,
      ];
      // Same two-pass dance as the local reorder (ux_assets_slot).
      for (var i = 0; i < pages.length; i++) {
        await _entries.setAssetOrdinal(pages[i], _reorderParkingOffset + i);
      }
      for (var i = 0; i < pages.length; i++) {
        await _entries.setAssetOrdinal(pages[i], i);
      }
      await _entries.updateEntryRow(
        entryId,
        VaultEntriesCompanion(
          updatedAt: Value(hlc.toDateTime()),
          updatedHlc: Value(hlc.toSortableString()),
        ),
      );
    }),
  );

  @override
  Future<Result<BlobId?, VaultFailure>> evictVersionRemote(
    VersionId id, {
    required DateTime evictedAt,
  }) => guardDb(
    'evictVersionRemote',
    () => _db.transaction(() async {
      final row = await _versions.versionById(id);
      if (row == null || row.evictedAt != null) {
        return null; // unknown or already evicted (P6)
      }
      final asset = await _entries.assetById(row.assetId);
      if (asset?.currentVersionId == id ||
          row.kind == VersionKind.original.dbValue) {
        return null; // I3: in use here. I2: an original always stays.
      }
      await _versions.evictVersionBlobs([id], evictedAt);
      final blobId = row.blobId;
      if (blobId != null) {
        await _versions.markBlobsEvicted([blobId]);
      }
      return blobId;
    }),
  );

  @override
  Future<Result<void, VaultFailure>> applyTombstoneRemote({
    required TombstoneEntityKind entityKind,
    required String entityId,
    required Hlc deletedHlc,
    required DeviceId originDevice,
    required DateTime purgeAfter,
  }) => guardDb(
    'applyTombstoneRemote',
    () => _db.transaction(() async {
      if (await _tombstoneOf(entityKind, entityId) != null) {
        return; // the first one counts
      }
      await _sync.insertTombstoneRow(
        TombstonesCompanion.insert(
          entityKind: entityKind.dbValue,
          entityId: entityId,
          deletedHlc: deletedHlc.toSortableString(),
          originDevice: originDevice,
          purgeAfter: purgeAfter,
        ),
      );
      final deletedAt = deletedHlc.toDateTime();
      switch (entityKind) {
        case TombstoneEntityKind.entry:
          final row = await _entries.entryById(entityId);
          if (row != null && row.deletedAt == null) {
            await _entries.updateEntryRow(
              entityId,
              VaultEntriesCompanion(
                deletedAt: Value(deletedAt),
                updatedAt: Value(deletedAt),
                updatedHlc: Value(deletedHlc.toSortableString()),
              ),
            );
          }
        case TombstoneEntityKind.asset:
          await _entries.markAssetDeleted(entityId, deletedAt);
        case TombstoneEntityKind.version || TombstoneEntityKind.export:
          break; // covered by eviction / artifact expiry
      }
    }),
  );

  @override
  Future<Result<void, VaultFailure>> pinVersion({
    required VersionId versionId,
    required String reason,
    required String refId,
  }) => guardDb(
    'pinVersion',
    () => _versions.insertPin(
      VersionPinsCompanion.insert(
        versionId: versionId,
        reason: reason,
        refId: Value(refId),
        createdAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      ),
    ),
  );

  @override
  Future<Result<bool, VaultFailure>> keyEpochKnown(int epoch) =>
      guardDb('keyEpochKnown', () => _db.epochsDao.epochExists(epoch));

  @override
  Future<Result<void, VaultFailure>> markBlobRemoteOnly({
    required BlobId blobId,
    required AssetId assetId,
    required int keyEpoch,
    required int plaintextSize,
    required String plaintextSha256,
    required String ciphertextSha256,
    required DateTime now,
  }) => guardDb(
    'markBlobRemoteOnly',
    () => _versions.insertBlobOrIgnore(
      BlobsCompanion.insert(
        id: blobId,
        storageClass: StorageClass.asset.dbValue,
        relPath: sealedFileRelPath('blobs', blobId),
        keyEpoch: keyEpoch,
        wrappedDek: Uint8List(0), // re-read from the file header on download
        ciphertextSize: 0,
        plaintextSize: plaintextSize,
        ciphertextSha256: _hexToBytes(ciphertextSha256),
        localState: 'REMOTE_ONLY',
        createdAt: now,
        assetId: Value(assetId),
      ),
    ),
  );

  @override
  Future<Result<void, VaultFailure>> noteOrphanBlob({
    required AssetId assetId,
    required BlobId blobId,
  }) => guardDb(
    'noteOrphanBlob',
    () => _sync.insertRemoteGarbage(blobId, assetId: assetId),
  );

  // ── Internals ────────────────────────────────────────────────────────

  Uint8List? _blobOrNull(List<int>? bytes) =>
      bytes == null ? null : Uint8List.fromList(bytes);

  Uint8List _hexToBytes(String value) =>
      value.isEmpty ? Uint8List(0) : Uint8List.fromList(hex.decode(value));
}

extension on Hlc {
  DateTime toDateTime() =>
      DateTime.fromMillisecondsSinceEpoch(physicalMillis, isUtc: true);
}
