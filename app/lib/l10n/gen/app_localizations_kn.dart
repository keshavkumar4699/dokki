// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kannada (`kn`).
class AppLocalizationsKn extends AppLocalizations {
  AppLocalizationsKn([String locale = 'kn']) : super(locale);

  @override
  String get appTitle => 'dokki';

  @override
  String get bootFailureKeystoreTitle =>
      'ಈ ಫೋನ್ ವಾಲ್ಟ್ ಅನ್ನು ರಕ್ಷಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ';

  @override
  String get bootFailureKeystoreBody =>
      'dokki ತನ್ನ ಮಾಸ್ಟರ್ ಕೀಯನ್ನು ಫೋನ್‌ನ ಸುರಕ್ಷಿತ ಹಾರ್ಡ್‌ವೇರ್‌ನಲ್ಲಿ (Android Keystore) ಇಡುತ್ತದೆ, ಮತ್ತು ಈ ಸಾಧನ ಪ್ರತಿಕ್ರಿಯಿಸಲಿಲ್ಲ. ನಿಮ್ಮ ದಾಖಲೆಗಳನ್ನು ದುರ್ಬಲ ರಕ್ಷಣೆಯಲ್ಲಿ ಇಡುವ ಬದಲು dokki ಪ್ರಾರಂಭವಾಗುವುದಿಲ್ಲ. ಫೋನ್ ಮರುಪ್ರಾರಂಭಿಸುವುದು ಕೆಲವೊಮ್ಮೆ ಸಹಾಯ ಮಾಡುತ್ತದೆ; ಇಲ್ಲದಿದ್ದರೆ, ಈ ಸಾಧನಕ್ಕೆ ಬೆಂಬಲವಿಲ್ಲ.';

  @override
  String get bootFailureDevVaultTitle =>
      'ಈ ವಾಲ್ಟ್ ಪರೀಕ್ಷಾ ಬಿಲ್ಡ್‌ನಿಂದ ರಚಿಸಲಾಗಿದೆ';

  @override
  String get bootFailureDevVaultBody =>
      'ಈ ಫೋನ್‌ನಲ್ಲಿರುವ ವಾಲ್ಟ್ ಅನ್ನು dokki ಯ ಡೆವಲಪ್‌ಮೆಂಟ್ ಆವೃತ್ತಿ ರಚಿಸಿದೆ, ಅದು ಸುರಕ್ಷಿತ ಹಾರ್ಡ್‌ವೇರ್ ಬಳಸುವುದಿಲ್ಲ. ಬಿಡುಗಡೆಯಾದ ಆ್ಯಪ್ ಅದನ್ನು ತೆರೆಯುವುದಿಲ್ಲ. ಹೊಸದಾಗಿ ಪ್ರಾರಂಭಿಸಲು Android ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ dokki ಸಂಗ್ರಹಣೆಯನ್ನು ತೆರವುಗೊಳಿಸಿ, ಅಥವಾ ನಿಮ್ಮ Google Drive ಬ್ಯಾಕಪ್‌ನಿಂದ ಮರುಸ್ಥಾಪಿಸಿ.';

  @override
  String get bootFailureUnexpectedTitle => 'dokki ಪ್ರಾರಂಭವಾಗಲಿಲ್ಲ';

  @override
  String get bootFailureUnexpectedBody =>
      'ಆ್ಯಪ್ ತೆರೆಯುವಾಗ ಏನೋ ತಪ್ಪಾಗಿದೆ. ನಿಮ್ಮ ವಾಲ್ಟ್‌ನಲ್ಲಿ ಏನೂ ಬದಲಾಗಿಲ್ಲ. dokki ಮುಚ್ಚಿ ಮತ್ತೆ ತೆರೆಯಿರಿ.';

  @override
  String get languageTitle => 'ಭಾಷೆ';

  @override
  String get languageFollowPhone => 'ಫೋನ್‌ನ ಭಾಷೆ';

  @override
  String languageFollowPhoneCurrent(String language) {
    return 'ಫೋನ್‌ನ ಭಾಷೆ ($language)';
  }

  @override
  String get languageMachineTranslated =>
      'ಇಂಗ್ಲಿಷ್ ಅಲ್ಲದ ಅನುವಾದಗಳನ್ನು ಯಂತ್ರದ ಸಹಾಯದಿಂದ ಮಾಡಲಾಗಿದೆ. ಏನಾದರೂ ವಿಚಿತ್ರವಾಗಿ ಕಂಡರೆ, ಇಂಗ್ಲಿಷ್ ಪದಗಳನ್ನೇ ಸರಿಯೆಂದು ಪರಿಗಣಿಸಿ.';

  @override
  String get commonBack => 'ಹಿಂದೆ';

  @override
  String get commonContinue => 'ಮುಂದುವರಿಸಿ';

  @override
  String get commonCopy => 'ನಕಲಿಸಿ';

  @override
  String get onboardingLookingForBackup =>
      'Google Drive ನಲ್ಲಿ ಬ್ಯಾಕಪ್ ಹುಡುಕಲಾಗುತ್ತಿದೆ…';

  @override
  String get onboardingRestoreMyVault => 'ನನ್ನ ಫೈಲ್‌ಗಳನ್ನು ಮರಳಿ ತನ್ನಿ';

  @override
  String get onboardingContinueWithGoogle => 'Google ಮೂಲಕ ಮುಂದುವರಿಸಿ';

