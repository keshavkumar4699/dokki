/// Several items in one file, pictures put together on a sheet, and what is
/// drawn on a copy (2026-12-28), end to end over fakes.
library;

import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_export/vault_export.dart';

import 'support/fakes.dart';

void main() {
  late MemBlobStore store;
  late RecordingEntries entries;
  late FakeRasterEngine raster;
  late FakePdfComposer pdf;
  late FakeMarkPainter painter;

  ExportEngineImpl engine({
    Map<VersionId, (int, int)> sizes = const {},
    Map<VersionId, VersionId> insteadOf = const {},
    MarkPainter? drawnBy,
    bool paints = true,
    int liveRasterBudgetPixels = 16 * 1000 * 1000,
  }) => ExportEngineImpl(
    entries: entries,
    blobStore: store,
    raster: raster,
    resolver: NamingResolver(sizes: sizes, insteadOf: insteadOf),
    clock: FixedClock(DateTime.utc(2026, 12, 28)),
    ids: SequenceIds(),
    deviceId: 'device-a',
    pdf: pdf,
    painter: paints ? drawnBy ?? painter : null,
    liveRasterBudgetPixels: liveRasterBudgetPixels,
  );

  setUp(() {
    store = MemBlobStore()..blobs['blob-src'] = List.filled(10, 1);
    entries = RecordingEntries();
    raster = FakeRasterEngine();
    pdf = FakePdfComposer();
    painter = FakeMarkPainter();
  });

  const a4 = PageLayoutSpec(paper: PaperSize.a4);

  /// Two cards side by side with white space under them.
  const cards = SheetSpec(
    widthMm: 179.2,
    heightMm: 90,
    cells: [
      SheetCell(RectMm(0, 0, 85.6, 54)),
      SheetCell(RectMm(93.6, 0, 85.6, 54)),
    ],
  );
  const cardsPage = PageLayoutSpec(
    paper: PaperSize.a4,
    layout: LayoutMode.tile,
    contentWidthMm: 179.2,
    centerContent: false,
  );

  group('several items in one PDF', () {
    const request = ExportRequest(
      source: SeveralSource([
        ExportPart(DocumentPagesSource(['m-1', 'm-2'])),
        ExportPart(
          IdPairSource(front: 'f', back: 'b'),
          sheet: cards,
          page: cardsPage,
        ),
        ExportPart(SingleVersionSource('c')),
      ]),
      format: OutputFormat.pdf,
      quality: QualitySpec(quality: 90),
      page: a4,
    );

    test('come out in their order, each on pages of its own', () async {
      final ok = (await engine(
        sizes: const {'c': (800, 1000)},
      ).run(request)).okOrNull!;
      expect(ok.pageCount, 4);
      final placed = pdf.lastRequest!.placements;
      expect(placed.map((c) => c.pageIndex), [0, 1, 2, 3]);
      expect(placed.map((c) => c.contentIndex), [0, 1, 2, 3]);
      // A page fills the paper between the margins ...
      expect(placed[0].frame.width, closeTo(190, 0.01));
      // ... the two cards lie at their real size in the top-left corner ...
      expect(placed[2].frame.left, 10);
      expect(placed[2].frame.top, 10);
      expect(placed[2].frame.width, closeTo(179.2, 0.01));
      expect(placed[2].frame.height, closeTo(90, 0.05));
      // ... and an upright certificate is as wide as its shape allows.
      expect(placed[3].frame.height, closeTo(237.5, 0.01));
      // Two sides, one picture.
      expect(raster.sheets.single.sources, hasLength(2));
      expect(pdf.lastRequest!.images, hasLength(4));
    });

    test('are recorded under the first of them, every version by name, so '
        'they can be made again', () async {
      await engine().run(request);
      final record = entries.records.single;
      expect(record.entryId, 'entry-of-m-1');
      expect(record.sources, [
        (versionId: 'm-1', ordinal: 0),
        (versionId: 'm-2', ordinal: 1),
        (versionId: 'f', ordinal: 2),
        (versionId: 'b', ordinal: 3),
        (versionId: 'c', ordinal: 4),
      ]);
      expect(record.pageCount, 4);
    });

    test('meet a file limit as a whole', () async {
      final capped = request.copyWith(
        quality: const QualitySpec(quality: 90, maxBytes: 30000),
      );
      final ok = (await engine().run(capped)).okOrNull!;
      expect(ok.actualBytes, lessThanOrEqualTo(30000));
      expect(pdf.probes.length, greaterThan(1));
    });

    test('all sit on the paper of the file', () async {
      final a5 = request.copyWith(
        page: const PageLayoutSpec(paper: PaperSize.a5),
      );
      final ok = (await engine().run(a5)).okOrNull!;
      expect((ok.outWidth, ok.outHeight), (148, 210));
      for (final cell in pdf.lastRequest!.placements) {
        expect(cell.frame.right, lessThanOrEqualTo(138.001));
      }
    });

    test('are refused when there is nothing in one of them', () async {
      Future<VaultFailure?> run(List<ExportPart> parts) async =>
          (await engine().run(
            request.copyWith(source: SeveralSource(parts)),
          )).errOrNull;
      expect(await run(const []), isA<InvalidExportDimensions>());
      expect(
        await run(const [
          ExportPart(SingleVersionSource('c')),
          ExportPart(DocumentPagesSource([])),
        ]),
        isA<InvalidExportDimensions>(),
      );
      // An item that was emptied since it was picked.
      expect(
        await run(const [
          ExportPart(SingleVersionSource('c')),
          ExportPart(CurrentOfEntrySource('gone')),
        ]),
        isA<InvalidExportDimensions>(),
      );
      expect(
        await run(const [
          ExportPart(SeveralSource([ExportPart(SingleVersionSource('c'))])),
        ]),
        isA<InvalidExportDimensions>(),
      );
      expect(entries.records, isEmpty);
    });

    test('do not come out as one JPG', () async {
      final result = await engine().run(
        const ExportRequest(
          source: SeveralSource([
            ExportPart(SingleVersionSource('c')),
            ExportPart(SingleVersionSource('d')),
          ]),
          format: OutputFormat.jpeg,
          quality: QualitySpec(),
        ),
      );
      expect(result.errOrNull, isA<UnsupportedFormat>());
    });
  });

  group('a sheet', () {
    const both = ExportRequest(
      source: IdPairSource(front: 'f', back: 'b'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(quality: 90),
      sheet: cards,
    );

    test('makes one JPG of several pictures, at print resolution', () async {
      final ok = (await engine().run(both)).okOrNull!;
      // 179.2 × 90 mm at 300 dpi.
      expect((ok.outWidth, ok.outHeight), (2117, 1063));
      expect(ok.pageCount, 1);
      expect(ok.warnings, isEmpty);
      final cells = raster.sheets.single.plan.cells;
      expect((cells[0].left, cells[0].top), (0, 0));
      expect((cells[0].right, cells[0].bottom), (1011, 638));
      expect((cells[1].left, cells[1].right), (1106, 2117));
      expect(entries.records.single.sources, hasLength(2));
    });

    test('comes out in the size asked for, in its own shape', () async {
      final wide = (await engine().run(
        both.copyWith(raster: const RasterSpec(width: 1000)),
      )).okOrNull!;
      expect((wide.outWidth, wide.outHeight), (1000, 502));
      final boxed = (await engine().run(
        both.copyWith(raster: const RasterSpec(width: 1000, height: 400)),
      )).okOrNull!;
      expect((boxed.outWidth, boxed.outHeight), (797, 400));
    });

    test('shrinks to meet a file limit like any picture', () async {
      final ok = (await engine().run(
        both.copyWith(
          quality: const QualitySpec(quality: 90, maxBytes: 100 * 1024),
        ),
      )).okOrNull!;
      expect(ok.actualBytes, lessThanOrEqualTo(100 * 1024));
    });

    test('may have a place left over, but not a picture', () async {
      final one = await engine().run(
        both.copyWith(source: const SingleVersionSource('f')),
      );
      expect(one.isOk, isTrue);
      expect(raster.sheets.last.plan.cells, hasLength(1));
      final three = await engine().run(
        both.copyWith(source: const DocumentPagesSource(['f', 'b', 'x'])),
      );
      expect(three.errOrNull, isA<InvalidExportDimensions>());
    });

    test('is refused with a picture that lies off it', () async {
      for (final frame in const [
        RectMm(0, 0, 200, 54),
        RectMm(-1, 0, 50, 54),
        RectMm(0, 60, 50, 54),
        RectMm(0, 0, 0, 54),
      ]) {
        final result = await engine().run(
          both.copyWith(
            source: const SingleVersionSource('f'),
            sheet: SheetSpec(
              widthMm: 179.2,
              heightMm: 90,
              cells: [SheetCell(frame)],
            ),
          ),
        );
        expect(result.errOrNull, isA<InvalidExportDimensions>());
      }
    });
  });

  group('what is drawn on a copy', () {
    const stamp = StampMark(left: 0.6, top: 0.8, width: 0.3, lines: ['x']);
    const across = AcrossMark('Only for KYC');
    const bar = CoverMark(RectN(0.1, 0.1, 0.5, 0.2), on: 1);
    const pages = ExportRequest(
      source: DocumentPagesSource(['p-1', 'p-2']),
      format: OutputFormat.pdf,
      quality: QualitySpec(quality: 90),
      page: a4,
      marks: [stamp, across, bar],
    );

    test('is painted at the size each picture comes out in, and only on '
        'its own picture', () async {
      expect((await engine().run(pages)).isOk, isTrue);
      expect(painter.asked, hasLength(2));
      expect(painter.asked[0].marks, [stamp, across]);
      expect(painter.asked[1].marks, [stamp, across, bar]);
      expect((painter.asked[0].width, painter.asked[0].height), (1000, 800));
      expect(raster.plans[0].patches, hasLength(2));
      expect(raster.plans[1].patches, hasLength(3));
    });

    test(
      'is painted once for a size, however often a page is encoded',
      () async {
        raster = FakeRasterEngine(width: 4000, height: 3000);
        final result =
            await engine(
              sizes: const {'p-1': (4000, 3000), 'p-2': (4000, 3000)},
              // So small that every page is decoded anew for every probe.
              liveRasterBudgetPixels: 1,
            ).run(
              pages.copyWith(
                quality: const QualitySpec(quality: 90, maxBytes: 30000),
                marks: const [stamp],
              ),
            );
        expect(result.isOk, isTrue);
        final sizes = {
          for (final asked in painter.asked) (asked.width, asked.height),
        };
        expect(pdf.probes.length, greaterThan(sizes.length));
        expect(painter.asked, hasLength(sizes.length));
        expect(raster.plans.every((plan) => plan.patches.length == 1), isTrue);
      },
    );

    test('goes on a JPG in its own pixels, and on a sheet', () async {
      await engine().run(
        const ExportRequest(
          source: SingleVersionSource('p-1'),
          format: OutputFormat.jpeg,
          quality: QualitySpec(quality: 90),
          marks: [stamp],
        ),
      );
      expect(
        (painter.asked.last.width, painter.asked.last.height),
        (1000, 800),
      );
      expect(raster.plans.last.patches, hasLength(1));
      // The picture keeps its own size: nothing asked for another.
      expect(raster.plans.last.width, isNull);

      await engine().run(
        const ExportRequest(
          source: IdPairSource(front: 'f', back: 'b'),
          format: OutputFormat.jpeg,
          quality: QualitySpec(quality: 90),
          sheet: cards,
          marks: [stamp],
        ),
      );
      expect(
        (painter.asked.last.width, painter.asked.last.height),
        (2117, 1063),
      );
      expect(raster.sheets.last.plan.patches, hasLength(1));
    });

    test('is painted in the shape a cropped photo comes out in', () async {
      await engine().run(
        const ExportRequest(
          source: SingleVersionSource('p-1'),
          format: OutputFormat.jpeg,
          quality: QualitySpec(quality: 90),
          raster: RasterSpec(width: 413, height: 531),
          marks: [
            StripMark(['ANITA']),
          ],
        ),
      );
      expect(
        (painter.asked.single.width, painter.asked.single.height),
        (413, 531),
      );
    });

    test('stops the copy when it cannot be drawn', () async {
      final nobody = await engine(paints: false).run(pages);
      expect(nobody.isErr, isTrue);
      final failing = await engine(
        drawnBy: FakeMarkPainter(failure: const StorageIoFailure('x')),
      ).run(pages);
      expect(failing.isErr, isTrue);
      expect(
        store.classes.values,
        isNot(contains(StorageClass.exportArtifact)),
      );
      expect(entries.records.map((r) => r.status), ['FAILED', 'FAILED']);
    });

    test('stops the copy when its picture is not there', () async {
      final result = await engine().run(
        pages.copyWith(marks: const [CoverMark(RectN(0, 0, 1, 1), on: 2)]),
      );
      expect(result.errOrNull, isA<InvalidExportDimensions>());
    });

    test(
      'a bar never goes on another version than the one it was laid on',
      () async {
        // Page 2 is gone and today's stands in for it: what the bar was to
        // hide may be somewhere else on that one.
        const gone = {'p-2': 'p-2-now'};
        final hidden = await engine(insteadOf: gone).run(pages);
        expect(hidden.errOrNull, isA<MissingVersion>());
        // A signature does no harm there, and page 1 is what it was.
        final signed = await engine(insteadOf: gone).run(
          pages.copyWith(
            marks: const [stamp, CoverMark(RectN(0, 0, 1, 1), on: 0)],
          ),
        );
        expect(signed.isOk, isTrue);
      },
    );
  });
}
