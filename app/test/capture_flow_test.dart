/// Adding with the camera: Add opens dokki's scanner at once (Photo, ID
/// or Document one tap apart on its strip), the shot goes straight into
/// the editor, Save asks what it is — that is also the name its files
/// leave under — and the entry exists only once it has that name. Closing
/// instead leaves nothing behind.
library;

import 'package:dokki/bootstrap/scanner.dart';
import 'package:dokki/features/entry_detail/entry_detail_screen.dart';
import 'package:dokki/features/home/home_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app;
import 'support/fakes.dart';
import 'support/test_graph.dart';

void main() {
  late TestGraph g;

  setUp(() => g = TestGraph(unlocked: true));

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
  /// new phone), then [type] on the camera's strip.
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
    // the first thing the form kit still misses.
    expect(find.byType(EntryDetailScreen), findsOneWidget);
    expect(find.text('Rent agreement'), findsOneWidget);
    expect(find.text('Saved in your vault. 0 of 7 ready.'), findsOneWidget);
    await tester.tap(find.widgetWithText(SnackBarAction, 'Add Photo'));
    await tester.pumpAndSettle();
    expect(find.text('Take a photo'), findsOneWidget);
  });

  testWidgets('a name most people give is one tap: it saves, and fills that '
      'place in the form kit', (tester) async {
    g.scanner.shots.add((400, 560));
    await openCamera(tester, type: 'Document');
    await tester.tap(find.bySemanticsLabel('Take picture'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, '10th marksheet'));
    await tester.pumpAndSettle();
    expect((await entries()).single.title, '10th marksheet');
    expect(find.text('Saved in your vault. 1 of 7 ready.'), findsOneWidget);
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

  const page = [0.12, 0.1, 0.88, 0.12, 0.9, 0.9, 0.1, 0.88];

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
    // straightens the page.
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
    expect(find.text('Gallery'), findsNWidgets(2));
  });
}
