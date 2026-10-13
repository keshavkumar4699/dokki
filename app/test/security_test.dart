/// Phase 9 surfaces: the clipboard fuse (sensitive copy, 30 s clear only
/// if still ours), the "keys were rotated elsewhere" path in Settings →
/// Sync (card → PIN + passphrase → merge → sync kicked), and the
/// allowlisted analytics events landing on the port.
library;

import 'package:dokki/core_ui/clipboard.dart';
import 'package:dokki/features/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app;
import 'support/fakes.dart';
import 'support/test_graph.dart';

void main() {
  group('clipboard fuse (§8.5)', () {
    testWidgets('clears after 30 s only if the clipboard is still ours', (
      tester,
    ) async {
      final clipboard = FakeClipboard();
      final fuse = ClipboardFuse(clipboard);
      addTearDown(fuse.dispose);
      await fuse.copy('apple river stone');
      expect(clipboard.current, 'apple river stone');
      expect(fuse.armed, isTrue);
      await tester.pump(const Duration(seconds: 29));
      expect(clipboard.current, 'apple river stone');
      await tester.pump(const Duration(seconds: 2));
      expect(clipboard.current, isNull);
      expect(clipboard.clears, 1);
      expect(fuse.armed, isFalse);

      // The user copied something else meanwhile: that is theirs.
      await fuse.copy('secret words');
      clipboard.current = 'a phone number';
      await tester.pump(const Duration(seconds: 31));
      expect(clipboard.current, 'a phone number');
      expect(clipboard.clears, 1);
    });

    testWidgets('a second copy re-arms the fuse', (tester) async {
      final clipboard = FakeClipboard();
      final fuse = ClipboardFuse(clipboard);
      addTearDown(fuse.dispose);
      await fuse.copy('first');
      await tester.pump(const Duration(seconds: 20));
      await fuse.copy('second');
      await tester.pump(const Duration(seconds: 20));
      // 40 s after the first copy, 20 s after the second: still there.
      expect(clipboard.current, 'second');
      await tester.pump(const Duration(seconds: 11));
      expect(clipboard.current, isNull);
    });

    testWidgets('the onboarding copy goes through the fuse', (tester) async {
      final g = TestGraph(hasVault: false)
        ..signInAs = const CloudAccount(
          email: 'me@example.com',
          kind: AccountKind.google,
        );
      await tester.pumpWidget(app(g));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(g.fakeClipboard.copied, hasLength(1));
      expect(g.fakeClipboard.copied.single.split(' '), hasLength(6));
      expect(find.textContaining('clears in 30 s'), findsOneWidget);
      await tester.pump(const Duration(seconds: 31));
      expect(g.fakeClipboard.current, isNull);
    });
  });

  group('keys rotated on another device', () {
    testWidgets('the sync card offers the merge; the words, then sync', (
      tester,
    ) async {
      final g = TestGraph(unlocked: true, signedIn: true);
      g.runner.failWith = const KeyEpochUnknown(2);
      await tester.pumpWidget(app(g));
      await tester.pumpAndSettle();
      // A cycle fails with the unknown epoch.
      await g.graph.sync.syncNow();
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      final card = find.text('Keys were rotated on another device');
      await tester.scrollUntilVisible(card, 200);
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(find.text('Update encryption keys'), findsOneWidget);

      // Wrong words: the sheet says so and stays.
      await tester.enterText(
        find.widgetWithText(TextField, 'Recovery passphrase'),
        'Apple River  Stone cloud maple wrong',
      );
      await tester.tap(find.text('Update keys'));
      await tester.pumpAndSettle();
      expect(find.text('Update encryption keys'), findsOneWidget);
      expect(g.mergeCalls, 1);

      // The right words (any case, any spacing): merged, sync continues.
      g.runner.failWith = null;
      final cyclesBefore = g.runner.calls;
      await tester.enterText(
        find.widgetWithText(TextField, 'Recovery passphrase'),
        'Apple River  Stone cloud maple ember',
      );
      await tester.tap(find.text('Update keys'));
      await tester.pumpAndSettle();
      expect(find.text('Update encryption keys'), findsNothing);
      expect(g.mergeCalls, 2);
      expect(find.textContaining('Keys updated'), findsOneWidget);
      expect(g.runner.calls, greaterThan(cyclesBefore));
    });
  });

  group('analytics allowlist (§8.5)', () {
    test('events carry no payload: the enum is the whole contract', () {
      for (final event in VaultEvent.values) {
        expect(event.name, isNot(contains(' ')));
      }
      expect(VaultEvent.values, hasLength(5));
    });

    testWidgets('a completed sync cycle is reported', (tester) async {
      final g = TestGraph(unlocked: true, signedIn: true);
      await tester.pumpWidget(app(g));
      await tester.pumpAndSettle();
      await g.graph.sync.syncNow();
      expect(g.analytics.events, contains(VaultEvent.syncCycleCompleted));
    });
  });
}
