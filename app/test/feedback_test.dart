/// Failures and the backup speak one way everywhere (2026-12-02): what
/// happened, what is still safe, and the one thing that fixes it — and the
/// backup line always has its numbers.
library;

import 'package:dokki/bootstrap/app_boot.dart';
import 'package:dokki/core_ui/backup_copy.dart';
import 'package:dokki/core_ui/feedback.dart';
import 'package:dokki/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vault_app_core/vault_app_core.dart' show SyncStatus;
import 'package:vault_domain/vault_domain.dart';

void main() {
  final l = lookupAppLocalizations(const Locale('en'));

  /// A bare scaffold whose button shows [failure] the way the app does.
  Widget host(
    VaultFailure failure, {
    VoidCallback? onRetry,
    OpenSettings? openSettings,
  }) => MaterialApp(
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: const [Locale('en')],
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => showFailure(
            ScaffoldMessenger.of(context),
            context.l10n,
            failure,
            onRetry: onRetry,
            openSettings: openSettings,
          ),
          child: const Text('go'),
        ),
      ),
    ),
  );

  testWidgets('a full phone: what happened, nothing changed, and Free up '
      'space opens the storage settings', (tester) async {
    final opened = <SystemSettingsPage>[];
    await tester.pumpWidget(
      host(
        const InsufficientStorage(10, 1),
        openSettings: (page) async {
          opened.add(page);
          return true;
        },
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text(l.failureInsufficientStorageTitle), findsOneWidget);
    expect(find.text('Nothing in your vault was changed.'), findsOneWidget);
    await tester.tap(find.widgetWithText(SnackBarAction, 'Free up space'));
    await tester.pumpAndSettle();
    expect(opened, [SystemSettingsPage.storage]);
  });

  testWidgets('a retryable failure offers Retry only when there is something '
      'to run again', (tester) async {
    var retried = 0;
    await tester.pumpWidget(
      host(const StorageIoFailure('write'), onRetry: () => retried++),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SnackBarAction, 'Retry'));
    expect(retried, 1);

    await tester.pumpWidget(host(const StorageIoFailure('write')));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBarAction), findsNothing);
  });

  testWidgets('a failure message goes away by itself', (tester) async {
    await tester.pumpWidget(
      host(const StorageIoFailure('write'), onRetry: () {}),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  group('the backup line', () {
    final now = DateTime.utc(2026, 12, 2, 12);
    SyncStatus status({
      bool enabled = true,
      bool running = false,
      int pending = 0,
      DateTime? last,
      VaultFailure? error,
    }) => SyncStatus(
      enabled: enabled,
      running: running,
      pendingOps: pending,
      openConflicts: 0,
      lastCycleAt: last,
      lastError: error,
    );

    test('says how much waits and when the last backup was', () {
      final copy = describeBackup(
        l,
        status(pending: 3, last: now.subtract(const Duration(hours: 2))),
        now,
      );
      expect(copy.label, '3 changes waiting · last backup 2 h ago');
      expect(copy.tone, BackupTone.waiting);
    });

    test('offline: the changes wait, and Retry is the fix', () {
      final copy = describeBackup(
        l,
        status(pending: 1, error: const SyncTransportFailure()),
        now,
      );
      expect(copy.label, 'Offline. 1 change backs up when you’re back online.');
      expect(copy.fix, BackupFix.retry);
    });

    test('stuck on the user: tinted, with the fix when there is one', () {
      final signIn = describeBackup(
        l,
        status(error: const SyncAuthRequired()),
        now,
      );
      expect(signIn.tone, BackupTone.blocked);
      expect(signIn.fix, BackupFix.signIn);
      final full = describeBackup(
        l,
        status(error: const CloudQuotaExceeded()),
        now,
      );
      expect(full.label, 'Backup paused: your Google Drive is full');
      expect(full.fix, isNull);
    });

    test('up to date, off, and never yet', () {
      expect(
        describeBackup(l, status(last: now), now).label,
        'Backed up just now',
      );
      expect(
        describeBackup(l, status(enabled: false), now).label,
        'Backup off',
      );
      expect(describeBackup(l, status(), now).label, 'Not backed up yet');
    });
  });
}
