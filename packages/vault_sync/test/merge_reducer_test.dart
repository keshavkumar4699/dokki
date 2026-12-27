/// Merge reducer tests (§9.5): LWW upserts, lineage-aware pointer
/// arbitration, deterministic fork outcomes, tombstone-vs-edit, and
/// replay idempotence (P6).
library;

import 'dart:convert';

import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_sync/vault_sync.dart';

import 'support/fakes.dart';

void main() {
  late InMemoryApplyPort apply;
  late InMemorySyncState syncState;
  late FakeClock clock;
  late MergeReducer reducer;

  setUp(() {
    apply = InMemoryApplyPort();
    syncState = InMemorySyncState(apply);
    clock = FakeClock();
    reducer = MergeReducer(
      apply: apply,
      syncState: syncState,
      ids: SequenceIds(),
      clock: clock,
    );
  });

  UpsertEntryOp entryOp(String id, int ms, {String origin = 'dev-a'}) =>
      UpsertEntryOp(
        hlc: hlcAt(ms, 0, origin),
        origin: origin,
        id: id,
        type: 'PHOTO',
        sealedTitleBase64: sealedField('title-$ms'),
        sealedNoteBase64: null,
        sealedTagsBase64: null,
        createdAtMillis: ms,
        deletedAtMillis: null,
      );

  UpsertAssetOp assetOp(
    String id,
    String entryId,
    int ms, {
    String origin = 'dev-a',
  }) => UpsertAssetOp(
    hlc: hlcAt(ms, 0, origin),
    origin: origin,
    id: id,
    entryId: entryId,
    role: 'PRIMARY',
    ordinal: 0,
    createdAtMillis: ms,
  );

  AddVersionOp versionOp(
    String id,
    String assetId,
    String? parent,
    int ms, {
    String origin = 'dev-a',
    int seq = 1,
    int keyEpoch = 1,
  }) => AddVersionOp(
    hlc: hlcAt(ms, 0, origin),
    origin: origin,
    id: id,
    assetId: assetId,
    parentVersionId: parent,
    kind: parent == null ? 'ORIGINAL' : 'DERIVED',
    seq: seq,
    blobId: 'blob-$id',
    recipeJson: null,
    recipeDeterministic: true,
    meta: ImageMeta(
      width: 100,
      height: 80,
      mime: 'image/jpeg',
      plaintextSha256: 'cd' * 32,
      byteSize: 1234,
    ),
    createdAtMillis: ms,
    blobKeyEpoch: keyEpoch,
    blobWrappedDekBase64: base64Encode([1, 2, 3]),
    blobCiphertextSha256: 'ab' * 32,
    blobCiphertextSize: 1300,
  );

  SetCurrentOp currentOp(
    String assetId,
    String versionId,
    int ms, {
    String origin = 'dev-a',
  }) => SetCurrentOp(
    hlc: hlcAt(ms, 0, origin),
    origin: origin,
    assetId: assetId,
    versionId: versionId,
  );

  Future<void> seedEntry() async {
    await reducer.replay([
      entryOp('entry-1', 100),
      assetOp('asset-1', 'entry-1', 100),
      versionOp('v1', 'asset-1', null, 100),
      currentOp('asset-1', 'v1', 100),
    ]);
  }

  test('upserts apply in order and LWW by HLC', () async {
    await seedEntry();
    // Older rename loses; newer wins.
    await reducer.replay([entryOp('entry-1', 50)]);
    expect(apply.entries['entry-1']!.hlc, hlcAt(100, 0, 'dev-a'));
    await reducer.replay([entryOp('entry-1', 200)]);
    expect(apply.entries['entry-1']!.hlc, hlcAt(200, 0, 'dev-a'));
  });

  test('folders are LWW by HLC; a move travels on the entry op', () async {
    UpsertFolderOp folderOp(int ms, {String? name, int? deletedAt}) =>
        UpsertFolderOp(
          hlc: hlcAt(ms, 0, 'dev-b'),
          origin: 'dev-b',
          id: 'folder-1',
          sealedNameBase64: name == null ? null : sealedField(name),
          sealedRelationBase64: null,
          sealedBirthDateBase64: null,
          sealedPhotoBase64: null,
          createdAtMillis: ms,
          deletedAtMillis: deletedAt,
        );
    await reducer.replay([folderOp(100, name: 'Asha')]);
    await reducer.replay([folderOp(90, name: 'stale')]);
    expect(apply.folders['folder-1']!.name, base64Decode(sealedField('Asha')));
    // A newer op without a name keeps it; a deletion sticks.
    await reducer.replay([folderOp(120, deletedAt: 120)]);
    expect(apply.folders['folder-1']!.name, base64Decode(sealedField('Asha')));
    expect(apply.folders['folder-1']!.deletedAt, isNotNull);

    await seedEntry();
    UpsertEntryOp move(int ms, String folder) => UpsertEntryOp(
      hlc: hlcAt(ms, 0, 'dev-b'),
      origin: 'dev-b',
      id: 'entry-1',
      type: 'PHOTO',
      sealedTitleBase64: null,
      sealedNoteBase64: null,
      sealedTagsBase64: null,
      createdAtMillis: ms,
      deletedAtMillis: null,
      folderId: folder,
    );
    await reducer.replay([move(300, 'folder-1')]);
    expect(apply.entries['entry-1']!.folderId, 'folder-1');
    // The title was not part of the move and stays.
    expect(apply.entries['entry-1']!.sealedTitle, isNotNull);
    await reducer.replay([move(400, UpsertEntryOp.noFolder)]);
    expect(apply.entries['entry-1']!.folderId, isNull);
  });

  test(
    'AddVersionOp registers the blob REMOTE_ONLY first (FK order)',
    () async {
      await seedEntry();
      expect(apply.versions, contains('v1'));
      expect(apply.remoteOnlyBlobs, contains('blob-v1'));
    },
  );

  test('a fast-forward pointer move is not a conflict', () async {
    await seedEntry();
    // Peer continues our lineage: v2 derives from v1 and points at it.
    final report = await reducer.replay([
      versionOp('v2', 'asset-1', 'v1', 300, origin: 'dev-b'),
      currentOp('asset-1', 'v2', 300, origin: 'dev-b'),
    ]);
    expect(report.okOrNull!.conflictsRaised, 0);
    final pointer = (await apply.currentPointer('asset-1')).okOrNull;
    expect(pointer!.versionId, 'v2');
    expect(syncState.conflicts, isEmpty);
  });

  test(
    'a fork raises a deterministic conflict and pins both versions',
    () async {
      await seedEntry();
      // Local edit: v7 derives from v1, pointer moves (device a, ms 400).
      await reducer.replay([
        versionOp('v7', 'asset-1', 'v1', 400),
        currentOp('asset-1', 'v7', 400),
      ]);
      // Remote edit (device b): v8 derives from v1 too, ms 350 (older).
      final report = await reducer.replay([
        versionOp('v8', 'asset-1', 'v1', 350, origin: 'dev-b'),
        currentOp('asset-1', 'v8', 350, origin: 'dev-b'),
      ]);
      expect(report.okOrNull!.conflictsRaised, 1);
      // v7 stays current (higher HLC), both versions exist and are pinned.
      final pointer = (await apply.currentPointer('asset-1')).okOrNull;
      expect(pointer!.versionId, 'v7');
      expect(apply.versions.keys, containsAll(['v7', 'v8']));
      expect(
        apply.pins,
        containsAll([
          ('v7', 'CONFLICT', 'asset-1'),
          ('v8', 'CONFLICT', 'asset-1'),
        ]),
      );
      final conflict = syncState.conflicts.values.single;
      expect(conflict.kind, ConflictKind.assetCurrent);
      expect(conflict.provisionalWinner, ConflictWinner.local);
      expect((jsonDecode(conflict.remoteStateJson) as Map)['versionId'], 'v8');
    },
  );

  test('the fork winner is deterministic regardless of arrival side', () async {
    // Mirror of the previous test from the other device's perspective:
    // v8 (ms 350 local) is current; v7 (ms 400) arrives and must win.
    await seedEntry();
    await reducer.replay([
      versionOp('v8', 'asset-1', 'v1', 350, origin: 'dev-b'),
      currentOp('asset-1', 'v8', 350, origin: 'dev-b'),
    ]);
    final report = await reducer.replay([
      versionOp('v7', 'asset-1', 'v1', 400),
      currentOp('asset-1', 'v7', 400),
    ]);
    expect(report.okOrNull!.conflictsRaised, 1);
    final pointer = (await apply.currentPointer('asset-1')).okOrNull;
    expect(pointer!.versionId, 'v7', reason: 'higher HLC wins on both');
    final conflict = syncState.conflicts.values.single;
    expect(conflict.provisionalWinner, ConflictWinner.remote);
  });

  test(
    'replay is idempotent: the same ops twice change nothing (P6)',
    () async {
      await seedEntry();
      final ops = [
        versionOp('v2', 'asset-1', 'v1', 300, origin: 'dev-b'),
        currentOp('asset-1', 'v2', 300, origin: 'dev-b'),
      ];
      await reducer.replay(ops);
      final first = (await apply.currentPointer('asset-1')).okOrNull;
      final second = await reducer.replay(ops);
      expect(second.okOrNull!.applied, 0);
      final pointer = (await apply.currentPointer('asset-1')).okOrNull;
      expect(pointer!.versionId, first!.versionId);
      expect(syncState.conflicts, isEmpty);
    },
  );

  test('a tombstone loses to a causally-newer local edit', () async {
    await seedEntry();
    await reducer.replay([entryOp('entry-1', 500)]); // edit at 500
    final report = await reducer.replay([
      TombstoneOp(
        hlc: hlcAt(400, 0, 'dev-b'),
        origin: 'dev-b',
        entityKind: TombstoneEntityKind.entry,
        entityId: 'entry-1',
      ),
    ]);
    expect(report.okOrNull!.conflictsRaised, 1);
    expect(apply.entries['entry-1']!.deletedAt, isNull);
    expect(
      syncState.conflicts.values.single.kind,
      ConflictKind.tombstoneVsEdit,
    );
  });

  test('a tombstone applies when no newer edit exists', () async {
    await seedEntry();
    await reducer.replay([
      TombstoneOp(
        hlc: hlcAt(400, 0, 'dev-b'),
        origin: 'dev-b',
        entityKind: TombstoneEntityKind.entry,
        entityId: 'entry-1',
      ),
    ]);
    expect(apply.entries['entry-1']!.deletedAt, isNotNull);
  });

  test('reorder applies when newer, ignored when stale', () async {
    await seedEntry();
    await reducer.replay([
      ReorderPagesOp(
        hlc: hlcAt(50, 0, 'dev-b'),
        origin: 'dev-b',
        entryId: 'entry-1',
        assetIds: const ['asset-1'],
      ),
    ]);
    expect(apply.entries['entry-1']!.hlc, hlcAt(100, 0, 'dev-a'));
    await reducer.replay([
      ReorderPagesOp(
        hlc: hlcAt(600, 0, 'dev-b'),
        origin: 'dev-b',
        entryId: 'entry-1',
        assetIds: const ['asset-1'],
      ),
    ]);
    expect(apply.entries['entry-1']!.hlc, hlcAt(600, 0, 'dev-b'));
  });

  test('eviction is idempotent and clears the blob pointer', () async {
    await seedEntry();
    final ops = [
      EvictVersionOp(
        hlc: hlcAt(700, 0, 'dev-b'),
        origin: 'dev-b',
        versionId: 'v1',
      ),
    ];
    await reducer.replay(ops);
    expect(apply.versions['v1']!.evicted, isTrue);
    expect(apply.versions['v1']!.blobId, isNull);
    final second = await reducer.replay(ops);
    expect(second.okOrNull!.applied, 0);
  });

  test(
    'a version sealed under an epoch this device lacks is KeyEpochUnknown',
    () async {
      // Keys were rotated on a peer; this device's keyring stops at 1.
      await reducer.replay([entryOp('e1', 100), assetOp('a1', 'e1', 110)]);
      final result = await reducer.replay([
        versionOp('v1', 'a1', null, 120, keyEpoch: 2),
      ]);
      expect(result.errOrNull, isA<KeyEpochUnknown>());
      expect((result.errOrNull! as KeyEpochUnknown).epoch, 2);
      // Nothing half-applied: no blob row, no version row.
      expect(apply.remoteOnlyBlobs, isEmpty);
      expect(apply.versions, isEmpty);
      // Once the keyring is merged the same ops apply.
      apply.knownEpochs.add(2);
      final again = await reducer.replay([
        versionOp('v1', 'a1', null, 120, keyEpoch: 2),
      ]);
      expect(again.okOrNull!.applied, 1);
      expect(apply.remoteOnlyBlobs, contains('blob-v1'));
    },
  );

  group('an op that comes before the one it needs', () {
    // One commit writes all of these with one timestamp.
    final commit = [
      entryOp('entry-1', 100),
      assetOp('asset-1', 'entry-1', 100),
      versionOp('v1', 'asset-1', null, 100),
      versionOp('v2', 'asset-1', 'v1', 100, seq: 2),
      currentOp('asset-1', 'v2', 100),
    ];

    test('waits for it, whatever the order', () async {
      final report = (await reducer.replay(commit.reversed.toList())).okOrNull!;
      expect(report.deferred, isEmpty);
      expect(report.applied, commit.length);
      expect(apply.assets['asset-1']!.currentVersionId, 'v2');
      expect(apply.versions.keys, ['v1', 'v2']);
    });

    test('is handed back while that one has not arrived', () async {
      final early = [
        assetOp('asset-1', 'entry-1', 100),
        versionOp('v1', 'asset-1', null, 100),
        currentOp('asset-1', 'v1', 100),
        ReorderPagesOp(
          hlc: hlcAt(110, 0, 'dev-a'),
          origin: 'dev-a',
          entryId: 'entry-1',
          assetIds: const ['asset-1'],
        ),
      ];
      final first = (await reducer.replay(early)).okOrNull!;
      expect(first.applied, 0);
      expect(first.deferred.toSet(), early.toSet());
      expect(apply.assets, isEmpty);
      final second = (await reducer.replay([
        ...first.deferred,
        entryOp('entry-1', 100),
      ])).okOrNull!;
      expect(second.deferred, isEmpty);
      expect(apply.assets['asset-1']!.currentVersionId, 'v1');
    });

    test(
      'an eviction of a version nobody has here is not waited for',
      () async {
        final report = (await reducer.replay([
          EvictVersionOp(
            hlc: hlcAt(100, 0, 'dev-b'),
            origin: 'dev-b',
            versionId: 'v-gone',
          ),
        ])).okOrNull!;
        expect(report.deferred, isEmpty);
        expect(report.evictedBlobIds, isEmpty);
      },
    );
  });

  test('going back to an older version on the same phone is no fork', () async {
    await seedEntry();
    final report = await reducer.replay([
      versionOp('v2', 'asset-1', 'v1', 200),
      currentOp('asset-1', 'v2', 200),
      currentOp('asset-1', 'v1', 300), // back to the original …
      versionOp('v3', 'asset-1', 'v1', 400), // … and on from there
      currentOp('asset-1', 'v3', 400),
      currentOp('asset-1', 'v2', 500),
    ]);
    expect(report.okOrNull!.conflictsRaised, 0);
    expect(apply.assets['asset-1']!.currentVersionId, 'v2');
    expect(apply.pins, isEmpty);
  });

  group('deletions', () {
    TombstoneOp deletion(
      int ms,
      String origin, {
      TombstoneEntityKind kind = TombstoneEntityKind.entry,
      String id = 'entry-1',
    }) => TombstoneOp(
      hlc: hlcAt(ms, 0, origin),
      origin: origin,
      entityKind: kind,
      entityId: id,
    );
    const entry = (kind: TombstoneEntityKind.entry, id: 'entry-1');

    test("a phone's own deletion always holds, whatever the clock said when "
        'it edited the item', () async {
      await seedEntry();
      final report = await reducer.replay([
        entryOp('entry-1', 500),
        deletion(400, 'dev-a'),
      ]);
      expect(report.okOrNull!.conflictsRaised, 0);
      expect(apply.entries['entry-1']!.deletedAt, isNotNull);
    });

    test('two phones that deleted the same item agree, and each has said '
        'so', () async {
      await seedEntry();
      final report = await reducer.replay([
        deletion(400, 'dev-a'),
        deletion(300, 'dev-b'),
      ]);
      expect(report.okOrNull!.conflictsRaised, 0);
      expect(syncState.conflicts, isEmpty);
      expect(syncState.acks[entry], {'dev-a', 'dev-b'});
      expect(apply.tombstones[entry]!.originDevice, 'dev-b');
    });

    test('a phone whose deletion lost to an edit here has let go of the item '
        'all the same', () async {
      await seedEntry();
      await reducer.replay([entryOp('entry-1', 500), deletion(400, 'dev-b')]);
      expect(apply.entries['entry-1']!.deletedAt, isNull);
      expect(syncState.acks[entry], {'dev-b'});
    });

    test('a phone that hears of the deletion and the edit together keeps '
        'the item, like the one that made the edit', () async {
      await reducer.replay([
        entryOp('entry-1', 100),
        assetOp('asset-1', 'entry-1', 100),
        versionOp('v1', 'asset-1', null, 100),
        currentOp('asset-1', 'v1', 100),
        deletion(400, 'dev-b'),
        // A page added counts as much as a new title.
        assetOp('asset-2', 'entry-1', 500),
      ]);
      expect(apply.entries['entry-1']!.deletedAt, isNull);
      expect(
        syncState.conflicts.values.single.kind,
        ConflictKind.tombstoneVsEdit,
      );
      expect(apply.tombstones, isEmpty, reason: 'so it is not confirmed');
    });

    test('a page edited after the deletion keeps its document as '
        'well', () async {
      await reducer.replay([
        entryOp('entry-1', 100),
        assetOp('asset-1', 'entry-1', 100),
        versionOp('v1', 'asset-1', null, 100),
        currentOp('asset-1', 'v1', 100),
        deletion(400, 'dev-b'),
        versionOp('v2', 'asset-1', 'v1', 500),
        currentOp('asset-1', 'v2', 500),
      ]);
      expect(apply.entries['entry-1']!.deletedAt, isNull);
      expect(apply.assets['asset-1']!.currentVersionId, 'v2');
    });

    test('also on a phone that had the page before, whether it hears of '
        'the edit first or of both at once', () async {
      await reducer.replay([
        for (final n in [1, 2]) ...[
          entryOp('entry-$n', 100),
          assetOp('asset-$n', 'entry-$n', 100),
          versionOp('v$n', 'asset-$n', null, 100),
          currentOp('asset-$n', 'v$n', 100),
        ],
      ]);

      await reducer.replay([
        versionOp('v1-turned', 'asset-1', 'v1', 500),
        currentOp('asset-1', 'v1-turned', 500),
      ]);
      await reducer.replay([deletion(400, 'dev-b')]);
      expect(apply.entries['entry-1']!.deletedAt, isNull);

      await reducer.replay([
        deletion(400, 'dev-b', id: 'entry-2'),
        versionOp('v2-turned', 'asset-2', 'v2', 500),
        currentOp('asset-2', 'v2-turned', 500),
      ]);
      expect(apply.entries['entry-2']!.deletedAt, isNull);
      expect(apply.tombstones, isEmpty);
    });

    test('an edit by a phone that let go of the item later saves '
        'nothing', () async {
      final report = await reducer.replay([
        entryOp('entry-1', 100),
        deletion(400, 'dev-b'),
        entryOp('entry-1', 500),
        deletion(600, 'dev-a'),
      ]);
      expect(report.okOrNull!.conflictsRaised, 0);
      expect(apply.entries['entry-1']!.deletedAt, isNotNull);

      await reducer.replay([
        entryOp('entry-2', 100),
        deletion(400, 'dev-b', id: 'entry-2'),
        entryOp('entry-2', 500),
        AckTombstonesOp(
          hlc: hlcAt(600, 0, 'dev-a'),
          origin: 'dev-a',
          entities: const [(kind: TombstoneEntityKind.entry, id: 'entry-2')],
        ),
      ]);
      expect(apply.entries['entry-2']!.deletedAt, isNotNull);
      expect(syncState.conflicts, isEmpty);
    });

    test('an acknowledgement is noted for the phone that wrote it, and '
        'deletes nothing here', () async {
      await seedEntry();
      await reducer.replay([
        AckTombstonesOp(
          hlc: hlcAt(600, 0, 'dev-b'),
          origin: 'dev-b',
          entities: const [entry],
        ),
      ]);
      expect(syncState.acks[entry], {'dev-b'});
      expect(apply.entries['entry-1']!.deletedAt, isNull);
    });

    test('an edit that arrives after the deletion does not bring the item '
        'back', () async {
      await seedEntry();
      await reducer.replay([deletion(400, 'dev-b')]);
      await reducer.replay([entryOp('entry-1', 500)]);
      expect(apply.entries['entry-1']!.deletedAt, isNotNull);
    });

    test('a version of a page that is purged here leaves nothing but its '
        'file to delete', () async {
      apply.purgedAssets.add('asset-1');
      final report = (await reducer.replay([
        versionOp('v9', 'asset-1', 'v1', 700, origin: 'dev-b', keyEpoch: 9),
        currentOp('asset-1', 'v9', 700, origin: 'dev-b'),
      ])).okOrNull!;
      expect(report.applied, 0);
      expect(report.deferred, isEmpty, reason: 'nothing it could wait for');
      expect(apply.versions, isEmpty);
      expect(apply.remoteOnlyBlobs, isEmpty);
      expect(apply.orphanBlobs, {('asset-1', 'blob-v9')});
    });
  });

  test('unknown ops are skipped without side effects', () async {
    final report = await reducer.replay([
      UnknownSyncOp(
        hlc: hlcAt(800, 0, 'dev-z'),
        origin: 'dev-z',
        opSchemaVersion: 99,
        rawJson: const {'op': 'shareEntry', 'id': 'e9'},
      ),
    ]);
    expect(report.okOrNull!.skipped, 1);
    expect(apply.entries, isEmpty);
  });
}
