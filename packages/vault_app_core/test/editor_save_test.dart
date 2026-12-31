/// `SaveEditorUseCase`: nothing reaches the vault before Save. A new entry
/// is made of baked captures (the edited image is the ORIGINAL, the raw
/// shot gone); an existing entry commits kept pages' edits as versions,
/// adds new pages, and takes the editor's page order.
library;

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';
import 'support/in_memory_entry_repository.dart';

void main() {
  late InMemoryEntryRepository repo;
  late InMemoryBlobStore store;
  late FakeImageProcessor images;
  late VaultContext context;
  late AssetImporter importer;
  late StartEditSessionUseCase start;
  late SaveEditorUseCase save;

  setUp(() {
    repo = InMemoryEntryRepository();
    final ids = SequenceIds();
    store = InMemoryBlobStore(ids: ids);
    images = FakeImageProcessor(store);
    context = testContext(ids: ids);
    importer = AssetImporter(
      context: context,
      blobStore: store,
      images: images,
    );
    final services = VersionServices(
      context: context,
      entries: repo,
      blobStore: store,
      images: images,
      thumbnails: FakeThumbnailProvider(),
    );
    start = StartEditSessionUseCase(services: services);
    save = SaveEditorUseCase(
      context: context,
      entries: repo,
      importer: importer,
      blobStore: store,
      images: images,
    );
  });

  tearDown(() => repo.dispose());

  Future<EditorPage> capture(
    int w,
    int h, {
    AssetRole role = AssetRole.page,
  }) async {
    final sealed = unwrap(await importer.seal(sourceOf(w, h)));
    return EditorPage.capture(sealed, role: role);
  }

  Future<EditSession> open(EditorPage page) async {
    final session = page.asset == null
        ? unwrap(await start.executeOnCapture(page.capture!))
        : unwrap(await start.execute(page.asset!.id));
    page.session = session;
    return session;
  }

  test('a new document is made only on save, edits baked in, raw shots '
      'gone', () async {
    final first = await capture(400, 300);
    final second = await capture(300, 400);
    (await open(second)).add(const RotateOp(1));
    final raw = {first.capture!.blob.id, second.capture!.blob.id};
    expect(unwrap(await repo.listEntries()), isEmpty);

    final saved = unwrap(
      await save.createEntry(
        type: EntryType.document,
        title: 'Untitled document',
        pages: [first, second],
      ),
    );
    final pages = saved.entry.liveAssets.toList();
    expect(pages, hasLength(2));
    expect(saved.failed, isEmpty);
    // One version each: the baked result IS the original.
    for (final page in pages) {
      expect(page.versions, hasLength(1));
      expect(page.currentVersion!.isOriginal, isTrue);
    }
    final turned = pages[1].currentVersion!.meta;
    expect((turned.width, turned.height), (400, 300));
    // The untouched page kept its capture; the turned one's raw shot and
    // every scratch preview are gone.
    expect(store.blobs.containsKey(first.capture!.blob.id), isTrue);
    expect(store.blobs.containsKey(second.capture!.blob.id), isFalse);
    expect(raw.intersection(store.blobs.keys.toSet()), {
      first.capture!.blob.id,
    });
    expect(store.blobs, hasLength(2));
  });

  test("a new entry can go straight into a person's folder", () async {
    final person = unwrap(
      await FolderUseCases(
        context: context,
        folders: repo,
        importer: importer,
        blobStore: store,
        images: images,
      ).create(name: 'Asha'),
    );
    final saved = unwrap(
      await save.createEntry(
        type: EntryType.photo,
        pages: [await capture(400, 300, role: AssetRole.primary)],
        folderId: person.id,
      ),
    );
    expect(saved.entry.folderId, person.id);
  });

  test('an existing document: kept edits become versions, a new page lands '
      'where it was put', () async {
    final doc = unwrap(
      await CreateEntryUseCase(
        context: context,
        entries: repo,
        importer: importer,
      ).execute(
        CreateEntryCommand(
          type: EntryType.document,
          source: sourceOf(400, 300),
          extraPages: [sourceOf(400, 300)],
        ),
      ),
    );
    final kept = doc.liveAssets.toList();
    final pages = [
      EditorPage.existing(kept[0]),
      await capture(500, 300),
      EditorPage.existing(kept[1]),
    ];
    (await open(pages[0])).add(const RotateOp(1));

    final saved = unwrap(await save.saveEntry(doc, pages));
    expect(saved.failed, isEmpty);
    final after = saved.entry.liveAssets.toList();
    expect(after, hasLength(3));
    expect(after[0].id, kept[0].id);
    expect(after[2].id, kept[1].id);
    expect(after.map((a) => a.ordinal), [0, 1, 2]);
    // The edited page has its derived version, the new page one ORIGINAL.
    expect(after[0].versions, hasLength(2));
    expect(after[1].versions, hasLength(1));
    expect(after[1].currentVersion!.meta.width, 500);
    expect(after[2].versions, hasLength(1));
  });

  test('an ID gains its back as a side, not a page', () async {
    final id = unwrap(
      await CreateEntryUseCase(
        context: context,
        entries: repo,
        importer: importer,
      ).execute(
        CreateEntryCommand(type: EntryType.id, source: sourceOf(400, 250)),
      ),
    );
    final saved = unwrap(
      await save.saveEntry(id, [
        EditorPage.existing(id.liveAssets.single),
        await capture(400, 250, role: AssetRole.idBack),
      ]),
    );
    expect(saved.entry.liveAssets.map((a) => a.role), [
      AssetRole.idFront,
      AssetRole.idBack,
    ]);
  });

  test('pages that turn out to be a card are its sides, and back', () async {
    final card = unwrap(
      await save.createEntry(
        type: EntryType.id,
        title: 'Aadhaar',
        pages: [await capture(400, 300), await capture(400, 301)],
      ),
    );
    expect(card.failed, isEmpty);
    expect(
      [for (final side in card.entry.liveAssets) side.role],
      [AssetRole.idFront, AssetRole.idBack],
    );

    final paper = unwrap(
      await save.createEntry(
        type: EntryType.document,
        title: '10th marksheet',
        pages: [
          await capture(400, 300, role: AssetRole.idFront),
          await capture(400, 301, role: AssetRole.idBack),
        ],
      ),
    );
    expect(paper.failed, isEmpty);
    expect(
      [
        for (final page in paper.entry.liveAssets)
          (page.role, page.ordinal, page.currentVersion!.meta.height),
      ],
      [(AssetRole.page, 0, 300), (AssetRole.page, 1, 301)],
    );
  });

  test('discarding leaves no capture and no scratch behind', () async {
    final pages = [await capture(400, 300), await capture(400, 300)];
    await open(pages[0]);
    await open(pages[1]);
    expect(store.blobs, isNotEmpty);
    await save.discard(pages);
    expect(store.blobs, isEmpty);
    expect(unwrap(await repo.listEntries()), isEmpty);
  });

  test('a capture session is never saved by itself', () async {
    final page = await capture(400, 300);
    final session = await open(page);
    expect(session.isCapture, isTrue);
    await expectLater(session.save(), throwsStateError);
    await save.discard([page]);
  });
}
