/// People's folders: one level, one person each. A person is made from
/// the People tab, entries are filed into their folder (and stay in Home
/// and Files, wearing the person's name), search finds people by name
/// with everything they hold, and deleting a person keeps their entries.
library;

import 'package:dokki/features/entry_detail/entry_detail_screen.dart';
import 'package:dokki/features/folders/folder_screen.dart';
import 'package:dokki/features/folders/person_card.dart';
import 'package:dokki/features/home/home_tab.dart';
import 'package:dokki/features/vault_list/entry_card.dart';
import 'package:dokki/features/vault_list/search_screen.dart';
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

  Future<Folder> person(String name, {String? relation}) async =>
      unwrap(await g.graph.folders.create(name: name, relation: relation));

  Future<VaultEntry> entry(String title, {FolderId? folderId}) async => unwrap(
    await g.graph.createEntry.execute(
      CreateEntryCommand(
        type: EntryType.id,
        title: title,
        source: sourceOf(400, 250),
        folderId: folderId,
      ),
    ),
  );

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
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

  /// People tab → [name]'s folder.
  Future<void> openPerson(WidgetTester tester, String name) async {
    await tab(tester, 'People');
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
  }

  testWidgets('a new person from the People tab opens their folder', (
    tester,
  ) async {
    await entry('Lease');
    await start(tester);
    await tab(tester, 'People');
    // Adding someone comes first: no scrolling to the end for it.
    await tester.tap(find.text('Add person'));
    await tester.pumpAndSettle();
    expect(find.text('New person'), findsOneWidget);
    final create = find.widgetWithText(FilledButton, 'Add person');
    // A person needs a name.
    expect(tester.widget<FilledButton>(create).onPressed, isNull);
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Asha Rao');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Mother'));
    await tester.pumpAndSettle();
    await tester.tap(create);
    await tester.pumpAndSettle();

    expect(find.byType(FolderScreen), findsOneWidget);
    expect(find.text('Mother'), findsOneWidget);
    expect(find.text('Nothing for Asha Rao yet'), findsOneWidget);
    final folders = unwrap(await g.graph.folders.watch().first);
    expect(
      [for (final f in folders) (f.name, f.relation)],
      [('Asha Rao', 'Mother')],
    );
  });

  testWidgets('filing an entry puts it in the person\'s folder, and it '
      'stays on Home', (tester) async {
    await person('Asha');
    await entry('Passport');
    await entry('Lease');
    await start(tester);
    expect(find.widgetWithText(EntryCard, 'Passport'), findsOneWidget);

    await tester.tap(find.widgetWithText(EntryCard, 'Passport'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move to folder'));
    await tester.pumpAndSettle();
    expect(find.text('Move to a folder'), findsOneWidget);
    await tester.tap(find.text('Asha'));
    await tester.pumpAndSettle();
    expect(find.text('Moved to Asha’s folder.'), findsOneWidget);
    // The entry now wears the person's pill.
    expect(find.text('Asha'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    // Back in the list it was opened from, now under Asha's name.
    expect(
      find.descendant(
        of: find.widgetWithText(EntryCard, 'Passport'),
        matching: find.text('Asha'),
      ),
      findsOneWidget,
    );

    await tab(tester, 'People');
    // Filed under her — not put into her form kit: nobody said so.
    expect(find.text('0 of 7 ready'), findsOneWidget);
    await tester.tap(find.text('Asha'));
    await tester.pumpAndSettle();
    expect(find.byType(FolderScreen), findsOneWidget);
    await tester.tap(find.text('Passport'));
    await tester.pumpAndSettle();
    // Once the message about the move is gone from over it …
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    // … the pill leads back to the folder this was opened from, rather than
    // stacking it again.
    await tester.tap(find.text('Asha'));
    await tester.pumpAndSettle();
    expect(find.byType(EntryDetailScreen), findsNothing);
    expect(find.byType(FolderScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(FolderScreen), findsNothing);
    expect(find.text('Add person'), findsOneWidget);
  });

  testWidgets('search finds a person by name, with everything in their '
      'folder', (tester) async {
    final asha = await person('Asha Rao');
    final vikram = await person('Vikram');
    await entry('Passport', folderId: asha.id);
    await entry('PAN card', folderId: vikram.id);
    await entry('Lease');
    await start(tester);

    // Search sits on the bar and opens on its own page.
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'asha');
    await tester.pumpAndSettle();
    // Her own card, and her name on what is hers.
    expect(find.widgetWithText(PersonCard, 'Asha Rao'), findsOneWidget);
    expect(find.widgetWithText(EntryCard, 'Asha Rao'), findsOneWidget);
    expect(find.text('Vikram'), findsNothing);
    expect(find.text('Add person'), findsNothing);
    expect(find.text('Passport'), findsOneWidget);
    expect(find.text('PAN card'), findsNothing);
    expect(find.text('Lease'), findsNothing);

    // A title reaches into folders too.
    await tester.enterText(find.byType(TextField), 'pan');
    await tester.pumpAndSettle();
    expect(find.text('PAN card'), findsOneWidget);
    expect(find.text('People'), findsNothing);

    // So does what a thing is, whatever it is called.
    await tester.enterText(find.byType(TextField), 'id card');
    await tester.pumpAndSettle();
    expect(find.byType(EntryCard), findsNWidgets(3));

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
  });

  testWidgets('deleting a person keeps their entries in the vault', (
    tester,
  ) async {
    final asha = await person('Asha');
    final passport = await entry('Passport', folderId: asha.id);
    await start(tester);
    await openPerson(tester, 'Asha');
    // No "are you sure?": the person goes at once, with Undo.
    await tester.tap(find.byTooltip('Delete person'));
    await tester.pumpAndSettle();

    expect(find.byType(FolderScreen), findsNothing);
    expect(
      find.text('Asha was removed. Their items are still in your vault.'),
      findsOneWidget,
    );
    expect(find.widgetWithText(SnackBarAction, 'Undo'), findsOneWidget);
    // Their item is still in Files straight away, in no one's folder…
    await tab(tester, 'Files');
    expect(find.widgetWithText(EntryCard, 'Passport'), findsOneWidget);
    expect(tester.widget<EntryCard>(find.byType(EntryCard)).person, isNull);
    // …while the removal itself waits out the Undo.
    expect(unwrap(await g.graph.folders.watch().first), hasLength(1));
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(unwrap(await g.graph.folders.watch().first), isEmpty);
    final kept = unwrap(await g.repo.findEntry(passport.id));
    expect(kept.isDeleted, isFalse);
    expect(kept.folderId, isNull);
  });

  testWidgets('Home\'s Recent starts with the items opened lately, newest '
      'first, each with whose it is', (tester) async {
    final asha = await person('Asha');
    final vikram = await person('Vikram');
    final passport = await entry('Passport', folderId: asha.id);
    await entry('PAN card', folderId: vikram.id);
    final lease = await entry('Lease');
    final at = DateTime.utc(2026, 10, 16, 9);
    for (final (i, v) in [
      RecentVisit(kind: RecentKind.entry, id: lease.id, at: at),
      RecentVisit(kind: RecentKind.folder, id: vikram.id, at: at),
      RecentVisit(kind: RecentKind.entry, id: passport.id, at: at),
    ].indexed) {
      await g.recents.recordVisit(
        RecentVisit(
          kind: v.kind,
          id: v.id,
          at: v.at.add(Duration(hours: i)),
        ),
      );
    }
    await start(tester);
    await tester.drag(find.byType(HomeTab), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('Recent'), findsOneWidget);
    // Asha's passport (opened last), then the lease (no one's); looking at
    // Vikram's folder opened none of his items, so his card comes after.
    expect(
      [
        for (final card in tester.widgetList<EntryCard>(find.byType(EntryCard)))
          (card.summary.title, card.person?.name),
      ],
      [('Passport', 'Asha'), ('Lease', null), ('PAN card', 'Vikram')],
    );
  });

  testWidgets('a person\'s folder has a tab per type; an empty one adds '
      'that type', (tester) async {
    final asha = await person('Asha');
    await entry('Passport', folderId: asha.id);
    unwrap(
      await g.graph.createEntry.execute(
        CreateEntryCommand(
          type: EntryType.photo,
          title: 'Passport photo',
          source: sourceOf(300, 400),
          folderId: asha.id,
        ),
      ),
    );
    await start(tester);
    await openPerson(tester, 'Asha');
    for (final tab in ['All', 'Photos', 'IDs', 'Signatures', 'Thumbprints']) {
      expect(find.text(tab), findsOneWidget, reason: tab);
    }
    expect(find.widgetWithText(EntryCard, 'Passport'), findsOneWidget);
    expect(find.widgetWithText(EntryCard, 'Passport photo'), findsOneWidget);

    await tester.tap(find.text('Photos'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(EntryCard, 'Passport'), findsNothing);
    expect(find.widgetWithText(EntryCard, 'Passport photo'), findsOneWidget);

    await tester.tap(find.text('Signatures'));
    await tester.pumpAndSettle();
    expect(find.text('No signatures yet'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Scan now'));
    await tester.pumpAndSettle();
    // The camera opens on the tab's kind, no choosing needed.
    expect(find.text('Scan a signature'), findsOneWidget);
    expect(find.text('Document'), findsNothing);
  });
}
