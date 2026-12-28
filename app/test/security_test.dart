/// Phase 9 surfaces: the clipboard fuse (sensitive copy, 30 s clear only
/// if still ours), the "keys were rotated elsewhere by an older dokki"
/// path in Settings (card → that vault's PIN → merge → sync kicked), and
/// the allowlisted analytics events landing on the port.
library;

import 'package:dokki/core_ui/clipboard.dart';
import 'package:dokki/features/settings/settings_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_domain/vault_domain.dart';

import 'lock_gate_test.dart' show app, enterPin;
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

    testWidgets('a number for a form has time to get there', (tester) async {
      final clipboard = FakeClipboard();
      final fuse = ClipboardFuse(clipboard);
      addTearDown(fuse.dispose);
      await fuse.copy('99887766', clearAfter: ClipboardFuse.forForms);
      await tester.pump(const Duration(seconds: 119));
      expect(clipboard.current, '99887766');
      await tester.pump(const Duration(seconds: 2));
      expect(clipboard.current, isNull);
    });

    testWidgets('what was due in the background goes when the user is back', (
      tester,
    ) async {
      final g = TestGraph(unlocked: true);
      await tester.pumpWidget(app(g));
      await tester.pumpAndSettle();
      final clipboard = g.fakeClipboard;
      final states = tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await g.boot.clipboard.copy('99887766');
      clipboard.hidden = true;
      states
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(minutes: 5));
      expect(clipboard.current, '99887766');

      clipboard.hidden = false;
      states
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(clipboard.current, isNull);
      expect(g.boot.clipboard.armed, isFalse);

      // Something else the user copied since is theirs, then too.
      await g.boot.clipboard.copy('55443322');
      clipboard.current = 'a phone number';
      await tester.pump(const Duration(minutes: 1));
      states
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(clipboard.current, 'a phone number');
      expect(g.boot.clipboard.armed, isFalse);
    });
  });

  group('keys rotated on another device', () {
    testWidgets('the sync card offers the merge; the PIN, then sync', (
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
      expect(find.byType(SettingsTab), findsOneWidget);
      expect(find.text('Keys were rotated on another device'), findsOneWidget);
      await tester.ensureVisible(find.text('Update keys'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update keys'));
      await tester.pumpAndSettle();
      expect(find.text('Update encryption keys'), findsOneWidget);

      // A wrong PIN: the sheet says so and stays.
      await enterPin(tester, '482916');
      expect(find.text('Update encryption keys'), findsOneWidget);
      expect(find.textContaining('didn’t open this vault'), findsOneWidget);
      expect(g.mergeCalls, 1);

      // The right one: merged, sync continues.
      g.runner.failWith = null;
      final cyclesBefore = g.runner.calls;
      await enterPin(tester, '482915');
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
