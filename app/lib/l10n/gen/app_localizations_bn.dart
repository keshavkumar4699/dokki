// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'dokki';

  @override
  String get bootFailureKeystoreTitle => 'এই ফোন ভল্ট সুরক্ষিত রাখতে পারে না';

  @override
  String get bootFailureKeystoreBody =>
      'dokki তার মাস্টার কী ফোনের সুরক্ষিত হার্ডওয়্যারে (Android Keystore) রাখে, আর এই ডিভাইস সাড়া দেয়নি। আপনার নথি দুর্বল সুরক্ষায় রাখার বদলে dokki চালু হবে না। ফোন রিস্টার্ট করলে কখনও কখনও কাজ হয়; না হলে, এই ডিভাইস সমর্থিত নয়।';

  @override
  String get bootFailureDevVaultTitle => 'এই ভল্ট একটি টেস্ট বিল্ড থেকে তৈরি';

  @override
  String get bootFailureDevVaultBody =>
      'এই ফোনের ভল্ট dokki-র ডেভেলপমেন্ট সংস্করণে তৈরি, যা সুরক্ষিত হার্ডওয়্যার ব্যবহার করে না। প্রকাশিত অ্যাপ এটি খুলবে না। নতুন করে শুরু করতে Android সেটিংসে dokki-র স্টোরেজ মুছে দিন, অথবা আপনার Google Drive ব্যাকআপ থেকে রিস্টোর করুন।';

  @override
  String get bootFailureUnexpectedTitle => 'dokki চালু হতে পারেনি';

  @override
  String get bootFailureUnexpectedBody =>
      'অ্যাপ খোলার সময় কিছু ভুল হয়েছে। আপনার ভল্টে কিছুই বদলায়নি। dokki বন্ধ করে আবার খুলুন।';

  @override
  String get languageTitle => 'ভাষা';

  @override
  String get languageFollowPhone => 'ফোনের ভাষা';

  @override
  String languageFollowPhoneCurrent(String language) {
    return 'ফোনের ভাষা ($language)';
  }

  @override
  String get languageMachineTranslated =>
      'ইংরেজি ছাড়া অন্য অনুবাদগুলি যন্ত্রের সাহায্যে করা। কিছু অদ্ভুত লাগলে ইংরেজি লেখাটিকেই সঠিক ধরুন।';

  @override
  String get commonBack => 'পিছনে';

  @override
  String get commonContinue => 'এগিয়ে যান';

  @override
  String get commonCopy => 'কপি করুন';

  @override
  String get onboardingLookingForBackup =>
      'Google Drive-এ ব্যাকআপ খোঁজা হচ্ছে…';

  @override
  String get onboardingRestoreMyVault => 'আমার ফাইল ফিরিয়ে আনুন';

  @override
  String get onboardingContinueWithGoogle => 'Google দিয়ে চালিয়ে যান';

  @override
  String get onboardingGoogleNote =>
      'সবকিছু এনক্রিপ্ট হয়ে আপনার নিজের Google Drive-এ ব্যাকআপ হয়। সেই একই অ্যাকাউন্ট যেকোনো ফোনে সব ফিরিয়ে আনে, তাই অ্যাকাউন্টটি সুরক্ষিত রাখুন।';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return 'আপনার ফাইলের ব্যাকআপ $account-এ আছে, $date থেকে।';
  }

  @override
  String get restoreWordsLabel => 'ছয়টি শব্দ, ক্রম অনুযায়ী';

  @override
  String get restoreWordsAlwaysEnglish =>
      'অ্যাপের ভাষা যাই হোক, শব্দগুলি ইংরেজিতে।';

  @override
  String get restoreWordsNext =>
      'এরপর, ফোনের আঙুলের ছাপ, মুখ বা স্ক্রিন লক দিয়ে নিশ্চিত করুন যে এটি আপনি।';

  @override
  String get restoreNoVault =>
      'এই Google অ্যাকাউন্টের Drive-এ কোনো dokki ভল্ট পাওয়া যায়নি।';

  @override
  String get restoringTitle => 'Drive থেকে রিস্টোর হচ্ছে…';

  @override
  String get restoringSubtitle =>
      'সাইন ইন হচ্ছে, সিল করা কীরিং আনা হচ্ছে, আপনার কী খোলা হচ্ছে।';

  @override
  String get failureInvalidAssetTitle => 'এটি কাজ করেনি';

  @override
  String get failureInvalidAssetDetail =>
      'আইটেমটি অনুরোধ অনুযায়ী সেভ করা যায়নি।';

  @override
  String get failureCorruptFileTitle => 'ফাইল পড়া যাচ্ছে না';

  @override
  String get failureCorruptFileDetail => 'এই ছবির ডেটা নষ্ট, খোলা যাবে না।';

  @override
  String get failureUnsupportedFormatTitle => 'ছবিটি সমর্থিত নয়';

  @override
  String get failureUnsupportedFormatDetail =>
      'JPEG, PNG বা WebP ছবি বেছে নিন।';

  @override
  String get failureMissingVersionTitle => 'সংস্করণ পাওয়া যায়নি';

  @override
  String get failureMissingVersionDetail => 'সেই সংস্করণটি আর এই ভল্টে নেই।';

  @override
  String get failureBlobNotDownloadedTitle => 'এখনও ডাউনলোড হচ্ছে';

  @override
  String get failureBlobNotDownloadedDetail =>
      'এটি অন্য ডিভাইসে যোগ করা হয়েছিল এবং এর ফাইল এখনও এখানে পৌঁছায়নি। সিঙ্ক করে আবার চেষ্টা করুন।';

  @override
  String get failureVersionNotRematerializableTitle =>
      'এই সংস্করণ আবার তৈরি করা যাবে না';

  @override
  String get failureVersionNotRematerializableDetail =>
      'এর এডিটে এমন একটি ধাপ ছিল যা আবার চালানো যায় না, তাই মূল ডেটা আর নেই। অন্য সংস্করণে প্রভাব পড়েনি।';

  @override
  String get failureEntryInvariantViolatedTitle => 'এখানে অনুমতি নেই';

  @override
  String get failureEntryInvariantViolatedDetail =>
      'এই পরিবর্তনে আইটেমটি ভুল অবস্থায় চলে যেত।';

  @override
  String get failureEncryptionFailedTitle => 'এনক্রিপ্ট করা যায়নি';

  @override
  String get failureEncryptionFailedDetail =>
      'কিছুই সেভ হয়নি। আবার চেষ্টা করুন।';

  @override
  String get failureIntegrityFailedTitle => 'অখণ্ডতা যাচাই ব্যর্থ';

  @override
  String get failureIntegrityFailedDetail =>
      'এই ফাইলটি dokki-র বাইরে বদলানো হয়েছে এবং দেখানো হবে না।';

  @override
  String get failureDecryptionFailedTitle => 'ডিক্রিপ্ট করা যায়নি';

  @override
  String get failureDecryptionFailedDetail =>
      'ভল্টের কী এই ফাইল খুলতে পারছে না।';

  @override
  String get failureVaultLockedTitle => 'ভল্ট লক করা';

  @override
  String get failureVaultLockedDetail => 'চালিয়ে যেতে আনলক করুন।';

  @override
  String get failureKeystoreInvalidatedTitle => 'ডিভাইসের কী রিসেট হয়েছে';

  @override
  String get failureKeystoreInvalidatedDetail =>
      'আপনার ভল্ট আবার খুলতে Google দিয়ে চালিয়ে যান।';

  @override
  String get failureBiometricChangedTitle => 'বায়োমেট্রিক বদলেছে';

  @override
  String get failureBiometricChangedDetail =>
      'এই ফোনের নিরাপত্তা সেটিংস বদলেছে, ফলে dokki-র কী সরে গেছে। আবার সেট করতে Google দিয়ে চালিয়ে যান।';

  @override
  String get failureNoDeviceLockTitle => 'আগে স্ক্রিন লক সেট করুন';

  @override
  String get failureNoDeviceLockDetail =>
      'কী সুরক্ষিত রাখতে dokki-র ডিভাইসের PIN, প্যাটার্ন বা পাসওয়ার্ড দরকার।';

  @override
  String get failureHardwareFailureTitle =>
      'সুরক্ষিত হার্ডওয়্যার পাওয়া যাচ্ছে না';

  @override
  String get failureHardwareFailureDetail =>
      'এই ডিভাইস এখন ভল্ট আনলক করতে পারছে না।';

  @override
  String get failureKeyRotationFailedTitle => 'কী পরিবর্তন শেষ হয়নি';

  @override
  String get failureKeyRotationFailedDetail =>
      'আপনার ডেটা আগের কী দিয়ে এখনও পড়া যায়।';

  @override
  String get failureKeyEpochUnknownTitle => 'অন্য ডিভাইসে কী বদলানো হয়েছে';

  @override
  String get failureKeyEpochUnknownDetail =>
      'অন্য একটি ফোনে পুরনো dokki কী বদলে দিয়েছে। এগোতে সেটিংসে সেই ভল্টের পিন দিন।';

  @override
  String get failureInsufficientStorageTitle => 'যথেষ্ট জায়গা নেই';

  @override
  String get failureInsufficientStorageDetail =>
      'এই ডিভাইসে জায়গা খালি করে আবার চেষ্টা করুন।';

  @override
  String get failureStorageIoTitle => 'স্টোরেজ ত্রুটি';

  @override
  String get failureStorageIoDetail => 'ফাইল লেখা বা পড়া যায়নি।';

  @override
  String get failureDatabaseTitle => 'ডেটাবেস ত্রুটি';

  @override
  String get failureDatabaseDetail => 'পরিবর্তনটি রেকর্ড হয়নি।';

  @override
  String get failureMigrationFailedTitle => 'আপগ্রেড ব্যর্থ';

  @override
  String get failureMigrationFailedDetail =>
      'ভল্ট ডেটাবেস আপগ্রেড করা যায়নি। কিছুই হারায়নি।';

  @override
  String get failureInvalidExportDimensionsTitle => 'এক্সপোর্টের মাপ ভুল';

  @override
  String get failureInvalidExportDimensionsDetail =>
      'প্রস্থ, উচ্চতা ও মার্জিন যাচাই করুন।';

  @override
  String get failureSizeUnattainableTitle => 'ফাইল সেই আকারে পৌঁছাতে পারে না';

  @override
  String get failureSizeUnattainableDetail =>
      'সবচেয়ে কম মানেও ফল সীমার চেয়ে বড়। ছোট করার অনুমতি দিন বা সীমা বাড়ান।';

  @override
  String get failurePdfGenerationFailedTitle => 'PDF তৈরি হয়নি';

  @override
  String get failurePdfGenerationFailedDetail =>
      'একটি পাতা রেন্ডার করা যায়নি।';

  @override
  String get failureImageProcessingFailedTitle => 'এডিট ব্যর্থ';

  @override
  String get failureImageProcessingFailedDetail =>
      'ছবিতে পরিবর্তন প্রয়োগ করা যায়নি। কিছুই বদলায়নি।';

  @override
  String get failureNobodyInPictureTitle => 'এই ছবিতে কাউকে পাওয়া যায়নি';

  @override
  String get failureNobodyInPictureDetail =>
      'পটভূমির জন্য এমন ছবি দরকার যাতে ব্যক্তির মুখ ও কাঁধ দেখা যায়।';

  @override
  String get failureSyncAuthRequiredTitle => 'আবার সাইন ইন করুন';

  @override
  String get failureSyncAuthRequiredDetail =>
      'Google Drive অ্যাক্সেসের মেয়াদ শেষ।';

  @override
  String get failureSwitchFilesTitle => 'কিছু ফাইল শুধু Drive-এ আছে';

  @override
  String get failureSwitchFilesDetail =>
      'এখনই ব্যাকআপ নিন চাপুন এবং সেগুলো এই ফোনে ডাউনলোড হতে দিন, তারপর অ্যাকাউন্ট বদলান।';

  @override
  String get failureSwitchOtherVaultTitle =>
      'ওই অ্যাকাউন্টে অন্য একটি ভল্ট আছে';

  @override
  String get failureSwitchOtherVaultDetail =>
      'সেটি ইতিমধ্যে অন্য একটি dokki ভল্টের ব্যাকআপ রাখে। অন্য অ্যাকাউন্ট বেছে নিন, যাতে দুটো মিশে না যায়।';

  @override
  String get failureSyncTransportTitle => 'নেটওয়ার্ক সমস্যা';

  @override
  String get failureSyncTransportDetail => 'অনলাইনে ফিরলে সিঙ্ক আবার শুরু হবে।';

  @override
  String get failureCloudRateLimitedTitle => 'ধীর করা হচ্ছে';

  @override
  String get failureCloudRateLimitedDetail =>
      'Google Drive অপেক্ষা করতে বলেছে। সিঙ্ক নিজেই আবার চেষ্টা করবে।';

  @override
  String get failureCloudQuotaExceededTitle => 'Drive ভরে গেছে';

  @override
  String get failureCloudQuotaExceededDetail =>
      'Google Drive-এ জায়গা খালি না হওয়া পর্যন্ত আপলোড বন্ধ।';

  @override
  String get failureRemoteObjectMissingTitle => 'Drive-এ নেই';

  @override
  String get failureRemoteObjectMissingDetail =>
      'সিঙ্ক করা একটি ফাইল Drive থেকে মুছে ফেলা হয়েছে। এটি আবার আপলোড হবে।';

  @override
  String get failureRemoteObjectTamperedTitle => 'Drive ফাইল বাতিল';

  @override
  String get failureRemoteObjectTamperedDetail =>
      'সিঙ্ক করা একটি ফাইল অখণ্ডতা যাচাইয়ে ব্যর্থ হয়ে আলাদা রাখা হয়েছে।';

  @override
  String get failureVersionConflictTitle => 'দুই ডিভাইসে এডিট হয়েছে';

  @override
  String get failureVersionConflictDetail =>
      'দুটি সংস্করণই রাখা হয়েছে। কোনটি দেখাবেন বেছে নিন।';

  @override
  String get failureSyncRequiresUpgradeTitle => 'dokki আপডেট করুন';

  @override
  String get failureSyncRequiresUpgradeDetail =>
      'অন্য একটি ডিভাইস এমন ডেটা লিখেছে যা এই সংস্করণ এখনও পড়তে পারে না।';

  @override
  String get failureCancelledTitle => 'বাতিল হয়েছে';

  @override
  String get failureCancelledDetail => 'কিছুই বদলায়নি।';

  @override
  String get failureInterruptedTitle => 'মাঝপথে থেমেছে';

  @override
  String get failureInterruptedDetail => 'এটি নিজে থেকেই আবার শুরু হবে।';

  @override
  String get failureUnknownTitle => 'কিছু ভুল হয়েছে';

  @override
  String get failureUnknownDetail => 'অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get failureWrongPassphraseTitle => 'ভুল পিন';

  @override
  String get failureActionChooseAnother => 'অন্যটি বেছে নিন';

  @override
  String get failureActionRetry => 'আবার চেষ্টা করুন';

  @override
  String get failureActionUnlock => 'আনলক করুন';

  @override
  String get failureActionRecover => 'উদ্ধার করুন';

  @override
  String get failureActionOpenSettings => 'সেটিংস খুলুন';

  @override
  String get failureActionFreeUpSpace => 'জায়গা খালি করুন';

  @override
  String get failureActionSignIn => 'সাইন ইন করুন';

  @override
  String get failureActionReview => 'দেখুন';

  @override
  String entryTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ছবি',
      'id': 'আইডি',
      'signature': 'স্বাক্ষর',
      'thumbprint': 'আঙুলের ছাপ',
      'document': 'নথি',
      'other': 'আইটেম',
    });
    return '$_temp0';
  }

  @override
  String entryTypePlural(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ছবি',
      'id': 'আইডি',
      'signature': 'স্বাক্ষর',
      'thumbprint': 'আঙুলের ছাপ',
      'document': 'নথি',
      'other': 'আইটেম',
    });
    return '$_temp0';
  }

  @override
  String entryTypeHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'পাসপোর্ট ছবি, হেডশট, যেকোনো একক ছবি।',
      'id': 'কার্ডের সামনে ও পিছনে, একসাথে এডিট হয়।',
      'signature': 'সাদার উপর আপনার স্বাক্ষর, ফর্মে বসানোর জন্য প্রস্তুত।',
      'thumbprint':
          'বুড়ো আঙুলে কালি লাগিয়ে সাদা কাগজে চাপ দিন, তারপর ভালো আলোয় ঠিক ওপর থেকে ছবি তুলুন। এডিট → ফিল্টার → শার্পেন ছাপটিকে স্পষ্ট করে।',
      'document':
          'একাধিক পাতা: পাতা যোগ করুন, ক্রম বদলান, পরে একটি PDF হিসেবে এক্সপোর্ট করুন।',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String entryUntitled(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'নামহীন ছবি',
      'id': 'নামহীন আইডি',
      'signature': 'নামহীন স্বাক্ষর',
      'thumbprint': 'নামহীন আঙুলের ছাপ',
      'document': 'নামহীন নথি',
      'other': 'নামহীন',
    });
    return '$_temp0';
  }

  @override
  String entryPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count পাতা',
      one: '1 পাতা',
    );
    return '$_temp0';
  }

  @override
  String entrySideCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিক',
      one: '1 দিক',
    );
    return '$_temp0';
  }

  @override
  String get homeLockNow => 'এখনই লক করুন';

  @override
  String get homeSettings => 'সেটিংস';

  @override
  String get homeEmptyTitle => 'আপনার ভল্ট খালি';

  @override
  String get homeEmptyMessage =>
      'ছবি, আইডি বা নথি যোগ করতে + টিপুন। আসামাত্র সবকিছু এনক্রিপ্ট হয়।';

  @override
  String homeEmptyFiltered(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'এখনও কোনো ছবি নেই',
      'id': 'এখনও কোনো আইডি নেই',
      'signature': 'এখনও কোনো স্বাক্ষর নেই',
      'thumbprint': 'এখনও কোনো আঙুলের ছাপ নেই',
      'document': 'এখনও কোনো নথি নেই',
      'other': 'এখনও কিছু নেই',
    });
    return '$_temp0';
  }

  @override
  String get homeAdd => 'যোগ করুন';

  @override
  String get homeNoMatches => 'কিছু মেলেনি';

  @override
  String get homeNoMatchesMessage => 'অন্য কিছু খুঁজে দেখুন।';

  @override
  String get homeFilterAll => 'সব';

  @override
  String get commonClear => 'মুছুন';

  @override
  String get commonRetry => 'আবার চেষ্টা করুন';

  @override
  String get sourceCamera => 'ক্যামেরা';

  @override
  String get sourceGallery => 'গ্যালারি';

  @override
  String get sourcePdf => 'PDF';

  @override
  String get unlockTitle => 'dokki লক করা আছে';

  @override
  String get unlockButton => 'আনলক করুন';

  @override
  String get unlockPromptTitle => 'dokki আনলক করুন';

  @override
  String get unlockPromptSubtitle =>
      'আপনার আঙুলের ছাপ, মুখ বা স্ক্রিন লক ব্যবহার করুন';

  @override
  String get unlockKeyInvalidated =>
      'এই ফোনের স্ক্রিন লক বদলেছে, তাই Android dokki-র কী সরিয়ে দিয়েছে। যে Google অ্যাকাউন্টে আপনার ব্যাকআপ আছে সেটি দিয়ে চালিয়ে যান, সবকিছু আবার খুলে যাবে।';

  @override
  String get unlockReasonUser =>
      'আঙুলের ছাপ, মুখ বা স্ক্রিন লক দিয়ে আনলক না করা পর্যন্ত আপনার নথি সিল করা থাকে।';

  @override
  String get unlockReasonPlatform => 'ফোন লক হওয়ায় লক হয়েছে।';

  @override
  String get openingVault => 'আপনার ভল্ট খোলা হচ্ছে…';

  @override
  String get openingTryAgain => 'আবার চেষ্টা করুন';

  @override
  String get openingLock => 'লক করুন';

  @override
  String get timeJustNow => 'এইমাত্র';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count মিনিট আগে',
      one: '1 মিনিট আগে',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ঘণ্টা আগে',
      one: '1 ঘণ্টা আগে',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'গতকাল';

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন আগে',
      one: '1 দিন আগে',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'বাতিল';

  @override
  String get commonDelete => 'মুছে ফেলুন';

  @override
  String get commonShare => 'শেয়ার করুন';

  @override
  String get commonSaveToDownloads => 'ডাউনলোডে সেভ করুন';

  @override
  String get detailRemove => 'সরান';

  @override
  String get detailDeletedTitle => 'এই আইটেমটি মুছে ফেলা হয়েছে';

  @override
  String get detailDeletedMessage => 'এটি আর ভল্টে নেই।';

  @override
  String get detailEditDetails => 'বিবরণ এডিট করুন';

  @override
  String get detailActionEdit => 'এডিট';

  @override
  String get detailActionHistory => 'ইতিহাস';

  @override
  String get detailSectionDetails => 'বিবরণ';

  @override
  String get detailSectionPages => 'পাতা';

  @override
  String get detailSectionRecentExports => 'সাম্প্রতিক এক্সপোর্ট';

  @override
  String get slotFront => 'সামনে';

  @override
  String get slotBack => 'পিছনে';

  @override
  String slotPageOf(int page, int total) {
    return 'পাতা $page / $total';
  }

  @override
  String exportStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'CANCELLED': 'বাতিল',
      'FAILED': 'ব্যর্থ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportAgain => 'আবার এক্সপোর্ট করুন';

  @override
  String get exportKeptUntilToday => 'আজ পর্যন্ত রাখা';

  @override
  String get exportKeptUntilTomorrow => 'আগামীকাল পর্যন্ত রাখা';

  @override
  String exportKeptForDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আরও $count দিন রাখা হবে',
    );
    return '$_temp0';
  }

  @override
  String exportPaperName(String paper) {
    String _temp0 = intl.Intl.selectLogic(paper, {
      'A5': 'A5',
      'LETTER': 'Letter',
      'LEGAL': 'Legal',
      'CUSTOM': 'কাস্টম মাপ',
      'other': 'A4',
    });
    return '$_temp0';
  }

  @override
  String exportPurposePdf(String layout, String paper) {
    String _temp0 = intl.Intl.selectLogic(layout, {
      'sideBySide': '$paper PDF, পাশাপাশি',
      'vertical': '$paper PDF, উপর-নিচে',
      'grid': '$paper PDF, প্রতি পাতায় 4',
      'flow': '$paper PDF, কার্ডের মাপে',
      'tile': '$paper PDF, প্রিন্ট শিট',
      'other': '$paper PDF',
    });
    return '$_temp0';
  }

  @override
  String get exportPurposeLossless => 'লসলেস PNG';

  @override
  String exportPurposeEmail(String size) {
    return 'ইমেলের উপযোগী (≈$size)';
  }

  @override
  String get presetFullQuality => 'পূর্ণ মান';

  @override
  String get warnTargetSizeMissed =>
      'চাওয়া আকারের 10%-এর মধ্যে আনা যায়নি; এটিই সবচেয়ে কাছাকাছি।';

  @override
  String get warnQualityFloorReached =>
      'এখানে পৌঁছাতে সর্বনিম্ন মান পর্যন্ত কম্প্রেস করা হয়েছে।';

  @override
  String get warnUpscaledBeyondSource =>
      'মূলের চেয়ে বড় — এটি বড় করা হয়েছে।';

  @override
  String get warnSourceEvicted =>
      'এই সংস্করণটি আগে তার এডিট ইতিহাস থেকে আবার তৈরি হয়েছে।';

  @override
  String get warnAspectRatioAdjusted => 'মানানোর জন্য অনুপাত বদলানো হয়েছে।';

  @override
  String get warnSourceChanged =>
      'নির্দিষ্ট সংস্করণটি ছিল না; তার বদলে বর্তমানটি ব্যবহার হয়েছে।';

  @override
  String get warnSuboptimalDpi =>
      'সেই মাপের জন্য প্রিন্ট রেজোলিউশনের চেয়ে কম।';

  @override
  String get warnDimensionsReducedForSize =>
      'আপনার নির্ধারিত আকারে আনতে ছোট করা হয়েছে — একই আকৃতি, কম পিক্সেল।';

  @override
  String get warnBelowMinimumSize =>
      'আপনার নির্ধারিত ন্যূনতম আকারে পৌঁছানো যায়নি; মূল থেকে এর চেয়ে বড় হয় না।';

  @override
  String get commonSave => 'সেভ করুন';

  @override
  String get commonClose => 'বন্ধ করুন';

  @override
  String get commonReset => 'রিসেট';

  @override
  String get editTitle => 'এডিট';

  @override
  String get editUndo => 'আগের অবস্থায় ফেরান';

  @override
  String get editPreviewUnavailable => 'প্রিভিউ পাওয়া যাচ্ছে না';

  @override
  String get editHintIdle =>
      'এডিট আগে এখানে দেখা যায়। সেভ না করা পর্যন্ত কিছু বদলায় না।';

  @override
  String editHintPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countটি এডিট বাকি। সেভ করলে একটি নতুন সংস্করণ হয়; বর্তমানটি ইতিহাসে থাকে।',
      one:
          '1টি এডিট বাকি। সেভ করলে একটি নতুন সংস্করণ হয়; বর্তমানটি ইতিহাসে থাকে।',
    );
    return '$_temp0';
  }

  @override
  String get editToolStraighten => 'সোজা করুন';

  @override
  String get editToolCrop => 'ক্রপ';

  @override
  String get editToolRotate => 'ঘোরান';

  @override
  String get editToolFilter => 'ফিল্টার';

  @override
  String get editToolBackdrop => 'পটভূমি';

  @override
  String adjustTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'brightness': 'উজ্জ্বলতা',
      'contrast': 'কনট্রাস্ট',
      'exposure': 'এক্সপোজার',
      'highlights': 'হাইলাইট',
      'shadows': 'ছায়া',
      'color': 'রং',
      'warmth': 'উষ্ণতা',
      'sharpness': 'তীক্ষ্ণতা',
      'other': 'অ্যাডজাস্ট',
    });
    return '$_temp0';
  }

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'original': 'আসল',
      'magicColor': 'ম্যাজিক কালার',
      'magicCard': 'ম্যাজিক কালার',
      'noShadow': 'ছায়া ছাড়া',
      'lighten': 'উজ্জ্বল করুন',
      'grayscale': 'গ্রেস্কেল',
      'blackAndWhite': 'সাদা-কালো',
      'boldPrint': 'গাঢ় ছাপা',
      'inkSaver': 'কম কালি',
      'cleanInk': 'পরিষ্কার কালি',
      'blackInk': 'কালো কালি',
      'blueInk': 'নীল কালি',
      'sharpen': 'শার্পেন',
      'auto': 'অটো',
      'bright': 'উজ্জ্বল',
      'vivid': 'গাঢ় রং',
      'crisp': 'স্পষ্ট',
      'warm': 'উষ্ণ',
      'cool': 'শীতল',
      'monochrome': 'সাদা-কালো',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String editUseOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'সব $countটি পাতায় দিন',
    );
    return '$_temp0';
  }

  @override
  String get editUseOnBothSides => 'দুই দিকেই দিন';

  @override
  String editOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'সব $countটি পাতায় দেওয়া হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String get editOnBothSides => 'দুই দিকেই দেওয়া হয়েছে';

  @override
  String get editBefore => 'আগে';

  @override
  String get editBeforeHint => 'ছবিটি আগে কেমন ছিল দেখতে চেপে ধরে রাখুন';

  @override
  String get editBackdropSubtitle =>
      'ব্যক্তিকে চিনে নেয়, তার পিছনের সবকিছু সরিয়ে আপনার বাছাই করা রং বসিয়ে দেয়। এটি ফোনেই চলে; ছবি কোথাও আপলোড হয় না।';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'হালকা নীল',
      'white': 'সাদা',
      'offWhite': 'অফ-হোয়াইট',
      'grey': 'ধূসর',
      'red': 'লাল',
      'own': 'নিজের রং',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get backdropTouchUp => 'মুছুন বা ফিরিয়ে আনুন';

  @override
  String get backdropRemove => 'সরান';

  @override
  String get backdropWorking => 'ব্যক্তিকে খোঁজা হচ্ছে…';

  @override
  String get brushErase => 'মুছুন';

  @override
  String get brushRestore => 'ফিরিয়ে আনুন';

  @override
  String get brushSize => 'ব্রাশের মাপ';

  @override
  String get brushWhole => 'পুরো ছবি দেখান';

  @override
  String get brushEraseHint =>
      'যা সরাতে চান তার উপর আঙুল বোলান। দুই আঙুলে জুম করুন।';

  @override
  String get brushRestoreHint =>
      'যা বাদ পড়েছে তার উপর আঙুল বোলান: সেটি হালকা দেখা যায়। দুই আঙুলে জুম করুন।';

  @override
  String get eraserAll => 'সবকিছু';

  @override
  String get eraserAllHint =>
      'যা সরাতে চান তার উপর আঙুল বোলান: সেখানে পরিষ্কার কাগজ আসে। দুই আঙুলে জুম করুন।';

  @override
  String get eraserStains => 'শুধু দাগ';

  @override
  String get eraserStainsHint =>
      'দাগের উপর আঙুল বোলান: লেখা থাকে, বাকিটা পরিষ্কার হয়ে যায়। দুই আঙুলে জুম করুন।';

  @override
  String get editChipRotated => 'ঘোরানো হয়েছে';

  @override
  String get editChipCropped => 'ক্রপ করা হয়েছে';

  @override
  String get editChipStraightened => 'সোজা করা হয়েছে';

  @override
  String editChipBackdrop(String color) {
    return 'পটভূমি: $color';
  }

  @override
  String get editChipTouchedUp => 'কাটআউট ঠিক করা হয়েছে';

  @override
  String get editSaving => 'সেভ হচ্ছে…';

  @override
  String editSavingOf(int done, int total) {
    return '$totalটির মধ্যে $done সেভ হচ্ছে…';
  }

  @override
  String get editDiscardTitle => 'এডিটগুলি বাদ দেবেন?';

  @override
  String get editDiscardBody => 'এখনও কিছু সেভ হয়নি।';

  @override
  String get editKeepEditing => 'এডিট চালিয়ে যান';

  @override
  String get editDiscard => 'বাদ দিন';

  @override
  String get cropFree => 'মুক্ত';

  @override
  String get cropHint =>
      'কোণগুলি টানুন, অথবা আকৃতি লক করতে একটি আকার বেছে নিন।';

  @override
  String get cropSquare => 'বর্গাকার';

  @override
  String get cropA4Page => 'A4 পাতা';

  @override
  String printSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passport': 'পাসপোর্ট 35 × 45',
      'stamp': 'স্ট্যাম্প 20 × 25',
      'visa': 'ভিসা 2 × 2 in',
      'square': 'বর্গাকার 1:1',
      'postcard': 'পোস্টকার্ড 4 × 6 in',
      'formBox': 'ফর্ম বক্স 35 × 15',
      'wide': 'চওড়া 50 × 20',
      'cheque': 'চেক 60 × 15',
      'impression': 'ছাপ 30 × 30',
      'small': 'ছোট 20 × 20',
      'box': 'বক্স 35 × 35',
      'card': 'কার্ড 85.6 × 54',
      'halfCard': 'অর্ধেক কার্ড 43 × 54',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get cornerTitle => 'কোণ ঠিক করুন';

  @override
  String get cornerAuto => 'অটো';

  @override
  String get cornerNotConvex =>
      'কোণগুলি একে অপরকে পার হতে পারবে না: আকৃতি উত্তল রাখুন।';

  @override
  String get cornerNothingFound =>
      'নিজে থেকে প্রান্ত পাওয়া যায়নি — কোণগুলি নথির উপর টেনে আনুন।';

  @override
  String get cornerDrag => 'কোণগুলি নথির প্রান্তে টেনে আনুন।';

  @override
  String get historyExplain =>
      'মূলটি চিরকাল রাখা হয়। সাম্প্রতিক এডিট তাদের পিক্সেল রাখে; পুরোনোগুলি তাদের পদ্ধতি রাখে এবং দরকার হলে আবার তৈরি হয়।';

  @override
  String get historyOriginal => 'মূল';

  @override
  String get historyDownloading => 'Drive থেকে ডাউনলোড হচ্ছে';

  @override
  String get historyRebuilds => 'দরকার হলে আবার তৈরি হয়';

  @override
  String get historyUnavailable => 'পাওয়া যাচ্ছে না';

  @override
  String get historyCurrent => 'বর্তমান';

  @override
  String opName(String op) {
    String _temp0 = intl.Intl.selectLogic(op, {
      'crop': 'ক্রপ',
      'perspective': 'সোজা',
      'rotate': 'ঘোরানো',
      'brightness': 'উজ্জ্বলতা',
      'contrast': 'কনট্রাস্ট',
      'exposure': 'এক্সপোজার',
      'sharpen': 'শার্প',
      'denoise': 'নয়েজ কমানো',
      'resize': 'আকার বদল',
      'filter': 'ফিল্টার',
      'background': 'পটভূমি',
      'adjust': 'অ্যাডজাস্টমেন্ট',
      'erase': 'মোছা',
      'other': 'এডিট',
    });
    return '$_temp0';
  }

  @override
  String get detailsFieldTitle => 'শিরোনাম';

  @override
  String get detailsFieldNote => 'নোট';

  @override
  String get detailsFieldTags => 'ট্যাগ';

  @override
  String get detailsTagsHelper => 'কমা দিয়ে আলাদা করুন';

  @override
  String get commonDone => 'হয়ে গেছে';

  @override
  String get downloadsUnavailable => 'এই ডিভাইসে ডাউনলোড ফোল্ডার নেই।';

  @override
  String downloadsSaved(String name) {
    return 'ডাউনলোডে সেভ হয়েছে: $name';
  }

  @override
  String downloadsSavedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ফাইল ডাউনলোডে সেভ হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String dimensionMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'source': 'মূল মাপ',
      'common': 'সাধারণ মাপ',
      'pixels': 'পিক্সেল',
      'cm': 'সেন্টিমিটার',
      'inch': 'ইঞ্চি',
      'ratio': 'অনুপাত',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ratioPreset(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'square': 'বর্গাকার 1:1',
      'portrait34': 'পোর্ট্রেট 3:4',
      'landscape43': 'ল্যান্ডস্কেপ 4:3',
      'portrait23': 'পোর্ট্রেট 2:3',
      'widescreen916': 'ওয়াইডস্ক্রিন 9:16',
      'passport': 'পাসপোর্ট ছবি',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportTitle => 'এক্সপোর্ট';

  @override
  String get exportImagesTitle => 'আলাদা ছবি';

  @override
  String get exportImagesHintSides =>
      'সামনে ও পিছন দুটি JPG ফাইল হিসেবে, কমপ্রেস করা, আসল মাপে।';

  @override
  String exportImagesHintPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পাতা $countটি JPG ফাইল হিসেবে, কমপ্রেস করা, আসল মাপে।',
    );
    return '$_temp0';
  }

  @override
  String exportImagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ছবি',
      one: '1টি ছবি',
    );
    return '$_temp0';
  }

  @override
  String exportImageOf(int index, int total) {
    return 'ছবি $index / $total';
  }

  @override
  String get exportKeepTitle => 'ফাইলটি 7 দিন রাখুন';

  @override
  String get exportKeepSubtitle =>
      'আবার এক্সপোর্ট না করেই ইতিহাস থেকে শেয়ার করুন। এটি ভল্টে এনক্রিপ্টেড থাকে।';

  @override
  String get exportPagesNone => 'অন্তত একটি পাতা বেছে নিন।';

  @override
  String exportPagesOne(int total) {
    return '$totalটির মধ্যে 1টি পাতা · JPG বা PDF';
  }

  @override
  String exportPagesSome(int count, int total) {
    return '$totalটির মধ্যে $countটি পাতা · PDF';
  }

  @override
  String get exportPages => 'পাতা';

  @override
  String get exportAllPages => 'সব পাতা';

  @override
  String get exportPaper => 'কাগজ';

  @override
  String get exportLayout => 'লেআউট';

  @override
  String get exportPortrait => 'পোর্ট্রেট';

  @override
  String get exportLandscape => 'ল্যান্ডস্কেপ';

  @override
  String get exportPerPage => 'প্রতি পাতায়';

  @override
  String get exportPerPageCard => 'কার্ড';

  @override
  String get exportPerPageSide => '2 পাশাপাশি';

  @override
  String get exportPerPageStack => '2 উপর-নিচ';

  @override
  String exportEachCopyPrints(String size) {
    return 'প্রতিটি কপি $size মাপে প্রিন্ট হবে।';
  }

  @override
  String exportCopyPrintsAtShape(int width, int height, String name) {
    return 'এই ছবির আকৃতিতে প্রতিটি কপি $width × $height mm মাপে প্রিন্ট হবে। ঠিক মাপের জন্য এডিটে $name-এ ক্রপ করুন।';
  }

  @override
  String get exportPrintSize => 'প্রিন্ট মাপ';

  @override
  String get exportFitPage => 'পাতায় মানান';

  @override
  String get exportCopies => 'কপি';

  @override
  String get exportDimensions => 'মাপ';

  @override
  String get exportPickSize => 'একটি মাপ বেছে নিন।';

  @override
  String exportSizeAtDpi(String size, int dpi, int width, int height) {
    return '$size, $dpi dpi-তে — $width × $height px।';
  }

  @override
  String get exportLongEdge => 'লম্বা দিক (px)';

  @override
  String get exportWidth => 'প্রস্থ';

  @override
  String get exportHeight => 'উচ্চতা';

  @override
  String get exportDpi => 'DPI';

  @override
  String get exportNeedWidthOrHeight => 'প্রস্থ বা উচ্চতা (বা দুটোই) দিন।';

  @override
  String get exportSizeRange => 'আকারের সীমা';

  @override
  String get exportMinKb => 'ন্যূনতম (KB)';

  @override
  String get exportNoFloor => 'ন্যূনতম নেই';

  @override
  String get exportMaxKb => 'সর্বোচ্চ (KB)';

  @override
  String get exportNoCeiling => 'সর্বোচ্চ নেই';

  @override
  String get exportRangeInvalid => 'ন্যূনতম, সর্বোচ্চের চেয়ে বড় হতে পারে না।';

  @override
  String get exportRangeBestEffort =>
      'যথাসাধ্য চেষ্টা: বিষয়বস্তু ঠিক সেই সীমায় পৌঁছাতে না পারলে কম্প্রেশন সামান্য বাইরে যেতে পারে।';

  @override
  String get footerTitle => 'ছবির নিচে ফুটার';

  @override
  String get footerSubtitle =>
      'প্রতিটি কপির নিচের পটিতে ছাপা হয়, যেমন ফর্মে চাওয়া হয়।';

  @override
  String get footerName => 'নাম';

  @override
  String get footerNameHint => 'শুধু তারিখের জন্য খালি রাখুন';

  @override
  String get footerAddDate => 'আজকের তারিখ যোগ করুন';

  @override
  String get footerBandNote =>
      'লাইনটি ছবির নিচে 6 mm পটিতে বসে; ছবি আপনার বাছাই করা প্রিন্ট মাপেই থাকে।';

  @override
  String get footerLatinOnly =>
      'ছাপা ফুটারে শুধু ল্যাটিন অক্ষর চলে। নামটি ইংরেজি অক্ষরে (A–Z) লিখুন যাতে ঠিকভাবে ছাপা হয়।';

  @override
  String presetName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'full': 'পূর্ণ মান',
      'a4pdf': 'A4 PDF (প্রিন্টের জন্য প্রস্তুত)',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String presetHint(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'a4pdf':
          'প্রতিটি স্ক্যান এক A4 পাতায়; আইডির সামনে-পিছন কার্ডের মাপে, ফটোকপির মতো।',
      'other': 'প্রিন্ট ও রেকর্ডের জন্য সেরা।',
    });
    return '$_temp0';
  }

  @override
  String get exportExporting => 'এক্সপোর্ট হচ্ছে';

  @override
  String get exportReadyTitle => 'শেয়ারের জন্য প্রস্তুত';

  @override
  String get exportLeavesUnencrypted =>
      'শেয়ার করলে এনক্রিপশন ছাড়াই ভল্টের বাইরে যায়';

  @override
  String get exportKeptSevenDays => '7 দিনের জন্য রাখা';

  @override
  String get exportStageChecking => 'অনুরোধ যাচাই হচ্ছে…';

  @override
  String get exportStagePages => 'পাতা খোঁজা হচ্ছে…';

  @override
  String get exportStagePreparing => 'ডিক্রিপ্ট ও প্রস্তুত করা হচ্ছে…';

  @override
  String get exportStageSizing => 'সঠিক মাপ খোঁজা হচ্ছে…';

  @override
  String get exportStageEncoding => 'এনকোড হচ্ছে…';

  @override
  String get exportStageSealing => 'ফল সিল করা হচ্ছে…';

  @override
  String get exportStageRecording => 'রেকর্ড হচ্ছে…';

  @override
  String get settingsSecurity => 'নিরাপত্তা';

  @override
  String settingsModifiedDevice(String signals) {
    return 'এই ডিভাইসে পরিবর্তনের লক্ষণ রয়েছে ($signals)। ঝুঁকিপূর্ণ ডিভাইসে খোলা ভল্ট সুরক্ষিত রাখা যায় না।';
  }

  @override
  String get settingsDevKeysTitle => 'ডেভেলপমেন্ট বিল্ড: সফটওয়্যার কী';

  @override
  String get settingsDevKeysBody =>
      'কী ফোনের সুরক্ষিত হার্ডওয়্যারে নয়, সফটওয়্যারে রাখা হয়। এই বিল্ড পরীক্ষার জন্য, আসল নথির জন্য নয়।';

  @override
  String get settingsHardwareKeysTitle => 'হার্ডওয়্যার-সুরক্ষিত কী';

  @override
  String get settingsHardwareKeysBody =>
      'এই ফোনে আপনার ফাইলের কী এর সুরক্ষিত হার্ডওয়্যারে থাকে এবং শুধু আপনার আঙুলের ছাপ, মুখ বা স্ক্রিন লকেই খোলে।';

  @override
  String get settingsRotateKeys => 'এনক্রিপশন কী বদলান';

  @override
  String get settingsRotateKeysIdle =>
      'নতুন মাস্টার কী; প্রতিটি ফাইল তাতে আবার মোড়া হয়';

  @override
  String settingsRotateKeysRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ফাইলগুলি নতুন কী-তে মোড়া হচ্ছে: আর $countটি বাকি। এর মধ্যেও ভল্ট ব্যবহার করা যায়।',
    );
    return '$_temp0';
  }

  @override
  String get settingsStorage => 'স্টোরেজ';

  @override
  String get settingsAbout => 'সম্পর্কে';

  @override
  String settingsDevice(String id) {
    return 'ডিভাইস $id';
  }

  @override
  String get settingsPrivacyNote =>
      'dokki কোনো সার্ভার চালায় না: আমাদের কাছে কিছুই আসে না। আপনি শেয়ার বা সেভ করলে তবেই ফাইল এই ফোনের বাইরে যায়, অথবা এনক্রিপ্ট হয়ে আপনার নিজের Google Drive-এ।';

  @override
  String get storageMeasuring => 'মাপা হচ্ছে…';

  @override
  String get storageVault => 'ভল্ট স্টোরেজ';

  @override
  String storageBreakdown(
    String documents,
    String thumbnails,
    String exports,
    String sync,
  ) {
    return 'নথি $documents · থাম্বনেইল $thumbnails · এক্সপোর্ট $exports · সিঙ্ক $sync';
  }

  @override
  String storageTotal(String total) {
    return 'মোট $total';
  }

  @override
  String storageTotalFree(String total, String free) {
    return 'মোট $total · $free খালি';
  }

  @override
  String get storageNearlyFull =>
      'স্টোরেজ প্রায় ভরে গেছে। প্রথমে থাম্বনেইল ছোট হয়; জায়গা না হওয়া পর্যন্ত নতুন ইমপোর্ট থেমে থাকে।';

  @override
  String get syncConnect => 'Google Drive-এ ব্যাকআপ নিন';

  @override
  String get syncConnectBody =>
      'সবকিছুর এনক্রিপ্টেড কপি আপনার নিজের Drive-এ যায়। সেই একই Google অ্যাকাউন্ট যেকোনো ফোনে সব ফিরিয়ে আনে।';

  @override
  String get syncConnected => 'Google Drive যুক্ত';

  @override
  String get syncSwitchAccount => 'বদলান';

  @override
  String get syncSwitchTitle => 'অন্য অ্যাকাউন্টে ব্যাকআপ নেবেন?';

  @override
  String syncSwitchBody(String email) {
    return 'যে Google অ্যাকাউন্টে ব্যাকআপ নিতে চান সেটি বেছে নিন। পুরো ভল্ট সেখানে শুরু থেকে আপলোড হবে; $email-এর ব্যাকআপ যেমন আছে তেমনই থাকবে।';
  }

  @override
  String get syncSwitchBodyUnknown =>
      'যে Google অ্যাকাউন্টে ব্যাকআপ নিতে চান সেটি বেছে নিন। পুরো ভল্ট সেখানে শুরু থেকে আপলোড হবে; পুরনো ব্যাকআপ যেমন আছে তেমনই থাকবে।';

  @override
  String get syncSwitchChoose => 'অ্যাকাউন্ট বেছে নিন';

  @override
  String syncSwitchedTo(String email) {
    return 'এখন $email-এ ব্যাকআপ হচ্ছে';
  }

  @override
  String syncConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'দেখার জন্য $countটি দ্বন্দ্ব',
      one: 'দেখার জন্য 1টি দ্বন্দ্ব',
    );
    return '$_temp0';
  }

  @override
  String get syncKeysRotatedTitle => 'অন্য ডিভাইসে কী বদলানো হয়েছে';

  @override
  String get syncKeysRotatedBody =>
      'অন্য একটি ফোনে পুরনো dokki এগুলি বদলে দিয়েছে। সেই ভল্টের পিন দিন; ততক্ষণ ব্যাকআপ অপেক্ষা করবে।';

  @override
  String get syncNow => 'এখনই ব্যাকআপ নিন';

  @override
  String get syncDisconnect => 'বিচ্ছিন্ন করুন';

  @override
  String get syncDisconnectBody =>
      'Drive-এ সিল করা ডেটা থাকে; এই ডিভাইস সিঙ্ক বন্ধ করে।';

  @override
  String get mergeKeysTitle => 'এনক্রিপশন কী আপডেট করুন';

  @override
  String get mergeKeysBody =>
      'অন্য একটি ফোন পুরনো dokki দিয়ে ভল্টের কী বদলেছে। সেই ভল্টের পিন নতুন কী খোলে, আর আপনার ফোনের লক সেগুলিকে এই ফোনে সিল করে।';

  @override
  String get mergeKeysUpToDate => 'কী আগে থেকেই আপ টু ডেট ছিল।';

  @override
  String get mergeKeysUpdated => 'কী আপডেট হয়েছে। সিঙ্ক চলছে।';

  @override
  String get mergeKeysUpdate => 'কী আপডেট করুন';

  @override
  String get mergeKeysNotNow => 'এখন নয়';

  @override
  String get rotateKeysBody =>
      'একটি নতুন মাস্টার কী তৈরি হয় এবং ভল্ট সঙ্গে সঙ্গে সেটি অনুসরণ করে। তারপর আপনার ফাইলগুলি ব্যাকগ্রাউন্ডে তাতে আবার মোড়ানো হয় (বিষয়বস্তু আবার এনক্রিপ্ট হয় না); সেটি শেষ না হওয়া পর্যন্ত পুরনো কী-ও কাজ করে। প্রথমে আপনার ফোন তার লক খুলতে বলে।';

  @override
  String get rotateKeysDone =>
      'কী বদলানো হয়েছে। ফাইলগুলি পটভূমিতে আবার মোড়া হচ্ছে।';

  @override
  String get rotateKeysRotating => 'বদলানো হচ্ছে…';

  @override
  String get rotateKeysRotate => 'কী বদলান';

  @override
  String scanTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ছবি তুলুন',
      'id': 'আইডি স্ক্যান করুন',
      'signature': 'স্বাক্ষর স্ক্যান করুন',
      'thumbprint': 'আঙুলের ছাপ স্ক্যান করুন',
      'document': 'নথি স্ক্যান করুন',
      'other': 'স্ক্যান করুন',
    });
    return '$_temp0';
  }

  @override
  String get scanFindPage => 'ক্যামেরা পাতার দিকে ধরুন';

  @override
  String scanHoldSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'কার্ড পাওয়া গেছে। স্থির রাখুন ও শাটার টিপুন।',
      'other': 'পাতা পাওয়া গেছে। স্থির রাখুন ও শাটার টিপুন।',
    });
    return '$_temp0';
  }

  @override
  String scanHintFor(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'মুখটি ফ্রেমের ভিতরে আনুন, তারপর শাটার টিপুন।',
      'id': 'কার্ডটি ফ্রেমের ভিতরে আনুন।',
      'signature': 'স্বাক্ষরটি চওড়া ফ্রেমের ভিতরে আনুন।',
      'thumbprint': 'আঙুলের ছাপটি চওড়া ফ্রেমের ভিতরে আনুন।',
      'document': 'ক্যামেরা পাতার দিকে ধরুন',
      'other': 'তৈরি হলে শাটার টিপুন।',
    });
    return '$_temp0';
  }

  @override
  String get scanElse => 'অন্য কিছু? উপরে বেছে নিন।';

  @override
  String get scanFrontFirst => 'আগে সামনের দিক, তারপর পিছনের দিক।';

  @override
  String get scanBackTitle => 'এবার পিছনের দিক';

  @override
  String get scanBackHint => 'কার্ডটি উল্টে ফ্রেমের ভিতরে আনুন।';

  @override
  String get scanFrontOnly => 'শুধু সামনে';

  @override
  String get scanSeveral => 'অনেক পাতা';

  @override
  String scanNextPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পাতা হয়েছে। এবার পরের পাতাটি ধরুন।',
      one: '1টি পাতা হয়েছে। এবার পরের পাতাটি ধরুন।',
    );
    return '$_temp0';
  }

  @override
  String get scanShutter => 'ছবি তুলুন';

  @override
  String get scanTorch => 'ফ্ল্যাশ';

  @override
  String get scanFailed => 'ছবি তোলা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get scanNoPermissionTitle => 'dokki-র ক্যামেরা দরকার';

  @override
  String get scanNoPermissionBody =>
      'এখানে স্ক্যান করতে ক্যামেরার অনুমতি দিন। ছবি সোজা আপনার ভল্টে যায়, ফোনের গ্যালারিতে কখনও নয়। আপনি গ্যালারি থেকেও ছবি বেছে নিতে পারেন।';

  @override
  String get scanNoCameraTitle => 'ক্যামেরা পাওয়া যাচ্ছে না';

  @override
  String get scanNoCameraBody =>
      'এই ফোনের ক্যামেরা খোলা যায়নি। বদলে গ্যালারি থেকে ছবি বেছে নিন।';

  @override
  String editorNewTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'নতুন ছবি',
      'id': 'নতুন আইডি',
      'signature': 'নতুন স্বাক্ষর',
      'thumbprint': 'নতুন আঙুলের ছাপ',
      'document': 'নতুন নথি',
      'other': 'নতুন আইটেম',
    });
    return '$_temp0';
  }

  @override
  String editorPreparing(int done, int total) {
    return '$totalটির মধ্যে $doneটি তৈরি হচ্ছে…';
  }

  @override
  String get editorAddingPage => 'পাতা যোগ হচ্ছে…';

  @override
  String get editorTracing => 'পাতার কিনারা খোঁজা হচ্ছে…';

  @override
  String get editorHintNew => 'সেভ না টেপা পর্যন্ত কিছুই সেভ হয় না।';

  @override
  String get editorAddFront => 'সামনের দিক যোগ করুন';

  @override
  String get editorAddBack => 'পিছনের দিক যোগ করুন';

  @override
  String get editorAddBefore => 'আগে একটি পাতা যোগ করুন';

  @override
  String get editorAddAfter => 'পরে একটি পাতা যোগ করুন';

  @override
  String get editorRemovePage => 'সরান';

  @override
  String get editorSaved => 'সেভ হয়েছে। আগের সংস্করণগুলি ইতিহাসে রাখা আছে।';

  @override
  String get editorSavedNew => 'আপনার ভল্টে সেভ হয়েছে।';

  @override
  String editorSavedPartly(int count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'সেভ হয়েছে, $countটি ছবি বাদে ($reason)।',
      one: 'সেভ হয়েছে, একটি ছবি বাদে ($reason)।',
    );
    return '$_temp0';
  }

  @override
  String get editorDiscardNewTitle => 'সেভ না করেই বেরোবেন?';

  @override
  String get editorDiscardNewBody =>
      'এখনও কিছু সেভ হয়নি। ছবিগুলি মুছে ফেলা হবে।';

  @override
  String get peopleTitle => 'লোকজন';

  @override
  String peopleItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি আইটেম',
      one: '1টি আইটেম',
      zero: 'এখনও কিছু নেই',
    );
    return '$_temp0';
  }

  @override
  String get peopleAdd => 'ব্যক্তি যোগ করুন';

  @override
  String get personNewTitle => 'নতুন ব্যক্তি';

  @override
  String get personEditTitle => 'ব্যক্তির তথ্য এডিট করুন';

  @override
  String get personPhotoHint => 'ছবি থাকলে এক নজরে চিনতে পারবেন';

  @override
  String get personName => 'নাম';

  @override
  String get personRelation => 'সম্পর্ক (ঐচ্ছিক)';

  @override
  String personRelationName(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {
      'self': 'আমি',
      'spouse': 'স্বামী/স্ত্রী',
      'mother': 'মা',
      'father': 'বাবা',
      'son': 'ছেলে',
      'daughter': 'মেয়ে',
      'brother': 'ভাই',
      'sister': 'বোন',
      'other': 'অন্যান্য',
    });
    return '$_temp0';
  }

  @override
  String get personBirthDateAdd => 'জন্মতারিখ যোগ করুন';

  @override
  String get personBirthDate => 'জন্মতারিখ';

  @override
  String get personCreate => 'ব্যক্তি যোগ করুন';

  @override
  String get personRemovePhoto => 'ছবি সরান';

  @override
  String folderBorn(String date) {
    return 'জন্ম $date';
  }

  @override
  String get folderEdit => 'ব্যক্তির তথ্য এডিট করুন';

  @override
  String get folderDelete => 'ব্যক্তিকে মুছুন';

  @override
  String folderDeleted(String name) {
    return '$name-কে সরানো হয়েছে। তাঁর আইটেমগুলি আপনার ভল্টেই আছে।';
  }

  @override
  String folderEmptyTitle(String name) {
    return '$name-এর জন্য এখনও কিছু নেই';
  }

  @override
  String get folderEmptyMessage =>
      'তাঁর আইডি, নথি ও ছবি এখানে যোগ করুন। এই ফোল্ডার থেকে যা যোগ করবেন, সব এখানেই থাকবে।';

  @override
  String get folderGoneTitle => 'এই ব্যক্তিকে সরানো হয়েছে';

  @override
  String get folderGoneMessage =>
      'তাঁর ফোল্ডার মুছে ফেলা হয়েছে, হয়তো অন্য ডিভাইসে। তাঁর আইটেমগুলি আপনার ভল্টেই আছে।';

  @override
  String get moveTitle => 'ফোল্ডারে সরান';

  @override
  String get moveBody => 'এটি কার ফোল্ডারে থাকবে বেছে নিন।';

  @override
  String moveDone(String name) {
    return '$name-এর ফোল্ডারে সরানো হয়েছে।';
  }

  @override
  String get moveTakenOut => 'ফোল্ডার থেকে বের করা হয়েছে।';

  @override
  String get moveOut => 'ফোল্ডার থেকে বের করুন';

  @override
  String get detailMoveToFolder => 'ফোল্ডারে সরান';

  @override
  String get restorePinTitle => 'আপনার ভল্ট পিন দিন';

  @override
  String get restorePinBody =>
      'এই ভল্ট তৈরির সময় আপনি যে ছয় অঙ্কের পিন বেছেছিলেন।';

  @override
  String get restoreWrongPin =>
      'এতে এই ভল্ট খোলেনি। পিন দেখে আবার চেষ্টা করুন।';

  @override
  String get pinUseWords => 'বদলে আমার কাছে রিকভারি শব্দ আছে';

  @override
  String get pinUsePin => 'বদলে আমার ভল্ট পিন ব্যবহার করুন';

  @override
  String get pinDelete => 'মুছুন';

  @override
  String get scanAutoCapture => 'অটো ক্যাপচার';

  @override
  String get scanCapturingSoon => 'নড়াবেন না, ছবি তোলা হচ্ছে…';

  @override
  String scanKeepSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'কার্ড পাওয়া গেছে। ফোন স্থির রাখুন।',
      'other': 'পাতা পাওয়া গেছে। ফোন স্থির রাখুন।',
    });
    return '$_temp0';
  }

  @override
  String homeGreeting(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'সুপ্রভাত',
      'afternoon': 'শুভ অপরাহ্ন',
      'evening': 'শুভ সন্ধ্যা',
      'other': 'নমস্কার',
    });
    return '$_temp0';
  }

  @override
  String homeStatusPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count জন',
      one: '1 জন',
    );
    return '$_temp0';
  }

  @override
  String get homeBackupOff => 'ব্যাকআপ বন্ধ';

  @override
  String homeBackedUp(String when) {
    return '$when ব্যাকআপ হয়েছে';
  }

  @override
  String get searchItems => 'আইটেম';

  @override
  String get failureSafeNothingChanged => 'আপনার ভল্টে কিছুই বদলায়নি।';

  @override
  String get failureSafeOriginal => 'আপনার আসল ফাইল যেমন ছিল তেমনই আছে।';

  @override
  String get failureSafeOnPhone => 'এই ফোনে সবকিছু এখনও নিরাপদ।';

  @override
  String get failureSafeEncrypted => 'আপনার নথি এখনও এনক্রিপ্ট করা ও নিরাপদ।';

  @override
  String get commonUndo => 'পূর্বাবস্থায় ফেরান';

  @override
  String get commonBackToVault => 'আপনার ভল্টে ফিরে যান';

  @override
  String get undoPageRemoved => 'পাতা সরানো হয়েছে';

  @override
  String undoEntryDeleted(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ছবি মুছে ফেলা হয়েছে',
      'id': 'আইডি মুছে ফেলা হয়েছে',
      'signature': 'স্বাক্ষর মুছে ফেলা হয়েছে',
      'thumbprint': 'আঙুলের ছাপ মুছে ফেলা হয়েছে',
      'document': 'নথি মুছে ফেলা হয়েছে',
      'other': 'আইটেম মুছে ফেলা হয়েছে',
    });
    return '$_temp0';
  }

  @override
  String get exportShareInstead => 'বরং শেয়ার করুন';

  @override
  String get savedNextAddPerson => 'কারও সঙ্গে যোগ করুন';

  @override
  String get savedNextKit => 'ফর্ম কিটে রাখুন';

  @override
  String get editorNoEdges =>
      'পাতার কিনারা পাওয়া যায়নি। কোণগুলো ঠিক করতে ক্রপ-এ ট্যাপ করুন।';

  @override
  String backupRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পরিবর্তনের ব্যাকআপ হচ্ছে…',
      one: '1টি পরিবর্তনের ব্যাকআপ হচ্ছে…',
      zero: 'ব্যাকআপ হচ্ছে…',
    );
    return '$_temp0';
  }

  @override
  String get backupNeedsSignIn =>
      'ব্যাকআপ থেমে আছে: আবার Google-এ সাইন ইন করুন';

  @override
  String backupOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'অফলাইন। অনলাইনে ফিরলেই $countটি পরিবর্তনের ব্যাকআপ হবে।',
      one: 'অফলাইন। অনলাইনে ফিরলেই 1টি পরিবর্তনের ব্যাকআপ হবে।',
      zero: 'অফলাইন। অনলাইনে ফিরলেই ব্যাকআপ আবার শুরু হবে।',
    );
    return '$_temp0';
  }

  @override
  String get backupDriveFull => 'ব্যাকআপ থেমে আছে: আপনার Google Drive ভরে গেছে';

  @override
  String get backupKeysChanged => 'ব্যাকআপ থেমে আছে: এই ফোনের কী আপডেট করুন';

  @override
  String get backupFailed => 'শেষ ব্যাকআপ শেষ হয়নি। এটি আবার চেষ্টা করবে।';

  @override
  String backupWaitingFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পরিবর্তনের ব্যাকআপ বাকি',
      one: '1টি পরিবর্তনের ব্যাকআপ বাকি',
    );
    return '$_temp0';
  }

  @override
  String backupWaiting(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পরিবর্তন বাকি · শেষ ব্যাকআপ $when',
      one: '1টি পরিবর্তন বাকি · শেষ ব্যাকআপ $when',
    );
    return '$_temp0';
  }

  @override
  String get backupNotYet => 'এখনও ব্যাকআপ হয়নি';

  @override
  String get backupJustNow => 'এইমাত্র ব্যাকআপ হয়েছে';

  @override
  String get exportSavesToDownloads =>
      'যেকোনো একটিতে ট্যাপ করুন, ফাইল সরাসরি ডাউনলোডে সেভ হবে।';

  @override
  String formSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'photoPassport': 'পাসপোর্ট মাপ, বেশির ভাগ ফর্ম',
      'photoBank': 'ব্যাঙ্ক পরীক্ষা',
      'photoPan': 'প্যান কার্ড',
      'photoVisa': 'ভিসা, 2 × 2 ইঞ্চি',
      'photoPostcard': 'পোস্টকার্ড, 4 × 6 ইঞ্চি',
      'signBox': 'বেশির ভাগ ফর্ম',
      'signBank': 'ব্যাঙ্ক পরীক্ষা',
      'signWide': 'SSC',
      'signPan': 'প্যান কার্ড',
      'thumbBox': 'বেশির ভাগ ফর্ম',
      'thumbBank': 'ব্যাঙ্ক পরীক্ষা',
      'declaration': 'হাতে লেখা ঘোষণাপত্র',
      'custom': 'আমার নিজের মাপ',
      'other': 'ফর্মের মাপ',
    });
    return '$_temp0';
  }

  @override
  String get exportQuickOriginal => 'আসল মাপ';

  @override
  String get exportQuickOriginalHint => 'পূর্ণ মানে JPG';

  @override
  String get exportQuickPdf => 'A4 PDF';

  @override
  String get exportQuickPrintHint => 'আসল মাপে প্রিন্টের জন্য প্রস্তুত';

  @override
  String get exportQuickIdPdfHint => 'সামনে ও পেছন এক পাতায়, ফটোকপির মতো';

  @override
  String exportQuickDocPdfHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'সব $countটি পাতা একটি ফাইলে',
      one: 'একটি A4 পাতা',
    );
    return '$_temp0';
  }

  @override
  String get exportMoreOptions => 'আরও বিকল্প';

  @override
  String get exportFewerOptions => 'কম বিকল্প';

  @override
  String get exportSavedTitle => 'ডাউনলোডে সেভ হয়েছে';

  @override
  String get exportSavingToDownloads => 'ডাউনলোডে সেভ হচ্ছে…';

  @override
  String get exportSaveFailed => 'ডাউনলোডে সেভ করা গেল না';

  @override
  String get exportSaveAgain => 'আবার সেভ করুন';

  @override
  String get exportInDownloadsUnencrypted =>
      'ডাউনলোডের কপিটি এনক্রিপ্ট করা নয়';

  @override
  String get warnPaddedToMinimumSize =>
      'পিক্সেল মাপ ঠিক যেমন চাওয়া হয়েছে। ফর্মের ন্যূনতম মাপে পৌঁছাতে কিছু ফাঁকা বাইট যোগ করা হয়েছে।';

  @override
  String get tabHome => 'হোম';

  @override
  String get tabPeople => 'লোকজন';

  @override
  String get tabFiles => 'ফাইল';

  @override
  String get searchHome => 'কাগজপত্র ও ব্যক্তি খুঁজুন';

  @override
  String get searchFiles => 'ফাইল খুঁজুন';

  @override
  String get searchPeople => 'ব্যক্তি খুঁজুন';

  @override
  String get searchSettings => 'সেটিংস খুঁজুন';

  @override
  String settingsWords(String setting) {
    String _temp0 = intl.Intl.selectLogic(setting, {
      'profile': 'প্রোফাইল, আমি, আমার নাম, আমার ছবি, অ্যাকাউন্ট',
      'kit': 'ফর্ম কিট, ছবি, স্বাক্ষর, সই, আঙুলের ছাপ, মার্কশিট, ডাউনলোড',
      'backup': 'ব্যাকআপ, ফেরত আনা, গুগল ড্রাইভ, অ্যাকাউন্ট, সাইন ইন, নতুন ফোন',
      'phones': 'অন্য ফোন, পুরোনো ফোন, হারানো ফোন, ডিভাইস, সরান',
      'language': 'ভাষা, অনুবাদ',
      'sounds': 'শব্দ, আওয়াজ, মিউট, বন্ধ',
      'share': 'শেয়ার, বন্ধু, পাঠান, প্লে স্টোর, লিংক',
      'lock': 'লক, আনলক, পাসওয়ার্ড, পিন, আঙুলের ছাপ, ফিঙ্গারপ্রিন্ট, মুখ',
      'keys': 'এনক্রিপশন, কী, নিরাপত্তা',
      'storage': 'স্টোরেজ, জায়গা, সাইজ, মেমোরি, খালি',
      'other': 'সম্পর্কে, গোপনীয়তা, সংস্করণ, ডিভাইস, সাহায্য',
    });
    return '$_temp0';
  }

  @override
  String get settingsProfileAdd => 'আপনার নাম ও ছবি যোগ করুন';

  @override
  String get filesSortByName => 'নাম অনুযায়ী সাজান';

  @override
  String get filesSortNewest => 'নতুনগুলো আগে';

  @override
  String addKindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'ছবি',
      'id': 'আইডি',
      'document': 'নথি',
      'other': 'আইটেম',
    });
    return '$_temp0';
  }

  @override
  String get settingsLockRuleTitle => 'ফোন লক হলে লক হয়ে যায়';

  @override
  String get settingsLockRuleBody =>
      'অ্যাপ বদলালে বা dokki বন্ধ করলে এটি খোলা থাকে। আগেই লক করতে হোম-এ এখনই লক করুন-এ ট্যাপ করুন।';

  @override
  String get onboardingHeadline => 'সব ফর্মের জন্য তৈরি,\nশুধু এক ট্যাপে';

  @override
  String get onboardingPitch =>
      'আপনার ছবি, স্বাক্ষর, বুড়ো আঙুলের ছাপ, আইডি ও মার্কশিট, প্রতিটি ফর্ম ঠিক যে মাপে চায় সেই মাপে।';

  @override
  String get onboardingWelcomeBack => 'আবার স্বাগতম';

  @override
  String get onboardingSigningIn => 'সাইন ইন হচ্ছে…';

  @override
  String get onboardingPreparing => 'dokki তৈরি হচ্ছে…';

  @override
  String get onboardingRestoring => 'আপনার ফাইল ফিরে আসছে…';

  @override
  String get onboardingOldBackupNote =>
      'এই ব্যাকআপ পুরনো dokki-তে তৈরি। তখন যে পিন বেছেছিলেন, সেটিই এটি খোলে।';

  @override
  String get onboardingOtherAccount => 'অন্য Google অ্যাকাউন্ট বেছে নিন';

  @override
  String get setupTitle => 'আপনার ছবি ও কাগজপত্র';

  @override
  String get setupBody =>
      'ফর্মে যা চায়, সেগুলি যোগ করুন। পরের বার এক ট্যাপেই পাবেন। যেকোনোটি বাদ দিয়ে পরে যোগ করতে পারেন।';

  @override
  String get setupSkip => 'এখন থাক';

  @override
  String get unlockNoBackup =>
      'ওই অ্যাকাউন্টে dokki-র কোনো ব্যাকআপ নেই। যে Google অ্যাকাউন্টে আপনার ব্যাকআপ আছে, সেটি বেছে নিন।';

  @override
  String get settingsApp => 'অ্যাপ';

  @override
  String get settingsSounds => 'শব্দ';

  @override
  String get settingsSoundsBody =>
      'ছোট ও মৃদু। ফোন সাইলেন্ট থাকলে এগুলিও চুপ থাকে।';

  @override
  String get settingsShareApp => 'dokki শেয়ার করুন';

  @override
  String get settingsShareAppBody => 'কোনো বন্ধুকে অ্যাপের লিঙ্ক পাঠান';

  @override
  String get syncRestoreNote =>
      'নতুন ফোনে সবকিছু ফিরে পেতে এই Google অ্যাকাউন্ট দিয়ে সাইন ইন করুন। আর কিছু লাগে না, তাই অ্যাকাউন্টটি সুরক্ষিত রাখুন।';

  @override
  String get backupPhonesTitle => 'এই ব্যাকআপের অন্য ফোন';

  @override
  String backupPhonesNote(int days) {
    return 'আপনার মুছে ফেলা ফাইল $days দিন পরে Google Drive থেকেও মুছে যায়, তবে এখানে দেখানো প্রতিটি ফোন থেকেও তা মুছে যাওয়ার পরেই। যে ফোন আর ব্যবহার করেন না, সেটি সরান।';
  }

  @override
  String backupPhoneLast(String when) {
    return 'শেষ পরিবর্তন: $when';
  }

  @override
  String get backupPhoneRemoveTitle => 'এই ফোনটি সরাবেন?';

  @override
  String get backupPhoneRemoveBody =>
      'যে ফোন আর ব্যবহার করেন না, শুধু সেটিই সরান। তখন আপনার মুছে ফেলা ফাইল সেটির জন্য অপেক্ষা না করেই Google Drive থেকে মুছে যাবে। ওই ফোনে কিছুই মুছবে না, আর সেটি আবার ব্যাকআপ নিলে এই তালিকায় ফিরে আসবে।';

  @override
  String get backupPhoneRemoved => 'ফোনটি সরানো হয়েছে';

  @override
  String homeHello(String name) {
    return 'নমস্কার, $name';
  }

  @override
  String get homeQuestion => 'আজ কোন ফর্ম পূরণ করছেন?';

  @override
  String get homeMe => 'আমার পাতা';

  @override
  String get homeAddFamily => 'পরিবারের কাগজপত্রও এখানেই রাখুন';

  @override
  String get homeRecent => 'সাম্প্রতিক';

  @override
  String get toolsTitle => 'টুল';

  @override
  String toolName(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'একটি PDF',
      'sign': 'স্ব-প্রত্যয়ন',
      'hide': 'তথ্য লুকান',
      'named': 'ছবিতে নাম',
      'other': 'টুল',
    });
    return '$_temp0';
  }

  @override
  String toolBody(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'অনেক কাগজ এক ফাইলে',
      'sign': 'কপিতে আপনার স্বাক্ষর',
      'hide': 'কপিতে নম্বর ঢাকুন',
      'named': 'তারিখ সহ, ফর্ম যেমন চায়',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get copyOpen => 'কপিতে স্বাক্ষর বা চিহ্ন দিন';

  @override
  String get copyOpenBody => 'স্ব-প্রত্যয়িত, “Only for KYC”, বা নম্বর লুকানো';

  @override
  String get copyOpenPhoto => 'এতে নাম, তারিখ বা স্বাক্ষর';

  @override
  String get copyOpenPhotoBody => 'কিছু পরীক্ষা এগুলো ছবিতে চায়';

  @override
  String get copyPickPapers => 'কোন কাগজগুলো?';

  @override
  String get copyPickPaper => 'কোন কাগজটি?';

  @override
  String get copyPickPhoto => 'কোন ছবিটি?';

  @override
  String get copyPickOrder => 'যে ক্রমে চান, সেই ক্রমে ট্যাপ করুন।';

  @override
  String copyContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'এগিয়ে যান ($count)',
      zero: 'এগিয়ে যান',
    );
    return '$_temp0';
  }

  @override
  String get copyKept => 'এটি শুধু কপি: আসলটি যেমন আছে তেমনই থাকবে';

  @override
  String get copyFileName => 'ফাইলের নাম';

  @override
  String get copySeveral => 'একাধিক কাগজ';

  @override
  String copyTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'sign': 'স্বাক্ষর',
      'purpose': 'শুধু এর জন্য…',
      'hide': 'লুকান',
      'add': 'কাগজ যোগ',
      'named': 'নাম, তারিখ',
      'under': 'স্বাক্ষর',
      'other': 'টুল',
    });
    return '$_temp0';
  }

  @override
  String copyPurpose(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {
      'kyc': 'KYC',
      'bank': 'ব্যাঙ্ক অ্যাকাউন্ট',
      'sim': 'সিম কার্ড',
      'exam': 'পরীক্ষার ফর্ম',
      'job': 'চাকরির আবেদন',
      'loan': 'ঋণ',
      'other': 'অন্যান্য',
    });
    return '$_temp0';
  }

  @override
  String get copyPurposeOwn => 'নিজের কথায়…';

  @override
  String get copyPurposeTitle => 'এই কপি কীসের জন্য?';

  @override
  String get copyPurposeField => 'কপি জুড়ে লেখা থাকবে';

  @override
  String get copyWhichSignature => 'কপিতে কোনটি বসবে?';

  @override
  String get copyOtherSignature => 'অন্য স্বাক্ষর';

  @override
  String get copyEditWords => 'কথা বদলান';

  @override
  String get copyStampWords => 'স্বাক্ষরের নিচে';

  @override
  String get copyNameField => 'পুরো নাম';

  @override
  String get copyNameTitle => 'নাম, কাগজে যেমন আছে';

  @override
  String get copyNameAdd => 'নাম যোগ করুন';

  @override
  String get copyNameChange => 'নাম বদলান';

  @override
  String get copyDateChange => 'তারিখ বদলান';

  @override
  String get copyStampHere => 'এই পাতায় স্বাক্ষর';

  @override
  String get copyStamp => 'পাতার উপর স্বাক্ষর';

  @override
  String get copyStampHint => 'টেনে সরান';

  @override
  String get copyStampUp => 'উপরে সরান';

  @override
  String get copyStampDown => 'নিচে সরান';

  @override
  String get copyStampOff => 'এই পাতা থেকে সরান';

  @override
  String get copyHideTitle => 'তথ্য লুকান';

  @override
  String get copyHideHint =>
      'যা কারও দেখার দরকার নেই, তার উপর আঙুল টানুন: কপিতে তা থাকবেই না। দুই আঙুলে জুম করুন।';

  @override
  String get copyHideDigits => 'প্রথম 8টি অঙ্ক লুকান';

  @override
  String get copyHideTap =>
      'দাগ দেওয়া লাইনে ট্যাপ করে তা ঢাকুন, বা যেকোনো কিছুর উপর আঙুল টানুন: কপিতে তা থাকবেই না।';

  @override
  String get copyHideRemove => 'এই পট্টি সরান';

  @override
  String get copyHideDiscard => 'আপনি যা লুকিয়েছেন তা থাকবে না।';

  @override
  String get copyLeaveTitle => 'কপি না নিয়েই চলে যাবেন?';

  @override
  String get closeUpOpen => 'কাছ থেকে দেখুন';

  @override
  String get closeUpHint => 'দুই আঙুল বা ডবল ট্যাপে জুম করুন';

  @override
  String get intakeTitle => 'dokki-তে এই হিসেবে যোগ করুন';

  @override
  String intakeWhichPages(int most) {
    String _temp0 = intl.Intl.pluralLogic(
      most,
      locale: localeName,
      other: 'কোন পাতাগুলি?',
      one: 'কোন পাতা?',
    );
    return '$_temp0';
  }

  @override
  String intakeSome(int count, int total) {
    return '$totalটির মধ্যে $countটি';
  }

  @override
  String get intakeNone => 'কোনোটি নয়';

  @override
  String intakeAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পাতা যোগ করুন',
      one: '1টি পাতা যোগ করুন',
    );
    return '$_temp0';
  }

  @override
  String get intakeLocked => 'এই PDF লক করা';

  @override
  String get intakePassword => 'পাসওয়ার্ড';

  @override
  String get intakePasswordHint =>
      'ই-আধার: নামের প্রথম চারটি অক্ষর (ইংরেজি বড় হাতের) ও জন্মের সাল, যেমন RAVI1990।\nই-প্যান: জন্মের তারিখ, যেমন 05081990।';

  @override
  String get intakeWrongPassword => 'এই পাসওয়ার্ডে খুলছে না।';

  @override
  String get intakeOpen => 'খুলুন';

  @override
  String get intakeRefused => 'এই ফাইলটি যোগ করা যাবে না';

  @override
  String intakeProblem(String problem) {
    String _temp0 = intl.Intl.selectLogic(problem, {
      'otherLock':
          'এই PDF পাসওয়ার্ডে খোলে না, শুধু যে অ্যাপ বা সার্টিফিকেটের জন্য তৈরি তাতেই খোলে।',
      'unsupported': 'dokki ছবি ও PDF নেয়। এটি কোনোটিই নয়।',
      'unreadable': 'এটি নষ্ট, অথবা এই ফোনের পক্ষে খুব ভারী।',
      'tooLarge': 'এটি 200 MB-র চেয়ে বড়।',
      'gone':
          'অন্য অ্যাপটি ফাইলটি দেয়নি। আগে ফোনে সেভ করুন, তারপর সেখান থেকে যোগ করুন।',
      'other': 'এটি পড়া যায়নি। আবার চেষ্টা করুন।',
    });
    return '$_temp0';
  }

  @override
  String get intakeNext => 'নতুন ফাইলটি এর পরে আসবে।';

  @override
  String get homeAllFiles => 'সব ফাইল';

  @override
  String get homeBackupTitle => 'ব্যাকআপ';

  @override
  String get homeBackupTurnOn =>
      'বন্ধ আছে। আপনার Google Drive-এ কপি রাখতে ট্যাপ করুন।';

  @override
  String get kitTitle => 'ফর্ম কিট';

  @override
  String get kitSeeAll => 'সব দেখুন';

  @override
  String get kitSetUp => 'সেট করুন';

  @override
  String kitOf(String name) {
    return '$name-এর ফর্ম কিট';
  }

  @override
  String get kitBody =>
      'আপনি এখানে যা রাখেন, ফর্মে শুধু সেটাই যায়। প্রতিটি আলাদা ফাইল হয়ে ডাউনলোড হয়।';

  @override
  String kitSlotName(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'পাসপোর্ট ছবি',
      'signature': 'স্বাক্ষর',
      'thumb': 'বুড়ো আঙুলের ছাপ',
      'id': 'আইডি কার্ড',
      'marks10': 'দশমের মার্কশিট',
      'marks12': 'দ্বাদশের মার্কশিট',
      'certificate': 'সার্টিফিকেট',
      'other': 'আইটেম',
    });
    return '$_temp0';
  }

  @override
  String kitSlotShort(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'ছবি',
      'signature': 'সই',
      'thumb': 'আঙুল',
      'id': 'আইডি',
      'marks10': 'দশম',
      'marks12': 'দ্বাদশ',
      'certificate': 'সার্টিফিকেট',
      'other': 'আইটেম',
    });
    return '$_temp0';
  }

  @override
  String kitSlotTip(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'সাদামাটা হালকা দেওয়ালের সামনে, সমান আলোয় দাঁড়ান।',
      'signature': 'সাদা কাগজে গাঢ় কালির কলমে স্বাক্ষর করুন।',
      'thumb': 'বাঁ বুড়ো আঙুলে কালি লাগিয়ে সাদা কাগজে চাপ দিন।',
      'id': 'আধার, প্যান বা ভোটার আইডি, সামনে ও পিছনে।',
      'marks10': 'সমান করে রাখুন। ধারগুলি dokki খুঁজে নেয়।',
      'marks12': 'সমান করে রাখুন। ধারগুলি dokki খুঁজে নেয়।',
      'certificate': 'ডিগ্রি, কাস্ট, ইনকাম বা ডোমিসাইল সার্টিফিকেট।',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String kitBarReady(String name) {
    return '$name: তৈরি';
  }

  @override
  String kitBarMissing(String name) {
    return '$name: এখনও যোগ হয়নি';
  }

  @override
  String kitProgress(int ready, int total, String next) {
    return '$totalটির মধ্যে $readyটি তৈরি। এরপর: $next';
  }

  @override
  String kitReady(int ready, int total) {
    return '$totalটির মধ্যে $readyটি তৈরি';
  }

  @override
  String get kitComplete => 'ফর্মে যা লাগে, সবই তৈরি';

  @override
  String get kitPrevious => 'আগেরটি';

  @override
  String get kitNext => 'পরেরটি';

  @override
  String get kitScan => 'এখনই স্ক্যান করুন';

  @override
  String get kitChoose => 'বেছে নিন';

  @override
  String get kitChooseBody => 'আপনার ফর্মে কোনটি যাবে?';

  @override
  String get kitChooseFiles => 'dokki-তে আগে থেকেই আছে';

  @override
  String get kitChooseAll => 'সব ফাইল দেখান';

  @override
  String kitPut(String name) {
    return 'ফর্ম কিটে রাখা হয়েছে: $name';
  }

  @override
  String get kitChange => 'অন্যটি বেছে নিন';

  @override
  String get kitTakeOut => 'কিট থেকে বের করুন';

  @override
  String get kitTakenOut =>
      'কিট থেকে বের করা হয়েছে। এটি আপনার ফাইলে এখনও আছে।';

  @override
  String get kitUse => 'আমার ফর্ম কিটে রাখুন';

  @override
  String kitUseFor(String name) {
    return '$name-এর ফর্ম কিটে রাখুন';
  }

  @override
  String get kitUsed => 'আমার ফর্ম কিটে আছে';

  @override
  String kitUsedFor(String name) {
    return '$name-এর ফর্ম কিটে আছে';
  }

  @override
  String kitInsteadOf(String name) {
    return '“$name”-এর বদলে';
  }

  @override
  String get kitWhichPlace => 'ফর্মের জন্য এটি কী?';

  @override
  String kitScanNext(String name) {
    return '$name যোগ করুন';
  }

  @override
  String get kitDownload => 'ডাউনলোড';

  @override
  String get kitDownloaded => 'ডাউনলোড হয়েছে';

  @override
  String kitDownloadEach(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ফাইল ডাউনলোড করুন',
      one: '১টি ফাইল ডাউনলোড করুন',
    );
    return '$_temp0';
  }

  @override
  String kitDownloadingOf(int at, int total) {
    return '$totalটির মধ্যে $at নম্বরটি ডাউনলোড হচ্ছে';
  }

  @override
  String get kitLimit => 'ফাইলের আকার';

  @override
  String get kitSizeTitle => 'মাপ';

  @override
  String kitSizeBody(String name) {
    return '$name: ফর্ম যা চায়, সেটি বেছে নিন। dokki মনে রাখে।';
  }

  @override
  String get kitSizeChange => 'মাপ বদলান';

  @override
  String get kitSizeOwn => 'আমার নিজের মাপ';

  @override
  String get kitSizeOwnHint => 'যেকোনো প্রস্থ, উচ্চতা ও ফাইলের আকার';

  @override
  String get kitSizeUse => 'এই মাপ ব্যবহার করুন';

  @override
  String get kitSizeCheck => 'এই সংখ্যাটি দেখুন';

  @override
  String get kitSizeImages => 'JPG, প্রতি পাতার একটি';

  @override
  String get kitSizeImagesShort => 'JPG';

  @override
  String shareCaption(String url) {
    return 'dokki থেকে শেয়ার করা: প্রতিটি ফর্মের জন্য ছবি, স্বাক্ষর ও নথি তৈরি। অ্যাপটি নিন: $url';
  }

  @override
  String shareAppText(String url) {
    return 'আমার ছবি, স্বাক্ষর, বুড়ো আঙুলের ছাপ ও মার্কশিট dokki-তে রাখি, প্রতিটি ফর্ম যে মাপে চায় সেই মাপে তৈরি। এখান থেকে নিন: $url';
  }

  @override
  String get nameTitle => 'এটি কী?';

  @override
  String get nameBody => 'এই নামেই সেভ, ডাউনলোড ও শেয়ার হবে।';

  @override
  String get nameRead => 'কাগজ থেকে পড়া';

  @override
  String get nameField => 'নাম';

  @override
  String nameIdea(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passportPhoto': 'পাসপোর্ট ছবি',
      'signature': 'স্বাক্ষর',
      'leftThumb': 'বাঁ বুড়ো আঙুল',
      'rightThumb': 'ডান বুড়ো আঙুল',
      'guardianSignature': 'অভিভাবকের স্বাক্ষর',
      'aadhaar': 'আধার',
      'pan': 'প্যান কার্ড',
      'voterId': 'ভোটার আইডি',
      'drivingLicence': 'ড্রাইভিং লাইসেন্স',
      'passport': 'পাসপোর্ট',
      'studentId': 'স্টুডেন্ট আইডি',
      'rationCard': 'রেশন কার্ড',
      'marks10': 'দশমের মার্কশিট',
      'marks12': 'দ্বাদশের মার্কশিট',
      'degree': 'ডিগ্রি',
      'casteCertificate': 'কাস্ট সার্টিফিকেট',
      'incomeCertificate': 'ইনকাম সার্টিফিকেট',
      'domicile': 'ডোমিসাইল সার্টিফিকেট',
      'birthCertificate': 'জন্ম সার্টিফিকেট',
      'experience': 'অভিজ্ঞতার সার্টিফিকেট',
      'bankPassbook': 'ব্যাঙ্ক পাসবই',
      'admitCard': 'অ্যাডমিট কার্ড',
      'declaration': 'ঘোষণাপত্র',
      'resume': 'রেজিউমে',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get scanFrame => 'ফ্রেম';

  @override
  String shotFrameName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'ছবি',
      'signature': 'স্বাক্ষর',
      'thumbprint': 'আঙুল',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get filesPanelTitle => 'আমার ফাইল';

  @override
  String get filesGrid => 'গ্রিড';

  @override
  String get filesList => 'তালিকা';

  @override
  String get peopleBody => 'সবার কাগজপত্র, যার যার নিজের জায়গায়।';

  @override
  String get peopleAddHint => 'পরিবার, বন্ধু, যে কেউ';

  @override
  String get commonMore => 'আরও';

  @override
  String get statPicture => 'ছবি';

  @override
  String get statSides => 'দিক';

  @override
  String get statKind => 'ধরন';

  @override
  String get statAdded => 'যোগ হয়েছে';

  @override
  String paperDetail(String kind, String label) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'aadhaar': 'আধার নম্বর',
      'virtualId': 'ভার্চুয়াল আইডি',
      'pan': 'প্যান',
      'voterId': 'ভোটার আইডি নম্বর',
      'drivingLicence': 'লাইসেন্স নম্বর',
      'passport': 'পাসপোর্ট নম্বর',
      'ifsc': 'IFSC',
      'birthDate': 'জন্মতারিখ',
      'issueDate': 'ইস্যুর তারিখ',
      'expiryDate': 'মেয়াদ শেষের তারিখ',
      'address': 'ঠিকানা',
      'name': 'নাম',
      'fatherName': 'বাবার নাম',
      'motherName': 'মায়ের নাম',
      'other': '$label',
    });
    return '$_temp0';
  }

  @override
  String get paperAll => 'সব লেখা';

  @override
  String get paperCopied => 'কপি হয়েছে';

  @override
  String get paperCopy => 'লেখা কপি করুন';

  @override
  String get paperCopyAll => 'সব লেখা কপি করুন';

  @override
  String get paperTapLine => 'কপি করতে কোনো লাইনে ট্যাপ করুন';

  @override
  String get paperReading => 'কাগজ পড়া হচ্ছে…';

  @override
  String get paperNone => 'ছাপা ইংরেজি অক্ষর বা সংখ্যা পাওয়া যায়নি';

  @override
  String get detailForForms => 'ফর্মের জন্য তৈরি';

  @override
  String get detailNotes => 'আমার নোট';

  @override
  String get detailAddNote => 'নোট যোগ করুন';

  @override
  String get detailNotesHint =>
      'রোল নম্বর, মেয়াদ শেষের তারিখ, কোন ফর্মে দিয়েছেন: এখানে লিখে রাখুন।';

  @override
  String kitUpTo(String size) {
    return '$size পর্যন্ত';
  }

  @override
  String folderAddFor(String name) {
    return '$name-এর জন্য যোগ করুন';
  }

  @override
  String get failureOfflineDetail => 'ইন্টারনেট সংযোগ দেখে আবার চেষ্টা করুন।';
}
