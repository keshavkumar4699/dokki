/// The entry screen's action row: Edit, History, Export, then what the
/// type adds (an ID's "Add back", which asks camera or gallery). An edit
/// picked in the sheet runs through the real use case.
library;

import 'package:dokki/bootstrap/providers.dart';
import 'package:dokki/features/entry_detail/entry_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';
import 'support/test_graph.dart';

void main() {
  late TestGraph g;

  Widget host(EntryId id) => ProviderScope(
    overrides: [openVaultProvider.overrideWith((ref) => g.graph)],
    child: MaterialApp(home: EntryDetailScreen(entryId: id)),
  );

  setUp(() {
    g = TestGraph(unlocked: true);
  });

  Future<VaultEntry> create(EntryType type) async => unwrap(
    await g.graph.createEntry.execute(
      CreateEntryCommand(type: type, source: sourceOf(400, 300)),
    ),
  );

  Future<void> show(WidgetTester tester, VaultEntry entry) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(host(entry.id));
    await tester.pumpAndSettle();
  }

  testWidgets('a photo offers Edit, History and Export, in that order', (
    tester,
  ) async {
    await show(tester, await create(EntryType.photo));
    double left(String label) => tester.getTopLeft(find.text(label)).dx;
    expect(left('Edit'), lessThan(left('History')));
    expect(left('History'), lessThan(left('Export')));
    for (final gone in ['Rotate', 'Enhance', 'Add page', 'Add back']) {
      expect(find.text(gone), findsNothing, reason: gone);
    }
  });

  testWidgets('an ID keeps "Add back", which asks camera or gallery', (
    tester,
  ) async {
    await show(tester, await create(EntryType.id));
    expect(find.text('Add back'), findsOneWidget);
    await tester.tap(find.text('Add back'));
    await tester.pumpAndSettle();
    expect(find.text('Add the back'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
  });

  testWidgets('a document keeps "Add page", which asks camera or gallery', (
    tester,
  ) async {
    await show(tester, await create(EntryType.document));
    expect(find.text('Add page'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    await tester.tap(find.text('Add page'));
    await tester.pumpAndSettle();
    expect(find.text('Add pages'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
  });

  testWidgets('Edit opens the editor; edits become one version only on '
      'Save', (tester) async {
    final entry = await create(EntryType.photo);
    await show(tester, entry);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Rotate'), findsOneWidget);
    expect(find.text('Reduce noise'), findsOneWidget);
    expect(find.text('Straighten'), findsNothing); // no CV in tests
    final save = find.widgetWithText(FilledButton, 'Save');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    await tester.tap(find.text('Rotate'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rotate'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 edits pending'), findsOneWidget);
    // Still the one version: nothing is committed while editing.
    expect(
      unwrap(await g.repo.findEntry(entry.id)).liveAssets.single.versions,
      hasLength(1),
    );

    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(
      find.text('Saved. The previous version is kept in history.'),
      findsOneWidget,
    );
    final after = unwrap(await g.repo.findEntry(entry.id));
    final asset = after.liveAssets.single;
    expect(asset.versions, hasLength(2));
    expect(asset.currentVersion!.recipe!.ops, const [RotateOp(1), RotateOp(1)]);
  });

  testWidgets('closing the editor without saving keeps the version as it '
      'was', (tester) async {
    final entry = await create(EntryType.photo);
    await show(tester, entry);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rotate'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Discard the edits?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsOneWidget); // back on the entry
    expect(
      unwrap(await g.repo.findEntry(entry.id)).liveAssets.single.versions,
      hasLength(1),
    );
    // The scratch previews are gone with the session.
    expect(g.store.blobs.length, 1);
  });

  testWidgets('a filter is one undoable edit; Undo takes it back', (
    tester,
  ) async {
    final entry = await create(EntryType.photo);
    await show(tester, entry);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    final apply = find.widgetWithText(FilledButton, 'Apply filter');
    expect(tester.widget<FilledButton>(apply).onPressed, isNull);
    await tester.tap(find.text('Magic color'));
    await tester.pumpAndSettle();
    expect(
      find.text('Brighter, punchier colours and sharper text.'),
      findsOneWidget,
    );
    await tester.tap(apply);
    await tester.pumpAndSettle();
    // One chip for the whole three-op recipe, and a count of one.
    expect(find.widgetWithText(Chip, 'Magic color'), findsOneWidget);
    expect(find.textContaining('1 edit pending'), findsOneWidget);
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Magic color'), findsNothing);
    expect(
      find.textContaining('Nothing changes until you save'),
      findsOneWidget,
    );
    final save = find.widgetWithText(FilledButton, 'Save');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
  });

  testWidgets('on a document, Save offers the same edits to every page', (
    tester,
  ) async {
    final doc = unwrap(
      await g.graph.createEntry.execute(
        CreateEntryCommand(
          type: EntryType.document,
          source: sourceOf(400, 300),
          extraPages: [sourceOf(400, 300), sourceOf(400, 300)],
        ),
      ),
    );
    await show(tester, doc);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Page 1 of 3'), findsOneWidget);
    await tester.tap(find.text('Rotate'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Apply to all pages?'), findsOneWidget);
    await tester.tap(find.text('All 3 pages'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Saved to all 3 pages. The previous versions are kept in history.',
      ),
      findsOneWidget,
    );
    final after = unwrap(await g.repo.findEntry(doc.id));
    for (final page in after.liveAssets) {
      expect(page.versions, hasLength(2), reason: page.id);
      expect(page.currentVersion!.recipe!.ops, const [RotateOp(1)]);
    }
  });

  testWidgets('on an ID, "This side only" leaves the other side alone', (
    tester,
  ) async {
    final id = await create(EntryType.id);
    unwrap(
      await g.graph.addAsset.execute(
        id.id,
        role: AssetRole.idBack,
        source: sourceOf(400, 250),
      ),
    );
    await show(tester, unwrap(await g.repo.findEntry(id.id)));
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Front'), findsOneWidget);
    await tester.tap(find.text('Rotate'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Apply to both sides?'), findsOneWidget);
    await tester.tap(find.text('This side only'));
    await tester.pumpAndSettle();
    expect(
      find.text('Saved. The previous version is kept in history.'),
      findsOneWidget,
    );
    final after = unwrap(await g.repo.findEntry(id.id));
    final front = after.liveAssets.firstWhere(
      (a) => a.role == AssetRole.idFront,
    );
    final back = after.liveAssets.firstWhere((a) => a.role == AssetRole.idBack);
    expect(front.versions, hasLength(2));
    expect(back.versions, hasLength(1));
  });

  testWidgets('Crop is a tool; a shape crops to it as one edit', (
    tester,
  ) async {
    final entry = await create(EntryType.photo);
    await show(tester, entry);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crop'));
    await tester.pumpAndSettle();
    // The photo's own sizes are the shapes on offer.
    expect(find.text('Passport 35 × 45'), findsOneWidget);
    expect(find.text('Stamp 20 × 25'), findsOneWidget);
    await tester.tap(find.text('Passport 35 × 45'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Crop'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Cropped'), findsOneWidget);
    expect(find.textContaining('1 edit pending'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final asset = unwrap(await g.repo.findEntry(entry.id)).liveAssets.single;
    expect(asset.versions, hasLength(2));
    final op = asset.currentVersion!.recipe!.ops.single as CropOp;
    // A 400 × 300 photo cropped to 35:45 keeps its full height.
    expect(op.rect.top, 0);
    expect(op.rect.bottom, 1);
    expect(
      op.rect.width * (400 / 300) / op.rect.height,
      closeTo(35 / 45, 0.01),
    );
  });

  testWidgets('a photo can swap its backdrop; other types cannot', (
    tester,
  ) async {
    final entry = await create(EntryType.photo);
    await show(tester, entry);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Backdrop'));
    await tester.pumpAndSettle();
    // Light blue is what most forms ask for, so it leads.
    expect(find.text('Light blue'), findsOneWidget);
    expect(find.text('White'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Replace background'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Backdrop: Light blue'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final asset = unwrap(await g.repo.findEntry(entry.id)).liveAssets.single;
    final op = asset.currentVersion!.recipe!.ops.single as BackgroundOp;
    expect(op.spec.color, 0xFFADD8E6);
    // The matte, not the border flood fill: it is the only one that
    // survives a busy background.
    expect(op.spec.method, BackgroundMethod.segment);
    // A model is not arithmetic, so the version it makes can never be
    // replayed — which is exactly why retention must keep it.
    expect(op.deterministic, isFalse);
    expect(asset.currentVersion!.recipe!.isDeterministic, isFalse);
  });

  testWidgets('a document has no backdrop tool', (tester) async {
    await show(tester, await create(EntryType.document));
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Backdrop'), findsNothing);
    expect(find.text('Filter'), findsOneWidget);
  });

  testWidgets('Export opens the sheet', (tester) async {
    await show(tester, await create(EntryType.photo));
    await tester.tap(find.text('Export'));
    await tester.pumpAndSettle();
    expect(find.text('A4 PDF (print-ready)'), findsOneWidget);
    expect(find.text('Size range'), findsOneWidget);
  });
}
