/// `RecentsRepository` over one `app_meta` row: a short JSON list inside
/// the encrypted database. Never in the op log — recents are this phone's
/// own history, not the vault's.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:vault_domain/vault_domain.dart';

import '../daos/devices_dao.dart';
import '../database/app_database.dart';
import '../error_boundary.dart';

final class RecentsRepositoryImpl implements RecentsRepository {
  RecentsRepositoryImpl(this._db, {this.limit = 60});

  static const metaKey = 'recents.v1';

  final AppDatabase _db;

  /// Visits kept; the oldest fall off.
  final int limit;

  DevicesDao get _meta => _db.devicesDao;

  @override
  Stream<Result<List<RecentVisit>, VaultFailure>> watchRecents() =>
      (_db.select(
        _db.appMeta,
      )..where((t) => t.key.equals(metaKey))).watchSingleOrNull().asyncMap(
        (row) => guardDb('watchRecents', () async => _decode(row?.value)),
      );

  @override
  Future<Result<void, VaultFailure>> recordVisit(RecentVisit visit) =>
      guardDb('recordVisit', () async {
        await _db.transaction(() async {
          final row = await _meta.appMetaGet(metaKey);
          final visits = [
            visit,
            for (final v in _decode(row?.value))
              if (v.kind != visit.kind || v.id != visit.id) v,
          ].take(limit).toList();
          await _meta.appMetaSet(metaKey, _encode(visits));
        });
      });

  @override
  Future<Result<void, VaultFailure>> clearRecents() =>
      guardDb('clearRecents', () => _meta.appMetaDelete(metaKey));

  static Uint8List _encode(List<RecentVisit> visits) => Uint8List.fromList(
    utf8.encode(
      jsonEncode([
        for (final v in visits)
          {'k': v.kind.name, 'id': v.id, 'at': v.at.millisecondsSinceEpoch},
      ]),
    ),
  );

  /// Unknown kinds and malformed rows are skipped, never fatal: the list
  /// is a convenience.
  static List<RecentVisit> _decode(Uint8List? bytes) {
    if (bytes == null || bytes.isEmpty) {
      return const [];
    }
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is! List) {
      return const [];
    }
    return [
      for (final item in decoded)
        if (item case {
          'k': final String kind,
          'id': final String id,
          'at': final int at,
        })
          if (RecentKind.values.asNameMap()[kind] case final k?)
            RecentVisit(
              kind: k,
              id: id,
              at: DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
            ),
    ];
  }
}
