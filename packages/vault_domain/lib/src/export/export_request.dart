/// `ExportRequest` and its value objects (§11.1).
///
/// The full request is the replayable source of truth for an export record;
/// the persistence layer denormalises a few columns for fast list filtering.
library;

import '../ids.dart';
import '../imaging/image_op.dart';
import 'copy_mark.dart';
import 'placed_cell.dart' show RectMm, SizeMm;

enum OutputFormat {
  jpeg,
  png,
  webp,
  pdf;

  String get dbValue => name.toUpperCase();

  static OutputFormat? fromDbValue(String value) {
    for (final format in OutputFormat.values) {
      if (format.dbValue == value) {
        return format;
      }
    }
    return null;
  }
}

/// What to export. Sealed: new shapes are new subtypes, not nullable fields.
sealed class ExportSource {
  const ExportSource();
}

/// One specific version.
final class SingleVersionSource extends ExportSource {
  const SingleVersionSource(this.versionId);

  final VersionId versionId;
}

/// An ID's front and back (either may be null — front-only / back-only).
final class IdPairSource extends ExportSource {
  const IdPairSource({this.front, this.back});

  final VersionId? front;
  final VersionId? back;
}

/// Selected document pages, in order.
final class DocumentPagesSource extends ExportSource {
  const DocumentPagesSource(this.pages);

  final List<VersionId> pages;
}

/// Quick export: the current versions of whatever the entry holds.
final class CurrentOfEntrySource extends ExportSource {
  const CurrentOfEntrySource(this.entryId);

  final EntryId entryId;
}

/// Several items in one file, one after the other: the papers of a form
/// that takes a single PDF.
final class SeveralSource extends ExportSource {
  const SeveralSource(this.parts);

  final List<ExportPart> parts;
}

/// One item of a [SeveralSource], put on the page its own way.
final class ExportPart {
  const ExportPart(this.source, {this.sheet, this.page});

  /// Never a [SeveralSource] itself.
  final ExportSource source;
  final SheetSpec? sheet;

  /// How its pictures sit on the page; null for the request's own way. The
  /// paper is the request's either way: one file, one size of paper.
  final PageLayoutSpec? page;
}

/// Several pictures put together on one: an ID's two sides side by side
/// with room for a signature under them, a photo with the signature below
/// it. What is put together leaves as a single picture, on a PDF's page as
/// well as in a JPG.
final class SheetSpec {
  const SheetSpec({
    required this.widthMm,
    required this.heightMm,
    required this.cells,
  });

  final double widthMm;
  final double heightMm;

  /// Where each picture of the source goes, in order.
  final List<SheetCell> cells;

  SizeMm get size => SizeMm(widthMm, heightMm);
}

/// One picture's place on a [SheetSpec].
final class SheetCell {
  const SheetCell(this.frame, {this.fit = FitMode.contain});

  final RectMm frame;

  /// [FitMode.contain] leaves white around a picture of another shape,
  /// [FitMode.cover] cuts it to the frame's.
  final FitMode fit;
}

/// A physical/pixel unit for [RasterSpec] dimensions (§11.1, §17 "select
/// the dimension of export ... in cms, pixels, ratio").
enum DimensionUnit { px, mm, cm, inch }

/// How the output raster is sized.
final class RasterSpec {
  const RasterSpec({
    this.width,
    this.height,
    this.unit = DimensionUnit.px,
    this.dpi,
    this.fit = FitMode.cover,
    this.filter = ResampleFilter.lanczos,
  });

  /// At most one may be null ⇒ aspect preserved (§11.1).
  final int? width;
  final int? height;
  final DimensionUnit unit;

  /// Required when [unit] != px.
  final int? dpi;

  final FitMode fit;
  final ResampleFilter filter;
}

enum ResampleFilter { lanczos, bilinear, nearest }

/// Quality and size targets (§11.4).
final class QualitySpec {
  const QualitySpec({
    this.quality,
    this.targetBytes,
    this.maxBytes,
    this.minBytes,
    this.minQualityFloor = 40,
    this.allowDownscale = true,
  });

  /// 1..100, encoder-specific. `null` = encoder default (85).
  final int? quality;

  /// Best effort; missing it is a warning, not a failure.
  final int? targetBytes;

  /// HARD constraint; exceeding it is a failure (`SizeUnattainable`).
  final int? maxBytes;

  /// A floor, best effort: below it the solver raises quality (never
  /// pixel dimensions) toward 100 trying to reach it, without ever
  /// stepping past [maxBytes]. Honoured only when [quality] is left to
  /// the solver — an explicit quality is a promise the same way it is
  /// for [targetBytes] (§11.4) — and never for PNG, which has no
  /// quality lever to grow into. Falling short is a warning
  /// (`belowMinimumSize`), never a failure: a floor the source's own
  /// detail cannot support is not something more searching can fix.
  final int? minBytes;

  /// Don't produce mush.
  final int minQualityFloor;

  /// If the quality floor is hit, may we shrink the output?
  final bool allowDownscale;
}

enum PaperSize { a4, a5, letter, legal, custom }

enum Orientation { portrait, landscape }

