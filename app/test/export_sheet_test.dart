/// The export sheet: one-tap choices (a form's exact size, the original
/// JPG, an A4 PDF) that save straight into Downloads (2026-12-22), and
/// under "More options" the §17 form — a size range (min/max KB) any
/// export can carry, a dimensions control (pixels/cm/inch/ratio) for a
/// single raster image — wired through `ExportUseCases.quick`'s
/// overrides and checked on the request the (fake) engine actually
/// received. Plus the two presets that ship, in the order the form lays
/// them out, and an ID always leaving whole.
library;

import 'dart:async';

import 'package:dokki/bootstrap/providers.dart';
import 'package:dokki/features/exporting/export_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';
import 'support/test_graph.dart';

void main() {
  late TestGraph g;
  late VaultEntry photo;

  /// The entry the host opens the sheet for; the photo unless a test
  /// swaps in another.
  late VaultEntry target;

  /// A minimal host: the real sheet over the real `ExportUseCases`, with
  /// no navigation to drive through — same seam `corner_editor_test.dart`
  /// uses for `showCornerEditor`.
  Widget host() => ProviderScope(
    overrides: [
      appBootProvider.overrideWithValue(g.boot),
      openVaultProvider.overrideWith((ref) => g.graph),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: FilledButton(
              onPressed: () => showExportSheet(
                context,
                target,
                visible: target.liveAssets.first,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );

  setUp(() async {
    g = TestGraph(unlocked: true);
    photo = unwrap(
      await g.graph.createEntry.execute(
        CreateEntryCommand(type: EntryType.photo, source: sourceOf(400, 300)),
      ),
    );
    target = photo;
  });

  /// An ID with both sides, as the repository holds it after the back
  /// was added.
  Future<VaultEntry> twoSidedId() async {
    final created = unwrap(
      await g.graph.createEntry.execute(
        CreateEntryCommand(type: EntryType.id, source: sourceOf(400, 250)),
      ),
    );
    unwrap(
      await g.graph.addAsset.execute(
        created.id,
        role: AssetRole.idBack,
        source: sourceOf(400, 250),
      ),
    );
    return unwrap(await g.repo.findEntry(created.id));
  }

  /// Opens the sheet; [more] unfolds the full form, which most of these
  /// tests are about.
  Future<void> open(WidgetTester tester, {bool more = true}) async {
    // Tall enough that the sheet's 0.82-of-height cap never forces the
    // size-range and dimension controls to scroll the Export button
    // out of the surface, regardless of which controls a test expands.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(host());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    if (more) {
      await tester.tap(find.text('More options'));
      await tester.pumpAndSettle();
    }
  }

  Future<void> tapExport(WidgetTester tester) async {
    final finder = find.widgetWithText(FilledButton, 'Export');
    await Scrollable.ensureVisible(tester.element(finder), alignment: 1);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('size range', () {
    testWidgets('empty by default: no quality override is sent', (
      tester,
    ) async {
      await open(tester);
      await tapExport(tester);
      final request = g.exportEngine.requests.single;
      expect(request.quality.minBytes, isNull);
      // "Full quality" (the default preset) picks quality 92; untouched.
      expect(request.quality.quality, 92);
    });

    testWidgets('min and max flow into the request as bytes', (tester) async {
      await open(tester);
      await tester.enterText(find.widgetWithText(TextField, 'Min (KB)'), '50');
      await tester.enterText(find.widgetWithText(TextField, 'Max (KB)'), '300');
      await tapExport(tester);
      final quality = g.exportEngine.requests.single.quality;
      expect(quality.minBytes, 50 * 1024);
      expect(quality.maxBytes, 300 * 1024);
    });

    testWidgets('a min above the max disables Export and says why', (
      tester,
    ) async {
      await open(tester);
      await tester.enterText(find.widgetWithText(TextField, 'Min (KB)'), '500');
      await tester.enterText(find.widgetWithText(TextField, 'Max (KB)'), '100');
      await tester.pump();
      expect(
        find.text('The minimum must not be larger than the maximum.'),
        findsOneWidget,
      );
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Export'),
      );
      expect(button.onPressed, isNull);
      expect(g.exportEngine.requests, isEmpty);
    });

    testWidgets('the same document can be exported once with a high range and '
        'again with a low one', (tester) async {
      await open(tester);
      await tester.enterText(find.widgetWithText(TextField, 'Min (KB)'), '500');
      await tapExport(tester);
      expect(g.exportEngine.requests[0].quality.minBytes, 500 * 1024);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await open(tester);
      await tester.enterText(find.widgetWithText(TextField, 'Min (KB)'), '10');
      await tapExport(tester);
      expect(g.exportEngine.requests[1].quality.minBytes, 10 * 1024);
    });
  });

  group('dimensions', () {
    testWidgets('a photo starts at the size it is usually for; "Original '
        'size" turns that off', (tester) async {
      await open(tester);
      expect(find.text('Common sizes'), findsOneWidget);
      expect(find.text('Passport 35 × 45'), findsOneWidget);
      expect(
        find.text('35 × 45 mm at 300 dpi — 413 × 531 px.'),
        findsOneWidget,
      );
      await tapExport(tester);
      final raster = g.exportEngine.requests.single.raster!;
      expect(raster.width, 35);
      expect(raster.height, 45);
      expect(raster.unit, DimensionUnit.mm);
      expect(raster.dpi, 300);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await open(tester);
      await tester.tap(find.text('Original size').last);
      await tester.pumpAndSettle();
      await tapExport(tester);
      expect(g.exportEngine.requests[1].raster, isNull);
    });

    testWidgets('a signature and a thumbprint start at their own sizes', (
      tester,
    ) async {
      target = unwrap(
        await g.graph.createEntry.execute(
          CreateEntryCommand(
            type: EntryType.signature,
            source: sourceOf(600, 200),
          ),
        ),
      );
      await open(tester);
      expect(find.text('Form box 35 × 15'), findsOneWidget);
      await tapExport(tester);
      final signature = g.exportEngine.requests.single.raster!;
      expect((signature.width, signature.height), (35, 15));

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      target = unwrap(
        await g.graph.createEntry.execute(
          CreateEntryCommand(
            type: EntryType.thumbprint,
            source: sourceOf(400, 400),
          ),
        ),
      );
      await open(tester);
      // A thumb impression lies across the same wide box.
      expect(find.text('Form box 35 × 15'), findsOneWidget);
      expect(find.text('Impression 30 × 30'), findsOneWidget);
      await tapExport(tester);
      final thumb = g.exportEngine.requests[1].raster!;
      expect((thumb.width, thumb.height), (35, 15));
    });

    testWidgets('pixels: width and height flow straight through', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text('Pixels'));
      await tester.pump();
      await tester.enterText(find.widgetWithText(TextField, 'Width'), '800');
      await tester.enterText(find.widgetWithText(TextField, 'Height'), '600');
      await tapExport(tester);
      final raster = g.exportEngine.requests.single.raster!;
      expect(raster.width, 800);
      expect(raster.height, 600);
      expect(raster.unit, DimensionUnit.px);
    });

    testWidgets('centimeters require and carry a dpi', (tester) async {
      await open(tester);
      await tester.tap(find.text('Centimeters'));
      await tester.pump();
      expect(find.widgetWithText(TextField, 'DPI'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, 'Width'), '5');
      await tester.enterText(find.widgetWithText(TextField, 'Height'), '7');
      await tapExport(tester);
      final raster = g.exportEngine.requests.single.raster!;
      expect(raster.unit, DimensionUnit.cm);
      expect(raster.width, 5);
      expect(raster.height, 7);
      expect(raster.dpi, 300);
    });

    testWidgets('ratio: a preset plus a long edge sizes both dimensions', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text('Ratio'));
      await tester.pump();
      final ratioFinder = find.text('Portrait 3:4');
      await tester.ensureVisible(ratioFinder);
      await tester.pumpAndSettle();
      await tester.tap(ratioFinder);
      await tester.pump();
      await tester.enterText(
        find.widgetWithText(TextField, 'Long edge (px)'),
        '1200',
      );
      await tapExport(tester);
      final raster = g.exportEngine.requests.single.raster!;
      // 3:4 is taller than wide: the long edge is the height.
      expect(raster.height, 1200);
      expect(raster.width, 900);
      expect(raster.unit, DimensionUnit.px);
    });

    testWidgets('blank width and height disables Export', (tester) async {
      await open(tester);
      await tester.tap(find.text('Pixels'));
      await tester.pump();
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Export'),
      );
      expect(button.onPressed, isNull);
      expect(find.text('Enter a width or a height (or both).'), findsOneWidget);
    });

    testWidgets(
      'a single edge is enough: the other is left for the source aspect',
      (tester) async {
        await open(tester);
        await tester.tap(find.text('Pixels'));
        await tester.pump();
        await tester.enterText(find.widgetWithText(TextField, 'Width'), '2000');
        await tapExport(tester);
        final raster = g.exportEngine.requests.single.raster!;
        expect(raster.width, 2000);
        expect(raster.height, isNull);
      },
    );
  });

  group('presets and order', () {
    testWidgets('only full quality and the A4 PDF are offered', (tester) async {
      await open(tester);
      expect(find.text('Full quality'), findsOneWidget);
      expect(find.text('A4 PDF (print-ready)'), findsOneWidget);
      expect(find.textContaining('Email-friendly'), findsNothing);
      expect(find.text('Lossless PNG'), findsNothing);
    });

    testWidgets('the size range sits under the presets, dimensions after', (
      tester,
    ) async {
      await open(tester);
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Full quality'), lessThan(top('A4 PDF (print-ready)')));
      expect(top('A4 PDF (print-ready)'), lessThan(top('Size range')));
      expect(top('Size range'), lessThan(top('Dimensions')));
    });

    testWidgets('a PDF preset swaps dimensions for the paper controls, '
        'still under the size range', (tester) async {
      await open(tester);
      await tester.tap(find.text('A4 PDF (print-ready)'));
      await tester.pumpAndSettle();
      expect(find.text('Dimensions'), findsNothing);
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Size range'), lessThan(top('Paper')));
    });
  });

  group('an ID', () {
    testWidgets('always leaves whole: no side to pick, both sides as a '
        'card-size PDF', (tester) async {
      target = await twoSidedId();
      await open(tester);
      for (final gone in [
        'Front only',
        'Back only',
        'Both sides (PDF)',
        'This page',
        'All pages (PDF)',
      ]) {
        expect(find.text(gone), findsNothing, reason: gone);
      }
      // Two images can only be a PDF, so the raster preset is not offered
      // and the PDF one is already chosen.
      expect(find.text('Full quality'), findsNothing);
      expect(find.text('A4 PDF (print-ready)'), findsOneWidget);
      expect(find.text('Card'), findsOneWidget);
      await tapExport(tester);
      final request = g.exportEngine.requests.single;
      expect(request.source, isA<CurrentOfEntrySource>());
      expect(request.format, OutputFormat.pdf);
      expect(request.page!.layout, LayoutMode.tile);
      expect(request.page!.contentWidthMm, A4PdfPreset.idCardWidthMm);
      expect(request.page!.centerContent, isFalse);
    });

    testWidgets('or as separate images: one compressed JPEG per side at its '
        'own size, shared and saved together', (tester) async {
      target = await twoSidedId();
      await open(tester);
      await tester.tap(find.text('Separate images').last);
      await tester.pumpAndSettle();
      // Paper is a PDF idea.
      expect(find.text('Card'), findsNothing);
      await tapExport(tester);
      final requests = g.exportEngine.requests;
      expect(requests, hasLength(2));
      final sides = [for (final a in target.liveAssets) a.currentVersionId];
      for (final (i, request) in requests.indexed) {
        expect(request.format, OutputFormat.jpeg);
        expect((request.source as SingleVersionSource).versionId, sides[i]);
        expect(request.raster, isNull, reason: 'its own pixels');
        expect(request.quality.quality, 85);
        expect(request.quality.allowDownscale, isFalse);
      }
      expect(find.textContaining('2 images'), findsOneWidget);
      // Saved without being asked.
      expect(g.savedToDownloads, ['x001', 'x002']);
      expect(find.text('2 files saved to Downloads'), findsOneWidget);
    });

    testWidgets('side by side is still a tap away', (tester) async {
      target = await twoSidedId();
      await open(tester);
      final sideBySide = find.text('2 side by side');
      await tester.ensureVisible(sideBySide);
      await tester.pumpAndSettle();
      await tester.tap(sideBySide);
      await tester.pumpAndSettle();
      await tapExport(tester);
      final page = g.exportEngine.requests.single.page!;
      expect(page.layout, LayoutMode.sideBySide);
      expect(page.contentWidthMm, isNull);
    });

    testWidgets('with only a front, every preset applies and the export is '
        'that one image', (tester) async {
      target = unwrap(
        await g.graph.createEntry.execute(
          CreateEntryCommand(type: EntryType.id, source: sourceOf(400, 250)),
        ),
      );
      await open(tester);
      expect(find.text('Front only'), findsNothing);
      expect(find.text('Full quality'), findsOneWidget);
      await tapExport(tester);
      final request = g.exportEngine.requests.single;
      expect(request.format, OutputFormat.jpeg);
      expect(request.source, isA<CurrentOfEntrySource>());
    });
  });

  group('printing a sheet', () {
    testWidgets('a photo PDF offers the type\'s print sizes and copies; the '
        'per-page row steps aside', (tester) async {
      await open(tester);
      await tester.tap(find.text('A4 PDF (print-ready)'));
      await tester.pumpAndSettle();
      expect(find.text('Print size'), findsOneWidget);
      expect(find.text('Copies'), findsOneWidget);
      expect(find.text('Per page'), findsNothing);
      // A 400 × 300 photo at 35 mm wide is not 45 mm tall: say so.
      expect(
        find.textContaining('each copy prints 35 × 26 mm'),
        findsOneWidget,
      );
      await tester.tap(find.text('8'));
      await tester.pumpAndSettle();
      await tapExport(tester);
      final page = g.exportEngine.requests.single.page!;
      expect(page.layout, LayoutMode.tile);
      expect(page.contentWidthMm, 35);
      expect(page.copies, 8);
      expect(page.centerContent, isFalse);
    });

    testWidgets('"Fit page" brings the per-page row back, now with 8', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text('A4 PDF (print-ready)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fit page'));
      await tester.pumpAndSettle();
      expect(find.text('Copies'), findsNothing);
      expect(find.text('Per page'), findsOneWidget);
      await tester.tap(find.text('8'));
      await tester.pumpAndSettle();
      await tapExport(tester);
      final page = g.exportEngine.requests.single.page!;
      expect(page.layout, LayoutMode.grid);
      expect(page.gridColumns, 2);
      expect(page.gridRows, 4);
      expect(page.copies, 1);
    });

    testWidgets('a document and an ID keep their own paper rules', (
      tester,
    ) async {
      target = unwrap(
        await g.graph.createEntry.execute(
          CreateEntryCommand(
            type: EntryType.document,
            source: sourceOf(400, 300),
          ),
        ),
      );
      await open(tester);
      await tester.tap(find.text('A4 PDF (print-ready)'));
      await tester.pumpAndSettle();
      expect(find.text('Print size'), findsNothing);
      expect(find.text('Per page'), findsOneWidget);

      // Nothing was exported, so the sheet closes by its barrier.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      target = await twoSidedId();
      await open(tester);
      expect(find.text('Print size'), findsNothing);
      expect(find.text('Card'), findsOneWidget);
    });
  });

  group('a footer under the photo', () {
    testWidgets('off by default; on, it prints the name and the date', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('Footer under the photo'), findsNothing); // raster
      await tester.tap(find.text('A4 PDF (print-ready)'));
      await tester.pumpAndSettle();
      expect(find.text('Footer under the photo'), findsOneWidget);
      await tapExport(tester);
      expect(g.exportEngine.requests.single.caption, isNull);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await open(tester);
      await tester.tap(find.text('A4 PDF (print-ready)'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(SwitchListTile, 'Footer under the photo'),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Name'),
        'Anita Sharma',
      );
      await tester.pumpAndSettle();
      await tapExport(tester);
      final caption = g.exportEngine.requests[1].caption!;
      expect(caption.text, startsWith('Anita Sharma · '));
      // The clock is the vault's, so the date is the test context's.
      expect(caption.text, contains('-'));
      expect(caption.heightMm, 6);
    });

    testWidgets('a document and an ID have no footer', (tester) async {
      target = await twoSidedId();
      await open(tester);
      expect(find.text('Footer under the photo'), findsNothing);
    });
  });

  group('saving to Downloads', () {
    testWidgets('every export lands there without a second tap', (
      tester,
    ) async {
      await open(tester);
      await tapExport(tester);
      expect(g.savedToDownloads, ['x001']);
      expect(find.text('Saved to Downloads'), findsOneWidget);
      expect(find.text('Save to Downloads'), findsNothing);
      expect(find.text('Share'), findsOneWidget);
    });

    testWidgets('the plain copy is named as soon as it starts; "when '
        'shared" only when nothing reached Downloads', (tester) async {
      g.downloadsGate = Completer<void>();
      await open(tester);
      final export = find.widgetWithText(FilledButton, 'Export');
      await Scrollable.ensureVisible(tester.element(export), alignment: 1);
      await tester.pumpAndSettle();
      await tester.tap(export);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Saving to Downloads…'), findsOneWidget);
      expect(find.text('The copy in Downloads is not encrypted'), findsOne);
      g.downloadsGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Saved to Downloads'), findsOneWidget);
      expect(find.text('The copy in Downloads is not encrypted'), findsOne);
    });

    testWidgets('a copy that failed is not called the copy in Downloads', (
      tester,
    ) async {
      g.downloadsFailure = const StorageIoFailure('downloads');
      await open(tester);
      await tapExport(tester);
      expect(g.savedToDownloads, isEmpty);
      expect(find.text('Leaves the vault unencrypted when shared'), findsOne);
      expect(find.text('The copy in Downloads is not encrypted'), findsNothing);
    });
  });

  group('one tap', () {
    testWidgets('a photo offers the sizes forms ask of a photo, the usual '
        'one first, then the original and a PDF', (tester) async {
      await open(tester, more: false);
      final titles = [
        'Passport size, most forms',
        'Bank exams',
        'PAN card',
        'Visa, 2 × 2 in',
        'Postcard, 4 × 6 in',
        'Original size',
        'A4 PDF',
      ];
      final ys = [for (final t in titles) tester.getTopLeft(find.text(t)).dy];
      expect(ys, orderedEquals([...ys]..sort()));
      // The full form stays folded away.
      expect(find.text('Size range'), findsNothing);
    });

    testWidgets('a form size exports exactly its pixels and KB window, and '
        'saves', (tester) async {
      await open(tester, more: false);
      await tester.tap(find.text('Bank exams'));
      await tester.pumpAndSettle();
      final request = g.exportEngine.requests.single;
      expect(request.format, OutputFormat.jpeg);
      expect(request.raster!.width, 200);
      expect(request.raster!.height, 230);
      expect(request.quality.minBytes, 20 * 1024);
      expect(request.quality.maxBytes, 50 * 1024);
      expect(g.savedToDownloads, ['x001']);
      expect(find.text('Saved to Downloads'), findsOneWidget);
    });

    testWidgets('"Original size" is the JPG at its own pixels', (tester) async {
      await open(tester, more: false);
      await tester.tap(find.text('Original size'));
      await tester.pumpAndSettle();
      final request = g.exportEngine.requests.single;
      expect(request.format, OutputFormat.jpeg);
      expect(request.raster, isNull);
      expect(g.savedToDownloads, ['x001']);
    });

    testWidgets('an ID is one tap from a photocopy PDF', (tester) async {
      target = await twoSidedId();
      await open(tester, more: false);
      expect(find.text('Bank exams'), findsNothing);
      await tester.tap(find.text('A4 PDF'));
      await tester.pumpAndSettle();
      final request = g.exportEngine.requests.single;
      expect(request.format, OutputFormat.pdf);
      expect(request.page!.contentWidthMm, A4PdfPreset.idCardWidthMm);
      expect(g.savedToDownloads, ['x001']);
    });
  });

  group('a document', () {
    Future<VaultEntry> threePages() async => unwrap(
      await g.graph.createEntry.execute(
        CreateEntryCommand(
          type: EntryType.document,
          source: sourceOf(400, 300),
          extraPages: [sourceOf(400, 300), sourceOf(400, 300)],
        ),
      ),
    );

    testWidgets('starts with every page picked, as a PDF, with a size range '
        'and no dimensions', (tester) async {
      target = await threePages();
      await open(tester);
      expect(find.text('Pages'), findsOneWidget);
      expect(find.text('3 of 3 pages \u00b7 PDF'), findsOneWidget);
      expect(find.text('Size range'), findsOneWidget);
      expect(find.text('Dimensions'), findsNothing);
      expect(find.text('Full quality'), findsNothing);
      for (final gone in ['This page', 'All pages (PDF)', 'Choose pages']) {
        expect(find.text(gone), findsNothing, reason: gone);
      }
      await tapExport(tester);
      final request = g.exportEngine.requests.single;
      expect(request.format, OutputFormat.pdf);
      expect(request.source, isA<DocumentPagesSource>());
      expect((request.source as DocumentPagesSource).pages, hasLength(3));
    });

    testWidgets('pages can be picked one by one; one page may leave as a '
        'JPEG, still without dimensions', (tester) async {
      target = await threePages();
      await open(tester);
      // "All pages" off: just the page on screen (the first).
      await tester.tap(find.text('All pages'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 3 pages \u00b7 JPG or PDF'), findsOneWidget);
      expect(find.text('Full quality'), findsOneWidget);
      expect(find.text('Dimensions'), findsNothing);
      await tester.tap(find.text('Full quality'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Max (KB)'), '200');
      await tapExport(tester);
      final request = g.exportEngine.requests.single;
      expect(request.format, OutputFormat.jpeg);
      expect(request.source, isA<SingleVersionSource>());
      expect(
        (request.source as SingleVersionSource).versionId,
        target.liveAssets.first.currentVersionId,
      );
      expect(request.raster, isNull);
      expect(request.quality.maxBytes, 200 * 1024);
    });

    testWidgets('a second page hops the preset back to PDF; none at all '
        'holds Export', (tester) async {
      target = await threePages();
      await open(tester);
      await tester.tap(find.text('All pages'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Full quality'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, '3'));
      await tester.pumpAndSettle();
      expect(find.text('2 of 3 pages \u00b7 PDF'), findsOneWidget);
      expect(find.text('Full quality'), findsNothing);
      await tester.tap(find.widgetWithText(FilterChip, '1'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, '3'));
      await tester.pumpAndSettle();
      expect(find.text('Pick at least one page.'), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Export'),
      );
      expect(button.onPressed, isNull);
      expect(g.exportEngine.requests, isEmpty);
    });
  });

  testWidgets('dimensions and a size range combine in one request', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Pixels'));
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextField, 'Width'), '1000');
    await tester.enterText(find.widgetWithText(TextField, 'Max (KB)'), '150');
    await tapExport(tester);
    final request = g.exportEngine.requests.single;
    expect(request.raster!.width, 1000);
    expect(request.quality.maxBytes, 150 * 1024);
  });
}
