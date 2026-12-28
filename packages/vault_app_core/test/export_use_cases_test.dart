/// Export source resolution (§11.3 step 2, §11.7 ladder), the quick /
/// again use cases, presets, and the artifact GC — over in-memory fakes.
library;

import 'package:test/test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';
import 'support/in_memory_entry_repository.dart';

/// Records what it was asked to run and answers with a canned result.
final class RecordingEngine implements ExportEngine {
  final List<ExportRequest> requests = [];
  final List<bool> retain = [];

  @override
  Future<Result<ExportResult, VaultFailure>> run(
    ExportRequest request, {
    ProgressSink? progress,
    CancellationToken? cancel,
    bool retainArtifact = false,
  }) async {
    requests.add(request);
    retain.add(retainArtifact);
    return Ok(
      ExportResult(
        id: 'x${requests.length}',
        format: request.format,
        actualBytes: 1,
        outWidth: 1,
        outHeight: 1,
        pageCount: 1,
        appliedQuality: 1,
        warnings: const [],
        duration: Duration.zero,
      ),
    );
  }
}

void main() {
  late InMemoryEntryRepository repo;
  late InMemoryBlobStore store;
  late FakeImageProcessor images;
  late VaultContext context;
  late VersionServices services;
  late ExportSourceResolverImpl resolver;
  late CreateEntryUseCase create;

  setUp(() {
    repo = InMemoryEntryRepository();
    final ids = SequenceIds();
    store = InMemoryBlobStore(ids: ids);
    images = FakeImageProcessor(store);
    context = testContext(ids: ids);
    services = VersionServices(
      context: context,
      entries: repo,
      blobStore: store,
      images: images,
      thumbnails: FakeThumbnailProvider(),
    );
    resolver = ExportSourceResolverImpl(
      entries: repo,
      rematerialize: RematerializeVersionUseCase(services),
    );
    create = CreateEntryUseCase(
      context: context,
      entries: repo,
      importer: AssetImporter(
        context: context,
        blobStore: store,
        images: images,
      ),
    );
  });

  tearDown(() => repo.dispose());

  Future<VaultEntry> photo() async => unwrap(
    await create.execute(
      CreateEntryCommand(type: EntryType.photo, source: sourceOf(400, 300)),
    ),
  );

  group('ExportSourceResolverImpl', () {
    test('several items yield theirs one after the other', () async {
      final a = await photo();
      final b = await photo();
      final va = a.assets.single.currentVersionId;
      final sources = unwrap(
        await resolver.resolve(
          SeveralSource([
            ExportPart(CurrentOfEntrySource(b.id)),
            ExportPart(DocumentPagesSource([va, va])),
          ]),
        ),
      );
      expect(sources.map((s) => s.entryId), [b.id, a.id, a.id]);
      final missing = await resolver.resolve(
        SeveralSource([
          ExportPart(CurrentOfEntrySource(b.id)),
          const ExportPart(SingleVersionSource('nope')),
        ]),
      );
      expect(missing.isErr, isTrue);
    });

    test('CurrentOfEntry on an ID yields front then back', () async {
      final id = unwrap(
        await create.execute(
          CreateEntryCommand(type: EntryType.id, source: sourceOf(400, 250)),
        ),
      );
      final withBack = unwrap(
        await AddAssetUseCase(
          context: context,
          entries: repo,
          importer: AssetImporter(
            context: context,
            blobStore: store,
            images: images,
          ),
        ).execute(id.id, role: AssetRole.idBack, source: sourceOf(400, 250)),
      );
      final entry = unwrap(await repo.findEntry(id.id));
      final sources = unwrap(
        await resolver.resolve(CurrentOfEntrySource(entry.id)),
      );
      final roles = [
        for (final s in sources)
          entry.assets.firstWhere((a) => a.id == s.assetId).role,
      ];
      expect(roles, [AssetRole.idFront, AssetRole.idBack]);
      expect(sources.map((s) => s.assetId), contains(withBack.id));
      expect(sources.every((s) => s.warnings.isEmpty), isTrue);
      expect(sources.first.entryId, entry.id);
    });

    test('a materialized version resolves to itself', () async {
      final entry = await photo();
      final version = entry.assets.single.currentVersion!;
      final sources = unwrap(
        await resolver.resolve(SingleVersionSource(version.id)),
      );
      expect(sources.single.versionId, version.id);
      expect(sources.single.requestedVersionId, version.id);
      expect(sources.single.blobId, version.blobId);
      expect(sources.single.warnings, isEmpty);
    });

    test(
      'an evicted deterministic version is rebuilt (+sourceEvicted)',
      () async {
        final entry = await photo();
        var asset = entry.assets.single;
        for (var i = 0; i < 6; i++) {
          asset = unwrap(
            await CommitEditUseCase(
              services,
            ).execute(asset.id, const EditRecipe([RotateOp(1)])),
          );
        }
        final evicted = asset.versions.firstWhere((v) => v.isEvicted);
        final sources = unwrap(
          await resolver.resolve(SingleVersionSource(evicted.id)),
        );
        expect(sources.single.versionId, evicted.id);
        expect(sources.single.warnings, [ExportWarning.sourceEvicted]);
        expect(store.blobs.containsKey(sources.single.blobId), isTrue);
      },
    );

    test('an evicted non-deterministic version falls back to current '
        '(+sourceChanged)', () async {
      final entry = await photo();
      var asset = entry.assets.single;
      Future<void> commit(List<ImageOp> ops) async => asset = unwrap(
        await CommitEditUseCase(services).execute(asset.id, EditRecipe(ops)),
      );
      // A learned matte: nothing to rebuild it from (§10.3). Retention
      // will not evict one any more, so this is the state a row written
      // by an older build — or sent by a peer — arrives in.
      await commit(const [
        BackgroundOp(
          BackgroundSpec(color: 0xFFFFFFFF, method: BackgroundMethod.segment),
        ),
      ]);
      for (var i = 0; i < 5; i++) {
        await commit(const [RotateOp(2)]);
      }
      final evicted = asset.versions.firstWhere((v) => v.seq == 1);
      unwrap(
        await repo.evictVersions(
          [evicted.id],
          hlc: services.context.nextHlc(),
          at: services.context.now(),
        ),
      );
      asset = unwrap(await repo.findAsset(asset.id));
      expect(asset.versions.firstWhere((v) => v.seq == 1).isEvicted, isTrue);
      final sources = unwrap(
        await resolver.resolve(SingleVersionSource(evicted.id)),
      );
      expect(sources.single.requestedVersionId, evicted.id);
      expect(sources.single.versionId, asset.currentVersionId);
      expect(sources.single.warnings, [ExportWarning.sourceChanged]);
    });

    test('a missing version is MissingVersion', () async {
      final failure = unwrapErr(
        await resolver.resolve(const SingleVersionSource('nope')),
      );
      expect(failure, isA<MissingVersion>());
    });

    test('IdPair and DocumentPages keep the requested order', () async {
      final a = await photo();
      final b = await photo();
      final va = a.assets.single.currentVersionId;
      final vb = b.assets.single.currentVersionId;
      final pair = unwrap(
        await resolver.resolve(IdPairSource(front: vb, back: va)),
      );
      expect(pair.map((s) => s.versionId), [vb, va]);
      final pages = unwrap(
        await resolver.resolve(DocumentPagesSource([va, vb, va])),
      );
      expect(pages.map((s) => s.versionId), [va, vb, va]);
    });
  });

  group('ExportUseCases', () {
    late RecordingEngine engine;
    late ExportUseCases useCases;

    setUp(() {
      engine = RecordingEngine();
      useCases = ExportUseCases(
        context: context,
        engine: engine,
        entries: repo,
        blobStore: store,
        presets: builtInExportPresets(),
      );
    });

    test('quick export builds the preset request over the entry', () async {
      final entry = await photo();
      unwrap(await useCases.quick(entry.id, presetId: 'full'));
      final request = engine.requests.single;
      expect(request.source, isA<CurrentOfEntrySource>());
      expect(request.format, OutputFormat.jpeg);
      expect(request.quality.quality, 92);
      expect(engine.retain.single, isFalse);
    });

    test('only full quality and the A4 PDF ship as presets', () async {
      expect(builtInExportPresets().forType(EntryType.photo).map((p) => p.id), [
        'full',
        'a4pdf',
      ]);
      expect((await useCases.quick('x', presetId: 'email')).isErr, isTrue);
    });

    test('quick export of one version narrows the source', () async {
      final entry = await photo();
      final version = entry.assets.single.currentVersionId;
      unwrap(
        await useCases.quick(
          entry.id,
          presetId: 'full',
          onlyVersion: version,
          retainArtifact: true,
        ),
      );
      final request = engine.requests.single;
      expect(request.source, isA<SingleVersionSource>());
      expect((request.source as SingleVersionSource).versionId, version);
      expect(request.quality.quality, 92);
      expect(engine.retain.single, isTrue);
    });

    test('full quality is JPEG for signatures too', () async {
      final signature = unwrap(
        await create.execute(
          CreateEntryCommand(
            type: EntryType.signature,
            source: sourceOf(300, 100),
          ),
        ),
      );
      unwrap(await useCases.quick(signature.id, presetId: 'full'));
      expect(engine.requests.single.format, OutputFormat.jpeg);
    });

    test('the A4 PDF preset puts front beside back at card width only '
        'with both sides', () async {
      final id = unwrap(
        await create.execute(
          CreateEntryCommand(type: EntryType.id, source: sourceOf(400, 250)),
        ),
      );
      // Front only: one image gets the whole page, not half of it.
      unwrap(await useCases.quick(id.id, presetId: 'a4pdf'));
      expect(engine.requests.last.page!.layout, LayoutMode.single);

      unwrap(
        await AddAssetUseCase(
          context: context,
          entries: repo,
          importer: AssetImporter(
            context: context,
            blobStore: store,
            images: images,
          ),
        ).execute(id.id, role: AssetRole.idBack, source: sourceOf(400, 250)),
      );
      unwrap(await useCases.quick(id.id, presetId: 'a4pdf'));
      final both = engine.requests.last.page!;
      expect(both.layout, LayoutMode.tile);
      expect(both.contentWidthMm, A4PdfPreset.idCardWidthMm);
      expect(both.centerContent, isFalse);
      // Normal margins, the same 10 mm every other page gets.
      expect(both.margins.left, 10);
      expect(both.margins.top, 10);

      // Narrowed to one side: single again.
      final front = unwrap(
        await repo.findEntry(id.id),
      ).assets.firstWhere((a) => a.role == AssetRole.idFront).currentVersionId;
      unwrap(
        await useCases.quick(id.id, presetId: 'a4pdf', onlyVersion: front),
      );
      expect(engine.requests.last.page!.layout, LayoutMode.single);

      // A photo never gets the photocopy layout.
      final entry = await photo();
      unwrap(await useCases.quick(entry.id, presetId: 'a4pdf'));
      expect(engine.requests.last.page!.layout, LayoutMode.single);
    });

    test('chosen pages export in the given order; one page narrows to a '
        'single-version raster source', () async {
      final doc = unwrap(
        await create.execute(
          CreateEntryCommand(
            type: EntryType.document,
            source: sourceOf(400, 300),
            extraPages: [sourceOf(400, 300), sourceOf(400, 300)],
          ),
        ),
      );
      final pages = doc.liveAssets.map((a) => a.currentVersionId).toList();
      unwrap(
        await useCases.quick(
          doc.id,
          presetId: 'a4pdf',
          pages: [pages[2], pages[0]],
        ),
      );
      final source = engine.requests.last.source;
      expect(source, isA<DocumentPagesSource>());
      expect((source as DocumentPagesSource).pages, [pages[2], pages[0]]);

      unwrap(await useCases.quick(doc.id, presetId: 'full', pages: [pages[1]]));
      final one = engine.requests.last.source;
      expect(one, isA<SingleVersionSource>());
      expect((one as SingleVersionSource).versionId, pages[1]);
      expect(engine.requests.last.format, OutputFormat.jpeg);
    });

    test('a page override replaces a PDF preset\'s paper and layout, and '
        'is ignored for rasters', () async {
      final entry = await photo();
      const letterGrid = PageLayoutSpec(
        paper: PaperSize.letter,
        orientation: Orientation.landscape,
        layout: LayoutMode.grid,
      );
      unwrap(
        await useCases.quick(entry.id, presetId: 'a4pdf', page: letterGrid),
      );
      final page = engine.requests.last.page!;
      expect(page.paper, PaperSize.letter);
      expect(page.orientation, Orientation.landscape);
      expect(page.layout, LayoutMode.grid);
      expect(engine.requests.last.quality.quality, 90); // preset kept

      unwrap(
        await useCases.quick(entry.id, presetId: 'full', page: letterGrid),
      );
      expect(engine.requests.last.page, isNull);
    });

    test('a raster override replaces a preset\'s dimensions, and is ignored '
        'for pdf', () async {
      final entry = await photo();
      const passport = RasterSpec(
        width: 35,
        height: 45,
        unit: DimensionUnit.mm,
        dpi: 300,
      );
      unwrap(
        await useCases.quick(entry.id, presetId: 'full', raster: passport),
      );
      final raster = engine.requests.last.raster!;
      expect(raster.width, 35);
      expect(raster.height, 45);
      expect(raster.unit, DimensionUnit.mm);
      expect(engine.requests.last.quality.quality, 92); // preset kept

      unwrap(
        await useCases.quick(entry.id, presetId: 'a4pdf', raster: passport),
      );
      expect(engine.requests.last.raster, isNull);
    });

    test(
      'a quality override carries a size range on top of a preset',
      () async {
        final entry = await photo();
        unwrap(
          await useCases.quick(
            entry.id,
            presetId: 'full',
            quality: const QualitySpec(
              minBytes: 50 * 1024,
              maxBytes: 300 * 1024,
            ),
          ),
        );
        final quality = engine.requests.last.quality;
        expect(quality.minBytes, 50 * 1024);
        expect(quality.maxBytes, 300 * 1024);
        // The override replaces the preset's QualitySpec wholesale — the
        // preset's own pinned quality does not leak through alongside
        // it, matching how a page override replaces the whole spec too.
        expect(quality.quality, isNull);
      },
    );

    test('raster and quality overrides combine with a page override', () async {
      final id = unwrap(
        await create.execute(
          CreateEntryCommand(type: EntryType.id, source: sourceOf(400, 250)),
        ),
      );
      unwrap(
        await useCases.quick(
          id.id,
          presetId: 'a4pdf',
          page: const PageLayoutSpec(paper: PaperSize.a5),
          quality: const QualitySpec(minBytes: 1024),
        ),
      );
      final request = engine.requests.last;
      expect(request.page!.paper, PaperSize.a5);
      expect(request.quality.minBytes, 1024);
    });

    test('a form size is exact pixels, its KB window, JPEG, padded', () async {
      final signature = unwrap(
        await create.execute(
          CreateEntryCommand(
            type: EntryType.signature,
            source: sourceOf(300, 100),
          ),
        ),
      );
      expect(formSizesFor(EntryType.signature).first, formSignature);
      unwrap(await useCases.forForm(signature.id, formSignature));
      final request = engine.requests.single;
      expect(request.format, OutputFormat.jpeg);
      expect(request.raster!.width, 413);
      expect(request.raster!.height, 177);
      // A signature of another shape gets white paper round it: forms
      // reject one with its ends cut off.
      expect(request.raster!.fit, FitMode.pad);
      expect(request.quality.minBytes, 10 * 1024);
      expect(request.quality.maxBytes, 20 * 1024);
      expect(request.quality.allowDownscale, isFalse);
      expect(request.extensions[exportPadToMinimumBytes], isTrue);
    });

    test('a kit item leaves in its size: picture, PDF, or one JPG a '
        'side', () async {
      final photoEntry = await photo();
      unwrap(
        await useCases.forKit(
          photoEntry.id,
          const KitSize.image(formPhotoBank),
        ),
      );
      final picture = engine.requests.last;
      expect(picture.raster!.width, 200);
      expect(picture.raster!.height, 230);
      expect(picture.raster!.fit, FitMode.cover);
      expect(picture.quality.maxBytes, 50 * 1024);

      final card = unwrap(
        await create.execute(
          CreateEntryCommand(type: EntryType.id, source: sourceOf(400, 250)),
        ),
      );
      unwrap(await useCases.forKit(card.id, const KitSize.pdf(300)));
      expect(engine.requests.last.format, OutputFormat.pdf);
      expect(engine.requests.last.quality.maxBytes, 300 * 1024);

      final before = engine.requests.length;
      final sides = unwrap(
        await useCases.forKit(card.id, const KitSize.images(100)),
      );
      expect(sides, hasLength(1));
      expect(engine.requests, hasLength(before + 1));
      expect(engine.requests.last.format, OutputFormat.jpeg);
      expect(engine.requests.last.quality.maxBytes, 100 * 1024);
    });

    test('an unknown preset is rejected', () async {
      final entry = await photo();
      expect(
        unwrapErr(await useCases.quick(entry.id, presetId: 'nope')),
        isA<InvalidAsset>(),
      );
      expect(engine.requests, isEmpty);
    });

    test('again replays the recorded versions, not today\'s current', () async {
      final entry = await photo();
      final v1 = entry.assets.single.currentVersionId;
      unwrap(
        await repo.recordExport(
          ExportRecord(
            id: 'x1',
            entryId: entry.id,
            request: const ExportRequest(
              source: CurrentOfEntrySource('ignored'),
              format: OutputFormat.jpeg,
              quality: QualitySpec(quality: 70),
            ),
            format: 'JPEG',
            status: 'SUCCESS',
            createdAt: context.now(),
            originDevice: testDevice,
            retainArtifact: true,
            sources: [(versionId: v1, ordinal: 0)],
          ),
        ),
      );
      unwrap(await useCases.again('x1'));
      final replay = engine.requests.single;
      expect(replay.source, isA<SingleVersionSource>());
      expect((replay.source as SingleVersionSource).versionId, v1);
      expect(replay.quality.quality, 70);
      expect(engine.retain.single, isTrue);
    });

    test('again turns an old PNG export into a JPEG', () async {
      final entry = await photo();
      final v1 = entry.assets.single.currentVersionId;
      unwrap(
        await repo.recordExport(
          ExportRecord(
            id: 'x2',
            entryId: entry.id,
            request: const ExportRequest(
              source: CurrentOfEntrySource('ignored'),
              format: OutputFormat.png,
              quality: QualitySpec(quality: 92),
            ),
            format: 'PNG',
            status: 'SUCCESS',
            createdAt: context.now(),
            originDevice: testDevice,
            sources: [(versionId: v1, ordinal: 0)],
          ),
        ),
      );
      unwrap(await useCases.again('x2'));
      expect(engine.requests.single.format, OutputFormat.jpeg);
    });

    test('replaySource maps recorded versions back onto the source shape', () {
      ExportRecord record(ExportSource source, List<String> versions) =>
          ExportRecord(
            id: 'x',
            entryId: 'e',
            request: ExportRequest(
              source: source,
              format: OutputFormat.pdf,
              quality: const QualitySpec(),
            ),
            format: 'PDF',
            status: 'SUCCESS',
            createdAt: DateTime.utc(2026),
            originDevice: testDevice,
            sources: [
              for (var i = 0; i < versions.length; i++)
                (versionId: versions[i], ordinal: versions.length - 1 - i),
            ],
          );
      // Ordinals are honoured (the list above is stored reversed).
      final pages = ExportUseCases.replaySource(
        record(const DocumentPagesSource(['old']), ['c', 'b', 'a']),
      );
      expect((pages as DocumentPagesSource).pages, ['a', 'b', 'c']);
      final pair = ExportUseCases.replaySource(
        record(const IdPairSource(front: 'old'), ['back', 'front']),
      );
      expect((pair as IdPairSource).front, 'front');
      expect(pair.back, 'back');
      final single = ExportUseCases.replaySource(
        record(const CurrentOfEntrySource('e'), ['only']),
      );
      expect(single, isA<SingleVersionSource>());
      final many = ExportUseCases.replaySource(
        record(const CurrentOfEntrySource('e'), ['b', 'a']),
      );
      expect(many, isA<DocumentPagesSource>());

      // Several items get their own versions back, each part its share.
      const sheet = SheetSpec(widthMm: 180, heightMm: 90, cells: []);
      const page = PageLayoutSpec(paper: PaperSize.a4);
      const several = SeveralSource([
        ExportPart(SingleVersionSource('old'), page: page),
        ExportPart(
          IdPairSource(front: 'old', back: 'old'),
          sheet: sheet,
        ),
        ExportPart(DocumentPagesSource(['old'])),
      ]);
      final parts =
          (ExportUseCases.replaySource(record(several, ['d', 'c', 'b', 'a']))
                  as SeveralSource)
              .parts;
      expect((parts[0].source as SingleVersionSource).versionId, 'a');
      expect(parts[0].page, same(page));
      expect((parts[1].source as DocumentPagesSource).pages, ['b', 'c']);
      expect(parts[1].sheet, same(sheet));
      expect((parts[2].source as SingleVersionSource).versionId, 'd');
      // Where the numbers do not come out, what was asked for stands.
      expect(
        (ExportUseCases.replaySource(record(several, ['b', 'a']))
                as SeveralSource)
            .parts,
        several.parts,
      );
    });

    test('again brings back what was drawn on the copy', () async {
      final entry = await photo();
      final v1 = entry.assets.single.currentVersionId;
      const marks = <CopyMark>[
        CoverMark(RectN(0.1, 0.1, 0.4, 0.2)),
        AcrossMark('Only for KYC'),
      ];
      const sheet = SheetSpec(
        widthMm: 35,
        heightMm: 45,
        cells: [SheetCell(RectMm(0, 0, 35, 45))],
      );
      unwrap(
        await repo.recordExport(
          ExportRecord(
            id: 'x3',
            entryId: entry.id,
            request: ExportRequest(
              source: SingleVersionSource(v1),
              format: OutputFormat.jpeg,
              quality: const QualitySpec(quality: 90),
              sheet: sheet,
              marks: marks,
            ),
            format: 'JPEG',
            status: 'SUCCESS',
            createdAt: context.now(),
            originDevice: testDevice,
            sources: [(versionId: v1, ordinal: 0)],
          ),
        ),
      );
      unwrap(await useCases.again('x3'));
      expect(engine.requests.single.marks, marks);
      expect(engine.requests.single.sheet, same(sheet));
    });

    test(
      'releaseArtifacts purges non-retained and expired artifacts',
      () async {
        final entry = await photo();
        final v1 = entry.assets.single.currentVersionId;
        final artifact = unwrap(
          await store.write(
            Stream.value(const [1, 2, 3]),
            storageClass: StorageClass.exportArtifact,
            expectedSize: 3,
          ),
        );
        final kept = unwrap(
          await store.write(
            Stream.value(const [4, 5, 6]),
            storageClass: StorageClass.exportArtifact,
            expectedSize: 3,
          ),
        );
        ExportRecord record(String id, BlobRef blob, DateTime? expires) =>
            ExportRecord(
              id: id,
              entryId: entry.id,
              request: const ExportRequest(
                source: CurrentOfEntrySource('e'),
                format: OutputFormat.jpeg,
                quality: QualitySpec(),
              ),
              format: 'JPEG',
              status: 'SUCCESS',
              createdAt: context.now(),
              originDevice: testDevice,
              artifactBlobId: blob.id,
              artifactBlob: blob,
              retainArtifact: expires != null,
              artifactExpiresAt: expires,
              sources: [(versionId: v1, ordinal: 0)],
            );
        unwrap(await repo.recordExport(record('gone', artifact, null)));
        unwrap(
          await repo.recordExport(
            record('kept', kept, context.now().add(const Duration(days: 3))),
          ),
        );
        expect(unwrap(await repo.loadPins(entry.assets.single.id)).pins, [
          Pin(versionId: v1, reason: PinReason.exportRetained, refId: 'kept'),
        ]);

        expect(unwrap(await useCases.releaseArtifacts()), 1);
        expect(store.purged, [artifact.id]);
        expect(
          unwrap(await repo.findExportRecord('gone'))!.artifactBlobId,
          isNull,
        );
        expect(
          unwrap(await repo.findExportRecord('kept'))!.artifactBlobId,
          kept.id,
        );

        // Past the expiry the retained one goes too, pin included.
        (context.clock as FixedClock).advance(const Duration(days: 8));
        expect(unwrap(await useCases.releaseArtifacts()), 1);
        expect(store.purged, [artifact.id, kept.id]);
        expect(
          unwrap(await repo.loadPins(entry.assets.single.id)).pins,
          isEmpty,
        );
      },
    );
  });
}
