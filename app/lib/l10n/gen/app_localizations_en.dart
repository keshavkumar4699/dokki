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
      'The vault on this phone was made by a development version of dokki, which does not use the secure hardware. The released app will not open it. Clear dokki’s storage in Android settings to start fresh, or restore from your Google Drive backup.';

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
  String get onboardingLookingForBackup =>
      'Looking for a backup in Google Drive…';

  @override
  String get onboardingRestoreMyVault => 'Restore my files';

  @override
  String get onboardingContinueWithGoogle => 'Continue with Google';

  @override
  String get onboardingGoogleNote =>
      'Everything is encrypted, then backed up to your own Google Drive. The same account brings it back on any phone, so keep that account safe.';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return 'Your files are backed up in $account, since $date.';
  }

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
  String get restoringTitle => 'Restoring from Drive…';

  @override
  String get restoringSubtitle =>
      'Signing in, fetching the sealed keyring, unwrapping your key.';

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
      'Continue with Google to open your vault again.';

  @override
  String get failureBiometricChangedTitle => 'Biometrics changed';

  @override
  String get failureBiometricChangedDetail =>
      'This phone’s security settings changed, which removed its key for dokki. Continue with Google to set it up again.';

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
      'An older dokki on another phone changed the keys. Enter that vault’s PIN in Settings to go on.';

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
  String get failureNobodyInPictureTitle => 'Nobody found in this photo';

  @override
  String get failureNobodyInPictureDetail =>
      'A backdrop needs a photo of a person, with the face and shoulders in view.';

  @override
  String get failureSyncAuthRequiredTitle => 'Sign in again';

  @override
  String get failureSyncAuthRequiredDetail => 'Google Drive access expired.';

  @override
  String get failureSwitchFilesTitle => 'Some files are only in Drive';

  @override
  String get failureSwitchFilesDetail =>
      'Tap Back up now and let them download to this phone, then switch accounts.';

  @override
  String get failureSwitchOtherVaultTitle => 'That account holds another vault';

  @override
  String get failureSwitchOtherVaultDetail =>
      'It already backs up a different dokki vault. Pick another account so the two never mix.';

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
  String get failureWrongPassphraseTitle => 'Wrong PIN';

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
          'Ink your thumb, press it on plain white paper, then photograph it from straight above in good light. Edit → Filter → Sharpen makes it crisp.',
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
      'Tap + to add a photo, an ID or a document. Everything is encrypted the moment it arrives.';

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
  String get homeFilterAll => 'All';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonRetry => 'Retry';

  @override
  String get sourceCamera => 'Camera';

  @override
  String get sourceGallery => 'Gallery';

  @override
  String get sourcePdf => 'PDF';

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
      'This phone’s screen lock changed, so Android removed dokki’s key. Continue with the Google account you back up to, and everything opens again.';

  @override
  String get unlockReasonUser =>
      'Your documents stay sealed until you unlock with your fingerprint, face or screen lock.';

  @override
  String get unlockReasonPlatform => 'Locked when your phone locked.';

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
  String get detailRemove => 'Remove';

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
  String get detailSectionDetails => 'Details';

  @override
  String get detailSectionPages => 'Pages';

  @override
  String get detailSectionRecentExports => 'Recent exports';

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
  String get editToolFilter => 'Filter';

  @override
  String get editToolBackdrop => 'Backdrop';

  @override
  String adjustTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'brightness': 'Brightness',
      'contrast': 'Contrast',
      'exposure': 'Exposure',
      'highlights': 'Highlights',
      'shadows': 'Shadows',
      'color': 'Color',
      'warmth': 'Warmth',
      'sharpness': 'Sharpness',
      'other': 'Adjust',
    });
    return '$_temp0';
  }

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'original': 'Original',
      'magicColor': 'Magic color',
      'magicCard': 'Magic color',
      'noShadow': 'No shadow',
      'lighten': 'Lighten',
      'grayscale': 'Grayscale',
      'blackAndWhite': 'Black & white',
      'boldPrint': 'Bold print',
      'inkSaver': 'Ink saver',
      'cleanInk': 'Clean ink',
      'blackInk': 'Black ink',
      'blueInk': 'Blue ink',
      'sharpen': 'Sharpen',
      'auto': 'Auto',
      'bright': 'Bright',
      'vivid': 'Vivid',
      'crisp': 'Crisp',
      'warm': 'Warm',
      'cool': 'Cool',
      'monochrome': 'Black & white',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String editUseOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Use on all $count pages',
    );
    return '$_temp0';
  }

  @override
  String get editUseOnBothSides => 'Use on both sides';

  @override
  String editOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'On all $count pages',
    );
    return '$_temp0';
  }

  @override
  String get editOnBothSides => 'On both sides';

  @override
  String get editBefore => 'Before';

  @override
  String get editBeforeHint => 'Hold to see the picture as it was';

  @override
  String get editBackdropSubtitle =>
      'Finds the person, removes everything behind them and paints the colour you pick in its place. Runs on the phone; the photo is not uploaded anywhere.';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'Light blue',
      'white': 'White',
      'offWhite': 'Off-white',
      'grey': 'Grey',
      'red': 'Red',
      'own': 'Own colour',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get backdropTouchUp => 'Erase or restore';

  @override
  String get backdropRemove => 'Remove';

  @override
  String get backdropWorking => 'Finding the person…';

  @override
  String get brushErase => 'Erase';

  @override
  String get brushRestore => 'Restore';

  @override
  String get brushSize => 'Brush size';

  @override
  String get brushWhole => 'Show the whole picture';

  @override
  String get brushEraseHint =>
      'Paint over what should go. Two fingers zoom in.';

  @override
  String get brushRestoreHint =>
      'Paint over what is missing: it shows faintly. Two fingers zoom in.';

  @override
  String get eraserAll => 'Everything';

  @override
  String get eraserAllHint =>
      'Paint over what should go: clean paper takes its place. Two fingers zoom in.';

  @override
  String get eraserStains => 'Only stains';

  @override
  String get eraserStainsHint =>
      'Paint over a stain: it goes, the writing stays. Two fingers zoom in.';

  @override
  String get editChipRotated => 'Rotated';

  @override
  String get editChipCropped => 'Cropped';

  @override
  String get editChipStraightened => 'Straightened';

  @override
  String editChipBackdrop(String color) {
    return 'Backdrop: $color';
  }

  @override
  String get editChipTouchedUp => 'Cut-out corrected';

  @override
  String get editSaving => 'Saving…';

  @override
  String editSavingOf(int done, int total) {
    return 'Saving $done of $total…';
  }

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
      'impression': 'Impression 30 × 30',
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
      'adjust': 'Adjustments',
      'erase': 'Erase',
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
  String downloadsSavedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files saved to Downloads',
    );
    return '$_temp0';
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
  String get exportImagesTitle => 'Separate images';

  @override
  String get exportImagesHintSides =>
      'Front and back as two JPG files, compressed, at their original size.';

  @override
  String exportImagesHintPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pages as $count JPG files, compressed, at their original size.',
    );
    return '$_temp0';
  }

  @override
  String exportImagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images',
      one: '1 image',
    );
    return '$_temp0';
  }

  @override
  String exportImageOf(int index, int total) {
    return 'Image $index of $total';
  }

  @override
  String get exportKeepTitle => 'Keep the file for 7 days';

  @override
  String get exportKeepSubtitle =>
      'Share it again from the history without re-exporting. It stays encrypted in the vault.';

  @override
  String get exportPagesNone => 'Pick at least one page.';

  @override
  String exportPagesOne(int total) {
    return '1 of $total pages · JPG or PDF';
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
  String get exportPerPageSide => '2 side by side';

  @override
  String get exportPerPageStack => '2 stacked';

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
      'Keys are kept in software, not in the phone’s secure hardware. This build is for testing, not for real documents.';

  @override
  String get settingsHardwareKeysTitle => 'Hardware-backed keys';

  @override
  String get settingsHardwareKeysBody =>
      'On this phone, the key to your files is kept by its secure hardware and opens only with your fingerprint, face or screen lock.';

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
  String get settingsStorage => 'Storage';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsDevice(String id) {
    return 'Device $id';
  }

  @override
  String get settingsPrivacyNote =>
      'dokki runs no server: nothing is sent to us. Files leave this phone only when you share or save them, or encrypted, to your own Google Drive.';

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
  String get syncConnect => 'Back up to Google Drive';

  @override
  String get syncConnectBody =>
      'Encrypted copies of everything go to your own Drive. The same Google account brings them back on any phone.';

  @override
  String get syncConnected => 'Google Drive connected';

  @override
  String get syncSwitchAccount => 'Change';

  @override
  String get syncSwitchTitle => 'Back up to another account?';

  @override
  String syncSwitchBody(String email) {
    return 'Pick the Google account to back up to. The whole vault uploads there from the start; the backup in $email is left as it is.';
  }

  @override
  String get syncSwitchBodyUnknown =>
      'Pick the Google account to back up to. The whole vault uploads there from the start; the old backup is left as it is.';

  @override
  String get syncSwitchChoose => 'Choose account';

  @override
  String syncSwitchedTo(String email) {
    return 'Backing up to $email';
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
  String get syncKeysRotatedTitle => 'Keys were rotated on another device';

  @override
  String get syncKeysRotatedBody =>
      'An older dokki on another phone changed them. Enter that vault’s PIN; the backup waits until then.';

  @override
  String get syncNow => 'Back up now';

  @override
  String get syncDisconnect => 'Disconnect';

  @override
  String get syncDisconnectBody =>
      'The sealed data in Drive stays; this device stops syncing.';

  @override
  String get mergeKeysTitle => 'Update encryption keys';

  @override
  String get mergeKeysBody =>
      'Another phone changed the vault’s keys with an older dokki. That vault’s PIN opens the new keys, and your phone’s lock seals them to this phone.';

  @override
  String get mergeKeysUpToDate => 'Keys were already up to date.';

  @override
  String get mergeKeysUpdated => 'Keys updated. Sync continues.';

  @override
  String get mergeKeysUpdate => 'Update keys';

  @override
  String get mergeKeysNotNow => 'Not now';

  @override
  String get rotateKeysBody =>
      'A new master key is created and the vault follows it at once. Your files are then re-wrapped to it in the background (their contents are not re-encrypted); the old key stays readable until that finishes. Your phone asks for its lock first.';

  @override
  String get rotateKeysDone =>
      'Keys rotated. Files are being re-wrapped in the background.';

  @override
  String get rotateKeysRotating => 'Rotating…';

  @override
  String get rotateKeysRotate => 'Rotate keys';

  @override
  String scanTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'Take a photo',
      'id': 'Scan an ID',
      'signature': 'Scan a signature',
      'thumbprint': 'Scan a thumbprint',
      'document': 'Scan a document',
      'other': 'Scan',
    });
    return '$_temp0';
  }

  @override
  String get scanFindPage => 'Point the camera at the page';

  @override
  String scanHoldSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'Card found. Hold steady and tap the shutter.',
      'other': 'Page found. Hold steady and tap the shutter.',
    });
    return '$_temp0';
  }

  @override
  String scanHintFor(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'Fit the face inside the frame, then tap the shutter.',
      'id': 'Fit the card inside the frame.',
      'signature': 'Fit the signature inside the wide frame.',
      'thumbprint': 'Fit the thumb impression inside the wide frame.',
      'document': 'Point the camera at the page',
      'other': 'Tap the shutter when ready.',
    });
    return '$_temp0';
  }

  @override
  String get scanElse => 'Something else? Choose above.';

  @override
  String get scanFrontFirst => 'Front first, then the back.';

  @override
  String get scanBackTitle => 'Now the back';

  @override
  String get scanBackHint => 'Turn the card over and fit it inside the frame.';

  @override
  String get scanFrontOnly => 'Front only';

  @override
  String get scanSeveral => 'Many pages';

  @override
  String scanNextPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages taken. Point at the next one.',
      one: '1 page taken. Point at the next one.',
    );
    return '$_temp0';
  }

  @override
  String get scanShutter => 'Take picture';

  @override
  String get scanTorch => 'Flash';

  @override
  String get scanFailed => 'The picture couldn’t be taken. Try again.';

  @override
  String get scanNoPermissionTitle => 'dokki needs the camera';

  @override
  String get scanNoPermissionBody =>
      'Allow camera access to scan here. Pictures go straight into your vault, never into the phone’s gallery. You can also pick an image from the gallery.';

  @override
  String get scanNoCameraTitle => 'The camera isn’t available';

  @override
  String get scanNoCameraBody =>
      'This phone’s camera couldn’t be opened. Pick the image from the gallery instead.';

  @override
  String editorNewTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'New photo',
      'id': 'New ID',
      'signature': 'New signature',
      'thumbprint': 'New thumbprint',
      'document': 'New document',
      'other': 'New item',
    });
    return '$_temp0';
  }

  @override
  String editorPreparing(int done, int total) {
    return 'Preparing $done of $total…';
  }

  @override
  String get editorAddingPage => 'Adding the page…';

  @override
  String get editorTracing => 'Finding the page’s edges…';

  @override
  String get editorHintNew => 'Nothing is saved until you tap Save.';

  @override
  String get editorAddFront => 'Add the front';

  @override
  String get editorAddBack => 'Add the back';

  @override
  String get editorAddBefore => 'Add a page before';

  @override
  String get editorAddAfter => 'Add a page after';

  @override
  String get editorRemovePage => 'Remove';

  @override
  String get editorSaved => 'Saved. Earlier versions are kept in history.';

  @override
  String get editorSavedNew => 'Saved in your vault.';

  @override
  String editorSavedPartly(int count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved, except $count images ($reason).',
      one: 'Saved, except one image ($reason).',
    );
    return '$_temp0';
  }

  @override
  String get editorDiscardNewTitle => 'Leave without saving?';

  @override
  String get editorDiscardNewBody =>
      'Nothing has been saved yet. The pictures will be deleted.';

  @override
  String get peopleTitle => 'People';

  @override
  String peopleItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'Nothing yet',
    );
    return '$_temp0';
  }

  @override
  String get peopleAdd => 'Add person';

  @override
  String get personNewTitle => 'New person';

  @override
  String get personEditTitle => 'Edit person';

  @override
  String get personPhotoHint => 'A photo helps you find them at a glance';

  @override
  String get personName => 'Name';

  @override
  String get personRelation => 'Relation (optional)';

  @override
  String personRelationName(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {
      'self': 'Me',
      'spouse': 'Spouse',
      'mother': 'Mother',
      'father': 'Father',
      'son': 'Son',
      'daughter': 'Daughter',
      'brother': 'Brother',
      'sister': 'Sister',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String get personBirthDateAdd => 'Add date of birth';

  @override
  String get personBirthDate => 'Date of birth';

  @override
  String get personCreate => 'Add person';

  @override
  String get personRemovePhoto => 'Remove photo';

  @override
  String folderBorn(String date) {
    return 'born $date';
  }

  @override
  String get folderEdit => 'Edit person';

  @override
  String get folderDelete => 'Delete person';

  @override
  String folderDeleted(String name) {
    return '$name was removed. Their items are still in your vault.';
  }

  @override
  String folderEmptyTitle(String name) {
    return 'Nothing for $name yet';
  }

  @override
  String get folderEmptyMessage =>
      'Add their IDs, documents and photos here. Anything added from this folder is kept in it.';

  @override
  String get folderGoneTitle => 'This person was removed';

  @override
  String get folderGoneMessage =>
      'Their folder was deleted, perhaps on another device. Their items are still in your vault.';

  @override
  String get moveTitle => 'Move to a folder';

  @override
  String get moveBody => 'Choose whose folder this belongs in.';

  @override
  String moveDone(String name) {
    return 'Moved to $name’s folder.';
  }

  @override
  String get moveTakenOut => 'Taken out of the folder.';

  @override
  String get moveOut => 'Take out of the folder';

  @override
  String get detailMoveToFolder => 'Move to folder';

  @override
  String get restorePinTitle => 'Enter your vault PIN';

  @override
  String get restorePinBody =>
      'The 6-digit PIN you chose when you created this vault.';

  @override
  String get restoreWrongPin =>
      'That didn’t open this vault. Check your PIN and try again.';

  @override
  String get pinUseWords => 'I have recovery words instead';

  @override
  String get pinUsePin => 'Use my vault PIN instead';

  @override
  String get pinDelete => 'Delete';

  @override
  String get scanAutoCapture => 'Auto capture';

  @override
  String get scanCapturingSoon => 'Hold still, taking the photo…';

  @override
  String scanKeepSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'Card found. Hold steady.',
      'other': 'Page found. Hold steady.',
    });
    return '$_temp0';
  }

  @override
  String homeGreeting(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'Good morning',
      'afternoon': 'Good afternoon',
      'evening': 'Good evening',
      'other': 'Hello',
    });
    return '$_temp0';
  }

  @override
  String homeStatusPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get homeBackupOff => 'Backup off';

  @override
  String homeBackedUp(String when) {
    return 'Backed up $when';
  }

  @override
  String get searchItems => 'Items';

  @override
  String get failureSafeNothingChanged => 'Nothing in your vault was changed.';

  @override
  String get failureSafeOriginal => 'Your original is untouched.';

  @override
  String get failureSafeOnPhone => 'Everything is still safe on this phone.';

  @override
  String get failureSafeEncrypted =>
      'Your documents are still encrypted and safe.';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonBackToVault => 'Back to your vault';

  @override
  String get undoPageRemoved => 'Page removed';

  @override
  String undoEntryDeleted(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'Photo deleted',
      'id': 'ID deleted',
      'signature': 'Signature deleted',
      'thumbprint': 'Thumbprint deleted',
      'document': 'Document deleted',
      'other': 'Item deleted',
    });
    return '$_temp0';
  }

  @override
  String get exportShareInstead => 'Share instead';

  @override
  String get savedNextAddPerson => 'Add to a person';

  @override
  String get savedNextKit => 'Use in form kit';

  @override
  String get editorNoEdges =>
      'Couldn’t find the page’s edges. Tap Crop to set the corners.';

  @override
  String backupRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Backing up $count changes…',
      one: 'Backing up 1 change…',
      zero: 'Backing up…',
    );
    return '$_temp0';
  }

  @override
  String get backupNeedsSignIn => 'Backup paused: sign in to Google again';

  @override
  String backupOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offline. $count changes back up when you’re back online.',
      one: 'Offline. 1 change backs up when you’re back online.',
      zero: 'Offline. The backup resumes when you’re back online.',
    );
    return '$_temp0';
  }

  @override
  String get backupDriveFull => 'Backup paused: your Google Drive is full';

  @override
  String get backupKeysChanged => 'Backup paused: update this phone’s keys';

  @override
  String get backupFailed =>
      'The last backup didn’t finish. It will try again.';

  @override
  String backupWaitingFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to back up',
      one: '1 change waiting to back up',
    );
    return '$_temp0';
  }

  @override
  String backupWaiting(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting · last backup $when',
      one: '1 change waiting · last backup $when',
    );
    return '$_temp0';
  }

  @override
  String get backupNotYet => 'Not backed up yet';

  @override
  String get backupJustNow => 'Backed up just now';

  @override
  String get exportSavesToDownloads =>
      'Tap one and the file is saved straight to Downloads.';

  @override
  String formSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'photoPassport': 'Passport size, most forms',
      'photoBank': 'Bank exams',
      'photoPan': 'PAN card',
      'photoVisa': 'Visa, 2 × 2 in',
      'photoPostcard': 'Postcard, 4 × 6 in',
      'signBox': 'Most forms',
      'signBank': 'Bank exams',
      'signWide': 'SSC',
      'signPan': 'PAN card',
      'thumbBox': 'Most forms',
      'thumbBank': 'Bank exams',
      'declaration': 'Handwritten declaration',
      'custom': 'My own size',
      'other': 'Form size',
    });
    return '$_temp0';
  }

  @override
  String get exportQuickOriginal => 'Original size';

  @override
  String get exportQuickOriginalHint => 'JPG at full quality';

  @override
  String get exportQuickPdf => 'A4 PDF';

  @override
  String get exportQuickPrintHint => 'Ready to print at its real size';

  @override
  String get exportQuickIdPdfHint =>
      'Front and back on one page, like a photocopy';

  @override
  String exportQuickDocPdfHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count pages in one file',
      one: 'One A4 page',
    );
    return '$_temp0';
  }

  @override
  String get exportMoreOptions => 'More options';

  @override
  String get exportFewerOptions => 'Fewer options';

  @override
  String get exportSavedTitle => 'Saved to Downloads';

  @override
  String get exportSavingToDownloads => 'Saving to Downloads…';

  @override
  String get exportSaveFailed => 'Couldn’t save to Downloads';

  @override
  String get exportSaveAgain => 'Try saving again';

  @override
  String get exportInDownloadsUnencrypted =>
      'The copy in Downloads is not encrypted';

  @override
  String get warnPaddedToMinimumSize =>
      'Exactly the pixel size asked for. A few empty bytes were added so the file meets the form’s minimum size.';

  @override
  String get tabHome => 'Home';

  @override
  String get tabPeople => 'People';

  @override
  String get tabFiles => 'Files';

  @override
  String get searchHome => 'Search papers and people';

  @override
  String get searchFiles => 'Search files';

  @override
  String get searchPeople => 'Search people';

  @override
  String get searchSettings => 'Search settings';

  @override
  String settingsWords(String setting) {
    String _temp0 = intl.Intl.selectLogic(setting, {
      'profile': 'profile, me, my name, my photo, account',
      'kit': 'form kit, photo, signature, thumb, marksheet, download',
      'backup':
          'backup, restore, Google Drive, cloud, account, sign in, new phone',
      'phones':
          'phones, other phones, old phone, lost phone, sold phone, device, remove',
      'language': 'language, translate',
      'sounds': 'sound, volume, mute, ringtone',
      'share': 'share, invite, friends, Play Store, link',
      'lock': 'lock, unlock, password, PIN, fingerprint, face',
      'keys': 'encryption, key, security',
      'storage': 'storage, space, size, memory, free',
      'other': 'about, privacy, version, device, help',
    });
    return '$_temp0';
  }

  @override
  String get settingsProfileAdd => 'Add your name and photo';

  @override
  String get filesSortByName => 'Sort by name';

  @override
  String get filesSortNewest => 'Newest first';

  @override
  String addKindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'Photo',
      'id': 'ID',
      'document': 'Document',
      'other': 'Item',
    });
    return '$_temp0';
  }

  @override
  String get settingsLockRuleTitle => 'Locks when your phone locks';

  @override
  String get settingsLockRuleBody =>
      'Switching apps or closing dokki keeps it open. To lock it sooner, tap Lock now on Home.';

  @override
  String get onboardingHeadline => 'Every form,\nready in one tap';

  @override
  String get onboardingPitch =>
      'Your photo, signature, thumb impression, ID and marksheets, in the exact size each form asks for.';

  @override
  String get onboardingWelcomeBack => 'Welcome back';

  @override
  String get onboardingSigningIn => 'Signing in…';

  @override
  String get onboardingPreparing => 'Getting dokki ready…';

  @override
  String get onboardingRestoring => 'Bringing your files back…';

  @override
  String get onboardingOldBackupNote =>
      'This backup was made by an older dokki. The PIN you chose then opens it.';

  @override
  String get onboardingOtherAccount => 'Use another Google account';

  @override
  String get setupTitle => 'Your photo and papers';

  @override
  String get setupBody =>
      'Add what forms ask you for. Next time it is one tap. Skip anything and add it later.';

  @override
  String get setupSkip => 'Skip for now';

  @override
  String get unlockNoBackup =>
      'There is no dokki backup in that account. Pick the Google account you back up to.';

  @override
  String get settingsApp => 'App';

  @override
  String get settingsSounds => 'Sounds';

  @override
  String get settingsSoundsBody => 'Short and soft. Silent when your phone is.';

  @override
  String get settingsShareApp => 'Share dokki';

  @override
  String get settingsShareAppBody => 'Send a friend the link to get the app';

  @override
  String get syncRestoreNote =>
      'To get everything back on a new phone, sign in with this Google account. Nothing else is needed, so keep the account safe.';

  @override
  String get backupPhonesTitle => 'Other phones in this backup';

  @override
  String backupPhonesNote(int days) {
    return 'Files you delete leave Google Drive after $days days, but only once every phone here has deleted them too. Remove a phone you no longer use.';
  }

  @override
  String backupPhoneLast(String when) {
    return 'Last change: $when';
  }

  @override
  String get backupPhoneRemoveTitle => 'Remove this phone?';

  @override
  String get backupPhoneRemoveBody =>
      'Only remove a phone you no longer use. Files you delete then leave Google Drive without waiting for it. Nothing is deleted on that phone, and if it backs up again it returns to this list.';

  @override
  String get backupPhoneRemoved => 'Phone removed';

  @override
  String homeHello(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeQuestion => 'What form are you filling today?';

  @override
  String get homeMe => 'My page';

  @override
  String get homeAddFamily => 'Keep your family’s papers here too';

  @override
  String get homeRecent => 'Recent';

  @override
  String get toolsTitle => 'Tools';

  @override
  String toolName(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'One PDF',
      'sign': 'Self-attest',
      'hide': 'Hide details',
      'named': 'Name on photo',
      'other': 'Tool',
    });
    return '$_temp0';
  }

  @override
  String toolBody(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'Several papers in one file',
      'sign': 'Your signature on a copy',
      'hide': 'Cover a number on a copy',
      'named': 'With the date, as forms ask',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get copyOpen => 'Sign or mark a copy';

  @override
  String get copyOpenBody =>
      'Self attested, “Only for KYC”, or a number hidden';

  @override
  String get copyOpenPhoto => 'Name, date or signature on it';

  @override
  String get copyOpenPhotoBody => 'Some exams want them on the photo';

  @override
  String get copyPickPapers => 'Which papers?';

  @override
  String get copyPickPaper => 'Which paper?';

  @override
  String get copyPickPhoto => 'Which photo?';

  @override
  String get copyPickOrder => 'Tap them in the order you want them.';

  @override
  String copyContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Continue ($count)',
      zero: 'Continue',
    );
    return '$_temp0';
  }

  @override
  String get copyKept => 'Only a copy: the original stays as it is';

  @override
  String get copyFileName => 'File name';

  @override
  String get copySeveral => 'Several papers';

  @override
  String copyTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'sign': 'Sign',
      'purpose': 'Only for…',
      'hide': 'Hide',
      'add': 'Add papers',
      'named': 'Name, date',
      'under': 'Signature',
      'other': 'Tool',
    });
    return '$_temp0';
  }

  @override
  String copyPurpose(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {
      'kyc': 'KYC',
      'bank': 'Bank account',
      'sim': 'SIM card',
      'exam': 'Exam form',
      'job': 'Job application',
      'loan': 'Loan',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String get copyPurposeOwn => 'Own words…';

  @override
  String get copyPurposeTitle => 'What is this copy for?';

  @override
  String get copyPurposeField => 'Written across the copy';

  @override
  String get copyWhichSignature => 'Which one goes on the copy?';

  @override
  String get copyOtherSignature => 'Other signature';

  @override
  String get copyEditWords => 'Change the words';

  @override
  String get copyStampWords => 'Under the signature';

  @override
  String get copyNameField => 'Full name';

  @override
  String get copyNameTitle => 'The name, as on your papers';

  @override
  String get copyNameAdd => 'Add the name';

  @override
  String get copyNameChange => 'Change the name';

  @override
  String get copyDateChange => 'Change the date';

  @override
  String get copyStampHere => 'Sign this page';

  @override
  String get copyStamp => 'Signature on the page';

  @override
  String get copyStampHint => 'Drag to move it';

  @override
  String get copyStampUp => 'Move up';

  @override
  String get copyStampDown => 'Move down';

  @override
  String get copyStampOff => 'Take it off this page';

  @override
  String get copyHideTitle => 'Hide details';

  @override
  String get copyHideHint =>
      'Draw over what nobody needs to see: it is not in the copy at all. Two fingers zoom in.';

  @override
  String get copyHideDigits => 'Hide the first 8 digits';

  @override
  String get copyHideTap =>
      'Tap a marked line or draw over anything: what you cover is not in the copy at all.';

  @override
  String get copyHideRemove => 'Remove this bar';

  @override
  String get copyHideDiscard => 'What you hid is not kept.';

  @override
  String get copyLeaveTitle => 'Leave without the copy?';

  @override
  String get closeUpOpen => 'Look closer';

  @override
  String get closeUpHint => 'Two fingers or a double tap zoom in';

  @override
  String get intakeTitle => 'Add to dokki as';

  @override
  String intakeWhichPages(int most) {
    String _temp0 = intl.Intl.pluralLogic(
      most,
      locale: localeName,
      other: 'Which pages?',
      one: 'Which page?',
    );
    return '$_temp0';
  }

  @override
  String intakeSome(int count, int total) {
    return '$count of $total';
  }

  @override
  String get intakeNone => 'None';

  @override
  String intakeAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count pages',
      one: 'Add 1 page',
    );
    return '$_temp0';
  }

  @override
  String get intakeLocked => 'This PDF is locked';

  @override
  String get intakePassword => 'Password';

  @override
  String get intakePasswordHint =>
      'e-Aadhaar: the first four letters of the name in capitals and the year of birth, like RAVI1990.\ne-PAN: the date of birth, like 05081990.';

  @override
  String get intakeWrongPassword => 'That password doesn’t open it.';

  @override
  String get intakeOpen => 'Open';

  @override
  String get intakeRefused => 'This file can’t be added';

  @override
  String intakeProblem(String problem) {
    String _temp0 = intl.Intl.selectLogic(problem, {
      'otherLock':
          'No password opens this PDF, only the app or certificate it was made for.',
      'unsupported': 'dokki takes pictures and PDFs. This is neither.',
      'unreadable': 'It is damaged, or too much for this phone.',
      'tooLarge': 'It is larger than 200 MB.',
      'gone':
          'The other app did not hand it over. Save it on the phone first, then add it from there.',
      'other': 'It couldn’t be read. Try again.',
    });
    return '$_temp0';
  }

  @override
  String get intakeNext => 'The new file comes after this one.';

  @override
  String get homeAllFiles => 'All files';

  @override
  String get homeBackupTitle => 'Backup';

  @override
  String get homeBackupTurnOn =>
      'Off. Tap to keep a copy in your Google Drive.';

  @override
  String get kitTitle => 'Form kit';

  @override
  String get kitSeeAll => 'See all';

  @override
  String get kitSetUp => 'Set up';

  @override
  String kitOf(String name) {
    return '$name’s form kit';
  }

  @override
  String get kitBody =>
      'Only what you put here goes to your forms. Each one downloads as its own file.';

  @override
  String kitSlotName(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'Passport photo',
      'signature': 'Signature',
      'thumb': 'Thumb impression',
      'id': 'ID card',
      'marks10': '10th marksheet',
      'marks12': '12th marksheet',
      'certificate': 'Certificate',
      'other': 'Item',
    });
    return '$_temp0';
  }

  @override
  String kitSlotShort(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'Photo',
      'signature': 'Sign',
      'thumb': 'Thumb',
      'id': 'ID',
      'marks10': '10th',
      'marks12': '12th',
      'certificate': 'Certificate',
      'other': 'Item',
    });
    return '$_temp0';
  }

  @override
  String kitSlotTip(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'Stand before a plain, light wall in even light.',
      'signature': 'Sign with a dark pen on plain white paper.',
      'thumb': 'Ink the left thumb and press it on white paper.',
      'id': 'Aadhaar, PAN or voter ID, front and back.',
      'marks10': 'Lay it flat. dokki finds the edges.',
      'marks12': 'Lay it flat. dokki finds the edges.',
      'certificate': 'Degree, caste, income or domicile certificate.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String kitBarReady(String name) {
    return '$name: ready';
  }

  @override
  String kitBarMissing(String name) {
    return '$name: not added yet';
  }

  @override
  String kitProgress(int ready, int total, String next) {
    return '$ready of $total ready. Next: $next';
  }

  @override
  String kitReady(int ready, int total) {
    return '$ready of $total ready';
  }

  @override
  String get kitComplete => 'Everything a form asks for is ready';

  @override
  String get kitPrevious => 'Previous';

  @override
  String get kitNext => 'Next';

  @override
  String get kitScan => 'Scan now';

  @override
  String get kitChoose => 'Choose';

  @override
  String get kitChooseBody => 'Which one should your forms get?';

  @override
  String get kitChooseFiles => 'Already in dokki';

  @override
  String get kitChooseAll => 'Show all files';

  @override
  String kitPut(String name) {
    return 'In the form kit: $name';
  }

  @override
  String get kitChange => 'Choose another';

  @override
  String get kitTakeOut => 'Take out of the kit';

  @override
  String get kitTakenOut => 'Taken out of the kit. It is still in your files.';

  @override
  String get kitUse => 'Use in my form kit';

  @override
  String kitUseFor(String name) {
    return 'Use in $name’s form kit';
  }

  @override
  String get kitUsed => 'In my form kit';

  @override
  String kitUsedFor(String name) {
    return 'In $name’s form kit';
  }

  @override
  String kitInsteadOf(String name) {
    return 'Instead of “$name”';
  }

  @override
  String get kitWhichPlace => 'What is it for your forms?';

  @override
  String kitScanNext(String name) {
    return 'Add $name';
  }

  @override
  String get kitDownload => 'Download';

  @override
  String get kitDownloaded => 'Downloaded';

  @override
  String kitDownloadEach(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Download $count files',
      one: 'Download 1 file',
    );
    return '$_temp0';
  }

  @override
  String kitDownloadingOf(int at, int total) {
    return 'Downloading $at of $total';
  }

  @override
  String get kitLimit => 'File size';

  @override
  String get kitSizeTitle => 'Size';

  @override
  String kitSizeBody(String name) {
    return '$name: pick what your form asks for. dokki remembers it.';
  }

  @override
  String get kitSizeChange => 'Change size';

  @override
  String get kitSizeOwn => 'My own size';

  @override
  String get kitSizeOwnHint => 'Any width, height and file size';

  @override
  String get kitSizeUse => 'Use this size';

  @override
  String get kitSizeCheck => 'Check this number';

  @override
  String get kitSizeImages => 'JPG, one for each page';

  @override
  String get kitSizeImagesShort => 'JPG';

  @override
  String shareCaption(String url) {
    return 'Shared with dokki: photo, signature and documents ready for every form. Get the app: $url';
  }

  @override
  String shareAppText(String url) {
    return 'I keep my photo, signature, thumb impression and marksheets in dokki, ready in the size every form asks for. Get it here: $url';
  }

  @override
  String get nameTitle => 'What is this?';

  @override
  String get nameBody => 'It is saved, downloaded and shared under this name.';

  @override
  String get nameRead => 'Read on the paper';

  @override
  String get nameField => 'Name';

  @override
  String nameIdea(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passportPhoto': 'Passport photo',
      'signature': 'Signature',
      'leftThumb': 'Left thumb',
      'rightThumb': 'Right thumb',
      'guardianSignature': 'Guardian’s signature',
      'aadhaar': 'Aadhaar',
      'pan': 'PAN card',
      'voterId': 'Voter ID',
      'drivingLicence': 'Driving licence',
      'passport': 'Passport',
      'studentId': 'Student ID',
      'rationCard': 'Ration card',
      'marks10': '10th marksheet',
      'marks12': '12th marksheet',
      'degree': 'Degree',
      'casteCertificate': 'Caste certificate',
      'incomeCertificate': 'Income certificate',
      'domicile': 'Domicile certificate',
      'birthCertificate': 'Birth certificate',
      'experience': 'Experience certificate',
      'bankPassbook': 'Bank passbook',
      'admitCard': 'Admit card',
      'declaration': 'Declaration',
      'resume': 'Resume',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get scanFrame => 'Frame';

  @override
  String shotFrameName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'Photo',
      'signature': 'Signature',
      'thumbprint': 'Thumb',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get filesPanelTitle => 'My files';

  @override
  String get filesGrid => 'Grid';

  @override
  String get filesList => 'List';

  @override
  String get peopleBody => 'Everyone’s papers, each in their own place.';

  @override
  String get peopleAddHint => 'Family, friends, anyone';

  @override
  String get commonMore => 'More';

  @override
  String get statPicture => 'Picture';

  @override
  String get statSides => 'Sides';

  @override
  String get statKind => 'Kind';

  @override
  String get statAdded => 'Added';

  @override
  String paperDetail(String kind, String label) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'aadhaar': 'Aadhaar number',
      'virtualId': 'Virtual ID',
      'pan': 'PAN',
      'voterId': 'Voter ID number',
      'drivingLicence': 'Licence number',
      'passport': 'Passport number',
      'ifsc': 'IFSC',
      'birthDate': 'Date of birth',
      'issueDate': 'Date of issue',
      'expiryDate': 'Valid until',
      'address': 'Address',
      'name': 'Name',
      'fatherName': 'Father’s name',
      'motherName': 'Mother’s name',
      'other': '$label',
    });
    return '$_temp0';
  }

  @override
  String get paperAll => 'All text';

  @override
  String get paperCopied => 'Copied';

  @override
  String get paperCopy => 'Copy text';

  @override
  String get paperCopyAll => 'Copy all text';

  @override
  String get paperTapLine => 'Tap a line to copy it';

  @override
  String get paperReading => 'Reading the paper…';

  @override
  String get paperNone => 'No printed English letters or numbers found';

  @override
  String get detailForForms => 'Ready for forms';

  @override
  String get detailNotes => 'My notes';

  @override
  String get detailAddNote => 'Add a note';

  @override
  String get detailNotesHint =>
      'Roll number, expiry date, which form you used it for: keep it here.';

  @override
  String kitUpTo(String size) {
    return 'Up to $size';
  }

  @override
  String folderAddFor(String name) {
    return 'Add for $name';
  }

  @override
  String get failureOfflineDetail =>
      'Check your internet connection, then try again.';
}
