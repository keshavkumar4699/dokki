/// `KeyEpochRepositoryImpl`: the `key_epochs` mirror must be re-insertable
/// while blobs reference it (the keyring file is re-mirrored on every open).
library;

import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_persistence/vault_persistence.dart';

import 'support/fixtures.dart';

void main() {
  test(
    're-inserting a referenced epoch upserts instead of replacing',
    () async {
      final db = await openTestDb(); // inserts epoch 1
      addTearDown(db.close);
      final repo = EntryRepositoryImpl(db, activeKeyEpoch: () => 1);
      final fx = Fixtures();
      unwrap(await repo.createEntry(fx.newEntry(EntryType.photo)));

      final epochs = KeyEpochRepositoryImpl(db);
      final again = await epochs.insertEpoch(
        KeyEpoch(
          epoch: 1,
          createdAt: DateTime.utc(2026),
          wrapAlgorithm: 'TEST',
          wrappedMkDevice: const [9, 9, 9],
          keystoreAlias: 'test.kek.1',
          strongbox: true,
        ),
      );
      expect(again.isOk, isTrue, reason: '${again.errOrNull?.cause}');
      final rows = unwrap(await epochs.loadEpochs());
      expect(rows.single.wrappedMkDevice, [9, 9, 9]);
      expect(rows.single.strongbox, isTrue);
    },
  );

  test('a blob row cannot move to an epoch the mirror does not carry yet '
      '(why rotation mirrors the keyring before the first rewrap)', () async {
    final db = await openTestDb(); // inserts epoch 1
    addTearDown(db.close);
    final repo = EntryRepositoryImpl(db, activeKeyEpoch: () => 1);
    final fx = Fixtures();
    final entry = unwrap(await repo.createEntry(fx.newEntry(EntryType.photo)));
    final blobId = entry.assets.single.currentVersion!.blobId!;
    final blobs = BlobEpochRepositoryImpl(db);
    expect(unwrap(await blobs.countBelowEpoch(2)), 1);

    // The keyring file already knows epoch 2; the table does not.
    final tooEarly = await blobs.updateBlobEpoch(
      blobId,
      toEpoch: 2,
      wrappedDek: const [4, 5, 6],
    );
    expect(tooEarly.isErr, isTrue, reason: 'foreign key to key_epochs');
    expect(unwrap(await blobs.countBelowEpoch(2)), 1);

    // Mirrored first, the same update lands.
    unwrap(
      await KeyEpochRepositoryImpl(db).insertEpoch(
        KeyEpoch(
          epoch: 2,
          createdAt: DateTime.utc(2026, 2),
          wrapAlgorithm: 'TEST',
          wrappedMkDevice: const [7, 7, 7],
          keystoreAlias: 'test.kek.2',
          strongbox: false,
        ),
      ),
    );
    final moved = await blobs.updateBlobEpoch(
      blobId,
      toEpoch: 2,
      wrappedDek: const [4, 5, 6],
    );
    expect(moved.isOk, isTrue, reason: '${moved.errOrNull?.cause}');
    expect(unwrap(await blobs.countBelowEpoch(2)), 0);
  });
}
