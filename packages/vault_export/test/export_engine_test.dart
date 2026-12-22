/// `ExportEngineImpl` end to end over fakes: validation, resolution
/// warnings, size targeting, sealing, recording of every outcome, and
/// the artifact retention flags (§11.3, §11.7).
library;

import 'dart:convert';

import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_export/vault_export.dart';

import 'support/fakes.dart';

void main() {
  late MemBlobStore store;
  late RecordingEntries entries;
  late FakeRasterEngine raster;
  late FixedClock clock;

  ExportEngineImpl engine({
    List<ResolvedSource>? sources,
    VaultFailure? resolveFailure,
  }) => ExportEngineImpl(
    entries: entries,
    blobStore: store,
    raster: raster,
    resolver: CannedResolver(sources ?? [resolved()], failure: resolveFailure),
    clock: clock,
    ids: SequenceIds(),
    deviceId: 'device-a',
  );

  setUp(() {
    store = MemBlobStore()..blobs['blob-src'] = List.filled(10, 1);
    entries = RecordingEntries();
    raster = FakeRasterEngine();
    clock = FixedClock(DateTime.utc(2026, 9, 16, 12));
  });

  const jpegOriginal = ExportRequest(
    source: CurrentOfEntrySource('entry-1'),
    format: OutputFormat.jpeg,
    quality: QualitySpec(quality: 90),
  );

  test('quick jpeg export seals an artifact and records SUCCESS', () async {
    final result = await engine().run(jpegOriginal);
    final ok = result.okOrNull!;
    expect(ok.format, OutputFormat.jpeg);
    expect(ok.appliedQuality, 90);
    expect(ok.outWidth, 1000);
    expect(ok.outHeight, 800);
    expect(ok.pageCount, 1);
    expect(ok.warnings, isEmpty);
    expect(store.classes[ok.artifactBlobId], StorageClass.exportArtifact);
    expect(store.blobs[ok.artifactBlobId]!.length, ok.actualBytes);

    final record = entries.records.single;
    expect(record.id, ok.id);
    expect(record.entryId, 'entry-1');
    expect(record.status, 'SUCCESS');
    expect(record.format, 'JPEG');
    expect(record.artifactBlobId, ok.artifactBlobId);
    expect(record.artifactBlob, isNotNull);
    expect(record.retainArtifact, isFalse);
    // Not retained, but shareable from the history for the share window.
    expect(record.artifactExpiresAt, clock.now().add(const Duration(hours: 1)));
    expect(record.sources, [(versionId: 'v-1', ordinal: 0)]);
    expect(record.quality, 90);
    expect(record.warningsJson, '[]');
    expect(record.originDevice, 'device-a');
  });

  test('retained artifacts get an expiry a TTL after creation', () async {
    final result = await engine().run(jpegOriginal, retainArtifact: true);
    expect(result.isOk, isTrue);
    final record = entries.records.single;
    expect(record.retainArtifact, isTrue);
    expect(record.artifactExpiresAt, clock.now().add(const Duration(days: 7)));
  });

  test('an unconstrained export encodes exactly once (no probe)', () async {
    final result = await engine().run(jpegOriginal);
    expect(result.isOk, isTrue);
    // The size solver spends no encode-to-count when nothing bounds the
    // size; the final encode is the only pass over the bitmap.
    expect(raster.lastRaster!.probedQualities, isEmpty);
  });

  test('a small source under an email target is met, not "missed"', () async {
    // 100 × 80 → 8 000 px: even q100 is 8 000 B, far under 200 KB. The
    // target was never a request to pad the file (§11.4).
    raster = FakeRasterEngine(width: 100, height: 80);
    final result = await engine().run(
      const ExportRequest(
        source: CurrentOfEntrySource('entry-1'),
        format: OutputFormat.jpeg,
        quality: QualitySpec(targetBytes: 200 * 1024),
      ),
    );
    final ok = result.okOrNull!;
    expect(ok.appliedQuality, 100);
    expect(ok.warnings, isEmpty);
  });

  test('a raster spec sizes the output and reports upscaling', () async {
    const request = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.png,
      quality: QualitySpec(),
      raster: RasterSpec(width: 2000, fit: FitMode.contain),
    );
    final result = await engine().run(request);
    final ok = result.okOrNull!;
    expect(raster.lastPlan!.width, 2000);
    expect(raster.lastPlan!.height, isNull);
    expect(ok.warnings, contains(ExportWarning.upscaledBeyondSource));
    expect(ok.effectiveDpi, isNull);
  });

  test('physical units convert through dpi and record it', () async {
    const request = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(),
      // Passport photo: 35 × 45 mm at 300 dpi = 413 × 531 px.
      raster: RasterSpec(
        width: 35,
        height: 45,
        unit: DimensionUnit.mm,
        dpi: 300,
      ),
    );
    final result = await engine().run(request);
    expect(result.isOk, isTrue, reason: '${result.errOrNull}');
    expect(raster.lastPlan!.width, 413);
    expect(raster.lastPlan!.height, 531);
    expect(result.okOrNull!.effectiveDpi, 300);
    expect(entries.records.single.dpi, 300);
  });

  test('centimetres convert through dpi the same way millimetres do', () async {
    const request = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(),
      // 5 × 7 cm at 300 dpi = 591 × 827 px.
      raster: RasterSpec(width: 5, height: 7, unit: DimensionUnit.cm, dpi: 300),
    );
    final result = await engine().run(request);
    expect(result.isOk, isTrue, reason: '${result.errOrNull}');
    expect(raster.lastPlan!.width, 591);
    expect(raster.lastPlan!.height, 827);
    expect(result.okOrNull!.effectiveDpi, 300);
  });

  test(
    'a 200 KB target on a large source lands within 10 % or says why',
    () async {
      // 1000 × 800 at q40 is 329 600 bytes: the target needs a downscale.
      const request = ExportRequest(
        source: CurrentOfEntrySource('entry-1'),
        format: OutputFormat.jpeg,
        quality: QualitySpec(targetBytes: 200000),
      );
      final ok = (await engine().run(request)).okOrNull!;
      expect(ok.actualBytes, lessThanOrEqualTo(200000));
      expect(ok.actualBytes, greaterThanOrEqualTo(180000));
      expect(ok.outWidth, lessThan(1000));
      expect(ok.warnings, isNot(contains(ExportWarning.targetSizeMissed)));
    },
  );

  test(
    'maxBytes that cannot be met is a failure, recorded as FAILED',
    () async {
      const request = ExportRequest(
        source: CurrentOfEntrySource('entry-1'),
        format: OutputFormat.jpeg,
        quality: QualitySpec(maxBytes: 1000, allowDownscale: false),
      );
      final result = await engine().run(request);
      final failure = result.errOrNull;
      expect(failure, isA<SizeUnattainable>());
      expect((failure! as SizeUnattainable).maxBytes, 1000);
      expect(
        store.classes.values,
        isNot(contains(StorageClass.exportArtifact)),
      );
      final record = entries.records.single;
      expect(record.status, 'FAILED');
      expect(record.failureCode, 'SIZE_UNATTAINABLE');
      expect(record.artifactBlobId, isNull);
      expect(record.maxBytes, 1000);
    },
  );

  test('a missed best-effort target is a warning, not a failure', () async {
    const request = ExportRequest(
      source: CurrentOfEntrySource('entry-1'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(targetBytes: 1000, allowDownscale: false),
    );
    final ok = (await engine().run(request)).okOrNull!;
    expect(ok.warnings, contains(ExportWarning.targetSizeMissed));
    expect(ok.warnings, contains(ExportWarning.qualityFloorReached));
    expect(ok.appliedQuality, 40);
    expect(
      jsonDecode(entries.records.single.warningsJson!),
      containsAll(['targetSizeMissed', 'qualityFloorReached']),
    );
  });

  test(
    'minBytes grows a raster export and is recorded on the request',
    () async {
      // 1000 × 800 → 800 000 px area, the same curve size_solver_test uses.
      const request = ExportRequest(
        source: CurrentOfEntrySource('entry-1'),
        format: OutputFormat.jpeg,
        quality: QualitySpec(minBytes: 750000),
      );
      final ok = (await engine().run(request)).okOrNull!;
      expect(ok.actualBytes, greaterThanOrEqualTo(750000));
      expect(ok.appliedQuality, greaterThan(85));
      expect(ok.warnings, isNot(contains(ExportWarning.belowMinimumSize)));
      expect(entries.records.single.request.quality.minBytes, 750000);
    },
  );

  test('a floor the source cannot support warns, and does not fail', () async {
    const request = ExportRequest(
      source: CurrentOfEntrySource('entry-1'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(minBytes: 5000000),
    );
    final ok = (await engine().run(request)).okOrNull!;
    expect(ok.appliedQuality, 100);
    expect(ok.warnings, contains(ExportWarning.belowMinimumSize));
    expect(entries.records.single.status, 'SUCCESS');
  });

  test('with the padding flag, a JPEG under its floor is padded up to it '
      'and says so', () async {
    const request = ExportRequest(
      source: CurrentOfEntrySource('entry-1'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(minBytes: 5000000),
      extensions: {exportPadToMinimumBytes: true},
    );
    final ok = (await engine().run(request)).okOrNull!;
    expect(ok.actualBytes, greaterThanOrEqualTo(5000000));
    expect(ok.warnings, contains(ExportWarning.paddedToMinimumSize));
    expect(ok.warnings, isNot(contains(ExportWarning.belowMinimumSize)));
    expect(
      entries.records.single.request.extensions[exportPadToMinimumBytes],
      isTrue,
    );
  });

  test('a floor together with a cap lands the export between them', () async {
    const request = ExportRequest(
      source: CurrentOfEntrySource('entry-1'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(minBytes: 700000, maxBytes: 750000),
    );
    final ok = (await engine().run(request)).okOrNull!;
    expect(ok.actualBytes, greaterThanOrEqualTo(700000));
    expect(ok.actualBytes, lessThanOrEqualTo(750000));
    expect(ok.warnings, isNot(contains(ExportWarning.belowMinimumSize)));
  });

  test('resolver warnings flow into the result', () async {
    final ok = (await engine(
      sources: [
        resolved(warnings: const [ExportWarning.sourceChanged]),
      ],
    ).run(jpegOriginal)).okOrNull!;
    expect(ok.warnings, contains(ExportWarning.sourceChanged));
  });

  test('validation failures are not recorded', () async {
    const bad = ExportRequest(
      source: CurrentOfEntrySource('entry-1'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(quality: 0),
    );
    expect((await engine().run(bad)).errOrNull, isA<InvalidExportDimensions>());
    expect(entries.records, isEmpty);
  });

  test('custom paper is validated: dimensions required and bounded', () {
    Result<ValidatedRequest, VaultFailure> validate(PageLayoutSpec page) =>
        validateExportRequest(
          ExportRequest(
            source: const CurrentOfEntrySource('e'),
            format: OutputFormat.pdf,
            quality: const QualitySpec(),
            page: page,
          ),
          supportedFormats: {OutputFormat.pdf},
        );
    expect(
      validate(const PageLayoutSpec(paper: PaperSize.custom)).errOrNull,
      isA<InvalidExportDimensions>(),
    );
    expect(
      validate(
        const PageLayoutSpec(
          paper: PaperSize.custom,
          customWidthMm: 3000,
          customHeightMm: 100,
        ),
      ).errOrNull,
      isA<InvalidExportDimensions>(),
    );
    expect(
      validate(
        const PageLayoutSpec(
          paper: PaperSize.custom,
          customWidthMm: 89,
          customHeightMm: 127,
        ),
      ).isOk,
      isTrue,
    );
    // Copies are bounded: a sheet of cut-outs, not a print run.
    expect(
      validate(const PageLayoutSpec(paper: PaperSize.a4, copies: 0)).errOrNull,
      isA<InvalidExportDimensions>(),
    );
    expect(
      validate(const PageLayoutSpec(paper: PaperSize.a4, copies: 65)).errOrNull,
      isA<InvalidExportDimensions>(),
    );
    expect(
      validate(const PageLayoutSpec(paper: PaperSize.a4, copies: 8)).isOk,
      isTrue,
    );
    // A flow layout's item width must be positive when set.
    expect(
      validate(
        const PageLayoutSpec(
          paper: PaperSize.a4,
          layout: LayoutMode.flow,
          contentWidthMm: 0,
        ),
      ).errOrNull,
      isA<InvalidExportDimensions>(),
    );
    expect(
      validate(
        const PageLayoutSpec(
          paper: PaperSize.a4,
          layout: LayoutMode.flow,
          contentWidthMm: 85.6,
        ),
      ).isOk,
      isTrue,
    );
  });

  test('the size range outranks the dimensions: the output shrinks, '
      'keeping the shape, and says so', () async {
    // 1000 × 800 asked for, and a cap the encoder cannot meet at that
    // size even at the quality floor (the fake's curve: bytes scale
    // with area, ~0.02–1.0 bytes per pixel).
    const request = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(maxBytes: 20000),
      raster: RasterSpec(width: 1000, height: 800),
    );
    final result = await engine().run(request);
    final ok = result.okOrNull!;
    expect(ok.actualBytes, lessThanOrEqualTo(20000));
    // Smaller than asked for, but the same 5:4 shape.
    expect(ok.outWidth, lessThan(1000));
    expect(ok.outWidth / ok.outHeight, closeTo(1000 / 800, 0.02));
    expect(ok.warnings, contains(ExportWarning.dimensionsReducedForSize));
    // A cap it *can* hold at the asked-for size leaves the pixels alone.
    const roomy = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(maxBytes: 900000),
      raster: RasterSpec(width: 1000, height: 800),
    );
    final kept = (await engine().run(roomy)).okOrNull!;
    expect((kept.outWidth, kept.outHeight), (1000, 800));
    expect(
      kept.warnings,
      isNot(contains(ExportWarning.dimensionsReducedForSize)),
    );
  });

  test('every validation rule rejects its input', () {
    Result<ValidatedRequest, VaultFailure> v(ExportRequest r) =>
        validateExportRequest(
          r,
          supportedFormats: {OutputFormat.jpeg, OutputFormat.png},
        );
    const src = SingleVersionSource('v');
    expect(
      v(
        const ExportRequest(
          source: src,
          format: OutputFormat.webp,
          quality: QualitySpec(),
        ),
      ).errOrNull,
      isA<UnsupportedFormat>(),
    );
    expect(
      v(
        const ExportRequest(
          source: DocumentPagesSource([]),
          format: OutputFormat.jpeg,
          quality: QualitySpec(),
        ),
      ).errOrNull,
      isA<InvalidExportDimensions>(),
    );
    expect(
      v(
        const ExportRequest(
          source: src,
          format: OutputFormat.jpeg,
          quality: QualitySpec(),
          raster: RasterSpec(width: 30000),
        ),
      ).errOrNull,
      isA<InvalidExportDimensions>(),
    );
    expect(
      v(
        const ExportRequest(
          source: src,
          format: OutputFormat.jpeg,
          quality: QualitySpec(),
          raster: RasterSpec(width: 100, unit: DimensionUnit.mm),
        ),
      ).errOrNull,
      isA<InvalidExportDimensions>(),
    );
    expect(
      v(
        const ExportRequest(
          source: src,
          format: OutputFormat.jpeg,
          quality: QualitySpec(targetBytes: 10, maxBytes: 5),
        ),
      ).errOrNull,
      isA<InvalidExportDimensions>(),
    );
    expect(
      v(
        const ExportRequest(
          source: src,
          format: OutputFormat.jpeg,
          quality: QualitySpec(minBytes: 0),
        ),
      ).errOrNull,
      isA<InvalidExportDimensions>(),
    );
    expect(
      v(
        const ExportRequest(
          source: src,
          format: OutputFormat.jpeg,
          quality: QualitySpec(minBytes: 10, maxBytes: 5),
        ),
      ).errOrNull,
      isA<InvalidExportDimensions>(),
    );
    expect(
      v(
        const ExportRequest(
          source: src,
          format: OutputFormat.jpeg,
          quality: QualitySpec(minBytes: 10, targetBytes: 5),
        ),
      ).errOrNull,
      isA<InvalidExportDimensions>(),
    );
    expect(
      v(
        const ExportRequest(
          source: src,
          format: OutputFormat.jpeg,
          quality: QualitySpec(minBytes: 5, targetBytes: 10, maxBytes: 20),
        ),
      ).isOk,
      isTrue,
    );
    // PNG + hard cap + no downscale fails immediately (§11.4).
    expect(
      v(
        const ExportRequest(
          source: src,
          format: OutputFormat.png,
          quality: QualitySpec(maxBytes: 5000, allowDownscale: false),
        ),
      ).errOrNull,
      isA<SizeUnattainable>(),
    );
    expect(
      v(
        const ExportRequest(
          source: src,
          format: OutputFormat.jpeg,
          quality: QualitySpec(),
          page: PageLayoutSpec(paper: PaperSize.a4),
        ),
      ).errOrNull,
      isA<InvalidExportDimensions>(),
    );
  });

  test('pdf is unsupported until a composer is wired', () async {
    const request = ExportRequest(
      source: CurrentOfEntrySource('entry-1'),
      format: OutputFormat.pdf,
      quality: QualitySpec(),
      page: PageLayoutSpec(paper: PaperSize.a4),
    );
    expect((await engine().run(request)).errOrNull, isA<UnsupportedFormat>());
  });

  group('embeddedPixels (§11.4)', () {
    test('shrinks a large source to the frame at the requested dpi', () {
      // 50.8mm × 38.1mm at 300 dpi = 600 × 450 px needed.
      final target = ExportEngineImpl.embeddedPixels(
        const RectMm(10, 10, 50.8, 38.1),
        300,
        sourceWidth: 2400,
        sourceHeight: 1800,
      );
      expect(target.width, 600);
      expect(target.height, 450);
    });

    test('never upscales a small source', () {
      final target = ExportEngineImpl.embeddedPixels(
        const RectMm(10, 10, 100, 100),
        300,
        sourceWidth: 200,
        sourceHeight: 150,
      );
      expect((target.width, target.height), (200, 150));
    });

    test('a lower dpi shrinks further', () {
      const frame = RectMm(0, 0, 100, 80);
      final hi = ExportEngineImpl.embeddedPixels(
        frame,
        300,
        sourceWidth: 4000,
        sourceHeight: 3200,
      );
      final lo = ExportEngineImpl.embeddedPixels(
        frame,
        150,
        sourceWidth: 4000,
        sourceHeight: 3200,
      );
      expect(lo.width * lo.height, lessThan(hi.width * hi.height));
    });
  });

  group('pdf path (§11.3, §11.4)', () {
    late FakePdfComposer pdf;

    ExportEngineImpl pdfEngine({
      List<ResolvedSource>? sources,
      int baseBytes = 20000,
    }) {
      pdf = FakePdfComposer(baseBytes: baseBytes);
      return ExportEngineImpl(
        entries: entries,
        blobStore: store,
        raster: raster,
        resolver: CannedResolver(sources ?? [resolved()]),
        clock: clock,
        ids: SequenceIds(),
        deviceId: 'device-a',
        pdf: pdf,
      );
    }

    const a4Single = ExportRequest(
      source: CurrentOfEntrySource('entry-1'),
      format: OutputFormat.pdf,
      quality: QualitySpec(),
      page: PageLayoutSpec(paper: PaperSize.a4),
    );

    test('an id pair composes side-by-side on one A4 page', () async {
      const request = ExportRequest(
        source: IdPairSource(front: 'v-1', back: 'v-2'),
        format: OutputFormat.pdf,
        quality: QualitySpec(quality: 90),
        page: PageLayoutSpec(
          paper: PaperSize.a4,
          layout: LayoutMode.sideBySide,
        ),
      );
      final ok = (await pdfEngine(
        sources: [
          resolved(),
          resolved(versionId: 'v-2'),
        ],
      ).run(request)).okOrNull!;
      expect(ok.format, OutputFormat.pdf);
      expect(ok.pageCount, 1);
      expect(ok.appliedQuality, 90);
      expect(ok.effectiveDpi, 300);
      expect(pdf.lastRequest!.placements, hasLength(2));
      expect(pdf.lastRequest!.images, hasLength(2));
      final record = entries.records.single;
      expect(record.status, 'SUCCESS');
      expect(record.format, 'PDF');
      expect(record.layout, 'SIDE_BY_SIDE');
      expect(record.paperSize, 'A4');
      expect(record.sources, hasLength(2));
    });

    test(
      'an id pair sits front beside back on one page, at card width',
      () async {
        const request = ExportRequest(
          source: IdPairSource(front: 'v-1', back: 'v-2'),
          format: OutputFormat.pdf,
          quality: QualitySpec(quality: 90),
          page: PageLayoutSpec(
            paper: PaperSize.a4,
            layout: LayoutMode.tile,
            contentWidthMm: 85.6,
          ),
        );
        final ok = (await pdfEngine(
          sources: [
            resolved(),
            resolved(versionId: 'v-2'),
          ],
        ).run(request)).okOrNull!;
        // The page count comes from where the items landed, not a grid.
        expect(ok.pageCount, 1);
        final placements = pdf.lastRequest!.placements;
        expect(placements, hasLength(2));
        expect(placements[0].frame.left, 10);
        expect(placements[0].frame.top, 10);
        expect(placements[0].frame.width, 85.6);
        // Two cards and the 8 mm between them are 179.2 of A4's 190 mm
        // of printable width, so the back sits beside the front.
        expect(placements[1].frame.top, 10);
        expect(placements[1].frame.left, closeTo(10 + 85.6 + 8, 0.001));
        expect(placements[1].frame.right, lessThanOrEqualTo(200));
        expect(entries.records.single.layout, 'TILE');
      },
    );

    test(
      'a sheet of copies embeds one image and places it many times',
      () async {
        const request = ExportRequest(
          source: CurrentOfEntrySource('entry-1'),
          format: OutputFormat.pdf,
          quality: QualitySpec(quality: 90),
          page: PageLayoutSpec(
            paper: PaperSize.a4,
            layout: LayoutMode.tile,
            contentWidthMm: 35,
            copies: 8,
          ),
        );
        final ok = (await pdfEngine().run(request)).okOrNull!;
        expect(ok.pageCount, 1);
        // Eight placements, one raster: the copies cost no extra decode.
        expect(pdf.lastRequest!.placements, hasLength(8));
        expect(pdf.lastRequest!.images, hasLength(1));
        expect(entries.records.single.layout, 'TILE');
      },
    );

    test('a caption reserves a band under the image, not over it', () async {
      const request = ExportRequest(
        source: CurrentOfEntrySource('entry-1'),
        format: OutputFormat.pdf,
        quality: QualitySpec(quality: 90),
        page: PageLayoutSpec(
          paper: PaperSize.a4,
          layout: LayoutMode.tile,
          contentWidthMm: 35,
        ),
        caption: CaptionSpec(text: 'ANITA SHARMA · 2026-09-23'),
      );
      final ok = (await pdfEngine().run(request)).okOrNull!;
      expect(ok.pageCount, 1);
      final cell = pdf.lastRequest!.placements.single;
      // 35 mm wide; the source is 1000 × 800, so the picture is 28 mm
      // and the 6 mm band sits under it inside the same frame — fixed,
      // not scaled with the image.
      expect(cell.frame.width, 35);
      expect(cell.frame.height, closeTo(28 + 6, 0.01));
      expect(pdf.lastRequest!.caption!.text, 'ANITA SHARMA · 2026-09-23');
      // The raster is planned for the picture, not the band.
      final plan = raster.plans.last;
      expect(plan.height! / plan.width!, closeTo(800 / 1000, 0.02));
    });

    test('the pdf path reports pipeline stages, not page counts', () async {
      final stages = <int>[];
      final result = await pdfEngine().run(
        a4Single,
        progress: (done, total) {
          stages.add(done);
          expect(total, ExportStage.values.length);
        },
      );
      expect(result.isOk, isTrue);
      // Monotonic through the same stage indices the raster path uses;
      // the composer's per-image progress never leaks into the sink.
      expect(stages, [
        ExportStage.validate.index,
        ExportStage.resolve.index,
        ExportStage.raster.index,
        ExportStage.encode.index,
        ExportStage.seal.index,
        ExportStage.record.index,
      ]);
    });

    test('actualSize places an image at its 300 dpi print size', () async {
      // 1000 × 800 px at 300 dpi = 84.667 × 67.733 mm: well inside A4's
      // printable area, so it must not be stretched to the cell.
      final result = await pdfEngine().run(
        const ExportRequest(
          source: CurrentOfEntrySource('entry-1'),
          format: OutputFormat.pdf,
          quality: QualitySpec(),
          page: PageLayoutSpec(
            paper: PaperSize.a4,
            cellFit: CellFit.actualSize,
          ),
        ),
      );
      expect(result.isOk, isTrue);
      final placed = pdf.lastRequest!.placements.single;
      expect(placed.frame.width, closeTo(84.667, 0.01));
      expect(placed.frame.height, closeTo(67.733, 0.01));
    });

    test('rasters are prepared per dpi round, sized to the frame, and '
        'disposed', () async {
      // 1000 × 800 source in the A4 single cell (190 mm wide) at 300 dpi
      // wants 2244 px: shrink only, so the source size is kept.
      final ok = (await pdfEngine().run(a4Single)).okOrNull!;
      expect(ok.pageCount, 1);
      expect(raster.prepared, hasLength(1));
      expect(raster.lastPlan!.width, 1000);
      expect(raster.lastPlan!.height, 800);
      expect(
        raster.lastPlan!.fit,
        FitMode.contain,
      ); // the default: shrink within
      expect(pdf.lastRequest!.images.single, same(raster.prepared.single));
      expect(raster.prepared.single.disposed, isTrue);
    });

    test('a dpi round re-prepares smaller rasters; a quality probe does '
        'not', () async {
      final engine = pdfEngine(
        sources: [resolved(width: 4000, height: 3000)],
        baseBytes: 2000000,
      );
      final result = await engine.run(
        const ExportRequest(
          source: CurrentOfEntrySource('entry-1'),
          format: OutputFormat.pdf,
          quality: QualitySpec(maxBytes: 500000),
          page: PageLayoutSpec(paper: PaperSize.a4),
        ),
      );
      expect(result.isOk, isTrue);
      final dpis = pdf.probes.map((p) => p.effectiveDpi).toSet();
      expect(dpis.length, greaterThan(1));
      // One prepare per dpi round, not per probe.
      expect(raster.prepared, hasLength(dpis.length));
      expect(pdf.probes.length, greaterThan(raster.prepared.length));
      expect(raster.prepared.every((r) => r.disposed), isTrue);
      // Each round asked for fewer pixels than the last.
      final widths = raster.plans.map((p) => p.width!).toList();
      for (var i = 1; i < widths.length; i++) {
        expect(widths[i], lessThan(widths[i - 1]));
      }
    });

    test(
      'a long document streams its pages: one raster alive at a time, '
      'every quality probe still lands (§17 Phase 6 "without OOM")',
      () async {
        // 100 pages of 4000 × 3000 in A4 single cells at 300 dpi want
        // 2244 × 2992 each: far over the 16 MP live budget.
        final sources = [
          for (var i = 0; i < 100; i++)
            resolved(versionId: 'v-$i', width: 4000, height: 3000),
        ];
        raster = FakeRasterEngine(width: 4000, height: 3000);
        final engine = pdfEngine(sources: sources, baseBytes: 30000);
        final result = await engine.run(
          const ExportRequest(
            source: CurrentOfEntrySource('entry-1'),
            format: OutputFormat.pdf,
            quality: QualitySpec(targetBytes: 2000000),
            page: PageLayoutSpec(paper: PaperSize.a4),
          ),
        );
        final ok = result.okOrNull!;
        expect(ok.pageCount, 100);
        expect(pdf.probes.length, greaterThan(1));
        // Streamed: the composer received wrappers, and every real
        // raster was released before the next was prepared.
        expect(raster.maxAlive, 1);
        expect(raster.prepared.every((r) => r.disposed), isTrue);
        expect(pdf.lastRequest!.images, hasLength(100));
        expect(pdf.lastRequest!.images.first.width, 2244);
      },
    );

    test('a short document keeps its rasters live across probes', () async {
      final engine = pdfEngine(
        sources: [resolved(width: 4000, height: 3000)],
        baseBytes: 30000,
      );
      final result = await engine.run(
        const ExportRequest(
          source: CurrentOfEntrySource('entry-1'),
          format: OutputFormat.pdf,
          quality: QualitySpec(targetBytes: 20000),
          page: PageLayoutSpec(paper: PaperSize.a4),
        ),
      );
      expect(result.isOk, isTrue);
      expect(pdf.probes.length, greaterThan(1));
      // One prepare for the round the probes ran in, not one per probe.
      expect(raster.prepared.length, lessThan(pdf.probes.length));
      expect(raster.prepared.every((r) => r.disposed), isTrue);
    });

    test('custom paper composes at its own size', () async {
      final ok = (await pdfEngine().run(
        const ExportRequest(
          source: CurrentOfEntrySource('entry-1'),
          format: OutputFormat.pdf,
          quality: QualitySpec(),
          page: PageLayoutSpec(
            paper: PaperSize.custom,
            customWidthMm: 100,
            customHeightMm: 150,
          ),
        ),
      )).okOrNull!;
      expect((ok.outWidth, ok.outHeight), (100, 150));
      final placed = pdf.lastRequest!.placements.single;
      // 1000 × 800 in an 80 × 130 mm cell: width-bound, centred.
      expect(placed.frame.width, closeTo(80, 0.01));
      expect(placed.frame.height, closeTo(64, 0.01));
      expect(placed.frame.left, closeTo(10, 0.01));
      expect(placed.frame.top, closeTo(10 + (130 - 64) / 2, 0.01));
      expect(entries.records.single.paperSize, 'CUSTOM');
    });

    test('a page that cannot be prepared fails naming the page', () async {
      raster = FakeRasterEngine(failure: const UnsupportedFormat('broken'));
      final result = await pdfEngine(
        sources: [
          resolved(),
          resolved(versionId: 'v-2'),
        ],
      ).run(a4Single);
      final failure = result.errOrNull;
      expect(failure, isA<PdfGenerationFailed>());
      expect((failure! as PdfGenerationFailed).pageIndex, 0);
      expect(entries.records.single.status, 'FAILED');
    });

    test('an unconstrained pdf composes exactly once at defaults', () async {
      final ok = (await pdfEngine().run(a4Single)).okOrNull!;
      expect(pdf.probes, [(quality: 85, effectiveDpi: 300)]);
      expect(ok.warnings, isEmpty);
      expect(store.classes[ok.artifactBlobId], StorageClass.exportArtifact);
    });

    test('quality and colour flow into the compose request', () async {
      const request = ExportRequest(
        source: CurrentOfEntrySource('entry-1'),
        format: OutputFormat.pdf,
        quality: QualitySpec(quality: 55),
        page: PageLayoutSpec(paper: PaperSize.a5),
        color: ColorSpec(grayscale: true),
      );
      await pdfEngine().run(request);
      expect(pdf.probes.single.quality, 55);
      expect(pdf.lastRequest!.color.grayscale, isTrue);
    });

    test('a quality search lands a 10 KB target within tolerance', () async {
      const request = ExportRequest(
        source: CurrentOfEntrySource('entry-1'),
        format: OutputFormat.pdf,
        quality: QualitySpec(targetBytes: 10000),
        page: PageLayoutSpec(paper: PaperSize.a4),
      );
      final ok = (await pdfEngine().run(request)).okOrNull!;
      expect(ok.actualBytes, lessThanOrEqualTo(10000));
      expect(ok.actualBytes, greaterThanOrEqualTo(9000));
      expect(ok.warnings, isNot(contains(ExportWarning.targetSizeMissed)));
      expect(pdf.probes.length, greaterThan(1));
    });

    test(
      'dpi downscale rounds engage when the quality floor is not enough',
      () async {
        const request = ExportRequest(
          source: CurrentOfEntrySource('entry-1'),
          format: OutputFormat.pdf,
          quality: QualitySpec(maxBytes: 6000),
          page: PageLayoutSpec(paper: PaperSize.a4),
        );
        final ok = (await pdfEngine().run(request)).okOrNull!;
        expect(ok.actualBytes, lessThanOrEqualTo(6000));
        expect(ok.effectiveDpi, lessThan(300));
        expect(ok.appliedQuality, lessThan(85));
        expect(pdf.probes.where((p) => p.effectiveDpi < 300), isNotEmpty);
      },
    );

    test('maxBytes that cannot be met is a hard failure, recorded', () async {
      const request = ExportRequest(
        source: CurrentOfEntrySource('entry-1'),
        format: OutputFormat.pdf,
        quality: QualitySpec(maxBytes: 1000, allowDownscale: false),
        page: PageLayoutSpec(paper: PaperSize.a4),
      );
      final result = await pdfEngine().run(request);
      expect(result.errOrNull, isA<SizeUnattainable>());
      expect(entries.records.single.status, 'FAILED');
      expect(entries.records.single.failureCode, 'SIZE_UNATTAINABLE');
      expect(
        store.classes.values,
        isNot(contains(StorageClass.exportArtifact)),
      );
    });

    test('a missed best-effort target warns instead of failing', () async {
      const request = ExportRequest(
        source: CurrentOfEntrySource('entry-1'),
        format: OutputFormat.pdf,
        quality: QualitySpec(targetBytes: 4000),
        page: PageLayoutSpec(paper: PaperSize.a4),
      );
      final ok = (await pdfEngine().run(request)).okOrNull!;
      expect(ok.warnings, contains(ExportWarning.targetSizeMissed));
      expect(ok.warnings, contains(ExportWarning.qualityFloorReached));
      expect(ok.actualBytes, greaterThan(4000));
    });

    test('minBytes grows an otherwise-unconstrained pdf', () async {
      // q85 = 17 560 B, q100 = 20 500 B (baseBytes 20 000, one page).
      const request = ExportRequest(
        source: CurrentOfEntrySource('entry-1'),
        format: OutputFormat.pdf,
        quality: QualitySpec(minBytes: 19000),
        page: PageLayoutSpec(paper: PaperSize.a4),
      );
      final ok = (await pdfEngine().run(request)).okOrNull!;
      expect(ok.actualBytes, greaterThanOrEqualTo(19000));
      expect(ok.actualBytes, lessThanOrEqualTo(20500));
      expect(ok.appliedQuality, greaterThan(85));
      expect(ok.warnings, isNot(contains(ExportWarning.belowMinimumSize)));
    });

    test('a pdf floor the source cannot support warns, not fails', () async {
      const request = ExportRequest(
        source: CurrentOfEntrySource('entry-1'),
        format: OutputFormat.pdf,
        quality: QualitySpec(minBytes: 25000),
        page: PageLayoutSpec(paper: PaperSize.a4),
      );
      final ok = (await pdfEngine().run(request)).okOrNull!;
      expect(ok.appliedQuality, 100);
      expect(ok.actualBytes, 20500);
      expect(ok.warnings, contains(ExportWarning.belowMinimumSize));
    });

    test('a pdf floor together with a cap lands between them', () async {
      const request = ExportRequest(
        source: CurrentOfEntrySource('entry-1'),
        format: OutputFormat.pdf,
        quality: QualitySpec(minBytes: 18500, maxBytes: 20000),
        page: PageLayoutSpec(paper: PaperSize.a4),
      );
      final ok = (await pdfEngine().run(request)).okOrNull!;
      expect(ok.actualBytes, greaterThanOrEqualTo(18500));
      expect(ok.actualBytes, lessThanOrEqualTo(20000));
      expect(ok.warnings, isNot(contains(ExportWarning.belowMinimumSize)));
    });

    test('a composer failure is recorded as FAILED', () async {
      pdf = FakePdfComposer(failure: const PdfGenerationFailed(pageIndex: 0));
      final broken = ExportEngineImpl(
        entries: entries,
        blobStore: store,
        raster: raster,
        resolver: CannedResolver([resolved()]),
        clock: clock,
        ids: SequenceIds(),
        deviceId: 'device-a',
        pdf: pdf,
      );
      final result = await broken.run(a4Single);
      expect(result.errOrNull, isA<PdfGenerationFailed>());
      expect(entries.records.single.status, 'FAILED');
      expect(entries.records.single.failureCode, 'PDF_GENERATION_FAILED');
    });
  });

  test('two images in a raster format need pdf; recorded as FAILED', () async {
    final result = await engine(
      sources: [
        resolved(),
        resolved(versionId: 'v-2'),
      ],
    ).run(jpegOriginal);
    expect(result.errOrNull, isA<UnsupportedFormat>());
    expect(entries.records.single.status, 'FAILED');
    expect(entries.records.single.sources, hasLength(2));
  });

  test('a resolver failure surfaces unchanged and unrecorded', () async {
    final result = await engine(
      resolveFailure: const MissingVersion('v-9'),
    ).run(jpegOriginal);
    expect(result.errOrNull, isA<MissingVersion>());
    expect(entries.records, isEmpty);
  });

  test('cancellation records CANCELLED and leaves no artifact', () async {
    final token = CancellationToken()..cancel();
    final result = await engine().run(jpegOriginal, cancel: token);
    expect(result.errOrNull, isA<OperationCancelled>());
    expect(entries.records.single.status, 'CANCELLED');
    expect(entries.records.single.failureCode, isNull);
    expect(store.classes.values, isNot(contains(StorageClass.exportArtifact)));
  });

  test('a record that fails to persist purges its orphaned artifact', () async {
    entries.failNextRecord = const DatabaseFailure('disk full');
    final result = await engine().run(jpegOriginal);
    expect(result.errOrNull, isA<DatabaseFailure>());
    expect(store.purged, hasLength(1));
    expect(store.classes.keys, isNot(contains(store.purged.single)));
  });

  test('rasters are disposed after use', () async {
    await engine().run(jpegOriginal);
    expect(raster.lastRaster!.disposed, isTrue);
  });

  test('progress reports the stages in order', () async {
    final stages = <int>[];
    await engine().run(jpegOriginal, progress: (done, _) => stages.add(done));
    expect(stages, [0, 1, 2, 3, 4, 5, 6]);
  });
}
