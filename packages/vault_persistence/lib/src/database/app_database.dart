/// The vault Drift database.
// DDL statements are naturally multi-line; adjacent string literals keep
// them readable without `+` noise.
// ignore_for_file: no_adjacent_strings_in_list
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:vault_domain/vault_domain.dart' show tombstoneTtl;

import '../daos/devices_dao.dart';
import '../daos/entries_dao.dart';
import '../daos/epochs_dao.dart';
import '../daos/exports_dao.dart';
import '../daos/sync_dao.dart';
import '../daos/versions_dao.dart';
import '../repositories/op_log_append.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Raw DDL for indexes that the drift table DSL cannot express (§6.1–§6.4).
///
/// Non-partial unique constraints live in the table DSL (`uniqueKeys`); the
/// partial unique indexes enforcing invariants I1/I6, the single-self-device
/// rule and the single-active-key-epoch rule are created here.
const List<String> vaultIndexDdl = [
  'CREATE UNIQUE INDEX ux_devices_self ON devices(is_self) WHERE is_self = 1',
  'CREATE UNIQUE INDEX ux_key_epoch_active ON key_epochs(retired_at) '
      'WHERE retired_at IS NULL',
  'CREATE UNIQUE INDEX ux_assets_slot ON assets(entry_id, role, ordinal) '
      'WHERE deleted_at IS NULL',
  'CREATE UNIQUE INDEX ux_assets_singleton ON assets(entry_id, role) '
      "WHERE deleted_at IS NULL AND role IN ('PRIMARY','ID_FRONT','ID_BACK')",
  'CREATE UNIQUE INDEX ux_version_original ON asset_versions(asset_id) '
      "WHERE kind = 'ORIGINAL'",
  'CREATE UNIQUE INDEX ux_cloud_remote ON cloud_objects(remote_id) '
      'WHERE remote_id IS NOT NULL',
  'CREATE INDEX ix_entries_type_live ON vault_entries(type) '
      'WHERE deleted_at IS NULL',
  'CREATE INDEX ix_entries_updated ON vault_entries(updated_at DESC) '
      'WHERE deleted_at IS NULL',
  'CREATE INDEX ix_entries_hlc ON vault_entries(updated_hlc)',
  'CREATE INDEX ix_entries_folder ON vault_entries(folder_id) '
      'WHERE deleted_at IS NULL',
  'CREATE INDEX ix_assets_entry ON assets(entry_id, ordinal) '
      'WHERE deleted_at IS NULL',
  'CREATE INDEX ix_versions_asset ON asset_versions(asset_id, created_at DESC)',
  'CREATE INDEX ix_versions_blob ON asset_versions(blob_id)',
  'CREATE INDEX ix_versions_live ON asset_versions(asset_id) '
      'WHERE evicted_at IS NULL',
  'CREATE INDEX ix_pins_version ON version_pins(version_id)',
  'CREATE INDEX ix_blobs_state ON blobs(local_state, storage_class)',
  'CREATE INDEX ix_thumb_lru ON thumbnails(last_accessed_at)',
  'CREATE INDEX ix_exports_entry ON export_records(entry_id, created_at DESC)',
  'CREATE INDEX ix_exports_recent ON export_records(created_at DESC)',
  'CREATE INDEX ix_exports_expiry ON export_records(artifact_expires_at) '
      'WHERE artifact_blob_id IS NOT NULL',
  'CREATE INDEX ix_export_src_version ON export_record_sources(version_id)',
  'CREATE INDEX ix_sync_ready ON sync_queue(state, next_attempt_at, priority)',
  'CREATE INDEX ix_sync_lease ON sync_queue(lease_expires_at) '
      "WHERE state = 'INFLIGHT'",
  'CREATE INDEX ix_segments_unapplied ON sync_log_segments(applied_at) '
      'WHERE applied_at IS NULL',
  'CREATE INDEX ix_conflicts_open ON conflicts(entity_kind, entity_id) '
      'WHERE resolved_at IS NULL',
  'CREATE INDEX ix_tombstones_purge ON tombstones(purge_after)',
  'CREATE INDEX ix_log_ops_segment ON sync_log_ops(device_id, seq)',
  'CREATE INDEX ix_blobs_asset ON blobs(asset_id) WHERE asset_id IS NOT NULL',
];

