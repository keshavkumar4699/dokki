/// A copy before it leaves (2026-12-28): several papers in one PDF in the
/// user's order, a signature on it, what it is for across it, a number
/// hidden, a name on the photo — and nothing of it ever assumed.
library;

import 'dart:async';
import 'dart:ui' as ui;

import 'package:dokki/bootstrap/providers.dart';
import 'package:dokki/core_ui/copy_marks.dart';
import 'package:dokki/core_ui/widgets/close_up.dart';
import 'package:dokki/core_ui/widgets/common.dart' show ChipStrip;
import 'package:dokki/features/copies/copy_page.dart';
import 'package:dokki/features/copies/copy_providers.dart';
import 'package:dokki/features/copies/copy_screen.dart';
import 'package:dokki/features/copies/copy_strip.dart';
import 'package:dokki/features/copies/copy_tools.dart';
import 'package:dokki/features/copies/cover_editor.dart';
import 'package:dokki/features/home/home_tab.dart';
import 'package:dokki/features/vault_list/pick_card.dart';
import 'package:dokki/main.dart' show DokkiApp;
import 'package:dokki/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';
import 'support/kit.dart';
import 'support/test_graph.dart';

void main() {
  late TestGraph g;

  /// Three times as wide as high, as signatures are.
  late ui.Image ink;

  /// The page the app looks for room on: white, unless a test says how
  /// much of its foot is printed.
  late double printed;

  /// Holds the signature's ink back until completed.
  Completer<void>? slowInk;

  setUpAll(() async => ink = await createTestImage(width: 120, height: 40));

  setUp(() {
    g = TestGraph(unlocked: true);
    printed = 0;
    slowInk = null;
  });

  Future<VaultEntry> add(
    String title, {
    EntryType type = EntryType.document,
    FolderId? folderId,
    (int, int) size = (1240, 1754),
    int pages = 1,
  }) async {
    final entry = unwrap(
      await g.graph.createEntry.execute(
        CreateEntryCommand(
          type: type,
          title: title,
          source: sourceOf(size.$1, size.$2),
          folderId: folderId,
        ),
      ),
    );
    for (var i = 1; i < pages; i++) {
      unwrap(
        await g.graph.addAsset.execute(
          entry.id,
          role: type == EntryType.id ? AssetRole.idBack : AssetRole.page,
          source: sourceOf(size.$1, size.$2),
        ),
      );
    }
    g.clock.advance(const Duration(minutes: 1));
    return unwrap(await g.repo.findEntry(entry.id));
  }

  Widget app() => ProviderScope(
    overrides: [
      appBootProvider.overrideWithValue(g.boot),
      inkDecoderProvider.overrideWithValue((_) async {
        await slowInk?.future;
        return InkPicture(ink.clone());
      }),
      pageLumaProvider.overrideWith((ref, id) async {
        const width = 50;
        const height = 70;
        final luma = Uint8List(width * height)..fillRange(0, 3500, 255);
        for (var i = 0; i < luma.length * printed; i += 2) {
          luma[luma.length - 1 - i] = 0;
        }
        return (bytes: luma, width: width, height: height);
      }),
    ],
    child: const DokkiApp(),
  );

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
  }

  /// The copy of [items], as if [tool] had been picked for them.
  Future<void> open(
    WidgetTester tester,
    List<VaultEntry> items, [
    CopyTool? tool,
  ]) async {
    if (find.byType(HomeTab).evaluate().isEmpty) {
      await start(tester);
    }
    GoRouter.of(tester.element(find.byType(HomeTab)))
        .push<void>(
          Routes.copy([for (final item in items) item.id], start: tool?.name),
        )
        .ignore();
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  /// The button under the page, by its icon.
  Finder tool(CopyTool tool) => find.byIcon(tool.icon).first;

  /// One of the open tool's choices, which may be further along the strip.
  Future<void> choose(WidgetTester tester, String label) async {
    final choice = find.descendant(
      of: find.byType(ChipStrip),
      matching: find.text(label),
    );
    await tester.scrollUntilVisible(
      choice,
      100,
      scrollable: find.descendant(
        of: find.byType(ChipStrip),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, choice);
  }

  /// Until what was said about the file is gone from over the tools.
  Future<void> quiet(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
  }

  Future<ExportRequest> download(WidgetTester tester) async {
    await tap(tester, find.text('Download'));
    return g.exportEngine.requests.last;
  }

  /// The items in a file, page by page.
  List<EntryId?> order(ExportRequest request, List<VaultEntry> of) {
    final versions = {
      for (final entry in of)
        for (final asset in entry.assets) asset.currentVersionId: entry.id,
    };
    return [
      for (final part in (request.source as SeveralSource).parts)
        versions[switch (part.source) {
          SingleVersionSource(:final versionId) => versionId,
          DocumentPagesSource(:final pages) => pages.first,
          _ => fail('no such source here'),
        }],
    ];
  }

  VersionId versionOf(VaultEntry entry) => entry.assets.first.currentVersionId;

  group('one PDF', () {
    testWidgets('from Home: papers in the order they are tapped, one file '
        'under the limit, named after whose they are', (tester) async {
      final me = unwrap(
        await g.graph.folders.create(name: 'Keya Sharma', relation: 'Me'),
      );
      final marks = await add('10th marksheet', folderId: me.id, pages: 2);
      final aadhaar = await add(
        'Aadhaar',
        type: EntryType.id,
        folderId: me.id,
        size: (856, 540),
        pages: 2,
      );
      final income = await add('Income certificate', folderId: me.id);
      await start(tester);
      await tester.scrollUntilVisible(
        find.text('One PDF'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(HomeTab),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tap(tester, find.text('One PDF'));

      expect(find.text('Which papers?'), findsOneWidget);
      expect(find.text('Tap them in the order you want them.'), findsOneWidget);
      Finder card(String title) => find.widgetWithText(PickCard, title);
      await tap(tester, card('Income certificate'));
      await tap(tester, card('Aadhaar'));
      await tap(tester, card('10th marksheet'));
      expect(find.widgetWithText(PlaceBadge, '3'), findsOneWidget);
      // Taken out again, the ones after it move up.
      await tap(tester, card('Aadhaar'));
      expect(find.widgetWithText(PlaceBadge, '3'), findsNothing);
      await tap(tester, card('Aadhaar'));
      await tap(tester, find.text('Continue (3)'));

      expect(find.byType(CopyScreen), findsOneWidget);
      expect(find.text('Keya Sharma documents'), findsOneWidget);
      // One page, two pages of the marksheet, two sides on one page.
      expect(find.text('Page 1 of 4'), findsOneWidget);
      final request = await download(tester);
      expect(g.exportEngine.requests, hasLength(1));
      expect(request.format, OutputFormat.pdf);
      expect(request.quality.maxBytes, 2048 * 1024);
      expect(request.marks, isEmpty);
      expect(order(request, [income, marks, aadhaar]), [
        income.id,
        marks.id,
        marks.id,
        aadhaar.id,
      ]);
      expect(g.downloadNames, ['Keya Sharma documents.bin']);
    });

    testWidgets('a finger that stays on a paper carries it elsewhere, and '
        'the page in view stays in view', (tester) async {
      final a = await add('Lease');
      final b = await add('Bill');
      final c = await add('Receipt');
      await open(tester, [a, b, c]);
      final strip = find.byType(ItemStrip);
      Finder place(int n) => find.descendant(
        of: strip,
        matching: find.widgetWithText(PlaceBadge, '$n'),
      );
      final way = tester.getCenter(place(3)) - tester.getCenter(place(1));
      final carry = await tester.startGesture(tester.getCenter(place(1)));
      await tester.pump(const Duration(seconds: 1));
      for (var i = 0; i < 20; i++) {
        await carry.moveBy(way / 20);
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pumpAndSettle();
      await carry.up();
      await tester.pumpAndSettle();
      // Lease was in view; it is the last page now.
      expect(find.text('Page 3 of 3'), findsOneWidget);
      expect(order(await download(tester), [a, b, c]), [b.id, c.id, a.id]);
    });

    testWidgets('papers can be added, and one that goes in the picker goes '
        'from the file', (tester) async {
      final a = await add('Lease');
      final b = await add('Bill');
      await open(tester, [a]);
      expect(find.byType(ItemStrip), findsNothing);
      await tap(tester, find.text('Add papers'));
      // The one there is counts as picked.
      expect(find.text('Continue (1)'), findsOneWidget);
      await tap(tester, find.widgetWithText(PickCard, 'Bill'));
      await tap(tester, find.text('Continue (2)'));
      expect(find.text('Lease and Bill'), findsOneWidget);
      expect(order(await download(tester), [a, b]), [a.id, b.id]);
    });

    testWidgets('a new paper can be shot right in the picker', (tester) async {
      final a = await add('Lease');
      await open(tester, [a]);
      await tap(tester, find.text('Add papers'));
      g.scanner.shots.add((1240, 1754));
      await tap(tester, find.text('Camera'));
      await tap(tester, find.bySemanticsLabel('Take picture'));
      if (find.bySemanticsLabel('Done').evaluate().isNotEmpty) {
        await tap(tester, find.bySemanticsLabel('Done').last);
      }
      await tap(tester, find.text('Save'));
      await tester.enterText(find.byType(TextField).last, 'Fresh one');
      await tester.pumpAndSettle();
      await tap(tester, find.text('Save').last);
      expect(find.text('Continue (2)'), findsOneWidget);
      await tap(tester, find.text('Continue (2)'));
      expect(find.text('Lease and Fresh one'), findsOneWidget);
      await quiet(tester);
    });

    testWidgets('its size is asked for once and remembered', (tester) async {
      final items = [await add('Lease'), await add('Bill')];
      await open(tester, items);
      await tap(tester, find.text('2 MB'));
      expect(find.textContaining('Several papers: pick what'), findsOneWidget);
      await tap(tester, find.textContaining('500 KB').first);
      expect(find.text('500 KB'), findsOneWidget);
      final request = await download(tester);
      expect(request.quality.maxBytes, 500 * 1024);
      final kept = await g.graph.copyMemory.load();
      expect(kept.size, const KitSize.pdf(500));
    });

    testWidgets('as pictures: a file for every page', (tester) async {
      final items = [await add('Lease', pages: 2), await add('Bill')];
      unwrap(
        await g.graph.copyMemory.keep(
          const CopyHabits(size: KitSize.images(200)),
        ),
      );
      await open(tester, items);
      await download(tester);
      expect(g.exportEngine.requests, hasLength(3));
      expect(g.exportEngine.requests.map((r) => r.format).toSet(), {
        OutputFormat.jpeg,
      });
      expect(g.savedToDownloads, hasLength(3));
    });

    testWidgets('the file is called what the user calls it', (tester) async {
      final items = [await add('Lease'), await add('Bill')];
      await open(tester, items);
      await tap(tester, find.text('Lease and Bill'));
      expect(find.text('File name'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'Flat papers');
      await tap(tester, find.text('Done'));
      expect(find.text('Flat papers'), findsOneWidget);
      await tap(tester, find.text('Share'));
      expect(g.sharedNames, ['Flat papers.bin']);
      // The way to get dokki goes along, as with everything shared.
      expect(g.sharedTexts.single, contains('play.google.com'));
    });

    testWidgets('a copy that fails says so, and Retry makes it', (
      tester,
    ) async {
      await open(tester, [await add('Lease')]);
      g.exportEngine.failWith = const PdfGenerationFailed();
      await tap(tester, find.text('Download'));
      expect(g.savedToDownloads, isEmpty);
      g.exportEngine.failWith = null;
      await tap(tester, find.text('Retry'));
      expect(g.savedToDownloads, hasLength(1));
      await quiet(tester);
    });

    testWidgets('a paper that is gone is left out; with none left there is '
        'only the way back', (tester) async {
      final a = await add('Lease');
      final b = await add('Bill');
      await start(tester);
      unwrap(await g.graph.deleteEntry.execute(a.id));
      await tester.pumpAndSettle();
      await open(tester, [a, b]);
      expect(find.text('Bill'), findsOneWidget);
      unwrap(await g.graph.deleteEntry.execute(b.id));
      await tester.pumpAndSettle();
      expect(find.text('Download'), findsNothing);
      await tap(tester, find.byTooltip('Back'));
      expect(find.byType(CopyScreen), findsNothing);
    });
  });

  group('signed', () {
    testWidgets('whose signature it is, is asked — also when there is only '
        'one — and then remembered', (tester) async {
      final sign = await add(
        'Sign 1',
        type: EntryType.signature,
        size: (700, 300),
      );
      final lease = await add('Lease');
      await open(tester, [lease], CopyTool.sign);
      // Nothing was put in the form kit, so nothing is taken for theirs.
      expect(find.text('Which one goes on the copy?'), findsOneWidget);
      expect(find.byType(StampHandle), findsNothing);
      await tap(tester, find.widgetWithText(PickCard, 'Sign 1'));
      expect(find.byType(StampHandle), findsOneWidget);

      final request = await download(tester);
      final stamp = request.marks.single as StampMark;
      expect(stamp.signature, versionOf(sign));
      expect(stamp.lines, ['Self attested', '01-01-2026']);
      expect(g.downloadNames, ['Lease self attested.bin']);
      // About as wide as on paper.
      expect(stamp.width * 210, closeTo(46, 0.5));

      // The next copy is signed with it at once.
      await quiet(tester);
      await tap(tester, find.byTooltip('Back'));
      await open(tester, [lease], CopyTool.sign);
      expect(find.text('Which one goes on the copy?'), findsNothing);
      expect(find.byType(StampHandle), findsOneWidget);
      // It was chosen for copies, not for the form kit.
      final kit = ProviderScope.containerOf(
        tester.element(find.byType(CopyScreen)),
      ).read(entriesProvider(null)).valueOrNull!;
      expect(kit.expand((entry) => entry.tags), isEmpty);
    });

    testWidgets('going back without choosing one leaves the copy unsigned', (
      tester,
    ) async {
      await add('Sign 1', type: EntryType.signature, size: (700, 300));
      await open(tester, [await add('Lease')], CopyTool.sign);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(CopyScreen), findsOneWidget);
      expect(find.byType(StampHandle), findsNothing);
      expect((await download(tester)).marks, isEmpty);
      expect(g.downloadNames, ['Lease.bin']);
    });

    testWidgets('the one in the form kit is the user’s; someone else’s '
        'paper asks for theirs', (tester) async {
      final asha = unwrap(
        await g.graph.folders.create(name: 'Asha', relation: 'Sister'),
      );
      final mine = await addTo(g, 'My sign', slot: KitSlot.signature);
      final lease = await add('Lease');
      final hers = await add('Her lease', folderId: asha.id);
      await open(tester, [lease], CopyTool.sign);
      expect(find.text('Which one goes on the copy?'), findsNothing);
      expect(
        ((await download(tester)).marks.single as StampMark).signature,
        versionOf(mine),
      );
      await quiet(tester);
      await tap(tester, find.byTooltip('Back'));
      await open(tester, [hers], CopyTool.sign);
      expect(find.text('Which one goes on the copy?'), findsOneWidget);
    });

    testWidgets('every page is signed, also those nobody turned to — but '
        'no photo or signature in the file', (tester) async {
      final mine = await addTo(g, 'My sign', slot: KitSlot.signature);
      final a = await add('Lease', pages: 3);
      final photo = await add('Me', type: EntryType.photo, size: (413, 531));
      final card = await add('PAN', type: EntryType.id, size: (856, 540));
      printed = 0.3;
      await open(tester, [a, photo, mine, card], CopyTool.sign);
      final request = await download(tester);
      final stamps = request.marks.cast<StampMark>();
      expect(stamps.map((mark) => mark.on), [0, 1, 2, 5]);
      for (final page in stamps.take(3)) {
        // Above the print at the foot.
        expect(page.top, lessThan(0.7));
        expect(page.top, greaterThan(0.3));
      }
      // A card has no room of its own: its page has some under it.
      final sheet = (request.source as SeveralSource).parts.last.sheet!;
      expect(
        stamps.last.top,
        greaterThan(sheet.cells.first.frame.height / sheet.heightMm),
      );
    });

    testWidgets('a finger moves it, its corner pulls it, × takes it off this '
        'page only', (tester) async {
      await addTo(g, 'My sign', slot: KitSlot.signature);
      final lease = await add('Lease', pages: 2);
      await open(tester, [lease], CopyTool.sign);
      Rect box() => tester.getRect(
        find
            .descendant(
              of: find.byType(StampHandle),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final before = box();
      await tester.dragFrom(before.center, const Offset(-60, -80));
      await tester.pumpAndSettle();
      // The page did not turn under the finger.
      expect(find.text('Page 1 of 2'), findsOneWidget);
      expect(
        box().center - before.center,
        offsetMoreOrLessEquals(const Offset(-60, -80), epsilon: 0.01),
      );
      // Not off the paper.
      await tester.dragFrom(box().center, const Offset(-900, 0));
      await tester.pumpAndSettle();
      final page = tester.getRect(find.byType(CopyPage).first);
      expect(box().inflate(-6).left, closeTo(page.left, 0.5));

      final small = box();
      await tester.dragFrom(small.bottomRight, const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(box().width, closeTo(small.width + 40, 1));
      expect(box().topLeft, small.topLeft);

      await tap(
        tester,
        find.descendant(
          of: find.byType(StampHandle),
          matching: find.byIcon(Icons.close_rounded),
        ),
      );
      expect(find.byType(StampHandle), findsNothing);
      var stamps = (await download(tester)).marks.cast<StampMark>();
      expect(stamps.single.on, 1);
      await quiet(tester);
      await tap(tester, find.text('Sign this page'));
      stamps = (await download(tester)).marks.cast<StampMark>();
      expect(stamps.map((mark) => mark.on), [0, 1]);
    });

    testWidgets('its lines can be left out and written another way', (
      tester,
    ) async {
      unwrap(await g.graph.folders.create(name: 'Keya', relation: 'Me'));
      await addTo(g, 'My sign', slot: KitSlot.signature);
      final lease = await add('Lease');
      await open(tester, [lease], CopyTool.sign);
      await choose(tester, '01-01-2026');
      await choose(tester, 'Change the words');
      await tester.enterText(find.byType(TextField).first, 'True copy');
      await tester.enterText(find.byType(TextField).last, 'Keya Sharma');
      await tap(tester, find.text('Done'));
      final stamp = (await download(tester)).marks.single as StampMark;
      expect(stamp.lines, ['True copy', 'Keya Sharma']);
      final kept = await g.graph.copyMemory.load();
      expect(kept.words, 'True copy');
      expect(kept.without, {StampLine.date});
      expect(kept.names, {'me': 'Keya Sharma'});
    });

    testWidgets('nothing leaves before the signature is there', (tester) async {
      await addTo(g, 'My sign', slot: KitSlot.signature);
      slowInk = Completer<void>();
      await open(tester, [await add('Lease')], CopyTool.sign);
      await tap(tester, find.text('Download'));
      await tap(tester, find.text('Share'));
      expect(g.exportEngine.requests, isEmpty);
      slowInk!.complete();
      await tester.pumpAndSettle();
      final request = await download(tester);
      expect((request.marks.single as StampMark).signature, isNotNull);
    });

    testWidgets('a signature just drawn is the one on the copy', (
      tester,
    ) async {
      final lease = await add('Lease');
      await open(tester, [lease], CopyTool.sign);
      expect(find.text('Which one goes on the copy?'), findsNothing);
      g.scanner.shots.add((700, 300));
      await tap(tester, find.text('Camera'));
      await tap(tester, find.bySemanticsLabel('Take picture'));
      await tap(tester, find.text('Save'));
      await tester.enterText(find.byType(TextField).last, 'My signature');
      await tester.pumpAndSettle();
      await tap(tester, find.text('Save').last);
      await quiet(tester);
      expect(find.byType(StampHandle), findsOneWidget);
      final made = (await g.graph.queries.watchEntries().first).okOrNull!
          .firstWhere((entry) => entry.type == EntryType.signature);
      expect(
        ((await download(tester)).marks.single as StampMark).signature,
        made.coverVersionId,
      );
    });

    testWidgets('a signature without ink: said, and the copy is not signed', (
      tester,
    ) async {
      await addTo(g, 'My sign', slot: KitSlot.signature);
      final lease = await add('Lease');
      g.images.refuses = (ops) => const ImageProcessingFailed('no');
      await open(tester, [lease], CopyTool.sign);
      expect(find.byType(StampHandle), findsNothing);
      expect(find.text('Retry'), findsOneWidget);
      g.images.refuses = null;
      await tap(tester, find.text('Retry'));
      expect(find.byType(StampHandle), findsOneWidget);
      await quiet(tester);
    });

    testWidgets('the ink goes with the keys, and comes back with them', (
      tester,
    ) async {
      await addTo(g, 'My sign', slot: KitSlot.signature);
      await open(tester, [await add('Lease')], CopyTool.sign);
      InkPicture? drawn() => tester
          .widget<StampHandle>(find.byType(StampHandle, skipOffstage: false))
          .art
          .ink;
      final before = drawn()!.image;
      // The user is not there to answer the prompt.
      g.keys.promptAnswer = false;
      g.phoneLocked.add(null);
      await tester.pumpAndSettle();
      expect(find.text('dokki is locked'), findsOneWidget);
      expect(drawn(), isNull);
      expect(before.debugDisposed, isTrue);

      g.keys.promptAnswer = true;
      await tap(tester, find.text('Unlock'));
      expect(drawn(), isNotNull);
      final stamp = (await download(tester)).marks.single as StampMark;
      expect(stamp.signature, isNotNull);
    });
  });

  group('only for', () {
    testWidgets('nothing is written until the user says what for; the next '
        'copy says the same', (tester) async {
      final lease = await add('Lease');
      await open(tester, [lease], CopyTool.purpose);
      expect((await download(tester)).marks, isEmpty);
      await quiet(tester);
      await choose(tester, 'SIM card');
      var request = await download(tester);
      expect(
        (request.marks.single as AcrossMark).text,
        'Only for SIM card · 01-01-2026',
      );
      expect(g.downloadNames.last, 'Lease only for SIM card.bin');
      await quiet(tester);
      await tap(tester, find.byTooltip('Back'));

      // On a copy nobody asked it for there is none.
      await open(tester, [lease]);
      expect((await download(tester)).marks, isEmpty);
      await quiet(tester);
      await tap(tester, tool(CopyTool.purpose));
      request = await download(tester);
      expect(
        (request.marks.single as AcrossMark).text,
        startsWith('Only for SIM card'),
      );
    });

    testWidgets('in the user’s own words', (tester) async {
      await open(tester, [await add('Lease')], CopyTool.purpose);
      await choose(tester, 'Own words…');
      expect(find.text('What is this copy for?'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Only for my landlord');
      await tap(tester, find.text('Done'));
      final request = await download(tester);
      expect(
        (request.marks.single as AcrossMark).text,
        'Only for my landlord · 01-01-2026',
      );
      expect(g.downloadNames, ['Lease only for my landlord.bin']);
    });
  });

  group('hidden', () {
    Future<void> draw(WidgetTester tester, Offset from, Offset by) async {
      final finger = await tester.startGesture(from);
      await finger.moveBy(by / 2);
      await tester.pump();
      await finger.moveBy(by / 2);
      await tester.pump();
      await finger.up();
      await tester.pumpAndSettle();
    }

    testWidgets('a finger over a number: a bar in the file, and the paper '
        'stays as it is', (tester) async {
      final card = await add('Aadhaar', type: EntryType.id, size: (856, 540));
      final before = versionOf(card);
      await open(tester, [card], CopyTool.hide);
      expect(find.text('Hide details'), findsOneWidget);
      final page = tester.getRect(find.byType(CopyPage));
      await draw(tester, page.center, const Offset(100, 0));
      await tap(tester, find.text('Done'));
      expect(find.text('Aadhaar masked'), findsOneWidget);
      final request = await download(tester);
      final bar = (request.marks.single as CoverMark).area;
      expect(bar.left, closeTo(0.5, 0.05));
      expect((bar.right - bar.left) * page.width, closeTo(100, 1));
      // As high as a line of print, though the finger went dead straight.
      expect(
        (bar.bottom - bar.top) * page.height,
        closeTo(CoverCanvas.thickness, 0.5),
      );
      expect(g.downloadNames, ['Aadhaar masked.bin']);
      final after = unwrap(await g.repo.findEntry(card.id));
      expect(versionOf(after), before);
    });

    testWidgets('the bar stays on its number when room for a signature comes '
        'under the card, and wherever its page goes', (tester) async {
      await addTo(g, 'My sign', slot: KitSlot.signature);
      final card = await add('PAN', type: EntryType.id, size: (856, 540));
      final lease = await add('Lease');
      await open(tester, [card, lease], CopyTool.hide);
      final page = tester.getRect(find.byType(CopyPage));
      await draw(tester, page.center, const Offset(80, 0));
      await tap(tester, find.text('Done'));
      final alone = (await download(tester)).marks.single as CoverMark;
      await quiet(tester);
      await tap(tester, tool(CopyTool.sign));
      final request = await download(tester);
      final bar = request.marks.whereType<CoverMark>().single;
      final sheet = (request.source as SeveralSource).parts.first.sheet!;
      final share = sheet.cells.first.frame.height / sheet.heightMm;
      expect(bar.on, 0);
      expect(bar.area.top, closeTo(alone.area.top * share, 1e-9));
      expect(bar.area.bottom, closeTo(alone.area.bottom * share, 1e-9));
      expect(bar.area.left, alone.area.left);
      // Drawn first: a signature is never under a bar.
      expect(request.marks.first, isA<CoverMark>());
    });

    testWidgets('Back asks while there are bars nobody has used', (
      tester,
    ) async {
      final card = await add('Aadhaar', type: EntryType.id, size: (856, 540));
      await open(tester, [card], CopyTool.hide);
      final page = tester.getRect(find.byType(CopyPage));
      await draw(tester, page.center, const Offset(100, 0));
      // Out of the editor: the bar is new, so it asks.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('What you hid is not kept.'), findsOneWidget);
      await tap(tester, find.text('Keep editing'));
      await tap(tester, find.text('Done'));

      await tap(tester, find.byTooltip('Back'));
      expect(find.text('Leave without the copy?'), findsOneWidget);
      await tap(tester, find.text('Keep editing'));
      await download(tester);
      await quiet(tester);
      // It is in Downloads: nothing is lost any more.
      await tap(tester, find.byTooltip('Back'));
      expect(find.byType(CopyScreen), findsNothing);
    });
  });

  group('a photo', () {
    testWidgets('with name and date on it, in the size of the form kit', (
      tester,
    ) async {
      final photo = await add('Passport', type: EntryType.photo);
      await open(tester, [photo], CopyTool.named);
      // Nobody has said what the user is called.
      expect(find.text('The name, as on your papers'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Keya Sharma');
      await tap(tester, find.text('Done'));
      final request = await download(tester);
      final strip = request.marks.single as StripMark;
      expect(strip.lines, ['KEYA SHARMA', '01-01-2026']);
      expect(strip.foot, 1);
      expect((request.raster!.width, request.raster!.height), (413, 531));
      expect(request.format, OutputFormat.jpeg);
      expect(request.quality.maxBytes, 50 * 1024);
      expect(g.downloadNames, ['Passport with name and date.bin']);
    });

    testWidgets('the date is another one if the photo is older', (
      tester,
    ) async {
      unwrap(await g.graph.folders.create(name: 'Keya', relation: 'Me'));
      final photo = await add('Passport', type: EntryType.photo);
      await open(tester, [photo], CopyTool.named);
      expect(find.byType(TextField), findsNothing);
      await choose(tester, 'Change the date');
      await tap(tester, find.byTooltip('Previous month'));
      await tap(tester, find.text('20'));
      await tap(tester, find.text('OK'));
      final strip = (await download(tester)).marks.single as StripMark;
      expect(strip.lines, ['KEYA', '20-12-2025']);
    });

    testWidgets('with the signature in a box under it: one picture', (
      tester,
    ) async {
      final sign = await addTo(g, 'My sign', slot: KitSlot.signature);
      unwrap(await g.graph.folders.create(name: 'Keya', relation: 'Me'));
      final photo = await add('Passport', type: EntryType.photo);
      await open(tester, [photo], CopyTool.named);
      await tap(tester, tool(CopyTool.under));
      final request = await download(tester);
      expect((request.source as DocumentPagesSource).pages, [
        versionOf(photo),
        versionOf(sign),
      ]);
      expect((request.raster!.width, request.raster!.height), (413, 708));
      // The name is on the photo, not on the signature.
      final strip = request.marks.single as StripMark;
      expect(strip.foot, closeTo(531 / 708, 0.001));
      expect(g.downloadNames, ['Passport with name and signature.bin']);
    });
  });

  group('the ways in', () {
    Future<void> tile(WidgetTester tester, String label) async {
      await tester.scrollUntilVisible(
        find.text(label),
        200,
        scrollable: find
            .descendant(
              of: find.byType(HomeTab),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tap(tester, find.text(label));
    }

    testWidgets('Self-attest: several papers, and the signature at once', (
      tester,
    ) async {
      await addTo(g, 'My sign', slot: KitSlot.signature);
      await add('Lease');
      await add('Bill');
      await start(tester);
      await tile(tester, 'Self-attest');
      await tap(tester, find.widgetWithText(PickCard, 'Lease'));
      await tap(tester, find.widgetWithText(PickCard, 'Bill'));
      await tap(tester, find.text('Continue (2)'));
      final stamps = (await download(tester)).marks.cast<StampMark>();
      expect(stamps.map((mark) => mark.on), [0, 1]);
      expect(g.downloadNames, ['Lease and Bill self attested.bin']);
    });

    testWidgets('Hide details: the first tap on a paper opens it to draw '
        'on', (tester) async {
      await add('Aadhaar', type: EntryType.id, size: (856, 540));
      await start(tester);
      await tile(tester, 'Hide details');
      expect(find.text('Which paper?'), findsOneWidget);
      expect(find.textContaining('Continue'), findsNothing);
      await tap(tester, find.widgetWithText(PickCard, 'Aadhaar'));
      expect(find.byType(CoverCanvas), findsOneWidget);
    });

    testWidgets('Name on photo: photos only', (tester) async {
      unwrap(await g.graph.folders.create(name: 'Keya', relation: 'Me'));
      await add('Lease');
      await add('Passport', type: EntryType.photo);
      await start(tester);
      await tile(tester, 'Name on photo');
      expect(find.text('Which photo?'), findsOneWidget);
      expect(find.widgetWithText(PickCard, 'Lease'), findsNothing);
      await tap(tester, find.widgetWithText(PickCard, 'Passport'));
      expect((await download(tester)).marks.single, isA<StripMark>());
    });

    testWidgets('One PDF in Files; a photo in a file is a page of it', (
      tester,
    ) async {
      final photo = await add('Passport', type: EntryType.photo);
      await start(tester);
      await tap(tester, find.byTooltip('Files'));
      await tap(tester, find.text('One PDF'));
      await tap(tester, find.widgetWithText(PickCard, 'Passport'));
      await tap(tester, find.text('Continue (1)'));
      final request = await download(tester);
      expect(request.format, OutputFormat.pdf);
      expect(order(request, [photo]), [photo.id]);
    });

    testWidgets('an item’s own page; not a signature’s', (tester) async {
      final lease = await add('Lease');
      final sign = await add('Sign', type: EntryType.signature);
      await start(tester);
      final router = GoRouter.of(tester.element(find.byType(HomeTab)));
      router.push<void>(Routes.entry(lease.id)).ignore();
      await tester.pumpAndSettle();
      final row = find.text('Sign or mark a copy');
      await tester.scrollUntilVisible(
        row,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tap(tester, row);
      expect(find.byType(CopyScreen), findsOneWidget);
      // Nothing is on it that the user did not ask for.
      expect((await download(tester)).marks, isEmpty);
      router.push<void>(Routes.entry(sign.id)).ignore();
      await tester.pumpAndSettle();
      expect(find.text('Sign or mark a copy'), findsNothing);
    });

    testWidgets('a search in the picker finds a paper by its name', (
      tester,
    ) async {
      final lease = await add('Lease');
      final bill = await add('Bill');
      await open(tester, [lease]);
      await tap(tester, find.text('Add papers'));
      await tester.enterText(find.byType(TextField), 'bil');
      await tester.pumpAndSettle();
      expect(find.widgetWithText(PickCard, 'Lease'), findsNothing);
      await tap(tester, find.widgetWithText(PickCard, 'Bill'));
      await tap(tester, find.text('Continue (2)'));
      expect(order(await download(tester), [lease, bill]), [lease.id, bill.id]);
    });
  });

  group('up close', () {
    testWidgets('a tap on the page first closes the open tool, then shows '
        'the page alone with all that is on it', (tester) async {
      await addTo(g, 'My sign', slot: KitSlot.signature);
      await open(tester, [await add('Lease', pages: 2)], CopyTool.sign);
      expect(find.widgetWithText(FilterChip, 'Self attested'), findsOneWidget);
      final page = tester.getRect(find.byType(CopyPage).first);
      await tester.tapAt(page.topLeft + const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(FilterChip, 'Self attested'), findsNothing);
      expect(find.byType(CloseUp), findsNothing);
      await tester.tapAt(page.topLeft + const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.byType(CloseUp), findsOneWidget);
      final shown = tester.widget<CopyPage>(
        find.descendant(
          of: find.byType(CloseUp),
          matching: find.byType(CopyPage),
        ),
      );
      expect(shown.marks.single, isA<StampMark>());
      await tap(tester, find.byTooltip('Close'));
      expect(find.byType(CloseUp), findsNothing);
    });
  });

  test('what a file is called after what was put on it', () {
    expect(copyTitle('Lease'), 'Lease');
    expect(
      copyTitle(
        'Aadhaar',
        covered: true,
        signed: true,
        purpose: 'Only for KYC',
      ),
      'Aadhaar masked self attested only for KYC',
    );
    expect(copyTitle('Me', joined: true), 'Me with signature');
    expect(copyTitle('Me', purpose: ''), 'Me');
    expect(dateOnPaper(DateTime(2026, 3, 5)), '05-03-2026');
    for (final purpose in CopyPurpose.values) {
      expect(CopyPurpose.of(purpose.written), purpose);
    }
    expect(CopyPurpose.of('Only for my landlord'), isNull);
  });
}
