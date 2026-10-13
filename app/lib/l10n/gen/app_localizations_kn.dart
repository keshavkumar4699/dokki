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
      'ಈ ಫೋನ್‌ನಲ್ಲಿರುವ ವಾಲ್ಟ್ ಅನ್ನು dokki ಯ ಡೆವಲಪ್‌ಮೆಂಟ್ ಆವೃತ್ತಿ ರಚಿಸಿದೆ, ಅದು ಸುರಕ್ಷಿತ ಹಾರ್ಡ್‌ವೇರ್ ಬಳಸುವುದಿಲ್ಲ. ಬಿಡುಗಡೆಯಾದ ಆ್ಯಪ್ ಅದನ್ನು ತೆರೆಯುವುದಿಲ್ಲ. ಹೊಸದಾಗಿ ಪ್ರಾರಂಭಿಸಲು Android ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ dokki ಸಂಗ್ರಹಣೆಯನ್ನು ತೆರವುಗೊಳಿಸಿ, ಅಥವಾ ನಿಮ್ಮ ಆರು ಮರುಪಡೆಯುವಿಕೆ ಪದಗಳೊಂದಿಗೆ Google Drive ಬ್ಯಾಕಪ್‌ನಿಂದ ಮರುಸ್ಥಾಪಿಸಿ.';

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
  String get onboardingTagline =>
      'ಕಳೆದುಕೊಳ್ಳಲು ಅಥವಾ ಸೋರಿಕೆ ಮಾಡಲು ಸಾಧ್ಯವಿಲ್ಲದ ದಾಖಲೆಗಳಿಗಾಗಿ ವಾಲ್ಟ್.';

  @override
  String get onboardingPointEncrypted =>
      'ಸಂಗ್ರಹಣೆ ತಲುಪುವ ಮೊದಲೇ ಎಲ್ಲವನ್ನೂ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಾಡಲಾಗುತ್ತದೆ.';

  @override
  String get onboardingPointBackup =>
      'ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಾಡಿದ ಬ್ಯಾಕಪ್ ನಿಮ್ಮ ಸ್ವಂತ Google Drive ಗೆ ಹೋಗುತ್ತದೆ.';

  @override
  String get onboardingPointKeys =>
      'ನಿಮ್ಮ ಕೀಗಳು ನಿಮ್ಮವು. dokki ನಿಮ್ಮ ವಾಲ್ಟ್ ಓದಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String get onboardingLookingForBackup =>
      'Google Drive ನಲ್ಲಿ ಬ್ಯಾಕಪ್ ಹುಡುಕಲಾಗುತ್ತಿದೆ…';

  @override
  String get onboardingRestoreMyVault => 'ನನ್ನ ವಾಲ್ಟ್ ಮರುಸ್ಥಾಪಿಸಿ';

  @override
  String get onboardingContinueWithGoogle => 'Google ಮೂಲಕ ಮುಂದುವರಿಸಿ';

  @override
  String get onboardingRestoreNote =>
      'ಇದನ್ನು ನಿಮ್ಮ ಆರು ಮರುಪಡೆಯುವಿಕೆ ಪದಗಳು ಮಾತ್ರ ತೆರೆಯುತ್ತವೆ, ಬೇರೇನೂ ಅಲ್ಲ.';

  @override
  String get onboardingGoogleNote =>
      'ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಾಡಿದ ಬ್ಯಾಕಪ್ ಎಲ್ಲಿಗೆ ಹೋಗುತ್ತದೆ ಎಂದು ನಿಮ್ಮ Google ಖಾತೆ ನಿರ್ಧರಿಸುತ್ತದೆ. dokki ಮತ್ತು Google ಗೆ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಾಡಿದ ಡೇಟಾ ಮಾತ್ರ ಕಾಣುತ್ತದೆ.';

  @override
  String get onboardingBackupFoundTitle => 'ಬ್ಯಾಕಪ್ ಸಿಕ್ಕಿದೆ';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return '$account · ವಾಲ್ಟ್ $date ರಂದು ರಚಿಸಲಾಗಿದೆ. ನಿಮ್ಮ ಆರು ಮರುಪಡೆಯುವಿಕೆ ಪದಗಳು ಇದನ್ನು ತೆರೆಯುತ್ತವೆ.';
  }

  @override
  String get restoreChip => 'Google Drive ನಿಂದ ಮರುಸ್ಥಾಪಿಸಿ';

  @override
  String get restoreWordsTitle => 'ನಿಮ್ಮ ಆರು ಮರುಪಡೆಯುವಿಕೆ ಪದಗಳು';

  @override
  String get restoreWordsBody =>
      'ವಾಲ್ಟ್ ರಚಿಸಿದಾಗ ನೀವು ಬರೆದಿಟ್ಟ ಪದಗಳು. ನಿಮ್ಮ Drive ನಲ್ಲಿ ಸೀಲ್ ಮಾಡಿದ ಕೀರಿಂಗ್ ಅನ್ನು ಇವು ಮಾತ್ರ ತೆರೆಯಬಲ್ಲವು — dokki ಅಲ್ಲ, Google ಕೂಡ ಅಲ್ಲ.';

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
  String get restoreWrongWords =>
      'ಆ ಪದಗಳಿಂದ ವಾಲ್ಟ್ ತೆರೆಯಲಿಲ್ಲ. ಆರೂ ಪದಗಳು ಮತ್ತು ಅವುಗಳ ಕ್ರಮವನ್ನು ಪರಿಶೀಲಿಸಿ.';

  @override
  String get restoringTitle => 'Drive ನಿಂದ ಮರುಸ್ಥಾಪಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get restoringSubtitle =>
      'ಸೈನ್ ಇನ್ ಆಗುತ್ತಿದೆ, ಸೀಲ್ ಮಾಡಿದ ಕೀರಿಂಗ್ ತರಲಾಗುತ್ತಿದೆ ಮತ್ತು ನಿಮ್ಮ ಕೀ ತೆರೆಯಲಾಗುತ್ತಿದೆ.';

  @override
  String get passphraseChip => 'ಮರುಪಡೆಯುವಿಕೆ ಪಾಸ್‌ಫ್ರೇಸ್';

  @override
  String get passphraseTitle => 'ಈ ಆರು ಪದಗಳನ್ನು ಬರೆದಿಡಿ';

  @override
  String get passphraseBody =>
      'ಈ ಫೋನ್ ಕಳೆದುಹೋದರೆ, ರೀಸೆಟ್ ಆದರೆ, ಅಥವಾ ಅದರ ಸ್ಕ್ರೀನ್ ಲಾಕ್ ಬದಲಾದರೆ, ನಿಮ್ಮ ವಾಲ್ಟ್‌ಗೆ ಮರಳಲು ಈ ಪಾಸ್‌ಫ್ರೇಸ್ ಒಂದೇ ದಾರಿ. dokki ಇದನ್ನು ನಿಮಗಾಗಿ ಮರುಪಡೆಯಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String get passphraseAlwaysEnglish =>
      'ಆ್ಯಪ್‌ನ ಭಾಷೆ ಯಾವುದೇ ಇರಲಿ, ಈ ಪದಗಳು ಯಾವಾಗಲೂ ಇಂಗ್ಲಿಷ್‌ನಲ್ಲಿರುತ್ತವೆ — ತೋರಿಸಿದಂತೆಯೇ ಸರಿಯಾಗಿ ಬರೆಯಿರಿ.';

  @override
  String get passphraseCopied =>
      'ನಕಲಿಸಲಾಗಿದೆ. ಕ್ಲಿಪ್‌ಬೋರ್ಡ್ 30 ಸೆಕೆಂಡುಗಳಲ್ಲಿ ತೆರವಾಗುತ್ತದೆ.';

  @override
  String get passphraseWrittenDown =>
      'ನಾನು ಈ ಪದಗಳನ್ನು ಸುರಕ್ಷಿತ ಸ್ಥಳದಲ್ಲಿ ಬರೆದಿಟ್ಟಿದ್ದೇನೆ.';

  @override
  String get passphraseCreateVault => 'ವಾಲ್ಟ್ ರಚಿಸಿ';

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
      'ಪ್ರವೇಶ ಮರಳಿ ಪಡೆಯಲು ನಿಮ್ಮ ಮರುಪಡೆಯುವಿಕೆ ಪಾಸ್‌ಫ್ರೇಸ್ ಬಳಸಿ.';

  @override
  String get failureBiometricChangedTitle => 'ಬಯೋಮೆಟ್ರಿಕ್ ಬದಲಾಗಿದೆ';

  @override
  String get failureBiometricChangedDetail =>
      'ಈ ಫೋನ್‌ನ ಭದ್ರತಾ ಸೆಟ್ಟಿಂಗ್‌ಗಳು ಬದಲಾಗಿವೆ, ಇದರಿಂದ dokki ಯ ಕೀ ತೆಗೆದುಹೋಯಿತು. ನಿಮ್ಮ ಮರುಪಡೆಯುವಿಕೆ ಪಾಸ್‌ಫ್ರೇಸ್ ಬಳಸಿ.';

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
      'ಈ ಫೋನ್‌ನ ಕೀಗಳನ್ನು ಅಪ್‌ಡೇಟ್ ಮಾಡಲು ಸೆಟ್ಟಿಂಗ್‌ಗಳು → ಸಿಂಕ್ ನಲ್ಲಿ ನಿಮ್ಮ PIN ಮತ್ತು ಮರುಪಡೆಯುವಿಕೆ ಪಾಸ್‌ಫ್ರೇಸ್ ನಮೂದಿಸಿ.';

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
  String get failureSyncAuthRequiredTitle => 'ಮತ್ತೆ ಸೈನ್ ಇನ್ ಮಾಡಿ';

  @override
  String get failureSyncAuthRequiredDetail =>
      'Google Drive ಪ್ರವೇಶದ ಅವಧಿ ಮುಗಿದಿದೆ.';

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
  String get failureWrongPassphraseTitle => 'ತಪ್ಪು ಮರುಪಡೆಯುವಿಕೆ ಪದಗಳು';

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
  String failureSnack(String title, String detail) {
    return '$title — $detail';
  }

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
          'ಹೆಬ್ಬೆರಳಿಗೆ ಶಾಯಿ ಹಚ್ಚಿ ಬಿಳಿ ಕಾಗದದ ಮೇಲೆ ಒತ್ತಿ, ನಂತರ ಉತ್ತಮ ಬೆಳಕಿನಲ್ಲಿ ನೇರವಾಗಿ ಮೇಲಿನಿಂದ ಫೋಟೋ ತೆಗೆಯಿರಿ. dokki ಅದನ್ನು ಸ್ಪಷ್ಟ ಗುರುತಾಗಿ ಮಾಡುತ್ತದೆ.',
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
      'ಫೋಟೋ, ಗುರುತಿನ ಚೀಟಿ, ಸಹಿ, ಹೆಬ್ಬೆರಳ ಗುರುತು ಅಥವಾ ದಾಖಲೆ ಸೇರಿಸಿ. ಬಂದ ತಕ್ಷಣವೇ ಎಲ್ಲವನ್ನೂ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಾಡಲಾಗುತ್ತದೆ.';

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
  String get homeSearchHint => 'ಶೀರ್ಷಿಕೆಗಳನ್ನು ಹುಡುಕಿ';

  @override
  String get homeFilterAll => 'ಎಲ್ಲಾ';

  @override
  String get commonClear => 'ತೆರವುಗೊಳಿಸಿ';

  @override
  String get commonRetry => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get addSheetTitle => 'ವಾಲ್ಟ್‌ಗೆ ಸೇರಿಸಿ';

  @override
  String get addSheetSaving => 'ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಾಡಿ ಉಳಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get sourceCamera => 'ಕ್ಯಾಮೆರಾ';

  @override
  String get sourceGallery => 'ಗ್ಯಾಲರಿ';

  @override
  String get unlockEncryptedChip => 'ಈ ಸಾಧನದಲ್ಲಿ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಾಡಲಾಗಿದೆ';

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
      'ಈ ಫೋನ್‌ನ ಸ್ಕ್ರೀನ್ ಲಾಕ್ ಬದಲಾಗಿದೆ, ಆದ್ದರಿಂದ dokki ಯ ಕೀ ತೆಗೆದುಹಾಕಲಾಗಿದೆ. ಮತ್ತೆ ಹೊಂದಿಸಲು ನಿಮ್ಮ ಆರು ಮರುಪಡೆಯುವಿಕೆ ಪದಗಳನ್ನು ನಮೂದಿಸಿ.';

  @override
  String get unlockReasonUser =>
      'ಬೆರಳಚ್ಚು, ಮುಖ ಅಥವಾ ಸ್ಕ್ರೀನ್ ಲಾಕ್‌ನಿಂದ ಅನ್‌ಲಾಕ್ ಮಾಡುವವರೆಗೆ ನಿಮ್ಮ ದಾಖಲೆಗಳು ಸೀಲ್ ಆಗಿರುತ್ತವೆ.';

  @override
  String get unlockReasonPlatform => 'ಸ್ಕ್ರೀನ್ ಆಫ್ ಆದಾಗ ಲಾಕ್ ಆಯಿತು.';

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
      other: '$count ನಿಮಿಷಗಳ ಹಿಂದೆ',
      one: '1 ನಿಮಿಷದ ಹಿಂದೆ',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಗಂಟೆಗಳ ಹಿಂದೆ',
      one: '1 ಗಂಟೆಯ ಹಿಂದೆ',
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
  String get detailAddPages => 'ಪುಟಗಳನ್ನು ಸೇರಿಸಿ';

  @override
  String get detailAddTheBack => 'ಹಿಂಭಾಗ ಸೇರಿಸಿ';

  @override
  String detailPagesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಪುಟಗಳನ್ನು ಸೇರಿಸಲಾಗಿದೆ.',
      one: 'ಪುಟ ಸೇರಿಸಲಾಗಿದೆ.',
    );
    return '$_temp0';
  }

  @override
  String get detailBackAdded => 'ಹಿಂಭಾಗ ಸೇರಿಸಲಾಗಿದೆ.';

  @override
  String get detailRemovePageTitle => 'ಈ ಪುಟವನ್ನು ತೆಗೆದುಹಾಕಬೇಕೇ?';

  @override
  String get detailRemovePageBody =>
      'ಇದು ವಾಲ್ಟ್‌ನ ಕಸದ ಬುಟ್ಟಿಗೆ ಹೋಗುತ್ತದೆ ಮತ್ತು 180 ದಿನಗಳ ನಂತರ ಶಾಶ್ವತವಾಗಿ ಅಳಿಸಲ್ಪಡುತ್ತದೆ.';

  @override
  String get detailRemove => 'ತೆಗೆದುಹಾಕಿ';

  @override
  String detailDeleteTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ಈ ಫೋಟೋ ಅಳಿಸಬೇಕೇ?',
      'id': 'ಈ ಗುರುತಿನ ಚೀಟಿ ಅಳಿಸಬೇಕೇ?',
      'signature': 'ಈ ಸಹಿ ಅಳಿಸಬೇಕೇ?',
      'thumbprint': 'ಈ ಹೆಬ್ಬೆರಳ ಗುರುತು ಅಳಿಸಬೇಕೇ?',
      'document': 'ಈ ದಾಖಲೆ ಅಳಿಸಬೇಕೇ?',
      'other': 'ಈ ಐಟಂ ಅಳಿಸಬೇಕೇ?',
    });
    return '$_temp0';
  }

  @override
  String get detailDeleteBody =>
      'ಇದು ಈಗಲೇ ವಾಲ್ಟ್‌ನಿಂದ ಕಣ್ಮರೆಯಾಗುತ್ತದೆ ಮತ್ತು 180 ದಿನಗಳ ನಂತರ ಶಾಶ್ವತವಾಗಿ ಅಳಿಸಲ್ಪಡುತ್ತದೆ, ಆದ್ದರಿಂದ ಆಫ್‌ಲೈನ್ ಸಾಧನವೂ ಅಪ್‌ಡೇಟ್ ಆಗಬಹುದು.';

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
  String get detailActionExport => 'ರಫ್ತು';

  @override
  String get detailActionAddPage => 'ಪುಟ ಸೇರಿಸಿ';

  @override
  String get detailActionAddBack => 'ಹಿಂಭಾಗ';

  @override
  String get detailSectionDetails => 'ವಿವರಗಳು';

  @override
  String get detailSectionPages => 'ಪುಟಗಳು';

  @override
  String get detailSectionRecentExports => 'ಇತ್ತೀಚಿನ ರಫ್ತುಗಳು';

  @override
  String detailAddedUpdated(String added, String updated) {
    return 'ಸೇರಿಸಲಾಗಿದೆ $added · ಅಪ್‌ಡೇಟ್ ಮಾಡಲಾಗಿದೆ $updated';
  }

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
  String get presetA4Pdf => 'A4 PDF (ಮುದ್ರಣಕ್ಕೆ ಸಿದ್ಧ)';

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
  String get editToolReduceNoise => 'ಶಬ್ದ ಕಡಿಮೆ ಮಾಡಿ';

  @override
  String get editToolFilter => 'ಫಿಲ್ಟರ್';

  @override
  String get editToolBackdrop => 'ಹಿನ್ನೆಲೆ';

  @override
  String get editDenoiseSubtitle =>
      'ಅಂಚುಗಳು ಮತ್ತು ಅಕ್ಷರಗಳನ್ನು ಸ್ಪಷ್ಟವಾಗಿ ಇರಿಸಿ ಕ್ಯಾಮೆರಾ ಶಬ್ದವನ್ನು ಕಡಿಮೆ ಮಾಡುತ್ತದೆ.';

  @override
  String denoiseStrength(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'light': 'ಹಗುರ',
      'medium': 'ಮಧ್ಯಮ',
      'strong': 'ಬಲವಾದ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editFilterSubtitle => 'ದಾಖಲೆ ಸ್ಕ್ಯಾನರ್‌ಗಳ ನೋಟಗಳು.';

  @override
  String get editApplyFilter => 'ಫಿಲ್ಟರ್ ಅನ್ವಯಿಸಿ';

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'ಮ್ಯಾಜಿಕ್ ಕಲರ್',
      'lighten': 'ಪ್ರಕಾಶಗೊಳಿಸಿ',
      'grayscale': 'ಗ್ರೇಸ್ಕೇಲ್',
      'blackAndWhite': 'ಕಪ್ಪು ಬಿಳುಪು',
      'thumbImpression': 'ಹೆಬ್ಬೆರಳ ಗುರುತು',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String filterHint(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'ಪ್ರಕಾಶಮಾನ ಬಣ್ಣಗಳು, ಸ್ಪಷ್ಟ ಅಕ್ಷರಗಳು.',
      'lighten': 'ಪುಟದ ಮಂದ ಫೋಟೋವನ್ನು ಪ್ರಕಾಶಗೊಳಿಸುತ್ತದೆ.',
      'grayscale': 'ಬಣ್ಣ ತೆಗೆದು, ನೆರಳು ಉಳಿಸುತ್ತದೆ.',
      'blackAndWhite': 'ಬಿಳಿಯ ಮೇಲೆ ಸ್ಪಷ್ಟ ಕಪ್ಪು, ಫ್ಯಾಕ್ಸ್‌ನಂತೆ.',
      'thumbImpression':
          'ಬಿಳಿಯ ಮೇಲೆ ಗಾಢ ರೇಖೆಗಳು, ಗುರುತಿನ ಸುತ್ತ ಚೌಕವಾಗಿ ಕ್ರಾಪ್.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editBackdropSubtitle =>
      'ವ್ಯಕ್ತಿಯನ್ನು ಗುರುತಿಸಿ, ಅವರ ಹಿಂದಿರುವ ಎಲ್ಲವನ್ನೂ ತೆಗೆದು, ಆ ಜಾಗದಲ್ಲಿ ನೀವು ಆಯ್ಕೆಮಾಡಿದ ಬಣ್ಣ ತುಂಬುತ್ತದೆ — ಗಿಜಿಗುಡುವ ಕೋಣೆಯೂ ತೆಗೆದುಹೋಗುತ್ತದೆ. ಇದು ಫೋನ್‌ನಲ್ಲೇ ನಡೆಯುತ್ತದೆ; ಫೋಟೋ ಎಲ್ಲಿಗೂ ಅಪ್‌ಲೋಡ್ ಆಗುವುದಿಲ್ಲ.';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'ತಿಳಿ ನೀಲಿ',
      'white': 'ಬಿಳಿ',
      'offWhite': 'ಮಾಸಲು ಬಿಳಿ',
      'grey': 'ಬೂದು',
      'red': 'ಕೆಂಪು',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editReplaceBackground => 'ಹಿನ್ನೆಲೆ ಬದಲಾಯಿಸಿ';

  @override
  String get editChipRotated => 'ತಿರುಗಿಸಲಾಗಿದೆ';

  @override
  String get editChipCropped => 'ಕ್ರಾಪ್ ಮಾಡಲಾಗಿದೆ';

  @override
  String get editChipStraightened => 'ನೇರಗೊಳಿಸಲಾಗಿದೆ';

  @override
  String editChipDenoised(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'light': 'ಶಬ್ದ ಕಡಿಮೆ ಮಾಡಲಾಗಿದೆ (ಹಗುರ)',
      'medium': 'ಶಬ್ದ ಕಡಿಮೆ ಮಾಡಲಾಗಿದೆ (ಮಧ್ಯಮ)',
      'strong': 'ಶಬ್ದ ಕಡಿಮೆ ಮಾಡಲಾಗಿದೆ (ಬಲವಾದ)',
      'other': 'ಶಬ್ದ ಕಡಿಮೆ ಮಾಡಲಾಗಿದೆ',
    });
    return '$_temp0';
  }

  @override
  String editChipBackdrop(String color) {
    return 'ಹಿನ್ನೆಲೆ: $color';
  }

  @override
  String get editSaving => 'ಉಳಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String editSavingOf(int done, int total) {
    return '$total ರಲ್ಲಿ $done ಉಳಿಸಲಾಗುತ್ತಿದೆ…';
  }

  @override
  String get editSavedOne =>
      'ಉಳಿಸಲಾಗಿದೆ. ಹಿಂದಿನ ಆವೃತ್ತಿಯನ್ನು ಇತಿಹಾಸದಲ್ಲಿ ಇರಿಸಲಾಗಿದೆ.';

  @override
  String editSavedAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ಎಲ್ಲಾ $count ಪುಟಗಳಲ್ಲಿ ಉಳಿಸಲಾಗಿದೆ. ಹಿಂದಿನ ಆವೃತ್ತಿಗಳನ್ನು ಇತಿಹಾಸದಲ್ಲಿ ಇರಿಸಲಾಗಿದೆ.',
    );
    return '$_temp0';
  }

  @override
  String editSavedAllSides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ಎಲ್ಲಾ $count ಬದಿಗಳಲ್ಲಿ ಉಳಿಸಲಾಗಿದೆ. ಹಿಂದಿನ ಆವೃತ್ತಿಗಳನ್ನು ಇತಿಹಾಸದಲ್ಲಿ ಇರಿಸಲಾಗಿದೆ.',
    );
    return '$_temp0';
  }

  @override
  String editSavedSomePages(int done, int total, int failed, String reason) {
    return '$total ರಲ್ಲಿ $done ಪುಟಗಳಲ್ಲಿ ಉಳಿಸಲಾಗಿದೆ; $failed ರಲ್ಲಿ ಅನ್ವಯಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ ($reason).';
  }

  @override
  String editSavedSomeSides(int done, int total, int failed, String reason) {
    return '$total ರಲ್ಲಿ $done ಬದಿಗಳಲ್ಲಿ ಉಳಿಸಲಾಗಿದೆ; $failed ರಲ್ಲಿ ಅನ್ವಯಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ ($reason).';
  }

  @override
  String get editApplyAllPagesTitle => 'ಎಲ್ಲಾ ಪುಟಗಳಿಗೆ ಅನ್ವಯಿಸಬೇಕೇ?';

  @override
  String editApplyAllPagesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಅದೇ ಸಂಪಾದನೆಗಳು ಎಲ್ಲಾ $count ಪುಟಗಳಿಗೆ ಹೊಸ ಆವೃತ್ತಿಯಾಗುತ್ತವೆ.',
    );
    return '$_temp0';
  }

  @override
  String get editApplyBothSidesTitle => 'ಎರಡೂ ಬದಿಗಳಿಗೆ ಅನ್ವಯಿಸಬೇಕೇ?';

  @override
  String get editApplyBothSidesBody =>
      'ಅದೇ ಸಂಪಾದನೆಗಳು ಇನ್ನೊಂದು ಬದಿಗೂ ಹೊಸ ಆವೃತ್ತಿಯಾಗುತ್ತವೆ.';

  @override
  String get editThisPageOnly => 'ಈ ಪುಟ ಮಾತ್ರ';

  @override
  String get editThisSideOnly => 'ಈ ಬದಿ ಮಾತ್ರ';

  @override
  String editAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಎಲ್ಲಾ $count ಪುಟಗಳು',
    );
    return '$_temp0';
  }

  @override
  String get editBothSides => 'ಎರಡೂ ಬದಿಗಳು';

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
      'impression': 'ಗುರುತು 25 × 25',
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
  String get exportSubtitle =>
      'ನೀವು ಹಂಚಿಕೊಂಡ ತಕ್ಷಣ ಫೈಲ್ ವಾಲ್ಟ್‌ನಿಂದ ಹೊರಹೋಗುತ್ತದೆ.';

  @override
  String get exportKeepTitle => 'ಫೈಲ್ ಅನ್ನು 7 ದಿನ ಇರಿಸಿ';

  @override
  String get exportKeepSubtitle =>
      'ಮತ್ತೆ ರಫ್ತು ಮಾಡದೆ ಇತಿಹಾಸದಿಂದ ಮತ್ತೆ ಹಂಚಿಕೊಳ್ಳಿ. ಇದು ವಾಲ್ಟ್‌ನಲ್ಲಿ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಆಗಿರುತ್ತದೆ.';

  @override
  String get exportPagesNone => 'ಕನಿಷ್ಠ ಒಂದು ಪುಟ ಆಯ್ಕೆಮಾಡಿ.';

  @override
  String exportPagesOne(int total) {
    return '$total ರಲ್ಲಿ 1 ಪುಟ · JPEG, PNG ಅಥವಾ PDF';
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
      'ಕೀಗಳು ಸಾಫ್ಟ್‌ವೇರ್‌ನಲ್ಲಿ ನಿಮ್ಮ PIN ನಿಂದ ಪಡೆಯಲಾಗುತ್ತವೆ. ಡೇಟಾ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಆಗಿದೆ, ಆದರೆ ಕದ್ದ ಡೇಟಾಬೇಸ್ ಅನ್ನು ಆಫ್‌ಲೈನ್‌ನಲ್ಲಿ ಮುರಿಯಬಹುದು. Keystore ಆಧಾರಿತ ಬಿಲ್ಡ್ ಈ ಅಪಾಯವನ್ನು ತೆಗೆದುಹಾಕುತ್ತದೆ.';

  @override
  String get settingsHardwareKeysTitle => 'ಹಾರ್ಡ್‌ವೇರ್ ಭದ್ರತಾ ಕೀಗಳು';

  @override
  String get settingsHardwareKeysBody =>
      'ನಿಮ್ಮ ಮಾಸ್ಟರ್ ಕೀ ಈ ಸಾಧನದ ಸುರಕ್ಷಿತ ಹಾರ್ಡ್‌ವೇರ್ ಮತ್ತು ನಿಮ್ಮ PIN ಗೆ ಬಂಧಿತವಾಗಿದೆ.';

  @override
  String get settingsAutoLock => 'ಸ್ವಯಂ-ಲಾಕ್';

  @override
  String get settingsAutoLockScreenOff =>
      'ಫೋನ್‌ನ ಸ್ಕ್ರೀನ್ ಆಫ್ ಆದಾಗ ಲಾಕ್ ಆಗುತ್ತದೆ';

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
  String get settingsLockNow => 'ಈಗ ಲಾಕ್ ಮಾಡಿ';

  @override
  String get settingsStorage => 'ಸಂಗ್ರಹಣೆ';

  @override
  String get settingsAbout => 'ಕುರಿತು';

  @override
  String settingsDevice(String id) {
    return 'ಸಾಧನ $id';
  }

  @override
  String get settingsLicenses => 'ಮುಕ್ತ ಮೂಲ ಪರವಾನಗಿಗಳು';

  @override
  String get settingsPrivacyNote =>
      'dokki ಯಾವುದೇ ಸರ್ವರ್ ನಡೆಸುವುದಿಲ್ಲ ಮತ್ತು ಯಾವುದೇ ಡೇಟಾ ಸಂಗ್ರಹಿಸುವುದಿಲ್ಲ. ನೀವು Google Drive ಸಂಪರ್ಕಿಸುವವರೆಗೆ ಏನೂ ಈ ಫೋನ್‌ನಿಂದ ಹೊರಹೋಗುವುದಿಲ್ಲ, ಆಗಲೂ ಎನ್‌ಕ್ರಿಪ್ಟ್ ರೂಪದಲ್ಲಿ ಮಾತ್ರ.';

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
  String get syncTitle => 'ಸಿಂಕ್';

  @override
  String get syncConnect => 'Google Drive ಸಂಪರ್ಕಿಸಿ';

  @override
  String get syncConnectBody =>
      'ನಿಮ್ಮ ಸ್ವಂತ Drive ಗೆ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಾಡಿದ ಸಿಂಕ್. ಎಲ್ಲವೂ ಈ ಸಾಧನದಿಂದ ಮೊದಲೇ ಸೀಲ್ ಆಗಿ ಹೊರಹೋಗುತ್ತದೆ — Google ಗೆ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಾಡಿದ ಡೇಟಾ ಮಾತ್ರ ಕಾಣುತ್ತದೆ, ವಿಷಯ ಎಂದಿಗೂ ಅಲ್ಲ.';

  @override
  String get syncConnected => 'Google Drive ಸಂಪರ್ಕಗೊಂಡಿದೆ';

  @override
  String get syncSyncing => 'ಸಿಂಕ್ ಆಗುತ್ತಿದೆ…';

  @override
  String syncPendingConflicts(int pending, int conflicts) {
    return '$pending ಬಾಕಿ · $conflicts ಸಂಘರ್ಷಗಳು';
  }

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಬಾಕಿ',
    );
    return '$_temp0';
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
  String get syncWaitingFirst => 'ಮೊದಲ ಸಿಂಕ್‌ಗಾಗಿ ಕಾಯಲಾಗುತ್ತಿದೆ';

  @override
  String syncUpToDate(String when) {
    return 'ಅಪ್ ಟು ಡೇಟ್ · ಕೊನೆಯ ಸಿಂಕ್ $when';
  }

  @override
  String get syncKeysRotatedTitle => 'ಬೇರೊಂದು ಸಾಧನದಲ್ಲಿ ಕೀಗಳನ್ನು ಬದಲಾಯಿಸಲಾಗಿದೆ';

  @override
  String get syncKeysRotatedBody =>
      'ಈ ಫೋನ್‌ನ ಕೀಗಳನ್ನು ಅಪ್‌ಡೇಟ್ ಮಾಡಲು ನಿಮ್ಮ PIN ಮತ್ತು ಮರುಪಡೆಯುವಿಕೆ ಪಾಸ್‌ಫ್ರೇಸ್ ನಮೂದಿಸಿ. ಅಲ್ಲಿಯವರೆಗೆ ಸಿಂಕ್ ಕಾಯುತ್ತದೆ.';

  @override
  String get syncNow => 'ಈಗ ಸಿಂಕ್ ಮಾಡಿ';

  @override
  String get syncNowBody => 'ಪ್ರತಿ ಬದಲಾವಣೆಯನ್ನು ತಕ್ಷಣ ಅಪ್‌ಲೋಡ್ ಮಾಡುತ್ತದೆ.';

  @override
  String get syncDisconnect => 'ಸಂಪರ್ಕ ಕಡಿತಗೊಳಿಸಿ';

  @override
  String get syncDisconnectBody =>
      'ಸೀಲ್ ಮಾಡಿದ ಡೇಟಾ Drive ನಲ್ಲಿ ಉಳಿಯುತ್ತದೆ; ಈ ಸಾಧನ ಸಿಂಕ್ ಮಾಡುವುದನ್ನು ನಿಲ್ಲಿಸುತ್ತದೆ.';

  @override
  String get keysFieldPassphrase => 'ಮರುಪಡೆಯುವಿಕೆ ಪಾಸ್‌ಫ್ರೇಸ್';

  @override
  String get mergeKeysTitle => 'ಎನ್‌ಕ್ರಿಪ್ಶನ್ ಕೀಗಳನ್ನು ಅಪ್‌ಡೇಟ್ ಮಾಡಿ';

  @override
  String get mergeKeysBody =>
      'ಬೇರೊಂದು ಸಾಧನ ವಾಲ್ಟ್‌ನ ಕೀಗಳನ್ನು ಬದಲಾಯಿಸಿದೆ. ನಿಮ್ಮ ಮರುಪಡೆಯುವಿಕೆ ಪಾಸ್‌ಫ್ರೇಸ್ Drive ನಿಂದ ಹೊಸ ಕೀಗಳನ್ನು ತೆರೆಯುತ್ತದೆ; ನಿಮ್ಮ ಫೋನ್‌ನ ಲಾಕ್ ಅವುಗಳನ್ನು ಈ ಫೋನ್‌ನಲ್ಲಿ ಸೀಲ್ ಮಾಡುತ್ತದೆ. ಅಲ್ಲಿಯವರೆಗೆ ಏನೂ ಡೌನ್‌ಲೋಡ್ ಅಥವಾ ಬದಲಾವಣೆ ಆಗಿಲ್ಲ.';

  @override
  String get mergeKeysUpToDate => 'ಕೀಗಳು ಈಗಾಗಲೇ ಅಪ್ ಟು ಡೇಟ್ ಆಗಿದ್ದವು.';

  @override
  String get mergeKeysUpdated =>
      'ಕೀಗಳನ್ನು ಅಪ್‌ಡೇಟ್ ಮಾಡಲಾಗಿದೆ. ಸಿಂಕ್ ಮುಂದುವರಿಯುತ್ತಿದೆ.';

  @override
  String get mergeKeysUpdating => 'ಅಪ್‌ಡೇಟ್ ಆಗುತ್ತಿದೆ…';

  @override
  String get mergeKeysUpdate => 'ಕೀಗಳನ್ನು ಅಪ್‌ಡೇಟ್ ಮಾಡಿ';

  @override
  String get mergeKeysNotNow => 'ಈಗ ಬೇಡ';

  @override
  String get rotateKeysBody =>
      'ಹೊಸ ಮಾಸ್ಟರ್ ಕೀ ರಚನೆಯಾಗುತ್ತದೆ ಮತ್ತು ವಾಲ್ಟ್ ತಕ್ಷಣ ಅದಕ್ಕೆ ಬದಲಾಗುತ್ತದೆ. ನಂತರ ನಿಮ್ಮ ಫೈಲ್‌ಗಳು ಹಿನ್ನೆಲೆಯಲ್ಲಿ ಅದರಲ್ಲಿ ಮತ್ತೆ ಸುತ್ತಲ್ಪಡುತ್ತವೆ (ಅವುಗಳ ವಿಷಯ ಮತ್ತೆ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಆಗುವುದಿಲ್ಲ); ಅದು ಮುಗಿಯುವವರೆಗೆ ಹಳೆಯ ಕೀ ಕೆಲಸ ಮಾಡುತ್ತದೆ. ಮೊದಲು ನಿಮ್ಮ ಮರುಪಡೆಯುವಿಕೆ ಪಾಸ್‌ಫ್ರೇಸ್ ಪರಿಶೀಲಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get rotateKeysDone =>
      'ಕೀಗಳನ್ನು ಬದಲಾಯಿಸಲಾಗಿದೆ. ಫೈಲ್‌ಗಳು ಹಿನ್ನೆಲೆಯಲ್ಲಿ ಮತ್ತೆ ಸುತ್ತಲ್ಪಡುತ್ತಿವೆ.';

  @override
  String get rotateKeysRotating => 'ಬದಲಾಯಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get rotateKeysRotate => 'ಕೀಗಳನ್ನು ಬದಲಾಯಿಸಿ';
}
