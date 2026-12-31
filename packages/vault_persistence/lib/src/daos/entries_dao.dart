/// DAO for `vault_entries` and `assets` rows.
library;

import 'dart:async';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/tables.dart';

part 'entries_dao.g.dart';

/// Lightweight projection used to build a [VaultEntrySummary]; the title
/// and tag bytes travel raw so the repository can decrypt them.
final class EntrySummaryRow {
  const EntrySummaryRow({
    required this.id,
    required this.type,
    required this.titleEnc,
    required this.tagsEnc,
    required this.createdAt,
    required this.updatedAt,
    required this.assetCount,
    required this.hasOpenConflict,
    required this.coverVersionId,
    this.folderId,
  });

  final String id;
  final String type;
  final Uint8List? titleEnc;
  final Uint8List? tagsEnc;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int assetCount;
  final bool hasOpenConflict;
  final String? coverVersionId;

  /// The entry's folder, only when that folder is live.
  final String? folderId;
}

@DriftAccessor(tables: [VaultEntries, Assets])
class EntriesDao extends DatabaseAccessor<AppDatabase> with _$EntriesDaoMixin {
  EntriesDao(super.db);

  Future<void> insertEntry(VaultEntriesCompanion companion) =>
      into(vaultEntries).insert(companion);

  Future<VaultEntryData?> entryById(String id) =>
      (select(vaultEntries)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> updateEntryRow(String id, VaultEntriesCompanion companion) =>
      (update(vaultEntries)..where((t) => t.id.equals(id))).write(companion);

  /// [type] is a DB value (`PHOTO`, `DOCUMENT`, …).
  Future<List<EntrySummaryRow>> entrySummaries({
    String? type,
    required bool includeDeleted,
  }) {
    final query = selectOnly(vaultEntries)
      ..addColumns([
        vaultEntries.id,
        vaultEntries.type,
        vaultEntries.titleEnc,
        vaultEntries.tagsEnc,
        vaultEntries.createdAt,
        vaultEntries.updatedAt,
      ])
      ..addColumns([
        _liveAssetCount(),
        _hasOpenConflict(),
        _coverVersion(),
        liveFolder(),
      ])
      ..orderBy([OrderingTerm.desc(vaultEntries.updatedAt)]);
    if (type != null) {
      query.where(vaultEntries.type.equals(type));
    }
    if (!includeDeleted) {
      query.where(vaultEntries.deletedAt.isNull());
    }
    return query
        .map(
          (row) => EntrySummaryRow(
            id: row.read(vaultEntries.id)!,
            type: row.read(vaultEntries.type)!,
            titleEnc: row.read(vaultEntries.titleEnc),
            tagsEnc: row.read(vaultEntries.tagsEnc),
            createdAt: row.readWithConverter(vaultEntries.createdAt)!,
            updatedAt: row.readWithConverter(vaultEntries.updatedAt)!,
            assetCount: row.read(_liveAssetCount())!,
            hasOpenConflict: row.read(_hasOpenConflict())!,
            coverVersionId: row.read(_coverVersion()),
            folderId: row.read(liveFolder()),
          ),
        )
        .get();
  }

  /// `folder_id`, but only when it names a live folder: a deleted
  /// person's entries read as being in no folder at all.
  static Expression<String> liveFolder() => const CustomExpression(
    '(SELECT f.id FROM folders f '
    'WHERE f.id = vault_entries.folder_id AND f.deleted_at IS NULL)',
  );

  /// The same rule for one entry.
  Future<String?> liveFolderOf(String entryId) async {
    final row = await customSelect(
      'SELECT f.id AS id FROM vault_entries e '
      'JOIN folders f ON f.id = e.folder_id AND f.deleted_at IS NULL '
      'WHERE e.id = ?',
      variables: [Variable.withString(entryId)],
    ).getSingleOrNull();
    return row?.read<String>('id');
  }

  /// Re-runs [entrySummaries] on every change to the tables it reads.
  ///
  /// The sub-selects for asset counts and open conflicts are opaque to
  /// drift's stream tracking, so this listens for updates on all three
  /// tables explicitly instead of using `.watch()`.
  Stream<List<EntrySummaryRow>> watchEntrySummaries({String? type}) =>
      _initialThen(
        db.tableUpdates(
          TableUpdateQuery.onAllTables([
            db.vaultEntries,
            db.assets,
            db.conflicts,
            db.folders,
          ]),
        ),
      ).asyncMap((_) => entrySummaries(type: type, includeDeleted: false));

  /// Emits once immediately and again whenever anything that feeds an
  /// entry's aggregate (entry, assets, versions, pins, conflicts) changes.
  /// Callers reload the aggregate on each event.
  Stream<void> watchEntryTouch(String id) => _initialThen(
    db.tableUpdates(
      TableUpdateQuery.onAllTables([
        db.vaultEntries,
        db.assets,
        db.assetVersions,
        db.versionPins,
        db.conflicts,
      ]),
    ),
  );

  /// One synthetic event, then every event of [updates]. Built from plain
  /// stream combinators rather than `async*` so that cancelling the outer
  /// subscription cancels drift's update stream promptly instead of
  /// waiting on a suspended generator.
  static Stream<void> _initialThen(Stream<Object?> updates) {
    late StreamController<void> controller;
    StreamSubscription<Object?>? inner;
    controller = StreamController<void>(
      onListen: () {
        controller.add(null);
        inner = updates.listen(
          (_) => controller.add(null),
          onError: controller.addError,
          onDone: controller.close,
        );
      },
      onPause: () => inner?.pause(),
      onResume: () => inner?.resume(),
      onCancel: () => inner?.cancel(),
    );
    return controller.stream;
  }

  Expression<int> _liveAssetCount() => const CustomExpression(
    '(SELECT COUNT(*) FROM assets a '
    'WHERE a.entry_id = vault_entries.id AND a.deleted_at IS NULL)',
  );

  Expression<bool> _hasOpenConflict() => const CustomExpression(
    '(EXISTS (SELECT 1 FROM conflicts c '
    'WHERE c.entity_id = vault_entries.id AND c.resolved_at IS NULL))',
  );

  /// Same ordering as [assetsForEntry], so the cover is `liveAssets.first`.
  Expression<String> _coverVersion() => const CustomExpression(
    '(SELECT a.current_version_id FROM assets a '
    'WHERE a.entry_id = vault_entries.id AND a.deleted_at IS NULL '
    'ORDER BY a.ordinal ASC, a.created_at ASC LIMIT 1)',
  );

  /// The HLCs of everything that was changed about an entry: its details,
  /// its pages, their versions, and the pages taken out of it.
  Future<List<String>> editStamps(String entryId) async {
    final rows = await customSelect(
      'SELECT updated_hlc AS hlc FROM vault_entries WHERE id = ?1 '
      'UNION SELECT updated_hlc FROM assets WHERE entry_id = ?1 '
      'UNION SELECT v.created_hlc FROM asset_versions v '
      'JOIN assets a ON a.id = v.asset_id WHERE a.entry_id = ?1 '
      'UNION SELECT deleted_hlc FROM tombstones '
      "WHERE entity_kind = 'ASSET' AND entity_id IN ( "
      'SELECT id FROM assets WHERE entry_id = ?1 '
      'UNION SELECT asset_id FROM purged_assets WHERE entry_id = ?1)',
      variables: [Variable.withString(entryId)],
    ).get();
    return [for (final row in rows) row.read<String>('hlc')];
  }

  Future<void> insertAsset(AssetsCompanion companion) =>
      into(assets).insert(companion);

  Future<AssetData?> assetById(String id) =>
      (select(assets)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<AssetData>> assetsForEntry(
    String entryId, {
    bool includeDeleted = false,
  }) {
    final query = select(assets)..where((t) => t.entryId.equals(entryId));
    if (!includeDeleted) {
      query.where((t) => t.deletedAt.isNull());
    }
    query.orderBy([
      (t) => OrderingTerm.asc(t.ordinal),
      (t) => OrderingTerm.asc(t.createdAt),
    ]);
    return query.get();
  }

  Future<void> updateAsset(String id, AssetsCompanion companion) =>
      (update(assets)..where((t) => t.id.equals(id))).write(companion);

  /// Stage-two purge helpers (§6.5): hard deletes, cascades handle the
  /// children that are declared CASCADE.
  Future<void> deleteEntryRow(String id) =>
      (delete(vaultEntries)..where((t) => t.id.equals(id))).go();

  Future<void> deleteAssetRow(String id) =>
      (delete(assets)..where((t) => t.id.equals(id))).go();

  Future<void> clearCurrentVersion(String assetId) =>
      (update(assets)..where((t) => t.id.equals(assetId))).write(
        const AssetsCompanion(currentVersionId: Value(null)),
      );

  Future<void> setAssetOrdinal(String id, int ordinal) =>
      (update(assets)..where((t) => t.id.equals(id))).write(
        AssetsCompanion(ordinal: Value(ordinal)),
      );

  Future<void> markAssetDeleted(String id, DateTime at) =>
      (update(assets)..where((t) => t.id.equals(id))).write(
        AssetsCompanion(deletedAt: Value(at)),
      );
}
