/// An item's page (Edit, Share and Download at the thumb; History and the
/// rest above) and the editor behind Edit: edits and new pages land only
/// on Save, and pages are added with the + beside the page in view,
/// through dokki's camera.
library;

import 'dart:math' as math;

import 'package:dokki/bootstrap/providers.dart';
import 'package:dokki/bootstrap/scanner.dart';
import 'package:dokki/features/entry_detail/backdrop_panel.dart';
import 'package:dokki/features/entry_detail/brush_screen.dart';
import 'package:dokki/features/entry_detail/entry_detail_screen.dart';
import 'package:dokki/features/entry_detail/look_strip.dart';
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

  /// Lets the engine decode the brush's pictures, which takes real time.
  Future<void> decoded(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// The looks on offer, and which of them is on.
  Finder look(String name) => find.widgetWithText(LookTile, name);
  bool isOn(WidgetTester tester, String name) =>
      tester.widget<LookTile>(look(name)).selected;

  /// Scrolls the strip until [name] is in it.
  Future<void> reach(WidgetTester tester, String name) async {
    final strip = tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(LookStrip),
            matching: find.byType(Scrollable),
          ),
        )
        .position;
    for (var at = 0.0; at <= strip.maxScrollExtent + 150; at += 150) {
      strip.jumpTo(math.min(at, strip.maxScrollExtent));
      await tester.pumpAndSettle();
      if (look(name).hitTestable().evaluate().isNotEmpty) {
        return;
      }
    }
  }

  Future<void> tapLook(WidgetTester tester, String name) async {
    await reach(tester, name);
    await tester.tap(look(name));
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
    // A tap applies it.
    await tapLook(tester, 'Vivid');
    // The ring says it while the looks are up; then one chip does, and a
    // count of one.
    expect(find.byType(Chip), findsNothing);
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Vivid'), findsOneWidget);
    expect(find.textContaining('1 edit pending'), findsOneWidget);
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Vivid'), findsNothing);
    expect(
      find.textContaining('Nothing changes until you save'),
      findsOneWidget,
    );
    final save = find.widgetWithText(FilledButton, 'Save');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
  });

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
    expect(isOn(tester, 'Original'), isTrue);
    await tapLook(tester, 'Vivid');
    expect(isOn(tester, 'Original'), isFalse);
    expect(isOn(tester, 'Vivid'), isTrue);
    await tapLook(tester, 'Warm');
    expect(isOn(tester, 'Vivid'), isFalse);
    expect(isOn(tester, 'Warm'), isTrue);
    // The one that is on stays the one edit it is.
    await tapLook(tester, 'Warm');

    // Undo goes back one step at a time, through the looks tried.
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(isOn(tester, 'Warm'), isFalse);
    expect(isOn(tester, 'Vivid'), isTrue);
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(isOn(tester, 'Original'), isTrue);

    // Original is one of the looks: a tap, and no search for Undo.
    await tapLook(tester, 'Bright');
    await tapLook(tester, 'Original');
    expect(isOn(tester, 'Bright'), isFalse);
    expect(find.textContaining('edit pending'), findsNothing);

    // A turn made in between stays where it was.
    await tapLook(tester, 'Warm');
    await turn(tester);
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(isOn(tester, 'Warm'), isTrue);
    await tapLook(tester, 'Black & white');
    expect(await savedOps(tester, entry), const [
      RotateOp(1),
      FilterOp('grayscale'),
    ]);
  });

  /// What the tiles were made of: the small pictures, not the full one.
  List<String> madeOf() => [
    for (final (i, ops) in g.images.applied.indexed)
      if (g.images.decodes[i] != null)
        ops.map((op) => op is FilterOp ? op.id : op.opType).join('+'),
  ];

  testWidgets('every look is shown on the page itself before it is chosen; '
      'another crop shows them all anew', (tester) async {
    final entry = await create(EntryType.document);
    await show(tester, entry);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(madeOf(), isEmpty);
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    final all = [
      '',
      'page.magic+sharpen',
      'page.clear',
      'brightness+contrast',
      'page.grey',
      'page.bw',
      'page.bold',
      'page.eco',
    ];
    expect(madeOf(), all);
    for (final name in ['Original', 'Magic color', 'No shadow', 'Ink saver']) {
      await reach(tester, name);
      expect(look(name), findsOneWidget, reason: name);
    }
    // Choosing makes the one full picture; the tiles are good as they are.
    final blobs = g.store.blobs.length;
    await tapLook(tester, 'No shadow');
    await tapLook(tester, 'Magic color');
    expect(madeOf(), all);
    expect(
      g.store.blobs.length,
      blobs + 1,
      reason: 'only the picture that shows stays behind',
    );

    await turn(tester);
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(madeOf().skip(all.length), [
      'rotate',
      'rotate+page.magic+sharpen',
      'rotate+page.clear',
      'rotate+brightness+contrast',
      'rotate+page.grey',
      'rotate+page.bw',
      'rotate+page.bold',
      'rotate+page.eco',
    ]);
  });

  testWidgets('Before shows the picture as it was while it is held, and for '
      'a moment after a tap', (tester) async {
    g.images.picture = (_) async => FakeImageProcessor.grey;
    await show(tester, await create(EntryType.photo));
    await tester.tap(find.text('Edit'));
    await decoded(tester);
    // Nothing was done yet: there is nothing to compare.
    expect(find.text('Before'), findsNothing);
    await turn(tester);
    await decoded(tester);
    expect(find.text('Before'), findsNothing);

    await tester.tap(find.text('Filter'));
    await decoded(tester);
    await tester.tap(look('Vivid'));
    await decoded(tester);
    final was = find.byKey(const ValueKey('before'));
    expect(was, findsNothing);
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Before')),
    );
    await decoded(tester);
    expect(was, findsOneWidget);
    // In the same place, turned as the picture is.
    expect(g.images.applied, contains(equals(const [RotateOp(1)])));
    await tester.pump(const Duration(seconds: 3));
    expect(was, findsOneWidget);
    await finger.up(timeStamp: const Duration(seconds: 3));
    await tester.pump();
    expect(was, findsNothing);

    await tester.tap(find.text('Before'));
    await tester.pump();
    expect(was, findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(was, findsNothing);

    // A finger that stays on the picture itself does the same.
    final held = await tester.startGesture(
      tester.getCenter(find.byType(PageView)),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(was, findsOneWidget);
    await held.up();
    await tester.pump();
    expect(was, findsNothing);

    // Undone, there is nothing to compare again.
    await tester.tap(find.byTooltip('Undo'));
    await decoded(tester);
    expect(find.text('Before'), findsNothing);
  });

  testWidgets('a crop made in the square that Sharpen cuts keeps Sharpen '
      'under the next look', (tester) async {
    final entry = await create(EntryType.thumbprint);
    await show(tester, entry);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tapLook(tester, 'Sharpen');
    await turn(tester);
    // Only turned: the frame does not depend on it, so it can go.
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tapLook(tester, 'Lighten');
    expect(isOn(tester, 'Sharpen'), isFalse);
    expect(
      g.images.applied,
      contains(equals([const RotateOp(1), ...DocumentFilter.lighten.ops])),
    );

    await tapLook(tester, 'Sharpen');
    await tester.tap(find.text('Crop'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Form box 35 × 15'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tapLook(tester, 'Grayscale');
    final ops = await savedOps(tester, entry);
    expect(ops, hasLength(4));
    expect(ops[0], const RotateOp(1));
    expect(ops[1], const FilterOp('thumb'));
    expect(ops[2], isA<CropOp>());
    expect(ops[3], const FilterOp('page.grey'));
  });

  testWidgets('a look goes on the page in view, and one button gives it to '
      'every page', (tester) async {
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
    // All as photographed: nothing to spread.
    expect(find.text('Use on all 3 pages'), findsNothing);
    await tapLook(tester, 'Grayscale');
    await tester.tap(find.text('Use on all 3 pages'));
    await tester.pumpAndSettle();
    expect(find.text('Use on all 3 pages'), findsNothing);
    expect(find.text('On all 3 pages'), findsOneWidget);

    // The looks stay up for the next page, which can have one of its own.
    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Page 2 of 3'), findsOneWidget);
    expect(isOn(tester, 'Grayscale'), isTrue);
    await tapLook(tester, 'Ink saver');
    expect(find.text('Use on all 3 pages'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('Saved. Earlier versions are kept in history.'),
      findsOneWidget,
    );
    final pages = unwrap(await g.repo.findEntry(doc.id)).liveAssets.toList();
    // The turn was for page 1; the look for every page but the second.
    expect(
      [for (final page in pages) page.currentVersion!.recipe!.ops],
      const [
        [RotateOp(1), FilterOp('page.grey')],
        [FilterOp('page.eco')],
        [FilterOp('page.grey')],
      ],
    );
  });

  testWidgets('a page added to pages of one look gets it, too', (tester) async {
    await show(tester, await create(EntryType.document));
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tapLook(tester, 'Magic color');
    g.scanner.shots.add((400, 300));
    await tester.tap(find.byTooltip('Add a page after'));
    await tester.pumpAndSettle();
    g.scanner.cornerEvents.add(
      const ScanFrame([0.12, 0.1, 0.88, 0.12, 0.9, 0.9, 0.1, 0.88]),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.bySemanticsLabel('Take picture'));
    await tester.pumpAndSettle();
    expect(find.text('Page 2 of 2'), findsOneWidget);
    // Straightened, it opens on its looks, with that one on.
    expect(isOn(tester, 'Magic color'), isTrue);
    expect(find.text('On all 2 pages'), findsOneWidget);
    await tapLook(tester, 'Original');
    expect(isOn(tester, 'Original'), isTrue);
  });

  testWidgets('on an ID a look is for the side in view; the other is one tap '
      'away', (tester) async {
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
    await tapLook(tester, 'Grayscale');
    expect(find.text('Use on both sides'), findsOneWidget);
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
    // The picture follows the finger; the edit is made when it lifts.
    slider().onChanged!(15);
    await tester.pumpAndSettle();
    expect(slider().value, 15);
    expect(g.images.applied.last, const [AdjustOp(shadows: 0.15)]);
    expect(find.byType(Chip), findsNothing);
    slider().onChanged!(40);
    await tester.pumpAndSettle();
    slider().onChangeEnd!(40);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Shadows +40'), findsOneWidget);
    slider().onChangeEnd!(-25);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Shadows +40'), findsNothing);
    expect(find.widgetWithText(Chip, 'Shadows −25'), findsOneWidget);
    expect(find.byType(Chip), findsOneWidget);
    // Left halfway, it goes back.
    slider().onChanged!(90);
    await tester.pumpAndSettle();
    expect(g.images.applied.last, const [AdjustOp(shadows: 0.9)]);
    await tester.tap(find.text('Adjust'));
    await tester.pumpAndSettle();
    expect(g.images.applied.last, const [AdjustOp(shadows: -0.25)]);
    await tester.tap(find.text('Adjust'));
    await tester.pumpAndSettle();
    expect(slider().value, -25);
    // A finger that brings it back to where it was changed nothing.
    slider().onChanged!(60);
    await tester.pumpAndSettle();
    slider().onChangeEnd!(-25);
    await tester.pumpAndSettle();
    expect(g.images.applied.last, const [AdjustOp(shadows: -0.25)]);
    expect(find.widgetWithText(Chip, 'Shadows −25'), findsOneWidget);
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

  /// The editor on a new photo, with the colours of a backdrop up.
  Future<VaultEntry> showBackdrops(WidgetTester tester) async {
    final entry = await create(EntryType.photo);
    await show(tester, entry);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Backdrop'));
    await tester.pumpAndSettle();
    return entry;
  }

  testWidgets('a photo can swap its backdrop', (tester) async {
    final entry = await showBackdrops(tester);
    // The person is being cut out before a colour is picked.
    expect(g.images.applied.last.single, isA<BackgroundOp>());
    expect(find.byType(Chip), findsNothing);
    // Every colour is in sight, and one tap paints it.
    final colours = [
      'Light blue',
      'White',
      'Off-white',
      'Grey',
      'Red',
      'Own colour',
    ];
    for (final colour in colours) {
      expect(find.text(colour).hitTestable(), findsOneWidget, reason: colour);
    }
    // What it does is said until it has been done; then the photo gets
    // the room.
    expect(find.textContaining('Finds the person'), findsOneWidget);
    expect(find.text('Erase or restore'), findsNothing);
    final spot = tester.getCenter(find.text('White'));
    await tester.tap(find.text('White'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Backdrop: White'), findsOneWidget);
    expect(find.textContaining('Finds the person'), findsNothing);
    expect(find.text('Erase or restore').hitTestable(), findsOneWidget);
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

    final ops = await savedOps(tester, entry);
    expect(ops, hasLength(2));
    expect(ops.last, const RotateOp(1));
    final op = ops.first as BackgroundOp;
    expect(op.spec.color, 0xFFADD8E6);
    // The matte, not the border flood fill: it is the only one that
    // survives a busy background.
    expect(op.spec.method, BackgroundMethod.segment);
    // A model is not arithmetic, so the version it makes can never be
    // replayed — which is exactly why retention must keep it.
    expect(op.deterministic, isFalse);
    final asset = unwrap(await g.repo.findEntry(entry.id)).liveAssets.single;
    expect(asset.currentVersion!.recipe!.isDeterministic, isFalse);
  });

  testWidgets('any colour can be mixed: the photo follows the finger, and '
      'one Undo takes the whole drag back', (tester) async {
    final entry = await showBackdrops(tester);
    await tester.tap(find.text('Grey'));
    await tester.pumpAndSettle();
    final spot = tester.getCenter(find.text('Own colour'));
    await tester.tap(find.text('Own colour'));
    await tester.pumpAndSettle();
    // One tap is enough for a colour; the pad is there to change it.
    expect(tester.getCenter(find.text('Own colour')), spot);
    int painted() => (g.images.applied.last.single as BackgroundOp).spec.color;
    final began = painted();
    final pad = tester.getRect(find.byType(ColorPad));
    final finger = await tester.startGesture(
      pad.topLeft + Offset(pad.width / 3, pad.height / 2),
    );
    await tester.pumpAndSettle();
    final green = painted();
    expect(green, isNot(began));
    expect(Color(green).g, greaterThan(Color(green).r + 0.4));
    await finger.moveTo(pad.topLeft + Offset(pad.width / 3, 2));
    await tester.pumpAndSettle();
    expect(Color(painted()).computeLuminance(), greaterThan(0.8));
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Backdrop: Own colour'), findsOneWidget);

    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(painted(), began);
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(painted(), 0xFFBFBFBF);
    expect(find.byType(ColorPad), findsNothing);
    expect(find.widgetWithText(Chip, 'Backdrop: Grey'), findsOneWidget);
    final op = (await savedOps(tester, entry)).single as BackgroundOp;
    expect(op.spec.color, 0xFFBFBFBF);
  });

  testWidgets('the photo\'s own background comes back with Remove', (
    tester,
  ) async {
    await showBackdrops(tester);
    await tester.tap(find.text('White'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.byType(Chip), findsNothing);
    expect(find.textContaining('Finds the person'), findsOneWidget);
    final save = find.widgetWithText(FilledButton, 'Save');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    // One step like any other.
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Backdrop: White'), findsOneWidget);
  });

  testWidgets('where nobody is found, no backdrop goes on and the reason is '
      'said', (tester) async {
    g.images.refuses = (ops) =>
        ops.any((op) => op is BackgroundOp) ? const NobodyInPicture() : null;
    await showBackdrops(tester);
    // Not before it was asked for.
    expect(find.text('Nobody found in this photo'), findsNothing);
    await tester.tap(find.text('White'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nobody found in this photo'), findsOneWidget);
    expect(find.byType(Chip), findsNothing);
    final undo = find.ancestor(
      of: find.byTooltip('Undo'),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(undo).onPressed, isNull);
    // The photo is as usable as before.
    g.images.refuses = null;
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    await turn(tester);
    expect(find.widgetWithText(Chip, 'Rotated'), findsOneWidget);
  });

  testWidgets('the cut-out is corrected with the brush: strokes go into the '
      'recipe, stay under another colour, and Undo takes only them', (
    tester,
  ) async {
    g.images.picture = (_) async => FakeImageProcessor.grey;
    final entry = await showBackdrops(tester);
    await tester.tap(find.text('White'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Erase or restore'));
    await decoded(tester);
    expect(find.byType(BrushCanvas), findsOneWidget);
    final canvas = tester.widget<BrushCanvas>(find.byType(BrushCanvas));
    expect(canvas.picture, isNotNull);
    expect(canvas.original, isNotNull);
    final middle = tester.getCenter(find.byType(BrushCanvas));
    await tester.dragFrom(middle, const Offset(80, 0));
    await decoded(tester);
    await tester.tap(find.text('Restore'));
    await tester.pump();
    await tester.tapAt(middle);
    await decoded(tester);
    List<BrushStroke> strokes() =>
        g.images.applied.last.whereType<BackgroundOp>().single.spec.strokes;
    expect([for (final s in strokes()) s.keep], [false, true]);
    expect(strokes().first.points.take(2), [0.5, 0.5]);
    // A third, taken back in the brush.
    await tester.tapAt(middle + const Offset(0, 60));
    await decoded(tester);
    expect(strokes(), hasLength(3));
    await tester.tap(find.byTooltip('Undo').last);
    await decoded(tester);
    expect(strokes(), hasLength(2));
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await decoded(tester);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Cut-out corrected'), findsOneWidget);
    expect(strokes(), hasLength(2));

    await tester.tap(find.text('Red'));
    await tester.pumpAndSettle();
    expect(strokes(), hasLength(2));
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Cut-out corrected'), findsNothing);
    expect(find.widgetWithText(Chip, 'Backdrop: White'), findsOneWidget);
    expect(strokes(), isEmpty);
    final op = (await savedOps(tester, entry)).single as BackgroundOp;
    expect(op.spec.color, 0xFFFFFFFF);
  });

  testWidgets('leaving the brush with work in it asks first', (tester) async {
    g.images.picture = (_) async => FakeImageProcessor.grey;
    await showBackdrops(tester);
    await tester.tap(find.text('White'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Erase or restore'));
    await decoded(tester);
    await tester.tapAt(tester.getCenter(find.byType(BrushCanvas)));
    await decoded(tester);
    await tester.tap(find.byTooltip('Close').last);
    await decoded(tester);
    expect(find.text('Discard the edits?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await decoded(tester);
    await tester.pumpAndSettle();
    expect(find.byType(BrushCanvas), findsNothing);
    expect(find.widgetWithText(Chip, 'Cut-out corrected'), findsNothing);
    expect(find.widgetWithText(Chip, 'Backdrop: White'), findsOneWidget);
  });

  /// The tool, not the step it lines up, which has the same name.
  final eraser = find.text('Erase').last;

  testWidgets('a paper has the eraser where a photo has its backdrop', (
    tester,
  ) async {
    for (final type in EntryType.values) {
      await show(tester, await create(type));
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      final photo = type == EntryType.photo;
      expect(find.text('Filter'), findsOneWidget);
      expect(find.text('Backdrop'), photo ? findsOneWidget : findsNothing);
      expect(find.text('Erase'), photo ? findsNothing : findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the eraser wipes the paper under the look that is on; another '
      'visit goes on, a new frame begins anew, and Undo goes back through '
      'them', (tester) async {
    g.images.picture = (_) async => FakeImageProcessor.grey;
    final entry = await create(EntryType.signature);
    await show(tester, entry);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tapLook(tester, 'Black ink');
    List<ImageOp> now() => g.images.applied.last;
    List<EraseOp> wiped() => now().whereType<EraseOp>().toList();
    expect(now(), const [FilterOp('ink.black')]);

    await tester.tap(eraser);
    await decoded(tester);
    final canvas = find.byType(BrushCanvas);
    // The picture as it is, with nothing behind it to bring back.
    expect(now(), const [FilterOp('ink.black')]);
    expect(tester.widget<BrushCanvas>(canvas).picture, isNotNull);
    expect(tester.widget<BrushCanvas>(canvas).original, isNull);
    final middle = tester.getCenter(canvas);
    await tester.dragFrom(middle, const Offset(80, 0));
    await decoded(tester);
    await tester.tap(find.text('Only stains'));
    await tester.pump();
    await tester.tapAt(middle);
    await decoded(tester);
    expect([for (final s in wiped().single.strokes) s.keep], [false, true]);
    expect(wiped().single.strokes.first.points.take(2), [0.5, 0.5]);
    // It works on the photo; the look goes over it.
    expect(now(), [wiped().single, const FilterOp('ink.black')]);
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await decoded(tester);
    await tester.pumpAndSettle();
    expect(wiped().single.strokes, hasLength(2));

    // Another look goes on over the same strokes, and the strip shows both.
    expect(find.byType(LookStrip), findsOneWidget);
    await tapLook(tester, 'Blue ink');
    expect(now(), [wiped().single, const FilterOp('ink.blue')]);

    // Another visit goes on with them.
    await tester.tap(eraser);
    await decoded(tester);
    expect(wiped().single.strokes, hasLength(2));
    await tester.tapAt(middle + const Offset(0, 60));
    await decoded(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await decoded(tester);
    await tester.pumpAndSettle();
    expect(wiped().single.strokes, hasLength(3));

    // Once the frame moved, the strokes are left where they are.
    await turn(tester);
    await tester.tap(eraser);
    await decoded(tester);
    final reset = find.ancestor(
      of: find.byTooltip('Reset'),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(reset).onPressed, isNull);
    await tester.tapAt(middle);
    await decoded(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await decoded(tester);
    await tester.pumpAndSettle();
    expect([for (final op in wiped()) op.strokes.length], [3, 1]);
    expect(now(), [
      wiped().first,
      const FilterOp('ink.blue'),
      const RotateOp(1),
      wiped().last,
    ]);
    expect(find.widgetWithText(Chip, 'Erase'), findsNWidgets(2));

    // One step a visit.
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect([for (final op in wiped()) op.strokes.length], [3]);
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect([for (final op in wiped()) op.strokes.length], [2]);
    final ops = await savedOps(tester, entry);
    expect(ops, [isA<EraseOp>(), const FilterOp('ink.blue')]);
    // The version can be made again from the one before.
    final asset = unwrap(await g.repo.findEntry(entry.id)).liveAssets.single;
    expect(asset.currentVersion!.recipe!.isDeterministic, isTrue);
    expect(asset.versions, hasLength(2));
  });

  testWidgets('everything taken back in the eraser takes its step away', (
    tester,
  ) async {
    g.images.picture = (_) async => FakeImageProcessor.grey;
    await show(tester, await create(EntryType.document));
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    for (final (tip, chips) in [(null, 1), ('Reset', 0)]) {
      await tester.tap(eraser);
      await decoded(tester);
      if (tip == null) {
        await tester.tapAt(tester.getCenter(find.byType(BrushCanvas)));
      } else {
        await tester.tap(find.byTooltip(tip));
      }
      await decoded(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Done'));
      await decoded(tester);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(Chip, 'Erase'), findsNWidgets(chips));
    }
    // Nothing to save, and Undo has the strokes again.
    final save = find.widgetWithText(FilledButton, 'Save');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Erase'), findsOneWidget);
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
