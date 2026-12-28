/// What is printed on a paper, where the user needs it (2026-12-28): the
/// number to copy on the item's page, every line in the close-up, the right
/// name first when it is saved, and the digits to hide on a copy. The reader
/// itself is the phone's; here it says what the tests give it.
library;

import 'dart:async';

import 'package:dokki/core_ui/widgets/close_up.dart';
import 'package:dokki/core_ui/widgets/stat_row.dart';
import 'package:dokki/features/capture_import/name_sheet.dart';
import 'package:dokki/features/copies/cover_editor.dart';
import 'package:dokki/features/entry_detail/entry_detail_screen.dart';
import 'package:dokki/features/reading/paper_facts.dart';
import 'package:dokki/features/reading/paper_lines.dart';
import 'package:dokki/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app;
import 'support/fakes.dart';
import 'support/test_graph.dart';

/// UIDAI's own number for tests, and nobody's PAN.
const front = ['Government of India', 'DOB: 14/08/1990', '9999 4105 7058'];
const back = [
  'UNIQUE IDENTIFICATION AUTHORITY OF INDIA',
  'Address: 7 MG Road, Pune 411001',
  '9999 4105 7058',
];

void main() {
  late TestGraph g;

  setUp(() => g = TestGraph(unlocked: true));

  Future<VaultEntry> add(
    EntryType type, {
    String title = 'Aadhaar',
    int pages = 1,
  }) async {
    final entry = unwrap(
      await g.graph.createEntry.execute(
        CreateEntryCommand(
          type: type,
          title: title,
          source: sourceOf(800, 1000),
        ),
      ),
    );
    for (var i = 1; i < pages; i++) {
      unwrap(
        await g.graph.addAsset.execute(
          entry.id,
          source: sourceOf(800, 1000 + i),
          role: type == EntryType.id ? AssetRole.idBack : AssetRole.page,
        ),
      );
    }
    return (await g.graph.queries.watchEntry(entry.id).first).okOrNull!;
  }

  /// What the reader finds on each page of [entry].
  void says(VaultEntry entry, List<List<String>> pages) {
    for (final (i, asset) in entry.liveAssets.indexed) {
      g.reader.papers[asset.currentVersion!.blobId!] = FakeTextReader.page(
        pages[i],
      );
    }
  }

  Future<void> open(WidgetTester tester, [String? route]) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    if (route != null) {
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      unawaited(router.push(route));
      await tester.pumpAndSettle();
    }
  }

  /// Long enough in view to be read.
  Future<void> stay(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  Finder tile(String label) => find.bySemanticsLabel(label);

  /// Whether the picture's size and the like are what is shown.
  bool figures(WidgetTester tester) =>
      tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.byType(StatRow),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity ==
      1;

  group("on an item's page", () {
    testWidgets('its numbers take the place of the figures; a tap copies '
        'one', (tester) async {
      final card = await add(EntryType.id, pages: 2);
      says(card, [front, back]);
      await open(tester);
      unawaited(
        GoRouter.of(
          tester.element(find.byType(Scaffold).first),
        ).push(Routes.entry(card.id)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final height = tester.getSize(find.byType(PaperFacts)).height;
      expect(figures(tester), isTrue);
      expect(g.reader.asked, isEmpty);

      await stay(tester);
      expect(g.reader.asked, hasLength(2));
      expect(figures(tester), isFalse);
      expect(tester.getSize(find.byType(PaperFacts)).height, height);
      // Both sides at once, the number that is on both of them once.
      expect(tile('Aadhaar number, 9999 4105 7058'), findsOneWidget);
      expect(tile('Date of birth, 14/08/1990'), findsOneWidget);

      await tester.tap(tile('Aadhaar number, 9999 4105 7058'));
      await tester.pump();
      expect(g.fakeClipboard.current, '999941057058');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsNothing);
      // Long enough to find the field in the other app, then gone.
      await tester.pump(const Duration(seconds: 100));
      expect(g.fakeClipboard.current, '999941057058');
      await tester.pump(const Duration(seconds: 20));
      expect(g.fakeClipboard.current, isNull);

      await tester.dragUntilVisible(
        tile('Address, 7 MG Road, Pune 411001'),
        find.byType(PaperFacts),
        const Offset(-120, 0),
      );
      await tester.pumpAndSettle();
      await tester.tap(tile('Address, 7 MG Road, Pune 411001'));
      await tester.pump();
      expect(g.fakeClipboard.current, '7 MG Road, Pune 411001');
      await tester.pump(const Duration(minutes: 3));
    });

    testWidgets('of a document, the page in view — once it stays', (
      tester,
    ) async {
      final paper = await add(EntryType.document, title: 'Papers', pages: 3);
      says(paper, [
        ['Roll No 1234567'],
        ['Certificate No 7654321'],
        ['Nothing to copy here'],
      ]);
      await open(tester, Routes.entry(paper.id));
      await stay(tester);
      expect(tile('Roll No, 1234567'), findsOneWidget);

      final pager = find
          .descendant(
            of: find.byType(EntryDetailScreen),
            matching: find.byType(PageView),
          )
          .first;
      await tester.fling(pager, const Offset(-300, 0), 1500);
      await stay(tester);
      expect(tile('Roll No, 1234567'), findsNothing);
      expect(tile('Certificate No, 7654321'), findsOneWidget);
      // A page without any of it keeps its figures.
      await tester.fling(pager, const Offset(-300, 0), 1500);
      await tester.pumpAndSettle();
      await stay(tester);
      expect(figures(tester), isTrue);
      expect(g.reader.asked, hasLength(3));
      // Back on the first there is nothing to wait for.
      await tester.fling(pager, const Offset(300, 0), 1500);
      await tester.pumpAndSettle();
      expect(tile('Certificate No, 7654321'), findsOneWidget);
      expect(g.reader.asked, hasLength(3));
    });

    testWidgets('a paper that is only passed by is not read, a photo never', (
      tester,
    ) async {
      final card = await add(EntryType.id);
      final photo = await add(EntryType.photo, title: 'Photo');
      await open(tester);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      unawaited(router.push(Routes.entry(card.id)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(PaperFacts), findsOneWidget);
      router.pop();
      await stay(tester);
      expect(g.reader.asked, isEmpty);
      unawaited(router.push(Routes.entry(photo.id)));
      await tester.pumpAndSettle();
      await stay(tester);
      expect(find.byType(StatRow), findsOneWidget);
      expect(g.reader.asked, isEmpty);
    });

    testWidgets('what cannot be read is not mentioned', (tester) async {
      final card = await add(EntryType.id);
      g.reader.fails = const ImageProcessingFailed('test');
      await open(tester, Routes.entry(card.id));
      await stay(tester);
      expect(g.reader.asked, hasLength(1));
      expect(figures(tester), isTrue);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('it goes with the lock, and is read again after it', (
      tester,
    ) async {
      final card = await add(EntryType.id);
      says(card, [front]);
      await open(tester, Routes.entry(card.id));
      await stay(tester);
      expect(g.reader.asked, hasLength(1));
      g.keys.promptAnswer = false;
      g.phoneLocked.add(null);
      await tester.pumpAndSettle();
      expect(find.text('9999 4105 7058', skipOffstage: false), findsNothing);
      g.keys.promptAnswer = true;
      await tester.tap(find.widgetWithText(FilledButton, 'Unlock'));
      await tester.pumpAndSettle();
      await stay(tester);
      expect(tile('Aadhaar number, 9999 4105 7058'), findsOneWidget);
      expect(g.reader.asked, hasLength(2));
    });
  });

  group('up close', () {
    /// Where line [i] of a page made by the fake reader is.
    Offset line(WidgetTester tester, int i, {double across = 0.12}) {
      final page = tester.getRect(find.byType(PaperLines));
      return Offset(
        page.left + across * page.width,
        page.top + (0.125 + i * 0.1) * page.height,
      );
    }

    testWidgets('"All text" lights up every line: a tap copies it, on a '
        'number only the number, and there is all of it', (tester) async {
      final card = await add(EntryType.id);
      says(card, [front]);
      await open(tester, Routes.entry(card.id));
      await stay(tester);
      await tester.dragUntilVisible(
        tile('All text'),
        find.byType(PaperFacts),
        const Offset(-120, 0),
      );
      await tester.pumpAndSettle();
      await tester.tap(tile('All text'));
      await tester.pumpAndSettle();
      expect(find.text('Tap a line to copy it'), findsOneWidget);
      // It was read already.
      expect(g.reader.asked, hasLength(1));

      await tester.tapAt(line(tester, 0));
      await tester.pump();
      expect(g.fakeClipboard.current, 'Government of India');
      expect(find.text('Copied'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Tap a line to copy it'), findsOneWidget);

      // "DOB: " is five signs, each a fiftieth of the page.
      await tester.tapAt(line(tester, 1, across: 0.1 + 9 / 50));
      await tester.pump();
      expect(g.fakeClipboard.current, '14/08/1990');
      await tester.tapAt(line(tester, 1, across: 0.1 + 1 / 50));
      await tester.pump();
      expect(g.fakeClipboard.current, 'DOB: 14/08/1990');
      await tester.tapAt(line(tester, 2, across: 0.2));
      await tester.pump();
      expect(g.fakeClipboard.current, '999941057058');

      // Nothing is printed down there.
      await tester.tapAt(line(tester, 6));
      await tester.pump();
      expect(g.fakeClipboard.current, '999941057058');

      await tester.tap(find.widgetWithText(FilledButton, 'Copy all text'));
      await tester.pump();
      expect(g.fakeClipboard.current, front.join('\n'));
      await tester.pump(const Duration(minutes: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('looking and copying take turns', (tester) async {
      final card = await add(EntryType.id);
      says(card, [front]);
      await open(tester, Routes.entry(card.id));
      await tester.tap(find.bySemanticsLabel('Look closer').first);
      await tester.pumpAndSettle();
      expect(find.byType(PaperLines), findsNothing);
      expect(find.textContaining('Two fingers'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Copy text'));
      await tester.pumpAndSettle();
      expect(find.byType(PaperLines), findsOneWidget);
      expect(find.text('Tap a line to copy it'), findsOneWidget);
      expect(find.textContaining('Two fingers'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Copy text'));
      await tester.pumpAndSettle();
      expect(find.byType(PaperLines), findsNothing);
      expect(find.widgetWithText(FilledButton, 'Copy all text'), findsNothing);
    });

    testWidgets('says that it reads, that there is nothing, that it failed', (
      tester,
    ) async {
      final paper = await add(EntryType.document, title: 'Paper');
      final gate = g.reader.gate = Completer<void>();
      await open(tester, Routes.entry(paper.id));
      await tester.tap(find.bySemanticsLabel('Look closer').first);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Copy text'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Reading the paper…'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Copy all text'), findsNothing);
      gate.complete();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(
        find.text('No printed English letters or numbers found'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      g.reader.fails = const ImageProcessingFailed('test');
      final other = await add(EntryType.document, title: 'Other');
      unawaited(
        GoRouter.of(
          tester.element(find.byType(Scaffold).last),
        ).push(Routes.entry(other.id)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Look closer').last);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Copy text'));
      await tester.pumpAndSettle();
      expect(find.text('Reading the paper…'), findsNothing);
      expect(find.byType(CloseUpHint), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Copy all text'), findsNothing);
    });
  });

  group('the name of a new paper', () {
    Future<void> scan(WidgetTester tester, String type) async {
      g.scanner.shots.add((400, 560));
      await open(tester);
      await tester.tap(find.bySemanticsLabel('Add'));
      await tester.pumpAndSettle();
      if (type != 'Document') {
        await tester.tap(find.text(type));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.bySemanticsLabel('Take picture'));
      await tester.pumpAndSettle();
    }

    Future<void> save(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('What is this?'), findsOneWidget);
    }

    Offset at(WidgetTester tester, String name) =>
        tester.getTopLeft(find.widgetWithText(ActionChip, name));

    final star = find.byIcon(Icons.auto_awesome_rounded);

    bool lit(WidgetTester tester, String name) =>
        tester
            .widget<ActionChip>(find.widgetWithText(ActionChip, name))
            .tooltip ==
        'Read on the paper';

    Future<VaultEntrySummary> saved() async =>
        (await g.graph.queries.watchEntries().first).okOrNull!.single;

    testWidgets('every paper that is recognised has one', (tester) async {
      for (final kind in PaperKind.values) {
        expect(NameIdea.ofPaper(kind)?.name, kind.name);
      }
      expect(NameIdea.ofPaper(null), isNull);
    });

    testWidgets('comes first and stands out; saving is still a tap', (
      tester,
    ) async {
      g.reader.lines = FakeTextReader.page([
        'INCOME TAX DEPARTMENT',
        'Permanent Account Number Card',
        'AAAPA1234A',
      ]);
      await scan(tester, 'ID');
      await tester.tap(find.byTooltip('Front only'));
      await tester.pumpAndSettle();
      await save(tester);
      expect(star, findsOneWidget);
      expect(lit(tester, 'PAN card'), isTrue);
      expect(lit(tester, 'Aadhaar'), isFalse);
      final (first, second) = (at(tester, 'PAN card'), at(tester, 'Aadhaar'));
      expect((first.dy, first.dx) == (second.dy, second.dx), isFalse);
      expect(
        first.dy < second.dy || (first.dy == second.dy && first.dx < second.dx),
        isTrue,
      );
      expect(
        tester
            .widget<TextField>(find.widgetWithText(TextField, 'Name'))
            .controller!
            .text,
        isEmpty,
      );
      await tester.tap(find.widgetWithText(ActionChip, 'PAN card'));
      await tester.pumpAndSettle();
      expect((await saved()).title, 'PAN card');
    });

    testWidgets('read later it only lights up where it is', (tester) async {
      g.reader.lines = FakeTextReader.page([
        'CENTRAL BOARD OF SECONDARY EDUCATION',
        'SENIOR SCHOOL CERTIFICATE EXAMINATION',
        'MARKS STATEMENT',
      ]);
      final gate = g.reader.gate = Completer<void>();
      await scan(tester, 'Document');
      await save(tester);
      final names = [
        for (final chip in tester.widgetList<ActionChip>(
          find.byType(ActionChip),
        ))
          ((chip.label as FittedBox).child! as Text).data!,
      ];
      expect(names, contains('12th marksheet'));
      final before = [for (final name in names) at(tester, name)];
      expect(lit(tester, '12th marksheet'), isFalse);
      gate.complete();
      await tester.pumpAndSettle();
      expect(star, findsNothing);
      expect(lit(tester, '12th marksheet'), isTrue);
      expect([for (final name in names) at(tester, name)], before);
    });

    testWidgets('a card shot as a document is saved as the card it is', (
      tester,
    ) async {
      g.reader.lines = FakeTextReader.page(front);
      await scan(tester, 'Document');
      await save(tester);
      expect(star, findsOneWidget);
      await tester.tap(find.widgetWithText(ActionChip, 'Aadhaar'));
      await tester.pumpAndSettle();
      final card = await saved();
      expect(card.type, EntryType.id);
      expect(card.title, 'Aadhaar');
      final entry = (await g.graph.queries.watchEntry(card.id).first).okOrNull!;
      expect(entry.liveAssets.single.role, AssetRole.idFront);
    });

    testWidgets('leaving the editor ends the reading', (tester) async {
      final gate = g.reader.gate = Completer<void>();
      await scan(tester, 'Document');
      expect(g.reader.asked, hasLength(1));
      await tester.tap(find.byTooltip('Close').first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Discard'));
      await tester.pumpAndSettle();
      gate.complete();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('on a copy', () {
    Future<void> hide(WidgetTester tester, VaultEntry entry) async {
      await open(tester, Routes.copy([entry.id]));
      await tester.tap(find.bySemanticsLabel('Hide'));
      await tester.pumpAndSettle();
      expect(find.text('Hide details'), findsOneWidget);
    }

    List<RectN> covers(WidgetTester tester) =>
        tester.widget<CoverCanvas>(find.byType(CoverCanvas)).covers;

    final digits = find.widgetWithText(FilledButton, 'Hide the first 8 digits');

    double shown(WidgetTester tester) => tester
        .widget<AnimatedOpacity>(
          find.ancestor(of: digits, matching: find.byType(AnimatedOpacity)),
        )
        .opacity;

    testWidgets('the first eight digits go with one tap, on both sides of '
        'the card', (tester) async {
      final card = await add(EntryType.id, pages: 2);
      says(card, [front, back]);
      await hide(tester, card);
      expect(shown(tester), 1);
      await tester.tap(digits);
      await tester.pumpAndSettle();
      // Front and back are on one page of the copy.
      expect(covers(tester), hasLength(2));
      expect(shown(tester), 0);
      final canvas = tester.widget<CoverCanvas>(find.byType(CoverCanvas));
      expect(
        [
          for (final place in canvas.places)
            if (isCovered(place.bar, covers(tester))) place.text,
        ],
        ['9999 4105', '9999 4105'],
      );

      await tester.tap(find.byTooltip('Undo'));
      await tester.pumpAndSettle();
      expect(covers(tester), isEmpty);
      expect(shown(tester), 1);
    });

    testWidgets('a touch covers a line; nothing moves when it is read', (
      tester,
    ) async {
      final paper = await add(EntryType.document, title: 'Marks');
      says(paper, [
        ['Roll No 1234567', 'Asha Rao'],
      ]);
      final gate = g.reader.gate = Completer<void>();
      await open(tester, Routes.copy([paper.id]));
      await tester.tap(find.bySemanticsLabel('Hide'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final before = tester.getRect(find.byType(CoverCanvas));
      expect(shown(tester), 0);
      gate.complete();
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(CoverCanvas)), before);
      expect(shown(tester), 0);
      final canvas = tester.widget<CoverCanvas>(find.byType(CoverCanvas));
      expect(
        [for (final place in canvas.places) place.text],
        ['Roll No', '1234567', 'Asha Rao'],
      );

      // With a finger, and with a screen reader.
      final number = find.semantics.byLabel('1234567');
      final place = number.evaluate().single.rect;
      await tester.tapAt(before.topLeft + place.center);
      await tester.pumpAndSettle();
      expect(covers(tester).single, canvas.places[1].bar);
      expect(number, findsNothing);
      tester.semantics.tap(find.semantics.byLabel('Asha Rao'));
      await tester.pumpAndSettle();
      expect(covers(tester), [canvas.places[1].bar, canvas.places[2].bar]);
    });
  });
}
