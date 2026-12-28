/// Taking things back (2026-12-02): a delete, a removed person or a move
/// shows at once, with Undo, and the removal itself waits out the Undo —
/// so Undo is exact, leaving the app ends the window, and a lock inside
/// it keeps the item.
library;

import 'package:dokki/features/vault_list/entry_card.dart';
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

  Future<bool> deleted(EntryId id) async =>
      unwrap(await g.repo.findEntry(id)).isDeleted;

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

  Future<void> menu(WidgetTester tester, String item) async {
    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text(item).last);
    await tester.pumpAndSettle();
  }

  /// Opens [title] and deletes it from its menu (no dialog: Undo is the
  /// way back).
  Future<void> deleteFromDetail(WidgetTester tester, String title) async {
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
    await menu(tester, 'Delete');
  }

  testWidgets('with large text Undo stands under the message, and works', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final lease = await entry('Lease');
    await start(tester);
    await tester.tap(find.text('Lease'));
    await tester.pumpAndSettle();
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await tester.pumpAndSettle();
    await menu(tester, 'Delete');

    expect(
      tester.getRect(find.text('Undo')).top,
      greaterThanOrEqualTo(tester.getRect(find.text('ID deleted')).bottom),
    );
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('ID deleted'), findsNothing);
    // Home is long with words this large.
    await tester.scrollUntilVisible(
      find.widgetWithText(EntryCard, 'Lease'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(await deleted(lease.id), isFalse);
  });

  testWidgets('a delete hides the item at once; Undo brings it back and '
      'nothing was deleted', (tester) async {
    final lease = await entry('Lease');
    await start(tester);
    await deleteFromDetail(tester, 'Lease');

    // Back on the home screen, without it, and told so.
    expect(find.text('ID deleted'), findsOneWidget);
    expect(find.text('Lease'), findsNothing);
    expect(await deleted(lease.id), isFalse);

    await tester.tap(find.widgetWithText(SnackBarAction, 'Undo'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(EntryCard, 'Lease'), findsOneWidget);
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(await deleted(lease.id), isFalse);
  });

  testWidgets('without Undo the delete happens when the message goes', (
    tester,
  ) async {
    final lease = await entry('Lease');
    await start(tester);
    await deleteFromDetail(tester, 'Lease');
    expect(await deleted(lease.id), isFalse);

    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.text('ID deleted'), findsNothing);
    expect(await deleted(lease.id), isTrue);
    expect(find.text('Lease'), findsNothing);
  });

  testWidgets('the next message ends the previous Undo: that delete happens', (
    tester,
  ) async {
    final lease = await entry('Lease');
    final pan = await entry('PAN card');
    await start(tester);
    await deleteFromDetail(tester, 'Lease');
    await deleteFromDetail(tester, 'PAN card');
    await tester.pump();
    expect(await deleted(lease.id), isTrue);
    expect(await deleted(pan.id), isFalse);
    // The one still showing can be taken back.
    await tester.tap(find.widgetWithText(SnackBarAction, 'Undo'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(EntryCard, 'PAN card'), findsOneWidget);
    expect(find.text('Lease'), findsNothing);
  });

  testWidgets('leaving the app ends the Undo window', (tester) async {
    final lease = await entry('Lease');
    await start(tester);
    await deleteFromDetail(tester, 'Lease');
    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pump();
    await tester.pump();
    expect(await deleted(lease.id), isTrue);
    [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
  });

  testWidgets('a lock inside the Undo window keeps the item', (tester) async {
    final lease = await entry('Lease');
    await start(tester);
    await deleteFromDetail(tester, 'Lease');
    g.keys.promptAnswer = false; // nobody answers the unlock prompt
    g.phoneLocked.add(null);
    await tester.pumpAndSettle();
    expect(find.text('dokki is locked'), findsOneWidget);
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(await deleted(lease.id), isFalse);
  });

  testWidgets('a move into a person’s folder says where, and Undo moves it '
      'back', (tester) async {
    final asha = unwrap(await g.graph.folders.create(name: 'Asha'));
    final lease = await entry('Lease');
    await start(tester);
    await tester.tap(find.text('Lease'));
    await tester.pumpAndSettle();
    await menu(tester, 'Move to folder');
    await tester.tap(find.text('Asha').last);
    await tester.pumpAndSettle();

    expect(find.text('Moved to Asha’s folder.'), findsOneWidget);
    expect(unwrap(await g.repo.findEntry(lease.id)).folderId, asha.id);
    await tester.tap(find.widgetWithText(SnackBarAction, 'Undo'));
    await tester.pumpAndSettle();
    expect(unwrap(await g.repo.findEntry(lease.id)).folderId, isNull);
  });

  testWidgets('a removed person can be taken back, items and all', (
    tester,
  ) async {
    final asha = unwrap(await g.graph.folders.create(name: 'Asha'));
    final passport = await entry('Passport', folderId: asha.id);
    await start(tester);
    await tester.tap(find.byTooltip('People'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Asha'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete person'));
    await tester.pumpAndSettle();
    // Back on People, without her.
    expect(find.text('Asha'), findsNothing);

    await tester.tap(find.widgetWithText(SnackBarAction, 'Undo'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(unwrap(await g.graph.folders.watch().first), hasLength(1));
    expect(find.text('Asha'), findsWidgets);
    // Her passport is filed under her again.
    expect(unwrap(await g.repo.findEntry(passport.id)).folderId, asha.id);
  });
}
