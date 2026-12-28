/// Putting items into a form kit and taking them out: only ever what the
/// user chose, one item to a place.
library;

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';
import 'support/in_memory_entry_repository.dart';

void main() {
  late InMemoryEntryRepository repo;
  late FixedClock clock;
  late CreateEntryUseCase createEntry;
  late KitPlaces places;

  setUp(() {
    repo = InMemoryEntryRepository();
    clock = FixedClock(DateTime.utc(2026, 12, 28));
    final ids = SequenceIds();
    final store = InMemoryBlobStore(ids: ids);
    final context = testContext(clock: clock, ids: ids);
    createEntry = CreateEntryUseCase(
      context: context,
      entries: repo,
      importer: AssetImporter(
        context: context,
        blobStore: store,
        images: FakeImageProcessor(store),
      ),
    );
    places = KitPlaces(context: context, entries: repo);
  });

  tearDown(() => repo.dispose());

  Future<EntryId> add({
    EntryType type = EntryType.photo,
    List<String> tags = const [],
    FolderId? folderId,
  }) async => unwrap(
    await createEntry.execute(
      CreateEntryCommand(
        type: type,
        source: sourceOf(700, 900),
        tags: tags,
        folderId: folderId,
      ),
    ),
  ).id;

  Future<FormKit> kit({FolderId? person, Set<FolderId> own = const {}}) async =>
      FormKit.of(unwrap(await repo.listEntries()), person: person, own: own);

  Future<List<String>> tagsOf(EntryId id) async =>
      unwrap(await repo.findEntry(id)).tags;

  test('put: it is in the kit, and its own tags stay', () async {
    final id = await add(tags: ['studio']);
    unwrap(await places.put(id, KitSlot.photo));
    expect((await kit())[KitSlot.photo]!.id, id);
    expect(visibleTags(await tagsOf(id)), ['studio']);
    // Again: still one mark, not two.
    clock.advance(const Duration(minutes: 1));
    unwrap(await places.put(id, KitSlot.photo));
    expect(await tagsOf(id), hasLength(2));
  });

  test('another one takes the place, and the first does not come back by '
      'itself when that one goes', () async {
    final first = await add();
    final second = await add();
    unwrap(await places.put(first, KitSlot.photo));
    clock.advance(const Duration(days: 1));
    unwrap(await places.put(second, KitSlot.photo));
    expect((await kit())[KitSlot.photo]!.id, second);
    expect(await tagsOf(first), isEmpty);
    unwrap(await places.clear(KitSlot.photo));
    expect((await kit()).ready, 0);
  });

  test(
    'one item may be in two places; emptying one leaves the other',
    () async {
      final id = await add(type: EntryType.document);
      unwrap(await places.put(id, KitSlot.marks12));
      unwrap(await places.put(id, KitSlot.certificate));
      expect((await kit()).placesOf(id), [
        KitSlot.marks12,
        KitSlot.certificate,
      ]);
      unwrap(await places.clear(KitSlot.marks12));
      expect((await kit()).placesOf(id), [KitSlot.certificate]);
    },
  );

  test('somebody else’s kit is left alone', () async {
    final mine = await add();
    final hers = await add(folderId: 'f-asha');
    unwrap(await places.put(mine, KitSlot.photo));
    unwrap(await places.put(hers, KitSlot.photo, person: 'f-asha'));
    expect((await kit())[KitSlot.photo]!.id, mine);
    expect((await kit(person: 'f-asha'))[KitSlot.photo]!.id, hers);
    unwrap(await places.clear(KitSlot.photo, person: 'f-asha'));
    expect((await kit())[KitSlot.photo]!.id, mine);
    expect((await kit(person: 'f-asha')).ready, 0);
  });

  test(
    'my own folder’s kit is mine: one place, however it was chosen',
    () async {
      const own = {'f-me'};
      final before = await add();
      final after = await add(folderId: 'f-me');
      unwrap(await places.put(before, KitSlot.photo, person: 'f-me', own: own));
      clock.advance(const Duration(hours: 1));
      unwrap(await places.put(after, KitSlot.photo, own: own));
      expect(await tagsOf(before), isEmpty);
      expect((await kit(own: own))[KitSlot.photo]!.id, after);
      unwrap(await places.clear(KitSlot.photo, person: 'f-me', own: own));
      expect((await kit(own: own)).ready, 0);
    },
  );

  test('…and stays mine when that folder is deleted', () async {
    final photo = await add(folderId: 'f-me');
    unwrap(
      await places.put(
        photo,
        KitSlot.photo,
        person: 'f-me',
        own: const {'f-me'},
      ),
    );
    // Deleting a person leaves their items in no folder.
    final entry = unwrap(await repo.findEntry(photo));
    final gone = VaultEntrySummary(
      id: entry.id,
      type: entry.type,
      title: entry.title,
      createdAt: entry.createdAt,
      updatedAt: entry.updatedAt,
      assetCount: 1,
      hasOpenConflict: false,
      coverVersionId: null,
      tags: entry.tags,
    );
    expect(FormKit.of([gone])[KitSlot.photo]!.id, photo);
  });

  test('a new item arrives in its place; the one before it leaves', () async {
    final first = await add(tags: [places.tagFor(KitSlot.photo)]);
    clock.advance(const Duration(days: 1));
    final second = await add(tags: [places.tagFor(KitSlot.photo)]);
    unwrap(await places.clear(KitSlot.photo, except: second));
    expect((await kit())[KitSlot.photo]!.id, second);
    expect(await tagsOf(first), isEmpty);
  });

  test('an item that is not there any more says so', () async {
    expect(
      (await places.put('nobody', KitSlot.photo)).errOrNull,
      isA<VaultFailure>(),
    );
  });
}
