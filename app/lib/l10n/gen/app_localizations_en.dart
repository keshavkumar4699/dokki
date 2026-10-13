// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'dokki';

  @override
  String get bootFailureKeystoreTitle => 'This phone can’t protect a vault';

  @override
  String get bootFailureKeystoreBody =>
      'dokki keeps its master key in the phone’s secure hardware (Android Keystore), and this device did not answer. Rather than store your documents with weaker protection, dokki will not start. Restarting the phone sometimes helps; if it does not, this device is not supported.';

  @override
  String get bootFailureDevVaultTitle => 'This vault came from a test build';

  @override
  String get bootFailureDevVaultBody =>
      'The vault on this phone was made by a development version of dokki, which does not use the secure hardware. The released app will not open it. Clear dokki’s storage in Android settings to start fresh, or restore from your Google Drive backup with your six recovery words.';

  @override
  String get bootFailureUnexpectedTitle => 'dokki couldn’t start';

  @override
  String get bootFailureUnexpectedBody =>
      'Something went wrong while opening the app. Nothing in your vault has been changed. Close dokki and open it again.';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageFollowPhone => 'Phone’s language';

  @override
  String languageFollowPhoneCurrent(String language) {
    return 'Phone’s language ($language)';
  }

  @override
  String get languageMachineTranslated =>
      'Translations other than English were machine-assisted. If something reads oddly, the English wording is the reference.';

  @override
  String get commonBack => 'Back';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonCopy => 'Copy';

  @override
  String get onboardingTagline =>
      'A vault for the documents you can’t afford to lose or leak.';

  @override
  String get onboardingPointEncrypted =>
      'Everything is encrypted before it touches storage.';

  @override
  String get onboardingPointBackup =>
      'An encrypted backup goes to your own Google Drive.';

  @override
  String get onboardingPointKeys =>
      'Your keys are yours. dokki cannot read your vault.';

  @override
  String get onboardingLookingForBackup =>
      'Looking for a backup in Google Drive…';

  @override
  String get onboardingRestoreMyVault => 'Restore my vault';

  @override
  String get onboardingContinueWithGoogle => 'Continue with Google';

  @override
  String get onboardingRestoreNote =>
      'Your six recovery words open it; nothing else can.';

  @override
  String get onboardingGoogleNote =>
      'Your Google account says where the encrypted backup goes. dokki and Google both only ever see ciphertext.';

  @override
  String get onboardingBackupFoundTitle => 'Backup found';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return '$account · vault created $date. Your six recovery words open it.';
  }

  @override
  String get restoreChip => 'Restore from Google Drive';

  @override
  String get restoreWordsTitle => 'Your six recovery words';

  @override
  String get restoreWordsBody =>
      'The words you wrote down when the vault was created. They are the only thing that can open the sealed keyring in your Drive — dokki cannot, and neither can Google.';

  @override
  String get restoreWordsLabel => 'Six words, in order';

  @override
  String get restoreWordsAlwaysEnglish =>
      'The words are in English, whatever language dokki is set to.';

  @override
  String get restoreWordsNext =>
      'Next, confirm it’s you with your phone’s fingerprint, face or screen lock.';

  @override
  String get restoreNoVault =>
      'No dokki vault was found in this Google account’s Drive.';

  @override
  String get restoreWrongWords =>
      'Those words did not open the vault. Check the six words and their order.';

  @override
  String get restoringTitle => 'Restoring from Drive…';

  @override
  String get restoringSubtitle =>
      'Signing in, fetching the sealed keyring, unwrapping your key.';

  @override
  String get passphraseChip => 'Recovery passphrase';

  @override
  String get passphraseTitle => 'Write these six words down';

  @override
  String get passphraseBody =>
      'If this phone is lost or reset, or its screen lock changes, this passphrase is the only way back into your vault. dokki cannot recover it for you.';

  @override
  String get passphraseAlwaysEnglish =>
      'The words are always English, whatever language dokki is in — write them exactly as shown.';

  @override
  String get passphraseCopied => 'Copied. The clipboard clears in 30 s.';

  @override
  String get passphraseWrittenDown =>
      'I’ve written these words down somewhere safe.';

  @override
  String get passphraseCreateVault => 'Create vault';

  @override
  String get failureInvalidAssetTitle => 'That didn’t work';

  @override
  String get failureInvalidAssetDetail =>
      'The item couldn’t be saved as requested.';

  @override
  String get failureCorruptFileTitle => 'File unreadable';

  @override
  String get failureCorruptFileDetail =>
      'This image’s data is damaged and can’t be opened.';

  @override
  String get failureUnsupportedFormatTitle => 'Unsupported image';

  @override
  String get failureUnsupportedFormatDetail =>
      'Pick a JPEG, PNG or WebP image.';

  @override
  String get failureMissingVersionTitle => 'Version not found';

  @override
  String get failureMissingVersionDetail =>
      'That version no longer exists in this vault.';

  @override
  String get failureBlobNotDownloadedTitle => 'Still downloading';

  @override
  String get failureBlobNotDownloadedDetail =>
      'This was added on another device and its file has not arrived here yet. Sync, then try again.';

  @override
  String get failureVersionNotRematerializableTitle =>
      'Can’t rebuild this version';

  @override
  String get failureVersionNotRematerializableDetail =>
      'Its edits included a step that can’t be replayed, so the original bytes are gone. Other versions are unaffected.';

  @override
  String get failureEntryInvariantViolatedTitle => 'Not allowed here';

  @override
  String get failureEntryInvariantViolatedDetail =>
      'That change would leave the item in an invalid state.';

  @override
  String get failureEncryptionFailedTitle => 'Couldn’t encrypt';

  @override
  String get failureEncryptionFailedDetail => 'Nothing was saved. Try again.';

  @override
  String get failureIntegrityFailedTitle => 'Integrity check failed';

  @override
  String get failureIntegrityFailedDetail =>
      'This file was modified outside dokki and will not be shown.';

  @override
  String get failureDecryptionFailedTitle => 'Couldn’t decrypt';

  @override
  String get failureDecryptionFailedDetail =>
      'The vault key can’t open this file.';

  @override
  String get failureVaultLockedTitle => 'Vault is locked';

  @override
  String get failureVaultLockedDetail => 'Unlock to continue.';

  @override
  String get failureKeystoreInvalidatedTitle => 'Device key was reset';

  @override
  String get failureKeystoreInvalidatedDetail =>
      'Use your recovery passphrase to restore access.';

  @override
  String get failureBiometricChangedTitle => 'Biometrics changed';

  @override
  String get failureBiometricChangedDetail =>
      'This phone’s security settings changed, which removed its key for dokki. Use your recovery passphrase.';

  @override
  String get failureNoDeviceLockTitle => 'Set a screen lock first';

  @override
  String get failureNoDeviceLockDetail =>
      'dokki needs a device PIN, pattern or password to protect keys.';

  @override
  String get failureHardwareFailureTitle => 'Secure hardware unavailable';

  @override
  String get failureHardwareFailureDetail =>
      'This device can’t unlock the vault right now.';

  @override
  String get failureKeyRotationFailedTitle => 'Key rotation didn’t finish';

  @override
  String get failureKeyRotationFailedDetail =>
      'Your data is still readable with the previous key.';

  @override
  String get failureKeyEpochUnknownTitle =>
      'Keys were rotated on another device';

  @override
  String get failureKeyEpochUnknownDetail =>
      'Enter your PIN and recovery passphrase in Settings → Sync to bring this phone’s keys up to date.';

  @override
  String get failureInsufficientStorageTitle => 'Not enough space';

  @override
  String get failureInsufficientStorageDetail =>
      'Free up storage on this device, then try again.';

  @override
  String get failureStorageIoTitle => 'Storage error';

  @override
  String get failureStorageIoDetail => 'The file couldn’t be written or read.';

  @override
  String get failureDatabaseTitle => 'Database error';

  @override
  String get failureDatabaseDetail => 'The change wasn’t recorded.';

  @override
  String get failureMigrationFailedTitle => 'Upgrade failed';

  @override
  String get failureMigrationFailedDetail =>
      'The vault database couldn’t be upgraded. Nothing was lost.';

  @override
  String get failureInvalidExportDimensionsTitle => 'Invalid export size';

  @override
  String get failureInvalidExportDimensionsDetail =>
      'Check the width, height and margins.';

  @override
  String get failureSizeUnattainableTitle => 'Can’t reach that file size';

  @override
  String get failureSizeUnattainableDetail =>
      'Even at the lowest quality the result is larger than the limit. Allow downscaling or raise the limit.';

  @override
  String get failurePdfGenerationFailedTitle => 'PDF failed';

  @override
  String get failurePdfGenerationFailedDetail =>
      'One of the pages couldn’t be rendered.';

  @override
  String get failureImageProcessingFailedTitle => 'Edit failed';

  @override
  String get failureImageProcessingFailedDetail =>
      'The image operation couldn’t be applied. Nothing was changed.';

  @override
  String get failureSyncAuthRequiredTitle => 'Sign in again';

  @override
  String get failureSyncAuthRequiredDetail => 'Google Drive access expired.';

  @override
  String get failureSyncTransportTitle => 'Network problem';

  @override
  String get failureSyncTransportDetail =>
      'Sync will resume when you’re back online.';

  @override
  String get failureCloudRateLimitedTitle => 'Slowing down';

  @override
  String get failureCloudRateLimitedDetail =>
      'Google Drive asked us to wait. Sync will retry on its own.';

  @override
  String get failureCloudQuotaExceededTitle => 'Drive is full';

  @override
  String get failureCloudQuotaExceededDetail =>
      'Uploads are paused until space is freed in Google Drive.';

  @override
  String get failureRemoteObjectMissingTitle => 'Missing in Drive';

  @override
  String get failureRemoteObjectMissingDetail =>
      'A synced file was deleted from Drive. It will be re-uploaded.';

  @override
  String get failureRemoteObjectTamperedTitle => 'Drive file rejected';

  @override
  String get failureRemoteObjectTamperedDetail =>
      'A synced file failed its integrity check and was quarantined.';

  @override
  String get failureVersionConflictTitle => 'Edited on two devices';

  @override
  String get failureVersionConflictDetail =>
      'Both versions were kept. Choose which one to show.';

  @override
  String get failureSyncRequiresUpgradeTitle => 'Update dokki';

  @override
  String get failureSyncRequiresUpgradeDetail =>
      'Another device wrote data this version can’t read yet.';

  @override
  String get failureCancelledTitle => 'Cancelled';

  @override
  String get failureCancelledDetail => 'Nothing was changed.';

  @override
  String get failureInterruptedTitle => 'Interrupted';

  @override
  String get failureInterruptedDetail => 'It will resume automatically.';

  @override
  String get failureUnknownTitle => 'Something went wrong';

  @override
  String get failureUnknownDetail => 'Please try again.';

  @override
  String get failureWrongPassphraseTitle => 'Wrong recovery words';

  @override
  String get failureActionChooseAnother => 'Choose another';

  @override
  String get failureActionRetry => 'Retry';

  @override
  String get failureActionUnlock => 'Unlock';

  @override
  String get failureActionRecover => 'Recover';

  @override
  String get failureActionOpenSettings => 'Open settings';

  @override
  String get failureActionFreeUpSpace => 'Free up space';

  @override
  String get failureActionSignIn => 'Sign in';

  @override
  String get failureActionReview => 'Review';

  @override
  String failureSnack(String title, String detail) {
    return '$title — $detail';
  }

  @override
  String entryTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'Photo',
      'id': 'ID',
      'signature': 'Signature',
      'thumbprint': 'Thumbprint',
      'document': 'Document',
      'other': 'Item',
    });
    return '$_temp0';
  }

  @override
  String entryTypePlural(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'Photos',
      'id': 'IDs',
      'signature': 'Signatures',
      'thumbprint': 'Thumbprints',
      'document': 'Documents',
      'other': 'Items',
    });
    return '$_temp0';
  }

  @override
  String entryTypeHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'A passport photo, a headshot, anything single-image.',
      'id': 'Front and back of a card, edited together.',
      'signature': 'Your signature on white, ready to place on forms.',
      'thumbprint':
          'Ink your thumb, press it on plain white paper, then photograph it from straight above in good light. dokki cleans it up into a crisp impression.',
      'document': 'Multi-page: add pages, reorder, export as one PDF later.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String entryUntitled(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'Untitled photo',
      'id': 'Untitled ID',
      'signature': 'Untitled signature',
      'thumbprint': 'Untitled thumbprint',
      'document': 'Untitled document',
      'other': 'Untitled',
    });
    return '$_temp0';
  }

  @override
  String entryPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String entrySideCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sides',
      one: '1 side',
    );
    return '$_temp0';
  }

  @override
  String get homeLockNow => 'Lock now';

  @override
  String get homeSettings => 'Settings';

  @override
  String get homeEmptyTitle => 'Your vault is empty';

  @override
  String get homeEmptyMessage =>
      'Add a photo, an ID, a signature, a thumbprint or a document. Everything is encrypted the moment it arrives.';

  @override
  String homeEmptyFiltered(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'No photos yet',
      'id': 'No IDs yet',
      'signature': 'No signatures yet',
      'thumbprint': 'No thumbprints yet',
      'document': 'No documents yet',
      'other': 'Nothing yet',
    });
    return '$_temp0';
  }

  @override
  String get homeAdd => 'Add';

  @override
  String get homeNoMatches => 'No matches';

  @override
  String get homeNoMatchesMessage => 'Try a different search.';

  @override
  String get homeSearchHint => 'Search titles';

  @override
  String get homeFilterAll => 'All';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonRetry => 'Retry';

  @override
  String get addSheetTitle => 'Add to vault';

  @override
  String get addSheetSaving => 'Encrypting and saving…';

  @override
  String get sourceCamera => 'Camera';

  @override
  String get sourceGallery => 'Gallery';

  @override
  String get unlockEncryptedChip => 'Encrypted on this device';

  @override
  String get unlockTitle => 'dokki is locked';

  @override
  String get unlockButton => 'Unlock';

  @override
  String get unlockPromptTitle => 'Unlock dokki';

  @override
  String get unlockPromptSubtitle =>
      'Use your fingerprint, face or screen lock';

  @override
  String get unlockKeyInvalidated =>
      'This phone’s screen lock changed, so its key for dokki was removed. Enter your six recovery words to set it up again.';

  @override
  String get unlockReasonUser =>
      'Your documents stay sealed until you unlock with your fingerprint, face or screen lock.';

  @override
  String get unlockReasonPlatform => 'Locked when the screen turned off.';

  @override
  String get openingVault => 'Opening your vault…';

  @override
  String get openingTryAgain => 'Try again';

  @override
  String get openingLock => 'Lock';

  @override
  String get timeJustNow => 'Just now';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
      one: '1 min ago',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h ago',
      one: '1 h ago',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'Yesterday';

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonShare => 'Share';

  @override
  String get commonSaveToDownloads => 'Save to Downloads';

  @override
  String get detailAddPages => 'Add pages';

  @override
  String get detailAddTheBack => 'Add the back';

  @override
  String detailPagesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages added.',
      one: 'Page added.',
    );
    return '$_temp0';
  }

  @override
  String get detailBackAdded => 'Back added.';

  @override
  String get detailRemovePageTitle => 'Remove this page?';

  @override
  String get detailRemovePageBody =>
      'It goes to the vault’s trash and is purged after 180 days.';

  @override
  String get detailRemove => 'Remove';

  @override
  String detailDeleteTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'Delete this photo?',
      'id': 'Delete this ID?',
      'signature': 'Delete this signature?',
      'thumbprint': 'Delete this thumbprint?',
      'document': 'Delete this document?',
      'other': 'Delete this item?',
    });
    return '$_temp0';
  }

  @override
  String get detailDeleteBody =>
      'It disappears from the vault now and is purged for good after 180 days, so an offline device can still catch up.';

  @override
  String get detailDeletedTitle => 'This item was deleted';

  @override
  String get detailDeletedMessage => 'It is no longer in the vault.';

  @override
  String get detailEditDetails => 'Edit details';

  @override
  String get detailActionEdit => 'Edit';

  @override
  String get detailActionHistory => 'History';

  @override
  String get detailActionExport => 'Export';

  @override
  String get detailActionAddPage => 'Add page';

  @override
  String get detailActionAddBack => 'Add back';

  @override
  String get detailSectionDetails => 'Details';

  @override
  String get detailSectionPages => 'Pages';

  @override
  String get detailSectionRecentExports => 'Recent exports';

  @override
  String detailAddedUpdated(String added, String updated) {
    return 'Added $added · Updated $updated';
  }

  @override
  String get slotFront => 'Front';

  @override
  String get slotBack => 'Back';

  @override
  String slotPageOf(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String exportStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'CANCELLED': 'cancelled',
      'FAILED': 'failed',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportAgain => 'Export again';

  @override
  String get exportKeptUntilToday => 'kept until today';

  @override
  String get exportKeptUntilTomorrow => 'kept until tomorrow';

  @override
  String exportKeptForDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kept for $count more days',
    );
    return '$_temp0';
  }

  @override
  String exportPaperName(String paper) {
    String _temp0 = intl.Intl.selectLogic(paper, {
      'A5': 'A5',
      'LETTER': 'Letter',
      'LEGAL': 'Legal',
      'CUSTOM': 'Custom size',
      'other': 'A4',
    });
    return '$_temp0';
  }

  @override
  String exportPurposePdf(String layout, String paper) {
    String _temp0 = intl.Intl.selectLogic(layout, {
      'sideBySide': '$paper PDF, side by side',
      'vertical': '$paper PDF, stacked',
      'grid': '$paper PDF, 4 per page',
      'flow': '$paper PDF, card size',
      'tile': '$paper PDF, print sheet',
      'other': '$paper PDF',
    });
    return '$_temp0';
  }

  @override
  String get exportPurposeLossless => 'Lossless PNG';

  @override
  String exportPurposeEmail(String size) {
    return 'Email-friendly (≈$size)';
  }

  @override
  String get presetFullQuality => 'Full quality';

  @override
  String get presetA4Pdf => 'A4 PDF (print-ready)';

  @override
  String get warnTargetSizeMissed =>
      'Couldn’t get within 10% of the requested size; this is the closest.';

  @override
  String get warnQualityFloorReached =>
      'Compressed to the quality floor to get here.';

  @override
  String get warnUpscaledBeyondSource =>
      'Larger than the original — it was upscaled.';

  @override
  String get warnSourceEvicted =>
      'This version was rebuilt from its edit history first.';

  @override
  String get warnAspectRatioAdjusted => 'The aspect ratio was changed to fit.';

  @override
  String get warnSourceChanged =>
      'The exact version was gone; the current one was used instead.';

  @override
  String get warnSuboptimalDpi => 'Lower than print resolution for that size.';

  @override
  String get warnDimensionsReducedForSize =>
      'Scaled down to fit the size you set — same shape, fewer pixels.';

  @override
  String get warnBelowMinimumSize =>
      'Couldn’t reach the minimum size you set; this is the largest the source supports.';

  @override
  String get commonSave => 'Save';

  @override
  String get commonClose => 'Close';

  @override
  String get commonReset => 'Reset';

  @override
  String get editTitle => 'Edit';

  @override
  String get editUndo => 'Undo';

  @override
  String get editPreviewUnavailable => 'Preview unavailable';

  @override
  String get editHintIdle =>
      'Edits show here first. Nothing changes until you save.';

  @override
  String editHintPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count edits pending. Save makes one new version; the current one stays in history.',
      one:
          '1 edit pending. Save makes one new version; the current one stays in history.',
    );
    return '$_temp0';
  }

  @override
  String get editToolStraighten => 'Straighten';

  @override
  String get editToolCrop => 'Crop';

  @override
  String get editToolRotate => 'Rotate';

  @override
  String get editToolReduceNoise => 'Reduce noise';

  @override
  String get editToolFilter => 'Filter';

  @override
  String get editToolBackdrop => 'Backdrop';

  @override
  String get editDenoiseSubtitle =>
      'Smooths sensor grain while keeping edges and text sharp.';

  @override
  String denoiseStrength(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'light': 'Light',
      'medium': 'Medium',
      'strong': 'Strong',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editFilterSubtitle => 'The looks document scanners use.';

  @override
  String get editApplyFilter => 'Apply filter';

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'Magic color',
      'lighten': 'Lighten',
      'grayscale': 'Grayscale',
      'blackAndWhite': 'Black & white',
      'thumbImpression': 'Thumb impression',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String filterHint(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'Brighter, punchier colours and sharper text.',
      'lighten': 'Lifts a dim photo of a page.',
      'grayscale': 'Drops the colour, keeps the shading.',
      'blackAndWhite': 'Crisp black on white, like a fax.',
      'thumbImpression':
          'Dark ridges on pure white, cropped square around the print.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editBackdropSubtitle =>
      'Finds the person, removes everything behind them and paints the colour you pick in its place — a cluttered room goes too. Runs on the phone; the photo is not uploaded anywhere.';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'Light blue',
      'white': 'White',
      'offWhite': 'Off-white',
      'grey': 'Grey',
      'red': 'Red',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editReplaceBackground => 'Replace background';

  @override
  String get editChipRotated => 'Rotated';

  @override
  String get editChipCropped => 'Cropped';

  @override
  String get editChipStraightened => 'Straightened';

  @override
  String editChipDenoised(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'light': 'Denoised (light)',
      'medium': 'Denoised (medium)',
      'strong': 'Denoised (strong)',
      'other': 'Denoised',
    });
    return '$_temp0';
  }

  @override
  String editChipBackdrop(String color) {
    return 'Backdrop: $color';
  }

  @override
  String get editSaving => 'Saving…';

  @override
  String editSavingOf(int done, int total) {
    return 'Saving $done of $total…';
  }

  @override
  String get editSavedOne => 'Saved. The previous version is kept in history.';

  @override
  String editSavedAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Saved to all $count pages. The previous versions are kept in history.',
    );
    return '$_temp0';
  }

  @override
  String editSavedAllSides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Saved to all $count sides. The previous versions are kept in history.',
    );
    return '$_temp0';
  }

  @override
  String editSavedSomePages(int done, int total, int failed, String reason) {
    return 'Saved to $done of $total pages; $failed could not take it ($reason).';
  }

  @override
  String editSavedSomeSides(int done, int total, int failed, String reason) {
    return 'Saved to $done of $total sides; $failed could not take it ($reason).';
  }

  @override
  String get editApplyAllPagesTitle => 'Apply to all pages?';

  @override
  String editApplyAllPagesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The same edits become a new version of each of the $count pages.',
    );
    return '$_temp0';
  }

  @override
  String get editApplyBothSidesTitle => 'Apply to both sides?';

  @override
  String get editApplyBothSidesBody =>
      'The same edits become a new version of the other side too.';

  @override
  String get editThisPageOnly => 'This page only';

  @override
  String get editThisSideOnly => 'This side only';

  @override
  String editAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count pages',
    );
    return '$_temp0';
  }

  @override
  String get editBothSides => 'Both sides';

  @override
  String get editDiscardTitle => 'Discard the edits?';

  @override
  String get editDiscardBody => 'Nothing has been saved yet.';

  @override
  String get editKeepEditing => 'Keep editing';

  @override
  String get editDiscard => 'Discard';

  @override
  String get cropFree => 'Free';

  @override
  String get cropHint => 'Drag the corners, or pick a shape to lock it.';

  @override
  String get cropSquare => 'Square';

  @override
  String get cropA4Page => 'A4 page';

  @override
  String printSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passport': 'Passport 35 × 45',
      'stamp': 'Stamp 20 × 25',
      'visa': 'Visa 2 × 2 in',
      'square': 'Square 1:1',
      'postcard': 'Postcard 4 × 6 in',
      'formBox': 'Form box 35 × 15',
      'wide': 'Wide 50 × 20',
      'cheque': 'Cheque 60 × 15',
      'impression': 'Impression 25 × 25',
      'small': 'Small 20 × 20',
      'box': 'Box 35 × 35',
      'card': 'Card 85.6 × 54',
      'halfCard': 'Half card 43 × 54',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get cornerTitle => 'Adjust corners';

  @override
  String get cornerAuto => 'Auto';

  @override
  String get cornerNotConvex =>
      'The corners must not cross: keep the shape convex.';

  @override
  String get cornerNothingFound =>
      'Couldn’t find the edges automatically — drag the corners onto the document.';

  @override
  String get cornerDrag => 'Drag the corners onto the document’s edges.';

  @override
  String get historyExplain =>
      'The original is kept forever. Recent edits keep their pixels; older ones keep their recipe and are rebuilt on demand.';

  @override
  String get historyOriginal => 'Original';

  @override
  String get historyDownloading => 'Downloading from Drive';

  @override
  String get historyRebuilds => 'Rebuilds on demand';

  @override
  String get historyUnavailable => 'Unavailable';

  @override
  String get historyCurrent => 'Current';

  @override
  String opName(String op) {
    String _temp0 = intl.Intl.selectLogic(op, {
      'crop': 'Crop',
      'perspective': 'Straighten',
      'rotate': 'Rotate',
      'brightness': 'Brightness',
      'contrast': 'Contrast',
      'exposure': 'Exposure',
      'sharpen': 'Sharpen',
      'denoise': 'Reduce noise',
      'resize': 'Resize',
      'filter': 'Filter',
      'background': 'Backdrop',
      'other': 'Edit',
    });
    return '$_temp0';
  }

  @override
  String get detailsFieldTitle => 'Title';

  @override
  String get detailsFieldNote => 'Note';

  @override
  String get detailsFieldTags => 'Tags';

  @override
  String get detailsTagsHelper => 'Separate with commas';

  @override
  String get commonDone => 'Done';

  @override
  String get downloadsUnavailable => 'This device has no Downloads folder.';

  @override
  String downloadsSaved(String name) {
    return 'Saved to Downloads: $name';
  }

  @override
  String dimensionMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'source': 'Original size',
      'common': 'Common sizes',
      'pixels': 'Pixels',
      'cm': 'Centimeters',
      'inch': 'Inches',
      'ratio': 'Ratio',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ratioPreset(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'square': 'Square 1:1',
      'portrait34': 'Portrait 3:4',
      'landscape43': 'Landscape 4:3',
      'portrait23': 'Portrait 2:3',
      'widescreen916': 'Widescreen 9:16',
      'passport': 'Passport photo',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportTitle => 'Export';

  @override
  String get exportSubtitle => 'The file leaves the vault when you share it.';

  @override
  String get exportKeepTitle => 'Keep the file for 7 days';

  @override
  String get exportKeepSubtitle =>
      'Share it again from the history without re-exporting. It stays encrypted in the vault.';

  @override
  String get exportPagesNone => 'Pick at least one page.';

  @override
  String exportPagesOne(int total) {
    return '1 of $total pages · JPEG, PNG or PDF';
  }

  @override
  String exportPagesSome(int count, int total) {
    return '$count of $total pages · PDF';
  }

  @override
  String get exportPages => 'Pages';

  @override
  String get exportAllPages => 'All pages';

  @override
  String get exportPaper => 'Paper';

  @override
  String get exportLayout => 'Layout';

  @override
  String get exportPortrait => 'Portrait';

  @override
  String get exportLandscape => 'Landscape';

  @override
  String get exportPerPage => 'Per page';

  @override
  String get exportPerPageCard => 'Card';

  @override
  String get exportPerPageSide => '2 side';

  @override
  String get exportPerPageStack => '2 stack';

  @override
  String exportEachCopyPrints(String size) {
    return 'Each copy prints $size.';
  }

  @override
  String exportCopyPrintsAtShape(int width, int height, String name) {
    return 'At this image’s shape each copy prints $width × $height mm. Crop to $name in Edit for an exact fit.';
  }

  @override
  String get exportPrintSize => 'Print size';

  @override
  String get exportFitPage => 'Fit page';

  @override
  String get exportCopies => 'Copies';

  @override
  String get exportDimensions => 'Dimensions';

  @override
  String get exportPickSize => 'Pick a size.';

  @override
  String exportSizeAtDpi(String size, int dpi, int width, int height) {
    return '$size at $dpi dpi — $width × $height px.';
  }

  @override
  String get exportLongEdge => 'Long edge (px)';

  @override
  String get exportWidth => 'Width';

  @override
  String get exportHeight => 'Height';

  @override
  String get exportDpi => 'DPI';

  @override
  String get exportNeedWidthOrHeight => 'Enter a width or a height (or both).';

  @override
  String get exportSizeRange => 'Size range';

  @override
  String get exportMinKb => 'Min (KB)';

  @override
  String get exportNoFloor => 'No floor';

  @override
  String get exportMaxKb => 'Max (KB)';

  @override
  String get exportNoCeiling => 'No ceiling';

  @override
  String get exportRangeInvalid =>
      'The minimum must not be larger than the maximum.';

  @override
  String get exportRangeBestEffort =>
      'Best effort: compression may land a little outside this range if the content can’t reach it exactly.';

  @override
  String get footerTitle => 'Footer under the photo';

  @override
  String get footerSubtitle =>
      'Printed in the band below each copy, the way a form asks for it.';

  @override
  String get footerName => 'Name';

  @override
  String get footerNameHint => 'Leave empty for the date alone';

  @override
  String get footerAddDate => 'Add today’s date';

  @override
  String get footerBandNote =>
      'The line sits in a 6 mm band under the picture; the picture keeps the print size you chose.';

  @override
  String get footerLatinOnly =>
      'The printed footer uses Latin letters only. Type the name in English letters (A–Z) so it prints correctly.';

  @override
  String presetName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'full': 'Full quality',
      'a4pdf': 'A4 PDF (print-ready)',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String presetHint(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'a4pdf':
          'One A4 page per scan; an ID lands front and back at card size, like a photocopy.',
      'other': 'Best for printing and records.',
    });
    return '$_temp0';
  }

  @override
  String get exportExporting => 'Exporting';

  @override
  String get exportReadyTitle => 'Ready to share';

  @override
  String get exportLeavesUnencrypted =>
      'Leaves the vault unencrypted when shared';

  @override
  String get exportKeptSevenDays => 'Kept for 7 days';

  @override
  String get exportStageChecking => 'Checking the request…';

  @override
  String get exportStagePages => 'Finding the pages…';

  @override
  String get exportStagePreparing => 'Decrypting and preparing…';

  @override
  String get exportStageSizing => 'Finding the right size…';

  @override
  String get exportStageEncoding => 'Encoding…';

  @override
  String get exportStageSealing => 'Sealing the result…';

  @override
  String get exportStageRecording => 'Recording…';

  @override
  String get settingsSecurity => 'Security';

  @override
  String settingsModifiedDevice(String signals) {
    return 'This device shows signs of being modified ($signals). An unlocked vault on a compromised device cannot be protected.';
  }

  @override
  String get settingsDevKeysTitle => 'Development build: software keys';

  @override
  String get settingsDevKeysBody =>
      'Keys are derived from your PIN in software. Data is encrypted at rest, but a stolen database could be brute-forced offline. The Keystore-backed build removes this.';

  @override
  String get settingsHardwareKeysTitle => 'Hardware-backed keys';

  @override
  String get settingsHardwareKeysBody =>
      'Your master key is bound to this device’s secure hardware and your PIN.';

  @override
  String get settingsAutoLock => 'Auto-lock';

  @override
  String get settingsAutoLockScreenOff =>
      'Locks when your phone’s screen turns off';

  @override
  String get settingsRotateKeys => 'Rotate encryption keys';

  @override
  String get settingsRotateKeysIdle =>
      'New master key; every file is re-wrapped to it';

  @override
  String settingsRotateKeysRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Re-wrapping files to the new key: $count left. The vault stays usable meanwhile.',
    );
    return '$_temp0';
  }

  @override
  String get settingsLockNow => 'Lock now';

  @override
  String get settingsStorage => 'Storage';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsDevice(String id) {
    return 'Device $id';
  }

  @override
  String get settingsLicenses => 'Open-source licenses';

  @override
  String get settingsPrivacyNote =>
      'dokki runs no server and collects no data. Nothing leaves this phone unless you connect Google Drive, and then only encrypted.';

  @override
  String get storageMeasuring => 'Measuring…';

  @override
  String get storageVault => 'Vault storage';

  @override
  String storageBreakdown(
    String documents,
    String thumbnails,
    String exports,
    String sync,
  ) {
    return 'Documents $documents · thumbnails $thumbnails · exports $exports · sync $sync';
  }

  @override
  String storageTotal(String total) {
    return 'Total $total';
  }

  @override
  String storageTotalFree(String total, String free) {
    return 'Total $total · $free free';
  }

  @override
  String get storageNearlyFull =>
      'Storage is nearly full. Thumbnails shrink first; new imports pause until there is room.';

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncConnect => 'Connect Google Drive';

  @override
  String get syncConnectBody =>
      'Encrypted sync to your own Drive. Everything leaves this device already sealed — Google sees ciphertext, never content.';

  @override
  String get syncConnected => 'Google Drive connected';

  @override
  String get syncSyncing => 'Syncing…';

  @override
  String syncPendingConflicts(int pending, int conflicts) {
    return '$pending pending · $conflicts conflicts';
  }

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending',
    );
    return '$_temp0';
  }

  @override
  String syncConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conflicts to review',
      one: '1 conflict to review',
    );
    return '$_temp0';
  }

  @override
  String get syncWaitingFirst => 'Waiting for the first sync';

  @override
  String syncUpToDate(String when) {
    return 'Up to date · last synced $when';
  }

  @override
  String get syncKeysRotatedTitle => 'Keys were rotated on another device';

  @override
  String get syncKeysRotatedBody =>
      'Enter your PIN and recovery passphrase to update this phone’s keys. Sync waits until then.';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncNowBody => 'Uploads every change right away.';

  @override
  String get syncDisconnect => 'Disconnect';

  @override
  String get syncDisconnectBody =>
      'The sealed data in Drive stays; this device stops syncing.';

  @override
  String get keysFieldPassphrase => 'Recovery passphrase';

  @override
  String get mergeKeysTitle => 'Update encryption keys';

  @override
  String get mergeKeysBody =>
      'Another device rotated the vault’s keys. Your recovery passphrase opens the new keys from Drive, and your phone’s lock seals them to this phone. Nothing is downloaded or changed until then.';

  @override
  String get mergeKeysUpToDate => 'Keys were already up to date.';

  @override
  String get mergeKeysUpdated => 'Keys updated. Sync continues.';

  @override
  String get mergeKeysUpdating => 'Updating…';

  @override
  String get mergeKeysUpdate => 'Update keys';

  @override
  String get mergeKeysNotNow => 'Not now';

  @override
  String get rotateKeysBody =>
      'A new master key is created and the vault follows it at once. Your files are then re-wrapped to it in the background (their contents are not re-encrypted); the old key stays readable until that finishes. Your recovery passphrase is checked first.';

  @override
  String get rotateKeysDone =>
      'Keys rotated. Files are being re-wrapped in the background.';

  @override
  String get rotateKeysRotating => 'Rotating…';

  @override
  String get rotateKeysRotate => 'Rotate keys';
}
