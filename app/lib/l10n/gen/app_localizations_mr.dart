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
      'या फोनवरील व्हॉल्ट dokki च्या डेव्हलपमेंट आवृत्तीने तयार केला, जी सुरक्षित हार्डवेअर वापरत नाही. प्रकाशित अ‍ॅप तो उघडणार नाही. नव्याने सुरुवात करण्यासाठी Android सेटिंग्जमध्ये dokki चे स्टोरेज साफ करा, किंवा तुमच्या सहा रिकव्हरी शब्दांनी Google Drive बॅकअपमधून रीस्टोअर करा.';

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
  String get onboardingTagline =>
      'ज्या कागदपत्रांचे हरवणे किंवा लीक होणे तुम्हाला परवडणार नाही, त्यांच्यासाठी व्हॉल्ट.';

  @override
  String get onboardingPointEncrypted =>
      'स्टोरेजमध्ये जाण्यापूर्वी सर्व काही एन्क्रिप्ट होते.';

  @override
  String get onboardingPointBackup =>
      'एन्क्रिप्ट केलेला बॅकअप तुमच्या स्वतःच्या Google Drive मध्ये जातो.';

  @override
  String get onboardingPointKeys =>
      'तुमच्या की फक्त तुमच्या आहेत. dokki तुमचा व्हॉल्ट वाचू शकत नाही.';

  @override
  String get onboardingLookingForBackup =>
      'Google Drive मध्ये बॅकअप शोधत आहोत…';

  @override
  String get onboardingRestoreMyVault => 'माझा व्हॉल्ट रीस्टोअर करा';

  @override
  String get onboardingContinueWithGoogle => 'Google सह सुरू ठेवा';

  @override
  String get onboardingRestoreNote =>
      'हा फक्त तुमचे सहा रिकव्हरी शब्द उघडतात; दुसरे काहीही नाही.';

  @override
  String get onboardingGoogleNote =>
      'एन्क्रिप्टेड बॅकअप कुठे जाईल हे तुमचे Google खाते ठरवते. dokki आणि Google दोघांनाही फक्त एन्क्रिप्टेड डेटा दिसतो.';

  @override
  String get onboardingBackupFoundTitle => 'बॅकअप सापडला';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return '$account · व्हॉल्ट $date रोजी तयार झाला. तो तुमचे सहा रिकव्हरी शब्द उघडतात.';
  }

  @override
  String get restoreChip => 'Google Drive मधून रीस्टोअर करा';

  @override
  String get restoreWordsTitle => 'तुमचे सहा रिकव्हरी शब्द';

  @override
  String get restoreWordsBody =>
      'व्हॉल्ट तयार करताना तुम्ही लिहून ठेवलेले शब्द. तुमच्या Drive मधील सील केलेली कीरिंग फक्त हेच उघडू शकतात — dokki नाही, आणि Google ही नाही.';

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
  String get restoreWrongWords =>
      'या शब्दांनी व्हॉल्ट उघडला नाही. सहा शब्द आणि त्यांचा क्रम तपासा.';

  @override
  String get restoringTitle => 'Drive मधून रीस्टोअर होत आहे…';

  @override
  String get restoringSubtitle =>
      'साइन इन होत आहे, सील केलेली कीरिंग आणत आहोत, तुमची की उघडत आहोत.';

  @override
  String get passphraseChip => 'रिकव्हरी पासफ्रेज';

  @override
  String get passphraseTitle => 'हे सहा शब्द लिहून ठेवा';

  @override
  String get passphraseBody =>
      'हा फोन हरवला, रीसेट झाला, किंवा त्याचा स्क्रीन लॉक बदलला, तर तुमच्या व्हॉल्टमध्ये परत येण्याचा हा पासफ्रेज हाच एकमेव मार्ग आहे. dokki तो तुमच्यासाठी परत आणू शकत नाही.';

  @override
  String get passphraseAlwaysEnglish =>
      'अ‍ॅपची भाषा कोणतीही असो, हे शब्द नेहमी इंग्रजीत असतात — जसे दाखवले आहेत तसेच लिहा.';

  @override
  String get passphraseCopied => 'कॉपी झाले. क्लिपबोर्ड 30 सेकंदांत साफ होईल.';

  @override
  String get passphraseWrittenDown =>
      'मी हे शब्द सुरक्षित ठिकाणी लिहून ठेवले आहेत.';

  @override
  String get passphraseCreateVault => 'व्हॉल्ट तयार करा';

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
      'प्रवेश परत मिळवण्यासाठी तुमचा रिकव्हरी पासफ्रेज वापरा.';

  @override
  String get failureBiometricChangedTitle => 'बायोमेट्रिक बदलले';

  @override
  String get failureBiometricChangedDetail =>
      'या फोनची सुरक्षा सेटिंग्ज बदलली, त्यामुळे dokki ची की काढली गेली. तुमचा रिकव्हरी पासफ्रेज वापरा.';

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
      'या फोनच्या की अपडेट करण्यासाठी सेटिंग्ज → सिंक मध्ये तुमचा PIN आणि रिकव्हरी पासफ्रेज टाका.';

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
  String get failureSyncAuthRequiredTitle => 'पुन्हा साइन इन करा';

  @override
  String get failureSyncAuthRequiredDetail =>
      'Google Drive प्रवेशाची मुदत संपली.';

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
  String get failureWrongPassphraseTitle => 'चुकीचे रिकव्हरी शब्द';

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
  String failureSnack(String title, String detail) {
    return '$title — $detail';
  }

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
          'अंगठ्याला शाई लावून साध्या पांढऱ्या कागदावर दाबा, मग चांगल्या प्रकाशात अगदी वरून फोटो घ्या. dokki त्याचा स्वच्छ ठसा बनवते.',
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
      'फोटो, ओळखपत्र, सही, अंगठ्याचा ठसा किंवा कागदपत्र जोडा. येताक्षणी सर्व काही एन्क्रिप्ट होते.';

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
  String get homeSearchHint => 'शीर्षके शोधा';

  @override
  String get homeFilterAll => 'सर्व';

  @override
  String get commonClear => 'साफ करा';

  @override
  String get commonRetry => 'पुन्हा प्रयत्न करा';

  @override
  String get addSheetTitle => 'व्हॉल्टमध्ये जोडा';

  @override
  String get addSheetSaving => 'एन्क्रिप्ट आणि सेव्ह होत आहे…';

  @override
  String get sourceCamera => 'कॅमेरा';

  @override
  String get sourceGallery => 'गॅलरी';

  @override
  String get unlockEncryptedChip => 'या डिव्हाइसवर एन्क्रिप्टेड';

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
      'या फोनचा स्क्रीन लॉक बदलला, म्हणून dokki ची की काढून टाकली गेली. पुन्हा सेट करण्यासाठी तुमचे सहा रिकव्हरी शब्द टाका.';

  @override
  String get unlockReasonUser =>
      'फिंगरप्रिंट, चेहरा किंवा स्क्रीन लॉकने अनलॉक करेपर्यंत तुमचे दस्तऐवज सील राहतात.';

  @override
  String get unlockReasonPlatform => 'स्क्रीन बंद झाल्यावर लॉक झाले.';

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
  String get detailAddPages => 'पाने जोडा';

  @override
  String get detailAddTheBack => 'मागची बाजू जोडा';

  @override
  String detailPagesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पाने जोडली.',
      one: 'पान जोडले.',
    );
    return '$_temp0';
  }

  @override
  String get detailBackAdded => 'मागची बाजू जोडली.';

  @override
  String get detailRemovePageTitle => 'हे पान काढायचे?';

  @override
  String get detailRemovePageBody =>
      'हे व्हॉल्टच्या कचऱ्यात जाते आणि 180 दिवसांनी कायमचे हटवले जाते.';

  @override
  String get detailRemove => 'काढा';

  @override
  String detailDeleteTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'हा फोटो हटवायचा?',
      'id': 'हे ओळखपत्र हटवायचे?',
      'signature': 'ही सही हटवायची?',
      'thumbprint': 'हा अंगठ्याचा ठसा हटवायचा?',
      'document': 'हे कागदपत्र हटवायचे?',
      'other': 'हा आयटम हटवायचा?',
    });
    return '$_temp0';
  }

  @override
  String get detailDeleteBody =>
      'हे आत्ता व्हॉल्टमधून दिसेनासे होते आणि 180 दिवसांनी कायमचे हटवले जाते, जेणेकरून ऑफलाइन डिव्हाइसही अपडेट होऊ शकेल.';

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
  String get detailActionExport => 'एक्सपोर्ट';

  @override
  String get detailActionAddPage => 'पान जोडा';

  @override
  String get detailActionAddBack => 'मागची बाजू';

  @override
  String get detailSectionDetails => 'तपशील';

  @override
  String get detailSectionPages => 'पाने';

  @override
  String get detailSectionRecentExports => 'अलीकडील एक्सपोर्ट';

  @override
  String detailAddedUpdated(String added, String updated) {
    return 'जोडले $added · अपडेट $updated';
  }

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
  String get presetA4Pdf => 'A4 PDF (प्रिंटसाठी तयार)';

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
  String get editToolReduceNoise => 'नॉइज कमी करा';

  @override
  String get editToolFilter => 'फिल्टर';

  @override
  String get editToolBackdrop => 'पार्श्वभूमी';

  @override
  String get editDenoiseSubtitle =>
      'कडा आणि मजकूर स्पष्ट ठेवून कॅमेऱ्याचा दाणेदारपणा कमी करते.';

  @override
  String denoiseStrength(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'light': 'हलका',
      'medium': 'मध्यम',
      'strong': 'तीव्र',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editFilterSubtitle => 'डॉक्युमेंट स्कॅनरसारखे लुक.';

  @override
  String get editApplyFilter => 'फिल्टर लावा';

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'मॅजिक कलर',
      'lighten': 'उजळ करा',
      'grayscale': 'ग्रेस्केल',
      'blackAndWhite': 'कृष्णधवल',
      'thumbImpression': 'अंगठ्याचा ठसा',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String filterHint(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'अधिक तेजस्वी रंग आणि स्पष्ट मजकूर.',
      'lighten': 'पानाचा फिकट फोटो उजळ करते.',
      'grayscale': 'रंग काढते, छटा ठेवते.',
      'blackAndWhite': 'पांढऱ्यावर स्पष्ट काळे, फॅक्ससारखे.',
      'thumbImpression': 'पांढऱ्यावर गडद रेषा, ठशाभोवती चौकोनी क्रॉप.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editBackdropSubtitle =>
      'व्यक्ती ओळखते, तिच्या मागचे सर्व काही काढते आणि तिथे तुम्ही निवडलेला रंग भरते — पसाऱ्याची खोलीही निघून जाते. हे फोनवरच चालते; फोटो कुठेही अपलोड होत नाही.';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'फिकट निळा',
      'white': 'पांढरा',
      'offWhite': 'ऑफ-व्हाइट',
      'grey': 'राखाडी',
      'red': 'लाल',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editReplaceBackground => 'पार्श्वभूमी बदला';

  @override
  String get editChipRotated => 'फिरवले';

  @override
  String get editChipCropped => 'क्रॉप केले';

  @override
  String get editChipStraightened => 'सरळ केले';

  @override
  String editChipDenoised(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'light': 'नॉइज कमी (हलका)',
      'medium': 'नॉइज कमी (मध्यम)',
      'strong': 'नॉइज कमी (तीव्र)',
      'other': 'नॉइज कमी',
    });
    return '$_temp0';
  }

  @override
  String editChipBackdrop(String color) {
    return 'पार्श्वभूमी: $color';
  }

  @override
  String get editSaving => 'सेव्ह होत आहे…';

  @override
  String editSavingOf(int done, int total) {
    return '$total पैकी $done सेव्ह होत आहे…';
  }

  @override
  String get editSavedOne => 'सेव्ह झाले. मागील आवृत्ती इतिहासात ठेवली आहे.';

  @override
  String editSavedAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'सर्व $count पानांवर सेव्ह झाले. मागील आवृत्त्या इतिहासात ठेवल्या आहेत.',
    );
    return '$_temp0';
  }

  @override
  String editSavedAllSides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'सर्व $count बाजूंवर सेव्ह झाले. मागील आवृत्त्या इतिहासात ठेवल्या आहेत.',
    );
    return '$_temp0';
  }

  @override
  String editSavedSomePages(int done, int total, int failed, String reason) {
    return '$total पैकी $done पानांवर सेव्ह झाले; $failed वर लागू होऊ शकले नाही ($reason).';
  }

  @override
  String editSavedSomeSides(int done, int total, int failed, String reason) {
    return '$total पैकी $done बाजूंवर सेव्ह झाले; $failed वर लागू होऊ शकले नाही ($reason).';
  }

  @override
  String get editApplyAllPagesTitle => 'सर्व पानांवर लागू करायचे?';

  @override
  String editApplyAllPagesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'तीच संपादने सर्व $count पानांची नवीन आवृत्ती बनतील.',
    );
    return '$_temp0';
  }

  @override
  String get editApplyBothSidesTitle => 'दोन्ही बाजूंना लागू करायचे?';

  @override
  String get editApplyBothSidesBody =>
      'तीच संपादने दुसऱ्या बाजूचीही नवीन आवृत्ती बनतील.';

  @override
  String get editThisPageOnly => 'फक्त हे पान';

  @override
  String get editThisSideOnly => 'फक्त ही बाजू';

  @override
  String editAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सर्व $count पाने',
    );
    return '$_temp0';
  }

  @override
  String get editBothSides => 'दोन्ही बाजू';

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
      'impression': 'ठसा 25 × 25',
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
  String get exportSubtitle => 'शेअर करताच फाइल व्हॉल्टबाहेर जाते.';

  @override
  String get exportKeepTitle => 'फाइल 7 दिवस ठेवा';

  @override
  String get exportKeepSubtitle =>
      'पुन्हा एक्सपोर्ट न करता इतिहासातून पुन्हा शेअर करा. ती व्हॉल्टमध्ये एन्क्रिप्टेड राहते.';

  @override
  String get exportPagesNone => 'किमान एक पान निवडा.';

  @override
  String exportPagesOne(int total) {
    return '$total पैकी 1 पान · JPEG, PNG किंवा PDF';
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
      'की सॉफ्टवेअरमध्ये तुमच्या PIN पासून तयार होतात. डेटा एन्क्रिप्टेड आहे, पण चोरलेला डेटाबेस ऑफलाइन फोडला जाऊ शकतो. Keystore आधारित बिल्ड हा धोका दूर करते.';

  @override
  String get settingsHardwareKeysTitle => 'हार्डवेअर-सुरक्षित की';

  @override
  String get settingsHardwareKeysBody =>
      'तुमची मास्टर की या डिव्हाइसच्या सुरक्षित हार्डवेअरशी आणि तुमच्या PIN शी जोडलेली आहे.';

  @override
  String get settingsAutoLock => 'ऑटो-लॉक';

  @override
  String get settingsAutoLockScreenOff => 'फोनची स्क्रीन बंद होताच लॉक होते';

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
  String get settingsLockNow => 'आत्ता लॉक करा';

  @override
  String get settingsStorage => 'स्टोरेज';

  @override
  String get settingsAbout => 'माहिती';

  @override
  String settingsDevice(String id) {
    return 'डिव्हाइस $id';
  }

  @override
  String get settingsLicenses => 'ओपन-सोर्स परवाने';

  @override
  String get settingsPrivacyNote =>
      'dokki कोणताही सर्व्हर चालवत नाही आणि कोणताही डेटा गोळा करत नाही. तुम्ही Google Drive जोडेपर्यंत काहीही या फोनबाहेर जात नाही, आणि तेव्हाही फक्त एन्क्रिप्टेड.';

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
  String get syncTitle => 'सिंक';

  @override
  String get syncConnect => 'Google Drive जोडा';

  @override
  String get syncConnectBody =>
      'तुमच्या स्वतःच्या Drive मध्ये एन्क्रिप्टेड सिंक. सर्व काही या डिव्हाइसवरून आधीच सील होऊन जाते — Google ला फक्त एन्क्रिप्टेड डेटा दिसतो, मजकूर कधीच नाही.';

  @override
  String get syncConnected => 'Google Drive जोडलेले';

  @override
  String get syncSyncing => 'सिंक होत आहे…';

  @override
  String syncPendingConflicts(int pending, int conflicts) {
    return '$pending बाकी · $conflicts संघर्ष';
  }

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बाकी',
    );
    return '$_temp0';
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
  String get syncWaitingFirst => 'पहिल्या सिंकची प्रतीक्षा';

  @override
  String syncUpToDate(String when) {
    return 'अद्ययावत · शेवटचे सिंक $when';
  }

  @override
  String get syncKeysRotatedTitle => 'दुसऱ्या डिव्हाइसवर की बदलल्या';

  @override
  String get syncKeysRotatedBody =>
      'या फोनच्या की अपडेट करण्यासाठी तुमचा PIN आणि रिकव्हरी पासफ्रेज टाका. तोपर्यंत सिंक थांबेल.';

  @override
  String get syncNow => 'आत्ता सिंक करा';

  @override
  String get syncNowBody => 'प्रत्येक बदल लगेच अपलोड करते.';

  @override
  String get syncDisconnect => 'डिस्कनेक्ट करा';

  @override
  String get syncDisconnectBody =>
      'Drive मधील सील केलेला डेटा राहतो; हे डिव्हाइस सिंक करणे थांबवते.';

  @override
  String get keysFieldPassphrase => 'रिकव्हरी पासफ्रेज';

  @override
  String get mergeKeysTitle => 'एन्क्रिप्शन की अपडेट करा';

  @override
  String get mergeKeysBody =>
      'दुसऱ्या डिव्हाइसने व्हॉल्टच्या की बदलल्या. तुमचा रिकव्हरी पासफ्रेज Drive मधून नव्या की उघडतो, आणि तुमच्या फोनचा लॉक त्यांना या फोनवर सील करतो. तोपर्यंत काहीही डाउनलोड किंवा बदलले जात नाही.';

  @override
  String get mergeKeysUpToDate => 'की आधीच अद्ययावत होत्या.';

  @override
  String get mergeKeysUpdated => 'की अपडेट झाल्या. सिंक सुरू आहे.';

  @override
  String get mergeKeysUpdating => 'अपडेट होत आहे…';

  @override
  String get mergeKeysUpdate => 'की अपडेट करा';

  @override
  String get mergeKeysNotNow => 'आत्ता नको';

  @override
  String get rotateKeysBody =>
      'एक नवी मास्टर की तयार होते आणि व्हॉल्ट लगेच तिच्याकडे वळतो. मग तुमच्या फाइल्स पार्श्वभूमीत तिच्यात पुन्हा गुंडाळल्या जातात (त्यांचा मजकूर पुन्हा एन्क्रिप्ट होत नाही); ते पूर्ण होईपर्यंत जुनी की वाचता येते. आधी तुमचा रिकव्हरी पासफ्रेज तपासला जातो.';

  @override
  String get rotateKeysDone =>
      'की बदलल्या. फाइल पार्श्वभूमीत पुन्हा गुंडाळल्या जात आहेत.';

  @override
  String get rotateKeysRotating => 'बदलत आहोत…';

  @override
  String get rotateKeysRotate => 'की बदला';
}
