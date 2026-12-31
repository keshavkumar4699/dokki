/// `VaultFailure` → user-facing copy (§12.4). Exhaustive: adding a failure
/// subtype without a message here is a compile error, which is the point.
/// Never shows `e.toString()`, a path, or a cause.
///
/// Every failure says three things (2026-12-02): what happened (`title`,
/// `detail`), whether the user's documents are safe (`safe`) — in a vault
/// that is the first worry — and, where there is one, the way out (`fix`,
/// with its button label `action`). `feedback.dart` shows them.
library;

import 'package:vault_domain/vault_domain.dart';

import '../bootstrap/providers.dart' show VaultFailureException;
import '../l10n/l10n.dart';

/// The way out of a failure, as one button.
enum FailureFix {
  /// Run the same thing again (the caller supplies it).
  retry,

  /// The phone has no screen lock: its security settings.
  openSecuritySettings,

  /// The phone is full: its storage settings.
  freeUpSpace,

  /// The backup's Google sign-in lapsed.
  signIn,

  /// The vault is locked.
  unlock,

  /// The phone's screen lock changed: the Google account the vault backs
  /// up to sets the key up again.
  recover,

  /// Two devices disagreed: look at both.
  review,

  /// That file cannot be used: pick another.
  chooseAnother,
}

final class FailureCopy {
  const FailureCopy({
    required this.title,
    required this.detail,
    this.action,
    this.fix,
    this.safe,
  });

  final String title;
  final String detail;

  /// A short verb for the primary button, when the user can do something.
  final String? action;

  /// What that button does.
  final FailureFix? fix;

  /// The reassurance: what is still safe (nothing changed, the original is
  /// untouched, everything is on this phone). `null` when there is nothing
  /// honest to promise.
  final String? safe;
}

