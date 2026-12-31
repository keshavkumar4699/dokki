/// Reading a page in the vault and a capture before it is (2026-12-28).
library;

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';
import 'support/in_memory_entry_repository.dart';

final class _Reader implements TextReader {
  final asked = <String>[];
  VaultFailure? fails;

  @override
  Future<Result<List<PaperLine>, VaultFailure>> read(
    BlobHandle source, {
    CancellationToken? cancel,
  }) async {
    asked.add(source.token);
    if (fails case final failure?) {
      return Err(failure);
    }
    const text = 'AAAPA1234A';
    return Ok([
      PaperLine(
        text: text,
        sure: List.filled(text.length, 1),
        rivals: ' ' * text.length,
        rivalSure: List.filled(text.length, 0),
        at: [for (var i = 0; i < text.length; i++) (i + 0.5) / text.length],
        place: Quad.fullFrame,
      ),
    ]);
  }
}

void main() {
  late InMemoryEntryRepository repo;
  late InMemoryBlobStore store;
  late VersionServices services;
  late AssetImporter importer;
  late ExportSourceResolver resolver;
  late _Reader reader;
  late Asset asset;

  setUp(() async {
    repo = InMemoryEntryRepository();
    final ids = SequenceIds();
    store = InMemoryBlobStore(ids: ids);
    final images = FakeImageProcessor(store);
    final context = testContext(ids: ids);
    services = VersionServices(
      context: context,
      entries: repo,
      blobStore: store,
      images: images,
      thumbnails: FakeThumbnailProvider(),
    );
    importer = AssetImporter(
      context: context,
      blobStore: store,
      images: images,
    );
    final entry = unwrap(
      await CreateEntryUseCase(
        context: context,
        entries: repo,
        importer: importer,
      ).execute(
        CreateEntryCommand(type: EntryType.id, source: sourceOf(400, 300)),
      ),
    );
    asset = entry.assets.single;
    resolver = ExportSourceResolverImpl(
      entries: repo,
      rematerialize: RematerializeVersionUseCase(services),
    );
    reader = _Reader();
  });

  tearDown(() => repo.dispose());

  ReadPaperUseCase reading({bool can = true}) => ReadPaperUseCase(
    reader: can ? reader : null,
    blobStore: store,
    resolver: resolver,
  );

  test(
    'a page is read as the user sees it, its latest edit included',
    () async {
      asset = unwrap(
        await CommitEditUseCase(
          services,
        ).execute(asset.id, const EditRecipe([RotateOp(1)])),
      );
      final text = unwrap(await reading().page(asset.currentVersionId));

      expect(reader.asked, [asset.currentVersion!.blobId]);
      expect(text.details.single.kind, DetailKind.pan);
    },
  );

  test('a version whose bytes were let go is made again and read', () async {
    final ids = <VersionId>[];
    for (var i = 0; i < 7; i++) {
      asset = unwrap(
        await CommitEditUseCase(
          services,
        ).execute(asset.id, const EditRecipe([RotateOp(1)])),
      );
      ids.add(asset.currentVersionId);
    }
    expect(
      asset.versions.firstWhere((v) => v.id == ids.first).isEvicted,
      isTrue,
    );

    expect(unwrap(await reading().page(ids.first)).isEmpty, isFalse);
  });

  test('a capture is read before anything of it is saved', () async {
    final capture = unwrap(await importer.seal(sourceOf(300, 200)));

    final text = unwrap(await reading().capture(capture));

    expect(reader.asked, [capture.blob.id]);
    expect(text.lines.single.text, 'AAAPA1234A');
  });

  test('where nothing can read, there is nothing to see', () async {
    expect(reading(can: false).canRead, isFalse);
    expect(
      unwrap(await reading(can: false).page(asset.currentVersionId)).isEmpty,
      isTrue,
    );
  });

  test('a failure stays one, and a reading called off never starts', () async {
    reader.fails = const ImageProcessingFailed('read: out of memory');
    expect(
      unwrapErr(await reading().page(asset.currentVersionId)),
      isA<ImageProcessingFailed>(),
    );
    reader.asked.clear();
    final cancel = CancellationToken()..cancel();
    expect(
      unwrapErr(await reading().page(asset.currentVersionId, cancel: cancel)),
      isA<OperationCancelled>(),
    );
    expect(reader.asked, isEmpty);
  });
}
