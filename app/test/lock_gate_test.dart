/// The lock (§15.2): onboarding without a vault, unlock while locked,
/// vault once unlocked. The Google account is the only thing asked for,
/// once, on the first launch (ADR 0011); from then on the phone's own lock
/// opens the vault, which stays open until the phone itself locks or the
/// user locks — and then the lock is drawn over the screen that was open,
/// which is still there after the next unlock (`LockGate`).
library;

import 'package:dokki/bootstrap/app_boot.dart';
import 'package:dokki/bootstrap/providers.dart';
import 'package:dokki/core_ui/widgets/pin_pad.dart';
import 'package:dokki/features/home/home_tab.dart';
import 'package:dokki/features/onboarding/kit_fan.dart';
import 'package:dokki/features/vault_list/entry_card.dart';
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

/// The vault in [_me]'s Drive: one the account alone opens, or — [old] —
/// one from before 2026-12-22 that still needs its PIN or words.
CloudBackup _vaultInDrive({bool old = false}) => CloudBackup(
  account: 'me@example.com',
  createdAt: DateTime.utc(2026, 3, 5, 12),
  epochs: 1,
  needsPassphrase: old,
);

void main() {
  testWidgets('no vault → one button: sign in, and the vault is there', (
    tester,
  ) async {
    final g = TestGraph(hasVault: false)..signInAs = _me;
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    // Google is the only way in: no local-only vault.
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.textContaining('without an account'), findsNothing);
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(g.signInCalls, 1);
    // No PIN to choose, nothing to write down or confirm: the vault is
    // open, and asks for its owner's photo and papers.
    expect(find.text('Your photo and papers'), findsOneWidget);
    expect(g.keys.hasVault, isTrue);
    expect(g.restoreCalls, 0);
    // The vault opened, so the account chosen at the first screen is the
    // one the keyring was published to — exactly once.
    expect(g.syncLink.connected, [g.graph.context.deviceId]);
    expect(g.boot.connectSyncOnOpen, isFalse);
    await tester.tap(find.text('Skip for now'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeTab), findsOneWidget);
  });

  testWidgets('dismissing the phone\'s prompt makes no vault; Try again picks '
      'up where it stopped', (tester) async {
    final g = TestGraph(hasVault: false)..signInAs = _me;
    g.keys.promptAnswer = false;
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(g.keys.hasVault, isFalse);
    expect(g.boot.connectSyncOnOpen, isFalse);
    expect(g.boot.introduceKit, isFalse);
    // Still signed in: not asked for the account a second time.
    g.keys.promptAnswer = true;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(g.signInCalls, 1);
    expect(g.keys.hasVault, isTrue);
    expect(find.text('Your photo and papers'), findsOneWidget);
    expect(g.syncLink.connected, [g.graph.context.deviceId]);
  });

  testWidgets('when Drive cannot be asked, no second vault is made beside '
      'one that may be there', (tester) async {
    final g = TestGraph(hasVault: false)
      ..signInAs = _me
      ..lookUpFailure = const SyncTransportFailure();
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    // Nobody asked yet, so nothing is said yet.
    expect(find.text('Try again'), findsNothing);
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(g.keys.hasVault, isFalse);
    expect(
      find.text('Check your internet connection, then try again.'),
      findsOneWidget,
    );

    // Back online: there is a vault, and it comes back.
    g
      ..lookUpFailure = null
      ..cloudBackup = _vaultInDrive();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(g.restoreCalls, 1);
    expect(find.byType(HomeTab), findsOneWidget);
  });

  testWidgets('on a short screen, what went wrong does not push the button '
      'out of reach', (tester) async {
    const screen = Size(400, 640);
    tester.view
      ..physicalSize = screen
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final g = TestGraph(hasVault: false)
      ..signInAs = _me
      ..lookUpFailure = const SyncTransportFailure();
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    double foot(String label) => tester
        .getRect(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(FilledButton),
          ),
        )
        .bottom;
    expect(foot('Continue with Google'), lessThanOrEqualTo(screen.height));
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(foot('Try again'), lessThanOrEqualTo(screen.height + 0.5));
  });

  testWidgets('the first screen holds at the largest text on the smallest '
      'phone', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(app(TestGraph(hasVault: false)..signInAs = _me));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // The words take the room, not the picture.
    expect(find.byType(KitFan), findsNothing);
  });

  testWidgets('signing into an account that already holds a vault brings it '
      'back, without a PIN', (tester) async {
    final g = TestGraph(hasVault: false)
      ..signInAs = _me
      // Nothing is visible until the account is signed in.
      ..backupAfterSignIn = _vaultInDrive();
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsNothing);
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(g.restoreCalls, 1);
    expect(find.byType(HomeTab), findsOneWidget);
  });

  testWidgets('a fresh install that finds its backup in Drive leads with '
      'Restore: one tap', (tester) async {
    final g = TestGraph(hasVault: false)..cloudBackup = _vaultInDrive();
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.textContaining('me@example.com'), findsOneWidget);
    expect(find.textContaining('Mar 5'), findsOneWidget);
    expect(find.text('Continue with Google'), findsNothing);
    await tester.tap(find.text('Restore my files'));
    await tester.pumpAndSettle();
    // The sign-in Android kept is enough.
    expect(g.signInCalls, 0);
    expect(g.restoreCalls, 1);
    expect(find.byType(HomeTab), findsOneWidget);
  });

  testWidgets('…and offers another account, which the chooser then asks for', (
    tester,
  ) async {
    final g = TestGraph(hasVault: false)
      ..signInAs = const CloudAccount(
        email: 'new@example.com',
        kind: AccountKind.google,
      )
      ..cloudBackup = _vaultInDrive();
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    // The other account's Drive is empty.
    g.cloudBackup = null;
    await tester.tap(find.text('Use another Google account'));
    await tester.pumpAndSettle();
    expect(g.anotherAccountAsked, isTrue);
    expect(g.restoreCalls, 0);
    expect(g.keys.hasVault, isTrue);
    expect(find.text('Your photo and papers'), findsOneWidget);
  });

  testWidgets('a backup from before 2026-12-22 asks for the PIN its owner '
      'chose', (tester) async {
    final g = TestGraph(hasVault: false)
      ..cloudSecret = '482915'
      ..cloudBackup = _vaultInDrive(old: true);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('This backup was made by an older dokki'),
      findsOneWidget,
    );
    await tester.tap(find.text('Restore my files'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your vault PIN'), findsOneWidget);
    expect(g.restoreCalls, 0);
    // The wrong PIN comes back to this step with a reason.
    await enterPin(tester, '111111');
    expect(g.restoreCalls, 1);
    expect(find.text('Enter your vault PIN'), findsOneWidget);
    // Said over the pad: under it, a small phone would not show it.
    expect(
      tester.getRect(find.textContaining('didn’t open this vault')).bottom,
      lessThan(tester.getRect(find.byType(PinPad)).top),
    );
    await enterPin(tester, '482915');
    expect(g.restoreCalls, 2);
    expect(find.byType(HomeTab), findsOneWidget);
  });

  testWidgets('a vault made with recovery words still restores with them', (
    tester,
  ) async {
    final g = TestGraph(hasVault: false)
      ..cloudSecret = 'apple river stone cloud maple ember'
      ..cloudBackup = _vaultInDrive(old: true);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restore my files'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I have recovery words instead'));
    await tester.pumpAndSettle();
    // The page now asks for the words, once.
    expect(find.text('Six words, in order'), findsOneWidget);
    expect(find.text('Enter your vault PIN'), findsNothing);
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
    expect(find.byType(HomeTab), findsOneWidget);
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
    expect(find.text('Try again'), findsNothing);
    expect(g.keys.hasVault, isFalse);
  });

  testWidgets('with nothing in Drive the welcome offers only Google', (
    tester,
  ) async {
    final g = TestGraph(hasVault: false);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsNothing);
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
    expect(find.byType(HomeTab), findsOneWidget);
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
    expect(find.byType(HomeTab), findsOneWidget);
  });

  testWidgets('a changed screen lock: the Google account opens the vault', (
    tester,
  ) async {
    final g = TestGraph();
    g.keys.invalidated = true;
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(find.textContaining('screen lock changed'), findsOneWidget);
    expect(find.text('7'), findsNothing); // no PIN pad
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(g.recoverCalls, 1);
    expect(find.byType(HomeTab), findsOneWidget);
  });

  testWidgets('…the account without the backup: another one is asked for', (
    tester,
  ) async {
    final g = TestGraph()
      ..signInAs = _me
      ..recoverFailure = const RemoteObjectMissing('keyring');
    g.keys.invalidated = true;
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('There is no dokki backup in that account'),
      findsOneWidget,
    );
    g.recoverFailure = null;
    await tester.tap(find.text('Use another Google account'));
    await tester.pumpAndSettle();
    expect(g.anotherAccountAsked, isTrue);
    expect(g.recoverCalls, 2);
    expect(find.byType(HomeTab), findsOneWidget);
  });

  testWidgets('…a backup from before 2026-12-22: its PIN, once more', (
    tester,
  ) async {
    final g = TestGraph()..recoverFailure = const AuthenticationFailed(-1);
    g.keys.invalidated = true;
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your vault PIN'), findsOneWidget);
    await enterPin(tester, '111111');
    expect(find.textContaining('didn’t open this vault'), findsOneWidget);
    await enterPin(tester, '482915');
    expect(find.byType(HomeTab), findsOneWidget);
  });

  testWidgets('backgrounding keeps the vault open; the phone locking locks '
      'it', (tester) async {
    final g = TestGraph(unlocked: true);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(find.byType(HomeTab), findsOneWidget);
    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pump(const Duration(minutes: 10));
    [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
    expect(find.byType(HomeTab), findsOneWidget);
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
    expect(find.byType(HomeTab), findsNothing);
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
    // In front of the form kit, and once more under Recent.
    await tester.tap(find.widgetWithText(EntryCard, 'Passport photo'));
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
    expect(find.byType(HomeTab), findsNothing);
  });

  testWidgets('locking from the vault returns to the gate and waits', (
    tester,
  ) async {
    final g = TestGraph(unlocked: true);
    await tester.pumpWidget(app(g));
    await tester.pumpAndSettle();
    expect(find.byType(HomeTab), findsOneWidget);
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
