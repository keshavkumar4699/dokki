/// The search on top of every tab (2026-12-28): papers and people on Home,
/// files on Files, people on People, settings on Settings. The answers
/// take the page's place; the arrow, Back or the tab itself brings it back
/// as it was.
library;

import 'package:dokki/features/capture_import/scanner_screen.dart';
import 'package:dokki/features/entry_detail/entry_detail_screen.dart';
import 'package:dokki/features/folders/person_card.dart';
import 'package:dokki/features/home/home_tab.dart';
import 'package:dokki/features/shell/search_tab.dart';
import 'package:dokki/features/vault_list/entry_card.dart';
import 'package:dokki/features/vault_list/files_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app;
import 'support/fakes.dart';
import 'support/test_graph.dart';

void main() {
  late TestGraph g;

  setUp(() => g = TestGraph(unlocked: true, signedIn: true));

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

  Future<Folder> person(String name, {String? relation}) async =>
      unwrap(await g.graph.folders.create(name: name, relation: relation));

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
  }

  Future<void> tab(WidgetTester tester, String name) async {
    await tester.tap(find.byTooltip(name));
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String words) async {
    await tester.enterText(find.byType(TextField), words);
    await tester.pumpAndSettle();
  }

  List<String> titles(WidgetTester tester) => [
    for (final card in tester.widgetList<EntryCard>(find.byType(EntryCard)))
      card.summary.title!,
  ];

  List<String> people(WidgetTester tester) => [
    for (final card in tester.widgetList<PersonCard>(find.byType(PersonCard)))
      card.folder.name,
  ];

  /// How far the bar with the field stands below the top of the screen.
  double barTop(WidgetTester tester) =>
      tester.getTopLeft(find.byType(TextField)).dy;

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('every tab says what its search finds, in the same place', (
    tester,
  ) async {
    await start(tester);
    final places = <double>{};
    for (final (name, hint) in [
      ('Home', 'Search papers and people'),
      ('Files', 'Search files'),
      ('People', 'Search people'),
      ('Settings', 'Search settings'),
    ]) {
      await tab(tester, name);
      expect(find.text(hint), findsOneWidget, reason: name);
      places.add(barTop(tester));
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.enableIMEPersonalizedLearning, isFalse, reason: name);
    }
    expect(places, hasLength(1));
  });

  testWidgets('Home finds papers and people', (tester) async {
    final asha = await person('Asha Rao', relation: 'Mother');
    await person('Vikram');
    await add('Passport', folderId: asha.id);
    await add('Lease', type: EntryType.document);
    await start(tester);

    await search(tester, 'asha');
    expect(people(tester), ['Asha Rao']);
    expect(titles(tester), ['Passport']);
    // The page has made room for the answers.
    expect(find.byTooltip('My page'), findsNothing);
    expect(find.text('Photo'), findsNothing);

    await search(tester, 'lease');
    expect(people(tester), isEmpty);
    expect(titles(tester), ['Lease']);

    // Nothing: not a dead end.
    await search(tester, 'driving');
    expect(find.text('No matches'), findsOneWidget);
    await tester.tap(find.text('Scan now').hitTestable());
    await tester.pumpAndSettle();
    expect(find.byType(ScannerScreen), findsOneWidget);
  });

  testWidgets('Files finds files, of the chosen kind or of all', (
    tester,
  ) async {
    final asha = await person('Asha');
    await add('PAN card', folderId: asha.id);
    await add('Asha at the beach', type: EntryType.photo);
    await add('Lease', type: EntryType.document);
    await start(tester);
    await tab(tester, 'Files');

    await search(tester, 'asha');
    // Called so before belonging to her; people are for the other tabs.
    expect(titles(tester), ['Asha at the beach', 'PAN card']);
    expect(find.byType(PersonCard), findsNothing);

    await tester.tap(find.text('IDs'));
    await tester.pumpAndSettle();
    expect(titles(tester), ['PAN card']);

    // Only another kind answers: one tap shows it.
    await search(tester, 'lease');
    expect(find.text('No matches'), findsOneWidget);
    await tester.tap(find.text('Show all files'));
    await tester.pumpAndSettle();
    expect(titles(tester), ['Lease']);

    // Clear: the page again, with everything.
    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    expect(titles(tester), hasLength(3));
    expect(find.text('My files'), findsOneWidget);
  });

  testWidgets('People finds people, by name or by what they are to you', (
    tester,
  ) async {
    await person('Asha Rao', relation: 'Mother');
    await person('Vikram', relation: 'Father');
    await add('Asha’s passport');
    await start(tester);
    await tab(tester, 'People');

    await search(tester, 'rao');
    expect(people(tester), ['Asha Rao']);
    expect(find.byType(EntryCard), findsNothing);
    await search(tester, 'fath');
    expect(people(tester), ['Vikram']);

    await search(tester, 'Ravi');
    expect(people(tester), isEmpty);
    await tester.tap(find.widgetWithText(FilledButton, 'Add person'));
    await tester.pumpAndSettle();
    expect(find.text('New person'), findsOneWidget);
  });

  testWidgets('Settings finds single settings, by their name and by other '
      'words for them', (tester) async {
    await start(tester);
    await tab(tester, 'Settings');
    final rows = {
      'language': 'Language',
      'mute': 'Sounds',
      'password': 'Locks when your phone locks',
      'fingerprint': 'Locks when your phone locks',
      'new phone': 'Backup',
      'google': 'Backup',
      'my photo': 'Add your name and photo',
      'space': 'Vault storage',
      'marksheet': 'Form kit',
    };
    for (final MapEntry(key: typed, value: row) in rows.entries) {
      await search(tester, typed);
      expect(find.text(row), findsOneWidget, reason: typed);
      for (final other in {...rows.values}.difference({row})) {
        expect(find.text(other), findsNothing, reason: '$typed: $other');
      }
    }
    await search(tester, 'zzz');
    expect(find.text('No matches'), findsOneWidget);

    // What is found works as it does on the page.
    await search(tester, 'sound');
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
  });

  testWidgets('the arrow and Back bring the page back where it was; Back '
      'again goes on to Home', (tester) async {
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
    // A little up: the bar is there again.
    await tester.drag(find.byType(FilesTab), const Offset(0, 60));
    await tester.pumpAndSettle();
    final place = files().pixels;
    expect(place, greaterThan(600));

    await search(tester, 'Card 2');
    expect(titles(tester).first, 'Card 2');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(files().pixels, place);
    expect(find.text('Search files'), findsOneWidget);

    await search(tester, 'Card 2');
    await back(tester);
    expect(files().pixels, place);
    expect(find.text('Search files'), findsOneWidget);
    await back(tester);
    expect(find.byType(HomeTab), findsOneWidget);
  });

  testWidgets('Back first puts an open search away, even with nothing typed', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Back'), findsOneWidget);
    await back(tester);
    expect(find.byTooltip('Back'), findsNothing);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode!.hasFocus, isFalse);
  });

  testWidgets('an item opened from the answers comes back to them; another '
      'tab and back is the page again', (tester) async {
    await add('Passport');
    await add('Lease');
    await start(tester);
    await search(tester, 'pass');
    await tester.tap(find.widgetWithText(EntryCard, 'Passport'));
    await tester.pumpAndSettle();
    expect(find.byType(EntryDetailScreen), findsOneWidget);
    await back(tester);
    expect(titles(tester), ['Passport']);
    // The keyboard does not come up again by itself.
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode!.hasFocus, isFalse);

    await tab(tester, 'Files');
    await tab(tester, 'Home');
    expect(find.text('Search papers and people'), findsOneWidget);
    expect(find.text('No matches'), findsNothing);
    // And Back is not left thinking there is a search to end.
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await back(tester);
    expect(calls, contains('SystemNavigator.pop'));
  });

  testWidgets('the tab in front, tapped again, ends the search and goes to '
      'the top', (tester) async {
    for (var i = 0; i < 30; i++) {
      await add('Card $i');
    }
    await start(tester);
    await tab(tester, 'Files');
    await search(tester, 'Card');
    await tab(tester, 'Files');
    expect(find.text('Search files'), findsOneWidget);
    expect(find.text('My files'), findsOneWidget);
  });

  testWidgets('the bar makes room going down and is back at the first move '
      'up; with a screen reader it stays', (tester) async {
    for (var i = 0; i < 30; i++) {
      await add('Card $i');
    }
    await start(tester);
    await tab(tester, 'Files');
    final top = barTop(tester);
    expect(top, greaterThan(0));
    await tester.drag(find.byType(FilesTab), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(barTop(tester), lessThan(0));
    await tester.drag(find.byType(FilesTab), const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(barTop(tester), top);

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.drag(find.byType(FilesTab), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(barTop(tester), top);
  });

  testWidgets('Add puts the keyboard away before the camera opens', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();
    expect(find.byType(ScannerScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchTab), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode!.hasFocus, isFalse);
  });
}