enum LayoutMode {
  single('SINGLE'),
  sideBySide('SIDE_BY_SIDE'),
  vertical('VERTICAL'),
  grid('GRID'),

  /// Items one under the other from the content area's top-left corner,
  /// each at [PageLayoutSpec.contentWidthMm] (the area's width when
  /// unset), [PageLayoutSpec.spacingMm] apart, a new page whenever the
  /// next one would not fit — a photocopy of an ID card, front then
  /// back. Cell fit, centring and the grid dimensions do not apply.
  flow('FLOW'),

  /// Like [flow], but filling the row before starting the next one: as
  /// many items at [PageLayoutSpec.contentWidthMm] as the page is wide,
  /// left to right, top to bottom — a sheet of passport photos to cut
  /// out, usually with [PageLayoutSpec.copies] > 1.
  tile('TILE');

  const LayoutMode(this.dbValue);

  /// Stable DB value (§6.3 `export_records.layout`).
  final String dbValue;

  static LayoutMode? fromDbValue(String value) {
    for (final mode in LayoutMode.values) {
      if (mode.dbValue == value) {
        return mode;
      }
    }
    return null;
  }
}

enum CellFit { fitCell, fillCell, actualSize }

/// Margins in millimetres.
final class EdgeInsetsMm {
  const EdgeInsetsMm({
    this.left = 10,
    this.top = 10,
    this.right = 10,
    this.bottom = 10,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;

  static const zero = EdgeInsetsMm(left: 0, top: 0, right: 0, bottom: 0);
}

/// Paper + placement rules for PDF output (§11.1).
final class PageLayoutSpec {
  const PageLayoutSpec({
    required this.paper,
    this.orientation = Orientation.portrait,
    this.margins = const EdgeInsetsMm(),
    this.spacingMm = 8,
    this.layout = LayoutMode.single,
    this.gridColumns = 2,
    this.gridRows = 2,
    this.cellFit = CellFit.fitCell,
    this.centerContent = true,
    this.customWidthMm,
    this.customHeightMm,
    this.contentWidthMm,
    this.copies = 1,
    this.captionBandMm = 0,
  });

  final PaperSize paper;
  final Orientation orientation;

  /// The sheet in millimetres when [paper] is [PaperSize.custom]
  /// (portrait; [orientation] still applies). Ignored otherwise.
  final double? customWidthMm;
  final double? customHeightMm;
  final EdgeInsetsMm margins;
  final double spacingMm;
  final LayoutMode layout;

  /// Grid dimensions when [layout] is [LayoutMode.grid].
  final int gridColumns;
  final int gridRows;

  final CellFit cellFit;
  final bool centerContent;

  /// Each item's width in millimetres under [LayoutMode.flow] and
  /// [LayoutMode.tile] (aspect kept; shrunk only when it would not fit
  /// the content area). `null` = the whole content width. Ignored by
  /// the other layouts.
  final double? contentWidthMm;

  /// How many times each item is placed, consecutively — a sheet of the
  /// same photo to cut out. One image, one encode, several placements.
  final int copies;

  /// A strip reserved at the bottom of every cell for printed text, in
  /// millimetres. Fixed: it does not scale with the image, so a 35 mm
  /// photo with a 6 mm caption occupies 35 × (image + 6). The export
  /// engine sets it from [ExportRequest.caption]; the composer draws
  /// into it.
  final double captionBandMm;

  /// The same spec with a caption band of [mm] — how the export engine
  /// tells the geometry that text will be printed under each image.
  PageLayoutSpec withCaptionBand(double mm) => PageLayoutSpec(
    paper: paper,
    orientation: orientation,
    margins: margins,
    spacingMm: spacingMm,
    layout: layout,
    gridColumns: gridColumns,
    gridRows: gridRows,
    cellFit: cellFit,
    centerContent: centerContent,
    customWidthMm: customWidthMm,
    customHeightMm: customHeightMm,
    contentWidthMm: contentWidthMm,
    copies: copies,
    captionBandMm: mm,
  );

  /// The same spec on the paper of [other]: a file has one size of page,
  /// whatever is on it.
  PageLayoutSpec onPaperOf(PageLayoutSpec other) => PageLayoutSpec(
    paper: other.paper,
    orientation: other.orientation,
    margins: margins,
    spacingMm: spacingMm,
    layout: layout,
    gridColumns: gridColumns,
    gridRows: gridRows,
    cellFit: cellFit,
    centerContent: centerContent,
    customWidthMm: other.customWidthMm,
    customHeightMm: other.customHeightMm,
    contentWidthMm: contentWidthMm,
    copies: copies,
    captionBandMm: captionBandMm,
  );

  /// This spec's sheet in millimetres, portrait: the standard size, or
  /// the custom one (0 × 0 when custom dimensions are missing, which
  /// validation rejects).
  ({double width, double height}) get paperMm => paper == PaperSize.custom
      ? (width: customWidthMm ?? 0, height: customHeightMm ?? 0)
      : paperSizeMm(paper);

  /// Standard paper sizes in millimetres (portrait).
  static ({double width, double height}) paperSizeMm(PaperSize paper) =>
      switch (paper) {
        PaperSize.a4 => (width: 210, height: 297),
        PaperSize.a5 => (width: 148, height: 210),
        PaperSize.letter => (width: 215.9, height: 279.4),
        PaperSize.legal => (width: 215.9, height: 355.6),
        PaperSize.custom => (width: 0, height: 0),
      };
}

/// A line of text printed under each image on a page — the name and
/// date a form asks for beneath a photo. Print-only: the PDF composer
/// draws it as vector text, and no stored version carries it, so
/// nothing about a vault version depends on how a platform renders a
/// glyph (§5.3 determinism).
final class CaptionSpec {
  const CaptionSpec({
    required this.text,
    this.heightMm = 6,
    this.fontSizePt = 7,
  });

  /// Already composed by the caller: dokki does not know whether this
  /// form wants a name, a date, or both.
  final String text;

  /// The band reserved under each image. The layout engine sees it as
  /// part of the content's height, so nothing overlaps.
  final double heightMm;

  final double fontSizePt;

  bool get isEmpty => text.trim().isEmpty || heightMm <= 0;

  /// Whether every character of [text] can be printed in a caption.
  ///
  /// The contract a `PdfComposer` must meet is Latin text: the WinAnsi
  /// (Windows-1252) repertoire that the PDF standard fonts carry, so a
  /// caption needs no embedded font. Devanagari, Tamil and every other
  /// script would print as empty boxes — embedding a Unicode font per
  /// script costs megabytes each — so callers check first and ask for the
  /// name in Latin letters.
  static bool canRender(String text) {
    for (final rune in text.runes) {
      final printable =
          (rune >= 0x20 && rune <= 0x7E) ||
          (rune >= 0xA0 && rune <= 0xFF) ||
          _cp1252Extras.contains(rune);
      if (!printable) {
        return false;
      }
    }
    return true;
  }

  /// The Windows-1252 code points above 0x7F that are not Latin-1.
  static const _cp1252Extras = {
    0x20AC, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021, 0x02C6, //
    0x2030, 0x0160, 0x2039, 0x0152, 0x017D, 0x2018, 0x2019, 0x201C, //
    0x201D, 0x2022, 0x2013, 0x2014, 0x02DC, 0x2122, 0x0161, 0x203A, //
    0x0153, 0x017E, 0x0178,
  };
}

/// Colour treatment for the output.
final class ColorSpec {
  const ColorSpec({
    this.grayscale = false,
    this.bw = false,
    this.backgroundColor,
  });

  final bool grayscale;

  /// 1-bit black & white (only sensible for PDF).
  final bool bw;

  /// ARGB fill behind content; `null` = white.
  final int? backgroundColor;
}

/// [ExportRequest.extensions] key: when `true`, a JPEG that comes out
/// under [QualitySpec.minBytes] even at the best quality is padded with
/// a JPEG comment block up to that floor — the pixels and the pixel size
/// stay exactly as asked. Online forms check the file size strictly but
/// call the pixel size "preferred", and a 140 × 60 px signature is only a
/// few KB at any quality (2026-12-22). Ignored by PNG and PDF.
const exportPadToMinimumBytes = 'padToMinimumBytes';

final class ExportRequest {
  const ExportRequest({
    required this.source,
    required this.format,
    required this.quality,
    this.raster,
    this.page,
    this.sheet,
    this.marks = const [],
    this.color = const ColorSpec(),
    this.caption,
    this.extensions = const {},
    this.requestSchemaVersion = 1,
  });

  final ExportSource source;
  final OutputFormat format;

  /// `null` for pure-PDF pass-through (§11.1).
  final RasterSpec? raster;

  final QualitySpec quality;

  /// Required iff [format] == [OutputFormat.pdf].
  final PageLayoutSpec? page;

  /// Puts the source's pictures together on one before anything else. A
  /// [SeveralSource] has one per part instead.
  final SheetSpec? sheet;

  /// What is drawn on the pictures as they leave.
  final List<CopyMark> marks;

  final ColorSpec color;

  /// Printed under each image on a PDF page; ignored by the raster
  /// formats, which have no page to put it on.
  final CaptionSpec? caption;

  /// Forward-compat bag.
  final Map<String, Object?> extensions;

  final int requestSchemaVersion;

  /// The same request with some of it changed; what is left out stays.
  ExportRequest copyWith({
    ExportSource? source,
    OutputFormat? format,
    QualitySpec? quality,
    RasterSpec? raster,
    PageLayoutSpec? page,
    SheetSpec? sheet,
    List<CopyMark>? marks,
    CaptionSpec? caption,
    Map<String, Object?>? extensions,
  }) => ExportRequest(
    source: source ?? this.source,
    format: format ?? this.format,
    quality: quality ?? this.quality,
    raster: raster ?? this.raster,
    page: page ?? this.page,
    sheet: sheet ?? this.sheet,
    marks: marks ?? this.marks,
    color: color,
    caption: caption ?? this.caption,
    extensions: extensions ?? this.extensions,
    requestSchemaVersion: requestSchemaVersion,
  );
}
