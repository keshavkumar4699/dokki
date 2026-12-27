/// DAO for `export_records` and `export_record_sources`.
library;

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/tables.dart';

part 'exports_dao.g.dart';

/// Lightweight projection for the export-history list (§6.7).
final class ExportSummaryRow {
  const ExportSummaryRow({
    required this.id,
    required this.format,
    required this.status,
    required this.createdAt,
    required this.actualBytes,
    required this.pageCount,
    required this.artifactBlobId,
    required this.outWidth,
    required this.outHeight,
    required this.targetBytes,
    required this.maxBytes,
    required this.layout,
    required this.paperSize,
    required this.retainArtifact,
    required this.artifactExpiresAt,
    required this.warningsJson,
  });

  final String id;
  final String format;
  final String status;
  final DateTime createdAt;
  final int? actualBytes;
  final int? pageCount;
  final String? artifactBlobId;
  final int? outWidth;
  final int? outHeight;
  final int? targetBytes;
  final int? maxBytes;
  final String? layout;
  final String? paperSize;
  final bool retainArtifact;
  final DateTime? artifactExpiresAt;
  final String? warningsJson;
}

@DriftAccessor(tables: [ExportRecords, ExportRecordSources])
class ExportsDao extends DatabaseAccessor<AppDatabase> with _$ExportsDaoMixin {
  ExportsDao(super.db);

  Future<void> insertExportRow(ExportRecordsCompanion companion) =>
      into(exportRecords).insert(companion);

  Future<void> insertExportSourceRow(ExportRecordSourcesCompanion companion) =>
      into(exportRecordSources).insert(companion);

  Future<ExportRecordData?> exportRowById(String id) =>
      (select(exportRecords)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<ExportRecordSourceData>> sourcesForExport(String exportId) {
    final query = select(exportRecordSources)
      ..where((t) => t.exportId.equals(exportId))
      ..orderBy([(t) => OrderingTerm.asc(t.ordinal)]);
    return query.get();
  }

  /// Records still holding an artifact whose expiry — the share window
  /// for a plain export, the retention period for a retained one — has
  /// passed at [now] (§11.7 GC). No expiry at all means an artifact from
  /// before expiries were always written: release it.
  Future<List<ExportRecordData>> releasableExportRows(DateTime now) {
    final query = select(exportRecords)
      ..where(
        (t) =>
            t.artifactBlobId.isNotNull() &
            (t.artifactExpiresAt.isNull() |
                t.artifactExpiresAt.isSmallerOrEqualValue(
                  now.millisecondsSinceEpoch,
                )),
      );
    return query.get();
  }

  Future<List<ExportRecordData>> exportRowsForEntry(String entryId) =>
      (select(exportRecords)..where((t) => t.entryId.equals(entryId))).get();

  /// Stage-two purge of a page (§6.5): the export history no longer names
  /// its versions.
  Future<void> deleteSourcesOf(List<String> versionIds) => versionIds.isEmpty
      ? Future.value()
      : (delete(
          exportRecordSources,
        )..where((t) => t.versionId.isIn(versionIds))).go();

  /// Hard delete (stage-two purge of the entry, §6.5); sources cascade.
  Future<void> deleteExportRow(String exportId) =>
      (delete(exportRecords)..where((t) => t.id.equals(exportId))).go();

  Future<void> detachArtifact(String exportId) =>
      (update(exportRecords)..where((t) => t.id.equals(exportId))).write(
        const ExportRecordsCompanion(
          artifactBlobId: Value(null),
          retainArtifact: Value(false),
          artifactExpiresAt: Value(null),
        ),
      );

  Future<List<ExportSummaryRow>> exportSummariesFor(String entryId) {
    final query = select(exportRecords)
      ..where((t) => t.entryId.equals(entryId))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query
        .map(
          (row) => ExportSummaryRow(
            id: row.id,
            format: row.format,
            status: row.status,
            createdAt: row.createdAt,
            actualBytes: row.actualBytes,
            pageCount: row.pageCount,
            artifactBlobId: row.artifactBlobId,
            outWidth: row.outWidth,
            outHeight: row.outHeight,
            targetBytes: row.targetBytes,
            maxBytes: row.maxBytes,
            layout: row.layout,
            paperSize: row.paperSize,
            retainArtifact: row.retainArtifact,
            artifactExpiresAt: row.artifactExpiresAt,
            warningsJson: row.warningsJson,
          ),
        )
        .get();
  }
}
