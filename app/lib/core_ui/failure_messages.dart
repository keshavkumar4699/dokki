/// `VaultFailure` → user-facing copy (§12.4). Exhaustive: adding a failure
/// subtype without a message here is a compile error, which is the point.
/// Never shows `e.toString()`, a path, or a cause.
library;

import 'package:flutter/material.dart';
import 'package:vault_domain/vault_domain.dart';

import '../bootstrap/providers.dart';
import '../l10n/l10n.dart';

final class FailureCopy {
  const FailureCopy({required this.title, required this.detail, this.action});

  final String title;
  final String detail;

  /// A short verb for the primary button, when the user can do something.
  final String? action;
}

FailureCopy describeFailure(AppLocalizations l, VaultFailure failure) =>
    switch (failure) {
      InvalidAsset() => FailureCopy(
        title: l.failureInvalidAssetTitle,
        detail: l.failureInvalidAssetDetail,
      ),
      CorruptFile() => FailureCopy(
        title: l.failureCorruptFileTitle,
        detail: l.failureCorruptFileDetail,
      ),
      UnsupportedFormat() => FailureCopy(
        title: l.failureUnsupportedFormatTitle,
        detail: l.failureUnsupportedFormatDetail,
        action: l.failureActionChooseAnother,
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
        ),
        KeyUnavailableReason.keystoreInvalidated => FailureCopy(
          title: l.failureKeystoreInvalidatedTitle,
          detail: l.failureKeystoreInvalidatedDetail,
          action: l.failureActionRecover,
        ),
        KeyUnavailableReason.biometricChanged => FailureCopy(
          title: l.failureBiometricChangedTitle,
          detail: l.failureBiometricChangedDetail,
        ),
        KeyUnavailableReason.noDeviceLock => FailureCopy(
          title: l.failureNoDeviceLockTitle,
          detail: l.failureNoDeviceLockDetail,
          action: l.failureActionOpenSettings,
        ),
        KeyUnavailableReason.hardwareFailure => FailureCopy(
          title: l.failureHardwareFailureTitle,
          detail: l.failureHardwareFailureDetail,
        ),
      },
      KeyRotationFailed() => FailureCopy(
        title: l.failureKeyRotationFailedTitle,
        detail: l.failureKeyRotationFailedDetail,
      ),
      KeyEpochUnknown() => FailureCopy(
        title: l.failureKeyEpochUnknownTitle,
        detail: l.failureKeyEpochUnknownDetail,
      ),
      InsufficientStorage() => FailureCopy(
        title: l.failureInsufficientStorageTitle,
        detail: l.failureInsufficientStorageDetail,
        action: l.failureActionFreeUpSpace,
      ),
      StorageIoFailure() => FailureCopy(
        title: l.failureStorageIoTitle,
        detail: l.failureStorageIoDetail,
        action: l.failureActionRetry,
      ),
      DatabaseFailure() => FailureCopy(
        title: l.failureDatabaseTitle,
        detail: l.failureDatabaseDetail,
        action: l.failureActionRetry,
      ),
      MigrationFailed() => FailureCopy(
        title: l.failureMigrationFailedTitle,
        detail: l.failureMigrationFailedDetail,
      ),
      InvalidExportDimensions() => FailureCopy(
        title: l.failureInvalidExportDimensionsTitle,
        detail: l.failureInvalidExportDimensionsDetail,
      ),
      SizeUnattainable() => FailureCopy(
        title: l.failureSizeUnattainableTitle,
        detail: l.failureSizeUnattainableDetail,
      ),
      PdfGenerationFailed() => FailureCopy(
        title: l.failurePdfGenerationFailedTitle,
        detail: l.failurePdfGenerationFailedDetail,
      ),
      ImageProcessingFailed() => FailureCopy(
        title: l.failureImageProcessingFailedTitle,
        detail: l.failureImageProcessingFailedDetail,
      ),
      SyncAuthRequired() => FailureCopy(
        title: l.failureSyncAuthRequiredTitle,
        detail: l.failureSyncAuthRequiredDetail,
        action: l.failureActionSignIn,
      ),
      SyncTransportFailure() => FailureCopy(
        title: l.failureSyncTransportTitle,
        detail: l.failureSyncTransportDetail,
      ),
      CloudRateLimited() => FailureCopy(
        title: l.failureCloudRateLimitedTitle,
        detail: l.failureCloudRateLimitedDetail,
      ),
      CloudQuotaExceeded() => FailureCopy(
        title: l.failureCloudQuotaExceededTitle,
        detail: l.failureCloudQuotaExceededDetail,
      ),
      RemoteObjectMissing() => FailureCopy(
        title: l.failureRemoteObjectMissingTitle,
        detail: l.failureRemoteObjectMissingDetail,
      ),
      RemoteObjectTampered() => FailureCopy(
        title: l.failureRemoteObjectTamperedTitle,
        detail: l.failureRemoteObjectTamperedDetail,
      ),
      VersionConflict() => FailureCopy(
        title: l.failureVersionConflictTitle,
        detail: l.failureVersionConflictDetail,
        action: l.failureActionReview,
      ),
      SyncRequiresUpgrade() => FailureCopy(
        title: l.failureSyncRequiresUpgradeTitle,
        detail: l.failureSyncRequiresUpgradeDetail,
      ),
      OperationCancelled() => FailureCopy(
        title: l.failureCancelledTitle,
        detail: l.failureCancelledDetail,
      ),
      OperationInterrupted() => FailureCopy(
        title: l.failureInterruptedTitle,
        detail: l.failureInterruptedDetail,
      ),
      // There is no app PIN: the only secret dokki checks itself is the
      // recovery passphrase (the phone checks its own lock).
      AuthenticationFailed() => FailureCopy(
        title: l.failureWrongPassphraseTitle,
        detail: l.restoreWrongWords,
      ),
    };

/// Unwraps Riverpod's `AsyncError` back into copy.
FailureCopy describeError(AppLocalizations l, Object error) => switch (error) {
  VaultFailureException(:final failure) => describeFailure(l, failure),
  _ => FailureCopy(
    title: l.failureUnknownTitle,
    detail: l.failureUnknownDetail,
    action: l.failureActionRetry,
  ),
};

/// Shows a failure as a floating snackbar with optional action.
void showFailureSnack(
  BuildContext context,
  VaultFailure failure, {
  VoidCallback? onAction,
}) {
  final l = context.l10n;
  final copy = describeFailure(l, failure);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l.failureSnack(copy.title, copy.detail)),
        action: copy.action != null && onAction != null
            ? SnackBarAction(label: copy.action!, onPressed: onAction)
            : null,
      ),
    );
}
