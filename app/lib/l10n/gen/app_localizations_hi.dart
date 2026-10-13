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
      'इस फ़ोन का वॉल्ट dokki के डेवलपमेंट वर्ज़न से बना था, जो सुरक्षित हार्डवेयर का उपयोग नहीं करता। रिलीज़ ऐप इसे नहीं खोलेगा। नए सिरे से शुरू करने के लिए Android सेटिंग में dokki का स्टोरेज साफ़ करें, या अपने छह रिकवरी शब्दों से Google Drive बैकअप से रीस्टोर करें।';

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
  String get onboardingTagline =>
      'उन दस्तावेज़ों के लिए वॉल्ट जिन्हें आप न खो सकते हैं, न लीक होने दे सकते हैं।';

  @override
  String get onboardingPointEncrypted =>
      'स्टोरेज में जाने से पहले हर चीज़ एन्क्रिप्ट होती है।';

  @override
  String get onboardingPointBackup =>
      'एन्क्रिप्ट किया गया बैकअप आपकी अपनी Google Drive में जाता है।';

  @override
  String get onboardingPointKeys =>
      'आपकी कुंजियाँ सिर्फ़ आपकी हैं। dokki आपका वॉल्ट नहीं पढ़ सकता।';

  @override
  String get onboardingLookingForBackup =>
      'Google Drive में बैकअप ढूँढ रहे हैं…';

  @override
  String get onboardingRestoreMyVault => 'मेरा वॉल्ट रीस्टोर करें';

  @override
  String get onboardingContinueWithGoogle => 'Google के साथ जारी रखें';

  @override
  String get onboardingRestoreNote =>
      'इसे सिर्फ़ आपके छह रिकवरी शब्द खोलते हैं; और कुछ नहीं।';

  @override
  String get onboardingGoogleNote =>
      'आपका Google खाता तय करता है कि एन्क्रिप्टेड बैकअप कहाँ जाएगा। dokki और Google दोनों को सिर्फ़ एन्क्रिप्टेड डेटा दिखता है।';

  @override
  String get onboardingBackupFoundTitle => 'बैकअप मिला';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return '$account · वॉल्ट $date को बना। इसे आपके छह रिकवरी शब्द खोलते हैं।';
  }

  @override
  String get restoreChip => 'Google Drive से रीस्टोर करें';

  @override
  String get restoreWordsTitle => 'आपके छह रिकवरी शब्द';

  @override
  String get restoreWordsBody =>
      'वे शब्द जो आपने वॉल्ट बनाते समय लिखे थे। आपकी Drive में सील की गई कीरिंग को सिर्फ़ यही खोल सकते हैं — न dokki, न Google।';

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
  String get restoreWrongWords =>
      'इन शब्दों से वॉल्ट नहीं खुला। छह शब्द और उनका क्रम जाँचें।';

  @override
  String get restoringTitle => 'Drive से रीस्टोर हो रहा है…';

  @override
  String get restoringSubtitle =>
      'साइन इन हो रहा है, सील की गई कीरिंग ला रहे हैं, आपकी कुंजी खोल रहे हैं।';

  @override
  String get passphraseChip => 'रिकवरी पासफ़्रेज़';

  @override
  String get passphraseTitle => 'ये छह शब्द लिख लें';

  @override
  String get passphraseBody =>
      'अगर यह फ़ोन खो जाए, रीसेट हो जाए, या इसका स्क्रीन लॉक बदल जाए, तो आपके वॉल्ट तक वापस पहुँचने का यही एकमात्र तरीका है। dokki इसे आपके लिए वापस नहीं ला सकता।';

  @override
  String get passphraseAlwaysEnglish =>
      'ऐप की भाषा कुछ भी हो, ये शब्द हमेशा अंग्रेज़ी में होते हैं — इन्हें बिल्कुल वैसे ही लिखें जैसे दिखाए गए हैं।';

  @override
  String get passphraseCopied =>
      'कॉपी हो गया। क्लिपबोर्ड 30 सेकंड में साफ़ हो जाएगा।';

  @override
  String get passphraseWrittenDown =>
      'मैंने ये शब्द किसी सुरक्षित जगह लिख लिए हैं।';

  @override
  String get passphraseCreateVault => 'वॉल्ट बनाएँ';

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
      'पहुँच वापस पाने के लिए अपना रिकवरी पासफ़्रेज़ इस्तेमाल करें।';

  @override
  String get failureBiometricChangedTitle => 'बायोमेट्रिक बदल गया';

  @override
  String get failureBiometricChangedDetail =>
      'इस फ़ोन की सुरक्षा सेटिंग बदल गई, जिससे dokki की कुंजी हट गई। अपना रिकवरी पासफ़्रेज़ इस्तेमाल करें।';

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
      'इस फ़ोन की कुंजियाँ अपडेट करने के लिए सेटिंग → सिंक में अपना PIN और रिकवरी पासफ़्रेज़ डालें।';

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
  String get failureWrongPassphraseTitle => 'गलत रिकवरी शब्द';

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
  String failureSnack(String title, String detail) {
    return '$title — $detail';
  }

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
          'अंगूठे पर स्याही लगाकर सादे सफ़ेद कागज़ पर दबाएँ, फिर अच्छी रोशनी में ठीक ऊपर से फ़ोटो लें। dokki इसे एक साफ़ छाप में बदल देता है।',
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
      'फ़ोटो, आईडी, हस्ताक्षर, अंगूठे का निशान या दस्तावेज़ जोड़ें। आते ही हर चीज़ एन्क्रिप्ट हो जाती है।';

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
  String get homeSearchHint => 'शीर्षक खोजें';

  @override
  String get homeFilterAll => 'सभी';

  @override
  String get commonClear => 'साफ़ करें';

  @override
  String get commonRetry => 'फिर से कोशिश करें';

  @override
  String get addSheetTitle => 'वॉल्ट में जोड़ें';

  @override
  String get addSheetSaving => 'एन्क्रिप्ट और सेव हो रहा है…';

  @override
  String get sourceCamera => 'कैमरा';

  @override
  String get sourceGallery => 'गैलरी';

  @override
  String get unlockEncryptedChip => 'इस डिवाइस पर एन्क्रिप्टेड';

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
      'इस फ़ोन का स्क्रीन लॉक बदल गया, इसलिए dokki की कुंजी हटा दी गई। इसे फिर से सेट करने के लिए अपने छह रिकवरी शब्द डालें।';

  @override
  String get unlockReasonUser =>
      'जब तक आप फ़िंगरप्रिंट, चेहरे या स्क्रीन लॉक से अनलॉक नहीं करते, आपके दस्तावेज़ सील रहते हैं।';

  @override
  String get unlockReasonPlatform => 'स्क्रीन बंद होने पर लॉक हो गया।';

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
  String get detailAddPages => 'पेज जोड़ें';

  @override
  String get detailAddTheBack => 'पीछे का हिस्सा जोड़ें';

  @override
  String detailPagesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पेज जोड़े गए।',
      one: 'पेज जोड़ा गया।',
    );
    return '$_temp0';
  }

  @override
  String get detailBackAdded => 'पीछे का हिस्सा जोड़ा गया।';

  @override
  String get detailRemovePageTitle => 'यह पेज हटाएँ?';

  @override
  String get detailRemovePageBody =>
      'यह वॉल्ट के ट्रैश में जाता है और 180 दिन बाद हमेशा के लिए मिट जाता है।';

  @override
  String get detailRemove => 'हटाएँ';

  @override
  String detailDeleteTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'यह फ़ोटो हटाएँ?',
      'id': 'यह आईडी हटाएँ?',
      'signature': 'ये हस्ताक्षर हटाएँ?',
      'thumbprint': 'यह अंगूठे का निशान हटाएँ?',
      'document': 'यह दस्तावेज़ हटाएँ?',
      'other': 'यह आइटम हटाएँ?',
    });
    return '$_temp0';
  }

  @override
  String get detailDeleteBody =>
      'यह अभी वॉल्ट से गायब हो जाता है और 180 दिन बाद हमेशा के लिए मिट जाता है, ताकि ऑफ़लाइन डिवाइस भी अपडेट हो सके।';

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
  String get detailActionExport => 'एक्सपोर्ट';

  @override
  String get detailActionAddPage => 'पेज जोड़ें';

  @override
  String get detailActionAddBack => 'पीछे जोड़ें';

  @override
  String get detailSectionDetails => 'विवरण';

  @override
  String get detailSectionPages => 'पेज';

  @override
  String get detailSectionRecentExports => 'हाल के एक्सपोर्ट';

  @override
  String detailAddedUpdated(String added, String updated) {
    return 'जोड़ा $added · अपडेट $updated';
  }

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
  String get presetA4Pdf => 'A4 PDF (प्रिंट के लिए तैयार)';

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
  String get editToolReduceNoise => 'नॉइज़ कम करें';

  @override
  String get editToolFilter => 'फ़िल्टर';

  @override
  String get editToolBackdrop => 'बैकग्राउंड';

  @override
  String get editDenoiseSubtitle =>
      'किनारों और टेक्स्ट को साफ़ रखते हुए कैमरे का दानेदारपन कम करता है।';

  @override
  String denoiseStrength(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'light': 'हल्का',
      'medium': 'मध्यम',
      'strong': 'तेज़',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editFilterSubtitle => 'डॉक्यूमेंट स्कैनर वाले लुक।';

  @override
  String get editApplyFilter => 'फ़िल्टर लगाएँ';

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'मैजिक कलर',
      'lighten': 'हल्का करें',
      'grayscale': 'ग्रेस्केल',
      'blackAndWhite': 'ब्लैक एंड व्हाइट',
      'thumbImpression': 'अंगूठे की छाप',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String filterHint(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'ज़्यादा चमकीले रंग और साफ़ टेक्स्ट।',
      'lighten': 'पेज की धुंधली फ़ोटो को उजला करता है।',
      'grayscale': 'रंग हटाता है, छाया रखता है।',
      'blackAndWhite': 'सफ़ेद पर साफ़ काला, फ़ैक्स जैसा।',
      'thumbImpression':
          'सफ़ेद पर गहरी रेखाएँ, छाप के चारों ओर वर्गाकार क्रॉप।',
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
  String editChipDenoised(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'light': 'नॉइज़ कम (हल्का)',
      'medium': 'नॉइज़ कम (मध्यम)',
      'strong': 'नॉइज़ कम (तेज़)',
      'other': 'नॉइज़ कम',
    });
    return '$_temp0';
  }

  @override
  String editChipBackdrop(String color) {
    return 'बैकग्राउंड: $color';
  }

  @override
  String get editSaving => 'सेव हो रहा है…';

  @override
  String editSavingOf(int done, int total) {
    return '$total में से $done सेव हो रहा है…';
  }

  @override
  String get editSavedOne => 'सेव हो गया। पिछला वर्ज़न इतिहास में रखा गया है।';

  @override
  String editSavedAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'सभी $count पेज पर सेव हो गया। पिछले वर्ज़न इतिहास में रखे गए हैं।',
    );
    return '$_temp0';
  }

  @override
  String editSavedAllSides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'सभी $count साइड पर सेव हो गया। पिछले वर्ज़न इतिहास में रखे गए हैं।',
    );
    return '$_temp0';
  }

  @override
  String editSavedSomePages(int done, int total, int failed, String reason) {
    return '$total में से $done पेज पर सेव हुआ; $failed पर लागू नहीं हो सका ($reason)।';
  }

  @override
  String editSavedSomeSides(int done, int total, int failed, String reason) {
    return '$total में से $done साइड पर सेव हुआ; $failed पर लागू नहीं हो सका ($reason)।';
  }

  @override
  String get editApplyAllPagesTitle => 'सभी पेज पर लागू करें?';

  @override
  String editApplyAllPagesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'यही एडिट सभी $count पेज का नया वर्ज़न बन जाएँगे।',
    );
    return '$_temp0';
  }

  @override
  String get editApplyBothSidesTitle => 'दोनों साइड पर लागू करें?';

  @override
  String get editApplyBothSidesBody =>
      'यही एडिट दूसरी साइड का भी नया वर्ज़न बन जाएँगे।';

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
  String get exportSubtitle => 'शेयर करते ही फ़ाइल वॉल्ट से बाहर चली जाती है।';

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
  String get settingsAutoLock => 'ऑटो-लॉक';

  @override
  String get settingsAutoLockScreenOff =>
      'फ़ोन की स्क्रीन बंद होते ही लॉक हो जाता है';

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
  String get settingsLockNow => 'अभी लॉक करें';

  @override
  String get settingsStorage => 'स्टोरेज';

  @override
  String get settingsAbout => 'जानकारी';

  @override
  String settingsDevice(String id) {
    return 'डिवाइस $id';
  }

  @override
  String get settingsLicenses => 'ओपन-सोर्स लाइसेंस';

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
  String get syncTitle => 'सिंक';

  @override
  String get syncConnect => 'Google Drive जोड़ें';

  @override
  String get syncConnectBody =>
      'आपकी अपनी Drive में एन्क्रिप्टेड सिंक। हर चीज़ इस डिवाइस से पहले ही सील होकर निकलती है — Google को सिर्फ़ एन्क्रिप्टेड डेटा दिखता है, सामग्री कभी नहीं।';

  @override
  String get syncConnected => 'Google Drive जुड़ा है';

  @override
  String get syncSyncing => 'सिंक हो रहा है…';

  @override
  String syncPendingConflicts(int pending, int conflicts) {
    return '$pending बाकी · $conflicts टकराव';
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
      other: 'देखने के लिए $count टकराव',
      one: 'देखने के लिए 1 टकराव',
    );
    return '$_temp0';
  }

  @override
  String get syncWaitingFirst => 'पहले सिंक का इंतज़ार';

  @override
  String syncUpToDate(String when) {
    return 'अप टू डेट · आखिरी सिंक $when';
  }

  @override
  String get syncKeysRotatedTitle => 'दूसरे डिवाइस पर कुंजियाँ बदली गईं';

  @override
  String get syncKeysRotatedBody =>
      'इस फ़ोन की कुंजियाँ अपडेट करने के लिए अपना PIN और रिकवरी पासफ़्रेज़ डालें। तब तक सिंक रुका रहेगा।';

  @override
  String get syncNow => 'अभी सिंक करें';

  @override
  String get syncNowBody => 'हर बदलाव तुरंत अपलोड करता है।';

  @override
  String get syncDisconnect => 'डिस्कनेक्ट करें';

  @override
  String get syncDisconnectBody =>
      'Drive में सील किया डेटा रहता है; यह डिवाइस सिंक करना बंद कर देता है।';

  @override
  String get keysFieldPassphrase => 'रिकवरी पासफ़्रेज़';

  @override
  String get mergeKeysTitle => 'एन्क्रिप्शन कुंजियाँ अपडेट करें';

  @override
  String get mergeKeysBody =>
      'किसी दूसरे डिवाइस ने वॉल्ट की कुंजियाँ बदल दीं। आपका रिकवरी पासफ़्रेज़ Drive से नई कुंजियाँ खोलता है, और आपके फ़ोन का लॉक उन्हें इस फ़ोन पर सील करता है। तब तक कुछ भी डाउनलोड या बदला नहीं जाता।';

  @override
  String get mergeKeysUpToDate => 'कुंजियाँ पहले से अप टू डेट थीं।';

  @override
  String get mergeKeysUpdated => 'कुंजियाँ अपडेट हो गईं। सिंक जारी है।';

  @override
  String get mergeKeysUpdating => 'अपडेट हो रहा है…';

  @override
  String get mergeKeysUpdate => 'कुंजियाँ अपडेट करें';

  @override
  String get mergeKeysNotNow => 'अभी नहीं';

  @override
  String get rotateKeysBody =>
      'एक नई मास्टर कुंजी बनती है और वॉल्ट तुरंत उस पर चला जाता है। फिर आपकी फ़ाइलें बैकग्राउंड में उसमें दोबारा रैप होती हैं (उनकी सामग्री दोबारा एन्क्रिप्ट नहीं होती); तब तक पुरानी कुंजी भी काम करती है। पहले आपका रिकवरी पासफ़्रेज़ जाँचा जाता है।';

  @override
  String get rotateKeysDone =>
      'कुंजियाँ बदल गईं। फ़ाइलें बैकग्राउंड में दोबारा लपेटी जा रही हैं।';

  @override
  String get rotateKeysRotating => 'बदल रहे हैं…';

  @override
  String get rotateKeysRotate => 'कुंजियाँ बदलें';
}
