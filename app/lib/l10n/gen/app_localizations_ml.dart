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
      'ഈ ഫോണിലെ വോൾട്ട് dokki-യുടെ ഡെവലപ്‌മെന്റ് പതിപ്പാണ് സൃഷ്ടിച്ചത്, അത് സുരക്ഷിത ഹാർഡ്‌വെയർ ഉപയോഗിക്കുന്നില്ല. പുറത്തിറക്കിയ ആപ്പ് അത് തുറക്കില്ല. പുതുതായി തുടങ്ങാൻ Android ക്രമീകരണങ്ങളിൽ dokki-യുടെ സ്റ്റോറേജ് മായ്ക്കുക, അല്ലെങ്കിൽ നിങ്ങളുടെ Google Drive ബാക്കപ്പിൽ നിന്ന് പുനഃസ്ഥാപിക്കുക.';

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
  String get onboardingLookingForBackup =>
      'Google Drive-ൽ ബാക്കപ്പ് തിരയുന്നു…';

  @override
  String get onboardingRestoreMyVault => 'എന്റെ ഫയലുകൾ തിരികെ കൊണ്ടുവരിക';

  @override
  String get onboardingContinueWithGoogle => 'Google ഉപയോഗിച്ച് തുടരുക';

  @override
  String get onboardingGoogleNote =>
      'എല്ലാം എൻക്രിപ്റ്റ് ചെയ്ത് നിങ്ങളുടെ സ്വന്തം Google Drive-ലേക്ക് ബാക്കപ്പ് ചെയ്യുന്നു. അതേ അക്കൗണ്ട് ഏത് ഫോണിലും എല്ലാം തിരികെ കൊണ്ടുവരും, അതിനാൽ ആ അക്കൗണ്ട് സുരക്ഷിതമായി സൂക്ഷിക്കുക.';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return 'നിങ്ങളുടെ ഫയലുകളുടെ ബാക്കപ്പ് $account-ൽ ഉണ്ട്, $date മുതൽ.';
  }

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
  String get restoringTitle => 'Drive-ൽ നിന്ന് പുനഃസ്ഥാപിക്കുന്നു…';

  @override
  String get restoringSubtitle =>
      'സൈൻ ഇൻ ചെയ്യുന്നു, സീൽ ചെയ്ത കീറിംഗ് കൊണ്ടുവരുന്നു, നിങ്ങളുടെ കീ തുറക്കുന്നു.';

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
      'നിങ്ങളുടെ വോൾട്ട് വീണ്ടും തുറക്കാൻ Google ഉപയോഗിച്ച് തുടരുക.';

  @override
  String get failureBiometricChangedTitle => 'ബയോമെട്രിക് മാറി';

  @override
  String get failureBiometricChangedDetail =>
      'ഈ ഫോണിന്റെ സുരക്ഷാ ക്രമീകരണങ്ങൾ മാറിയതിനാൽ dokki-യുടെ കീ നീക്കം ചെയ്തു. വീണ്ടും സജ്ജമാക്കാൻ Google ഉപയോഗിച്ച് തുടരുക.';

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
      'മറ്റൊരു ഫോണിലെ പഴയ dokki കീകൾ മാറ്റി. തുടരാൻ ക്രമീകരണങ്ങളിൽ ആ വോൾട്ടിന്റെ പിൻ നൽകുക.';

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
  String get failureNobodyInPictureTitle => 'ഈ ഫോട്ടോയിൽ ആരെയും കണ്ടെത്തിയില്ല';

  @override
  String get failureNobodyInPictureDetail =>
      'പശ്ചാത്തലത്തിന് വ്യക്തിയുടെ മുഖവും തോളുകളും കാണുന്ന ഫോട്ടോ വേണം.';

  @override
  String get failureSyncAuthRequiredTitle => 'വീണ്ടും സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get failureSyncAuthRequiredDetail =>
      'Google Drive ആക്‌സസിന്റെ കാലാവധി കഴിഞ്ഞു.';

  @override
  String get failureSwitchFilesTitle => 'ചില ഫയലുകൾ Drive-ൽ മാത്രമാണ്';

  @override
  String get failureSwitchFilesDetail =>
      'ഇപ്പോൾ ബാക്കപ്പ് ചെയ്യുക അമർത്തി അവ ഈ ഫോണിലേക്ക് ഡൗൺലോഡ് ആകാൻ അനുവദിക്കുക, തുടർന്ന് അക്കൗണ്ട് മാറ്റുക.';

  @override
  String get failureSwitchOtherVaultTitle =>
      'ആ അക്കൗണ്ടിൽ മറ്റൊരു വോൾട്ട് ഉണ്ട്';

  @override
  String get failureSwitchOtherVaultDetail =>
      'അത് ഇതിനകം മറ്റൊരു dokki വോൾട്ടിന്റെ ബാക്കപ്പ് സൂക്ഷിക്കുന്നു. രണ്ടും കൂടിക്കലരാതിരിക്കാൻ മറ്റൊരു അക്കൗണ്ട് തിരഞ്ഞെടുക്കുക.';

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
  String get failureWrongPassphraseTitle => 'തെറ്റായ പിൻ';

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
      'thumbprint': 'വിരലടയാളം',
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
          'പെരുവിരലിൽ മഷി പുരട്ടി വെള്ളക്കടലാസിൽ അമർത്തുക, തുടർന്ന് നല്ല വെളിച്ചത്തിൽ നേരെ മുകളിൽ നിന്ന് ഫോട്ടോ എടുക്കുക. എഡിറ്റ് → ഫിൽട്ടർ → ഷാർപ്പൻ അടയാളം വ്യക്തമാക്കും.',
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
      'ഫോട്ടോ, ഐഡി കാർഡ് അല്ലെങ്കിൽ രേഖ ചേർക്കാൻ + അമർത്തുക. എത്തുന്ന നിമിഷം തന്നെ എല്ലാം എൻക്രിപ്റ്റ് ചെയ്യപ്പെടുന്നു.';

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
  String get homeFilterAll => 'എല്ലാം';

  @override
  String get commonClear => 'മായ്ക്കുക';

  @override
  String get commonRetry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get sourceCamera => 'ക്യാമറ';

  @override
  String get sourceGallery => 'ഗാലറി';

  @override
  String get sourcePdf => 'PDF';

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
      'ഈ ഫോണിന്റെ സ്ക്രീൻ ലോക്ക് മാറിയതിനാൽ Android dokki-യുടെ കീ നീക്കം ചെയ്തു. നിങ്ങളുടെ ബാക്കപ്പ് ഉള്ള Google അക്കൗണ്ട് ഉപയോഗിച്ച് തുടരുക, എല്ലാം വീണ്ടും തുറക്കും.';

  @override
  String get unlockReasonUser =>
      'വിരലടയാളം, മുഖം അല്ലെങ്കിൽ സ്ക്രീൻ ലോക്ക് ഉപയോഗിച്ച് അൺലോക്ക് ചെയ്യുന്നത് വരെ രേഖകൾ സീൽ ചെയ്തിരിക്കും.';

  @override
  String get unlockReasonPlatform => 'ഫോൺ ലോക്ക് ആയപ്പോൾ ലോക്ക് ചെയ്തു.';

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
  String get detailRemove => 'നീക്കം ചെയ്യുക';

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
  String get detailSectionDetails => 'വിശദാംശങ്ങൾ';

  @override
  String get detailSectionPages => 'പേജുകൾ';

  @override
  String get detailSectionRecentExports => 'സമീപകാല എക്‌സ്‌പോർട്ടുകൾ';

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
  String get editToolFilter => 'ഫിൽട്ടർ';

  @override
  String get editToolBackdrop => 'പശ്ചാത്തലം';

  @override
  String adjustTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'brightness': 'തെളിച്ചം',
      'contrast': 'കോൺട്രാസ്റ്റ്',
      'exposure': 'എക്സ്പോഷർ',
      'highlights': 'ഹൈലൈറ്റുകൾ',
      'shadows': 'നിഴലുകൾ',
      'color': 'നിറം',
      'warmth': 'ഊഷ്മളത',
      'sharpness': 'മൂർച്ച',
      'other': 'ക്രമീകരിക്കുക',
    });
    return '$_temp0';
  }

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'original': 'ഒറിജിനൽ',
      'magicColor': 'മാജിക് കളർ',
      'magicCard': 'മാജിക് കളർ',
      'noShadow': 'നിഴലില്ലാതെ',
      'lighten': 'തെളിച്ചം കൂട്ടുക',
      'grayscale': 'ഗ്രേസ്‌കെയിൽ',
      'blackAndWhite': 'കറുപ്പും വെളുപ്പും',
      'boldPrint': 'കടും പ്രിന്റ്',
      'inkSaver': 'കുറഞ്ഞ മഷി',
      'cleanInk': 'തെളിഞ്ഞ മഷി',
      'blackInk': 'കറുത്ത മഷി',
      'blueInk': 'നീല മഷി',
      'sharpen': 'ഷാർപ്പൻ',
      'auto': 'ഓട്ടോ',
      'bright': 'തെളിച്ചം',
      'vivid': 'കടും നിറം',
      'crisp': 'വ്യക്തം',
      'warm': 'ഊഷ്മളം',
      'cool': 'തണുപ്പ്',
      'monochrome': 'കറുപ്പും വെളുപ്പും',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String editUseOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'എല്ലാ $count പേജിലും ചേർക്കുക',
    );
    return '$_temp0';
  }

  @override
  String get editUseOnBothSides => 'രണ്ട് വശങ്ങളിലും ചേർക്കുക';

  @override
  String editOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'എല്ലാ $count പേജിലും ഉണ്ട്',
    );
    return '$_temp0';
  }

  @override
  String get editOnBothSides => 'രണ്ട് വശങ്ങളിലും ഉണ്ട്';

  @override
  String get editBefore => 'മുമ്പ്';

  @override
  String get editBeforeHint =>
      'ചിത്രം മുമ്പ് എങ്ങനെയായിരുന്നു എന്ന് കാണാൻ അമർത്തിപ്പിടിക്കുക';

  @override
  String get editBackdropSubtitle =>
      'വ്യക്തിയെ കണ്ടെത്തി, അവരുടെ പിന്നിലുള്ളതെല്ലാം നീക്കി, ആ സ്ഥലത്ത് നിങ്ങൾ തിരഞ്ഞെടുത്ത നിറം നിറയ്ക്കുന്നു. ഇത് ഫോണിൽ തന്നെ പ്രവർത്തിക്കുന്നു; ഫോട്ടോ എവിടേക്കും അപ്‌ലോഡ് ചെയ്യില്ല.';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'ഇളം നീല',
      'white': 'വെള്ള',
      'offWhite': 'മങ്ങിയ വെള്ള',
      'grey': 'ചാരനിറം',
      'red': 'ചുവപ്പ്',
      'own': 'സ്വന്തം നിറം',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get backdropTouchUp => 'തിരുത്തുക';

  @override
  String get backdropRemove => 'നീക്കുക';

  @override
  String get backdropWorking => 'വ്യക്തിയെ കണ്ടെത്തുന്നു…';

  @override
  String get brushErase => 'മായ്ക്കുക';

  @override
  String get brushRestore => 'തിരികെയെടുക്കുക';

  @override
  String get brushSize => 'ബ്രഷിന്റെ വലുപ്പം';

  @override
  String get brushWhole => 'മുഴുവൻ ചിത്രം കാണിക്കുക';

  @override
  String get brushEraseHint =>
      'നീക്കേണ്ട ഭാഗത്ത് വിരലോടിക്കുക. രണ്ട് വിരൽ കൊണ്ട് സൂം ചെയ്യാം.';

  @override
  String get brushRestoreHint =>
      'നഷ്ടപ്പെട്ട ഭാഗത്ത് വിരലോടിക്കുക: അത് മങ്ങിയതായി കാണാം. രണ്ട് വിരൽ കൊണ്ട് സൂം ചെയ്യാം.';

  @override
  String get eraserAll => 'എല്ലാം';

  @override
  String get eraserAllHint =>
      'നീക്കേണ്ട ഭാഗത്ത് വിരലോടിക്കുക: അവിടെ വൃത്തിയുള്ള കടലാസ് വരും. രണ്ട് വിരൽ കൊണ്ട് സൂം ചെയ്യാം.';

  @override
  String get eraserStains => 'കറ മാത്രം';

  @override
  String get eraserStainsHint =>
      'കറയിൽ വിരലോടിക്കുക: എഴുത്ത് അതേപടി നിൽക്കും, ബാക്കി വൃത്തിയാകും. രണ്ട് വിരൽ കൊണ്ട് സൂം ചെയ്യാം.';

  @override
  String get editChipRotated => 'തിരിച്ചു';

  @override
  String get editChipCropped => 'ക്രോപ്പ് ചെയ്തു';

  @override
  String get editChipStraightened => 'നേരെയാക്കി';

  @override
  String editChipBackdrop(String color) {
    return 'പശ്ചാത്തലം: $color';
  }

  @override
  String get editChipTouchedUp => 'കട്ടൗട്ട് ശരിയാക്കി';

  @override
  String get editSaving => 'സേവ് ചെയ്യുന്നു…';

  @override
  String editSavingOf(int done, int total) {
    return '$total-ൽ $done സേവ് ചെയ്യുന്നു…';
  }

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
      'impression': 'അടയാളം 30 × 30',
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
      'adjust': 'ക്രമീകരണങ്ങൾ',
      'erase': 'മായ്ക്കൽ',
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
  String downloadsSavedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ഫയലുകൾ ഡൗൺലോഡുകളിലേക്ക് സേവ് ചെയ്തു',
    );
    return '$_temp0';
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
  String get exportImagesTitle => 'വെവ്വേറെ ചിത്രങ്ങൾ';

  @override
  String get exportImagesHintSides =>
      'മുൻഭാഗവും പിൻഭാഗവും രണ്ട് JPG ഫയലുകളായി, കംപ്രസ് ചെയ്ത്, യഥാർത്ഥ വലുപ്പത്തിൽ.';

  @override
  String exportImagesHintPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count പേജുകൾ $count JPG ഫയലുകളായി, കംപ്രസ് ചെയ്ത്, യഥാർത്ഥ വലുപ്പത്തിൽ.',
    );
    return '$_temp0';
  }

  @override
  String exportImagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ചിത്രങ്ങൾ',
      one: '1 ചിത്രം',
    );
    return '$_temp0';
  }

  @override
  String exportImageOf(int index, int total) {
    return 'ചിത്രം $index / $total';
  }

  @override
  String get exportKeepTitle => 'ഫയൽ 7 ദിവസം സൂക്ഷിക്കുക';

  @override
  String get exportKeepSubtitle =>
      'വീണ്ടും എക്‌സ്‌പോർട്ട് ചെയ്യാതെ ചരിത്രത്തിൽ നിന്ന് വീണ്ടും പങ്കിടുക. ഇത് വോൾട്ടിൽ എൻക്രിപ്റ്റ് ചെയ്ത നിലയിൽ നിൽക്കും.';

  @override
  String get exportPagesNone => 'കുറഞ്ഞത് ഒരു പേജെങ്കിലും തിരഞ്ഞെടുക്കുക.';

  @override
  String exportPagesOne(int total) {
    return '$total-ൽ 1 പേജ് · JPG അല്ലെങ്കിൽ PDF';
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
      'കീകൾ ഫോണിന്റെ സുരക്ഷിത ഹാർഡ്‌വെയറിലല്ല, സോഫ്റ്റ്‌വെയറിലാണ് സൂക്ഷിക്കുന്നത്. ഈ ബിൽഡ് പരീക്ഷണത്തിനാണ്, യഥാർത്ഥ രേഖകൾക്കല്ല.';

  @override
  String get settingsHardwareKeysTitle => 'ഹാർഡ്‌വെയർ സുരക്ഷാ കീകൾ';

  @override
  String get settingsHardwareKeysBody =>
      'ഈ ഫോണിൽ നിങ്ങളുടെ ഫയലുകളുടെ കീ അതിന്റെ സുരക്ഷിത ഹാർഡ്‌വെയറിലാണ്; നിങ്ങളുടെ വിരലടയാളം, മുഖം അല്ലെങ്കിൽ സ്ക്രീൻ ലോക്ക് കൊണ്ട് മാത്രമേ അത് തുറക്കൂ.';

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
  String get settingsStorage => 'സ്റ്റോറേജ്';

  @override
  String get settingsAbout => 'വിവരം';

  @override
  String settingsDevice(String id) {
    return 'ഉപകരണം $id';
  }

  @override
  String get settingsPrivacyNote =>
      'dokki ഒരു സെർവറും പ്രവർത്തിപ്പിക്കുന്നില്ല: ഞങ്ങൾക്ക് ഒന്നും ലഭിക്കുന്നില്ല. നിങ്ങൾ പങ്കിടുമ്പോഴോ സേവ് ചെയ്യുമ്പോഴോ മാത്രമേ ഫയലുകൾ ഈ ഫോൺ വിട്ടുപോകൂ, അല്ലെങ്കിൽ എൻക്രിപ്റ്റ് ചെയ്ത് നിങ്ങളുടെ സ്വന്തം Google Drive-ലേക്ക്.';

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
  String get syncConnect => 'Google Drive-ലേക്ക് ബാക്കപ്പ് ചെയ്യുക';

  @override
  String get syncConnectBody =>
      'എല്ലാത്തിന്റെയും എൻക്രിപ്റ്റ് ചെയ്ത പകർപ്പുകൾ നിങ്ങളുടെ സ്വന്തം Drive-ലേക്ക് പോകും. അതേ Google അക്കൗണ്ട് ഏത് ഫോണിലും എല്ലാം തിരികെ കൊണ്ടുവരും.';

  @override
  String get syncConnected => 'Google Drive ബന്ധിപ്പിച്ചു';

  @override
  String get syncSwitchAccount => 'മാറ്റുക';

  @override
  String get syncSwitchTitle => 'മറ്റൊരു അക്കൗണ്ടിലേക്ക് ബാക്കപ്പ് ചെയ്യണോ?';

  @override
  String syncSwitchBody(String email) {
    return 'ബാക്കപ്പ് ചെയ്യേണ്ട Google അക്കൗണ്ട് തിരഞ്ഞെടുക്കുക. മുഴുവൻ വോൾട്ടും അവിടേക്ക് തുടക്കം മുതൽ അപ്‌ലോഡ് ചെയ്യും; $email-ലെ ബാക്കപ്പ് അതേപടി നിലനിൽക്കും.';
  }

  @override
  String get syncSwitchBodyUnknown =>
      'ബാക്കപ്പ് ചെയ്യേണ്ട Google അക്കൗണ്ട് തിരഞ്ഞെടുക്കുക. മുഴുവൻ വോൾട്ടും അവിടേക്ക് തുടക്കം മുതൽ അപ്‌ലോഡ് ചെയ്യും; പഴയ ബാക്കപ്പ് അതേപടി നിലനിൽക്കും.';

  @override
  String get syncSwitchChoose => 'അക്കൗണ്ട് തിരഞ്ഞെടുക്കുക';

  @override
  String syncSwitchedTo(String email) {
    return 'ഇപ്പോൾ $email-ലേക്ക് ബാക്കപ്പ് ചെയ്യുന്നു';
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
  String get syncKeysRotatedTitle => 'മറ്റൊരു ഉപകരണത്തിൽ കീകൾ മാറ്റി';

  @override
  String get syncKeysRotatedBody =>
      'മറ്റൊരു ഫോണിലെ പഴയ dokki ഇവ മാറ്റി. ആ വോൾട്ടിന്റെ പിൻ നൽകുക; അതുവരെ ബാക്കപ്പ് കാത്തിരിക്കും.';

  @override
  String get syncNow => 'ഇപ്പോൾ ബാക്കപ്പ് ചെയ്യുക';

  @override
  String get syncDisconnect => 'വിച്ഛേദിക്കുക';

  @override
  String get syncDisconnectBody =>
      'സീൽ ചെയ്ത ഡാറ്റ Drive-ൽ നിൽക്കും; ഈ ഉപകരണം സിങ്ക് ചെയ്യുന്നത് നിർത്തും.';

  @override
  String get mergeKeysTitle => 'എൻക്രിപ്ഷൻ കീകൾ അപ്‌ഡേറ്റ് ചെയ്യുക';

  @override
  String get mergeKeysBody =>
      'മറ്റൊരു ഫോൺ പഴയ dokki ഉപയോഗിച്ച് വോൾട്ടിന്റെ കീകൾ മാറ്റി. ആ വോൾട്ടിന്റെ പിൻ പുതിയ കീകൾ തുറക്കുന്നു; നിങ്ങളുടെ ഫോണിന്റെ ലോക്ക് അവയെ ഈ ഫോണിൽ സീൽ ചെയ്യുന്നു.';

  @override
  String get mergeKeysUpToDate => 'കീകൾ ഇതിനകം കാലികമായിരുന്നു.';

  @override
  String get mergeKeysUpdated =>
      'കീകൾ അപ്‌ഡേറ്റ് ചെയ്തു. സിങ്ക് പുനരാരംഭിക്കുന്നു.';

  @override
  String get mergeKeysUpdate => 'കീകൾ അപ്‌ഡേറ്റ് ചെയ്യുക';

  @override
  String get mergeKeysNotNow => 'ഇപ്പോൾ വേണ്ട';

  @override
  String get rotateKeysBody =>
      'ഒരു പുതിയ മാസ്റ്റർ കീ ഉണ്ടാക്കുന്നു, വോൾട്ട് ഉടൻ അതിലേക്ക് മാറുന്നു. തുടർന്ന് നിങ്ങളുടെ ഫയലുകൾ പശ്ചാത്തലത്തിൽ അതിൽ വീണ്ടും പൊതിയുന്നു (അവയുടെ ഉള്ളടക്കം വീണ്ടും എൻക്രിപ്റ്റ് ചെയ്യുന്നില്ല); അത് പൂർത്തിയാകുന്നത് വരെ പഴയ കീ പ്രവർത്തിക്കും. ആദ്യം നിങ്ങളുടെ ഫോൺ അതിന്റെ ലോക്ക് തുറക്കാൻ ആവശ്യപ്പെടും.';

  @override
  String get rotateKeysDone =>
      'കീകൾ മാറ്റി. ഫയലുകൾ പശ്ചാത്തലത്തിൽ വീണ്ടും പൊതിയുന്നു.';

  @override
  String get rotateKeysRotating => 'മാറ്റുന്നു…';

  @override
  String get rotateKeysRotate => 'കീകൾ മാറ്റുക';

  @override
  String scanTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ഫോട്ടോ എടുക്കുക',
      'id': 'ഐഡി കാർഡ് സ്കാൻ ചെയ്യുക',
      'signature': 'ഒപ്പ് സ്കാൻ ചെയ്യുക',
      'thumbprint': 'വിരലടയാളം സ്കാൻ ചെയ്യുക',
      'document': 'രേഖ സ്കാൻ ചെയ്യുക',
      'other': 'സ്കാൻ ചെയ്യുക',
    });
    return '$_temp0';
  }

  @override
  String get scanFindPage => 'ക്യാമറ പേജിലേക്ക് പിടിക്കുക';

  @override
  String scanHoldSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'കാർഡ് കണ്ടെത്തി. അനങ്ങാതെ പിടിച്ച് ഷട്ടർ അമർത്തുക.',
      'other': 'പേജ് കണ്ടെത്തി. അനങ്ങാതെ പിടിച്ച് ഷട്ടർ അമർത്തുക.',
    });
    return '$_temp0';
  }

  @override
  String scanHintFor(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'മുഖം ഫ്രെയിമിനുള്ളിലാക്കി ഷട്ടർ അമർത്തുക.',
      'id': 'കാർഡ് ഫ്രെയിമിനുള്ളിലാക്കുക.',
      'signature': 'ഒപ്പ് വീതിയുള്ള ഫ്രെയിമിനുള്ളിലാക്കുക.',
      'thumbprint': 'വിരലടയാളം വീതിയുള്ള ഫ്രെയിമിനുള്ളിലാക്കുക.',
      'document': 'ക്യാമറ പേജിലേക്ക് പിടിക്കുക',
      'other': 'തയ്യാറാകുമ്പോൾ ഷട്ടർ അമർത്തുക.',
    });
    return '$_temp0';
  }

  @override
  String get scanElse => 'മറ്റെന്തെങ്കിലുമാണോ? മുകളിൽ തിരഞ്ഞെടുക്കുക.';

  @override
  String get scanFrontFirst => 'ആദ്യം മുൻഭാഗം, പിന്നെ പിൻഭാഗം.';

  @override
  String get scanBackTitle => 'ഇനി പിൻഭാഗം';

  @override
  String get scanBackHint => 'കാർഡ് മറിച്ച് ഫ്രെയിമിനുള്ളിലാക്കുക.';

  @override
  String get scanFrontOnly => 'മുൻഭാഗം മതി';

  @override
  String get scanSeveral => 'പല പേജ്';

  @override
  String scanNextPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count പേജ് ആയി. ഇനി അടുത്ത പേജ് കാണിക്കുക.',
      one: '1 പേജ് ആയി. ഇനി അടുത്ത പേജ് കാണിക്കുക.',
    );
    return '$_temp0';
  }

  @override
  String get scanShutter => 'ഫോട്ടോ എടുക്കുക';

  @override
  String get scanTorch => 'ഫ്ലാഷ്';

  @override
  String get scanFailed => 'ഫോട്ടോ എടുക്കാനായില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get scanNoPermissionTitle => 'dokki-ക്ക് ക്യാമറ വേണം';

  @override
  String get scanNoPermissionBody =>
      'ഇവിടെ സ്കാൻ ചെയ്യാൻ ക്യാമറ അനുമതി നൽകുക. ചിത്രങ്ങൾ നേരെ നിങ്ങളുടെ വോൾട്ടിലേക്കാണ് പോകുന്നത്, ഫോണിന്റെ ഗാലറിയിലേക്ക് ഒരിക്കലുമല്ല. ഗാലറിയിൽ നിന്നും ചിത്രം തിരഞ്ഞെടുക്കാം.';

  @override
  String get scanNoCameraTitle => 'ക്യാമറ ലഭ്യമല്ല';

  @override
  String get scanNoCameraBody =>
      'ഈ ഫോണിന്റെ ക്യാമറ തുറക്കാനായില്ല. പകരം ഗാലറിയിൽ നിന്ന് ചിത്രം തിരഞ്ഞെടുക്കുക.';

  @override
  String editorNewTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'പുതിയ ഫോട്ടോ',
      'id': 'പുതിയ ഐഡി കാർഡ്',
      'signature': 'പുതിയ ഒപ്പ്',
      'thumbprint': 'പുതിയ വിരലടയാളം',
      'document': 'പുതിയ രേഖ',
      'other': 'പുതിയ ഇനം',
    });
    return '$_temp0';
  }

  @override
  String editorPreparing(int done, int total) {
    return '$total-ൽ $done തയ്യാറാക്കുന്നു…';
  }

  @override
  String get editorAddingPage => 'പേജ് ചേർക്കുന്നു…';

  @override
  String get editorTracing => 'പേജിന്റെ അരികുകൾ കണ്ടെത്തുന്നു…';

  @override
  String get editorHintNew => 'സേവ് അമർത്തുന്നത് വരെ ഒന്നും സേവ് ആകില്ല.';

  @override
  String get editorAddFront => 'മുൻഭാഗം ചേർക്കുക';

  @override
  String get editorAddBack => 'പിൻഭാഗം ചേർക്കുക';

  @override
  String get editorAddBefore => 'മുമ്പിൽ ഒരു പേജ് ചേർക്കുക';

  @override
  String get editorAddAfter => 'ശേഷം ഒരു പേജ് ചേർക്കുക';

  @override
  String get editorRemovePage => 'നീക്കം ചെയ്യുക';

  @override
  String get editorSaved =>
      'സേവ് ചെയ്തു. മുമ്പത്തെ പതിപ്പുകൾ ചരിത്രത്തിൽ സൂക്ഷിച്ചിരിക്കുന്നു.';

  @override
  String get editorSavedNew => 'നിങ്ങളുടെ വോൾട്ടിൽ സേവ് ചെയ്തു.';

  @override
  String editorSavedPartly(int count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'സേവ് ചെയ്തു, $count ചിത്രങ്ങൾ ഒഴികെ ($reason).',
      one: 'സേവ് ചെയ്തു, ഒരു ചിത്രം ഒഴികെ ($reason).',
    );
    return '$_temp0';
  }

  @override
  String get editorDiscardNewTitle => 'സേവ് ചെയ്യാതെ പുറത്തുകടക്കണോ?';

  @override
  String get editorDiscardNewBody =>
      'ഇതുവരെ ഒന്നും സേവ് ചെയ്തിട്ടില്ല. ചിത്രങ്ങൾ ഇല്ലാതാക്കും.';

  @override
  String get peopleTitle => 'ആളുകൾ';

  @override
  String peopleItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ഇനങ്ങൾ',
      one: '1 ഇനം',
      zero: 'ഇതുവരെ ഒന്നുമില്ല',
    );
    return '$_temp0';
  }

  @override
  String get peopleAdd => 'ആളെ ചേർക്കുക';

  @override
  String get personNewTitle => 'പുതിയ ആൾ';

  @override
  String get personEditTitle => 'ആളുടെ വിവരങ്ങൾ എഡിറ്റ് ചെയ്യുക';

  @override
  String get personPhotoHint => 'ഫോട്ടോ ഉണ്ടെങ്കിൽ ഒറ്റനോട്ടത്തിൽ തിരിച്ചറിയാം';

  @override
  String get personName => 'പേര്';

  @override
  String get personRelation => 'ബന്ധം (ഓപ്ഷണൽ)';

  @override
  String personRelationName(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {
      'self': 'ഞാൻ',
      'spouse': 'ജീവിതപങ്കാളി',
      'mother': 'അമ്മ',
      'father': 'അച്ഛൻ',
      'son': 'മകൻ',
      'daughter': 'മകൾ',
      'brother': 'സഹോദരൻ',
      'sister': 'സഹോദരി',
      'other': 'മറ്റുള്ളവ',
    });
    return '$_temp0';
  }

  @override
  String get personBirthDateAdd => 'ജനനത്തീയതി ചേർക്കുക';

  @override
  String get personBirthDate => 'ജനനത്തീയതി';

  @override
  String get personCreate => 'ആളെ ചേർക്കുക';

  @override
  String get personRemovePhoto => 'ഫോട്ടോ നീക്കം ചെയ്യുക';

  @override
  String folderBorn(String date) {
    return 'ജനനം $date';
  }

  @override
  String get folderEdit => 'ആളുടെ വിവരങ്ങൾ എഡിറ്റ് ചെയ്യുക';

  @override
  String get folderDelete => 'ആളെ ഇല്ലാതാക്കുക';

  @override
  String folderDeleted(String name) {
    return '$name-നെ നീക്കം ചെയ്തു. അവരുടെ ഇനങ്ങൾ നിങ്ങളുടെ വോൾട്ടിൽ തന്നെയുണ്ട്.';
  }

  @override
  String folderEmptyTitle(String name) {
    return '$name-നായി ഇതുവരെ ഒന്നുമില്ല';
  }

  @override
  String get folderEmptyMessage =>
      'അവരുടെ ഐഡി കാർഡുകളും രേഖകളും ഫോട്ടോകളും ഇവിടെ ചേർക്കുക. ഈ ഫോൾഡറിൽ നിന്ന് ചേർക്കുന്നതെല്ലാം ഇതിൽ തന്നെ ഉണ്ടാകും.';

  @override
  String get folderGoneTitle => 'ഈ ആളെ നീക്കം ചെയ്തു';

  @override
  String get folderGoneMessage =>
      'അവരുടെ ഫോൾഡർ ഇല്ലാതാക്കി, ഒരുപക്ഷേ മറ്റൊരു ഉപകരണത്തിൽ. അവരുടെ ഇനങ്ങൾ നിങ്ങളുടെ വോൾട്ടിൽ തന്നെയുണ്ട്.';

  @override
  String get moveTitle => 'ഫോൾഡറിലേക്ക് മാറ്റുക';

  @override
  String get moveBody => 'ഇത് ആരുടെ ഫോൾഡറിൽ വേണമെന്ന് തിരഞ്ഞെടുക്കുക.';

  @override
  String moveDone(String name) {
    return '$name-ന്റെ ഫോൾഡറിലേക്ക് മാറ്റി.';
  }

  @override
  String get moveTakenOut => 'ഫോൾഡറിൽ നിന്ന് പുറത്തെടുത്തു.';

  @override
  String get moveOut => 'ഫോൾഡറിൽ നിന്ന് പുറത്തെടുക്കുക';

  @override
  String get detailMoveToFolder => 'ഫോൾഡറിലേക്ക് മാറ്റുക';

  @override
  String get restorePinTitle => 'നിങ്ങളുടെ വോൾട്ട് പിൻ നൽകുക';

  @override
  String get restorePinBody =>
      'ഈ വോൾട്ട് സൃഷ്ടിച്ചപ്പോൾ നിങ്ങൾ തിരഞ്ഞെടുത്ത ആറക്ക പിൻ.';

  @override
  String get restoreWrongPin =>
      'ഇതുകൊണ്ട് ഈ വോൾട്ട് തുറന്നില്ല. പിൻ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get pinUseWords => 'പകരം എന്റെ പക്കൽ വീണ്ടെടുക്കൽ വാക്കുകളുണ്ട്';

  @override
  String get pinUsePin => 'പകരം എന്റെ വോൾട്ട് പിൻ ഉപയോഗിക്കുക';

  @override
  String get pinDelete => 'മായ്ക്കുക';

  @override
  String get scanAutoCapture => 'ഓട്ടോ ക്യാപ്‌ചർ';

  @override
  String get scanCapturingSoon => 'അനക്കരുത്, ഫോട്ടോ എടുക്കുന്നു…';

  @override
  String scanKeepSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'കാർഡ് കണ്ടെത്തി. ഫോൺ അനങ്ങാതെ പിടിക്കുക.',
      'other': 'പേജ് കണ്ടെത്തി. ഫോൺ അനങ്ങാതെ പിടിക്കുക.',
    });
    return '$_temp0';
  }

  @override
  String homeGreeting(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'സുപ്രഭാതം',
      'afternoon': 'ശുഭ ഉച്ച',
      'evening': 'ശുഭ സായാഹ്നം',
      'other': 'നമസ്കാരം',
    });
    return '$_temp0';
  }

  @override
  String homeStatusPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count പേർ',
      one: '1 വ്യക്തി',
    );
    return '$_temp0';
  }

  @override
  String get homeBackupOff => 'ബാക്കപ്പ് ഓഫ്';

  @override
  String homeBackedUp(String when) {
    return '$when ബാക്കപ്പ് ചെയ്തു';
  }

  @override
  String get searchItems => 'ഇനങ്ങൾ';

  @override
  String get failureSafeNothingChanged =>
      'നിങ്ങളുടെ വോൾട്ടിൽ ഒന്നും മാറിയിട്ടില്ല.';

  @override
  String get failureSafeOriginal => 'നിങ്ങളുടെ ഒറിജിനൽ ഫയൽ അതേപടി ഉണ്ട്.';

  @override
  String get failureSafeOnPhone => 'ഈ ഫോണിൽ എല്ലാം ഇപ്പോഴും സുരക്ഷിതമാണ്.';

  @override
  String get failureSafeEncrypted =>
      'നിങ്ങളുടെ രേഖകൾ ഇപ്പോഴും എൻക്രിപ്റ്റ് ചെയ്തതും സുരക്ഷിതവുമാണ്.';

  @override
  String get commonUndo => 'പഴയപടിയാക്കുക';

  @override
  String get commonBackToVault => 'നിങ്ങളുടെ വോൾട്ടിലേക്ക് മടങ്ങുക';

  @override
  String get undoPageRemoved => 'പേജ് നീക്കം ചെയ്തു';

  @override
  String undoEntryDeleted(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ഫോട്ടോ ഇല്ലാതാക്കി',
      'id': 'ഐഡി കാർഡ് ഇല്ലാതാക്കി',
      'signature': 'ഒപ്പ് ഇല്ലാതാക്കി',
      'thumbprint': 'വിരലടയാളം ഇല്ലാതാക്കി',
      'document': 'രേഖ ഇല്ലാതാക്കി',
      'other': 'ഇനം ഇല്ലാതാക്കി',
    });
    return '$_temp0';
  }

  @override
  String get exportShareInstead => 'പകരം പങ്കിടുക';

  @override
  String get savedNextAddPerson => 'ഒരാളിലേക്ക് ചേർക്കുക';

  @override
  String get savedNextKit => 'ഫോം കിറ്റിൽ വയ്ക്കുക';

  @override
  String get editorNoEdges =>
      'പേജിന്റെ അരികുകൾ കണ്ടെത്താനായില്ല. കോണുകൾ ക്രമീകരിക്കാൻ ക്രോപ്പ് ടാപ്പ് ചെയ്യുക.';

  @override
  String backupRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count മാറ്റങ്ങൾ ബാക്കപ്പ് ചെയ്യുന്നു…',
      one: '1 മാറ്റം ബാക്കപ്പ് ചെയ്യുന്നു…',
      zero: 'ബാക്കപ്പ് ചെയ്യുന്നു…',
    );
    return '$_temp0';
  }

  @override
  String get backupNeedsSignIn =>
      'ബാക്കപ്പ് നിർത്തിവച്ചു: Google-ൽ വീണ്ടും സൈൻ ഇൻ ചെയ്യുക';

  @override
  String backupOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ഓഫ്‌ലൈൻ. ഓൺലൈനിൽ തിരിച്ചെത്തുമ്പോൾ $count മാറ്റങ്ങൾ ബാക്കപ്പ് ആകും.',
      one: 'ഓഫ്‌ലൈൻ. ഓൺലൈനിൽ തിരിച്ചെത്തുമ്പോൾ 1 മാറ്റം ബാക്കപ്പ് ആകും.',
      zero: 'ഓഫ്‌ലൈൻ. ഓൺലൈനിൽ തിരിച്ചെത്തുമ്പോൾ ബാക്കപ്പ് തുടരും.',
    );
    return '$_temp0';
  }

  @override
  String get backupDriveFull =>
      'ബാക്കപ്പ് നിർത്തിവച്ചു: നിങ്ങളുടെ Google Drive നിറഞ്ഞു';

  @override
  String get backupKeysChanged =>
      'ബാക്കപ്പ് നിർത്തിവച്ചു: ഈ ഫോണിലെ കീകൾ അപ്‌ഡേറ്റ് ചെയ്യുക';

  @override
  String get backupFailed =>
      'അവസാന ബാക്കപ്പ് പൂർത്തിയായില്ല. അത് വീണ്ടും ശ്രമിക്കും.';

  @override
  String backupWaitingFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count മാറ്റങ്ങൾ ബാക്കപ്പ് ചെയ്യാൻ ബാക്കിയുണ്ട്',
      one: '1 മാറ്റം ബാക്കപ്പ് ചെയ്യാൻ ബാക്കിയുണ്ട്',
    );
    return '$_temp0';
  }

  @override
  String backupWaiting(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count മാറ്റങ്ങൾ ബാക്കി · അവസാന ബാക്കപ്പ് $when',
      one: '1 മാറ്റം ബാക്കി · അവസാന ബാക്കപ്പ് $when',
    );
    return '$_temp0';
  }

  @override
  String get backupNotYet => 'ഇതുവരെ ബാക്കപ്പ് ചെയ്തിട്ടില്ല';

  @override
  String get backupJustNow => 'ഇപ്പോൾ ബാക്കപ്പ് ചെയ്തു';

  @override
  String get exportSavesToDownloads =>
      'ഒന്നിൽ ടാപ്പ് ചെയ്യൂ, ഫയൽ നേരെ ഡൗൺലോഡുകളിലേക്ക് സേവ് ആകും.';

  @override
  String formSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'photoPassport': 'പാസ്‌പോർട്ട് വലുപ്പം, മിക്ക ഫോമുകളും',
      'photoBank': 'ബാങ്ക് പരീക്ഷകൾ',
      'photoPan': 'പാൻ കാർഡ്',
      'photoVisa': 'വിസ, 2 × 2 ഇഞ്ച്',
      'photoPostcard': 'പോസ്റ്റ്കാർഡ്, 4 × 6 ഇഞ്ച്',
      'signBox': 'മിക്ക ഫോമുകളും',
      'signBank': 'ബാങ്ക് പരീക്ഷകൾ',
      'signWide': 'SSC',
      'signPan': 'പാൻ കാർഡ്',
      'thumbBox': 'മിക്ക ഫോമുകളും',
      'thumbBank': 'ബാങ്ക് പരീക്ഷകൾ',
      'declaration': 'കൈകൊണ്ടെഴുതിയ സത്യവാങ്മൂലം',
      'custom': 'എന്റെ സ്വന്തം വലുപ്പം',
      'other': 'ഫോമിന്റെ വലുപ്പം',
    });
    return '$_temp0';
  }

  @override
  String get exportQuickOriginal => 'യഥാർത്ഥ വലുപ്പം';

  @override
  String get exportQuickOriginalHint => 'പൂർണ്ണ ഗുണനിലവാരത്തിൽ JPG';

  @override
  String get exportQuickPdf => 'A4 PDF';

  @override
  String get exportQuickPrintHint => 'യഥാർത്ഥ വലുപ്പത്തിൽ പ്രിന്റിന് തയ്യാർ';

  @override
  String get exportQuickIdPdfHint =>
      'മുൻവശവും പിൻവശവും ഒരു പേജിൽ, ഫോട്ടോകോപ്പി പോലെ';

  @override
  String exportQuickDocPdfHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'എല്ലാ $count പേജുകളും ഒരു ഫയലിൽ',
      one: 'ഒരു A4 പേജ്',
    );
    return '$_temp0';
  }

  @override
  String get exportMoreOptions => 'കൂടുതൽ ഓപ്ഷനുകൾ';

  @override
  String get exportFewerOptions => 'കുറച്ച് ഓപ്ഷനുകൾ';

  @override
  String get exportSavedTitle => 'ഡൗൺലോഡുകളിലേക്ക് സേവ് ചെയ്തു';

  @override
  String get exportSavingToDownloads => 'ഡൗൺലോഡുകളിലേക്ക് സേവ് ചെയ്യുന്നു…';

  @override
  String get exportSaveFailed => 'ഡൗൺലോഡുകളിലേക്ക് സേവ് ചെയ്യാനായില്ല';

  @override
  String get exportSaveAgain => 'വീണ്ടും സേവ് ചെയ്യൂ';

  @override
  String get exportInDownloadsUnencrypted =>
      'ഡൗൺലോഡുകളിലെ പകർപ്പ് എൻക്രിപ്റ്റ് ചെയ്തിട്ടില്ല';

  @override
  String get warnPaddedToMinimumSize =>
      'പിക്സൽ വലുപ്പം ആവശ്യപ്പെട്ടതുപോലെ തന്നെ. ഫോമിന്റെ കുറഞ്ഞ വലുപ്പം എത്താൻ കുറച്ച് ശൂന്യ ബൈറ്റുകൾ ചേർത്തു.';

  @override
  String get tabHome => 'ഹോം';

  @override
  String get tabPeople => 'ആളുകൾ';

  @override
  String get tabFiles => 'ഫയലുകൾ';

  @override
  String get searchHome => 'രേഖകളെയും ആളുകളെയും തിരയുക';

  @override
  String get searchFiles => 'ഫയലുകൾ തിരയുക';

  @override
  String get searchPeople => 'ആളുകളെ തിരയുക';

  @override
  String get searchSettings => 'ക്രമീകരണങ്ങൾ തിരയുക';

  @override
  String settingsWords(String setting) {
    String _temp0 = intl.Intl.selectLogic(setting, {
      'profile': 'പ്രൊഫൈൽ, ഞാൻ, എന്റെ പേര്, എന്റെ ഫോട്ടോ, അക്കൗണ്ട്',
      'kit': 'ഫോം കിറ്റ്, ഫോട്ടോ, ഒപ്പ്, തള്ളവിരൽ, മാർക്ക്‌ലിസ്റ്റ്, ഡൗൺലോഡ്',
      'backup':
          'ബാക്കപ്പ്, വീണ്ടെടുക്കൽ, ഗൂഗിൾ ഡ്രൈവ്, അക്കൗണ്ട്, സൈൻ ഇൻ, പുതിയ ഫോൺ',
      'phones': 'മറ്റ് ഫോൺ, പഴയ ഫോൺ, നഷ്ടപ്പെട്ട ഫോൺ, ഉപകരണം, നീക്കം ചെയ്യുക',
      'language': 'ഭാഷ, പരിഭാഷ',
      'sounds': 'ശബ്ദം, ഒച്ച, മ്യൂട്ട്, ഓഫ്',
      'share': 'പങ്കിടുക, ഷെയർ, സുഹൃത്തുക്കൾ, അയയ്ക്കുക, പ്ലേ സ്റ്റോർ, ലിങ്ക്',
      'lock':
          'ലോക്ക്, അൺലോക്ക്, പാസ്‌വേഡ്, പിൻ, വിരലടയാളം, ഫിംഗർപ്രിന്റ്, മുഖം',
      'keys': 'എൻക്രിപ്ഷൻ, കീ, സുരക്ഷ',
      'storage': 'സ്റ്റോറേജ്, സ്ഥലം, വലുപ്പം, മെമ്മറി, ഒഴിവ്',
      'other': 'വിവരം, സ്വകാര്യത, പതിപ്പ്, ഉപകരണം, സഹായം',
    });
    return '$_temp0';
  }

  @override
  String get settingsProfileAdd => 'നിങ്ങളുടെ പേരും ഫോട്ടോയും ചേർക്കുക';

  @override
  String get filesSortByName => 'പേര് അനുസരിച്ച് ക്രമീകരിക്കുക';

  @override
  String get filesSortNewest => 'പുതിയവ ആദ്യം';

  @override
  String addKindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'ഫോട്ടോ',
      'id': 'ഐഡി കാർഡ്',
      'document': 'രേഖ',
      'other': 'ഇനം',
    });
    return '$_temp0';
  }

  @override
  String get settingsLockRuleTitle => 'ഫോൺ ലോക്ക് ആകുമ്പോൾ ലോക്ക് ആകും';

  @override
  String get settingsLockRuleBody =>
      'ആപ്പ് മാറിയാലും dokki അടച്ചാലും ഇത് തുറന്നുതന്നെ ഇരിക്കും. നേരത്തേ ലോക്ക് ചെയ്യാൻ ഹോമിൽ ഇപ്പോൾ ലോക്ക് ചെയ്യുക ടാപ്പ് ചെയ്യുക.';

  @override
  String get onboardingHeadline => 'ഏത് ഫോമിനും തയ്യാർ,\nഒറ്റ ടാപ്പിൽ';

  @override
  String get onboardingPitch =>
      'നിങ്ങളുടെ ഫോട്ടോ, ഒപ്പ്, തള്ളവിരലടയാളം, ഐഡി കാർഡ്, മാർക്ക്‌ലിസ്റ്റ് എന്നിവ, ഓരോ ഫോമും ചോദിക്കുന്ന കൃത്യമായ വലുപ്പത്തിൽ.';

  @override
  String get onboardingWelcomeBack => 'വീണ്ടും സ്വാഗതം';

  @override
  String get onboardingSigningIn => 'സൈൻ ഇൻ ചെയ്യുന്നു…';

  @override
  String get onboardingPreparing => 'dokki തയ്യാറാകുന്നു…';

  @override
  String get onboardingRestoring => 'നിങ്ങളുടെ ഫയലുകൾ തിരികെ വരുന്നു…';

  @override
  String get onboardingOldBackupNote =>
      'ഈ ബാക്കപ്പ് പഴയ dokki ഉണ്ടാക്കിയതാണ്. അന്ന് നിങ്ങൾ തിരഞ്ഞെടുത്ത പിൻ ഇത് തുറക്കും.';

  @override
  String get onboardingOtherAccount =>
      'മറ്റൊരു Google അക്കൗണ്ട് തിരഞ്ഞെടുക്കുക';

  @override
  String get setupTitle => 'നിങ്ങളുടെ ഫോട്ടോയും രേഖകളും';

  @override
  String get setupBody =>
      'ഫോമുകൾ ചോദിക്കുന്നവ ചേർക്കുക. അടുത്ത തവണ ഒരു ടാപ്പ് മതി. ഏതും ഒഴിവാക്കി പിന്നീട് ചേർക്കാം.';

  @override
  String get setupSkip => 'ഇപ്പോൾ വേണ്ട';

  @override
  String get unlockNoBackup =>
      'ആ അക്കൗണ്ടിൽ dokki ബാക്കപ്പ് ഇല്ല. നിങ്ങളുടെ ബാക്കപ്പ് ഉള്ള Google അക്കൗണ്ട് തിരഞ്ഞെടുക്കുക.';

  @override
  String get settingsApp => 'ആപ്പ്';

  @override
  String get settingsSounds => 'ശബ്ദങ്ങൾ';

  @override
  String get settingsSoundsBody =>
      'ചെറുതും മൃദുവും. ഫോൺ സൈലന്റ് ആണെങ്കിൽ ഇവയും നിശ്ശബ്ദമായിരിക്കും.';

  @override
  String get settingsShareApp => 'dokki പങ്കിടുക';

  @override
  String get settingsShareAppBody => 'സുഹൃത്തിന് ആപ്പിന്റെ ലിങ്ക് അയയ്ക്കുക';

  @override
  String get syncRestoreNote =>
      'പുതിയ ഫോണിൽ എല്ലാം തിരികെ കിട്ടാൻ ഇതേ Google അക്കൗണ്ട് ഉപയോഗിച്ച് സൈൻ ഇൻ ചെയ്യുക. മറ്റൊന്നും വേണ്ട, അതിനാൽ ഈ അക്കൗണ്ട് സുരക്ഷിതമായി സൂക്ഷിക്കുക.';

  @override
  String get backupPhonesTitle => 'ഈ ബാക്കപ്പിലെ മറ്റ് ഫോണുകൾ';

  @override
  String backupPhonesNote(int days) {
    return 'നിങ്ങൾ ഇല്ലാതാക്കുന്ന ഫയലുകൾ $days ദിവസം കഴിഞ്ഞ് Google Drive-ൽ നിന്നും ഇല്ലാതാകും, പക്ഷേ ഇവിടെ കാണുന്ന എല്ലാ ഫോണിൽ നിന്നും അവ ഇല്ലാതായ ശേഷം മാത്രം. നിങ്ങൾ ഇനി ഉപയോഗിക്കാത്ത ഫോൺ നീക്കം ചെയ്യുക.';
  }

  @override
  String backupPhoneLast(String when) {
    return 'അവസാന മാറ്റം: $when';
  }

  @override
  String get backupPhoneRemoveTitle => 'ഈ ഫോൺ നീക്കം ചെയ്യണോ?';

  @override
  String get backupPhoneRemoveBody =>
      'നിങ്ങൾ ഇനി ഉപയോഗിക്കാത്ത ഫോൺ മാത്രം നീക്കം ചെയ്യുക. പിന്നെ നിങ്ങൾ ഇല്ലാതാക്കുന്ന ഫയലുകൾ അതിനായി കാത്തിരിക്കാതെ Google Drive-ൽ നിന്ന് ഇല്ലാതാകും. ആ ഫോണിൽ ഒന്നും ഇല്ലാതാകില്ല, അത് വീണ്ടും ബാക്കപ്പ് ചെയ്താൽ ഈ പട്ടികയിൽ തിരികെ വരും.';

  @override
  String get backupPhoneRemoved => 'ഫോൺ നീക്കം ചെയ്തു';

  @override
  String homeHello(String name) {
    return 'ഹലോ, $name';
  }

  @override
  String get homeQuestion => 'ഇന്ന് ഏത് ഫോമാണ് പൂരിപ്പിക്കുന്നത്?';

  @override
  String get homeMe => 'എന്റെ പേജ്';

  @override
  String get homeAddFamily => 'കുടുംബത്തിന്റെ രേഖകളും ഇവിടെ സൂക്ഷിക്കൂ';

  @override
  String get homeRecent => 'അടുത്തിടെ ചേർത്തവ';

  @override
  String get toolsTitle => 'ടൂളുകൾ';

  @override
  String toolName(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'ഒറ്റ PDF',
      'sign': 'സ്വയം സാക്ഷ്യം',
      'hide': 'വിവരം മറയ്ക്കുക',
      'named': 'ഫോട്ടോയിൽ പേര്',
      'other': 'ടൂൾ',
    });
    return '$_temp0';
  }

  @override
  String toolBody(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'പല രേഖകൾ ഒരു ഫയലിൽ',
      'sign': 'പകർപ്പിൽ നിങ്ങളുടെ ഒപ്പ്',
      'hide': 'പകർപ്പിലെ നമ്പർ മറയ്ക്കുക',
      'named': 'തീയതി സഹിതം, ഫോം ചോദിക്കും പോലെ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get copyOpen => 'പകർപ്പിൽ ഒപ്പോ അടയാളമോ ഇടുക';

  @override
  String get copyOpenBody =>
      'സ്വയം സാക്ഷ്യപ്പെടുത്തിയത്, “Only for KYC”, അല്ലെങ്കിൽ നമ്പർ മറച്ചത്';

  @override
  String get copyOpenPhoto => 'ഇതിൽ പേര്, തീയതി അല്ലെങ്കിൽ ഒപ്പ്';

  @override
  String get copyOpenPhotoBody => 'ചില പരീക്ഷകൾക്ക് ഇവ ഫോട്ടോയിൽ വേണം';

  @override
  String get copyPickPapers => 'ഏതെല്ലാം രേഖകൾ?';

  @override
  String get copyPickPaper => 'ഏത് രേഖ?';

  @override
  String get copyPickPhoto => 'ഏത് ഫോട്ടോ?';

  @override
  String get copyPickOrder => 'വേണ്ട ക്രമത്തിൽ ടാപ്പ് ചെയ്യുക.';

  @override
  String copyContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'തുടരുക ($count)',
      zero: 'തുടരുക',
    );
    return '$_temp0';
  }

  @override
  String get copyKept => 'ഇത് പകർപ്പ് മാത്രം: യഥാർത്ഥ രേഖ മാറില്ല';

  @override
  String get copyFileName => 'ഫയലിന്റെ പേര്';

  @override
  String get copySeveral => 'പല രേഖകൾ';

  @override
  String copyTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'sign': 'ഒപ്പ്',
      'purpose': 'ഇതിന് മാത്രം…',
      'hide': 'മറയ്ക്കുക',
      'add': 'രേഖ ചേർക്കുക',
      'named': 'പേര്, തീയതി',
      'under': 'ഒപ്പ്',
      'other': 'ടൂൾ',
    });
    return '$_temp0';
  }

  @override
  String copyPurpose(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {
      'kyc': 'KYC',
      'bank': 'ബാങ്ക് അക്കൗണ്ട്',
      'sim': 'സിം കാർഡ്',
      'exam': 'പരീക്ഷാ ഫോം',
      'job': 'ജോലി അപേക്ഷ',
      'loan': 'വായ്പ',
      'other': 'മറ്റുള്ളവ',
    });
    return '$_temp0';
  }

  @override
  String get copyPurposeOwn => 'സ്വന്തം വാക്കുകൾ…';

  @override
  String get copyPurposeTitle => 'ഈ പകർപ്പ് എന്തിനാണ്?';

  @override
  String get copyPurposeField => 'പകർപ്പിലുടനീളം എഴുതും';

  @override
  String get copyWhichSignature => 'പകർപ്പിൽ ഏതാണ് ഇടേണ്ടത്?';

  @override
  String get copyOtherSignature => 'മറ്റൊരു ഒപ്പ്';

  @override
  String get copyEditWords => 'വാക്കുകൾ മാറ്റുക';

  @override
  String get copyStampWords => 'ഒപ്പിന് താഴെ';

  @override
  String get copyNameField => 'മുഴുവൻ പേര്';

  @override
  String get copyNameTitle => 'പേര്, രേഖകളിൽ ഉള്ളതുപോലെ';

  @override
  String get copyNameAdd => 'പേര് ചേർക്കുക';

  @override
  String get copyNameChange => 'പേര് മാറ്റുക';

  @override
  String get copyDateChange => 'തീയതി മാറ്റുക';

  @override
  String get copyStampHere => 'ഈ പേജിൽ ഒപ്പിടുക';

  @override
  String get copyStamp => 'പേജിലെ ഒപ്പ്';

  @override
  String get copyStampHint => 'വലിച്ചു നീക്കുക';

  @override
  String get copyStampUp => 'മുകളിലേക്ക് നീക്കുക';

  @override
  String get copyStampDown => 'താഴേക്ക് നീക്കുക';

  @override
  String get copyStampOff => 'ഈ പേജിൽ നിന്ന് മാറ്റുക';

  @override
  String get copyHideTitle => 'വിവരം മറയ്ക്കുക';

  @override
  String get copyHideHint =>
      'ആരും കാണേണ്ടാത്തതിന് മുകളിലൂടെ വിരൽ വലിക്കുക: അത് പകർപ്പിൽ ഉണ്ടാകില്ല. രണ്ട് വിരൽകൊണ്ട് സൂം ചെയ്യുക.';

  @override
  String get copyHideDigits => 'ആദ്യ 8 അക്കങ്ങൾ മറയ്ക്കുക';

  @override
  String get copyHideTap =>
      'അടയാളപ്പെടുത്തിയ വരി മറയ്ക്കാൻ അതിൽ ടാപ്പ് ചെയ്യുക, അല്ലെങ്കിൽ ഏതിന്റെയും മുകളിലൂടെ വിരൽ വലിക്കുക: അത് പകർപ്പിൽ ഉണ്ടാകില്ല.';

  @override
  String get copyHideRemove => 'ഈ പട്ട നീക്കുക';

  @override
  String get copyHideDiscard => 'നിങ്ങൾ മറച്ചത് സൂക്ഷിക്കില്ല.';

  @override
  String get copyLeaveTitle => 'പകർപ്പ് എടുക്കാതെ പോകണോ?';

  @override
  String get closeUpOpen => 'അടുത്തു കാണുക';

  @override
  String get closeUpHint => 'രണ്ട് വിരൽകൊണ്ടോ ഡബിൾ ടാപ്പിലോ സൂം ചെയ്യാം';

  @override
  String get intakeTitle => 'dokki-യിൽ ഇങ്ങനെ ചേർക്കുക';

  @override
  String intakeWhichPages(int most) {
    String _temp0 = intl.Intl.pluralLogic(
      most,
      locale: localeName,
      other: 'ഏതെല്ലാം പേജുകൾ?',
      one: 'ഏത് പേജ്?',
    );
    return '$_temp0';
  }

  @override
  String intakeSome(int count, int total) {
    return '$total-ൽ $count';
  }

  @override
  String get intakeNone => 'ഒന്നും വേണ്ട';

  @override
  String intakeAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count പേജുകൾ ചേർക്കുക',
      one: '1 പേജ് ചേർക്കുക',
    );
    return '$_temp0';
  }

  @override
  String get intakeLocked => 'ഈ PDF ലോക്ക് ചെയ്തിരിക്കുന്നു';

  @override
  String get intakePassword => 'പാസ്‌വേഡ്';

  @override
  String get intakePasswordHint =>
      'ഇ-ആധാർ: പേരിന്റെ ആദ്യ നാല് അക്ഷരങ്ങളും (ഇംഗ്ലീഷ് വലിയക്ഷരത്തിൽ) ജനിച്ച വർഷവും, ഉദാ. RAVI1990.\nഇ-പാൻ: ജനനത്തീയതി, ഉദാ. 05081990.';

  @override
  String get intakeWrongPassword => 'ഈ പാസ്‌വേഡ് കൊണ്ട് തുറക്കുന്നില്ല.';

  @override
  String get intakeOpen => 'തുറക്കുക';

  @override
  String get intakeRefused => 'ഈ ഫയൽ ചേർക്കാൻ കഴിയില്ല';

  @override
  String intakeProblem(String problem) {
    String _temp0 = intl.Intl.selectLogic(problem, {
      'otherLock':
          'ഈ PDF പാസ്‌വേഡ് കൊണ്ട് തുറക്കില്ല, അത് ഏത് ആപ്പിനോ സർട്ടിഫിക്കറ്റിനോ വേണ്ടി ഉണ്ടാക്കിയോ അതുകൊണ്ടേ തുറക്കൂ.',
      'unsupported': 'dokki ചിത്രങ്ങളും PDF-കളും എടുക്കും. ഇത് രണ്ടുമല്ല.',
      'unreadable':
          'ഇത് കേടായതാണ്, അല്ലെങ്കിൽ ഈ ഫോണിന് താങ്ങാവുന്നതിലും വലുതാണ്.',
      'tooLarge': 'ഇത് 200 MB-യിൽ കൂടുതലാണ്.',
      'gone':
          'മറ്റേ ആപ്പ് ഫയൽ തന്നില്ല. ആദ്യം ഫോണിൽ സേവ് ചെയ്യുക, എന്നിട്ട് അവിടെ നിന്ന് ചേർക്കുക.',
      'other': 'ഇത് വായിക്കാൻ കഴിഞ്ഞില്ല. വീണ്ടും ശ്രമിക്കുക.',
    });
    return '$_temp0';
  }

  @override
  String get intakeNext => 'പുതിയ ഫയൽ ഇതിനു ശേഷം വരും.';

  @override
  String get homeAllFiles => 'എല്ലാം';

  @override
  String get homeBackupTitle => 'ബാക്കപ്പ്';

  @override
  String get homeBackupTurnOn =>
      'ഓഫാണ്. നിങ്ങളുടെ Google Drive-ൽ പകർപ്പ് സൂക്ഷിക്കാൻ ടാപ്പ് ചെയ്യുക.';

  @override
  String get kitTitle => 'ഫോം കിറ്റ്';

  @override
  String get kitSeeAll => 'എല്ലാം കാണുക';

  @override
  String get kitSetUp => 'ഒരുക്കുക';

  @override
  String kitOf(String name) {
    return '$name-ന്റെ ഫോം കിറ്റ്';
  }

  @override
  String get kitBody =>
      'നിങ്ങൾ ഇവിടെ വയ്ക്കുന്നത് മാത്രമാണ് ഫോമുകളിലേക്ക് പോകുന്നത്. ഓരോന്നും വെവ്വേറെ ഫയലായി ഡൗൺലോഡ് ചെയ്യും.';

  @override
  String kitSlotName(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'പാസ്‌പോർട്ട് ഫോട്ടോ',
      'signature': 'ഒപ്പ്',
      'thumb': 'തള്ളവിരലടയാളം',
      'id': 'ഐഡി കാർഡ്',
      'marks10': '10-ാം ക്ലാസ് മാർക്ക്‌ലിസ്റ്റ്',
      'marks12': '12-ാം ക്ലാസ് മാർക്ക്‌ലിസ്റ്റ്',
      'certificate': 'സർട്ടിഫിക്കറ്റ്',
      'other': 'ഇനം',
    });
    return '$_temp0';
  }

  @override
  String kitSlotShort(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'ഫോട്ടോ',
      'signature': 'ഒപ്പ്',
      'thumb': 'വിരൽ',
      'id': 'ഐഡി',
      'marks10': '10-ാം',
      'marks12': '12-ാം',
      'certificate': 'സർട്ടിഫിക്കറ്റ്',
      'other': 'ഇനം',
    });
    return '$_temp0';
  }

  @override
  String kitSlotTip(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'ഇളം നിറമുള്ള ചുവരിനു മുന്നിൽ, നല്ല വെളിച്ചത്തിൽ നിൽക്കുക.',
      'signature': 'വെള്ളക്കടലാസിൽ കടുത്ത നിറമുള്ള പേന കൊണ്ട് ഒപ്പിടുക.',
      'thumb': 'ഇടത് തള്ളവിരലിൽ മഷി പുരട്ടി വെള്ളക്കടലാസിൽ അമർത്തുക.',
      'id': 'ആധാർ, പാൻ അല്ലെങ്കിൽ വോട്ടർ ഐഡി, മുന്നും പിന്നും.',
      'marks10': 'നിരപ്പായി വയ്ക്കുക. അരികുകൾ dokki കണ്ടെത്തും.',
      'marks12': 'നിരപ്പായി വയ്ക്കുക. അരികുകൾ dokki കണ്ടെത്തും.',
      'certificate': 'ബിരുദം, ജാതി, വരുമാനം അല്ലെങ്കിൽ താമസ സർട്ടിഫിക്കറ്റ്.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String kitBarReady(String name) {
    return '$name: തയ്യാർ';
  }

  @override
  String kitBarMissing(String name) {
    return '$name: ഇതുവരെ ചേർത്തിട്ടില്ല';
  }

  @override
  String kitProgress(int ready, int total, String next) {
    return '$total-ൽ $ready തയ്യാർ. അടുത്തത്: $next';
  }

  @override
  String kitReady(int ready, int total) {
    return '$total-ൽ $ready തയ്യാർ';
  }

  @override
  String get kitComplete => 'ഫോമിന് വേണ്ടതെല്ലാം തയ്യാർ';

  @override
  String get kitPrevious => 'മുമ്പത്തേത്';

  @override
  String get kitNext => 'അടുത്തത്';

  @override
  String get kitScan => 'സ്കാൻ ചെയ്യുക';

  @override
  String get kitChoose => 'തിരഞ്ഞെടുക്കുക';

  @override
  String get kitChooseBody => 'നിങ്ങളുടെ ഫോമുകളിൽ ഏതാണ് വേണ്ടത്?';

  @override
  String get kitChooseFiles => 'dokki-യിൽ ഇപ്പോഴേ ഉള്ളവ';

  @override
  String get kitChooseAll => 'എല്ലാ ഫയലുകളും കാണിക്കുക';

  @override
  String kitPut(String name) {
    return 'ഫോം കിറ്റിൽ വച്ചു: $name';
  }

  @override
  String get kitChange => 'മറ്റൊന്ന് തിരഞ്ഞെടുക്കുക';

  @override
  String get kitTakeOut => 'കിറ്റിൽ നിന്ന് എടുത്തുമാറ്റുക';

  @override
  String get kitTakenOut =>
      'കിറ്റിൽ നിന്ന് എടുത്തുമാറ്റി. അത് നിങ്ങളുടെ ഫയലുകളിൽ ഇപ്പോഴുമുണ്ട്.';

  @override
  String get kitUse => 'എന്റെ ഫോം കിറ്റിൽ വയ്ക്കുക';

  @override
  String kitUseFor(String name) {
    return '$name-ന്റെ ഫോം കിറ്റിൽ വയ്ക്കുക';
  }

  @override
  String get kitUsed => 'എന്റെ ഫോം കിറ്റിലുണ്ട്';

  @override
  String kitUsedFor(String name) {
    return '$name-ന്റെ ഫോം കിറ്റിലുണ്ട്';
  }

  @override
  String kitInsteadOf(String name) {
    return '“$name”-ന് പകരം';
  }

  @override
  String get kitWhichPlace => 'ഫോമുകൾക്ക് ഇത് എന്താണ്?';

  @override
  String kitScanNext(String name) {
    return '$name ചേർക്കുക';
  }

  @override
  String get kitDownload => 'ഡൗൺലോഡ്';

  @override
  String get kitDownloaded => 'ഡൗൺലോഡ് ആയി';

  @override
  String kitDownloadEach(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ഫയലുകൾ ഡൗൺലോഡ് ചെയ്യുക',
      one: '1 ഫയൽ ഡൗൺലോഡ് ചെയ്യുക',
    );
    return '$_temp0';
  }

  @override
  String kitDownloadingOf(int at, int total) {
    return '$total-ൽ $at ഡൗൺലോഡ് ചെയ്യുന്നു';
  }

  @override
  String get kitLimit => 'ഫയൽ വലുപ്പം';

  @override
  String get kitSizeTitle => 'വലുപ്പം';

  @override
  String kitSizeBody(String name) {
    return '$name: നിങ്ങളുടെ ഫോം ചോദിക്കുന്നത് തിരഞ്ഞെടുക്കുക. dokki അത് ഓർത്തുവയ്ക്കും.';
  }

  @override
  String get kitSizeChange => 'വലുപ്പം മാറ്റുക';

  @override
  String get kitSizeOwn => 'എന്റെ സ്വന്തം വലുപ്പം';

  @override
  String get kitSizeOwnHint => 'ഏത് വീതിയും ഉയരവും ഫയൽ വലുപ്പവും';

  @override
  String get kitSizeUse => 'ഈ വലുപ്പം ഉപയോഗിക്കുക';

  @override
  String get kitSizeCheck => 'ഈ സംഖ്യ പരിശോധിക്കുക';

  @override
  String get kitSizeImages => 'JPG, ഓരോ പേജിനും ഒന്ന്';

  @override
  String get kitSizeImagesShort => 'JPG';

  @override
  String shareCaption(String url) {
    return 'dokki-യിൽ നിന്ന് പങ്കിട്ടത്: ഓരോ ഫോമിനും ഫോട്ടോയും ഒപ്പും രേഖകളും തയ്യാർ. ആപ്പ് ഇവിടെ നേടുക: $url';
  }

  @override
  String shareAppText(String url) {
    return 'എന്റെ ഫോട്ടോ, ഒപ്പ്, തള്ളവിരലടയാളം, മാർക്ക്‌ലിസ്റ്റ് എന്നിവ dokki-യിലുണ്ട്, ഓരോ ഫോമും ചോദിക്കുന്ന വലുപ്പത്തിൽ തയ്യാർ. നിങ്ങളും ഇവിടെ നേടുക: $url';
  }

  @override
  String get nameTitle => 'ഇത് എന്താണ്?';

  @override
  String get nameBody => 'ഇതേ പേരിൽ സേവ് ചെയ്യും, ഡൗൺലോഡ് ചെയ്യും, പങ്കിടും.';

  @override
  String get nameRead => 'രേഖയിൽ നിന്ന് വായിച്ചത്';

  @override
  String get nameField => 'പേര്';

  @override
  String nameIdea(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passportPhoto': 'പാസ്‌പോർട്ട് ഫോട്ടോ',
      'signature': 'ഒപ്പ്',
      'leftThumb': 'ഇടത് തള്ളവിരൽ',
      'rightThumb': 'വലത് തള്ളവിരൽ',
      'guardianSignature': 'രക്ഷിതാവിന്റെ ഒപ്പ്',
      'aadhaar': 'ആധാർ',
      'pan': 'പാൻ കാർഡ്',
      'voterId': 'വോട്ടർ ഐഡി',
      'drivingLicence': 'ഡ്രൈവിംഗ് ലൈസൻസ്',
      'passport': 'പാസ്‌പോർട്ട്',
      'studentId': 'വിദ്യാർത്ഥി ഐഡി',
      'rationCard': 'റേഷൻ കാർഡ്',
      'marks10': '10-ാം ക്ലാസ് മാർക്ക്‌ലിസ്റ്റ്',
      'marks12': '12-ാം ക്ലാസ് മാർക്ക്‌ലിസ്റ്റ്',
      'degree': 'ബിരുദം',
      'casteCertificate': 'ജാതി സർട്ടിഫിക്കറ്റ്',
      'incomeCertificate': 'വരുമാന സർട്ടിഫിക്കറ്റ്',
      'domicile': 'താമസ സർട്ടിഫിക്കറ്റ്',
      'birthCertificate': 'ജനന സർട്ടിഫിക്കറ്റ്',
      'experience': 'പ്രവൃത്തിപരിചയ സർട്ടിഫിക്കറ്റ്',
      'bankPassbook': 'ബാങ്ക് പാസ്ബുക്ക്',
      'admitCard': 'ഹാൾ ടിക്കറ്റ്',
      'declaration': 'സത്യവാങ്മൂലം',
      'resume': 'റെസ്യൂമെ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get scanFrame => 'ഫ്രെയിം';

  @override
  String shotFrameName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'ഫോട്ടോ',
      'signature': 'ഒപ്പ്',
      'thumbprint': 'തള്ളവിരൽ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get filesPanelTitle => 'എന്റെ ഫയലുകൾ';

  @override
  String get filesGrid => 'ഗ്രിഡ്';

  @override
  String get filesList => 'ലിസ്റ്റ്';

  @override
  String get peopleBody => 'എല്ലാവരുടെയും രേഖകൾ, അവരവരുടെ സ്ഥാനത്ത്.';

  @override
  String get peopleAddHint => 'കുടുംബം, കൂട്ടുകാർ, ആരും';

  @override
  String get commonMore => 'കൂടുതൽ';

  @override
  String get statPicture => 'ചിത്രം';

  @override
  String get statSides => 'വശങ്ങൾ';

  @override
  String get statKind => 'തരം';

  @override
  String get statAdded => 'ചേർത്തത്';

  @override
  String paperDetail(String kind, String label) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'aadhaar': 'ആധാർ നമ്പർ',
      'virtualId': 'വെർച്വൽ ഐഡി',
      'pan': 'പാൻ',
      'voterId': 'വോട്ടർ ഐഡി നമ്പർ',
      'drivingLicence': 'ലൈസൻസ് നമ്പർ',
      'passport': 'പാസ്‌പോർട്ട് നമ്പർ',
      'ifsc': 'IFSC',
      'birthDate': 'ജനനത്തീയതി',
      'issueDate': 'നൽകിയ തീയതി',
      'expiryDate': 'കാലാവധി തീരുന്ന തീയതി',
      'address': 'വിലാസം',
      'name': 'പേര്',
      'fatherName': 'പിതാവിന്റെ പേര്',
      'motherName': 'മാതാവിന്റെ പേര്',
      'other': '$label',
    });
    return '$_temp0';
  }

  @override
  String get paperAll => 'മുഴുവൻ വാചകം';

  @override
  String get paperCopied => 'പകർത്തി';

  @override
  String get paperCopy => 'വാചകം പകർത്തുക';

  @override
  String get paperCopyAll => 'മുഴുവൻ വാചകവും പകർത്തുക';

  @override
  String get paperTapLine => 'പകർത്താൻ ഒരു വരിയിൽ ടാപ്പ് ചെയ്യുക';

  @override
  String get paperReading => 'രേഖ വായിക്കുന്നു…';

  @override
  String get paperNone => 'അച്ചടിച്ച ഇംഗ്ലീഷ് അക്ഷരങ്ങളോ അക്കങ്ങളോ കണ്ടില്ല';

  @override
  String get detailForForms => 'ഫോമുകൾക്ക് തയ്യാർ';

  @override
  String get detailNotes => 'എന്റെ കുറിപ്പുകൾ';

  @override
  String get detailAddNote => 'കുറിപ്പ് ചേർക്കുക';

  @override
  String get detailNotesHint =>
      'റോൾ നമ്പർ, കാലാവധി തീരുന്ന തീയതി, ഏത് ഫോമിന് ഉപയോഗിച്ചു: ഇവിടെ എഴുതി വയ്ക്കുക.';

  @override
  String kitUpTo(String size) {
    return '$size വരെ';
  }

  @override
  String folderAddFor(String name) {
    return '$name-നായി ചേർക്കുക';
  }

  @override
  String get failureOfflineDetail =>
      'ഇന്റർനെറ്റ് കണക്ഷൻ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക.';
}
