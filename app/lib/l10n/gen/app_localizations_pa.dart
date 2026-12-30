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
      'ਇਸ ਫ਼ੋਨ ਦਾ ਵਾਲਟ dokki ਦੇ ਡਿਵੈਲਪਮੈਂਟ ਵਰਜ਼ਨ ਨੇ ਬਣਾਇਆ ਸੀ, ਜੋ ਸੁਰੱਖਿਅਤ ਹਾਰਡਵੇਅਰ ਨਹੀਂ ਵਰਤਦਾ। ਰਿਲੀਜ਼ ਕੀਤੀ ਐਪ ਇਸਨੂੰ ਨਹੀਂ ਖੋਲ੍ਹੇਗੀ। ਨਵੇਂ ਸਿਰੇ ਤੋਂ ਸ਼ੁਰੂ ਕਰਨ ਲਈ Android ਸੈਟਿੰਗਾਂ ਵਿੱਚ dokki ਦੀ ਸਟੋਰੇਜ ਸਾਫ਼ ਕਰੋ, ਜਾਂ ਆਪਣੇ Google Drive ਬੈਕਅੱਪ ਤੋਂ ਰੀਸਟੋਰ ਕਰੋ।';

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
  String get onboardingRestoreMyVault => 'ਮੇਰੀਆਂ ਫ਼ਾਈਲਾਂ ਵਾਪਸ ਲਿਆਓ';

  @override
  String get onboardingContinueWithGoogle => 'Google ਨਾਲ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get onboardingGoogleNote =>
      'ਸਭ ਕੁਝ ਇਨਕ੍ਰਿਪਟ ਹੋ ਕੇ ਤੁਹਾਡੀ ਆਪਣੀ Google Drive ਵਿੱਚ ਬੈਕਅੱਪ ਹੁੰਦਾ ਹੈ। ਉਹੀ ਖਾਤਾ ਕਿਸੇ ਵੀ ਫ਼ੋਨ \'ਤੇ ਸਭ ਵਾਪਸ ਲੈ ਆਉਂਦਾ ਹੈ, ਇਸ ਲਈ ਉਸ ਖਾਤੇ ਨੂੰ ਸੁਰੱਖਿਅਤ ਰੱਖੋ।';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return 'ਤੁਹਾਡੀਆਂ ਫ਼ਾਈਲਾਂ ਦਾ ਬੈਕਅੱਪ $account ਵਿੱਚ ਹੈ, $date ਤੋਂ।';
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
      'ਆਪਣਾ ਵਾਲਟ ਦੁਬਾਰਾ ਖੋਲ੍ਹਣ ਲਈ Google ਨਾਲ ਜਾਰੀ ਰੱਖੋ।';

  @override
  String get failureBiometricChangedTitle => 'ਬਾਇਓਮੈਟ੍ਰਿਕ ਬਦਲ ਗਿਆ';

  @override
  String get failureBiometricChangedDetail =>
      'ਇਸ ਫ਼ੋਨ ਦੀਆਂ ਸੁਰੱਖਿਆ ਸੈਟਿੰਗਾਂ ਬਦਲੀਆਂ, ਜਿਸ ਨਾਲ dokki ਦੀ ਕੁੰਜੀ ਹਟ ਗਈ। ਦੁਬਾਰਾ ਸੈੱਟ ਕਰਨ ਲਈ Google ਨਾਲ ਜਾਰੀ ਰੱਖੋ।';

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
      'ਕਿਸੇ ਹੋਰ ਫ਼ੋਨ \'ਤੇ ਪੁਰਾਣੇ dokki ਨੇ ਕੁੰਜੀਆਂ ਬਦਲ ਦਿੱਤੀਆਂ। ਅੱਗੇ ਵਧਣ ਲਈ ਸੈਟਿੰਗਾਂ ਵਿੱਚ ਉਸ ਵਾਲਟ ਦਾ ਪਿੰਨ ਦਾਖਲ ਕਰੋ।';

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
  String get failureNobodyInPictureTitle => 'ਇਸ ਫ਼ੋਟੋ ਵਿੱਚ ਕੋਈ ਨਹੀਂ ਮਿਲਿਆ';

  @override
  String get failureNobodyInPictureDetail =>
      'ਪਿਛੋਕੜ ਲਈ ਅਜਿਹੀ ਫ਼ੋਟੋ ਚਾਹੀਦੀ ਹੈ ਜਿਸ ਵਿੱਚ ਵਿਅਕਤੀ ਦਾ ਚਿਹਰਾ ਅਤੇ ਮੋਢੇ ਦਿਸਣ।';

  @override
  String get failureSyncAuthRequiredTitle => 'ਦੁਬਾਰਾ ਸਾਈਨ ਇਨ ਕਰੋ';

  @override
  String get failureSyncAuthRequiredDetail =>
      'Google Drive ਪਹੁੰਚ ਦੀ ਮਿਆਦ ਖ਼ਤਮ ਹੋ ਗਈ।';

  @override
  String get failureSwitchFilesTitle => 'ਕੁਝ ਫ਼ਾਈਲਾਂ ਸਿਰਫ਼ Drive ਵਿੱਚ ਹਨ';

  @override
  String get failureSwitchFilesDetail =>
      'ਹੁਣੇ ਬੈਕਅੱਪ ਲਓ ਦਬਾਓ ਅਤੇ ਉਨ੍ਹਾਂ ਨੂੰ ਇਸ ਫ਼ੋਨ \'ਤੇ ਡਾਊਨਲੋਡ ਹੋਣ ਦਿਓ, ਫਿਰ ਖਾਤਾ ਬਦਲੋ।';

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
  String get sourcePdf => 'PDF';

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
      'ਇਸ ਫ਼ੋਨ ਦਾ ਸਕ੍ਰੀਨ ਲੌਕ ਬਦਲ ਗਿਆ, ਇਸ ਲਈ Android ਨੇ dokki ਦੀ ਕੁੰਜੀ ਹਟਾ ਦਿੱਤੀ। ਜਿਸ Google ਖਾਤੇ ਵਿੱਚ ਤੁਹਾਡਾ ਬੈਕਅੱਪ ਹੈ, ਉਸੇ ਨਾਲ ਜਾਰੀ ਰੱਖੋ, ਅਤੇ ਸਭ ਕੁਝ ਦੁਬਾਰਾ ਖੁੱਲ੍ਹ ਜਾਵੇਗਾ।';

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
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'original': 'ਅਸਲੀ',
      'magicColor': 'ਮੈਜਿਕ ਕਲਰ',
      'magicCard': 'ਮੈਜਿਕ ਕਲਰ',
      'noShadow': 'ਬਿਨਾਂ ਪਰਛਾਵੇਂ',
      'lighten': 'ਚਮਕਾਓ',
      'grayscale': 'ਗ੍ਰੇਸਕੇਲ',
      'blackAndWhite': 'ਕਾਲਾ ਅਤੇ ਚਿੱਟਾ',
      'boldPrint': 'ਗੂੜ੍ਹੀ ਛਪਾਈ',
      'inkSaver': 'ਘੱਟ ਸਿਆਹੀ',
      'cleanInk': 'ਸਾਫ਼ ਸਿਆਹੀ',
      'blackInk': 'ਕਾਲੀ ਸਿਆਹੀ',
      'blueInk': 'ਨੀਲੀ ਸਿਆਹੀ',
      'sharpen': 'ਸ਼ਾਰਪਨ',
      'auto': 'ਆਟੋ',
      'bright': 'ਚਮਕਦਾਰ',
      'vivid': 'ਗੂੜ੍ਹੇ ਰੰਗ',
      'crisp': 'ਸਪਸ਼ਟ',
      'warm': 'ਨਿੱਘਾ',
      'cool': 'ਠੰਢਾ',
      'monochrome': 'ਕਾਲਾ ਅਤੇ ਚਿੱਟਾ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String editUseOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਸਾਰੇ $count ਪੰਨਿਆਂ \'ਤੇ ਲਗਾਓ',
    );
    return '$_temp0';
  }

  @override
  String get editUseOnBothSides => 'ਦੋਵੇਂ ਪਾਸੇ ਲਗਾਓ';

  @override
  String editOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਸਾਰੇ $count ਪੰਨਿਆਂ \'ਤੇ ਲੱਗਾ ਹੈ',
    );
    return '$_temp0';
  }

  @override
  String get editOnBothSides => 'ਦੋਵੇਂ ਪਾਸੇ ਲੱਗਾ ਹੈ';

  @override
  String get editBefore => 'ਪਹਿਲਾਂ';

  @override
  String get editBeforeHint =>
      'ਤਸਵੀਰ ਪਹਿਲਾਂ ਕਿਹੋ ਜਿਹੀ ਸੀ, ਇਹ ਦੇਖਣ ਲਈ ਦਬਾ ਕੇ ਰੱਖੋ';

  @override
  String get editBackdropSubtitle =>
      'ਵਿਅਕਤੀ ਨੂੰ ਪਛਾਣਦਾ ਹੈ, ਉਹਨਾਂ ਦੇ ਪਿੱਛੇ ਸਭ ਕੁਝ ਹਟਾਉਂਦਾ ਹੈ, ਅਤੇ ਉਸ ਥਾਂ ਤੁਹਾਡਾ ਚੁਣਿਆ ਰੰਗ ਭਰਦਾ ਹੈ। ਇਹ ਫ਼ੋਨ \'ਤੇ ਹੀ ਚੱਲਦਾ ਹੈ; ਫ਼ੋਟੋ ਕਿਤੇ ਵੀ ਅੱਪਲੋਡ ਨਹੀਂ ਹੁੰਦੀ।';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'ਹਲਕਾ ਨੀਲਾ',
      'white': 'ਚਿੱਟਾ',
      'offWhite': 'ਮੱਧਮ ਚਿੱਟਾ',
      'grey': 'ਸਲੇਟੀ',
      'red': 'ਲਾਲ',
      'own': 'ਆਪਣਾ ਰੰਗ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get backdropTouchUp => 'ਮਿਟਾਓ ਜਾਂ ਵਾਪਸ ਲਿਆਓ';

  @override
  String get backdropRemove => 'ਹਟਾਓ';

  @override
  String get backdropWorking => 'ਵਿਅਕਤੀ ਨੂੰ ਲੱਭਿਆ ਜਾ ਰਿਹਾ ਹੈ…';

  @override
  String get brushErase => 'ਮਿਟਾਓ';

  @override
  String get brushRestore => 'ਵਾਪਸ ਲਿਆਓ';

  @override
  String get brushSize => 'ਬੁਰਸ਼ ਦਾ ਆਕਾਰ';

  @override
  String get brushWhole => 'ਪੂਰੀ ਤਸਵੀਰ ਦਿਖਾਓ';

  @override
  String get brushEraseHint =>
      'ਜੋ ਹਟਾਉਣਾ ਹੈ ਉਸ ਉੱਤੇ ਉਂਗਲ ਫੇਰੋ। ਦੋ ਉਂਗਲਾਂ ਨਾਲ ਜ਼ੂਮ ਕਰੋ।';

  @override
  String get brushRestoreHint =>
      'ਜੋ ਰਹਿ ਗਿਆ ਹੈ ਉਸ ਉੱਤੇ ਉਂਗਲ ਫੇਰੋ: ਉਹ ਫਿੱਕਾ ਦਿਸਦਾ ਹੈ। ਦੋ ਉਂਗਲਾਂ ਨਾਲ ਜ਼ੂਮ ਕਰੋ।';

  @override
  String get eraserAll => 'ਸਭ ਕੁਝ';

  @override
  String get eraserAllHint =>
      'ਜੋ ਹਟਾਉਣਾ ਹੈ ਉਸ ਉੱਤੇ ਉਂਗਲ ਫੇਰੋ: ਉੱਥੇ ਸਾਫ਼ ਕਾਗਜ਼ ਆ ਜਾਂਦਾ ਹੈ। ਦੋ ਉਂਗਲਾਂ ਨਾਲ ਜ਼ੂਮ ਕਰੋ।';

  @override
  String get eraserStains => 'ਸਿਰਫ਼ ਦਾਗ਼';

  @override
  String get eraserStainsHint =>
      'ਦਾਗ਼ ਉੱਤੇ ਉਂਗਲ ਫੇਰੋ: ਲਿਖਤ ਰਹਿੰਦੀ ਹੈ, ਬਾਕੀ ਸਾਫ਼ ਹੋ ਜਾਂਦਾ ਹੈ। ਦੋ ਉਂਗਲਾਂ ਨਾਲ ਜ਼ੂਮ ਕਰੋ।';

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
  String get editChipTouchedUp => 'ਕੱਟਆਊਟ ਠੀਕ ਕੀਤਾ';

  @override
  String get editSaving => 'ਸੇਵ ਕਰ ਰਹੇ ਹਾਂ…';

  @override
  String editSavingOf(int done, int total) {
    return '$total ਵਿੱਚੋਂ $done ਸੇਵ ਕਰ ਰਹੇ ਹਾਂ…';
  }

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
      'impression': 'ਨਿਸ਼ਾਨ 30 × 30',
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
      'erase': 'ਮਿਟਾਉਣਾ',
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
      'ਅਗਲਾ ਅਤੇ ਪਿਛਲਾ ਪਾਸਾ ਦੋ JPG ਫ਼ਾਈਲਾਂ ਵਜੋਂ, ਕੰਪ੍ਰੈੱਸ ਕਰਕੇ, ਅਸਲ ਆਕਾਰ ਵਿੱਚ।';

  @override
  String exportImagesHintPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ਪੰਨੇ $count JPG ਫ਼ਾਈਲਾਂ ਵਜੋਂ, ਕੰਪ੍ਰੈੱਸ ਕਰਕੇ, ਅਸਲ ਆਕਾਰ ਵਿੱਚ।',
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
    return '$total ਵਿੱਚੋਂ 1 ਪੰਨਾ · JPG ਜਾਂ PDF';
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
      'ਕੁੰਜੀਆਂ ਫ਼ੋਨ ਦੇ ਸੁਰੱਖਿਅਤ ਹਾਰਡਵੇਅਰ ਵਿੱਚ ਨਹੀਂ, ਸਾਫ਼ਟਵੇਅਰ ਵਿੱਚ ਰੱਖੀਆਂ ਜਾਂਦੀਆਂ ਹਨ। ਇਹ ਬਿਲਡ ਟੈਸਟਿੰਗ ਲਈ ਹੈ, ਅਸਲੀ ਦਸਤਾਵੇਜ਼ਾਂ ਲਈ ਨਹੀਂ।';

  @override
  String get settingsHardwareKeysTitle => 'ਹਾਰਡਵੇਅਰ ਸੁਰੱਖਿਆ ਕੁੰਜੀਆਂ';

  @override
  String get settingsHardwareKeysBody =>
      'ਇਸ ਫ਼ੋਨ ਵਿੱਚ ਤੁਹਾਡੀਆਂ ਫ਼ਾਈਲਾਂ ਦੀ ਕੁੰਜੀ ਇਸ ਦੇ ਸੁਰੱਖਿਅਤ ਹਾਰਡਵੇਅਰ ਵਿੱਚ ਰਹਿੰਦੀ ਹੈ ਅਤੇ ਸਿਰਫ਼ ਤੁਹਾਡੇ ਫਿੰਗਰਪ੍ਰਿੰਟ, ਚਿਹਰੇ ਜਾਂ ਸਕ੍ਰੀਨ ਲੌਕ ਨਾਲ ਖੁੱਲ੍ਹਦੀ ਹੈ।';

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
      'dokki ਕੋਈ ਸਰਵਰ ਨਹੀਂ ਚਲਾਉਂਦਾ: ਸਾਡੇ ਕੋਲ ਕੁਝ ਨਹੀਂ ਆਉਂਦਾ। ਫ਼ਾਈਲਾਂ ਇਸ ਫ਼ੋਨ ਤੋਂ ਸਿਰਫ਼ ਉਦੋਂ ਬਾਹਰ ਜਾਂਦੀਆਂ ਹਨ ਜਦੋਂ ਤੁਸੀਂ ਉਨ੍ਹਾਂ ਨੂੰ ਸਾਂਝਾ ਜਾਂ ਸੇਵ ਕਰਦੇ ਹੋ, ਜਾਂ ਇਨਕ੍ਰਿਪਟ ਹੋ ਕੇ ਤੁਹਾਡੀ ਆਪਣੀ Google Drive ਵਿੱਚ।';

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
  String get syncConnect => 'Google Drive ਵਿੱਚ ਬੈਕਅੱਪ ਲਓ';

  @override
  String get syncConnectBody =>
      'ਹਰ ਚੀਜ਼ ਦੀਆਂ ਇਨਕ੍ਰਿਪਟ ਕਾਪੀਆਂ ਤੁਹਾਡੀ ਆਪਣੀ Drive ਵਿੱਚ ਜਾਂਦੀਆਂ ਹਨ। ਉਹੀ Google ਖਾਤਾ ਕਿਸੇ ਵੀ ਫ਼ੋਨ \'ਤੇ ਸਭ ਵਾਪਸ ਲੈ ਆਉਂਦਾ ਹੈ।';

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
      'ਕਿਸੇ ਹੋਰ ਫ਼ੋਨ \'ਤੇ ਪੁਰਾਣੇ dokki ਨੇ ਇਹ ਬਦਲ ਦਿੱਤੀਆਂ। ਉਸ ਵਾਲਟ ਦਾ ਪਿੰਨ ਦਾਖਲ ਕਰੋ; ਤਦ ਤੱਕ ਬੈਕਅੱਪ ਉਡੀਕ ਕਰਦਾ ਹੈ।';

  @override
  String get syncNow => 'ਹੁਣੇ ਬੈਕਅੱਪ ਲਓ';

  @override
  String get syncDisconnect => 'ਡਿਸਕਨੈਕਟ ਕਰੋ';

  @override
  String get syncDisconnectBody =>
      'ਸੀਲ ਕੀਤਾ ਡਾਟਾ Drive \'ਤੇ ਰਹਿੰਦਾ ਹੈ; ਇਹ ਡਿਵਾਈਸ ਸਿੰਕ ਕਰਨਾ ਬੰਦ ਕਰ ਦਿੰਦੀ ਹੈ।';

  @override
  String get mergeKeysTitle => 'ਇਨਕ੍ਰਿਪਸ਼ਨ ਕੁੰਜੀਆਂ ਅੱਪਡੇਟ ਕਰੋ';

  @override
  String get mergeKeysBody =>
      'ਕਿਸੇ ਹੋਰ ਫ਼ੋਨ ਨੇ ਪੁਰਾਣੇ dokki ਨਾਲ ਵਾਲਟ ਦੀਆਂ ਕੁੰਜੀਆਂ ਬਦਲ ਦਿੱਤੀਆਂ। ਉਸ ਵਾਲਟ ਦਾ ਪਿੰਨ ਨਵੀਆਂ ਕੁੰਜੀਆਂ ਖੋਲ੍ਹਦਾ ਹੈ, ਅਤੇ ਤੁਹਾਡੇ ਫ਼ੋਨ ਦਾ ਲੌਕ ਉਹਨਾਂ ਨੂੰ ਇਸ ਫ਼ੋਨ \'ਤੇ ਸੀਲ ਕਰਦਾ ਹੈ।';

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
      'ਇੱਕ ਨਵੀਂ ਮਾਸਟਰ ਕੁੰਜੀ ਬਣਦੀ ਹੈ ਅਤੇ ਵਾਲਟ ਤੁਰੰਤ ਉਸ \'ਤੇ ਚਲਾ ਜਾਂਦਾ ਹੈ। ਫਿਰ ਤੁਹਾਡੀਆਂ ਫ਼ਾਈਲਾਂ ਪਿਛੋਕੜ ਵਿੱਚ ਉਸ ਵਿੱਚ ਦੁਬਾਰਾ ਲਪੇਟੀਆਂ ਜਾਂਦੀਆਂ ਹਨ (ਉਹਨਾਂ ਦੀ ਸਮੱਗਰੀ ਦੁਬਾਰਾ ਇਨਕ੍ਰਿਪਟ ਨਹੀਂ ਹੁੰਦੀ); ਜਦੋਂ ਤੱਕ ਇਹ ਪੂਰਾ ਨਹੀਂ ਹੁੰਦਾ, ਪੁਰਾਣੀ ਕੁੰਜੀ ਕੰਮ ਕਰਦੀ ਹੈ। ਪਹਿਲਾਂ ਤੁਹਾਡਾ ਫ਼ੋਨ ਆਪਣਾ ਲੌਕ ਖੋਲ੍ਹਣ ਲਈ ਕਹਿੰਦਾ ਹੈ।';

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
  String scanHoldSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'ਕਾਰਡ ਮਿਲ ਗਿਆ। ਸਥਿਰ ਰੱਖੋ ਅਤੇ ਸ਼ਟਰ ਦਬਾਓ।',
      'other': 'ਪੰਨਾ ਮਿਲ ਗਿਆ। ਸਥਿਰ ਰੱਖੋ ਅਤੇ ਸ਼ਟਰ ਦਬਾਓ।',
    });
    return '$_temp0';
  }

  @override
  String scanHintFor(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ਚਿਹਰੇ ਨੂੰ ਫ੍ਰੇਮ ਦੇ ਅੰਦਰ ਲਿਆਓ, ਫਿਰ ਸ਼ਟਰ ਦਬਾਓ।',
      'id': 'ਕਾਰਡ ਨੂੰ ਫ੍ਰੇਮ ਦੇ ਅੰਦਰ ਲਿਆਓ।',
      'signature': 'ਦਸਤਖ਼ਤ ਨੂੰ ਚੌੜੇ ਫ੍ਰੇਮ ਦੇ ਅੰਦਰ ਲਿਆਓ।',
      'thumbprint': 'ਅੰਗੂਠੇ ਦੇ ਨਿਸ਼ਾਨ ਨੂੰ ਚੌੜੇ ਫ੍ਰੇਮ ਦੇ ਅੰਦਰ ਲਿਆਓ।',
      'document': 'ਕੈਮਰਾ ਪੰਨੇ ਵੱਲ ਕਰੋ',
      'other': 'ਤਿਆਰ ਹੋਣ ਉੱਤੇ ਸ਼ਟਰ ਦਬਾਓ।',
    });
    return '$_temp0';
  }

  @override
  String get scanElse => 'ਕੁਝ ਹੋਰ ਹੈ? ਉੱਪਰੋਂ ਚੁਣੋ।';

  @override
  String get scanFrontFirst => 'ਪਹਿਲਾਂ ਅਗਲਾ ਪਾਸਾ, ਫਿਰ ਪਿਛਲਾ।';

  @override
  String get scanBackTitle => 'ਹੁਣ ਪਿਛਲਾ ਪਾਸਾ';

  @override
  String get scanBackHint => 'ਕਾਰਡ ਨੂੰ ਪਲਟੋ ਅਤੇ ਫ੍ਰੇਮ ਦੇ ਅੰਦਰ ਲਿਆਓ।';

  @override
  String get scanFrontOnly => 'ਸਿਰਫ਼ ਅਗਲਾ';

  @override
  String get scanSeveral => 'ਕਈ ਪੰਨੇ';

  @override
  String scanNextPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਪੰਨੇ ਹੋ ਗਏ। ਹੁਣ ਅਗਲਾ ਪੰਨਾ ਦਿਖਾਓ।',
      one: '1 ਪੰਨਾ ਹੋ ਗਿਆ। ਹੁਣ ਅਗਲਾ ਪੰਨਾ ਦਿਖਾਓ।',
    );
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
  String scanKeepSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'ਕਾਰਡ ਮਿਲ ਗਿਆ। ਫ਼ੋਨ ਸਥਿਰ ਰੱਖੋ।',
      'other': 'ਪੰਨਾ ਮਿਲ ਗਿਆ। ਫ਼ੋਨ ਸਥਿਰ ਰੱਖੋ।',
    });
    return '$_temp0';
  }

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
  String get savedNextKit => 'ਫ਼ਾਰਮ ਕਿੱਟ ਵਿੱਚ ਰੱਖੋ';

  @override
  String get editorNoEdges =>
      'ਪੰਨੇ ਦੇ ਕਿਨਾਰੇ ਨਹੀਂ ਮਿਲੇ। ਕੋਨੇ ਸੈੱਟ ਕਰਨ ਲਈ ਕ੍ਰੌਪ \'ਤੇ ਟੈਪ ਕਰੋ।';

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
      'photoPassport': 'ਪਾਸਪੋਰਟ ਆਕਾਰ, ਜ਼ਿਆਦਾਤਰ ਫ਼ਾਰਮ',
      'photoBank': 'ਬੈਂਕ ਪ੍ਰੀਖਿਆਵਾਂ',
      'photoPan': 'ਪੈਨ ਕਾਰਡ',
      'photoVisa': 'ਵੀਜ਼ਾ, 2 × 2 ਇੰਚ',
      'photoPostcard': 'ਪੋਸਟਕਾਰਡ, 4 × 6 ਇੰਚ',
      'signBox': 'ਜ਼ਿਆਦਾਤਰ ਫ਼ਾਰਮ',
      'signBank': 'ਬੈਂਕ ਪ੍ਰੀਖਿਆਵਾਂ',
      'signWide': 'SSC',
      'signPan': 'ਪੈਨ ਕਾਰਡ',
      'thumbBox': 'ਜ਼ਿਆਦਾਤਰ ਫ਼ਾਰਮ',
      'thumbBank': 'ਬੈਂਕ ਪ੍ਰੀਖਿਆਵਾਂ',
      'declaration': 'ਹੱਥ ਨਾਲ ਲਿਖੀ ਘੋਸ਼ਣਾ',
      'custom': 'ਮੇਰਾ ਆਪਣਾ ਆਕਾਰ',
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
  String get searchHome => 'ਕਾਗ਼ਜ਼ ਅਤੇ ਲੋਕ ਖੋਜੋ';

  @override
  String get searchFiles => 'ਫ਼ਾਈਲਾਂ ਖੋਜੋ';

  @override
  String get searchPeople => 'ਲੋਕ ਖੋਜੋ';

  @override
  String get searchSettings => 'ਸੈਟਿੰਗਾਂ ਖੋਜੋ';

  @override
  String settingsWords(String setting) {
    String _temp0 = intl.Intl.selectLogic(setting, {
      'profile': 'ਪ੍ਰੋਫ਼ਾਈਲ, ਮੈਂ, ਮੇਰਾ ਨਾਮ, ਮੇਰੀ ਫ਼ੋਟੋ, ਖਾਤਾ',
      'kit': 'ਫ਼ਾਰਮ ਕਿੱਟ, ਫ਼ੋਟੋ, ਦਸਤਖ਼ਤ, ਅੰਗੂਠਾ, ਮਾਰਕਸ਼ੀਟ, ਡਾਊਨਲੋਡ',
      'backup': 'ਬੈਕਅੱਪ, ਵਾਪਸ ਲਿਆਉਣਾ, ਗੂਗਲ ਡਰਾਈਵ, ਖਾਤਾ, ਸਾਈਨ ਇਨ, ਨਵਾਂ ਫ਼ੋਨ',
      'phones': 'ਹੋਰ ਫ਼ੋਨ, ਪੁਰਾਣਾ ਫ਼ੋਨ, ਗੁਆਚਿਆ ਫ਼ੋਨ, ਡਿਵਾਈਸ, ਹਟਾਓ',
      'language': 'ਭਾਸ਼ਾ, ਅਨੁਵਾਦ',
      'sounds': 'ਆਵਾਜ਼, ਧੁਨੀ, ਮਿਊਟ, ਬੰਦ',
      'share': 'ਸਾਂਝਾ, ਸ਼ੇਅਰ, ਦੋਸਤ, ਭੇਜੋ, ਪਲੇ ਸਟੋਰ, ਲਿੰਕ',
      'lock': 'ਲੌਕ, ਅਨਲੌਕ, ਪਾਸਵਰਡ, ਪਿੰਨ, ਫਿੰਗਰਪ੍ਰਿੰਟ, ਚਿਹਰਾ',
      'keys': 'ਇਨਕ੍ਰਿਪਸ਼ਨ, ਕੁੰਜੀ, ਸੁਰੱਖਿਆ',
      'storage': 'ਸਟੋਰੇਜ, ਥਾਂ, ਸਾਈਜ਼, ਮੈਮੋਰੀ, ਖਾਲੀ',
      'other': 'ਬਾਰੇ, ਪਰਦੇਦਾਰੀ, ਵਰਜਨ, ਡੀਵਾਈਸ, ਮਦਦ',
    });
    return '$_temp0';
  }

  @override
  String get settingsProfileAdd => 'ਆਪਣਾ ਨਾਮ ਅਤੇ ਫ਼ੋਟੋ ਜੋੜੋ';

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
  String get onboardingHeadline => 'ਹਰ ਫ਼ਾਰਮ ਤਿਆਰ,\nਬੱਸ ਇੱਕ ਟੈਪ ਵਿੱਚ';

  @override
  String get onboardingPitch =>
      'ਤੁਹਾਡੀ ਫ਼ੋਟੋ, ਦਸਤਖ਼ਤ, ਅੰਗੂਠੇ ਦਾ ਨਿਸ਼ਾਨ, ਪਛਾਣ ਪੱਤਰ ਅਤੇ ਮਾਰਕਸ਼ੀਟਾਂ, ਠੀਕ ਉਸੇ ਆਕਾਰ ਵਿੱਚ ਜੋ ਹਰ ਫ਼ਾਰਮ ਮੰਗਦਾ ਹੈ।';

  @override
  String get onboardingWelcomeBack => 'ਮੁੜ ਜੀ ਆਇਆਂ ਨੂੰ';

  @override
  String get onboardingSigningIn => 'ਸਾਈਨ ਇਨ ਹੋ ਰਿਹਾ ਹੈ…';

  @override
  String get onboardingPreparing => 'dokki ਤਿਆਰ ਹੋ ਰਿਹਾ ਹੈ…';

  @override
  String get onboardingRestoring => 'ਤੁਹਾਡੀਆਂ ਫ਼ਾਈਲਾਂ ਵਾਪਸ ਆ ਰਹੀਆਂ ਹਨ…';

  @override
  String get onboardingOldBackupNote =>
      'ਇਹ ਬੈਕਅੱਪ ਪੁਰਾਣੇ dokki ਨਾਲ ਬਣਿਆ ਸੀ। ਉਦੋਂ ਤੁਸੀਂ ਜੋ ਪਿੰਨ ਚੁਣਿਆ ਸੀ, ਉਹੀ ਇਸਨੂੰ ਖੋਲ੍ਹਦਾ ਹੈ।';

  @override
  String get onboardingOtherAccount => 'ਹੋਰ Google ਖਾਤਾ ਚੁਣੋ';

  @override
  String get setupTitle => 'ਤੁਹਾਡੀ ਫ਼ੋਟੋ ਅਤੇ ਕਾਗ਼ਜ਼';

  @override
  String get setupBody =>
      'ਫ਼ਾਰਮ ਜੋ ਮੰਗਦੇ ਹਨ, ਉਹ ਜੋੜੋ। ਅਗਲੀ ਵਾਰ ਇੱਕ ਟੈਪ ਵਿੱਚ ਮਿਲੇਗਾ। ਕੁਝ ਵੀ ਛੱਡ ਕੇ ਬਾਅਦ ਵਿੱਚ ਜੋੜ ਸਕਦੇ ਹੋ।';

  @override
  String get setupSkip => 'ਹੁਣ ਲਈ ਛੱਡੋ';

  @override
  String get unlockNoBackup =>
      'ਉਸ ਖਾਤੇ ਵਿੱਚ dokki ਦਾ ਕੋਈ ਬੈਕਅੱਪ ਨਹੀਂ ਹੈ। ਉਹ Google ਖਾਤਾ ਚੁਣੋ ਜਿਸ ਵਿੱਚ ਤੁਹਾਡਾ ਬੈਕਅੱਪ ਹੈ।';

  @override
  String get settingsApp => 'ਐਪ';

  @override
  String get settingsSounds => 'ਆਵਾਜ਼ਾਂ';

  @override
  String get settingsSoundsBody =>
      'ਛੋਟੀਆਂ ਅਤੇ ਧੀਮੀਆਂ। ਫ਼ੋਨ ਸਾਈਲੈਂਟ ਹੋਵੇ ਤਾਂ ਇਹ ਵੀ ਚੁੱਪ ਰਹਿੰਦੀਆਂ ਹਨ।';

  @override
  String get settingsShareApp => 'dokki ਸਾਂਝਾ ਕਰੋ';

  @override
  String get settingsShareAppBody => 'ਕਿਸੇ ਦੋਸਤ ਨੂੰ ਐਪ ਦਾ ਲਿੰਕ ਭੇਜੋ';

  @override
  String get syncRestoreNote =>
      'ਨਵੇਂ ਫ਼ੋਨ \'ਤੇ ਸਭ ਕੁਝ ਵਾਪਸ ਲੈਣ ਲਈ ਇਸੇ Google ਖਾਤੇ ਨਾਲ ਸਾਈਨ ਇਨ ਕਰੋ। ਹੋਰ ਕੁਝ ਨਹੀਂ ਚਾਹੀਦਾ, ਇਸ ਲਈ ਇਸ ਖਾਤੇ ਨੂੰ ਸੁਰੱਖਿਅਤ ਰੱਖੋ।';

  @override
  String get backupPhonesTitle => 'ਇਸ ਬੈਕਅੱਪ ਦੇ ਹੋਰ ਫ਼ੋਨ';

  @override
  String backupPhonesNote(int days) {
    return 'ਤੁਸੀਂ ਜਿਹੜੀਆਂ ਫ਼ਾਈਲਾਂ ਮਿਟਾਉਂਦੇ ਹੋ, ਉਹ $days ਦਿਨਾਂ ਬਾਅਦ Google Drive ਤੋਂ ਵੀ ਮਿਟ ਜਾਂਦੀਆਂ ਹਨ, ਪਰ ਉਦੋਂ ਹੀ ਜਦੋਂ ਇੱਥੇ ਦਿਸਦੇ ਹਰ ਫ਼ੋਨ ਤੋਂ ਵੀ ਉਹ ਮਿਟ ਚੁੱਕੀਆਂ ਹੋਣ। ਜਿਹੜਾ ਫ਼ੋਨ ਤੁਸੀਂ ਹੁਣ ਨਹੀਂ ਵਰਤਦੇ, ਉਸਨੂੰ ਹਟਾਓ।';
  }

  @override
  String backupPhoneLast(String when) {
    return 'ਪਿਛਲਾ ਬਦਲਾਅ: $when';
  }

  @override
  String get backupPhoneRemoveTitle => 'ਇਹ ਫ਼ੋਨ ਹਟਾਉਣਾ ਹੈ?';

  @override
  String get backupPhoneRemoveBody =>
      'ਸਿਰਫ਼ ਉਹੀ ਫ਼ੋਨ ਹਟਾਓ ਜਿਹੜਾ ਤੁਸੀਂ ਹੁਣ ਨਹੀਂ ਵਰਤਦੇ। ਫਿਰ ਤੁਹਾਡੀਆਂ ਮਿਟਾਈਆਂ ਫ਼ਾਈਲਾਂ ਉਸਦੀ ਉਡੀਕ ਕੀਤੇ ਬਿਨਾਂ Google Drive ਤੋਂ ਮਿਟ ਜਾਣਗੀਆਂ। ਉਸ ਫ਼ੋਨ \'ਤੇ ਕੁਝ ਨਹੀਂ ਮਿਟੇਗਾ, ਅਤੇ ਜੇ ਉਹ ਦੁਬਾਰਾ ਬੈਕਅੱਪ ਕਰੇ ਤਾਂ ਇਸ ਸੂਚੀ ਵਿੱਚ ਵਾਪਸ ਆ ਜਾਵੇਗਾ।';

  @override
  String get backupPhoneRemoved => 'ਫ਼ੋਨ ਹਟਾ ਦਿੱਤਾ';

  @override
  String homeHello(String name) {
    return 'ਹੈਲੋ, $name';
  }

  @override
  String get homeQuestion => 'ਅੱਜ ਕਿਹੜਾ ਫ਼ਾਰਮ ਭਰ ਰਹੇ ਹੋ?';

  @override
  String get homeMe => 'ਮੇਰਾ ਪੰਨਾ';

  @override
  String get homeAddFamily => 'ਪਰਿਵਾਰ ਦੇ ਕਾਗ਼ਜ਼ ਵੀ ਇੱਥੇ ਹੀ ਰੱਖੋ';

  @override
  String get homeRecent => 'ਹਾਲੀਆ';

  @override
  String get toolsTitle => 'ਟੂਲ';

  @override
  String toolName(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'ਇੱਕ PDF',
      'sign': 'ਸਵੈ-ਤਸਦੀਕ',
      'hide': 'ਵੇਰਵੇ ਲੁਕਾਓ',
      'named': 'ਫ਼ੋਟੋ ਉੱਤੇ ਨਾਮ',
      'other': 'ਟੂਲ',
    });
    return '$_temp0';
  }

  @override
  String toolBody(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'ਕਈ ਕਾਗ਼ਜ਼ ਇੱਕ ਫ਼ਾਈਲ ਵਿੱਚ',
      'sign': 'ਕਾਪੀ ਉੱਤੇ ਤੁਹਾਡੇ ਦਸਤਖ਼ਤ',
      'hide': 'ਕਾਪੀ ਉੱਤੇ ਨੰਬਰ ਢਕੋ',
      'named': 'ਤਾਰੀਖ਼ ਨਾਲ, ਜਿਵੇਂ ਫ਼ਾਰਮ ਮੰਗੇ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get copyOpen => 'ਕਾਪੀ ਉੱਤੇ ਦਸਤਖ਼ਤ ਜਾਂ ਨਿਸ਼ਾਨ ਲਗਾਓ';

  @override
  String get copyOpenBody => 'ਸਵੈ-ਤਸਦੀਕ, “Only for KYC”, ਜਾਂ ਨੰਬਰ ਲੁਕਿਆ';

  @override
  String get copyOpenPhoto => 'ਇਸ ਉੱਤੇ ਨਾਮ, ਤਾਰੀਖ਼ ਜਾਂ ਦਸਤਖ਼ਤ';

  @override
  String get copyOpenPhotoBody => 'ਕੁਝ ਪ੍ਰੀਖਿਆਵਾਂ ਇਹ ਫ਼ੋਟੋ ਉੱਤੇ ਮੰਗਦੀਆਂ ਹਨ';

  @override
  String get copyPickPapers => 'ਕਿਹੜੇ ਕਾਗ਼ਜ਼?';

  @override
  String get copyPickPaper => 'ਕਿਹੜਾ ਕਾਗ਼ਜ਼?';

  @override
  String get copyPickPhoto => 'ਕਿਹੜੀ ਫ਼ੋਟੋ?';

  @override
  String get copyPickOrder => 'ਜਿਸ ਤਰਤੀਬ ਵਿੱਚ ਚਾਹੀਦੇ ਹਨ, ਉਸੇ ਵਿੱਚ ਛੂਹੋ।';

  @override
  String copyContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਅੱਗੇ ਵਧੋ ($count)',
      zero: 'ਅੱਗੇ ਵਧੋ',
    );
    return '$_temp0';
  }

  @override
  String get copyKept => 'ਇਹ ਸਿਰਫ਼ ਕਾਪੀ ਹੈ: ਅਸਲ ਉਵੇਂ ਹੀ ਰਹੇਗਾ';

  @override
  String get copyFileName => 'ਫ਼ਾਈਲ ਦਾ ਨਾਮ';

  @override
  String get copySeveral => 'ਕਈ ਕਾਗ਼ਜ਼';

  @override
  String copyTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'sign': 'ਦਸਤਖ਼ਤ',
      'purpose': 'ਸਿਰਫ਼ ਇਸ ਲਈ…',
      'hide': 'ਲੁਕਾਓ',
      'add': 'ਕਾਗ਼ਜ਼ ਜੋੜੋ',
      'named': 'ਨਾਮ, ਤਾਰੀਖ਼',
      'under': 'ਦਸਤਖ਼ਤ',
      'other': 'ਟੂਲ',
    });
    return '$_temp0';
  }

  @override
  String copyPurpose(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {
      'kyc': 'KYC',
      'bank': 'ਬੈਂਕ ਖਾਤਾ',
      'sim': 'ਸਿਮ ਕਾਰਡ',
      'exam': 'ਪ੍ਰੀਖਿਆ ਫ਼ਾਰਮ',
      'job': 'ਨੌਕਰੀ ਦੀ ਅਰਜ਼ੀ',
      'loan': 'ਕਰਜ਼ਾ',
      'other': 'ਹੋਰ',
    });
    return '$_temp0';
  }

  @override
  String get copyPurposeOwn => 'ਆਪਣੇ ਸ਼ਬਦ…';

  @override
  String get copyPurposeTitle => 'ਇਹ ਕਾਪੀ ਕਿਸ ਲਈ ਹੈ?';

  @override
  String get copyPurposeField => 'ਪੂਰੀ ਕਾਪੀ ਉੱਤੇ ਲਿਖਿਆ ਜਾਵੇਗਾ';

  @override
  String get copyWhichSignature => 'ਕਾਪੀ ਉੱਤੇ ਕਿਹੜਾ ਲਗਾਉਣਾ ਹੈ?';

  @override
  String get copyOtherSignature => 'ਹੋਰ ਦਸਤਖ਼ਤ';

  @override
  String get copyEditWords => 'ਸ਼ਬਦ ਬਦਲੋ';

  @override
  String get copyStampWords => 'ਦਸਤਖ਼ਤ ਦੇ ਹੇਠਾਂ';

  @override
  String get copyNameField => 'ਪੂਰਾ ਨਾਮ';

  @override
  String get copyNameTitle => 'ਨਾਮ, ਜਿਵੇਂ ਕਾਗ਼ਜ਼ਾਂ ਉੱਤੇ ਹੈ';

  @override
  String get copyNameAdd => 'ਨਾਮ ਜੋੜੋ';

  @override
  String get copyNameChange => 'ਨਾਮ ਬਦਲੋ';

  @override
  String get copyDateChange => 'ਤਾਰੀਖ਼ ਬਦਲੋ';

  @override
  String get copyStampHere => 'ਇਸ ਪੰਨੇ ਉੱਤੇ ਦਸਤਖ਼ਤ';

  @override
  String get copyStamp => 'ਪੰਨੇ ਉੱਤੇ ਦਸਤਖ਼ਤ';

  @override
  String get copyStampHint => 'ਖਿੱਚ ਕੇ ਹਿਲਾਓ';

  @override
  String get copyStampUp => 'ਉੱਪਰ ਲਿਜਾਓ';

  @override
  String get copyStampDown => 'ਹੇਠਾਂ ਲਿਜਾਓ';

  @override
  String get copyStampOff => 'ਇਸ ਪੰਨੇ ਤੋਂ ਹਟਾਓ';

  @override
  String get copyHideTitle => 'ਵੇਰਵੇ ਲੁਕਾਓ';

  @override
  String get copyHideHint =>
      'ਜੋ ਕਿਸੇ ਨੂੰ ਨਹੀਂ ਦਿਸਣਾ ਚਾਹੀਦਾ, ਉਸ ਉੱਤੇ ਉਂਗਲ ਫੇਰੋ: ਉਹ ਕਾਪੀ ਵਿੱਚ ਹੋਵੇਗਾ ਹੀ ਨਹੀਂ। ਦੋ ਉਂਗਲਾਂ ਨਾਲ ਜ਼ੂਮ ਕਰੋ।';

  @override
  String get copyHideDigits => 'ਪਹਿਲੇ 8 ਅੰਕ ਲੁਕਾਓ';

  @override
  String get copyHideTap =>
      'ਨਿਸ਼ਾਨ ਲੱਗੀ ਲਾਈਨ ਨੂੰ ਢਕਣ ਲਈ ਉਸ ਉੱਤੇ ਟੈਪ ਕਰੋ, ਜਾਂ ਕਿਸੇ ਵੀ ਚੀਜ਼ ਉੱਤੇ ਉਂਗਲ ਫੇਰੋ: ਉਹ ਕਾਪੀ ਵਿੱਚ ਹੋਵੇਗੀ ਹੀ ਨਹੀਂ।';

  @override
  String get copyHideRemove => 'ਇਹ ਪੱਟੀ ਹਟਾਓ';

  @override
  String get copyHideDiscard => 'ਤੁਸੀਂ ਜੋ ਲੁਕਾਇਆ ਹੈ, ਉਹ ਨਹੀਂ ਰਹੇਗਾ।';

  @override
  String get copyLeaveTitle => 'ਕਾਪੀ ਲਏ ਬਿਨਾਂ ਜਾਣਾ ਹੈ?';

  @override
  String get closeUpOpen => 'ਨੇੜਿਓਂ ਦੇਖੋ';

  @override
  String get closeUpHint => 'ਦੋ ਉਂਗਲਾਂ ਜਾਂ ਡਬਲ ਟੈਪ ਨਾਲ ਜ਼ੂਮ ਕਰੋ';

  @override
  String get intakeTitle => 'dokki ਵਿੱਚ ਇਸ ਰੂਪ ਵਿੱਚ ਜੋੜੋ';

  @override
  String intakeWhichPages(int most) {
    String _temp0 = intl.Intl.pluralLogic(
      most,
      locale: localeName,
      other: 'ਕਿਹੜੇ ਪੰਨੇ?',
      one: 'ਕਿਹੜਾ ਪੰਨਾ?',
    );
    return '$_temp0';
  }

  @override
  String intakeSome(int count, int total) {
    return '$total ਵਿੱਚੋਂ $count';
  }

  @override
  String get intakeNone => 'ਕੋਈ ਨਹੀਂ';

  @override
  String intakeAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਪੰਨੇ ਜੋੜੋ',
      one: '1 ਪੰਨਾ ਜੋੜੋ',
    );
    return '$_temp0';
  }

  @override
  String get intakeLocked => 'ਇਹ PDF ਲੌਕ ਹੈ';

  @override
  String get intakePassword => 'ਪਾਸਵਰਡ';

  @override
  String get intakePasswordHint =>
      'ਈ-ਆਧਾਰ: ਨਾਂ ਦੇ ਪਹਿਲੇ ਚਾਰ ਅੱਖਰ (ਅੰਗਰੇਜ਼ੀ ਦੇ ਵੱਡੇ ਅੱਖਰਾਂ ਵਿੱਚ) ਅਤੇ ਜਨਮ ਦਾ ਸਾਲ, ਜਿਵੇਂ RAVI1990।\nਈ-ਪੈਨ: ਜਨਮ ਮਿਤੀ, ਜਿਵੇਂ 05081990।';

  @override
  String get intakeWrongPassword => 'ਇਸ ਪਾਸਵਰਡ ਨਾਲ ਨਹੀਂ ਖੁੱਲ੍ਹਿਆ।';

  @override
  String get intakeOpen => 'ਖੋਲ੍ਹੋ';

  @override
  String get intakeRefused => 'ਇਹ ਫ਼ਾਈਲ ਜੋੜੀ ਨਹੀਂ ਜਾ ਸਕਦੀ';

  @override
  String intakeProblem(String problem) {
    String _temp0 = intl.Intl.selectLogic(problem, {
      'otherLock':
          'ਇਹ PDF ਪਾਸਵਰਡ ਨਾਲ ਨਹੀਂ, ਸਿਰਫ਼ ਉਸੇ ਐਪ ਜਾਂ ਸਰਟੀਫ਼ਿਕੇਟ ਨਾਲ ਖੁੱਲ੍ਹਦੀ ਹੈ ਜਿਸ ਲਈ ਬਣੀ ਹੈ।',
      'unsupported':
          'dokki ਤਸਵੀਰਾਂ ਅਤੇ PDF ਲੈਂਦਾ ਹੈ। ਇਹ ਦੋਵਾਂ ਵਿੱਚੋਂ ਕੁਝ ਨਹੀਂ।',
      'unreadable': 'ਇਹ ਖਰਾਬ ਹੈ, ਜਾਂ ਇਸ ਫ਼ੋਨ ਲਈ ਬਹੁਤ ਭਾਰੀ ਹੈ।',
      'tooLarge': 'ਇਹ 200 MB ਤੋਂ ਵੱਡੀ ਹੈ।',
      'gone':
          'ਦੂਜੀ ਐਪ ਨੇ ਫ਼ਾਈਲ ਨਹੀਂ ਦਿੱਤੀ। ਪਹਿਲਾਂ ਇਸਨੂੰ ਫ਼ੋਨ ਵਿੱਚ ਸੇਵ ਕਰੋ, ਫਿਰ ਉੱਥੋਂ ਜੋੜੋ।',
      'other': 'ਇਸਨੂੰ ਪੜ੍ਹਿਆ ਨਹੀਂ ਜਾ ਸਕਿਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।',
    });
    return '$_temp0';
  }

  @override
  String get intakeNext => 'ਨਵੀਂ ਫ਼ਾਈਲ ਇਸ ਤੋਂ ਬਾਅਦ ਆਵੇਗੀ।';

  @override
  String get homeAllFiles => 'ਸਾਰੀਆਂ ਫ਼ਾਈਲਾਂ';

  @override
  String get homeBackupTitle => 'ਬੈਕਅੱਪ';

  @override
  String get homeBackupTurnOn =>
      'ਬੰਦ ਹੈ। ਆਪਣੀ Google Drive ਵਿੱਚ ਕਾਪੀ ਰੱਖਣ ਲਈ ਟੈਪ ਕਰੋ।';

  @override
  String get kitTitle => 'ਫ਼ਾਰਮ ਕਿੱਟ';

  @override
  String get kitSeeAll => 'ਸਭ ਵੇਖੋ';

  @override
  String get kitSetUp => 'ਸੈੱਟ ਕਰੋ';

  @override
  String kitOf(String name) {
    return '$name ਦੀ ਫ਼ਾਰਮ ਕਿੱਟ';
  }

  @override
  String get kitBody =>
      'ਫ਼ਾਰਮਾਂ ਵਿੱਚ ਉਹੀ ਜਾਂਦਾ ਹੈ ਜੋ ਤੁਸੀਂ ਇੱਥੇ ਰੱਖਦੇ ਹੋ। ਹਰ ਇੱਕ ਵੱਖਰੀ ਫ਼ਾਈਲ ਵਜੋਂ ਡਾਊਨਲੋਡ ਹੁੰਦਾ ਹੈ।';

  @override
  String kitSlotName(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'ਪਾਸਪੋਰਟ ਫ਼ੋਟੋ',
      'signature': 'ਦਸਤਖ਼ਤ',
      'thumb': 'ਅੰਗੂਠੇ ਦਾ ਨਿਸ਼ਾਨ',
      'id': 'ਪਛਾਣ ਪੱਤਰ',
      'marks10': '10ਵੀਂ ਦੀ ਮਾਰਕਸ਼ੀਟ',
      'marks12': '12ਵੀਂ ਦੀ ਮਾਰਕਸ਼ੀਟ',
      'certificate': 'ਸਰਟੀਫਿਕੇਟ',
      'other': 'ਆਈਟਮ',
    });
    return '$_temp0';
  }

  @override
  String kitSlotShort(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'ਫ਼ੋਟੋ',
      'signature': 'ਦਸਤਖ਼ਤ',
      'thumb': 'ਅੰਗੂਠਾ',
      'id': 'ਆਈਡੀ',
      'marks10': '10ਵੀਂ',
      'marks12': '12ਵੀਂ',
      'certificate': 'ਸਰਟੀਫਿਕੇਟ',
      'other': 'ਆਈਟਮ',
    });
    return '$_temp0';
  }

  @override
  String kitSlotTip(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'ਸਾਦੀ, ਹਲਕੀ ਕੰਧ ਅੱਗੇ, ਇੱਕਸਾਰ ਰੌਸ਼ਨੀ ਵਿੱਚ ਖੜ੍ਹੋ।',
      'signature': 'ਸਾਦੇ ਚਿੱਟੇ ਕਾਗ਼ਜ਼ ਉੱਤੇ ਗੂੜ੍ਹੇ ਪੈੱਨ ਨਾਲ ਦਸਤਖ਼ਤ ਕਰੋ।',
      'thumb': 'ਖੱਬੇ ਅੰਗੂਠੇ ਉੱਤੇ ਸਿਆਹੀ ਲਾ ਕੇ ਚਿੱਟੇ ਕਾਗ਼ਜ਼ ਉੱਤੇ ਦਬਾਓ।',
      'id': 'ਆਧਾਰ, ਪੈਨ ਜਾਂ ਵੋਟਰ ਕਾਰਡ, ਅੱਗਾ ਅਤੇ ਪਿੱਛਾ।',
      'marks10': 'ਸਿੱਧਾ ਵਿਛਾਓ। ਕਿਨਾਰੇ dokki ਲੱਭ ਲੈਂਦਾ ਹੈ।',
      'marks12': 'ਸਿੱਧਾ ਵਿਛਾਓ। ਕਿਨਾਰੇ dokki ਲੱਭ ਲੈਂਦਾ ਹੈ।',
      'certificate': 'ਡਿਗਰੀ, ਜਾਤੀ, ਆਮਦਨ ਜਾਂ ਰਿਹਾਇਸ਼ ਦਾ ਸਰਟੀਫਿਕੇਟ।',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String kitBarReady(String name) {
    return '$name: ਤਿਆਰ';
  }

  @override
  String kitBarMissing(String name) {
    return '$name: ਹਾਲੇ ਨਹੀਂ ਜੋੜਿਆ';
  }

  @override
  String kitProgress(int ready, int total, String next) {
    return '$total ਵਿੱਚੋਂ $ready ਤਿਆਰ। ਅਗਲਾ: $next';
  }

  @override
  String kitReady(int ready, int total) {
    return '$total ਵਿੱਚੋਂ $ready ਤਿਆਰ';
  }

  @override
  String get kitComplete => 'ਫ਼ਾਰਮ ਲਈ ਲੋੜੀਂਦਾ ਸਭ ਕੁਝ ਤਿਆਰ ਹੈ';

  @override
  String get kitPrevious => 'ਪਿਛਲਾ';

  @override
  String get kitNext => 'ਅਗਲਾ';

  @override
  String get kitScan => 'ਹੁਣੇ ਸਕੈਨ ਕਰੋ';

  @override
  String get kitChoose => 'ਚੁਣੋ';

  @override
  String get kitChooseBody => 'ਤੁਹਾਡੇ ਫ਼ਾਰਮਾਂ ਵਿੱਚ ਕਿਹੜਾ ਜਾਵੇ?';

  @override
  String get kitChooseFiles => 'dokki ਵਿੱਚ ਪਹਿਲਾਂ ਤੋਂ';

  @override
  String get kitChooseAll => 'ਸਾਰੀਆਂ ਫ਼ਾਈਲਾਂ ਵਿਖਾਓ';

  @override
  String kitPut(String name) {
    return 'ਫ਼ਾਰਮ ਕਿੱਟ ਵਿੱਚ ਰੱਖਿਆ: $name';
  }

  @override
  String get kitChange => 'ਹੋਰ ਚੁਣੋ';

  @override
  String get kitTakeOut => 'ਕਿੱਟ ਵਿੱਚੋਂ ਕੱਢੋ';

  @override
  String get kitTakenOut =>
      'ਕਿੱਟ ਵਿੱਚੋਂ ਕੱਢ ਦਿੱਤਾ। ਇਹ ਤੁਹਾਡੀਆਂ ਫ਼ਾਈਲਾਂ ਵਿੱਚ ਅਜੇ ਵੀ ਹੈ।';

  @override
  String get kitUse => 'ਮੇਰੀ ਫ਼ਾਰਮ ਕਿੱਟ ਵਿੱਚ ਰੱਖੋ';

  @override
  String kitUseFor(String name) {
    return '$name ਦੀ ਫ਼ਾਰਮ ਕਿੱਟ ਵਿੱਚ ਰੱਖੋ';
  }

  @override
  String get kitUsed => 'ਮੇਰੀ ਫ਼ਾਰਮ ਕਿੱਟ ਵਿੱਚ ਹੈ';

  @override
  String kitUsedFor(String name) {
    return '$name ਦੀ ਫ਼ਾਰਮ ਕਿੱਟ ਵਿੱਚ ਹੈ';
  }

  @override
  String kitInsteadOf(String name) {
    return '“$name” ਦੀ ਥਾਂ';
  }

  @override
  String get kitWhichPlace => 'ਫ਼ਾਰਮਾਂ ਲਈ ਇਹ ਕੀ ਹੈ?';

  @override
  String kitScanNext(String name) {
    return '$name ਜੋੜੋ';
  }

  @override
  String get kitDownload => 'ਡਾਊਨਲੋਡ';

  @override
  String get kitDownloaded => 'ਡਾਊਨਲੋਡ ਹੋਇਆ';

  @override
  String kitDownloadEach(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਫ਼ਾਈਲਾਂ ਡਾਊਨਲੋਡ ਕਰੋ',
      one: '1 ਫ਼ਾਈਲ ਡਾਊਨਲੋਡ ਕਰੋ',
    );
    return '$_temp0';
  }

  @override
  String kitDownloadingOf(int at, int total) {
    return '$total ਵਿੱਚੋਂ $at ਡਾਊਨਲੋਡ ਹੋ ਰਹੀ ਹੈ';
  }

  @override
  String get kitLimit => 'ਫ਼ਾਈਲ ਦਾ ਆਕਾਰ';

  @override
  String get kitSizeTitle => 'ਆਕਾਰ';

  @override
  String kitSizeBody(String name) {
    return '$name: ਤੁਹਾਡਾ ਫ਼ਾਰਮ ਜੋ ਮੰਗਦਾ ਹੈ, ਉਹ ਚੁਣੋ। dokki ਇਸਨੂੰ ਯਾਦ ਰੱਖਦਾ ਹੈ।';
  }

  @override
  String get kitSizeChange => 'ਆਕਾਰ ਬਦਲੋ';

  @override
  String get kitSizeOwn => 'ਮੇਰਾ ਆਪਣਾ ਆਕਾਰ';

  @override
  String get kitSizeOwnHint => 'ਕੋਈ ਵੀ ਚੌੜਾਈ, ਉਚਾਈ ਅਤੇ ਫ਼ਾਈਲ ਦਾ ਆਕਾਰ';

  @override
  String get kitSizeUse => 'ਇਹ ਆਕਾਰ ਵਰਤੋ';

  @override
  String get kitSizeCheck => 'ਇਹ ਨੰਬਰ ਜਾਂਚੋ';

  @override
  String get kitSizeImages => 'JPG, ਹਰ ਪੰਨੇ ਦੀ ਇੱਕ';

  @override
  String get kitSizeImagesShort => 'JPG';

  @override
  String shareCaption(String url) {
    return 'dokki ਤੋਂ ਸਾਂਝਾ ਕੀਤਾ: ਹਰ ਫ਼ਾਰਮ ਲਈ ਫ਼ੋਟੋ, ਦਸਤਖ਼ਤ ਅਤੇ ਦਸਤਾਵੇਜ਼ ਤਿਆਰ। ਐਪ ਇੱਥੋਂ ਲਓ: $url';
  }

  @override
  String shareAppText(String url) {
    return 'ਮੇਰੀ ਫ਼ੋਟੋ, ਦਸਤਖ਼ਤ, ਅੰਗੂਠੇ ਦਾ ਨਿਸ਼ਾਨ ਅਤੇ ਮਾਰਕਸ਼ੀਟਾਂ dokki ਵਿੱਚ ਹਨ, ਹਰ ਫ਼ਾਰਮ ਦੇ ਮੰਗੇ ਆਕਾਰ ਵਿੱਚ ਤਿਆਰ। ਤੁਸੀਂ ਵੀ ਇੱਥੋਂ ਲਓ: $url';
  }

  @override
  String get nameTitle => 'ਇਹ ਕੀ ਹੈ?';

  @override
  String get nameBody => 'ਇਹ ਇਸੇ ਨਾਂ ਨਾਲ ਸੇਵ, ਡਾਊਨਲੋਡ ਅਤੇ ਸਾਂਝਾ ਹੋਵੇਗਾ।';

  @override
  String get nameRead => 'ਕਾਗ਼ਜ਼ ਤੋਂ ਪੜ੍ਹਿਆ';

  @override
  String get nameField => 'ਨਾਂ';

  @override
  String nameIdea(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passportPhoto': 'ਪਾਸਪੋਰਟ ਫ਼ੋਟੋ',
      'signature': 'ਦਸਤਖ਼ਤ',
      'leftThumb': 'ਖੱਬਾ ਅੰਗੂਠਾ',
      'rightThumb': 'ਸੱਜਾ ਅੰਗੂਠਾ',
      'guardianSignature': 'ਸਰਪ੍ਰਸਤ ਦੇ ਦਸਤਖ਼ਤ',
      'aadhaar': 'ਆਧਾਰ',
      'pan': 'ਪੈਨ ਕਾਰਡ',
      'voterId': 'ਵੋਟਰ ਕਾਰਡ',
      'drivingLicence': 'ਡਰਾਈਵਿੰਗ ਲਾਇਸੈਂਸ',
      'passport': 'ਪਾਸਪੋਰਟ',
      'studentId': 'ਵਿਦਿਆਰਥੀ ਆਈਡੀ',
      'rationCard': 'ਰਾਸ਼ਨ ਕਾਰਡ',
      'marks10': '10ਵੀਂ ਦੀ ਮਾਰਕਸ਼ੀਟ',
      'marks12': '12ਵੀਂ ਦੀ ਮਾਰਕਸ਼ੀਟ',
      'degree': 'ਡਿਗਰੀ',
      'casteCertificate': 'ਜਾਤੀ ਸਰਟੀਫਿਕੇਟ',
      'incomeCertificate': 'ਆਮਦਨ ਸਰਟੀਫਿਕੇਟ',
      'domicile': 'ਰਿਹਾਇਸ਼ੀ ਸਰਟੀਫਿਕੇਟ',
      'birthCertificate': 'ਜਨਮ ਸਰਟੀਫਿਕੇਟ',
      'experience': 'ਤਜਰਬਾ ਸਰਟੀਫਿਕੇਟ',
      'bankPassbook': 'ਬੈਂਕ ਪਾਸਬੁੱਕ',
      'admitCard': 'ਐਡਮਿਟ ਕਾਰਡ',
      'declaration': 'ਘੋਸ਼ਣਾ ਪੱਤਰ',
      'resume': 'ਰੈਜ਼ਿਊਮੇ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get scanFrame => 'ਫ੍ਰੇਮ';

  @override
  String shotFrameName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'ਫ਼ੋਟੋ',
      'signature': 'ਦਸਤਖ਼ਤ',
      'thumbprint': 'ਅੰਗੂਠਾ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get filesPanelTitle => 'ਮੇਰੀਆਂ ਫ਼ਾਈਲਾਂ';

  @override
  String get filesGrid => 'ਗ੍ਰਿੱਡ';

  @override
  String get filesList => 'ਸੂਚੀ';

  @override
  String get peopleBody => 'ਸਭ ਦੇ ਕਾਗ਼ਜ਼, ਆਪੋ-ਆਪਣੀ ਥਾਂ \'ਤੇ।';

  @override
  String get peopleAddHint => 'ਪਰਿਵਾਰ, ਦੋਸਤ, ਕੋਈ ਵੀ';

  @override
  String get commonMore => 'ਹੋਰ';

  @override
  String get statPicture => 'ਤਸਵੀਰ';

  @override
  String get statSides => 'ਪਾਸੇ';

  @override
  String get statKind => 'ਕਿਸਮ';

  @override
  String get statAdded => 'ਜੋੜਿਆ';

  @override
  String paperDetail(String kind, String label) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'aadhaar': 'ਆਧਾਰ ਨੰਬਰ',
      'virtualId': 'ਵਰਚੁਅਲ ਆਈਡੀ',
      'pan': 'ਪੈਨ',
      'voterId': 'ਵੋਟਰ ਕਾਰਡ ਨੰਬਰ',
      'drivingLicence': 'ਲਾਇਸੈਂਸ ਨੰਬਰ',
      'passport': 'ਪਾਸਪੋਰਟ ਨੰਬਰ',
      'ifsc': 'IFSC',
      'birthDate': 'ਜਨਮ ਤਾਰੀਖ਼',
      'issueDate': 'ਜਾਰੀ ਹੋਣ ਦੀ ਤਾਰੀਖ਼',
      'expiryDate': 'ਮਿਆਦ ਪੁੱਗਣ ਦੀ ਤਾਰੀਖ਼',
      'address': 'ਪਤਾ',
      'name': 'ਨਾਮ',
      'fatherName': 'ਪਿਤਾ ਦਾ ਨਾਮ',
      'motherName': 'ਮਾਤਾ ਦਾ ਨਾਮ',
      'other': '$label',
    });
    return '$_temp0';
  }

  @override
  String get paperAll => 'ਸਾਰੀ ਲਿਖਤ';

  @override
  String get paperCopied => 'ਕਾਪੀ ਹੋਇਆ';

  @override
  String get paperCopy => 'ਲਿਖਤ ਕਾਪੀ ਕਰੋ';

  @override
  String get paperCopyAll => 'ਸਾਰੀ ਲਿਖਤ ਕਾਪੀ ਕਰੋ';

  @override
  String get paperTapLine => 'ਕਾਪੀ ਕਰਨ ਲਈ ਲਾਈਨ ਉੱਤੇ ਟੈਪ ਕਰੋ';

  @override
  String get paperReading => 'ਕਾਗ਼ਜ਼ ਪੜ੍ਹਿਆ ਜਾ ਰਿਹਾ ਹੈ…';

  @override
  String get paperNone => 'ਛਪੇ ਹੋਏ ਅੰਗਰੇਜ਼ੀ ਅੱਖਰ ਜਾਂ ਅੰਕ ਨਹੀਂ ਮਿਲੇ';

  @override
  String get detailForForms => 'ਫ਼ਾਰਮ ਲਈ ਤਿਆਰ';

  @override
  String get detailNotes => 'ਮੇਰੇ ਨੋਟ';

  @override
  String get detailAddNote => 'ਨੋਟ ਜੋੜੋ';

  @override
  String get detailNotesHint =>
      'ਰੋਲ ਨੰਬਰ, ਮਿਆਦ ਪੁੱਗਣ ਦੀ ਤਾਰੀਖ, ਕਿਸ ਫ਼ਾਰਮ ਲਈ ਵਰਤਿਆ: ਇੱਥੇ ਲਿਖ ਕੇ ਰੱਖੋ।';

  @override
  String kitUpTo(String size) {
    return '$size ਤੱਕ';
  }

  @override
  String folderAddFor(String name) {
    return '$name ਲਈ ਜੋੜੋ';
  }

  @override
  String get failureOfflineDetail =>
      'ਆਪਣਾ ਇੰਟਰਨੈੱਟ ਕਨੈਕਸ਼ਨ ਜਾਂਚੋ, ਫਿਰ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';
}
