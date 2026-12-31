/// Pipeline step 5 (§11.3, §11.5): pure geometry. Paper → margins → cells
/// → placement. No pixels, no PDF library, deterministic.
library;

import 'dart:math' as math;

import 'package:vault_domain/vault_domain.dart';

import 'validation.dart' show orientedPaperMm;

final class LayoutEngine {
  const LayoutEngine();

  /// Cells per page for a grid-shaped [spec]: `(rows, columns)`. A
  /// [LayoutMode.flow] page has no fixed cells; its count follows the
  /// sizes placed on it.
  static ({int rows, int columns}) gridOf(PageLayoutSpec spec) =>
      switch (spec.layout) {
        LayoutMode.single => (rows: 1, columns: 1),
        LayoutMode.sideBySide => (rows: 1, columns: 2),
        LayoutMode.vertical => (rows: 2, columns: 1),
        LayoutMode.grid => (rows: spec.gridRows, columns: spec.gridColumns),
        LayoutMode.flow ||
        LayoutMode.tile => throw ArgumentError('${spec.layout} has no grid'),
      };

  /// How many pages [placed] spans (0 for nothing placed).
  static int pageCount(List<PlacedCell> placed) =>
      placed.isEmpty ? 0 : placed.last.pageIndex + 1;

  /// Where the first [count] pictures of [sheet] go when the whole of it
  /// is [width] × [height] px. Edges are rounded, not sizes: two pictures
  /// that touch on the sheet touch in the pixels too.
  static List<SheetPlanCell> sheetCells(
    SheetSpec sheet, {
    required int count,
    required int width,
    required int height,
  }) {
    int across(double mm) =>
        (mm / sheet.widthMm * width).round().clamp(0, width);
    int down(double mm) =>
        (mm / sheet.heightMm * height).round().clamp(0, height);
    return [
      for (final SheetCell(:frame, :fit) in sheet.cells.take(count))
        SheetPlanCell(
          left: across(frame.left),
          top: down(frame.top),
          right: math.max(across(frame.right), across(frame.left) + 1),
          bottom: math.max(down(frame.bottom), down(frame.top) + 1),
          fit: fit,
        ),
    ];
  }

  /// Places [contentSizes] (natural sizes in mm) in render order, filling
  /// each page row by row before starting the next — or, for
  /// [LayoutMode.flow]/[LayoutMode.tile], from the top-left corner at a
  /// fixed width. Each item is placed [PageLayoutSpec.copies] times.
  List<PlacedCell> layout(PageLayoutSpec spec, List<SizeMm> contentSizes) {
    final paper = orientedPaperMm(spec);
    final m = spec.margins;
    final areaW = paper.width - m.left - m.right;
    final areaH = paper.height - m.top - m.bottom;
    // Each content item, `copies` times over, still pointing back at the
    // one image: the composer embeds it once and draws it N times.
    final items = <int>[
      for (var i = 0; i < contentSizes.length; i++)
        for (var c = 0; c < math.max(1, spec.copies); c++) i,
    ];
    if (spec.layout == LayoutMode.flow || spec.layout == LayoutMode.tile) {
      return _flow(spec, contentSizes, items, areaW, areaH);
    }
    final grid = gridOf(spec);
    final cellW = (areaW - (grid.columns - 1) * spec.spacingMm) / grid.columns;
    final cellH = (areaH - (grid.rows - 1) * spec.spacingMm) / grid.rows;
    final perPage = grid.rows * grid.columns;

    // A caption strip is reserved inside the cell: the picture is
    // fitted into what is left, and the frame keeps the strip.
    final band = math.min(math.max(spec.captionBandMm, 0), cellH).toDouble();
    final placed = <PlacedCell>[];
    for (var i = 0; i < items.length; i++) {
      final slot = i % perPage;
      final row = slot ~/ grid.columns;
      final column = slot % grid.columns;
      final cellLeft = m.left + column * (cellW + spec.spacingMm);
      final cellTop = m.top + row * (cellH + spec.spacingMm);
      final content = _fitContent(
        contentSizes[items[i]],
        cellW,
        cellH - band,
        spec.cellFit,
      );
      final offsetX = spec.centerContent ? (cellW - content.width) / 2 : 0.0;
      final offsetY = spec.centerContent
          ? (cellH - content.height - band) / 2
          : 0.0;
      placed.add(
        PlacedCell(
          pageIndex: i ~/ perPage,
          frame: RectMm(
            _round(cellLeft + offsetX),
            _round(cellTop + offsetY),
            _round(content.width),
            _round(content.height + band),
          ),
          contentIndex: items[i],
        ),
      );
    }
    return placed;
  }

