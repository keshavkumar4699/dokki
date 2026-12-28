/// `encodeExportRequest`/`decodeExportRequest` (§6.3 "`request_json` is
/// the replayable source of truth"): every field round-trips, including
/// what §17's size-range and dimension-unit additions added.
library;

import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_persistence/vault_persistence.dart';

void main() {
  test('minBytes round-trips alongside targetBytes and maxBytes', () {
    const request = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(
        minBytes: 100000,
        targetBytes: 150000,
        maxBytes: 200000,
      ),
    );
    final decoded = decodeExportRequest(encodeExportRequest(request));
    expect(decoded.quality.minBytes, 100000);
    expect(decoded.quality.targetBytes, 150000);
    expect(decoded.quality.maxBytes, 200000);
  });

  test('a request with no minBytes decodes it as null, not zero', () {
    const request = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(targetBytes: 150000),
    );
    final decoded = decodeExportRequest(encodeExportRequest(request));
    expect(decoded.quality.minBytes, isNull);
  });

  test('every DimensionUnit round-trips, including cm', () {
    for (final unit in DimensionUnit.values) {
      final request = ExportRequest(
        source: const SingleVersionSource('v-1'),
        format: OutputFormat.png,
        quality: const QualitySpec(),
        raster: RasterSpec(
          width: 100,
          height: 100,
          unit: unit,
          dpi: unit == DimensionUnit.px ? null : 300,
        ),
      );
      final decoded = decodeExportRequest(encodeExportRequest(request));
      expect(decoded.raster!.unit, unit, reason: unit.name);
    }
  });

  test('a flow page layout round-trips with its content width', () {
    const request = ExportRequest(
      source: IdPairSource(front: 'v-1', back: 'v-2'),
      format: OutputFormat.pdf,
      quality: QualitySpec(quality: 90),
      page: PageLayoutSpec(
        paper: PaperSize.a4,
        layout: LayoutMode.flow,
        contentWidthMm: 85.6,
        centerContent: false,
      ),
    );
    final decoded = decodeExportRequest(encodeExportRequest(request));
    expect(decoded.page!.layout, LayoutMode.flow);
    expect(decoded.page!.contentWidthMm, 85.6);
    expect(decoded.page!.centerContent, isFalse);

    // A tiled sheet carries its copy count.
    const sheet = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.pdf,
      quality: QualitySpec(),
      page: PageLayoutSpec(
        paper: PaperSize.a4,
        layout: LayoutMode.tile,
        contentWidthMm: 35,
        copies: 8,
      ),
    );
    final tiled = decodeExportRequest(encodeExportRequest(sheet)).page!;
    expect(tiled.layout, LayoutMode.tile);
    expect(tiled.copies, 8);

    // Older requests carry no content width: null, not zero.
    const grid = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.pdf,
      quality: QualitySpec(),
      page: PageLayoutSpec(paper: PaperSize.a4, layout: LayoutMode.grid),
    );
    expect(
      decodeExportRequest(encodeExportRequest(grid)).page!.contentWidthMm,
      isNull,
    );
    // ...and no copy count: one, not zero.
    expect(decodeExportRequest(encodeExportRequest(grid)).page!.copies, 1);
  });

  test('a caption round-trips, and its absence stays absent', () {
    const request = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.pdf,
      quality: QualitySpec(),
      page: PageLayoutSpec(paper: PaperSize.a4),
      caption: CaptionSpec(text: 'ANITA · 2026-09-23', heightMm: 8),
    );
    final decoded = decodeExportRequest(encodeExportRequest(request));
    expect(decoded.caption!.text, 'ANITA · 2026-09-23');
    expect(decoded.caption!.heightMm, 8);
    expect(decoded.caption!.fontSizePt, 7);

    const plain = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(),
    );
    expect(decodeExportRequest(encodeExportRequest(plain)).caption, isNull);
  });

  test('several items, each on its own page or sheet, round-trip', () {
    const request = ExportRequest(
      source: SeveralSource([
        ExportPart(
          DocumentPagesSource(['v-1', 'v-2']),
          page: PageLayoutSpec(paper: PaperSize.a4),
        ),
        ExportPart(
          IdPairSource(front: 'v-3', back: 'v-4'),
          sheet: SheetSpec(
            widthMm: 179.2,
            heightMm: 90,
            cells: [
              SheetCell(RectMm(0, 0, 85.6, 54)),
              SheetCell(RectMm(93.6, 0, 85.6, 54), fit: FitMode.cover),
            ],
          ),
        ),
        ExportPart(CurrentOfEntrySource('e-1')),
      ]),
      format: OutputFormat.pdf,
      quality: QualitySpec(quality: 90, maxBytes: 300 * 1024),
      page: PageLayoutSpec(paper: PaperSize.a4),
    );
    final decoded = decodeExportRequest(encodeExportRequest(request));
    final parts = (decoded.source as SeveralSource).parts;
    expect(parts, hasLength(3));
    expect((parts[0].source as DocumentPagesSource).pages, ['v-1', 'v-2']);
    expect(parts[0].page!.paper, PaperSize.a4);
    expect(parts[0].sheet, isNull);
    expect((parts[1].source as IdPairSource).back, 'v-4');
    expect(parts[1].page, isNull);
    final sheet = parts[1].sheet!;
    expect((sheet.widthMm, sheet.heightMm), (179.2, 90));
    expect(sheet.cells[1].frame, const RectMm(93.6, 0, 85.6, 54));
    expect(sheet.cells.map((c) => c.fit), [FitMode.contain, FitMode.cover]);
    expect((parts[2].source as CurrentOfEntrySource).entryId, 'e-1');
  });

  test('what is drawn on a copy round-trips', () {
    const marks = <CopyMark>[
      StampMark(
        left: 0.6,
        top: 0.8,
        width: 0.3,
        signature: 'v-sign',
        lines: ['Self attested', 'अनिता'],
        on: 2,
      ),
      StampMark(left: 0, top: 0, width: 1),
      AcrossMark('Only for KYC'),
      StripMark(['ANITA', '28-12-2026'], foot: 0.75),
      CoverMark(RectN(0.1, 0.2, 0.5, 0.25), on: 0),
    ];
    const request = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(),
      sheet: SheetSpec(
        widthMm: 35,
        heightMm: 60,
        cells: [SheetCell(RectMm(0, 0, 35, 45), fit: FitMode.cover)],
      ),
      marks: marks,
    );
    final decoded = decodeExportRequest(encodeExportRequest(request));
    expect(decoded.marks, marks);
    expect(decoded.sheet!.cells.single.frame, const RectMm(0, 0, 35, 45));
  });

  test('a request from before there were marks has none', () {
    const plain = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(),
    );
    final json = encodeExportRequest(plain);
    expect(json, isNot(contains('marks')));
    expect(json, isNot(contains('sheet')));
    final decoded = decodeExportRequest(json);
    expect(decoded.marks, isEmpty);
    expect(decoded.sheet, isNull);
  });

  test('a mark this build cannot read is refused, not left out', () {
    // The copy was to hide something: it must not leave without the bar.
    const request = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.jpeg,
      quality: QualitySpec(),
      marks: [CoverMark(RectN(0.1, 0.2, 0.5, 0.25))],
    );
    final json = encodeExportRequest(request);
    expect(
      () => decodeExportRequest(json.replaceFirst('"cover"', '"blur"')),
      throwsFormatException,
    );
    expect(
      () => decodeExportRequest(json.replaceFirst('"right":0.5', '"right":7')),
      throwsFormatException,
    );
  });

  test('an unrecognised unit falls back to px, not a crash', () {
    // A future build wrote a unit this one doesn't know about yet
    // (forward compat, §9.6's spirit applied to export requests too).
    const request = ExportRequest(
      source: SingleVersionSource('v-1'),
      format: OutputFormat.png,
      quality: QualitySpec(),
      raster: RasterSpec(width: 100),
    );
    final json = encodeExportRequest(
      request,
    ).replaceFirst('"unit":"px"', '"unit":"furlong"');
    final decoded = decodeExportRequest(json);
    expect(decoded.raster!.unit, DimensionUnit.px);
  });
}
