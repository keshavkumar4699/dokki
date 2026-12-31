/// The small choices this phone keeps: remembered, replaced, forgotten,
/// and never synced.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:vault_persistence/vault_persistence.dart';

import 'support/fixtures.dart';

void main() {
  late AppDatabase db;
  late DeviceChoicesRepositoryImpl choices;

  setUp(() async {
    db = await openTestDb();
    choices = DeviceChoicesRepositoryImpl(db);
  });

  tearDown(() => db.close());

  test('remembers, replaces and forgets one choice at a time', () async {
    expect(unwrap(await choices.loadChoices()), isEmpty);
    unwrap(await choices.saveChoice('size.photo', 'a'));
    unwrap(await choices.saveChoice('size.thumb', 'b'));
    unwrap(await choices.saveChoice('size.photo', 'c'));
    expect(unwrap(await choices.loadChoices()), {
      'size.photo': 'c',
      'size.thumb': 'b',
    });
    unwrap(await choices.saveChoice('size.photo', null));
    expect(unwrap(await choices.loadChoices()), {'size.thumb': 'b'});
  });

  test('never queued for sync', () async {
    unwrap(await choices.saveChoice('size.photo', 'a'));
    expect(await db.select(db.syncLogOps).get(), isEmpty);
    expect(await db.select(db.syncQueue).get(), isEmpty);
  });

  test('an unreadable row counts as nothing chosen', () async {
    await db.devicesDao.appMetaSet(
      DeviceChoicesRepositoryImpl.metaKey,
      Uint8List.fromList(utf8.encode('{"size.photo":')),
    );
    expect(unwrap(await choices.loadChoices()), isEmpty);
    unwrap(await choices.saveChoice('size.photo', 'a'));
    expect(unwrap(await choices.loadChoices()), {'size.photo': 'a'});
  });
}
