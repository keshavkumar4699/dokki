/// What this phone remembers about the user's copies.
library;

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';
import 'support/in_memory_entry_repository.dart';

final class _Choices implements DeviceChoicesRepository {
  final Map<String, String> kept = {};

  @override
  Future<Result<Map<String, String>, VaultFailure>> loadChoices() async =>
      Ok(kept);

  @override
  Future<Result<void, VaultFailure>> saveChoice(
    String key,
    String? value,
  ) async {
    value == null ? kept.remove(key) : kept[key] = value;
    return const Ok(null);
  }
}

void main() {
  test('everything comes back as it was kept', () async {
    final memory = CopyMemory(choices: _Choices());
    expect((await memory.load()).size, CopyHabits.usualSize);
    await memory.keep(
      const CopyHabits(
        size: KitSize.images(300),
        purpose: 'Only for KYC',
        words: 'True copy',
        without: {StampLine.date},
        names: {'me': 'ANITA SHARMA', 'folder-1': 'RAVI SHARMA'},
        signatures: {'me': 'entry-7'},
      ),
    );
    final habits = await memory.load();
    expect(habits.size, const KitSize.images(300));
    expect(habits.purpose, 'Only for KYC');
    expect(habits.words, 'True copy');
    expect(habits.without, {StampLine.date});
    expect(habits.names, {'me': 'ANITA SHARMA', 'folder-1': 'RAVI SHARMA'});
    expect(habits.signatures, {'me': 'entry-7'});
    // One thing changed leaves the rest.
    await memory.keep(habits.copyWith(purpose: 'Only for exam form'));
    final later = await memory.load();
    expect(later.purpose, 'Only for exam form');
    expect(later.names, hasLength(2));
  });

  test('what cannot be read is as if it was never chosen', () {
    for (final text in [null, '', 'nonsense', '[]', '{"size":7,"names":"x"}']) {
      final habits = CopyHabits.decode(text);
      expect(habits.size, CopyHabits.usualSize);
      expect(habits.purpose, isNull);
      expect(habits.names, isEmpty);
      expect(habits.without, isEmpty);
    }
  });

  group('a signature’s ink', () {
    late InMemoryEntryRepository repo;
    late InMemoryBlobStore store;
    late FakeImageProcessor images;
    late SignatureInk ink;
    late VaultEntry signature;

    setUp(() async {
      repo = InMemoryEntryRepository();
      final ids = SequenceIds();
      store = InMemoryBlobStore(ids: ids);
      images = FakeImageProcessor(store);
      final context = testContext(ids: ids);
      final services = VersionServices(
        context: context,
        entries: repo,
        blobStore: store,
        images: images,
        thumbnails: FakeThumbnailProvider(),
      );
      signature = unwrap(
        await CreateEntryUseCase(
          context: context,
          entries: repo,
          importer: AssetImporter(
            context: context,
            blobStore: store,
            images: images,
          ),
        ).execute(
          CreateEntryCommand(
            type: EntryType.signature,
            source: sourceOf(900, 300),
          ),
        ),
      );
      ink = SignatureInk(
        resolver: ExportSourceResolverImpl(
          entries: repo,
          rematerialize: RematerializeVersionUseCase(services),
        ),
        blobStore: store,
        images: images,
      );
    });

    tearDown(() => repo.dispose());

    test('is the signature on pure white, and no copy of it stays', () async {
      final before = {...store.blobs.keys};
      final bytes = unwrap(
        await ink.of(signature.assets.single.currentVersionId),
      );
      expect(FakeImageProcessor.decode(bytes).$3, 'filter;');
      expect(images.applied.last, DocumentFilter.cleanInk.ops);
      expect(store.blobs.keys.toSet(), before);
    });

    test('of a picture that is not there is a failure', () async {
      expect((await ink.of('nope')).isErr, isTrue);
    });
  });
}