/// Triggers standing in for the `assets.current_version_id` foreign key
/// (see the `Assets` table doc). Together they enforce invariant I3: the
/// pointer always names a materialized version of the same asset, and the
/// version it names cannot be deleted while it is current.
const List<String> vaultTriggerDdl = [
  '''
CREATE TRIGGER trg_assets_current_update
BEFORE UPDATE OF current_version_id ON assets
WHEN NEW.current_version_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM asset_versions v
    WHERE v.id = NEW.current_version_id
      AND v.asset_id = NEW.id
      AND v.blob_id IS NOT NULL
  )
BEGIN
  SELECT RAISE(ABORT, 'I3: current_version_id must name a materialized version of the same asset');
END''',
  '''
CREATE TRIGGER trg_assets_current_insert
BEFORE INSERT ON assets
WHEN NEW.current_version_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM asset_versions v
    WHERE v.id = NEW.current_version_id
      AND v.asset_id = NEW.id
      AND v.blob_id IS NOT NULL
  )
BEGIN
  SELECT RAISE(ABORT, 'I3: current_version_id must name a materialized version of the same asset');
END''',
  '''
CREATE TRIGGER trg_versions_current_delete
BEFORE DELETE ON asset_versions
WHEN EXISTS (
  SELECT 1 FROM assets a WHERE a.current_version_id = OLD.id
)
BEGIN
  SELECT RAISE(ABORT, 'I3: cannot delete a version that is current');
END''',
  '''
CREATE TRIGGER trg_versions_current_evict
BEFORE UPDATE OF blob_id ON asset_versions
WHEN NEW.blob_id IS NULL
  AND EXISTS (
    SELECT 1 FROM assets a WHERE a.current_version_id = OLD.id
  )
BEGIN
  SELECT RAISE(ABORT, 'I3: cannot evict the current version');
END''',
];

