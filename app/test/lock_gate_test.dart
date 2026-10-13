/// The router's lock gate (§15.2): onboarding without a vault, unlock while
/// locked, vault once unlocked. Sign-in is mandatory, there is no app PIN,
/// and the vault stays open until the screen turns off or the user locks.
library;

import 'package:dokki/bootstrap/app_boot.dart';
import 'package:dokki/bootstrap/providers.dart';
import 'package:dokki/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/test_graph.dart';

Widget app(TestGraph g) => ProviderScope(
  overrides: [appBootProvider.overrideWithValue(g.boot)],
  child: const DokkiApp(),
);

const _me = CloudAccount(email: 'me@example.com', kind: AccountKind.google);

void main() {
  testWidgets('no vault → sign in, write the words down, create', (
    tester,
  ) async {
    final g = TestGraph(hasVault: false)..signInAs = _me;
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    // Google is the only way in: no local-only vault, no PIN to choose.
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.textContaining('without an account'), findsNothing);
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(g.signInCalls, 1);
    expect(find.text('Write these six words down'), findsOneWidget);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create vault'));
    await tester.pumpAndSettle();
    expect(g.keys.hasVault, isTrue);
    expect(find.text('Your vault is empty'), findsOneWidget);
    // The vault opened, so the account chosen at the first screen is the
    // one the keyring was published to — exactly once.
    expect(g.syncLink.connected, [g.graph.context.deviceId]);
    expect(g.boot.connectSyncOnOpen, isFalse);
  });

  testWidgets('dismissing the phone prompt at Create keeps the words step', (
    tester,
  ) async {
    final g = TestGraph(hasVault: false)..signInAs = _me;
    g.keys.promptAnswer = false;
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create vault'));
    await tester.pumpAndSettle();
    expect(g.keys.hasVault, isFalse);
    expect(find.text('Write these six words down'), findsOneWidget);
  });

  testWidgets('no vault → restore from Drive: the six words, then the vault', (
    tester,
  ) async {
    final g = TestGraph(hasVault: false)
      ..signInAs = _me
      ..cloudBackup = CloudBackup(
        account: 'me@example.com',
        createdAt: DateTime.utc(2026, 3, 5),
        epochs: 1,
      );
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restore my vault'));
    await tester.pumpAndSettle();
    expect(find.text('Your six recovery words'), findsOneWidget);
    // Five words: not enough to continue.
    await tester.enterText(
      find.byType(TextField),
      'apple river stone cloud maple',
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    // The wrong six words come back to this step with a reason.
    await tester.enterText(
      find.byType(TextField),
      'apple river stone cloud maple wrong',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(g.restoreCalls, 1);
    expect(find.text('Your six recovery words'), findsOneWidget);
    expect(find.textContaining('did not open the vault'), findsOneWidget);
    // The right words (any case, any spacing): the keyring opens here.
    await tester.enterText(
      find.byType(TextField),
      'Apple river  stone cloud maple ember',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(g.restoreCalls, 2);
    expect(g.keys.hasVault, isTrue);
    expect(find.text('Your vault is empty'), findsOneWidget);
  });

  testWidgets('backing out of the chooser leaves the welcome as it was', (
    tester,
  ) async {
    final g = TestGraph(hasVault: false); // signInAs stays null: cancelled
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(g.signInCalls, 1);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Write these six words down'), findsNothing);
  });

  testWidgets('signing into an account that already holds a vault goes '
      'straight to the recovery words', (tester) async {
    final g = TestGraph(hasVault: false)
      ..signInAs = _me
      // Nothing is visible until the account is signed in.
      ..backupAfterSignIn = CloudBackup(
        account: 'me@example.com',
        createdAt: DateTime.utc(2026, 3, 5),
        epochs: 1,
      );
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(find.text('Backup found'), findsNothing);
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(find.text('Your six recovery words'), findsOneWidget);
  });

  testWidgets('a fresh install that finds its backup in Drive leads with '
      'Restore', (tester) async {
    final g = TestGraph(hasVault: false)
      ..cloudBackup = CloudBackup(
        account: 'me@example.com',
        createdAt: DateTime.utc(2026, 3, 5),
        epochs: 2,
      );
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(find.text('Backup found'), findsOneWidget);
    expect(find.textContaining('me@example.com'), findsOneWidget);
    expect(find.textContaining('2026-03-05'), findsOneWidget);
    expect(find.text('Restore my vault'), findsOneWidget);
    expect(find.text('Continue with Google'), findsNothing);
    // The primary action goes straight to the recovery words: the
    // keyring is sealed under them, so a found backup is not yet an
    // open vault.
    await tester.tap(find.text('Restore my vault'));
    await tester.pumpAndSettle();
    expect(find.text('Your six recovery words'), findsOneWidget);
    expect(g.restoreCalls, 0);
  });

  testWidgets('with nothing in Drive the welcome offers only Google', (
    tester,
  ) async {
    final g = TestGraph(hasVault: false);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(find.text('Backup found'), findsNothing);
    expect(find.text('Looking for a backup in Google Drive…'), findsNothing);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.byType(TextButton), findsWidgets); // the language button
    expect(find.textContaining('without an account'), findsNothing);
  });

  testWidgets('a cold start asks the phone at once and opens the vault', (
    tester,
  ) async {
    final g = TestGraph();
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(g.keys.unlockCalls, 1);
    expect(find.text('Your vault is empty'), findsOneWidget);
    // The prompt speaks the app's language.
    expect(g.promptTitle, 'Unlock dokki');
  });

  testWidgets('a dismissed prompt leaves one Unlock button, no PIN pad', (
    tester,
  ) async {
    final g = TestGraph();
    g.keys.promptAnswer = false;
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(find.text('dokki is locked'), findsOneWidget);
    expect(find.text('Unlock'), findsOneWidget);
    expect(find.text('7'), findsNothing);
    g.keys.promptAnswer = true;
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.text('Your vault is empty'), findsOneWidget);
  });

  testWidgets('a changed screen lock asks for the recovery words', (
    tester,
  ) async {
    final g = TestGraph();
    g.keys.invalidated = true;
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(find.textContaining('screen lock changed'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField),
      'apple river stone cloud maple wrong',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recover'));
    await tester.pumpAndSettle();
    expect(find.textContaining('did not open the vault'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField),
      'apple river stone cloud maple ember',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recover'));
    await tester.pumpAndSettle();
    expect(find.text('Your vault is empty'), findsOneWidget);
  });

  testWidgets('backgrounding keeps the vault open; the screen turning off '
      'locks it', (tester) async {
    final g = TestGraph(unlocked: true);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(find.text('Your vault is empty'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(minutes: 10));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Your vault is empty'), findsOneWidget);
    expect(g.closeCount, 0);

    // Off: locked at once, and the database handle goes with the keys.
    g.keys.promptAnswer = false; // the user is not there to answer
    g.screenOff.add(null);
    await tester.pumpAndSettle();
    expect(find.text('dokki is locked'), findsOneWidget);
    expect(find.text('Locked when the screen turned off.'), findsOneWidget);
    expect(g.closeCount, 1);
  });

  testWidgets('locking from the vault returns to the gate and waits', (
    tester,
  ) async {
    final g = TestGraph(unlocked: true);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(find.text('Your vault is empty'), findsOneWidget);
    final before = g.keys.unlockCalls;
    await tester.tap(find.byTooltip('Lock now'));
    // Frame by frame: the router must never route through /opening on the
    // way to the gate (it would try to reopen a vault whose keys are gone).
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Opening your vault…'), findsNothing);
    }
    await tester.pumpAndSettle();
    expect(find.text('dokki is locked'), findsOneWidget);
    expect(g.closeCount, 1);
    // Locked on purpose: no prompt pops up by itself.
    expect(g.keys.unlockCalls, before);
  });
}
