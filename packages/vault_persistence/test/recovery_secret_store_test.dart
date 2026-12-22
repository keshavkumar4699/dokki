/// The vault's own recovery secret in `app_meta`: kept, replaced, and
/// never in the op log.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_persistence/vault_persistence.dart';

import 'support/fixtures.dart';

void main() {
  late AppDatabase db;
  late RecoverySecretStoreImpl secrets;

  setUp(() async {
    db = await openTestDb();
    secrets = RecoverySecretStoreImpl(db);
  });

  tearDown(() => db.close());

  test('none at first, then the one saved last', () async {
    expect(unwrap(await secrets.load()), isNull);
    unwrap(await secrets.save(const RecoverySecret('a1', applied: false)));
    expect(unwrap(await secrets.load())!.applied, isFalse);
    unwrap(await secrets.save(const RecoverySecret('b2', applied: true)));
    final kept = unwrap(await secrets.load())!;
    expect(kept.value, 'b2');
    expect(kept.applied, isTrue);
  });

  test('never queued for sync', () async {
    unwrap(await secrets.save(const RecoverySecret('a1', applied: true)));
    expect(await db.select(db.syncLogOps).get(), isEmpty);
    expect(await db.select(db.syncQueue).get(), isEmpty);
  });

  test('a row it cannot read counts as none', () async {
    await db.devicesDao.appMetaSet(
      RecoverySecretStoreImpl.metaKey,
      Uint8List.fromList(utf8.encode('{"secret":7}')),
    );
    expect(unwrap(await secrets.load()), isNull);
  });
}