@DriftDatabase(
  tables: [
    Devices,
    AppMeta,
    KeyEpochs,
    VaultEntries,
    Folders,
    Blobs,
    Assets,
    AssetVersions,
    VersionPins,
    Thumbnails,
    ExportRecords,
    ExportRecordSources,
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
  daos: [DevicesDao, EntriesDao, EpochsDao, ExportsDao, SyncDao, VersionsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// An in-memory database for tests. On Windows, package:sqlite3 falls
  /// back to `winsqlite3.dll` when `sqlite3.dll` is not on the path.
  factory AppDatabase.inMemory() => AppDatabase(NativeDatabase.memory());

  /// v2 (2026-10-15): `folders`, `vault_entries.folder_id`.
  /// v3 (2026-12-27): `tombstone_acks`, `purged_assets`, `remote_garbage`,
  /// `tombstones.purged_at`, `blobs.asset_id`, `devices.forgotten_at`.
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      // A file whose schema already exists but whose user_version was lost
      // (e.g. copied through sqlcipher_export) must not be re-created.
      final present = await customSelect(
        'SELECT count(*) AS n FROM sqlite_master '
        "WHERE type = 'table' AND name = 'vault_entries'",
      ).getSingle();
      if (present.read<int>('n') > 0) {
        // Whatever version it was, it ends up at this one.
        await _ensureFolders(m);
        await _ensureRemoteDeletion(m);
        return;
      }
      await m.createAll();
      for (final statement in vaultIndexDdl) {
        await customStatement(statement);
      }
      for (final statement in vaultTriggerDdl) {
        await customStatement(statement);
      }
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await _ensureFolders(m);
      }
      if (from < 3) {
        await _ensureRemoteDeletion(m);
      }
      if (to > 3) {
        throw StateError('No migration path from v$from to v$to yet (§6.6).');
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
    },
  );

  /// v1 → v2, idempotent: the `folders` table, the entries' `folder_id`
  /// column and its index, each only when missing.
  Future<void> _ensureFolders(Migrator m) async {
    await _ensureTable(m, folders);
    await _ensureColumn(m, vaultEntries, vaultEntries.folderId);
    await customStatement(
      'CREATE INDEX IF NOT EXISTS ix_entries_folder '
      'ON vault_entries(folder_id) WHERE deleted_at IS NULL',
    );
  }

  /// v2 → v3, idempotent: what it takes to know when a deleted item's copy
  /// in the cloud may go (§9.8), filled in for the items already here.
  Future<void> _ensureRemoteDeletion(Migrator m) async {
    await _ensureTable(m, tombstoneAcks);
    await _ensureTable(m, purgedAssets);
    await _ensureTable(m, remoteGarbageBlobs);
    await _ensureColumn(m, tombstones, tombstones.purgedAt);
    await _ensureColumn(m, devices, devices.forgottenAt);
    await _ensureColumn(m, blobs, blobs.assetId);
    await customStatement(
      'CREATE INDEX IF NOT EXISTS ix_blobs_asset '
      'ON blobs(asset_id) WHERE asset_id IS NOT NULL',
    );
    // Whoever made a deletion has it.
    await customStatement(
      'INSERT OR IGNORE INTO tombstone_acks (entity_kind, entity_id, device_id) '
      'SELECT entity_kind, entity_id, origin_device FROM tombstones',
    );
    await customStatement(
      'UPDATE blobs SET asset_id = '
      '(SELECT v.asset_id FROM asset_versions v WHERE v.blob_id = blobs.id) '
      "WHERE asset_id IS NULL AND storage_class = 'ASSET'",
    );
    // Deletions used to wait 180 days. Whatever waits longer than it would
    // if it were deleted now, waits no longer than that.
    await customStatement(
      'UPDATE tombstones SET purge_after = MIN(purge_after, '
      "CAST(strftime('%s', 'now') AS INTEGER) * 1000 + ?)",
      [tombstoneTtl.inMilliseconds],
    );
    await _adoptEvictedBlobs();
    await _sendWhatNeverLeft();
  }

  /// An evicted version's row no longer names its blob, but this phone's
  /// own log still says which asset the blob was made for.
  Future<void> _adoptEvictedBlobs() async {
    final ownerless = {
      for (final row in await customSelect(
        'SELECT id FROM blobs '
        "WHERE asset_id IS NULL AND storage_class = 'ASSET'",
      ).get())
        row.read<String>('id'),
    };
    if (ownerless.isEmpty) {
      return;
    }
    final log = await customSelect(
      'SELECT op_json FROM sync_log_ops '
      "WHERE op_json LIKE '%\"addVersion\"%'",
    ).get();
    for (final row in log) {
      final op = jsonDecode(row.read<String>('op_json')) as Map;
      final blobId = op['blobId'];
      final assetId = op['assetId'];
      if (blobId is String && assetId is String && ownerless.contains(blobId)) {
        await customStatement('UPDATE blobs SET asset_id = ? WHERE id = ?', [
          assetId,
          blobId,
        ]);
      }
    }
  }

  /// Versions before this one could leave a part of this phone's log
  /// behind. What is missing there may be a deletion, and no file goes
  /// from the cloud on the word of a log that does not say so (§9.8).
  Future<void> _sendWhatNeverLeft() async {
    const ownSealed =
        'FROM sync_log_segments s '
        'JOIN devices d ON d.id = s.device_id AND d.is_self = 1 '
        'WHERE s.sealed_at IS NOT NULL AND s.blob_id IS NOT NULL';
    // An op that was added while its segment was being sealed was filed
    // under it, but is not in the file.
    final short = await customSelect(
      'SELECT s.device_id AS device_id, s.seq AS seq, s.op_count AS sealed '
      '$ownSealed AND s.op_count < (SELECT COUNT(*) FROM sync_log_ops o '
      'WHERE o.device_id = s.device_id AND o.seq = s.seq) ORDER BY s.seq',
    ).get();
    for (final segment in short) {
      await refileLateOps(
        syncDao,
        segment.read<String>('device_id'),
        segment.read<int>('seq'),
        sealedCount: segment.read<int>('sealed'),
      );
    }
    // A segment whose upload was not queued before the app was closed.
    await customStatement(
      'INSERT OR IGNORE INTO sync_queue (op_type, target_kind, target_id, '
      'idempotency_key, priority, next_attempt_at, created_at) '
      "SELECT 'UPLOAD_BLOB', 'BLOB', s.blob_id, "
      "'segment:' || s.device_id || ':' || s.seq, 50, s.sealed_at, s.sealed_at "
      '$ownSealed',
    );
    // An upload that failed twelve times was put off by ten years.
    await customStatement(
      'UPDATE sync_queue SET next_attempt_at = created_at '
      "WHERE state = 'PENDING' "
      'AND next_attempt_at - created_at > 86400000 * 3000',
    );
  }

  Future<void> _ensureTable(Migrator m, TableInfo<Table, Object?> table) async {
    final found = await customSelect(
      "SELECT count(*) AS n FROM sqlite_master WHERE type = 'table' "
      'AND name = ?',
      variables: [Variable.withString(table.actualTableName)],
    ).getSingle();
    if (found.read<int>('n') == 0) {
      await m.createTable(table);
    }
  }

  Future<void> _ensureColumn(
    Migrator m,
    TableInfo<Table, Object?> table,
    GeneratedColumn<Object> column,
  ) async {
    final columns = await customSelect(
      'PRAGMA table_info(${table.actualTableName})',
    ).get();
    if (!columns.any((c) => c.read<String>('name') == column.name)) {
      await m.addColumn(table, column);
    }
  }
}
