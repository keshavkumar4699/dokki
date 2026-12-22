/// The backup in one phrase (2026-12-02) — the same words on the home
/// screen's status line and in Settings, so the two never disagree.
///
/// It always gives the numbers: how many changes are waiting, when the
/// last backup was. When the backup is stuck it says why (offline, the
/// sign-in lapsed, Drive is full, keys changed on another phone) and, if
/// there is one, what fixes it ([BackupCopy.fix]).
library;

import 'package:flutter/material.dart';
import 'package:vault_app_core/vault_app_core.dart' show SyncStatus;
import 'package:vault_domain/vault_domain.dart';

import '../l10n/l10n.dart';
import 'widgets/common.dart' show relativeTime;

/// How the backup is doing, for the icon and colour beside the words.
enum BackupTone {
  /// Not turned on.
  off,

  /// Everything is up.
  ok,

  /// Running now.
  busy,

  /// Changes are waiting; it will catch up by itself.
  waiting,

  /// Stuck until the user does something.
  blocked,
}

/// What gets a stuck backup going again.
enum BackupFix {
  /// Sign in to Google again.
  signIn,

  /// Try now.
  retry,

  /// Bring this phone's keys up to date with an old dokki's PIN.
  mergeKeys,

  /// Back up to a different Google account.
  otherAccount,
}

final class BackupCopy {
  const BackupCopy(this.label, this.tone, {this.fix});

  final String label;
  final BackupTone tone;
  final BackupFix? fix;

  IconData get icon => switch (tone) {
    BackupTone.off => Icons.cloud_off_rounded,
    BackupTone.ok => Icons.cloud_done_rounded,
    BackupTone.busy => Icons.cloud_sync_rounded,
    BackupTone.waiting => Icons.cloud_queue_rounded,
    BackupTone.blocked => Icons.cloud_off_rounded,
  };

  Color colorOn(ColorScheme scheme) => switch (tone) {
    BackupTone.blocked => scheme.error,
    BackupTone.ok => scheme.tertiary,
    _ => scheme.onSurfaceVariant,
  };
}

/// What gets a backup stuck on [error] going again: sign in, bring the
/// keys up to date, or simply try again. `null` when only the user's
/// Drive can change (it is full).
BackupFix? backupFixFor(VaultFailure error) => switch (error) {
  SyncAuthRequired() => BackupFix.signIn,
  KeyEpochUnknown() => BackupFix.mergeKeys,
  AccountSwitchRefused(reason: AccountSwitchBlock.otherVault) =>
    BackupFix.otherAccount,
  CloudQuotaExceeded() => null,
  _ => BackupFix.retry,
};

BackupCopy describeBackup(
  AppLocalizations l,
  SyncStatus? status,
  DateTime now,
) {
  if (status == null || !status.enabled) {
    return BackupCopy(l.homeBackupOff, BackupTone.off);
  }
  final pending = status.pendingOps;
  final last = status.lastCycleAt;
  if (status.running) {
    return BackupCopy(l.backupRunning(pending), BackupTone.busy);
  }
  if (status.lastError case final error?) {
    final fix = backupFixFor(error);
    return switch (error) {
      SyncAuthRequired() => BackupCopy(
        l.backupNeedsSignIn,
        BackupTone.blocked,
        fix: fix,
      ),
      // No HTTP status: the request never got an answer — no connection.
      SyncTransportFailure(httpStatus: null) => BackupCopy(
        l.backupOffline(pending),
        BackupTone.waiting,
        fix: fix,
      ),
      CloudQuotaExceeded() => BackupCopy(
        l.backupDriveFull,
        BackupTone.blocked,
        fix: fix,
      ),
      KeyEpochUnknown() => BackupCopy(
        l.backupKeysChanged,
        BackupTone.blocked,
        fix: fix,
      ),
      AccountSwitchRefused(reason: AccountSwitchBlock.otherVault) => BackupCopy(
        l.failureSwitchOtherVaultTitle,
        BackupTone.blocked,
        fix: fix,
      ),
      _ => BackupCopy(l.backupFailed, BackupTone.waiting, fix: fix),
    };
  }
  if (pending > 0) {
    return BackupCopy(
      last == null
          ? l.backupWaitingFirst(pending)
          : l.backupWaiting(pending, relativeTime(l, last, now)),
      BackupTone.waiting,
    );
  }
  if (last == null) {
    return BackupCopy(l.backupNotYet, BackupTone.waiting);
  }
  // "Backed up just now", not "Backed up Just now".
  return BackupCopy(
    now.difference(last).inMinutes < 1
        ? l.backupJustNow
        : l.homeBackedUp(relativeTime(l, last, now)),
    BackupTone.ok,
  );
}
