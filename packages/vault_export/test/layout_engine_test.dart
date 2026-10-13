/// Layout goldens (§13.7): byte-exact JSON of the placed cells. Pure
/// geometry — no image, no PDF library, no device.
library;

import 'dart:convert';

import 'package:test/test.dart';
import 'package:vault_domain/vault_domain.dart';
import 'package:vault_export/vault_export.dart';

String golden(List<PlacedCell> cells) =>
    jsonEncode([for (final c in cells) c.toJson()]);

void main() {
  const engine = LayoutEngine();

  test('single A4 portrait, fitCell, centred: a landscape ID fills width', () {
    const spec = PageLayoutSpec(paper: PaperSize.a4);
    final cells = engine.layout(spec, const [SizeMm(85.6, 53.98)]);
    // Printable area 190 × 277; scale = 190/85.6 = 2.2196…; height 119.81.
    expect(
      golden(cells),
      '[{"pageIndex":0,"frame":{"left":10.0,"top":88.592,"width":190.0,'
      '"height":119.815},"contentIndex":0}]',
    );
  });

  test('side-by-side ID on A4 with 10 mm margins and 8 mm spacing', () {
    const spec = PageLayoutSpec(
      paper: PaperSize.a4,
      layout: LayoutMode.sideBySide,
    );
    final cells = engine.layout(spec, const [
      SizeMm(85.6, 53.98),
      SizeMm(85.6, 53.98),
    ]);
    // Cells: (190 - 8) / 2 = 91 mm wide, 277 mm tall; card scales to 91 mm.
    expect(cells, hasLength(2));
    expect(cells[0].pageIndex, 0);
    expect(cells[1].pageIndex, 0);
    expect(cells[0].frame.left, 10);
    expect(cells[1].frame.left, 10 + 91 + 8);
    expect(cells[0].frame.width, 91);
    expect(cells[0].frame.height, closeTo(57.385, 0.001));
    expect(cells[0].frame.top, cells[1].frame.top);
    expect(
      golden(cells),
      '[{"pageIndex":0,"frame":{"left":10.0,"top":119.807,"width":91.0,'
      '"height":57.385},"contentIndex":0},{"pageIndex":0,"frame":'
      '{"left":109.0,"top":119.807,"width":91.0,"height":57.385},'
      '"contentIndex":1}]',
    );
  });

  test('vertical stacks two per page, top-left when not centred', () {
    const spec = PageLayoutSpec(
      paper: PaperSize.a5,
      layout: LayoutMode.vertical,
      centerContent: false,
      margins: EdgeInsetsMm(left: 5, top: 5, right: 5, bottom: 5),
      spacingMm: 4,
    );
    final cells = engine.layout(spec, const [
      SizeMm(100, 100),
      SizeMm(100, 100),
      SizeMm(100, 100),
    ]);
    expect(cells.map((c) => c.pageIndex), [0, 0, 1]);
    // Cell height = (200 - 4) / 2 = 98; square content → 98 × 98.
    expect(cells[0].frame, const RectMm(5, 5, 98, 98));
    expect(cells[1].frame, const RectMm(5, 5 + 98 + 4, 98, 98));
    expect(cells[2].frame, const RectMm(5, 5, 98, 98));
  });

  test('grid 2×2 on letter landscape paginates five items into two pages', () {
    const spec = PageLayoutSpec(
      paper: PaperSize.letter,
      orientation: Orientation.landscape,
      layout: LayoutMode.grid,
      cellFit: CellFit.fillCell,
    );
    final cells = engine.layout(spec, List.filled(5, const SizeMm(40, 30)));
    expect(LayoutEngine.pageCount(cells), 2);
    expect(cells.map((c) => c.pageIndex), [0, 0, 0, 0, 1]);
    // Landscape letter: 279.4 × 215.9; area 259.4 × 195.9; cells fill.
    expect(cells[0].frame.width, closeTo((259.4 - 8) / 2, 0.001));
    expect(cells[0].frame.height, closeTo((195.9 - 8) / 2, 0.001));
    expect(cells[3].frame.left, closeTo(10 + (259.4 - 8) / 2 + 8, 0.001));
    expect(cells[3].frame.top, closeTo(10 + (195.9 - 8) / 2 + 8, 0.001));
  });

  test('actualSize keeps natural size and shrinks only when it overflows', () {
    const spec = PageLayoutSpec(
      paper: PaperSize.a4,
      cellFit: CellFit.actualSize,
    );
    final small = engine.layout(spec, const [SizeMm(50, 20)]).single;
    expect(small.frame.width, 50);
    expect(small.frame.height, 20);
    expect(small.frame.left, closeTo(10 + (190 - 50) / 2, 0.001));
    final huge = engine.layout(spec, const [SizeMm(400, 100)]).single;
    expect(huge.frame.width, 190);
    expect(huge.frame.height, 47.5);
  });

  test('custom paper: a 4×6 inch card with 5 mm margins', () {
    const spec = PageLayoutSpec(
      paper: PaperSize.custom,
      customWidthMm: 101.6,
      customHeightMm: 152.4,
      margins: EdgeInsetsMm(left: 5, top: 5, right: 5, bottom: 5),
    );
    final cells = const LayoutEngine().layout(spec, [const SizeMm(3, 2)]);
    // Printable 91.6 × 142.4; a 3:2 image is width-bound: 91.6 × 61.067.
    expect(cells.single.frame.width, closeTo(91.6, 0.001));
    expect(cells.single.frame.height, closeTo(61.067, 0.001));
    expect(cells.single.frame.left, closeTo(5, 0.001));
    expect(cells.single.frame.top, closeTo(5 + (142.4 - 61.067) / 2, 0.001));
  });

  test('flow: an ID front and back at card size from the top-left', () {
    const spec = PageLayoutSpec(
      paper: PaperSize.a4,
      layout: LayoutMode.flow,
      contentWidthMm: 85.6,
    );
    // Two phone photos of a card, 1600 × 1000 px at 300 dpi.
    final cells = engine.layout(spec, const [
      SizeMm(135.467, 84.667),
      SizeMm(135.467, 84.667),
    ]);
    expect(LayoutEngine.pageCount(cells), 1);
    // Both at the left margin, 85.6 mm wide with the photo's own aspect
    // (53.5 mm tall); the back sits 8 mm under the front.
    expect(
      golden(cells),
      '[{"pageIndex":0,"frame":{"left":10.0,"top":10.0,"width":85.6,'
      '"height":53.5},"contentIndex":0},{"pageIndex":0,"frame":'
      '{"left":10.0,"top":71.5,"width":85.6,"height":53.5},'
      '"contentIndex":1}]',
    );
  });

  test('flow: the whole content width when no width is set, a new page '
      'when the next item would cross the bottom margin', () {
    const spec = PageLayoutSpec(paper: PaperSize.a5, layout: LayoutMode.flow);
    // A5 area 128 × 190; a 4:3 item is 128 × 96, so two fit (96 + 8 +
    // 96 = 200 > 190 does not) and the second starts page 1.
    final cells = engine.layout(spec, const [
      SizeMm(400, 300),
      SizeMm(400, 300),
      SizeMm(400, 300),
    ]);
    expect(cells.map((c) => c.pageIndex), [0, 1, 2]);
    expect(cells[0].frame, const RectMm(10, 10, 128, 96));
    expect(cells[1].frame, const RectMm(10, 10, 128, 96));
    expect(LayoutEngine.pageCount(cells), 3);
  });

  test('flow: an item taller than the area shrinks to it, never wider '
      'than the area', () {
    const spec = PageLayoutSpec(
      paper: PaperSize.a4,
      layout: LayoutMode.flow,
      contentWidthMm: 500,
    );
    final tall = engine.layout(spec, const [SizeMm(10, 100)]).single;
    // Width capped at 190, then 1900 mm tall shrinks to the 277 mm area.
    expect(tall.frame.height, 277);
    expect(tall.frame.width, closeTo(27.7, 0.001));
    expect(tall.frame.left, 10);
    expect(tall.frame.top, 10);
  });

  test('tile: a sheet of passport photos fills the row, then the page', () {
    const spec = PageLayoutSpec(
      paper: PaperSize.a4,
      layout: LayoutMode.tile,
      contentWidthMm: 35,
      copies: 8,
    );
    // One 35 × 45 mm photo, eight copies. Printable area 190 × 277:
    // 35 + 8 spacing → 4 per row (4×35 + 3×8 = 164 ≤ 190), 8 in two rows.
    final cells = engine.layout(spec, const [SizeMm(35, 45)]);
    expect(cells, hasLength(8));
    expect(LayoutEngine.pageCount(cells), 1);
    // Every copy is the same image: one embed, eight draws.
    expect(cells.map((c) => c.contentIndex).toSet(), {0});
    for (final cell in cells) {
      expect(cell.frame.width, 35);
      expect(cell.frame.height, 45);
    }
    expect(cells.take(4).map((c) => c.frame.left), [10, 53, 96, 139]);
    expect(cells.take(4).map((c) => c.frame.top), everyElement(10));
    expect(cells[4].frame.left, 10);
    expect(cells[4].frame.top, 63); // 10 + 45 + 8
  });

  test('tile: copies spill onto a second page, each page from the top', () {
    const spec = PageLayoutSpec(
      paper: PaperSize.a4,
      layout: LayoutMode.tile,
      contentWidthMm: 90,
      copies: 12,
    );
    // 90 mm wide → 2 per row; 120 mm tall → 2 rows per page; 4 a page.
    final cells = engine.layout(spec, const [SizeMm(90, 120)]);
    expect(cells, hasLength(12));
    expect(LayoutEngine.pageCount(cells), 3);
    expect(cells.map((c) => c.pageIndex), [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2]);
    expect(cells[4].frame.left, 10);
    expect(cells[4].frame.top, 10);
  });

  test('copies repeat in a grid too, and flow stays one per row', () {
    const grid = PageLayoutSpec(
      paper: PaperSize.a4,
      layout: LayoutMode.grid,
      copies: 2,
    );
    final gridCells = engine.layout(grid, const [
      SizeMm(40, 30),
      SizeMm(40, 30),
    ]);
    expect(gridCells, hasLength(4));
    // Consecutive: item 0 twice, then item 1 twice.
    expect(gridCells.map((c) => c.contentIndex), [0, 0, 1, 1]);

    const flow = PageLayoutSpec(
      paper: PaperSize.a4,
      layout: LayoutMode.flow,
      contentWidthMm: 35,
      copies: 3,
    );
    final flowCells = engine.layout(flow, const [SizeMm(35, 45)]);
    expect(flowCells.map((c) => c.frame.left), everyElement(10));
    expect(flowCells.map((c) => c.frame.top), [10, 63, 116]);
  });

  test('is deterministic: same input, same JSON', () {
    const spec = PageLayoutSpec(
      paper: PaperSize.a4,
      layout: LayoutMode.grid,
      gridColumns: 3,
      gridRows: 4,
    );
    final sizes = [for (var i = 1; i <= 12; i++) SizeMm(30.0 + i, 40.0 - i)];
    expect(
      golden(engine.layout(spec, sizes)),
      golden(engine.layout(spec, sizes)),
    );
  });
}
