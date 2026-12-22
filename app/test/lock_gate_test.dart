/// The lock (§15.2): onboarding without a vault, unlock while locked,
/// vault once unlocked. Sign-in is mandatory, there is no app PIN, and the
/// vault stays open until the phone itself locks or the user locks — and
/// then the lock is drawn over the screen that was open, which is still
/// there after the next unlock (2026-12-22, `LockGate`).
library;

import 'package:dokki/bootstrap/app_boot.dart';
import 'package:dokki/bootstrap/providers.dart';
import 'package:dokki/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import 'support/fakes.dart';
import 'support/test_graph.dart';

Widget app(TestGraph g) => ProviderScope(
  overrides: [appBootProvider.overrideWithValue(g.boot)],
  child: const DokkiApp(),
);

const _me = CloudAccount(email: 'me@example.com', kind: AccountKind.google);

void main() {
  testWidgets('no vault → sign in, choose a PIN twice, accept the warning, '
      'create', (tester) async {
    final g = TestGraph(hasVault: false)..signInAs = _me;
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    // Google is the only way in: no local-only vault.
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.textContaining('without an account'), findsNothing);
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(g.signInCalls, 1);
    expect(find.text('Choose your vault PIN'), findsOneWidget);
    await enterPin(tester, '482915');
    expect(find.text('Enter the same PIN again'), findsOneWidget);
    await enterPin(tester, '482915');
    expect(find.text('Don’t forget your PIN'), findsOneWidget);
    final create = find.widgetWithText(FilledButton, 'Create vault');
    // Not until the user says they understand it cannot be reset.
    expect(tester.widget<FilledButton>(create).onPressed, isNull);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(create);
    await tester.pumpAndSettle();
    expect(g.keys.hasVault, isTrue);
    expect(g.keys.passphrase, '482915');
    expect(find.text('Your vault is empty'), findsOneWidget);
    // The vault opened, so the account chosen at the first screen is the
    // one the keyring was published to — exactly once.
    expect(g.syncLink.connected, [g.graph.context.deviceId]);
    expect(g.boot.connectSyncOnOpen, isFalse);
  });

  testWidgets('a PIN that does not match, or is too easy, is chosen again', (
    tester,
  ) async {
    final g = TestGraph(hasVault: false)..signInAs = _me;
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    await enterPin(tester, '123456');
    expect(
      find.text('That PIN is too easy to guess. Choose another.'),
      findsOneWidget,
    );
    expect(find.text('Choose your vault PIN'), findsOneWidget);
    await enterPin(tester, '482915');
    await enterPin(tester, '482916');
    expect(find.text('Choose your vault PIN'), findsOneWidget);
    expect(
      find.text('Those PINs didn’t match. Choose your PIN again.'),
      findsOneWidget,
    );
    expect(g.keys.hasVault, isFalse);
  });

  testWidgets('dismissing the phone prompt at Create keeps the warning step', (
    tester,
  ) async {
    final g = TestGraph(hasVault: false)..signInAs = _me;
    g.keys.promptAnswer = false;
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    await enterPin(tester, '482915');
    await enterPin(tester, '482915');
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create vault'));
    await tester.pumpAndSettle();
    expect(g.keys.hasVault, isFalse);
    expect(find.text('Don’t forget your PIN'), findsOneWidget);
  });

  testWidgets('no vault → restore from Drive: the PIN, then the vault', (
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
    expect(find.text('Enter your vault PIN'), findsOneWidget);
    // The wrong PIN comes back to this step with a reason.
    await enterPin(tester, '111111');
    expect(g.restoreCalls, 1);
    expect(find.text('Enter your vault PIN'), findsOneWidget);
    expect(find.textContaining('didn’t open this vault'), findsOneWidget);
    await enterPin(tester, '482915');
    expect(g.restoreCalls, 2);
    expect(g.keys.hasVault, isTrue);
    expect(find.text('Your vault is empty'), findsOneWidget);
  });

  testWidgets('a vault made with recovery words still restores with them', (
    tester,
  ) async {
    final g = TestGraph(hasVault: false)
      ..signInAs = _me
      ..cloudSecret = 'apple river stone cloud maple ember'
      ..cloudBackup = CloudBackup(
        account: 'me@example.com',
        createdAt: DateTime.utc(2026, 3, 5),
        epochs: 1,
      );
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restore my vault'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I have recovery words instead'));
    await tester.pumpAndSettle();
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
    // The right words (any case, any spacing): the keyring opens here.
    await tester.enterText(
      find.byType(TextField),
      'Apple river  stone cloud maple ember',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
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
    expect(find.text('Choose your vault PIN'), findsNothing);
  });

  testWidgets('signing into an account that already holds a vault goes '
      'straight to its PIN', (tester) async {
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
    expect(find.text('Enter your vault PIN'), findsOneWidget);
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
    // The primary action goes straight to the PIN: the keyring is sealed
    // under it, so a found backup is not yet an open vault.
    await tester.tap(find.text('Restore my vault'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your vault PIN'), findsOneWidget);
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

  testWidgets('a changed screen lock asks for the vault PIN', (tester) async {
    final g = TestGraph();
    g.keys.invalidated = true;
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(find.textContaining('screen lock changed'), findsOneWidget);
    await enterPin(tester, '111111');
    expect(find.textContaining('didn’t open this vault'), findsOneWidget);
    await enterPin(tester, '482915');
    expect(find.text('Your vault is empty'), findsOneWidget);
  });

  testWidgets('backgrounding keeps the vault open; the phone locking locks '
      'it', (tester) async {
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

    // The phone locked: so does the vault, at once, and the database
    // handle goes with the keys.
    g.keys.promptAnswer = false; // the user is not there to answer
    g.phoneLocked.add(null);
    await tester.pumpAndSettle();
    expect(find.text('dokki is locked'), findsOneWidget);
    expect(find.text('Locked when your phone locked.'), findsOneWidget);
    expect(g.closeCount, 1);
  });

  testWidgets('the screen that was open is still there after the unlock', (
    tester,
  ) async {
    final g = TestGraph(unlocked: true);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);

    g.keys.promptAnswer = false;
    g.phoneLocked.add(null);
    await tester.pumpAndSettle();
    expect(find.text('dokki is locked'), findsOneWidget);
    // Kept, not shown: nothing of it can be seen, tapped or read out.
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Settings', skipOffstage: false), findsWidgets);

    g.keys.promptAnswer = true;
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.text('dokki is locked'), findsNothing);
    // Settings, not the home screen: nothing was reopened from scratch.
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Your vault is empty'), findsNothing);
    expect(g.closeCount, 1);
  });

  testWidgets('an unsaved edit survives the lock and still saves', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final g = TestGraph(unlocked: true);
    final entry = unwrap(
      await g.graph.createEntry.execute(
        CreateEntryCommand(
          type: EntryType.photo,
          title: 'Passport photo',
          source: sourceOf(400, 300),
        ),
      ),
    );
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Passport photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crop'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rotate'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    expect(find.textContaining('edit pending'), findsOneWidget);

    g.keys.promptAnswer = false;
    g.phoneLocked.add(null);
    await tester.pumpAndSettle();
    expect(find.text('dokki is locked'), findsOneWidget);

    g.keys.promptAnswer = true;
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    // The editor is where it was, the edit still pending.
    expect(find.textContaining('edit pending'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final asset = unwrap(await g.repo.findEntry(entry.id)).liveAssets.single;
    expect(asset.versions, hasLength(2));
    expect(asset.currentVersion!.recipe!.ops, const [RotateOp(1)]);
  });

  testWidgets('Back on the lock leaves the app; it never walks back through '
      'the kept screens', (tester) async {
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
    final g = TestGraph(unlocked: true);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    g.keys.promptAnswer = false;
    g.phoneLocked.add(null);
    await tester.pumpAndSettle();

    calls.clear();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(calls, contains('SystemNavigator.pop'));

    g.keys.promptAnswer = true;
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    // Still in Settings: the Back press did not pop it behind the lock.
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Your vault is empty'), findsNothing);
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

/// Taps [pin] on the PIN pad on screen, one key at a time.
Future<void> enterPin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(find.text(digit).last);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}
