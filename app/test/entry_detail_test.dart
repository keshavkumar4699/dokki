/// An item's page (Edit, Share and Download at the thumb; History and the
/// rest above) and the editor behind Edit: edits and new pages land only
/// on Save, and pages are added with the + beside the page in view,
/// through dokki's camera.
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
    overrides: [
      appBootProvider.overrideWithValue(g.boot),
      openVaultProvider.overrideWith((ref) => g.graph),
    ],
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

  /// Crop → Rotate → Done: one quarter turn, one edit.
  Future<void> turn(WidgetTester tester) async {
    await tester.tap(find.text('Crop'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rotate'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
  }

  testWidgets('a photo offers Edit, Share and Download at the thumb, in '
      'that order; History and Export are above', (tester) async {
    await show(tester, await create(EntryType.photo));
    double left(String label) => tester.getTopLeft(find.text(label)).dx;
    expect(left('Edit'), lessThan(left('Share')));
    expect(left('Share'), lessThan(left('Download')));
    expect(tester.getCenter(find.text('Download')).dy, greaterThan(1400));
    for (final gone in ['Rotate', 'Enhance', 'Add page', 'Add back']) {
      expect(find.text(gone), findsNothing, reason: gone);
    }
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    expect(find.text('Export'), findsOneWidget);
    await tester.tapAt(const Offset(20, 1200));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('History'));
    await tester.pumpAndSettle();
    expect(find.text('Current'), findsOneWidget);
  });

  testWidgets('an ID with one side: the + for the other is in the editor', (
    tester,
  ) async {
    final id = await create(EntryType.id);
    await show(tester, id);
    expect(find.text('Add back'), findsNothing);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    // The front is the first side: its + sits on the right, for the back.
    expect(find.byTooltip('Add the back'), findsOneWidget);
    expect(find.byTooltip('Add the front'), findsNothing);

    g.scanner.shots.add((400, 250));
    await tester.tap(find.byTooltip('Add the back'));
    await tester.pumpAndSettle();
    expect(find.text('Scan an ID'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Take picture'));
    await tester.pumpAndSettle();
    expect(find.text('Back'), findsOneWidget);
    // Both sides are here: nothing left to add.
    expect(find.byTooltip('Add the back'), findsNothing);
    expect(find.byTooltip('Add the front'), findsNothing);
    // Not in the vault until Save.
    expect(unwrap(await g.repo.findEntry(id.id)).liveAssets, hasLength(1));

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final after = unwrap(await g.repo.findEntry(id.id)).liveAssets.toList();
    expect(
      [for (final a in after) a.role],
      [AssetRole.idFront, AssetRole.idBack],
    );
    // Cut to a card's shape, whatever the still's own proportions.
    final back = after.last.currentVersion!.meta;
    expect(back.width / back.height, closeTo(85.6 / 54, 0.01));
    expect(back.width, inInclusiveRange(300, 352));
    // The plaintext shot went once it was sealed.
    expect(g.scanner.discarded, 1);
  });

  testWidgets('a document: + after the first page, on both sides of the '
      'others', (tester) async {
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
    expect(find.text('Add page'), findsNothing);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    for (final (page, before) in [(1, false), (2, true), (3, true)]) {
      expect(find.text('Page $page of 3'), findsOneWidget);
      expect(
        find.byTooltip('Add a page before'),
        before ? findsOneWidget : findsNothing,
        reason: 'page $page',
      );
      expect(find.byTooltip('Add a page after'), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(-600, 0), 1500);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a page added after page 1 lands second, and only on Save', (
    tester,
  ) async {
    final doc = unwrap(
      await g.graph.createEntry.execute(
        CreateEntryCommand(
          type: EntryType.document,
          source: sourceOf(400, 300),
          extraPages: [sourceOf(400, 300)],
        ),
      ),
    );
    await show(tester, doc);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    g.scanner.shots.add((300, 500));
    await tester.tap(find.byTooltip('Add a page after'));
    await tester.pumpAndSettle();
    expect(find.text('Scan a document'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Take picture'));
    await tester.pumpAndSettle();
    // The editor moves to the new page.
    expect(find.text('Page 2 of 3'), findsOneWidget);
    expect(unwrap(await g.repo.findEntry(doc.id)).liveAssets, hasLength(2));

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('Saved. Earlier versions are kept in history.'),
      findsOneWidget,
    );
    final pages = unwrap(await g.repo.findEntry(doc.id)).liveAssets.toList();
    expect(
      [
        for (final p in pages)
          (p.currentVersion!.meta.width, p.currentVersion!.meta.height),
      ],
      [(400, 300), (300, 500), (400, 300)],
    );
  });

  testWidgets('a page added in the editor and closed unsaved never lands', (
    tester,
  ) async {
    final doc = await create(EntryType.document);
    await show(tester, doc);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    g.scanner.shots.add((300, 500));
    await tester.tap(find.byTooltip('Add a page after'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Take picture'));
    await tester.pumpAndSettle();
    expect(find.text('Page 2 of 2'), findsOneWidget);
    // A page added here can go again before Save.
    expect(find.text('Remove'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(unwrap(await g.repo.findEntry(doc.id)).liveAssets, hasLength(1));
    // The sealed capture and every scratch preview went with it.
    expect(g.store.blobs.length, 1);
  });

  testWidgets('Share is one tap: the item as it is, to the share sheet, '
      'and nothing in Downloads', (tester) async {
    final entry = await create(EntryType.photo);
    await show(tester, entry);
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(g.shared, hasLength(1));
    expect(g.savedToDownloads, isEmpty);
    final export = g.exportEngine.requests.single;
    expect(export.format, OutputFormat.jpeg);
  });

  testWidgets('Edit opens the editor; edits become one version only on '
      'Save', (tester) async {
    final entry = await create(EntryType.photo);
    await show(tester, entry);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    // Few, big tools: the frame (crop, rotate, straighten in one), the
    // looks, the sliders, and a photo's backdrop.
    for (final tool in ['Crop', 'Filter', 'Adjust', 'Backdrop']) {
      expect(find.text(tool), findsOneWidget, reason: tool);
    }
    expect(find.text('Rotate'), findsNothing);
    expect(find.text('Straighten'), findsNothing);
    expect(find.text('Brightness'), findsNothing);
    await tester.tap(find.text('Adjust'));
    await tester.pumpAndSettle();
    // Its sliders, one picked: the chip and the slider's own heading.
    expect(find.widgetWithText(ChoiceChip, 'Brightness'), findsOneWidget);
    expect(find.text('Reduce noise'), findsNothing);
    final save = find.widgetWithText(FilledButton, 'Save');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    await turn(tester);
    await turn(tester);
    expect(find.textContaining('2 edits pending'), findsOneWidget);
    // Still the one version: nothing is committed while editing.
    expect(
      unwrap(await g.repo.findEntry(entry.id)).liveAssets.single.versions,
      hasLength(1),
    );

    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(
      find.text('Saved. Earlier versions are kept in history.'),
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
    await turn(tester);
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
    // A tap applies it: one image, so nothing to ask.
    await tester.tap(find.text('Magic color'));
    await tester.pumpAndSettle();
    expect(find.text('Use this filter on every page?'), findsNothing);
    // One chip for the whole three-op recipe, and a count of one.
    expect(find.widgetWithText(Chip, 'Magic color'), findsOneWidget);
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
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

  /// The looks on offer, and which of them is on.
  Finder look(String name) => find.widgetWithText(ChoiceChip, name);
  bool isOn(WidgetTester tester, String name) =>
      tester.widget<ChoiceChip>(look(name)).selected;

  /// The recipe of the newest version of [entry]'s only picture.
  Future<List<ImageOp>> savedOps(WidgetTester tester, VaultEntry entry) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final asset = unwrap(await g.repo.findEntry(entry.id)).liveAssets.single;
    return asset.currentVersion!.recipe!.ops;
  }

  testWidgets('looks are tried one tap each: the panel stays open and the '
      'next look takes the last one\'s place', (tester) async {
    final entry = await create(EntryType.photo);
    await show(tester, entry);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(isOn(tester, 'Magic color'), isFalse);
    await tester.tap(look('Magic color'));
    await tester.pumpAndSettle();
    expect(isOn(tester, 'Magic color'), isTrue);
    await tester.tap(look('Lighten'));
    await tester.pumpAndSettle();
    expect(isOn(tester, 'Magic color'), isFalse);
    expect(isOn(tester, 'Lighten'), isTrue);
    expect(find.widgetWithText(Chip, 'Magic color'), findsNothing);
    // The one that is on stays the one edit it is.
    await tester.tap(look('Lighten'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Lighten'), findsOneWidget);

    // Undo takes the look off; it does not bring the one before back.
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(find.byType(Chip), findsNothing);
    expect(isOn(tester, 'Lighten'), isFalse);

    // A turn made in between stays where it was.
    await tester.tap(look('Lighten'));
    await tester.pumpAndSettle();
    await turn(tester);
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(isOn(tester, 'Lighten'), isTrue);
    await tester.tap(look('Grayscale'));
    await tester.pumpAndSettle();
    expect(await savedOps(tester, entry), const [
      RotateOp(1),
      FilterOp('grayscale'),
    ]);
  });

  testWidgets('a crop made in the square that Sharpen cuts keeps Sharpen '
      'under the next look', (tester) async {
    final entry = await create(EntryType.thumbprint);
    await show(tester, entry);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(look('Sharpen'));
    await tester.pumpAndSettle();
    await turn(tester);
    // Only turned: the frame does not depend on it, so it can go.
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(look('Lighten'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Sharpen'), findsNothing);

    await tester.tap(look('Sharpen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crop'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Form box 35 × 15'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(look('Grayscale'));
    await tester.pumpAndSettle();
    final ops = await savedOps(tester, entry);
    expect(ops, hasLength(4));
    expect(ops[0], const RotateOp(1));
    expect(ops[1], const FilterOp('thumb'));
    expect(ops[2], isA<CropOp>());
    expect(ops[3], const FilterOp('grayscale'));
  });

  testWidgets('on a document, picking a filter asks about every page; Save '
      'just saves', (tester) async {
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
    // A page's Crop is its corners, with Rotate beside them.
    await turn(tester);
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grayscale'));
    await tester.pumpAndSettle();
    expect(find.text('Use this filter on every page?'), findsOneWidget);
    await tester.tap(find.text('All 3 pages'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Grayscale · all pages'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Use this filter on every page?'), findsNothing);
    expect(
      find.text('Saved. Earlier versions are kept in history.'),
      findsOneWidget,
    );
    final pages = unwrap(await g.repo.findEntry(doc.id)).liveAssets.toList();
    // The turn was for page 1; the filter for every page.
    expect(pages.first.currentVersion!.recipe!.ops, const [
      RotateOp(1),
      FilterOp('grayscale'),
    ]);
    for (final page in pages.skip(1)) {
      expect(page.versions, hasLength(2), reason: page.id);
      expect(page.currentVersion!.recipe!.ops, const [FilterOp('grayscale')]);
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
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grayscale'));
    await tester.pumpAndSettle();
    expect(find.text('Use this filter on both sides?'), findsOneWidget);
    await tester.tap(find.text('This side only'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('Saved. Earlier versions are kept in history.'),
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

  testWidgets('a slider is one edit that moving it again replaces; Undo '
      'puts it back', (tester) async {
    final entry = await create(EntryType.photo);
    await show(tester, entry);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    // The sliders sit together under Adjust; one tap picks one.
    await tester.tap(find.text('Adjust'));
    await tester.pumpAndSettle();
    // Eight sliders: the row scrolls sideways to the later ones.
    await tester.ensureVisible(find.text('Shadows'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shadows'));
    await tester.pumpAndSettle();
    Slider slider() => tester.widget<Slider>(find.byType(Slider));
    expect(slider().value, 0);
    slider().onChangeEnd!(40);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Shadows +40'), findsOneWidget);
    slider().onChangeEnd!(-25);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Shadows +40'), findsNothing);
    expect(find.widgetWithText(Chip, 'Shadows −25'), findsOneWidget);
    expect(find.byType(Chip), findsOneWidget);
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(find.byType(Chip), findsNothing);
    expect(slider().value, 0);

    slider().onChangeEnd!(30);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final asset = unwrap(await g.repo.findEntry(entry.id)).liveAssets.single;
    expect(asset.currentVersion!.recipe!.ops, const [AdjustOp(shadows: 0.3)]);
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
    // The photo's own sizes are the shapes on offer, with a signature's
    // and a thumb impression's right after its passport size.
    String label(Widget chip) => ((chip as ChoiceChip).label as Text).data!;
    final shapes = tester
        .widgetList(find.byType(ChoiceChip))
        .map(label)
        .toList();
    expect(shapes.take(4), [
      'Free',
      'Passport 35 × 45',
      'Signature 35 × 15 mm',
      'Thumbprint 35 × 15 mm',
    ]);
    await tester.tap(find.text('Passport 35 × 45'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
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
    // Every colour is in sight, and one tap paints it.
    final colours = ['Light blue', 'White', 'Off-white', 'Grey', 'Red'];
    for (final colour in colours) {
      expect(find.text(colour).hitTestable(), findsOneWidget, reason: colour);
    }
    // What it does is said until it has been done; then the photo gets
    // the room.
    expect(find.textContaining('Finds the person'), findsOneWidget);
    final spot = tester.getCenter(find.text('White'));
    await tester.tap(find.text('White'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Backdrop: White'), findsOneWidget);
    expect(find.textContaining('Finds the person'), findsNothing);
    // The colours stay under the finger.
    expect(tester.getCenter(find.text('White')), spot);
    // Another colour takes its place, whatever was done since: the person
    // is not cut out twice.
    await turn(tester);
    await tester.tap(find.text('Backdrop'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light blue'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Backdrop: Light blue'), findsOneWidget);
    expect(find.widgetWithText(Chip, 'Backdrop: White'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final asset = unwrap(await g.repo.findEntry(entry.id)).liveAssets.single;
    final ops = asset.currentVersion!.recipe!.ops;
    expect(ops, hasLength(2));
    expect(ops.first, const RotateOp(1));
    final op = ops.last as BackgroundOp;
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

  testWidgets('the history says what each export was for; a kept file can '
      'leave again', (tester) async {
    final entry = await create(EntryType.photo);
    for (final limit in [null, 50 * 1024]) {
      final kept = limit != null;
      unwrap(
        await g.repo.recordExport(
          ExportRecord(
            id: 'x$limit',
            entryId: entry.id,
            request: ExportRequest(
              source: CurrentOfEntrySource(entry.id),
              format: OutputFormat.jpeg,
              quality: QualitySpec(maxBytes: limit),
            ),
            format: 'JPEG',
            status: 'SUCCESS',
            createdAt: DateTime.utc(2026, 12, 22),
            originDevice: 'this phone',
            maxBytes: limit,
            actualBytes: 48 * 1024,
            outWidth: 413,
            outHeight: 531,
            artifactBlobId: kept ? 'kept' : null,
            artifactBlob: kept
                ? const BlobRef(
                    id: 'kept',
                    storageClass: StorageClass.exportArtifact,
                    relPath: 'blobs/kept',
                    keyEpoch: 1,
                    wrappedDek: [1],
                    plaintextSize: 1,
                    ciphertextSize: 65,
                    ciphertextSha256: 'c',
                    plaintextSha256: 'p',
                  )
                : null,
            retainArtifact: kept,
          ),
        ),
      );
    }
    await show(tester, entry);
    // A form's limit is not "Full quality".
    expect(find.textContaining('Up to 50 KB'), findsOneWidget);
    expect(find.textContaining('Full quality'), findsOneWidget);
    // JPG, as in the file's name.
    expect(find.textContaining('JPG'), findsNWidgets(2));
    expect(find.textContaining('JPEG'), findsNothing);
    // The words have the whole width; what can be done with the kept file
    // stands under them.
    expect(find.byTooltip('Export again'), findsNWidgets(2));
    expect(find.byTooltip('Save to Downloads'), findsOneWidget);
    expect(
      tester.getRect(find.byTooltip('Save to Downloads')).top,
      greaterThanOrEqualTo(
        tester.getRect(find.textContaining('Up to 50 KB')).bottom,
      ),
    );
  });

  testWidgets('Export opens the sheet on its one-tap choices', (tester) async {
    await show(tester, await create(EntryType.photo));
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export'));
    await tester.pumpAndSettle();
    expect(find.text('Passport size, most forms'), findsWidgets);
    expect(find.text('A4 PDF'), findsOneWidget);
    // The full form waits under "More options".
    expect(find.text('Size range'), findsNothing);
    await tester.tap(find.text('More options'));
    await tester.pumpAndSettle();
    expect(find.text('A4 PDF (print-ready)'), findsOneWidget);
    expect(find.text('Size range'), findsOneWidget);
  });
}
