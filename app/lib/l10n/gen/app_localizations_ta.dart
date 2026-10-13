// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'dokki';

  @override
  String get bootFailureKeystoreTitle =>
      'இந்த ஃபோனால் வால்ட்டைப் பாதுகாக்க முடியாது';

  @override
  String get bootFailureKeystoreBody =>
      'dokki தனது மாஸ்டர் கீயை ஃபோனின் பாதுகாப்பான வன்பொருளில் (Android Keystore) வைக்கிறது, இந்தச் சாதனம் பதிலளிக்கவில்லை. உங்கள் ஆவணங்களைப் பலவீனமான பாதுகாப்பில் வைப்பதற்குப் பதிலாக dokki தொடங்காது. ஃபோனை மறுதொடக்கம் செய்வது சில நேரங்களில் உதவும்; இல்லையெனில், இந்தச் சாதனம் ஆதரிக்கப்படவில்லை.';

  @override
  String get bootFailureDevVaultTitle => 'இந்த வால்ட் சோதனை பில்டில் உருவானது';

  @override
  String get bootFailureDevVaultBody =>
      'இந்த ஃபோனில் உள்ள வால்ட் dokki-இன் மேம்பாட்டுப் பதிப்பால் உருவாக்கப்பட்டது, அது பாதுகாப்பான வன்பொருளைப் பயன்படுத்தாது. வெளியிடப்பட்ட ஆப் அதைத் திறக்காது. புதிதாகத் தொடங்க Android அமைப்புகளில் dokki சேமிப்பகத்தை அழிக்கவும், அல்லது உங்கள் ஆறு மீட்புச் சொற்களுடன் Google Drive காப்புப்பிரதியிலிருந்து மீட்டெடுக்கவும்.';

  @override
  String get bootFailureUnexpectedTitle => 'dokki தொடங்கவில்லை';

  @override
  String get bootFailureUnexpectedBody =>
      'ஆப்பைத் திறக்கும்போது ஏதோ தவறு நடந்தது. உங்கள் வால்ட்டில் எதுவும் மாறவில்லை. dokki-ஐ மூடி மீண்டும் திறக்கவும்.';

  @override
  String get languageTitle => 'மொழி';

  @override
  String get languageFollowPhone => 'ஃபோனின் மொழி';

  @override
  String languageFollowPhoneCurrent(String language) {
    return 'ஃபோனின் மொழி ($language)';
  }

  @override
  String get languageMachineTranslated =>
      'ஆங்கிலம் அல்லாத மொழிபெயர்ப்புகள் இயந்திர உதவியுடன் செய்யப்பட்டவை. ஏதாவது வினோதமாகத் தோன்றினால், ஆங்கிலச் சொற்களையே சரியானதாகக் கொள்ளவும்.';

  @override
  String get commonBack => 'பின்செல்';

  @override
  String get commonContinue => 'தொடரவும்';

  @override
  String get commonCopy => 'நகலெடு';

  @override
  String get onboardingTagline =>
      'இழக்கவோ கசியவிடவோ முடியாத ஆவணங்களுக்கான வால்ட்.';

  @override
  String get onboardingPointEncrypted =>
      'சேமிப்பகத்தை அடையும் முன்பே எல்லாம் மறையாக்கப்படுகிறது.';

  @override
  String get onboardingPointBackup =>
      'மறையாக்கப்பட்ட காப்புப்பிரதி உங்கள் சொந்த Google Drive-க்குச் செல்லும்.';

  @override
  String get onboardingPointKeys =>
      'உங்கள் கீகள் உங்களுடையவை. dokki உங்கள் வால்ட்டைப் படிக்க முடியாது.';

  @override
  String get onboardingLookingForBackup =>
      'Google Drive-இல் காப்புப்பிரதியைத் தேடுகிறது…';

  @override
  String get onboardingRestoreMyVault => 'என் வால்ட்டை மீட்டெடு';

  @override
  String get onboardingContinueWithGoogle => 'Google மூலம் தொடரவும்';

  @override
  String get onboardingRestoreNote =>
      'இதை உங்கள் ஆறு மீட்புச் சொற்கள் மட்டுமே திறக்கும்; வேறெதுவும் அல்ல.';

  @override
  String get onboardingGoogleNote =>
      'மறையாக்கப்பட்ட காப்புப்பிரதி எங்கு செல்லும் என்பதை உங்கள் Google கணக்கு தீர்மானிக்கிறது. dokki-க்கும் Google-க்கும் மறையாக்கப்பட்ட தரவு மட்டுமே தெரியும்.';

  @override
  String get onboardingBackupFoundTitle => 'காப்புப்பிரதி கிடைத்தது';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return '$account · வால்ட் $date அன்று உருவானது. இதை உங்கள் ஆறு மீட்புச் சொற்கள் திறக்கும்.';
  }

  @override
  String get restoreChip => 'Google Drive-இலிருந்து மீட்டெடு';

  @override
  String get restoreWordsTitle => 'உங்கள் ஆறு மீட்புச் சொற்கள்';

  @override
  String get restoreWordsBody =>
      'வால்ட் உருவாக்கியபோது நீங்கள் எழுதி வைத்த சொற்கள். உங்கள் Drive-இல் சீல் செய்யப்பட்ட கீரிங்கை இவை மட்டுமே திறக்க முடியும் — dokki-ஆலும் முடியாது, Google-ஆலும் முடியாது.';

  @override
  String get restoreWordsLabel => 'ஆறு சொற்கள், வரிசைப்படி';

  @override
  String get restoreWordsAlwaysEnglish =>
      'ஆப்பின் மொழி எதுவாக இருந்தாலும், இந்தச் சொற்கள் ஆங்கிலத்தில் இருக்கும்.';

  @override
  String get restoreWordsNext =>
      'அடுத்து, ஃபோனின் கைரேகை, முகம் அல்லது திரைப் பூட்டால் இது நீங்கள்தான் என்பதை உறுதிப்படுத்தவும்.';

  @override
  String get restoreNoVault =>
      'இந்த Google கணக்கின் Drive-இல் dokki வால்ட் எதுவும் கிடைக்கவில்லை.';

  @override
  String get restoreWrongWords =>
      'அந்தச் சொற்களால் வால்ட் திறக்கவில்லை. ஆறு சொற்களையும் அவற்றின் வரிசையையும் சரிபார்க்கவும்.';

  @override
  String get restoringTitle => 'Drive-இலிருந்து மீட்டெடுக்கிறது…';

  @override
  String get restoringSubtitle =>
      'உள்நுழைகிறது, சீல் செய்யப்பட்ட கீரிங்கைப் பெறுகிறது, உங்கள் கீயைத் திறக்கிறது.';

  @override
  String get passphraseChip => 'மீட்புக் கடவுச்சொற்றொடர்';

  @override
  String get passphraseTitle => 'இந்த ஆறு சொற்களை எழுதி வைக்கவும்';

  @override
  String get passphraseBody =>
      'இந்த ஃபோன் தொலைந்தால், மீட்டமைக்கப்பட்டால், அல்லது அதன் திரைப் பூட்டு மாறினால், உங்கள் வால்ட்டுக்குத் திரும்ப இந்தக் கடவுச்சொற்றொடர் மட்டுமே வழி. dokki-ஆல் இதை உங்களுக்காக மீட்க முடியாது.';

  @override
  String get passphraseAlwaysEnglish =>
      'ஆப்பின் மொழி எதுவாக இருந்தாலும், இந்தச் சொற்கள் எப்போதும் ஆங்கிலத்தில் இருக்கும் — காட்டியபடியே சரியாக எழுதவும்.';

  @override
  String get passphraseCopied =>
      'நகலெடுக்கப்பட்டது. கிளிப்போர்டு 30 விநாடிகளில் அழிக்கப்படும்.';

  @override
  String get passphraseWrittenDown =>
      'இந்தச் சொற்களைப் பாதுகாப்பான இடத்தில் எழுதி வைத்துள்ளேன்.';

  @override
  String get passphraseCreateVault => 'வால்ட் உருவாக்கு';

  @override
  String get failureInvalidAssetTitle => 'அது வேலை செய்யவில்லை';

  @override
  String get failureInvalidAssetDetail =>
      'உருப்படியைக் கோரியபடி சேமிக்க முடியவில்லை.';

  @override
  String get failureCorruptFileTitle => 'கோப்பைப் படிக்க முடியவில்லை';

  @override
  String get failureCorruptFileDetail =>
      'இந்தப் படத்தின் தரவு சேதமடைந்துள்ளது, திறக்க முடியாது.';

  @override
  String get failureUnsupportedFormatTitle => 'ஆதரிக்கப்படாத படம்';

  @override
  String get failureUnsupportedFormatDetail =>
      'JPEG, PNG அல்லது WebP படத்தைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get failureMissingVersionTitle => 'பதிப்பு கிடைக்கவில்லை';

  @override
  String get failureMissingVersionDetail =>
      'அந்தப் பதிப்பு இனி இந்த வால்ட்டில் இல்லை.';

  @override
  String get failureBlobNotDownloadedTitle => 'இன்னும் பதிவிறங்குகிறது';

  @override
  String get failureBlobNotDownloadedDetail =>
      'இது வேறொரு சாதனத்தில் சேர்க்கப்பட்டது, அதன் கோப்பு இன்னும் இங்கு வரவில்லை. ஒத்திசைத்து, மீண்டும் முயலவும்.';

  @override
  String get failureVersionNotRematerializableTitle =>
      'இந்தப் பதிப்பை மீண்டும் உருவாக்க முடியாது';

  @override
  String get failureVersionNotRematerializableDetail =>
      'அதன் திருத்தங்களில் மீண்டும் செய்ய முடியாத ஒரு படி இருந்தது, எனவே அசல் தரவு இல்லை. மற்ற பதிப்புகள் பாதிக்கப்படவில்லை.';

  @override
  String get failureEntryInvariantViolatedTitle => 'இங்கே அனுமதி இல்லை';

  @override
  String get failureEntryInvariantViolatedDetail =>
      'அந்த மாற்றம் உருப்படியைத் தவறான நிலைக்குக் கொண்டு சென்றிருக்கும்.';

  @override
  String get failureEncryptionFailedTitle => 'மறையாக்க முடியவில்லை';

  @override
  String get failureEncryptionFailedDetail =>
      'எதுவும் சேமிக்கப்படவில்லை. மீண்டும் முயலவும்.';

  @override
  String get failureIntegrityFailedTitle => 'ஒருமைப்பாடு சரிபார்ப்பு தோல்வி';

  @override
  String get failureIntegrityFailedDetail =>
      'இந்தக் கோப்பு dokki-க்கு வெளியே மாற்றப்பட்டது, காட்டப்படாது.';

  @override
  String get failureDecryptionFailedTitle => 'மறைவிலக்க முடியவில்லை';

  @override
  String get failureDecryptionFailedDetail =>
      'வால்ட் கீயால் இந்தக் கோப்பைத் திறக்க முடியவில்லை.';

  @override
  String get failureVaultLockedTitle => 'வால்ட் பூட்டப்பட்டுள்ளது';

  @override
  String get failureVaultLockedDetail => 'தொடர திறக்கவும்.';

  @override
  String get failureKeystoreInvalidatedTitle => 'சாதன கீ மீட்டமைக்கப்பட்டது';

  @override
  String get failureKeystoreInvalidatedDetail =>
      'அணுகலை மீண்டும் பெற உங்கள் மீட்புக் கடவுச்சொற்றொடரைப் பயன்படுத்தவும்.';

  @override
  String get failureBiometricChangedTitle => 'பயோமெட்ரிக் மாறியது';

  @override
  String get failureBiometricChangedDetail =>
      'இந்த ஃபோனின் பாதுகாப்பு அமைப்புகள் மாறியதால் dokki-இன் கீ அகற்றப்பட்டது. உங்கள் மீட்புக் கடவுச்சொற்றொடரைப் பயன்படுத்தவும்.';

  @override
  String get failureNoDeviceLockTitle => 'முதலில் திரைப் பூட்டை அமைக்கவும்';

  @override
  String get failureNoDeviceLockDetail =>
      'கீகளைப் பாதுகாக்க dokki-க்குச் சாதனத்தின் PIN, பேட்டர்ன் அல்லது கடவுச்சொல் தேவை.';

  @override
  String get failureHardwareFailureTitle =>
      'பாதுகாப்பான வன்பொருள் கிடைக்கவில்லை';

  @override
  String get failureHardwareFailureDetail =>
      'இந்தச் சாதனத்தால் இப்போது வால்ட்டைத் திறக்க முடியாது.';

  @override
  String get failureKeyRotationFailedTitle => 'கீ மாற்றம் முடியவில்லை';

  @override
  String get failureKeyRotationFailedDetail =>
      'உங்கள் தரவை இன்னும் முந்தைய கீயால் படிக்கலாம்.';

  @override
  String get failureKeyEpochUnknownTitle =>
      'வேறொரு சாதனத்தில் கீகள் மாற்றப்பட்டன';

  @override
  String get failureKeyEpochUnknownDetail =>
      'இந்த ஃபோனின் கீகளைப் புதுப்பிக்க அமைப்புகள் → ஒத்திசைவில் உங்கள் PIN மற்றும் மீட்புக் கடவுச்சொற்றொடரை உள்ளிடவும்.';

  @override
  String get failureInsufficientStorageTitle => 'போதுமான இடம் இல்லை';

  @override
  String get failureInsufficientStorageDetail =>
      'இந்தச் சாதனத்தில் இடத்தைக் காலி செய்து, மீண்டும் முயலவும்.';

  @override
  String get failureStorageIoTitle => 'சேமிப்பகப் பிழை';

  @override
  String get failureStorageIoDetail => 'கோப்பை எழுதவோ படிக்கவோ முடியவில்லை.';

  @override
  String get failureDatabaseTitle => 'தரவுத்தளப் பிழை';

  @override
  String get failureDatabaseDetail => 'மாற்றம் பதிவு செய்யப்படவில்லை.';

  @override
  String get failureMigrationFailedTitle => 'மேம்படுத்தல் தோல்வி';

  @override
  String get failureMigrationFailedDetail =>
      'வால்ட் தரவுத்தளத்தை மேம்படுத்த முடியவில்லை. எதுவும் இழக்கப்படவில்லை.';

  @override
  String get failureInvalidExportDimensionsTitle => 'தவறான ஏற்றுமதி அளவு';

  @override
  String get failureInvalidExportDimensionsDetail =>
      'அகலம், உயரம் மற்றும் ஓரங்களைச் சரிபார்க்கவும்.';

  @override
  String get failureSizeUnattainableTitle => 'அந்தக் கோப்பு அளவை அடைய முடியாது';

  @override
  String get failureSizeUnattainableDetail =>
      'குறைந்த தரத்திலும் முடிவு வரம்பை விடப் பெரியது. சிறிதாக்க அனுமதிக்கவும் அல்லது வரம்பை உயர்த்தவும்.';

  @override
  String get failurePdfGenerationFailedTitle => 'PDF தோல்வியடைந்தது';

  @override
  String get failurePdfGenerationFailedDetail =>
      'ஒரு பக்கத்தை வரைய முடியவில்லை.';

  @override
  String get failureImageProcessingFailedTitle => 'திருத்தம் தோல்வி';

  @override
  String get failureImageProcessingFailedDetail =>
      'படத்தில் மாற்றத்தைப் பயன்படுத்த முடியவில்லை. எதுவும் மாறவில்லை.';

  @override
  String get failureSyncAuthRequiredTitle => 'மீண்டும் உள்நுழையவும்';

  @override
  String get failureSyncAuthRequiredDetail =>
      'Google Drive அணுகல் காலாவதியானது.';

  @override
  String get failureSyncTransportTitle => 'நெட்வொர்க் சிக்கல்';

  @override
  String get failureSyncTransportDetail =>
      'நீங்கள் மீண்டும் ஆன்லைனுக்கு வந்ததும் ஒத்திசைவு தொடரும்.';

  @override
  String get failureCloudRateLimitedTitle => 'மெதுவாகிறது';

  @override
  String get failureCloudRateLimitedDetail =>
      'Google Drive காத்திருக்கச் சொன்னது. ஒத்திசைவு தானாக மீண்டும் முயலும்.';

  @override
  String get failureCloudQuotaExceededTitle => 'Drive நிரம்பிவிட்டது';

  @override
  String get failureCloudQuotaExceededDetail =>
      'Google Drive-இல் இடம் காலியாகும் வரை பதிவேற்றங்கள் நிறுத்தப்பட்டுள்ளன.';

  @override
  String get failureRemoteObjectMissingTitle => 'Drive-இல் இல்லை';

  @override
  String get failureRemoteObjectMissingDetail =>
      'ஒத்திசைக்கப்பட்ட ஒரு கோப்பு Drive-இலிருந்து நீக்கப்பட்டது. அது மீண்டும் பதிவேற்றப்படும்.';

  @override
  String get failureRemoteObjectTamperedTitle =>
      'Drive கோப்பு நிராகரிக்கப்பட்டது';

  @override
  String get failureRemoteObjectTamperedDetail =>
      'ஒத்திசைக்கப்பட்ட ஒரு கோப்பு ஒருமைப்பாடு சரிபார்ப்பில் தோல்வியடைந்து தனிமைப்படுத்தப்பட்டது.';

  @override
  String get failureVersionConflictTitle =>
      'இரண்டு சாதனங்களில் திருத்தப்பட்டது';

  @override
  String get failureVersionConflictDetail =>
      'இரண்டு பதிப்புகளும் வைக்கப்பட்டன. எதைக் காட்ட வேண்டும் எனத் தேர்ந்தெடுக்கவும்.';

  @override
  String get failureSyncRequiresUpgradeTitle => 'dokki-ஐப் புதுப்பிக்கவும்';

  @override
  String get failureSyncRequiresUpgradeDetail =>
      'இந்தப் பதிப்பு இன்னும் படிக்க முடியாத தரவை வேறொரு சாதனம் எழுதியுள்ளது.';

  @override
  String get failureCancelledTitle => 'ரத்து செய்யப்பட்டது';

  @override
  String get failureCancelledDetail => 'எதுவும் மாறவில்லை.';

  @override
  String get failureInterruptedTitle => 'இடையில் நின்றது';

  @override
  String get failureInterruptedDetail => 'இது தானாகத் தொடரும்.';

  @override
  String get failureUnknownTitle => 'ஏதோ தவறு நடந்தது';

  @override
  String get failureUnknownDetail => 'மீண்டும் முயலவும்.';

  @override
  String get failureWrongPassphraseTitle => 'தவறான மீட்புச் சொற்கள்';

  @override
  String get failureActionChooseAnother => 'வேறொன்றைத் தேர்ந்தெடு';

  @override
  String get failureActionRetry => 'மீண்டும் முயல்';

  @override
  String get failureActionUnlock => 'திற';

  @override
  String get failureActionRecover => 'மீட்டெடு';

  @override
  String get failureActionOpenSettings => 'அமைப்புகளைத் திற';

  @override
  String get failureActionFreeUpSpace => 'இடத்தைக் காலி செய்';

  @override
  String get failureActionSignIn => 'உள்நுழை';

  @override
  String get failureActionReview => 'பார்';

  @override
  String failureSnack(String title, String detail) {
    return '$title — $detail';
  }

  @override
  String entryTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'புகைப்படம்',
      'id': 'அடையாள அட்டை',
      'signature': 'கையொப்பம்',
      'thumbprint': 'கைவிரல் ரேகை',
      'document': 'ஆவணம்',
      'other': 'உருப்படி',
    });
    return '$_temp0';
  }

  @override
  String entryTypePlural(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'புகைப்படங்கள்',
      'id': 'அடையாள அட்டைகள்',
      'signature': 'கையொப்பங்கள்',
      'thumbprint': 'கைவிரல் ரேகைகள்',
      'document': 'ஆவணங்கள்',
      'other': 'உருப்படிகள்',
    });
    return '$_temp0';
  }

  @override
  String entryTypeHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'பாஸ்போர்ட் புகைப்படம், ஹெட்ஷாட், ஏதேனும் ஒற்றைப் படம்.',
      'id': 'அட்டையின் முன்பக்கமும் பின்பக்கமும், சேர்த்துத் திருத்தப்படும்.',
      'signature': 'வெள்ளையில் உங்கள் கையொப்பம், படிவங்களில் வைக்கத் தயார்.',
      'thumbprint':
          'கட்டைவிரலில் மை தடவி வெள்ளைத் தாளில் அழுத்துங்கள், பிறகு நல்ல வெளிச்சத்தில் நேர் மேலிருந்து புகைப்படம் எடுங்கள். dokki அதைத் தெளிவான ரேகையாக மாற்றும்.',
      'document':
          'பல பக்கங்கள்: பக்கங்களைச் சேர்க்கவும், வரிசையை மாற்றவும், பின்னர் ஒரே PDF ஆக ஏற்றுமதி செய்யவும்.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String entryUntitled(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'பெயரிடப்படாத புகைப்படம்',
      'id': 'பெயரிடப்படாத அடையாள அட்டை',
      'signature': 'பெயரிடப்படாத கையொப்பம்',
      'thumbprint': 'பெயரிடப்படாத கைவிரல் ரேகை',
      'document': 'பெயரிடப்படாத ஆவணம்',
      'other': 'பெயரிடப்படாதது',
    });
    return '$_temp0';
  }

  @override
  String entryPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பக்கங்கள்',
      one: '1 பக்கம்',
    );
    return '$_temp0';
  }

  @override
  String entrySideCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பக்கங்கள்',
      one: '1 பக்கம்',
    );
    return '$_temp0';
  }

  @override
  String get homeLockNow => 'இப்போது பூட்டு';

  @override
  String get homeSettings => 'அமைப்புகள்';

  @override
  String get homeEmptyTitle => 'உங்கள் வால்ட் காலியாக உள்ளது';

  @override
  String get homeEmptyMessage =>
      'புகைப்படம், அடையாள அட்டை, கையொப்பம், கைவிரல் ரேகை அல்லது ஆவணத்தைச் சேர்க்கவும். வந்தவுடனே எல்லாம் மறையாக்கப்படும்.';

  @override
  String homeEmptyFiltered(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'இன்னும் புகைப்படங்கள் இல்லை',
      'id': 'இன்னும் அடையாள அட்டைகள் இல்லை',
      'signature': 'இன்னும் கையொப்பங்கள் இல்லை',
      'thumbprint': 'இன்னும் கைவிரல் ரேகைகள் இல்லை',
      'document': 'இன்னும் ஆவணங்கள் இல்லை',
      'other': 'இன்னும் எதுவும் இல்லை',
    });
    return '$_temp0';
  }

  @override
  String get homeAdd => 'சேர்';

  @override
  String get homeNoMatches => 'பொருத்தம் இல்லை';

  @override
  String get homeNoMatchesMessage => 'வேறொன்றைத் தேடிப் பாருங்கள்.';

  @override
  String get homeSearchHint => 'தலைப்புகளைத் தேடு';

  @override
  String get homeFilterAll => 'அனைத்தும்';

  @override
  String get commonClear => 'அழி';

  @override
  String get commonRetry => 'மீண்டும் முயல்';

  @override
  String get addSheetTitle => 'வால்ட்டில் சேர்';

  @override
  String get addSheetSaving => 'மறையாக்கிச் சேமிக்கிறது…';

  @override
  String get sourceCamera => 'கேமரா';

  @override
  String get sourceGallery => 'கேலரி';

  @override
  String get unlockEncryptedChip => 'இந்தச் சாதனத்தில் மறையாக்கப்பட்டது';

  @override
  String get unlockTitle => 'dokki பூட்டப்பட்டுள்ளது';

  @override
  String get unlockButton => 'திற';

  @override
  String get unlockPromptTitle => 'dokki-ஐத் திற';

  @override
  String get unlockPromptSubtitle =>
      'உங்கள் கைரேகை, முகம் அல்லது திரைப் பூட்டைப் பயன்படுத்தவும்';

  @override
  String get unlockKeyInvalidated =>
      'இந்த ஃபோனின் திரைப் பூட்டு மாறியதால், dokki-இன் கீ அகற்றப்பட்டது. மீண்டும் அமைக்க உங்கள் ஆறு மீட்புச் சொற்களை உள்ளிடவும்.';

  @override
  String get unlockReasonUser =>
      'கைரேகை, முகம் அல்லது திரைப் பூட்டால் திறக்கும் வரை உங்கள் ஆவணங்கள் சீல் செய்யப்பட்டிருக்கும்.';

  @override
  String get unlockReasonPlatform => 'திரை அணைந்தபோது பூட்டப்பட்டது.';

  @override
  String get openingVault => 'உங்கள் வால்ட் திறக்கிறது…';

  @override
  String get openingTryAgain => 'மீண்டும் முயல்';

  @override
  String get openingLock => 'பூட்டு';

  @override
  String get timeJustNow => 'இப்போது';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நிமிடங்கள் முன்',
      one: '1 நிமிடம் முன்',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count மணி நேரம் முன்',
      one: '1 மணி நேரம் முன்',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'நேற்று';

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நாட்கள் முன்',
      one: '1 நாள் முன்',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'ரத்து செய்';

  @override
  String get commonDelete => 'நீக்கு';

  @override
  String get commonShare => 'பகிர்';

  @override
  String get commonSaveToDownloads => 'பதிவிறக்கங்களில் சேமி';

  @override
  String get detailAddPages => 'பக்கங்களைச் சேர்';

  @override
  String get detailAddTheBack => 'பின்பக்கத்தைச் சேர்';

  @override
  String detailPagesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பக்கங்கள் சேர்க்கப்பட்டன.',
      one: 'பக்கம் சேர்க்கப்பட்டது.',
    );
    return '$_temp0';
  }

  @override
  String get detailBackAdded => 'பின்பக்கம் சேர்க்கப்பட்டது.';

  @override
  String get detailRemovePageTitle => 'இந்தப் பக்கத்தை அகற்றவா?';

  @override
  String get detailRemovePageBody =>
      'இது வால்ட்டின் குப்பைக்குச் சென்று 180 நாட்களுக்குப் பிறகு நிரந்தரமாக நீக்கப்படும்.';

  @override
  String get detailRemove => 'அகற்று';

  @override
  String detailDeleteTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'இந்தப் புகைப்படத்தை நீக்கவா?',
      'id': 'இந்த அடையாள அட்டையை நீக்கவா?',
      'signature': 'இந்தக் கையொப்பத்தை நீக்கவா?',
      'thumbprint': 'இந்தக் கைவிரல் ரேகையை நீக்கவா?',
      'document': 'இந்த ஆவணத்தை நீக்கவா?',
      'other': 'இந்த உருப்படியை நீக்கவா?',
    });
    return '$_temp0';
  }

  @override
  String get detailDeleteBody =>
      'இது இப்போதே வால்ட்டிலிருந்து மறைந்து, 180 நாட்களுக்குப் பிறகு நிரந்தரமாக நீக்கப்படும், அதனால் ஆஃப்லைன் சாதனமும் புதுப்பிக்கப்படலாம்.';

  @override
  String get detailDeletedTitle => 'இந்த உருப்படி நீக்கப்பட்டது';

  @override
  String get detailDeletedMessage => 'இது இனி வால்ட்டில் இல்லை.';

  @override
  String get detailEditDetails => 'விவரங்களைத் திருத்து';

  @override
  String get detailActionEdit => 'திருத்து';

  @override
  String get detailActionHistory => 'வரலாறு';

  @override
  String get detailActionExport => 'ஏற்றுமதி';

  @override
  String get detailActionAddPage => 'பக்கம் சேர்';

  @override
  String get detailActionAddBack => 'பின்பக்கம்';

  @override
  String get detailSectionDetails => 'விவரங்கள்';

  @override
  String get detailSectionPages => 'பக்கங்கள்';

  @override
  String get detailSectionRecentExports => 'சமீபத்திய ஏற்றுமதிகள்';

  @override
  String detailAddedUpdated(String added, String updated) {
    return 'சேர்க்கப்பட்டது $added · புதுப்பிக்கப்பட்டது $updated';
  }

  @override
  String get slotFront => 'முன்பக்கம்';

  @override
  String get slotBack => 'பின்பக்கம்';

  @override
  String slotPageOf(int page, int total) {
    return 'பக்கம் $page / $total';
  }

  @override
  String exportStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'CANCELLED': 'ரத்து',
      'FAILED': 'தோல்வி',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportAgain => 'மீண்டும் ஏற்றுமதி செய்';

  @override
  String get exportKeptUntilToday => 'இன்று வரை வைக்கப்பட்டது';

  @override
  String get exportKeptUntilTomorrow => 'நாளை வரை வைக்கப்பட்டது';

  @override
  String exportKeptForDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இன்னும் $count நாட்கள் வைக்கப்படும்',
    );
    return '$_temp0';
  }

  @override
  String exportPaperName(String paper) {
    String _temp0 = intl.Intl.selectLogic(paper, {
      'A5': 'A5',
      'LETTER': 'Letter',
      'LEGAL': 'Legal',
      'CUSTOM': 'தனிப்பயன் அளவு',
      'other': 'A4',
    });
    return '$_temp0';
  }

  @override
  String exportPurposePdf(String layout, String paper) {
    String _temp0 = intl.Intl.selectLogic(layout, {
      'sideBySide': '$paper PDF, அருகருகே',
      'vertical': '$paper PDF, மேலும் கீழும்',
      'grid': '$paper PDF, ஒரு பக்கத்தில் 4',
      'flow': '$paper PDF, அட்டை அளவில்',
      'tile': '$paper PDF, அச்சுத் தாள்',
      'other': '$paper PDF',
    });
    return '$_temp0';
  }

  @override
  String get exportPurposeLossless => 'லாஸ்லெஸ் PNG';

  @override
  String exportPurposeEmail(String size) {
    return 'மின்னஞ்சலுக்கு ஏற்றது (≈$size)';
  }

  @override
  String get presetFullQuality => 'முழுத் தரம்';

  @override
  String get presetA4Pdf => 'A4 PDF (அச்சிடத் தயார்)';

  @override
  String get warnTargetSizeMissed =>
      'கோரிய அளவின் 10%-க்குள் கொண்டுவர முடியவில்லை; இதுவே மிக அருகில் உள்ளது.';

  @override
  String get warnQualityFloorReached =>
      'இதை அடைய குறைந்தபட்சத் தரம் வரை சுருக்கப்பட்டது.';

  @override
  String get warnUpscaledBeyondSource =>
      'அசலை விடப் பெரியது — பெரிதாக்கப்பட்டது.';

  @override
  String get warnSourceEvicted =>
      'இந்தப் பதிப்பு முதலில் அதன் திருத்த வரலாற்றிலிருந்து மீண்டும் உருவாக்கப்பட்டது.';

  @override
  String get warnAspectRatioAdjusted =>
      'பொருந்துவதற்காக விகிதம் மாற்றப்பட்டது.';

  @override
  String get warnSourceChanged =>
      'சரியான பதிப்பு இல்லை; அதற்குப் பதிலாகத் தற்போதையது பயன்படுத்தப்பட்டது.';

  @override
  String get warnSuboptimalDpi =>
      'அந்த அளவுக்கு அச்சுத் தெளிவுத்திறனை விடக் குறைவு.';

  @override
  String get warnDimensionsReducedForSize =>
      'நீங்கள் அமைத்த அளவுக்குள் வர சிறிதாக்கப்பட்டது — அதே வடிவம், குறைந்த பிக்சல்கள்.';

  @override
  String get warnBelowMinimumSize =>
      'நீங்கள் அமைத்த குறைந்தபட்ச அளவை அடைய முடியவில்லை; அசலிலிருந்து இதை விடப் பெரிதாகாது.';

  @override
  String get commonSave => 'சேமி';

  @override
  String get commonClose => 'மூடு';

  @override
  String get commonReset => 'மீட்டமை';

  @override
  String get editTitle => 'திருத்து';

  @override
  String get editUndo => 'செயல்தவிர்';

  @override
  String get editPreviewUnavailable => 'முன்னோட்டம் கிடைக்கவில்லை';

  @override
  String get editHintIdle =>
      'திருத்தங்கள் முதலில் இங்கே தெரியும். சேமிக்கும் வரை எதுவும் மாறாது.';

  @override
  String editHintPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count திருத்தங்கள் நிலுவையில் உள்ளன. சேமித்தால் ஒரு புதிய பதிப்பு உருவாகும்; தற்போதையது வரலாற்றில் இருக்கும்.',
      one:
          '1 திருத்தம் நிலுவையில் உள்ளது. சேமித்தால் ஒரு புதிய பதிப்பு உருவாகும்; தற்போதையது வரலாற்றில் இருக்கும்.',
    );
    return '$_temp0';
  }

  @override
  String get editToolStraighten => 'நேராக்கு';

  @override
  String get editToolCrop => 'செதுக்கு';

  @override
  String get editToolRotate => 'சுழற்று';

  @override
  String get editToolReduceNoise => 'இரைச்சல் குறை';

  @override
  String get editToolFilter => 'வடிகட்டி';

  @override
  String get editToolBackdrop => 'பின்னணி';

  @override
  String get editDenoiseSubtitle =>
      'விளிம்புகளையும் எழுத்துகளையும் கூர்மையாக வைத்து கேமரா இரைச்சலைக் குறைக்கிறது.';

  @override
  String denoiseStrength(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'light': 'லேசான',
      'medium': 'நடுத்தர',
      'strong': 'வலுவான',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editFilterSubtitle => 'ஆவண ஸ்கேனர்களின் தோற்றங்கள்.';

  @override
  String get editApplyFilter => 'வடிகட்டியைப் பயன்படுத்து';

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'மேஜிக் கலர்',
      'lighten': 'ஒளிரச் செய்',
      'grayscale': 'கிரேஸ்கேல்',
      'blackAndWhite': 'கருப்பு வெள்ளை',
      'thumbImpression': 'கைவிரல் ரேகை',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String filterHint(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'பிரகாசமான நிறங்கள், கூர்மையான எழுத்துகள்.',
      'lighten': 'பக்கத்தின் மங்கலான புகைப்படத்தை ஒளிரச் செய்கிறது.',
      'grayscale': 'நிறத்தை நீக்கி, நிழலை வைக்கிறது.',
      'blackAndWhite': 'வெள்ளையில் தெளிவான கருப்பு, ஃபேக்ஸ் போல.',
      'thumbImpression':
          'வெள்ளையில் அடர்ந்த கோடுகள், ரேகையைச் சுற்றி சதுரமாகச் செதுக்கப்படும்.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editBackdropSubtitle =>
      'நபரைக் கண்டறிந்து, அவருக்குப் பின்னால் உள்ள அனைத்தையும் நீக்கி, அந்த இடத்தில் நீங்கள் தேர்ந்தெடுத்த நிறத்தை நிரப்புகிறது — நெரிசலான அறையும் நீங்கிவிடும். இது ஃபோனிலேயே இயங்குகிறது; புகைப்படம் எங்கும் பதிவேற்றப்படாது.';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'வெளிர் நீலம்',
      'white': 'வெள்ளை',
      'offWhite': 'மங்கிய வெள்ளை',
      'grey': 'சாம்பல்',
      'red': 'சிவப்பு',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editReplaceBackground => 'பின்னணியை மாற்று';

  @override
  String get editChipRotated => 'சுழற்றப்பட்டது';

  @override
  String get editChipCropped => 'செதுக்கப்பட்டது';

  @override
  String get editChipStraightened => 'நேராக்கப்பட்டது';

  @override
  String editChipDenoised(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'light': 'இரைச்சல் குறைப்பு (லேசான)',
      'medium': 'இரைச்சல் குறைப்பு (நடுத்தர)',
      'strong': 'இரைச்சல் குறைப்பு (வலுவான)',
      'other': 'இரைச்சல் குறைப்பு',
    });
    return '$_temp0';
  }

  @override
  String editChipBackdrop(String color) {
    return 'பின்னணி: $color';
  }

  @override
  String get editSaving => 'சேமிக்கிறது…';

  @override
  String editSavingOf(int done, int total) {
    return '$total-இல் $done சேமிக்கிறது…';
  }

  @override
  String get editSavedOne =>
      'சேமிக்கப்பட்டது. முந்தைய பதிப்பு வரலாற்றில் வைக்கப்பட்டுள்ளது.';

  @override
  String editSavedAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'அனைத்து $count பக்கங்களிலும் சேமிக்கப்பட்டது. முந்தைய பதிப்புகள் வரலாற்றில் வைக்கப்பட்டுள்ளன.',
    );
    return '$_temp0';
  }

  @override
  String editSavedAllSides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'அனைத்து $count பக்கங்களிலும் சேமிக்கப்பட்டது. முந்தைய பதிப்புகள் வரலாற்றில் வைக்கப்பட்டுள்ளன.',
    );
    return '$_temp0';
  }

  @override
  String editSavedSomePages(int done, int total, int failed, String reason) {
    return '$total-இல் $done பக்கங்களில் சேமிக்கப்பட்டது; $failed-இல் பயன்படுத்த முடியவில்லை ($reason).';
  }

  @override
  String editSavedSomeSides(int done, int total, int failed, String reason) {
    return '$total-இல் $done பக்கங்களில் சேமிக்கப்பட்டது; $failed-இல் பயன்படுத்த முடியவில்லை ($reason).';
  }

  @override
  String get editApplyAllPagesTitle =>
      'அனைத்துப் பக்கங்களுக்கும் பயன்படுத்தவா?';

  @override
  String editApplyAllPagesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'அதே திருத்தங்கள் அனைத்து $count பக்கங்களுக்கும் புதிய பதிப்பாகும்.',
    );
    return '$_temp0';
  }

  @override
  String get editApplyBothSidesTitle => 'இரு பக்கங்களுக்கும் பயன்படுத்தவா?';

  @override
  String get editApplyBothSidesBody =>
      'அதே திருத்தங்கள் மறுபக்கத்திற்கும் புதிய பதிப்பாகும்.';

  @override
  String get editThisPageOnly => 'இந்தப் பக்கம் மட்டும்';

  @override
  String get editThisSideOnly => 'இந்தப் பக்கம் மட்டும்';

  @override
  String editAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'அனைத்து $count பக்கங்களும்',
    );
    return '$_temp0';
  }

  @override
  String get editBothSides => 'இரு பக்கங்களும்';

  @override
  String get editDiscardTitle => 'திருத்தங்களைக் கைவிடவா?';

  @override
  String get editDiscardBody => 'இதுவரை எதுவும் சேமிக்கப்படவில்லை.';

  @override
  String get editKeepEditing => 'திருத்தத்தைத் தொடர்';

  @override
  String get editDiscard => 'கைவிடு';

  @override
  String get cropFree => 'இலவசம்';

  @override
  String get cropHint =>
      'மூலைகளை இழுக்கவும், அல்லது வடிவத்தைப் பூட்ட ஒரு வடிவைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get cropSquare => 'சதுரம்';

  @override
  String get cropA4Page => 'A4 பக்கம்';

  @override
  String printSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passport': 'பாஸ்போர்ட் 35 × 45',
      'stamp': 'ஸ்டாம்ப் 20 × 25',
      'visa': 'விசா 2 × 2 in',
      'square': 'சதுரம் 1:1',
      'postcard': 'அஞ்சலட்டை 4 × 6 in',
      'formBox': 'படிவப் பெட்டி 35 × 15',
      'wide': 'அகலம் 50 × 20',
      'cheque': 'காசோலை 60 × 15',
      'impression': 'ரேகை 25 × 25',
      'small': 'சிறியது 20 × 20',
      'box': 'பெட்டி 35 × 35',
      'card': 'அட்டை 85.6 × 54',
      'halfCard': 'அரை அட்டை 43 × 54',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get cornerTitle => 'மூலைகளைச் சரிசெய்';

  @override
  String get cornerAuto => 'தானியங்கு';

  @override
  String get cornerNotConvex =>
      'மூலைகள் ஒன்றையொன்று கடக்கக்கூடாது: வடிவத்தைக் குவிவாக வைக்கவும்.';

  @override
  String get cornerNothingFound =>
      'விளிம்புகள் தானாகக் கிடைக்கவில்லை — மூலைகளை ஆவணத்தின் மீது இழுக்கவும்.';

  @override
  String get cornerDrag => 'மூலைகளை ஆவணத்தின் விளிம்புகளுக்கு இழுக்கவும்.';

  @override
  String get historyExplain =>
      'அசல் என்றென்றும் வைக்கப்படும். சமீபத்திய திருத்தங்கள் அவற்றின் பிக்சல்களை வைத்திருக்கும்; பழையவை அவற்றின் செய்முறையை வைத்திருந்து தேவைப்படும்போது மீண்டும் உருவாகும்.';

  @override
  String get historyOriginal => 'அசல்';

  @override
  String get historyDownloading => 'Drive-இலிருந்து பதிவிறங்குகிறது';

  @override
  String get historyRebuilds => 'தேவைப்படும்போது மீண்டும் உருவாகும்';

  @override
  String get historyUnavailable => 'கிடைக்கவில்லை';

  @override
  String get historyCurrent => 'தற்போதையது';

  @override
  String opName(String op) {
    String _temp0 = intl.Intl.selectLogic(op, {
      'crop': 'செதுக்கல்',
      'perspective': 'நேராக்கல்',
      'rotate': 'சுழற்சி',
      'brightness': 'பிரகாசம்',
      'contrast': 'மாறுபாடு',
      'exposure': 'வெளிப்பாடு',
      'sharpen': 'கூர்மை',
      'denoise': 'இரைச்சல் குறைப்பு',
      'resize': 'அளவு மாற்றம்',
      'filter': 'வடிகட்டி',
      'background': 'பின்னணி',
      'other': 'திருத்தம்',
    });
    return '$_temp0';
  }

  @override
  String get detailsFieldTitle => 'தலைப்பு';

  @override
  String get detailsFieldNote => 'குறிப்பு';

  @override
  String get detailsFieldTags => 'குறிச்சொற்கள்';

  @override
  String get detailsTagsHelper => 'காற்புள்ளிகளால் பிரிக்கவும்';

  @override
  String get commonDone => 'முடிந்தது';

  @override
  String get downloadsUnavailable =>
      'இந்தச் சாதனத்தில் பதிவிறக்கங்கள் கோப்புறை இல்லை.';

  @override
  String downloadsSaved(String name) {
    return 'பதிவிறக்கங்களில் சேமிக்கப்பட்டது: $name';
  }

  @override
  String dimensionMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'source': 'அசல் அளவு',
      'common': 'பொதுவான அளவுகள்',
      'pixels': 'பிக்சல்கள்',
      'cm': 'சென்டிமீட்டர்',
      'inch': 'அங்குலம்',
      'ratio': 'விகிதம்',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ratioPreset(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'square': 'சதுரம் 1:1',
      'portrait34': 'செங்குத்து 3:4',
      'landscape43': 'கிடைமட்டம் 4:3',
      'portrait23': 'செங்குத்து 2:3',
      'widescreen916': 'அகலத்திரை 9:16',
      'passport': 'பாஸ்போர்ட் புகைப்படம்',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportTitle => 'ஏற்றுமதி';

  @override
  String get exportSubtitle =>
      'நீங்கள் பகிர்ந்தவுடன் கோப்பு வால்ட்டை விட்டு வெளியேறும்.';

  @override
  String get exportKeepTitle => 'கோப்பை 7 நாட்கள் வை';

  @override
  String get exportKeepSubtitle =>
      'மீண்டும் ஏற்றுமதி செய்யாமல் வரலாற்றிலிருந்து மீண்டும் பகிரவும். இது வால்ட்டில் மறையாக்கப்பட்டு இருக்கும்.';

  @override
  String get exportPagesNone => 'குறைந்தது ஒரு பக்கத்தைத் தேர்ந்தெடுக்கவும்.';

  @override
  String exportPagesOne(int total) {
    return '$total-இல் 1 பக்கம் · JPEG, PNG அல்லது PDF';
  }

  @override
  String exportPagesSome(int count, int total) {
    return '$total-இல் $count பக்கங்கள் · PDF';
  }

  @override
  String get exportPages => 'பக்கங்கள்';

  @override
  String get exportAllPages => 'அனைத்துப் பக்கங்களும்';

  @override
  String get exportPaper => 'தாள்';

  @override
  String get exportLayout => 'தளவமைப்பு';

  @override
  String get exportPortrait => 'செங்குத்து';

  @override
  String get exportLandscape => 'கிடைமட்டம்';

  @override
  String get exportPerPage => 'ஒரு பக்கத்தில்';

  @override
  String get exportPerPageCard => 'அட்டை';

  @override
  String get exportPerPageSide => '2 அருகே';

  @override
  String get exportPerPageStack => '2 அடுக்கு';

  @override
  String exportEachCopyPrints(String size) {
    return 'ஒவ்வொரு நகலும் $size அளவில் அச்சிடப்படும்.';
  }

  @override
  String exportCopyPrintsAtShape(int width, int height, String name) {
    return 'இந்தப் படத்தின் வடிவத்தில் ஒவ்வொரு நகலும் $width × $height mm அளவில் அச்சிடப்படும். சரியாகப் பொருந்த, திருத்தத்தில் $name-க்குச் செதுக்கவும்.';
  }

  @override
  String get exportPrintSize => 'அச்சு அளவு';

  @override
  String get exportFitPage => 'பக்கத்திற்குப் பொருத்து';

  @override
  String get exportCopies => 'நகல்கள்';

  @override
  String get exportDimensions => 'பரிமாணங்கள்';

  @override
  String get exportPickSize => 'ஒரு அளவைத் தேர்ந்தெடுக்கவும்.';

  @override
  String exportSizeAtDpi(String size, int dpi, int width, int height) {
    return '$size, $dpi dpi-இல் — $width × $height px.';
  }

  @override
  String get exportLongEdge => 'நீண்ட பக்கம் (px)';

  @override
  String get exportWidth => 'அகலம்';

  @override
  String get exportHeight => 'உயரம்';

  @override
  String get exportDpi => 'DPI';

  @override
  String get exportNeedWidthOrHeight =>
      'அகலம் அல்லது உயரத்தை (அல்லது இரண்டையும்) உள்ளிடவும்.';

  @override
  String get exportSizeRange => 'அளவு வரம்பு';

  @override
  String get exportMinKb => 'குறைந்தது (KB)';

  @override
  String get exportNoFloor => 'குறைந்தபட்சம் இல்லை';

  @override
  String get exportMaxKb => 'அதிகபட்சம் (KB)';

  @override
  String get exportNoCeiling => 'அதிகபட்சம் இல்லை';

  @override
  String get exportRangeInvalid =>
      'குறைந்தபட்சம் அதிகபட்சத்தை விடப் பெரியதாக இருக்கக்கூடாது.';

  @override
  String get exportRangeBestEffort =>
      'முடிந்தவரை முயற்சி: உள்ளடக்கம் சரியாக அந்த வரம்பை அடைய முடியாவிட்டால் சுருக்கம் சற்று வெளியே போகலாம்.';

  @override
  String get footerTitle => 'புகைப்படத்தின் கீழ் அடிக்குறிப்பு';

  @override
  String get footerSubtitle =>
      'ஒவ்வொரு நகலின் கீழுள்ள பட்டையில் அச்சிடப்படும், படிவம் கேட்பது போல.';

  @override
  String get footerName => 'பெயர்';

  @override
  String get footerNameHint => 'தேதி மட்டும் வேண்டுமெனில் காலியாக விடவும்';

  @override
  String get footerAddDate => 'இன்றைய தேதியைச் சேர்';

  @override
  String get footerBandNote =>
      'இந்த வரி படத்தின் கீழ் 6 mm பட்டையில் இருக்கும்; படம் நீங்கள் தேர்ந்தெடுத்த அச்சு அளவிலேயே இருக்கும்.';

  @override
  String get footerLatinOnly =>
      'அச்சிடப்படும் அடிக்குறிப்பு லத்தீன் எழுத்துகளை மட்டுமே ஏற்கும். சரியாக அச்சிட, பெயரை ஆங்கில எழுத்துகளில் (A–Z) தட்டச்சு செய்யவும்.';

  @override
  String presetName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'full': 'முழுத் தரம்',
      'a4pdf': 'A4 PDF (அச்சிடத் தயார்)',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String presetHint(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'a4pdf':
          'ஒவ்வொரு ஸ்கேனும் ஒரு A4 பக்கத்தில்; அடையாள அட்டையின் முன்னும் பின்னும் அட்டை அளவில், நகல் போல.',
      'other': 'அச்சிடவும் பதிவுகளுக்கும் சிறந்தது.',
    });
    return '$_temp0';
  }

  @override
  String get exportExporting => 'ஏற்றுமதி செய்கிறது';

  @override
  String get exportReadyTitle => 'பகிரத் தயார்';

  @override
  String get exportLeavesUnencrypted =>
      'பகிரும்போது மறையாக்கம் இல்லாமல் வால்ட்டை விட்டு வெளியேறும்';

  @override
  String get exportKeptSevenDays => '7 நாட்கள் வைக்கப்படும்';

  @override
  String get exportStageChecking => 'கோரிக்கையைச் சரிபார்க்கிறது…';

  @override
  String get exportStagePages => 'பக்கங்களைத் தேடுகிறது…';

  @override
  String get exportStagePreparing => 'மறைவிலக்கித் தயாரிக்கிறது…';

  @override
  String get exportStageSizing => 'சரியான அளவைத் தேடுகிறது…';

  @override
  String get exportStageEncoding => 'குறியாக்குகிறது…';

  @override
  String get exportStageSealing => 'முடிவை சீல் செய்கிறது…';

  @override
  String get exportStageRecording => 'பதிவு செய்கிறது…';

  @override
  String get settingsSecurity => 'பாதுகாப்பு';

  @override
  String settingsModifiedDevice(String signals) {
    return 'இந்தச் சாதனத்தில் மாற்றங்களின் அறிகுறிகள் உள்ளன ($signals). பாதிக்கப்பட்ட சாதனத்தில் திறந்த வால்ட்டைப் பாதுகாக்க முடியாது.';
  }

  @override
  String get settingsDevKeysTitle => 'மேம்பாட்டு பில்ட்: மென்பொருள் கீகள்';

  @override
  String get settingsDevKeysBody =>
      'கீகள் மென்பொருளில் உங்கள் PIN-இலிருந்து உருவாகின்றன. தரவு மறையாக்கப்பட்டுள்ளது, ஆனால் திருடப்பட்ட தரவுத்தளத்தை ஆஃப்லைனில் உடைக்கலாம். Keystore அடிப்படையிலான பில்ட் இந்த அபாயத்தை நீக்குகிறது.';

  @override
  String get settingsHardwareKeysTitle => 'வன்பொருள் பாதுகாப்பு கீகள்';

  @override
  String get settingsHardwareKeysBody =>
      'உங்கள் மாஸ்டர் கீ இந்தச் சாதனத்தின் பாதுகாப்பான வன்பொருளுடனும் உங்கள் PIN-உடனும் பிணைக்கப்பட்டுள்ளது.';

  @override
  String get settingsAutoLock => 'தானியங்கு பூட்டு';

  @override
  String get settingsAutoLockScreenOff =>
      'ஃபோனின் திரை அணைந்தவுடன் பூட்டப்படும்';

  @override
  String get settingsRotateKeys => 'மறையாக்க கீகளை மாற்று';

  @override
  String get settingsRotateKeysIdle =>
      'புதிய மாஸ்டர் கீ; ஒவ்வொரு கோப்பும் அதில் மீண்டும் மூடப்படும்';

  @override
  String settingsRotateKeysRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'கோப்புகள் புதிய கீயில் மூடப்படுகின்றன: $count மீதமுள்ளன. இதற்கிடையில் வால்ட்டைப் பயன்படுத்தலாம்.',
    );
    return '$_temp0';
  }

  @override
  String get settingsLockNow => 'இப்போது பூட்டு';

  @override
  String get settingsStorage => 'சேமிப்பகம்';

  @override
  String get settingsAbout => 'பற்றி';

  @override
  String settingsDevice(String id) {
    return 'சாதனம் $id';
  }

  @override
  String get settingsLicenses => 'திறந்த மூல உரிமங்கள்';

  @override
  String get settingsPrivacyNote =>
      'dokki எந்தச் சேவையகத்தையும் இயக்குவதில்லை, எந்தத் தரவையும் சேகரிப்பதில்லை. நீங்கள் Google Drive-ஐ இணைக்கும் வரை எதுவும் இந்த ஃபோனை விட்டு வெளியேறாது, அப்போதும் மறையாக்கப்பட்ட வடிவில் மட்டுமே.';

  @override
  String get storageMeasuring => 'அளவிடுகிறது…';

  @override
  String get storageVault => 'வால்ட் சேமிப்பகம்';

  @override
  String storageBreakdown(
    String documents,
    String thumbnails,
    String exports,
    String sync,
  ) {
    return 'ஆவணங்கள் $documents · சிறுபடங்கள் $thumbnails · ஏற்றுமதிகள் $exports · ஒத்திசைவு $sync';
  }

  @override
  String storageTotal(String total) {
    return 'மொத்தம் $total';
  }

  @override
  String storageTotalFree(String total, String free) {
    return 'மொத்தம் $total · $free காலி';
  }

  @override
  String get storageNearlyFull =>
      'சேமிப்பகம் கிட்டத்தட்ட நிரம்பிவிட்டது. முதலில் சிறுபடங்கள் சிறிதாகும்; இடம் கிடைக்கும் வரை புதிய இறக்குமதிகள் நிற்கும்.';

  @override
  String get syncTitle => 'ஒத்திசைவு';

  @override
  String get syncConnect => 'Google Drive-ஐ இணை';

  @override
  String get syncConnectBody =>
      'உங்கள் சொந்த Drive-க்கு மறையாக்கப்பட்ட ஒத்திசைவு. அனைத்தும் இந்தச் சாதனத்திலிருந்து ஏற்கனவே சீல் செய்யப்பட்டே வெளியேறும் — Google-க்கு மறையாக்கப்பட்ட தரவு மட்டுமே தெரியும், உள்ளடக்கம் ஒருபோதும் இல்லை.';

  @override
  String get syncConnected => 'Google Drive இணைக்கப்பட்டது';

  @override
  String get syncSyncing => 'ஒத்திசைக்கிறது…';

  @override
  String syncPendingConflicts(int pending, int conflicts) {
    return '$pending நிலுவையில் · $conflicts முரண்பாடுகள்';
  }

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நிலுவையில்',
    );
    return '$_temp0';
  }

  @override
  String syncConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'பார்க்க $count முரண்பாடுகள்',
      one: 'பார்க்க 1 முரண்பாடு',
    );
    return '$_temp0';
  }

  @override
  String get syncWaitingFirst => 'முதல் ஒத்திசைவுக்குக் காத்திருக்கிறது';

  @override
  String syncUpToDate(String when) {
    return 'புதுப்பித்த நிலையில் · கடைசி ஒத்திசைவு $when';
  }

  @override
  String get syncKeysRotatedTitle => 'வேறொரு சாதனத்தில் கீகள் மாற்றப்பட்டன';

  @override
  String get syncKeysRotatedBody =>
      'இந்த ஃபோனின் கீகளைப் புதுப்பிக்க உங்கள் PIN மற்றும் மீட்புக் கடவுச்சொற்றொடரை உள்ளிடவும். அதுவரை ஒத்திசைவு காத்திருக்கும்.';

  @override
  String get syncNow => 'இப்போது ஒத்திசை';

  @override
  String get syncNowBody => 'ஒவ்வொரு மாற்றத்தையும் உடனே பதிவேற்றுகிறது.';

  @override
  String get syncDisconnect => 'துண்டி';

  @override
  String get syncDisconnectBody =>
      'Drive-இல் சீல் செய்யப்பட்ட தரவு இருக்கும்; இந்தச் சாதனம் ஒத்திசைப்பதை நிறுத்தும்.';

  @override
  String get keysFieldPassphrase => 'மீட்புக் கடவுச்சொற்றொடர்';

  @override
  String get mergeKeysTitle => 'மறையாக்க கீகளைப் புதுப்பி';

  @override
  String get mergeKeysBody =>
      'வேறொரு சாதனம் வால்ட்டின் கீகளை மாற்றியது. உங்கள் மீட்புக் கடவுச்சொற்றொடர் Drive-இலிருந்து புதிய கீகளைத் திறக்கும்; உங்கள் ஃபோனின் பூட்டு அவற்றை இந்த ஃபோனில் சீல் செய்யும். அதுவரை எதுவும் பதிவிறக்கப்படவோ மாற்றப்படவோ இல்லை.';

  @override
  String get mergeKeysUpToDate => 'கீகள் ஏற்கனவே புதுப்பித்த நிலையில் இருந்தன.';

  @override
  String get mergeKeysUpdated =>
      'கீகள் புதுப்பிக்கப்பட்டன. ஒத்திசைவு தொடர்கிறது.';

  @override
  String get mergeKeysUpdating => 'புதுப்பிக்கிறது…';

  @override
  String get mergeKeysUpdate => 'கீகளைப் புதுப்பி';

  @override
  String get mergeKeysNotNow => 'இப்போது வேண்டாம்';

  @override
  String get rotateKeysBody =>
      'ஒரு புதிய மாஸ்டர் கீ உருவாகி, வால்ட் உடனே அதற்கு மாறும். பின்னர் உங்கள் கோப்புகள் பின்னணியில் அதில் மீண்டும் மூடப்படும் (அவற்றின் உள்ளடக்கம் மீண்டும் மறையாக்கப்படாது); அது முடியும் வரை பழைய கீ வேலை செய்யும். முதலில் உங்கள் மீட்புக் கடவுச்சொற்றொடர் சரிபார்க்கப்படும்.';

  @override
  String get rotateKeysDone =>
      'கீகள் மாற்றப்பட்டன. கோப்புகள் பின்னணியில் மீண்டும் மூடப்படுகின்றன.';

  @override
  String get rotateKeysRotating => 'மாற்றுகிறது…';

  @override
  String get rotateKeysRotate => 'கீகளை மாற்று';
}
