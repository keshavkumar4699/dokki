// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appTitle => 'dokki';

  @override
  String get bootFailureKeystoreTitle =>
      'हा फोन व्हॉल्ट सुरक्षित ठेवू शकत नाही';

  @override
  String get bootFailureKeystoreBody =>
      'dokki आपली मास्टर की फोनच्या सुरक्षित हार्डवेअरमध्ये (Android Keystore) ठेवते, आणि या डिव्हाइसने प्रतिसाद दिला नाही. तुमची कागदपत्रे कमकुवत सुरक्षेत ठेवण्याऐवजी dokki सुरू होणार नाही. फोन रीस्टार्ट केल्याने कधी कधी मदत होते; नाही झाल्यास, हे डिव्हाइस समर्थित नाही.';

  @override
  String get bootFailureDevVaultTitle => 'हा व्हॉल्ट टेस्ट बिल्डमधून तयार झाला';

  @override
  String get bootFailureDevVaultBody =>
      'या फोनवरील व्हॉल्ट dokki च्या डेव्हलपमेंट आवृत्तीने तयार केला, जी सुरक्षित हार्डवेअर वापरत नाही. प्रकाशित ॲप तो उघडणार नाही. नव्याने सुरुवात करण्यासाठी Android सेटिंग्जमध्ये dokki चे स्टोरेज साफ करा, किंवा तुमच्या Google Drive बॅकअपमधून रीस्टोअर करा.';

  @override
  String get bootFailureUnexpectedTitle => 'dokki सुरू होऊ शकले नाही';

  @override
  String get bootFailureUnexpectedBody =>
      'अ‍ॅप उघडताना काहीतरी चुकले. तुमच्या व्हॉल्टमध्ये काहीही बदललेले नाही. dokki बंद करून पुन्हा उघडा.';

  @override
  String get languageTitle => 'भाषा';

  @override
  String get languageFollowPhone => 'फोनची भाषा';

  @override
  String languageFollowPhoneCurrent(String language) {
    return 'फोनची भाषा ($language)';
  }

  @override
  String get languageMachineTranslated =>
      'इंग्रजीव्यतिरिक्त इतर भाषांतरे मशीनच्या मदतीने केली आहेत. काही विचित्र वाटल्यास इंग्रजी मजकूरच योग्य माना.';

  @override
  String get commonBack => 'मागे';

  @override
  String get commonContinue => 'पुढे जा';

  @override
  String get commonCopy => 'कॉपी करा';

  @override
  String get onboardingLookingForBackup =>
      'Google Drive मध्ये बॅकअप शोधत आहोत…';

  @override
  String get onboardingRestoreMyVault => 'माझ्या फाइल्स परत आणा';

  @override
  String get onboardingContinueWithGoogle => 'Google सह सुरू ठेवा';

  @override
  String get onboardingGoogleNote =>
      'सर्व काही एन्क्रिप्ट होऊन तुमच्या स्वतःच्या Google Drive मध्ये बॅकअप होते. तेच खाते कोणत्याही फोनवर सर्व परत आणते, म्हणून ते खाते सुरक्षित ठेवा.';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return 'तुमच्या फाइल्सचा बॅकअप $account मध्ये आहे, $date पासून.';
  }

  @override
  String get restoreWordsLabel => 'सहा शब्द, क्रमाने';

  @override
  String get restoreWordsAlwaysEnglish =>
      'अ‍ॅपची भाषा कोणतीही असो, हे शब्द इंग्रजीत असतात.';

  @override
  String get restoreWordsNext =>
      'पुढे, फोनच्या फिंगरप्रिंट, चेहरा किंवा स्क्रीन लॉकने हे तुम्हीच आहात याची खात्री करा.';

  @override
  String get restoreNoVault =>
      'या Google खात्याच्या Drive मध्ये कोणताही dokki व्हॉल्ट सापडला नाही.';

  @override
  String get restoringTitle => 'Drive मधून रीस्टोअर होत आहे…';

  @override
  String get restoringSubtitle =>
      'साइन इन होत आहे, सील केलेली कीरिंग आणत आहोत, तुमची की उघडत आहोत.';

  @override
  String get failureInvalidAssetTitle => 'हे झाले नाही';

  @override
  String get failureInvalidAssetDetail =>
      'आयटम विनंतीनुसार सेव्ह होऊ शकला नाही.';

  @override
  String get failureCorruptFileTitle => 'फाइल वाचता येत नाही';

  @override
  String get failureCorruptFileDetail =>
      'या इमेजचा डेटा खराब झाला आहे आणि उघडता येत नाही.';

  @override
  String get failureUnsupportedFormatTitle => 'ही इमेज समर्थित नाही';

  @override
  String get failureUnsupportedFormatDetail =>
      'JPEG, PNG किंवा WebP इमेज निवडा.';

  @override
  String get failureMissingVersionTitle => 'आवृत्ती सापडली नाही';

  @override
  String get failureMissingVersionDetail =>
      'ती आवृत्ती आता या व्हॉल्टमध्ये नाही.';

  @override
  String get failureBlobNotDownloadedTitle => 'अजून डाउनलोड होत आहे';

  @override
  String get failureBlobNotDownloadedDetail =>
      'हे दुसऱ्या डिव्हाइसवर जोडले होते आणि त्याची फाइल अजून इथे पोहोचलेली नाही. सिंक करा, मग पुन्हा प्रयत्न करा.';

  @override
  String get failureVersionNotRematerializableTitle =>
      'ही आवृत्ती पुन्हा तयार करता येत नाही';

  @override
  String get failureVersionNotRematerializableDetail =>
      'तिच्या संपादनात अशी एक पायरी होती जी पुन्हा चालवता येत नाही, त्यामुळे मूळ डेटा उरलेला नाही. इतर आवृत्त्यांवर परिणाम झालेला नाही.';

  @override
  String get failureEntryInvariantViolatedTitle => 'इथे परवानगी नाही';

  @override
  String get failureEntryInvariantViolatedDetail =>
      'या बदलामुळे आयटम चुकीच्या स्थितीत गेला असता.';

  @override
  String get failureEncryptionFailedTitle => 'एन्क्रिप्ट होऊ शकले नाही';

  @override
  String get failureEncryptionFailedDetail =>
      'काहीही सेव्ह झाले नाही. पुन्हा प्रयत्न करा.';

  @override
  String get failureIntegrityFailedTitle => 'अखंडता तपासणी अयशस्वी';

  @override
  String get failureIntegrityFailedDetail =>
      'ही फाइल dokki च्या बाहेर बदलली गेली होती आणि दाखवली जाणार नाही.';

  @override
  String get failureDecryptionFailedTitle => 'डिक्रिप्ट होऊ शकले नाही';

  @override
  String get failureDecryptionFailedDetail =>
      'व्हॉल्टची की ही फाइल उघडू शकत नाही.';

  @override
  String get failureVaultLockedTitle => 'व्हॉल्ट लॉक आहे';

  @override
  String get failureVaultLockedDetail => 'पुढे जाण्यासाठी अनलॉक करा.';

  @override
  String get failureKeystoreInvalidatedTitle => 'डिव्हाइसची की रीसेट झाली';

  @override
  String get failureKeystoreInvalidatedDetail =>
      'तुमचा व्हॉल्ट पुन्हा उघडण्यासाठी Google सह सुरू ठेवा.';

  @override
  String get failureBiometricChangedTitle => 'बायोमेट्रिक बदलले';

  @override
  String get failureBiometricChangedDetail =>
      'या फोनची सुरक्षा सेटिंग्ज बदलली, त्यामुळे dokki ची की काढली गेली. ती पुन्हा सेट करण्यासाठी Google सह सुरू ठेवा.';

  @override
  String get failureNoDeviceLockTitle => 'आधी स्क्रीन लॉक लावा';

  @override
  String get failureNoDeviceLockDetail =>
      'की सुरक्षित ठेवण्यासाठी dokki ला डिव्हाइसचा PIN, पॅटर्न किंवा पासवर्ड हवा.';

  @override
  String get failureHardwareFailureTitle => 'सुरक्षित हार्डवेअर उपलब्ध नाही';

  @override
  String get failureHardwareFailureDetail =>
      'हे डिव्हाइस आत्ता व्हॉल्ट अनलॉक करू शकत नाही.';

  @override
  String get failureKeyRotationFailedTitle => 'की बदलणे पूर्ण झाले नाही';

  @override
  String get failureKeyRotationFailedDetail =>
      'तुमचा डेटा मागील कीने अजूनही वाचता येतो.';

  @override
  String get failureKeyEpochUnknownTitle => 'दुसऱ्या डिव्हाइसवर की बदलल्या';

  @override
  String get failureKeyEpochUnknownDetail =>
      'दुसऱ्या फोनवरील जुन्या dokki ने की बदलल्या. पुढे जाण्यासाठी सेटिंग्जमध्ये त्या व्हॉल्टचा पिन टाका.';

  @override
  String get failureInsufficientStorageTitle => 'पुरेशी जागा नाही';

  @override
  String get failureInsufficientStorageDetail =>
      'या डिव्हाइसवर जागा मोकळी करा, मग पुन्हा प्रयत्न करा.';

  @override
  String get failureStorageIoTitle => 'स्टोरेज त्रुटी';

  @override
  String get failureStorageIoDetail => 'फाइल लिहिता किंवा वाचता आली नाही.';

  @override
  String get failureDatabaseTitle => 'डेटाबेस त्रुटी';

  @override
  String get failureDatabaseDetail => 'बदल नोंदवला गेला नाही.';

  @override
  String get failureMigrationFailedTitle => 'अपग्रेड अयशस्वी';

  @override
  String get failureMigrationFailedDetail =>
      'व्हॉल्ट डेटाबेस अपग्रेड होऊ शकला नाही. काहीही हरवले नाही.';

  @override
  String get failureInvalidExportDimensionsTitle => 'एक्सपोर्टचा आकार चुकीचा';

  @override
  String get failureInvalidExportDimensionsDetail =>
      'रुंदी, उंची आणि मार्जिन तपासा.';

  @override
  String get failureSizeUnattainableTitle =>
      'फाइल त्या आकारापर्यंत पोहोचू शकत नाही';

  @override
  String get failureSizeUnattainableDetail =>
      'सर्वात कमी गुणवत्तेतही परिणाम मर्यादेपेक्षा मोठा आहे. लहान करण्याची परवानगी द्या किंवा मर्यादा वाढवा.';

  @override
  String get failurePdfGenerationFailedTitle => 'PDF तयार झाली नाही';

  @override
  String get failurePdfGenerationFailedDetail => 'एक पान रेंडर होऊ शकले नाही.';

  @override
  String get failureImageProcessingFailedTitle => 'संपादन अयशस्वी';

  @override
  String get failureImageProcessingFailedDetail =>
      'इमेजवर बदल लागू होऊ शकला नाही. काहीही बदलले नाही.';

  @override
  String get failureNobodyInPictureTitle => 'या फोटोत कोणी सापडले नाही';

  @override
  String get failureNobodyInPictureDetail =>
      'पार्श्वभूमीसाठी व्यक्तीचा चेहरा आणि खांदे दिसतील असा फोटो हवा.';

  @override
  String get failureSyncAuthRequiredTitle => 'पुन्हा साइन इन करा';

  @override
  String get failureSyncAuthRequiredDetail =>
      'Google Drive प्रवेशाची मुदत संपली.';

  @override
  String get failureSwitchFilesTitle => 'काही फाइल्स फक्त Drive मध्ये आहेत';

  @override
  String get failureSwitchFilesDetail =>
      'आत्ता बॅकअप घ्या दाबा आणि त्या या फोनवर डाउनलोड होऊ द्या, मग खाते बदला.';

  @override
  String get failureSwitchOtherVaultTitle => 'त्या खात्यात दुसरा व्हॉल्ट आहे';

  @override
  String get failureSwitchOtherVaultDetail =>
      'ते आधीपासून दुसऱ्या dokki व्हॉल्टचा बॅकअप ठेवते. दुसरे खाते निवडा, म्हणजे दोन्ही मिसळणार नाहीत.';

  @override
  String get failureSyncTransportTitle => 'नेटवर्क समस्या';

  @override
  String get failureSyncTransportDetail =>
      'तुम्ही पुन्हा ऑनलाइन आल्यावर सिंक सुरू होईल.';

  @override
  String get failureCloudRateLimitedTitle => 'हळू केले जात आहे';

  @override
  String get failureCloudRateLimitedDetail =>
      'Google Drive ने थांबायला सांगितले. सिंक आपोआप पुन्हा प्रयत्न करेल.';

  @override
  String get failureCloudQuotaExceededTitle => 'Drive भरली आहे';

  @override
  String get failureCloudQuotaExceededDetail =>
      'Google Drive मध्ये जागा मोकळी होईपर्यंत अपलोड थांबले आहेत.';

  @override
  String get failureRemoteObjectMissingTitle => 'Drive मध्ये नाही';

  @override
  String get failureRemoteObjectMissingDetail =>
      'सिंक केलेली एक फाइल Drive मधून हटवली गेली. ती पुन्हा अपलोड केली जाईल.';

  @override
  String get failureRemoteObjectTamperedTitle => 'Drive फाइल नाकारली';

  @override
  String get failureRemoteObjectTamperedDetail =>
      'सिंक केलेली एक फाइल अखंडता तपासणीत अयशस्वी झाली आणि वेगळी ठेवली गेली.';

  @override
  String get failureVersionConflictTitle => 'दोन डिव्हाइसवर संपादित';

  @override
  String get failureVersionConflictDetail =>
      'दोन्ही आवृत्त्या ठेवल्या आहेत. कोणती दाखवायची ते निवडा.';

  @override
  String get failureSyncRequiresUpgradeTitle => 'dokki अपडेट करा';

  @override
  String get failureSyncRequiresUpgradeDetail =>
      'दुसऱ्या डिव्हाइसने असा डेटा लिहिला आहे जो ही आवृत्ती अजून वाचू शकत नाही.';

  @override
  String get failureCancelledTitle => 'रद्द केले';

  @override
  String get failureCancelledDetail => 'काहीही बदलले नाही.';

  @override
  String get failureInterruptedTitle => 'मध्येच थांबले';

  @override
  String get failureInterruptedDetail => 'हे आपोआप पुन्हा सुरू होईल.';

  @override
  String get failureUnknownTitle => 'काहीतरी चुकले';

  @override
  String get failureUnknownDetail => 'कृपया पुन्हा प्रयत्न करा.';

  @override
  String get failureWrongPassphraseTitle => 'चुकीचा पिन';

  @override
  String get failureActionChooseAnother => 'दुसरी निवडा';

  @override
  String get failureActionRetry => 'पुन्हा प्रयत्न करा';

  @override
  String get failureActionUnlock => 'अनलॉक करा';

  @override
  String get failureActionRecover => 'रिकव्हर करा';

  @override
  String get failureActionOpenSettings => 'सेटिंग्ज उघडा';

  @override
  String get failureActionFreeUpSpace => 'जागा मोकळी करा';

  @override
  String get failureActionSignIn => 'साइन इन करा';

  @override
  String get failureActionReview => 'पाहा';

  @override
  String entryTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'फोटो',
      'id': 'ओळखपत्र',
      'signature': 'सही',
      'thumbprint': 'अंगठ्याचा ठसा',
      'document': 'कागदपत्र',
      'other': 'आयटम',
    });
    return '$_temp0';
  }

  @override
  String entryTypePlural(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'फोटो',
      'id': 'ओळखपत्रे',
      'signature': 'सह्या',
      'thumbprint': 'अंगठ्याचे ठसे',
      'document': 'कागदपत्रे',
      'other': 'आयटम',
    });
    return '$_temp0';
  }

  @override
  String entryTypeHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'पासपोर्ट फोटो, हेडशॉट, कोणतीही एक इमेज.',
      'id': 'कार्डची पुढची आणि मागची बाजू, एकत्र संपादित.',
      'signature': 'पांढऱ्यावर तुमची सही, फॉर्मवर लावण्यासाठी तयार.',
      'thumbprint':
          'अंगठ्याला शाई लावून साध्या पांढऱ्या कागदावर दाबा, मग चांगल्या प्रकाशात अगदी वरून फोटो घ्या. संपादन → फिल्टर → शार्पन ठसा स्पष्ट करते.',
      'document':
          'अनेक पाने: पाने जोडा, क्रम बदला, नंतर एक PDF म्हणून एक्सपोर्ट करा.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String entryUntitled(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'नाव नसलेला फोटो',
      'id': 'नाव नसलेले ओळखपत्र',
      'signature': 'नाव नसलेली सही',
      'thumbprint': 'नाव नसलेला अंगठ्याचा ठसा',
      'document': 'नाव नसलेले कागदपत्र',
      'other': 'नाव नसलेले',
    });
    return '$_temp0';
  }

  @override
  String entryPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पाने',
      one: '1 पान',
    );
    return '$_temp0';
  }

  @override
  String entrySideCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बाजू',
      one: '1 बाजू',
    );
    return '$_temp0';
  }

  @override
  String get homeLockNow => 'आत्ता लॉक करा';

  @override
  String get homeSettings => 'सेटिंग्ज';

  @override
  String get homeEmptyTitle => 'तुमचा व्हॉल्ट रिकामा आहे';

  @override
  String get homeEmptyMessage =>
      'फोटो, ओळखपत्र किंवा कागदपत्र जोडण्यासाठी + दाबा. येताक्षणी सर्व काही एन्क्रिप्ट होते.';

  @override
  String homeEmptyFiltered(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'अजून कोणतेही फोटो नाहीत',
      'id': 'अजून कोणतेही ओळखपत्र नाही',
      'signature': 'अजून कोणतीही सही नाही',
      'thumbprint': 'अजून कोणताही अंगठ्याचा ठसा नाही',
      'document': 'अजून कोणतेही कागदपत्र नाही',
      'other': 'अजून काहीही नाही',
    });
    return '$_temp0';
  }

  @override
  String get homeAdd => 'जोडा';

  @override
  String get homeNoMatches => 'काहीही जुळले नाही';

  @override
  String get homeNoMatchesMessage => 'दुसरे काहीतरी शोधून पाहा.';

  @override
  String get homeFilterAll => 'सर्व';

  @override
  String get commonClear => 'साफ करा';

  @override
  String get commonRetry => 'पुन्हा प्रयत्न करा';

  @override
  String get sourceCamera => 'कॅमेरा';

  @override
  String get sourceGallery => 'गॅलरी';

  @override
  String get sourcePdf => 'PDF';

  @override
  String get unlockTitle => 'dokki लॉक आहे';

  @override
  String get unlockButton => 'अनलॉक करा';

  @override
  String get unlockPromptTitle => 'dokki अनलॉक करा';

  @override
  String get unlockPromptSubtitle =>
      'तुमचा फिंगरप्रिंट, चेहरा किंवा स्क्रीन लॉक वापरा';

  @override
  String get unlockKeyInvalidated =>
      'या फोनचा स्क्रीन लॉक बदलला, म्हणून Android ने dokki ची की काढून टाकली. ज्या Google खात्यात तुमचा बॅकअप आहे त्यानेच सुरू ठेवा, म्हणजे सर्व काही पुन्हा उघडेल.';

  @override
  String get unlockReasonUser =>
      'फिंगरप्रिंट, चेहरा किंवा स्क्रीन लॉकने अनलॉक करेपर्यंत तुमचे दस्तऐवज सील राहतात.';

  @override
  String get unlockReasonPlatform => 'फोन लॉक झाल्यावर लॉक झाले.';

  @override
  String get openingVault => 'तुमचा व्हॉल्ट उघडत आहे…';

  @override
  String get openingTryAgain => 'पुन्हा प्रयत्न करा';

  @override
  String get openingLock => 'लॉक करा';

  @override
  String get timeJustNow => 'आत्ताच';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मिनिटांपूर्वी',
      one: '1 मिनिटापूर्वी',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count तासांपूर्वी',
      one: '1 तासापूर्वी',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'काल';

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिवसांपूर्वी',
      one: '1 दिवसापूर्वी',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'रद्द करा';

  @override
  String get commonDelete => 'हटवा';

  @override
  String get commonShare => 'शेअर करा';

  @override
  String get commonSaveToDownloads => 'डाउनलोडमध्ये सेव्ह करा';

  @override
  String get detailRemove => 'काढा';

  @override
  String get detailDeletedTitle => 'हा आयटम हटवला गेला';

  @override
  String get detailDeletedMessage => 'हे आता व्हॉल्टमध्ये नाही.';

  @override
  String get detailEditDetails => 'तपशील संपादित करा';

  @override
  String get detailActionEdit => 'संपादन';

  @override
  String get detailActionHistory => 'इतिहास';

  @override
  String get detailSectionDetails => 'तपशील';

  @override
  String get detailSectionPages => 'पाने';

  @override
  String get detailSectionRecentExports => 'अलीकडील एक्सपोर्ट';

  @override
  String get slotFront => 'पुढची बाजू';

  @override
  String get slotBack => 'मागची बाजू';

  @override
  String slotPageOf(int page, int total) {
    return 'पान $page / $total';
  }

  @override
  String exportStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'CANCELLED': 'रद्द',
      'FAILED': 'अयशस्वी',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportAgain => 'पुन्हा एक्सपोर्ट करा';

  @override
  String get exportKeptUntilToday => 'आजपर्यंत ठेवले';

  @override
  String get exportKeptUntilTomorrow => 'उद्यापर्यंत ठेवले';

  @override
  String exportKeptForDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आणखी $count दिवस ठेवले जाईल',
    );
    return '$_temp0';
  }

  @override
  String exportPaperName(String paper) {
    String _temp0 = intl.Intl.selectLogic(paper, {
      'A5': 'A5',
      'LETTER': 'Letter',
      'LEGAL': 'Legal',
      'CUSTOM': 'सानुकूल आकार',
      'other': 'A4',
    });
    return '$_temp0';
  }

  @override
  String exportPurposePdf(String layout, String paper) {
    String _temp0 = intl.Intl.selectLogic(layout, {
      'sideBySide': '$paper PDF, शेजारी शेजारी',
      'vertical': '$paper PDF, वर-खाली',
      'grid': '$paper PDF, प्रत्येक पानावर 4',
      'flow': '$paper PDF, कार्ड आकारात',
      'tile': '$paper PDF, प्रिंट शीट',
      'other': '$paper PDF',
    });
    return '$_temp0';
  }

  @override
  String get exportPurposeLossless => 'लॉसलेस PNG';

  @override
  String exportPurposeEmail(String size) {
    return 'ईमेलसाठी योग्य (≈$size)';
  }

  @override
  String get presetFullQuality => 'पूर्ण गुणवत्ता';

  @override
  String get warnTargetSizeMissed =>
      'मागितलेल्या आकाराच्या 10% मध्ये आणता आले नाही; हे सर्वात जवळचे आहे.';

  @override
  String get warnQualityFloorReached =>
      'इथपर्यंत येण्यासाठी किमान गुणवत्तेपर्यंत कॉम्प्रेस केले.';

  @override
  String get warnUpscaledBeyondSource => 'मूळपेक्षा मोठे — ते मोठे केले गेले.';

  @override
  String get warnSourceEvicted =>
      'ही आवृत्ती आधी तिच्या संपादन इतिहासातून पुन्हा तयार केली.';

  @override
  String get warnAspectRatioAdjusted => 'बसवण्यासाठी गुणोत्तर बदलले.';

  @override
  String get warnSourceChanged =>
      'नेमकी आवृत्ती उरली नव्हती; त्याऐवजी सध्याची वापरली.';

  @override
  String get warnSuboptimalDpi => 'त्या आकारासाठी प्रिंट रिझोल्यूशनपेक्षा कमी.';

  @override
  String get warnDimensionsReducedForSize =>
      'तुम्ही ठरवलेल्या आकारात बसवण्यासाठी लहान केले — तोच आकार, कमी पिक्सेल.';

  @override
  String get warnBelowMinimumSize =>
      'तुम्ही ठरवलेल्या किमान आकारापर्यंत पोहोचता आले नाही; मूळ फाइलमधून यापेक्षा मोठे होत नाही.';

  @override
  String get commonSave => 'सेव्ह करा';

  @override
  String get commonClose => 'बंद करा';

  @override
  String get commonReset => 'रीसेट';

  @override
  String get editTitle => 'संपादन';

  @override
  String get editUndo => 'पूर्ववत करा';

  @override
  String get editPreviewUnavailable => 'प्रिव्ह्यू उपलब्ध नाही';

  @override
  String get editHintIdle =>
      'संपादने आधी इथे दिसतात. सेव्ह करेपर्यंत काहीही बदलत नाही.';

  @override
  String editHintPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count संपादने बाकी. सेव्ह केल्यावर एक नवीन आवृत्ती तयार होते; सध्याची इतिहासात राहते.',
      one:
          '1 संपादन बाकी. सेव्ह केल्यावर एक नवीन आवृत्ती तयार होते; सध्याची इतिहासात राहते.',
    );
    return '$_temp0';
  }

  @override
  String get editToolStraighten => 'सरळ करा';

  @override
  String get editToolCrop => 'क्रॉप';

  @override
  String get editToolRotate => 'फिरवा';

  @override
  String get editToolFilter => 'फिल्टर';

  @override
  String get editToolBackdrop => 'पार्श्वभूमी';

  @override
  String adjustTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'brightness': 'उजळपणा',
      'contrast': 'कॉन्ट्रास्ट',
      'exposure': 'एक्सपोजर',
      'highlights': 'हायलाइट्स',
      'shadows': 'सावल्या',
      'color': 'रंग',
      'warmth': 'उबदारपणा',
      'sharpness': 'तीक्ष्णता',
      'other': 'समायोजन',
    });
    return '$_temp0';
  }

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'original': 'मूळ',
      'magicColor': 'मॅजिक कलर',
      'magicCard': 'मॅजिक कलर',
      'noShadow': 'सावलीशिवाय',
      'lighten': 'उजळ करा',
      'grayscale': 'ग्रेस्केल',
      'blackAndWhite': 'कृष्णधवल',
      'boldPrint': 'गडद छपाई',
      'inkSaver': 'कमी शाई',
      'cleanInk': 'स्वच्छ शाई',
      'blackInk': 'काळी शाई',
      'blueInk': 'निळी शाई',
      'sharpen': 'शार्पन',
      'auto': 'ऑटो',
      'bright': 'उजळ',
      'vivid': 'गडद रंग',
      'crisp': 'सुस्पष्ट',
      'warm': 'उबदार',
      'cool': 'थंड',
      'monochrome': 'कृष्णधवल',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String editUseOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सर्व $count पानांवर लावा',
    );
    return '$_temp0';
  }

  @override
  String get editUseOnBothSides => 'दोन्ही बाजूंना लावा';

  @override
  String editOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सर्व $count पानांवर लावले',
    );
    return '$_temp0';
  }

  @override
  String get editOnBothSides => 'दोन्ही बाजूंना लावले';

  @override
  String get editBefore => 'आधी';

  @override
  String get editBeforeHint => 'चित्र आधी कसे होते ते पाहण्यासाठी दाबून ठेवा';

  @override
  String get editBackdropSubtitle =>
      'व्यक्ती ओळखते, तिच्या मागचे सर्व काही काढते आणि तिथे तुम्ही निवडलेला रंग भरते. हे फोनवरच चालते; फोटो कुठेही अपलोड होत नाही.';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'फिकट निळा',
      'white': 'पांढरा',
      'offWhite': 'ऑफ-व्हाइट',
      'grey': 'राखाडी',
      'red': 'लाल',
      'own': 'तुमचा रंग',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get backdropTouchUp => 'पुसा किंवा परत आणा';

  @override
  String get backdropRemove => 'काढा';

  @override
  String get backdropWorking => 'व्यक्ती शोधत आहे…';

  @override
  String get brushErase => 'पुसा';

  @override
  String get brushRestore => 'परत आणा';

  @override
  String get brushSize => 'ब्रशचा आकार';

  @override
  String get brushWhole => 'संपूर्ण चित्र दाखवा';

  @override
  String get brushEraseHint =>
      'जे काढायचे आहे त्यावर बोट फिरवा. दोन बोटांनी झूम करा.';

  @override
  String get brushRestoreHint =>
      'जे राहून गेले आहे त्यावर बोट फिरवा: ते फिकट दिसते. दोन बोटांनी झूम करा.';

  @override
  String get eraserAll => 'सर्व काही';

  @override
  String get eraserAllHint =>
      'जे काढायचे आहे त्यावर बोट फिरवा: तिथे स्वच्छ कागद येतो. दोन बोटांनी झूम करा.';

  @override
  String get eraserStains => 'फक्त डाग';

  @override
  String get eraserStainsHint =>
      'डागावर बोट फिरवा: लिखाण राहते, बाकीचे स्वच्छ होते. दोन बोटांनी झूम करा.';

  @override
  String get editChipRotated => 'फिरवले';

  @override
  String get editChipCropped => 'क्रॉप केले';

  @override
  String get editChipStraightened => 'सरळ केले';

  @override
  String editChipBackdrop(String color) {
    return 'पार्श्वभूमी: $color';
  }

  @override
  String get editChipTouchedUp => 'कटआउट दुरुस्त केले';

  @override
  String get editSaving => 'सेव्ह होत आहे…';

  @override
  String editSavingOf(int done, int total) {
    return '$total पैकी $done सेव्ह होत आहे…';
  }

  @override
  String get editDiscardTitle => 'संपादने टाकून द्यायची?';

  @override
  String get editDiscardBody => 'अजून काहीही सेव्ह झालेले नाही.';

  @override
  String get editKeepEditing => 'संपादन सुरू ठेवा';

  @override
  String get editDiscard => 'टाकून द्या';

  @override
  String get cropFree => 'मुक्त';

  @override
  String get cropHint =>
      'कोपरे ओढा, किंवा आकार लॉक करण्यासाठी एखादा आकार निवडा.';

  @override
  String get cropSquare => 'चौरस';

  @override
  String get cropA4Page => 'A4 पान';

  @override
  String printSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passport': 'पासपोर्ट 35 × 45',
      'stamp': 'स्टॅम्प 20 × 25',
      'visa': 'व्हिसा 2 × 2 in',
      'square': 'चौरस 1:1',
      'postcard': 'पोस्टकार्ड 4 × 6 in',
      'formBox': 'फॉर्म बॉक्स 35 × 15',
      'wide': 'रुंद 50 × 20',
      'cheque': 'चेक 60 × 15',
      'impression': 'ठसा 30 × 30',
      'small': 'लहान 20 × 20',
      'box': 'बॉक्स 35 × 35',
      'card': 'कार्ड 85.6 × 54',
      'halfCard': 'अर्धे कार्ड 43 × 54',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get cornerTitle => 'कोपरे जुळवा';

  @override
  String get cornerAuto => 'ऑटो';

  @override
  String get cornerNotConvex =>
      'कोपरे एकमेकांना ओलांडू नयेत: आकार बहिर्वक्र ठेवा.';

  @override
  String get cornerNothingFound =>
      'कडा आपोआप सापडल्या नाहीत — कोपरे कागदपत्रावर ओढा.';

  @override
  String get cornerDrag => 'कोपरे कागदपत्राच्या कडांवर ओढा.';

  @override
  String get historyExplain =>
      'मूळ कायम ठेवले जाते. अलीकडील संपादने त्यांचे पिक्सेल ठेवतात; जुनी त्यांची कृती ठेवतात आणि गरजेनुसार पुन्हा तयार होतात.';

  @override
  String get historyOriginal => 'मूळ';

  @override
  String get historyDownloading => 'Drive मधून डाउनलोड होत आहे';

  @override
  String get historyRebuilds => 'गरजेनुसार पुन्हा तयार होते';

  @override
  String get historyUnavailable => 'उपलब्ध नाही';

  @override
  String get historyCurrent => 'सध्याची';

  @override
  String opName(String op) {
    String _temp0 = intl.Intl.selectLogic(op, {
      'crop': 'क्रॉप',
      'perspective': 'सरळ',
      'rotate': 'फिरवले',
      'brightness': 'उजळपणा',
      'contrast': 'कॉन्ट्रास्ट',
      'exposure': 'एक्सपोजर',
      'sharpen': 'शार्प',
      'denoise': 'नॉइज कमी',
      'resize': 'आकार बदल',
      'filter': 'फिल्टर',
      'background': 'पार्श्वभूमी',
      'adjust': 'समायोजन',
      'erase': 'पुसले',
      'other': 'संपादन',
    });
    return '$_temp0';
  }

  @override
  String get detailsFieldTitle => 'शीर्षक';

  @override
  String get detailsFieldNote => 'टीप';

  @override
  String get detailsFieldTags => 'टॅग';

  @override
  String get detailsTagsHelper => 'स्वल्पविरामाने वेगळे करा';

  @override
  String get commonDone => 'झाले';

  @override
  String get downloadsUnavailable => 'या डिव्हाइसमध्ये डाउनलोड फोल्डर नाही.';

  @override
  String downloadsSaved(String name) {
    return 'डाउनलोडमध्ये सेव्ह झाले: $name';
  }

  @override
  String downloadsSavedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फाइल्स डाउनलोडमध्ये सेव्ह झाल्या',
    );
    return '$_temp0';
  }

  @override
  String dimensionMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'source': 'मूळ आकार',
      'common': 'सामान्य आकार',
      'pixels': 'पिक्सेल',
      'cm': 'सेंटीमीटर',
      'inch': 'इंच',
      'ratio': 'गुणोत्तर',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ratioPreset(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'square': 'चौरस 1:1',
      'portrait34': 'पोर्ट्रेट 3:4',
      'landscape43': 'लँडस्केप 4:3',
      'portrait23': 'पोर्ट्रेट 2:3',
      'widescreen916': 'वाइडस्क्रीन 9:16',
      'passport': 'पासपोर्ट फोटो',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportTitle => 'एक्सपोर्ट';

  @override
  String get exportImagesTitle => 'स्वतंत्र इमेज';

  @override
  String get exportImagesHintSides =>
      'पुढची आणि मागची बाजू दोन JPG फाइल्स म्हणून, कॉम्प्रेस केलेल्या, मूळ आकारात.';

  @override
  String exportImagesHintPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count पाने $count JPG फाइल्स म्हणून, कॉम्प्रेस केलेल्या, मूळ आकारात.',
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
  String get exportKeepTitle => 'फाइल 7 दिवस ठेवा';

  @override
  String get exportKeepSubtitle =>
      'पुन्हा एक्सपोर्ट न करता इतिहासातून पुन्हा शेअर करा. ती व्हॉल्टमध्ये एन्क्रिप्टेड राहते.';

  @override
  String get exportPagesNone => 'किमान एक पान निवडा.';

  @override
  String exportPagesOne(int total) {
    return '$total पैकी 1 पान · JPG किंवा PDF';
  }

  @override
  String exportPagesSome(int count, int total) {
    return '$total पैकी $count पाने · PDF';
  }

  @override
  String get exportPages => 'पाने';

  @override
  String get exportAllPages => 'सर्व पाने';

  @override
  String get exportPaper => 'कागद';

  @override
  String get exportLayout => 'मांडणी';

  @override
  String get exportPortrait => 'पोर्ट्रेट';

  @override
  String get exportLandscape => 'लँडस्केप';

  @override
  String get exportPerPage => 'प्रत्येक पानावर';

  @override
  String get exportPerPageCard => 'कार्ड';

  @override
  String get exportPerPageSide => '2 शेजारी';

  @override
  String get exportPerPageStack => '2 वर-खाली';

  @override
  String exportEachCopyPrints(String size) {
    return 'प्रत्येक प्रत $size मध्ये प्रिंट होईल.';
  }

  @override
  String exportCopyPrintsAtShape(int width, int height, String name) {
    return 'या इमेजच्या आकारात प्रत्येक प्रत $width × $height mm मध्ये प्रिंट होईल. अचूक बसण्यासाठी संपादनात $name वर क्रॉप करा.';
  }

  @override
  String get exportPrintSize => 'प्रिंट आकार';

  @override
  String get exportFitPage => 'पानात बसवा';

  @override
  String get exportCopies => 'प्रती';

  @override
  String get exportDimensions => 'माप';

  @override
  String get exportPickSize => 'एक आकार निवडा.';

  @override
  String exportSizeAtDpi(String size, int dpi, int width, int height) {
    return '$size, $dpi dpi वर — $width × $height px.';
  }

  @override
  String get exportLongEdge => 'लांब बाजू (px)';

  @override
  String get exportWidth => 'रुंदी';

  @override
  String get exportHeight => 'उंची';

  @override
  String get exportDpi => 'DPI';

  @override
  String get exportNeedWidthOrHeight => 'रुंदी किंवा उंची (किंवा दोन्ही) टाका.';

  @override
  String get exportSizeRange => 'आकार मर्यादा';

  @override
  String get exportMinKb => 'किमान (KB)';

  @override
  String get exportNoFloor => 'किमान नाही';

  @override
  String get exportMaxKb => 'कमाल (KB)';

  @override
  String get exportNoCeiling => 'कमाल नाही';

  @override
  String get exportRangeInvalid => 'किमान, कमालपेक्षा मोठा नसावा.';

  @override
  String get exportRangeBestEffort =>
      'शक्य तितका प्रयत्न: मजकूर नेमका त्या मर्यादेपर्यंत पोहोचू शकला नाही तर कॉम्प्रेशन थोडे बाहेर जाऊ शकते.';

  @override
  String get footerTitle => 'फोटोखाली फूटर';

  @override
  String get footerSubtitle =>
      'प्रत्येक प्रतीखालच्या पट्टीत छापले जाते, जसे फॉर्म मागतो.';

  @override
  String get footerName => 'नाव';

  @override
  String get footerNameHint => 'फक्त तारखेसाठी रिकामे ठेवा';

  @override
  String get footerAddDate => 'आजची तारीख जोडा';

  @override
  String get footerBandNote =>
      'ही ओळ चित्राखाली 6 mm पट्टीत येते; चित्र तुम्ही निवडलेल्या प्रिंट आकारातच राहते.';

  @override
  String get footerLatinOnly =>
      'छापलेला फूटर फक्त लॅटिन अक्षरे घेतो. नाव इंग्रजी अक्षरांत (A–Z) लिहा म्हणजे ते योग्य छापले जाईल.';

  @override
  String presetName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'full': 'पूर्ण गुणवत्ता',
      'a4pdf': 'A4 PDF (प्रिंटसाठी तयार)',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String presetHint(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'a4pdf':
          'प्रत्येक स्कॅन एका A4 पानावर; ओळखपत्राच्या पुढच्या-मागच्या बाजू कार्ड आकारात, फोटोकॉपीसारख्या.',
      'other': 'प्रिंट आणि नोंदींसाठी सर्वोत्तम.',
    });
    return '$_temp0';
  }

  @override
  String get exportExporting => 'एक्सपोर्ट होत आहे';

  @override
  String get exportReadyTitle => 'शेअरसाठी तयार';

  @override
  String get exportLeavesUnencrypted =>
      'शेअर केल्यावर एन्क्रिप्शनशिवाय व्हॉल्टबाहेर जाते';

  @override
  String get exportKeptSevenDays => '7 दिवसांसाठी ठेवले';

  @override
  String get exportStageChecking => 'विनंती तपासत आहोत…';

  @override
  String get exportStagePages => 'पाने शोधत आहोत…';

  @override
  String get exportStagePreparing => 'डिक्रिप्ट आणि तयार करत आहोत…';

  @override
  String get exportStageSizing => 'योग्य आकार शोधत आहोत…';

  @override
  String get exportStageEncoding => 'एन्कोड करत आहोत…';

  @override
  String get exportStageSealing => 'परिणाम सील करत आहोत…';

  @override
  String get exportStageRecording => 'नोंद करत आहोत…';

  @override
  String get settingsSecurity => 'सुरक्षा';

  @override
  String settingsModifiedDevice(String signals) {
    return 'या डिव्हाइसमध्ये बदलांची चिन्हे आहेत ($signals). धोक्यात असलेल्या डिव्हाइसवर उघडलेला व्हॉल्ट सुरक्षित ठेवता येत नाही.';
  }

  @override
  String get settingsDevKeysTitle => 'डेव्हलपमेंट बिल्ड: सॉफ्टवेअर की';

  @override
  String get settingsDevKeysBody =>
      'की फोनच्या सुरक्षित हार्डवेअरमध्ये नाही, सॉफ्टवेअरमध्ये ठेवल्या जातात. हे बिल्ड चाचणीसाठी आहे, खऱ्या कागदपत्रांसाठी नाही.';

  @override
  String get settingsHardwareKeysTitle => 'हार्डवेअर-सुरक्षित की';

  @override
  String get settingsHardwareKeysBody =>
      'या फोनवर तुमच्या फाइल्सची की त्याच्या सुरक्षित हार्डवेअरमध्ये राहते आणि फक्त तुमच्या फिंगरप्रिंट, चेहरा किंवा स्क्रीन लॉकनेच उघडते.';

  @override
  String get settingsRotateKeys => 'एन्क्रिप्शन की बदला';

  @override
  String get settingsRotateKeysIdle =>
      'नवीन मास्टर की; प्रत्येक फाइल तिच्यात पुन्हा गुंडाळली जाते';

  @override
  String settingsRotateKeysRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'फाइल नवीन कीमध्ये गुंडाळल्या जात आहेत: $count बाकी. या दरम्यान व्हॉल्ट वापरता येतो.',
    );
    return '$_temp0';
  }

  @override
  String get settingsStorage => 'स्टोरेज';

  @override
  String get settingsAbout => 'माहिती';

  @override
  String settingsDevice(String id) {
    return 'डिव्हाइस $id';
  }

  @override
  String get settingsPrivacyNote =>
      'dokki कोणताही सर्व्हर चालवत नाही: आमच्याकडे काहीही येत नाही. तुम्ही शेअर किंवा सेव्ह केल्यावरच फाइल्स या फोनबाहेर जातात, किंवा एन्क्रिप्ट होऊन तुमच्या स्वतःच्या Google Drive मध्ये.';

  @override
  String get storageMeasuring => 'मोजत आहोत…';

  @override
  String get storageVault => 'व्हॉल्ट स्टोरेज';

  @override
  String storageBreakdown(
    String documents,
    String thumbnails,
    String exports,
    String sync,
  ) {
    return 'कागदपत्रे $documents · थंबनेल $thumbnails · एक्सपोर्ट $exports · सिंक $sync';
  }

  @override
  String storageTotal(String total) {
    return 'एकूण $total';
  }

  @override
  String storageTotalFree(String total, String free) {
    return 'एकूण $total · $free मोकळे';
  }

  @override
  String get storageNearlyFull =>
      'स्टोरेज जवळजवळ भरले आहे. आधी थंबनेल लहान होतात; जागा होईपर्यंत नवीन इम्पोर्ट थांबतात.';

  @override
  String get syncConnect => 'Google Drive मध्ये बॅकअप घ्या';

  @override
  String get syncConnectBody =>
      'सर्व गोष्टींच्या एन्क्रिप्टेड प्रती तुमच्या स्वतःच्या Drive मध्ये जातात. तेच Google खाते कोणत्याही फोनवर सर्व परत आणते.';

  @override
  String get syncConnected => 'Google Drive जोडलेले';

  @override
  String get syncSwitchAccount => 'बदला';

  @override
  String get syncSwitchTitle => 'दुसऱ्या खात्यात बॅकअप घ्यायचा?';

  @override
  String syncSwitchBody(String email) {
    return 'ज्या Google खात्यात बॅकअप घ्यायचा ते निवडा. संपूर्ण व्हॉल्ट तिथे सुरुवातीपासून अपलोड होईल; $email मधील बॅकअप आहे तसाच राहील.';
  }

  @override
  String get syncSwitchBodyUnknown =>
      'ज्या Google खात्यात बॅकअप घ्यायचा ते निवडा. संपूर्ण व्हॉल्ट तिथे सुरुवातीपासून अपलोड होईल; जुना बॅकअप आहे तसाच राहील.';

  @override
  String get syncSwitchChoose => 'खाते निवडा';

  @override
  String syncSwitchedTo(String email) {
    return 'आता $email मध्ये बॅकअप होत आहे';
  }

  @override
  String syncConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पाहण्यासाठी $count संघर्ष',
      one: 'पाहण्यासाठी 1 संघर्ष',
    );
    return '$_temp0';
  }

  @override
  String get syncKeysRotatedTitle => 'दुसऱ्या डिव्हाइसवर की बदलल्या';

  @override
  String get syncKeysRotatedBody =>
      'दुसऱ्या फोनवरील जुन्या dokki ने त्या बदलल्या. त्या व्हॉल्टचा पिन टाका; तोपर्यंत बॅकअप थांबेल.';

  @override
  String get syncNow => 'आत्ता बॅकअप घ्या';

  @override
  String get syncDisconnect => 'डिस्कनेक्ट करा';

  @override
  String get syncDisconnectBody =>
      'Drive मधील सील केलेला डेटा राहतो; हे डिव्हाइस सिंक करणे थांबवते.';

  @override
  String get mergeKeysTitle => 'एन्क्रिप्शन की अपडेट करा';

  @override
  String get mergeKeysBody =>
      'दुसऱ्या फोनवरील जुन्या dokki ने व्हॉल्टच्या की बदलल्या. त्या व्हॉल्टचा पिन नव्या की उघडतो, आणि तुमच्या फोनचा लॉक त्यांना या फोनवर सील करतो.';

  @override
  String get mergeKeysUpToDate => 'की आधीच अद्ययावत होत्या.';

  @override
  String get mergeKeysUpdated => 'की अपडेट झाल्या. सिंक सुरू आहे.';

  @override
  String get mergeKeysUpdate => 'की अपडेट करा';

  @override
  String get mergeKeysNotNow => 'आत्ता नको';

  @override
  String get rotateKeysBody =>
      'एक नवी मास्टर की तयार होते आणि व्हॉल्ट लगेच तिच्याकडे वळतो. मग तुमच्या फाइल्स पार्श्वभूमीत तिच्यात पुन्हा गुंडाळल्या जातात (त्यांचा मजकूर पुन्हा एन्क्रिप्ट होत नाही); ते पूर्ण होईपर्यंत जुनी की वाचता येते. आधी तुमचा फोन त्याचा लॉक उघडायला सांगतो.';

  @override
  String get rotateKeysDone =>
      'की बदलल्या. फाइल पार्श्वभूमीत पुन्हा गुंडाळल्या जात आहेत.';

  @override
  String get rotateKeysRotating => 'बदलत आहोत…';

  @override
  String get rotateKeysRotate => 'की बदला';

  @override
  String scanTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'फोटो काढा',
      'id': 'ओळखपत्र स्कॅन करा',
      'signature': 'सही स्कॅन करा',
      'thumbprint': 'अंगठ्याचा ठसा स्कॅन करा',
      'document': 'कागदपत्र स्कॅन करा',
      'other': 'स्कॅन करा',
    });
    return '$_temp0';
  }

  @override
  String get scanFindPage => 'कॅमेरा पानाकडे धरा';

  @override
  String scanHoldSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'कार्ड सापडले. स्थिर धरा आणि शटर दाबा.',
      'other': 'पान सापडले. स्थिर धरा आणि शटर दाबा.',
    });
    return '$_temp0';
  }

  @override
  String scanHintFor(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'चेहरा फ्रेमच्या आत घ्या, मग शटर दाबा.',
      'id': 'कार्ड फ्रेमच्या आत घ्या.',
      'signature': 'सही रुंद फ्रेमच्या आत घ्या.',
      'thumbprint': 'अंगठ्याचा ठसा रुंद फ्रेमच्या आत घ्या.',
      'document': 'कॅमेरा पानाकडे धरा',
      'other': 'तयार झाल्यावर शटर दाबा.',
    });
    return '$_temp0';
  }

  @override
  String get scanElse => 'दुसरे काही आहे? वर निवडा.';

  @override
  String get scanFrontFirst => 'आधी पुढची बाजू, मग मागची.';

  @override
  String get scanBackTitle => 'आता मागची बाजू';

  @override
  String get scanBackHint => 'कार्ड उलटे करून फ्रेमच्या आत घ्या.';

  @override
  String get scanFrontOnly => 'फक्त पुढची';

  @override
  String get scanSeveral => 'अनेक पाने';

  @override
  String scanNextPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पाने झाली. आता पुढचे पान दाखवा.',
      one: '1 पान झाले. आता पुढचे पान दाखवा.',
    );
    return '$_temp0';
  }

  @override
  String get scanShutter => 'फोटो काढा';

  @override
  String get scanTorch => 'फ्लॅश';

  @override
  String get scanFailed => 'फोटो काढता आला नाही. पुन्हा प्रयत्न करा.';

  @override
  String get scanNoPermissionTitle => 'dokki ला कॅमेरा हवा आहे';

  @override
  String get scanNoPermissionBody =>
      'इथे स्कॅन करण्यासाठी कॅमेऱ्याची परवानगी द्या. फोटो थेट तुमच्या व्हॉल्टमध्ये जातात, फोनच्या गॅलरीत कधीच नाही. तुम्ही गॅलरीतूनही इमेज निवडू शकता.';

  @override
  String get scanNoCameraTitle => 'कॅमेरा उपलब्ध नाही';

  @override
  String get scanNoCameraBody =>
      'या फोनचा कॅमेरा उघडता आला नाही. त्याऐवजी गॅलरीतून इमेज निवडा.';

  @override
  String editorNewTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'नवीन फोटो',
      'id': 'नवीन ओळखपत्र',
      'signature': 'नवीन सही',
      'thumbprint': 'नवीन अंगठ्याचा ठसा',
      'document': 'नवीन कागदपत्र',
      'other': 'नवीन आयटम',
    });
    return '$_temp0';
  }

  @override
  String editorPreparing(int done, int total) {
    return '$total पैकी $done तयार होत आहे…';
  }

  @override
  String get editorAddingPage => 'पान जोडत आहे…';

  @override
  String get editorTracing => 'पानाच्या कडा शोधत आहे…';

  @override
  String get editorHintNew => 'सेव्ह दाबेपर्यंत काहीही सेव्ह होत नाही.';

  @override
  String get editorAddFront => 'पुढची बाजू जोडा';

  @override
  String get editorAddBack => 'मागची बाजू जोडा';

  @override
  String get editorAddBefore => 'आधी एक पान जोडा';

  @override
  String get editorAddAfter => 'नंतर एक पान जोडा';

  @override
  String get editorRemovePage => 'काढा';

  @override
  String get editorSaved =>
      'सेव्ह झाले. मागील आवृत्त्या इतिहासात ठेवल्या आहेत.';

  @override
  String get editorSavedNew => 'तुमच्या व्हॉल्टमध्ये सेव्ह झाले.';

  @override
  String editorSavedPartly(int count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सेव्ह झाले, $count इमेज सोडून ($reason).',
      one: 'सेव्ह झाले, एक इमेज सोडून ($reason).',
    );
    return '$_temp0';
  }

  @override
  String get editorDiscardNewTitle => 'सेव्ह न करता बाहेर पडायचे?';

  @override
  String get editorDiscardNewBody =>
      'अजून काहीही सेव्ह झालेले नाही. फोटो हटवले जातील.';

  @override
  String get peopleTitle => 'लोक';

  @override
  String peopleItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आयटम',
      one: '1 आयटम',
      zero: 'अजून काहीही नाही',
    );
    return '$_temp0';
  }

  @override
  String get peopleAdd => 'व्यक्ती जोडा';

  @override
  String get personNewTitle => 'नवीन व्यक्ती';

  @override
  String get personEditTitle => 'व्यक्ती संपादित करा';

  @override
  String get personPhotoHint => 'फोटोमुळे तुम्ही त्यांना एका नजरेत ओळखाल';

  @override
  String get personName => 'नाव';

  @override
  String get personRelation => 'नाते (ऐच्छिक)';

  @override
  String personRelationName(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {
      'self': 'मी',
      'spouse': 'पती/पत्नी',
      'mother': 'आई',
      'father': 'वडील',
      'son': 'मुलगा',
      'daughter': 'मुलगी',
      'brother': 'भाऊ',
      'sister': 'बहीण',
      'other': 'इतर',
    });
    return '$_temp0';
  }

  @override
  String get personBirthDateAdd => 'जन्मतारीख जोडा';

  @override
  String get personBirthDate => 'जन्मतारीख';

  @override
  String get personCreate => 'व्यक्ती जोडा';

  @override
  String get personRemovePhoto => 'फोटो हटवा';

  @override
  String folderBorn(String date) {
    return 'जन्म $date';
  }

  @override
  String get folderEdit => 'व्यक्ती संपादित करा';

  @override
  String get folderDelete => 'व्यक्ती हटवा';

  @override
  String folderDeleted(String name) {
    return '$name यांना काढले. त्यांचे आयटम तुमच्या व्हॉल्टमध्येच आहेत.';
  }

  @override
  String folderEmptyTitle(String name) {
    return '$name यांच्यासाठी अजून काहीही नाही';
  }

  @override
  String get folderEmptyMessage =>
      'त्यांची ओळखपत्रे, कागदपत्रे आणि फोटो इथे जोडा. या फोल्डरमधून जोडलेले सर्व काही यातच राहते.';

  @override
  String get folderGoneTitle => 'ही व्यक्ती काढली गेली';

  @override
  String get folderGoneMessage =>
      'त्यांचे फोल्डर हटवले गेले, कदाचित दुसऱ्या डिव्हाइसवर. त्यांचे आयटम तुमच्या व्हॉल्टमध्येच आहेत.';

  @override
  String get moveTitle => 'फोल्डरमध्ये हलवा';

  @override
  String get moveBody => 'हे कोणाच्या फोल्डरमध्ये असावे ते निवडा.';

  @override
  String moveDone(String name) {
    return '$name यांच्या फोल्डरमध्ये हलवले.';
  }

  @override
  String get moveTakenOut => 'फोल्डरमधून बाहेर काढले.';

  @override
  String get moveOut => 'फोल्डरमधून बाहेर काढा';

  @override
  String get detailMoveToFolder => 'फोल्डरमध्ये हलवा';

  @override
  String get restorePinTitle => 'तुमचा व्हॉल्ट पिन टाका';

  @override
  String get restorePinBody =>
      'हा व्हॉल्ट तयार करताना तुम्ही निवडलेला सहा अंकी पिन.';

  @override
  String get restoreWrongPin =>
      'याने हा व्हॉल्ट उघडला नाही. पिन तपासा आणि पुन्हा प्रयत्न करा.';

  @override
  String get pinUseWords => 'त्याऐवजी माझ्याकडे रिकव्हरी शब्द आहेत';

  @override
  String get pinUsePin => 'त्याऐवजी माझा व्हॉल्ट पिन वापरा';

  @override
  String get pinDelete => 'हटवा';

  @override
  String get scanAutoCapture => 'ऑटो कॅप्चर';

  @override
  String get scanCapturingSoon => 'हलवू नका, फोटो घेतला जात आहे…';

  @override
  String scanKeepSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'कार्ड सापडले. फोन स्थिर धरा.',
      'other': 'पान सापडले. फोन स्थिर धरा.',
    });
    return '$_temp0';
  }

  @override
  String homeGreeting(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'सुप्रभात',
      'afternoon': 'नमस्कार',
      'evening': 'शुभ संध्याकाळ',
      'other': 'नमस्कार',
    });
    return '$_temp0';
  }

  @override
  String homeStatusPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लोक',
      one: '1 व्यक्ती',
    );
    return '$_temp0';
  }

  @override
  String get homeBackupOff => 'बॅकअप बंद';

  @override
  String homeBackedUp(String when) {
    return '$when बॅकअप झाला';
  }

  @override
  String get searchItems => 'आयटम';

  @override
  String get failureSafeNothingChanged =>
      'तुमच्या व्हॉल्टमध्ये काहीही बदलले नाही.';

  @override
  String get failureSafeOriginal => 'तुमची मूळ फाइल जशी होती तशीच आहे.';

  @override
  String get failureSafeOnPhone => 'या फोनवर सर्व काही अजूनही सुरक्षित आहे.';

  @override
  String get failureSafeEncrypted =>
      'तुमची कागदपत्रे अजूनही एन्क्रिप्टेड आणि सुरक्षित आहेत.';

  @override
  String get commonUndo => 'पूर्ववत करा';

  @override
  String get commonBackToVault => 'तुमच्या व्हॉल्टवर परत जा';

  @override
  String get undoPageRemoved => 'पान काढले';

  @override
  String undoEntryDeleted(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'फोटो हटवला',
      'id': 'ओळखपत्र हटवले',
      'signature': 'सही हटवली',
      'thumbprint': 'अंगठ्याचा ठसा हटवला',
      'document': 'कागदपत्र हटवले',
      'other': 'आयटम हटवला',
    });
    return '$_temp0';
  }

  @override
  String get exportShareInstead => 'त्याऐवजी शेअर करा';

  @override
  String get savedNextAddPerson => 'एखाद्या व्यक्तीमध्ये जोडा';

  @override
  String get savedNextKit => 'फॉर्म किटमध्ये ठेवा';

  @override
  String get editorNoEdges =>
      'पानाच्या कडा सापडल्या नाहीत. कोपरे सेट करण्यासाठी क्रॉप वर टॅप करा.';

  @override
  String backupRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बदलांचा बॅकअप होत आहे…',
      one: '1 बदलाचा बॅकअप होत आहे…',
      zero: 'बॅकअप होत आहे…',
    );
    return '$_temp0';
  }

  @override
  String get backupNeedsSignIn =>
      'बॅकअप थांबला आहे: Google मध्ये पुन्हा साइन इन करा';

  @override
  String backupOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ऑफलाइन. ऑनलाइन होताच $count बदलांचा बॅकअप होईल.',
      one: 'ऑफलाइन. ऑनलाइन होताच 1 बदलाचा बॅकअप होईल.',
      zero: 'ऑफलाइन. ऑनलाइन होताच बॅकअप पुन्हा सुरू होईल.',
    );
    return '$_temp0';
  }

  @override
  String get backupDriveFull => 'बॅकअप थांबला आहे: तुमची Google Drive भरली आहे';

  @override
  String get backupKeysChanged => 'बॅकअप थांबला आहे: या फोनच्या की अपडेट करा';

  @override
  String get backupFailed =>
      'शेवटचा बॅकअप पूर्ण झाला नाही. तो पुन्हा प्रयत्न करेल.';

  @override
  String backupWaitingFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बदलांचा बॅकअप बाकी आहे',
      one: '1 बदलाचा बॅकअप बाकी आहे',
    );
    return '$_temp0';
  }

  @override
  String backupWaiting(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बदल बाकी · शेवटचा बॅकअप $when',
      one: '1 बदल बाकी · शेवटचा बॅकअप $when',
    );
    return '$_temp0';
  }

  @override
  String get backupNotYet => 'अजून बॅकअप झालेला नाही';

  @override
  String get backupJustNow => 'आत्ताच बॅकअप झाला';

  @override
  String get exportSavesToDownloads =>
      'कोणत्याही एकावर टॅप करा, फाइल थेट डाउनलोडमध्ये सेव्ह होईल.';

  @override
  String formSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'photoPassport': 'पासपोर्ट आकार, बहुतेक फॉर्म',
      'photoBank': 'बँक परीक्षा',
      'photoPan': 'पॅन कार्ड',
      'photoVisa': 'व्हिसा, 2 × 2 इंच',
      'photoPostcard': 'पोस्टकार्ड, 4 × 6 इंच',
      'signBox': 'बहुतेक फॉर्म',
      'signBank': 'बँक परीक्षा',
      'signWide': 'SSC',
      'signPan': 'पॅन कार्ड',
      'thumbBox': 'बहुतेक फॉर्म',
      'thumbBank': 'बँक परीक्षा',
      'declaration': 'हाताने लिहिलेले घोषणापत्र',
      'custom': 'माझा स्वतःचा आकार',
      'other': 'फॉर्मचा आकार',
    });
    return '$_temp0';
  }

  @override
  String get exportQuickOriginal => 'मूळ आकार';

  @override
  String get exportQuickOriginalHint => 'पूर्ण गुणवत्तेत JPG';

  @override
  String get exportQuickPdf => 'A4 PDF';

  @override
  String get exportQuickPrintHint => 'मूळ आकारात प्रिंटसाठी तयार';

  @override
  String get exportQuickIdPdfHint =>
      'पुढची आणि मागची बाजू एकाच पानावर, झेरॉक्ससारखी';

  @override
  String exportQuickDocPdfHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सर्व $count पाने एकाच फाइलमध्ये',
      one: 'एक A4 पान',
    );
    return '$_temp0';
  }

  @override
  String get exportMoreOptions => 'अधिक पर्याय';

  @override
  String get exportFewerOptions => 'कमी पर्याय';

  @override
  String get exportSavedTitle => 'डाउनलोडमध्ये सेव्ह झाले';

  @override
  String get exportSavingToDownloads => 'डाउनलोडमध्ये सेव्ह होत आहे…';

  @override
  String get exportSaveFailed => 'डाउनलोडमध्ये सेव्ह करता आले नाही';

  @override
  String get exportSaveAgain => 'पुन्हा सेव्ह करा';

  @override
  String get exportInDownloadsUnencrypted =>
      'डाउनलोडमधील प्रत एन्क्रिप्ट केलेली नाही';

  @override
  String get warnPaddedToMinimumSize =>
      'पिक्सेल आकार अगदी मागितल्याप्रमाणे आहे. फॉर्मच्या किमान आकारापर्यंत पोहोचण्यासाठी काही रिकामे बाइट जोडले आहेत.';

  @override
  String get tabHome => 'होम';

  @override
  String get tabPeople => 'लोक';

  @override
  String get tabFiles => 'फाइल्स';

  @override
  String get searchHome => 'कागदपत्रे आणि लोक शोधा';

  @override
  String get searchFiles => 'फाइल्स शोधा';

  @override
  String get searchPeople => 'लोक शोधा';

  @override
  String get searchSettings => 'सेटिंग्ज शोधा';

  @override
  String settingsWords(String setting) {
    String _temp0 = intl.Intl.selectLogic(setting, {
      'profile': 'प्रोफाइल, मी, माझे नाव, माझा फोटो, खाते',
      'kit': 'फॉर्म किट, फोटो, सही, अंगठा, गुणपत्रिका, मार्कशीट, डाउनलोड',
      'backup': 'बॅकअप, परत मिळवणे, गूगल ड्राइव्ह, खाते, साइन इन, नवीन फोन',
      'phones': 'इतर फोन, जुना फोन, हरवलेला फोन, डिव्हाइस, काढा',
      'language': 'भाषा, भाषांतर',
      'sounds': 'आवाज, ध्वनी, म्यूट, बंद',
      'share': 'शेअर, मित्र, पाठवा, प्ले स्टोअर, लिंक',
      'lock': 'लॉक, अनलॉक, पासवर्ड, पिन, फिंगरप्रिंट, चेहरा',
      'keys': 'एन्क्रिप्शन, की, सुरक्षा',
      'storage': 'स्टोरेज, जागा, साइझ, मेमरी, रिकामी',
      'other': 'माहिती, गोपनीयता, आवृत्ती, डिव्हाइस, मदत',
    });
    return '$_temp0';
  }

  @override
  String get settingsProfileAdd => 'तुमचे नाव आणि फोटो जोडा';

  @override
  String get filesSortByName => 'नावानुसार लावा';

  @override
  String get filesSortNewest => 'नवीन आधी';

  @override
  String addKindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'फोटो',
      'id': 'ओळखपत्र',
      'document': 'कागदपत्र',
      'other': 'आयटम',
    });
    return '$_temp0';
  }

  @override
  String get settingsLockRuleTitle => 'फोन लॉक झाल्यावर लॉक होते';

  @override
  String get settingsLockRuleBody =>
      'ॲप बदलल्यावर किंवा dokki बंद केल्यावर ते उघडेच राहते. आधी लॉक करायचे असल्यास होम वर आत्ता लॉक करा टॅप करा.';

  @override
  String get onboardingHeadline => 'प्रत्येक फॉर्म तयार,\nफक्त एका टॅपमध्ये';

  @override
  String get onboardingPitch =>
      'तुमचा फोटो, सही, अंगठ्याचा ठसा, ओळखपत्र आणि गुणपत्रिका, प्रत्येक फॉर्मला हव्या त्याच आकारात.';

  @override
  String get onboardingWelcomeBack => 'पुन्हा स्वागत आहे';

  @override
  String get onboardingSigningIn => 'साइन इन होत आहे…';

  @override
  String get onboardingPreparing => 'dokki तयार होत आहे…';

  @override
  String get onboardingRestoring => 'तुमच्या फाइल्स परत येत आहेत…';

  @override
  String get onboardingOldBackupNote =>
      'हा बॅकअप जुन्या dokki ने केला होता. तेव्हा तुम्ही निवडलेला पिन तो उघडतो.';

  @override
  String get onboardingOtherAccount => 'दुसरे Google खाते निवडा';

  @override
  String get setupTitle => 'तुमचा फोटो आणि कागदपत्रे';

  @override
  String get setupBody =>
      'फॉर्मला जे लागते ते जोडा. पुढच्या वेळी एका टॅपमध्ये मिळेल. काहीही वगळून नंतर जोडू शकता.';

  @override
  String get setupSkip => 'आत्ता नको';

  @override
  String get unlockNoBackup =>
      'त्या खात्यात dokki चा बॅकअप नाही. ज्या Google खात्यात तुमचा बॅकअप आहे ते निवडा.';

  @override
  String get settingsApp => 'ॲप';

  @override
  String get settingsSounds => 'आवाज';

  @override
  String get settingsSoundsBody =>
      'छोटे आणि हळू. फोन सायलेंट असेल तर हेही शांत राहतात.';

  @override
  String get settingsShareApp => 'dokki शेअर करा';

  @override
  String get settingsShareAppBody => 'मित्र-मैत्रिणींना ॲपची लिंक पाठवा';

  @override
  String get syncRestoreNote =>
      'नव्या फोनवर सर्व काही परत मिळवण्यासाठी याच Google खात्याने साइन इन करा. आणखी काही लागत नाही, म्हणून हे खाते सुरक्षित ठेवा.';

  @override
  String get backupPhonesTitle => 'या बॅकअपमधील इतर फोन';

  @override
  String backupPhonesNote(int days) {
    return 'तुम्ही हटवलेल्या फाइल्स $days दिवसांनी Google Drive मधूनही हटतात, पण इथे दिसणाऱ्या प्रत्येक फोनवरूनही त्या हटल्यानंतरच. जो फोन तुम्ही आता वापरत नाही तो काढा.';
  }

  @override
  String backupPhoneLast(String when) {
    return 'शेवटचा बदल: $when';
  }

  @override
  String get backupPhoneRemoveTitle => 'हा फोन काढायचा?';

  @override
  String get backupPhoneRemoveBody =>
      'तुम्ही आता वापरत नसलेला फोनच काढा. मग तुम्ही हटवलेल्या फाइल्स त्याची वाट न पाहता Google Drive मधून हटतील. त्या फोनवरचे काहीही हटणार नाही, आणि त्याने पुन्हा बॅकअप घेतल्यास तो या यादीत परत येईल.';

  @override
  String get backupPhoneRemoved => 'फोन काढला';

  @override
  String homeHello(String name) {
    return 'नमस्कार, $name';
  }

  @override
  String get homeQuestion => 'आज कोणता फॉर्म भरत आहात?';

  @override
  String get homeMe => 'माझे पान';

  @override
  String get homeAddFamily => 'कुटुंबाची कागदपत्रेही इथेच ठेवा';

  @override
  String get homeRecent => 'अलीकडील';

  @override
  String get toolsTitle => 'टूल्स';

  @override
  String toolName(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'एकच PDF',
      'sign': 'स्व-साक्षांकित',
      'hide': 'माहिती लपवा',
      'named': 'फोटोवर नाव',
      'other': 'टूल',
    });
    return '$_temp0';
  }

  @override
  String toolBody(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'अनेक कागद एका फाइलमध्ये',
      'sign': 'प्रतीवर तुमची सही',
      'hide': 'प्रतीवरील नंबर झाका',
      'named': 'तारखेसह, फॉर्म मागतो तसे',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get copyOpen => 'प्रतीवर सही किंवा खूण करा';

  @override
  String get copyOpenBody =>
      'स्व-साक्षांकित, “Only for KYC”, किंवा नंबर लपवलेला';

  @override
  String get copyOpenPhoto => 'त्यावर नाव, तारीख किंवा सही';

  @override
  String get copyOpenPhotoBody => 'काही परीक्षा ते फोटोवर मागतात';

  @override
  String get copyPickPapers => 'कोणते कागद?';

  @override
  String get copyPickPaper => 'कोणता कागद?';

  @override
  String get copyPickPhoto => 'कोणता फोटो?';

  @override
  String get copyPickOrder => 'हव्या त्या क्रमाने टॅप करा.';

  @override
  String copyContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पुढे जा ($count)',
      zero: 'पुढे जा',
    );
    return '$_temp0';
  }

  @override
  String get copyKept => 'ही फक्त प्रत आहे: मूळ तसेच राहील';

  @override
  String get copyFileName => 'फाइलचे नाव';

  @override
  String get copySeveral => 'अनेक कागद';

  @override
  String copyTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'sign': 'सही',
      'purpose': 'फक्त यासाठी…',
      'hide': 'लपवा',
      'add': 'कागद जोडा',
      'named': 'नाव, तारीख',
      'under': 'सही',
      'other': 'टूल',
    });
    return '$_temp0';
  }

  @override
  String copyPurpose(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {
      'kyc': 'KYC',
      'bank': 'बँक खाते',
      'sim': 'सिम कार्ड',
      'exam': 'परीक्षा फॉर्म',
      'job': 'नोकरीचा अर्ज',
      'loan': 'कर्ज',
      'other': 'इतर',
    });
    return '$_temp0';
  }

  @override
  String get copyPurposeOwn => 'स्वतःचे शब्द…';

  @override
  String get copyPurposeTitle => 'ही प्रत कशासाठी आहे?';

  @override
  String get copyPurposeField => 'पूर्ण प्रतीवर लिहिले जाईल';

  @override
  String get copyWhichSignature => 'प्रतीवर कोणती लावायची?';

  @override
  String get copyOtherSignature => 'दुसरी सही';

  @override
  String get copyEditWords => 'शब्द बदला';

  @override
  String get copyStampWords => 'सहीच्या खाली';

  @override
  String get copyNameField => 'पूर्ण नाव';

  @override
  String get copyNameTitle => 'नाव, कागदपत्रांवर आहे तसे';

  @override
  String get copyNameAdd => 'नाव जोडा';

  @override
  String get copyNameChange => 'नाव बदला';

  @override
  String get copyDateChange => 'तारीख बदला';

  @override
  String get copyStampHere => 'या पानावर सही';

  @override
  String get copyStamp => 'पानावरील सही';

  @override
  String get copyStampHint => 'ओढून हलवा';

  @override
  String get copyStampUp => 'वर हलवा';

  @override
  String get copyStampDown => 'खाली हलवा';

  @override
  String get copyStampOff => 'या पानावरून काढा';

  @override
  String get copyHideTitle => 'माहिती लपवा';

  @override
  String get copyHideHint =>
      'जे कोणी पाहायची गरज नाही त्यावर बोट फिरवा: ते प्रतीत असणारच नाही. दोन बोटांनी झूम करा.';

  @override
  String get copyHideDigits => 'पहिले 8 अंक लपवा';

  @override
  String get copyHideTap =>
      'खूण केलेली ओळ झाकण्यासाठी तिच्यावर टॅप करा, किंवा कशावरही बोट फिरवा: ते प्रतीत असणारच नाही.';

  @override
  String get copyHideRemove => 'ही पट्टी काढा';

  @override
  String get copyHideDiscard => 'तुम्ही लपवलेले जपले जाणार नाही.';

  @override
  String get copyLeaveTitle => 'प्रत न घेता जायचे?';

  @override
  String get closeUpOpen => 'जवळून पाहा';

  @override
  String get closeUpHint => 'दोन बोटांनी किंवा डबल टॅपने झूम करा';

  @override
  String get intakeTitle => 'dokki मध्ये या रूपात जोडा';

  @override
  String intakeWhichPages(int most) {
    String _temp0 = intl.Intl.pluralLogic(
      most,
      locale: localeName,
      other: 'कोणती पाने?',
      one: 'कोणते पान?',
    );
    return '$_temp0';
  }

  @override
  String intakeSome(int count, int total) {
    return '$total पैकी $count';
  }

  @override
  String get intakeNone => 'एकही नको';

  @override
  String intakeAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पाने जोडा',
      one: '1 पान जोडा',
    );
    return '$_temp0';
  }

  @override
  String get intakeLocked => 'हे PDF लॉक आहे';

  @override
  String get intakePassword => 'पासवर्ड';

  @override
  String get intakePasswordHint =>
      'ई-आधार: नावाची पहिली चार अक्षरे (इंग्रजी कॅपिटलमध्ये) आणि जन्माचे वर्ष, जसे RAVI1990.\nई-पॅन: जन्मतारीख, जसे 05081990.';

  @override
  String get intakeWrongPassword => 'या पासवर्डने उघडत नाही.';

  @override
  String get intakeOpen => 'उघडा';

  @override
  String get intakeRefused => 'ही फाइल जोडता येत नाही';

  @override
  String intakeProblem(String problem) {
    String _temp0 = intl.Intl.selectLogic(problem, {
      'otherLock':
          'हे PDF पासवर्डने नाही, तर ज्या ॲप किंवा सर्टिफिकेटसाठी बनवले आहे त्यानेच उघडते.',
      'unsupported': 'dokki फोटो आणि PDF घेते. हे दोन्हींपैकी नाही.',
      'unreadable': 'ही खराब झाली आहे, किंवा या फोनसाठी खूप जड आहे.',
      'tooLarge': 'ही 200 MB पेक्षा मोठी आहे.',
      'gone':
          'दुसऱ्या ॲपने फाइल दिली नाही. आधी ती फोनमध्ये सेव्ह करा, मग तिथून जोडा.',
      'other': 'ती वाचता आली नाही. पुन्हा प्रयत्न करा.',
    });
    return '$_temp0';
  }

  @override
  String get intakeNext => 'नवी फाइल यानंतर येईल.';

  @override
  String get homeAllFiles => 'सर्व फाइल्स';

  @override
  String get homeBackupTitle => 'बॅकअप';

  @override
  String get homeBackupTurnOn =>
      'बंद आहे. तुमच्या Google Drive मध्ये प्रत ठेवण्यासाठी टॅप करा.';

  @override
  String get kitTitle => 'फॉर्म किट';

  @override
  String get kitSeeAll => 'सर्व पाहा';

  @override
  String get kitSetUp => 'तयार करा';

  @override
  String kitOf(String name) {
    return '$name यांचे फॉर्म किट';
  }

  @override
  String get kitBody =>
      'तुम्ही इथे ठेवता तेच फॉर्ममध्ये जाते. प्रत्येक गोष्ट वेगळी फाइल म्हणून डाउनलोड होते.';

  @override
  String kitSlotName(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'पासपोर्ट फोटो',
      'signature': 'सही',
      'thumb': 'अंगठ्याचा ठसा',
      'id': 'ओळखपत्र',
      'marks10': 'दहावीची गुणपत्रिका',
      'marks12': 'बारावीची गुणपत्रिका',
      'certificate': 'प्रमाणपत्र',
      'other': 'आयटम',
    });
    return '$_temp0';
  }

  @override
  String kitSlotShort(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'फोटो',
      'signature': 'सही',
      'thumb': 'अंगठा',
      'id': 'ओळखपत्र',
      'marks10': 'दहावी',
      'marks12': 'बारावी',
      'certificate': 'प्रमाणपत्र',
      'other': 'आयटम',
    });
    return '$_temp0';
  }

  @override
  String kitSlotTip(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'साध्या, फिक्या भिंतीसमोर, सारख्या उजेडात उभे राहा.',
      'signature': 'साध्या पांढऱ्या कागदावर गडद पेनाने सही करा.',
      'thumb': 'डाव्या अंगठ्याला शाई लावून पांढऱ्या कागदावर ठसा द्या.',
      'id': 'आधार, पॅन किंवा मतदार ओळखपत्र, पुढे आणि मागे.',
      'marks10': 'सपाट ठेवा. कडा dokki शोधते.',
      'marks12': 'सपाट ठेवा. कडा dokki शोधते.',
      'certificate': 'पदवी, जात, उत्पन्न किंवा रहिवासी प्रमाणपत्र.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String kitBarReady(String name) {
    return '$name: तयार';
  }

  @override
  String kitBarMissing(String name) {
    return '$name: अजून जोडले नाही';
  }

  @override
  String kitProgress(int ready, int total, String next) {
    return '$total पैकी $ready तयार. पुढे: $next';
  }

  @override
  String kitReady(int ready, int total) {
    return '$total पैकी $ready तयार';
  }

  @override
  String get kitComplete => 'फॉर्मला लागणारे सर्व काही तयार आहे';

  @override
  String get kitPrevious => 'मागील';

  @override
  String get kitNext => 'पुढील';

  @override
  String get kitScan => 'आत्ता स्कॅन करा';

  @override
  String get kitChoose => 'निवडा';

  @override
  String get kitChooseBody => 'तुमच्या फॉर्ममध्ये कोणते जावे?';

  @override
  String get kitChooseFiles => 'dokki मध्ये आधीपासून';

  @override
  String get kitChooseAll => 'सर्व फाइल्स दाखवा';

  @override
  String kitPut(String name) {
    return 'फॉर्म किटमध्ये ठेवले: $name';
  }

  @override
  String get kitChange => 'दुसरे निवडा';

  @override
  String get kitTakeOut => 'किटमधून काढा';

  @override
  String get kitTakenOut => 'किटमधून काढले. ते तुमच्या फाइल्समध्ये अजून आहे.';

  @override
  String get kitUse => 'माझ्या फॉर्म किटमध्ये ठेवा';

  @override
  String kitUseFor(String name) {
    return '$name यांच्या फॉर्म किटमध्ये ठेवा';
  }

  @override
  String get kitUsed => 'माझ्या फॉर्म किटमध्ये आहे';

  @override
  String kitUsedFor(String name) {
    return '$name यांच्या फॉर्म किटमध्ये आहे';
  }

  @override
  String kitInsteadOf(String name) {
    return '“$name” ऐवजी';
  }

  @override
  String get kitWhichPlace => 'फॉर्मसाठी हे काय आहे?';

  @override
  String kitScanNext(String name) {
    return '$name जोडा';
  }

  @override
  String get kitDownload => 'डाउनलोड';

  @override
  String get kitDownloaded => 'डाउनलोड झाले';

  @override
  String kitDownloadEach(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फाइल्स डाउनलोड करा',
      one: '1 फाइल डाउनलोड करा',
    );
    return '$_temp0';
  }

  @override
  String kitDownloadingOf(int at, int total) {
    return '$total पैकी $at डाउनलोड होत आहे';
  }

  @override
  String get kitLimit => 'फाइलचा आकार';

  @override
  String get kitSizeTitle => 'आकार';

  @override
  String kitSizeBody(String name) {
    return '$name: फॉर्मला हवे ते निवडा. dokki ते लक्षात ठेवते.';
  }

  @override
  String get kitSizeChange => 'आकार बदला';

  @override
  String get kitSizeOwn => 'माझा स्वतःचा आकार';

  @override
  String get kitSizeOwnHint => 'कोणतीही रुंदी, उंची आणि फाइलचा आकार';

  @override
  String get kitSizeUse => 'हा आकार वापरा';

  @override
  String get kitSizeCheck => 'हा आकडा तपासा';

  @override
  String get kitSizeImages => 'JPG, प्रत्येक पानासाठी एक';

  @override
  String get kitSizeImagesShort => 'JPG';

  @override
  String shareCaption(String url) {
    return 'dokki मधून शेअर केले: प्रत्येक फॉर्मसाठी फोटो, सही आणि कागदपत्रे तयार. ॲप इथे मिळवा: $url';
  }

  @override
  String shareAppText(String url) {
    return 'माझा फोटो, सही, अंगठ्याचा ठसा आणि गुणपत्रिका dokki मध्ये आहेत, प्रत्येक फॉर्मला हव्या त्या आकारात तयार. तुम्हीही इथून घ्या: $url';
  }

  @override
  String get nameTitle => 'हे काय आहे?';

  @override
  String get nameBody => 'याच नावाने ते सेव्ह, डाउनलोड आणि शेअर होईल.';

  @override
  String get nameRead => 'कागदावरून वाचले';

  @override
  String get nameField => 'नाव';

  @override
  String nameIdea(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passportPhoto': 'पासपोर्ट फोटो',
      'signature': 'सही',
      'leftThumb': 'डावा अंगठा',
      'rightThumb': 'उजवा अंगठा',
      'guardianSignature': 'पालकांची सही',
      'aadhaar': 'आधार',
      'pan': 'पॅन कार्ड',
      'voterId': 'मतदार ओळखपत्र',
      'drivingLicence': 'ड्रायव्हिंग लायसन्स',
      'passport': 'पासपोर्ट',
      'studentId': 'विद्यार्थी ओळखपत्र',
      'rationCard': 'रेशन कार्ड',
      'marks10': 'दहावीची गुणपत्रिका',
      'marks12': 'बारावीची गुणपत्रिका',
      'degree': 'पदवी',
      'casteCertificate': 'जात प्रमाणपत्र',
      'incomeCertificate': 'उत्पन्न प्रमाणपत्र',
      'domicile': 'रहिवासी प्रमाणपत्र',
      'birthCertificate': 'जन्म प्रमाणपत्र',
      'experience': 'अनुभव प्रमाणपत्र',
      'bankPassbook': 'बँक पासबुक',
      'admitCard': 'प्रवेशपत्र',
      'declaration': 'घोषणापत्र',
      'resume': 'रेझ्युमे',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get scanFrame => 'फ्रेम';

  @override
  String shotFrameName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'फोटो',
      'signature': 'सही',
      'thumbprint': 'अंगठा',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get filesPanelTitle => 'माझ्या फाइल्स';

  @override
  String get filesGrid => 'ग्रिड';

  @override
  String get filesList => 'यादी';

  @override
  String get peopleBody => 'प्रत्येकाची कागदपत्रे, आपापल्या जागी.';

  @override
  String get peopleAddHint => 'कुटुंब, मित्र, कोणीही';

  @override
  String get commonMore => 'आणखी';

  @override
  String get statPicture => 'इमेज';

  @override
  String get statSides => 'बाजू';

  @override
  String get statKind => 'प्रकार';

  @override
  String get statAdded => 'जोडले';

  @override
  String paperDetail(String kind, String label) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'aadhaar': 'आधार क्रमांक',
      'virtualId': 'व्हर्च्युअल आयडी',
      'pan': 'पॅन',
      'voterId': 'मतदार ओळखपत्र क्रमांक',
      'drivingLicence': 'लायसन्स क्रमांक',
      'passport': 'पासपोर्ट क्रमांक',
      'ifsc': 'IFSC',
      'birthDate': 'जन्मतारीख',
      'issueDate': 'जारी केल्याची तारीख',
      'expiryDate': 'मुदत संपण्याची तारीख',
      'address': 'पत्ता',
      'name': 'नाव',
      'fatherName': 'वडिलांचे नाव',
      'motherName': 'आईचे नाव',
      'other': '$label',
    });
    return '$_temp0';
  }

  @override
  String get paperAll => 'सर्व मजकूर';

  @override
  String get paperCopied => 'कॉपी झाले';

  @override
  String get paperCopy => 'मजकूर कॉपी करा';

  @override
  String get paperCopyAll => 'सर्व मजकूर कॉपी करा';

  @override
  String get paperTapLine => 'कॉपी करण्यासाठी ओळीवर टॅप करा';

  @override
  String get paperReading => 'कागद वाचला जात आहे…';

  @override
  String get paperNone => 'छापील इंग्रजी अक्षरे किंवा अंक सापडले नाहीत';

  @override
  String get detailForForms => 'फॉर्मसाठी तयार';

  @override
  String get detailNotes => 'माझ्या टिपा';

  @override
  String get detailAddNote => 'टीप जोडा';

  @override
  String get detailNotesHint =>
      'रोल नंबर, मुदत संपण्याची तारीख, कोणत्या फॉर्मसाठी वापरले: इथे लिहून ठेवा.';

  @override
  String kitUpTo(String size) {
    return '$size पर्यंत';
  }

  @override
  String folderAddFor(String name) {
    return '$name साठी जोडा';
  }

  @override
  String get failureOfflineDetail =>
      'तुमचे इंटरनेट कनेक्शन तपासा, मग पुन्हा प्रयत्न करा.';
}
