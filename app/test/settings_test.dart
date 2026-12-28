/// The Settings tab: the user on top, their form kit; no auto-lock row, no
/// Lock now, no licences — and the Google account row moves the backup to
/// another account after asking.
library;

import 'package:dokki/features/folders/folder_screen.dart';
import 'package:dokki/features/kit/kit_screen.dart';
import 'package:dokki/features/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app;
import 'support/test_graph.dart';

void main() {
  Future<TestGraph> openSettings(WidgetTester tester) async {
    // A phone-shaped window (a Pixel's 411 × 891).
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final g = TestGraph(unlocked: true, signedIn: true);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsTab), findsOneWidget);
    return g;
  }

  /// Scrolls the page (the search field on top scrolls too) to [text].
  Future<void> reach(WidgetTester tester, String text) =>
      tester.scrollUntilVisible(
        find.text(text),
        200,
        scrollable: find
            .descendant(
              of: find.byType(SettingsTab),
              matching: find.byType(Scrollable),
            )
            .first,
      );

  Future<void> tapChange(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
  }

  testWidgets('auto-lock, Lock now and the licences are gone; the lock '
      'rule is said', (tester) async {
    await openSettings(tester);
    // Whose Drive, on the first screen.
    expect(find.text('me@example.com'), findsOneWidget);
    // Rotating keys stays, right under the rule.
    await reach(tester, 'Rotate encryption keys');
    expect(find.text('Locks when your phone locks'), findsOneWidget);
    await reach(tester, 'dokki');
    for (final gone in ['Auto-lock', 'Lock now', 'Open-source licenses']) {
      expect(find.text(gone, skipOffstage: false), findsNothing, reason: gone);
    }
  });

  testWidgets('who is using dokki stands on top, and opens their page; '
      'before dokki knows them, it asks', (tester) async {
    final g = await openSettings(tester);
    await tester.tap(find.text('Add your name and photo'));
    await tester.pumpAndSettle();
    expect(find.text('New person'), findsOneWidget);
    // The relation is filled in: it is about the user.
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Asha Rao');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Add person'));
    await tester.pumpAndSettle();
    final saved = (await g.graph.folders.watch().first).okOrNull!;
    expect(saved.single.relation, 'Me');

    expect(find.text('Add your name and photo'), findsNothing);
    await tester.tap(find.text('Asha Rao'));
    await tester.pumpAndSettle();
    expect(find.byType(FolderScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Form kit'));
    await tester.pumpAndSettle();
    expect(find.byType(KitScreen), findsOneWidget);
  });

  testWidgets('the account row asks, then moves the backup', (tester) async {
    final g = await openSettings(tester);
    await tapChange(tester);
    expect(find.text('Back up to another account?'), findsOneWidget);
    expect(find.textContaining('me@example.com is left as it is'), findsOne);

    // Cancel: nothing happens.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(g.syncLink.switches, 0);

    await tapChange(tester);
    await tester.tap(find.text('Choose account'));
    await tester.pumpAndSettle();
    expect(g.syncLink.switches, 1);
    expect(find.text('Backing up to new@example.com'), findsOneWidget);
  });

  testWidgets('a refused switch says why', (tester) async {
    final g = await openSettings(tester);
    g.syncLink.switchResult = const Err(
      AccountSwitchRefused(AccountSwitchBlock.otherVault),
    );
    await tapChange(tester);
    await tester.tap(find.text('Choose account'));
    await tester.pumpAndSettle();
    expect(find.textContaining('another vault'), findsOneWidget);
  });
}
