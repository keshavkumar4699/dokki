/// What a peer's ops do to a real database that has a history of its own
/// (§9.5): a deletion holds whatever order the ops arrive in, and none of
/// them trips one of the database's own rules (I2, I3, I6) — that would
/// fail the same sync cycle again and again.
library;

import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_persistence/vault_persistence.dart';

import 'support/fixtures.dart';

const deviceB = 'device-bbbbbbbb';

void main() {
  late AppDatabase db;
  late Fixtures fx;
  late EntryRepositoryImpl entries;
  late SyncStateRepositoryImpl sync;
  late SyncApplyRepositoryImpl apply;

  setUp(() async {
    db = await openTestDb();
    fx = Fixtures();
    entries = EntryRepositoryImpl(db, activeKeyEpoch: () => 1);
    sync = SyncStateRepositoryImpl(db);
    apply = SyncApplyRepositoryImpl(db);
    unwrap(
      await sync.upsertPeerDevice(id: deviceB, label: '', now: fx.clock.now()),
    );
  });

  tearDown(() => db.close());

  Future<bool> hearOfEntry(EntryId id, {String type = 'DOCUMENT'}) async =>
      unwrap(
        await apply.upsertEntryRemote(
          id: id,
          type: type,
          sealedTitle: null,
          sealedNote: null,
          sealedTags: null,
          createdAt: fx.clock.now(),
          deletedAt: null,
          updatedHlc: fx.nextHlc(),
          originDevice: deviceB,
        ),
      );

  Future<bool> hearOfAsset(
    AssetId id,
    EntryId entryId, {
    AssetRole role = AssetRole.page,
    int ordinal = 0,
    DateTime? createdAt,
  }) async => unwrap(
    await apply.upsertAssetRemote(
      id: id,
      entryId: entryId,
      role: role.dbValue,
      ordinal: ordinal,
      createdAt: createdAt ?? fx.clock.now(),
      deletedAt: null,
      updatedHlc: fx.nextHlc(),
      originDevice: deviceB,
    ),
  );

  /// A version of [assetId] with a file of its own, `blob-<id>`.
  Future<void> hearOfVersion(
    VersionId id,
    AssetId assetId, {
    VersionId? parent,
  }) async {
    unwrap(
      await apply.markBlobRemoteOnly(
        blobId: 'blob-$id',
        assetId: assetId,
        keyEpoch: 1,
        plaintextSize: 10,
        plaintextSha256: 'cd' * 32,
        ciphertextSha256: 'ab' * 32,
        now: fx.clock.now(),
      ),
    );
    unwrap(
      await apply.addVersionRemote(
        id: id,
        assetId: assetId,
        parentVersionId: parent,
        kind: (parent == null ? VersionKind.original : VersionKind.derived)
            .dbValue,
        seq: parent == null ? 0 : 1,
        blobId: 'blob-$id',
        recipeJson: parent == null ? null : '[]',
        recipeDeterministic: true,
        width: 1,
        height: 1,
        mime: 'image/jpeg',
        plaintextSha256: 'cd' * 32,
        plaintextSize: 10,
        createdAt: fx.clock.now(),
        createdHlc: fx.nextHlc(),
        originDevice: deviceB,
        evictedAt: null,
      ),
    );
  }

  Future<void> makeCurrent(AssetId assetId, VersionId versionId) async =>
      unwrap(
        await apply.setCurrentRemote(
          assetId: assetId,
          versionId: versionId,
          hlc: fx.nextHlc(),
        ),
      );

  /// An asset with its original, as one commit on the other phone.
  Future<void> hearOfNewAsset(
    AssetId id,
    EntryId entryId, {
    AssetRole role = AssetRole.page,
    int ordinal = 0,
    DateTime? createdAt,
  }) async {
    expect(
      await hearOfAsset(
        id,
        entryId,
        role: role,
        ordinal: ordinal,
        createdAt: createdAt,
      ),
      isTrue,
    );
    await hearOfVersion('v-$id', id);
    await makeCurrent(id, 'v-$id');
  }

  Future<void> hearOfDeletion(TombstoneEntityKind kind, String id) async =>
      unwrap(
        await apply.applyTombstoneRemote(
          entityKind: kind,
          entityId: id,
          deletedHlc: fx.nextHlc(),
          originDevice: deviceB,
          purgeAfter: fx.clock.now().add(tombstoneTtl),
        ),
      );

  Future<void> purge(TombstoneEntityKind kind, String id) async =>
      unwrap(await sync.purgeTombstonedEntity(kind, id, now: fx.clock.now()));

  Future<EntityStanding> entryStanding(EntryId id) async =>
      unwrap(await apply.entryStanding(id));

  Future<EntityStanding> assetStanding(AssetId id) async =>
      unwrap(await apply.assetStanding(id));

  Future<List<EntryId>> visible() async => [
    for (final entry in unwrap(await entries.listEntries())) entry.id,
  ];

  group('a deletion holds', () {
    test('when it is known before the item it is about', () async {
      await hearOfDeletion(TombstoneEntityKind.entry, 'entry-1');
      await hearOfDeletion(TombstoneEntityKind.asset, 'page-2');
      expect(await entryStanding('entry-1'), EntityStanding.unknown);

      expect(await hearOfEntry('entry-1'), isTrue);
      expect(await hearOfEntry('entry-2'), isTrue);
      await hearOfNewAsset('page-1', 'entry-2');
      await hearOfNewAsset('page-2', 'entry-2', ordinal: 1);
      expect(await entryStanding('entry-1'), EntityStanding.present);
      expect(await visible(), ['entry-2']);
      expect(
        [for (final a in unwrap(await entries.listAssets('entry-2'))) a.id],
        ['page-1'],
      );
    });

    test('after the purge: neither the item comes back, nor a page that a '
        'phone added to it before it knew', () async {
      await hearOfEntry('entry-1');
      await hearOfAsset('page-1', 'entry-1');
      await hearOfVersion('v0', 'page-1');
      await makeCurrent('page-1', 'v0');
      await hearOfDeletion(TombstoneEntityKind.entry, 'entry-1');
      await purge(TombstoneEntityKind.entry, 'entry-1');
      expect(await entryStanding('entry-1'), EntityStanding.purged);
      expect(await assetStanding('page-1'), EntityStanding.purged);

      expect(await hearOfEntry('entry-1'), isFalse);
      expect(await hearOfAsset('page-1', 'entry-1'), isFalse);
      expect(await assetStanding('page-late'), EntityStanding.unknown);
      expect(await hearOfAsset('page-late', 'entry-1'), isFalse);
      expect(await assetStanding('page-late'), EntityStanding.purged);
      expect(unwrap(await entries.listEntries(includeDeleted: true)), isEmpty);

      // Its file is garbage from the start, under the same deletion.
      unwrap(
        await apply.noteOrphanBlob(assetId: 'page-late', blobId: 'blob-late'),
      );
      unwrap(
        await sync.recordTombstoneAcks(deviceB, [
          (kind: TombstoneEntityKind.entry, id: 'entry-1'),
        ]),
      );
      final file = unwrap(
        await sync.remoteGarbage(),
      ).singleWhere((f) => f.blobId == 'blob-late');
      expect(file.entryId, 'entry-1');
      expect(file.confirmedBy, {deviceB});
    });

    test('for a page whose document never got here', () async {
      await hearOfDeletion(TombstoneEntityKind.asset, 'page-1');
      await purge(TombstoneEntityKind.asset, 'page-1');
      expect(await assetStanding('page-1'), EntityStanding.purged);
      await hearOfEntry('entry-1');
      expect(await hearOfAsset('page-1', 'entry-1'), isFalse);
    });

    test('and a second one changes nothing', () async {
      await hearOfEntry('entry-1');
      await hearOfDeletion(TombstoneEntityKind.entry, 'entry-1');
      final first = unwrap(
        await sync.findTombstone(TombstoneEntityKind.entry, 'entry-1'),
      )!;
      fx.clock.advance(const Duration(days: 1));
      await hearOfDeletion(TombstoneEntityKind.entry, 'entry-1');
      final now = unwrap(
        await sync.findTombstone(TombstoneEntityKind.entry, 'entry-1'),
      )!;
      expect(now.deletedHlc, first.deletedHlc);
      expect(now.purgeAfter, first.purgeAfter);
    });
  });

  test('every edit of an item is noted: of its details, its pages, their '
      'versions, and what was taken out of it', () async {
    Future<Iterable<Hlc>> editsSince(Hlc then) async => unwrap(
      await apply.entryEdits('entry-1'),
    ).stamps.where((at) => at.isAfter(then));
    Future<Hlc> noted(String what, Future<void> Function() edit) async {
      final before = fx.nextHlc();
      await edit();
      expect(await editsSince(before), isNotEmpty, reason: what);
      return before;
    }

    await noted('its details', () => hearOfEntry('entry-1'));
    await noted('a page', () => hearOfAsset('page-1', 'entry-1'));
    await noted('a version', () => hearOfVersion('v0', 'page-1'));
    await noted('the one in use', () => makeCurrent('page-1', 'v0'));
    await hearOfNewAsset('page-2', 'entry-1', ordinal: 1);
    await noted(
      'the order',
      () async => unwrap(
        await apply.reorderPagesRemote(
          entryId: 'entry-1',
          order: const ['page-2', 'page-1'],
          hlc: fx.nextHlc(),
        ),
      ),
    );
    final before = await noted(
      'a page taken out',
      () => hearOfDeletion(TombstoneEntityKind.asset, 'page-2'),
    );
    await purge(TombstoneEntityKind.asset, 'page-2');
    expect(await editsSince(before), isNotEmpty, reason: 'and purged');
    expect(unwrap(await apply.entryEdits('entry-1')).assets, {'page-1'});

    final unknown = unwrap(await apply.entryEdits('entry-2'));
    expect(unknown.assets, isEmpty);
    expect(unknown.stamps, isEmpty);
  });

  group('two phones filled the same place (I6)', () {
    test('a page goes to the end', () async {
      final doc = unwrap(
        await entries.createEntry(fx.newEntry(EntryType.document)),
      );
      await hearOfNewAsset('theirs', doc.id);
      expect(
        [
          for (final a in unwrap(await entries.listAssets(doc.id)))
            (a.id, a.ordinal),
        ],
        [(doc.assets.single.id, 0), ('theirs', 1)],
      );
    });

    test('of two front sides the newer one shows, on every phone', () async {
      final card = unwrap(await entries.createEntry(fx.newEntry(EntryType.id)));
      final mine = card.assets.single;
      Future<List<AssetId>> shown() async => [
        for (final a in unwrap(await entries.listAssets(card.id))) a.id,
      ];

      await hearOfNewAsset(
        'older',
        card.id,
        role: AssetRole.idFront,
        createdAt: fx.clock.now().subtract(const Duration(hours: 1)),
      );
      expect(await shown(), [mine.id]);
      await hearOfNewAsset(
        'newer',
        card.id,
        role: AssetRole.idFront,
        createdAt: fx.clock.now().add(const Duration(hours: 1)),
      );
      expect(await shown(), ['newer']);
      // Hidden, not lost.
      expect(await assetStanding(mine.id), EntityStanding.present);
      expect(await assetStanding('older'), EntityStanding.present);
    });
  });

  group('a file stays with what needs it', () {
    setUp(() async {
      await hearOfEntry('entry-1', type: 'PHOTO');
      await hearOfAsset('asset-1', 'entry-1', role: AssetRole.primary);
      await hearOfVersion('v0', 'asset-1');
      await hearOfVersion('v1', 'asset-1', parent: 'v0');
      await makeCurrent('asset-1', 'v1');
    });

    Future<BlobId?> evict(VersionId id) async =>
        unwrap(await apply.evictVersionRemote(id, evictedAt: fx.clock.now()));

    test('an original and the version in use are not evicted', () async {
      expect(await evict('v0'), isNull); // I2
      expect(await evict('v1'), isNull); // I3
      expect(await evict('nobody-knows'), isNull);
    });

    test('an older edit is, once', () async {
      await hearOfVersion('v2', 'asset-1', parent: 'v1');
      await makeCurrent('asset-1', 'v2');
      expect(await evict('v1'), 'blob-v1');
      expect(await evict('v1'), isNull);
      // A version without its file does not become current again.
      await makeCurrent('asset-1', 'v1');
      expect(unwrap(await apply.currentPointer('asset-1'))!.versionId, 'v2');
    });

    test("another asset's version does not become current", () async {
      await hearOfEntry('entry-2', type: 'PHOTO');
      await hearOfAsset('asset-2', 'entry-2', role: AssetRole.primary);
      await makeCurrent('asset-2', 'v1');
      expect(unwrap(await apply.currentPointer('asset-2')), isNull);
    });
  });

  test('an order of pages covers those it does not know', () async {
    await hearOfEntry('entry-1');
    for (final (i, id) in ['a', 'b', 'c', 'd'].indexed) {
      await hearOfNewAsset(id, 'entry-1', ordinal: i);
    }
    await hearOfDeletion(TombstoneEntityKind.asset, 'b');
    unwrap(
      await apply.reorderPagesRemote(
        entryId: 'entry-1',
        order: ['c', 'b', 'a', 'never-came'],
        hlc: fx.nextHlc(),
      ),
    );
    expect(
      [
        for (final a in unwrap(await entries.listAssets('entry-1')))
          (a.id, a.ordinal),
      ],
      [('c', 0), ('a', 1), ('d', 2)],
    );
  });
}