  @override
  String get onboardingGoogleNote =>
      'ಎಲ್ಲವೂ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಆಗಿ ನಿಮ್ಮ ಸ್ವಂತ Google Drive ಗೆ ಬ್ಯಾಕಪ್ ಆಗುತ್ತದೆ. ಅದೇ ಖಾತೆ ಯಾವುದೇ ಫೋನ್‌ನಲ್ಲಿ ಎಲ್ಲವನ್ನೂ ಮರಳಿ ತರುತ್ತದೆ, ಆದ್ದರಿಂದ ಆ ಖಾತೆಯನ್ನು ಸುರಕ್ಷಿತವಾಗಿಡಿ.';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return 'ನಿಮ್ಮ ಫೈಲ್‌ಗಳ ಬ್ಯಾಕಪ್ $account ನಲ್ಲಿದೆ, $date ರಿಂದ.';
  }

  @override
  String get restoreWordsLabel => 'ಆರು ಪದಗಳು, ಕ್ರಮವಾಗಿ';

  @override
  String get restoreWordsAlwaysEnglish =>
      'ಆ್ಯಪ್‌ನ ಭಾಷೆ ಯಾವುದೇ ಇರಲಿ, ಈ ಪದಗಳು ಇಂಗ್ಲಿಷ್‌ನಲ್ಲಿವೆ.';

  @override
  String get restoreWordsNext =>
      'ಮುಂದೆ, ಫೋನ್‌ನ ಬೆರಳಚ್ಚು, ಮುಖ ಅಥವಾ ಸ್ಕ್ರೀನ್ ಲಾಕ್‌ನಿಂದ ಇದು ನೀವೇ ಎಂದು ದೃಢೀಕರಿಸಿ.';

  @override
  String get restoreNoVault =>
      'ಈ Google ಖಾತೆಯ Drive ನಲ್ಲಿ ಯಾವುದೇ dokki ವಾಲ್ಟ್ ಸಿಗಲಿಲ್ಲ.';

  @override
  String get restoringTitle => 'Drive ನಿಂದ ಮರುಸ್ಥಾಪಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get restoringSubtitle =>
      'ಸೈನ್ ಇನ್ ಆಗುತ್ತಿದೆ, ಸೀಲ್ ಮಾಡಿದ ಕೀರಿಂಗ್ ತರಲಾಗುತ್ತಿದೆ ಮತ್ತು ನಿಮ್ಮ ಕೀ ತೆರೆಯಲಾಗುತ್ತಿದೆ.';

  @override
  String get failureInvalidAssetTitle => 'ಅದು ಕೆಲಸ ಮಾಡಲಿಲ್ಲ';

  @override
  String get failureInvalidAssetDetail =>
      'ಐಟಂ ಅನ್ನು ಕೇಳಿದಂತೆ ಉಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get failureCorruptFileTitle => 'ಫೈಲ್ ಓದಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ';

  @override
  String get failureCorruptFileDetail =>
      'ಈ ಚಿತ್ರದ ಡೇಟಾ ಹಾಳಾಗಿದೆ ಮತ್ತು ತೆರೆಯಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String get failureUnsupportedFormatTitle => 'ಬೆಂಬಲವಿಲ್ಲದ ಚಿತ್ರ';

  @override
  String get failureUnsupportedFormatDetail =>
      'JPEG, PNG ಅಥವಾ WebP ಚಿತ್ರವನ್ನು ಆಯ್ಕೆಮಾಡಿ.';

  @override
  String get failureMissingVersionTitle => 'ಆವೃತ್ತಿ ಸಿಗಲಿಲ್ಲ';

  @override
  String get failureMissingVersionDetail => 'ಆ ಆವೃತ್ತಿ ಈಗ ಈ ವಾಲ್ಟ್‌ನಲ್ಲಿ ಇಲ್ಲ.';

  @override
  String get failureBlobNotDownloadedTitle => 'ಇನ್ನೂ ಡೌನ್‌ಲೋಡ್ ಆಗುತ್ತಿದೆ';

  @override
  String get failureBlobNotDownloadedDetail =>
      'ಇದನ್ನು ಬೇರೊಂದು ಸಾಧನದಲ್ಲಿ ಸೇರಿಸಲಾಗಿದೆ ಮತ್ತು ಅದರ ಫೈಲ್ ಇನ್ನೂ ಇಲ್ಲಿಗೆ ಬಂದಿಲ್ಲ. ಸಿಂಕ್ ಮಾಡಿ, ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get failureVersionNotRematerializableTitle =>
      'ಈ ಆವೃತ್ತಿಯನ್ನು ಮರುನಿರ್ಮಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ';

  @override
  String get failureVersionNotRematerializableDetail =>
      'ಇದರ ಸಂಪಾದನೆಗಳಲ್ಲಿ ಮತ್ತೆ ನಡೆಸಲಾಗದ ಒಂದು ಹಂತವಿತ್ತು, ಮತ್ತು ಮೂಲ ಡೇಟಾ ಈಗ ಇಲ್ಲ. ಉಳಿದ ಆವೃತ್ತಿಗಳಿಗೆ ಪರಿಣಾಮವಿಲ್ಲ.';

  @override
  String get failureEntryInvariantViolatedTitle => 'ಇಲ್ಲಿ ಅನುಮತಿ ಇಲ್ಲ';

  @override
  String get failureEntryInvariantViolatedDetail =>
      'ಆ ಬದಲಾವಣೆ ಐಟಂ ಅನ್ನು ಅಮಾನ್ಯ ಸ್ಥಿತಿಗೆ ತರುತ್ತಿತ್ತು.';

  @override
  String get failureEncryptionFailedTitle => 'ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ';

  @override
  String get failureEncryptionFailedDetail =>
      'ಏನೂ ಉಳಿಸಲಾಗಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get failureIntegrityFailedTitle => 'ಸಮಗ್ರತೆ ಪರಿಶೀಲನೆ ವಿಫಲವಾಗಿದೆ';

  @override
  String get failureIntegrityFailedDetail =>
      'ಈ ಫೈಲ್ ಅನ್ನು dokki ಹೊರಗೆ ಬದಲಾಯಿಸಲಾಗಿದೆ ಮತ್ತು ತೋರಿಸಲಾಗುವುದಿಲ್ಲ.';

  @override
  String get failureDecryptionFailedTitle => 'ಡಿಕ್ರಿಪ್ಟ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ';

  @override
  String get failureDecryptionFailedDetail =>
      'ವಾಲ್ಟ್ ಕೀ ಈ ಫೈಲ್ ಅನ್ನು ತೆರೆಯಲಿಲ್ಲ.';

  @override
  String get failureVaultLockedTitle => 'ವಾಲ್ಟ್ ಲಾಕ್ ಆಗಿದೆ';

  @override
  String get failureVaultLockedDetail => 'ಮುಂದುವರಿಯಲು ಅನ್‌ಲಾಕ್ ಮಾಡಿ.';

  @override
  String get failureKeystoreInvalidatedTitle => 'ಸಾಧನದ ಕೀ ರೀಸೆಟ್ ಆಗಿದೆ';

  @override
  String get failureKeystoreInvalidatedDetail =>
      'ನಿಮ್ಮ ವಾಲ್ಟ್ ಅನ್ನು ಮತ್ತೆ ತೆರೆಯಲು Google ಮೂಲಕ ಮುಂದುವರಿಸಿ.';

  @override
  String get failureBiometricChangedTitle => 'ಬಯೋಮೆಟ್ರಿಕ್ ಬದಲಾಗಿದೆ';

  @override
  String get failureBiometricChangedDetail =>
      'ಈ ಫೋನ್‌ನ ಭದ್ರತಾ ಸೆಟ್ಟಿಂಗ್‌ಗಳು ಬದಲಾಗಿವೆ, ಇದರಿಂದ dokki ಯ ಕೀ ತೆಗೆದುಹೋಯಿತು. ಮತ್ತೆ ಹೊಂದಿಸಲು Google ಮೂಲಕ ಮುಂದುವರಿಸಿ.';

  @override
  String get failureNoDeviceLockTitle => 'ಮೊದಲು ಸ್ಕ್ರೀನ್ ಲಾಕ್ ಹೊಂದಿಸಿ';

  @override
  String get failureNoDeviceLockDetail =>
      'ಕೀಗಳನ್ನು ರಕ್ಷಿಸಲು dokki ಗೆ ಸಾಧನದ PIN, ಪ್ಯಾಟರ್ನ್ ಅಥವಾ ಪಾಸ್‌ವರ್ಡ್ ಬೇಕು.';

  @override
  String get failureHardwareFailureTitle => 'ಸುರಕ್ಷಿತ ಹಾರ್ಡ್‌ವೇರ್ ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get failureHardwareFailureDetail =>
      'ಈ ಸಾಧನ ಈಗ ವಾಲ್ಟ್ ತೆರೆಯಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String get failureKeyRotationFailedTitle => 'ಕೀ ಬದಲಾವಣೆ ಪೂರ್ಣಗೊಳ್ಳಲಿಲ್ಲ';

  @override
  String get failureKeyRotationFailedDetail =>
      'ನಿಮ್ಮ ಡೇಟಾ ಇನ್ನೂ ಹಿಂದಿನ ಕೀಯಿಂದ ಓದಬಹುದಾಗಿದೆ.';

  @override
  String get failureKeyEpochUnknownTitle =>
      'ಬೇರೊಂದು ಸಾಧನದಲ್ಲಿ ಕೀಗಳನ್ನು ಬದಲಾಯಿಸಲಾಗಿದೆ';

  @override
  String get failureKeyEpochUnknownDetail =>
      'ಬೇರೊಂದು ಫೋನ್‌ನಲ್ಲಿರುವ ಹಳೆಯ dokki ಕೀಗಳನ್ನು ಬದಲಾಯಿಸಿದೆ. ಮುಂದುವರಿಯಲು ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಆ ವಾಲ್ಟ್‌ನ ಪಿನ್ ನಮೂದಿಸಿ.';

  @override
  String get failureInsufficientStorageTitle => 'ಸಾಕಷ್ಟು ಸ್ಥಳವಿಲ್ಲ';

  @override
  String get failureInsufficientStorageDetail =>
      'ಈ ಸಾಧನದಲ್ಲಿ ಸ್ಥಳ ಖಾಲಿ ಮಾಡಿ, ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get failureStorageIoTitle => 'ಸಂಗ್ರಹಣೆ ದೋಷ';

  @override
  String get failureStorageIoDetail => 'ಫೈಲ್ ಬರೆಯಲು ಅಥವಾ ಓದಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get failureDatabaseTitle => 'ಡೇಟಾಬೇಸ್ ದೋಷ';

  @override
  String get failureDatabaseDetail => 'ಬದಲಾವಣೆಯನ್ನು ದಾಖಲಿಸಲಾಗಿಲ್ಲ.';

  @override
  String get failureMigrationFailedTitle => 'ಅಪ್‌ಗ್ರೇಡ್ ವಿಫಲವಾಗಿದೆ';

  @override
  String get failureMigrationFailedDetail =>
      'ವಾಲ್ಟ್ ಡೇಟಾಬೇಸ್ ಅಪ್‌ಗ್ರೇಡ್ ಆಗಲಿಲ್ಲ. ಏನೂ ಕಳೆದುಹೋಗಿಲ್ಲ.';

  @override
  String get failureInvalidExportDimensionsTitle => 'ಅಮಾನ್ಯ ರಫ್ತು ಗಾತ್ರ';

  @override
  String get failureInvalidExportDimensionsDetail =>
      'ಅಗಲ, ಎತ್ತರ ಮತ್ತು ಅಂಚುಗಳನ್ನು ಪರಿಶೀಲಿಸಿ.';

  @override
  String get failureSizeUnattainableTitle => 'ಆ ಫೈಲ್ ಗಾತ್ರ ತಲುಪಲು ಸಾಧ್ಯವಿಲ್ಲ';

  @override
  String get failureSizeUnattainableDetail =>
      'ಕಡಿಮೆ ಗುಣಮಟ್ಟದಲ್ಲೂ ಫಲಿತಾಂಶ ಮಿತಿಗಿಂತ ದೊಡ್ಡದಾಗಿದೆ. ಚಿಕ್ಕದಾಗಿಸಲು ಅನುಮತಿಸಿ ಅಥವಾ ಮಿತಿ ಹೆಚ್ಚಿಸಿ.';

  @override
  String get failurePdfGenerationFailedTitle => 'PDF ವಿಫಲವಾಗಿದೆ';

  @override
  String get failurePdfGenerationFailedDetail =>
      'ಒಂದು ಪುಟವನ್ನು ರಚಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get failureImageProcessingFailedTitle => 'ಸಂಪಾದನೆ ವಿಫಲವಾಗಿದೆ';

  @override
  String get failureImageProcessingFailedDetail =>
      'ಚಿತ್ರಕ್ಕೆ ಬದಲಾವಣೆ ಅನ್ವಯಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಏನೂ ಬದಲಾಗಿಲ್ಲ.';

  @override
  String get failureNobodyInPictureTitle => 'ಈ ಫೋಟೋದಲ್ಲಿ ಯಾರೂ ಕಂಡುಬಂದಿಲ್ಲ';

  @override
  String get failureNobodyInPictureDetail =>
      'ಹಿನ್ನೆಲೆಗೆ ವ್ಯಕ್ತಿಯ ಮುಖ ಮತ್ತು ಭುಜಗಳು ಕಾಣುವ ಫೋಟೋ ಬೇಕು.';

  @override
  String get failureSyncAuthRequiredTitle => 'ಮತ್ತೆ ಸೈನ್ ಇನ್ ಮಾಡಿ';

  @override
  String get failureSyncAuthRequiredDetail =>
      'Google Drive ಪ್ರವೇಶದ ಅವಧಿ ಮುಗಿದಿದೆ.';

  @override
  String get failureSwitchFilesTitle => 'ಕೆಲವು ಫೈಲ್‌ಗಳು Drive ನಲ್ಲಿ ಮಾತ್ರ ಇವೆ';

  @override
  String get failureSwitchFilesDetail =>
      'ಈಗ ಬ್ಯಾಕಪ್ ಮಾಡಿ ಒತ್ತಿ, ಅವು ಈ ಫೋನ್‌ಗೆ ಡೌನ್‌ಲೋಡ್ ಆಗಲಿ, ನಂತರ ಖಾತೆ ಬದಲಿಸಿ.';

  @override
  String get failureSwitchOtherVaultTitle => 'ಆ ಖಾತೆಯಲ್ಲಿ ಬೇರೆ ವಾಲ್ಟ್ ಇದೆ';

  @override
  String get failureSwitchOtherVaultDetail =>
      'ಅದು ಈಗಾಗಲೇ ಬೇರೆ dokki ವಾಲ್ಟ್‌ನ ಬ್ಯಾಕಪ್ ಇಟ್ಟುಕೊಂಡಿದೆ. ಎರಡೂ ಬೆರೆಯದಂತೆ ಬೇರೆ ಖಾತೆ ಆರಿಸಿ.';

  @override
  String get failureSyncTransportTitle => 'ನೆಟ್‌ವರ್ಕ್ ಸಮಸ್ಯೆ';

  @override
  String get failureSyncTransportDetail =>
      'ನೀವು ಮತ್ತೆ ಆನ್‌ಲೈನ್ ಬಂದಾಗ ಸಿಂಕ್ ಮುಂದುವರಿಯುತ್ತದೆ.';

  @override
  String get failureCloudRateLimitedTitle => 'ನಿಧಾನಗೊಳಿಸಲಾಗುತ್ತಿದೆ';

  @override
  String get failureCloudRateLimitedDetail =>
      'Google Drive ಕಾಯಲು ಹೇಳಿದೆ. ಸಿಂಕ್ ಸ್ವಯಂಚಾಲಿತವಾಗಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸುತ್ತದೆ.';

  @override
  String get failureCloudQuotaExceededTitle => 'Drive ತುಂಬಿದೆ';

  @override
  String get failureCloudQuotaExceededDetail =>
      'Google Drive ನಲ್ಲಿ ಸ್ಥಳ ಖಾಲಿಯಾಗುವವರೆಗೆ ಅಪ್‌ಲೋಡ್‌ಗಳನ್ನು ನಿಲ್ಲಿಸಲಾಗಿದೆ.';

  @override
  String get failureRemoteObjectMissingTitle => 'Drive ನಲ್ಲಿ ಇಲ್ಲ';

  @override
  String get failureRemoteObjectMissingDetail =>
      'ಸಿಂಕ್ ಆದ ಒಂದು ಫೈಲ್ ಅನ್ನು Drive ನಿಂದ ಅಳಿಸಲಾಗಿದೆ. ಅದನ್ನು ಮತ್ತೆ ಅಪ್‌ಲೋಡ್ ಮಾಡಲಾಗುತ್ತದೆ.';

  @override
  String get failureRemoteObjectTamperedTitle => 'Drive ಫೈಲ್ ತಿರಸ್ಕರಿಸಲಾಗಿದೆ';

  @override
  String get failureRemoteObjectTamperedDetail =>
      'ಸಿಂಕ್ ಆದ ಒಂದು ಫೈಲ್ ಸಮಗ್ರತೆ ಪರಿಶೀಲನೆಯಲ್ಲಿ ವಿಫಲವಾಯಿತು ಮತ್ತು ಅದನ್ನು ಪ್ರತ್ಯೇಕಿಸಲಾಗಿದೆ.';

  @override
  String get failureVersionConflictTitle => 'ಎರಡು ಸಾಧನಗಳಲ್ಲಿ ಸಂಪಾದಿಸಲಾಗಿದೆ';

  @override
  String get failureVersionConflictDetail =>
      'ಎರಡೂ ಆವೃತ್ತಿಗಳನ್ನು ಇರಿಸಲಾಗಿದೆ. ಯಾವುದನ್ನು ತೋರಿಸಬೇಕೆಂದು ಆಯ್ಕೆಮಾಡಿ.';

  @override
  String get failureSyncRequiresUpgradeTitle => 'dokki ಅಪ್‌ಡೇಟ್ ಮಾಡಿ';

  @override
  String get failureSyncRequiresUpgradeDetail =>
      'ಈ ಆವೃತ್ತಿ ಇನ್ನೂ ಓದಲಾಗದ ಡೇಟಾವನ್ನು ಬೇರೊಂದು ಸಾಧನ ಬರೆದಿದೆ.';

  @override
  String get failureCancelledTitle => 'ರದ್ದುಗೊಳಿಸಲಾಗಿದೆ';

  @override
  String get failureCancelledDetail => 'ಏನೂ ಬದಲಾಗಿಲ್ಲ.';

  @override
  String get failureInterruptedTitle => 'ಮಧ್ಯದಲ್ಲಿ ನಿಂತಿದೆ';

  @override
  String get failureInterruptedDetail => 'ಇದು ಸ್ವಯಂಚಾಲಿತವಾಗಿ ಮುಂದುವರಿಯುತ್ತದೆ.';

  @override
  String get failureUnknownTitle => 'ಏನೋ ತಪ್ಪಾಗಿದೆ';

  @override
  String get failureUnknownDetail => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get failureWrongPassphraseTitle => 'ತಪ್ಪು ಪಿನ್';

  @override
  String get failureActionChooseAnother => 'ಬೇರೊಂದನ್ನು ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get failureActionRetry => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get failureActionUnlock => 'ಅನ್‌ಲಾಕ್';

  @override
  String get failureActionRecover => 'ಮರುಪಡೆಯಿರಿ';

  @override
  String get failureActionOpenSettings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ';

  @override
  String get failureActionFreeUpSpace => 'ಸ್ಥಳ ಖಾಲಿ ಮಾಡಿ';

  @override
  String get failureActionSignIn => 'ಸೈನ್ ಇನ್';

  @override
  String get failureActionReview => 'ಪರಿಶೀಲಿಸಿ';

  @override
  String entryTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ಫೋಟೋ',
      'id': 'ಗುರುತಿನ ಚೀಟಿ',
      'signature': 'ಸಹಿ',
      'thumbprint': 'ಹೆಬ್ಬೆರಳ ಗುರುತು',
      'document': 'ದಾಖಲೆ',
      'other': 'ಐಟಂ',
    });
    return '$_temp0';
  }

  @override
  String entryTypePlural(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ಫೋಟೋಗಳು',
      'id': 'ಗುರುತಿನ ಚೀಟಿಗಳು',
      'signature': 'ಸಹಿಗಳು',
      'thumbprint': 'ಹೆಬ್ಬೆರಳ ಗುರುತುಗಳು',
      'document': 'ದಾಖಲೆಗಳು',
      'other': 'ಐಟಂಗಳು',
    });
    return '$_temp0';
  }

  @override
  String entryTypeHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ಪಾಸ್‌ಪೋರ್ಟ್ ಫೋಟೋ, ಹೆಡ್‌ಶಾಟ್, ಯಾವುದೇ ಒಂದು ಚಿತ್ರ.',
      'id': 'ಕಾರ್ಡ್‌ನ ಮುಂಭಾಗ ಮತ್ತು ಹಿಂಭಾಗ, ಒಟ್ಟಿಗೆ ಸಂಪಾದಿಸಲಾಗುತ್ತದೆ.',
      'signature': 'ಬಿಳಿಯ ಮೇಲೆ ನಿಮ್ಮ ಸಹಿ, ಫಾರ್ಮ್‌ಗಳಲ್ಲಿ ಇರಿಸಲು ಸಿದ್ಧ.',
      'thumbprint':
          'ಹೆಬ್ಬೆರಳಿಗೆ ಶಾಯಿ ಹಚ್ಚಿ ಬಿಳಿ ಕಾಗದದ ಮೇಲೆ ಒತ್ತಿ, ನಂತರ ಉತ್ತಮ ಬೆಳಕಿನಲ್ಲಿ ನೇರವಾಗಿ ಮೇಲಿನಿಂದ ಫೋಟೋ ತೆಗೆಯಿರಿ. ಸಂಪಾದಿಸಿ → ಫಿಲ್ಟರ್ → ಶಾರ್ಪನ್ ಗುರುತನ್ನು ಸ್ಪಷ್ಟಗೊಳಿಸುತ್ತದೆ.',
      'document':
          'ಹಲವು ಪುಟಗಳು: ಪುಟಗಳನ್ನು ಸೇರಿಸಿ, ಕ್ರಮ ಬದಲಿಸಿ, ನಂತರ ಒಂದೇ PDF ಆಗಿ ರಫ್ತು ಮಾಡಿ.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String entryUntitled(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ಹೆಸರಿಲ್ಲದ ಫೋಟೋ',
      'id': 'ಹೆಸರಿಲ್ಲದ ಗುರುತಿನ ಚೀಟಿ',
      'signature': 'ಹೆಸರಿಲ್ಲದ ಸಹಿ',
      'thumbprint': 'ಹೆಸರಿಲ್ಲದ ಹೆಬ್ಬೆರಳ ಗುರುತು',
      'document': 'ಹೆಸರಿಲ್ಲದ ದಾಖಲೆ',
      'other': 'ಹೆಸರಿಲ್ಲದ್ದು',
    });
    return '$_temp0';
  }

  @override
  String entryPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಪುಟಗಳು',
      one: '1 ಪುಟ',
    );
    return '$_temp0';
  }

  @override
  String entrySideCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಬದಿಗಳು',
      one: '1 ಬದಿ',
    );
    return '$_temp0';
  }

  @override
  String get homeLockNow => 'ಈಗ ಲಾಕ್ ಮಾಡಿ';

  @override
  String get homeSettings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get homeEmptyTitle => 'ನಿಮ್ಮ ವಾಲ್ಟ್ ಖಾಲಿಯಾಗಿದೆ';

  @override
  String get homeEmptyMessage =>
      'ಫೋಟೋ, ಗುರುತಿನ ಚೀಟಿ ಅಥವಾ ದಾಖಲೆ ಸೇರಿಸಲು + ಒತ್ತಿ. ಬಂದ ತಕ್ಷಣವೇ ಎಲ್ಲವನ್ನೂ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಾಡಲಾಗುತ್ತದೆ.';

  @override
  String homeEmptyFiltered(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ಇನ್ನೂ ಫೋಟೋಗಳಿಲ್ಲ',
      'id': 'ಇನ್ನೂ ಗುರುತಿನ ಚೀಟಿಗಳಿಲ್ಲ',
      'signature': 'ಇನ್ನೂ ಸಹಿಗಳಿಲ್ಲ',
      'thumbprint': 'ಇನ್ನೂ ಹೆಬ್ಬೆರಳ ಗುರುತುಗಳಿಲ್ಲ',
      'document': 'ಇನ್ನೂ ದಾಖಲೆಗಳಿಲ್ಲ',
      'other': 'ಇನ್ನೂ ಏನೂ ಇಲ್ಲ',
    });
    return '$_temp0';
  }

  @override
  String get homeAdd => 'ಸೇರಿಸಿ';

  @override
  String get homeNoMatches => 'ಹೊಂದಾಣಿಕೆ ಇಲ್ಲ';

  @override
  String get homeNoMatchesMessage => 'ಬೇರೆ ಏನನ್ನಾದರೂ ಹುಡುಕಿ ನೋಡಿ.';

  @override
  String get homeFilterAll => 'ಎಲ್ಲಾ';

  @override
  String get commonClear => 'ತೆರವುಗೊಳಿಸಿ';

  @override
  String get commonRetry => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get sourceCamera => 'ಕ್ಯಾಮೆರಾ';

  @override
  String get sourceGallery => 'ಗ್ಯಾಲರಿ';

  @override
  String get sourcePdf => 'PDF';

  @override
  String get unlockTitle => 'dokki ಲಾಕ್ ಆಗಿದೆ';

  @override
  String get unlockButton => 'ಅನ್‌ಲಾಕ್ ಮಾಡಿ';

  @override
  String get unlockPromptTitle => 'dokki ಅನ್‌ಲಾಕ್ ಮಾಡಿ';

  @override
  String get unlockPromptSubtitle =>
      'ನಿಮ್ಮ ಬೆರಳಚ್ಚು, ಮುಖ ಅಥವಾ ಸ್ಕ್ರೀನ್ ಲಾಕ್ ಬಳಸಿ';

  @override
  String get unlockKeyInvalidated =>
      'ಈ ಫೋನ್‌ನ ಸ್ಕ್ರೀನ್ ಲಾಕ್ ಬದಲಾಗಿದೆ, ಆದ್ದರಿಂದ Android dokki ಯ ಕೀಯನ್ನು ತೆಗೆದುಹಾಕಿದೆ. ನಿಮ್ಮ ಬ್ಯಾಕಪ್ ಇರುವ Google ಖಾತೆಯ ಮೂಲಕ ಮುಂದುವರಿಸಿ, ಎಲ್ಲವೂ ಮತ್ತೆ ತೆರೆಯುತ್ತದೆ.';

  @override
  String get unlockReasonUser =>
      'ಬೆರಳಚ್ಚು, ಮುಖ ಅಥವಾ ಸ್ಕ್ರೀನ್ ಲಾಕ್‌ನಿಂದ ಅನ್‌ಲಾಕ್ ಮಾಡುವವರೆಗೆ ನಿಮ್ಮ ದಾಖಲೆಗಳು ಸೀಲ್ ಆಗಿರುತ್ತವೆ.';

  @override
  String get unlockReasonPlatform => 'ಫೋನ್ ಲಾಕ್ ಆದಾಗ ಲಾಕ್ ಆಯಿತು.';

  @override
  String get openingVault => 'ನಿಮ್ಮ ವಾಲ್ಟ್ ತೆರೆಯುತ್ತಿದೆ…';

  @override
  String get openingTryAgain => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get openingLock => 'ಲಾಕ್';

  @override
  String get timeJustNow => 'ಈಗಷ್ಟೇ';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ನಿಮಿಷ ಹಿಂದೆ',
      one: '1 ನಿಮಿಷ ಹಿಂದೆ',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಗಂಟೆ ಹಿಂದೆ',
      one: '1 ಗಂಟೆ ಹಿಂದೆ',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'ನಿನ್ನೆ';

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ದಿನಗಳ ಹಿಂದೆ',
      one: '1 ದಿನದ ಹಿಂದೆ',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'ರದ್ದುಮಾಡಿ';

  @override
  String get commonDelete => 'ಅಳಿಸಿ';

  @override
  String get commonShare => 'ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get commonSaveToDownloads => 'ಡೌನ್‌ಲೋಡ್‌ಗಳಿಗೆ ಉಳಿಸಿ';

  @override
  String get detailRemove => 'ತೆಗೆದುಹಾಕಿ';

  @override
  String get detailDeletedTitle => 'ಈ ಐಟಂ ಅಳಿಸಲಾಗಿದೆ';

  @override
  String get detailDeletedMessage => 'ಇದು ಈಗ ವಾಲ್ಟ್‌ನಲ್ಲಿ ಇಲ್ಲ.';

  @override
  String get detailEditDetails => 'ವಿವರಗಳನ್ನು ಸಂಪಾದಿಸಿ';

  @override
  String get detailActionEdit => 'ಸಂಪಾದಿಸಿ';

  @override
  String get detailActionHistory => 'ಇತಿಹಾಸ';

  @override
  String get detailSectionDetails => 'ವಿವರಗಳು';

  @override
  String get detailSectionPages => 'ಪುಟಗಳು';

  @override
  String get detailSectionRecentExports => 'ಇತ್ತೀಚಿನ ರಫ್ತುಗಳು';

  @override
  String get slotFront => 'ಮುಂಭಾಗ';

  @override
  String get slotBack => 'ಹಿಂಭಾಗ';

  @override
  String slotPageOf(int page, int total) {
    return 'ಪುಟ $page / $total';
  }

  @override
  String exportStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'CANCELLED': 'ರದ್ದು',
      'FAILED': 'ವಿಫಲ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportAgain => 'ಮತ್ತೆ ರಫ್ತು ಮಾಡಿ';

  @override
  String get exportKeptUntilToday => 'ಇಂದಿನವರೆಗೆ ಇರಿಸಲಾಗಿದೆ';

  @override
  String get exportKeptUntilTomorrow => 'ನಾಳೆಯವರೆಗೆ ಇರಿಸಲಾಗಿದೆ';

  @override
  String exportKeptForDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಇನ್ನೂ $count ದಿನ ಇರಿಸಲಾಗುತ್ತದೆ',
    );
    return '$_temp0';
  }

  @override
  String exportPaperName(String paper) {
    String _temp0 = intl.Intl.selectLogic(paper, {
      'A5': 'A5',
      'LETTER': 'Letter',
      'LEGAL': 'Legal',
      'CUSTOM': 'ಕಸ್ಟಮ್ ಗಾತ್ರ',
      'other': 'A4',
    });
    return '$_temp0';
  }

  @override
  String exportPurposePdf(String layout, String paper) {
    String _temp0 = intl.Intl.selectLogic(layout, {
      'sideBySide': '$paper PDF, ಅಕ್ಕಪಕ್ಕ',
      'vertical': '$paper PDF, ಮೇಲೆ-ಕೆಳಗೆ',
      'grid': '$paper PDF, ಒಂದು ಪುಟದಲ್ಲಿ 4',
      'flow': '$paper PDF, ಕಾರ್ಡ್ ಗಾತ್ರದಲ್ಲಿ',
      'tile': '$paper PDF, ಮುದ್ರಣ ಹಾಳೆ',
      'other': '$paper PDF',
    });
    return '$_temp0';
  }

  @override
  String get exportPurposeLossless => 'ಲಾಸ್‌ಲೆಸ್ PNG';

  @override
  String exportPurposeEmail(String size) {
    return 'ಇಮೇಲ್‌ಗೆ ಸೂಕ್ತ (≈$size)';
  }

  @override
  String get presetFullQuality => 'ಪೂರ್ಣ ಗುಣಮಟ್ಟ';

  @override
  String get warnTargetSizeMissed =>
      'ಕೇಳಿದ ಗಾತ್ರದ 10% ಒಳಗೆ ತರಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ; ಇದು ಅತ್ಯಂತ ಹತ್ತಿರದ್ದು.';

  @override
  String get warnQualityFloorReached =>
      'ಇದನ್ನು ತಲುಪಲು ಕನಿಷ್ಠ ಗುಣಮಟ್ಟದವರೆಗೆ ಸಂಕುಚಿಸಲಾಗಿದೆ.';

  @override
  String get warnUpscaledBeyondSource => 'ಮೂಲಕ್ಕಿಂತ ದೊಡ್ಡದು — ಹಿಗ್ಗಿಸಲಾಗಿದೆ.';

  @override
  String get warnSourceEvicted =>
      'ಈ ಆವೃತ್ತಿಯನ್ನು ಮೊದಲು ಅದರ ಸಂಪಾದನೆ ಇತಿಹಾಸದಿಂದ ಮರುನಿರ್ಮಿಸಲಾಗಿದೆ.';

  @override
  String get warnAspectRatioAdjusted =>
      'ಹೊಂದಿಕೊಳ್ಳಲು ಅನುಪಾತವನ್ನು ಬದಲಾಯಿಸಲಾಗಿದೆ.';

  @override
  String get warnSourceChanged =>
      'ನಿಖರ ಆವೃತ್ತಿ ಲಭ್ಯವಿರಲಿಲ್ಲ; ಬದಲಿಗೆ ಪ್ರಸ್ತುತದ್ದನ್ನು ಬಳಸಲಾಗಿದೆ.';

  @override
  String get warnSuboptimalDpi => 'ಆ ಗಾತ್ರಕ್ಕೆ ಮುದ್ರಣ ರೆಸಲ್ಯೂಶನ್‌ಗಿಂತ ಕಡಿಮೆ.';

  @override
  String get warnDimensionsReducedForSize =>
      'ನೀವು ಹೊಂದಿಸಿದ ಗಾತ್ರದೊಳಗೆ ಬರಲು ಚಿಕ್ಕದಾಗಿಸಲಾಗಿದೆ — ಅದೇ ಆಕಾರ, ಕಡಿಮೆ ಪಿಕ್ಸೆಲ್‌ಗಳು.';

  @override
  String get warnBelowMinimumSize =>
      'ನೀವು ಹೊಂದಿಸಿದ ಕನಿಷ್ಠ ಗಾತ್ರ ತಲುಪಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ; ಮೂಲದಿಂದ ಇದಕ್ಕಿಂತ ದೊಡ್ಡದಾಗುವುದಿಲ್ಲ.';

  @override
  String get commonSave => 'ಉಳಿಸಿ';

  @override
  String get commonClose => 'ಮುಚ್ಚಿ';

  @override
  String get commonReset => 'ರೀಸೆಟ್';

  @override
  String get editTitle => 'ಸಂಪಾದಿಸಿ';

  @override
  String get editUndo => 'ರದ್ದುಗೊಳಿಸಿ';

  @override
  String get editPreviewUnavailable => 'ಮುನ್ನೋಟ ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get editHintIdle =>
      'ಸಂಪಾದನೆಗಳು ಮೊದಲು ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ. ನೀವು ಉಳಿಸುವವರೆಗೆ ಏನೂ ಬದಲಾಗುವುದಿಲ್ಲ.';

  @override
  String editHintPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ಸಂಪಾದನೆಗಳು ಬಾಕಿ ಇವೆ. ಉಳಿಸಿದರೆ ಹೊಸ ಆವೃತ್ತಿ ರಚನೆಯಾಗುತ್ತದೆ; ಪ್ರಸ್ತುತದ್ದು ಇತಿಹಾಸದಲ್ಲಿ ಉಳಿಯುತ್ತದೆ.',
      one:
          '1 ಸಂಪಾದನೆ ಬಾಕಿ ಇದೆ. ಉಳಿಸಿದರೆ ಹೊಸ ಆವೃತ್ತಿ ರಚನೆಯಾಗುತ್ತದೆ; ಪ್ರಸ್ತುತದ್ದು ಇತಿಹಾಸದಲ್ಲಿ ಉಳಿಯುತ್ತದೆ.',
    );
    return '$_temp0';
  }

  @override
  String get editToolStraighten => 'ನೇರಗೊಳಿಸಿ';

  @override
  String get editToolCrop => 'ಕ್ರಾಪ್';

  @override
  String get editToolRotate => 'ತಿರುಗಿಸಿ';

  @override
  String get editToolFilter => 'ಫಿಲ್ಟರ್';

  @override
  String get editToolBackdrop => 'ಹಿನ್ನೆಲೆ';

  @override
  String adjustTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'brightness': 'ಪ್ರಕಾಶ',
      'contrast': 'ಕಾಂಟ್ರಾಸ್ಟ್',
      'exposure': 'ಎಕ್ಸ್‌ಪೋಶರ್',
      'highlights': 'ಹೈಲೈಟ್ಸ್',
      'shadows': 'ನೆರಳುಗಳು',
      'color': 'ಬಣ್ಣ',
      'warmth': 'ಬೆಚ್ಚನೆ',
      'sharpness': 'ತೀಕ್ಷ್ಣತೆ',
      'other': 'ಹೊಂದಿಸಿ',
    });
    return '$_temp0';
  }

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'original': 'ಮೂಲ',
      'magicColor': 'ಮ್ಯಾಜಿಕ್ ಕಲರ್',
      'magicCard': 'ಮ್ಯಾಜಿಕ್ ಕಲರ್',
      'noShadow': 'ನೆರಳು ಇಲ್ಲದೆ',
      'lighten': 'ಪ್ರಕಾಶಗೊಳಿಸಿ',
      'grayscale': 'ಗ್ರೇಸ್ಕೇಲ್',
      'blackAndWhite': 'ಕಪ್ಪು ಬಿಳುಪು',
      'boldPrint': 'ಗಾಢ ಮುದ್ರಣ',
      'inkSaver': 'ಕಡಿಮೆ ಶಾಯಿ',
      'cleanInk': 'ಸ್ವಚ್ಛ ಶಾಯಿ',
      'blackInk': 'ಕಪ್ಪು ಶಾಯಿ',
      'blueInk': 'ನೀಲಿ ಶಾಯಿ',
      'sharpen': 'ಶಾರ್ಪನ್',
      'auto': 'ಆಟೋ',
      'bright': 'ಪ್ರಕಾಶಮಾನ',
      'vivid': 'ಗಾಢ ಬಣ್ಣ',
      'crisp': 'ಸ್ಪಷ್ಟ',
      'warm': 'ಬೆಚ್ಚಗೆ',
      'cool': 'ತಂಪು',
      'monochrome': 'ಕಪ್ಪು ಬಿಳುಪು',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String editUseOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಎಲ್ಲಾ $count ಪುಟಗಳಿಗೂ ಹಾಕಿ',
    );
    return '$_temp0';
  }

  @override
  String get editUseOnBothSides => 'ಎರಡೂ ಬದಿಗೆ ಹಾಕಿ';

  @override
  String editOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಎಲ್ಲಾ $count ಪುಟಗಳಲ್ಲೂ ಇದೆ',
    );
    return '$_temp0';
  }

  @override
  String get editOnBothSides => 'ಎರಡೂ ಬದಿಯಲ್ಲೂ ಇದೆ';

  @override
  String get editBefore => 'ಮೊದಲು';

  @override
  String get editBeforeHint => 'ಚಿತ್ರ ಮೊದಲು ಹೇಗಿತ್ತು ಎಂದು ನೋಡಲು ಒತ್ತಿ ಹಿಡಿಯಿರಿ';

  @override
  String get editBackdropSubtitle =>
      'ವ್ಯಕ್ತಿಯನ್ನು ಗುರುತಿಸಿ, ಅವರ ಹಿಂದಿರುವ ಎಲ್ಲವನ್ನೂ ತೆಗೆದು, ಆ ಜಾಗದಲ್ಲಿ ನೀವು ಆಯ್ಕೆಮಾಡಿದ ಬಣ್ಣ ತುಂಬುತ್ತದೆ. ಇದು ಫೋನ್‌ನಲ್ಲೇ ನಡೆಯುತ್ತದೆ; ಫೋಟೋ ಎಲ್ಲಿಗೂ ಅಪ್‌ಲೋಡ್ ಆಗುವುದಿಲ್ಲ.';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'ತಿಳಿ ನೀಲಿ',
      'white': 'ಬಿಳಿ',
      'offWhite': 'ಮಾಸಲು ಬಿಳಿ',
      'grey': 'ಬೂದು',
      'red': 'ಕೆಂಪು',
      'own': 'ನಿಮ್ಮ ಬಣ್ಣ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get backdropTouchUp => 'ಅಳಿಸಿ ಅಥವಾ ಮರಳಿ ತನ್ನಿ';

  @override
  String get backdropRemove => 'ತೆಗೆದುಹಾಕಿ';

  @override
  String get backdropWorking => 'ವ್ಯಕ್ತಿಯನ್ನು ಹುಡುಕಲಾಗುತ್ತಿದೆ…';

  @override
  String get brushErase => 'ಅಳಿಸಿ';

  @override
  String get brushRestore => 'ಮರಳಿ ತನ್ನಿ';

  @override
  String get brushSize => 'ಬ್ರಷ್ ಗಾತ್ರ';

  @override
  String get brushWhole => 'ಇಡೀ ಚಿತ್ರ ತೋರಿಸಿ';

  @override
  String get brushEraseHint =>
      'ತೆಗೆಯಬೇಕಾದ ಭಾಗದ ಮೇಲೆ ಬೆರಳು ಆಡಿಸಿ. ಎರಡು ಬೆರಳುಗಳಿಂದ ಜೂಮ್ ಮಾಡಿ.';

  @override
  String get brushRestoreHint =>
      'ಬಿಟ್ಟುಹೋದ ಭಾಗದ ಮೇಲೆ ಬೆರಳು ಆಡಿಸಿ: ಅದು ಮಸುಕಾಗಿ ಕಾಣುತ್ತದೆ. ಎರಡು ಬೆರಳುಗಳಿಂದ ಜೂಮ್ ಮಾಡಿ.';

  @override
  String get eraserAll => 'ಎಲ್ಲವೂ';

  @override
  String get eraserAllHint =>
      'ತೆಗೆಯಬೇಕಾದ ಭಾಗದ ಮೇಲೆ ಬೆರಳು ಆಡಿಸಿ: ಅಲ್ಲಿ ಸ್ವಚ್ಛ ಕಾಗದ ಬರುತ್ತದೆ. ಎರಡು ಬೆರಳುಗಳಿಂದ ಜೂಮ್ ಮಾಡಿ.';

  @override
  String get eraserStains => 'ಕಲೆ ಮಾತ್ರ';

  @override
  String get eraserStainsHint =>
      'ಕಲೆಯ ಮೇಲೆ ಬೆರಳು ಆಡಿಸಿ: ಬರಹ ಹಾಗೇ ಇರುತ್ತದೆ, ಉಳಿದದ್ದು ಸ್ವಚ್ಛವಾಗುತ್ತದೆ. ಎರಡು ಬೆರಳುಗಳಿಂದ ಜೂಮ್ ಮಾಡಿ.';

  @override
  String get editChipRotated => 'ತಿರುಗಿಸಲಾಗಿದೆ';

  @override
  String get editChipCropped => 'ಕ್ರಾಪ್ ಮಾಡಲಾಗಿದೆ';

  @override
  String get editChipStraightened => 'ನೇರಗೊಳಿಸಲಾಗಿದೆ';

  @override
  String editChipBackdrop(String color) {
    return 'ಹಿನ್ನೆಲೆ: $color';
  }

  @override
  String get editChipTouchedUp => 'ಕಟೌಟ್ ಸರಿಪಡಿಸಲಾಗಿದೆ';

  @override
  String get editSaving => 'ಉಳಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String editSavingOf(int done, int total) {
    return '$total ರಲ್ಲಿ $done ಉಳಿಸಲಾಗುತ್ತಿದೆ…';
  }

  @override
  String get editDiscardTitle => 'ಸಂಪಾದನೆಗಳನ್ನು ತ್ಯಜಿಸಬೇಕೇ?';

  @override
  String get editDiscardBody => 'ಇದುವರೆಗೆ ಏನೂ ಉಳಿಸಲಾಗಿಲ್ಲ.';

  @override
  String get editKeepEditing => 'ಸಂಪಾದನೆ ಮುಂದುವರಿಸಿ';

  @override
  String get editDiscard => 'ತ್ಯಜಿಸಿ';

  @override
  String get cropFree => 'ಮುಕ್ತ';

  @override
  String get cropHint =>
      'ಮೂಲೆಗಳನ್ನು ಎಳೆಯಿರಿ, ಅಥವಾ ಆಕಾರವನ್ನು ಲಾಕ್ ಮಾಡಲು ಒಂದು ಆಕಾರ ಆಯ್ಕೆಮಾಡಿ.';

  @override
  String get cropSquare => 'ಚೌಕ';

  @override
  String get cropA4Page => 'A4 ಪುಟ';

  @override
  String printSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passport': 'ಪಾಸ್‌ಪೋರ್ಟ್ 35 × 45',
      'stamp': 'ಸ್ಟ್ಯಾಂಪ್ 20 × 25',
      'visa': 'ವೀಸಾ 2 × 2 in',
      'square': 'ಚೌಕ 1:1',
      'postcard': 'ಪೋಸ್ಟ್‌ಕಾರ್ಡ್ 4 × 6 in',
      'formBox': 'ಫಾರ್ಮ್ ಬಾಕ್ಸ್ 35 × 15',
      'wide': 'ಅಗಲ 50 × 20',
      'cheque': 'ಚೆಕ್ 60 × 15',
      'impression': 'ಗುರುತು 30 × 30',
      'small': 'ಸಣ್ಣ 20 × 20',
      'box': 'ಬಾಕ್ಸ್ 35 × 35',
      'card': 'ಕಾರ್ಡ್ 85.6 × 54',
      'halfCard': 'ಅರ್ಧ ಕಾರ್ಡ್ 43 × 54',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get cornerTitle => 'ಮೂಲೆಗಳನ್ನು ಹೊಂದಿಸಿ';

  @override
  String get cornerAuto => 'ಸ್ವಯಂ';

  @override
  String get cornerNotConvex =>
      'ಮೂಲೆಗಳು ಒಂದನ್ನೊಂದು ದಾಟಬಾರದು: ಆಕಾರವನ್ನು ಉಬ್ಬಿನಂತೆ (convex) ಇರಿಸಿ.';

  @override
  String get cornerNothingFound =>
      'ಅಂಚುಗಳು ಸ್ವಯಂಚಾಲಿತವಾಗಿ ಸಿಗಲಿಲ್ಲ — ಮೂಲೆಗಳನ್ನು ದಾಖಲೆಯ ಮೇಲೆ ಎಳೆಯಿರಿ.';

  @override
  String get cornerDrag => 'ಮೂಲೆಗಳನ್ನು ದಾಖಲೆಯ ಅಂಚುಗಳಿಗೆ ಎಳೆಯಿರಿ.';

  @override
  String get historyExplain =>
      'ಮೂಲವನ್ನು ಶಾಶ್ವತವಾಗಿ ಇರಿಸಲಾಗುತ್ತದೆ. ಇತ್ತೀಚಿನ ಸಂಪಾದನೆಗಳು ತಮ್ಮ ಪಿಕ್ಸೆಲ್‌ಗಳನ್ನು ಇರಿಸುತ್ತವೆ; ಹಳೆಯವು ತಮ್ಮ ವಿಧಾನವನ್ನು ಇರಿಸಿ ಬೇಕಾದಾಗ ಮರುನಿರ್ಮಾಣವಾಗುತ್ತವೆ.';

  @override
  String get historyOriginal => 'ಮೂಲ';

  @override
  String get historyDownloading => 'Drive ನಿಂದ ಡೌನ್‌ಲೋಡ್ ಆಗುತ್ತಿದೆ';

  @override
  String get historyRebuilds => 'ಬೇಕಾದಾಗ ಮರುನಿರ್ಮಾಣವಾಗುತ್ತದೆ';

  @override
  String get historyUnavailable => 'ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get historyCurrent => 'ಪ್ರಸ್ತುತ';

  @override
  String opName(String op) {
    String _temp0 = intl.Intl.selectLogic(op, {
      'crop': 'ಕ್ರಾಪ್',
      'perspective': 'ನೇರಗೊಳಿಸುವಿಕೆ',
      'rotate': 'ತಿರುಗಿಸುವಿಕೆ',
      'brightness': 'ಪ್ರಕಾಶ',
      'contrast': 'ಕಾಂಟ್ರಾಸ್ಟ್',
      'exposure': 'ಎಕ್ಸ್‌ಪೋಶರ್',
      'sharpen': 'ತೀಕ್ಷ್ಣತೆ',
      'denoise': 'ಶಬ್ದ ಕಡಿತ',
      'resize': 'ಗಾತ್ರ ಬದಲಾವಣೆ',
      'filter': 'ಫಿಲ್ಟರ್',
      'background': 'ಹಿನ್ನೆಲೆ',
      'adjust': 'ಹೊಂದಾಣಿಕೆಗಳು',
      'erase': 'ಅಳಿಸುವಿಕೆ',
      'other': 'ಸಂಪಾದನೆ',
    });
    return '$_temp0';
  }

  @override
  String get detailsFieldTitle => 'ಶೀರ್ಷಿಕೆ';

  @override
  String get detailsFieldNote => 'ಟಿಪ್ಪಣಿ';

  @override
  String get detailsFieldTags => 'ಟ್ಯಾಗ್‌ಗಳು';

  @override
  String get detailsTagsHelper => 'ಅಲ್ಪವಿರಾಮದಿಂದ ಬೇರ್ಪಡಿಸಿ';

  @override
  String get commonDone => 'ಮುಗಿದಿದೆ';

  @override
  String get downloadsUnavailable => 'ಈ ಸಾಧನದಲ್ಲಿ ಡೌನ್‌ಲೋಡ್‌ಗಳ ಫೋಲ್ಡರ್ ಇಲ್ಲ.';

  @override
  String downloadsSaved(String name) {
    return 'ಡೌನ್‌ಲೋಡ್‌ಗಳಿಗೆ ಉಳಿಸಲಾಗಿದೆ: $name';
  }

  @override
  String downloadsSavedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಫೈಲ್‌ಗಳನ್ನು ಡೌನ್‌ಲೋಡ್‌ಗಳಿಗೆ ಉಳಿಸಲಾಗಿದೆ',
    );
    return '$_temp0';
  }

  @override
  String dimensionMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'source': 'ಮೂಲ ಗಾತ್ರ',
      'common': 'ಸಾಮಾನ್ಯ ಗಾತ್ರಗಳು',
      'pixels': 'ಪಿಕ್ಸೆಲ್‌ಗಳು',
      'cm': 'ಸೆಂಟಿಮೀಟರ್',
      'inch': 'ಇಂಚು',
      'ratio': 'ಅನುಪಾತ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ratioPreset(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'square': 'ಚೌಕ 1:1',
      'portrait34': 'ಪೋರ್ಟ್ರೇಟ್ 3:4',
      'landscape43': 'ಲ್ಯಾಂಡ್‌ಸ್ಕೇಪ್ 4:3',
      'portrait23': 'ಪೋರ್ಟ್ರೇಟ್ 2:3',
      'widescreen916': 'ವೈಡ್‌ಸ್ಕ್ರೀನ್ 9:16',
      'passport': 'ಪಾಸ್‌ಪೋರ್ಟ್ ಫೋಟೋ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportTitle => 'ರಫ್ತು';

  @override
  String get exportImagesTitle => 'ಪ್ರತ್ಯೇಕ ಚಿತ್ರಗಳು';

  @override
  String get exportImagesHintSides =>
      'ಮುಂಭಾಗ ಮತ್ತು ಹಿಂಭಾಗ ಎರಡು JPG ಫೈಲ್‌ಗಳಾಗಿ, ಕಂಪ್ರೆಸ್ ಮಾಡಿ, ಮೂಲ ಗಾತ್ರದಲ್ಲಿ.';

  @override
  String exportImagesHintPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ಪುಟಗಳು $count JPG ಫೈಲ್‌ಗಳಾಗಿ, ಕಂಪ್ರೆಸ್ ಮಾಡಿ, ಮೂಲ ಗಾತ್ರದಲ್ಲಿ.',
    );
    return '$_temp0';
  }

  @override
  String exportImagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಚಿತ್ರಗಳು',
      one: '1 ಚಿತ್ರ',
    );
    return '$_temp0';
  }

  @override
  String exportImageOf(int index, int total) {
    return 'ಚಿತ್ರ $index / $total';
  }

  @override
  String get exportKeepTitle => 'ಫೈಲ್ ಅನ್ನು 7 ದಿನ ಇರಿಸಿ';

  @override
  String get exportKeepSubtitle =>
      'ಮತ್ತೆ ರಫ್ತು ಮಾಡದೆ ಇತಿಹಾಸದಿಂದ ಮತ್ತೆ ಹಂಚಿಕೊಳ್ಳಿ. ಇದು ವಾಲ್ಟ್‌ನಲ್ಲಿ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಆಗಿರುತ್ತದೆ.';

  @override
  String get exportPagesNone => 'ಕನಿಷ್ಠ ಒಂದು ಪುಟ ಆಯ್ಕೆಮಾಡಿ.';

  @override
  String exportPagesOne(int total) {
    return '$total ರಲ್ಲಿ 1 ಪುಟ · JPG ಅಥವಾ PDF';
  }

  @override
  String exportPagesSome(int count, int total) {
    return '$total ರಲ್ಲಿ $count ಪುಟಗಳು · PDF';
  }

  @override
  String get exportPages => 'ಪುಟಗಳು';

  @override
  String get exportAllPages => 'ಎಲ್ಲಾ ಪುಟಗಳು';

  @override
  String get exportPaper => 'ಕಾಗದ';

  @override
  String get exportLayout => 'ವಿನ್ಯಾಸ';

  @override
  String get exportPortrait => 'ಪೋರ್ಟ್ರೇಟ್';

  @override
  String get exportLandscape => 'ಲ್ಯಾಂಡ್‌ಸ್ಕೇಪ್';

  @override
  String get exportPerPage => 'ಪ್ರತಿ ಪುಟಕ್ಕೆ';

  @override
  String get exportPerPageCard => 'ಕಾರ್ಡ್';

  @override
  String get exportPerPageSide => '2 ಅಕ್ಕಪಕ್ಕ';

  @override
  String get exportPerPageStack => '2 ಮೇಲೆ-ಕೆಳಗೆ';

  @override
  String exportEachCopyPrints(String size) {
    return 'ಪ್ರತಿ ಪ್ರತಿಯು $size ಗಾತ್ರದಲ್ಲಿ ಮುದ್ರಣಗೊಳ್ಳುತ್ತದೆ.';
  }

  @override
  String exportCopyPrintsAtShape(int width, int height, String name) {
    return 'ಈ ಚಿತ್ರದ ಆಕಾರದಲ್ಲಿ ಪ್ರತಿ ಪ್ರತಿಯು $width × $height mm ನಲ್ಲಿ ಮುದ್ರಣಗೊಳ್ಳುತ್ತದೆ. ಸರಿಯಾಗಿ ಹೊಂದಲು, ಸಂಪಾದನೆಯಲ್ಲಿ $name ಗೆ ಕ್ರಾಪ್ ಮಾಡಿ.';
  }

  @override
  String get exportPrintSize => 'ಮುದ್ರಣ ಗಾತ್ರ';

  @override
  String get exportFitPage => 'ಪುಟಕ್ಕೆ ಹೊಂದಿಸಿ';

  @override
  String get exportCopies => 'ಪ್ರತಿಗಳು';

  @override
  String get exportDimensions => 'ಆಯಾಮಗಳು';

  @override
  String get exportPickSize => 'ಒಂದು ಗಾತ್ರ ಆಯ್ಕೆಮಾಡಿ.';

  @override
  String exportSizeAtDpi(String size, int dpi, int width, int height) {
    return '$size, $dpi dpi ನಲ್ಲಿ — $width × $height px.';
  }

  @override
  String get exportLongEdge => 'ಉದ್ದದ ಬದಿ (px)';

  @override
  String get exportWidth => 'ಅಗಲ';

  @override
  String get exportHeight => 'ಎತ್ತರ';

  @override
  String get exportDpi => 'DPI';

  @override
  String get exportNeedWidthOrHeight => 'ಅಗಲ ಅಥವಾ ಎತ್ತರ (ಅಥವಾ ಎರಡೂ) ನಮೂದಿಸಿ.';

  @override
  String get exportSizeRange => 'ಗಾತ್ರದ ವ್ಯಾಪ್ತಿ';

  @override
  String get exportMinKb => 'ಕನಿಷ್ಠ (KB)';

  @override
  String get exportNoFloor => 'ಕನಿಷ್ಠ ಇಲ್ಲ';

  @override
  String get exportMaxKb => 'ಗರಿಷ್ಠ (KB)';

  @override
  String get exportNoCeiling => 'ಗರಿಷ್ಠ ಇಲ್ಲ';

  @override
  String get exportRangeInvalid => 'ಕನಿಷ್ಠವು ಗರಿಷ್ಠಕ್ಕಿಂತ ದೊಡ್ಡದಾಗಿರಬಾರದು.';

  @override
  String get exportRangeBestEffort =>
      'ಸಾಧ್ಯವಾದಷ್ಟು ಪ್ರಯತ್ನ: ವಿಷಯ ನಿಖರವಾಗಿ ಆ ವ್ಯಾಪ್ತಿಗೆ ಬರಲು ಸಾಧ್ಯವಾಗದಿದ್ದರೆ ಸಂಕುಚನ ಸ್ವಲ್ಪ ಹೊರಗೆ ಹೋಗಬಹುದು.';

  @override
  String get footerTitle => 'ಫೋಟೋದ ಕೆಳಗೆ ಅಡಿಟಿಪ್ಪಣಿ';

  @override
  String get footerSubtitle =>
      'ಫಾರ್ಮ್ ಕೇಳುವಂತೆ ಪ್ರತಿ ಪ್ರತಿಯ ಕೆಳಗಿನ ಪಟ್ಟಿಯಲ್ಲಿ ಮುದ್ರಣಗೊಳ್ಳುತ್ತದೆ.';

  @override
  String get footerName => 'ಹೆಸರು';

  @override
  String get footerNameHint => 'ದಿನಾಂಕ ಮಾತ್ರ ಬೇಕಿದ್ದರೆ ಖಾಲಿ ಬಿಡಿ';

  @override
  String get footerAddDate => 'ಇಂದಿನ ದಿನಾಂಕ ಸೇರಿಸಿ';

  @override
  String get footerBandNote =>
      'ಈ ಸಾಲು ಚಿತ್ರದ ಕೆಳಗೆ 6 mm ಪಟ್ಟಿಯಲ್ಲಿರುತ್ತದೆ; ಚಿತ್ರ ನೀವು ಆಯ್ಕೆಮಾಡಿದ ಮುದ್ರಣ ಗಾತ್ರದಲ್ಲೇ ಇರುತ್ತದೆ.';

  @override
  String get footerLatinOnly =>
      'ಮುದ್ರಿತ ಅಡಿಟಿಪ್ಪಣಿ ಲ್ಯಾಟಿನ್ ಅಕ್ಷರಗಳನ್ನು ಮಾತ್ರ ಸ್ವೀಕರಿಸುತ್ತದೆ. ಸರಿಯಾಗಿ ಮುದ್ರಣವಾಗಲು ಹೆಸರನ್ನು ಇಂಗ್ಲಿಷ್ ಅಕ್ಷರಗಳಲ್ಲಿ (A–Z) ಟೈಪ್ ಮಾಡಿ.';

  @override
  String presetName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'full': 'ಪೂರ್ಣ ಗುಣಮಟ್ಟ',
      'a4pdf': 'A4 PDF (ಮುದ್ರಣಕ್ಕೆ ಸಿದ್ಧ)',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String presetHint(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'a4pdf':
          'ಪ್ರತಿ ಸ್ಕ್ಯಾನ್ ಒಂದು A4 ಪುಟದಲ್ಲಿ; ಗುರುತಿನ ಚೀಟಿಯ ಮುಂಭಾಗ ಮತ್ತು ಹಿಂಭಾಗ ಕಾರ್ಡ್ ಗಾತ್ರದಲ್ಲಿ, ಫೋಟೋಕಾಪಿಯಂತೆ.',
      'other': 'ಮುದ್ರಣ ಮತ್ತು ದಾಖಲೆಗಳಿಗೆ ಉತ್ತಮ.',
    });
    return '$_temp0';
  }

  @override
  String get exportExporting => 'ರಫ್ತು ಮಾಡಲಾಗುತ್ತಿದೆ';

  @override
  String get exportReadyTitle => 'ಹಂಚಿಕೊಳ್ಳಲು ಸಿದ್ಧ';

  @override
  String get exportLeavesUnencrypted =>
      'ಹಂಚಿಕೊಂಡಾಗ ಎನ್‌ಕ್ರಿಪ್ಶನ್ ಇಲ್ಲದೆ ವಾಲ್ಟ್‌ನಿಂದ ಹೊರಹೋಗುತ್ತದೆ';

  @override
  String get exportKeptSevenDays => '7 ದಿನ ಇರಿಸಲಾಗುತ್ತದೆ';

  @override
  String get exportStageChecking => 'ವಿನಂತಿ ಪರಿಶೀಲಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get exportStagePages => 'ಪುಟಗಳನ್ನು ಹುಡುಕಲಾಗುತ್ತಿದೆ…';

  @override
  String get exportStagePreparing => 'ಡಿಕ್ರಿಪ್ಟ್ ಮಾಡಿ ಸಿದ್ಧಪಡಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get exportStageSizing => 'ಸರಿಯಾದ ಗಾತ್ರ ಹುಡುಕಲಾಗುತ್ತಿದೆ…';

  @override
  String get exportStageEncoding => 'ಎನ್‌ಕೋಡ್ ಮಾಡಲಾಗುತ್ತಿದೆ…';

  @override
  String get exportStageSealing => 'ಫಲಿತಾಂಶವನ್ನು ಸೀಲ್ ಮಾಡಲಾಗುತ್ತಿದೆ…';

  @override
  String get exportStageRecording => 'ದಾಖಲಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get settingsSecurity => 'ಭದ್ರತೆ';

  @override
  String settingsModifiedDevice(String signals) {
    return 'ಈ ಸಾಧನದಲ್ಲಿ ಮಾರ್ಪಾಡಿನ ಚಿಹ್ನೆಗಳಿವೆ ($signals). ರಾಜಿಯಾದ ಸಾಧನದಲ್ಲಿ ತೆರೆದ ವಾಲ್ಟ್ ಅನ್ನು ರಕ್ಷಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ.';
  }

  @override
  String get settingsDevKeysTitle => 'ಡೆವಲಪ್‌ಮೆಂಟ್ ಬಿಲ್ಡ್: ಸಾಫ್ಟ್‌ವೇರ್ ಕೀಗಳು';

  @override
  String get settingsDevKeysBody =>
      'ಕೀಗಳನ್ನು ಫೋನ್‌ನ ಸುರಕ್ಷಿತ ಹಾರ್ಡ್‌ವೇರ್‌ನಲ್ಲಿ ಅಲ್ಲ, ಸಾಫ್ಟ್‌ವೇರ್‌ನಲ್ಲಿ ಇಡಲಾಗಿದೆ. ಈ ಬಿಲ್ಡ್ ಪರೀಕ್ಷೆಗಾಗಿ, ನಿಜವಾದ ದಾಖಲೆಗಳಿಗಾಗಿ ಅಲ್ಲ.';

  @override
  String get settingsHardwareKeysTitle => 'ಹಾರ್ಡ್‌ವೇರ್ ಭದ್ರತಾ ಕೀಗಳು';

  @override
  String get settingsHardwareKeysBody =>
      'ಈ ಫೋನ್‌ನಲ್ಲಿ ನಿಮ್ಮ ಫೈಲ್‌ಗಳ ಕೀ ಅದರ ಸುರಕ್ಷಿತ ಹಾರ್ಡ್‌ವೇರ್‌ನಲ್ಲಿದೆ ಮತ್ತು ನಿಮ್ಮ ಬೆರಳಚ್ಚು, ಮುಖ ಅಥವಾ ಸ್ಕ್ರೀನ್ ಲಾಕ್‌ನಿಂದ ಮಾತ್ರ ತೆರೆಯುತ್ತದೆ.';

  @override
  String get settingsRotateKeys => 'ಎನ್‌ಕ್ರಿಪ್ಶನ್ ಕೀಗಳನ್ನು ಬದಲಾಯಿಸಿ';

  @override
  String get settingsRotateKeysIdle =>
      'ಹೊಸ ಮಾಸ್ಟರ್ ಕೀ; ಪ್ರತಿ ಫೈಲ್ ಅದರಲ್ಲಿ ಮತ್ತೆ ಸುತ್ತಲ್ಪಡುತ್ತದೆ';

  @override
  String settingsRotateKeysRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ಫೈಲ್‌ಗಳನ್ನು ಹೊಸ ಕೀಯಲ್ಲಿ ಸುತ್ತಲಾಗುತ್ತಿದೆ: $count ಉಳಿದಿವೆ. ಅಲ್ಲಿಯವರೆಗೆ ವಾಲ್ಟ್ ಬಳಸಬಹುದು.',
    );
    return '$_temp0';
  }

  @override
  String get settingsStorage => 'ಸಂಗ್ರಹಣೆ';

  @override
  String get settingsAbout => 'ಕುರಿತು';

  @override
  String settingsDevice(String id) {
    return 'ಸಾಧನ $id';
  }

  @override
  String get settingsPrivacyNote =>
      'dokki ಯಾವುದೇ ಸರ್ವರ್ ನಡೆಸುವುದಿಲ್ಲ: ನಮಗೆ ಏನೂ ಬರುವುದಿಲ್ಲ. ನೀವು ಹಂಚಿಕೊಂಡಾಗ ಅಥವಾ ಉಳಿಸಿದಾಗ ಮಾತ್ರ ಫೈಲ್‌ಗಳು ಈ ಫೋನ್‌ನಿಂದ ಹೊರಹೋಗುತ್ತವೆ, ಅಥವಾ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಆಗಿ ನಿಮ್ಮ ಸ್ವಂತ Google Drive ಗೆ.';

  @override
  String get storageMeasuring => 'ಅಳೆಯಲಾಗುತ್ತಿದೆ…';

  @override
  String get storageVault => 'ವಾಲ್ಟ್ ಸಂಗ್ರಹಣೆ';

  @override
  String storageBreakdown(
    String documents,
    String thumbnails,
    String exports,
    String sync,
  ) {
    return 'ದಾಖಲೆಗಳು $documents · ಥಂಬ್‌ನೇಲ್‌ಗಳು $thumbnails · ರಫ್ತುಗಳು $exports · ಸಿಂಕ್ $sync';
  }

  @override
  String storageTotal(String total) {
    return 'ಒಟ್ಟು $total';
  }

  @override
  String storageTotalFree(String total, String free) {
    return 'ಒಟ್ಟು $total · $free ಖಾಲಿ';
  }

  @override
  String get storageNearlyFull =>
      'ಸಂಗ್ರಹಣೆ ಬಹುತೇಕ ತುಂಬಿದೆ. ಮೊದಲು ಥಂಬ್‌ನೇಲ್‌ಗಳು ಚಿಕ್ಕದಾಗುತ್ತವೆ; ಸ್ಥಳ ಸಿಗುವವರೆಗೆ ಹೊಸ ಆಮದುಗಳು ನಿಲ್ಲುತ್ತವೆ.';

  @override
  String get syncConnect => 'Google Drive ಗೆ ಬ್ಯಾಕಪ್ ಮಾಡಿ';

  @override
  String get syncConnectBody =>
      'ಎಲ್ಲದರ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಾಡಿದ ಪ್ರತಿಗಳು ನಿಮ್ಮ ಸ್ವಂತ Drive ಗೆ ಹೋಗುತ್ತವೆ. ಅದೇ Google ಖಾತೆ ಯಾವುದೇ ಫೋನ್‌ನಲ್ಲಿ ಎಲ್ಲವನ್ನೂ ಮರಳಿ ತರುತ್ತದೆ.';

  @override
  String get syncConnected => 'Google Drive ಸಂಪರ್ಕಗೊಂಡಿದೆ';

  @override
  String get syncSwitchAccount => 'ಬದಲಿಸಿ';

  @override
  String get syncSwitchTitle => 'ಬೇರೆ ಖಾತೆಗೆ ಬ್ಯಾಕಪ್ ಮಾಡಬೇಕೇ?';

  @override
  String syncSwitchBody(String email) {
    return 'ಬ್ಯಾಕಪ್ ಮಾಡಬೇಕಾದ Google ಖಾತೆಯನ್ನು ಆರಿಸಿ. ಸಂಪೂರ್ಣ ವಾಲ್ಟ್ ಅಲ್ಲಿಗೆ ಮೊದಲಿನಿಂದ ಅಪ್‌ಲೋಡ್ ಆಗುತ್ತದೆ; $email ನಲ್ಲಿರುವ ಬ್ಯಾಕಪ್ ಹಾಗೆಯೇ ಉಳಿಯುತ್ತದೆ.';
  }

  @override
  String get syncSwitchBodyUnknown =>
      'ಬ್ಯಾಕಪ್ ಮಾಡಬೇಕಾದ Google ಖಾತೆಯನ್ನು ಆರಿಸಿ. ಸಂಪೂರ್ಣ ವಾಲ್ಟ್ ಅಲ್ಲಿಗೆ ಮೊದಲಿನಿಂದ ಅಪ್‌ಲೋಡ್ ಆಗುತ್ತದೆ; ಹಳೆಯ ಬ್ಯಾಕಪ್ ಹಾಗೆಯೇ ಉಳಿಯುತ್ತದೆ.';

  @override
  String get syncSwitchChoose => 'ಖಾತೆ ಆರಿಸಿ';

  @override
  String syncSwitchedTo(String email) {
    return 'ಈಗ $email ಗೆ ಬ್ಯಾಕಪ್ ಆಗುತ್ತಿದೆ';
  }

  @override
  String syncConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಪರಿಶೀಲಿಸಲು $count ಸಂಘರ್ಷಗಳು',
      one: 'ಪರಿಶೀಲಿಸಲು 1 ಸಂಘರ್ಷ',
    );
    return '$_temp0';
  }

  @override
  String get syncKeysRotatedTitle => 'ಬೇರೊಂದು ಸಾಧನದಲ್ಲಿ ಕೀಗಳನ್ನು ಬದಲಾಯಿಸಲಾಗಿದೆ';

  @override
  String get syncKeysRotatedBody =>
      'ಬೇರೊಂದು ಫೋನ್‌ನಲ್ಲಿರುವ ಹಳೆಯ dokki ಇವುಗಳನ್ನು ಬದಲಾಯಿಸಿದೆ. ಆ ವಾಲ್ಟ್‌ನ ಪಿನ್ ನಮೂದಿಸಿ; ಅಲ್ಲಿಯವರೆಗೆ ಬ್ಯಾಕಪ್ ಕಾಯುತ್ತದೆ.';

  @override
  String get syncNow => 'ಈಗ ಬ್ಯಾಕಪ್ ಮಾಡಿ';

  @override
  String get syncDisconnect => 'ಸಂಪರ್ಕ ಕಡಿತಗೊಳಿಸಿ';

  @override
  String get syncDisconnectBody =>
      'ಸೀಲ್ ಮಾಡಿದ ಡೇಟಾ Drive ನಲ್ಲಿ ಉಳಿಯುತ್ತದೆ; ಈ ಸಾಧನ ಸಿಂಕ್ ಮಾಡುವುದನ್ನು ನಿಲ್ಲಿಸುತ್ತದೆ.';

  @override
  String get mergeKeysTitle => 'ಎನ್‌ಕ್ರಿಪ್ಶನ್ ಕೀಗಳನ್ನು ಅಪ್‌ಡೇಟ್ ಮಾಡಿ';

  @override
  String get mergeKeysBody =>
      'ಬೇರೊಂದು ಫೋನ್ ಹಳೆಯ dokki ಯಿಂದ ವಾಲ್ಟ್‌ನ ಕೀಗಳನ್ನು ಬದಲಾಯಿಸಿದೆ. ಆ ವಾಲ್ಟ್‌ನ ಪಿನ್ ಹೊಸ ಕೀಗಳನ್ನು ತೆರೆಯುತ್ತದೆ, ಮತ್ತು ನಿಮ್ಮ ಫೋನ್‌ನ ಲಾಕ್ ಅವುಗಳನ್ನು ಈ ಫೋನ್‌ನಲ್ಲಿ ಸೀಲ್ ಮಾಡುತ್ತದೆ.';

  @override
  String get mergeKeysUpToDate => 'ಕೀಗಳು ಈಗಾಗಲೇ ಅಪ್ ಟು ಡೇಟ್ ಆಗಿದ್ದವು.';

  @override
  String get mergeKeysUpdated =>
      'ಕೀಗಳನ್ನು ಅಪ್‌ಡೇಟ್ ಮಾಡಲಾಗಿದೆ. ಸಿಂಕ್ ಮುಂದುವರಿಯುತ್ತಿದೆ.';

  @override
  String get mergeKeysUpdate => 'ಕೀಗಳನ್ನು ಅಪ್‌ಡೇಟ್ ಮಾಡಿ';

  @override
  String get mergeKeysNotNow => 'ಈಗ ಬೇಡ';

  @override
  String get rotateKeysBody =>
      'ಹೊಸ ಮಾಸ್ಟರ್ ಕೀ ರಚನೆಯಾಗುತ್ತದೆ ಮತ್ತು ವಾಲ್ಟ್ ತಕ್ಷಣ ಅದಕ್ಕೆ ಬದಲಾಗುತ್ತದೆ. ನಂತರ ನಿಮ್ಮ ಫೈಲ್‌ಗಳು ಹಿನ್ನೆಲೆಯಲ್ಲಿ ಅದರಲ್ಲಿ ಮತ್ತೆ ಸುತ್ತಲ್ಪಡುತ್ತವೆ (ಅವುಗಳ ವಿಷಯ ಮತ್ತೆ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಆಗುವುದಿಲ್ಲ); ಅದು ಮುಗಿಯುವವರೆಗೆ ಹಳೆಯ ಕೀ ಕೆಲಸ ಮಾಡುತ್ತದೆ. ಮೊದಲು ನಿಮ್ಮ ಫೋನ್ ತನ್ನ ಲಾಕ್ ತೆರೆಯಲು ಕೇಳುತ್ತದೆ.';

  @override
  String get rotateKeysDone =>
      'ಕೀಗಳನ್ನು ಬದಲಾಯಿಸಲಾಗಿದೆ. ಫೈಲ್‌ಗಳು ಹಿನ್ನೆಲೆಯಲ್ಲಿ ಮತ್ತೆ ಸುತ್ತಲ್ಪಡುತ್ತಿವೆ.';

  @override
  String get rotateKeysRotating => 'ಬದಲಾಯಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get rotateKeysRotate => 'ಕೀಗಳನ್ನು ಬದಲಾಯಿಸಿ';

  @override
  String scanTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ಫೋಟೋ ತೆಗೆಯಿರಿ',
      'id': 'ಗುರುತಿನ ಚೀಟಿ ಸ್ಕ್ಯಾನ್ ಮಾಡಿ',
      'signature': 'ಸಹಿ ಸ್ಕ್ಯಾನ್ ಮಾಡಿ',
      'thumbprint': 'ಹೆಬ್ಬೆರಳ ಗುರುತು ಸ್ಕ್ಯಾನ್ ಮಾಡಿ',
      'document': 'ದಾಖಲೆ ಸ್ಕ್ಯಾನ್ ಮಾಡಿ',
      'other': 'ಸ್ಕ್ಯಾನ್ ಮಾಡಿ',
    });
    return '$_temp0';
  }

  @override
  String get scanFindPage => 'ಕ್ಯಾಮೆರಾವನ್ನು ಪುಟದತ್ತ ಹಿಡಿಯಿರಿ';

  @override
  String scanHoldSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'ಚೀಟಿ ಸಿಕ್ಕಿದೆ. ಸ್ಥಿರವಾಗಿ ಹಿಡಿದು ಶಟರ್ ಒತ್ತಿ.',
      'other': 'ಪುಟ ಸಿಕ್ಕಿದೆ. ಸ್ಥಿರವಾಗಿ ಹಿಡಿದು ಶಟರ್ ಒತ್ತಿ.',
    });
    return '$_temp0';
  }

  @override
  String scanHintFor(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ಮುಖವನ್ನು ಚೌಕಟ್ಟಿನೊಳಗೆ ತಂದು ಶಟರ್ ಒತ್ತಿ.',
      'id': 'ಚೀಟಿಯನ್ನು ಚೌಕಟ್ಟಿನೊಳಗೆ ತನ್ನಿ.',
      'signature': 'ಸಹಿಯನ್ನು ಅಗಲವಾದ ಚೌಕಟ್ಟಿನೊಳಗೆ ತನ್ನಿ.',
      'thumbprint': 'ಹೆಬ್ಬೆರಳ ಗುರುತನ್ನು ಅಗಲವಾದ ಚೌಕಟ್ಟಿನೊಳಗೆ ತನ್ನಿ.',
      'document': 'ಕ್ಯಾಮೆರಾವನ್ನು ಪುಟದತ್ತ ಹಿಡಿಯಿರಿ',
      'other': 'ಸಿದ್ಧವಾದಾಗ ಶಟರ್ ಒತ್ತಿ.',
    });
    return '$_temp0';
  }

  @override
  String get scanElse => 'ಬೇರೆ ಏನಾದರೂ? ಮೇಲೆ ಆಯ್ಕೆಮಾಡಿ.';

  @override
  String get scanFrontFirst => 'ಮೊದಲು ಮುಂಭಾಗ, ನಂತರ ಹಿಂಭಾಗ.';

  @override
  String get scanBackTitle => 'ಈಗ ಹಿಂಭಾಗ';

  @override
  String get scanBackHint => 'ಚೀಟಿಯನ್ನು ತಿರುಗಿಸಿ ಚೌಕಟ್ಟಿನೊಳಗೆ ತನ್ನಿ.';

  @override
  String get scanFrontOnly => 'ಮುಂಭಾಗ ಸಾಕು';

  @override
  String get scanSeveral => 'ಹಲವು ಪುಟ';

  @override
  String scanNextPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಪುಟಗಳು ಆದವು. ಈಗ ಮುಂದಿನ ಪುಟ ತೋರಿಸಿ.',
      one: '1 ಪುಟ ಆಯಿತು. ಈಗ ಮುಂದಿನ ಪುಟ ತೋರಿಸಿ.',
    );
    return '$_temp0';
  }

  @override
  String get scanShutter => 'ಫೋಟೋ ತೆಗೆಯಿರಿ';

  @override
  String get scanTorch => 'ಫ್ಲ್ಯಾಶ್';

  @override
  String get scanFailed => 'ಫೋಟೋ ತೆಗೆಯಲಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get scanNoPermissionTitle => 'dokki ಗೆ ಕ್ಯಾಮೆರಾ ಬೇಕು';

  @override
  String get scanNoPermissionBody =>
      'ಇಲ್ಲಿ ಸ್ಕ್ಯಾನ್ ಮಾಡಲು ಕ್ಯಾಮೆರಾ ಅನುಮತಿ ನೀಡಿ. ಚಿತ್ರಗಳು ನೇರವಾಗಿ ನಿಮ್ಮ ವಾಲ್ಟ್‌ಗೆ ಹೋಗುತ್ತವೆ, ಫೋನ್‌ನ ಗ್ಯಾಲರಿಗೆ ಎಂದಿಗೂ ಅಲ್ಲ. ಗ್ಯಾಲರಿಯಿಂದಲೂ ಚಿತ್ರ ಆಯ್ಕೆ ಮಾಡಬಹುದು.';

  @override
  String get scanNoCameraTitle => 'ಕ್ಯಾಮೆರಾ ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get scanNoCameraBody =>
      'ಈ ಫೋನ್‌ನ ಕ್ಯಾಮೆರಾ ತೆರೆಯಲಾಗಲಿಲ್ಲ. ಬದಲಿಗೆ ಗ್ಯಾಲರಿಯಿಂದ ಚಿತ್ರ ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String editorNewTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ಹೊಸ ಫೋಟೋ',
      'id': 'ಹೊಸ ಗುರುತಿನ ಚೀಟಿ',
      'signature': 'ಹೊಸ ಸಹಿ',
      'thumbprint': 'ಹೊಸ ಹೆಬ್ಬೆರಳ ಗುರುತು',
      'document': 'ಹೊಸ ದಾಖಲೆ',
      'other': 'ಹೊಸ ಐಟಂ',
    });
    return '$_temp0';
  }

  @override
  String editorPreparing(int done, int total) {
    return '$total ರಲ್ಲಿ $done ಸಿದ್ಧಪಡಿಸಲಾಗುತ್ತಿದೆ…';
  }

  @override
  String get editorAddingPage => 'ಪುಟ ಸೇರಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get editorTracing => 'ಪುಟದ ಅಂಚುಗಳನ್ನು ಹುಡುಕಲಾಗುತ್ತಿದೆ…';

  @override
  String get editorHintNew => 'ನೀವು ಉಳಿಸಿ ಒತ್ತುವವರೆಗೆ ಏನೂ ಉಳಿಸಲಾಗುವುದಿಲ್ಲ.';

  @override
  String get editorAddFront => 'ಮುಂಭಾಗ ಸೇರಿಸಿ';

  @override
  String get editorAddBack => 'ಹಿಂಭಾಗ ಸೇರಿಸಿ';

  @override
  String get editorAddBefore => 'ಮೊದಲು ಒಂದು ಪುಟ ಸೇರಿಸಿ';

  @override
  String get editorAddAfter => 'ನಂತರ ಒಂದು ಪುಟ ಸೇರಿಸಿ';

  @override
  String get editorRemovePage => 'ತೆಗೆದುಹಾಕಿ';

  @override
  String get editorSaved =>
      'ಉಳಿಸಲಾಗಿದೆ. ಹಿಂದಿನ ಆವೃತ್ತಿಗಳನ್ನು ಇತಿಹಾಸದಲ್ಲಿ ಇರಿಸಲಾಗಿದೆ.';

  @override
  String get editorSavedNew => 'ನಿಮ್ಮ ವಾಲ್ಟ್‌ನಲ್ಲಿ ಉಳಿಸಲಾಗಿದೆ.';

  @override
  String editorSavedPartly(int count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಉಳಿಸಲಾಗಿದೆ, $count ಚಿತ್ರಗಳನ್ನು ಹೊರತುಪಡಿಸಿ ($reason).',
      one: 'ಉಳಿಸಲಾಗಿದೆ, ಒಂದು ಚಿತ್ರ ಹೊರತುಪಡಿಸಿ ($reason).',
    );
    return '$_temp0';
  }

  @override
  String get editorDiscardNewTitle => 'ಉಳಿಸದೆ ಹೊರಹೋಗಬೇಕೇ?';

  @override
  String get editorDiscardNewBody =>
      'ಇದುವರೆಗೆ ಏನೂ ಉಳಿಸಲಾಗಿಲ್ಲ. ಚಿತ್ರಗಳನ್ನು ಅಳಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get peopleTitle => 'ಜನರು';

  @override
  String peopleItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಐಟಂಗಳು',
      one: '1 ಐಟಂ',
      zero: 'ಇನ್ನೂ ಏನೂ ಇಲ್ಲ',
    );
    return '$_temp0';
  }

  @override
  String get peopleAdd => 'ವ್ಯಕ್ತಿಯನ್ನು ಸೇರಿಸಿ';

  @override
  String get personNewTitle => 'ಹೊಸ ವ್ಯಕ್ತಿ';

  @override
  String get personEditTitle => 'ವ್ಯಕ್ತಿಯನ್ನು ಸಂಪಾದಿಸಿ';

  @override
  String get personPhotoHint => 'ಫೋಟೋ ಇದ್ದರೆ ಒಂದೇ ನೋಟದಲ್ಲಿ ಗುರುತಿಸಬಹುದು';

  @override
  String get personName => 'ಹೆಸರು';

  @override
  String get personRelation => 'ಸಂಬಂಧ (ಐಚ್ಛಿಕ)';

  @override
  String personRelationName(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {
      'self': 'ನಾನು',
      'spouse': 'ಸಂಗಾತಿ',
      'mother': 'ತಾಯಿ',
      'father': 'ತಂದೆ',
      'son': 'ಮಗ',
      'daughter': 'ಮಗಳು',
      'brother': 'ಸಹೋದರ',
      'sister': 'ಸಹೋದರಿ',
      'other': 'ಇತರ',
    });
    return '$_temp0';
  }

  @override
  String get personBirthDateAdd => 'ಜನ್ಮ ದಿನಾಂಕ ಸೇರಿಸಿ';

  @override
  String get personBirthDate => 'ಜನ್ಮ ದಿನಾಂಕ';

  @override
  String get personCreate => 'ವ್ಯಕ್ತಿಯನ್ನು ಸೇರಿಸಿ';

  @override
  String get personRemovePhoto => 'ಫೋಟೋ ತೆಗೆದುಹಾಕಿ';

  @override
  String folderBorn(String date) {
    return 'ಜನನ $date';
  }

  @override
  String get folderEdit => 'ವ್ಯಕ್ತಿಯನ್ನು ಸಂಪಾದಿಸಿ';

  @override
  String get folderDelete => 'ವ್ಯಕ್ತಿಯನ್ನು ಅಳಿಸಿ';

  @override
  String folderDeleted(String name) {
    return '$name ಅವರನ್ನು ತೆಗೆದುಹಾಕಲಾಗಿದೆ. ಅವರ ಐಟಂಗಳು ನಿಮ್ಮ ವಾಲ್ಟ್‌ನಲ್ಲೇ ಇವೆ.';
  }

  @override
  String folderEmptyTitle(String name) {
    return '$name ಅವರಿಗಾಗಿ ಇನ್ನೂ ಏನೂ ಇಲ್ಲ';
  }

  @override
  String get folderEmptyMessage =>
      'ಅವರ ಗುರುತಿನ ಚೀಟಿಗಳು, ದಾಖಲೆಗಳು ಮತ್ತು ಫೋಟೋಗಳನ್ನು ಇಲ್ಲಿ ಸೇರಿಸಿ. ಈ ಫೋಲ್ಡರ್‌ನಿಂದ ಸೇರಿಸಿದ್ದೆಲ್ಲವೂ ಇದರಲ್ಲೇ ಇರುತ್ತದೆ.';

  @override
  String get folderGoneTitle => 'ಈ ವ್ಯಕ್ತಿಯನ್ನು ತೆಗೆದುಹಾಕಲಾಗಿದೆ';

  @override
  String get folderGoneMessage =>
      'ಅವರ ಫೋಲ್ಡರ್ ಅಳಿಸಲಾಗಿದೆ, ಬಹುಶಃ ಇನ್ನೊಂದು ಸಾಧನದಲ್ಲಿ. ಅವರ ಐಟಂಗಳು ನಿಮ್ಮ ವಾಲ್ಟ್‌ನಲ್ಲೇ ಇವೆ.';

  @override
  String get moveTitle => 'ಫೋಲ್ಡರ್‌ಗೆ ಸರಿಸಿ';

  @override
  String get moveBody => 'ಇದು ಯಾರ ಫೋಲ್ಡರ್‌ನಲ್ಲಿರಬೇಕು ಎಂದು ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String moveDone(String name) {
    return '$name ಅವರ ಫೋಲ್ಡರ್‌ಗೆ ಸರಿಸಲಾಗಿದೆ.';
  }

  @override
  String get moveTakenOut => 'ಫೋಲ್ಡರ್‌ನಿಂದ ಹೊರತೆಗೆಯಲಾಗಿದೆ.';

  @override
  String get moveOut => 'ಫೋಲ್ಡರ್‌ನಿಂದ ಹೊರತೆಗೆಯಿರಿ';

  @override
  String get detailMoveToFolder => 'ಫೋಲ್ಡರ್‌ಗೆ ಸರಿಸಿ';

  @override
  String get restorePinTitle => 'ನಿಮ್ಮ ವಾಲ್ಟ್ ಪಿನ್ ನಮೂದಿಸಿ';

  @override
  String get restorePinBody =>
      'ಈ ವಾಲ್ಟ್ ರಚಿಸುವಾಗ ನೀವು ಆಯ್ಕೆ ಮಾಡಿದ ಆರು ಅಂಕೆಯ ಪಿನ್.';

  @override
  String get restoreWrongPin =>
      'ಇದರಿಂದ ಈ ವಾಲ್ಟ್ ತೆರೆಯಲಿಲ್ಲ. ನಿಮ್ಮ ಪಿನ್ ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get pinUseWords => 'ಬದಲಿಗೆ ನನ್ನ ಬಳಿ ಮರುಪಡೆಯುವಿಕೆ ಪದಗಳಿವೆ';

  @override
  String get pinUsePin => 'ಬದಲಿಗೆ ನನ್ನ ವಾಲ್ಟ್ ಪಿನ್ ಬಳಸಿ';

  @override
  String get pinDelete => 'ಅಳಿಸಿ';

  @override
  String get scanAutoCapture => 'ಸ್ವಯಂ ಕ್ಯಾಪ್ಚರ್';

  @override
  String get scanCapturingSoon => 'ಅಲುಗಾಡಿಸಬೇಡಿ, ಫೋಟೋ ತೆಗೆಯಲಾಗುತ್ತಿದೆ…';

  @override
  String scanKeepSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'ಚೀಟಿ ಸಿಕ್ಕಿದೆ. ಫೋನ್ ಸ್ಥಿರವಾಗಿ ಹಿಡಿಯಿರಿ.',
      'other': 'ಪುಟ ಸಿಕ್ಕಿದೆ. ಫೋನ್ ಸ್ಥಿರವಾಗಿ ಹಿಡಿಯಿರಿ.',
    });
    return '$_temp0';
  }

  @override
  String homeGreeting(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'ಶುಭೋದಯ',
      'afternoon': 'ಶುಭ ಮಧ್ಯಾಹ್ನ',
      'evening': 'ಶುಭ ಸಂಜೆ',
      'other': 'ನಮಸ್ಕಾರ',
    });
    return '$_temp0';
  }

  @override
  String homeStatusPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಜನರು',
      one: '1 ವ್ಯಕ್ತಿ',
    );
    return '$_temp0';
  }

  @override
  String get homeBackupOff => 'ಬ್ಯಾಕಪ್ ಆಫ್';

  @override
  String homeBackedUp(String when) {
    return '$when ಬ್ಯಾಕಪ್ ಆಗಿದೆ';
  }

  @override
  String get searchItems => 'ಐಟಂಗಳು';

  @override
  String get failureSafeNothingChanged => 'ನಿಮ್ಮ ವಾಲ್ಟ್‌ನಲ್ಲಿ ಏನೂ ಬದಲಾಗಿಲ್ಲ.';

  @override
  String get failureSafeOriginal => 'ನಿಮ್ಮ ಮೂಲ ಫೈಲ್ ಹಾಗೆಯೇ ಇದೆ.';

  @override
  String get failureSafeOnPhone => 'ಈ ಫೋನ್‌ನಲ್ಲಿ ಎಲ್ಲವೂ ಇನ್ನೂ ಸುರಕ್ಷಿತವಾಗಿದೆ.';

  @override
  String get failureSafeEncrypted =>
      'ನಿಮ್ಮ ದಾಖಲೆಗಳು ಇನ್ನೂ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಆಗಿವೆ ಮತ್ತು ಸುರಕ್ಷಿತವಾಗಿವೆ.';

  @override
  String get commonUndo => 'ರದ್ದುಮಾಡಿ';

  @override
  String get commonBackToVault => 'ನಿಮ್ಮ ವಾಲ್ಟ್‌ಗೆ ಹಿಂತಿರುಗಿ';

  @override
  String get undoPageRemoved => 'ಪುಟ ತೆಗೆದುಹಾಕಲಾಗಿದೆ';

  @override
  String undoEntryDeleted(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ಫೋಟೋ ಅಳಿಸಲಾಗಿದೆ',
      'id': 'ಗುರುತಿನ ಚೀಟಿ ಅಳಿಸಲಾಗಿದೆ',
      'signature': 'ಸಹಿ ಅಳಿಸಲಾಗಿದೆ',
      'thumbprint': 'ಹೆಬ್ಬೆರಳ ಗುರುತು ಅಳಿಸಲಾಗಿದೆ',
      'document': 'ದಾಖಲೆ ಅಳಿಸಲಾಗಿದೆ',
      'other': 'ಐಟಂ ಅಳಿಸಲಾಗಿದೆ',
    });
    return '$_temp0';
  }

  @override
  String get exportShareInstead => 'ಬದಲಿಗೆ ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get savedNextAddPerson => 'ಒಬ್ಬ ವ್ಯಕ್ತಿಗೆ ಸೇರಿಸಿ';

  @override
  String get savedNextKit => 'ಫಾರ್ಮ್ ಕಿಟ್‌ನಲ್ಲಿ ಇಡಿ';

  @override
  String get editorNoEdges =>
      'ಪುಟದ ಅಂಚುಗಳು ಸಿಗಲಿಲ್ಲ. ಮೂಲೆಗಳನ್ನು ಹೊಂದಿಸಲು ಕ್ರಾಪ್ ಟ್ಯಾಪ್ ಮಾಡಿ.';

  @override
  String backupRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಬದಲಾವಣೆಗಳ ಬ್ಯಾಕಪ್ ಆಗುತ್ತಿದೆ…',
      one: '1 ಬದಲಾವಣೆಯ ಬ್ಯಾಕಪ್ ಆಗುತ್ತಿದೆ…',
      zero: 'ಬ್ಯಾಕಪ್ ಆಗುತ್ತಿದೆ…',
    );
    return '$_temp0';
  }

  @override
  String get backupNeedsSignIn =>
      'ಬ್ಯಾಕಪ್ ನಿಂತಿದೆ: Google ಗೆ ಮತ್ತೆ ಸೈನ್ ಇನ್ ಮಾಡಿ';

  @override
  String backupOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ಆಫ್‌ಲೈನ್. ಆನ್‌ಲೈನ್‌ಗೆ ಬಂದ ತಕ್ಷಣ $count ಬದಲಾವಣೆಗಳ ಬ್ಯಾಕಪ್ ಆಗುತ್ತದೆ.',
      one: 'ಆಫ್‌ಲೈನ್. ಆನ್‌ಲೈನ್‌ಗೆ ಬಂದ ತಕ್ಷಣ 1 ಬದಲಾವಣೆಯ ಬ್ಯಾಕಪ್ ಆಗುತ್ತದೆ.',
      zero: 'ಆಫ್‌ಲೈನ್. ಆನ್‌ಲೈನ್‌ಗೆ ಬಂದ ತಕ್ಷಣ ಬ್ಯಾಕಪ್ ಮುಂದುವರಿಯುತ್ತದೆ.',
    );
    return '$_temp0';
  }

  @override
  String get backupDriveFull => 'ಬ್ಯಾಕಪ್ ನಿಂತಿದೆ: ನಿಮ್ಮ Google Drive ತುಂಬಿದೆ';

  @override
  String get backupKeysChanged =>
      'ಬ್ಯಾಕಪ್ ನಿಂತಿದೆ: ಈ ಫೋನ್‌ನ ಕೀಗಳನ್ನು ಅಪ್‌ಡೇಟ್ ಮಾಡಿ';

  @override
  String get backupFailed =>
      'ಕೊನೆಯ ಬ್ಯಾಕಪ್ ಪೂರ್ಣಗೊಳ್ಳಲಿಲ್ಲ. ಅದು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸುತ್ತದೆ.';

  @override
  String backupWaitingFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಬದಲಾವಣೆಗಳ ಬ್ಯಾಕಪ್ ಬಾಕಿ ಇದೆ',
      one: '1 ಬದಲಾವಣೆಯ ಬ್ಯಾಕಪ್ ಬಾಕಿ ಇದೆ',
    );
    return '$_temp0';
  }

  @override
  String backupWaiting(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಬದಲಾವಣೆಗಳು ಬಾಕಿ · ಕೊನೆಯ ಬ್ಯಾಕಪ್ $when',
      one: '1 ಬದಲಾವಣೆ ಬಾಕಿ · ಕೊನೆಯ ಬ್ಯಾಕಪ್ $when',
    );
    return '$_temp0';
  }

  @override
  String get backupNotYet => 'ಇನ್ನೂ ಬ್ಯಾಕಪ್ ಆಗಿಲ್ಲ';

  @override
  String get backupJustNow => 'ಈಗಷ್ಟೇ ಬ್ಯಾಕಪ್ ಆಗಿದೆ';

  @override
  String get exportSavesToDownloads =>
      'ಯಾವುದಾದರೂ ಒಂದನ್ನು ಟ್ಯಾಪ್ ಮಾಡಿ, ಫೈಲ್ ನೇರವಾಗಿ ಡೌನ್‌ಲೋಡ್‌ಗಳಿಗೆ ಉಳಿಯುತ್ತದೆ.';

  @override
  String formSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'photoPassport': 'ಪಾಸ್‌ಪೋರ್ಟ್ ಗಾತ್ರ, ಹೆಚ್ಚಿನ ಫಾರ್ಮ್‌ಗಳು',
      'photoBank': 'ಬ್ಯಾಂಕ್ ಪರೀಕ್ಷೆಗಳು',
      'photoPan': 'ಪ್ಯಾನ್ ಕಾರ್ಡ್',
      'photoVisa': 'ವೀಸಾ, 2 × 2 ಇಂಚು',
      'photoPostcard': 'ಪೋಸ್ಟ್‌ಕಾರ್ಡ್, 4 × 6 ಇಂಚು',
      'signBox': 'ಹೆಚ್ಚಿನ ಫಾರ್ಮ್‌ಗಳು',
      'signBank': 'ಬ್ಯಾಂಕ್ ಪರೀಕ್ಷೆಗಳು',
      'signWide': 'SSC',
      'signPan': 'ಪ್ಯಾನ್ ಕಾರ್ಡ್',
      'thumbBox': 'ಹೆಚ್ಚಿನ ಫಾರ್ಮ್‌ಗಳು',
      'thumbBank': 'ಬ್ಯಾಂಕ್ ಪರೀಕ್ಷೆಗಳು',
      'declaration': 'ಕೈಬರಹದ ಘೋಷಣೆ',
      'custom': 'ನನ್ನ ಸ್ವಂತ ಗಾತ್ರ',
      'other': 'ಫಾರ್ಮ್ ಗಾತ್ರ',
    });
    return '$_temp0';
  }

  @override
  String get exportQuickOriginal => 'ಮೂಲ ಅಳತೆ';

  @override
  String get exportQuickOriginalHint => 'ಪೂರ್ಣ ಗುಣಮಟ್ಟದ JPG';

  @override
  String get exportQuickPdf => 'A4 PDF';

  @override
  String get exportQuickPrintHint => 'ನಿಜವಾದ ಅಳತೆಯಲ್ಲಿ ಮುದ್ರಣಕ್ಕೆ ಸಿದ್ಧ';

  @override
  String get exportQuickIdPdfHint =>
      'ಮುಂಭಾಗ ಮತ್ತು ಹಿಂಭಾಗ ಒಂದೇ ಪುಟದಲ್ಲಿ, ಫೋಟೋಕಾಪಿಯಂತೆ';

  @override
  String exportQuickDocPdfHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಎಲ್ಲಾ $count ಪುಟಗಳು ಒಂದೇ ಫೈಲ್‌ನಲ್ಲಿ',
      one: 'ಒಂದು A4 ಪುಟ',
    );
    return '$_temp0';
  }

  @override
  String get exportMoreOptions => 'ಇನ್ನಷ್ಟು ಆಯ್ಕೆಗಳು';

  @override
  String get exportFewerOptions => 'ಕಡಿಮೆ ಆಯ್ಕೆಗಳು';

  @override
  String get exportSavedTitle => 'ಡೌನ್‌ಲೋಡ್‌ಗಳಿಗೆ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get exportSavingToDownloads => 'ಡೌನ್‌ಲೋಡ್‌ಗಳಿಗೆ ಉಳಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get exportSaveFailed => 'ಡೌನ್‌ಲೋಡ್‌ಗಳಿಗೆ ಉಳಿಸಲು ಆಗಲಿಲ್ಲ';

  @override
  String get exportSaveAgain => 'ಮತ್ತೆ ಉಳಿಸಿ';

  @override
  String get exportInDownloadsUnencrypted =>
      'ಡೌನ್‌ಲೋಡ್‌ಗಳಲ್ಲಿನ ಪ್ರತಿ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಆಗಿಲ್ಲ';

  @override
  String get warnPaddedToMinimumSize =>
      'ಪಿಕ್ಸೆಲ್ ಅಳತೆ ಕೇಳಿದಷ್ಟೇ ಇದೆ. ಅರ್ಜಿಯ ಕನಿಷ್ಠ ಗಾತ್ರ ತಲುಪಲು ಕೆಲವು ಖಾಲಿ ಬೈಟ್‌ಗಳನ್ನು ಸೇರಿಸಲಾಗಿದೆ.';

  @override
  String get tabHome => 'ಮುಖಪುಟ';

  @override
  String get tabPeople => 'ಜನರು';

  @override
  String get tabFiles => 'ಫೈಲ್‌ಗಳು';

  @override
  String get searchHome => 'ದಾಖಲೆಗಳು ಮತ್ತು ಜನರನ್ನು ಹುಡುಕಿ';

  @override
  String get searchFiles => 'ಫೈಲ್‌ಗಳನ್ನು ಹುಡುಕಿ';

  @override
  String get searchPeople => 'ಜನರನ್ನು ಹುಡುಕಿ';

  @override
  String get searchSettings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ಹುಡುಕಿ';

  @override
  String settingsWords(String setting) {
    String _temp0 = intl.Intl.selectLogic(setting, {
      'profile': 'ಪ್ರೊಫೈಲ್, ನಾನು, ನನ್ನ ಹೆಸರು, ನನ್ನ ಫೋಟೋ, ಖಾತೆ',
      'kit': 'ಫಾರ್ಮ್ ಕಿಟ್, ಫೋಟೋ, ಸಹಿ, ಹೆಬ್ಬೆರಳು, ಅಂಕಪಟ್ಟಿ, ಡೌನ್‌ಲೋಡ್',
      'backup': 'ಬ್ಯಾಕಪ್, ಮರಳಿ ಪಡೆಯಿರಿ, ಗೂಗಲ್ ಡ್ರೈವ್, ಖಾತೆ, ಸೈನ್ ಇನ್, ಹೊಸ ಫೋನ್',
      'phones': 'ಇತರ ಫೋನ್, ಹಳೆಯ ಫೋನ್, ಕಳೆದುಹೋದ ಫೋನ್, ಸಾಧನ, ತೆಗೆದುಹಾಕಿ',
      'language': 'ಭಾಷೆ, ಅನುವಾದ',
      'sounds': 'ಧ್ವನಿ, ಶಬ್ದ, ಮ್ಯೂಟ್, ಆಫ್',
      'share': 'ಹಂಚಿಕೊಳ್ಳಿ, ಶೇರ್, ಸ್ನೇಹಿತರು, ಕಳುಹಿಸಿ, ಪ್ಲೇ ಸ್ಟೋರ್, ಲಿಂಕ್',
      'lock': 'ಲಾಕ್, ಅನ್‌ಲಾಕ್, ಪಾಸ್‌ವರ್ಡ್, ಪಿನ್, ಬೆರಳಚ್ಚು, ಫಿಂಗರ್‌ಪ್ರಿಂಟ್, ಮುಖ',
      'keys': 'ಎನ್‌ಕ್ರಿಪ್ಶನ್, ಕೀ, ಭದ್ರತೆ',
      'storage': 'ಸಂಗ್ರಹಣೆ, ಸ್ಟೋರೇಜ್, ಜಾಗ, ಗಾತ್ರ, ಮೆಮೊರಿ, ಖಾಲಿ',
      'other': 'ಕುರಿತು, ಗೌಪ್ಯತೆ, ಆವೃತ್ತಿ, ಸಾಧನ, ಸಹಾಯ',
    });
    return '$_temp0';
  }

  @override
  String get settingsProfileAdd => 'ನಿಮ್ಮ ಹೆಸರು ಮತ್ತು ಫೋಟೋ ಸೇರಿಸಿ';

  @override
  String get filesSortByName => 'ಹೆಸರಿನಂತೆ ವಿಂಗಡಿಸಿ';

  @override
  String get filesSortNewest => 'ಹೊಸದು ಮೊದಲು';

  @override
  String addKindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'ಫೋಟೋ',
      'id': 'ಗುರುತಿನ ಚೀಟಿ',
      'document': 'ದಾಖಲೆ',
      'other': 'ಐಟಂ',
    });
    return '$_temp0';
  }

  @override
  String get settingsLockRuleTitle => 'ಫೋನ್ ಲಾಕ್ ಆದಾಗ ಲಾಕ್ ಆಗುತ್ತದೆ';

  @override
  String get settingsLockRuleBody =>
      'ಆ್ಯಪ್ ಬದಲಿಸಿದರೂ ಅಥವಾ dokki ಮುಚ್ಚಿದರೂ ಇದು ತೆರೆದೇ ಇರುತ್ತದೆ. ಬೇಗ ಲಾಕ್ ಮಾಡಲು ಮುಖಪುಟದಲ್ಲಿ ಈಗ ಲಾಕ್ ಮಾಡಿ ಟ್ಯಾಪ್ ಮಾಡಿ.';

  @override
  String get onboardingHeadline => 'ಪ್ರತಿ ಫಾರ್ಮ್‌ಗೂ ಸಿದ್ಧ,\nಒಂದೇ ಟ್ಯಾಪ್‌ನಲ್ಲಿ';

  @override
  String get onboardingPitch =>
      'ನಿಮ್ಮ ಫೋಟೋ, ಸಹಿ, ಹೆಬ್ಬೆರಳ ಗುರುತು, ಗುರುತಿನ ಚೀಟಿ ಮತ್ತು ಅಂಕಪಟ್ಟಿಗಳು, ಪ್ರತಿ ಫಾರ್ಮ್ ಕೇಳುವ ಸರಿಯಾದ ಗಾತ್ರದಲ್ಲಿ.';

  @override
  String get onboardingWelcomeBack => 'ಮತ್ತೆ ಸ್ವಾಗತ';

  @override
  String get onboardingSigningIn => 'ಸೈನ್ ಇನ್ ಆಗುತ್ತಿದೆ…';

  @override
  String get onboardingPreparing => 'dokki ಸಿದ್ಧವಾಗುತ್ತಿದೆ…';

  @override
  String get onboardingRestoring => 'ನಿಮ್ಮ ಫೈಲ್‌ಗಳು ಮರಳಿ ಬರುತ್ತಿವೆ…';

  @override
  String get onboardingOldBackupNote =>
      'ಈ ಬ್ಯಾಕಪ್ ಅನ್ನು ಹಳೆಯ dokki ಮಾಡಿದೆ. ಆಗ ನೀವು ಆರಿಸಿದ ಪಿನ್ ಇದನ್ನು ತೆರೆಯುತ್ತದೆ.';

  @override
  String get onboardingOtherAccount => 'ಬೇರೆ Google ಖಾತೆ ಆರಿಸಿ';

  @override
  String get setupTitle => 'ನಿಮ್ಮ ಫೋಟೋ ಮತ್ತು ದಾಖಲೆಗಳು';

  @override
  String get setupBody =>
      'ಫಾರ್ಮ್‌ಗಳು ಕೇಳುವುದನ್ನು ಸೇರಿಸಿ. ಮುಂದಿನ ಬಾರಿ ಒಂದೇ ಟ್ಯಾಪ್. ಯಾವುದನ್ನಾದರೂ ಬಿಟ್ಟು ನಂತರ ಸೇರಿಸಬಹುದು.';

  @override
  String get setupSkip => 'ಸದ್ಯಕ್ಕೆ ಬಿಡಿ';

  @override
  String get unlockNoBackup =>
      'ಆ ಖಾತೆಯಲ್ಲಿ dokki ಬ್ಯಾಕಪ್ ಇಲ್ಲ. ನಿಮ್ಮ ಬ್ಯಾಕಪ್ ಇರುವ Google ಖಾತೆಯನ್ನು ಆರಿಸಿ.';

  @override
  String get settingsApp => 'ಆ್ಯಪ್';

  @override
  String get settingsSounds => 'ಧ್ವನಿಗಳು';

  @override
  String get settingsSoundsBody =>
      'ಚಿಕ್ಕವು, ಮೃದುವಾದವು. ಫೋನ್ ಸೈಲೆಂಟ್ ಆಗಿದ್ದರೆ ಇವೂ ಮೌನವಾಗಿರುತ್ತವೆ.';

  @override
  String get settingsShareApp => 'dokki ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get settingsShareAppBody => 'ಸ್ನೇಹಿತರಿಗೆ ಆ್ಯಪ್ ಲಿಂಕ್ ಕಳುಹಿಸಿ';

  @override
  String get syncRestoreNote =>
      'ಹೊಸ ಫೋನ್‌ನಲ್ಲಿ ಎಲ್ಲವನ್ನೂ ಮರಳಿ ಪಡೆಯಲು ಇದೇ Google ಖಾತೆಯಿಂದ ಸೈನ್ ಇನ್ ಮಾಡಿ. ಬೇರೇನೂ ಬೇಕಿಲ್ಲ, ಆದ್ದರಿಂದ ಈ ಖಾತೆಯನ್ನು ಸುರಕ್ಷಿತವಾಗಿಡಿ.';

  @override
  String get backupPhonesTitle => 'ಈ ಬ್ಯಾಕಪ್‌ನಲ್ಲಿರುವ ಇತರ ಫೋನ್‌ಗಳು';

  @override
  String backupPhonesNote(int days) {
    return 'ನೀವು ಅಳಿಸಿದ ಫೈಲ್‌ಗಳು $days ದಿನಗಳ ನಂತರ Google Drive ನಿಂದಲೂ ಅಳಿಸಲ್ಪಡುತ್ತವೆ, ಆದರೆ ಇಲ್ಲಿ ಕಾಣುವ ಪ್ರತಿ ಫೋನ್‌ನಲ್ಲೂ ಅವುಗಳನ್ನು ಅಳಿಸಿದ ನಂತರವೇ. ನೀವು ಈಗ ಬಳಸದ ಫೋನ್ ಅನ್ನು ತೆಗೆದುಹಾಕಿ.';
  }

  @override
  String backupPhoneLast(String when) {
    return 'ಕೊನೆಯ ಬದಲಾವಣೆ: $when';
  }

  @override
  String get backupPhoneRemoveTitle => 'ಈ ಫೋನ್ ಅನ್ನು ತೆಗೆದುಹಾಕಬೇಕೇ?';

  @override
  String get backupPhoneRemoveBody =>
      'ನೀವು ಈಗ ಬಳಸದ ಫೋನ್ ಅನ್ನು ಮಾತ್ರ ತೆಗೆದುಹಾಕಿ. ನಂತರ ನೀವು ಅಳಿಸಿದ ಫೈಲ್‌ಗಳು ಅದಕ್ಕಾಗಿ ಕಾಯದೆ Google Drive ನಿಂದ ಅಳಿಸಲ್ಪಡುತ್ತವೆ. ಆ ಫೋನ್‌ನಲ್ಲಿ ಏನೂ ಅಳಿಸುವುದಿಲ್ಲ, ಮತ್ತು ಅದು ಮತ್ತೆ ಬ್ಯಾಕಪ್ ಮಾಡಿದರೆ ಈ ಪಟ್ಟಿಗೆ ಮರಳುತ್ತದೆ.';

  @override
  String get backupPhoneRemoved => 'ಫೋನ್ ತೆಗೆದುಹಾಕಲಾಗಿದೆ';

  @override
  String homeHello(String name) {
    return 'ನಮಸ್ಕಾರ, $name';
  }

  @override
  String get homeQuestion => 'ಇಂದು ಯಾವ ಫಾರ್ಮ್ ತುಂಬುತ್ತಿದ್ದೀರಿ?';

  @override
  String get homeMe => 'ನನ್ನ ಪುಟ';

  @override
  String get homeAddFamily => 'ಕುಟುಂಬದ ದಾಖಲೆಗಳನ್ನೂ ಇಲ್ಲೇ ಇಡಿ';

  @override
  String get homeRecent => 'ಇತ್ತೀಚಿನವು';

  @override
  String get toolsTitle => 'ಪರಿಕರಗಳು';

  @override
  String toolName(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'ಒಂದೇ PDF',
      'sign': 'ಸ್ವಯಂ ದೃಢೀಕರಣ',
      'hide': 'ವಿವರ ಮರೆಮಾಡಿ',
      'named': 'ಫೋಟೋ ಮೇಲೆ ಹೆಸರು',
      'other': 'ಪರಿಕರ',
    });
    return '$_temp0';
  }

  @override
  String toolBody(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'ಹಲವು ದಾಖಲೆಗಳು ಒಂದೇ ಫೈಲ್‌ನಲ್ಲಿ',
      'sign': 'ಪ್ರತಿಯ ಮೇಲೆ ನಿಮ್ಮ ಸಹಿ',
      'hide': 'ಪ್ರತಿಯಲ್ಲಿ ಸಂಖ್ಯೆ ಮುಚ್ಚಿ',
      'named': 'ದಿನಾಂಕದೊಂದಿಗೆ, ಫಾರ್ಮ್ ಕೇಳುವಂತೆ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get copyOpen => 'ಪ್ರತಿಗೆ ಸಹಿ ಅಥವಾ ಗುರುತು ಹಾಕಿ';

  @override
  String get copyOpenBody =>
      'ಸ್ವಯಂ ದೃಢೀಕೃತ, “Only for KYC”, ಅಥವಾ ಸಂಖ್ಯೆ ಮರೆಮಾಡಿ';

  @override
  String get copyOpenPhoto => 'ಇದರ ಮೇಲೆ ಹೆಸರು, ದಿನಾಂಕ ಅಥವಾ ಸಹಿ';

  @override
  String get copyOpenPhotoBody => 'ಕೆಲವು ಪರೀಕ್ಷೆಗಳು ಇವನ್ನು ಫೋಟೋ ಮೇಲೆ ಕೇಳುತ್ತವೆ';

  @override
  String get copyPickPapers => 'ಯಾವ ದಾಖಲೆಗಳು?';

  @override
  String get copyPickPaper => 'ಯಾವ ದಾಖಲೆ?';

  @override
  String get copyPickPhoto => 'ಯಾವ ಫೋಟೋ?';

  @override
  String get copyPickOrder => 'ಬೇಕಾದ ಕ್ರಮದಲ್ಲಿ ಟ್ಯಾಪ್ ಮಾಡಿ.';

  @override
  String copyContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಮುಂದುವರಿಸಿ ($count)',
      zero: 'ಮುಂದುವರಿಸಿ',
    );
    return '$_temp0';
  }

  @override
  String get copyKept => 'ಇದು ಪ್ರತಿ ಮಾತ್ರ: ಮೂಲ ಹಾಗೆಯೇ ಇರುತ್ತದೆ';

  @override
  String get copyFileName => 'ಫೈಲ್ ಹೆಸರು';

  @override
  String get copySeveral => 'ಹಲವು ದಾಖಲೆಗಳು';

  @override
  String copyTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'sign': 'ಸಹಿ',
      'purpose': 'ಇದಕ್ಕೆ ಮಾತ್ರ…',
      'hide': 'ಮರೆಮಾಡಿ',
      'add': 'ದಾಖಲೆ ಸೇರಿಸಿ',
      'named': 'ಹೆಸರು, ದಿನಾಂಕ',
      'under': 'ಸಹಿ',
      'other': 'ಪರಿಕರ',
    });
    return '$_temp0';
  }

  @override
  String copyPurpose(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {
      'kyc': 'KYC',
      'bank': 'ಬ್ಯಾಂಕ್ ಖಾತೆ',
      'sim': 'ಸಿಮ್ ಕಾರ್ಡ್',
      'exam': 'ಪರೀಕ್ಷಾ ಫಾರ್ಮ್',
      'job': 'ಉದ್ಯೋಗ ಅರ್ಜಿ',
      'loan': 'ಸಾಲ',
      'other': 'ಇತರೆ',
    });
    return '$_temp0';
  }

  @override
  String get copyPurposeOwn => 'ನಿಮ್ಮ ಪದಗಳು…';

  @override
  String get copyPurposeTitle => 'ಈ ಪ್ರತಿ ಯಾವುದಕ್ಕಾಗಿ?';

  @override
  String get copyPurposeField => 'ಪ್ರತಿಯ ಉದ್ದಕ್ಕೂ ಬರೆಯಲಾಗುತ್ತದೆ';

  @override
  String get copyWhichSignature => 'ಪ್ರತಿಯ ಮೇಲೆ ಯಾವುದು ಹಾಕಬೇಕು?';

  @override
  String get copyOtherSignature => 'ಬೇರೆ ಸಹಿ';

  @override
  String get copyEditWords => 'ಪದಗಳನ್ನು ಬದಲಿಸಿ';

  @override
  String get copyStampWords => 'ಸಹಿಯ ಕೆಳಗೆ';

  @override
  String get copyNameField => 'ಪೂರ್ಣ ಹೆಸರು';

  @override
  String get copyNameTitle => 'ಹೆಸರು, ದಾಖಲೆಗಳಲ್ಲಿ ಇರುವಂತೆ';

  @override
  String get copyNameAdd => 'ಹೆಸರು ಸೇರಿಸಿ';

  @override
  String get copyNameChange => 'ಹೆಸರು ಬದಲಿಸಿ';

  @override
  String get copyDateChange => 'ದಿನಾಂಕ ಬದಲಿಸಿ';

  @override
  String get copyStampHere => 'ಈ ಪುಟಕ್ಕೆ ಸಹಿ';

  @override
  String get copyStamp => 'ಪುಟದ ಮೇಲಿನ ಸಹಿ';

  @override
  String get copyStampHint => 'ಎಳೆದು ಸರಿಸಿ';

  @override
  String get copyStampUp => 'ಮೇಲಕ್ಕೆ ಸರಿಸಿ';

  @override
  String get copyStampDown => 'ಕೆಳಕ್ಕೆ ಸರಿಸಿ';

  @override
  String get copyStampOff => 'ಈ ಪುಟದಿಂದ ತೆಗೆಯಿರಿ';

  @override
  String get copyHideTitle => 'ವಿವರ ಮರೆಮಾಡಿ';

  @override
  String get copyHideHint =>
      'ಯಾರೂ ನೋಡಬೇಕಿಲ್ಲದ ಕಡೆ ಬೆರಳು ಎಳೆಯಿರಿ: ಅದು ಪ್ರತಿಯಲ್ಲಿ ಇರುವುದೇ ಇಲ್ಲ. ಎರಡು ಬೆರಳಿನಿಂದ ಜೂಮ್ ಮಾಡಿ.';

  @override
  String get copyHideDigits => 'ಮೊದಲ 8 ಅಂಕಿಗಳನ್ನು ಮರೆಮಾಡಿ';

  @override
  String get copyHideTap =>
      'ಗುರುತಿಸಿದ ಸಾಲನ್ನು ಮುಚ್ಚಲು ಅದರ ಮೇಲೆ ಟ್ಯಾಪ್ ಮಾಡಿ, ಅಥವಾ ಯಾವುದರ ಮೇಲಾದರೂ ಬೆರಳು ಎಳೆಯಿರಿ: ಅದು ಪ್ರತಿಯಲ್ಲಿ ಇರುವುದೇ ಇಲ್ಲ.';

  @override
  String get copyHideRemove => 'ಈ ಪಟ್ಟಿ ತೆಗೆಯಿರಿ';

  @override
  String get copyHideDiscard => 'ನೀವು ಮರೆಮಾಡಿದ್ದು ಉಳಿಯುವುದಿಲ್ಲ.';

  @override
  String get copyLeaveTitle => 'ಪ್ರತಿ ತೆಗೆದುಕೊಳ್ಳದೆ ಹೊರಡುವುದೇ?';

  @override
  String get closeUpOpen => 'ಹತ್ತಿರದಿಂದ ನೋಡಿ';

  @override
  String get closeUpHint => 'ಎರಡು ಬೆರಳು ಅಥವಾ ಡಬಲ್ ಟ್ಯಾಪ್‌ನಿಂದ ಜೂಮ್ ಮಾಡಿ';

  @override
  String get intakeTitle => 'dokki ಗೆ ಹೀಗೆ ಸೇರಿಸಿ';

  @override
  String intakeWhichPages(int most) {
    String _temp0 = intl.Intl.pluralLogic(
      most,
      locale: localeName,
      other: 'ಯಾವ ಪುಟಗಳು?',
      one: 'ಯಾವ ಪುಟ?',
    );
    return '$_temp0';
  }

  @override
  String intakeSome(int count, int total) {
    return '$total ರಲ್ಲಿ $count';
  }

  @override
  String get intakeNone => 'ಯಾವುದೂ ಬೇಡ';

  @override
  String intakeAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಪುಟಗಳನ್ನು ಸೇರಿಸಿ',
      one: '1 ಪುಟ ಸೇರಿಸಿ',
    );
    return '$_temp0';
  }

  @override
  String get intakeLocked => 'ಈ PDF ಲಾಕ್ ಆಗಿದೆ';

  @override
  String get intakePassword => 'ಪಾಸ್‌ವರ್ಡ್';

  @override
  String get intakePasswordHint =>
      'ಇ-ಆಧಾರ್: ಹೆಸರಿನ ಮೊದಲ ನಾಲ್ಕು ಅಕ್ಷರಗಳು (ಇಂಗ್ಲಿಷ್ ದೊಡ್ಡ ಅಕ್ಷರಗಳಲ್ಲಿ) ಮತ್ತು ಹುಟ್ಟಿದ ವರ್ಷ, ಉದಾ. RAVI1990.\nಇ-ಪ್ಯಾನ್: ಹುಟ್ಟಿದ ದಿನಾಂಕ, ಉದಾ. 05081990.';

  @override
  String get intakeWrongPassword => 'ಈ ಪಾಸ್‌ವರ್ಡ್‌ನಿಂದ ತೆರೆಯುತ್ತಿಲ್ಲ.';

  @override
  String get intakeOpen => 'ತೆರೆಯಿರಿ';

  @override
  String get intakeRefused => 'ಈ ಫೈಲ್ ಸೇರಿಸಲು ಆಗುವುದಿಲ್ಲ';

  @override
  String intakeProblem(String problem) {
    String _temp0 = intl.Intl.selectLogic(problem, {
      'otherLock':
          'ಈ PDF ಪಾಸ್‌ವರ್ಡ್‌ನಿಂದ ತೆರೆಯುವುದಿಲ್ಲ, ಅದು ಯಾವ ಆ್ಯಪ್ ಅಥವಾ ಪ್ರಮಾಣಪತ್ರಕ್ಕಾಗಿ ಮಾಡಿದ್ದೋ ಅದರಿಂದ ಮಾತ್ರ ತೆರೆಯುತ್ತದೆ.',
      'unsupported':
          'dokki ಚಿತ್ರಗಳನ್ನು ಮತ್ತು PDF ಗಳನ್ನು ತೆಗೆದುಕೊಳ್ಳುತ್ತದೆ. ಇದು ಎರಡೂ ಅಲ್ಲ.',
      'unreadable': 'ಇದು ಹಾಳಾಗಿದೆ, ಅಥವಾ ಈ ಫೋನ್‌ಗೆ ತುಂಬಾ ದೊಡ್ಡದು.',
      'tooLarge': 'ಇದು 200 MB ಗಿಂತ ದೊಡ್ಡದು.',
      'gone':
          'ಇನ್ನೊಂದು ಆ್ಯಪ್ ಫೈಲ್ ಕೊಡಲಿಲ್ಲ. ಮೊದಲು ಫೋನ್‌ನಲ್ಲಿ ಉಳಿಸಿ, ನಂತರ ಅಲ್ಲಿಂದ ಸೇರಿಸಿ.',
      'other': 'ಇದನ್ನು ಓದಲು ಆಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.',
    });
    return '$_temp0';
  }

  @override
  String get intakeNext => 'ಹೊಸ ಫೈಲ್ ಇದರ ನಂತರ ಬರುತ್ತದೆ.';

  @override
  String get homeAllFiles => 'ಎಲ್ಲ ಫೈಲ್‌ಗಳು';

  @override
  String get homeBackupTitle => 'ಬ್ಯಾಕಪ್';

  @override
  String get homeBackupTurnOn =>
      'ಆಫ್ ಆಗಿದೆ. ನಿಮ್ಮ Google Drive ನಲ್ಲಿ ಪ್ರತಿ ಇಡಲು ಟ್ಯಾಪ್ ಮಾಡಿ.';

  @override
  String get kitTitle => 'ಫಾರ್ಮ್ ಕಿಟ್';

  @override
  String get kitSeeAll => 'ಎಲ್ಲ ನೋಡಿ';

  @override
  String get kitSetUp => 'ಸಿದ್ಧಪಡಿಸಿ';

  @override
  String kitOf(String name) {
    return '$name ಅವರ ಫಾರ್ಮ್ ಕಿಟ್';
  }

  @override
  String get kitBody =>
      'ನೀವು ಇಲ್ಲಿ ಇಟ್ಟದ್ದು ಮಾತ್ರ ಫಾರ್ಮ್‌ಗಳಿಗೆ ಹೋಗುತ್ತದೆ. ಪ್ರತಿಯೊಂದೂ ಪ್ರತ್ಯೇಕ ಫೈಲ್ ಆಗಿ ಡೌನ್‌ಲೋಡ್ ಆಗುತ್ತದೆ.';

  @override
  String kitSlotName(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'ಪಾಸ್‌ಪೋರ್ಟ್ ಫೋಟೋ',
      'signature': 'ಸಹಿ',
      'thumb': 'ಹೆಬ್ಬೆರಳ ಗುರುತು',
      'id': 'ಗುರುತಿನ ಚೀಟಿ',
      'marks10': '10ನೇ ತರಗತಿ ಅಂಕಪಟ್ಟಿ',
      'marks12': '12ನೇ ತರಗತಿ ಅಂಕಪಟ್ಟಿ',
      'certificate': 'ಪ್ರಮಾಣಪತ್ರ',
      'other': 'ಐಟಂ',
    });
    return '$_temp0';
  }

  @override
  String kitSlotShort(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'ಫೋಟೋ',
      'signature': 'ಸಹಿ',
      'thumb': 'ಹೆಬ್ಬೆರಳು',
      'id': 'ಚೀಟಿ',
      'marks10': '10ನೇ',
      'marks12': '12ನೇ',
      'certificate': 'ಪ್ರಮಾಣಪತ್ರ',
      'other': 'ಐಟಂ',
    });
    return '$_temp0';
  }

  @override
  String kitSlotTip(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'ತಿಳಿ ಬಣ್ಣದ ಗೋಡೆಯ ಮುಂದೆ, ಸಮ ಬೆಳಕಿನಲ್ಲಿ ನಿಲ್ಲಿ.',
      'signature': 'ಬಿಳಿ ಕಾಗದದ ಮೇಲೆ ಗಾಢ ಬಣ್ಣದ ಪೆನ್‌ನಿಂದ ಸಹಿ ಮಾಡಿ.',
      'thumb': 'ಎಡ ಹೆಬ್ಬೆರಳಿಗೆ ಶಾಯಿ ಹಚ್ಚಿ ಬಿಳಿ ಕಾಗದದ ಮೇಲೆ ಒತ್ತಿ.',
      'id': 'ಆಧಾರ್, ಪ್ಯಾನ್ ಅಥವಾ ಮತದಾರರ ಚೀಟಿ, ಮುಂದೆ ಮತ್ತು ಹಿಂದೆ.',
      'marks10': 'ಸಮತಟ್ಟಾಗಿ ಇಡಿ. ಅಂಚುಗಳನ್ನು dokki ಹುಡುಕುತ್ತದೆ.',
      'marks12': 'ಸಮತಟ್ಟಾಗಿ ಇಡಿ. ಅಂಚುಗಳನ್ನು dokki ಹುಡುಕುತ್ತದೆ.',
      'certificate': 'ಪದವಿ, ಜಾತಿ, ಆದಾಯ ಅಥವಾ ನಿವಾಸ ಪ್ರಮಾಣಪತ್ರ.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String kitBarReady(String name) {
    return '$name: ಸಿದ್ಧ';
  }

  @override
  String kitBarMissing(String name) {
    return '$name: ಇನ್ನೂ ಸೇರಿಸಿಲ್ಲ';
  }

  @override
  String kitProgress(int ready, int total, String next) {
    return '$total ರಲ್ಲಿ $ready ಸಿದ್ಧ. ಮುಂದೆ: $next';
  }

  @override
  String kitReady(int ready, int total) {
    return '$total ರಲ್ಲಿ $ready ಸಿದ್ಧ';
  }

  @override
  String get kitComplete => 'ಫಾರ್ಮ್‌ಗೆ ಬೇಕಾದ ಎಲ್ಲವೂ ಸಿದ್ಧವಾಗಿದೆ';

  @override
  String get kitPrevious => 'ಹಿಂದಿನದು';

  @override
  String get kitNext => 'ಮುಂದಿನದು';

  @override
  String get kitScan => 'ಈಗ ಸ್ಕ್ಯಾನ್ ಮಾಡಿ';

  @override
  String get kitChoose => 'ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get kitChooseBody => 'ನಿಮ್ಮ ಫಾರ್ಮ್‌ಗಳಿಗೆ ಯಾವುದು ಹೋಗಬೇಕು?';

  @override
  String get kitChooseFiles => 'dokki ಯಲ್ಲಿ ಈಗಾಗಲೇ ಇವೆ';

  @override
  String get kitChooseAll => 'ಎಲ್ಲ ಫೈಲ್‌ಗಳನ್ನು ತೋರಿಸಿ';

  @override
  String kitPut(String name) {
    return 'ಫಾರ್ಮ್ ಕಿಟ್‌ನಲ್ಲಿ ಇಡಲಾಗಿದೆ: $name';
  }

  @override
  String get kitChange => 'ಬೇರೆಯದನ್ನು ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get kitTakeOut => 'ಕಿಟ್‌ನಿಂದ ಹೊರತೆಗೆಯಿರಿ';

  @override
  String get kitTakenOut =>
      'ಕಿಟ್‌ನಿಂದ ಹೊರತೆಗೆಯಲಾಗಿದೆ. ಅದು ನಿಮ್ಮ ಫೈಲ್‌ಗಳಲ್ಲಿ ಇನ್ನೂ ಇದೆ.';

  @override
  String get kitUse => 'ನನ್ನ ಫಾರ್ಮ್ ಕಿಟ್‌ನಲ್ಲಿ ಇಡಿ';

  @override
  String kitUseFor(String name) {
    return '$name ಅವರ ಫಾರ್ಮ್ ಕಿಟ್‌ನಲ್ಲಿ ಇಡಿ';
  }

  @override
  String get kitUsed => 'ನನ್ನ ಫಾರ್ಮ್ ಕಿಟ್‌ನಲ್ಲಿದೆ';

  @override
  String kitUsedFor(String name) {
    return '$name ಅವರ ಫಾರ್ಮ್ ಕಿಟ್‌ನಲ್ಲಿದೆ';
  }

  @override
  String kitInsteadOf(String name) {
    return '“$name” ಬದಲಿಗೆ';
  }

  @override
  String get kitWhichPlace => 'ಫಾರ್ಮ್‌ಗಳಿಗೆ ಇದು ಏನು?';

  @override
  String kitScanNext(String name) {
    return '$name ಸೇರಿಸಿ';
  }

  @override
  String get kitDownload => 'ಡೌನ್‌ಲೋಡ್';

  @override
  String get kitDownloaded => 'ಡೌನ್‌ಲೋಡ್ ಆಗಿದೆ';

  @override
  String kitDownloadEach(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಫೈಲ್‌ಗಳನ್ನು ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ',
      one: '1 ಫೈಲ್ ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ',
    );
    return '$_temp0';
  }

  @override
  String kitDownloadingOf(int at, int total) {
    return '$total ರಲ್ಲಿ $at ಡೌನ್‌ಲೋಡ್ ಆಗುತ್ತಿದೆ';
  }

  @override
  String get kitLimit => 'ಫೈಲ್ ಗಾತ್ರ';

  @override
  String get kitSizeTitle => 'ಗಾತ್ರ';

  @override
  String kitSizeBody(String name) {
    return '$name: ನಿಮ್ಮ ಫಾರ್ಮ್ ಕೇಳುವುದನ್ನು ಆರಿಸಿ. dokki ಅದನ್ನು ನೆನಪಿಡುತ್ತದೆ.';
  }

  @override
  String get kitSizeChange => 'ಗಾತ್ರ ಬದಲಿಸಿ';

  @override
  String get kitSizeOwn => 'ನನ್ನ ಸ್ವಂತ ಗಾತ್ರ';

  @override
  String get kitSizeOwnHint => 'ಯಾವುದೇ ಅಗಲ, ಎತ್ತರ ಮತ್ತು ಫೈಲ್ ಗಾತ್ರ';

  @override
  String get kitSizeUse => 'ಈ ಗಾತ್ರ ಬಳಸಿ';

  @override
  String get kitSizeCheck => 'ಈ ಸಂಖ್ಯೆ ಪರಿಶೀಲಿಸಿ';

  @override
  String get kitSizeImages => 'JPG, ಪ್ರತಿ ಪುಟಕ್ಕೆ ಒಂದು';

  @override
  String get kitSizeImagesShort => 'JPG';

  @override
  String shareCaption(String url) {
    return 'dokki ಯಿಂದ ಹಂಚಿಕೊಂಡಿದ್ದು: ಪ್ರತಿ ಫಾರ್ಮ್‌ಗೂ ಫೋಟೋ, ಸಹಿ ಮತ್ತು ದಾಖಲೆಗಳು ಸಿದ್ಧ. ಆ್ಯಪ್ ಇಲ್ಲಿ ಪಡೆಯಿರಿ: $url';
  }

  @override
  String shareAppText(String url) {
    return 'ನನ್ನ ಫೋಟೋ, ಸಹಿ, ಹೆಬ್ಬೆರಳ ಗುರುತು ಮತ್ತು ಅಂಕಪಟ್ಟಿಗಳು dokki ಯಲ್ಲಿವೆ, ಪ್ರತಿ ಫಾರ್ಮ್ ಕೇಳುವ ಗಾತ್ರದಲ್ಲಿ ಸಿದ್ಧ. ನೀವೂ ಇಲ್ಲಿ ಪಡೆಯಿರಿ: $url';
  }

  @override
  String get nameTitle => 'ಇದು ಏನು?';

  @override
  String get nameBody =>
      'ಇದೇ ಹೆಸರಿನಲ್ಲಿ ಉಳಿಯುತ್ತದೆ, ಡೌನ್‌ಲೋಡ್ ಆಗುತ್ತದೆ ಮತ್ತು ಹಂಚಿಕೆಯಾಗುತ್ತದೆ.';

  @override
  String get nameRead => 'ದಾಖಲೆಯಿಂದ ಓದಿದ್ದು';

  @override
  String get nameField => 'ಹೆಸರು';

  @override
  String nameIdea(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passportPhoto': 'ಪಾಸ್‌ಪೋರ್ಟ್ ಫೋಟೋ',
      'signature': 'ಸಹಿ',
      'leftThumb': 'ಎಡ ಹೆಬ್ಬೆರಳು',
      'rightThumb': 'ಬಲ ಹೆಬ್ಬೆರಳು',
      'guardianSignature': 'ಪೋಷಕರ ಸಹಿ',
      'aadhaar': 'ಆಧಾರ್',
      'pan': 'ಪ್ಯಾನ್ ಕಾರ್ಡ್',
      'voterId': 'ಮತದಾರರ ಚೀಟಿ',
      'drivingLicence': 'ಚಾಲನಾ ಪರವಾನಗಿ',
      'passport': 'ಪಾಸ್‌ಪೋರ್ಟ್',
      'studentId': 'ವಿದ್ಯಾರ್ಥಿ ಚೀಟಿ',
      'rationCard': 'ಪಡಿತರ ಚೀಟಿ',
      'marks10': '10ನೇ ತರಗತಿ ಅಂಕಪಟ್ಟಿ',
      'marks12': '12ನೇ ತರಗತಿ ಅಂಕಪಟ್ಟಿ',
      'degree': 'ಪದವಿ',
      'casteCertificate': 'ಜಾತಿ ಪ್ರಮಾಣಪತ್ರ',
      'incomeCertificate': 'ಆದಾಯ ಪ್ರಮಾಣಪತ್ರ',
      'domicile': 'ನಿವಾಸ ಪ್ರಮಾಣಪತ್ರ',
      'birthCertificate': 'ಜನನ ಪ್ರಮಾಣಪತ್ರ',
      'experience': 'ಅನುಭವ ಪ್ರಮಾಣಪತ್ರ',
      'bankPassbook': 'ಬ್ಯಾಂಕ್ ಪಾಸ್‌ಬುಕ್',
      'admitCard': 'ಪ್ರವೇಶ ಪತ್ರ',
      'declaration': 'ಘೋಷಣೆ',
      'resume': 'ರೆಸ್ಯೂಮ್',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get scanFrame => 'ಚೌಕಟ್ಟು';

  @override
  String shotFrameName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'ಫೋಟೋ',
      'signature': 'ಸಹಿ',
      'thumbprint': 'ಹೆಬ್ಬೆರಳು',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get filesPanelTitle => 'ನನ್ನ ಫೈಲ್‌ಗಳು';

  @override
  String get filesGrid => 'ಗ್ರಿಡ್';

  @override
  String get filesList => 'ಪಟ್ಟಿ';

  @override
  String get peopleBody => 'ಎಲ್ಲರ ದಾಖಲೆಗಳು, ಅವರವರ ಜಾಗದಲ್ಲಿ.';

  @override
  String get peopleAddHint => 'ಕುಟುಂಬ, ಸ್ನೇಹಿತರು, ಯಾರಾದರೂ';

  @override
  String get commonMore => 'ಇನ್ನಷ್ಟು';

  @override
  String get statPicture => 'ಚಿತ್ರ';

  @override
  String get statSides => 'ಬದಿಗಳು';

  @override
  String get statKind => 'ವಿಧ';

  @override
  String get statAdded => 'ಸೇರಿಸಿದ್ದು';

  @override
  String paperDetail(String kind, String label) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'aadhaar': 'ಆಧಾರ್ ಸಂಖ್ಯೆ',
      'virtualId': 'ವರ್ಚುವಲ್ ಐಡಿ',
      'pan': 'ಪ್ಯಾನ್',
      'voterId': 'ಮತದಾರರ ಚೀಟಿ ಸಂಖ್ಯೆ',
      'drivingLicence': 'ಪರವಾನಗಿ ಸಂಖ್ಯೆ',
      'passport': 'ಪಾಸ್‌ಪೋರ್ಟ್ ಸಂಖ್ಯೆ',
      'ifsc': 'IFSC',
      'birthDate': 'ಹುಟ್ಟಿದ ದಿನಾಂಕ',
      'issueDate': 'ನೀಡಿದ ದಿನಾಂಕ',
      'expiryDate': 'ಮುಕ್ತಾಯ ದಿನಾಂಕ',
      'address': 'ವಿಳಾಸ',
      'name': 'ಹೆಸರು',
      'fatherName': 'ತಂದೆಯ ಹೆಸರು',
      'motherName': 'ತಾಯಿಯ ಹೆಸರು',
      'other': '$label',
    });
    return '$_temp0';
  }

  @override
  String get paperAll => 'ಎಲ್ಲಾ ಪಠ್ಯ';

  @override
  String get paperCopied => 'ನಕಲಿಸಲಾಗಿದೆ';

  @override
  String get paperCopy => 'ಪಠ್ಯ ನಕಲಿಸಿ';

  @override
  String get paperCopyAll => 'ಎಲ್ಲಾ ಪಠ್ಯ ನಕಲಿಸಿ';

  @override
  String get paperTapLine => 'ನಕಲಿಸಲು ಸಾಲಿನ ಮೇಲೆ ಟ್ಯಾಪ್ ಮಾಡಿ';

  @override
  String get paperReading => 'ದಾಖಲೆ ಓದಲಾಗುತ್ತಿದೆ…';

  @override
  String get paperNone => 'ಮುದ್ರಿತ ಇಂಗ್ಲಿಷ್ ಅಕ್ಷರ ಅಥವಾ ಅಂಕಿಗಳು ಸಿಗಲಿಲ್ಲ';

  @override
  String get detailForForms => 'ಫಾರ್ಮ್‌ಗಳಿಗೆ ಸಿದ್ಧ';

  @override
  String get detailNotes => 'ನನ್ನ ಟಿಪ್ಪಣಿಗಳು';

  @override
  String get detailAddNote => 'ಟಿಪ್ಪಣಿ ಸೇರಿಸಿ';

  @override
  String get detailNotesHint =>
      'ರೋಲ್ ನಂಬರ್, ಮುಕ್ತಾಯ ದಿನಾಂಕ, ಯಾವ ಫಾರ್ಮ್‌ಗೆ ಬಳಸಿದ್ದೀರಿ: ಇಲ್ಲಿ ಬರೆದಿಡಿ.';

  @override
  String kitUpTo(String size) {
    return '$size ವರೆಗೆ';
  }

  @override
  String folderAddFor(String name) {
    return '$name ಗಾಗಿ ಸೇರಿಸಿ';
  }

  @override
  String get failureOfflineDetail =>
      'ನಿಮ್ಮ ಇಂಟರ್ನೆಟ್ ಸಂಪರ್ಕ ಪರಿಶೀಲಿಸಿ, ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';
}