FailureCopy describeFailure(AppLocalizations l, VaultFailure failure) =>
    switch (failure) {
      InvalidAsset() => FailureCopy(
        title: l.failureInvalidAssetTitle,
        detail: l.failureInvalidAssetDetail,
        safe: l.failureSafeNothingChanged,
      ),
      CorruptFile() => FailureCopy(
        title: l.failureCorruptFileTitle,
        detail: l.failureCorruptFileDetail,
        action: l.failureActionChooseAnother,
        fix: FailureFix.chooseAnother,
        safe: l.failureSafeNothingChanged,
      ),
      UnsupportedFormat() => FailureCopy(
        title: l.failureUnsupportedFormatTitle,
        detail: l.failureUnsupportedFormatDetail,
        action: l.failureActionChooseAnother,
        fix: FailureFix.chooseAnother,
        safe: l.failureSafeNothingChanged,
      ),
      MissingVersion() => FailureCopy(
        title: l.failureMissingVersionTitle,
        detail: l.failureMissingVersionDetail,
      ),
      BlobNotDownloaded() => FailureCopy(
        title: l.failureBlobNotDownloadedTitle,
        detail: l.failureBlobNotDownloadedDetail,
      ),
      VersionNotRematerializable() => FailureCopy(
        title: l.failureVersionNotRematerializableTitle,
        detail: l.failureVersionNotRematerializableDetail,
      ),
      EntryInvariantViolated() => FailureCopy(
        title: l.failureEntryInvariantViolatedTitle,
        detail: l.failureEntryInvariantViolatedDetail,
      ),
      EncryptionFailed() => FailureCopy(
        title: l.failureEncryptionFailedTitle,
        detail: l.failureEncryptionFailedDetail,
        action: l.failureActionRetry,
        fix: FailureFix.retry,
        safe: l.failureSafeNothingChanged,
      ),
      DecryptionFailed(:final tamperSuspected) =>
        tamperSuspected
            ? FailureCopy(
                title: l.failureIntegrityFailedTitle,
                detail: l.failureIntegrityFailedDetail,
              )
            : FailureCopy(
                title: l.failureDecryptionFailedTitle,
                detail: l.failureDecryptionFailedDetail,
              ),
      KeyUnavailable(:final reason) => switch (reason) {
        KeyUnavailableReason.vaultLocked => FailureCopy(
          title: l.failureVaultLockedTitle,
          detail: l.failureVaultLockedDetail,
          action: l.failureActionUnlock,
          fix: FailureFix.unlock,
          safe: l.failureSafeEncrypted,
        ),
        KeyUnavailableReason.keystoreInvalidated => FailureCopy(
          title: l.failureKeystoreInvalidatedTitle,
          detail: l.failureKeystoreInvalidatedDetail,
          action: l.failureActionRecover,
          fix: FailureFix.recover,
          safe: l.failureSafeEncrypted,
        ),
        KeyUnavailableReason.biometricChanged => FailureCopy(
          title: l.failureBiometricChangedTitle,
          detail: l.failureBiometricChangedDetail,
          safe: l.failureSafeEncrypted,
        ),
        KeyUnavailableReason.noDeviceLock => FailureCopy(
          title: l.failureNoDeviceLockTitle,
          detail: l.failureNoDeviceLockDetail,
          action: l.failureActionOpenSettings,
          fix: FailureFix.openSecuritySettings,
        ),
        KeyUnavailableReason.hardwareFailure => FailureCopy(
          title: l.failureHardwareFailureTitle,
          detail: l.failureHardwareFailureDetail,
        ),
      },
      KeyRotationFailed() => FailureCopy(
        title: l.failureKeyRotationFailedTitle,
        detail: l.failureKeyRotationFailedDetail,
        safe: l.failureSafeEncrypted,
      ),
      KeyEpochUnknown() => FailureCopy(
        title: l.failureKeyEpochUnknownTitle,
        detail: l.failureKeyEpochUnknownDetail,
      ),
      InsufficientStorage() => FailureCopy(
        title: l.failureInsufficientStorageTitle,
        detail: l.failureInsufficientStorageDetail,
        action: l.failureActionFreeUpSpace,
        fix: FailureFix.freeUpSpace,
        safe: l.failureSafeNothingChanged,
      ),
      StorageIoFailure() => FailureCopy(
        title: l.failureStorageIoTitle,
        detail: l.failureStorageIoDetail,
        action: l.failureActionRetry,
        fix: FailureFix.retry,
        safe: l.failureSafeNothingChanged,
      ),
      DatabaseFailure() => FailureCopy(
        title: l.failureDatabaseTitle,
        detail: l.failureDatabaseDetail,
        action: l.failureActionRetry,
        fix: FailureFix.retry,
        safe: l.failureSafeNothingChanged,
      ),
      MigrationFailed() => FailureCopy(
        title: l.failureMigrationFailedTitle,
        detail: l.failureMigrationFailedDetail,
      ),
      InvalidExportDimensions() => FailureCopy(
        title: l.failureInvalidExportDimensionsTitle,
        detail: l.failureInvalidExportDimensionsDetail,
        safe: l.failureSafeOriginal,
      ),
      SizeUnattainable() => FailureCopy(
        title: l.failureSizeUnattainableTitle,
        detail: l.failureSizeUnattainableDetail,
        safe: l.failureSafeOriginal,
      ),
      PdfGenerationFailed() => FailureCopy(
        title: l.failurePdfGenerationFailedTitle,
        detail: l.failurePdfGenerationFailedDetail,
        action: l.failureActionRetry,
        fix: FailureFix.retry,
        safe: l.failureSafeOriginal,
      ),
      ImageProcessingFailed() => FailureCopy(
        title: l.failureImageProcessingFailedTitle,
        detail: l.failureImageProcessingFailedDetail,
        action: l.failureActionRetry,
        fix: FailureFix.retry,
        safe: l.failureSafeOriginal,
      ),
      // Nothing to try again: it takes another photo.
      NobodyInPicture() => FailureCopy(
        title: l.failureNobodyInPictureTitle,
        detail: l.failureNobodyInPictureDetail,
        safe: l.failureSafeOriginal,
      ),
      SyncAuthRequired() => FailureCopy(
        title: l.failureSyncAuthRequiredTitle,
        detail: l.failureSyncAuthRequiredDetail,
        action: l.failureActionSignIn,
        fix: FailureFix.signIn,
        safe: l.failureSafeOnPhone,
      ),
      SyncTransportFailure() => FailureCopy(
        title: l.failureSyncTransportTitle,
        detail: l.failureSyncTransportDetail,
        action: l.failureActionRetry,
        fix: FailureFix.retry,
        safe: l.failureSafeOnPhone,
      ),
      CloudRateLimited() => FailureCopy(
        title: l.failureCloudRateLimitedTitle,
        detail: l.failureCloudRateLimitedDetail,
        safe: l.failureSafeOnPhone,
      ),
      CloudQuotaExceeded() => FailureCopy(
        title: l.failureCloudQuotaExceededTitle,
        detail: l.failureCloudQuotaExceededDetail,
        safe: l.failureSafeOnPhone,
      ),
      RemoteObjectMissing() => FailureCopy(
        title: l.failureRemoteObjectMissingTitle,
        detail: l.failureRemoteObjectMissingDetail,
        safe: l.failureSafeOnPhone,
      ),
      RemoteObjectTampered() => FailureCopy(
        title: l.failureRemoteObjectTamperedTitle,
        detail: l.failureRemoteObjectTamperedDetail,
        safe: l.failureSafeOnPhone,
      ),
      VersionConflict() => FailureCopy(
        title: l.failureVersionConflictTitle,
        detail: l.failureVersionConflictDetail,
        action: l.failureActionReview,
        fix: FailureFix.review,
        safe: l.failureSafeNothingChanged,
      ),
      AccountSwitchRefused(:final reason) => switch (reason) {
        AccountSwitchBlock.filesOnlyInCloud => FailureCopy(
          title: l.failureSwitchFilesTitle,
          detail: l.failureSwitchFilesDetail,
          safe: l.failureSafeOnPhone,
        ),
        AccountSwitchBlock.otherVault => FailureCopy(
          title: l.failureSwitchOtherVaultTitle,
          detail: l.failureSwitchOtherVaultDetail,
          safe: l.failureSafeOnPhone,
        ),
      },
      SyncRequiresUpgrade() => FailureCopy(
        title: l.failureSyncRequiresUpgradeTitle,
        detail: l.failureSyncRequiresUpgradeDetail,
        safe: l.failureSafeOnPhone,
      ),
      OperationCancelled() => FailureCopy(
        title: l.failureCancelledTitle,
        detail: l.failureCancelledDetail,
        safe: l.failureSafeNothingChanged,
      ),
      OperationInterrupted() => FailureCopy(
        title: l.failureInterruptedTitle,
        detail: l.failureInterruptedDetail,
        action: l.failureActionRetry,
        fix: FailureFix.retry,
        safe: l.failureSafeNothingChanged,
      ),
      // The phone checks its own lock; the only secret dokki ever checks
      // is the PIN (or words) of a backup made before 2026-12-22.
      AuthenticationFailed() => FailureCopy(
        title: l.failureWrongPassphraseTitle,
        detail: l.restoreWrongPin,
      ),
    };

/// [describeFailure] for signing in and looking for the backup: there is no
/// backup running that would "go on by itself" yet, so being offline is
/// said plainly.
FailureCopy describeSignInFailure(AppLocalizations l, VaultFailure failure) {
  final copy = describeFailure(l, failure);
  return failure is SyncTransportFailure
      ? FailureCopy(title: copy.title, detail: l.failureOfflineDetail)
      : copy;
}

/// Unwraps Riverpod's `AsyncError` back into copy.
FailureCopy describeError(AppLocalizations l, Object error) => switch (error) {
  VaultFailureException(:final failure) => describeFailure(l, failure),
  _ => FailureCopy(
    title: l.failureUnknownTitle,
    detail: l.failureUnknownDetail,
    action: l.failureActionRetry,
    fix: FailureFix.retry,
  ),
};
