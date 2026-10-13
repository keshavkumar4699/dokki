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
      'ਇਸ ਫ਼ੋਨ ਦਾ ਵਾਲਟ dokki ਦੇ ਡਿਵੈਲਪਮੈਂਟ ਵਰਜ਼ਨ ਨੇ ਬਣਾਇਆ ਸੀ, ਜੋ ਸੁਰੱਖਿਅਤ ਹਾਰਡਵੇਅਰ ਨਹੀਂ ਵਰਤਦਾ। ਰਿਲੀਜ਼ ਕੀਤੀ ਐਪ ਇਸਨੂੰ ਨਹੀਂ ਖੋਲ੍ਹੇਗੀ। ਨਵੇਂ ਸਿਰੇ ਤੋਂ ਸ਼ੁਰੂ ਕਰਨ ਲਈ Android ਸੈਟਿੰਗਾਂ ਵਿੱਚ dokki ਦੀ ਸਟੋਰੇਜ ਸਾਫ਼ ਕਰੋ, ਜਾਂ ਆਪਣੇ ਛੇ ਰਿਕਵਰੀ ਸ਼ਬਦਾਂ ਨਾਲ Google Drive ਬੈਕਅੱਪ ਤੋਂ ਰੀਸਟੋਰ ਕਰੋ।';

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
  String get onboardingTagline =>
      'ਉਹਨਾਂ ਦਸਤਾਵੇਜ਼ਾਂ ਲਈ ਵਾਲਟ ਜੋ ਤੁਸੀਂ ਗੁਆ ਜਾਂ ਲੀਕ ਨਹੀਂ ਕਰ ਸਕਦੇ।';

  @override
  String get onboardingPointEncrypted =>
      'ਸਟੋਰੇਜ ਤੱਕ ਪਹੁੰਚਣ ਤੋਂ ਪਹਿਲਾਂ ਹੀ ਸਭ ਕੁਝ ਇਨਕ੍ਰਿਪਟ ਹੋ ਜਾਂਦਾ ਹੈ।';

  @override
  String get onboardingPointBackup =>
      'ਇਨਕ੍ਰਿਪਟ ਕੀਤਾ ਬੈਕਅੱਪ ਤੁਹਾਡੀ ਆਪਣੀ Google Drive ਵਿੱਚ ਜਾਂਦਾ ਹੈ।';

  @override
  String get onboardingPointKeys =>
      'ਤੁਹਾਡੀਆਂ ਕੁੰਜੀਆਂ ਤੁਹਾਡੀਆਂ ਹਨ। dokki ਤੁਹਾਡਾ ਵਾਲਟ ਨਹੀਂ ਪੜ੍ਹ ਸਕਦਾ।';

  @override
  String get onboardingLookingForBackup =>
      'Google Drive ਵਿੱਚ ਬੈਕਅੱਪ ਲੱਭ ਰਹੇ ਹਾਂ…';

  @override
  String get onboardingRestoreMyVault => 'ਮੇਰਾ ਵਾਲਟ ਰੀਸਟੋਰ ਕਰੋ';

  @override
  String get onboardingContinueWithGoogle => 'Google ਨਾਲ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get onboardingRestoreNote =>
      'ਇਸਨੂੰ ਸਿਰਫ਼ ਤੁਹਾਡੇ ਛੇ ਰਿਕਵਰੀ ਸ਼ਬਦ ਹੀ ਖੋਲ੍ਹਦੇ ਹਨ, ਹੋਰ ਕੁਝ ਨਹੀਂ।';

  @override
  String get onboardingGoogleNote =>
      'ਇਨਕ੍ਰਿਪਟ ਕੀਤਾ ਬੈਕਅੱਪ ਕਿੱਥੇ ਜਾਵੇਗਾ ਇਹ ਤੁਹਾਡਾ Google ਖਾਤਾ ਤੈਅ ਕਰਦਾ ਹੈ। dokki ਅਤੇ Google ਨੂੰ ਸਿਰਫ਼ ਇਨਕ੍ਰਿਪਟ ਕੀਤਾ ਡਾਟਾ ਹੀ ਦਿਸਦਾ ਹੈ।';

  @override
  String get onboardingBackupFoundTitle => 'ਬੈਕਅੱਪ ਮਿਲ ਗਿਆ';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return '$account · ਵਾਲਟ $date ਨੂੰ ਬਣਿਆ। ਤੁਹਾਡੇ ਛੇ ਰਿਕਵਰੀ ਸ਼ਬਦ ਇਸਨੂੰ ਖੋਲ੍ਹਦੇ ਹਨ।';
  }

  @override
  String get restoreChip => 'Google Drive ਤੋਂ ਰੀਸਟੋਰ ਕਰੋ';

  @override
  String get restoreWordsTitle => 'ਤੁਹਾਡੇ ਛੇ ਰਿਕਵਰੀ ਸ਼ਬਦ';

  @override
  String get restoreWordsBody =>
      'ਵਾਲਟ ਬਣਾਉਂਦੇ ਸਮੇਂ ਤੁਸੀਂ ਲਿਖ ਕੇ ਰੱਖੇ ਸ਼ਬਦ। ਤੁਹਾਡੀ Drive ਵਿੱਚ ਸੀਲ ਕੀਤੀ ਕੀਰਿੰਗ ਨੂੰ ਸਿਰਫ਼ ਇਹੀ ਖੋਲ੍ਹ ਸਕਦੇ ਹਨ — ਨਾ dokki, ਨਾ Google।';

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
  String get restoreWrongWords =>
      'ਉਹਨਾਂ ਸ਼ਬਦਾਂ ਨਾਲ ਵਾਲਟ ਨਹੀਂ ਖੁੱਲ੍ਹਿਆ। ਛੇ ਸ਼ਬਦ ਅਤੇ ਉਹਨਾਂ ਦੀ ਤਰਤੀਬ ਜਾਂਚੋ।';

  @override
  String get restoringTitle => 'Drive ਤੋਂ ਰੀਸਟੋਰ ਕਰ ਰਹੇ ਹਾਂ…';

  @override
  String get restoringSubtitle =>
      'ਸਾਈਨ ਇਨ ਕਰ ਰਹੇ ਹਾਂ, ਸੀਲ ਕੀਤੀ ਕੀਰਿੰਗ ਲਿਆ ਰਹੇ ਹਾਂ ਅਤੇ ਤੁਹਾਡੀ ਕੁੰਜੀ ਖੋਲ੍ਹ ਰਹੇ ਹਾਂ।';

  @override
  String get passphraseChip => 'ਰਿਕਵਰੀ ਪਾਸਫ੍ਰੇਜ਼';

  @override
  String get passphraseTitle => 'ਇਹ ਛੇ ਸ਼ਬਦ ਲਿਖ ਕੇ ਰੱਖੋ';

  @override
  String get passphraseBody =>
      'ਜੇ ਇਹ ਫ਼ੋਨ ਗੁੰਮ ਹੋ ਜਾਵੇ, ਰੀਸੈੱਟ ਹੋ ਜਾਵੇ, ਜਾਂ ਇਸਦਾ ਸਕ੍ਰੀਨ ਲੌਕ ਬਦਲ ਜਾਵੇ, ਤਾਂ ਤੁਹਾਡੇ ਵਾਲਟ ਵਿੱਚ ਵਾਪਸ ਆਉਣ ਦਾ ਇੱਕੋ ਰਾਹ ਇਹ ਪਾਸਫ੍ਰੇਜ਼ ਹੈ। dokki ਇਸਨੂੰ ਤੁਹਾਡੇ ਲਈ ਵਾਪਸ ਨਹੀਂ ਲਿਆ ਸਕਦਾ।';

  @override
  String get passphraseAlwaysEnglish =>
      'ਐਪ ਦੀ ਭਾਸ਼ਾ ਕੋਈ ਵੀ ਹੋਵੇ, ਇਹ ਸ਼ਬਦ ਹਮੇਸ਼ਾ ਅੰਗਰੇਜ਼ੀ ਵਿੱਚ ਹੁੰਦੇ ਹਨ — ਜਿਵੇਂ ਦਿਖਾਏ ਗਏ ਹਨ ਬਿਲਕੁਲ ਉਵੇਂ ਹੀ ਲਿਖੋ।';

  @override
  String get passphraseCopied =>
      'ਕਾਪੀ ਹੋ ਗਿਆ। ਕਲਿੱਪਬੋਰਡ 30 ਸਕਿੰਟਾਂ ਵਿੱਚ ਸਾਫ਼ ਹੋ ਜਾਵੇਗਾ।';

  @override
  String get passphraseWrittenDown =>
      'ਮੈਂ ਇਹ ਸ਼ਬਦ ਕਿਸੇ ਸੁਰੱਖਿਅਤ ਥਾਂ ਲਿਖ ਕੇ ਰੱਖ ਲਏ ਹਨ।';

  @override
  String get passphraseCreateVault => 'ਵਾਲਟ ਬਣਾਓ';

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
      'ਪਹੁੰਚ ਵਾਪਸ ਲੈਣ ਲਈ ਆਪਣਾ ਰਿਕਵਰੀ ਪਾਸਫ੍ਰੇਜ਼ ਵਰਤੋ।';

  @override
  String get failureBiometricChangedTitle => 'ਬਾਇਓਮੈਟ੍ਰਿਕ ਬਦਲ ਗਿਆ';

  @override
  String get failureBiometricChangedDetail =>
      'ਇਸ ਫ਼ੋਨ ਦੀਆਂ ਸੁਰੱਖਿਆ ਸੈਟਿੰਗਾਂ ਬਦਲੀਆਂ, ਜਿਸ ਨਾਲ dokki ਦੀ ਕੁੰਜੀ ਹਟ ਗਈ। ਆਪਣਾ ਰਿਕਵਰੀ ਪਾਸਫ੍ਰੇਜ਼ ਵਰਤੋ।';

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
      'ਇਸ ਫ਼ੋਨ ਦੀਆਂ ਕੁੰਜੀਆਂ ਅੱਪਡੇਟ ਕਰਨ ਲਈ ਸੈਟਿੰਗਾਂ → ਸਿੰਕ ਵਿੱਚ ਆਪਣਾ PIN ਅਤੇ ਰਿਕਵਰੀ ਪਾਸਫ੍ਰੇਜ਼ ਦਾਖਲ ਕਰੋ।';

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
  String get failureWrongPassphraseTitle => 'ਗਲਤ ਰਿਕਵਰੀ ਸ਼ਬਦ';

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
  String failureSnack(String title, String detail) {
    return '$title — $detail';
  }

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
          'ਅੰਗੂਠੇ \'ਤੇ ਸਿਆਹੀ ਲਾ ਕੇ ਸਾਦੇ ਚਿੱਟੇ ਕਾਗਜ਼ \'ਤੇ ਦਬਾਓ, ਫਿਰ ਚੰਗੀ ਰੌਸ਼ਨੀ ਵਿੱਚ ਸਿੱਧਾ ਉੱਪਰੋਂ ਫ਼ੋਟੋ ਲਓ। dokki ਇਸਨੂੰ ਸਾਫ਼ ਨਿਸ਼ਾਨ ਬਣਾ ਦਿੰਦਾ ਹੈ।',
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
      'ਫ਼ੋਟੋ, ਪਛਾਣ ਪੱਤਰ, ਦਸਤਖ਼ਤ, ਅੰਗੂਠੇ ਦਾ ਨਿਸ਼ਾਨ ਜਾਂ ਦਸਤਾਵੇਜ਼ ਜੋੜੋ। ਆਉਂਦੇ ਹੀ ਸਭ ਕੁਝ ਇਨਕ੍ਰਿਪਟ ਹੋ ਜਾਂਦਾ ਹੈ।';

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
  String get homeSearchHint => 'ਸਿਰਲੇਖ ਖੋਜੋ';

  @override
  String get homeFilterAll => 'ਸਭ';

  @override
  String get commonClear => 'ਸਾਫ਼ ਕਰੋ';

  @override
  String get commonRetry => 'ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ';

  @override
  String get addSheetTitle => 'ਵਾਲਟ ਵਿੱਚ ਜੋੜੋ';

  @override
  String get addSheetSaving => 'ਇਨਕ੍ਰਿਪਟ ਕਰਕੇ ਸੇਵ ਕਰ ਰਹੇ ਹਾਂ…';

  @override
  String get sourceCamera => 'ਕੈਮਰਾ';

  @override
  String get sourceGallery => 'ਗੈਲਰੀ';

  @override
  String get unlockEncryptedChip => 'ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਇਨਕ੍ਰਿਪਟ ਕੀਤਾ';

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
      'ਇਸ ਫ਼ੋਨ ਦਾ ਸਕ੍ਰੀਨ ਲੌਕ ਬਦਲ ਗਿਆ, ਇਸ ਲਈ dokki ਦੀ ਕੁੰਜੀ ਹਟਾ ਦਿੱਤੀ ਗਈ। ਦੁਬਾਰਾ ਸੈੱਟ ਕਰਨ ਲਈ ਆਪਣੇ ਛੇ ਰਿਕਵਰੀ ਸ਼ਬਦ ਦਾਖਲ ਕਰੋ।';

  @override
  String get unlockReasonUser =>
      'ਜਦੋਂ ਤੱਕ ਤੁਸੀਂ ਫਿੰਗਰਪ੍ਰਿੰਟ, ਚਿਹਰੇ ਜਾਂ ਸਕ੍ਰੀਨ ਲੌਕ ਨਾਲ ਅਨਲੌਕ ਨਹੀਂ ਕਰਦੇ, ਤੁਹਾਡੇ ਦਸਤਾਵੇਜ਼ ਸੀਲ ਰਹਿੰਦੇ ਹਨ।';

  @override
  String get unlockReasonPlatform => 'ਸਕ੍ਰੀਨ ਬੰਦ ਹੋਣ \'ਤੇ ਲੌਕ ਹੋ ਗਿਆ।';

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
  String get detailAddPages => 'ਪੰਨੇ ਜੋੜੋ';

  @override
  String get detailAddTheBack => 'ਪਿਛਲਾ ਪਾਸਾ ਜੋੜੋ';

  @override
  String detailPagesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਪੰਨੇ ਜੋੜੇ ਗਏ।',
      one: 'ਪੰਨਾ ਜੋੜਿਆ ਗਿਆ।',
    );
    return '$_temp0';
  }

  @override
  String get detailBackAdded => 'ਪਿਛਲਾ ਪਾਸਾ ਜੋੜਿਆ ਗਿਆ।';

  @override
  String get detailRemovePageTitle => 'ਇਹ ਪੰਨਾ ਹਟਾਉਣਾ ਹੈ?';

  @override
  String get detailRemovePageBody =>
      'ਇਹ ਵਾਲਟ ਦੇ ਰੱਦੀ ਵਿੱਚ ਜਾਵੇਗਾ ਅਤੇ 180 ਦਿਨਾਂ ਬਾਅਦ ਪੱਕੇ ਤੌਰ \'ਤੇ ਮਿਟ ਜਾਵੇਗਾ।';

  @override
  String get detailRemove => 'ਹਟਾਓ';

  @override
  String detailDeleteTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ਇਹ ਫ਼ੋਟੋ ਮਿਟਾਉਣੀ ਹੈ?',
      'id': 'ਇਹ ਪਛਾਣ ਪੱਤਰ ਮਿਟਾਉਣਾ ਹੈ?',
      'signature': 'ਇਹ ਦਸਤਖ਼ਤ ਮਿਟਾਉਣੇ ਹਨ?',
      'thumbprint': 'ਇਹ ਅੰਗੂਠੇ ਦਾ ਨਿਸ਼ਾਨ ਮਿਟਾਉਣਾ ਹੈ?',
      'document': 'ਇਹ ਦਸਤਾਵੇਜ਼ ਮਿਟਾਉਣਾ ਹੈ?',
      'other': 'ਇਹ ਆਈਟਮ ਮਿਟਾਉਣੀ ਹੈ?',
    });
    return '$_temp0';
  }

  @override
  String get detailDeleteBody =>
      'ਇਹ ਹੁਣੇ ਵਾਲਟ ਵਿੱਚੋਂ ਗਾਇਬ ਹੋ ਜਾਵੇਗਾ ਅਤੇ 180 ਦਿਨਾਂ ਬਾਅਦ ਪੱਕੇ ਤੌਰ \'ਤੇ ਮਿਟ ਜਾਵੇਗਾ, ਤਾਂ ਜੋ ਔਫਲਾਈਨ ਡਿਵਾਈਸ ਵੀ ਅੱਪਡੇਟ ਹੋ ਸਕੇ।';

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
  String get detailActionExport => 'ਐਕਸਪੋਰਟ';

  @override
  String get detailActionAddPage => 'ਪੰਨਾ ਜੋੜੋ';

  @override
  String get detailActionAddBack => 'ਪਿਛਲਾ ਪਾਸਾ';

  @override
  String get detailSectionDetails => 'ਵੇਰਵੇ';

  @override
  String get detailSectionPages => 'ਪੰਨੇ';

  @override
  String get detailSectionRecentExports => 'ਹਾਲੀਆ ਐਕਸਪੋਰਟ';

  @override
  String detailAddedUpdated(String added, String updated) {
    return 'ਜੋੜਿਆ $added · ਅੱਪਡੇਟ ਕੀਤਾ $updated';
  }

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
  String get presetA4Pdf => 'A4 PDF (ਪ੍ਰਿੰਟ ਲਈ ਤਿਆਰ)';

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
  String get editToolReduceNoise => 'ਸ਼ੋਰ ਘਟਾਓ';

  @override
  String get editToolFilter => 'ਫਿਲਟਰ';

  @override
  String get editToolBackdrop => 'ਪਿਛੋਕੜ';

  @override
  String get editDenoiseSubtitle =>
      'ਕਿਨਾਰਿਆਂ ਅਤੇ ਅੱਖਰਾਂ ਨੂੰ ਸਾਫ਼ ਰੱਖਦੇ ਹੋਏ ਕੈਮਰੇ ਦਾ ਸ਼ੋਰ ਘਟਾਉਂਦਾ ਹੈ।';

  @override
  String denoiseStrength(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'light': 'ਹਲਕਾ',
      'medium': 'ਦਰਮਿਆਨਾ',
      'strong': 'ਤੇਜ਼',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editFilterSubtitle => 'ਦਸਤਾਵੇਜ਼ ਸਕੈਨਰਾਂ ਵਾਲੀਆਂ ਦਿੱਖਾਂ।';

  @override
  String get editApplyFilter => 'ਫਿਲਟਰ ਲਾਗੂ ਕਰੋ';

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'ਮੈਜਿਕ ਕਲਰ',
      'lighten': 'ਚਮਕਾਓ',
      'grayscale': 'ਗ੍ਰੇਸਕੇਲ',
      'blackAndWhite': 'ਕਾਲਾ ਅਤੇ ਚਿੱਟਾ',
      'thumbImpression': 'ਅੰਗੂਠੇ ਦਾ ਨਿਸ਼ਾਨ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String filterHint(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'ਚਮਕਦਾਰ ਰੰਗ, ਸਾਫ਼ ਅੱਖਰ।',
      'lighten': 'ਪੰਨੇ ਦੀ ਮੱਧਮ ਫ਼ੋਟੋ ਨੂੰ ਚਮਕਾਉਂਦਾ ਹੈ।',
      'grayscale': 'ਰੰਗ ਹਟਾਉਂਦਾ ਹੈ, ਛਾਂ ਰੱਖਦਾ ਹੈ।',
      'blackAndWhite': 'ਚਿੱਟੇ \'ਤੇ ਸਾਫ਼ ਕਾਲਾ, ਫੈਕਸ ਵਾਂਗ।',
      'thumbImpression':
          'ਚਿੱਟੇ \'ਤੇ ਗੂੜ੍ਹੀਆਂ ਰੇਖਾਵਾਂ, ਨਿਸ਼ਾਨ ਦੇ ਦੁਆਲੇ ਵਰਗਾਕਾਰ ਕ੍ਰੌਪ।',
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
  String editChipDenoised(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'light': 'ਸ਼ੋਰ ਘਟਾਇਆ (ਹਲਕਾ)',
      'medium': 'ਸ਼ੋਰ ਘਟਾਇਆ (ਦਰਮਿਆਨਾ)',
      'strong': 'ਸ਼ੋਰ ਘਟਾਇਆ (ਤੇਜ਼)',
      'other': 'ਸ਼ੋਰ ਘਟਾਇਆ',
    });
    return '$_temp0';
  }

  @override
  String editChipBackdrop(String color) {
    return 'ਪਿਛੋਕੜ: $color';
  }

  @override
  String get editSaving => 'ਸੇਵ ਕਰ ਰਹੇ ਹਾਂ…';

  @override
  String editSavingOf(int done, int total) {
    return '$total ਵਿੱਚੋਂ $done ਸੇਵ ਕਰ ਰਹੇ ਹਾਂ…';
  }

  @override
  String get editSavedOne =>
      'ਸੇਵ ਹੋ ਗਿਆ। ਪਿਛਲਾ ਵਰਜ਼ਨ ਇਤਿਹਾਸ ਵਿੱਚ ਰੱਖਿਆ ਗਿਆ ਹੈ।';

  @override
  String editSavedAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ਸਾਰੇ $count ਪੰਨਿਆਂ \'ਤੇ ਸੇਵ ਹੋ ਗਿਆ। ਪਿਛਲੇ ਵਰਜ਼ਨ ਇਤਿਹਾਸ ਵਿੱਚ ਰੱਖੇ ਗਏ ਹਨ।',
    );
    return '$_temp0';
  }

  @override
  String editSavedAllSides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ਸਾਰੇ $count ਪਾਸਿਆਂ \'ਤੇ ਸੇਵ ਹੋ ਗਿਆ। ਪਿਛਲੇ ਵਰਜ਼ਨ ਇਤਿਹਾਸ ਵਿੱਚ ਰੱਖੇ ਗਏ ਹਨ।',
    );
    return '$_temp0';
  }

  @override
  String editSavedSomePages(int done, int total, int failed, String reason) {
    return '$total ਵਿੱਚੋਂ $done ਪੰਨਿਆਂ \'ਤੇ ਸੇਵ ਹੋਇਆ; $failed \'ਤੇ ਲਾਗੂ ਨਹੀਂ ਹੋ ਸਕਿਆ ($reason)।';
  }

  @override
  String editSavedSomeSides(int done, int total, int failed, String reason) {
    return '$total ਵਿੱਚੋਂ $done ਪਾਸਿਆਂ \'ਤੇ ਸੇਵ ਹੋਇਆ; $failed \'ਤੇ ਲਾਗੂ ਨਹੀਂ ਹੋ ਸਕਿਆ ($reason)।';
  }

  @override
  String get editApplyAllPagesTitle => 'ਸਾਰੇ ਪੰਨਿਆਂ \'ਤੇ ਲਾਗੂ ਕਰਨਾ ਹੈ?';

  @override
  String editApplyAllPagesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਉਹੀ ਸੰਪਾਦਨ ਸਾਰੇ $count ਪੰਨਿਆਂ ਲਈ ਨਵਾਂ ਵਰਜ਼ਨ ਬਣ ਜਾਣਗੇ।',
    );
    return '$_temp0';
  }

  @override
  String get editApplyBothSidesTitle => 'ਦੋਵੇਂ ਪਾਸਿਆਂ \'ਤੇ ਲਾਗੂ ਕਰਨਾ ਹੈ?';

  @override
  String get editApplyBothSidesBody =>
      'ਉਹੀ ਸੰਪਾਦਨ ਦੂਜੇ ਪਾਸੇ ਲਈ ਵੀ ਨਵਾਂ ਵਰਜ਼ਨ ਬਣ ਜਾਣਗੇ।';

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
  String get exportSubtitle =>
      'ਜਦੋਂ ਤੁਸੀਂ ਸਾਂਝਾ ਕਰਦੇ ਹੋ, ਫ਼ਾਈਲ ਵਾਲਟ ਤੋਂ ਬਾਹਰ ਜਾਂਦੀ ਹੈ।';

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
  String get settingsAutoLock => 'ਆਟੋ-ਲੌਕ';

  @override
  String get settingsAutoLockScreenOff =>
      'ਫ਼ੋਨ ਦੀ ਸਕ੍ਰੀਨ ਬੰਦ ਹੁੰਦੇ ਹੀ ਲੌਕ ਹੋ ਜਾਂਦਾ ਹੈ';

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
  String get settingsLockNow => 'ਹੁਣੇ ਲੌਕ ਕਰੋ';

  @override
  String get settingsStorage => 'ਸਟੋਰੇਜ';

  @override
  String get settingsAbout => 'ਬਾਰੇ';

  @override
  String settingsDevice(String id) {
    return 'ਡਿਵਾਈਸ $id';
  }

  @override
  String get settingsLicenses => 'ਓਪਨ-ਸੋਰਸ ਲਾਇਸੈਂਸ';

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
  String get syncTitle => 'ਸਿੰਕ';

  @override
  String get syncConnect => 'Google Drive ਜੋੜੋ';

  @override
  String get syncConnectBody =>
      'ਤੁਹਾਡੀ ਆਪਣੀ Drive ਵਿੱਚ ਇਨਕ੍ਰਿਪਟ ਕੀਤਾ ਸਿੰਕ। ਸਭ ਕੁਝ ਇਸ ਡਿਵਾਈਸ ਤੋਂ ਪਹਿਲਾਂ ਹੀ ਸੀਲ ਹੋ ਕੇ ਨਿਕਲਦਾ ਹੈ — Google ਨੂੰ ਸਿਰਫ਼ ਇਨਕ੍ਰਿਪਟ ਕੀਤਾ ਡਾਟਾ ਦਿਸਦਾ ਹੈ, ਸਮੱਗਰੀ ਕਦੇ ਨਹੀਂ।';

  @override
  String get syncConnected => 'Google Drive ਜੁੜ ਗਈ';

  @override
  String get syncSyncing => 'ਸਿੰਕ ਹੋ ਰਿਹਾ ਹੈ…';

  @override
  String syncPendingConflicts(int pending, int conflicts) {
    return '$pending ਬਾਕੀ · $conflicts ਟਕਰਾਅ';
  }

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਬਾਕੀ',
    );
    return '$_temp0';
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
  String get syncWaitingFirst => 'ਪਹਿਲੇ ਸਿੰਕ ਦੀ ਉਡੀਕ ਹੋ ਰਹੀ ਹੈ';

  @override
  String syncUpToDate(String when) {
    return 'ਅੱਪ ਟੂ ਡੇਟ · ਆਖਰੀ ਸਿੰਕ $when';
  }

  @override
  String get syncKeysRotatedTitle => 'ਕਿਸੇ ਹੋਰ ਡਿਵਾਈਸ \'ਤੇ ਕੁੰਜੀਆਂ ਬਦਲੀਆਂ ਗਈਆਂ';

  @override
  String get syncKeysRotatedBody =>
      'ਇਸ ਫ਼ੋਨ ਦੀਆਂ ਕੁੰਜੀਆਂ ਅੱਪਡੇਟ ਕਰਨ ਲਈ ਆਪਣਾ PIN ਅਤੇ ਰਿਕਵਰੀ ਪਾਸਫ੍ਰੇਜ਼ ਦਾਖਲ ਕਰੋ। ਤਦ ਤੱਕ ਸਿੰਕ ਉਡੀਕ ਕਰਦਾ ਹੈ।';

  @override
  String get syncNow => 'ਹੁਣੇ ਸਿੰਕ ਕਰੋ';

  @override
  String get syncNowBody => 'ਹਰ ਤਬਦੀਲੀ ਤੁਰੰਤ ਅੱਪਲੋਡ ਕਰਦਾ ਹੈ।';

  @override
  String get syncDisconnect => 'ਡਿਸਕਨੈਕਟ ਕਰੋ';

  @override
  String get syncDisconnectBody =>
      'ਸੀਲ ਕੀਤਾ ਡਾਟਾ Drive \'ਤੇ ਰਹਿੰਦਾ ਹੈ; ਇਹ ਡਿਵਾਈਸ ਸਿੰਕ ਕਰਨਾ ਬੰਦ ਕਰ ਦਿੰਦੀ ਹੈ।';

  @override
  String get keysFieldPassphrase => 'ਰਿਕਵਰੀ ਪਾਸਫ੍ਰੇਜ਼';

  @override
  String get mergeKeysTitle => 'ਇਨਕ੍ਰਿਪਸ਼ਨ ਕੁੰਜੀਆਂ ਅੱਪਡੇਟ ਕਰੋ';

  @override
  String get mergeKeysBody =>
      'ਕਿਸੇ ਹੋਰ ਡਿਵਾਈਸ ਨੇ ਵਾਲਟ ਦੀਆਂ ਕੁੰਜੀਆਂ ਬਦਲੀਆਂ। ਤੁਹਾਡਾ ਰਿਕਵਰੀ ਪਾਸਫ੍ਰੇਜ਼ Drive ਤੋਂ ਨਵੀਆਂ ਕੁੰਜੀਆਂ ਖੋਲ੍ਹਦਾ ਹੈ, ਅਤੇ ਤੁਹਾਡੇ ਫ਼ੋਨ ਦਾ ਲੌਕ ਉਹਨਾਂ ਨੂੰ ਇਸ ਫ਼ੋਨ \'ਤੇ ਸੀਲ ਕਰਦਾ ਹੈ। ਤਦ ਤੱਕ ਕੁਝ ਵੀ ਡਾਊਨਲੋਡ ਜਾਂ ਬਦਲਿਆ ਨਹੀਂ ਜਾਂਦਾ।';

  @override
  String get mergeKeysUpToDate => 'ਕੁੰਜੀਆਂ ਪਹਿਲਾਂ ਹੀ ਅੱਪ ਟੂ ਡੇਟ ਸਨ।';

  @override
  String get mergeKeysUpdated =>
      'ਕੁੰਜੀਆਂ ਅੱਪਡੇਟ ਹੋ ਗਈਆਂ। ਸਿੰਕ ਦੁਬਾਰਾ ਸ਼ੁਰੂ ਹੋ ਰਿਹਾ ਹੈ।';

  @override
  String get mergeKeysUpdating => 'ਅੱਪਡੇਟ ਹੋ ਰਿਹਾ ਹੈ…';

  @override
  String get mergeKeysUpdate => 'ਕੁੰਜੀਆਂ ਅੱਪਡੇਟ ਕਰੋ';

  @override
  String get mergeKeysNotNow => 'ਹੁਣੇ ਨਹੀਂ';

  @override
  String get rotateKeysBody =>
      'ਇੱਕ ਨਵੀਂ ਮਾਸਟਰ ਕੁੰਜੀ ਬਣਦੀ ਹੈ ਅਤੇ ਵਾਲਟ ਤੁਰੰਤ ਉਸ \'ਤੇ ਚਲਾ ਜਾਂਦਾ ਹੈ। ਫਿਰ ਤੁਹਾਡੀਆਂ ਫ਼ਾਈਲਾਂ ਪਿਛੋਕੜ ਵਿੱਚ ਉਸ ਵਿੱਚ ਦੁਬਾਰਾ ਲਪੇਟੀਆਂ ਜਾਂਦੀਆਂ ਹਨ (ਉਹਨਾਂ ਦੀ ਸਮੱਗਰੀ ਦੁਬਾਰਾ ਇਨਕ੍ਰਿਪਟ ਨਹੀਂ ਹੁੰਦੀ); ਜਦੋਂ ਤੱਕ ਇਹ ਪੂਰਾ ਨਹੀਂ ਹੁੰਦਾ, ਪੁਰਾਣੀ ਕੁੰਜੀ ਕੰਮ ਕਰਦੀ ਹੈ। ਪਹਿਲਾਂ ਤੁਹਾਡਾ ਰਿਕਵਰੀ ਪਾਸਫ੍ਰੇਜ਼ ਜਾਂਚਿਆ ਜਾਂਦਾ ਹੈ।';

  @override
  String get rotateKeysDone =>
      'ਕੁੰਜੀਆਂ ਬਦਲ ਦਿੱਤੀਆਂ। ਫ਼ਾਈਲਾਂ ਪਿਛੋਕੜ ਵਿੱਚ ਦੁਬਾਰਾ ਲਪੇਟੀਆਂ ਜਾ ਰਹੀਆਂ ਹਨ।';

  @override
  String get rotateKeysRotating => 'ਬਦਲ ਰਹੇ ਹਾਂ…';

  @override
  String get rotateKeysRotate => 'ਕੁੰਜੀਆਂ ਬਦਲੋ';
}
