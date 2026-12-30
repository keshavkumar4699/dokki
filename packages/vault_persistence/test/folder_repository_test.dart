/// People's folders over a real database: create/update/delete with their
/// ops in the log, entries moved in and out, a deleted person's entries
/// reading as in no folder, and the v1 → v2 migration.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_persistence/vault_persistence.dart';

import 'support/fixtures.dart';

void main() {
  late AppDatabase db;
  late Fixtures fx;
  late FolderRepositoryImpl folders;
  late EntryRepositoryImpl entries;

  setUp(() async {
    db = await openTestDb();
    fx = Fixtures();
    folders = FolderRepositoryImpl(db, activeKeyEpoch: () => 1);
    entries = EntryRepositoryImpl(db, activeKeyEpoch: () => 1);
  });

  tearDown(() => db.close());

  Future<Folder> asha({Uint8List? photo}) async => unwrap(
    await folders.createFolder(
      NewFolder(
        id: fx.ids.newEntityId(),
        name: 'Asha Rao',
        relation: 'Mother',
        birthDate: '1962-04-12',
        photo: photo,
        hlc: fx.nextHlc(),
        originDevice: deviceA,
        createdAt: fx.clock.now(),
      ),
    ),
  );

  Future<List<SyncOp>> loggedOps() async {
    final rows = await db.select(db.syncLogOps).get();
    return [for (final row in rows) decodeSyncOp(row.opJson)];
  }

  test('a folder round-trips every field and logs one op', () async {
    final created = await asha(photo: Uint8List.fromList([1, 2, 3]));
    expect(created.name, 'Asha Rao');
    expect(created.relation, 'Mother');
    expect(created.birthDate, '1962-04-12');
    expect(created.photo, [1, 2, 3]);
    final ops = (await loggedOps()).whereType<UpsertFolderOp>().toList();
    expect(ops, hasLength(1));
    expect(ops.single.id, created.id);
    expect(ops.single.sealedPhotoBase64, isNotNull);
  });

  test('an update changes only what it names; empty clears', () async {
    final created = await asha();
    final updated = unwrap(
      await folders.updateFolder(
        created.id,
        FolderUpdate(
          hlc: fx.nextHlc(),
          updatedAt: fx.clock.now(),
          relation: '',
          photo: Uint8List.fromList([9]),
        ),
      ),
    );
    expect(updated.name, 'Asha Rao');
    expect(updated.relation, isNull);
    expect(updated.birthDate, '1962-04-12');
    expect(updated.photo, [9]);
    final last = (await loggedOps()).whereType<UpsertFolderOp>().last;
    expect(last.sealedNameBase64, isNull, reason: 'unchanged, not sent');
    expect(last.sealedRelationBase64, isNotNull, reason: 'cleared, sent');
  });

  test('entries move in and out; summaries and the aggregate agree', () async {
    final person = await asha();
    final photo = unwrap(
      await entries.createEntry(fx.newEntry(EntryType.photo)),
    );
    expect(photo.folderId, isNull);
    unwrap(
      await folders.setEntryFolder(
        photo.id,
        person.id,
        hlc: fx.nextHlc(),
        now: fx.clock.now(),
      ),
    );
    expect(unwrap(await entries.findEntry(photo.id)).folderId, person.id);
    final summaries = unwrap(await entries.listEntries());
    expect(summaries.single.folderId, person.id);
    final move = (await loggedOps()).whereType<UpsertEntryOp>().last;
    expect(move.folderId, person.id);
    expect(move.sealedTitleBase64, isNull, reason: 'the title did not move');

    unwrap(
      await folders.setEntryFolder(
        photo.id,
        null,
        hlc: fx.nextHlc(),
        now: fx.clock.now(),
      ),
    );
    expect(unwrap(await entries.findEntry(photo.id)).folderId, isNull);
    expect(
      (await loggedOps()).whereType<UpsertEntryOp>().last.folderId,
      UpsertEntryOp.noFolder,
    );
  });

  test('an entry can be created straight into a folder', () async {
    final person = await asha();
    final base = fx.newEntry(EntryType.id);
    final created = unwrap(
      await entries.createEntry(
        NewEntry(
          id: base.id,
          type: base.type,
          title: base.title,
          note: base.note,
          tags: base.tags,
          hlc: base.hlc,
          originDevice: base.originDevice,
          createdAt: base.createdAt,
          asset: base.asset,
          folderId: person.id,
        ),
      ),
    );
    expect(created.folderId, person.id);
    final op = (await loggedOps()).whereType<UpsertEntryOp>().single;
    expect(op.folderId, person.id);
  });

  test(
    'a deleted person is gone; their entries read as in no folder',
    () async {
      final person = await asha();
      final photo = unwrap(
        await entries.createEntry(fx.newEntry(EntryType.photo)),
      );
      unwrap(
        await folders.setEntryFolder(
          photo.id,
          person.id,
          hlc: fx.nextHlc(),
          now: fx.clock.now(),
        ),
      );
      unwrap(
        await folders.deleteFolder(
          person.id,
          hlc: fx.nextHlc(),
          now: fx.clock.now(),
        ),
      );
      expect(unwrap(await folders.listFolders()), isEmpty);
      expect(
        unwrapErr(await folders.findFolder(person.id)),
        isA<InvalidAsset>(),
      );
      expect(unwrap(await entries.findEntry(photo.id)).folderId, isNull);
      expect(unwrap(await entries.listEntries()).single.folderId, isNull);
      expect(
        (await loggedOps()).whereType<UpsertFolderOp>().last.deletedAtMillis,
        isNotNull,
      );
    },
  );

  test('a remote folder applies LWW and a remote move lands', () async {
    final apply = SyncApplyRepositoryImpl(db);
    // As replay sees it: decoded from the op's sortable text.
    final hlc = Hlc.parse(fx.nextHlc().toSortableString());
    expect(
      unwrap(
        await apply.upsertFolderRemote(
          id: 'remote-folder',
          sealedName: 'Ravi'.codeUnits,
          sealedRelation: null,
          sealedBirthDate: null,
          sealedPhoto: null,
          createdAt: fx.clock.now(),
          deletedAt: null,
          updatedHlc: hlc,
          originDevice: 'device-bbbbbbbb',
        ),
      ),
      isTrue,
    );
    // The same op again is a no-op (P6).
    expect(
      unwrap(
        await apply.upsertFolderRemote(
          id: 'remote-folder',
          sealedName: 'Other'.codeUnits,
          sealedRelation: null,
          sealedBirthDate: null,
          sealedPhoto: null,
          createdAt: fx.clock.now(),
          deletedAt: null,
          updatedHlc: hlc,
          originDevice: 'device-bbbbbbbb',
        ),
      ),
      isFalse,
    );
    expect(unwrap(await folders.findFolder('remote-folder')).name, 'Ravi');
  });

  test('a v1 database gains folders on open', () async {
    final dir = await Directory.systemTemp.createTemp('dokki_v1_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/vault.db');
    // Today's schema, then rolled back to what v1 was.
    final fresh = AppDatabase(NativeDatabase(file));
    await fresh.customSelect('SELECT 1').get();
    await fresh.customStatement('DROP INDEX ix_entries_folder');
    await fresh.customStatement(
      'ALTER TABLE vault_entries DROP COLUMN folder_id',
    );
    await fresh.customStatement('DROP TABLE folders');
    await fresh.customStatement('PRAGMA user_version = 1');
    await fresh.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final tables = await upgraded
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name = 'folders'",
        )
        .get();
    expect(tables, hasLength(1));
    final columns = await upgraded
        .customSelect('PRAGMA table_info(vault_entries)')
        .get();
    expect(columns.map((c) => c.read<String>('name')), contains('folder_id'));
    final version = await upgraded
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.read<int>('user_version'), upgraded.schemaVersion);
  });
}
