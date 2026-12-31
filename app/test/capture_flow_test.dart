/// Adding with the camera: Add opens dokki's scanner at once, which says
/// what it is about to take and has Document, ID and Photo to change it.
/// The shot goes straight into the editor, Save asks what it is — that is
/// also the name its files leave under — and the entry exists only once it
/// has that name. Closing instead leaves nothing behind.
library;

import 'dart:async';

import 'package:dokki/bootstrap/app_boot.dart' show SystemSettingsPage;
import 'package:dokki/bootstrap/scanner.dart';
import 'package:dokki/features/capture_import/shot_frame.dart';
import 'package:dokki/features/entry_detail/entry_detail_screen.dart';
import 'package:dokki/features/entry_detail/look_strip.dart';
import 'package:dokki/features/home/home_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app;
import 'support/fakes.dart';
import 'support/test_graph.dart';

void main() {
  late TestGraph g;

  setUp(() => g = TestGraph(unlocked: true));

  const page = [0.12, 0.1, 0.88, 0.12, 0.9, 0.9, 0.1, 0.88];

  Future<List<VaultEntrySummary>> entries() async =>
      (await g.graph.queries.watchEntries().first).okOrNull!;

  /// The app in a phone-shaped window (a Pixel's 411 × 891).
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

  /// Taps Add (the camera opens on a document, the kind added last on a
  /// new phone), then [type] above the picture.
  Future<void> openCamera(WidgetTester tester, {String type = 'Photo'}) async {
    await start(tester);
    await tester.tap(find.bySemanticsLabel('Add'));
    await tester.pumpAndSettle();
    if (type != 'Document') {
      await tester.tap(find.text(type));
      await tester.pumpAndSettle();
    }
  }

  /// The name sheet's own Save, over the editor's.
  final saveName = find.widgetWithText(FilledButton, 'Save').last;

  testWidgets('a document goes scanner → editor → its name, and is saved '
      'only then', (tester) async {
    g.scanner.shots.add((400, 560));
    await openCamera(tester, type: 'Document');
    expect(find.text('Scan a document'), findsOneWidget);
    expect(g.scanner.starts, 1);

    await tester.tap(find.bySemanticsLabel('Take picture'));
    await tester.pumpAndSettle();
    expect(find.text('New document'), findsOneWidget);
    // No detector here and no outline from the scanner: the editor says
    // the page was not straightened, and how to do it, rather than
    // nothing.
    expect(
      find.text('Couldn’t find the page’s edges. Tap Crop to set the corners.'),
      findsOneWidget,
    );
    // The camera is let go, the plaintext shot is gone, and the vault is
    // still empty.
    expect(g.scanner.stops, greaterThanOrEqualTo(1));
    expect(g.scanner.discarded, 1);
    expect(await entries(), isEmpty);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('What is this?'), findsOneWidget);
    expect(await entries(), isEmpty);
    // Never "Untitled": a paper without an obvious name waits for one.
    expect(tester.widget<FilledButton>(saveName).onPressed, isNull);
    await tester.enterText(
      find.widgetWithText(TextField, 'Name'),
      '  Rent agreement ',
    );
    await tester.pumpAndSettle();
    await tester.tap(saveName);
    await tester.pumpAndSettle();
    final saved = await entries();
    expect(saved, hasLength(1));
    expect(saved.single.type, EntryType.document);
    expect(saved.single.title, 'Rent agreement');
    // The new entry opens, says it is saved, and offers the next step:
    // whose it is.
    expect(find.byType(EntryDetailScreen), findsOneWidget);
    expect(find.text('Rent agreement'), findsOneWidget);
    expect(find.text('Saved in your vault.'), findsOneWidget);
    await tester.tap(find.widgetWithText(SnackBarAction, 'Add to a person'));
    await tester.pumpAndSettle();
    expect(find.text('Move to a folder'), findsOneWidget);
  });

  testWidgets('a name most people give is one tap: it saves — and offers '
      'that place in the form kit, without taking it', (tester) async {
    g.scanner.shots.add((400, 560));
    await openCamera(tester, type: 'Document');
    await tester.tap(find.bySemanticsLabel('Take picture'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, '10th marksheet'));
    await tester.pumpAndSettle();
    final saved = (await entries()).single;
    expect(saved.title, '10th marksheet');
    expect(FormKit.of([saved]).items, isEmpty);
    expect(find.text('Saved in your vault.'), findsOneWidget);
    await tester.tap(find.widgetWithText(SnackBarAction, 'Use in form kit'));
    await tester.pumpAndSettle();
    expect(find.text('In the form kit: 10th marksheet'), findsOneWidget);
    expect(FormKit.of(await entries())[KitSlot.marks10]?.id, saved.id);
  });

  testWidgets('going back from the name keeps the editor, and saves nothing', (
    tester,
  ) async {
    g.scanner.shots.add((400, 560));
    await openCamera(tester, type: 'Document');
    await tester.tap(find.bySemanticsLabel('Take picture'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('What is this?'), findsNothing);
    expect(find.text('New document'), findsOneWidget);
    expect(await entries(), isEmpty);
  });

  testWidgets('a photo is already named; somebody else\'s carries their name, '
      'and a second one its number', (tester) async {
    final asha = unwrap(await g.graph.folders.create(name: 'Asha Rao'));
    for (final _ in [1, 2]) {
      g.scanner.shots.add((300, 400));
    }
    await start(tester);
    await tester.tap(find.byTooltip('People'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Asha Rao'));
    await tester.pumpAndSettle();
    for (final (add, title) in [
      ('Scan now', 'Asha Passport photo'), // her folder is empty
      ('Add for Asha', 'Asha Passport photo 2'),
    ]) {
      await tester.tap(find.widgetWithText(FilledButton, add));
      await tester.pumpAndSettle();
      // The message about the first one is not in the way of the shutter.
      expect(find.byType(SnackBar), findsNothing);
      // The second time the camera is on the kind added last.
      if (find.text('Take a photo').evaluate().isEmpty) {
        await tester.tap(find.text('Photo'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Take a photo'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Take picture'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, title), findsOneWidget);
      await tester.tap(saveName);
      await tester.pumpAndSettle();
      expect(find.byType(EntryDetailScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    final saved = await entries();
    expect(
      {for (final e in saved) e.title},
      {'Asha Passport photo', 'Asha Passport photo 2'},
    );
    expect({for (final e in saved) e.folderId}, {asha.id});
  });

  group('what is inside the camera’s frame is what is kept', () {
    // Every frame lies in the picture's middle, in its form's shape.
    test('the shape a form wants, whole, with a margin', () {
      for (final (type, ratio) in [
        (EntryType.photo, 35 / 45),
        (EntryType.signature, 35 / 15),
        (EntryType.thumbprint, 35 / 15),
        (EntryType.id, 85.6 / 54),
      ]) {
        for (final aspect in [3 / 4, 9 / 16, 4 / 3]) {
          final at = ShotFrame.of(type)!.within(aspect);
          final reason = '$type in a picture of $aspect';
          expect(
            at.width * aspect / at.height,
            closeTo(ratio, 1e-9),
            reason: reason,
          );
          expect(at.left, greaterThan(0.05), reason: reason);
          expect(at.top, greaterThan(0.05), reason: reason);
          expect(at.left + at.right, closeTo(1, 1e-9), reason: reason);
          expect(at.top + at.bottom, closeTo(1, 1e-9), reason: reason);
        }
      }
      // A page is found by its corners instead.
      expect(ShotFrame.of(EntryType.document), isNull);
    });

    /// Shoots a 3000 × 4000 still under [frame] and saves it.
    Future<VaultEntry> shoot(
      WidgetTester tester, {
      String? frame,
      bool whole = false,
    }) async {
      g.scanner.shots.add((3000, 4000));
      await openCamera(tester);
      if (frame != null) {
        await tester.tap(find.widgetWithText(ChoiceChip, frame));
        await tester.pumpAndSettle();
      }
      if (whole) {
        await tester.tap(find.byTooltip('Frame'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.bySemanticsLabel('Take picture'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      await tester.tap(saveName);
      await tester.pumpAndSettle();
      return unwrap(await g.repo.findEntry((await entries()).single.id));
    }

    testWidgets('a photo: the passport shape', (tester) async {
      final entry = await shoot(tester);
      final kept = entry.liveAssets.single.currentVersion!.meta;
      expect(kept.width / kept.height, closeTo(35 / 45, 0.01));
      // 0.88 of the picture's width at most, and never a sliver of it.
      expect(kept.width, inInclusiveRange(2000, 2640));
    });

    testWidgets('…and Undo in the editor brings the whole picture back', (
      tester,
    ) async {
      g.scanner.shots.add((3000, 4000));
      await openCamera(tester);
      await tester.tap(find.bySemanticsLabel('Take picture'));
      await tester.pumpAndSettle();
      expect(find.text('Cropped'), findsOneWidget);
      await tester.tap(find.byTooltip('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Cropped'), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      await tester.tap(saveName);
      await tester.pumpAndSettle();
      final entry = unwrap(await g.repo.findEntry((await entries()).single.id));
      final kept = entry.liveAssets.single.currentVersion!.meta;
      expect((kept.width, kept.height), (3000, 4000));
    });

    testWidgets('a signature: a wide box', (tester) async {
      final entry = await shoot(tester, frame: 'Signature');
      expect(entry.type, EntryType.signature);
      expect(entry.title, 'Signature');
      final kept = entry.liveAssets.single.currentVersion!.meta;
      expect(kept.width / kept.height, closeTo(35 / 15, 0.02));
    });

    testWidgets('the frame off: the whole picture', (tester) async {
      final entry = await shoot(tester, whole: true);
      final kept = entry.liveAssets.single.currentVersion!.meta;
      expect((kept.width, kept.height), (3000, 4000));
    });
  });

  testWidgets('on a small phone the name and Save stay in sight under all '
      'the ideas, also over the keyboard', (tester) async {
    g.scanner.shots.add((400, 560));
    await openCamera(tester, type: 'Document');
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Take picture'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final field = find.widgetWithText(TextField, 'Name');
    expect(field.hitTestable(), findsOneWidget);
    expect(saveName.hitTestable(), findsOneWidget);
    // The last idea is one swipe away.
    final last = find.widgetWithText(ActionChip, 'Resume');
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    expect(last.hitTestable(), findsOneWidget);

    await tester.showKeyboard(field);
    tester.view.viewInsets = const FakeViewPadding(bottom: 560);
    await tester.pumpAndSettle();
    await tester.enterText(field, 'Rent agreement');
    await tester.pumpAndSettle();
    expect(field.hitTestable(), findsOneWidget);
    await tester.tap(saveName.hitTestable());
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect((await entries()).single.title, 'Rent agreement');
  });

  testWidgets('a page held still takes itself, and its outline straightens '
      'the shot', (tester) async {
    g.scanner.shots.add((400, 560));
    await openCamera(tester, type: 'Document');

    // Found but moving: the ring waits.
    g.scanner.cornerEvents.add(const ScanFrame(page));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Page found. Hold steady.'), findsOneWidget);
    expect(g.scanner.shots, hasLength(1));

    // Steady: the ring fills and the shot is taken — no tap.
    g.scanner.cornerEvents.add(const ScanFrame(page, steady: true));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Hold still, taking the photo…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(g.scanner.shots, isEmpty);
    expect(find.text('New document'), findsOneWidget);
    // No native detector here: the outline the scanner held is what
    // straightens the page. Its looks are up already, each on the page
    // itself; closed, the edits so far can be read.
    expect(find.byType(LookStrip), findsOneWidget);
    expect(find.text('Magic color'), findsOneWidget);
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(find.byType(LookStrip), findsNothing);
    expect(find.text('Straightened'), findsOneWidget);
  });

  testWidgets('a page that moves, or Auto turned off, waits for the '
      'shutter', (tester) async {
    g.scanner.shots.add((400, 560));
    await openCamera(tester, type: 'Document');
    g.scanner.cornerEvents.add(const ScanFrame(page, steady: true));
    await tester.pump(const Duration(milliseconds: 500));
    // It moved before the ring was full: the ring drains.
    g.scanner.cornerEvents.add(const ScanFrame(page));
    await tester.pump(const Duration(seconds: 2));
    expect(g.scanner.shots, hasLength(1));

    await tester.tap(find.byTooltip('Auto capture'));
    await tester.pump();
    g.scanner.cornerEvents.add(const ScanFrame(page, steady: true));
    await tester.pump(const Duration(seconds: 2));
    expect(g.scanner.shots, hasLength(1));
    expect(find.text('Scan a document'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Take picture'));
    await tester.pumpAndSettle();
    expect(find.text('New document'), findsOneWidget);
  });

  testWidgets('the camera says what it is about to take, large, and how to '
      'change it; then the picture is free', (tester) async {
    await start(tester);
    await tester.tap(find.bySemanticsLabel('Add'));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // Twice: over the picture, and above it, where it stays.
    expect(find.text('Scan a document'), findsNWidgets(2));
    expect(find.text('Something else? Choose above.'), findsOneWidget);
    // A page that is there already waits until that is read.
    g.scanner.shots.add((400, 560));
    g.scanner.cornerEvents.add(const ScanFrame(page, steady: true));
    await tester.pump(const Duration(milliseconds: 1200));
    expect(g.scanner.shots, hasLength(1));

    // Another kind says itself, and no longer how to choose it.
    await tester.tap(find.text('ID'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Scan an ID'), findsNWidgets(2));
    expect(find.text('Front first, then the back.'), findsOneWidget);
    expect(find.text('Something else? Choose above.'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Scan an ID'), findsOneWidget);
    expect(find.text('Front first, then the back.'), findsNothing);
    expect(g.scanner.shots, hasLength(1));

    // Read already: a tap sends it away at once.
    await tester.tap(find.text('Photo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Take a photo'), findsNWidgets(2));
    await tester.tap(find.text('Take a photo').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Take a photo'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('edges are looked for on pages and cards only', (tester) async {
    await openCamera(tester, type: 'Document');
    expect(g.scanner.tracing, isTrue);
    await tester.tap(find.text('Photo'));
    await tester.pumpAndSettle();
    expect(g.scanner.tracing, isFalse);
    // A frame from before the switch changes nothing.
    g.scanner.cornerEvents.add(const ScanFrame(page, steady: true));
    await tester.pumpAndSettle();
    expect(
      find.text('Fit the face inside the frame, then tap the shutter.'),
      findsOneWidget,
    );
    await tester.tap(find.text('ID'));
    await tester.pumpAndSettle();
    expect(g.scanner.tracing, isTrue);
  });

  group('a card has two sides', () {
    // 7 wide and 3.4 high in an upright 3 : 4 picture: nearly a card.
    const card = [0.15, 0.33, 0.85, 0.33, 0.85, 0.67, 0.15, 0.67];

    testWidgets('the back follows the front, each takes itself, and both '
        'are straightened', (tester) async {
      g.scanner.shots.addAll([(1200, 1600), (1200, 1600)]);
      await openCamera(tester, type: 'ID');
      g.scanner.cornerEvents.add(const ScanFrame(card, steady: true));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Hold still, taking the photo…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(g.scanner.shots, hasLength(1));
      expect(find.text('Now the back'), findsOneWidget);
      expect(
        find.text('Turn the card over and fit it inside the frame.'),
        findsOneWidget,
      );
      // The front still lies there: it is not taken again.
      g.scanner.cornerEvents.add(const ScanFrame(card, steady: true));
      await tester.pump(const Duration(seconds: 2));
      expect(g.scanner.shots, hasLength(1));

      // Turned over, the card lies a little elsewhere.
      final back = [for (final v in card) v + 0.13];
      g.scanner.cornerEvents.add(ScanFrame(back, steady: true));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(g.scanner.shots, isEmpty);
      // Neither waited as a plain file.
      expect(g.scanner.discarded, 2);
      expect(find.text('New ID'), findsOneWidget);
      expect(find.text('Front'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ActionChip, 'Aadhaar'));
      await tester.pumpAndSettle();
      final entry = unwrap(await g.repo.findEntry((await entries()).single.id));
      expect(entry.type, EntryType.id);
      expect(
        [for (final side in entry.liveAssets) side.role],
        [AssetRole.idFront, AssetRole.idBack],
      );
      // A bank card's shape, exactly.
      for (final side in entry.liveAssets) {
        final kept = side.currentVersion!.meta;
        expect(kept.width / kept.height, closeTo(85.6 / 54, 0.01));
      }
    });

    testWidgets('or the front alone', (tester) async {
      g.scanner.shots.add((1200, 1600));
      await openCamera(tester, type: 'ID');
      await tester.tap(find.bySemanticsLabel('Take picture'));
      await tester.pumpAndSettle();
      expect(find.text('Now the back'), findsOneWidget);
      // One kind per item: the others wait.
      await tester.tap(find.text('Document'));
      await tester.pumpAndSettle();
      expect(find.text('Now the back'), findsOneWidget);
      await tester.tap(find.byTooltip('Front only'));
      await tester.pumpAndSettle();
      expect(find.text('New ID'), findsOneWidget);
      // No edges seen, neither live nor in the still: what was in the
      // camera's frame is what is kept.
      await tester.tap(find.text('Filter'));
      await tester.pumpAndSettle();
      expect(find.text('Cropped'), findsOneWidget);
    });

    testWidgets('leaving after the front asks first', (tester) async {
      g.scanner.shots.add((1200, 1600));
      await openCamera(tester, type: 'ID');
      await tester.tap(find.bySemanticsLabel('Take picture'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.text('Now the back'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeTab), findsOneWidget);
      expect(await entries(), isEmpty);
      expect(g.store.blobs, isEmpty);
    });
  });

  /// Two pages, each taken by itself; Done is next.
  Future<void> twoPages(WidgetTester tester) async {
    await openCamera(tester, type: 'Document');
    await tester.tap(find.byTooltip('Many pages'));
    await tester.pumpAndSettle();
    g.scanner.cornerEvents.add(const ScanFrame(page, steady: true));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('1 page taken. Point at the next one.'), findsOneWidget);
    // The page is taken away, and the next one put in the same place.
    g.scanner.cornerEvents.add(const ScanFrame(null));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 600)),
    );
    g.scanner.cornerEvents.add(const ScanFrame(page, steady: true));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('2 pages taken. Point at the next one.'), findsOneWidget);
  }

  testWidgets('a document of many pages: one after the other, then Done', (
    tester,
  ) async {
    g.scanner.shots.addAll([(400, 560), (400, 560), (400, 560)]);
    await twoPages(tester);
    expect(g.scanner.shots, hasLength(1));
    await tester.tap(find.byTooltip('Done'));
    await tester.pumpAndSettle();
    expect(find.text('New document'), findsOneWidget);
    expect(find.text('Page 1 of 2'), findsOneWidget);
    expect(g.scanner.discarded, 2);
  });

  testWidgets('saved before every page was straightened, all of them are '
      'straightened all the same', (tester) async {
    g.scanner.shots.addAll([(400, 560), (400, 560)]);
    await twoPages(tester);
    // A slow phone: nothing is drawn until the gate opens.
    final gate = Completer<List<int>>();
    g.images.picture = (_) => gate.future;
    await tester.tap(find.byTooltip('Done'));
    Future<void> pumps() async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await pumps();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await pumps();
    await tester.tap(find.widgetWithText(ActionChip, 'Resume'));
    await pumps();
    expect(await entries(), isEmpty);
    gate.complete(FakeImageProcessor.grey);
    await tester.pumpAndSettle();
    final entry = unwrap(await g.repo.findEntry((await entries()).single.id));
    expect(entry.liveAssets, hasLength(2));
    for (final sheet in entry.liveAssets) {
      // The outline is narrower than the picture around it.
      expect(sheet.currentVersion!.meta.width, lessThan(330));
    }
  });

  testWidgets('the phone locks while the outline is drawn: after the unlock '
      'the page is straightened', (tester) async {
    g.scanner.shots.add((400, 560));
    await openCamera(tester, type: 'Document');
    g.scanner.cornerEvents.add(const ScanFrame(page));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.bySemanticsLabel('Take picture'));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.text('Finding the page’s edges…').evaluate().isNotEmpty) {
        break;
      }
    }
    expect(find.text('Finding the page’s edges…'), findsOneWidget);
    g.keys.promptAnswer = false;
    g.phoneLocked.add(null);
    await tester.pumpAndSettle();
    expect(find.text('dokki is locked'), findsOneWidget);
    g.keys.promptAnswer = true;
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.byType(LookStrip), findsOneWidget);
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Straightened'), findsOneWidget);
  });

  testWidgets('closing a new entry\'s editor saves nothing and keeps nothing', (
    tester,
  ) async {
    g.scanner.shots.add((300, 400));
    await openCamera(tester);
    expect(find.text('Take a photo'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Take picture'));
    await tester.pumpAndSettle();
    expect(find.text('New photo'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeTab), findsOneWidget);
    expect(await entries(), isEmpty);
    // The sealed capture and the editor's scratch previews went too.
    expect(g.store.blobs, isEmpty);
  });

  testWidgets('a new photo cropped to the signature size is saved as a '
      'signature', (tester) async {
    g.scanner.shots.add((400, 300));
    await openCamera(tester);
    await tester.tap(find.bySemanticsLabel('Take picture'));
    await tester.pumpAndSettle();
    expect(find.text('New photo'), findsOneWidget);
    await tester.tap(find.text('Crop'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Free'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Signature 35 × 15 mm'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    expect(find.text('New signature'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Signature'), findsOneWidget);
    await tester.tap(saveName);
    await tester.pumpAndSettle();
    expect((await entries()).single.type, EntryType.signature);
  });

  testWidgets('without the camera permission the scanner says so and offers '
      'the gallery', (tester) async {
    g.scanner.startResult = const Err(ScannerProblem.permissionDenied);
    await openCamera(tester);
    expect(find.text('dokki needs the camera'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    // Both the problem's own button and the one beside the shutter.
    expect(find.text('Gallery'), findsOneWidget);
    expect(find.bySemanticsLabel('Take picture'), findsNothing);
  });

  testWidgets('refused again, Android asks no more: the way on is the phone\'s '
      'settings, and the camera starts on return', (tester) async {
    final working = g.scanner.startResult;
    g.scanner.startResult = const Err(ScannerProblem.permissionDenied);
    await openCamera(tester);
    expect(find.text('Open settings'), findsNothing);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsNothing);

    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    expect(g.settingsPages, [SystemSettingsPage.app]);

    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    // Allowed there.
    g.scanner.startResult = working;
    final starts = g.scanner.starts;
    [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
    expect(g.scanner.starts, starts + 1);
    expect(find.text('dokki needs the camera'), findsNothing);
    expect(find.bySemanticsLabel('Take picture'), findsOneWidget);
  });
}
