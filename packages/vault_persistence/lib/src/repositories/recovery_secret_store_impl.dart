/// `RecoverySecretStore` over one `app_meta` row, inside the encrypted
/// database. Never in the op log: the other phones of the vault read the
/// secret from the keyring in Drive.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:vault_domain/vault_domain.dart';

import '../database/app_database.dart';
import '../error_boundary.dart';

final class RecoverySecretStoreImpl implements RecoverySecretStore {
  RecoverySecretStoreImpl(this._db);

  static const metaKey = 'recovery_secret.v1';

  final AppDatabase _db;

  @override
  Future<Result<RecoverySecret?, VaultFailure>> load() =>
      guardDb('loadRecoverySecret', () async {
        final row = await _db.devicesDao.appMetaGet(metaKey);
        if (row == null) {
          return null;
        }
        return switch (jsonDecode(utf8.decode(row.value))) {
          {'secret': final String secret, 'applied': final bool applied} =>
            RecoverySecret(secret, applied: applied),
          // Unreadable counts as none: a new one is made and applied.
          _ => null,
        };
      });

  @override
  Future<Result<void, VaultFailure>> save(RecoverySecret secret) => guardDb(
    'saveRecoverySecret',
    () => _db.devicesDao.appMetaSet(
      metaKey,
      Uint8List.fromList(
        utf8.encode(
          jsonEncode({'secret': secret.value, 'applied': secret.applied}),
        ),
      ),
    ),
  );
}
