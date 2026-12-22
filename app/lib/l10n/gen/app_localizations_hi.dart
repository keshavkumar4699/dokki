// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'dokki';

  @override
  String get bootFailureKeystoreTitle =>
      'यह फ़ोन वॉल्ट को सुरक्षित नहीं रख सकता';

  @override
  String get bootFailureKeystoreBody =>
      'dokki अपनी मास्टर की फ़ोन के सुरक्षित हार्डवेयर (Android Keystore) में रखता है, और इस डिवाइस ने जवाब नहीं दिया। आपके दस्तावेज़ों को कमज़ोर सुरक्षा में रखने के बजाय dokki शुरू नहीं होगा। फ़ोन को रीस्टार्ट करने से कभी-कभी मदद मिलती है; अगर नहीं, तो यह डिवाइस समर्थित नहीं है।';

  @override
  String get bootFailureDevVaultTitle => 'यह वॉल्ट टेस्ट बिल्ड से बना था';

  @override
  String get bootFailureDevVaultBody =>
      'इस फ़ोन का वॉल्ट dokki के डेवलपमेंट वर्ज़न से बना था, जो सुरक्षित हार्डवेयर का उपयोग नहीं करता। रिलीज़ ऐप इसे नहीं खोलेगा। नए सिरे से शुरू करने के लिए Android सेटिंग में dokki का स्टोरेज साफ़ करें, या अपने वॉल्ट पिन से Google Drive बैकअप से रीस्टोर करें।';

  @override
  String get bootFailureUnexpectedTitle => 'dokki शुरू नहीं हो सका';

  @override
  String get bootFailureUnexpectedBody =>
      'ऐप खोलते समय कुछ गड़बड़ हो गई। आपके वॉल्ट में कुछ नहीं बदला है। dokki बंद करके फिर से खोलें।';

  @override
  String get languageTitle => 'भाषा';

  @override
  String get languageFollowPhone => 'फ़ोन की भाषा';

  @override
  String languageFollowPhoneCurrent(String language) {
    return 'फ़ोन की भाषा ($language)';
  }

  @override
  String get languageMachineTranslated =>
      'अंग्रेज़ी के अलावा अन्य अनुवाद मशीन की मदद से किए गए हैं। अगर कुछ अटपटा लगे, तो अंग्रेज़ी शब्दावली को ही सही मानें।';

  @override
  String get commonBack => 'वापस';

  @override
  String get commonContinue => 'आगे बढ़ें';

  @override
  String get commonCopy => 'कॉपी करें';

  @override
  String get onboardingLookingForBackup =>
      'Google Drive में बैकअप ढूँढ रहे हैं…';

  @override
  String get onboardingRestoreMyVault => 'मेरा वॉल्ट रीस्टोर करें';

  @override
  String get onboardingContinueWithGoogle => 'Google के साथ जारी रखें';

  @override
  String get onboardingGoogleNote =>
      'आपका Google खाता तय करता है कि एन्क्रिप्टेड बैकअप कहाँ जाएगा। dokki और Google दोनों को सिर्फ़ एन्क्रिप्टेड डेटा दिखता है।';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return '$account · वॉल्ट $date को बना। इसे आपका वॉल्ट पिन खोलता है।';
  }

  @override
  String get restoreWordsLabel => 'छह शब्द, क्रम से';

  @override
  String get restoreWordsAlwaysEnglish =>
      'ऐप की भाषा कुछ भी हो, ये शब्द अंग्रेज़ी में होते हैं।';

  @override
  String get restoreWordsNext =>
      'आगे, फ़ोन के फ़िंगरप्रिंट, चेहरे या स्क्रीन लॉक से पुष्टि करें कि यह आप ही हैं।';

  @override
  String get restoreNoVault =>
      'इस Google खाते की Drive में कोई dokki वॉल्ट नहीं मिला।';

  @override
  String get restoringTitle => 'Drive से रीस्टोर हो रहा है…';

  @override
  String get restoringSubtitle =>
      'साइन इन हो रहा है, सील की गई कीरिंग ला रहे हैं, आपकी कुंजी खोल रहे हैं।';

  @override
  String get failureInvalidAssetTitle => 'यह काम नहीं हुआ';

  @override
  String get failureInvalidAssetDetail =>
      'आइटम अनुरोध के अनुसार सेव नहीं हो सका।';

  @override
  String get failureCorruptFileTitle => 'फ़ाइल पढ़ी नहीं जा सकती';

  @override
  String get failureCorruptFileDetail =>
      'इस इमेज का डेटा ख़राब है और खोला नहीं जा सकता।';

  @override
  String get failureUnsupportedFormatTitle => 'यह इमेज समर्थित नहीं है';

  @override
  String get failureUnsupportedFormatDetail => 'JPEG, PNG या WebP इमेज चुनें।';

  @override
  String get failureMissingVersionTitle => 'वर्ज़न नहीं मिला';

  @override
  String get failureMissingVersionDetail =>
      'वह वर्ज़न अब इस वॉल्ट में नहीं है।';

  @override
  String get failureBlobNotDownloadedTitle => 'अभी डाउनलोड हो रहा है';

  @override
  String get failureBlobNotDownloadedDetail =>
      'यह दूसरे डिवाइस पर जोड़ा गया था और इसकी फ़ाइल अभी यहाँ नहीं पहुँची है। सिंक करें, फिर दोबारा कोशिश करें।';

  @override
  String get failureVersionNotRematerializableTitle =>
      'यह वर्ज़न दोबारा नहीं बन सकता';

  @override
  String get failureVersionNotRematerializableDetail =>
      'इसके एडिट में एक ऐसा चरण था जिसे दोहराया नहीं जा सकता, इसलिए मूल डेटा नहीं रहा। बाकी वर्ज़न पर कोई असर नहीं है।';

  @override
  String get failureEntryInvariantViolatedTitle => 'यहाँ इसकी अनुमति नहीं है';

  @override
  String get failureEntryInvariantViolatedDetail =>
      'इस बदलाव से आइटम गलत स्थिति में चला जाता।';

  @override
  String get failureEncryptionFailedTitle => 'एन्क्रिप्ट नहीं हो सका';

  @override
  String get failureEncryptionFailedDetail =>
      'कुछ भी सेव नहीं हुआ। फिर से कोशिश करें।';

  @override
  String get failureIntegrityFailedTitle => 'इंटेग्रिटी जाँच विफल';

  @override
  String get failureIntegrityFailedDetail =>
      'यह फ़ाइल dokki के बाहर बदली गई थी और दिखाई नहीं जाएगी।';

  @override
  String get failureDecryptionFailedTitle => 'डिक्रिप्ट नहीं हो सका';

  @override
  String get failureDecryptionFailedDetail =>
      'वॉल्ट की कुंजी यह फ़ाइल नहीं खोल सकती।';

  @override
  String get failureVaultLockedTitle => 'वॉल्ट लॉक है';

  @override
  String get failureVaultLockedDetail => 'जारी रखने के लिए अनलॉक करें।';

  @override
  String get failureKeystoreInvalidatedTitle => 'डिवाइस की कुंजी रीसेट हो गई';

  @override
  String get failureKeystoreInvalidatedDetail =>
      'पहुँच वापस पाने के लिए अपना वॉल्ट पिन डालें।';

  @override
  String get failureBiometricChangedTitle => 'बायोमेट्रिक बदल गया';

  @override
  String get failureBiometricChangedDetail =>
      'इस फ़ोन की सुरक्षा सेटिंग बदल गई, जिससे dokki की कुंजी हट गई। अपना वॉल्ट पिन डालें।';

  @override
  String get failureNoDeviceLockTitle => 'पहले स्क्रीन लॉक लगाएँ';

  @override
  String get failureNoDeviceLockDetail =>
      'कुंजियों की सुरक्षा के लिए dokki को डिवाइस का PIN, पैटर्न या पासवर्ड चाहिए।';

  @override
  String get failureHardwareFailureTitle => 'सुरक्षित हार्डवेयर उपलब्ध नहीं';

  @override
  String get failureHardwareFailureDetail =>
      'यह डिवाइस अभी वॉल्ट अनलॉक नहीं कर सकता।';

  @override
  String get failureKeyRotationFailedTitle => 'कुंजी बदलना पूरा नहीं हुआ';

  @override
  String get failureKeyRotationFailedDetail =>
      'आपका डेटा पिछली कुंजी से अब भी पढ़ा जा सकता है।';

  @override
  String get failureKeyEpochUnknownTitle => 'दूसरे डिवाइस पर कुंजियाँ बदली गईं';

  @override
  String get failureKeyEpochUnknownDetail =>
      'इस फ़ोन की कुंजियाँ अपडेट करने के लिए सेटिंग → सिंक में अपना वॉल्ट पिन डालें।';

  @override
  String get failureInsufficientStorageTitle => 'पर्याप्त जगह नहीं';

  @override
  String get failureInsufficientStorageDetail =>
      'इस डिवाइस पर जगह खाली करें, फिर दोबारा कोशिश करें।';

  @override
  String get failureStorageIoTitle => 'स्टोरेज त्रुटि';

  @override
  String get failureStorageIoDetail => 'फ़ाइल लिखी या पढ़ी नहीं जा सकी।';

  @override
  String get failureDatabaseTitle => 'डेटाबेस त्रुटि';

  @override
  String get failureDatabaseDetail => 'बदलाव दर्ज नहीं हुआ।';

  @override
  String get failureMigrationFailedTitle => 'अपग्रेड विफल';

  @override
  String get failureMigrationFailedDetail =>
      'वॉल्ट डेटाबेस अपग्रेड नहीं हो सका। कुछ भी नहीं खोया।';

  @override
  String get failureInvalidExportDimensionsTitle => 'एक्सपोर्ट का आकार गलत है';

  @override
  String get failureInvalidExportDimensionsDetail =>
      'चौड़ाई, ऊँचाई और मार्जिन जाँचें।';

  @override
  String get failureSizeUnattainableTitle => 'फ़ाइल उस आकार तक नहीं पहुँच सकती';

  @override
  String get failureSizeUnattainableDetail =>
      'सबसे कम क्वालिटी पर भी नतीजा सीमा से बड़ा है। छोटा करने की अनुमति दें या सीमा बढ़ाएँ।';

  @override
  String get failurePdfGenerationFailedTitle => 'PDF नहीं बन सका';

  @override
  String get failurePdfGenerationFailedDetail => 'एक पेज रेंडर नहीं हो सका।';

  @override
  String get failureImageProcessingFailedTitle => 'एडिट विफल';

  @override
  String get failureImageProcessingFailedDetail =>
      'इमेज पर बदलाव लागू नहीं हो सका। कुछ भी नहीं बदला।';

  @override
  String get failureSyncAuthRequiredTitle => 'फिर से साइन इन करें';

  @override
  String get failureSyncAuthRequiredDetail =>
      'Google Drive की पहुँच की अवधि समाप्त हो गई।';

  @override
  String get failureSwitchFilesTitle => 'कुछ फ़ाइलें सिर्फ़ Drive में हैं';

  @override
  String get failureSwitchFilesDetail =>
      'अभी सिंक करें दबाएँ और उन्हें इस फ़ोन पर डाउनलोड होने दें, फिर अकाउंट बदलें।';

  @override
  String get failureSwitchOtherVaultTitle => 'उस अकाउंट में दूसरा वॉल्ट है';

  @override
  String get failureSwitchOtherVaultDetail =>
      'वह पहले से किसी दूसरे dokki वॉल्ट का बैकअप रखता है। कोई और अकाउंट चुनें ताकि दोनों आपस में न मिलें।';

  @override
  String get failureSyncTransportTitle => 'नेटवर्क समस्या';

  @override
  String get failureSyncTransportDetail =>
      'ऑनलाइन वापस आने पर सिंक फिर से शुरू होगा।';

  @override
  String get failureCloudRateLimitedTitle => 'धीमा किया जा रहा है';

  @override
  String get failureCloudRateLimitedDetail =>
      'Google Drive ने रुकने को कहा। सिंक अपने आप दोबारा कोशिश करेगा।';

  @override
  String get failureCloudQuotaExceededTitle => 'Drive भर गई है';

  @override
  String get failureCloudQuotaExceededDetail =>
      'Google Drive में जगह खाली होने तक अपलोड रुके हैं।';

  @override
  String get failureRemoteObjectMissingTitle => 'Drive में नहीं मिला';

  @override
  String get failureRemoteObjectMissingDetail =>
      'एक सिंक की गई फ़ाइल Drive से हटा दी गई थी। उसे फिर से अपलोड किया जाएगा।';

  @override
  String get failureRemoteObjectTamperedTitle => 'Drive फ़ाइल अस्वीकार';

  @override
  String get failureRemoteObjectTamperedDetail =>
      'एक सिंक की गई फ़ाइल इंटेग्रिटी जाँच में विफल रही और अलग कर दी गई।';

  @override
  String get failureVersionConflictTitle => 'दो डिवाइस पर एडिट हुआ';

  @override
  String get failureVersionConflictDetail =>
      'दोनों वर्ज़न रखे गए हैं। चुनें कि कौन-सा दिखाना है।';

  @override
  String get failureSyncRequiresUpgradeTitle => 'dokki अपडेट करें';

  @override
  String get failureSyncRequiresUpgradeDetail =>
      'दूसरे डिवाइस ने ऐसा डेटा लिखा है जिसे यह वर्ज़न अभी नहीं पढ़ सकता।';

  @override
  String get failureCancelledTitle => 'रद्द किया गया';

  @override
  String get failureCancelledDetail => 'कुछ भी नहीं बदला।';

  @override
  String get failureInterruptedTitle => 'बीच में रुक गया';

  @override
  String get failureInterruptedDetail => 'यह अपने आप फिर से शुरू होगा।';

  @override
  String get failureUnknownTitle => 'कुछ गड़बड़ हो गई';

  @override
  String get failureUnknownDetail => 'कृपया फिर से कोशिश करें।';

  @override
  String get failureWrongPassphraseTitle => 'गलत पिन';

  @override
  String get failureActionChooseAnother => 'दूसरी चुनें';

  @override
  String get failureActionRetry => 'फिर से कोशिश करें';

  @override
  String get failureActionUnlock => 'अनलॉक करें';

  @override
  String get failureActionRecover => 'रिकवर करें';

  @override
  String get failureActionOpenSettings => 'सेटिंग खोलें';

  @override
  String get failureActionFreeUpSpace => 'जगह खाली करें';

  @override
  String get failureActionSignIn => 'साइन इन करें';

  @override
  String get failureActionReview => 'देखें';

  @override
  String entryTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'फ़ोटो',
      'id': 'आईडी',
      'signature': 'हस्ताक्षर',
      'thumbprint': 'अंगूठे का निशान',
      'document': 'दस्तावेज़',
      'other': 'आइटम',
    });
    return '$_temp0';
  }

  @override
  String entryTypePlural(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'फ़ोटो',
      'id': 'आईडी',
      'signature': 'हस्ताक्षर',
      'thumbprint': 'अंगूठे के निशान',
      'document': 'दस्तावेज़',
      'other': 'आइटम',
    });
    return '$_temp0';
  }

  @override
  String entryTypeHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'पासपोर्ट फ़ोटो, हेडशॉट, कोई भी एक इमेज।',
      'id': 'कार्ड का आगे और पीछे का हिस्सा, एक साथ एडिट होता है।',
      'signature': 'सफ़ेद पर आपके हस्ताक्षर, फ़ॉर्म पर लगाने के लिए तैयार।',
      'thumbprint':
          'अंगूठे पर स्याही लगाकर सादे सफ़ेद कागज़ पर दबाएँ, फिर अच्छी रोशनी में ठीक ऊपर से फ़ोटो लें। एडिट → फ़िल्टर → शार्पन से छाप साफ़ हो जाती है।',
      'document':
          'कई पेज: पेज जोड़ें, क्रम बदलें, बाद में एक PDF के रूप में एक्सपोर्ट करें।',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String entryUntitled(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'बिना नाम की फ़ोटो',
      'id': 'बिना नाम की आईडी',
      'signature': 'बिना नाम के हस्ताक्षर',
      'thumbprint': 'बिना नाम का अंगूठे का निशान',
      'document': 'बिना नाम का दस्तावेज़',
      'other': 'बिना नाम',
    });
    return '$_temp0';
  }

  @override
  String entryPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पेज',
      one: '1 पेज',
    );
    return '$_temp0';
  }

  @override
  String entrySideCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count साइड',
      one: '1 साइड',
    );
    return '$_temp0';
  }

  @override
  String get homeLockNow => 'अभी लॉक करें';

  @override
  String get homeSettings => 'सेटिंग';

  @override
  String get homeEmptyTitle => 'आपका वॉल्ट खाली है';

  @override
  String get homeEmptyMessage =>
      'फ़ोटो, आईडी या दस्तावेज़ जोड़ने के लिए + दबाएँ। आते ही हर चीज़ एन्क्रिप्ट हो जाती है।';

  @override
  String homeEmptyFiltered(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'अभी कोई फ़ोटो नहीं',
      'id': 'अभी कोई आईडी नहीं',
      'signature': 'अभी कोई हस्ताक्षर नहीं',
      'thumbprint': 'अभी कोई अंगूठे का निशान नहीं',
      'document': 'अभी कोई दस्तावेज़ नहीं',
      'other': 'अभी कुछ नहीं',
    });
    return '$_temp0';
  }

  @override
  String get homeAdd => 'जोड़ें';

  @override
  String get homeNoMatches => 'कुछ नहीं मिला';

  @override
  String get homeNoMatchesMessage => 'कुछ और खोजकर देखें।';

  @override
  String get homeSearchHint => 'शीर्षक और लोग खोजें';

  @override
  String get homeFilterAll => 'सभी';

  @override
  String get commonClear => 'साफ़ करें';

  @override
  String get commonRetry => 'फिर से कोशिश करें';

  @override
  String get sourceCamera => 'कैमरा';

  @override
  String get sourceGallery => 'गैलरी';

  @override
  String get unlockTitle => 'dokki लॉक है';

  @override
  String get unlockButton => 'अनलॉक करें';

  @override
  String get unlockPromptTitle => 'dokki अनलॉक करें';

  @override
  String get unlockPromptSubtitle =>
      'अपना फ़िंगरप्रिंट, चेहरा या स्क्रीन लॉक इस्तेमाल करें';

  @override
  String get unlockKeyInvalidated =>
      'इस फ़ोन का स्क्रीन लॉक बदल गया, इसलिए dokki की कुंजी हटा दी गई। इसे फिर से सेट करने के लिए अपना वॉल्ट पिन डालें।';

  @override
  String get unlockReasonUser =>
      'जब तक आप फ़िंगरप्रिंट, चेहरे या स्क्रीन लॉक से अनलॉक नहीं करते, आपके दस्तावेज़ सील रहते हैं।';

  @override
  String get unlockReasonPlatform => 'फ़ोन लॉक होने पर लॉक हो गया।';

  @override
  String get openingVault => 'आपका वॉल्ट खुल रहा है…';

  @override
  String get openingTryAgain => 'फिर से कोशिश करें';

  @override
  String get openingLock => 'लॉक करें';

  @override
  String get timeJustNow => 'अभी';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मिनट पहले',
      one: '1 मिनट पहले',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count घंटे पहले',
      one: '1 घंटा पहले',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'कल';

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन पहले',
      one: '1 दिन पहले',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'रद्द करें';

  @override
  String get commonDelete => 'हटाएँ';

  @override
  String get commonShare => 'शेयर करें';

  @override
  String get commonSaveToDownloads => 'डाउनलोड में सेव करें';

  @override
  String get detailRemove => 'हटाएँ';

  @override
  String get detailDeletedTitle => 'यह आइटम हटा दिया गया';

  @override
  String get detailDeletedMessage => 'यह अब वॉल्ट में नहीं है।';

  @override
  String get detailEditDetails => 'विवरण एडिट करें';

  @override
  String get detailActionEdit => 'एडिट';

  @override
  String get detailActionHistory => 'इतिहास';

  @override
  String get detailSectionDetails => 'विवरण';

  @override
  String get detailSectionPages => 'पेज';

  @override
  String get detailSectionRecentExports => 'हाल के एक्सपोर्ट';

  @override
  String get slotFront => 'आगे';

  @override
  String get slotBack => 'पीछे';

  @override
  String slotPageOf(int page, int total) {
    return 'पेज $page / $total';
  }

  @override
  String exportStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'CANCELLED': 'रद्द',
      'FAILED': 'विफल',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportAgain => 'फिर से एक्सपोर्ट करें';

  @override
  String get exportKeptUntilToday => 'आज तक रखा गया';

  @override
  String get exportKeptUntilTomorrow => 'कल तक रखा गया';

  @override
  String exportKeptForDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन और रखा जाएगा',
    );
    return '$_temp0';
  }

  @override
  String exportPaperName(String paper) {
    String _temp0 = intl.Intl.selectLogic(paper, {
      'A5': 'A5',
      'LETTER': 'Letter',
      'LEGAL': 'Legal',
      'CUSTOM': 'कस्टम आकार',
      'other': 'A4',
    });
    return '$_temp0';
  }

  @override
  String exportPurposePdf(String layout, String paper) {
    String _temp0 = intl.Intl.selectLogic(layout, {
      'sideBySide': '$paper PDF, अगल-बगल',
      'vertical': '$paper PDF, ऊपर-नीचे',
      'grid': '$paper PDF, हर पेज पर 4',
      'flow': '$paper PDF, कार्ड के आकार में',
      'tile': '$paper PDF, प्रिंट शीट',
      'other': '$paper PDF',
    });
    return '$_temp0';
  }

  @override
  String get exportPurposeLossless => 'लॉसलेस PNG';

  @override
  String exportPurposeEmail(String size) {
    return 'ईमेल के लायक (≈$size)';
  }

  @override
  String get presetFullQuality => 'पूरी क्वालिटी';

  @override
  String get warnTargetSizeMissed =>
      'माँगे गए आकार के 10% के भीतर नहीं आ सका; यह सबसे करीब है।';

  @override
  String get warnQualityFloorReached =>
      'यहाँ तक पहुँचने के लिए न्यूनतम क्वालिटी तक कंप्रेस किया गया।';

  @override
  String get warnUpscaledBeyondSource => 'मूल से बड़ा — इसे बढ़ाया गया।';

  @override
  String get warnSourceEvicted =>
      'यह वर्ज़न पहले इसके एडिट इतिहास से दोबारा बनाया गया।';

  @override
  String get warnAspectRatioAdjusted => 'फ़िट करने के लिए अनुपात बदला गया।';

  @override
  String get warnSourceChanged =>
      'सटीक वर्ज़न नहीं रहा था; इसके बजाय मौजूदा वर्ज़न इस्तेमाल हुआ।';

  @override
  String get warnSuboptimalDpi => 'उस आकार के लिए प्रिंट रिज़ॉल्यूशन से कम।';

  @override
  String get warnDimensionsReducedForSize =>
      'आपके तय आकार में लाने के लिए छोटा किया गया — वही आकृति, कम पिक्सेल।';

  @override
  String get warnBelowMinimumSize =>
      'आपके तय न्यूनतम आकार तक नहीं पहुँच सका; मूल इससे बड़ा नहीं बन सकता।';

  @override
  String get commonSave => 'सेव करें';

  @override
  String get commonClose => 'बंद करें';

  @override
  String get commonReset => 'रीसेट';

  @override
  String get editTitle => 'एडिट';

  @override
  String get editUndo => 'पूर्ववत करें';

  @override
  String get editPreviewUnavailable => 'प्रीव्यू उपलब्ध नहीं';

  @override
  String get editHintIdle =>
      'एडिट पहले यहाँ दिखते हैं। सेव करने तक कुछ नहीं बदलता।';

  @override
  String editHintPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count एडिट बाकी हैं। सेव करने पर एक नया वर्ज़न बनता है; मौजूदा वर्ज़न इतिहास में रहता है।',
      one:
          '1 एडिट बाकी है। सेव करने पर एक नया वर्ज़न बनता है; मौजूदा वर्ज़न इतिहास में रहता है।',
    );
    return '$_temp0';
  }

  @override
  String get editToolStraighten => 'सीधा करें';

  @override
  String get editToolCrop => 'क्रॉप';

  @override
  String get editToolRotate => 'घुमाएँ';

  @override
  String get editToolFilter => 'फ़िल्टर';

  @override
  String get editToolBackdrop => 'बैकग्राउंड';

  @override
  String adjustTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'brightness': 'चमक',
      'contrast': 'कंट्रास्ट',
      'exposure': 'एक्सपोज़र',
      'highlights': 'हाइलाइट्स',
      'shadows': 'शैडो',
      'color': 'रंग',
      'warmth': 'गर्माहट',
      'sharpness': 'शार्पनेस',
      'other': 'एडजस्ट',
    });
    return '$_temp0';
  }

  @override
  String get editFilterSubtitle => 'लगाने के लिए किसी लुक पर टैप करें।';

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'मैजिक कलर',
      'lighten': 'हल्का करें',
      'grayscale': 'ग्रेस्केल',
      'blackAndWhite': 'ब्लैक एंड व्हाइट',
      'sharpen': 'शार्पन',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editBackdropSubtitle =>
      'व्यक्ति को पहचानता है, उसके पीछे का सब कुछ हटाता है और वहाँ आपका चुना रंग भर देता है — भरा हुआ कमरा भी हट जाता है। यह फ़ोन पर ही चलता है; फ़ोटो कहीं अपलोड नहीं होती।';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'हल्का नीला',
      'white': 'सफ़ेद',
      'offWhite': 'ऑफ़-व्हाइट',
      'grey': 'ग्रे',
      'red': 'लाल',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editReplaceBackground => 'बैकग्राउंड बदलें';

  @override
  String get editChipRotated => 'घुमाया गया';

  @override
  String get editChipCropped => 'क्रॉप किया गया';

  @override
  String get editChipStraightened => 'सीधा किया गया';

  @override
  String editChipBackdrop(String color) {
    return 'बैकग्राउंड: $color';
  }

  @override
  String editChipAllPages(String name) {
    return '$name · सभी पेज';
  }

  @override
  String editChipBothSides(String name) {
    return '$name · दोनों साइड';
  }

  @override
  String get editSaving => 'सेव हो रहा है…';

  @override
  String editSavingOf(int done, int total) {
    return '$total में से $done सेव हो रहा है…';
  }

  @override
  String get editApplyAllPagesTitle => 'यह फ़िल्टर हर पेज पर लगाएँ?';

  @override
  String editApplyAllPagesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'सेव करने पर यह सभी $count पेज पर लग जाएगा। क्रॉप, घुमाना और स्लाइडर के बदलाव सिर्फ़ इसी पेज पर रहेंगे।',
    );
    return '$_temp0';
  }

  @override
  String get editApplyBothSidesTitle => 'यह फ़िल्टर दोनों साइड पर लगाएँ?';

  @override
  String get editApplyBothSidesBody =>
      'सेव करने पर यह दूसरी साइड पर भी लग जाएगा। क्रॉप, घुमाना और स्लाइडर के बदलाव सिर्फ़ इसी साइड पर रहेंगे।';

  @override
  String get editThisPageOnly => 'सिर्फ़ यह पेज';

  @override
  String get editThisSideOnly => 'सिर्फ़ यह साइड';

  @override
  String editAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सभी $count पेज',
    );
    return '$_temp0';
  }

  @override
  String get editBothSides => 'दोनों साइड';

  @override
  String get editDiscardTitle => 'एडिट छोड़ दें?';

  @override
  String get editDiscardBody => 'अभी तक कुछ सेव नहीं हुआ है।';

  @override
  String get editKeepEditing => 'एडिट जारी रखें';

  @override
  String get editDiscard => 'छोड़ दें';

  @override
  String get cropFree => 'फ़्री';

  @override
  String get cropHint =>
      'कोनों को खींचें, या आकार लॉक करने के लिए कोई आकृति चुनें।';

  @override
  String get cropSquare => 'वर्गाकार';

  @override
  String get cropA4Page => 'A4 पेज';

  @override
  String printSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passport': 'पासपोर्ट 35 × 45',
      'stamp': 'स्टैम्प 20 × 25',
      'visa': 'वीज़ा 2 × 2 in',
      'square': 'वर्गाकार 1:1',
      'postcard': 'पोस्टकार्ड 4 × 6 in',
      'formBox': 'फ़ॉर्म बॉक्स 35 × 15',
      'wide': 'चौड़ा 50 × 20',
      'cheque': 'चेक 60 × 15',
      'impression': 'निशान 25 × 25',
      'small': 'छोटा 20 × 20',
      'box': 'बॉक्स 35 × 35',
      'card': 'कार्ड 85.6 × 54',
      'halfCard': 'आधा कार्ड 43 × 54',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get cornerTitle => 'कोने ठीक करें';

  @override
  String get cornerAuto => 'ऑटो';

  @override
  String get cornerNotConvex =>
      'कोने एक-दूसरे को काटने नहीं चाहिए: आकृति उभरी हुई रखें।';

  @override
  String get cornerNothingFound =>
      'किनारे अपने आप नहीं मिले — कोनों को दस्तावेज़ पर खींचें।';

  @override
  String get cornerDrag => 'कोनों को दस्तावेज़ के किनारों पर खींचें।';

  @override
  String get historyExplain =>
      'मूल हमेशा रखा जाता है। हाल के एडिट अपने पिक्सेल रखते हैं; पुराने अपनी विधि रखते हैं और ज़रूरत पड़ने पर दोबारा बनते हैं।';

  @override
  String get historyOriginal => 'मूल';

  @override
  String get historyDownloading => 'Drive से डाउनलोड हो रहा है';

  @override
  String get historyRebuilds => 'ज़रूरत पर दोबारा बनता है';

  @override
  String get historyUnavailable => 'उपलब्ध नहीं';

  @override
  String get historyCurrent => 'मौजूदा';

  @override
  String opName(String op) {
    String _temp0 = intl.Intl.selectLogic(op, {
      'crop': 'क्रॉप',
      'perspective': 'सीधा करें',
      'rotate': 'घुमाएँ',
      'brightness': 'चमक',
      'contrast': 'कंट्रास्ट',
      'exposure': 'एक्सपोज़र',
      'sharpen': 'शार्प',
      'denoise': 'नॉइज़ कम',
      'resize': 'आकार बदलें',
      'filter': 'फ़िल्टर',
      'background': 'बैकग्राउंड',
      'adjust': 'एडजस्टमेंट',
      'other': 'एडिट',
    });
    return '$_temp0';
  }

  @override
  String get detailsFieldTitle => 'शीर्षक';

  @override
  String get detailsFieldNote => 'नोट';

  @override
  String get detailsFieldTags => 'टैग';

  @override
  String get detailsTagsHelper => 'कॉमा से अलग करें';

  @override
  String get commonDone => 'हो गया';

  @override
  String get downloadsUnavailable => 'इस डिवाइस में डाउनलोड फ़ोल्डर नहीं है।';

  @override
  String downloadsSaved(String name) {
    return 'डाउनलोड में सेव हुआ: $name';
  }

  @override
  String downloadsSavedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ाइलें डाउनलोड में सेव हुईं',
    );
    return '$_temp0';
  }

  @override
  String dimensionMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'source': 'मूल आकार',
      'common': 'सामान्य आकार',
      'pixels': 'पिक्सेल',
      'cm': 'सेंटीमीटर',
      'inch': 'इंच',
      'ratio': 'अनुपात',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ratioPreset(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'square': 'वर्गाकार 1:1',
      'portrait34': 'पोर्ट्रेट 3:4',
      'landscape43': 'लैंडस्केप 4:3',
      'portrait23': 'पोर्ट्रेट 2:3',
      'widescreen916': 'वाइडस्क्रीन 9:16',
      'passport': 'पासपोर्ट फ़ोटो',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportTitle => 'एक्सपोर्ट';

  @override
  String get exportImagesTitle => 'अलग-अलग इमेज';

  @override
  String get exportImagesHintSides =>
      'आगे और पीछे दो JPEG फ़ाइलों के रूप में, कंप्रेस्ड, असली साइज़ में।';

  @override
  String exportImagesHintPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count पेज, $count JPEG फ़ाइलों के रूप में, कंप्रेस्ड, असली साइज़ में।',
    );
    return '$_temp0';
  }

  @override
  String exportImagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count इमेज',
      one: '1 इमेज',
    );
    return '$_temp0';
  }

  @override
  String exportImageOf(int index, int total) {
    return 'इमेज $index / $total';
  }

  @override
  String get exportKeepTitle => 'फ़ाइल 7 दिन रखें';

  @override
  String get exportKeepSubtitle =>
      'दोबारा एक्सपोर्ट किए बिना इतिहास से फिर शेयर करें। यह वॉल्ट में एन्क्रिप्टेड रहती है।';

  @override
  String get exportPagesNone => 'कम से कम एक पेज चुनें।';

  @override
  String exportPagesOne(int total) {
    return '$total में से 1 पेज · JPEG, PNG या PDF';
  }

  @override
  String exportPagesSome(int count, int total) {
    return '$total में से $count पेज · PDF';
  }

  @override
  String get exportPages => 'पेज';

  @override
  String get exportAllPages => 'सभी पेज';

  @override
  String get exportPaper => 'कागज़';

  @override
  String get exportLayout => 'लेआउट';

  @override
  String get exportPortrait => 'पोर्ट्रेट';

  @override
  String get exportLandscape => 'लैंडस्केप';

  @override
  String get exportPerPage => 'हर पेज पर';

  @override
  String get exportPerPageCard => 'कार्ड';

  @override
  String get exportPerPageSide => '2 अगल-बगल';

  @override
  String get exportPerPageStack => '2 ऊपर-नीचे';

  @override
  String exportEachCopyPrints(String size) {
    return 'हर कॉपी $size में प्रिंट होगी।';
  }

  @override
  String exportCopyPrintsAtShape(int width, int height, String name) {
    return 'इस इमेज की आकृति में हर कॉपी $width × $height mm में प्रिंट होगी। सटीक फ़िट के लिए एडिट में $name पर क्रॉप करें।';
  }

  @override
  String get exportPrintSize => 'प्रिंट आकार';

  @override
  String get exportFitPage => 'पेज पर फ़िट';

  @override
  String get exportCopies => 'कॉपी';

  @override
  String get exportDimensions => 'आकार';

  @override
  String get exportPickSize => 'एक आकार चुनें।';

  @override
  String exportSizeAtDpi(String size, int dpi, int width, int height) {
    return '$size, $dpi dpi पर — $width × $height px।';
  }

  @override
  String get exportLongEdge => 'लंबी भुजा (px)';

  @override
  String get exportWidth => 'चौड़ाई';

  @override
  String get exportHeight => 'ऊँचाई';

  @override
  String get exportDpi => 'DPI';

  @override
  String get exportNeedWidthOrHeight => 'चौड़ाई या ऊँचाई (या दोनों) डालें।';

  @override
  String get exportSizeRange => 'आकार सीमा';

  @override
  String get exportMinKb => 'न्यूनतम (KB)';

  @override
  String get exportNoFloor => 'कोई न्यूनतम नहीं';

  @override
  String get exportMaxKb => 'अधिकतम (KB)';

  @override
  String get exportNoCeiling => 'कोई अधिकतम नहीं';

  @override
  String get exportRangeInvalid => 'न्यूनतम, अधिकतम से बड़ा नहीं होना चाहिए।';

  @override
  String get exportRangeBestEffort =>
      'पूरी कोशिश: अगर सामग्री ठीक उस सीमा तक न पहुँच सके तो कंप्रेशन थोड़ा बाहर जा सकता है।';

  @override
  String get footerTitle => 'फ़ोटो के नीचे फ़ुटर';

  @override
  String get footerSubtitle =>
      'हर कॉपी के नीचे की पट्टी में छपता है, जैसा फ़ॉर्म माँगता है।';

  @override
  String get footerName => 'नाम';

  @override
  String get footerNameHint => 'सिर्फ़ तारीख के लिए खाली छोड़ें';

  @override
  String get footerAddDate => 'आज की तारीख जोड़ें';

  @override
  String get footerBandNote =>
      'यह लाइन तस्वीर के नीचे 6 mm की पट्टी में आती है; तस्वीर आपके चुने प्रिंट आकार में ही रहती है।';

  @override
  String get footerLatinOnly =>
      'छपने वाला फ़ुटर सिर्फ़ लैटिन अक्षर लेता है। नाम अंग्रेज़ी अक्षरों (A–Z) में लिखें ताकि वह सही छपे।';

  @override
  String presetName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'full': 'पूरी क्वालिटी',
      'a4pdf': 'A4 PDF (प्रिंट के लिए तैयार)',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String presetHint(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'a4pdf':
          'हर स्कैन एक A4 पेज पर; आईडी का आगे-पीछे कार्ड के आकार में, फ़ोटोकॉपी जैसा।',
      'other': 'प्रिंट और रिकॉर्ड के लिए सबसे अच्छा।',
    });
    return '$_temp0';
  }

  @override
  String get exportExporting => 'एक्सपोर्ट हो रहा है';

  @override
  String get exportReadyTitle => 'शेयर के लिए तैयार';

  @override
  String get exportLeavesUnencrypted =>
      'शेयर करने पर बिना एन्क्रिप्शन के वॉल्ट से बाहर जाती है';

  @override
  String get exportKeptSevenDays => '7 दिन के लिए रखा गया';

  @override
  String get exportStageChecking => 'अनुरोध जाँच रहे हैं…';

  @override
  String get exportStagePages => 'पेज ढूँढ रहे हैं…';

  @override
  String get exportStagePreparing => 'डिक्रिप्ट और तैयार कर रहे हैं…';

  @override
  String get exportStageSizing => 'सही आकार ढूँढ रहे हैं…';

  @override
  String get exportStageEncoding => 'एन्कोड कर रहे हैं…';

  @override
  String get exportStageSealing => 'नतीजा सील कर रहे हैं…';

  @override
  String get exportStageRecording => 'दर्ज कर रहे हैं…';

  @override
  String get settingsSecurity => 'सुरक्षा';

  @override
  String settingsModifiedDevice(String signals) {
    return 'इस डिवाइस में बदलाव के संकेत हैं ($signals)। छेड़छाड़ वाले डिवाइस पर खुले वॉल्ट की सुरक्षा नहीं की जा सकती।';
  }

  @override
  String get settingsDevKeysTitle => 'डेवलपमेंट बिल्ड: सॉफ़्टवेयर कुंजियाँ';

  @override
  String get settingsDevKeysBody =>
      'कुंजियाँ सॉफ़्टवेयर में आपके PIN से बनती हैं। डेटा एन्क्रिप्टेड है, लेकिन चोरी हुआ डेटाबेस ऑफ़लाइन तोड़ा जा सकता है। Keystore वाला बिल्ड यह खतरा हटाता है।';

  @override
  String get settingsHardwareKeysTitle => 'हार्डवेयर-सुरक्षित कुंजियाँ';

  @override
  String get settingsHardwareKeysBody =>
      'आपकी मास्टर कुंजी इस डिवाइस के सुरक्षित हार्डवेयर और आपके PIN से बंधी है।';

  @override
  String get settingsRotateKeys => 'एन्क्रिप्शन कुंजियाँ बदलें';

  @override
  String get settingsRotateKeysIdle =>
      'नई मास्टर कुंजी; हर फ़ाइल उसमें दोबारा लपेटी जाती है';

  @override
  String settingsRotateKeysRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'फ़ाइलों को नई कुंजी में लपेटा जा रहा है: $count बाकी। इस दौरान वॉल्ट इस्तेमाल किया जा सकता है।',
    );
    return '$_temp0';
  }

  @override
  String get settingsStorage => 'स्टोरेज';

  @override
  String get settingsAbout => 'जानकारी';

  @override
  String settingsDevice(String id) {
    return 'डिवाइस $id';
  }

  @override
  String get settingsPrivacyNote =>
      'dokki कोई सर्वर नहीं चलाता और कोई डेटा इकट्ठा नहीं करता। जब तक आप Google Drive नहीं जोड़ते, कुछ भी इस फ़ोन से बाहर नहीं जाता, और तब भी सिर्फ़ एन्क्रिप्टेड।';

  @override
  String get storageMeasuring => 'माप रहे हैं…';

  @override
  String get storageVault => 'वॉल्ट स्टोरेज';

  @override
  String storageBreakdown(
    String documents,
    String thumbnails,
    String exports,
    String sync,
  ) {
    return 'दस्तावेज़ $documents · थंबनेल $thumbnails · एक्सपोर्ट $exports · सिंक $sync';
  }

  @override
  String storageTotal(String total) {
    return 'कुल $total';
  }

  @override
  String storageTotalFree(String total, String free) {
    return 'कुल $total · $free खाली';
  }

  @override
  String get storageNearlyFull =>
      'स्टोरेज लगभग भर गया है। पहले थंबनेल छोटे होते हैं; जगह होने तक नए इम्पोर्ट रुके रहते हैं।';

  @override
  String get syncConnect => 'Google Drive जोड़ें';

  @override
  String get syncConnectBody =>
      'आपकी अपनी Drive में एन्क्रिप्टेड सिंक। हर चीज़ इस डिवाइस से पहले ही सील होकर निकलती है — Google को सिर्फ़ एन्क्रिप्टेड डेटा दिखता है, सामग्री कभी नहीं।';

  @override
  String get syncConnected => 'Google Drive जुड़ा है';

  @override
  String get syncSwitchAccount => 'बदलें';

  @override
  String get syncSwitchTitle => 'दूसरे अकाउंट में बैकअप लें?';

  @override
  String syncSwitchBody(String email) {
    return 'जिस Google अकाउंट में बैकअप लेना है, उसे चुनें। पूरा वॉल्ट वहाँ शुरू से अपलोड होगा; $email में मौजूद बैकअप जैसा है वैसा ही रहेगा।';
  }

  @override
  String get syncSwitchBodyUnknown =>
      'जिस Google अकाउंट में बैकअप लेना है, उसे चुनें। पूरा वॉल्ट वहाँ शुरू से अपलोड होगा; पुराना बैकअप जैसा है वैसा ही रहेगा।';

  @override
  String get syncSwitchChoose => 'अकाउंट चुनें';

  @override
  String syncSwitchedTo(String email) {
    return 'अब $email में बैकअप हो रहा है';
  }

  @override
  String syncConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'देखने के लिए $count टकराव',
      one: 'देखने के लिए 1 टकराव',
    );
    return '$_temp0';
  }

  @override
  String get syncKeysRotatedTitle => 'दूसरे डिवाइस पर कुंजियाँ बदली गईं';

  @override
  String get syncKeysRotatedBody =>
      'इस फ़ोन की कुंजियाँ अपडेट करने के लिए अपना वॉल्ट पिन डालें। तब तक सिंक रुका रहेगा।';

  @override
  String get syncNow => 'अभी सिंक करें';

  @override
  String get syncDisconnect => 'डिस्कनेक्ट करें';

  @override
  String get syncDisconnectBody =>
      'Drive में सील किया डेटा रहता है; यह डिवाइस सिंक करना बंद कर देता है।';

  @override
  String get mergeKeysTitle => 'एन्क्रिप्शन कुंजियाँ अपडेट करें';

  @override
  String get mergeKeysBody =>
      'किसी दूसरे डिवाइस ने वॉल्ट की कुंजियाँ बदल दीं। आपका वॉल्ट पिन Drive से नई कुंजियाँ खोलता है, और आपके फ़ोन का लॉक उन्हें इस फ़ोन पर सील करता है। तब तक कुछ भी डाउनलोड या बदला नहीं जाता।';

  @override
  String get mergeKeysUpToDate => 'कुंजियाँ पहले से अप टू डेट थीं।';

  @override
  String get mergeKeysUpdated => 'कुंजियाँ अपडेट हो गईं। सिंक जारी है।';

  @override
  String get mergeKeysUpdate => 'कुंजियाँ अपडेट करें';

  @override
  String get mergeKeysNotNow => 'अभी नहीं';

  @override
  String get rotateKeysBody =>
      'एक नई मास्टर कुंजी बनती है और वॉल्ट तुरंत उस पर चला जाता है। फिर आपकी फ़ाइलें बैकग्राउंड में उसमें दोबारा रैप होती हैं (उनकी सामग्री दोबारा एन्क्रिप्ट नहीं होती); तब तक पुरानी कुंजी भी काम करती है। पहले आपका वॉल्ट पिन जाँचा जाता है।';

  @override
  String get rotateKeysDone =>
      'कुंजियाँ बदल गईं। फ़ाइलें बैकग्राउंड में दोबारा लपेटी जा रही हैं।';

  @override
  String get rotateKeysRotating => 'बदल रहे हैं…';

  @override
  String get rotateKeysRotate => 'कुंजियाँ बदलें';

  @override
  String scanTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'फ़ोटो लें',
      'id': 'आईडी स्कैन करें',
      'signature': 'हस्ताक्षर स्कैन करें',
      'thumbprint': 'अंगूठे का निशान स्कैन करें',
      'document': 'दस्तावेज़ स्कैन करें',
      'other': 'स्कैन करें',
    });
    return '$_temp0';
  }

  @override
  String get scanFindPage => 'कैमरा पेज की ओर करें';

  @override
  String get scanHoldSteady => 'पेज मिल गया। स्थिर रखें और शटर दबाएँ।';

  @override
  String scanHintFor(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'फ़ोटो को फ़्रेम में लें, फिर शटर दबाएँ।',
      'id': 'कार्ड से पूरा फ़्रेम भरें। पीछे का हिस्सा बाद में जोड़ सकते हैं।',
      'signature': 'सादे कागज़ पर किए हस्ताक्षर से फ़्रेम भरें।',
      'thumbprint': 'स्याही लगे अंगूठे के निशान को पास और साफ़ फ़ोकस में रखें।',
      'document': 'कैमरा पेज की ओर करें',
      'other': 'तैयार होने पर शटर दबाएँ।',
    });
    return '$_temp0';
  }

  @override
  String get scanShutter => 'फ़ोटो लें';

  @override
  String get scanTorch => 'फ़्लैश';

  @override
  String get scanFailed => 'फ़ोटो नहीं ली जा सकी। फिर कोशिश करें।';

  @override
  String get scanNoPermissionTitle => 'dokki को कैमरा चाहिए';

  @override
  String get scanNoPermissionBody =>
      'यहाँ स्कैन करने के लिए कैमरे की अनुमति दें। तस्वीरें सीधे आपके वॉल्ट में जाती हैं, फ़ोन की गैलरी में कभी नहीं। आप गैलरी से भी इमेज चुन सकते हैं।';

  @override
  String get scanNoCameraTitle => 'कैमरा उपलब्ध नहीं है';

  @override
  String get scanNoCameraBody =>
      'इस फ़ोन का कैमरा नहीं खुल सका। इसके बजाय गैलरी से इमेज चुनें।';

  @override
  String editorNewTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'नई फ़ोटो',
      'id': 'नई आईडी',
      'signature': 'नया हस्ताक्षर',
      'thumbprint': 'नया अंगूठे का निशान',
      'document': 'नया दस्तावेज़',
      'other': 'नया आइटम',
    });
    return '$_temp0';
  }

  @override
  String editorPreparing(int done, int total) {
    return '$total में से $done तैयार हो रहा है…';
  }

  @override
  String get editorAddingPage => 'पेज जोड़ा जा रहा है…';

  @override
  String get editorTracing => 'पेज के किनारे ढूँढ़ रहे हैं…';

  @override
  String get editorHintNew => 'सेव दबाने तक कुछ भी सेव नहीं होता।';

  @override
  String get editorAddFront => 'आगे का हिस्सा जोड़ें';

  @override
  String get editorAddBack => 'पीछे का हिस्सा जोड़ें';

  @override
  String get editorAddBefore => 'पहले एक पेज जोड़ें';

  @override
  String get editorAddAfter => 'बाद में एक पेज जोड़ें';

  @override
  String get editorRemovePage => 'हटाएँ';

  @override
  String get editorSaved => 'सेव हो गया। पिछले वर्ज़न इतिहास में रखे गए हैं।';

  @override
  String get editorSavedNew => 'आपके वॉल्ट में सेव हो गया।';

  @override
  String editorSavedPartly(int count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सेव हो गया, $count इमेज को छोड़कर ($reason)।',
      one: 'सेव हो गया, एक इमेज को छोड़कर ($reason)।',
    );
    return '$_temp0';
  }

  @override
  String get editorDiscardNewTitle => 'बिना सेव किए बाहर जाएँ?';

  @override
  String get editorDiscardNewBody =>
      'अभी तक कुछ सेव नहीं हुआ है। तस्वीरें हटा दी जाएँगी।';

  @override
  String get peopleTitle => 'लोग';

  @override
  String peopleItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आइटम',
      one: '1 आइटम',
      zero: 'अभी कुछ नहीं',
    );
    return '$_temp0';
  }

  @override
  String get peopleAdd => 'व्यक्ति जोड़ें';

  @override
  String get personNewTitle => 'नया व्यक्ति';

  @override
  String get personEditTitle => 'व्यक्ति एडिट करें';

  @override
  String get personPhotoHint => 'फ़ोटो से आप उन्हें एक नज़र में पहचान लेंगे';

  @override
  String get personName => 'नाम';

  @override
  String get personRelation => 'रिश्ता (वैकल्पिक)';

  @override
  String personRelationName(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {
      'self': 'मैं',
      'spouse': 'पति/पत्नी',
      'mother': 'माँ',
      'father': 'पिता',
      'son': 'बेटा',
      'daughter': 'बेटी',
      'brother': 'भाई',
      'sister': 'बहन',
      'other': 'अन्य',
    });
    return '$_temp0';
  }

  @override
  String get personBirthDateAdd => 'जन्म तिथि जोड़ें';

  @override
  String get personBirthDate => 'जन्म तिथि';

  @override
  String get personCreate => 'व्यक्ति जोड़ें';

  @override
  String get personRemovePhoto => 'फ़ोटो हटाएँ';

  @override
  String folderBorn(String date) {
    return 'जन्म $date';
  }

  @override
  String get folderEdit => 'व्यक्ति एडिट करें';

  @override
  String get folderDelete => 'व्यक्ति हटाएँ';

  @override
  String folderDeleted(String name) {
    return '$name को हटा दिया गया। उनके आइटम आपके वॉल्ट में ही हैं।';
  }

  @override
  String folderEmptyTitle(String name) {
    return '$name के लिए अभी कुछ नहीं';
  }

  @override
  String get folderEmptyMessage =>
      'उनकी आईडी, दस्तावेज़ और फ़ोटो यहाँ जोड़ें। इस फ़ोल्डर से जोड़ी गई हर चीज़ इसी में रहती है।';

  @override
  String get folderGoneTitle => 'यह व्यक्ति हटा दिया गया';

  @override
  String get folderGoneMessage =>
      'उनका फ़ोल्डर हटा दिया गया, शायद किसी दूसरे डिवाइस पर। उनके आइटम आपके वॉल्ट में ही हैं।';

  @override
  String get moveTitle => 'फ़ोल्डर में ले जाएँ';

  @override
  String get moveBody => 'चुनें कि यह किसके फ़ोल्डर में रहे।';

  @override
  String moveDone(String name) {
    return '$name के फ़ोल्डर में ले जाया गया।';
  }

  @override
  String get moveTakenOut => 'फ़ोल्डर से बाहर निकाला गया।';

  @override
  String get moveOut => 'फ़ोल्डर से बाहर निकालें';

  @override
  String get detailMoveToFolder => 'फ़ोल्डर में ले जाएँ';

  @override
  String get restorePinTitle => 'अपना वॉल्ट पिन डालें';

  @override
  String get restorePinBody =>
      'वह छह अंकों का पिन जो आपने यह वॉल्ट बनाते समय चुना था।';

  @override
  String get restoreWrongPin =>
      'इससे यह वॉल्ट नहीं खुला। अपना पिन जाँचकर फिर कोशिश करें।';

  @override
  String get pinUseWords => 'मेरे पास इसके बजाय रिकवरी शब्द हैं';

  @override
  String get pinUsePin => 'इसके बजाय मेरा वॉल्ट पिन इस्तेमाल करें';

  @override
  String get pinDelete => 'मिटाएँ';

  @override
  String get scanAutoCapture => 'ऑटो कैप्चर';

  @override
  String get scanCapturingSoon => 'हिलाएँ नहीं, फ़ोटो ली जा रही है…';

  @override
  String get scanKeepSteady => 'पेज मिल गया। फ़ोन स्थिर रखें।';

  @override
  String homeGreeting(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'सुप्रभात',
      'afternoon': 'नमस्ते',
      'evening': 'शुभ संध्या',
      'other': 'नमस्ते',
    });
    return '$_temp0';
  }

  @override
  String homeStatusPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लोग',
      one: '1 व्यक्ति',
    );
    return '$_temp0';
  }

  @override
  String get homeBackupOff => 'बैकअप बंद';

  @override
  String homeBackedUp(String when) {
    return '$when बैकअप हुआ';
  }

  @override
  String get searchItems => 'आइटम';

  @override
  String get searchStartHint => 'कोई टाइटल या व्यक्ति का नाम लिखें।';

  @override
  String get failureSafeNothingChanged => 'आपके वॉल्ट में कुछ नहीं बदला।';

  @override
  String get failureSafeOriginal => 'आपकी मूल फ़ाइल जैसी थी वैसी ही है।';

  @override
  String get failureSafeOnPhone => 'इस फ़ोन पर सब कुछ अब भी सुरक्षित है।';

  @override
  String get failureSafeEncrypted =>
      'आपके दस्तावेज़ अब भी एन्क्रिप्टेड और सुरक्षित हैं।';

  @override
  String get commonUndo => 'पहले जैसा करें';

  @override
  String get commonBackToVault => 'अपने वॉल्ट पर वापस जाएँ';

  @override
  String get undoPageRemoved => 'पेज हटाया गया';

  @override
  String undoEntryDeleted(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'फ़ोटो मिटाई गई',
      'id': 'आईडी मिटाई गई',
      'signature': 'हस्ताक्षर मिटाया गया',
      'thumbprint': 'अंगूठे का निशान मिटाया गया',
      'document': 'दस्तावेज़ मिटाया गया',
      'other': 'आइटम मिटाया गया',
    });
    return '$_temp0';
  }

  @override
  String get exportShareInstead => 'इसके बजाय शेयर करें';

  @override
  String get savedNextAddPerson => 'किसी व्यक्ति में जोड़ें';

  @override
  String get editorNoEdges =>
      'पेज के किनारे नहीं मिले। कोने सेट करने के लिए क्रॉप पर टैप करें।';

  @override
  String get searchClear => 'खोज साफ़ करें';

  @override
  String backupRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बदलावों का बैकअप हो रहा है…',
      one: '1 बदलाव का बैकअप हो रहा है…',
      zero: 'बैकअप हो रहा है…',
    );
    return '$_temp0';
  }

  @override
  String get backupNeedsSignIn =>
      'बैकअप रुका है: Google में फिर से साइन इन करें';

  @override
  String backupOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ऑफ़लाइन। ऑनलाइन होते ही $count बदलावों का बैकअप होगा।',
      one: 'ऑफ़लाइन। ऑनलाइन होते ही 1 बदलाव का बैकअप होगा।',
      zero: 'ऑफ़लाइन। ऑनलाइन होते ही बैकअप फिर शुरू होगा।',
    );
    return '$_temp0';
  }

  @override
  String get backupDriveFull => 'बैकअप रुका है: आपकी Google Drive भर गई है';

  @override
  String get backupKeysChanged =>
      'बैकअप रुका है: इस फ़ोन की कुंजियाँ अपडेट करें';

  @override
  String get backupFailed =>
      'पिछला बैकअप पूरा नहीं हुआ। यह फिर से कोशिश करेगा।';

  @override
  String backupWaitingFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बदलावों का बैकअप बाकी है',
      one: '1 बदलाव का बैकअप बाकी है',
    );
    return '$_temp0';
  }

  @override
  String backupWaiting(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बदलाव बाकी · पिछला बैकअप $when',
      one: '1 बदलाव बाकी · पिछला बैकअप $when',
    );
    return '$_temp0';
  }

  @override
  String get backupNotYet => 'अभी तक बैकअप नहीं हुआ';

  @override
  String get backupJustNow => 'अभी-अभी बैकअप हुआ';

  @override
  String get exportSavesToDownloads =>
      'किसी एक पर टैप करें, फ़ाइल सीधे डाउनलोड में सेव हो जाएगी।';

  @override
  String formSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'formPhoto': 'ऑनलाइन फ़ॉर्म के लिए फ़ोटो',
      'formSignature': 'ऑनलाइन फ़ॉर्म के लिए हस्ताक्षर',
      'formThumb': 'ऑनलाइन फ़ॉर्म के लिए अंगूठे का निशान',
      'formDeclaration': 'ऑनलाइन फ़ॉर्म के लिए घोषणा',
      'other': 'फ़ॉर्म का साइज़',
    });
    return '$_temp0';
  }

  @override
  String get exportQuickOriginal => 'असली साइज़';

  @override
  String get exportQuickOriginalHint => 'पूरी क्वालिटी में JPG';

  @override
  String get exportQuickPdf => 'A4 PDF';

  @override
  String get exportQuickPrintHint => 'असली साइज़ में प्रिंट के लिए तैयार';

  @override
  String get exportQuickIdPdfHint => 'आगे और पीछे एक ही पेज पर, फ़ोटोकॉपी जैसा';

  @override
  String exportQuickDocPdfHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सभी $count पेज एक ही फ़ाइल में',
      one: 'एक A4 पेज',
    );
    return '$_temp0';
  }

  @override
  String get exportMoreOptions => 'और विकल्प';

  @override
  String get exportFewerOptions => 'कम विकल्प';

  @override
  String get exportSavedTitle => 'डाउनलोड में सेव हो गया';

  @override
  String get exportSavingToDownloads => 'डाउनलोड में सेव हो रहा है…';

  @override
  String get exportSaveFailed => 'डाउनलोड में सेव नहीं हो सका';

  @override
  String get exportSaveAgain => 'फिर से सेव करें';

  @override
  String get exportInDownloadsUnencrypted =>
      'डाउनलोड वाली कॉपी एन्क्रिप्ट नहीं है';

  @override
  String get warnPaddedToMinimumSize =>
      'पिक्सेल साइज़ बिल्कुल वैसा ही है। फ़ॉर्म के न्यूनतम साइज़ तक पहुँचाने के लिए कुछ खाली बाइट जोड़े गए हैं।';

  @override
  String get tabHome => 'होम';

  @override
  String get tabPeople => 'लोग';

  @override
  String get tabFiles => 'फ़ाइलें';

  @override
  String get filesSortByName => 'नाम से क्रमबद्ध करें';

  @override
  String get filesSortNewest => 'सबसे नए पहले';

  @override
  String addKindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'फ़ोटो',
      'id': 'आईडी',
      'document': 'दस्तावेज़',
      'other': 'आइटम',
    });
    return '$_temp0';
  }

  @override
  String get settingsLockRuleTitle => 'फ़ोन लॉक होने पर लॉक हो जाता है';

  @override
  String get settingsLockRuleBody =>
      'ऐप बदलने या dokki बंद करने पर यह खुला रहता है। पहले लॉक करना हो तो होम पर अभी लॉक करें पर टैप करें।';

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
