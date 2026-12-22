// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Panjabi Punjabi (`pa`).
class AppLocalizationsPa extends AppLocalizations {
  AppLocalizationsPa([String locale = 'pa']) : super(locale);

  @override
  String get appTitle => 'dokki';

  @override
  String get bootFailureKeystoreTitle =>
      'ਇਹ ਫ਼ੋਨ ਵਾਲਟ ਨੂੰ ਸੁਰੱਖਿਅਤ ਨਹੀਂ ਰੱਖ ਸਕਦਾ';

  @override
  String get bootFailureKeystoreBody =>
      'dokki ਆਪਣੀ ਮਾਸਟਰ ਕੁੰਜੀ ਫ਼ੋਨ ਦੇ ਸੁਰੱਖਿਅਤ ਹਾਰਡਵੇਅਰ (Android Keystore) ਵਿੱਚ ਰੱਖਦਾ ਹੈ, ਅਤੇ ਇਸ ਡਿਵਾਈਸ ਨੇ ਜਵਾਬ ਨਹੀਂ ਦਿੱਤਾ। ਤੁਹਾਡੇ ਦਸਤਾਵੇਜ਼ਾਂ ਨੂੰ ਕਮਜ਼ੋਰ ਸੁਰੱਖਿਆ ਵਿੱਚ ਰੱਖਣ ਦੀ ਬਜਾਏ dokki ਸ਼ੁਰੂ ਨਹੀਂ ਹੋਵੇਗਾ। ਫ਼ੋਨ ਰੀਸਟਾਰਟ ਕਰਨ ਨਾਲ ਕਦੇ-ਕਦੇ ਮਦਦ ਮਿਲਦੀ ਹੈ; ਨਹੀਂ ਤਾਂ, ਇਹ ਡਿਵਾਈਸ ਸਮਰਥਿਤ ਨਹੀਂ ਹੈ।';

  @override
  String get bootFailureDevVaultTitle => 'ਇਹ ਵਾਲਟ ਟੈਸਟ ਬਿਲਡ ਨਾਲ ਬਣਿਆ ਸੀ';

  @override
  String get bootFailureDevVaultBody =>
      'ਇਸ ਫ਼ੋਨ ਦਾ ਵਾਲਟ dokki ਦੇ ਡਿਵੈਲਪਮੈਂਟ ਵਰਜ਼ਨ ਨੇ ਬਣਾਇਆ ਸੀ, ਜੋ ਸੁਰੱਖਿਅਤ ਹਾਰਡਵੇਅਰ ਨਹੀਂ ਵਰਤਦਾ। ਰਿਲੀਜ਼ ਕੀਤੀ ਐਪ ਇਸਨੂੰ ਨਹੀਂ ਖੋਲ੍ਹੇਗੀ। ਨਵੇਂ ਸਿਰੇ ਤੋਂ ਸ਼ੁਰੂ ਕਰਨ ਲਈ Android ਸੈਟਿੰਗਾਂ ਵਿੱਚ dokki ਦੀ ਸਟੋਰੇਜ ਸਾਫ਼ ਕਰੋ, ਜਾਂ ਆਪਣੇ ਵਾਲਟ ਪਿੰਨ ਨਾਲ Google Drive ਬੈਕਅੱਪ ਤੋਂ ਰੀਸਟੋਰ ਕਰੋ।';

  @override
  String get bootFailureUnexpectedTitle => 'dokki ਸ਼ੁਰੂ ਨਹੀਂ ਹੋਇਆ';

  @override
  String get bootFailureUnexpectedBody =>
      'ਐਪ ਖੋਲ੍ਹਦੇ ਸਮੇਂ ਕੁਝ ਗਲਤ ਹੋ ਗਿਆ। ਤੁਹਾਡੇ ਵਾਲਟ ਵਿੱਚ ਕੁਝ ਨਹੀਂ ਬਦਲਿਆ। dokki ਬੰਦ ਕਰਕੇ ਦੁਬਾਰਾ ਖੋਲ੍ਹੋ।';

  @override
  String get languageTitle => 'ਭਾਸ਼ਾ';

  @override
  String get languageFollowPhone => 'ਫ਼ੋਨ ਦੀ ਭਾਸ਼ਾ';

  @override
  String languageFollowPhoneCurrent(String language) {
    return 'ਫ਼ੋਨ ਦੀ ਭਾਸ਼ਾ ($language)';
  }

  @override
  String get languageMachineTranslated =>
      'ਅੰਗਰੇਜ਼ੀ ਤੋਂ ਇਲਾਵਾ ਅਨੁਵਾਦ ਮਸ਼ੀਨ ਦੀ ਮਦਦ ਨਾਲ ਕੀਤੇ ਗਏ ਹਨ। ਜੇ ਕੁਝ ਅਜੀਬ ਲੱਗੇ, ਤਾਂ ਅੰਗਰੇਜ਼ੀ ਸ਼ਬਦਾਂ ਨੂੰ ਸਹੀ ਮੰਨੋ।';

  @override
  String get commonBack => 'ਪਿੱਛੇ';

  @override
  String get commonContinue => 'ਜਾਰੀ ਰੱਖੋ';

  @override
  String get commonCopy => 'ਕਾਪੀ ਕਰੋ';

  @override
  String get onboardingLookingForBackup =>
      'Google Drive ਵਿੱਚ ਬੈਕਅੱਪ ਲੱਭ ਰਹੇ ਹਾਂ…';

  @override
  String get onboardingRestoreMyVault => 'ਮੇਰਾ ਵਾਲਟ ਰੀਸਟੋਰ ਕਰੋ';

