/// Pictures and PDFs from outside (2026-12-28): shared to dokki by another
/// app, one tap says what they are; picked among the phone's files, they
/// go where the camera's pictures would. A locked PDF asks for its
/// password, and nothing stays behind of what is not taken in.
library;

import 'package:dokki/bootstrap/intake.dart';
import 'package:dokki/bootstrap/scanner.dart';
import 'package:dokki/features/entry_detail/entry_detail_screen.dart';
import 'package:dokki/features/entry_detail/look_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart' show FormKit, KitSlot;
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app;
import 'support/fakes.dart';
import 'support/test_graph.dart';

const _a4 = (1240, 1754);

void main() {
  late TestGraph g;

  setUp(() => g = TestGraph(unlocked: true));

  Future<List<VaultEntry>> entries() async => [
    for (final entry in (await g.graph.queries.watchEntries().first).okOrNull!)
      unwrap(await g.repo.findEntry(entry.id)),
  ];

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder at) async {
    await tester.tap(at);
    await tester.pumpAndSettle();
  }

  final asks = find.text('Add to dokki as');

  /// The kind's button on the sheet, not a tab or a chip under it.
  Finder kind(String label) =>
      find.descendant(of: find.byType(BottomSheet), matching: find.text(label));

  /// How many are ticked, after the PDF's name if there is one.
  Finder count(String label) => find.textContaining(RegExp('(^|  )$label\$'));

  Finder page(int i, int of) => find.bySemanticsLabel('Page $i of $of');

  /// Saves what is in the editor; [name] where none is given yet.
  Future<void> save(WidgetTester tester, {String? name}) async {
    await tap(tester, find.widgetWithText(FilledButton, 'Save'));
    if (name != null) {
      await tester.enterText(find.widgetWithText(TextField, 'Name'), name);
      await tester.pumpAndSettle();
    }
    await tap(tester, find.widgetWithText(FilledButton, 'Save').last);
  }

  group('another app shares', () {
    testWidgets('a picture: one tap says what it is, then the editor and '
        'its name', (tester) async {
      final file = FakeIncoming.picture(600, 800, name: 'IMG-20261228.jpg');
      g.intake.share([file]);
      await start(tester);
      expect(asks, findsOneWidget);
      // One picture is one picture: nothing to tick, nothing to count.
      expect(page(1, 1), findsNothing);
      expect(file.glanced, [0]);

      await tap(tester, kind('Photo'));
      expect(find.text('New photo'), findsOneWidget);
      expect(await entries(), isEmpty);
      await save(tester);
      expect((await entries()).single.type, EntryType.photo);
      expect(find.byType(EntryDetailScreen), findsOneWidget);
      expect(asks, findsNothing);
      expect(file.drops, 1);
    });

    testWidgets('while dokki is open: it asks at once', (tester) async {
      await start(tester);
      expect(asks, findsNothing);
      g.intake.share([FakeIncoming.picture(600, 800)]);
      await tester.pumpAndSettle();
      expect(asks, findsOneWidget);
    });

    testWidgets('several pictures: asked again until all are in', (
      tester,
    ) async {
      final files = [
        FakeIncoming.picture(600, 800),
        FakeIncoming.picture(700, 300),
        FakeIncoming.picture(856, 540),
      ];
      g.intake.share(files);
      await start(tester);
      expect(count('3 of 3'), findsOneWidget);
      // The second is the signature.
      await tap(tester, find.text('None'));
      expect(count('0 of 3'), findsOneWidget);
      await tap(tester, page(2, 3));
      expect(count('1 of 3'), findsOneWidget);
      await tap(tester, kind('Signature'));
      expect(find.text('New signature'), findsOneWidget);
      await save(tester);
      expect([for (final e in await entries()) e.type], [EntryType.signature]);
      // Its own page would only be in the way of the next.
      expect(find.byType(EntryDetailScreen), findsNothing);
      expect(files.map((file) => file.drops), [0, 0, 0]);

      expect(count('2 of 2'), findsOneWidget);
      await tap(tester, kind('ID'));
      await save(tester, name: 'PAN card');
      final id = (await entries()).firstWhere((e) => e.type == EntryType.id);
      expect(id.liveAssets, hasLength(2));
      expect(find.byType(EntryDetailScreen), findsOneWidget);
      expect(asks, findsNothing);
      expect(files.map((file) => file.drops), [1, 1, 1]);
    });

    testWidgets('a photo takes one, and the rest are asked about', (
      tester,
    ) async {
      g.intake.share([
        FakeIncoming.picture(600, 800),
        FakeIncoming.picture(700, 300),
      ]);
      await start(tester);
      await tap(tester, kind('Photo'));
      await save(tester);
      final photo = (await entries()).single;
      expect(photo.liveAssets, hasLength(1));
      expect(photo.liveAssets.single.currentVersion!.meta.width, 600);
      expect(asks, findsOneWidget);
      expect(page(1, 1), findsNothing);
      await tap(tester, kind('Signature'));
      await save(tester);
      expect(await entries(), hasLength(2));
      expect(find.byType(EntryDetailScreen), findsOneWidget);
    });

    testWidgets('a PDF as a document: its pages as they are, under the '
        'name the file has', (tester) async {
      final file = FakeIncoming.pdf(const [
        _a4,
        _a4,
        _a4,
      ], name: 'rent_agreement_2026.pdf');
      g.intake.share([file]);
      await start(tester);
      expect(find.text('rent_agreement_2026.pdf'), findsOneWidget);
      await tap(tester, kind('Document'));
      expect(find.text('New document'), findsOneWidget);
      // Nothing of a desk around it, and nothing to be cleaned up.
      expect(find.textContaining('Couldn’t find'), findsNothing);
      expect(find.byType(LookStrip), findsNothing);
      await tap(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(
        find.widgetWithText(TextField, 'Rent agreement 2026'),
        findsOneWidget,
      );
      await tap(tester, find.widgetWithText(FilledButton, 'Save').last);
      final saved = (await entries()).single;
      expect(saved.title, 'Rent agreement 2026');
      expect(saved.liveAssets, hasLength(3));
      expect(
        {for (final a in saved.liveAssets) a.currentVersion!.meta.width},
        {_a4.$1},
      );
      expect(file.drops, 1);
    });

    testWidgets('only some pages of it, in their order; then it is done', (
      tester,
    ) async {
      final file = FakeIncoming.pdf(const [(1000, 1400), (1001, 1400), _a4]);
      g.intake.share([file]);
      await start(tester);
      await tap(tester, page(1, 3));
      await tap(tester, page(2, 3));
      await tap(tester, page(1, 3));
      expect(count('2 of 3'), findsOneWidget);
      await tap(tester, kind('Document'));
      await save(tester, name: 'Rent agreement');
      expect(
        [
          for (final a in (await entries()).single.liveAssets)
            a.currentVersion!.meta.width,
        ],
        [1000, _a4.$1],
      );
      // What was left out of a PDF was left out on purpose.
      expect(asks, findsNothing);
      expect(file.drops, 1);
    });

    testWidgets('with nothing ticked there is nothing to add', (tester) async {
      g.intake.share([
        FakeIncoming.pdf(const [_a4, _a4, _a4]),
      ]);
      await start(tester);
      await tap(tester, find.text('None'));
      await tester.tap(kind('Document'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(asks, findsOneWidget);
      await tap(tester, find.text('All'));
      expect(count('3 of 3'), findsOneWidget);
      await tap(tester, kind('Document'));
      expect(find.text('New document'), findsOneWidget);
    });

    testWidgets('a very long PDF: a hundred pages at most, and only those in '
        'sight are drawn', (tester) async {
      final file = FakeIncoming.pdf(List.filled(240, _a4));
      g.intake.share([file]);
      await start(tester);
      expect(count('100 of 240'), findsOneWidget);
      expect(file.glanced.length, lessThan(12));
    });

    testWidgets('a locked PDF asks for its password, as often as it takes', (
      tester,
    ) async {
      final file = FakeIncoming.pdf(
        const [_a4],
        name: 'EAadhaar.pdf',
        opensWith: 'ASHA1999',
      );
      g.intake.share([file]);
      await start(tester);
      expect(find.text('This PDF is locked'), findsOneWidget);
      expect(find.textContaining('RAVI1990'), findsOneWidget);
      final open = find.widgetWithText(FilledButton, 'Open');
      expect(tester.widget<FilledButton>(open).onPressed, isNull);

      final field = find.widgetWithText(TextField, 'Password');
      await tester.enterText(field, 'RAVI1999');
      await tester.pumpAndSettle();
      await tap(tester, open);
      expect(find.text('That password doesn’t open it.'), findsOneWidget);
      // What was typed is still there to be put right, and doing so takes
      // the word back that it is wrong.
      expect(find.text('RAVI1999'), findsOneWidget);
      await tester.enterText(field, 'ASHA1999');
      await tester.pumpAndSettle();
      expect(find.text('That password doesn’t open it.'), findsNothing);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(file.tried, [null, 'RAVI1999', 'ASHA1999']);
      expect(asks, findsOneWidget);

      await tap(tester, kind('ID'));
      await save(tester, name: 'Aadhaar card');
      expect((await entries()).single.type, EntryType.id);
      expect(file.drops, 1);
    });

    testWidgets('without its password, those that came with it go on', (
      tester,
    ) async {
      final locked = FakeIncoming.pdf(const [_a4], opensWith: 'ASHA1999');
      final picture = FakeIncoming.picture(600, 800);
      g.intake.share([locked, picture]);
      await start(tester);
      await tap(tester, find.widgetWithText(TextButton, 'Skip for now'));
      expect(asks, findsOneWidget);
      await tap(tester, kind('Photo'));
      await save(tester);
      expect(await entries(), hasLength(1));
      expect([locked.drops, picture.drops], [1, 1]);
    });

    testWidgets('what cannot be taken in says why', (tester) async {
      final broken = FakeIncoming.pdf(
        const [],
        name: 'broken.pdf',
        problem: IntakeProblem.unreadable,
      );
      g.intake.share([broken]);
      await start(tester);
      expect(find.text('broken.pdf'), findsOneWidget);
      expect(find.textContaining('damaged'), findsOneWidget);
      // Again it would be the same.
      expect(find.text('Retry'), findsNothing);
      await tap(tester, find.widgetWithText(OutlinedButton, 'Close'));
      expect(find.byType(BottomSheet), findsNothing);
      expect(broken.drops, 1);
    });

    testWidgets('what may work the second time can be tried again', (
      tester,
    ) async {
      final file = FakeIncoming.picture(
        600,
        800,
        problem: IntakeProblem.failed,
      );
      g.intake.share([file]);
      await start(tester);
      expect(asks, findsNothing);
      file.problem = null;
      await tap(tester, find.widgetWithText(FilledButton, 'Retry'));
      expect(asks, findsOneWidget);
    });

    testWidgets('closed, nothing is taken in and nothing stays', (
      tester,
    ) async {
      final files = [
        FakeIncoming.picture(600, 800),
        FakeIncoming.pdf(const [_a4, _a4]),
      ];
      g.intake.share(files);
      await start(tester);
      await tester.tapAt(const Offset(200, 40));
      await tester.pumpAndSettle();
      expect(asks, findsNothing);
      expect(await entries(), isEmpty);
      expect(files.map((file) => file.drops), [1, 1]);
    });

    testWidgets('leaving the editor asks again: a wrong tap costs nothing', (
      tester,
    ) async {
      final file = FakeIncoming.picture(600, 800);
      g.intake.share([file]);
      await start(tester);
      await tap(tester, kind('Document'));
      await tap(tester, find.byTooltip('Close'));
      await tap(tester, find.text('Discard'));
      expect(asks, findsOneWidget);
      expect(file.drops, 0);
      await tap(tester, kind('Photo'));
      expect(find.text('New photo'), findsOneWidget);
    });

    testWidgets('while the phone is locked: it waits for the unlock', (
      tester,
    ) async {
      await start(tester);
      g.keys.promptAnswer = false;
      g.phoneLocked.add(null);
      await tester.pumpAndSettle();
      g.intake.share([FakeIncoming.picture(600, 800)]);
      await tester.pumpAndSettle();
      expect(asks, findsNothing);
      expect(g.intake.isWaiting, isTrue);
      g.keys.promptAnswer = true;
      await tap(tester, find.text('Unlock'));
      expect(asks, findsOneWidget);
    });

    testWidgets('more, while the first is being named: it comes after', (
      tester,
    ) async {
      g.intake.share([FakeIncoming.picture(600, 800)]);
      await start(tester);
      await tap(tester, kind('Photo'));
      g.intake.share([FakeIncoming.picture(700, 300)]);
      await tester.pumpAndSettle();
      // The first is not lost.
      expect(find.text('New photo'), findsOneWidget);
      expect(find.text('The new file comes after this one.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 8));
      await tester.pumpAndSettle();
      await save(tester);
      expect(asks, findsOneWidget);
      // Its page would lie over the question.
      expect(find.byType(EntryDetailScreen), findsNothing);
      await tap(tester, kind('Signature'));
      await save(tester);
      expect(
        {for (final e in await entries()) e.type},
        {EntryType.photo, EntryType.signature},
      );
      expect(find.byType(EntryDetailScreen), findsOneWidget);
    });

    testWidgets('over a picture that is not saved yet: that is still there '
        'afterwards', (tester) async {
      g.scanner.shots.add((400, 560));
      await start(tester);
      await tap(tester, find.bySemanticsLabel('Add'));
      await tap(tester, find.bySemanticsLabel('Take picture'));
      expect(find.text('New document'), findsOneWidget);

      g.intake.share([FakeIncoming.picture(600, 800)]);
      await tester.pumpAndSettle();
      await tap(tester, kind('Photo'));
      expect(find.text('New photo'), findsOneWidget);
      await save(tester);
      expect((await entries()).single.type, EntryType.photo);
      expect(find.byType(EntryDetailScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('New document'), findsOneWidget);
      // The message about the other one lies over Save for a moment.
      await tester.pump(const Duration(seconds: 8));
      await tester.pumpAndSettle();
      await save(tester, name: 'Rent agreement');
      expect(await entries(), hasLength(2));
    });
  });

  group('from the phone’s files', () {
    Future<void> openCamera(WidgetTester tester, {String? type}) async {
      await start(tester);
      await tap(tester, find.bySemanticsLabel('Add'));
      if (type != null) {
        await tap(tester, find.text(type));
      }
    }

    testWidgets('the camera takes a PDF where there are pages; a face is '
        'none', (tester) async {
      final file = FakeIncoming.pdf(const [_a4], name: 'Rent agreement.pdf');
      g.intake.picks.add([file]);
      await openCamera(tester);
      expect(find.byTooltip('PDF'), findsOneWidget);
      await tap(tester, find.text('Photo'));
      expect(find.byTooltip('PDF').hitTestable(), findsNothing);
      await tap(tester, find.text('Document'));

      // One page is one page: straight on to the editor.
      await tap(tester, find.byTooltip('PDF'));
      expect(find.text('New document'), findsOneWidget);
      expect(find.textContaining('Couldn’t find'), findsNothing);
      await save(tester);
      final saved = (await entries()).single;
      expect(saved.title, 'Rent agreement');
      expect(saved.liveAssets, hasLength(1));
      expect(file.drops, 1);
    });

    testWidgets('which pages, where there are several', (tester) async {
      final file = FakeIncoming.pdf(const [_a4, (1000, 1400), _a4, _a4]);
      g.intake.picks.add([file]);
      await openCamera(tester);
      await tap(tester, find.byTooltip('PDF'));
      expect(find.text('Which pages?'), findsOneWidget);
      // What it is, the camera knows.
      expect(asks, findsNothing);
      await tap(tester, find.text('None'));
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Add 1 page'),
            )
            .onPressed,
        isNull,
      );
      await tap(tester, page(2, 4));
      await tap(tester, find.widgetWithText(FilledButton, 'Add 1 page'));
      await save(tester, name: 'Rent agreement');
      expect(
        (await entries()).single.liveAssets.single.currentVersion!.meta.width,
        1000,
      );
    });

    testWidgets('a card has two sides: a third tick takes the first one’s '
        'place', (tester) async {
      g.intake.picks.add([
        FakeIncoming.pdf(const [(1001, 700), (1002, 700), (1003, 700)]),
      ]);
      await openCamera(tester, type: 'ID');
      await tap(tester, find.byTooltip('PDF'));
      expect(count('2 of 3'), findsOneWidget);
      await tester.ensureVisible(page(3, 3));
      await tester.pumpAndSettle();
      await tap(tester, page(3, 3));
      expect(count('2 of 3'), findsOneWidget);
      await tap(tester, find.widgetWithText(FilledButton, 'Add 2 pages'));
      await save(tester, name: 'PAN card');
      expect(
        [
          for (final a in (await entries()).single.liveAssets)
            a.currentVersion!.meta.width,
        ],
        [1002, 1003],
      );
    });

    testWidgets('behind the question which pages, the camera rests; without '
        'an answer it comes back', (tester) async {
      final file = FakeIncoming.pdf(const [_a4, _a4]);
      g.intake.picks.add([file]);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await openCamera(tester);
      expect(g.scanner.starts, 1);
      final stops = g.scanner.stops;
      await tap(tester, find.byTooltip('PDF'));
      expect(find.text('Which pages?'), findsOneWidget);
      expect(g.scanner.stops, stops + 1);
      // A page held still under the question takes no picture of itself.
      g.scanner.cornerEvents.add(
        const ScanFrame([0.1, 0.1, 0.9, 0.1, 0.9, 0.9, 0.1, 0.9], steady: true),
      );
      await tester.pumpAndSettle();
      expect(find.text('New document'), findsNothing);

      await tester.tapAt(const Offset(200, 40));
      await tester.pumpAndSettle();
      expect(find.text('Scan a document'), findsOneWidget);
      expect(g.scanner.starts, 2);
      expect(file.drops, 1);
      // Thought better of it in the phone's own picker: as it was.
      await tap(tester, find.byTooltip('PDF'));
      expect(find.text('Scan a document'), findsOneWidget);
      expect(g.scanner.starts, 2);
    });

    testWidgets('locked: the password, and it is in', (tester) async {
      g.intake.picks.add([
        FakeIncoming.pdf(const [_a4], opensWith: '05081990'),
      ]);
      await openCamera(tester);
      await tap(tester, find.byTooltip('PDF'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Password'),
        '05081990',
      );
      await tester.pumpAndSettle();
      await tap(tester, find.widgetWithText(FilledButton, 'Open'));
      expect(find.text('New document'), findsOneWidget);
    });

    testWidgets('a phone without a file picker says so', (tester) async {
      g.intake.pickProblem = IntakeProblem.failed;
      await openCamera(tester);
      await tap(tester, find.byTooltip('PDF'));
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Scan a document'), findsOneWidget);
    });

    testWidgets('a place in the form kit takes a PDF; the one for a face '
        'does not', (tester) async {
      g.intake.picks.add([
        FakeIncoming.pdf(const [_a4], name: 'EAadhaar_xxxxxxxx1234.pdf'),
      ]);
      await start(tester);
      final set = find.text('Set up');
      await tester.scrollUntilVisible(
        set,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tap(tester, set);
      await tap(tester, find.text('Passport photo'));
      expect(kind('Gallery'), findsOneWidget);
      expect(kind('PDF'), findsNothing);
      await tester.tapAt(const Offset(200, 40));
      await tester.pumpAndSettle();

      await tap(tester, find.text('ID card'));
      await tap(tester, kind('PDF'));
      // An ID has two sides at most, so more than one file may be picked.
      expect(g.intake.asked, [true]);
      await tap(tester, find.widgetWithText(FilledButton, 'Save'));
      await tap(tester, find.widgetWithText(ActionChip, 'Aadhaar'));
      final kit = FormKit.of(
        (await g.graph.queries.watchEntries().first).okOrNull!,
      );
      expect(kit[KitSlot.id]?.title, 'Aadhaar');
    });
  });
}
