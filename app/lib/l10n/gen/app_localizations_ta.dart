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
      'இந்த ஃபோனில் உள்ள வால்ட் dokki-இன் மேம்பாட்டுப் பதிப்பால் உருவாக்கப்பட்டது, அது பாதுகாப்பான வன்பொருளைப் பயன்படுத்தாது. வெளியிடப்பட்ட ஆப் அதைத் திறக்காது. புதிதாகத் தொடங்க Android அமைப்புகளில் dokki சேமிப்பகத்தை அழிக்கவும், அல்லது உங்கள் Google Drive காப்புப்பிரதியிலிருந்து மீட்டெடுக்கவும்.';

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
  String get onboardingLookingForBackup =>
      'Google Drive-இல் காப்புப்பிரதியைத் தேடுகிறது…';

  @override
  String get onboardingRestoreMyVault => 'என் கோப்புகளைத் திரும்பப் பெறு';

  @override
  String get onboardingContinueWithGoogle => 'Google மூலம் தொடரவும்';

  @override
  String get onboardingGoogleNote =>
      'அனைத்தும் மறையாக்கப்பட்டு உங்கள் சொந்த Google Drive-இல் காப்புப்பிரதி எடுக்கப்படும். அதே கணக்கு எந்த ஃபோனிலும் எல்லாவற்றையும் திரும்பக் கொண்டுவரும், எனவே அந்தக் கணக்கைப் பாதுகாப்பாக வைத்திருங்கள்.';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return 'உங்கள் கோப்புகளின் காப்புப்பிரதி $account இல் உள்ளது, $date முதல்.';
  }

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
  String get restoringTitle => 'Drive-இலிருந்து மீட்டெடுக்கிறது…';

  @override
  String get restoringSubtitle =>
      'உள்நுழைகிறது, சீல் செய்யப்பட்ட கீரிங்கைப் பெறுகிறது, உங்கள் கீயைத் திறக்கிறது.';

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
      'உங்கள் வால்ட்டை மீண்டும் திறக்க Google மூலம் தொடரவும்.';

  @override
  String get failureBiometricChangedTitle => 'பயோமெட்ரிக் மாறியது';

  @override
  String get failureBiometricChangedDetail =>
      'இந்த ஃபோனின் பாதுகாப்பு அமைப்புகள் மாறியதால் dokki-இன் கீ அகற்றப்பட்டது. மீண்டும் அமைக்க Google மூலம் தொடரவும்.';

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
      'வேறொரு ஃபோனில் உள்ள பழைய dokki கீகளை மாற்றியது. தொடர, அமைப்புகளில் அந்த வால்ட்டின் PIN-ஐ உள்ளிடவும்.';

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
  String get failureNobodyInPictureTitle =>
      'இந்தப் படத்தில் யாரையும் கண்டறிய முடியவில்லை';

  @override
  String get failureNobodyInPictureDetail =>
      'பின்னணிக்கு, நபரின் முகமும் தோள்களும் தெரியும் படம் தேவை.';

  @override
  String get failureSyncAuthRequiredTitle => 'மீண்டும் உள்நுழையவும்';

  @override
  String get failureSyncAuthRequiredDetail =>
      'Google Drive அணுகல் காலாவதியானது.';

  @override
  String get failureSwitchFilesTitle => 'சில கோப்புகள் Drive-இல் மட்டுமே உள்ளன';

  @override
  String get failureSwitchFilesDetail =>
      'இப்போது காப்புப்பிரதி எடு என்பதைத் தட்டி, அவை இந்த ஃபோனில் பதிவிறங்கட்டும், பிறகு கணக்கை மாற்றுங்கள்.';

  @override
  String get failureSwitchOtherVaultTitle =>
      'அந்தக் கணக்கில் வேறு வால்ட் உள்ளது';

  @override
  String get failureSwitchOtherVaultDetail =>
      'அது ஏற்கனவே வேறொரு dokki வால்ட்டைக் காப்புப்பிரதி எடுக்கிறது. இரண்டும் கலக்காமல் இருக்க வேறு கணக்கைத் தேர்ந்தெடுங்கள்.';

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
  String get failureWrongPassphraseTitle => 'தவறான PIN';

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
      'photo': 'படங்கள்',
      'id': 'அடையாள அட்டைகள்',
      'signature': 'கையொப்பம்',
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
          'கட்டைவிரலில் மை தடவி வெள்ளைத் தாளில் அழுத்துங்கள், பிறகு நல்ல வெளிச்சத்தில் நேர் மேலிருந்து புகைப்படம் எடுங்கள். திருத்து → வடிகட்டி → கூர்மையாக்கு ரேகையைத் தெளிவாக்கும்.',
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
      'புகைப்படம், அடையாள அட்டை அல்லது ஆவணத்தைச் சேர்க்க + ஐத் தட்டவும். வந்தவுடனே எல்லாம் மறையாக்கப்படும்.';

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
  String get homeFilterAll => 'அனைத்தும்';

  @override
  String get commonClear => 'அழி';

  @override
  String get commonRetry => 'மீண்டும் முயல்';

  @override
  String get sourceCamera => 'கேமரா';

  @override
  String get sourceGallery => 'கேலரி';

  @override
  String get sourcePdf => 'PDF';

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
      'இந்த ஃபோனின் திரைப் பூட்டு மாறியதால், dokki-இன் கீயை Android அகற்றியது. உங்கள் காப்புப்பிரதி உள்ள Google கணக்கு மூலம் தொடரவும், எல்லாம் மீண்டும் திறக்கும்.';

  @override
  String get unlockReasonUser =>
      'கைரேகை, முகம் அல்லது திரைப் பூட்டால் திறக்கும் வரை உங்கள் ஆவணங்கள் சீல் செய்யப்பட்டிருக்கும்.';

  @override
  String get unlockReasonPlatform => 'ஃபோன் பூட்டப்பட்டபோது பூட்டப்பட்டது.';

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
      other: '$count நிமி. முன்',
      one: '1 நிமி. முன்',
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
  String get detailRemove => 'அகற்று';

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
  String get detailSectionDetails => 'விவரங்கள்';

  @override
  String get detailSectionPages => 'பக்கங்கள்';

  @override
  String get detailSectionRecentExports => 'சமீபத்திய ஏற்றுமதிகள்';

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
  String get editToolFilter => 'வடிகட்டி';

  @override
  String get editToolBackdrop => 'பின்னணி';

  @override
  String adjustTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'brightness': 'பிரகாசம்',
      'contrast': 'மாறுபாடு',
      'exposure': 'வெளிப்பாடு',
      'highlights': 'ஹைலைட்ஸ்',
      'shadows': 'நிழல்கள்',
      'color': 'நிறம்',
      'warmth': 'வெதுவெதுப்பு',
      'sharpness': 'கூர்மை',
      'other': 'சரிசெய்',
    });
    return '$_temp0';
  }

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'original': 'அசல்',
      'magicColor': 'மேஜிக் கலர்',
      'magicCard': 'மேஜிக் கலர்',
      'noShadow': 'நிழல் இல்லாமல்',
      'lighten': 'ஒளிரச் செய்',
      'grayscale': 'கிரேஸ்கேல்',
      'blackAndWhite': 'கருப்பு வெள்ளை',
      'boldPrint': 'அழுத்தமான அச்சு',
      'inkSaver': 'மை சேமிப்பு',
      'cleanInk': 'தெளிவான மை',
      'blackInk': 'கருப்பு மை',
      'blueInk': 'நீல மை',
      'sharpen': 'கூர்மையாக்கு',
      'auto': 'தானியங்கு',
      'bright': 'பிரகாசம்',
      'vivid': 'அடர் நிறம்',
      'crisp': 'தெளிவு',
      'warm': 'வெதுவெதுப்பு',
      'cool': 'குளிர்ச்சி',
      'monochrome': 'கருப்பு வெள்ளை',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String editUseOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'அனைத்து $count பக்கங்களிலும் இடு',
    );
    return '$_temp0';
  }

  @override
  String get editUseOnBothSides => 'இரு பக்கங்களிலும் இடு';

  @override
  String editOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'அனைத்து $count பக்கங்களிலும் உள்ளது',
    );
    return '$_temp0';
  }

  @override
  String get editOnBothSides => 'இரு பக்கங்களிலும் உள்ளது';

  @override
  String get editBefore => 'முன்பு';

  @override
  String get editBeforeHint =>
      'படம் முன்பு எப்படி இருந்தது என்று பார்க்க அழுத்திப் பிடிக்கவும்';

  @override
  String get editBackdropSubtitle =>
      'நபரைக் கண்டறிந்து, அவருக்குப் பின்னால் உள்ள அனைத்தையும் நீக்கி, அந்த இடத்தில் நீங்கள் தேர்ந்தெடுத்த நிறத்தை நிரப்புகிறது. இது ஃபோனிலேயே இயங்குகிறது; புகைப்படம் எங்கும் பதிவேற்றப்படாது.';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'வெளிர் நீலம்',
      'white': 'வெள்ளை',
      'offWhite': 'மங்கிய வெள்ளை',
      'grey': 'சாம்பல்',
      'red': 'சிவப்பு',
      'own': 'உங்கள் நிறம்',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get backdropTouchUp => 'அழி அல்லது மீட்டெடு';

  @override
  String get backdropRemove => 'நீக்கு';

  @override
  String get backdropWorking => 'நபரைக் கண்டறிகிறது…';

  @override
  String get brushErase => 'அழி';

  @override
  String get brushRestore => 'மீட்டெடு';

  @override
  String get brushSize => 'பிரஷ் அளவு';

  @override
  String get brushWhole => 'முழுப் படத்தையும் காட்டு';

  @override
  String get brushEraseHint =>
      'நீக்க வேண்டியதன் மேல் விரலால் தடவவும். இரண்டு விரல்களால் பெரிதாக்கவும்.';

  @override
  String get brushRestoreHint =>
      'விடுபட்டதன் மேல் விரலால் தடவவும்: அது மங்கலாகத் தெரியும். இரண்டு விரல்களால் பெரிதாக்கவும்.';

  @override
  String get eraserAll => 'எல்லாம்';

  @override
  String get eraserAllHint =>
      'நீக்க வேண்டியதன் மேல் விரலால் தடவவும்: அங்கே சுத்தமான தாள் வரும். இரண்டு விரல்களால் பெரிதாக்கவும்.';

  @override
  String get eraserStains => 'கறை மட்டும்';

  @override
  String get eraserStainsHint =>
      'கறை மேல் விரலால் தடவவும்: எழுத்து அப்படியே இருக்கும், மற்றது சுத்தமாகும். இரண்டு விரல்களால் பெரிதாக்கவும்.';

  @override
  String get editChipRotated => 'சுழற்றப்பட்டது';

  @override
  String get editChipCropped => 'செதுக்கப்பட்டது';

  @override
  String get editChipStraightened => 'நேராக்கப்பட்டது';

  @override
  String editChipBackdrop(String color) {
    return 'பின்னணி: $color';
  }

  @override
  String get editChipTouchedUp => 'கட்அவுட் சரிசெய்யப்பட்டது';

  @override
  String get editSaving => 'சேமிக்கிறது…';

  @override
  String editSavingOf(int done, int total) {
    return '$total-இல் $done சேமிக்கிறது…';
  }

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
      'impression': 'ரேகை 30 × 30',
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
      'adjust': 'சரிசெய்தல்கள்',
      'erase': 'அழிப்பு',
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
  String downloadsSavedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கோப்புகள் பதிவிறக்கங்களில் சேமிக்கப்பட்டன',
    );
    return '$_temp0';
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
  String get exportImagesTitle => 'தனித்தனி படங்கள்';

  @override
  String get exportImagesHintSides =>
      'முன்பக்கமும் பின்பக்கமும் இரண்டு JPG கோப்புகளாக, சுருக்கப்பட்டு, அசல் அளவில்.';

  @override
  String exportImagesHintPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count பக்கங்கள் $count JPG கோப்புகளாக, சுருக்கப்பட்டு, அசல் அளவில்.',
    );
    return '$_temp0';
  }

  @override
  String exportImagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count படங்கள்',
      one: '1 படம்',
    );
    return '$_temp0';
  }

  @override
  String exportImageOf(int index, int total) {
    return 'படம் $index / $total';
  }

  @override
  String get exportKeepTitle => 'கோப்பை 7 நாட்கள் வை';

  @override
  String get exportKeepSubtitle =>
      'மீண்டும் ஏற்றுமதி செய்யாமல் வரலாற்றிலிருந்து மீண்டும் பகிரவும். இது வால்ட்டில் மறையாக்கப்பட்டு இருக்கும்.';

  @override
  String get exportPagesNone => 'குறைந்தது ஒரு பக்கத்தைத் தேர்ந்தெடுக்கவும்.';

  @override
  String exportPagesOne(int total) {
    return '$total-இல் 1 பக்கம் · JPG அல்லது PDF';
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
      'கீகள் ஃபோனின் பாதுகாப்பான வன்பொருளில் அல்ல, மென்பொருளில் வைக்கப்படுகின்றன. இந்த பில்ட் சோதனைக்கானது, உண்மையான ஆவணங்களுக்கு அல்ல.';

  @override
  String get settingsHardwareKeysTitle => 'வன்பொருள் பாதுகாப்பு கீகள்';

  @override
  String get settingsHardwareKeysBody =>
      'இந்த ஃபோனில் உங்கள் கோப்புகளின் கீ அதன் பாதுகாப்பான வன்பொருளில் உள்ளது; உங்கள் கைரேகை, முகம் அல்லது திரைப் பூட்டால் மட்டுமே திறக்கும்.';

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
  String get settingsStorage => 'சேமிப்பகம்';

  @override
  String get settingsAbout => 'பற்றி';

  @override
  String settingsDevice(String id) {
    return 'சாதனம் $id';
  }

  @override
  String get settingsPrivacyNote =>
      'dokki எந்தச் சேவையகத்தையும் இயக்குவதில்லை: எங்களிடம் எதுவும் வருவதில்லை. நீங்கள் பகிரும்போது அல்லது சேமிக்கும்போது மட்டுமே கோப்புகள் இந்த ஃபோனை விட்டு வெளியேறும், அல்லது மறையாக்கப்பட்டு உங்கள் சொந்த Google Drive-க்குச் செல்லும்.';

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
  String get syncConnect => 'Google Drive-இல் காப்புப்பிரதி எடு';

  @override
  String get syncConnectBody =>
      'அனைத்தின் மறையாக்கப்பட்ட நகல்களும் உங்கள் சொந்த Drive-க்குச் செல்லும். அதே Google கணக்கு எந்த ஃபோனிலும் எல்லாவற்றையும் திரும்பக் கொண்டுவரும்.';

  @override
  String get syncConnected => 'Google Drive இணைக்கப்பட்டது';

  @override
  String get syncSwitchAccount => 'மாற்று';

  @override
  String get syncSwitchTitle => 'வேறு கணக்கில் காப்புப்பிரதி எடுக்கவா?';

  @override
  String syncSwitchBody(String email) {
    return 'காப்புப்பிரதி எடுக்க வேண்டிய Google கணக்கைத் தேர்ந்தெடுங்கள். முழு வால்ட்டும் அங்கு முதலிலிருந்து பதிவேற்றப்படும்; $email இல் உள்ள காப்புப்பிரதி அப்படியே இருக்கும்.';
  }

  @override
  String get syncSwitchBodyUnknown =>
      'காப்புப்பிரதி எடுக்க வேண்டிய Google கணக்கைத் தேர்ந்தெடுங்கள். முழு வால்ட்டும் அங்கு முதலிலிருந்து பதிவேற்றப்படும்; பழைய காப்புப்பிரதி அப்படியே இருக்கும்.';

  @override
  String get syncSwitchChoose => 'கணக்கைத் தேர்ந்தெடு';

  @override
  String syncSwitchedTo(String email) {
    return 'இப்போது $email இல் காப்புப்பிரதி எடுக்கப்படுகிறது';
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
  String get syncKeysRotatedTitle => 'வேறொரு சாதனத்தில் கீகள் மாற்றப்பட்டன';

  @override
  String get syncKeysRotatedBody =>
      'வேறொரு ஃபோனில் உள்ள பழைய dokki இவற்றை மாற்றியது. அந்த வால்ட்டின் PIN-ஐ உள்ளிடவும்; அதுவரை காப்புப்பிரதி காத்திருக்கும்.';

  @override
  String get syncNow => 'இப்போது காப்புப்பிரதி எடு';

  @override
  String get syncDisconnect => 'துண்டி';

  @override
  String get syncDisconnectBody =>
      'Drive-இல் சீல் செய்யப்பட்ட தரவு இருக்கும்; இந்தச் சாதனம் ஒத்திசைப்பதை நிறுத்தும்.';

  @override
  String get mergeKeysTitle => 'மறையாக்க கீகளைப் புதுப்பி';

  @override
  String get mergeKeysBody =>
      'வேறொரு ஃபோன் பழைய dokki மூலம் வால்ட்டின் கீகளை மாற்றியது. அந்த வால்ட்டின் PIN புதிய கீகளைத் திறக்கும்; உங்கள் ஃபோனின் பூட்டு அவற்றை இந்த ஃபோனில் சீல் செய்யும்.';

  @override
  String get mergeKeysUpToDate => 'கீகள் ஏற்கனவே புதுப்பித்த நிலையில் இருந்தன.';

  @override
  String get mergeKeysUpdated =>
      'கீகள் புதுப்பிக்கப்பட்டன. ஒத்திசைவு தொடர்கிறது.';

  @override
  String get mergeKeysUpdate => 'கீகளைப் புதுப்பி';

  @override
  String get mergeKeysNotNow => 'இப்போது வேண்டாம்';

  @override
  String get rotateKeysBody =>
      'ஒரு புதிய மாஸ்டர் கீ உருவாகி, வால்ட் உடனே அதற்கு மாறும். பின்னர் உங்கள் கோப்புகள் பின்னணியில் அதில் மீண்டும் மூடப்படும் (அவற்றின் உள்ளடக்கம் மீண்டும் மறையாக்கப்படாது); அது முடியும் வரை பழைய கீ வேலை செய்யும். முதலில் உங்கள் ஃபோன் அதன் பூட்டைத் திறக்கச் சொல்லும்.';

  @override
  String get rotateKeysDone =>
      'கீகள் மாற்றப்பட்டன. கோப்புகள் பின்னணியில் மீண்டும் மூடப்படுகின்றன.';

  @override
  String get rotateKeysRotating => 'மாற்றுகிறது…';

  @override
  String get rotateKeysRotate => 'கீகளை மாற்று';

  @override
  String scanTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'புகைப்படம் எடு',
      'id': 'அடையாள அட்டையை ஸ்கேன் செய்',
      'signature': 'கையொப்பத்தை ஸ்கேன் செய்',
      'thumbprint': 'கைவிரல் ரேகையை ஸ்கேன் செய்',
      'document': 'ஆவணத்தை ஸ்கேன் செய்',
      'other': 'ஸ்கேன் செய்',
    });
    return '$_temp0';
  }

  @override
  String get scanFindPage => 'கேமராவைப் பக்கத்தை நோக்கிப் பிடியுங்கள்';

  @override
  String scanHoldSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'அட்டை கிடைத்தது. அசையாமல் பிடித்து ஷட்டரைத் தட்டுங்கள்.',
      'other': 'பக்கம் கிடைத்தது. அசையாமல் பிடித்து ஷட்டரைத் தட்டுங்கள்.',
    });
    return '$_temp0';
  }

  @override
  String scanHintFor(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'முகத்தைச் சட்டகத்துக்குள் கொண்டுவந்து ஷட்டரைத் தட்டுங்கள்.',
      'id': 'அட்டையைச் சட்டகத்துக்குள் கொண்டுவாருங்கள்.',
      'signature': 'கையொப்பத்தை அகலமான சட்டகத்துக்குள் கொண்டுவாருங்கள்.',
      'thumbprint': 'பெருவிரல் ரேகையை அகலமான சட்டகத்துக்குள் கொண்டுவாருங்கள்.',
      'document': 'கேமராவைப் பக்கத்தை நோக்கிப் பிடியுங்கள்',
      'other': 'தயாரானதும் ஷட்டரைத் தட்டுங்கள்.',
    });
    return '$_temp0';
  }

  @override
  String get scanElse => 'வேறு ஏதாவதா? மேலே தேர்ந்தெடுங்கள்.';

  @override
  String get scanFrontFirst => 'முதலில் முன்பக்கம், பிறகு பின்பக்கம்.';

  @override
  String get scanBackTitle => 'இப்போது பின்பக்கம்';

  @override
  String get scanBackHint =>
      'அட்டையைத் திருப்பி சட்டகத்துக்குள் கொண்டுவாருங்கள்.';

  @override
  String get scanFrontOnly => 'முன்பக்கம் போதும்';

  @override
  String get scanSeveral => 'பல பக்கங்கள்';

  @override
  String scanNextPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பக்கங்கள் முடிந்தன. அடுத்த பக்கத்தைக் காட்டுங்கள்.',
      one: '1 பக்கம் முடிந்தது. அடுத்த பக்கத்தைக் காட்டுங்கள்.',
    );
    return '$_temp0';
  }

  @override
  String get scanShutter => 'படம் எடு';

  @override
  String get scanTorch => 'ஃபிளாஷ்';

  @override
  String get scanFailed => 'படம் எடுக்க முடியவில்லை. மீண்டும் முயலவும்.';

  @override
  String get scanNoPermissionTitle => 'dokki-க்குக் கேமரா தேவை';

  @override
  String get scanNoPermissionBody =>
      'இங்கே ஸ்கேன் செய்யக் கேமரா அனுமதியை வழங்கவும். படங்கள் நேரடியாக உங்கள் வால்ட்டுக்குச் செல்லும், ஃபோனின் கேலரிக்கு ஒருபோதும் இல்லை. கேலரியிலிருந்தும் படத்தைத் தேர்ந்தெடுக்கலாம்.';

  @override
  String get scanNoCameraTitle => 'கேமரா கிடைக்கவில்லை';

  @override
  String get scanNoCameraBody =>
      'இந்த ஃபோனின் கேமராவைத் திறக்க முடியவில்லை. அதற்குப் பதிலாகக் கேலரியிலிருந்து படத்தைத் தேர்ந்தெடுக்கவும்.';

  @override
  String editorNewTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'புதிய புகைப்படம்',
      'id': 'புதிய அடையாள அட்டை',
      'signature': 'புதிய கையொப்பம்',
      'thumbprint': 'புதிய கைவிரல் ரேகை',
      'document': 'புதிய ஆவணம்',
      'other': 'புதிய உருப்படி',
    });
    return '$_temp0';
  }

  @override
  String editorPreparing(int done, int total) {
    return '$total-இல் $done தயாராகிறது…';
  }

  @override
  String get editorAddingPage => 'பக்கத்தைச் சேர்க்கிறது…';

  @override
  String get editorTracing => 'பக்கத்தின் விளிம்புகளைத் தேடுகிறது…';

  @override
  String get editorHintNew =>
      'சேமி என்பதைத் தட்டும் வரை எதுவும் சேமிக்கப்படாது.';

  @override
  String get editorAddFront => 'முன்பக்கத்தைச் சேர்';

  @override
  String get editorAddBack => 'பின்பக்கத்தைச் சேர்';

  @override
  String get editorAddBefore => 'முன்னால் ஒரு பக்கம் சேர்';

  @override
  String get editorAddAfter => 'பின்னால் ஒரு பக்கம் சேர்';

  @override
  String get editorRemovePage => 'அகற்று';

  @override
  String get editorSaved =>
      'சேமிக்கப்பட்டது. முந்தைய பதிப்புகள் வரலாற்றில் வைக்கப்பட்டுள்ளன.';

  @override
  String get editorSavedNew => 'உங்கள் வால்ட்டில் சேமிக்கப்பட்டது.';

  @override
  String editorSavedPartly(int count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'சேமிக்கப்பட்டது, $count படங்கள் தவிர ($reason).',
      one: 'சேமிக்கப்பட்டது, ஒரு படம் தவிர ($reason).',
    );
    return '$_temp0';
  }

  @override
  String get editorDiscardNewTitle => 'சேமிக்காமல் வெளியேறவா?';

  @override
  String get editorDiscardNewBody =>
      'இதுவரை எதுவும் சேமிக்கப்படவில்லை. படங்கள் நீக்கப்படும்.';

  @override
  String get peopleTitle => 'நபர்கள்';

  @override
  String peopleItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count உருப்படிகள்',
      one: '1 உருப்படி',
      zero: 'இன்னும் எதுவும் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String get peopleAdd => 'நபரைச் சேர்';

  @override
  String get personNewTitle => 'புதிய நபர்';

  @override
  String get personEditTitle => 'நபரைத் திருத்து';

  @override
  String get personPhotoHint =>
      'புகைப்படம் இருந்தால் ஒரே பார்வையில் அடையாளம் காணலாம்';

  @override
  String get personName => 'பெயர்';

  @override
  String get personRelation => 'உறவு (விருப்பத்தேர்வு)';

  @override
  String personRelationName(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {
      'self': 'நான்',
      'spouse': 'வாழ்க்கைத் துணை',
      'mother': 'அம்மா',
      'father': 'அப்பா',
      'son': 'மகன்',
      'daughter': 'மகள்',
      'brother': 'சகோதரன்',
      'sister': 'சகோதரி',
      'other': 'மற்றவை',
    });
    return '$_temp0';
  }

  @override
  String get personBirthDateAdd => 'பிறந்த தேதியைச் சேர்';

  @override
  String get personBirthDate => 'பிறந்த தேதி';

  @override
  String get personCreate => 'நபரைச் சேர்';

  @override
  String get personRemovePhoto => 'புகைப்படத்தை அகற்று';

  @override
  String folderBorn(String date) {
    return 'பிறப்பு $date';
  }

  @override
  String get folderEdit => 'நபரைத் திருத்து';

  @override
  String get folderDelete => 'நபரை நீக்கு';

  @override
  String folderDeleted(String name) {
    return '$name அகற்றப்பட்டார். அவரது உருப்படிகள் உங்கள் வால்ட்டிலேயே உள்ளன.';
  }

  @override
  String folderEmptyTitle(String name) {
    return '$name-க்கு இன்னும் எதுவும் இல்லை';
  }

  @override
  String get folderEmptyMessage =>
      'அவரது அடையாள அட்டைகள், ஆவணங்கள், புகைப்படங்களை இங்கே சேர்க்கவும். இந்தக் கோப்புறையிலிருந்து சேர்ப்பவை எல்லாம் இதிலேயே இருக்கும்.';

  @override
  String get folderGoneTitle => 'இந்த நபர் அகற்றப்பட்டார்';

  @override
  String get folderGoneMessage =>
      'அவரது கோப்புறை நீக்கப்பட்டது, ஒருவேளை வேறொரு சாதனத்தில். அவரது உருப்படிகள் உங்கள் வால்ட்டிலேயே உள்ளன.';

  @override
  String get moveTitle => 'கோப்புறைக்கு நகர்த்து';

  @override
  String get moveBody =>
      'இது யாருடைய கோப்புறையில் இருக்க வேண்டும் எனத் தேர்ந்தெடு.';

  @override
  String moveDone(String name) {
    return '$name-இன் கோப்புறைக்கு நகர்த்தப்பட்டது.';
  }

  @override
  String get moveTakenOut => 'கோப்புறையிலிருந்து வெளியே எடுக்கப்பட்டது.';

  @override
  String get moveOut => 'கோப்புறையிலிருந்து வெளியே எடு';

  @override
  String get detailMoveToFolder => 'கோப்புறைக்கு நகர்த்து';

  @override
  String get restorePinTitle => 'உங்கள் வால்ட் PIN-ஐ உள்ளிடு';

  @override
  String get restorePinBody =>
      'இந்த வால்ட்டை உருவாக்கியபோது நீங்கள் தேர்ந்தெடுத்த ஆறு இலக்க PIN.';

  @override
  String get restoreWrongPin =>
      'இதனால் இந்த வால்ட் திறக்கவில்லை. உங்கள் PIN-ஐச் சரிபார்த்து மீண்டும் முயலவும்.';

  @override
  String get pinUseWords => 'பதிலாக என்னிடம் மீட்புச் சொற்கள் உள்ளன';

  @override
  String get pinUsePin => 'பதிலாக என் வால்ட் PIN-ஐப் பயன்படுத்து';

  @override
  String get pinDelete => 'அழி';

  @override
  String get scanAutoCapture => 'தானியங்கு படமெடுப்பு';

  @override
  String get scanCapturingSoon => 'அசைக்காதீர்கள், படம் எடுக்கப்படுகிறது…';

  @override
  String scanKeepSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'அட்டை கிடைத்தது. ஃபோனை அசையாமல் பிடியுங்கள்.',
      'other': 'பக்கம் கிடைத்தது. ஃபோனை அசையாமல் பிடியுங்கள்.',
    });
    return '$_temp0';
  }

  @override
  String homeGreeting(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'காலை வணக்கம்',
      'afternoon': 'மதிய வணக்கம்',
      'evening': 'மாலை வணக்கம்',
      'other': 'வணக்கம்',
    });
    return '$_temp0';
  }

  @override
  String homeStatusPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நபர்கள்',
      one: '1 நபர்',
    );
    return '$_temp0';
  }

  @override
  String get homeBackupOff => 'காப்புப்பிரதி முடக்கத்தில்';

  @override
  String homeBackedUp(String when) {
    return '$when காப்புப்பிரதி எடுக்கப்பட்டது';
  }

  @override
  String get searchItems => 'உருப்படிகள்';

  @override
  String get failureSafeNothingChanged => 'உங்கள் வால்டில் எதுவும் மாறவில்லை.';

  @override
  String get failureSafeOriginal => 'உங்கள் அசல் கோப்பு அப்படியே உள்ளது.';

  @override
  String get failureSafeOnPhone =>
      'இந்த ஃபோனில் அனைத்தும் இன்னும் பாதுகாப்பாக உள்ளன.';

  @override
  String get failureSafeEncrypted =>
      'உங்கள் ஆவணங்கள் இன்னும் என்க்ரிப்ட் செய்யப்பட்டு பாதுகாப்பாக உள்ளன.';

  @override
  String get commonUndo => 'செயல்தவிர்';

  @override
  String get commonBackToVault => 'உங்கள் வால்டுக்குத் திரும்புக';

  @override
  String get undoPageRemoved => 'பக்கம் அகற்றப்பட்டது';

  @override
  String undoEntryDeleted(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'புகைப்படம் நீக்கப்பட்டது',
      'id': 'அடையாள அட்டை நீக்கப்பட்டது',
      'signature': 'கையொப்பம் நீக்கப்பட்டது',
      'thumbprint': 'கைவிரல் ரேகை நீக்கப்பட்டது',
      'document': 'ஆவணம் நீக்கப்பட்டது',
      'other': 'உருப்படி நீக்கப்பட்டது',
    });
    return '$_temp0';
  }

  @override
  String get exportShareInstead => 'பதிலாகப் பகிர்';

  @override
  String get savedNextAddPerson => 'ஒருவரிடம் சேர்';

  @override
  String get savedNextKit => 'படிவக் கிட்டில் வை';

  @override
  String get editorNoEdges =>
      'பக்கத்தின் விளிம்புகள் கிடைக்கவில்லை. மூலைகளை அமைக்க செதுக்கு என்பதைத் தட்டவும்.';

  @override
  String backupRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count மாற்றங்களின் காப்புப்பிரதி எடுக்கப்படுகிறது…',
      one: '1 மாற்றத்தின் காப்புப்பிரதி எடுக்கப்படுகிறது…',
      zero: 'காப்புப்பிரதி எடுக்கப்படுகிறது…',
    );
    return '$_temp0';
  }

  @override
  String get backupNeedsSignIn =>
      'காப்புப்பிரதி நிறுத்தப்பட்டது: Google-இல் மீண்டும் உள்நுழையவும்';

  @override
  String backupOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ஆஃப்லைன். ஆன்லைனுக்கு வந்ததும் $count மாற்றங்களின் காப்புப்பிரதி எடுக்கப்படும்.',
      one:
          'ஆஃப்லைன். ஆன்லைனுக்கு வந்ததும் 1 மாற்றத்தின் காப்புப்பிரதி எடுக்கப்படும்.',
      zero: 'ஆஃப்லைன். ஆன்லைனுக்கு வந்ததும் காப்புப்பிரதி தொடரும்.',
    );
    return '$_temp0';
  }

  @override
  String get backupDriveFull =>
      'காப்புப்பிரதி நிறுத்தப்பட்டது: உங்கள் Google Drive நிரம்பிவிட்டது';

  @override
  String get backupKeysChanged =>
      'காப்புப்பிரதி நிறுத்தப்பட்டது: இந்த ஃபோனின் கீகளைப் புதுப்பிக்கவும்';

  @override
  String get backupFailed =>
      'கடைசி காப்புப்பிரதி முடியவில்லை. அது மீண்டும் முயலும்.';

  @override
  String backupWaitingFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count மாற்றங்கள் காப்புப்பிரதிக்குக் காத்திருக்கின்றன',
      one: '1 மாற்றம் காப்புப்பிரதிக்குக் காத்திருக்கிறது',
    );
    return '$_temp0';
  }

  @override
  String backupWaiting(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count மாற்றங்கள் நிலுவையில் · கடைசி காப்புப்பிரதி $when',
      one: '1 மாற்றம் நிலுவையில் · கடைசி காப்புப்பிரதி $when',
    );
    return '$_temp0';
  }

  @override
  String get backupNotYet => 'இன்னும் காப்புப்பிரதி எடுக்கப்படவில்லை';

  @override
  String get backupJustNow => 'இப்போதுதான் காப்புப்பிரதி எடுக்கப்பட்டது';

  @override
  String get exportSavesToDownloads =>
      'ஒன்றைத் தட்டினால், கோப்பு நேரடியாகப் பதிவிறக்கங்களில் சேமிக்கப்படும்.';

  @override
  String formSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'photoPassport': 'பாஸ்போர்ட் அளவு, பல படிவங்கள்',
      'photoBank': 'வங்கித் தேர்வுகள்',
      'photoPan': 'பான் கார்டு',
      'photoVisa': 'விசா, 2 × 2 அங்குலம்',
      'photoPostcard': 'அஞ்சலட்டை, 4 × 6 அங்குலம்',
      'signBox': 'பெரும்பாலான படிவங்கள்',
      'signBank': 'வங்கித் தேர்வுகள்',
      'signWide': 'SSC',
      'signPan': 'பான் கார்டு',
      'thumbBox': 'பெரும்பாலான படிவங்கள்',
      'thumbBank': 'வங்கித் தேர்வுகள்',
      'declaration': 'கையால் எழுதிய உறுதிமொழி',
      'custom': 'என் சொந்த அளவு',
      'other': 'படிவ அளவு',
    });
    return '$_temp0';
  }

  @override
  String get exportQuickOriginal => 'அசல் அளவு';

  @override
  String get exportQuickOriginalHint => 'முழுத் தரத்தில் JPG';

  @override
  String get exportQuickPdf => 'A4 PDF';

  @override
  String get exportQuickPrintHint => 'உண்மையான அளவில் அச்சிடத் தயார்';

  @override
  String get exportQuickIdPdfHint =>
      'முன்பக்கமும் பின்பக்கமும் ஒரே பக்கத்தில், நகல் போல';

  @override
  String exportQuickDocPdfHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'எல்லா $count பக்கங்களும் ஒரே கோப்பில்',
      one: 'ஒரு A4 பக்கம்',
    );
    return '$_temp0';
  }

  @override
  String get exportMoreOptions => 'மேலும் விருப்பங்கள்';

  @override
  String get exportFewerOptions => 'குறைவான விருப்பங்கள்';

  @override
  String get exportSavedTitle => 'பதிவிறக்கங்களில் சேமிக்கப்பட்டது';

  @override
  String get exportSavingToDownloads => 'பதிவிறக்கங்களில் சேமிக்கிறது…';

  @override
  String get exportSaveFailed => 'பதிவிறக்கங்களில் சேமிக்க முடியவில்லை';

  @override
  String get exportSaveAgain => 'மீண்டும் சேமிக்கவும்';

  @override
  String get exportInDownloadsUnencrypted =>
      'பதிவிறக்கங்களில் உள்ள நகல் குறியாக்கம் செய்யப்படவில்லை';

  @override
  String get warnPaddedToMinimumSize =>
      'பிக்சல் அளவு கேட்டபடியே உள்ளது. படிவத்தின் குறைந்தபட்ச அளவை எட்ட சில வெற்று பைட்டுகள் சேர்க்கப்பட்டன.';

  @override
  String get tabHome => 'முகப்பு';

  @override
  String get tabPeople => 'நபர்கள்';

  @override
  String get tabFiles => 'கோப்புகள்';

  @override
  String get searchHome => 'ஆவணங்கள், நபர்களைத் தேடு';

  @override
  String get searchFiles => 'கோப்புகளைத் தேடு';

  @override
  String get searchPeople => 'நபர்களைத் தேடு';

  @override
  String get searchSettings => 'அமைப்புகளைத் தேடு';

  @override
  String settingsWords(String setting) {
    String _temp0 = intl.Intl.selectLogic(setting, {
      'profile': 'சுயவிவரம், நான், என் பெயர், என் புகைப்படம், கணக்கு',
      'kit':
          'படிவக் கிட், புகைப்படம், கையொப்பம், பெருவிரல், மதிப்பெண் பட்டியல், பதிவிறக்கு',
      'backup':
          'காப்புப்பிரதி, மீட்டெடு, கூகுள் டிரைவ், கணக்கு, உள்நுழை, புதிய ஃபோன்',
      'phones': 'மற்ற ஃபோன்கள், பழைய ஃபோன், தொலைந்த ஃபோன், சாதனம், அகற்று',
      'language': 'மொழி, மொழிபெயர்ப்பு',
      'sounds': 'ஒலி, சத்தம், மியூட், அணை',
      'share': 'பகிர், ஷேர், நண்பர்கள், அனுப்பு, பிளே ஸ்டோர், இணைப்பு',
      'lock': 'பூட்டு, திற, கடவுச்சொல், பின், கைரேகை, முகம்',
      'keys': 'மறையாக்கம், கீ, பாதுகாப்பு',
      'storage': 'சேமிப்பகம், இடம், அளவு, நினைவகம், காலி',
      'other': 'பற்றி, தனியுரிமை, பதிப்பு, சாதனம், உதவி',
    });
    return '$_temp0';
  }

  @override
  String get settingsProfileAdd =>
      'உங்கள் பெயரையும் புகைப்படத்தையும் சேர்க்கவும்';

  @override
  String get filesSortByName => 'பெயர்படி வரிசைப்படுத்து';

  @override
  String get filesSortNewest => 'புதியவை முதலில்';

  @override
  String addKindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'புகைப்படம்',
      'id': 'அடையாள அட்டை',
      'document': 'ஆவணம்',
      'other': 'உருப்படி',
    });
    return '$_temp0';
  }

  @override
  String get settingsLockRuleTitle => 'ஃபோன் பூட்டப்படும்போது பூட்டப்படும்';

  @override
  String get settingsLockRuleBody =>
      'ஆப்ஸை மாற்றினாலும் dokki-ஐ மூடினாலும் இது திறந்தே இருக்கும். முன்பே பூட்ட, முகப்பில் இப்போது பூட்டு என்பதைத் தட்டவும்.';

  @override
  String get onboardingHeadline => 'எந்தப் படிவமும் தயார்,\nஒரே ஒரு தட்டலில்';

  @override
  String get onboardingPitch =>
      'உங்கள் புகைப்படம், கையொப்பம், பெருவிரல் ரேகை, அடையாள அட்டை, மதிப்பெண் பட்டியல்கள், ஒவ்வொரு படிவமும் கேட்கும் அதே அளவில்.';

  @override
  String get onboardingWelcomeBack => 'மீண்டும் வருக';

  @override
  String get onboardingSigningIn => 'உள்நுழைகிறது…';

  @override
  String get onboardingPreparing => 'dokki தயாராகிறது…';

  @override
  String get onboardingRestoring => 'உங்கள் கோப்புகள் திரும்பி வருகின்றன…';

  @override
  String get onboardingOldBackupNote =>
      'இந்தக் காப்புப்பிரதி பழைய dokki-இல் எடுக்கப்பட்டது. அப்போது நீங்கள் தேர்ந்தெடுத்த PIN இதைத் திறக்கும்.';

  @override
  String get onboardingOtherAccount => 'வேறு Google கணக்கைத் தேர்ந்தெடு';

  @override
  String get setupTitle => 'உங்கள் புகைப்படமும் ஆவணங்களும்';

  @override
  String get setupBody =>
      'படிவங்கள் கேட்பவற்றைச் சேர்க்கவும். அடுத்த முறை ஒரே தட்டு. எதையும் தவிர்த்துப் பின்னர் சேர்க்கலாம்.';

  @override
  String get setupSkip => 'இப்போதைக்குத் தவிர்';

  @override
  String get unlockNoBackup =>
      'அந்தக் கணக்கில் dokki காப்புப்பிரதி எதுவும் இல்லை. உங்கள் காப்புப்பிரதி உள்ள Google கணக்கைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get settingsApp => 'ஆப்';

  @override
  String get settingsSounds => 'ஒலிகள்';

  @override
  String get settingsSoundsBody =>
      'சிறியவை, மென்மையானவை. ஃபோன் சைலண்டில் இருந்தால் இவையும் அமைதியாக இருக்கும்.';

  @override
  String get settingsShareApp => 'dokki-ஐப் பகிர்';

  @override
  String get settingsShareAppBody => 'நண்பருக்கு ஆப் இணைப்பை அனுப்பு';

  @override
  String get syncRestoreNote =>
      'புதிய ஃபோனில் எல்லாவற்றையும் திரும்பப் பெற, இதே Google கணக்கில் உள்நுழையவும். வேறு எதுவும் தேவையில்லை, எனவே இந்தக் கணக்கைப் பாதுகாப்பாக வைத்திருங்கள்.';

  @override
  String get backupPhonesTitle => 'இந்தக் காப்புப்பிரதியில் உள்ள மற்ற ஃபோன்கள்';

  @override
  String backupPhonesNote(int days) {
    return 'நீங்கள் நீக்கும் கோப்புகள் $days நாட்களுக்குப் பிறகு Google Drive-இலிருந்தும் நீக்கப்படும், ஆனால் இங்குள்ள ஒவ்வொரு ஃபோனிலும் அவை நீக்கப்பட்ட பிறகே. இனி நீங்கள் பயன்படுத்தாத ஃபோனை அகற்றுங்கள்.';
  }

  @override
  String backupPhoneLast(String when) {
    return 'கடைசி மாற்றம்: $when';
  }

  @override
  String get backupPhoneRemoveTitle => 'இந்த ஃபோனை அகற்றவா?';

  @override
  String get backupPhoneRemoveBody =>
      'இனி நீங்கள் பயன்படுத்தாத ஃபோனை மட்டும் அகற்றுங்கள். பிறகு நீங்கள் நீக்கும் கோப்புகள் அதற்காகக் காத்திருக்காமல் Google Drive-இலிருந்து நீக்கப்படும். அந்த ஃபோனில் எதுவும் நீக்கப்படாது; அது மீண்டும் காப்புப்பிரதி எடுத்தால் இந்தப் பட்டியலுக்குத் திரும்பும்.';

  @override
  String get backupPhoneRemoved => 'ஃபோன் அகற்றப்பட்டது';

  @override
  String homeHello(String name) {
    return 'வணக்கம், $name';
  }

  @override
  String get homeQuestion => 'இன்று எந்தப் படிவத்தை நிரப்புகிறீர்கள்?';

  @override
  String get homeMe => 'என் பக்கம்';

  @override
  String get homeAddFamily => 'குடும்பத்தினரின் ஆவணங்களும் இங்கேயே';

  @override
  String get homeRecent => 'சமீபத்தியவை';

  @override
  String get toolsTitle => 'கருவிகள்';

  @override
  String toolName(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'ஒரே PDF',
      'sign': 'சுய சான்றொப்பம்',
      'hide': 'விவரம் மறை',
      'named': 'படத்தில் பெயர்',
      'other': 'கருவி',
    });
    return '$_temp0';
  }

  @override
  String toolBody(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'பல ஆவணங்கள் ஒரே கோப்பில்',
      'sign': 'நகலில் உங்கள் கையொப்பம்',
      'hide': 'நகலில் எண்ணை மறைக்கவும்',
      'named': 'தேதியுடன், படிவம் கேட்பது போல்',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get copyOpen => 'நகலில் கையொப்பம் அல்லது குறி இடுக';

  @override
  String get copyOpenBody =>
      'சுய சான்றொப்பம், “Only for KYC”, அல்லது எண் மறைக்கப்பட்டது';

  @override
  String get copyOpenPhoto => 'இதில் பெயர், தேதி அல்லது கையொப்பம்';

  @override
  String get copyOpenPhotoBody => 'சில தேர்வுகள் இவற்றைப் படத்தில் கேட்கின்றன';

  @override
  String get copyPickPapers => 'எந்த ஆவணங்கள்?';

  @override
  String get copyPickPaper => 'எந்த ஆவணம்?';

  @override
  String get copyPickPhoto => 'எந்தப் புகைப்படம்?';

  @override
  String get copyPickOrder => 'வேண்டிய வரிசையில் தட்டவும்.';

  @override
  String copyContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'தொடர்க ($count)',
      zero: 'தொடர்க',
    );
    return '$_temp0';
  }

  @override
  String get copyKept => 'இது நகல் மட்டுமே: அசல் மாறாது';

  @override
  String get copyFileName => 'கோப்பின் பெயர்';

  @override
  String get copySeveral => 'பல ஆவணங்கள்';

  @override
  String copyTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'sign': 'கையொப்பம்',
      'purpose': 'இதற்கு மட்டும்…',
      'hide': 'மறை',
      'add': 'ஆவணம் சேர்',
      'named': 'பெயர், தேதி',
      'under': 'கையொப்பம்',
      'other': 'கருவி',
    });
    return '$_temp0';
  }

  @override
  String copyPurpose(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {
      'kyc': 'KYC',
      'bank': 'வங்கிக் கணக்கு',
      'sim': 'சிம் கார்டு',
      'exam': 'தேர்வுப் படிவம்',
      'job': 'வேலை விண்ணப்பம்',
      'loan': 'கடன்',
      'other': 'மற்றவை',
    });
    return '$_temp0';
  }

  @override
  String get copyPurposeOwn => 'சொந்த வார்த்தைகள்…';

  @override
  String get copyPurposeTitle => 'இந்த நகல் எதற்கு?';

  @override
  String get copyPurposeField => 'நகல் முழுவதும் எழுதப்படும்';

  @override
  String get copyWhichSignature => 'நகலில் எதை இட வேண்டும்?';

  @override
  String get copyOtherSignature => 'வேறு கையொப்பம்';

  @override
  String get copyEditWords => 'வார்த்தைகளை மாற்று';

  @override
  String get copyStampWords => 'கையொப்பத்தின் கீழ்';

  @override
  String get copyNameField => 'முழுப் பெயர்';

  @override
  String get copyNameTitle => 'பெயர், ஆவணங்களில் உள்ளபடி';

  @override
  String get copyNameAdd => 'பெயரைச் சேர்';

  @override
  String get copyNameChange => 'பெயரை மாற்று';

  @override
  String get copyDateChange => 'தேதியை மாற்று';

  @override
  String get copyStampHere => 'இந்தப் பக்கத்தில் கையொப்பம்';

  @override
  String get copyStamp => 'பக்கத்தில் உள்ள கையொப்பம்';

  @override
  String get copyStampHint => 'இழுத்து நகர்த்தவும்';

  @override
  String get copyStampUp => 'மேலே நகர்த்து';

  @override
  String get copyStampDown => 'கீழே நகர்த்து';

  @override
  String get copyStampOff => 'இந்தப் பக்கத்திலிருந்து அகற்று';

  @override
  String get copyHideTitle => 'விவரம் மறை';

  @override
  String get copyHideHint =>
      'யாரும் பார்க்கத் தேவையில்லாததன் மேல் விரலால் வரையவும்: அது நகலிலேயே இருக்காது. இரு விரல்களால் பெரிதாக்கவும்.';

  @override
  String get copyHideDigits => 'முதல் 8 இலக்கங்களை மறை';

  @override
  String get copyHideTap =>
      'குறியிட்ட வரியைத் தட்டி மறைக்கவும், அல்லது எதன் மேலும் விரலால் வரையவும்: அது நகலிலேயே இருக்காது.';

  @override
  String get copyHideRemove => 'இந்தப் பட்டையை அகற்று';

  @override
  String get copyHideDiscard => 'நீங்கள் மறைத்தவை சேமிக்கப்படாது.';

  @override
  String get copyLeaveTitle => 'நகலை எடுக்காமல் வெளியேறவா?';

  @override
  String get closeUpOpen => 'அருகில் பார்க்கவும்';

  @override
  String get closeUpHint =>
      'இரு விரல்களால் அல்லது இருமுறை தட்டிப் பெரிதாக்கவும்';

  @override
  String get intakeTitle => 'dokki-இல் இவ்வாறு சேர்க்கவும்';

  @override
  String intakeWhichPages(int most) {
    String _temp0 = intl.Intl.pluralLogic(
      most,
      locale: localeName,
      other: 'எந்தப் பக்கங்கள்?',
      one: 'எந்தப் பக்கம்?',
    );
    return '$_temp0';
  }

  @override
  String intakeSome(int count, int total) {
    return '$total-இல் $count';
  }

  @override
  String get intakeNone => 'எதுவும் வேண்டாம்';

  @override
  String intakeAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பக்கங்களைச் சேர்',
      one: '1 பக்கத்தைச் சேர்',
    );
    return '$_temp0';
  }

  @override
  String get intakeLocked => 'இந்த PDF பூட்டப்பட்டுள்ளது';

  @override
  String get intakePassword => 'கடவுச்சொல்';

  @override
  String get intakePasswordHint =>
      'இ-ஆதார்: பெயரின் முதல் நான்கு எழுத்துகள் (ஆங்கிலப் பெரிய எழுத்துகளில்), பிறந்த ஆண்டு, எ.கா. RAVI1990.\nஇ-பான்: பிறந்த தேதி, எ.கா. 05081990.';

  @override
  String get intakeWrongPassword => 'இந்தக் கடவுச்சொல்லால் திறக்கவில்லை.';

  @override
  String get intakeOpen => 'திற';

  @override
  String get intakeRefused => 'இந்தக் கோப்பைச் சேர்க்க முடியாது';

  @override
  String intakeProblem(String problem) {
    String _temp0 = intl.Intl.selectLogic(problem, {
      'otherLock':
          'இந்த PDF கடவுச்சொல்லால் திறக்காது; எந்த ஆப் அல்லது சான்றிதழுக்காக உருவாக்கப்பட்டதோ அதனால் மட்டுமே திறக்கும்.',
      'unsupported':
          'dokki படங்களையும் PDF-களையும் ஏற்கும். இது இரண்டும் அல்ல.',
      'unreadable': 'இது சேதமடைந்துள்ளது, அல்லது இந்த ஃபோனுக்கு மிகப் பெரியது.',
      'tooLarge': 'இது 200 MB-க்கு மேல் உள்ளது.',
      'gone':
          'மற்ற ஆப் கோப்பைத் தரவில்லை. முதலில் ஃபோனில் சேமித்து, பின் அங்கிருந்து சேர்க்கவும்.',
      'other': 'இதைப் படிக்க முடியவில்லை. மீண்டும் முயலவும்.',
    });
    return '$_temp0';
  }

  @override
  String get intakeNext => 'புதிய கோப்பு இதற்குப் பின் வரும்.';

  @override
  String get homeAllFiles => 'அனைத்தும்';

  @override
  String get homeBackupTitle => 'காப்புப்பிரதி';

  @override
  String get homeBackupTurnOn =>
      'முடக்கம். உங்கள் Google Drive-இல் நகல் வைக்கத் தட்டவும்.';

  @override
  String get kitTitle => 'படிவக் கிட்';

  @override
  String get kitSeeAll => 'எல்லாம் காண்';

  @override
  String get kitSetUp => 'அமை';

  @override
  String kitOf(String name) {
    return '$name-இன் படிவக் கிட்';
  }

  @override
  String get kitBody =>
      'நீங்கள் இங்கே வைப்பது மட்டுமே படிவங்களுக்குச் செல்லும். ஒவ்வொன்றும் தனிக் கோப்பாகப் பதிவிறங்கும்.';

  @override
  String kitSlotName(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'பாஸ்போர்ட் புகைப்படம்',
      'signature': 'கையொப்பம்',
      'thumb': 'பெருவிரல் ரேகை',
      'id': 'அடையாள அட்டை',
      'marks10': '10ஆம் மதிப்பெண் பட்டியல்',
      'marks12': '12ஆம் மதிப்பெண் பட்டியல்',
      'certificate': 'சான்றிதழ்',
      'other': 'உருப்படி',
    });
    return '$_temp0';
  }

  @override
  String kitSlotShort(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'படம்',
      'signature': 'ஒப்பம்',
      'thumb': 'ரேகை',
      'id': 'அட்டை',
      'marks10': '10ஆம்',
      'marks12': '12ஆம்',
      'certificate': 'சான்றிதழ்',
      'other': 'உருப்படி',
    });
    return '$_temp0';
  }

  @override
  String kitSlotTip(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'வெளிர் நிறச் சுவர் முன், சீரான வெளிச்சத்தில் நிற்கவும்.',
      'signature': 'வெள்ளைத் தாளில் அடர் நிறப் பேனாவால் கையொப்பமிடவும்.',
      'thumb': 'இடது பெருவிரலில் மை தடவி வெள்ளைத் தாளில் அழுத்தவும்.',
      'id': 'ஆதார், பான் அல்லது வாக்காளர் அட்டை, இரு பக்கமும்.',
      'marks10': 'தட்டையாக வைக்கவும். விளிம்புகளை dokki கண்டுபிடிக்கும்.',
      'marks12': 'தட்டையாக வைக்கவும். விளிம்புகளை dokki கண்டுபிடிக்கும்.',
      'certificate': 'பட்டம், சாதி, வருமானம் அல்லது இருப்பிடச் சான்றிதழ்.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String kitBarReady(String name) {
    return '$name: தயார்';
  }

  @override
  String kitBarMissing(String name) {
    return '$name: இன்னும் சேர்க்கவில்லை';
  }

  @override
  String kitProgress(int ready, int total, String next) {
    return '$total-இல் $ready தயார். அடுத்து: $next';
  }

  @override
  String kitReady(int ready, int total) {
    return '$total-இல் $ready தயார்';
  }

  @override
  String get kitComplete => 'படிவத்துக்குத் தேவையான அனைத்தும் தயார்';

  @override
  String get kitPrevious => 'முந்தையது';

  @override
  String get kitNext => 'அடுத்தது';

  @override
  String get kitScan => 'ஸ்கேன் செய்';

  @override
  String get kitChoose => 'தேர்ந்தெடு';

  @override
  String get kitChooseBody => 'உங்கள் படிவங்களுக்கு எது செல்ல வேண்டும்?';

  @override
  String get kitChooseFiles => 'dokki-இல் ஏற்கெனவே உள்ளவை';

  @override
  String get kitChooseAll => 'எல்லாக் கோப்புகளையும் காட்டு';

  @override
  String kitPut(String name) {
    return 'படிவக் கிட்டில் வைக்கப்பட்டது: $name';
  }

  @override
  String get kitChange => 'வேறொன்றைத் தேர்ந்தெடு';

  @override
  String get kitTakeOut => 'கிட்டிலிருந்து எடு';

  @override
  String get kitTakenOut =>
      'கிட்டிலிருந்து எடுக்கப்பட்டது. அது உங்கள் கோப்புகளில் இன்னும் உள்ளது.';

  @override
  String get kitUse => 'என் படிவக் கிட்டில் வை';

  @override
  String kitUseFor(String name) {
    return '$name-இன் படிவக் கிட்டில் வை';
  }

  @override
  String get kitUsed => 'என் படிவக் கிட்டில் உள்ளது';

  @override
  String kitUsedFor(String name) {
    return '$name-இன் படிவக் கிட்டில் உள்ளது';
  }

  @override
  String kitInsteadOf(String name) {
    return '“$name”-க்குப் பதிலாக';
  }

  @override
  String get kitWhichPlace => 'படிவங்களுக்கு இது என்ன?';

  @override
  String kitScanNext(String name) {
    return '$name சேர்';
  }

  @override
  String get kitDownload => 'பதிவிறக்கு';

  @override
  String get kitDownloaded => 'பதிவிறக்கப்பட்டது';

  @override
  String kitDownloadEach(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கோப்புகளைப் பதிவிறக்கு',
      one: '1 கோப்பைப் பதிவிறக்கு',
    );
    return '$_temp0';
  }

  @override
  String kitDownloadingOf(int at, int total) {
    return '$total-இல் $at பதிவிறங்குகிறது';
  }

  @override
  String get kitLimit => 'கோப்பு அளவு';

  @override
  String get kitSizeTitle => 'அளவு';

  @override
  String kitSizeBody(String name) {
    return '$name: உங்கள் படிவம் கேட்பதைத் தேர்ந்தெடுக்கவும். dokki அதை நினைவில் வைக்கும்.';
  }

  @override
  String get kitSizeChange => 'அளவை மாற்று';

  @override
  String get kitSizeOwn => 'என் சொந்த அளவு';

  @override
  String get kitSizeOwnHint => 'எந்த அகலம், உயரம், கோப்பு அளவும்';

  @override
  String get kitSizeUse => 'இந்த அளவைப் பயன்படுத்து';

  @override
  String get kitSizeCheck => 'இந்த எண்ணைச் சரிபார்க்கவும்';

  @override
  String get kitSizeImages => 'JPG, ஒவ்வொரு பக்கத்துக்கும் ஒன்று';

  @override
  String get kitSizeImagesShort => 'JPG';

  @override
  String shareCaption(String url) {
    return 'dokki-இலிருந்து பகிரப்பட்டது: ஒவ்வொரு படிவத்துக்கும் புகைப்படம், கையொப்பம், ஆவணங்கள் தயார். ஆப்பை இங்கே பெறுங்கள்: $url';
  }

  @override
  String shareAppText(String url) {
    return 'என் புகைப்படம், கையொப்பம், பெருவிரல் ரேகை, மதிப்பெண் பட்டியல்கள் dokki-இல் உள்ளன, ஒவ்வொரு படிவமும் கேட்கும் அளவில் தயாராக. நீங்களும் இங்கே பெறுங்கள்: $url';
  }

  @override
  String get nameTitle => 'இது என்ன?';

  @override
  String get nameBody =>
      'இதே பெயரில் சேமிக்கப்படும், பதிவிறக்கப்படும், பகிரப்படும்.';

  @override
  String get nameRead => 'ஆவணத்திலிருந்து படித்தது';

  @override
  String get nameField => 'பெயர்';

  @override
  String nameIdea(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passportPhoto': 'பாஸ்போர்ட் புகைப்படம்',
      'signature': 'கையொப்பம்',
      'leftThumb': 'இடது பெருவிரல்',
      'rightThumb': 'வலது பெருவிரல்',
      'guardianSignature': 'பாதுகாவலர் கையொப்பம்',
      'aadhaar': 'ஆதார்',
      'pan': 'பான் கார்டு',
      'voterId': 'வாக்காளர் அட்டை',
      'drivingLicence': 'ஓட்டுநர் உரிமம்',
      'passport': 'பாஸ்போர்ட்',
      'studentId': 'மாணவர் அட்டை',
      'rationCard': 'ரேஷன் கார்டு',
      'marks10': '10ஆம் வகுப்பு மதிப்பெண் பட்டியல்',
      'marks12': '12ஆம் வகுப்பு மதிப்பெண் பட்டியல்',
      'degree': 'பட்டம்',
      'casteCertificate': 'சாதிச் சான்றிதழ்',
      'incomeCertificate': 'வருமானச் சான்றிதழ்',
      'domicile': 'இருப்பிடச் சான்றிதழ்',
      'birthCertificate': 'பிறப்புச் சான்றிதழ்',
      'experience': 'அனுபவச் சான்றிதழ்',
      'bankPassbook': 'வங்கி பாஸ்புக்',
      'admitCard': 'ஹால் டிக்கெட்',
      'declaration': 'உறுதிமொழி',
      'resume': 'ரெஸ்யூமே',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get scanFrame => 'சட்டகம்';

  @override
  String shotFrameName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'புகைப்படம்',
      'signature': 'கையொப்பம்',
      'thumbprint': 'பெருவிரல்',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get filesPanelTitle => 'என் கோப்புகள்';

  @override
  String get filesGrid => 'கட்டம்';

  @override
  String get filesList => 'பட்டியல்';

  @override
  String get peopleBody => 'அனைவரின் ஆவணங்களும், அவரவர் இடத்தில்.';

  @override
  String get peopleAddHint => 'குடும்பம், நண்பர்கள், யாரும்';

  @override
  String get commonMore => 'மேலும்';

  @override
  String get statPicture => 'படம்';

  @override
  String get statSides => 'பக்கங்கள்';

  @override
  String get statKind => 'வகை';

  @override
  String get statAdded => 'சேர்த்தது';

  @override
  String paperDetail(String kind, String label) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'aadhaar': 'ஆதார் எண்',
      'virtualId': 'விர்ச்சுவல் ஐடி',
      'pan': 'பான்',
      'voterId': 'வாக்காளர் அட்டை எண்',
      'drivingLicence': 'உரிம எண்',
      'passport': 'பாஸ்போர்ட் எண்',
      'ifsc': 'IFSC',
      'birthDate': 'பிறந்த தேதி',
      'issueDate': 'வழங்கிய தேதி',
      'expiryDate': 'காலாவதி தேதி',
      'address': 'முகவரி',
      'name': 'பெயர்',
      'fatherName': 'தந்தையின் பெயர்',
      'motherName': 'தாயின் பெயர்',
      'other': '$label',
    });
    return '$_temp0';
  }

  @override
  String get paperAll => 'முழு உரை';

  @override
  String get paperCopied => 'நகலெடுக்கப்பட்டது';

  @override
  String get paperCopy => 'உரையை நகலெடு';

  @override
  String get paperCopyAll => 'முழு உரையையும் நகலெடு';

  @override
  String get paperTapLine => 'நகலெடுக்க ஒரு வரியைத் தட்டவும்';

  @override
  String get paperReading => 'ஆவணம் படிக்கப்படுகிறது…';

  @override
  String get paperNone => 'அச்சிட்ட ஆங்கில எழுத்துகளோ எண்களோ கிடைக்கவில்லை';

  @override
  String get detailForForms => 'படிவங்களுக்குத் தயார்';

  @override
  String get detailNotes => 'என் குறிப்புகள்';

  @override
  String get detailAddNote => 'குறிப்பைச் சேர்';

  @override
  String get detailNotesHint =>
      'பதிவு எண், காலாவதி தேதி, எந்தப் படிவத்துக்குப் பயன்படுத்தினீர்கள்: இங்கே எழுதி வையுங்கள்.';

  @override
  String kitUpTo(String size) {
    return '$size வரை';
  }

  @override
  String folderAddFor(String name) {
    return '$name-க்குச் சேர்';
  }

  @override
  String get failureOfflineDetail =>
      'உங்கள் இணைய இணைப்பைச் சரிபார்த்து, மீண்டும் முயலவும்.';
}
