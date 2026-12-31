/// `DeviceChoicesRepository` over one `app_meta` row: a small JSON map
/// inside the encrypted database. Never in the op log.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:vault_domain/vault_domain.dart';

import '../database/app_database.dart';
import '../error_boundary.dart';

final class DeviceChoicesRepositoryImpl implements DeviceChoicesRepository {
  DeviceChoicesRepositoryImpl(this._db);

  static const metaKey = 'device_choices.v1';

  final AppDatabase _db;

  @override
  Future<Result<Map<String, String>, VaultFailure>> loadChoices() =>
      guardDb('loadChoices', _read);

  @override
  Future<Result<void, VaultFailure>> saveChoice(String key, String? value) =>
      guardDb('saveChoice', () async {
        await _db.transaction(() async {
          final all = {...await _read()};
          if (value == null) {
            all.remove(key);
          } else {
            all[key] = value;
          }
          await _db.devicesDao.appMetaSet(
            metaKey,
            Uint8List.fromList(utf8.encode(jsonEncode(all))),
          );
        });
      });

  /// Anything unreadable counts as not chosen: the defaults still work.
  Future<Map<String, String>> _read() async {
    final row = await _db.devicesDao.appMetaGet(metaKey);
    if (row == null) {
      return const {};
    }
    try {
      final decoded = jsonDecode(utf8.decode(row.value));
      return decoded is Map<String, Object?>
          ? {
              for (final MapEntry(:key, :value) in decoded.entries)
                if (value is String) key: value,
            }
          : const {};
    } on FormatException {
      return const {};
    }
  }
}
