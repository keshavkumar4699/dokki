/// The app's frame (2026-12-22): three tabs — Home, People, Files — with
/// Add beside them at the thumb. Add is one tap from every tab and opens
/// the camera at once; a new vault's welcome opens it on the kind tapped;
/// Home shows what was opened and added lately; each tab keeps its place
/// while another is in front, and tapping it again goes back to its top.
library;

import 'package:dokki/bootstrap/providers.dart';
import 'package:dokki/features/capture_import/scanner_screen.dart';
import 'package:dokki/features/entry_detail/entry_detail_screen.dart';
import 'package:dokki/features/folders/folder_screen.dart';
import 'package:dokki/features/home/home_tab.dart';
import 'package:dokki/features/vault_list/entry_card.dart';
import 'package:dokki/features/vault_list/files_tab.dart';
import 'package:dokki/main.dart' show DokkiApp;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app;
import 'support/fakes.dart';
import 'support/test_graph.dart';

void main() {
  late TestGraph g;

  setUp(() => g = TestGraph(unlocked: true));

  Future<VaultEntry> add(
    String title, {
    EntryType type = EntryType.id,
    FolderId? folderId,
  }) async => unwrap(
    await g.graph.createEntry.execute(
      CreateEntryCommand(
        type: type,
        title: title,
        source: sourceOf(400, 250),
        folderId: folderId,
      ),
    ),
  );

  /// A phone-shaped window (a Pixel's 411 × 891).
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

  Future<void> tab(WidgetTester tester, String name) async {
    await tester.tap(find.byTooltip(name));
    await tester.pumpAndSettle();
  }

  bool selected(WidgetTester tester, String kind) => tester
      .widgetList<Semantics>(
        find.ancestor(of: find.text(kind), matching: find.byType(Semantics)),
      )
      .any((s) => s.properties.selected ?? false);

  testWidgets('a list that cannot be read says so on Home and People, '
      'never looks like an empty vault, and Retry reads it again', (
    tester,
  ) async {
    await add('Lease');
    var reads = 0;
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appBootProvider.overrideWithValue(g.boot),
          entriesStreamProvider.overrideWith((ref, type) {
            reads++;
            return Stream.error(StateError('disk'));
          }),
          foldersStreamProvider.overrideWith(
            (ref) => Stream.error(StateError('disk')),
          ),
        ],
        child: const DokkiApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Your vault is empty'), findsNothing);
    final before = reads;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(reads, greaterThan(before));
    await tab(tester, 'People');
    expect(find.text('Something went wrong'), findsOneWidget);
  });

  testWidgets('Add opens the camera from every tab, on Photo, ID and '
      'Document; the kind added last comes first next time', (tester) async {
    await add('Lease');
    await start(tester);
    for (final name in ['Home', 'People', 'Files']) {
      await tab(tester, name);
      await tester.tap(find.byTooltip('Add'));
      await tester.pumpAndSettle();
      expect(find.byType(ScannerScreen), findsOneWidget, reason: name);
      // A document first on a new phone; Photo and ID one tap away.
      expect(find.text('Scan a document'), findsOneWidget);
      for (final kind in ['Photo', 'ID', 'Document']) {
        expect(find.text(kind), findsOneWidget, reason: kind);
      }
      expect(selected(tester, 'Document'), isTrue);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(ScannerScreen), findsNothing);
    }

    // The strip switches the same live camera: no second start.
    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();
    final starts = g.scanner.starts;
    await tester.tap(find.text('Photo'));
    await tester.pumpAndSettle();
    expect(find.text('Take a photo'), findsOneWidget);
    expect(selected(tester, 'Photo'), isTrue);
    expect(g.scanner.starts, starts);

    // A photo taken: the next Add opens on Photo.
    g.scanner.shots.add((300, 400));
    await tester.tap(find.bySemanticsLabel('Take picture'));
    await tester.pumpAndSettle();
    expect(find.text('New photo'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Take a photo'), findsOneWidget);
  });

  testWidgets('a new vault welcomes with Photo, ID and Document, each one '
      'tap from its camera', (tester) async {
    await start(tester);
    expect(find.text('Your vault is empty'), findsOneWidget);
    expect(find.text('Recently added'), findsNothing);

    await tester.tap(find.bySemanticsLabel('ID'));
    await tester.pumpAndSettle();
    // The kind was chosen on the tile: the camera opens on it alone.
    expect(find.text('Scan an ID'), findsOneWidget);
    expect(find.text('Document'), findsNothing);
  });

  testWidgets('Home shows what this phone opened lately and what came in '
      'last; See all opens Files', (tester) async {
    final asha = unwrap(await g.graph.folders.create(name: 'Asha'));
    final passport = await add('Passport', folderId: asha.id);
    await add('Lease');
    for (var i = 0; i < homeAddedShown; i++) {
      g.clock.advance(const Duration(minutes: 1));
      await add('Bill $i', type: EntryType.document);
    }
    await g.recents.recordVisit(
      RecentVisit(
        kind: RecentKind.entry,
        id: passport.id,
        at: DateTime.utc(2026, 12, 20),
      ),
    );
    await start(tester);

    // Opened lately: the passport, with whose it is.
    final opened = find.byKey(homeOpenedRowKey);
    expect(find.text('Recently opened'), findsOneWidget);
    expect(
      find.descendant(of: opened, matching: find.text('Passport')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: opened, matching: find.text('Asha')),
      findsOneWidget,
    );
    // Added lately: a page of the newest, newest first; the older ones
    // are a See all away.
    expect(find.text('Recently added'), findsOneWidget);
    expect(
      tester.widgetList<EntryCard>(find.byType(EntryCard)).first.summary.title,
      'Bill ${homeAddedShown - 1}',
    );
    final home = find
        .descendant(of: find.byType(HomeTab), matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(
      find.widgetWithText(EntryCard, 'Bill 0'),
      300,
      scrollable: home,
    );
    expect(find.widgetWithText(EntryCard, 'Lease'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('See all'),
      -300,
      scrollable: home,
    );
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();
    expect(find.byType(FilesTab), findsOneWidget);
    expect(find.byType(HomeTab), findsNothing);
  });

  testWidgets('Files holds everything, narrows by kind and sorts by name', (
    tester,
  ) async {
    final asha = unwrap(await g.graph.folders.create(name: 'Asha'));
    await add('Voter ID', folderId: asha.id);
    await add('Aadhaar');
    await add('Rent agreement', type: EntryType.document);
    await start(tester);
    await tab(tester, 'Files');

    List<String> titles() => [
      for (final card in tester.widgetList<EntryCard>(find.byType(EntryCard)))
        card.summary.title!,
    ];
    expect(titles(), hasLength(3));

    await tester.tap(find.byTooltip('Sort by name'));
    await tester.pumpAndSettle();
    expect(titles(), ['Aadhaar', 'Rent agreement', 'Voter ID']);

    await tester.tap(find.text('IDs'));
    await tester.pumpAndSettle();
    expect(titles(), ['Aadhaar', 'Voter ID']);
  });

  testWidgets('each tab keeps its place; tapping the one in front again '
      'goes back to its top', (tester) async {
    for (var i = 0; i < 30; i++) {
      await add('Card $i');
    }
    await start(tester);
    await tab(tester, 'Files');
    ScrollPosition files() => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(FilesTab),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    await tester.drag(find.byType(FilesTab), const Offset(0, -900));
    await tester.pumpAndSettle();
    final scrolled = files().pixels;
    expect(scrolled, greaterThan(0));

    await tab(tester, 'People');
    expect(find.text('Add person'), findsOneWidget);
    expect(find.byType(FilesTab), findsNothing); // offstage
    await tab(tester, 'Files');
    expect(files().pixels, scrolled);

    await tab(tester, 'Files');
    expect(files().pixels, 0);
  });

  testWidgets('a person opens full-screen over the tabs, and Back returns '
      'to People', (tester) async {
    final asha = unwrap(await g.graph.folders.create(name: 'Asha'));
    await add('Passport', folderId: asha.id);
    await start(tester);
    await tab(tester, 'People');
    await tester.tap(find.text('Asha'));
    await tester.pumpAndSettle();
    expect(find.byType(FolderScreen), findsOneWidget);
    expect(find.byTooltip('Files'), findsNothing); // the bar stays below
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(FolderScreen), findsNothing);
    expect(find.text('Add person'), findsOneWidget);
  });

  testWidgets('the place comes back after Android stops dokki in the '
      'background', (tester) async {
    final asha = unwrap(await g.graph.folders.create(name: 'Asha'));
    await add('Passport', folderId: asha.id);
    await start(tester);
    await tab(tester, 'People');
    await tester.tap(find.text('Asha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Passport'));
    await tester.pumpAndSettle();
    expect(find.byType(EntryDetailScreen), findsOneWidget);

    await tester.restartAndRestore();
    await tester.pumpAndSettle();
    expect(find.byType(EntryDetailScreen), findsOneWidget);
    // The way back is the way in: Asha's folder, then People.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(FolderScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Add person'), findsOneWidget);
  });

  testWidgets('…also when the vault has to be unlocked first', (tester) async {
    final asha = unwrap(await g.graph.folders.create(name: 'Asha'));
    await add('Passport', folderId: asha.id);
    await start(tester);
    await tab(tester, 'Files');
    await tester.tap(find.text('Passport'));
    await tester.pumpAndSettle();
    // The phone locks, and the fingerprint prompt is put off.
    g.keys.promptAnswer = false;
    g.phoneLocked.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Unlock'), findsOneWidget);

    await tester.restartAndRestore();
    await tester.pumpAndSettle();
    expect(find.byType(EntryDetailScreen), findsNothing);
    g.keys.promptAnswer = true;
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.byType(EntryDetailScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(FilesTab), findsOneWidget);
  });

  test('Recently opened: entries only, newest first, each once, gone ones '
      'skipped', () {
    VaultEntrySummary entry(String id) => VaultEntrySummary(
      id: id,
      type: EntryType.id,
      title: id,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      assetCount: 1,
      hasOpenConflict: false,
      coverVersionId: null,
    );
    RecentVisit visit(RecentKind kind, String id) =>
        RecentVisit(kind: kind, id: id, at: DateTime.utc(2026));
    final shown = recentlyOpened(
      [
        visit(RecentKind.entry, 'b'),
        visit(RecentKind.folder, 'f'),
        visit(RecentKind.entry, 'gone'),
        visit(RecentKind.entry, 'a'),
        visit(RecentKind.entry, 'b'),
      ],
      [entry('a'), entry('b'), entry('c')],
    );
    expect([for (final e in shown) e.id], ['b', 'a']);
  });
}
