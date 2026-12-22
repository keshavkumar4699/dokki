/// Adding with the camera: Add opens dokki's scanner at once (Photo, ID
/// or Document one tap apart on its strip), the shot goes straight into
/// the editor, and the entry exists only once Save is tapped there —
/// closing instead leaves nothing behind.
library;

import 'package:dokki/bootstrap/scanner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app;
import 'support/test_graph.dart';

void main() {
  late TestGraph g;

  setUp(() => g = TestGraph(unlocked: true));

  Future<List<VaultEntrySummary>> entries() async =>
      (await g.graph.queries.watchEntries().first).okOrNull!;

  /// Taps Add (the camera opens on a document, the kind added last on a
  /// new phone), then [type] on the camera's strip.
  Future<void> openCamera(WidgetTester tester, {String type = 'Photo'}) async {
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Add'));
    await tester.pumpAndSettle();
    if (type != 'Document') {
      await tester.tap(find.text(type));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('a document goes scanner → editor, and is saved only on Save', (
    tester,
  ) async {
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
    final saved = await entries();
    expect(saved, hasLength(1));
    expect(saved.single.type, EntryType.document);
    expect(saved.single.title, 'Untitled document');
    // The new entry opens, says it is saved, and offers the next step:
    // it is in no one's folder, so filing it under a person.
    expect(find.text('Untitled document'), findsOneWidget);
    expect(find.text('Saved in your vault.'), findsOneWidget);
    await tester.tap(find.widgetWithText(SnackBarAction, 'Add to a person'));
    await tester.pumpAndSettle();
    expect(find.text('Add person'), findsWidgets);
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
    expect(find.text('Your vault is empty'), findsOneWidget);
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
    await tester.tap(find.text('Signature 35 × 15 mm'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    expect(find.text('New signature'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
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
