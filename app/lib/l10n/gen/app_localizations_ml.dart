// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => 'dokki';

  @override
  String get bootFailureKeystoreTitle =>
      'ഈ ഫോണിന് വോൾട്ട് സംരക്ഷിക്കാൻ കഴിയില്ല';

  @override
  String get bootFailureKeystoreBody =>
      'dokki അതിന്റെ മാസ്റ്റർ കീ ഫോണിന്റെ സുരക്ഷിത ഹാർഡ്‌വെയറിൽ (Android Keystore) സൂക്ഷിക്കുന്നു, ഈ ഉപകരണം പ്രതികരിച്ചില്ല. നിങ്ങളുടെ രേഖകൾ ദുർബലമായ സംരക്ഷണത്തിൽ വയ്ക്കുന്നതിന് പകരം dokki ആരംഭിക്കില്ല. ഫോൺ റീസ്റ്റാർട്ട് ചെയ്യുന്നത് ചിലപ്പോൾ സഹായിക്കും; അല്ലെങ്കിൽ, ഈ ഉപകരണം പിന്തുണയ്ക്കുന്നില്ല.';

  @override
  String get bootFailureDevVaultTitle =>
      'ഈ വോൾട്ട് ഒരു ടെസ്റ്റ് ബിൽഡിൽ സൃഷ്ടിച്ചതാണ്';

  @override
  String get bootFailureDevVaultBody =>
      'ഈ ഫോണിലെ വോൾട്ട് dokki-യുടെ ഡെവലപ്‌മെന്റ് പതിപ്പാണ് സൃഷ്ടിച്ചത്, അത് സുരക്ഷിത ഹാർഡ്‌വെയർ ഉപയോഗിക്കുന്നില്ല. പുറത്തിറക്കിയ ആപ്പ് അത് തുറക്കില്ല. പുതുതായി തുടങ്ങാൻ Android ക്രമീകരണങ്ങളിൽ dokki-യുടെ സ്റ്റോറേജ് മായ്ക്കുക, അല്ലെങ്കിൽ നിങ്ങളുടെ ആറ് വീണ്ടെടുക്കൽ വാക്കുകൾ ഉപയോഗിച്ച് Google Drive ബാക്കപ്പിൽ നിന്ന് പുനഃസ്ഥാപിക്കുക.';

  @override
  String get bootFailureUnexpectedTitle => 'dokki ആരംഭിച്ചില്ല';

  @override
  String get bootFailureUnexpectedBody =>
      'ആപ്പ് തുറക്കുമ്പോൾ എന്തോ തകരാറ് സംഭവിച്ചു. നിങ്ങളുടെ വോൾട്ടിൽ ഒന്നും മാറിയിട്ടില്ല. dokki അടച്ച് വീണ്ടും തുറക്കുക.';

  @override
  String get languageTitle => 'ഭാഷ';

  @override
  String get languageFollowPhone => 'ഫോണിന്റെ ഭാഷ';

  @override
  String languageFollowPhoneCurrent(String language) {
    return 'ഫോണിന്റെ ഭാഷ ($language)';
  }

  @override
  String get languageMachineTranslated =>
      'ഇംഗ്ലീഷ് അല്ലാത്ത വിവർത്തനങ്ങൾ യന്ത്രസഹായത്തോടെ ചെയ്തതാണ്. എന്തെങ്കിലും വിചിത്രമായി തോന്നിയാൽ, ഇംഗ്ലീഷ് വാക്കുകളാണ് ശരി എന്ന് കരുതുക.';

  @override
  String get commonBack => 'തിരികെ';

  @override
  String get commonContinue => 'തുടരുക';

  @override
  String get commonCopy => 'പകർത്തുക';

  @override
  String get onboardingTagline =>
      'നഷ്ടപ്പെടുത്താനോ ചോർത്താനോ പാടില്ലാത്ത രേഖകൾക്കുള്ള വോൾട്ട്.';

  @override
  String get onboardingPointEncrypted =>
      'സ്റ്റോറേജിൽ എത്തുന്നതിന് മുമ്പേ എല്ലാം എൻക്രിപ്റ്റ് ചെയ്യപ്പെടുന്നു.';

  @override
  String get onboardingPointBackup =>
      'എൻക്രിപ്റ്റ് ചെയ്ത ബാക്കപ്പ് നിങ്ങളുടെ സ്വന്തം Google Drive-ലേക്ക് പോകുന്നു.';

  @override
  String get onboardingPointKeys =>
      'നിങ്ങളുടെ കീകൾ നിങ്ങളുടേതാണ്. dokki-ക്ക് നിങ്ങളുടെ വോൾട്ട് വായിക്കാൻ കഴിയില്ല.';

  @override
  String get onboardingLookingForBackup =>
      'Google Drive-ൽ ബാക്കപ്പ് തിരയുന്നു…';

  @override
  String get onboardingRestoreMyVault => 'എന്റെ വോൾട്ട് പുനഃസ്ഥാപിക്കുക';

  @override
  String get onboardingContinueWithGoogle => 'Google ഉപയോഗിച്ച് തുടരുക';

  @override
  String get onboardingRestoreNote =>
      'ഇത് നിങ്ങളുടെ ആറ് വീണ്ടെടുക്കൽ വാക്കുകൾ മാത്രമേ തുറക്കൂ, മറ്റൊന്നും അല്ല.';

  @override
  String get onboardingGoogleNote =>
      'എൻക്രിപ്റ്റ് ചെയ്ത ബാക്കപ്പ് എവിടെ പോകണമെന്ന് നിങ്ങളുടെ Google അക്കൗണ്ട് തീരുമാനിക്കുന്നു. dokki-ക്കും Google-നും എൻക്രിപ്റ്റ് ചെയ്ത ഡാറ്റ മാത്രമേ കാണാനാകൂ.';

  @override
  String get onboardingBackupFoundTitle => 'ബാക്കപ്പ് കണ്ടെത്തി';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return '$account · വോൾട്ട് $date-ന് സൃഷ്ടിച്ചു. നിങ്ങളുടെ ആറ് വീണ്ടെടുക്കൽ വാക്കുകൾ ഇത് തുറക്കും.';
  }

  @override
  String get restoreChip => 'Google Drive-ൽ നിന്ന് പുനഃസ്ഥാപിക്കുക';

  @override
  String get restoreWordsTitle => 'നിങ്ങളുടെ ആറ് വീണ്ടെടുക്കൽ വാക്കുകൾ';

  @override
  String get restoreWordsBody =>
      'വോൾട്ട് സൃഷ്ടിച്ചപ്പോൾ നിങ്ങൾ എഴുതിവച്ച വാക്കുകൾ. നിങ്ങളുടെ Drive-ലെ സീൽ ചെയ്ത കീറിംഗ് ഇവയ്ക്ക് മാത്രമേ തുറക്കാനാകൂ — dokki-ക്കോ Google-നോ കഴിയില്ല.';

  @override
  String get restoreWordsLabel => 'ആറ് വാക്കുകൾ, ക്രമത്തിൽ';

  @override
  String get restoreWordsAlwaysEnglish =>
      'ആപ്പിന്റെ ഭാഷ ഏതായാലും, ഈ വാക്കുകൾ ഇംഗ്ലീഷിലാണ്.';

  @override
  String get restoreWordsNext =>
      'അടുത്തതായി, ഫോണിന്റെ വിരലടയാളം, മുഖം അല്ലെങ്കിൽ സ്ക്രീൻ ലോക്ക് ഉപയോഗിച്ച് ഇത് നിങ്ങളാണെന്ന് സ്ഥിരീകരിക്കുക.';

  @override
  String get restoreNoVault =>
      'ഈ Google അക്കൗണ്ടിന്റെ Drive-ൽ dokki വോൾട്ട് ഒന്നും കണ്ടെത്തിയില്ല.';

  @override
  String get restoreWrongWords =>
      'ആ വാക്കുകൾ കൊണ്ട് വോൾട്ട് തുറന്നില്ല. ആറ് വാക്കുകളും അവയുടെ ക്രമവും പരിശോധിക്കുക.';

  @override
  String get restoringTitle => 'Drive-ൽ നിന്ന് പുനഃസ്ഥാപിക്കുന്നു…';

  @override
  String get restoringSubtitle =>
      'സൈൻ ഇൻ ചെയ്യുന്നു, സീൽ ചെയ്ത കീറിംഗ് കൊണ്ടുവരുന്നു, നിങ്ങളുടെ കീ തുറക്കുന്നു.';

  @override
  String get passphraseChip => 'വീണ്ടെടുക്കൽ പാസ്‌ഫ്രേസ്';

  @override
  String get passphraseTitle => 'ഈ ആറ് വാക്കുകൾ എഴുതിവയ്ക്കുക';

  @override
  String get passphraseBody =>
      'ഈ ഫോൺ നഷ്ടപ്പെട്ടാൽ, റീസെറ്റ് ചെയ്താൽ, അല്ലെങ്കിൽ അതിന്റെ സ്ക്രീൻ ലോക്ക് മാറിയാൽ, വോൾട്ടിലേക്ക് തിരികെയെത്താനുള്ള ഏക വഴി ഈ പാസ്‌ഫ്രേസ് ആണ്. dokki-ക്ക് ഇത് നിങ്ങൾക്കായി വീണ്ടെടുക്കാൻ കഴിയില്ല.';

  @override
  String get passphraseAlwaysEnglish =>
      'ആപ്പിന്റെ ഭാഷ ഏതായാലും, ഈ വാക്കുകൾ എപ്പോഴും ഇംഗ്ലീഷിലാണ് — കാണിച്ചതുപോലെ തന്നെ കൃത്യമായി എഴുതുക.';

  @override
  String get passphraseCopied =>
      'പകർത്തി. ക്ലിപ്പ്ബോർഡ് 30 സെക്കൻഡിനുള്ളിൽ മായ്ക്കും.';

  @override
  String get passphraseWrittenDown =>
      'ഞാൻ ഈ വാക്കുകൾ സുരക്ഷിതമായ ഒരിടത്ത് എഴുതിവച്ചിട്ടുണ്ട്.';

  @override
  String get passphraseCreateVault => 'വോൾട്ട് സൃഷ്ടിക്കുക';

  @override
  String get failureInvalidAssetTitle => 'അത് പ്രവർത്തിച്ചില്ല';

  @override
  String get failureInvalidAssetDetail =>
      'ഇനം ആവശ്യപ്പെട്ടതുപോലെ സേവ് ചെയ്യാൻ കഴിഞ്ഞില്ല.';

  @override
  String get failureCorruptFileTitle => 'ഫയൽ വായിക്കാൻ കഴിഞ്ഞില്ല';

  @override
  String get failureCorruptFileDetail =>
      'ഈ ചിത്രത്തിന്റെ ഡാറ്റ കേടായതിനാൽ തുറക്കാൻ കഴിയില്ല.';

  @override
  String get failureUnsupportedFormatTitle => 'പിന്തുണയ്ക്കാത്ത ചിത്രം';

  @override
  String get failureUnsupportedFormatDetail =>
      'ഒരു JPEG, PNG അല്ലെങ്കിൽ WebP ചിത്രം തിരഞ്ഞെടുക്കുക.';

  @override
  String get failureMissingVersionTitle => 'പതിപ്പ് കണ്ടെത്തിയില്ല';

  @override
  String get failureMissingVersionDetail => 'ആ പതിപ്പ് ഇനി ഈ വോൾട്ടിൽ ഇല്ല.';

  @override
  String get failureBlobNotDownloadedTitle => 'ഇപ്പോഴും ഡൗൺലോഡ് ചെയ്യുന്നു';

  @override
  String get failureBlobNotDownloadedDetail =>
      'ഇത് മറ്റൊരു ഉപകരണത്തിൽ ചേർത്തതാണ്, അതിന്റെ ഫയൽ ഇതുവരെ ഇവിടെ എത്തിയിട്ടില്ല. സിങ്ക് ചെയ്യുക, തുടർന്ന് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get failureVersionNotRematerializableTitle =>
      'ഈ പതിപ്പ് പുനർനിർമ്മിക്കാൻ കഴിയില്ല';

  @override
  String get failureVersionNotRematerializableDetail =>
      'ഇതിന്റെ എഡിറ്റുകളിൽ വീണ്ടും ചെയ്യാൻ കഴിയാത്ത ഒരു ഘട്ടം ഉണ്ടായിരുന്നു, യഥാർത്ഥ ഡാറ്റ ഇപ്പോൾ ഇല്ല. മറ്റ് പതിപ്പുകളെ ബാധിച്ചിട്ടില്ല.';

  @override
  String get failureEntryInvariantViolatedTitle => 'ഇവിടെ അനുവദനീയമല്ല';

  @override
  String get failureEntryInvariantViolatedDetail =>
      'ആ മാറ്റം ഇനത്തെ അസാധുവായ അവസ്ഥയിലാക്കുമായിരുന്നു.';

  @override
  String get failureEncryptionFailedTitle => 'എൻക്രിപ്റ്റ് ചെയ്യാൻ കഴിഞ്ഞില്ല';

  @override
  String get failureEncryptionFailedDetail =>
      'ഒന്നും സേവ് ചെയ്തില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get failureIntegrityFailedTitle => 'സമഗ്രതാ പരിശോധന പരാജയപ്പെട്ടു';

  @override
  String get failureIntegrityFailedDetail =>
      'ഈ ഫയൽ dokki-ക്ക് പുറത്ത് മാറ്റം വരുത്തിയതാണ്, അത് കാണിക്കില്ല.';

  @override
  String get failureDecryptionFailedTitle => 'ഡീക്രിപ്റ്റ് ചെയ്യാൻ കഴിഞ്ഞില്ല';

  @override
  String get failureDecryptionFailedDetail =>
      'വോൾട്ട് കീയ്ക്ക് ഈ ഫയൽ തുറക്കാൻ കഴിഞ്ഞില്ല.';

  @override
  String get failureVaultLockedTitle => 'വോൾട്ട് ലോക്ക് ചെയ്തിരിക്കുന്നു';

  @override
  String get failureVaultLockedDetail => 'തുടരാൻ അൺലോക്ക് ചെയ്യുക.';

  @override
  String get failureKeystoreInvalidatedTitle => 'ഉപകരണ കീ റീസെറ്റ് ചെയ്തു';

  @override
  String get failureKeystoreInvalidatedDetail =>
      'ആക്‌സസ് തിരികെ നേടാൻ നിങ്ങളുടെ വീണ്ടെടുക്കൽ പാസ്‌ഫ്രേസ് ഉപയോഗിക്കുക.';

  @override
  String get failureBiometricChangedTitle => 'ബയോമെട്രിക് മാറി';

  @override
  String get failureBiometricChangedDetail =>
      'ഈ ഫോണിന്റെ സുരക്ഷാ ക്രമീകരണങ്ങൾ മാറിയതിനാൽ dokki-യുടെ കീ നീക്കം ചെയ്തു. നിങ്ങളുടെ വീണ്ടെടുക്കൽ പാസ്‌ഫ്രേസ് ഉപയോഗിക്കുക.';

  @override
  String get failureNoDeviceLockTitle => 'ആദ്യം സ്ക്രീൻ ലോക്ക് സജ്ജമാക്കുക';

  @override
  String get failureNoDeviceLockDetail =>
      'കീകൾ സംരക്ഷിക്കാൻ dokki-ക്ക് ഉപകരണത്തിന്റെ PIN, പാറ്റേൺ അല്ലെങ്കിൽ പാസ്‌വേഡ് വേണം.';

  @override
  String get failureHardwareFailureTitle => 'സുരക്ഷിത ഹാർഡ്‌വെയർ ലഭ്യമല്ല';

  @override
  String get failureHardwareFailureDetail =>
      'ഈ ഉപകരണത്തിന് ഇപ്പോൾ വോൾട്ട് തുറക്കാൻ കഴിയില്ല.';

  @override
  String get failureKeyRotationFailedTitle => 'കീ മാറ്റം പൂർത്തിയായില്ല';

  @override
  String get failureKeyRotationFailedDetail =>
      'നിങ്ങളുടെ ഡാറ്റ ഇപ്പോഴും മുമ്പത്തെ കീ ഉപയോഗിച്ച് വായിക്കാം.';

  @override
  String get failureKeyEpochUnknownTitle => 'മറ്റൊരു ഉപകരണത്തിൽ കീകൾ മാറ്റി';

  @override
  String get failureKeyEpochUnknownDetail =>
      'ഈ ഫോണിന്റെ കീകൾ അപ്‌ഡേറ്റ് ചെയ്യാൻ ക്രമീകരണങ്ങൾ → സിങ്കിൽ നിങ്ങളുടെ PIN-ഉം വീണ്ടെടുക്കൽ പാസ്‌ഫ്രേസും നൽകുക.';

  @override
  String get failureInsufficientStorageTitle => 'മതിയായ ഇടമില്ല';

  @override
  String get failureInsufficientStorageDetail =>
      'ഈ ഉപകരണത്തിൽ ഇടം ഒഴിവാക്കുക, തുടർന്ന് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get failureStorageIoTitle => 'സ്റ്റോറേജ് പിശക്';

  @override
  String get failureStorageIoDetail => 'ഫയൽ എഴുതാനോ വായിക്കാനോ കഴിഞ്ഞില്ല.';

  @override
  String get failureDatabaseTitle => 'ഡാറ്റാബേസ് പിശക്';

  @override
  String get failureDatabaseDetail => 'മാറ്റം രേഖപ്പെടുത്തിയില്ല.';

  @override
  String get failureMigrationFailedTitle => 'അപ്‌ഗ്രേഡ് പരാജയപ്പെട്ടു';

  @override
  String get failureMigrationFailedDetail =>
      'വോൾട്ട് ഡാറ്റാബേസ് അപ്‌ഗ്രേഡ് ചെയ്യാൻ കഴിഞ്ഞില്ല. ഒന്നും നഷ്ടപ്പെട്ടിട്ടില്ല.';

  @override
  String get failureInvalidExportDimensionsTitle =>
      'അസാധുവായ എക്‌സ്‌പോർട്ട് വലുപ്പം';

  @override
  String get failureInvalidExportDimensionsDetail =>
      'വീതി, ഉയരം, മാർജിനുകൾ എന്നിവ പരിശോധിക്കുക.';

  @override
  String get failureSizeUnattainableTitle =>
      'ആ ഫയൽ വലുപ്പത്തിൽ എത്താൻ കഴിയില്ല';

  @override
  String get failureSizeUnattainableDetail =>
      'ഏറ്റവും കുറഞ്ഞ ഗുണനിലവാരത്തിലും ഫലം പരിധിയേക്കാൾ വലുതാണ്. ചെറുതാക്കാൻ അനുവദിക്കുക അല്ലെങ്കിൽ പരിധി കൂട്ടുക.';

  @override
  String get failurePdfGenerationFailedTitle => 'PDF പരാജയപ്പെട്ടു';

  @override
  String get failurePdfGenerationFailedDetail =>
      'ഒരു പേജ് സൃഷ്ടിക്കാൻ കഴിഞ്ഞില്ല.';

  @override
  String get failureImageProcessingFailedTitle => 'എഡിറ്റ് പരാജയപ്പെട്ടു';

  @override
  String get failureImageProcessingFailedDetail =>
      'ചിത്രത്തിൽ മാറ്റം പ്രയോഗിക്കാൻ കഴിഞ്ഞില്ല. ഒന്നും മാറിയിട്ടില്ല.';

  @override
  String get failureSyncAuthRequiredTitle => 'വീണ്ടും സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get failureSyncAuthRequiredDetail =>
      'Google Drive ആക്‌സസിന്റെ കാലാവധി കഴിഞ്ഞു.';

  @override
  String get failureSyncTransportTitle => 'നെറ്റ്‌വർക്ക് പ്രശ്നം';

  @override
  String get failureSyncTransportDetail =>
      'നിങ്ങൾ വീണ്ടും ഓൺലൈനാകുമ്പോൾ സിങ്ക് തുടരും.';

  @override
  String get failureCloudRateLimitedTitle => 'വേഗത കുറയ്ക്കുന്നു';

  @override
  String get failureCloudRateLimitedDetail =>
      'Google Drive കാത്തിരിക്കാൻ ആവശ്യപ്പെട്ടു. സിങ്ക് സ്വയം വീണ്ടും ശ്രമിക്കും.';

  @override
  String get failureCloudQuotaExceededTitle => 'Drive നിറഞ്ഞു';

  @override
  String get failureCloudQuotaExceededDetail =>
      'Google Drive-ൽ ഇടം ഒഴിയുന്നത് വരെ അപ്‌ലോഡുകൾ നിർത്തിവച്ചിരിക്കുന്നു.';

  @override
  String get failureRemoteObjectMissingTitle => 'Drive-ൽ ഇല്ല';

  @override
  String get failureRemoteObjectMissingDetail =>
      'സിങ്ക് ചെയ്ത ഒരു ഫയൽ Drive-ൽ നിന്ന് ഇല്ലാതാക്കി. അത് വീണ്ടും അപ്‌ലോഡ് ചെയ്യും.';

  @override
  String get failureRemoteObjectTamperedTitle => 'Drive ഫയൽ നിരസിച്ചു';

  @override
  String get failureRemoteObjectTamperedDetail =>
      'സിങ്ക് ചെയ്ത ഒരു ഫയൽ സമഗ്രതാ പരിശോധനയിൽ പരാജയപ്പെട്ടു, അത് മാറ്റിനിർത്തി.';

  @override
  String get failureVersionConflictTitle => 'രണ്ട് ഉപകരണങ്ങളിൽ എഡിറ്റ് ചെയ്തു';

  @override
  String get failureVersionConflictDetail =>
      'രണ്ട് പതിപ്പുകളും സൂക്ഷിച്ചു. ഏത് കാണിക്കണമെന്ന് തിരഞ്ഞെടുക്കുക.';

  @override
  String get failureSyncRequiresUpgradeTitle => 'dokki അപ്‌ഡേറ്റ് ചെയ്യുക';

  @override
  String get failureSyncRequiresUpgradeDetail =>
      'ഈ പതിപ്പിന് ഇതുവരെ വായിക്കാൻ കഴിയാത്ത ഡാറ്റ മറ്റൊരു ഉപകരണം എഴുതി.';

  @override
  String get failureCancelledTitle => 'റദ്ദാക്കി';

  @override
  String get failureCancelledDetail => 'ഒന്നും മാറിയിട്ടില്ല.';

  @override
  String get failureInterruptedTitle => 'ഇടയ്ക്ക് നിന്നു';

  @override
  String get failureInterruptedDetail => 'ഇത് സ്വയം പുനരാരംഭിക്കും.';

  @override
  String get failureUnknownTitle => 'എന്തോ തകരാറ് സംഭവിച്ചു';

  @override
  String get failureUnknownDetail => 'വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get failureWrongPassphraseTitle => 'തെറ്റായ വീണ്ടെടുക്കൽ വാക്കുകൾ';

  @override
  String get failureActionChooseAnother => 'മറ്റൊന്ന് തിരഞ്ഞെടുക്കുക';

  @override
  String get failureActionRetry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get failureActionUnlock => 'അൺലോക്ക്';

  @override
  String get failureActionRecover => 'വീണ്ടെടുക്കുക';

  @override
  String get failureActionOpenSettings => 'ക്രമീകരണങ്ങൾ തുറക്കുക';

  @override
  String get failureActionFreeUpSpace => 'ഇടം ഒഴിവാക്കുക';

  @override
  String get failureActionSignIn => 'സൈൻ ഇൻ';

  @override
  String get failureActionReview => 'പരിശോധിക്കുക';

  @override
  String failureSnack(String title, String detail) {
    return '$title — $detail';
  }

  @override
  String entryTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ഫോട്ടോ',
      'id': 'ഐഡി കാർഡ്',
      'signature': 'ഒപ്പ്',
      'thumbprint': 'വിരലടയാളം',
      'document': 'രേഖ',
      'other': 'ഇനം',
    });
    return '$_temp0';
  }

  @override
  String entryTypePlural(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ഫോട്ടോകൾ',
      'id': 'ഐഡി കാർഡുകൾ',
      'signature': 'ഒപ്പുകൾ',
      'thumbprint': 'വിരലടയാളങ്ങൾ',
      'document': 'രേഖകൾ',
      'other': 'ഇനങ്ങൾ',
    });
    return '$_temp0';
  }

  @override
  String entryTypeHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'പാസ്‌പോർട്ട് ഫോട്ടോ, ഹെഡ്‌ഷോട്ട്, ഏതെങ്കിലും ഒറ്റ ചിത്രം.',
      'id': 'കാർഡിന്റെ മുൻഭാഗവും പിൻഭാഗവും, ഒരുമിച്ച് എഡിറ്റ് ചെയ്യുന്നു.',
      'signature': 'വെള്ളയിൽ നിങ്ങളുടെ ഒപ്പ്, ഫോമുകളിൽ ചേർക്കാൻ തയ്യാർ.',
      'thumbprint':
          'പെരുവിരലിൽ മഷി പുരട്ടി വെള്ളക്കടലാസിൽ അമർത്തുക, തുടർന്ന് നല്ല വെളിച്ചത്തിൽ നേരെ മുകളിൽ നിന്ന് ഫോട്ടോ എടുക്കുക. dokki അതിനെ വ്യക്തമായ അടയാളമാക്കും.',
      'document':
          'നിരവധി പേജുകൾ: പേജുകൾ ചേർക്കുക, ക്രമം മാറ്റുക, തുടർന്ന് ഒരൊറ്റ PDF ആയി എക്‌സ്‌പോർട്ട് ചെയ്യുക.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String entryUntitled(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'പേരില്ലാത്ത ഫോട്ടോ',
      'id': 'പേരില്ലാത്ത ഐഡി കാർഡ്',
      'signature': 'പേരില്ലാത്ത ഒപ്പ്',
      'thumbprint': 'പേരില്ലാത്ത വിരലടയാളം',
      'document': 'പേരില്ലാത്ത രേഖ',
      'other': 'പേരില്ലാത്തത്',
    });
    return '$_temp0';
  }

  @override
  String entryPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count പേജുകൾ',
      one: '1 പേജ്',
    );
    return '$_temp0';
  }

  @override
  String entrySideCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count വശങ്ങൾ',
      one: '1 വശം',
    );
    return '$_temp0';
  }

  @override
  String get homeLockNow => 'ഇപ്പോൾ ലോക്ക് ചെയ്യുക';

  @override
  String get homeSettings => 'ക്രമീകരണങ്ങൾ';

  @override
  String get homeEmptyTitle => 'നിങ്ങളുടെ വോൾട്ട് ശൂന്യമാണ്';

  @override
  String get homeEmptyMessage =>
      'ഒരു ഫോട്ടോ, ഐഡി കാർഡ്, ഒപ്പ്, വിരലടയാളം അല്ലെങ്കിൽ രേഖ ചേർക്കുക. എത്തുന്ന നിമിഷം തന്നെ എല്ലാം എൻക്രിപ്റ്റ് ചെയ്യപ്പെടുന്നു.';

  @override
  String homeEmptyFiltered(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ഇതുവരെ ഫോട്ടോകളില്ല',
      'id': 'ഇതുവരെ ഐഡി കാർഡുകളില്ല',
      'signature': 'ഇതുവരെ ഒപ്പുകളില്ല',
      'thumbprint': 'ഇതുവരെ വിരലടയാളങ്ങളില്ല',
      'document': 'ഇതുവരെ രേഖകളില്ല',
      'other': 'ഇതുവരെ ഒന്നുമില്ല',
    });
    return '$_temp0';
  }

  @override
  String get homeAdd => 'ചേർക്കുക';

  @override
  String get homeNoMatches => 'പൊരുത്തങ്ങളില്ല';

  @override
  String get homeNoMatchesMessage => 'മറ്റെന്തെങ്കിലും തിരഞ്ഞുനോക്കുക.';

  @override
  String get homeSearchHint => 'തലക്കെട്ടുകൾ തിരയുക';

  @override
  String get homeFilterAll => 'എല്ലാം';

  @override
  String get commonClear => 'മായ്ക്കുക';

  @override
  String get commonRetry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get addSheetTitle => 'വോൾട്ടിലേക്ക് ചേർക്കുക';

  @override
  String get addSheetSaving => 'എൻക്രിപ്റ്റ് ചെയ്ത് സേവ് ചെയ്യുന്നു…';

  @override
  String get sourceCamera => 'ക്യാമറ';

  @override
  String get sourceGallery => 'ഗാലറി';

  @override
  String get unlockEncryptedChip => 'ഈ ഉപകരണത്തിൽ എൻക്രിപ്റ്റ് ചെയ്തത്';

  @override
  String get unlockTitle => 'dokki ലോക്ക് ചെയ്തിരിക്കുന്നു';

  @override
  String get unlockButton => 'അൺലോക്ക് ചെയ്യുക';

  @override
  String get unlockPromptTitle => 'dokki അൺലോക്ക് ചെയ്യുക';

  @override
  String get unlockPromptSubtitle =>
      'നിങ്ങളുടെ വിരലടയാളം, മുഖം അല്ലെങ്കിൽ സ്ക്രീൻ ലോക്ക് ഉപയോഗിക്കുക';

  @override
  String get unlockKeyInvalidated =>
      'ഈ ഫോണിന്റെ സ്ക്രീൻ ലോക്ക് മാറിയതിനാൽ dokki-യുടെ കീ നീക്കം ചെയ്തു. വീണ്ടും സജ്ജമാക്കാൻ നിങ്ങളുടെ ആറ് വീണ്ടെടുക്കൽ വാക്കുകൾ നൽകുക.';

  @override
  String get unlockReasonUser =>
      'വിരലടയാളം, മുഖം അല്ലെങ്കിൽ സ്ക്രീൻ ലോക്ക് ഉപയോഗിച്ച് അൺലോക്ക് ചെയ്യുന്നത് വരെ രേഖകൾ സീൽ ചെയ്തിരിക്കും.';

  @override
  String get unlockReasonPlatform => 'സ്ക്രീൻ ഓഫായപ്പോൾ ലോക്ക് ചെയ്തു.';

  @override
  String get openingVault => 'നിങ്ങളുടെ വോൾട്ട് തുറക്കുന്നു…';

  @override
  String get openingTryAgain => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get openingLock => 'ലോക്ക്';

  @override
  String get timeJustNow => 'ഇപ്പോൾ';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count മിനിറ്റ് മുമ്പ്',
      one: '1 മിനിറ്റ് മുമ്പ്',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count മണിക്കൂർ മുമ്പ്',
      one: '1 മണിക്കൂർ മുമ്പ്',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'ഇന്നലെ';

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ദിവസം മുമ്പ്',
      one: '1 ദിവസം മുമ്പ്',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'റദ്ദാക്കുക';

  @override
  String get commonDelete => 'ഇല്ലാതാക്കുക';

  @override
  String get commonShare => 'പങ്കിടുക';

  @override
  String get commonSaveToDownloads => 'ഡൗൺലോഡുകളിലേക്ക് സേവ് ചെയ്യുക';

  @override
  String get detailAddPages => 'പേജുകൾ ചേർക്കുക';

  @override
  String get detailAddTheBack => 'പിൻഭാഗം ചേർക്കുക';

  @override
  String detailPagesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count പേജുകൾ ചേർത്തു.',
      one: 'പേജ് ചേർത്തു.',
    );
    return '$_temp0';
  }

  @override
  String get detailBackAdded => 'പിൻഭാഗം ചേർത്തു.';

  @override
  String get detailRemovePageTitle => 'ഈ പേജ് നീക്കം ചെയ്യണോ?';

  @override
  String get detailRemovePageBody =>
      'ഇത് വോൾട്ടിന്റെ ട്രാഷിലേക്ക് പോകും, 180 ദിവസത്തിന് ശേഷം ശാശ്വതമായി ഇല്ലാതാക്കും.';

  @override
  String get detailRemove => 'നീക്കം ചെയ്യുക';

  @override
  String detailDeleteTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ഈ ഫോട്ടോ ഇല്ലാതാക്കണോ?',
      'id': 'ഈ ഐഡി കാർഡ് ഇല്ലാതാക്കണോ?',
      'signature': 'ഈ ഒപ്പ് ഇല്ലാതാക്കണോ?',
      'thumbprint': 'ഈ വിരലടയാളം ഇല്ലാതാക്കണോ?',
      'document': 'ഈ രേഖ ഇല്ലാതാക്കണോ?',
      'other': 'ഈ ഇനം ഇല്ലാതാക്കണോ?',
    });
    return '$_temp0';
  }

  @override
  String get detailDeleteBody =>
      'ഇത് ഇപ്പോൾ തന്നെ വോൾട്ടിൽ നിന്ന് അപ്രത്യക്ഷമാകും, 180 ദിവസത്തിന് ശേഷം ശാശ്വതമായി ഇല്ലാതാക്കും, അതിനാൽ ഓഫ്‌ലൈൻ ഉപകരണത്തിനും അപ്‌ഡേറ്റ് ആകാം.';

  @override
  String get detailDeletedTitle => 'ഈ ഇനം ഇല്ലാതാക്കി';

  @override
  String get detailDeletedMessage => 'ഇത് ഇനി വോൾട്ടിൽ ഇല്ല.';

  @override
  String get detailEditDetails => 'വിശദാംശങ്ങൾ എഡിറ്റ് ചെയ്യുക';

  @override
  String get detailActionEdit => 'എഡിറ്റ്';

  @override
  String get detailActionHistory => 'ചരിത്രം';

  @override
  String get detailActionExport => 'എക്‌സ്‌പോർട്ട്';

  @override
  String get detailActionAddPage => 'പേജ് ചേർക്കുക';

  @override
  String get detailActionAddBack => 'പിൻഭാഗം';

  @override
  String get detailSectionDetails => 'വിശദാംശങ്ങൾ';

  @override
  String get detailSectionPages => 'പേജുകൾ';

  @override
  String get detailSectionRecentExports => 'സമീപകാല എക്‌സ്‌പോർട്ടുകൾ';

  @override
  String detailAddedUpdated(String added, String updated) {
    return 'ചേർത്തത് $added · അപ്‌ഡേറ്റ് ചെയ്തത് $updated';
  }

  @override
  String get slotFront => 'മുൻഭാഗം';

  @override
  String get slotBack => 'പിൻഭാഗം';

  @override
  String slotPageOf(int page, int total) {
    return 'പേജ് $page / $total';
  }

  @override
  String exportStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'CANCELLED': 'റദ്ദാക്കി',
      'FAILED': 'പരാജയപ്പെട്ടു',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportAgain => 'വീണ്ടും എക്‌സ്‌പോർട്ട് ചെയ്യുക';

  @override
  String get exportKeptUntilToday => 'ഇന്ന് വരെ സൂക്ഷിക്കും';

  @override
  String get exportKeptUntilTomorrow => 'നാളെ വരെ സൂക്ഷിക്കും';

  @override
  String exportKeptForDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ഇനി $count ദിവസം കൂടി സൂക്ഷിക്കും',
    );
    return '$_temp0';
  }

  @override
  String exportPaperName(String paper) {
    String _temp0 = intl.Intl.selectLogic(paper, {
      'A5': 'A5',
      'LETTER': 'Letter',
      'LEGAL': 'Legal',
      'CUSTOM': 'ഇഷ്ടാനുസൃത വലുപ്പം',
      'other': 'A4',
    });
    return '$_temp0';
  }

  @override
  String exportPurposePdf(String layout, String paper) {
    String _temp0 = intl.Intl.selectLogic(layout, {
      'sideBySide': '$paper PDF, അടുത്തടുത്ത്',
      'vertical': '$paper PDF, മുകളിലും താഴെയും',
      'grid': '$paper PDF, ഒരു പേജിൽ 4',
      'flow': '$paper PDF, കാർഡ് വലുപ്പത്തിൽ',
      'tile': '$paper PDF, പ്രിന്റ് ഷീറ്റ്',
      'other': '$paper PDF',
    });
    return '$_temp0';
  }

  @override
  String get exportPurposeLossless => 'ലോസ്‌ലെസ് PNG';

  @override
  String exportPurposeEmail(String size) {
    return 'ഇമെയിലിന് അനുയോജ്യം (≈$size)';
  }

  @override
  String get presetFullQuality => 'പൂർണ്ണ ഗുണനിലവാരം';

  @override
  String get presetA4Pdf => 'A4 PDF (പ്രിന്റിന് തയ്യാർ)';

  @override
  String get warnTargetSizeMissed =>
      'ആവശ്യപ്പെട്ട വലുപ്പത്തിന്റെ 10%-നുള്ളിൽ എത്തിക്കാൻ കഴിഞ്ഞില്ല; ഇതാണ് ഏറ്റവും അടുത്തത്.';

  @override
  String get warnQualityFloorReached =>
      'ഇതിലെത്താൻ ഏറ്റവും കുറഞ്ഞ ഗുണനിലവാരം വരെ കംപ്രസ് ചെയ്തു.';

  @override
  String get warnUpscaledBeyondSource => 'യഥാർത്ഥത്തേക്കാൾ വലുത് — വലുതാക്കി.';

  @override
  String get warnSourceEvicted =>
      'ഈ പതിപ്പ് ആദ്യം അതിന്റെ എഡിറ്റ് ചരിത്രത്തിൽ നിന്ന് പുനർനിർമ്മിച്ചു.';

  @override
  String get warnAspectRatioAdjusted => 'യോജിക്കാൻ അനുപാതം മാറ്റി.';

  @override
  String get warnSourceChanged =>
      'കൃത്യമായ പതിപ്പ് ലഭ്യമല്ലായിരുന്നു; പകരം നിലവിലുള്ളത് ഉപയോഗിച്ചു.';

  @override
  String get warnSuboptimalDpi =>
      'ആ വലുപ്പത്തിന് പ്രിന്റ് റെസല്യൂഷനേക്കാൾ കുറവ്.';

  @override
  String get warnDimensionsReducedForSize =>
      'നിങ്ങൾ നിശ്ചയിച്ച വലുപ്പത്തിൽ ഒതുങ്ങാൻ ചെറുതാക്കി — അതേ ആകൃതി, കുറഞ്ഞ പിക്സലുകൾ.';

  @override
  String get warnBelowMinimumSize =>
      'നിങ്ങൾ നിശ്ചയിച്ച കുറഞ്ഞ വലുപ്പത്തിൽ എത്താൻ കഴിഞ്ഞില്ല; യഥാർത്ഥത്തിൽ നിന്ന് ഇതിലും വലുതാകില്ല.';

  @override
  String get commonSave => 'സേവ് ചെയ്യുക';

  @override
  String get commonClose => 'അടയ്ക്കുക';

  @override
  String get commonReset => 'റീസെറ്റ്';

  @override
  String get editTitle => 'എഡിറ്റ്';

  @override
  String get editUndo => 'പഴയപടിയാക്കുക';

  @override
  String get editPreviewUnavailable => 'പ്രിവ്യൂ ലഭ്യമല്ല';

  @override
  String get editHintIdle =>
      'എഡിറ്റുകൾ ആദ്യം ഇവിടെ കാണിക്കും. നിങ്ങൾ സേവ് ചെയ്യുന്നത് വരെ ഒന്നും മാറില്ല.';

  @override
  String editHintPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count എഡിറ്റുകൾ ബാക്കിയുണ്ട്. സേവ് ചെയ്താൽ പുതിയ പതിപ്പ് ഉണ്ടാകും; നിലവിലുള്ളത് ചരിത്രത്തിൽ നിൽക്കും.',
      one:
          '1 എഡിറ്റ് ബാക്കിയുണ്ട്. സേവ് ചെയ്താൽ പുതിയ പതിപ്പ് ഉണ്ടാകും; നിലവിലുള്ളത് ചരിത്രത്തിൽ നിൽക്കും.',
    );
    return '$_temp0';
  }

  @override
  String get editToolStraighten => 'നേരെയാക്കുക';

  @override
  String get editToolCrop => 'ക്രോപ്പ്';

  @override
  String get editToolRotate => 'തിരിക്കുക';

  @override
  String get editToolReduceNoise => 'നോയ്‌സ് കുറയ്ക്കുക';

  @override
  String get editToolFilter => 'ഫിൽട്ടർ';

  @override
  String get editToolBackdrop => 'പശ്ചാത്തലം';

  @override
  String get editDenoiseSubtitle =>
      'അരികുകളും അക്ഷരങ്ങളും വ്യക്തമായി നിലനിർത്തി ക്യാമറ നോയ്‌സ് കുറയ്ക്കുന്നു.';

  @override
  String denoiseStrength(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'light': 'ലഘു',
      'medium': 'ഇടത്തരം',
      'strong': 'ശക്തം',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editFilterSubtitle => 'ഡോക്യുമെന്റ് സ്കാനറുകളുടെ രൂപങ്ങൾ.';

  @override
  String get editApplyFilter => 'ഫിൽട്ടർ പ്രയോഗിക്കുക';

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'മാജിക് കളർ',
      'lighten': 'തെളിച്ചം കൂട്ടുക',
      'grayscale': 'ഗ്രേസ്‌കെയിൽ',
      'blackAndWhite': 'കറുപ്പും വെളുപ്പും',
      'thumbImpression': 'പെരുവിരലടയാളം',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String filterHint(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'തിളക്കമുള്ള നിറങ്ങൾ, വ്യക്തമായ അക്ഷരങ്ങൾ.',
      'lighten': 'പേജിന്റെ മങ്ങിയ ഫോട്ടോയ്ക്ക് തെളിച്ചം കൂട്ടുന്നു.',
      'grayscale': 'നിറം നീക്കി, നിഴൽ നിലനിർത്തുന്നു.',
      'blackAndWhite': 'വെള്ളയിൽ വ്യക്തമായ കറുപ്പ്, ഫാക്സ് പോലെ.',
      'thumbImpression':
          'വെള്ളയിൽ കടുത്ത വരകൾ, അടയാളത്തിന് ചുറ്റും ചതുരമായി ക്രോപ്പ്.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editBackdropSubtitle =>
      'വ്യക്തിയെ കണ്ടെത്തി, അവരുടെ പിന്നിലുള്ളതെല്ലാം നീക്കി, ആ സ്ഥലത്ത് നിങ്ങൾ തിരഞ്ഞെടുത്ത നിറം നിറയ്ക്കുന്നു — തിരക്കുള്ള മുറി പോലും മാറും. ഇത് ഫോണിൽ തന്നെ പ്രവർത്തിക്കുന്നു; ഫോട്ടോ എവിടേക്കും അപ്‌ലോഡ് ചെയ്യില്ല.';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'ഇളം നീല',
      'white': 'വെള്ള',
      'offWhite': 'മങ്ങിയ വെള്ള',
      'grey': 'ചാരനിറം',
      'red': 'ചുവപ്പ്',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editReplaceBackground => 'പശ്ചാത്തലം മാറ്റുക';

  @override
  String get editChipRotated => 'തിരിച്ചു';

  @override
  String get editChipCropped => 'ക്രോപ്പ് ചെയ്തു';

  @override
  String get editChipStraightened => 'നേരെയാക്കി';

  @override
  String editChipDenoised(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'light': 'നോയ്‌സ് കുറച്ചു (ലഘു)',
      'medium': 'നോയ്‌സ് കുറച്ചു (ഇടത്തരം)',
      'strong': 'നോയ്‌സ് കുറച്ചു (ശക്തം)',
      'other': 'നോയ്‌സ് കുറച്ചു',
    });
    return '$_temp0';
  }

  @override
  String editChipBackdrop(String color) {
    return 'പശ്ചാത്തലം: $color';
  }

  @override
  String get editSaving => 'സേവ് ചെയ്യുന്നു…';

  @override
  String editSavingOf(int done, int total) {
    return '$total-ൽ $done സേവ് ചെയ്യുന്നു…';
  }

  @override
  String get editSavedOne =>
      'സേവ് ചെയ്തു. മുമ്പത്തെ പതിപ്പ് ചരിത്രത്തിൽ സൂക്ഷിച്ചിരിക്കുന്നു.';

  @override
  String editSavedAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'എല്ലാ $count പേജുകളിലും സേവ് ചെയ്തു. മുമ്പത്തെ പതിപ്പുകൾ ചരിത്രത്തിൽ സൂക്ഷിച്ചിരിക്കുന്നു.',
    );
    return '$_temp0';
  }

  @override
  String editSavedAllSides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'എല്ലാ $count വശങ്ങളിലും സേവ് ചെയ്തു. മുമ്പത്തെ പതിപ്പുകൾ ചരിത്രത്തിൽ സൂക്ഷിച്ചിരിക്കുന്നു.',
    );
    return '$_temp0';
  }

  @override
  String editSavedSomePages(int done, int total, int failed, String reason) {
    return '$total-ൽ $done പേജുകളിൽ സേവ് ചെയ്തു; $failed-ൽ പ്രയോഗിക്കാൻ കഴിഞ്ഞില്ല ($reason).';
  }

  @override
  String editSavedSomeSides(int done, int total, int failed, String reason) {
    return '$total-ൽ $done വശങ്ങളിൽ സേവ് ചെയ്തു; $failed-ൽ പ്രയോഗിക്കാൻ കഴിഞ്ഞില്ല ($reason).';
  }

  @override
  String get editApplyAllPagesTitle => 'എല്ലാ പേജുകളിലും പ്രയോഗിക്കണോ?';

  @override
  String editApplyAllPagesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'അതേ എഡിറ്റുകൾ എല്ലാ $count പേജുകൾക്കും പുതിയ പതിപ്പാകും.',
    );
    return '$_temp0';
  }

  @override
  String get editApplyBothSidesTitle => 'രണ്ട് വശങ്ങളിലും പ്രയോഗിക്കണോ?';

  @override
  String get editApplyBothSidesBody =>
      'അതേ എഡിറ്റുകൾ മറുവശത്തിനും പുതിയ പതിപ്പാകും.';

  @override
  String get editThisPageOnly => 'ഈ പേജ് മാത്രം';

  @override
  String get editThisSideOnly => 'ഈ വശം മാത്രം';

  @override
  String editAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'എല്ലാ $count പേജുകളും',
    );
    return '$_temp0';
  }

  @override
  String get editBothSides => 'രണ്ട് വശങ്ങളും';

  @override
  String get editDiscardTitle => 'എഡിറ്റുകൾ ഉപേക്ഷിക്കണോ?';

  @override
  String get editDiscardBody => 'ഇതുവരെ ഒന്നും സേവ് ചെയ്തിട്ടില്ല.';

  @override
  String get editKeepEditing => 'എഡിറ്റിംഗ് തുടരുക';

  @override
  String get editDiscard => 'ഉപേക്ഷിക്കുക';

  @override
  String get cropFree => 'സ്വതന്ത്രം';

  @override
  String get cropHint =>
      'കോണുകൾ വലിക്കുക, അല്ലെങ്കിൽ ആകൃതി ലോക്ക് ചെയ്യാൻ ഒരു ആകൃതി തിരഞ്ഞെടുക്കുക.';

  @override
  String get cropSquare => 'സമചതുരം';

  @override
  String get cropA4Page => 'A4 പേജ്';

  @override
  String printSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passport': 'പാസ്‌പോർട്ട് 35 × 45',
      'stamp': 'സ്റ്റാമ്പ് 20 × 25',
      'visa': 'വിസ 2 × 2 in',
      'square': 'സമചതുരം 1:1',
      'postcard': 'പോസ്റ്റ്കാർഡ് 4 × 6 in',
      'formBox': 'ഫോം ബോക്സ് 35 × 15',
      'wide': 'വീതിയുള്ളത് 50 × 20',
      'cheque': 'ചെക്ക് 60 × 15',
      'impression': 'അടയാളം 25 × 25',
      'small': 'ചെറുത് 20 × 20',
      'box': 'ബോക്സ് 35 × 35',
      'card': 'കാർഡ് 85.6 × 54',
      'halfCard': 'പകുതി കാർഡ് 43 × 54',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get cornerTitle => 'കോണുകൾ ക്രമീകരിക്കുക';

  @override
  String get cornerAuto => 'ഓട്ടോ';

  @override
  String get cornerNotConvex =>
      'കോണുകൾ പരസ്പരം കടന്നുപോകരുത്: ആകൃതി ഉത്തലമായി (convex) നിലനിർത്തുക.';

  @override
  String get cornerNothingFound =>
      'അരികുകൾ സ്വയം കണ്ടെത്തിയില്ല — കോണുകൾ രേഖയുടെ മുകളിലേക്ക് വലിക്കുക.';

  @override
  String get cornerDrag => 'കോണുകൾ രേഖയുടെ അരികുകളിലേക്ക് വലിക്കുക.';

  @override
  String get historyExplain =>
      'യഥാർത്ഥമായത് എന്നേക്കും സൂക്ഷിക്കും. സമീപകാല എഡിറ്റുകൾ അവയുടെ പിക്സലുകൾ സൂക്ഷിക്കുന്നു; പഴയവ അവയുടെ രീതി സൂക്ഷിച്ച് ആവശ്യമുള്ളപ്പോൾ പുനർനിർമ്മിക്കുന്നു.';

  @override
  String get historyOriginal => 'യഥാർത്ഥം';

  @override
  String get historyDownloading => 'Drive-ൽ നിന്ന് ഡൗൺലോഡ് ചെയ്യുന്നു';

  @override
  String get historyRebuilds => 'ആവശ്യമുള്ളപ്പോൾ പുനർനിർമ്മിക്കുന്നു';

  @override
  String get historyUnavailable => 'ലഭ്യമല്ല';

  @override
  String get historyCurrent => 'നിലവിലുള്ളത്';

  @override
  String opName(String op) {
    String _temp0 = intl.Intl.selectLogic(op, {
      'crop': 'ക്രോപ്പ്',
      'perspective': 'നേരെയാക്കൽ',
      'rotate': 'തിരിക്കൽ',
      'brightness': 'തെളിച്ചം',
      'contrast': 'കോൺട്രാസ്റ്റ്',
      'exposure': 'എക്സ്പോഷർ',
      'sharpen': 'ഷാർപ്‌നെസ്',
      'denoise': 'നോയ്‌സ് കുറയ്ക്കൽ',
      'resize': 'വലുപ്പം മാറ്റൽ',
      'filter': 'ഫിൽട്ടർ',
      'background': 'പശ്ചാത്തലം',
      'other': 'എഡിറ്റ്',
    });
    return '$_temp0';
  }

  @override
  String get detailsFieldTitle => 'തലക്കെട്ട്';

  @override
  String get detailsFieldNote => 'കുറിപ്പ്';

  @override
  String get detailsFieldTags => 'ടാഗുകൾ';

  @override
  String get detailsTagsHelper => 'കോമ ഉപയോഗിച്ച് വേർതിരിക്കുക';

  @override
  String get commonDone => 'പൂർത്തിയായി';

  @override
  String get downloadsUnavailable => 'ഈ ഉപകരണത്തിൽ ഡൗൺലോഡ്സ് ഫോൾഡർ ഇല്ല.';

  @override
  String downloadsSaved(String name) {
    return 'ഡൗൺലോഡുകളിലേക്ക് സേവ് ചെയ്തു: $name';
  }

  @override
  String dimensionMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'source': 'യഥാർത്ഥ വലുപ്പം',
      'common': 'സാധാരണ വലുപ്പങ്ങൾ',
      'pixels': 'പിക്സലുകൾ',
      'cm': 'സെന്റിമീറ്റർ',
      'inch': 'ഇഞ്ച്',
      'ratio': 'അനുപാതം',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ratioPreset(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'square': 'സമചതുരം 1:1',
      'portrait34': 'പോർട്രെയ്റ്റ് 3:4',
      'landscape43': 'ലാൻഡ്‌സ്കേപ്പ് 4:3',
      'portrait23': 'പോർട്രെയ്റ്റ് 2:3',
      'widescreen916': 'വൈഡ്‌സ്ക്രീൻ 9:16',
      'passport': 'പാസ്‌പോർട്ട് ഫോട്ടോ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportTitle => 'എക്‌സ്‌പോർട്ട്';

  @override
  String get exportSubtitle => 'നിങ്ങൾ പങ്കിടുമ്പോൾ ഫയൽ വോൾട്ട് വിട്ടുപോകും.';

  @override
  String get exportKeepTitle => 'ഫയൽ 7 ദിവസം സൂക്ഷിക്കുക';

  @override
  String get exportKeepSubtitle =>
      'വീണ്ടും എക്‌സ്‌പോർട്ട് ചെയ്യാതെ ചരിത്രത്തിൽ നിന്ന് വീണ്ടും പങ്കിടുക. ഇത് വോൾട്ടിൽ എൻക്രിപ്റ്റ് ചെയ്ത നിലയിൽ നിൽക്കും.';

  @override
  String get exportPagesNone => 'കുറഞ്ഞത് ഒരു പേജെങ്കിലും തിരഞ്ഞെടുക്കുക.';

  @override
  String exportPagesOne(int total) {
    return '$total-ൽ 1 പേജ് · JPEG, PNG അല്ലെങ്കിൽ PDF';
  }

  @override
  String exportPagesSome(int count, int total) {
    return '$total-ൽ $count പേജുകൾ · PDF';
  }

  @override
  String get exportPages => 'പേജുകൾ';

  @override
  String get exportAllPages => 'എല്ലാ പേജുകളും';

  @override
  String get exportPaper => 'പേപ്പർ';

  @override
  String get exportLayout => 'ലേഔട്ട്';

  @override
  String get exportPortrait => 'പോർട്രെയ്റ്റ്';

  @override
  String get exportLandscape => 'ലാൻഡ്‌സ്കേപ്പ്';

  @override
  String get exportPerPage => 'ഓരോ പേജിലും';

  @override
  String get exportPerPageCard => 'കാർഡ്';

  @override
  String get exportPerPageSide => '2 അടുത്തടുത്ത്';

  @override
  String get exportPerPageStack => '2 മുകളിലും താഴെയും';

  @override
  String exportEachCopyPrints(String size) {
    return 'ഓരോ പകർപ്പും $size വലുപ്പത്തിൽ പ്രിന്റ് ചെയ്യും.';
  }

  @override
  String exportCopyPrintsAtShape(int width, int height, String name) {
    return 'ഈ ചിത്രത്തിന്റെ ആകൃതിയിൽ ഓരോ പകർപ്പും $width × $height mm-ൽ പ്രിന്റ് ചെയ്യും. കൃത്യമായി യോജിക്കാൻ, എഡിറ്റിൽ $name-ലേക്ക് ക്രോപ്പ് ചെയ്യുക.';
  }

  @override
  String get exportPrintSize => 'പ്രിന്റ് വലുപ്പം';

  @override
  String get exportFitPage => 'പേജിൽ ഒതുക്കുക';

  @override
  String get exportCopies => 'പകർപ്പുകൾ';

  @override
  String get exportDimensions => 'അളവുകൾ';

  @override
  String get exportPickSize => 'ഒരു വലുപ്പം തിരഞ്ഞെടുക്കുക.';

  @override
  String exportSizeAtDpi(String size, int dpi, int width, int height) {
    return '$size, $dpi dpi-ൽ — $width × $height px.';
  }

  @override
  String get exportLongEdge => 'നീളമുള്ള വശം (px)';

  @override
  String get exportWidth => 'വീതി';

  @override
  String get exportHeight => 'ഉയരം';

  @override
  String get exportDpi => 'DPI';

  @override
  String get exportNeedWidthOrHeight =>
      'വീതി അല്ലെങ്കിൽ ഉയരം (അല്ലെങ്കിൽ രണ്ടും) നൽകുക.';

  @override
  String get exportSizeRange => 'വലുപ്പ പരിധി';

  @override
  String get exportMinKb => 'കുറഞ്ഞത് (KB)';

  @override
  String get exportNoFloor => 'കുറഞ്ഞ പരിധിയില്ല';

  @override
  String get exportMaxKb => 'പരമാവധി (KB)';

  @override
  String get exportNoCeiling => 'പരമാവധി പരിധിയില്ല';

  @override
  String get exportRangeInvalid => 'കുറഞ്ഞത് പരമാവധിയേക്കാൾ കൂടുതലാകരുത്.';

  @override
  String get exportRangeBestEffort =>
      'കഴിയുന്നത്ര ശ്രമം: ഉള്ളടക്കം കൃത്യമായി ആ പരിധിയിൽ എത്താൻ കഴിയുന്നില്ലെങ്കിൽ കംപ്രഷൻ അൽപ്പം പുറത്ത് പോയേക്കാം.';

  @override
  String get footerTitle => 'ഫോട്ടോയ്ക്ക് താഴെ ഫൂട്ടർ';

  @override
  String get footerSubtitle =>
      'ഫോം ആവശ്യപ്പെടുന്നതുപോലെ, ഓരോ പകർപ്പിന്റെയും താഴെയുള്ള പട്ടയിൽ പ്രിന്റ് ചെയ്യും.';

  @override
  String get footerName => 'പേര്';

  @override
  String get footerNameHint => 'തീയതി മാത്രം വേണമെങ്കിൽ ശൂന്യമായി വിടുക';

  @override
  String get footerAddDate => 'ഇന്നത്തെ തീയതി ചേർക്കുക';

  @override
  String get footerBandNote =>
      'ഈ വരി ചിത്രത്തിന് താഴെ 6 mm പട്ടയിൽ വരും; ചിത്രം നിങ്ങൾ തിരഞ്ഞെടുത്ത പ്രിന്റ് വലുപ്പത്തിൽ തന്നെ നിൽക്കും.';

  @override
  String get footerLatinOnly =>
      'പ്രിന്റ് ചെയ്യുന്ന ഫൂട്ടർ ലാറ്റിൻ അക്ഷരങ്ങൾ മാത്രമേ സ്വീകരിക്കൂ. ശരിയായി പ്രിന്റ് ചെയ്യാൻ പേര് ഇംഗ്ലീഷ് അക്ഷരങ്ങളിൽ (A–Z) ടൈപ്പ് ചെയ്യുക.';

  @override
  String presetName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'full': 'പൂർണ്ണ ഗുണനിലവാരം',
      'a4pdf': 'A4 PDF (പ്രിന്റിന് തയ്യാർ)',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String presetHint(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'a4pdf':
          'ഓരോ സ്കാനും ഒരു A4 പേജിൽ; ഐഡി കാർഡിന്റെ മുൻഭാഗവും പിൻഭാഗവും കാർഡ് വലുപ്പത്തിൽ, ഫോട്ടോകോപ്പി പോലെ.',
      'other': 'പ്രിന്റിനും രേഖകൾക്കും ഏറ്റവും നല്ലത്.',
    });
    return '$_temp0';
  }

  @override
  String get exportExporting => 'എക്‌സ്‌പോർട്ട് ചെയ്യുന്നു';

  @override
  String get exportReadyTitle => 'പങ്കിടാൻ തയ്യാർ';

  @override
  String get exportLeavesUnencrypted =>
      'പങ്കിടുമ്പോൾ എൻക്രിപ്ഷൻ ഇല്ലാതെ വോൾട്ട് വിട്ടുപോകും';

  @override
  String get exportKeptSevenDays => '7 ദിവസം സൂക്ഷിക്കും';

  @override
  String get exportStageChecking => 'അഭ്യർത്ഥന പരിശോധിക്കുന്നു…';

  @override
  String get exportStagePages => 'പേജുകൾ കണ്ടെത്തുന്നു…';

  @override
  String get exportStagePreparing => 'ഡീക്രിപ്റ്റ് ചെയ്ത് തയ്യാറാക്കുന്നു…';

  @override
  String get exportStageSizing => 'ശരിയായ വലുപ്പം കണ്ടെത്തുന്നു…';

  @override
  String get exportStageEncoding => 'എൻകോഡ് ചെയ്യുന്നു…';

  @override
  String get exportStageSealing => 'ഫലം സീൽ ചെയ്യുന്നു…';

  @override
  String get exportStageRecording => 'രേഖപ്പെടുത്തുന്നു…';

  @override
  String get settingsSecurity => 'സുരക്ഷ';

  @override
  String settingsModifiedDevice(String signals) {
    return 'ഈ ഉപകരണത്തിൽ മാറ്റങ്ങളുടെ ലക്ഷണങ്ങളുണ്ട് ($signals). സുരക്ഷ തകർന്ന ഉപകരണത്തിൽ തുറന്ന വോൾട്ട് സംരക്ഷിക്കാൻ കഴിയില്ല.';
  }

  @override
  String get settingsDevKeysTitle => 'ഡെവലപ്‌മെന്റ് ബിൽഡ്: സോഫ്റ്റ്‌വെയർ കീകൾ';

  @override
  String get settingsDevKeysBody =>
      'കീകൾ സോഫ്റ്റ്‌വെയറിൽ നിങ്ങളുടെ PIN-ൽ നിന്ന് ഉണ്ടാക്കുന്നു. ഡാറ്റ എൻക്രിപ്റ്റ് ചെയ്തതാണ്, പക്ഷേ മോഷ്ടിച്ച ഡാറ്റാബേസ് ഓഫ്‌ലൈനിൽ തകർക്കാം. Keystore അടിസ്ഥാനമാക്കിയ ബിൽഡ് ഈ അപകടം ഒഴിവാക്കുന്നു.';

  @override
  String get settingsHardwareKeysTitle => 'ഹാർഡ്‌വെയർ സുരക്ഷാ കീകൾ';

  @override
  String get settingsHardwareKeysBody =>
      'നിങ്ങളുടെ മാസ്റ്റർ കീ ഈ ഉപകരണത്തിന്റെ സുരക്ഷിത ഹാർഡ്‌വെയറുമായും നിങ്ങളുടെ PIN-മായും ബന്ധിപ്പിച്ചിരിക്കുന്നു.';

  @override
  String get settingsAutoLock => 'സ്വയം ലോക്ക്';

  @override
  String get settingsAutoLockScreenOff =>
      'ഫോണിന്റെ സ്ക്രീൻ ഓഫാകുമ്പോൾ ലോക്ക് ആകും';

  @override
  String get settingsRotateKeys => 'എൻക്രിപ്ഷൻ കീകൾ മാറ്റുക';

  @override
  String get settingsRotateKeysIdle =>
      'പുതിയ മാസ്റ്റർ കീ; ഓരോ ഫയലും അതിൽ വീണ്ടും പൊതിയുന്നു';

  @override
  String settingsRotateKeysRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ഫയലുകൾ പുതിയ കീയിൽ പൊതിയുന്നു: $count ബാക്കി. അതിനിടയിൽ വോൾട്ട് ഉപയോഗിക്കാം.',
    );
    return '$_temp0';
  }

  @override
  String get settingsLockNow => 'ഇപ്പോൾ ലോക്ക് ചെയ്യുക';

  @override
  String get settingsStorage => 'സ്റ്റോറേജ്';

  @override
  String get settingsAbout => 'വിവരം';

  @override
  String settingsDevice(String id) {
    return 'ഉപകരണം $id';
  }

  @override
  String get settingsLicenses => 'ഓപ്പൺ സോഴ്‌സ് ലൈസൻസുകൾ';

  @override
  String get settingsPrivacyNote =>
      'dokki ഒരു സെർവറും പ്രവർത്തിപ്പിക്കുന്നില്ല, ഒരു ഡാറ്റയും ശേഖരിക്കുന്നില്ല. നിങ്ങൾ Google Drive ബന്ധിപ്പിക്കുന്നത് വരെ ഒന്നും ഈ ഫോൺ വിട്ടുപോകില്ല, അപ്പോഴും എൻക്രിപ്റ്റ് ചെയ്ത രൂപത്തിൽ മാത്രം.';

  @override
  String get storageMeasuring => 'അളക്കുന്നു…';

  @override
  String get storageVault => 'വോൾട്ട് സ്റ്റോറേജ്';

  @override
  String storageBreakdown(
    String documents,
    String thumbnails,
    String exports,
    String sync,
  ) {
    return 'രേഖകൾ $documents · തംബ്‌നെയിലുകൾ $thumbnails · എക്‌സ്‌പോർട്ടുകൾ $exports · സിങ്ക് $sync';
  }

  @override
  String storageTotal(String total) {
    return 'ആകെ $total';
  }

  @override
  String storageTotalFree(String total, String free) {
    return 'ആകെ $total · $free ഒഴിവ്';
  }

  @override
  String get storageNearlyFull =>
      'സ്റ്റോറേജ് ഏതാണ്ട് നിറഞ്ഞു. ആദ്യം തംബ്‌നെയിലുകൾ ചെറുതാകും; ഇടം കിട്ടുന്നത് വരെ പുതിയ ഇമ്പോർട്ടുകൾ നിൽക്കും.';

  @override
  String get syncTitle => 'സിങ്ക്';

  @override
  String get syncConnect => 'Google Drive ബന്ധിപ്പിക്കുക';

  @override
  String get syncConnectBody =>
      'നിങ്ങളുടെ സ്വന്തം Drive-ലേക്ക് എൻക്രിപ്റ്റ് ചെയ്ത സിങ്ക്. എല്ലാം ഈ ഉപകരണത്തിൽ നിന്ന് മുൻകൂട്ടി സീൽ ചെയ്താണ് പോകുന്നത് — Google-ന് എൻക്രിപ്റ്റ് ചെയ്ത ഡാറ്റ മാത്രമേ കാണാനാകൂ, ഉള്ളടക്കം ഒരിക്കലുമില്ല.';

  @override
  String get syncConnected => 'Google Drive ബന്ധിപ്പിച്ചു';

  @override
  String get syncSyncing => 'സിങ്ക് ചെയ്യുന്നു…';

  @override
  String syncPendingConflicts(int pending, int conflicts) {
    return '$pending ബാക്കി · $conflicts വൈരുദ്ധ്യങ്ങൾ';
  }

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ബാക്കി',
    );
    return '$_temp0';
  }

  @override
  String syncConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'പരിശോധിക്കാൻ $count വൈരുദ്ധ്യങ്ങൾ',
      one: 'പരിശോധിക്കാൻ 1 വൈരുദ്ധ്യം',
    );
    return '$_temp0';
  }

  @override
  String get syncWaitingFirst => 'ആദ്യ സിങ്കിനായി കാത്തിരിക്കുന്നു';

  @override
  String syncUpToDate(String when) {
    return 'കാലികം · അവസാന സിങ്ക് $when';
  }

  @override
  String get syncKeysRotatedTitle => 'മറ്റൊരു ഉപകരണത്തിൽ കീകൾ മാറ്റി';

  @override
  String get syncKeysRotatedBody =>
      'ഈ ഫോണിന്റെ കീകൾ അപ്‌ഡേറ്റ് ചെയ്യാൻ നിങ്ങളുടെ PIN-ഉം വീണ്ടെടുക്കൽ പാസ്‌ഫ്രേസും നൽകുക. അതുവരെ സിങ്ക് കാത്തിരിക്കും.';

  @override
  String get syncNow => 'ഇപ്പോൾ സിങ്ക് ചെയ്യുക';

  @override
  String get syncNowBody => 'ഓരോ മാറ്റവും ഉടൻ അപ്‌ലോഡ് ചെയ്യുന്നു.';

  @override
  String get syncDisconnect => 'വിച്ഛേദിക്കുക';

  @override
  String get syncDisconnectBody =>
      'സീൽ ചെയ്ത ഡാറ്റ Drive-ൽ നിൽക്കും; ഈ ഉപകരണം സിങ്ക് ചെയ്യുന്നത് നിർത്തും.';

  @override
  String get keysFieldPassphrase => 'വീണ്ടെടുക്കൽ പാസ്‌ഫ്രേസ്';

  @override
  String get mergeKeysTitle => 'എൻക്രിപ്ഷൻ കീകൾ അപ്‌ഡേറ്റ് ചെയ്യുക';

  @override
  String get mergeKeysBody =>
      'മറ്റൊരു ഉപകരണം വോൾട്ടിന്റെ കീകൾ മാറ്റി. നിങ്ങളുടെ വീണ്ടെടുക്കൽ പാസ്‌ഫ്രേസ് Drive-ൽ നിന്ന് പുതിയ കീകൾ തുറക്കുന്നു; നിങ്ങളുടെ ഫോണിന്റെ ലോക്ക് അവയെ ഈ ഫോണിൽ സീൽ ചെയ്യുന്നു. അതുവരെ ഒന്നും ഡൗൺലോഡ് ചെയ്യുകയോ മാറ്റുകയോ ചെയ്തിട്ടില്ല.';

  @override
  String get mergeKeysUpToDate => 'കീകൾ ഇതിനകം കാലികമായിരുന്നു.';

  @override
  String get mergeKeysUpdated =>
      'കീകൾ അപ്‌ഡേറ്റ് ചെയ്തു. സിങ്ക് പുനരാരംഭിക്കുന്നു.';

  @override
  String get mergeKeysUpdating => 'അപ്‌ഡേറ്റ് ചെയ്യുന്നു…';

  @override
  String get mergeKeysUpdate => 'കീകൾ അപ്‌ഡേറ്റ് ചെയ്യുക';

  @override
  String get mergeKeysNotNow => 'ഇപ്പോൾ വേണ്ട';

  @override
  String get rotateKeysBody =>
      'ഒരു പുതിയ മാസ്റ്റർ കീ ഉണ്ടാക്കുന്നു, വോൾട്ട് ഉടൻ അതിലേക്ക് മാറുന്നു. തുടർന്ന് നിങ്ങളുടെ ഫയലുകൾ പശ്ചാത്തലത്തിൽ അതിൽ വീണ്ടും പൊതിയുന്നു (അവയുടെ ഉള്ളടക്കം വീണ്ടും എൻക്രിപ്റ്റ് ചെയ്യുന്നില്ല); അത് പൂർത്തിയാകുന്നത് വരെ പഴയ കീ പ്രവർത്തിക്കും. ആദ്യം നിങ്ങളുടെ വീണ്ടെടുക്കൽ പാസ്‌ഫ്രേസ് പരിശോധിക്കും.';

  @override
  String get rotateKeysDone =>
      'കീകൾ മാറ്റി. ഫയലുകൾ പശ്ചാത്തലത്തിൽ വീണ്ടും പൊതിയുന്നു.';

  @override
  String get rotateKeysRotating => 'മാറ്റുന്നു…';

  @override
  String get rotateKeysRotate => 'കീകൾ മാറ്റുക';
}