  /// [LayoutMode.flow] and [LayoutMode.tile]: every item at
  /// `contentWidthMm` (or the area's width) with its own aspect, never
  /// taller than the area, `spacingMm` apart, from the top-left corner.
  /// Flow keeps one item per row; tile fills the row first. Either way
  /// an item that would cross the bottom margin starts the next page.
  List<PlacedCell> _flow(
    PageLayoutSpec spec,
    List<SizeMm> contentSizes,
    List<int> items,
    double areaW,
    double areaH,
  ) {
    final m = spec.margins;
    final width = math.min(spec.contentWidthMm ?? areaW, areaW);
    final wraps = spec.layout == LayoutMode.tile;
    // Fixed, so a 35 mm photo with a 6 mm caption is 35 × (image + 6) —
    // the strip never scales with the picture.
    final band = math.min(math.max(spec.captionBandMm, 0), areaH).toDouble();
    final placed = <PlacedCell>[];
    var page = 0;
    var left = m.left;
    var top = m.top;
    var rowHeight = 0.0;
    for (final index in items) {
      final content = contentSizes[index];
      var w = width;
      var h = content.width <= 0 || content.height <= 0
          ? width
          : width * content.height / content.width;
      if (h + band > areaH) {
        final room = areaH - band;
        w = w * room / h;
        h = room;
      }
      // What the cell occupies: picture plus strip.
      final boxH = h + band;
      // Row first (tile only), then page.
      if (wraps && left > m.left && left + w > m.left + areaW) {
        left = m.left;
        top += rowHeight + spec.spacingMm;
        rowHeight = 0;
      }
      if (top > m.top && top + boxH > m.top + areaH) {
        page += 1;
        left = m.left;
        top = m.top;
        rowHeight = 0;
      }
      placed.add(
        PlacedCell(
          pageIndex: page,
          frame: RectMm(_round(left), _round(top), _round(w), _round(boxH)),
          contentIndex: index,
        ),
      );
      rowHeight = math.max(rowHeight, boxH);
      if (wraps) {
        left += w + spec.spacingMm;
      } else {
        top += boxH + spec.spacingMm;
      }
    }
    return placed;
  }

  static SizeMm _fitContent(
    SizeMm content,
    double cellW,
    double cellH,
    CellFit fit,
  ) {
    switch (fit) {
      case CellFit.fillCell:
        return SizeMm(cellW, cellH);
      case CellFit.fitCell:
        if (content.width <= 0 || content.height <= 0) {
          return SizeMm(cellW, cellH);
        }
        final scale = math.min(cellW / content.width, cellH / content.height);
        return SizeMm(content.width * scale, content.height * scale);
      case CellFit.actualSize:
        // Never overflow the cell; shrink proportionally if it would.
        if (content.width <= cellW && content.height <= cellH) {
          return content;
        }
        final scale = math.min(cellW / content.width, cellH / content.height);
        return SizeMm(content.width * scale, content.height * scale);
    }
  }

  /// Three decimals of a millimetre is beyond any printer; rounding keeps
  /// the goldens byte-stable across platforms.
  static double _round(double value) => (value * 1000).round() / 1000;
}