  @override
  String get onboardingContinueWithGoogle => 'Google ਨਾਲ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get onboardingGoogleNote =>
      'ਇਨਕ੍ਰਿਪਟ ਕੀਤਾ ਬੈਕਅੱਪ ਕਿੱਥੇ ਜਾਵੇਗਾ ਇਹ ਤੁਹਾਡਾ Google ਖਾਤਾ ਤੈਅ ਕਰਦਾ ਹੈ। dokki ਅਤੇ Google ਨੂੰ ਸਿਰਫ਼ ਇਨਕ੍ਰਿਪਟ ਕੀਤਾ ਡਾਟਾ ਹੀ ਦਿਸਦਾ ਹੈ।';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return '$account · ਵਾਲਟ $date ਨੂੰ ਬਣਿਆ। ਤੁਹਾਡਾ ਵਾਲਟ ਪਿੰਨ ਇਸਨੂੰ ਖੋਲ੍ਹਦਾ ਹੈ।';
  }

  @override
  String get restoreWordsLabel => 'ਛੇ ਸ਼ਬਦ, ਤਰਤੀਬ ਵਿੱਚ';

  @override
  String get restoreWordsAlwaysEnglish =>
      'ਐਪ ਦੀ ਭਾਸ਼ਾ ਕੋਈ ਵੀ ਹੋਵੇ, ਇਹ ਸ਼ਬਦ ਅੰਗਰੇਜ਼ੀ ਵਿੱਚ ਹਨ।';

  @override
  String get restoreWordsNext =>
      'ਅੱਗੇ, ਫ਼ੋਨ ਦੇ ਫਿੰਗਰਪ੍ਰਿੰਟ, ਚਿਹਰੇ ਜਾਂ ਸਕ੍ਰੀਨ ਲੌਕ ਨਾਲ ਪੁਸ਼ਟੀ ਕਰੋ ਕਿ ਇਹ ਤੁਸੀਂ ਹੀ ਹੋ।';

  @override
  String get restoreNoVault =>
      'ਇਸ Google ਖਾਤੇ ਦੀ Drive ਵਿੱਚ ਕੋਈ dokki ਵਾਲਟ ਨਹੀਂ ਮਿਲਿਆ।';

  @override
  String get restoringTitle => 'Drive ਤੋਂ ਰੀਸਟੋਰ ਕਰ ਰਹੇ ਹਾਂ…';

  @override
  String get restoringSubtitle =>
      'ਸਾਈਨ ਇਨ ਕਰ ਰਹੇ ਹਾਂ, ਸੀਲ ਕੀਤੀ ਕੀਰਿੰਗ ਲਿਆ ਰਹੇ ਹਾਂ ਅਤੇ ਤੁਹਾਡੀ ਕੁੰਜੀ ਖੋਲ੍ਹ ਰਹੇ ਹਾਂ।';

  @override
  String get failureInvalidAssetTitle => 'ਇਹ ਕੰਮ ਨਹੀਂ ਕੀਤਾ';

  @override
  String get failureInvalidAssetDetail => 'ਆਈਟਮ ਮੰਗੇ ਅਨੁਸਾਰ ਸੇਵ ਨਹੀਂ ਹੋ ਸਕੀ।';

  @override
  String get failureCorruptFileTitle => 'ਫ਼ਾਈਲ ਪੜ੍ਹੀ ਨਹੀਂ ਜਾ ਸਕੀ';

  @override
  String get failureCorruptFileDetail =>
      'ਇਸ ਤਸਵੀਰ ਦਾ ਡਾਟਾ ਖਰਾਬ ਹੈ ਅਤੇ ਖੋਲ੍ਹਿਆ ਨਹੀਂ ਜਾ ਸਕਦਾ।';

  @override
  String get failureUnsupportedFormatTitle => 'ਅਸਮਰਥਿਤ ਤਸਵੀਰ';

  @override
  String get failureUnsupportedFormatDetail => 'JPEG, PNG ਜਾਂ WebP ਤਸਵੀਰ ਚੁਣੋ।';

  @override
  String get failureMissingVersionTitle => 'ਵਰਜ਼ਨ ਨਹੀਂ ਮਿਲਿਆ';

  @override
  String get failureMissingVersionDetail =>
      'ਉਹ ਵਰਜ਼ਨ ਹੁਣ ਇਸ ਵਾਲਟ ਵਿੱਚ ਨਹੀਂ ਹੈ।';

  @override
  String get failureBlobNotDownloadedTitle => 'ਹਾਲੇ ਡਾਊਨਲੋਡ ਹੋ ਰਿਹਾ ਹੈ';

  @override
  String get failureBlobNotDownloadedDetail =>
      'ਇਹ ਕਿਸੇ ਹੋਰ ਡਿਵਾਈਸ \'ਤੇ ਜੋੜਿਆ ਗਿਆ ਸੀ ਅਤੇ ਇਸਦੀ ਫ਼ਾਈਲ ਹਾਲੇ ਇੱਥੇ ਨਹੀਂ ਆਈ। ਸਿੰਕ ਕਰੋ, ਫਿਰ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get failureVersionNotRematerializableTitle =>
      'ਇਹ ਵਰਜ਼ਨ ਦੁਬਾਰਾ ਨਹੀਂ ਬਣ ਸਕਦਾ';

  @override
  String get failureVersionNotRematerializableDetail =>
      'ਇਸਦੇ ਸੰਪਾਦਨਾਂ ਵਿੱਚ ਇੱਕ ਅਜਿਹਾ ਕਦਮ ਸੀ ਜੋ ਦੁਬਾਰਾ ਨਹੀਂ ਚੱਲ ਸਕਦਾ, ਅਤੇ ਅਸਲ ਡਾਟਾ ਹੁਣ ਨਹੀਂ ਹੈ। ਬਾਕੀ ਵਰਜ਼ਨਾਂ \'ਤੇ ਕੋਈ ਅਸਰ ਨਹੀਂ।';

  @override
  String get failureEntryInvariantViolatedTitle => 'ਇੱਥੇ ਇਜਾਜ਼ਤ ਨਹੀਂ';

  @override
  String get failureEntryInvariantViolatedDetail =>
      'ਉਹ ਤਬਦੀਲੀ ਆਈਟਮ ਨੂੰ ਅਵੈਧ ਹਾਲਤ ਵਿੱਚ ਛੱਡ ਦਿੰਦੀ।';

  @override
  String get failureEncryptionFailedTitle => 'ਇਨਕ੍ਰਿਪਟ ਨਹੀਂ ਹੋ ਸਕਿਆ';

  @override
  String get failureEncryptionFailedDetail =>
      'ਕੁਝ ਸੇਵ ਨਹੀਂ ਹੋਇਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get failureIntegrityFailedTitle => 'ਇੰਟੈਗ੍ਰਿਟੀ ਜਾਂਚ ਅਸਫਲ';

  @override
  String get failureIntegrityFailedDetail =>
      'ਇਹ ਫ਼ਾਈਲ dokki ਤੋਂ ਬਾਹਰ ਬਦਲੀ ਗਈ ਸੀ ਅਤੇ ਦਿਖਾਈ ਨਹੀਂ ਜਾਵੇਗੀ।';

  @override
  String get failureDecryptionFailedTitle => 'ਡੀਕ੍ਰਿਪਟ ਨਹੀਂ ਹੋ ਸਕਿਆ';

  @override
  String get failureDecryptionFailedDetail =>
      'ਵਾਲਟ ਕੁੰਜੀ ਇਸ ਫ਼ਾਈਲ ਨੂੰ ਨਹੀਂ ਖੋਲ੍ਹ ਸਕੀ।';

  @override
  String get failureVaultLockedTitle => 'ਵਾਲਟ ਲੌਕ ਹੈ';

  @override
  String get failureVaultLockedDetail => 'ਜਾਰੀ ਰੱਖਣ ਲਈ ਅਨਲੌਕ ਕਰੋ।';

  @override
  String get failureKeystoreInvalidatedTitle => 'ਡਿਵਾਈਸ ਕੁੰਜੀ ਰੀਸੈੱਟ ਹੋ ਗਈ';

  @override
  String get failureKeystoreInvalidatedDetail =>
      'ਪਹੁੰਚ ਵਾਪਸ ਲੈਣ ਲਈ ਆਪਣਾ ਵਾਲਟ ਪਿੰਨ ਦਾਖਲ ਕਰੋ।';

  @override
  String get failureBiometricChangedTitle => 'ਬਾਇਓਮੈਟ੍ਰਿਕ ਬਦਲ ਗਿਆ';

  @override
  String get failureBiometricChangedDetail =>
      'ਇਸ ਫ਼ੋਨ ਦੀਆਂ ਸੁਰੱਖਿਆ ਸੈਟਿੰਗਾਂ ਬਦਲੀਆਂ, ਜਿਸ ਨਾਲ dokki ਦੀ ਕੁੰਜੀ ਹਟ ਗਈ। ਆਪਣਾ ਵਾਲਟ ਪਿੰਨ ਦਾਖਲ ਕਰੋ।';

  @override
  String get failureNoDeviceLockTitle => 'ਪਹਿਲਾਂ ਸਕ੍ਰੀਨ ਲੌਕ ਸੈੱਟ ਕਰੋ';

  @override
  String get failureNoDeviceLockDetail =>
      'ਕੁੰਜੀਆਂ ਦੀ ਸੁਰੱਖਿਆ ਲਈ dokki ਨੂੰ ਡਿਵਾਈਸ ਦਾ PIN, ਪੈਟਰਨ ਜਾਂ ਪਾਸਵਰਡ ਚਾਹੀਦਾ ਹੈ।';

  @override
  String get failureHardwareFailureTitle => 'ਸੁਰੱਖਿਅਤ ਹਾਰਡਵੇਅਰ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get failureHardwareFailureDetail =>
      'ਇਹ ਡਿਵਾਈਸ ਹੁਣੇ ਵਾਲਟ ਨਹੀਂ ਖੋਲ੍ਹ ਸਕਦੀ।';

  @override
  String get failureKeyRotationFailedTitle => 'ਕੁੰਜੀ ਬਦਲਣਾ ਪੂਰਾ ਨਹੀਂ ਹੋਇਆ';

  @override
  String get failureKeyRotationFailedDetail =>
      'ਤੁਹਾਡਾ ਡਾਟਾ ਹਾਲੇ ਵੀ ਪਿਛਲੀ ਕੁੰਜੀ ਨਾਲ ਪੜ੍ਹਿਆ ਜਾ ਸਕਦਾ ਹੈ।';

  @override
  String get failureKeyEpochUnknownTitle =>
      'ਕਿਸੇ ਹੋਰ ਡਿਵਾਈਸ \'ਤੇ ਕੁੰਜੀਆਂ ਬਦਲੀਆਂ ਗਈਆਂ';

  @override
  String get failureKeyEpochUnknownDetail =>
      'ਇਸ ਫ਼ੋਨ ਦੀਆਂ ਕੁੰਜੀਆਂ ਅੱਪਡੇਟ ਕਰਨ ਲਈ ਸੈਟਿੰਗਾਂ → ਸਿੰਕ ਵਿੱਚ ਆਪਣਾ ਵਾਲਟ ਪਿੰਨ ਦਾਖਲ ਕਰੋ।';

  @override
  String get failureInsufficientStorageTitle => 'ਕਾਫ਼ੀ ਥਾਂ ਨਹੀਂ';

  @override
  String get failureInsufficientStorageDetail =>
      'ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਥਾਂ ਖਾਲੀ ਕਰੋ, ਫਿਰ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get failureStorageIoTitle => 'ਸਟੋਰੇਜ ਗਲਤੀ';

  @override
  String get failureStorageIoDetail => 'ਫ਼ਾਈਲ ਲਿਖੀ ਜਾਂ ਪੜ੍ਹੀ ਨਹੀਂ ਜਾ ਸਕੀ।';

  @override
  String get failureDatabaseTitle => 'ਡਾਟਾਬੇਸ ਗਲਤੀ';

  @override
  String get failureDatabaseDetail => 'ਤਬਦੀਲੀ ਦਰਜ ਨਹੀਂ ਹੋਈ।';

  @override
  String get failureMigrationFailedTitle => 'ਅੱਪਗ੍ਰੇਡ ਅਸਫਲ';

  @override
  String get failureMigrationFailedDetail =>
      'ਵਾਲਟ ਡਾਟਾਬੇਸ ਅੱਪਗ੍ਰੇਡ ਨਹੀਂ ਹੋ ਸਕਿਆ। ਕੁਝ ਵੀ ਗੁਆਚਿਆ ਨਹੀਂ।';

  @override
  String get failureInvalidExportDimensionsTitle => 'ਅਵੈਧ ਐਕਸਪੋਰਟ ਆਕਾਰ';

  @override
  String get failureInvalidExportDimensionsDetail =>
      'ਚੌੜਾਈ, ਉਚਾਈ ਅਤੇ ਹਾਸ਼ੀਏ ਜਾਂਚੋ।';

  @override
  String get failureSizeUnattainableTitle =>
      'ਉਸ ਫ਼ਾਈਲ ਆਕਾਰ ਤੱਕ ਨਹੀਂ ਪਹੁੰਚਿਆ ਜਾ ਸਕਦਾ';

  @override
  String get failureSizeUnattainableDetail =>
      'ਸਭ ਤੋਂ ਘੱਟ ਕੁਆਲਿਟੀ \'ਤੇ ਵੀ ਨਤੀਜਾ ਸੀਮਾ ਤੋਂ ਵੱਡਾ ਹੈ। ਛੋਟਾ ਕਰਨ ਦੀ ਇਜਾਜ਼ਤ ਦਿਓ ਜਾਂ ਸੀਮਾ ਵਧਾਓ।';

  @override
  String get failurePdfGenerationFailedTitle => 'PDF ਅਸਫਲ';

  @override
  String get failurePdfGenerationFailedDetail => 'ਇੱਕ ਪੰਨਾ ਬਣਾਇਆ ਨਹੀਂ ਜਾ ਸਕਿਆ।';

  @override
  String get failureImageProcessingFailedTitle => 'ਸੰਪਾਦਨ ਅਸਫਲ';

  @override
  String get failureImageProcessingFailedDetail =>
      'ਤਸਵੀਰ \'ਤੇ ਤਬਦੀਲੀ ਲਾਗੂ ਨਹੀਂ ਹੋ ਸਕੀ। ਕੁਝ ਨਹੀਂ ਬਦਲਿਆ।';

  @override
  String get failureSyncAuthRequiredTitle => 'ਦੁਬਾਰਾ ਸਾਈਨ ਇਨ ਕਰੋ';

  @override
  String get failureSyncAuthRequiredDetail =>
      'Google Drive ਪਹੁੰਚ ਦੀ ਮਿਆਦ ਖ਼ਤਮ ਹੋ ਗਈ।';

  @override
  String get failureSwitchFilesTitle => 'ਕੁਝ ਫ਼ਾਈਲਾਂ ਸਿਰਫ਼ Drive ਵਿੱਚ ਹਨ';

  @override
  String get failureSwitchFilesDetail =>
      'ਹੁਣੇ ਸਿੰਕ ਕਰੋ ਦਬਾਓ ਅਤੇ ਉਨ੍ਹਾਂ ਨੂੰ ਇਸ ਫ਼ੋਨ \'ਤੇ ਡਾਊਨਲੋਡ ਹੋਣ ਦਿਓ, ਫਿਰ ਖਾਤਾ ਬਦਲੋ।';

  @override
  String get failureSwitchOtherVaultTitle => 'ਉਸ ਖਾਤੇ ਵਿੱਚ ਕੋਈ ਹੋਰ ਵਾਲਟ ਹੈ';

  @override
  String get failureSwitchOtherVaultDetail =>
      'ਉਹ ਪਹਿਲਾਂ ਹੀ ਕਿਸੇ ਹੋਰ dokki ਵਾਲਟ ਦਾ ਬੈਕਅੱਪ ਰੱਖਦਾ ਹੈ। ਦੋਵੇਂ ਰਲ ਨਾ ਜਾਣ, ਇਸ ਲਈ ਕੋਈ ਹੋਰ ਖਾਤਾ ਚੁਣੋ।';

  @override
  String get failureSyncTransportTitle => 'ਨੈੱਟਵਰਕ ਸਮੱਸਿਆ';

  @override
  String get failureSyncTransportDetail =>
      'ਜਦੋਂ ਤੁਸੀਂ ਦੁਬਾਰਾ ਔਨਲਾਈਨ ਹੋਵੋਗੇ ਤਾਂ ਸਿੰਕ ਜਾਰੀ ਰਹੇਗਾ।';

  @override
  String get failureCloudRateLimitedTitle => 'ਹੌਲੀ ਕਰ ਰਹੇ ਹਾਂ';

  @override
  String get failureCloudRateLimitedDetail =>
      'Google Drive ਨੇ ਉਡੀਕ ਕਰਨ ਲਈ ਕਿਹਾ। ਸਿੰਕ ਆਪਣੇ ਆਪ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੇਗਾ।';

  @override
  String get failureCloudQuotaExceededTitle => 'Drive ਭਰ ਗਈ ਹੈ';

  @override
  String get failureCloudQuotaExceededDetail =>
      'Google Drive \'ਤੇ ਥਾਂ ਖਾਲੀ ਹੋਣ ਤੱਕ ਅੱਪਲੋਡ ਰੋਕੇ ਗਏ ਹਨ।';

  @override
  String get failureRemoteObjectMissingTitle => 'Drive \'ਤੇ ਨਹੀਂ';

  @override
  String get failureRemoteObjectMissingDetail =>
      'ਸਿੰਕ ਕੀਤੀ ਇੱਕ ਫ਼ਾਈਲ Drive ਤੋਂ ਮਿਟਾ ਦਿੱਤੀ ਗਈ। ਇਹ ਦੁਬਾਰਾ ਅੱਪਲੋਡ ਹੋਵੇਗੀ।';

  @override
  String get failureRemoteObjectTamperedTitle => 'Drive ਫ਼ਾਈਲ ਰੱਦ ਕੀਤੀ';

  @override
  String get failureRemoteObjectTamperedDetail =>
      'ਸਿੰਕ ਕੀਤੀ ਇੱਕ ਫ਼ਾਈਲ ਇੰਟੈਗ੍ਰਿਟੀ ਜਾਂਚ ਵਿੱਚ ਅਸਫਲ ਰਹੀ ਅਤੇ ਉਸਨੂੰ ਵੱਖ ਰੱਖਿਆ ਗਿਆ।';

  @override
  String get failureVersionConflictTitle => 'ਦੋ ਡਿਵਾਈਸਾਂ \'ਤੇ ਸੰਪਾਦਿਤ';

  @override
  String get failureVersionConflictDetail =>
      'ਦੋਵੇਂ ਵਰਜ਼ਨ ਰੱਖੇ ਗਏ ਹਨ। ਚੁਣੋ ਕਿਹੜਾ ਦਿਖਾਉਣਾ ਹੈ।';

  @override
  String get failureSyncRequiresUpgradeTitle => 'dokki ਅੱਪਡੇਟ ਕਰੋ';

  @override
  String get failureSyncRequiresUpgradeDetail =>
      'ਕਿਸੇ ਹੋਰ ਡਿਵਾਈਸ ਨੇ ਅਜਿਹਾ ਡਾਟਾ ਲਿਖਿਆ ਹੈ ਜੋ ਇਹ ਵਰਜ਼ਨ ਹਾਲੇ ਨਹੀਂ ਪੜ੍ਹ ਸਕਦਾ।';

  @override
  String get failureCancelledTitle => 'ਰੱਦ ਕੀਤਾ';

  @override
  String get failureCancelledDetail => 'ਕੁਝ ਨਹੀਂ ਬਦਲਿਆ।';

  @override
  String get failureInterruptedTitle => 'ਵਿੱਚ ਹੀ ਰੁਕ ਗਿਆ';

  @override
  String get failureInterruptedDetail => 'ਇਹ ਆਪਣੇ ਆਪ ਦੁਬਾਰਾ ਸ਼ੁਰੂ ਹੋਵੇਗਾ।';

  @override
  String get failureUnknownTitle => 'ਕੁਝ ਗਲਤ ਹੋ ਗਿਆ';

  @override
  String get failureUnknownDetail => 'ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get failureWrongPassphraseTitle => 'ਗਲਤ ਪਿੰਨ';

  @override
  String get failureActionChooseAnother => 'ਕੋਈ ਹੋਰ ਚੁਣੋ';

  @override
  String get failureActionRetry => 'ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ';

  @override
  String get failureActionUnlock => 'ਅਨਲੌਕ';

  @override
  String get failureActionRecover => 'ਰਿਕਵਰ ਕਰੋ';

  @override
  String get failureActionOpenSettings => 'ਸੈਟਿੰਗਾਂ ਖੋਲ੍ਹੋ';

  @override
  String get failureActionFreeUpSpace => 'ਥਾਂ ਖਾਲੀ ਕਰੋ';

  @override
  String get failureActionSignIn => 'ਸਾਈਨ ਇਨ';

  @override
  String get failureActionReview => 'ਦੇਖੋ';

  @override
  String entryTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ਫ਼ੋਟੋ',
      'id': 'ਪਛਾਣ ਪੱਤਰ',
      'signature': 'ਦਸਤਖ਼ਤ',
      'thumbprint': 'ਅੰਗੂਠੇ ਦਾ ਨਿਸ਼ਾਨ',
      'document': 'ਦਸਤਾਵੇਜ਼',
      'other': 'ਆਈਟਮ',
    });
    return '$_temp0';
  }

  @override
  String entryTypePlural(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ਫ਼ੋਟੋਆਂ',
      'id': 'ਪਛਾਣ ਪੱਤਰ',
      'signature': 'ਦਸਤਖ਼ਤ',
      'thumbprint': 'ਅੰਗੂਠੇ ਦੇ ਨਿਸ਼ਾਨ',
      'document': 'ਦਸਤਾਵੇਜ਼',
      'other': 'ਆਈਟਮਾਂ',
    });
    return '$_temp0';
  }

  @override
  String entryTypeHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ਪਾਸਪੋਰਟ ਫ਼ੋਟੋ, ਹੈੱਡਸ਼ੌਟ, ਕੋਈ ਵੀ ਇੱਕ ਤਸਵੀਰ।',
      'id': 'ਕਾਰਡ ਦਾ ਅਗਲਾ ਅਤੇ ਪਿਛਲਾ ਪਾਸਾ, ਇਕੱਠੇ ਸੰਪਾਦਿਤ ਹੁੰਦੇ ਹਨ।',
      'signature': 'ਚਿੱਟੇ \'ਤੇ ਤੁਹਾਡੇ ਦਸਤਖ਼ਤ, ਫ਼ਾਰਮਾਂ \'ਤੇ ਲਾਉਣ ਲਈ ਤਿਆਰ।',
      'thumbprint':
          'ਅੰਗੂਠੇ \'ਤੇ ਸਿਆਹੀ ਲਾ ਕੇ ਸਾਦੇ ਚਿੱਟੇ ਕਾਗਜ਼ \'ਤੇ ਦਬਾਓ, ਫਿਰ ਚੰਗੀ ਰੌਸ਼ਨੀ ਵਿੱਚ ਸਿੱਧਾ ਉੱਪਰੋਂ ਫ਼ੋਟੋ ਲਓ। ਸੰਪਾਦਨ → ਫਿਲਟਰ → ਸ਼ਾਰਪਨ ਨਿਸ਼ਾਨ ਨੂੰ ਸਾਫ਼ ਕਰ ਦਿੰਦਾ ਹੈ।',
      'document':
          'ਕਈ ਪੰਨੇ: ਪੰਨੇ ਜੋੜੋ, ਤਰਤੀਬ ਬਦਲੋ, ਫਿਰ ਇੱਕ PDF ਵਜੋਂ ਐਕਸਪੋਰਟ ਕਰੋ।',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String entryUntitled(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ਬਿਨਾਂ ਨਾਮ ਦੀ ਫ਼ੋਟੋ',
      'id': 'ਬਿਨਾਂ ਨਾਮ ਦਾ ਪਛਾਣ ਪੱਤਰ',
      'signature': 'ਬਿਨਾਂ ਨਾਮ ਦੇ ਦਸਤਖ਼ਤ',
      'thumbprint': 'ਬਿਨਾਂ ਨਾਮ ਦਾ ਅੰਗੂਠੇ ਦਾ ਨਿਸ਼ਾਨ',
      'document': 'ਬਿਨਾਂ ਨਾਮ ਦਾ ਦਸਤਾਵੇਜ਼',
      'other': 'ਬਿਨਾਂ ਨਾਮ',
    });
    return '$_temp0';
  }

  @override
  String entryPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਪੰਨੇ',
      one: '1 ਪੰਨਾ',
    );
    return '$_temp0';
  }

  @override
  String entrySideCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਪਾਸੇ',
      one: '1 ਪਾਸਾ',
    );
    return '$_temp0';
  }

  @override
  String get homeLockNow => 'ਹੁਣੇ ਲੌਕ ਕਰੋ';

  @override
  String get homeSettings => 'ਸੈਟਿੰਗਾਂ';

  @override
  String get homeEmptyTitle => 'ਤੁਹਾਡਾ ਵਾਲਟ ਖਾਲੀ ਹੈ';

  @override
  String get homeEmptyMessage =>
      'ਫ਼ੋਟੋ, ਪਛਾਣ ਪੱਤਰ ਜਾਂ ਦਸਤਾਵੇਜ਼ ਜੋੜਨ ਲਈ + ਦਬਾਓ। ਆਉਂਦੇ ਹੀ ਸਭ ਕੁਝ ਇਨਕ੍ਰਿਪਟ ਹੋ ਜਾਂਦਾ ਹੈ।';

  @override
  String homeEmptyFiltered(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ਹਾਲੇ ਕੋਈ ਫ਼ੋਟੋ ਨਹੀਂ',
      'id': 'ਹਾਲੇ ਕੋਈ ਪਛਾਣ ਪੱਤਰ ਨਹੀਂ',
      'signature': 'ਹਾਲੇ ਕੋਈ ਦਸਤਖ਼ਤ ਨਹੀਂ',
      'thumbprint': 'ਹਾਲੇ ਕੋਈ ਅੰਗੂਠੇ ਦਾ ਨਿਸ਼ਾਨ ਨਹੀਂ',
      'document': 'ਹਾਲੇ ਕੋਈ ਦਸਤਾਵੇਜ਼ ਨਹੀਂ',
      'other': 'ਹਾਲੇ ਕੁਝ ਨਹੀਂ',
    });
    return '$_temp0';
  }

  @override
  String get homeAdd => 'ਜੋੜੋ';

  @override
  String get homeNoMatches => 'ਕੋਈ ਮੇਲ ਨਹੀਂ';

  @override
  String get homeNoMatchesMessage => 'ਕੁਝ ਹੋਰ ਖੋਜ ਕੇ ਦੇਖੋ।';

  @override
  String get homeSearchHint => 'ਸਿਰਲੇਖ ਅਤੇ ਲੋਕ ਖੋਜੋ';

  @override
  String get homeFilterAll => 'ਸਭ';

  @override
  String get commonClear => 'ਸਾਫ਼ ਕਰੋ';

  @override
  String get commonRetry => 'ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ';

  @override
  String get sourceCamera => 'ਕੈਮਰਾ';

  @override
  String get sourceGallery => 'ਗੈਲਰੀ';

  @override
  String get unlockTitle => 'dokki ਲੌਕ ਹੈ';

  @override
  String get unlockButton => 'ਅਨਲੌਕ ਕਰੋ';

  @override
  String get unlockPromptTitle => 'dokki ਅਨਲੌਕ ਕਰੋ';

  @override
  String get unlockPromptSubtitle =>
      'ਆਪਣਾ ਫਿੰਗਰਪ੍ਰਿੰਟ, ਚਿਹਰਾ ਜਾਂ ਸਕ੍ਰੀਨ ਲੌਕ ਵਰਤੋ';

  @override
  String get unlockKeyInvalidated =>
      'ਇਸ ਫ਼ੋਨ ਦਾ ਸਕ੍ਰੀਨ ਲੌਕ ਬਦਲ ਗਿਆ, ਇਸ ਲਈ dokki ਦੀ ਕੁੰਜੀ ਹਟਾ ਦਿੱਤੀ ਗਈ। ਦੁਬਾਰਾ ਸੈੱਟ ਕਰਨ ਲਈ ਆਪਣਾ ਵਾਲਟ ਪਿੰਨ ਦਾਖਲ ਕਰੋ।';

  @override
  String get unlockReasonUser =>
      'ਜਦੋਂ ਤੱਕ ਤੁਸੀਂ ਫਿੰਗਰਪ੍ਰਿੰਟ, ਚਿਹਰੇ ਜਾਂ ਸਕ੍ਰੀਨ ਲੌਕ ਨਾਲ ਅਨਲੌਕ ਨਹੀਂ ਕਰਦੇ, ਤੁਹਾਡੇ ਦਸਤਾਵੇਜ਼ ਸੀਲ ਰਹਿੰਦੇ ਹਨ।';

  @override
  String get unlockReasonPlatform => 'ਫ਼ੋਨ ਲੌਕ ਹੋਣ \'ਤੇ ਲੌਕ ਹੋ ਗਿਆ।';

  @override
  String get openingVault => 'ਤੁਹਾਡਾ ਵਾਲਟ ਖੁੱਲ੍ਹ ਰਿਹਾ ਹੈ…';

  @override
  String get openingTryAgain => 'ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ';

  @override
  String get openingLock => 'ਲੌਕ';

  @override
  String get timeJustNow => 'ਹੁਣੇ ਹੀ';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਮਿੰਟ ਪਹਿਲਾਂ',
      one: '1 ਮਿੰਟ ਪਹਿਲਾਂ',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਘੰਟੇ ਪਹਿਲਾਂ',
      one: '1 ਘੰਟਾ ਪਹਿਲਾਂ',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'ਕੱਲ੍ਹ';

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਦਿਨ ਪਹਿਲਾਂ',
      one: '1 ਦਿਨ ਪਹਿਲਾਂ',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'ਰੱਦ ਕਰੋ';

  @override
  String get commonDelete => 'ਮਿਟਾਓ';

  @override
  String get commonShare => 'ਸਾਂਝਾ ਕਰੋ';

  @override
  String get commonSaveToDownloads => 'ਡਾਊਨਲੋਡਸ ਵਿੱਚ ਸੇਵ ਕਰੋ';

  @override
  String get detailRemove => 'ਹਟਾਓ';

  @override
  String get detailDeletedTitle => 'ਇਹ ਆਈਟਮ ਮਿਟਾ ਦਿੱਤੀ ਗਈ';

  @override
  String get detailDeletedMessage => 'ਇਹ ਹੁਣ ਵਾਲਟ ਵਿੱਚ ਨਹੀਂ ਹੈ।';

  @override
  String get detailEditDetails => 'ਵੇਰਵੇ ਸੰਪਾਦਿਤ ਕਰੋ';

  @override
  String get detailActionEdit => 'ਸੰਪਾਦਿਤ';

  @override
  String get detailActionHistory => 'ਇਤਿਹਾਸ';

  @override
  String get detailSectionDetails => 'ਵੇਰਵੇ';

  @override
  String get detailSectionPages => 'ਪੰਨੇ';

  @override
  String get detailSectionRecentExports => 'ਹਾਲੀਆ ਐਕਸਪੋਰਟ';

  @override
  String get slotFront => 'ਅਗਲਾ ਪਾਸਾ';

  @override
  String get slotBack => 'ਪਿਛਲਾ ਪਾਸਾ';

  @override
  String slotPageOf(int page, int total) {
    return 'ਪੰਨਾ $page / $total';
  }

  @override
  String exportStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'CANCELLED': 'ਰੱਦ',
      'FAILED': 'ਅਸਫਲ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportAgain => 'ਦੁਬਾਰਾ ਐਕਸਪੋਰਟ ਕਰੋ';

  @override
  String get exportKeptUntilToday => 'ਅੱਜ ਤੱਕ ਰੱਖਿਆ';

  @override
  String get exportKeptUntilTomorrow => 'ਕੱਲ੍ਹ ਤੱਕ ਰੱਖਿਆ';

  @override
  String exportKeptForDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਹੋਰ $count ਦਿਨ ਰੱਖਿਆ ਜਾਵੇਗਾ',
    );
    return '$_temp0';
  }

  @override
  String exportPaperName(String paper) {
    String _temp0 = intl.Intl.selectLogic(paper, {
      'A5': 'A5',
      'LETTER': 'Letter',
      'LEGAL': 'Legal',
      'CUSTOM': 'ਕਸਟਮ ਆਕਾਰ',
      'other': 'A4',
    });
    return '$_temp0';
  }

  @override
  String exportPurposePdf(String layout, String paper) {
    String _temp0 = intl.Intl.selectLogic(layout, {
      'sideBySide': '$paper PDF, ਨਾਲ-ਨਾਲ',
      'vertical': '$paper PDF, ਉੱਪਰ-ਹੇਠਾਂ',
      'grid': '$paper PDF, ਇੱਕ ਪੰਨੇ \'ਤੇ 4',
      'flow': '$paper PDF, ਕਾਰਡ ਆਕਾਰ ਵਿੱਚ',
      'tile': '$paper PDF, ਪ੍ਰਿੰਟ ਸ਼ੀਟ',
      'other': '$paper PDF',
    });
    return '$_temp0';
  }

  @override
  String get exportPurposeLossless => 'ਲੌਸਲੈੱਸ PNG';

  @override
  String exportPurposeEmail(String size) {
    return 'ਈਮੇਲ ਲਈ ਢੁਕਵਾਂ (≈$size)';
  }

  @override
  String get presetFullQuality => 'ਪੂਰੀ ਕੁਆਲਿਟੀ';

  @override
  String get warnTargetSizeMissed =>
      'ਮੰਗੇ ਆਕਾਰ ਦੇ 10% ਅੰਦਰ ਨਹੀਂ ਲਿਆਂਦਾ ਜਾ ਸਕਿਆ; ਇਹ ਸਭ ਤੋਂ ਨੇੜੇ ਹੈ।';

  @override
  String get warnQualityFloorReached =>
      'ਇੱਥੇ ਪਹੁੰਚਣ ਲਈ ਘੱਟੋ-ਘੱਟ ਕੁਆਲਿਟੀ ਤੱਕ ਕੰਪ੍ਰੈੱਸ ਕੀਤਾ।';

  @override
  String get warnUpscaledBeyondSource => 'ਅਸਲ ਤੋਂ ਵੱਡਾ — ਵੱਡਾ ਕੀਤਾ ਗਿਆ।';

  @override
  String get warnSourceEvicted =>
      'ਇਹ ਵਰਜ਼ਨ ਪਹਿਲਾਂ ਇਸਦੇ ਸੰਪਾਦਨ ਇਤਿਹਾਸ ਤੋਂ ਦੁਬਾਰਾ ਬਣਾਇਆ ਗਿਆ।';

  @override
  String get warnAspectRatioAdjusted => 'ਫਿੱਟ ਕਰਨ ਲਈ ਅਨੁਪਾਤ ਬਦਲਿਆ।';

  @override
  String get warnSourceChanged =>
      'ਸਹੀ ਵਰਜ਼ਨ ਉਪਲਬਧ ਨਹੀਂ ਸੀ; ਇਸਦੀ ਥਾਂ ਮੌਜੂਦਾ ਵਰਤਿਆ ਗਿਆ।';

  @override
  String get warnSuboptimalDpi => 'ਉਸ ਆਕਾਰ ਲਈ ਪ੍ਰਿੰਟ ਰੈਜ਼ੋਲਿਊਸ਼ਨ ਤੋਂ ਘੱਟ।';

  @override
  String get warnDimensionsReducedForSize =>
      'ਤੁਹਾਡੇ ਤੈਅ ਕੀਤੇ ਆਕਾਰ ਵਿੱਚ ਫਿੱਟ ਕਰਨ ਲਈ ਛੋਟਾ ਕੀਤਾ — ਉਹੀ ਸ਼ਕਲ, ਘੱਟ ਪਿਕਸਲ।';

  @override
  String get warnBelowMinimumSize =>
      'ਤੁਹਾਡੇ ਤੈਅ ਕੀਤੇ ਘੱਟੋ-ਘੱਟ ਆਕਾਰ ਤੱਕ ਨਹੀਂ ਪਹੁੰਚ ਸਕਿਆ; ਅਸਲ ਤੋਂ ਇਸ ਤੋਂ ਵੱਡਾ ਨਹੀਂ ਬਣਦਾ।';

  @override
  String get commonSave => 'ਸੇਵ ਕਰੋ';

  @override
  String get commonClose => 'ਬੰਦ ਕਰੋ';

  @override
  String get commonReset => 'ਰੀਸੈੱਟ';

  @override
  String get editTitle => 'ਸੰਪਾਦਿਤ ਕਰੋ';

  @override
  String get editUndo => 'ਅਣਕੀਤਾ ਕਰੋ';

  @override
  String get editPreviewUnavailable => 'ਪੂਰਵਦਰਸ਼ਨ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get editHintIdle =>
      'ਸੰਪਾਦਨ ਪਹਿਲਾਂ ਇੱਥੇ ਦਿਸਦੇ ਹਨ। ਸੇਵ ਕਰਨ ਤੱਕ ਕੁਝ ਨਹੀਂ ਬਦਲਦਾ।';

  @override
  String editHintPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ਸੰਪਾਦਨ ਬਾਕੀ ਹਨ। ਸੇਵ ਕਰਨ ਨਾਲ ਨਵਾਂ ਵਰਜ਼ਨ ਬਣੇਗਾ; ਮੌਜੂਦਾ ਇਤਿਹਾਸ ਵਿੱਚ ਰਹੇਗਾ।',
      one:
          '1 ਸੰਪਾਦਨ ਬਾਕੀ ਹੈ। ਸੇਵ ਕਰਨ ਨਾਲ ਨਵਾਂ ਵਰਜ਼ਨ ਬਣੇਗਾ; ਮੌਜੂਦਾ ਇਤਿਹਾਸ ਵਿੱਚ ਰਹੇਗਾ।',
    );
    return '$_temp0';
  }

  @override
  String get editToolStraighten => 'ਸਿੱਧਾ ਕਰੋ';

  @override
  String get editToolCrop => 'ਕ੍ਰੌਪ';

  @override
  String get editToolRotate => 'ਘੁਮਾਓ';

  @override
  String get editToolFilter => 'ਫਿਲਟਰ';

  @override
  String get editToolBackdrop => 'ਪਿਛੋਕੜ';

  @override
  String adjustTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'brightness': 'ਚਮਕ',
      'contrast': 'ਕੰਟ੍ਰਾਸਟ',
      'exposure': 'ਐਕਸਪੋਜ਼ਰ',
      'highlights': 'ਹਾਈਲਾਈਟਸ',
      'shadows': 'ਪਰਛਾਵੇਂ',
      'color': 'ਰੰਗ',
      'warmth': 'ਨਿੱਘ',
      'sharpness': 'ਤਿੱਖਾਪਨ',
      'other': 'ਐਡਜਸਟ',
    });
    return '$_temp0';
  }

  @override
  String get editFilterSubtitle => 'ਲਗਾਉਣ ਲਈ ਕਿਸੇ ਲੁੱਕ \'ਤੇ ਟੈਪ ਕਰੋ।';

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'ਮੈਜਿਕ ਕਲਰ',
      'lighten': 'ਚਮਕਾਓ',
      'grayscale': 'ਗ੍ਰੇਸਕੇਲ',
      'blackAndWhite': 'ਕਾਲਾ ਅਤੇ ਚਿੱਟਾ',
      'sharpen': 'ਸ਼ਾਰਪਨ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editBackdropSubtitle =>
      'ਵਿਅਕਤੀ ਨੂੰ ਪਛਾਣਦਾ ਹੈ, ਉਹਨਾਂ ਦੇ ਪਿੱਛੇ ਸਭ ਕੁਝ ਹਟਾਉਂਦਾ ਹੈ, ਅਤੇ ਉਸ ਥਾਂ ਤੁਹਾਡਾ ਚੁਣਿਆ ਰੰਗ ਭਰਦਾ ਹੈ — ਭੀੜ ਵਾਲਾ ਕਮਰਾ ਵੀ ਹਟ ਜਾਂਦਾ ਹੈ। ਇਹ ਫ਼ੋਨ \'ਤੇ ਹੀ ਚੱਲਦਾ ਹੈ; ਫ਼ੋਟੋ ਕਿਤੇ ਵੀ ਅੱਪਲੋਡ ਨਹੀਂ ਹੁੰਦੀ।';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'ਹਲਕਾ ਨੀਲਾ',
      'white': 'ਚਿੱਟਾ',
      'offWhite': 'ਮੱਧਮ ਚਿੱਟਾ',
      'grey': 'ਸਲੇਟੀ',
      'red': 'ਲਾਲ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editReplaceBackground => 'ਪਿਛੋਕੜ ਬਦਲੋ';

  @override
  String get editChipRotated => 'ਘੁਮਾਇਆ';

  @override
  String get editChipCropped => 'ਕ੍ਰੌਪ ਕੀਤਾ';

  @override
  String get editChipStraightened => 'ਸਿੱਧਾ ਕੀਤਾ';

  @override
  String editChipBackdrop(String color) {
    return 'ਪਿਛੋਕੜ: $color';
  }

  @override
  String editChipAllPages(String name) {
    return '$name · ਸਾਰੇ ਪੰਨੇ';
  }

  @override
  String editChipBothSides(String name) {
    return '$name · ਦੋਵੇਂ ਪਾਸੇ';
  }

  @override
  String get editSaving => 'ਸੇਵ ਕਰ ਰਹੇ ਹਾਂ…';

  @override
  String editSavingOf(int done, int total) {
    return '$total ਵਿੱਚੋਂ $done ਸੇਵ ਕਰ ਰਹੇ ਹਾਂ…';
  }

  @override
  String get editApplyAllPagesTitle => 'ਇਹ ਫਿਲਟਰ ਹਰ ਪੰਨੇ \'ਤੇ ਲਗਾਉਣਾ ਹੈ?';

  @override
  String editApplyAllPagesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ਸੇਵ ਕਰਨ \'ਤੇ ਇਹ ਸਾਰੇ $count ਪੰਨਿਆਂ \'ਤੇ ਲੱਗ ਜਾਵੇਗਾ। ਕ੍ਰੌਪ, ਘੁਮਾਉਣਾ ਅਤੇ ਸਲਾਈਡਰ ਦੇ ਬਦਲਾਅ ਸਿਰਫ਼ ਇਸ ਪੰਨੇ \'ਤੇ ਰਹਿਣਗੇ।',
    );
    return '$_temp0';
  }

  @override
  String get editApplyBothSidesTitle => 'ਇਹ ਫਿਲਟਰ ਦੋਵੇਂ ਪਾਸੇ ਲਗਾਉਣਾ ਹੈ?';

  @override
  String get editApplyBothSidesBody =>
      'ਸੇਵ ਕਰਨ \'ਤੇ ਇਹ ਦੂਜੇ ਪਾਸੇ ਵੀ ਲੱਗ ਜਾਵੇਗਾ। ਕ੍ਰੌਪ, ਘੁਮਾਉਣਾ ਅਤੇ ਸਲਾਈਡਰ ਦੇ ਬਦਲਾਅ ਸਿਰਫ਼ ਇਸ ਪਾਸੇ ਰਹਿਣਗੇ।';

  @override
  String get editThisPageOnly => 'ਸਿਰਫ਼ ਇਹ ਪੰਨਾ';

  @override
  String get editThisSideOnly => 'ਸਿਰਫ਼ ਇਹ ਪਾਸਾ';

  @override
  String editAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਸਾਰੇ $count ਪੰਨੇ',
    );
    return '$_temp0';
  }

  @override
  String get editBothSides => 'ਦੋਵੇਂ ਪਾਸੇ';

  @override
  String get editDiscardTitle => 'ਸੰਪਾਦਨ ਛੱਡਣੇ ਹਨ?';

  @override
  String get editDiscardBody => 'ਹੁਣ ਤੱਕ ਕੁਝ ਸੇਵ ਨਹੀਂ ਹੋਇਆ।';

  @override
  String get editKeepEditing => 'ਸੰਪਾਦਨ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get editDiscard => 'ਛੱਡੋ';

  @override
  String get cropFree => 'ਮੁਕਤ';

  @override
  String get cropHint => 'ਕੋਨੇ ਖਿੱਚੋ, ਜਾਂ ਸ਼ਕਲ ਲੌਕ ਕਰਨ ਲਈ ਕੋਈ ਸ਼ਕਲ ਚੁਣੋ।';

  @override
  String get cropSquare => 'ਵਰਗ';

  @override
  String get cropA4Page => 'A4 ਪੰਨਾ';

  @override
  String printSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passport': 'ਪਾਸਪੋਰਟ 35 × 45',
      'stamp': 'ਸਟੈਂਪ 20 × 25',
      'visa': 'ਵੀਜ਼ਾ 2 × 2 in',
      'square': 'ਵਰਗ 1:1',
      'postcard': 'ਪੋਸਟਕਾਰਡ 4 × 6 in',
      'formBox': 'ਫ਼ਾਰਮ ਬਾਕਸ 35 × 15',
      'wide': 'ਚੌੜਾ 50 × 20',
      'cheque': 'ਚੈੱਕ 60 × 15',
      'impression': 'ਨਿਸ਼ਾਨ 25 × 25',
      'small': 'ਛੋਟਾ 20 × 20',
      'box': 'ਬਾਕਸ 35 × 35',
      'card': 'ਕਾਰਡ 85.6 × 54',
      'halfCard': 'ਅੱਧਾ ਕਾਰਡ 43 × 54',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get cornerTitle => 'ਕੋਨੇ ਠੀਕ ਕਰੋ';

  @override
  String get cornerAuto => 'ਆਟੋ';

  @override
  String get cornerNotConvex =>
      'ਕੋਨੇ ਇੱਕ-ਦੂਜੇ ਨੂੰ ਪਾਰ ਨਹੀਂ ਕਰਨੇ ਚਾਹੀਦੇ: ਸ਼ਕਲ ਉੱਭਰੀ (convex) ਰੱਖੋ।';

  @override
  String get cornerNothingFound =>
      'ਕਿਨਾਰੇ ਆਪਣੇ ਆਪ ਨਹੀਂ ਮਿਲੇ — ਕੋਨਿਆਂ ਨੂੰ ਦਸਤਾਵੇਜ਼ ਉੱਤੇ ਖਿੱਚੋ।';

  @override
  String get cornerDrag => 'ਕੋਨਿਆਂ ਨੂੰ ਦਸਤਾਵੇਜ਼ ਦੇ ਕਿਨਾਰਿਆਂ ਤੱਕ ਖਿੱਚੋ।';

  @override
  String get historyExplain =>
      'ਅਸਲ ਹਮੇਸ਼ਾ ਲਈ ਰੱਖਿਆ ਜਾਂਦਾ ਹੈ। ਹਾਲੀਆ ਸੰਪਾਦਨ ਆਪਣੇ ਪਿਕਸਲ ਰੱਖਦੇ ਹਨ; ਪੁਰਾਣੇ ਆਪਣੀ ਵਿਧੀ ਰੱਖਦੇ ਹਨ ਅਤੇ ਲੋੜ ਪੈਣ \'ਤੇ ਦੁਬਾਰਾ ਬਣਦੇ ਹਨ।';

  @override
  String get historyOriginal => 'ਅਸਲ';

  @override
  String get historyDownloading => 'Drive ਤੋਂ ਡਾਊਨਲੋਡ ਹੋ ਰਿਹਾ ਹੈ';

  @override
  String get historyRebuilds => 'ਲੋੜ ਪੈਣ \'ਤੇ ਦੁਬਾਰਾ ਬਣਦਾ ਹੈ';

  @override
  String get historyUnavailable => 'ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get historyCurrent => 'ਮੌਜੂਦਾ';

  @override
  String opName(String op) {
    String _temp0 = intl.Intl.selectLogic(op, {
      'crop': 'ਕ੍ਰੌਪ',
      'perspective': 'ਸਿੱਧਾ ਕਰਨਾ',
      'rotate': 'ਘੁਮਾਉਣਾ',
      'brightness': 'ਚਮਕ',
      'contrast': 'ਕੰਟ੍ਰਾਸਟ',
      'exposure': 'ਐਕਸਪੋਜ਼ਰ',
      'sharpen': 'ਤਿੱਖਾਪਨ',
      'denoise': 'ਸ਼ੋਰ ਘਟਾਉਣਾ',
      'resize': 'ਆਕਾਰ ਬਦਲਣਾ',
      'filter': 'ਫਿਲਟਰ',
      'background': 'ਪਿਛੋਕੜ',
      'adjust': 'ਐਡਜਸਟਮੈਂਟ',
      'other': 'ਸੰਪਾਦਨ',
    });
    return '$_temp0';
  }

  @override
  String get detailsFieldTitle => 'ਸਿਰਲੇਖ';

  @override
  String get detailsFieldNote => 'ਨੋਟ';

  @override
  String get detailsFieldTags => 'ਟੈਗ';

  @override
  String get detailsTagsHelper => 'ਕਾਮਿਆਂ ਨਾਲ ਵੱਖ ਕਰੋ';

  @override
  String get commonDone => 'ਹੋ ਗਿਆ';

  @override
  String get downloadsUnavailable => 'ਇਸ ਡਿਵਾਈਸ ਵਿੱਚ ਡਾਊਨਲੋਡਸ ਫੋਲਡਰ ਨਹੀਂ ਹੈ।';

  @override
  String downloadsSaved(String name) {
    return 'ਡਾਊਨਲੋਡਸ ਵਿੱਚ ਸੇਵ ਹੋਇਆ: $name';
  }

  @override
  String downloadsSavedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਫ਼ਾਈਲਾਂ ਡਾਊਨਲੋਡਸ ਵਿੱਚ ਸੇਵ ਹੋਈਆਂ',
    );
    return '$_temp0';
  }

  @override
  String dimensionMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'source': 'ਅਸਲ ਆਕਾਰ',
      'common': 'ਆਮ ਆਕਾਰ',
      'pixels': 'ਪਿਕਸਲ',
      'cm': 'ਸੈਂਟੀਮੀਟਰ',
      'inch': 'ਇੰਚ',
      'ratio': 'ਅਨੁਪਾਤ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ratioPreset(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'square': 'ਵਰਗ 1:1',
      'portrait34': 'ਪੋਰਟ੍ਰੇਟ 3:4',
      'landscape43': 'ਲੈਂਡਸਕੇਪ 4:3',
      'portrait23': 'ਪੋਰਟ੍ਰੇਟ 2:3',
      'widescreen916': 'ਵਾਈਡਸਕ੍ਰੀਨ 9:16',
      'passport': 'ਪਾਸਪੋਰਟ ਫ਼ੋਟੋ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportTitle => 'ਐਕਸਪੋਰਟ';

  @override
  String get exportImagesTitle => 'ਵੱਖ-ਵੱਖ ਤਸਵੀਰਾਂ';

  @override
  String get exportImagesHintSides =>
      'ਅਗਲਾ ਅਤੇ ਪਿਛਲਾ ਪਾਸਾ ਦੋ JPEG ਫ਼ਾਈਲਾਂ ਵਜੋਂ, ਕੰਪ੍ਰੈੱਸ ਕਰਕੇ, ਅਸਲ ਆਕਾਰ ਵਿੱਚ।';

  @override
  String exportImagesHintPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ਪੰਨੇ $count JPEG ਫ਼ਾਈਲਾਂ ਵਜੋਂ, ਕੰਪ੍ਰੈੱਸ ਕਰਕੇ, ਅਸਲ ਆਕਾਰ ਵਿੱਚ।',
    );
    return '$_temp0';
  }

  @override
  String exportImagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਤਸਵੀਰਾਂ',
      one: '1 ਤਸਵੀਰ',
    );
    return '$_temp0';
  }

  @override
  String exportImageOf(int index, int total) {
    return 'ਤਸਵੀਰ $index / $total';
  }

  @override
  String get exportKeepTitle => 'ਫ਼ਾਈਲ 7 ਦਿਨ ਰੱਖੋ';

  @override
  String get exportKeepSubtitle =>
      'ਦੁਬਾਰਾ ਐਕਸਪੋਰਟ ਕੀਤੇ ਬਿਨਾਂ ਇਤਿਹਾਸ ਤੋਂ ਦੁਬਾਰਾ ਸਾਂਝਾ ਕਰੋ। ਇਹ ਵਾਲਟ ਵਿੱਚ ਇਨਕ੍ਰਿਪਟ ਰਹਿੰਦੀ ਹੈ।';

  @override
  String get exportPagesNone => 'ਘੱਟੋ-ਘੱਟ ਇੱਕ ਪੰਨਾ ਚੁਣੋ।';

  @override
  String exportPagesOne(int total) {
    return '$total ਵਿੱਚੋਂ 1 ਪੰਨਾ · JPEG, PNG ਜਾਂ PDF';
  }

  @override
  String exportPagesSome(int count, int total) {
    return '$total ਵਿੱਚੋਂ $count ਪੰਨੇ · PDF';
  }

  @override
  String get exportPages => 'ਪੰਨੇ';

  @override
  String get exportAllPages => 'ਸਾਰੇ ਪੰਨੇ';

  @override
  String get exportPaper => 'ਕਾਗਜ਼';

  @override
  String get exportLayout => 'ਲੇਆਉਟ';

  @override
  String get exportPortrait => 'ਪੋਰਟ੍ਰੇਟ';

  @override
  String get exportLandscape => 'ਲੈਂਡਸਕੇਪ';

  @override
  String get exportPerPage => 'ਹਰ ਪੰਨੇ \'ਤੇ';

  @override
  String get exportPerPageCard => 'ਕਾਰਡ';

  @override
  String get exportPerPageSide => '2 ਨਾਲ-ਨਾਲ';

  @override
  String get exportPerPageStack => '2 ਉੱਪਰ-ਹੇਠਾਂ';

  @override
  String exportEachCopyPrints(String size) {
    return 'ਹਰ ਕਾਪੀ $size \'ਤੇ ਪ੍ਰਿੰਟ ਹੁੰਦੀ ਹੈ।';
  }

  @override
  String exportCopyPrintsAtShape(int width, int height, String name) {
    return 'ਇਸ ਤਸਵੀਰ ਦੀ ਸ਼ਕਲ ਵਿੱਚ ਹਰ ਕਾਪੀ $width × $height mm \'ਤੇ ਪ੍ਰਿੰਟ ਹੁੰਦੀ ਹੈ। ਬਿਲਕੁਲ ਫਿੱਟ ਕਰਨ ਲਈ, ਸੰਪਾਦਨ ਵਿੱਚ $name \'ਤੇ ਕ੍ਰੌਪ ਕਰੋ।';
  }

  @override
  String get exportPrintSize => 'ਪ੍ਰਿੰਟ ਆਕਾਰ';

  @override
  String get exportFitPage => 'ਪੰਨੇ ਵਿੱਚ ਫਿੱਟ ਕਰੋ';

  @override
  String get exportCopies => 'ਕਾਪੀਆਂ';

  @override
  String get exportDimensions => 'ਮਾਪ';

  @override
  String get exportPickSize => 'ਇੱਕ ਆਕਾਰ ਚੁਣੋ।';

  @override
  String exportSizeAtDpi(String size, int dpi, int width, int height) {
    return '$size, $dpi dpi \'ਤੇ — $width × $height px।';
  }

  @override
  String get exportLongEdge => 'ਲੰਮਾ ਕਿਨਾਰਾ (px)';

  @override
  String get exportWidth => 'ਚੌੜਾਈ';

  @override
  String get exportHeight => 'ਉਚਾਈ';

  @override
  String get exportDpi => 'DPI';

  @override
  String get exportNeedWidthOrHeight => 'ਚੌੜਾਈ ਜਾਂ ਉਚਾਈ (ਜਾਂ ਦੋਵੇਂ) ਦਾਖਲ ਕਰੋ।';

  @override
  String get exportSizeRange => 'ਆਕਾਰ ਦੀ ਸੀਮਾ';

  @override
  String get exportMinKb => 'ਘੱਟੋ-ਘੱਟ (KB)';

  @override
  String get exportNoFloor => 'ਕੋਈ ਘੱਟੋ-ਘੱਟ ਨਹੀਂ';

  @override
  String get exportMaxKb => 'ਵੱਧ ਤੋਂ ਵੱਧ (KB)';

  @override
  String get exportNoCeiling => 'ਕੋਈ ਵੱਧ ਤੋਂ ਵੱਧ ਨਹੀਂ';

  @override
  String get exportRangeInvalid =>
      'ਘੱਟੋ-ਘੱਟ, ਵੱਧ ਤੋਂ ਵੱਧ ਨਾਲੋਂ ਵੱਡਾ ਨਹੀਂ ਹੋ ਸਕਦਾ।';

  @override
  String get exportRangeBestEffort =>
      'ਜਿੰਨੀ ਹੋ ਸਕੇ ਕੋਸ਼ਿਸ਼: ਜੇ ਸਮੱਗਰੀ ਬਿਲਕੁਲ ਉਸ ਸੀਮਾ ਵਿੱਚ ਨਹੀਂ ਆ ਸਕਦੀ ਤਾਂ ਕੰਪ੍ਰੈਸ਼ਨ ਥੋੜ੍ਹਾ ਬਾਹਰ ਜਾ ਸਕਦਾ ਹੈ।';

  @override
  String get footerTitle => 'ਫ਼ੋਟੋ ਹੇਠਾਂ ਫੁੱਟਰ';

  @override
  String get footerSubtitle =>
      'ਹਰ ਕਾਪੀ ਦੇ ਹੇਠਾਂ ਪੱਟੀ ਵਿੱਚ ਪ੍ਰਿੰਟ ਹੁੰਦਾ ਹੈ, ਜਿਵੇਂ ਫ਼ਾਰਮ ਮੰਗਦਾ ਹੈ।';

  @override
  String get footerName => 'ਨਾਮ';

  @override
  String get footerNameHint => 'ਸਿਰਫ਼ ਤਾਰੀਖ ਲਈ ਖਾਲੀ ਛੱਡੋ';

  @override
  String get footerAddDate => 'ਅੱਜ ਦੀ ਤਾਰੀਖ ਜੋੜੋ';

  @override
  String get footerBandNote =>
      'ਇਹ ਲਾਈਨ ਤਸਵੀਰ ਹੇਠਾਂ 6 mm ਦੀ ਪੱਟੀ ਵਿੱਚ ਆਉਂਦੀ ਹੈ; ਤਸਵੀਰ ਤੁਹਾਡੇ ਚੁਣੇ ਪ੍ਰਿੰਟ ਆਕਾਰ ਵਿੱਚ ਹੀ ਰਹਿੰਦੀ ਹੈ।';

  @override
  String get footerLatinOnly =>
      'ਪ੍ਰਿੰਟ ਹੋਣ ਵਾਲਾ ਫੁੱਟਰ ਸਿਰਫ਼ ਲਾਤੀਨੀ ਅੱਖਰ ਮੰਨਦਾ ਹੈ। ਸਹੀ ਪ੍ਰਿੰਟ ਲਈ ਨਾਮ ਅੰਗਰੇਜ਼ੀ ਅੱਖਰਾਂ (A–Z) ਵਿੱਚ ਟਾਈਪ ਕਰੋ।';

  @override
  String presetName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'full': 'ਪੂਰੀ ਕੁਆਲਿਟੀ',
      'a4pdf': 'A4 PDF (ਪ੍ਰਿੰਟ ਲਈ ਤਿਆਰ)',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String presetHint(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'a4pdf':
          'ਹਰ ਸਕੈਨ ਇੱਕ A4 ਪੰਨੇ \'ਤੇ; ਪਛਾਣ ਪੱਤਰ ਦਾ ਅਗਲਾ ਅਤੇ ਪਿਛਲਾ ਪਾਸਾ ਕਾਰਡ ਆਕਾਰ ਵਿੱਚ, ਫ਼ੋਟੋਕਾਪੀ ਵਾਂਗ।',
      'other': 'ਪ੍ਰਿੰਟ ਅਤੇ ਰਿਕਾਰਡ ਲਈ ਸਭ ਤੋਂ ਵਧੀਆ।',
    });
    return '$_temp0';
  }

  @override
  String get exportExporting => 'ਐਕਸਪੋਰਟ ਹੋ ਰਿਹਾ ਹੈ';

  @override
  String get exportReadyTitle => 'ਸਾਂਝਾ ਕਰਨ ਲਈ ਤਿਆਰ';

  @override
  String get exportLeavesUnencrypted =>
      'ਸਾਂਝਾ ਕਰਨ \'ਤੇ ਇਨਕ੍ਰਿਪਸ਼ਨ ਤੋਂ ਬਿਨਾਂ ਵਾਲਟ ਤੋਂ ਬਾਹਰ ਜਾਂਦੀ ਹੈ';

  @override
  String get exportKeptSevenDays => '7 ਦਿਨ ਰੱਖਿਆ ਜਾਵੇਗਾ';

  @override
  String get exportStageChecking => 'ਬੇਨਤੀ ਜਾਂਚ ਰਹੇ ਹਾਂ…';

  @override
  String get exportStagePages => 'ਪੰਨੇ ਲੱਭ ਰਹੇ ਹਾਂ…';

  @override
  String get exportStagePreparing => 'ਡੀਕ੍ਰਿਪਟ ਕਰਕੇ ਤਿਆਰ ਕਰ ਰਹੇ ਹਾਂ…';

  @override
  String get exportStageSizing => 'ਸਹੀ ਆਕਾਰ ਲੱਭ ਰਹੇ ਹਾਂ…';

  @override
  String get exportStageEncoding => 'ਐਨਕੋਡ ਕਰ ਰਹੇ ਹਾਂ…';

  @override
  String get exportStageSealing => 'ਨਤੀਜਾ ਸੀਲ ਕਰ ਰਹੇ ਹਾਂ…';

  @override
  String get exportStageRecording => 'ਦਰਜ ਕਰ ਰਹੇ ਹਾਂ…';

  @override
  String get settingsSecurity => 'ਸੁਰੱਖਿਆ';

  @override
  String settingsModifiedDevice(String signals) {
    return 'ਇਸ ਡਿਵਾਈਸ ਵਿੱਚ ਤਬਦੀਲੀ ਦੇ ਸੰਕੇਤ ਹਨ ($signals)। ਸਮਝੌਤਾ ਹੋਈ ਡਿਵਾਈਸ \'ਤੇ ਖੁੱਲ੍ਹਾ ਵਾਲਟ ਸੁਰੱਖਿਅਤ ਨਹੀਂ ਰੱਖਿਆ ਜਾ ਸਕਦਾ।';
  }

  @override
  String get settingsDevKeysTitle => 'ਡਿਵੈਲਪਮੈਂਟ ਬਿਲਡ: ਸਾਫ਼ਟਵੇਅਰ ਕੁੰਜੀਆਂ';

  @override
  String get settingsDevKeysBody =>
      'ਕੁੰਜੀਆਂ ਸਾਫ਼ਟਵੇਅਰ ਵਿੱਚ ਤੁਹਾਡੇ PIN ਤੋਂ ਬਣਦੀਆਂ ਹਨ। ਡਾਟਾ ਇਨਕ੍ਰਿਪਟ ਹੈ, ਪਰ ਚੋਰੀ ਹੋਇਆ ਡਾਟਾਬੇਸ ਔਫਲਾਈਨ ਤੋੜਿਆ ਜਾ ਸਕਦਾ ਹੈ। Keystore ਆਧਾਰਿਤ ਬਿਲਡ ਇਹ ਖ਼ਤਰਾ ਦੂਰ ਕਰਦਾ ਹੈ।';

  @override
  String get settingsHardwareKeysTitle => 'ਹਾਰਡਵੇਅਰ ਸੁਰੱਖਿਆ ਕੁੰਜੀਆਂ';

  @override
  String get settingsHardwareKeysBody =>
      'ਤੁਹਾਡੀ ਮਾਸਟਰ ਕੁੰਜੀ ਇਸ ਡਿਵਾਈਸ ਦੇ ਸੁਰੱਖਿਅਤ ਹਾਰਡਵੇਅਰ ਅਤੇ ਤੁਹਾਡੇ PIN ਨਾਲ ਜੁੜੀ ਹੋਈ ਹੈ।';

  @override
  String get settingsRotateKeys => 'ਇਨਕ੍ਰਿਪਸ਼ਨ ਕੁੰਜੀਆਂ ਬਦਲੋ';

  @override
  String get settingsRotateKeysIdle =>
      'ਨਵੀਂ ਮਾਸਟਰ ਕੁੰਜੀ; ਹਰ ਫ਼ਾਈਲ ਉਸ ਵਿੱਚ ਦੁਬਾਰਾ ਲਪੇਟੀ ਜਾਂਦੀ ਹੈ';

  @override
  String settingsRotateKeysRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ਫ਼ਾਈਲਾਂ ਨਵੀਂ ਕੁੰਜੀ ਵਿੱਚ ਲਪੇਟੀਆਂ ਜਾ ਰਹੀਆਂ ਹਨ: $count ਬਾਕੀ। ਇਸ ਦੌਰਾਨ ਵਾਲਟ ਵਰਤਿਆ ਜਾ ਸਕਦਾ ਹੈ।',
    );
    return '$_temp0';
  }

  @override
  String get settingsStorage => 'ਸਟੋਰੇਜ';

  @override
  String get settingsAbout => 'ਬਾਰੇ';

  @override
  String settingsDevice(String id) {
    return 'ਡਿਵਾਈਸ $id';
  }

  @override
  String get settingsPrivacyNote =>
      'dokki ਕੋਈ ਸਰਵਰ ਨਹੀਂ ਚਲਾਉਂਦਾ ਅਤੇ ਕੋਈ ਡਾਟਾ ਇਕੱਠਾ ਨਹੀਂ ਕਰਦਾ। ਜਦੋਂ ਤੱਕ ਤੁਸੀਂ Google Drive ਨਹੀਂ ਜੋੜਦੇ, ਕੁਝ ਵੀ ਇਸ ਫ਼ੋਨ ਤੋਂ ਬਾਹਰ ਨਹੀਂ ਜਾਂਦਾ, ਅਤੇ ਤਦ ਵੀ ਸਿਰਫ਼ ਇਨਕ੍ਰਿਪਟ ਰੂਪ ਵਿੱਚ।';

  @override
  String get storageMeasuring => 'ਮਾਪ ਰਹੇ ਹਾਂ…';

  @override
  String get storageVault => 'ਵਾਲਟ ਸਟੋਰੇਜ';

  @override
  String storageBreakdown(
    String documents,
    String thumbnails,
    String exports,
    String sync,
  ) {
    return 'ਦਸਤਾਵੇਜ਼ $documents · ਥੰਬਨੇਲ $thumbnails · ਐਕਸਪੋਰਟ $exports · ਸਿੰਕ $sync';
  }

  @override
  String storageTotal(String total) {
    return 'ਕੁੱਲ $total';
  }

  @override
  String storageTotalFree(String total, String free) {
    return 'ਕੁੱਲ $total · $free ਖਾਲੀ';
  }

  @override
  String get storageNearlyFull =>
      'ਸਟੋਰੇਜ ਲਗਭਗ ਭਰ ਗਈ ਹੈ। ਪਹਿਲਾਂ ਥੰਬਨੇਲ ਛੋਟੇ ਹੁੰਦੇ ਹਨ; ਥਾਂ ਮਿਲਣ ਤੱਕ ਨਵੇਂ ਇੰਪੋਰਟ ਰੁਕ ਜਾਂਦੇ ਹਨ।';

  @override
  String get syncConnect => 'Google Drive ਜੋੜੋ';

  @override
  String get syncConnectBody =>
      'ਤੁਹਾਡੀ ਆਪਣੀ Drive ਵਿੱਚ ਇਨਕ੍ਰਿਪਟ ਕੀਤਾ ਸਿੰਕ। ਸਭ ਕੁਝ ਇਸ ਡਿਵਾਈਸ ਤੋਂ ਪਹਿਲਾਂ ਹੀ ਸੀਲ ਹੋ ਕੇ ਨਿਕਲਦਾ ਹੈ — Google ਨੂੰ ਸਿਰਫ਼ ਇਨਕ੍ਰਿਪਟ ਕੀਤਾ ਡਾਟਾ ਦਿਸਦਾ ਹੈ, ਸਮੱਗਰੀ ਕਦੇ ਨਹੀਂ।';

  @override
  String get syncConnected => 'Google Drive ਜੁੜ ਗਈ';

  @override
  String get syncSwitchAccount => 'ਬਦਲੋ';

  @override
  String get syncSwitchTitle => 'ਕਿਸੇ ਹੋਰ ਖਾਤੇ ਵਿੱਚ ਬੈਕਅੱਪ ਲੈਣਾ ਹੈ?';

  @override
  String syncSwitchBody(String email) {
    return 'ਜਿਸ Google ਖਾਤੇ ਵਿੱਚ ਬੈਕਅੱਪ ਲੈਣਾ ਹੈ ਉਹ ਚੁਣੋ। ਪੂਰਾ ਵਾਲਟ ਉੱਥੇ ਸ਼ੁਰੂ ਤੋਂ ਅੱਪਲੋਡ ਹੋਵੇਗਾ; $email ਵਿਚਲਾ ਬੈਕਅੱਪ ਜਿਵੇਂ ਹੈ ਤਿਵੇਂ ਰਹੇਗਾ।';
  }

  @override
  String get syncSwitchBodyUnknown =>
      'ਜਿਸ Google ਖਾਤੇ ਵਿੱਚ ਬੈਕਅੱਪ ਲੈਣਾ ਹੈ ਉਹ ਚੁਣੋ। ਪੂਰਾ ਵਾਲਟ ਉੱਥੇ ਸ਼ੁਰੂ ਤੋਂ ਅੱਪਲੋਡ ਹੋਵੇਗਾ; ਪੁਰਾਣਾ ਬੈਕਅੱਪ ਜਿਵੇਂ ਹੈ ਤਿਵੇਂ ਰਹੇਗਾ।';

  @override
  String get syncSwitchChoose => 'ਖਾਤਾ ਚੁਣੋ';

  @override
  String syncSwitchedTo(String email) {
    return 'ਹੁਣ $email ਵਿੱਚ ਬੈਕਅੱਪ ਹੋ ਰਿਹਾ ਹੈ';
  }

  @override
  String syncConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਦੇਖਣ ਲਈ $count ਟਕਰਾਅ',
      one: 'ਦੇਖਣ ਲਈ 1 ਟਕਰਾਅ',
    );
    return '$_temp0';
  }

  @override
  String get syncKeysRotatedTitle => 'ਕਿਸੇ ਹੋਰ ਡਿਵਾਈਸ \'ਤੇ ਕੁੰਜੀਆਂ ਬਦਲੀਆਂ ਗਈਆਂ';

  @override
  String get syncKeysRotatedBody =>
      'ਇਸ ਫ਼ੋਨ ਦੀਆਂ ਕੁੰਜੀਆਂ ਅੱਪਡੇਟ ਕਰਨ ਲਈ ਆਪਣਾ ਵਾਲਟ ਪਿੰਨ ਦਾਖਲ ਕਰੋ। ਤਦ ਤੱਕ ਸਿੰਕ ਉਡੀਕ ਕਰਦਾ ਹੈ।';

  @override
  String get syncNow => 'ਹੁਣੇ ਸਿੰਕ ਕਰੋ';

  @override
  String get syncDisconnect => 'ਡਿਸਕਨੈਕਟ ਕਰੋ';

  @override
  String get syncDisconnectBody =>
      'ਸੀਲ ਕੀਤਾ ਡਾਟਾ Drive \'ਤੇ ਰਹਿੰਦਾ ਹੈ; ਇਹ ਡਿਵਾਈਸ ਸਿੰਕ ਕਰਨਾ ਬੰਦ ਕਰ ਦਿੰਦੀ ਹੈ।';

  @override
  String get mergeKeysTitle => 'ਇਨਕ੍ਰਿਪਸ਼ਨ ਕੁੰਜੀਆਂ ਅੱਪਡੇਟ ਕਰੋ';

  @override
  String get mergeKeysBody =>
      'ਕਿਸੇ ਹੋਰ ਡਿਵਾਈਸ ਨੇ ਵਾਲਟ ਦੀਆਂ ਕੁੰਜੀਆਂ ਬਦਲੀਆਂ। ਤੁਹਾਡਾ ਵਾਲਟ ਪਿੰਨ Drive ਤੋਂ ਨਵੀਆਂ ਕੁੰਜੀਆਂ ਖੋਲ੍ਹਦਾ ਹੈ, ਅਤੇ ਤੁਹਾਡੇ ਫ਼ੋਨ ਦਾ ਲੌਕ ਉਹਨਾਂ ਨੂੰ ਇਸ ਫ਼ੋਨ \'ਤੇ ਸੀਲ ਕਰਦਾ ਹੈ। ਤਦ ਤੱਕ ਕੁਝ ਵੀ ਡਾਊਨਲੋਡ ਜਾਂ ਬਦਲਿਆ ਨਹੀਂ ਜਾਂਦਾ।';

  @override
  String get mergeKeysUpToDate => 'ਕੁੰਜੀਆਂ ਪਹਿਲਾਂ ਹੀ ਅੱਪ ਟੂ ਡੇਟ ਸਨ।';

  @override
  String get mergeKeysUpdated =>
      'ਕੁੰਜੀਆਂ ਅੱਪਡੇਟ ਹੋ ਗਈਆਂ। ਸਿੰਕ ਦੁਬਾਰਾ ਸ਼ੁਰੂ ਹੋ ਰਿਹਾ ਹੈ।';

  @override
  String get mergeKeysUpdate => 'ਕੁੰਜੀਆਂ ਅੱਪਡੇਟ ਕਰੋ';

  @override
  String get mergeKeysNotNow => 'ਹੁਣੇ ਨਹੀਂ';

  @override
  String get rotateKeysBody =>
      'ਇੱਕ ਨਵੀਂ ਮਾਸਟਰ ਕੁੰਜੀ ਬਣਦੀ ਹੈ ਅਤੇ ਵਾਲਟ ਤੁਰੰਤ ਉਸ \'ਤੇ ਚਲਾ ਜਾਂਦਾ ਹੈ। ਫਿਰ ਤੁਹਾਡੀਆਂ ਫ਼ਾਈਲਾਂ ਪਿਛੋਕੜ ਵਿੱਚ ਉਸ ਵਿੱਚ ਦੁਬਾਰਾ ਲਪੇਟੀਆਂ ਜਾਂਦੀਆਂ ਹਨ (ਉਹਨਾਂ ਦੀ ਸਮੱਗਰੀ ਦੁਬਾਰਾ ਇਨਕ੍ਰਿਪਟ ਨਹੀਂ ਹੁੰਦੀ); ਜਦੋਂ ਤੱਕ ਇਹ ਪੂਰਾ ਨਹੀਂ ਹੁੰਦਾ, ਪੁਰਾਣੀ ਕੁੰਜੀ ਕੰਮ ਕਰਦੀ ਹੈ। ਪਹਿਲਾਂ ਤੁਹਾਡਾ ਵਾਲਟ ਪਿੰਨ ਜਾਂਚਿਆ ਜਾਂਦਾ ਹੈ।';

  @override
  String get rotateKeysDone =>
      'ਕੁੰਜੀਆਂ ਬਦਲ ਦਿੱਤੀਆਂ। ਫ਼ਾਈਲਾਂ ਪਿਛੋਕੜ ਵਿੱਚ ਦੁਬਾਰਾ ਲਪੇਟੀਆਂ ਜਾ ਰਹੀਆਂ ਹਨ।';

  @override
  String get rotateKeysRotating => 'ਬਦਲ ਰਹੇ ਹਾਂ…';

  @override
  String get rotateKeysRotate => 'ਕੁੰਜੀਆਂ ਬਦਲੋ';

  @override
  String scanTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ਫ਼ੋਟੋ ਖਿੱਚੋ',
      'id': 'ਪਛਾਣ ਪੱਤਰ ਸਕੈਨ ਕਰੋ',
      'signature': 'ਦਸਤਖ਼ਤ ਸਕੈਨ ਕਰੋ',
      'thumbprint': 'ਅੰਗੂਠੇ ਦਾ ਨਿਸ਼ਾਨ ਸਕੈਨ ਕਰੋ',
      'document': 'ਦਸਤਾਵੇਜ਼ ਸਕੈਨ ਕਰੋ',
      'other': 'ਸਕੈਨ ਕਰੋ',
    });
    return '$_temp0';
  }

  @override
  String get scanFindPage => 'ਕੈਮਰਾ ਪੰਨੇ ਵੱਲ ਕਰੋ';

  @override
  String get scanHoldSteady => 'ਪੰਨਾ ਮਿਲ ਗਿਆ। ਸਥਿਰ ਰੱਖੋ ਅਤੇ ਸ਼ਟਰ ਦਬਾਓ।';

  @override
  String scanHintFor(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ਫ਼ੋਟੋ ਨੂੰ ਫ੍ਰੇਮ ਵਿੱਚ ਲਓ, ਫਿਰ ਸ਼ਟਰ ਦਬਾਓ।',
      'id': 'ਕਾਰਡ ਨਾਲ ਪੂਰਾ ਫ੍ਰੇਮ ਭਰੋ। ਪਿਛਲਾ ਪਾਸਾ ਬਾਅਦ ਵਿੱਚ ਜੋੜ ਸਕਦੇ ਹੋ।',
      'signature': 'ਸਾਦੇ ਕਾਗ਼ਜ਼ ਉੱਤੇ ਕੀਤੇ ਦਸਤਖ਼ਤਾਂ ਨਾਲ ਫ੍ਰੇਮ ਭਰੋ।',
      'thumbprint':
          'ਸਿਆਹੀ ਵਾਲੇ ਅੰਗੂਠੇ ਦੇ ਨਿਸ਼ਾਨ ਨੂੰ ਨੇੜੇ ਅਤੇ ਸਾਫ਼ ਫੋਕਸ ਵਿੱਚ ਰੱਖੋ।',
      'document': 'ਕੈਮਰਾ ਪੰਨੇ ਵੱਲ ਕਰੋ',
      'other': 'ਤਿਆਰ ਹੋਣ ਉੱਤੇ ਸ਼ਟਰ ਦਬਾਓ।',
    });
    return '$_temp0';
  }

  @override
  String get scanShutter => 'ਫ਼ੋਟੋ ਖਿੱਚੋ';

  @override
  String get scanTorch => 'ਫਲੈਸ਼';

  @override
  String get scanFailed => 'ਫ਼ੋਟੋ ਨਹੀਂ ਖਿੱਚੀ ਜਾ ਸਕੀ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get scanNoPermissionTitle => 'dokki ਨੂੰ ਕੈਮਰਾ ਚਾਹੀਦਾ ਹੈ';

  @override
  String get scanNoPermissionBody =>
      'ਇੱਥੇ ਸਕੈਨ ਕਰਨ ਲਈ ਕੈਮਰੇ ਦੀ ਇਜਾਜ਼ਤ ਦਿਓ। ਤਸਵੀਰਾਂ ਸਿੱਧੀਆਂ ਤੁਹਾਡੇ ਵਾਲਟ ਵਿੱਚ ਜਾਂਦੀਆਂ ਹਨ, ਫ਼ੋਨ ਦੀ ਗੈਲਰੀ ਵਿੱਚ ਕਦੇ ਨਹੀਂ। ਤੁਸੀਂ ਗੈਲਰੀ ਵਿੱਚੋਂ ਵੀ ਤਸਵੀਰ ਚੁਣ ਸਕਦੇ ਹੋ।';

  @override
  String get scanNoCameraTitle => 'ਕੈਮਰਾ ਉਪਲਬਧ ਨਹੀਂ ਹੈ';

  @override
  String get scanNoCameraBody =>
      'ਇਸ ਫ਼ੋਨ ਦਾ ਕੈਮਰਾ ਨਹੀਂ ਖੁੱਲ੍ਹ ਸਕਿਆ। ਇਸ ਦੀ ਬਜਾਏ ਗੈਲਰੀ ਵਿੱਚੋਂ ਤਸਵੀਰ ਚੁਣੋ।';

  @override
  String editorNewTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ਨਵੀਂ ਫ਼ੋਟੋ',
      'id': 'ਨਵਾਂ ਪਛਾਣ ਪੱਤਰ',
      'signature': 'ਨਵੇਂ ਦਸਤਖ਼ਤ',
      'thumbprint': 'ਨਵਾਂ ਅੰਗੂਠੇ ਦਾ ਨਿਸ਼ਾਨ',
      'document': 'ਨਵਾਂ ਦਸਤਾਵੇਜ਼',
      'other': 'ਨਵੀਂ ਆਈਟਮ',
    });
    return '$_temp0';
  }

  @override
  String editorPreparing(int done, int total) {
    return '$total ਵਿੱਚੋਂ $done ਤਿਆਰ ਹੋ ਰਿਹਾ ਹੈ…';
  }

  @override
  String get editorAddingPage => 'ਪੰਨਾ ਜੋੜ ਰਹੇ ਹਾਂ…';

  @override
  String get editorTracing => 'ਪੰਨੇ ਦੇ ਕਿਨਾਰੇ ਲੱਭ ਰਹੇ ਹਾਂ…';

  @override
  String get editorHintNew => 'ਸੇਵ ਦਬਾਉਣ ਤੱਕ ਕੁਝ ਵੀ ਸੇਵ ਨਹੀਂ ਹੁੰਦਾ।';

  @override
  String get editorAddFront => 'ਅਗਲਾ ਪਾਸਾ ਜੋੜੋ';

  @override
  String get editorAddBack => 'ਪਿਛਲਾ ਪਾਸਾ ਜੋੜੋ';

  @override
  String get editorAddBefore => 'ਪਹਿਲਾਂ ਇੱਕ ਪੰਨਾ ਜੋੜੋ';

  @override
  String get editorAddAfter => 'ਬਾਅਦ ਵਿੱਚ ਇੱਕ ਪੰਨਾ ਜੋੜੋ';

  @override
  String get editorRemovePage => 'ਹਟਾਓ';

  @override
  String get editorSaved => 'ਸੇਵ ਹੋ ਗਿਆ। ਪਿਛਲੇ ਵਰਜ਼ਨ ਇਤਿਹਾਸ ਵਿੱਚ ਰੱਖੇ ਗਏ ਹਨ।';

  @override
  String get editorSavedNew => 'ਤੁਹਾਡੇ ਵਾਲਟ ਵਿੱਚ ਸੇਵ ਹੋ ਗਿਆ।';

  @override
  String editorSavedPartly(int count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਸੇਵ ਹੋ ਗਿਆ, $count ਤਸਵੀਰਾਂ ਨੂੰ ਛੱਡ ਕੇ ($reason)।',
      one: 'ਸੇਵ ਹੋ ਗਿਆ, ਇੱਕ ਤਸਵੀਰ ਨੂੰ ਛੱਡ ਕੇ ($reason)।',
    );
    return '$_temp0';
  }

  @override
  String get editorDiscardNewTitle => 'ਸੇਵ ਕੀਤੇ ਬਿਨਾਂ ਬਾਹਰ ਜਾਣਾ ਹੈ?';

  @override
  String get editorDiscardNewBody =>
      'ਹੁਣ ਤੱਕ ਕੁਝ ਸੇਵ ਨਹੀਂ ਹੋਇਆ। ਤਸਵੀਰਾਂ ਮਿਟਾ ਦਿੱਤੀਆਂ ਜਾਣਗੀਆਂ।';

  @override
  String get peopleTitle => 'ਲੋਕ';

  @override
  String peopleItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਆਈਟਮਾਂ',
      one: '1 ਆਈਟਮ',
      zero: 'ਹਾਲੇ ਕੁਝ ਨਹੀਂ',
    );
    return '$_temp0';
  }

  @override
  String get peopleAdd => 'ਵਿਅਕਤੀ ਜੋੜੋ';

  @override
  String get personNewTitle => 'ਨਵਾਂ ਵਿਅਕਤੀ';

  @override
  String get personEditTitle => 'ਵਿਅਕਤੀ ਸੰਪਾਦਿਤ ਕਰੋ';

  @override
  String get personPhotoHint =>
      'ਫ਼ੋਟੋ ਨਾਲ ਤੁਸੀਂ ਉਨ੍ਹਾਂ ਨੂੰ ਇੱਕ ਨਜ਼ਰ ਵਿੱਚ ਪਛਾਣ ਲਓਗੇ';

  @override
  String get personName => 'ਨਾਮ';

  @override
  String get personRelation => 'ਰਿਸ਼ਤਾ (ਵਿਕਲਪਿਕ)';

  @override
  String personRelationName(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {
      'self': 'ਮੈਂ',
      'spouse': 'ਜੀਵਨ ਸਾਥੀ',
      'mother': 'ਮਾਂ',
      'father': 'ਪਿਤਾ',
      'son': 'ਪੁੱਤਰ',
      'daughter': 'ਧੀ',
      'brother': 'ਭਰਾ',
      'sister': 'ਭੈਣ',
      'other': 'ਹੋਰ',
    });
    return '$_temp0';
  }

  @override
  String get personBirthDateAdd => 'ਜਨਮ ਮਿਤੀ ਜੋੜੋ';

  @override
  String get personBirthDate => 'ਜਨਮ ਮਿਤੀ';

  @override
  String get personCreate => 'ਵਿਅਕਤੀ ਜੋੜੋ';

  @override
  String get personRemovePhoto => 'ਫ਼ੋਟੋ ਹਟਾਓ';

  @override
  String folderBorn(String date) {
    return 'ਜਨਮ $date';
  }

  @override
  String get folderEdit => 'ਵਿਅਕਤੀ ਸੰਪਾਦਿਤ ਕਰੋ';

  @override
  String get folderDelete => 'ਵਿਅਕਤੀ ਮਿਟਾਓ';

  @override
  String folderDeleted(String name) {
    return '$name ਨੂੰ ਹਟਾ ਦਿੱਤਾ। ਉਨ੍ਹਾਂ ਦੀਆਂ ਆਈਟਮਾਂ ਤੁਹਾਡੇ ਵਾਲਟ ਵਿੱਚ ਹੀ ਹਨ।';
  }

  @override
  String folderEmptyTitle(String name) {
    return '$name ਲਈ ਹਾਲੇ ਕੁਝ ਨਹੀਂ';
  }

  @override
  String get folderEmptyMessage =>
      'ਉਨ੍ਹਾਂ ਦੇ ਪਛਾਣ ਪੱਤਰ, ਦਸਤਾਵੇਜ਼ ਅਤੇ ਫ਼ੋਟੋਆਂ ਇੱਥੇ ਜੋੜੋ। ਇਸ ਫੋਲਡਰ ਤੋਂ ਜੋੜੀ ਹਰ ਚੀਜ਼ ਇਸੇ ਵਿੱਚ ਰਹਿੰਦੀ ਹੈ।';

  @override
  String get folderGoneTitle => 'ਇਹ ਵਿਅਕਤੀ ਹਟਾ ਦਿੱਤਾ ਗਿਆ';

  @override
  String get folderGoneMessage =>
      'ਉਨ੍ਹਾਂ ਦਾ ਫੋਲਡਰ ਮਿਟਾ ਦਿੱਤਾ ਗਿਆ, ਸ਼ਾਇਦ ਕਿਸੇ ਹੋਰ ਡਿਵਾਈਸ \'ਤੇ। ਉਨ੍ਹਾਂ ਦੀਆਂ ਆਈਟਮਾਂ ਤੁਹਾਡੇ ਵਾਲਟ ਵਿੱਚ ਹੀ ਹਨ।';

  @override
  String get moveTitle => 'ਫੋਲਡਰ ਵਿੱਚ ਭੇਜੋ';

  @override
  String get moveBody => 'ਚੁਣੋ ਕਿ ਇਹ ਕਿਸ ਦੇ ਫੋਲਡਰ ਵਿੱਚ ਰਹੇ।';

  @override
  String moveDone(String name) {
    return '$name ਦੇ ਫੋਲਡਰ ਵਿੱਚ ਭੇਜ ਦਿੱਤਾ।';
  }

  @override
  String get moveTakenOut => 'ਫੋਲਡਰ ਵਿੱਚੋਂ ਕੱਢ ਦਿੱਤਾ।';

  @override
  String get moveOut => 'ਫੋਲਡਰ ਵਿੱਚੋਂ ਕੱਢੋ';

  @override
  String get detailMoveToFolder => 'ਫੋਲਡਰ ਵਿੱਚ ਭੇਜੋ';

  @override
  String get restorePinTitle => 'ਆਪਣਾ ਵਾਲਟ ਪਿੰਨ ਦਾਖਲ ਕਰੋ';

  @override
  String get restorePinBody =>
      'ਉਹ ਛੇ ਅੰਕਾਂ ਵਾਲਾ ਪਿੰਨ ਜੋ ਤੁਸੀਂ ਇਹ ਵਾਲਟ ਬਣਾਉਂਦੇ ਸਮੇਂ ਚੁਣਿਆ ਸੀ।';

  @override
  String get restoreWrongPin =>
      'ਇਸ ਨਾਲ ਇਹ ਵਾਲਟ ਨਹੀਂ ਖੁੱਲ੍ਹਿਆ। ਆਪਣਾ ਪਿੰਨ ਜਾਂਚ ਕੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get pinUseWords => 'ਇਸ ਦੀ ਬਜਾਏ ਮੇਰੇ ਕੋਲ ਰਿਕਵਰੀ ਸ਼ਬਦ ਹਨ';

  @override
  String get pinUsePin => 'ਇਸ ਦੀ ਬਜਾਏ ਮੇਰਾ ਵਾਲਟ ਪਿੰਨ ਵਰਤੋ';

  @override
  String get pinDelete => 'ਮਿਟਾਓ';

  @override
  String get scanAutoCapture => 'ਆਟੋ ਕੈਪਚਰ';

  @override
  String get scanCapturingSoon => 'ਹਿਲਾਓ ਨਾ, ਫ਼ੋਟੋ ਲਈ ਜਾ ਰਹੀ ਹੈ…';

  @override
  String get scanKeepSteady => 'ਪੰਨਾ ਮਿਲ ਗਿਆ। ਫ਼ੋਨ ਸਥਿਰ ਰੱਖੋ।';

  @override
  String homeGreeting(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'ਸ਼ੁਭ ਸਵੇਰ',
      'afternoon': 'ਸਤ ਸ੍ਰੀ ਅਕਾਲ',
      'evening': 'ਸ਼ੁਭ ਸ਼ਾਮ',
      'other': 'ਸਤ ਸ੍ਰੀ ਅਕਾਲ',
    });
    return '$_temp0';
  }

  @override
  String homeStatusPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਲੋਕ',
      one: '1 ਵਿਅਕਤੀ',
    );
    return '$_temp0';
  }

  @override
  String get homeBackupOff => 'ਬੈਕਅੱਪ ਬੰਦ';

  @override
  String homeBackedUp(String when) {
    return '$when ਬੈਕਅੱਪ ਹੋਇਆ';
  }

  @override
  String get searchItems => 'ਆਈਟਮਾਂ';

  @override
  String get searchStartHint => 'ਕੋਈ ਸਿਰਲੇਖ ਜਾਂ ਵਿਅਕਤੀ ਦਾ ਨਾਂ ਲਿਖੋ।';

  @override
  String get failureSafeNothingChanged => 'ਤੁਹਾਡੇ ਵਾਲਟ ਵਿੱਚ ਕੁਝ ਨਹੀਂ ਬਦਲਿਆ।';

  @override
  String get failureSafeOriginal => 'ਤੁਹਾਡੀ ਮੂਲ ਫ਼ਾਈਲ ਜਿਵੇਂ ਸੀ ਉਵੇਂ ਹੀ ਹੈ।';

  @override
  String get failureSafeOnPhone => 'ਇਸ ਫ਼ੋਨ \'ਤੇ ਸਭ ਕੁਝ ਹਾਲੇ ਵੀ ਸੁਰੱਖਿਅਤ ਹੈ।';

  @override
  String get failureSafeEncrypted =>
      'ਤੁਹਾਡੇ ਦਸਤਾਵੇਜ਼ ਹਾਲੇ ਵੀ ਇਨਕ੍ਰਿਪਟਡ ਅਤੇ ਸੁਰੱਖਿਅਤ ਹਨ।';

  @override
  String get commonUndo => 'ਅਣਕੀਤਾ ਕਰੋ';

  @override
  String get commonBackToVault => 'ਆਪਣੇ ਵਾਲਟ \'ਤੇ ਵਾਪਸ ਜਾਓ';

  @override
  String get undoPageRemoved => 'ਪੰਨਾ ਹਟਾਇਆ ਗਿਆ';

  @override
  String undoEntryDeleted(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ਫ਼ੋਟੋ ਮਿਟਾਈ ਗਈ',
      'id': 'ਪਛਾਣ ਪੱਤਰ ਮਿਟਾਇਆ ਗਿਆ',
      'signature': 'ਦਸਤਖ਼ਤ ਮਿਟਾਏ ਗਏ',
      'thumbprint': 'ਅੰਗੂਠੇ ਦਾ ਨਿਸ਼ਾਨ ਮਿਟਾਇਆ ਗਿਆ',
      'document': 'ਦਸਤਾਵੇਜ਼ ਮਿਟਾਇਆ ਗਿਆ',
      'other': 'ਆਈਟਮ ਮਿਟਾਈ ਗਈ',
    });
    return '$_temp0';
  }

  @override
  String get exportShareInstead => 'ਇਸਦੀ ਬਜਾਏ ਸਾਂਝਾ ਕਰੋ';

  @override
  String get savedNextAddPerson => 'ਕਿਸੇ ਵਿਅਕਤੀ ਵਿੱਚ ਜੋੜੋ';

  @override
  String get editorNoEdges =>
      'ਪੰਨੇ ਦੇ ਕਿਨਾਰੇ ਨਹੀਂ ਮਿਲੇ। ਕੋਨੇ ਸੈੱਟ ਕਰਨ ਲਈ ਕ੍ਰੌਪ \'ਤੇ ਟੈਪ ਕਰੋ।';

  @override
  String get searchClear => 'ਖੋਜ ਸਾਫ਼ ਕਰੋ';

  @override
  String backupRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਬਦਲਾਵਾਂ ਦਾ ਬੈਕਅੱਪ ਹੋ ਰਿਹਾ ਹੈ…',
      one: '1 ਬਦਲਾਅ ਦਾ ਬੈਕਅੱਪ ਹੋ ਰਿਹਾ ਹੈ…',
      zero: 'ਬੈਕਅੱਪ ਹੋ ਰਿਹਾ ਹੈ…',
    );
    return '$_temp0';
  }

  @override
  String get backupNeedsSignIn =>
      'ਬੈਕਅੱਪ ਰੁਕਿਆ ਹੈ: Google ਵਿੱਚ ਦੁਬਾਰਾ ਸਾਈਨ ਇਨ ਕਰੋ';

  @override
  String backupOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਆਫ਼ਲਾਈਨ। ਆਨਲਾਈਨ ਹੁੰਦੇ ਹੀ $count ਬਦਲਾਵਾਂ ਦਾ ਬੈਕਅੱਪ ਹੋਵੇਗਾ।',
      one: 'ਆਫ਼ਲਾਈਨ। ਆਨਲਾਈਨ ਹੁੰਦੇ ਹੀ 1 ਬਦਲਾਅ ਦਾ ਬੈਕਅੱਪ ਹੋਵੇਗਾ।',
      zero: 'ਆਫ਼ਲਾਈਨ। ਆਨਲਾਈਨ ਹੁੰਦੇ ਹੀ ਬੈਕਅੱਪ ਮੁੜ ਸ਼ੁਰੂ ਹੋਵੇਗਾ।',
    );
    return '$_temp0';
  }

  @override
  String get backupDriveFull => 'ਬੈਕਅੱਪ ਰੁਕਿਆ ਹੈ: ਤੁਹਾਡੀ Google Drive ਭਰ ਗਈ ਹੈ';

  @override
  String get backupKeysChanged =>
      'ਬੈਕਅੱਪ ਰੁਕਿਆ ਹੈ: ਇਸ ਫ਼ੋਨ ਦੀਆਂ ਕੁੰਜੀਆਂ ਅੱਪਡੇਟ ਕਰੋ';

  @override
  String get backupFailed =>
      'ਪਿਛਲਾ ਬੈਕਅੱਪ ਪੂਰਾ ਨਹੀਂ ਹੋਇਆ। ਇਹ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੇਗਾ।';

  @override
  String backupWaitingFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਬਦਲਾਵਾਂ ਦਾ ਬੈਕਅੱਪ ਬਾਕੀ ਹੈ',
      one: '1 ਬਦਲਾਅ ਦਾ ਬੈਕਅੱਪ ਬਾਕੀ ਹੈ',
    );
    return '$_temp0';
  }

  @override
  String backupWaiting(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਬਦਲਾਅ ਬਾਕੀ · ਪਿਛਲਾ ਬੈਕਅੱਪ $when',
      one: '1 ਬਦਲਾਅ ਬਾਕੀ · ਪਿਛਲਾ ਬੈਕਅੱਪ $when',
    );
    return '$_temp0';
  }

  @override
  String get backupNotYet => 'ਹਾਲੇ ਤੱਕ ਬੈਕਅੱਪ ਨਹੀਂ ਹੋਇਆ';

  @override
  String get backupJustNow => 'ਹੁਣੇ ਬੈਕਅੱਪ ਹੋਇਆ';

  @override
  String get exportSavesToDownloads =>
      'ਕਿਸੇ ਇੱਕ \'ਤੇ ਟੈਪ ਕਰੋ, ਫ਼ਾਈਲ ਸਿੱਧੀ ਡਾਊਨਲੋਡਸ ਵਿੱਚ ਸੇਵ ਹੋ ਜਾਵੇਗੀ।';

  @override
  String formSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'formPhoto': 'ਔਨਲਾਈਨ ਫ਼ਾਰਮ ਲਈ ਫ਼ੋਟੋ',
      'formSignature': 'ਔਨਲਾਈਨ ਫ਼ਾਰਮ ਲਈ ਦਸਤਖ਼ਤ',
      'formThumb': 'ਔਨਲਾਈਨ ਫ਼ਾਰਮ ਲਈ ਅੰਗੂਠੇ ਦਾ ਨਿਸ਼ਾਨ',
      'formDeclaration': 'ਔਨਲਾਈਨ ਫ਼ਾਰਮ ਲਈ ਘੋਸ਼ਣਾ',
      'other': 'ਫ਼ਾਰਮ ਦਾ ਆਕਾਰ',
    });
    return '$_temp0';
  }

  @override
  String get exportQuickOriginal => 'ਅਸਲ ਆਕਾਰ';

  @override
  String get exportQuickOriginalHint => 'ਪੂਰੀ ਕੁਆਲਿਟੀ ਵਿੱਚ JPG';

  @override
  String get exportQuickPdf => 'A4 PDF';

  @override
  String get exportQuickPrintHint => 'ਅਸਲ ਆਕਾਰ ਵਿੱਚ ਪ੍ਰਿੰਟ ਲਈ ਤਿਆਰ';

  @override
  String get exportQuickIdPdfHint =>
      'ਅੱਗਾ ਅਤੇ ਪਿੱਛਾ ਇੱਕੋ ਪੰਨੇ \'ਤੇ, ਫ਼ੋਟੋਕਾਪੀ ਵਾਂਗ';

  @override
  String exportQuickDocPdfHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਸਾਰੇ $count ਪੰਨੇ ਇੱਕੋ ਫ਼ਾਈਲ ਵਿੱਚ',
      one: 'ਇੱਕ A4 ਪੰਨਾ',
    );
    return '$_temp0';
  }

  @override
  String get exportMoreOptions => 'ਹੋਰ ਵਿਕਲਪ';

  @override
  String get exportFewerOptions => 'ਘੱਟ ਵਿਕਲਪ';

  @override
  String get exportSavedTitle => 'ਡਾਊਨਲੋਡਸ ਵਿੱਚ ਸੇਵ ਹੋ ਗਿਆ';

  @override
  String get exportSavingToDownloads => 'ਡਾਊਨਲੋਡਸ ਵਿੱਚ ਸੇਵ ਹੋ ਰਿਹਾ ਹੈ…';

  @override
  String get exportSaveFailed => 'ਡਾਊਨਲੋਡਸ ਵਿੱਚ ਸੇਵ ਨਹੀਂ ਹੋ ਸਕਿਆ';

  @override
  String get exportSaveAgain => 'ਦੁਬਾਰਾ ਸੇਵ ਕਰੋ';

  @override
  String get exportInDownloadsUnencrypted =>
      'ਡਾਊਨਲੋਡਸ ਵਾਲੀ ਕਾਪੀ ਐਨਕ੍ਰਿਪਟ ਨਹੀਂ ਹੈ';

  @override
  String get warnPaddedToMinimumSize =>
      'ਪਿਕਸਲ ਆਕਾਰ ਬਿਲਕੁਲ ਮੰਗੇ ਮੁਤਾਬਕ ਹੈ। ਫ਼ਾਰਮ ਦੇ ਘੱਟੋ-ਘੱਟ ਆਕਾਰ ਤੱਕ ਪਹੁੰਚਣ ਲਈ ਕੁਝ ਖਾਲੀ ਬਾਈਟ ਜੋੜੇ ਗਏ ਹਨ।';

  @override
  String get tabHome => 'ਹੋਮ';

  @override
  String get tabPeople => 'ਲੋਕ';

  @override
  String get tabFiles => 'ਫ਼ਾਈਲਾਂ';

  @override
  String get filesSortByName => 'ਨਾਮ ਅਨੁਸਾਰ ਲਗਾਓ';

  @override
  String get filesSortNewest => 'ਨਵੇਂ ਪਹਿਲਾਂ';

  @override
  String addKindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'ਫ਼ੋਟੋ',
      'id': 'ਪਛਾਣ ਪੱਤਰ',
      'document': 'ਦਸਤਾਵੇਜ਼',
      'other': 'ਆਈਟਮ',
    });
    return '$_temp0';
  }

  @override
  String get settingsLockRuleTitle => 'ਫ਼ੋਨ ਲੌਕ ਹੋਣ \'ਤੇ ਲੌਕ ਹੋ ਜਾਂਦਾ ਹੈ';

  @override
  String get settingsLockRuleBody =>
      'ਐਪ ਬਦਲਣ ਜਾਂ dokki ਬੰਦ ਕਰਨ ਨਾਲ ਇਹ ਖੁੱਲ੍ਹਾ ਰਹਿੰਦਾ ਹੈ। ਪਹਿਲਾਂ ਲੌਕ ਕਰਨ ਲਈ ਹੋਮ \'ਤੇ ਹੁਣੇ ਲੌਕ ਕਰੋ \'ਤੇ ਟੈਪ ਕਰੋ।';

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
  String get homeSearch => 'Search';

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
  String get homeAllFiles => 'All files';

  @override
  String get homeBackupTitle => 'Backup';

  @override
  String get homeBackupTurnOn =>
      'Off. Tap to keep a copy in your Google Drive.';

  @override
  String get kitTitle => 'Form kit';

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
  String kitScanNext(String name) {
    return 'Add $name';
  }

  @override
  String get kitDownload => 'Download';

  @override
  String get kitDownloaded => 'Downloaded';

  @override
  String kitDownloadAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Download all $count files that are ready',
      one: 'Download the one file that is ready',
    );
    return '$_temp0';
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
