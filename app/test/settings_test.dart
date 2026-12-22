/// Settings: no auto-lock row, no Lock now, no licences — and the Google
/// account row moves the backup to another account after asking.
library;

import 'package:dokki/features/settings/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app;
import 'support/test_graph.dart';

void main() {
  Future<TestGraph> openSettings(WidgetTester tester) async {
    final g = TestGraph(unlocked: true, signedIn: true);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    return g;
  }

  Future<void> tapAccount(WidgetTester tester) async {
    final row = find.text('me@example.com');
    await tester.scrollUntilVisible(row, 200);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
  }

  testWidgets('auto-lock, Lock now and the licences are gone; the lock '
      'rule is said', (tester) async {
    await openSettings(tester);
    for (final gone in ['Auto-lock', 'Lock now', 'Open-source licenses']) {
      expect(find.text(gone), findsNothing, reason: gone);
    }
    expect(find.text('Locks when your phone locks'), findsOneWidget);
    // Rotating keys stays.
    expect(find.text('Rotate encryption keys'), findsOneWidget);
  });

  testWidgets('the account row asks, then moves the backup', (tester) async {
    final g = await openSettings(tester);
    expect(find.text('Change'), findsOneWidget);
    await tapAccount(tester);
    expect(find.text('Back up to another account?'), findsOneWidget);
    expect(find.textContaining('me@example.com is left as it is'), findsOne);

    // Cancel: nothing happens.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(g.syncLink.switches, 0);

    await tapAccount(tester);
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
    await tapAccount(tester);
    await tester.tap(find.text('Choose account'));
    await tester.pumpAndSettle();
    expect(find.textContaining('another vault'), findsOneWidget);
  });
}
