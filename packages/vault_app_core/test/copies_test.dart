/// What a copy is made of (2026-12-28): the pictures of one item or
/// several, how they are put together, and the requests they leave as.
library;

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';
import 'support/in_memory_entry_repository.dart';

void main() {
  late InMemoryEntryRepository repo;
  late CreateEntryUseCase create;
  late AddAssetUseCase add;

  setUp(() {
    repo = InMemoryEntryRepository();
    final ids = SequenceIds();
    final store = InMemoryBlobStore(ids: ids);
    final images = FakeImageProcessor(store);
    final context = testContext(ids: ids);
    final importer = AssetImporter(
      context: context,
      blobStore: store,
      images: images,
    );
    create = CreateEntryUseCase(
      context: context,
      entries: repo,
      importer: importer,
    );
    add = AddAssetUseCase(context: context, entries: repo, importer: importer);
  });

  tearDown(() => repo.dispose());

  Future<VaultEntry> item(
    EntryType type,
    int width,
    int height, {
    List<(int, int)> more = const [],
  }) async {
    final made = unwrap(
      await create.execute(
        CreateEntryCommand(
          type: type,
          source: sourceOf(width, height),
          extraPages: [
            if (type == EntryType.document)
              for (final (w, h) in more) sourceOf(w, h),
          ],
        ),
      ),
    );
    if (type == EntryType.id && more.isNotEmpty) {
      final (w, h) = more.single;
      unwrap(
        await add.execute(
          made.id,
          role: AssetRole.idBack,
          source: sourceOf(w, h),
        ),
      );
    }
    return unwrap(await repo.findEntry(made.id));
  }

  List<VersionId> versions(VaultEntry item) => [
    for (final asset in item.liveAssets) asset.currentVersionId,
  ];

  group('the pictures', () {
    test('of a document are its pages, each on a page of its own', () async {
      final doc = await item(
        EntryType.document,
        700,
        1000,
        more: [(1000, 700)],
      );
      final plan = CopyPlan.of([doc]);
      expect(plan.pictures.map((p) => p.sources.single.id), versions(doc));
      expect(plan.pictures.map((p) => p.sheet), [null, null]);
      expect(plan.pictures.first.aspect, 0.7);
      expect(plan.pictures.map((p) => p.widthMm), [210, 297]);
      expect(plan.pictures.first.page.layout, LayoutMode.single);
    });

    test('of an ID are its two sides on one, like a photocopy', () async {
      final id = await item(EntryType.id, 856, 540, more: [(856, 540)]);
      final picture = CopyPlan.of([id]).pictures.single;
      expect(picture.sources.map((s) => s.id), versions(id));
      final sheet = picture.sheet!;
      expect(sheet.widthMm, closeTo(179.2, 1e-9));
      expect(sheet.heightMm, closeTo(54, 1e-9));
      expect(sheet.cells[1].frame.left, closeTo(93.6, 1e-9));
      expect(picture.room, isNull);
      // At its real size in the corner of the page.
      expect(picture.page.layout, LayoutMode.tile);
      expect(picture.page.contentWidthMm, closeTo(179.2, 1e-9));
      expect(picture.page.centerContent, isFalse);
    });

    test('of an ID to be signed have white space under them', () async {
      final both = CopyPlan.of([
        await item(EntryType.id, 856, 540, more: [(540, 856)]),
      ], room: true).pictures.single;
      final sheet = both.sheet!;
      // The taller side decides where the space begins.
      const tall = 85.6 * 856 / 540;
      expect(sheet.heightMm, closeTo(tall + 36, 1e-9));
      expect(both.room!.top, closeTo(tall / sheet.heightMm, 1e-9));
      expect(both.room!.bottom, 1);

      // A single side has it too, and stays a full page.
      final one = CopyPlan.of([
        await item(EntryType.id, 856, 540),
      ], room: true).pictures.single;
      expect(one.sheet!.widthMm, 85.6);
      expect(one.sheet!.heightMm, closeTo(90, 1e-9));
      expect(one.page.layout, LayoutMode.single);
    });

    test('of an ID with one side need nothing put together', () async {
      final id = await item(EntryType.id, 856, 540);
      expect(CopyPlan.of([id]).pictures.single.sheet, isNull);
    });

    test('of several items come in the order they were put', () async {
      final a = await item(EntryType.document, 700, 1000);
      final b = await item(EntryType.id, 856, 540, more: [(856, 540)]);
      final c = await item(EntryType.document, 700, 1000, more: [(700, 1000)]);
      final plan = CopyPlan.of([c, b, a]);
      expect(plan.pictures.map((p) => p.entryId), [c.id, c.id, b.id, a.id]);
    });
  });

  group('one PDF', () {
    test('names every version, page by page, under one limit', () async {
      final doc = await item(
        EntryType.document,
        700,
        1000,
        more: [(700, 1000)],
      );
      final id = await item(EntryType.id, 856, 540, more: [(856, 540)]);
      const mark = AcrossMark('Only for KYC');
      final request = CopyPlan.of([
        doc,
        id,
      ]).asPdf(maxKB: 500, marks: const [mark]);
      expect(request.format, OutputFormat.pdf);
      expect(request.quality.maxBytes, 500 * 1024);
      expect(request.page!.paper, PaperSize.a4);
      expect(request.marks, [mark]);
      final parts = (request.source as SeveralSource).parts;
      expect(parts, hasLength(3));
      expect(
        parts.take(2).map((p) => (p.source as SingleVersionSource).versionId),
        versions(doc),
      );
      expect((parts[2].source as DocumentPagesSource).pages, versions(id));
      expect(parts[2].sheet!.cells, hasLength(2));
    });
  });

  group('JPGs', () {
    test('are one for each picture, each with its own marks', () async {
      final doc = await item(
        EntryType.document,
        700,
        1000,
        more: [(700, 1000)],
      );
      const everywhere = AcrossMark('Only for KYC');
      const first = CoverMark(RectN(0, 0, 0.5, 0.5), on: 0);
      const second = StampMark(left: 0, top: 0, width: 0.3, on: 1);
      final made = CopyPlan.of([
        doc,
      ]).asImages(maxKB: 200, marks: const [everywhere, first, second]);
      expect(made, hasLength(2));
      expect(made.map((r) => r.format), everyElement(OutputFormat.jpeg));
      expect(made.map((r) => r.quality.maxBytes), everyElement(200 * 1024));
      expect(
        made.map((r) => (r.source as SingleVersionSource).versionId),
        versions(doc),
      );
      // Each is a file of its own now, and its only picture is the first.
      expect(made[0].marks, [everywhere, first.onto(null)]);
      expect(made[1].marks, [everywhere, second.onto(null)]);
    });

    test('of an ID show both sides in one', () async {
      final id = await item(EntryType.id, 856, 540, more: [(856, 540)]);
      final request = CopyPlan.of([id]).asImages(maxKB: 100).single;
      expect((request.source as DocumentPagesSource).pages, versions(id));
      expect(request.sheet!.cells, hasLength(2));
      expect(request.page, isNull);
    });
  });

  group('a photo', () {
    test('comes out in exactly the pixels the form wants', () async {
      final photo = await item(EntryType.photo, 1200, 1600);
      final plan = CopyPlan.photo(photo, formPhotoBank);
      final request = plan.asPhoto(
        formPhotoBank,
        marks: const [
          StripMark(['ANITA']),
        ],
      );
      expect((request.raster!.width, request.raster!.height), (200, 230));
      expect(plan.pictures.single.aspect, closeTo(200 / 230, 1e-9));
      // Cut to the shape, like every photo for a form.
      expect(request.sheet!.cells.single.fit, FitMode.cover);
      expect(request.quality.minBytes, 20 * 1024);
      expect(request.quality.maxBytes, 50 * 1024);
      expect(request.extensions, formPhotoBank.extensions);
      expect(request.marks, hasLength(1));
    });

    test('takes the signature under it, whole and as wide', () async {
      final photo = await item(EntryType.photo, 1200, 1600);
      final signature = await item(EntryType.signature, 600, 200);
      final plan = CopyPlan.photo(photo, formPhoto, signature: signature);
      final picture = plan.pictures.single;
      expect(picture.entryId, photo.id);
      expect(picture.sources.map((s) => s.id), [
        ...versions(photo),
        ...versions(signature),
      ]);
      expect(picture.sheet!.cells.map((c) => c.fit), [
        FitMode.cover,
        FitMode.contain,
      ]);
      final request = plan.asPhoto(formPhoto);
      // 531 px of photo and 177 px of signature: 4.5 and 1.5 cm.
      expect((request.raster!.width, request.raster!.height), (413, 708));
    });
  });
}
