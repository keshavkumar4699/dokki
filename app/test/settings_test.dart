/// Settings: no auto-lock row, no Lock now, no licences — the Google
/// account row moves the backup to another account after asking, and a
/// phone that is not coming back can be taken off the backup.
library;

import 'package:dokki/features/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app;
import 'support/test_graph.dart';

void main() {
  Future<TestGraph> openSettings(
    WidgetTester tester, {
    List<DeviceRecord> phones = const [],
  }) async {
    final g = TestGraph(unlocked: true, signedIn: true);
    g.syncState.phones = [...phones];
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    return g;
  }

  Future<void> tapChange(WidgetTester tester) async {
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
  }

  testWidgets('auto-lock, Lock now and the licences are gone; the lock '
      'rule is said', (tester) async {
    await openSettings(tester);
    // Whose Drive, first thing on the page.
    expect(find.text('me@example.com'), findsOneWidget);
    // Rotating keys stays, right under the rule.
    await tester.scrollUntilVisible(find.text('Rotate encryption keys'), 200);
    expect(find.text('Locks when your phone locks'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('dokki'), 200);
    for (final gone in ['Auto-lock', 'Lock now', 'Open-source licenses']) {
      expect(find.text(gone, skipOffstage: false), findsNothing, reason: gone);
    }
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

  group('the other phones in the backup', () {
    const heading = 'Other phones in this backup';

    DeviceRecord phone(String id, {DateTime? lastChange}) => DeviceRecord(
      id: id,
      label: 'localhost',
      isSelf: false,
      createdAt: DateTime(2025, 1, 2, 12),
      lastSyncedAt: lastChange,
    );
    final old = phone(
      '1a2b3c4d-0000-4000-8000-000000000001',
      lastChange: DateTime(2025, 3, 7, 12),
    );
    final inUse = phone(
      '5e6f7a8b-0000-4000-8000-000000000002',
      lastChange: DateTime.utc(2025, 12, 31, 21),
    );

    Finder removeOf(String name) => find.descendant(
      of: find.ancestor(of: find.text(name), matching: find.byType(ListTile)),
      matching: find.text('Remove'),
    );

    /// [what] far enough up the page to be tapped.
    Future<void> show(WidgetTester tester, Finder what) async {
      await tester.scrollUntilVisible(what, 100);
      await Scrollable.ensureVisible(tester.element(what), alignment: 0.5);
      await tester.pumpAndSettle();
    }

    testWidgets('with one phone there is nothing about others', (tester) async {
      await openSettings(tester);
      await tester.scrollUntilVisible(find.text('Language'), 100);
      expect(find.text(heading, skipOffstage: false), findsNothing);
      expect(find.text('Remove', skipOffstage: false), findsNothing);
    });

    testWidgets('each is listed under the name it gives itself, the one '
        'heard from last first', (tester) async {
      await openSettings(tester, phones: [old, inUse]);
      await show(tester, find.text('Device 1a2b3c4d'));
      expect(find.text(heading), findsOneWidget);
      expect(find.text('Last change: 3 h ago'), findsOneWidget);
      expect(find.text('Last change: 7/3/2025'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Device 5e6f7a8b')).dy,
        lessThan(tester.getTopLeft(find.text('Device 1a2b3c4d')).dy),
      );
      // What they have to do with deleting is said where they stand.
      await show(tester, find.textContaining('leave Google Drive after 180'));
    });

    testWidgets('dokki asks before it removes one', (tester) async {
      final g = await openSettings(tester, phones: [old, inUse]);
      await show(tester, find.text('Device 1a2b3c4d'));
      await tester.tap(removeOf('Device 1a2b3c4d'));
      await tester.pumpAndSettle();
      expect(find.text('Remove this phone?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(g.syncState.phones, [old, inUse]);
      expect(find.text('Device 1a2b3c4d'), findsOneWidget);

      await tester.tap(removeOf('Device 1a2b3c4d'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      expect(g.syncState.phones, [inUse]);
      expect(find.text('Phone removed'), findsOneWidget);
      expect(find.text('Device 1a2b3c4d'), findsNothing);
      expect(find.text('Device 5e6f7a8b'), findsOneWidget);

      // The last one gone, the heading goes too.
      await tester.tap(removeOf('Device 5e6f7a8b'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      expect(find.text(heading, skipOffstage: false), findsNothing);
    });

    testWidgets('a removal that fails says so and keeps the phone', (
      tester,
    ) async {
      final g = await openSettings(tester, phones: [old]);
      g.syncState.forgetFailure = const DatabaseFailure('forgetDevice');
      await show(tester, find.text('Device 1a2b3c4d'));
      await tester.tap(removeOf('Device 1a2b3c4d'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      expect(find.text('Phone removed'), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Device 1a2b3c4d'), findsOneWidget);
    });
  });
}
