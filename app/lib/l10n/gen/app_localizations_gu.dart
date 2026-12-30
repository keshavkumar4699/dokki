// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appTitle => 'dokki';

  @override
  String get bootFailureKeystoreTitle => 'આ ફોન વૉલ્ટને સુરક્ષિત રાખી શકતો નથી';

  @override
  String get bootFailureKeystoreBody =>
      'dokki તેની માસ્ટર કી ફોનના સુરક્ષિત હાર્ડવેર (Android Keystore)માં રાખે છે, અને આ ડિવાઇસે જવાબ આપ્યો નથી. તમારા દસ્તાવેજોને નબળી સુરક્ષામાં રાખવાને બદલે dokki શરૂ નહીં થાય. ફોન રીસ્ટાર્ટ કરવાથી ક્યારેક મદદ મળે છે; નહીં તો, આ ડિવાઇસ સપોર્ટેડ નથી.';

  @override
  String get bootFailureDevVaultTitle => 'આ વૉલ્ટ ટેસ્ટ બિલ્ડથી બન્યું હતું';

  @override
  String get bootFailureDevVaultBody =>
      'આ ફોન પરનું વૉલ્ટ dokkiના ડેવલપમેન્ટ વર્ઝનથી બન્યું હતું, જે સુરક્ષિત હાર્ડવેરનો ઉપયોગ કરતું નથી. રિલીઝ થયેલી ઍપ તેને ખોલશે નહીં. નવેસરથી શરૂ કરવા Android સેટિંગ્સમાં dokkiનો સ્ટોરેજ સાફ કરો, અથવા તમારા Google Drive બૅકઅપમાંથી રિસ્ટોર કરો.';

  @override
  String get bootFailureUnexpectedTitle => 'dokki શરૂ થયું નહીં';

  @override
  String get bootFailureUnexpectedBody =>
      'ઍપ ખોલતી વખતે કંઈક ખોટું થયું. તમારા વૉલ્ટમાં કંઈ બદલાયું નથી. dokki બંધ કરીને ફરી ખોલો.';

  @override
  String get languageTitle => 'ભાષા';

  @override
  String get languageFollowPhone => 'ફોનની ભાષા';

  @override
  String languageFollowPhoneCurrent(String language) {
    return 'ફોનની ભાષા ($language)';
  }

  @override
  String get languageMachineTranslated =>
      'અંગ્રેજી સિવાયના અનુવાદો મશીનની મદદથી કરેલા છે. કંઈક વિચિત્ર લાગે, તો અંગ્રેજી શબ્દોને સાચા માનો.';

  @override
  String get commonBack => 'પાછા';

  @override
  String get commonContinue => 'આગળ વધો';

  @override
  String get commonCopy => 'કૉપિ કરો';

  @override
  String get onboardingLookingForBackup =>
      'Google Drive પર બેકઅપ શોધી રહ્યા છીએ…';

  @override
  String get onboardingRestoreMyVault => 'મારી ફાઇલો પાછી લાવો';

  @override
  String get onboardingContinueWithGoogle => 'Google સાથે આગળ વધો';

  @override
  String get onboardingGoogleNote =>
      'બધું એન્ક્રિપ્ટ થઈને તમારા પોતાના Google Driveમાં બૅકઅપ થાય છે. એ જ એકાઉન્ટ કોઈ પણ ફોન પર બધું પાછું લાવે છે, તેથી તે એકાઉન્ટને સુરક્ષિત રાખો.';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return 'તમારી ફાઇલોનો બૅકઅપ $account માં છે, $date થી.';
  }

  @override
  String get restoreWordsLabel => 'છ શબ્દો, ક્રમમાં';

  @override
  String get restoreWordsAlwaysEnglish =>
      'ઍપની ભાષા ગમે તે હોય, આ શબ્દો અંગ્રેજીમાં જ છે.';

  @override
  String get restoreWordsNext =>
      'આગળ, ફોનની ફિંગરપ્રિન્ટ, ચહેરા અથવા સ્ક્રીન લૉકથી ખાતરી કરો કે આ તમે જ છો.';

  @override
  String get restoreNoVault =>
      'આ Google એકાઉન્ટના Driveમાં કોઈ dokki વૉલ્ટ મળ્યું નથી.';

  @override
  String get restoringTitle => 'Driveમાંથી રિસ્ટોર કરી રહ્યા છીએ…';

  @override
  String get restoringSubtitle =>
      'સાઇન ઇન કરી રહ્યા છીએ, સીલ કરેલી કીરિંગ લાવી રહ્યા છીએ અને તમારી કી ખોલી રહ્યા છીએ.';

  @override
  String get failureInvalidAssetTitle => 'તે કામ ન કર્યું';

  @override
  String get failureInvalidAssetDetail =>
      'આઇટમ માગ્યા પ્રમાણે સેવ થઈ શકી નહીં.';

  @override
  String get failureCorruptFileTitle => 'ફાઇલ વાંચી શકાઈ નહીં';

  @override
  String get failureCorruptFileDetail =>
      'આ છબીનો ડેટા ખરાબ થયો છે અને ખોલી શકાતો નથી.';

  @override
  String get failureUnsupportedFormatTitle => 'અસમર્થિત છબી';

  @override
  String get failureUnsupportedFormatDetail =>
      'JPEG, PNG અથવા WebP છબી પસંદ કરો.';

  @override
  String get failureMissingVersionTitle => 'વર્ઝન મળ્યું નથી';

  @override
  String get failureMissingVersionDetail => 'તે વર્ઝન હવે આ વૉલ્ટમાં નથી.';

  @override
  String get failureBlobNotDownloadedTitle => 'હજુ ડાઉનલોડ થઈ રહ્યું છે';

  @override
  String get failureBlobNotDownloadedDetail =>
      'આ બીજા ડિવાઇસ પર ઉમેરાયું હતું અને તેની ફાઇલ હજુ અહીં આવી નથી. સિંક કરો, પછી ફરી પ્રયાસ કરો.';

  @override
  String get failureVersionNotRematerializableTitle =>
      'આ વર્ઝન ફરી બનાવી શકાતું નથી';

  @override
  String get failureVersionNotRematerializableDetail =>
      'તેના એડિટમાં એક એવું પગલું હતું જે ફરી ચલાવી શકાતું નથી, અને મૂળ ડેટા હવે નથી. બાકીના વર્ઝન પર અસર નથી.';

  @override
  String get failureEntryInvariantViolatedTitle => 'અહીં મંજૂરી નથી';

  @override
  String get failureEntryInvariantViolatedDetail =>
      'તે ફેરફાર આઇટમને અમાન્ય સ્થિતિમાં મૂકી દેત.';

  @override
  String get failureEncryptionFailedTitle => 'એન્ક્રિપ્ટ થઈ શક્યું નહીં';

  @override
  String get failureEncryptionFailedDetail =>
      'કંઈ સેવ થયું નથી. ફરી પ્રયાસ કરો.';

  @override
  String get failureIntegrityFailedTitle => 'ઇન્ટેગ્રિટી ચેક નિષ્ફળ';

  @override
  String get failureIntegrityFailedDetail =>
      'આ ફાઇલ dokkiની બહાર બદલાઈ છે અને બતાવવામાં આવશે નહીં.';

  @override
  String get failureDecryptionFailedTitle => 'ડિક્રિપ્ટ થઈ શક્યું નહીં';

  @override
  String get failureDecryptionFailedDetail => 'વૉલ્ટ કી આ ફાઇલ ખોલી શકી નહીં.';

  @override
  String get failureVaultLockedTitle => 'વૉલ્ટ લૉક છે';

  @override
  String get failureVaultLockedDetail => 'આગળ વધવા માટે અનલૉક કરો.';

  @override
  String get failureKeystoreInvalidatedTitle => 'ડિવાઇસ કી રીસેટ થઈ';

  @override
  String get failureKeystoreInvalidatedDetail =>
      'તમારું વૉલ્ટ ફરી ખોલવા Google સાથે આગળ વધો.';

  @override
  String get failureBiometricChangedTitle => 'બાયોમેટ્રિક બદલાયું';

  @override
  String get failureBiometricChangedDetail =>
      'આ ફોનની સુરક્ષા સેટિંગ્સ બદલાઈ, જેથી dokkiની કી દૂર થઈ. ફરી સેટ કરવા Google સાથે આગળ વધો.';

  @override
  String get failureNoDeviceLockTitle => 'પહેલાં સ્ક્રીન લૉક સેટ કરો';

  @override
  String get failureNoDeviceLockDetail =>
      'કીને સુરક્ષિત રાખવા dokkiને ડિવાઇસનો PIN, પેટર્ન અથવા પાસવર્ડ જોઈએ.';

  @override
  String get failureHardwareFailureTitle => 'સુરક્ષિત હાર્ડવેર ઉપલબ્ધ નથી';

  @override
  String get failureHardwareFailureDetail =>
      'આ ડિવાઇસ અત્યારે વૉલ્ટ ખોલી શકતું નથી.';

  @override
  String get failureKeyRotationFailedTitle => 'કી બદલવાનું પૂરું થયું નહીં';

  @override
  String get failureKeyRotationFailedDetail =>
      'તમારો ડેટા હજુ પાછલી કીથી વાંચી શકાય છે.';

  @override
  String get failureKeyEpochUnknownTitle => 'બીજા ડિવાઇસ પર કી બદલાઈ';

  @override
  String get failureKeyEpochUnknownDetail =>
      'બીજા ફોન પરના જૂના dokkiએ કી બદલી છે. આગળ વધવા સેટિંગ્સમાં તે વૉલ્ટનો પિન દાખલ કરો.';

  @override
  String get failureInsufficientStorageTitle => 'પૂરતી જગ્યા નથી';

  @override
  String get failureInsufficientStorageDetail =>
      'આ ડિવાઇસ પર જગ્યા ખાલી કરો, પછી ફરી પ્રયાસ કરો.';

  @override
  String get failureStorageIoTitle => 'સ્ટોરેજ ભૂલ';

  @override
  String get failureStorageIoDetail => 'ફાઇલ લખી કે વાંચી શકાઈ નહીં.';

  @override
  String get failureDatabaseTitle => 'ડેટાબેઝ ભૂલ';

  @override
  String get failureDatabaseDetail => 'ફેરફાર રેકોર્ડ થયો નથી.';

  @override
  String get failureMigrationFailedTitle => 'અપગ્રેડ નિષ્ફળ';

  @override
  String get failureMigrationFailedDetail =>
      'વૉલ્ટ ડેટાબેઝ અપગ્રેડ થઈ શક્યો નહીં. કંઈ ગુમાવાયું નથી.';

  @override
  String get failureInvalidExportDimensionsTitle => 'અમાન્ય એક્સપોર્ટ સાઇઝ';

  @override
  String get failureInvalidExportDimensionsDetail =>
      'પહોળાઈ, ઊંચાઈ અને માર્જિન તપાસો.';

  @override
  String get failureSizeUnattainableTitle =>
      'તે ફાઇલ સાઇઝ સુધી પહોંચી શકાતું નથી';

  @override
  String get failureSizeUnattainableDetail =>
      'સૌથી ઓછી ક્વૉલિટીમાં પણ પરિણામ મર્યાદા કરતાં મોટું છે. નાનું કરવાની મંજૂરી આપો અથવા મર્યાદા વધારો.';

  @override
  String get failurePdfGenerationFailedTitle => 'PDF નિષ્ફળ';

  @override
  String get failurePdfGenerationFailedDetail => 'એક પેજ બનાવી શકાયું નહીં.';

  @override
  String get failureImageProcessingFailedTitle => 'એડિટ નિષ્ફળ';

  @override
  String get failureImageProcessingFailedDetail =>
      'છબી પર ફેરફાર લાગુ થઈ શક્યો નહીં. કંઈ બદલાયું નથી.';

  @override
  String get failureNobodyInPictureTitle => 'આ ફોટામાં કોઈ વ્યક્તિ મળી નહીં';

  @override
  String get failureNobodyInPictureDetail =>
      'બૅકગ્રાઉન્ડ માટે એવો ફોટો જોઈએ જેમાં વ્યક્તિનો ચહેરો અને ખભા દેખાય.';

  @override
  String get failureSyncAuthRequiredTitle => 'ફરી સાઇન ઇન કરો';

  @override
  String get failureSyncAuthRequiredDetail =>
      'Google Drive ઍક્સેસની મુદત પૂરી થઈ.';

  @override
  String get failureSwitchFilesTitle => 'કેટલીક ફાઇલો ફક્ત Drive માં છે';

  @override
  String get failureSwitchFilesDetail =>
      'હમણાં બૅકઅપ લો દબાવો અને તેમને આ ફોન પર ડાઉનલોડ થવા દો, પછી એકાઉન્ટ બદલો.';

  @override
  String get failureSwitchOtherVaultTitle => 'તે એકાઉન્ટમાં બીજું વૉલ્ટ છે';

  @override
  String get failureSwitchOtherVaultDetail =>
      'તે પહેલેથી બીજા dokki વૉલ્ટનો બેકઅપ રાખે છે. બંને ભળી ન જાય તે માટે બીજું એકાઉન્ટ પસંદ કરો.';

  @override
  String get failureSyncTransportTitle => 'નેટવર્ક સમસ્યા';

  @override
  String get failureSyncTransportDetail =>
      'તમે ફરી ઑનલાઇન થશો ત્યારે સિંક ચાલુ રહેશે.';

  @override
  String get failureCloudRateLimitedTitle => 'ધીમું કરી રહ્યા છીએ';

  @override
  String get failureCloudRateLimitedDetail =>
      'Google Driveએ રાહ જોવા કહ્યું. સિંક આપમેળે ફરી પ્રયાસ કરશે.';

  @override
  String get failureCloudQuotaExceededTitle => 'Drive ભરાઈ ગયું છે';

  @override
  String get failureCloudQuotaExceededDetail =>
      'Google Drive પર જગ્યા ખાલી ન થાય ત્યાં સુધી અપલોડ અટકાવ્યા છે.';

  @override
  String get failureRemoteObjectMissingTitle => 'Drive પર નથી';

  @override
  String get failureRemoteObjectMissingDetail =>
      'સિંક થયેલી એક ફાઇલ Driveમાંથી ડિલીટ થઈ. તે ફરી અપલોડ થશે.';

  @override
  String get failureRemoteObjectTamperedTitle => 'Drive ફાઇલ નકારી';

  @override
  String get failureRemoteObjectTamperedDetail =>
      'સિંક થયેલી એક ફાઇલ ઇન્ટેગ્રિટી ચેકમાં નિષ્ફળ ગઈ અને તેને અલગ રાખવામાં આવી.';

  @override
  String get failureVersionConflictTitle => 'બે ડિવાઇસ પર એડિટ થયું';

  @override
  String get failureVersionConflictDetail =>
      'બંને વર્ઝન રાખ્યા છે. કયું બતાવવું તે પસંદ કરો.';

  @override
  String get failureSyncRequiresUpgradeTitle => 'dokki અપડેટ કરો';

  @override
  String get failureSyncRequiresUpgradeDetail =>
      'બીજા ડિવાઇસે એવો ડેટા લખ્યો છે જે આ વર્ઝન હજુ વાંચી શકતું નથી.';

  @override
  String get failureCancelledTitle => 'રદ થયું';

  @override
  String get failureCancelledDetail => 'કંઈ બદલાયું નથી.';

  @override
  String get failureInterruptedTitle => 'વચ્ચે અટક્યું';

  @override
  String get failureInterruptedDetail => 'આ આપમેળે ફરી શરૂ થશે.';

  @override
  String get failureUnknownTitle => 'કંઈક ખોટું થયું';

  @override
  String get failureUnknownDetail => 'ફરી પ્રયાસ કરો.';

  @override
  String get failureWrongPassphraseTitle => 'ખોટો પિન';

  @override
  String get failureActionChooseAnother => 'બીજું પસંદ કરો';

  @override
  String get failureActionRetry => 'ફરી પ્રયાસ કરો';

  @override
  String get failureActionUnlock => 'અનલૉક';

  @override
  String get failureActionRecover => 'રિકવર કરો';

  @override
  String get failureActionOpenSettings => 'સેટિંગ્સ ખોલો';

  @override
  String get failureActionFreeUpSpace => 'જગ્યા ખાલી કરો';

  @override
  String get failureActionSignIn => 'સાઇન ઇન';

  @override
  String get failureActionReview => 'જુઓ';

  @override
  String entryTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ફોટો',
      'id': 'ID કાર્ડ',
      'signature': 'સહી',
      'thumbprint': 'અંગૂઠાની છાપ',
      'document': 'દસ્તાવેજ',
      'other': 'આઇટમ',
    });
    return '$_temp0';
  }

  @override
  String entryTypePlural(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ફોટા',
      'id': 'ID કાર્ડ',
      'signature': 'સહીઓ',
      'thumbprint': 'અંગૂઠાની છાપો',
      'document': 'દસ્તાવેજો',
      'other': 'આઇટમો',
    });
    return '$_temp0';
  }

  @override
  String entryTypeHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'પાસપોર્ટ ફોટો, હેડશૉટ, કોઈ પણ એક છબી.',
      'id': 'કાર્ડનો આગળ અને પાછળનો ભાગ, સાથે એડિટ થાય છે.',
      'signature': 'સફેદ પર તમારી સહી, ફોર્મ પર મૂકવા તૈયાર.',
      'thumbprint':
          'અંગૂઠા પર શાહી લગાવી સાદા સફેદ કાગળ પર દબાવો, પછી સારા પ્રકાશમાં બરાબર ઉપરથી ફોટો લો. એડિટ → ફિલ્ટર → શાર્પન છાપને સ્પષ્ટ બનાવે છે.',
      'document':
          'ઘણા પેજ: પેજ ઉમેરો, ક્રમ બદલો, પછી એક PDF તરીકે એક્સપોર્ટ કરો.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String entryUntitled(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'નામ વગરનો ફોટો',
      'id': 'નામ વગરનું ID કાર્ડ',
      'signature': 'નામ વગરની સહી',
      'thumbprint': 'નામ વગરની અંગૂઠાની છાપ',
      'document': 'નામ વગરનો દસ્તાવેજ',
      'other': 'નામ વગરનું',
    });
    return '$_temp0';
  }

  @override
  String entryPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count પેજ',
      one: '1 પેજ',
    );
    return '$_temp0';
  }

  @override
  String entrySideCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count બાજુ',
      one: '1 બાજુ',
    );
    return '$_temp0';
  }

  @override
  String get homeLockNow => 'હમણાં લૉક કરો';

  @override
  String get homeSettings => 'સેટિંગ્સ';

  @override
  String get homeEmptyTitle => 'તમારું વૉલ્ટ ખાલી છે';

  @override
  String get homeEmptyMessage =>
      'ફોટો, ID કાર્ડ અથવા દસ્તાવેજ ઉમેરવા + દબાવો. આવતાંની સાથે જ બધું એન્ક્રિપ્ટ થાય છે.';

  @override
  String homeEmptyFiltered(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'હજુ કોઈ ફોટો નથી',
      'id': 'હજુ કોઈ ID કાર્ડ નથી',
      'signature': 'હજુ કોઈ સહી નથી',
      'thumbprint': 'હજુ કોઈ અંગૂઠાની છાપ નથી',
      'document': 'હજુ કોઈ દસ્તાવેજ નથી',
      'other': 'હજુ કંઈ નથી',
    });
    return '$_temp0';
  }

  @override
  String get homeAdd => 'ઉમેરો';

  @override
  String get homeNoMatches => 'કોઈ મેળ નથી';

  @override
  String get homeNoMatchesMessage => 'બીજું કંઈક શોધી જુઓ.';

  @override
  String get homeFilterAll => 'બધું';

  @override
  String get commonClear => 'સાફ કરો';

  @override
  String get commonRetry => 'ફરી પ્રયાસ કરો';

  @override
  String get sourceCamera => 'કૅમેરા';

  @override
  String get sourceGallery => 'ગૅલરી';

  @override
  String get sourcePdf => 'PDF';

  @override
  String get unlockTitle => 'dokki લૉક છે';

  @override
  String get unlockButton => 'અનલૉક કરો';

  @override
  String get unlockPromptTitle => 'dokki અનલૉક કરો';

  @override
  String get unlockPromptSubtitle =>
      'તમારી ફિંગરપ્રિન્ટ, ચહેરો અથવા સ્ક્રીન લૉક વાપરો';

  @override
  String get unlockKeyInvalidated =>
      'આ ફોનનો સ્ક્રીન લૉક બદલાયો, તેથી Androidએ dokkiની કી દૂર કરી. જે Google એકાઉન્ટમાં તમારો બૅકઅપ છે તેનાથી આગળ વધો, એટલે બધું ફરી ખૂલી જશે.';

  @override
  String get unlockReasonUser =>
      'ફિંગરપ્રિન્ટ, ચહેરા અથવા સ્ક્રીન લૉકથી અનલૉક ન કરો ત્યાં સુધી તમારા દસ્તાવેજો સીલ રહે છે.';

  @override
  String get unlockReasonPlatform => 'ફોન લૉક થયો ત્યારે લૉક થયું.';

  @override
  String get openingVault => 'તમારું વૉલ્ટ ખૂલી રહ્યું છે…';

  @override
  String get openingTryAgain => 'ફરી પ્રયાસ કરો';

  @override
  String get openingLock => 'લૉક';

  @override
  String get timeJustNow => 'હમણાં જ';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count મિનિટ પહેલાં',
      one: '1 મિનિટ પહેલાં',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count કલાક પહેલાં',
      one: '1 કલાક પહેલાં',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'ગઈકાલે';

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count દિવસ પહેલાં',
      one: '1 દિવસ પહેલાં',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'રદ કરો';

  @override
  String get commonDelete => 'ડિલીટ';

  @override
  String get commonShare => 'શેર કરો';

  @override
  String get commonSaveToDownloads => 'ડાઉનલોડ્સમાં સેવ કરો';

  @override
  String get detailRemove => 'દૂર કરો';

  @override
  String get detailDeletedTitle => 'આ આઇટમ ડિલીટ થઈ ગઈ';

  @override
  String get detailDeletedMessage => 'તે હવે વૉલ્ટમાં નથી.';

  @override
  String get detailEditDetails => 'વિગતો એડિટ કરો';

  @override
  String get detailActionEdit => 'એડિટ';

  @override
  String get detailActionHistory => 'ઇતિહાસ';

  @override
  String get detailSectionDetails => 'વિગતો';

  @override
  String get detailSectionPages => 'પેજ';

  @override
  String get detailSectionRecentExports => 'તાજેતરના એક્સપોર્ટ';

  @override
  String get slotFront => 'આગળ';

  @override
  String get slotBack => 'પાછળ';

  @override
  String slotPageOf(int page, int total) {
    return 'પેજ $page / $total';
  }

  @override
  String exportStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'CANCELLED': 'રદ',
      'FAILED': 'નિષ્ફળ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportAgain => 'ફરી એક્સપોર્ટ કરો';

  @override
  String get exportKeptUntilToday => 'આજ સુધી રાખ્યું';

  @override
  String get exportKeptUntilTomorrow => 'આવતીકાલ સુધી રાખ્યું';

  @override
  String exportKeptForDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'હજુ $count દિવસ રાખ્યું',
    );
    return '$_temp0';
  }

  @override
  String exportPaperName(String paper) {
    String _temp0 = intl.Intl.selectLogic(paper, {
      'A5': 'A5',
      'LETTER': 'Letter',
      'LEGAL': 'Legal',
      'CUSTOM': 'કસ્ટમ સાઇઝ',
      'other': 'A4',
    });
    return '$_temp0';
  }

  @override
  String exportPurposePdf(String layout, String paper) {
    String _temp0 = intl.Intl.selectLogic(layout, {
      'sideBySide': '$paper PDF, બાજુ-બાજુમાં',
      'vertical': '$paper PDF, ઉપર-નીચે',
      'grid': '$paper PDF, એક પેજ પર 4',
      'flow': '$paper PDF, કાર્ડ સાઇઝમાં',
      'tile': '$paper PDF, પ્રિન્ટ શીટ',
      'other': '$paper PDF',
    });
    return '$_temp0';
  }

  @override
  String get exportPurposeLossless => 'લૉસલેસ PNG';

  @override
  String exportPurposeEmail(String size) {
    return 'ઇમેઇલ માટે યોગ્ય (≈$size)';
  }

  @override
  String get presetFullQuality => 'પૂર્ણ ક્વૉલિટી';

  @override
  String get warnTargetSizeMissed =>
      'માગેલી સાઇઝના 10%ની અંદર લાવી શકાયું નહીં; આ સૌથી નજીકનું છે.';

  @override
  String get warnQualityFloorReached =>
      'આ સુધી પહોંચવા ઓછામાં ઓછી ક્વૉલિટી સુધી કમ્પ્રેસ કર્યું.';

  @override
  String get warnUpscaledBeyondSource => 'મૂળ કરતાં મોટું — અપસ્કેલ કર્યું.';

  @override
  String get warnSourceEvicted =>
      'આ વર્ઝન પહેલાં તેના એડિટ ઇતિહાસમાંથી ફરી બનાવવામાં આવ્યું.';

  @override
  String get warnAspectRatioAdjusted => 'ફિટ થવા માટે પ્રમાણ બદલ્યું.';

  @override
  String get warnSourceChanged =>
      'ચોક્કસ વર્ઝન ઉપલબ્ધ નહોતું; તેના બદલે હાલનું વાપર્યું.';

  @override
  String get warnSuboptimalDpi => 'તે સાઇઝ માટે પ્રિન્ટ રિઝોલ્યુશનથી ઓછું.';

  @override
  String get warnDimensionsReducedForSize =>
      'તમે સેટ કરેલી સાઇઝમાં બેસાડવા નાનું કર્યું — એ જ આકાર, ઓછા પિક્સેલ.';

  @override
  String get warnBelowMinimumSize =>
      'તમે સેટ કરેલી ઓછામાં ઓછી સાઇઝ સુધી પહોંચી શકાયું નહીં; મૂળમાંથી આનાથી મોટું બનતું નથી.';

  @override
  String get commonSave => 'સેવ કરો';

  @override
  String get commonClose => 'બંધ કરો';

  @override
  String get commonReset => 'રીસેટ';

  @override
  String get editTitle => 'એડિટ';

  @override
  String get editUndo => 'પૂર્વવત્';

  @override
  String get editPreviewUnavailable => 'પ્રીવ્યૂ ઉપલબ્ધ નથી';

  @override
  String get editHintIdle =>
      'એડિટ પહેલાં અહીં દેખાય છે. સેવ ન કરો ત્યાં સુધી કંઈ બદલાતું નથી.';

  @override
  String editHintPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count એડિટ બાકી છે. સેવ કરવાથી નવું વર્ઝન બનશે; હાલનું ઇતિહાસમાં રહેશે.',
      one:
          '1 એડિટ બાકી છે. સેવ કરવાથી નવું વર્ઝન બનશે; હાલનું ઇતિહાસમાં રહેશે.',
    );
    return '$_temp0';
  }

  @override
  String get editToolStraighten => 'સીધું કરો';

  @override
  String get editToolCrop => 'ક્રૉપ';

  @override
  String get editToolRotate => 'ફેરવો';

  @override
  String get editToolFilter => 'ફિલ્ટર';

  @override
  String get editToolBackdrop => 'બૅકગ્રાઉન્ડ';

  @override
  String adjustTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'brightness': 'તેજ',
      'contrast': 'કૉન્ટ્રાસ્ટ',
      'exposure': 'એક્સપોઝર',
      'highlights': 'હાઇલાઇટ્સ',
      'shadows': 'પડછાયા',
      'color': 'રંગ',
      'warmth': 'હૂંફ',
      'sharpness': 'શાર્પનેસ',
      'other': 'ગોઠવણ',
    });
    return '$_temp0';
  }

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'original': 'મૂળ',
      'magicColor': 'મૅજિક કલર',
      'magicCard': 'મૅજિક કલર',
      'noShadow': 'પડછાયા વગર',
      'lighten': 'ચમકાવો',
      'grayscale': 'ગ્રેસ્કેલ',
      'blackAndWhite': 'બ્લૅક ઍન્ડ વ્હાઇટ',
      'boldPrint': 'ઘાટી છાપ',
      'inkSaver': 'ઓછી શાહી',
      'cleanInk': 'ચોખ્ખી શાહી',
      'blackInk': 'કાળી શાહી',
      'blueInk': 'વાદળી શાહી',
      'sharpen': 'શાર્પન',
      'auto': 'ઑટો',
      'bright': 'ચમકદાર',
      'vivid': 'ઘાટા રંગ',
      'crisp': 'સ્પષ્ટ',
      'warm': 'હૂંફાળું',
      'cool': 'ઠંડું',
      'monochrome': 'બ્લૅક ઍન્ડ વ્હાઇટ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String editUseOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'બધા $count પેજ પર લગાવો',
    );
    return '$_temp0';
  }

  @override
  String get editUseOnBothSides => 'બંને બાજુ લગાવો';

  @override
  String editOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'બધા $count પેજ પર લાગ્યું છે',
    );
    return '$_temp0';
  }

  @override
  String get editOnBothSides => 'બંને બાજુ લાગ્યું છે';

  @override
  String get editBefore => 'પહેલાં';

  @override
  String get editBeforeHint => 'ચિત્ર પહેલાં કેવું હતું તે જોવા દબાવી રાખો';

  @override
  String get editBackdropSubtitle =>
      'વ્યક્તિને શોધે છે, તેમની પાછળનું બધું દૂર કરે છે, અને ત્યાં તમે પસંદ કરેલો રંગ ભરે છે. આ ફોન પર જ ચાલે છે; ફોટો ક્યાંય અપલોડ થતો નથી.';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'આછો વાદળી',
      'white': 'સફેદ',
      'offWhite': 'ઑફ-વ્હાઇટ',
      'grey': 'ગ્રે',
      'red': 'લાલ',
      'own': 'તમારો રંગ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get backdropTouchUp => 'ભૂંસો અથવા પાછું લાવો';

  @override
  String get backdropRemove => 'દૂર કરો';

  @override
  String get backdropWorking => 'વ્યક્તિને શોધી રહ્યાં છીએ…';

  @override
  String get brushErase => 'ભૂંસો';

  @override
  String get brushRestore => 'પાછું લાવો';

  @override
  String get brushSize => 'બ્રશનું કદ';

  @override
  String get brushWhole => 'આખું ચિત્ર બતાવો';

  @override
  String get brushEraseHint =>
      'જે દૂર કરવું હોય તેના પર આંગળી ફેરવો. બે આંગળીથી ઝૂમ કરો.';

  @override
  String get brushRestoreHint =>
      'જે રહી ગયું હોય તેના પર આંગળી ફેરવો: તે ઝાંખું દેખાય છે. બે આંગળીથી ઝૂમ કરો.';

  @override
  String get eraserAll => 'બધું';

  @override
  String get eraserAllHint =>
      'જે દૂર કરવું હોય તેના પર આંગળી ફેરવો: ત્યાં ચોખ્ખો કાગળ આવી જાય છે. બે આંગળીથી ઝૂમ કરો.';

  @override
  String get eraserStains => 'ફક્ત ડાઘ';

  @override
  String get eraserStainsHint =>
      'ડાઘ પર આંગળી ફેરવો: લખાણ રહે છે, બાકીનું ચોખ્ખું થઈ જાય છે. બે આંગળીથી ઝૂમ કરો.';

  @override
  String get editChipRotated => 'ફેરવ્યું';

  @override
  String get editChipCropped => 'ક્રૉપ કર્યું';

  @override
  String get editChipStraightened => 'સીધું કર્યું';

  @override
  String editChipBackdrop(String color) {
    return 'બૅકગ્રાઉન્ડ: $color';
  }

  @override
  String get editChipTouchedUp => 'કટઆઉટ સુધાર્યું';

  @override
  String get editSaving => 'સેવ કરી રહ્યા છીએ…';

  @override
  String editSavingOf(int done, int total) {
    return '$totalમાંથી $done સેવ કરી રહ્યા છીએ…';
  }

  @override
  String get editDiscardTitle => 'એડિટ છોડી દેવા છે?';

  @override
  String get editDiscardBody => 'હજુ સુધી કંઈ સેવ થયું નથી.';

  @override
  String get editKeepEditing => 'એડિટ ચાલુ રાખો';

  @override
  String get editDiscard => 'છોડી દો';

  @override
  String get cropFree => 'મુક્ત';

  @override
  String get cropHint => 'ખૂણા ખેંચો, અથવા આકાર લૉક કરવા કોઈ આકાર પસંદ કરો.';

  @override
  String get cropSquare => 'ચોરસ';

  @override
  String get cropA4Page => 'A4 પેજ';

  @override
  String printSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passport': 'પાસપોર્ટ 35 × 45',
      'stamp': 'સ્ટૅમ્પ 20 × 25',
      'visa': 'વિઝા 2 × 2 in',
      'square': 'ચોરસ 1:1',
      'postcard': 'પોસ્ટકાર્ડ 4 × 6 in',
      'formBox': 'ફોર્મ બૉક્સ 35 × 15',
      'wide': 'પહોળું 50 × 20',
      'cheque': 'ચેક 60 × 15',
      'impression': 'છાપ 30 × 30',
      'small': 'નાનું 20 × 20',
      'box': 'બૉક્સ 35 × 35',
      'card': 'કાર્ડ 85.6 × 54',
      'halfCard': 'અડધું કાર્ડ 43 × 54',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get cornerTitle => 'ખૂણા ગોઠવો';

  @override
  String get cornerAuto => 'ઑટો';

  @override
  String get cornerNotConvex =>
      'ખૂણા એકબીજાને ઓળંગવા ન જોઈએ: આકાર ઉભરેલો (convex) રાખો.';

  @override
  String get cornerNothingFound =>
      'કિનારીઓ આપમેળે મળી નહીં — ખૂણાને દસ્તાવેજ પર ખેંચો.';

  @override
  String get cornerDrag => 'ખૂણાને દસ્તાવેજની કિનારીઓ પર ખેંચો.';

  @override
  String get historyExplain =>
      'મૂળ હંમેશા રાખવામાં આવે છે. તાજેતરના એડિટ તેમના પિક્સેલ રાખે છે; જૂના એડિટ તેમની રેસિપી રાખે છે અને જરૂર પડ્યે ફરી બને છે.';

  @override
  String get historyOriginal => 'મૂળ';

  @override
  String get historyDownloading => 'Driveમાંથી ડાઉનલોડ થઈ રહ્યું છે';

  @override
  String get historyRebuilds => 'જરૂર પડ્યે ફરી બને છે';

  @override
  String get historyUnavailable => 'ઉપલબ્ધ નથી';

  @override
  String get historyCurrent => 'હાલનું';

  @override
  String opName(String op) {
    String _temp0 = intl.Intl.selectLogic(op, {
      'crop': 'ક્રૉપ',
      'perspective': 'સીધું કરવું',
      'rotate': 'ફેરવવું',
      'brightness': 'તેજ',
      'contrast': 'કૉન્ટ્રાસ્ટ',
      'exposure': 'એક્સપોઝર',
      'sharpen': 'શાર્પનેસ',
      'denoise': 'નૉઇઝ ઘટાડો',
      'resize': 'સાઇઝ બદલો',
      'filter': 'ફિલ્ટર',
      'background': 'બૅકગ્રાઉન્ડ',
      'adjust': 'ગોઠવણો',
      'erase': 'ભૂંસવું',
      'other': 'એડિટ',
    });
    return '$_temp0';
  }

  @override
  String get detailsFieldTitle => 'શીર્ષક';

  @override
  String get detailsFieldNote => 'નોંધ';

  @override
  String get detailsFieldTags => 'ટૅગ';

  @override
  String get detailsTagsHelper => 'અલ્પવિરામથી અલગ કરો';

  @override
  String get commonDone => 'થઈ ગયું';

  @override
  String get downloadsUnavailable => 'આ ડિવાઇસમાં ડાઉનલોડ્સ ફોલ્ડર નથી.';

  @override
  String downloadsSaved(String name) {
    return 'ડાઉનલોડ્સમાં સેવ થયું: $name';
  }

  @override
  String downloadsSavedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ફાઇલો ડાઉનલોડ્સમાં સેવ થઈ',
    );
    return '$_temp0';
  }

  @override
  String dimensionMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'source': 'મૂળ સાઇઝ',
      'common': 'સામાન્ય સાઇઝ',
      'pixels': 'પિક્સેલ',
      'cm': 'સેન્ટિમીટર',
      'inch': 'ઇંચ',
      'ratio': 'પ્રમાણ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ratioPreset(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'square': 'ચોરસ 1:1',
      'portrait34': 'પોર્ટ્રેટ 3:4',
      'landscape43': 'લૅન્ડસ્કેપ 4:3',
      'portrait23': 'પોર્ટ્રેટ 2:3',
      'widescreen916': 'વાઇડસ્ક્રીન 9:16',
      'passport': 'પાસપોર્ટ ફોટો',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportTitle => 'એક્સપોર્ટ';

  @override
  String get exportImagesTitle => 'અલગ છબીઓ';

  @override
  String get exportImagesHintSides =>
      'આગળ અને પાછળ બે JPG ફાઇલો તરીકે, કૉમ્પ્રેસ કરેલી, મૂળ સાઇઝમાં.';

  @override
  String exportImagesHintPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count પેજ $count JPG ફાઇલો તરીકે, કૉમ્પ્રેસ કરેલી, મૂળ સાઇઝમાં.',
    );
    return '$_temp0';
  }

  @override
  String exportImagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count છબીઓ',
      one: '1 છબી',
    );
    return '$_temp0';
  }

  @override
  String exportImageOf(int index, int total) {
    return 'છબી $index / $total';
  }

  @override
  String get exportKeepTitle => 'ફાઇલ 7 દિવસ રાખો';

  @override
  String get exportKeepSubtitle =>
      'ફરી એક્સપોર્ટ કર્યા વિના ઇતિહાસમાંથી ફરી શેર કરો. તે વૉલ્ટમાં એન્ક્રિપ્ટેડ રહે છે.';

  @override
  String get exportPagesNone => 'ઓછામાં ઓછું એક પેજ પસંદ કરો.';

  @override
  String exportPagesOne(int total) {
    return '$totalમાંથી 1 પેજ · JPG અથવા PDF';
  }

  @override
  String exportPagesSome(int count, int total) {
    return '$totalમાંથી $count પેજ · PDF';
  }

  @override
  String get exportPages => 'પેજ';

  @override
  String get exportAllPages => 'બધા પેજ';

  @override
  String get exportPaper => 'કાગળ';

  @override
  String get exportLayout => 'લેઆઉટ';

  @override
  String get exportPortrait => 'પોર્ટ્રેટ';

  @override
  String get exportLandscape => 'લૅન્ડસ્કેપ';

  @override
  String get exportPerPage => 'દરેક પેજ પર';

  @override
  String get exportPerPageCard => 'કાર્ડ';

  @override
  String get exportPerPageSide => '2 બાજુ-બાજુમાં';

  @override
  String get exportPerPageStack => '2 ઉપર-નીચે';

  @override
  String exportEachCopyPrints(String size) {
    return 'દરેક નકલ $size પર પ્રિન્ટ થાય છે.';
  }

  @override
  String exportCopyPrintsAtShape(int width, int height, String name) {
    return 'આ છબીના આકારમાં દરેક નકલ $width × $height mm પર પ્રિન્ટ થાય છે. બરાબર ફિટ કરવા, એડિટમાં $name પર ક્રૉપ કરો.';
  }

  @override
  String get exportPrintSize => 'પ્રિન્ટ સાઇઝ';

  @override
  String get exportFitPage => 'પેજમાં ફિટ કરો';

  @override
  String get exportCopies => 'નકલો';

  @override
  String get exportDimensions => 'માપ';

  @override
  String get exportPickSize => 'એક સાઇઝ પસંદ કરો.';

  @override
  String exportSizeAtDpi(String size, int dpi, int width, int height) {
    return '$size, $dpi dpi પર — $width × $height px.';
  }

  @override
  String get exportLongEdge => 'લાંબી બાજુ (px)';

  @override
  String get exportWidth => 'પહોળાઈ';

  @override
  String get exportHeight => 'ઊંચાઈ';

  @override
  String get exportDpi => 'DPI';

  @override
  String get exportNeedWidthOrHeight =>
      'પહોળાઈ અથવા ઊંચાઈ (અથવા બંને) દાખલ કરો.';

  @override
  String get exportSizeRange => 'સાઇઝ રેન્જ';

  @override
  String get exportMinKb => 'ઓછામાં ઓછું (KB)';

  @override
  String get exportNoFloor => 'કોઈ લઘુત્તમ નહીં';

  @override
  String get exportMaxKb => 'વધુમાં વધુ (KB)';

  @override
  String get exportNoCeiling => 'કોઈ મહત્તમ નહીં';

  @override
  String get exportRangeInvalid => 'લઘુત્તમ, મહત્તમ કરતાં મોટું ન હોઈ શકે.';

  @override
  String get exportRangeBestEffort =>
      'શક્ય એટલો પ્રયાસ: જો સામગ્રી બરાબર તે રેન્જમાં ન આવી શકે તો કમ્પ્રેશન થોડું બહાર જઈ શકે.';

  @override
  String get footerTitle => 'ફોટા નીચે ફૂટર';

  @override
  String get footerSubtitle =>
      'દરેક નકલની નીચેની પટ્ટીમાં પ્રિન્ટ થાય છે, ફોર્મ માગે તેમ.';

  @override
  String get footerName => 'નામ';

  @override
  String get footerNameHint => 'ફક્ત તારીખ માટે ખાલી છોડો';

  @override
  String get footerAddDate => 'આજની તારીખ ઉમેરો';

  @override
  String get footerBandNote =>
      'આ લાઇન છબી નીચે 6 mmની પટ્ટીમાં આવે છે; છબી તમે પસંદ કરેલી પ્રિન્ટ સાઇઝમાં જ રહે છે.';

  @override
  String get footerLatinOnly =>
      'પ્રિન્ટ થતું ફૂટર ફક્ત લૅટિન અક્ષરો સ્વીકારે છે. સાચું પ્રિન્ટ થાય તે માટે નામ અંગ્રેજી અક્ષરો (A–Z)માં ટાઇપ કરો.';

  @override
  String presetName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'full': 'પૂર્ણ ક્વૉલિટી',
      'a4pdf': 'A4 PDF (પ્રિન્ટ માટે તૈયાર)',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String presetHint(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'a4pdf':
          'દરેક સ્કૅન એક A4 પેજ પર; ID કાર્ડની આગળ અને પાછળની બાજુ કાર્ડ સાઇઝમાં, ફોટોકૉપીની જેમ.',
      'other': 'પ્રિન્ટ અને રેકોર્ડ માટે શ્રેષ્ઠ.',
    });
    return '$_temp0';
  }

  @override
  String get exportExporting => 'એક્સપોર્ટ થઈ રહ્યું છે';

  @override
  String get exportReadyTitle => 'શેર કરવા તૈયાર';

  @override
  String get exportLeavesUnencrypted =>
      'શેર કરતાં એન્ક્રિપ્શન વગર વૉલ્ટની બહાર જાય છે';

  @override
  String get exportKeptSevenDays => '7 દિવસ રાખ્યું';

  @override
  String get exportStageChecking => 'વિનંતી તપાસી રહ્યા છીએ…';

  @override
  String get exportStagePages => 'પેજ શોધી રહ્યા છીએ…';

  @override
  String get exportStagePreparing => 'ડિક્રિપ્ટ કરીને તૈયાર કરી રહ્યા છીએ…';

  @override
  String get exportStageSizing => 'યોગ્ય સાઇઝ શોધી રહ્યા છીએ…';

  @override
  String get exportStageEncoding => 'એન્કોડ કરી રહ્યા છીએ…';

  @override
  String get exportStageSealing => 'પરિણામ સીલ કરી રહ્યા છીએ…';

  @override
  String get exportStageRecording => 'રેકોર્ડ કરી રહ્યા છીએ…';

  @override
  String get settingsSecurity => 'સુરક્ષા';

  @override
  String settingsModifiedDevice(String signals) {
    return 'આ ડિવાઇસમાં ફેરફારના સંકેતો છે ($signals). ખુલ્લું વૉલ્ટ સમાધાન થયેલા ડિવાઇસ પર સુરક્ષિત રાખી શકાતું નથી.';
  }

  @override
  String get settingsDevKeysTitle => 'ડેવલપમેન્ટ બિલ્ડ: સૉફ્ટવેર કી';

  @override
  String get settingsDevKeysBody =>
      'કી ફોનના સુરક્ષિત હાર્ડવેરમાં નહીં, સૉફ્ટવેરમાં રાખવામાં આવે છે. આ બિલ્ડ પરીક્ષણ માટે છે, સાચા દસ્તાવેજો માટે નહીં.';

  @override
  String get settingsHardwareKeysTitle => 'હાર્ડવેર સુરક્ષા કી';

  @override
  String get settingsHardwareKeysBody =>
      'આ ફોન પર તમારી ફાઇલોની કી તેના સુરક્ષિત હાર્ડવેરમાં રહે છે અને ફક્ત તમારી ફિંગરપ્રિન્ટ, ચહેરા અથવા સ્ક્રીન લૉકથી જ ખૂલે છે.';

  @override
  String get settingsRotateKeys => 'એન્ક્રિપ્શન કી બદલો';

  @override
  String get settingsRotateKeysIdle =>
      'નવી માસ્ટર કી; દરેક ફાઇલ તેમાં ફરી લપેટાય છે';

  @override
  String settingsRotateKeysRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ફાઇલો નવી કીમાં લપેટાઈ રહી છે: $count બાકી. ત્યાં સુધી વૉલ્ટ વાપરી શકાય છે.',
    );
    return '$_temp0';
  }

  @override
  String get settingsStorage => 'સ્ટોરેજ';

  @override
  String get settingsAbout => 'વિશે';

  @override
  String settingsDevice(String id) {
    return 'ડિવાઇસ $id';
  }

  @override
  String get settingsPrivacyNote =>
      'dokki કોઈ સર્વર ચલાવતું નથી: અમારી પાસે કંઈ આવતું નથી. તમે શેર કે સેવ કરો ત્યારે જ ફાઇલો આ ફોનની બહાર જાય છે, અથવા એન્ક્રિપ્ટ થઈને તમારા પોતાના Google Driveમાં.';

  @override
  String get storageMeasuring => 'માપી રહ્યા છીએ…';

  @override
  String get storageVault => 'વૉલ્ટ સ્ટોરેજ';

  @override
  String storageBreakdown(
    String documents,
    String thumbnails,
    String exports,
    String sync,
  ) {
    return 'દસ્તાવેજો $documents · થંબનેઇલ $thumbnails · એક્સપોર્ટ $exports · સિંક $sync';
  }

  @override
  String storageTotal(String total) {
    return 'કુલ $total';
  }

  @override
  String storageTotalFree(String total, String free) {
    return 'કુલ $total · $free ખાલી';
  }

  @override
  String get storageNearlyFull =>
      'સ્ટોરેજ લગભગ ભરાઈ ગયો છે. પહેલાં થંબનેઇલ નાના થાય છે; જગ્યા ન મળે ત્યાં સુધી નવા ઇમ્પોર્ટ અટકે છે.';

  @override
  String get syncConnect => 'Google Driveમાં બૅકઅપ લો';

  @override
  String get syncConnectBody =>
      'દરેક વસ્તુની એન્ક્રિપ્ટેડ નકલ તમારા પોતાના Driveમાં જાય છે. એ જ Google એકાઉન્ટ કોઈ પણ ફોન પર બધું પાછું લાવે છે.';

  @override
  String get syncConnected => 'Google Drive કનેક્ટ થયું';

  @override
  String get syncSwitchAccount => 'બદલો';

  @override
  String get syncSwitchTitle => 'બીજા એકાઉન્ટમાં બેકઅપ લેવો છે?';

  @override
  String syncSwitchBody(String email) {
    return 'જે Google એકાઉન્ટમાં બેકઅપ લેવો હોય તે પસંદ કરો. આખું વૉલ્ટ ત્યાં શરૂઆતથી અપલોડ થશે; $email માંનો બેકઅપ જેમ છે તેમ રહેશે.';
  }

  @override
  String get syncSwitchBodyUnknown =>
      'જે Google એકાઉન્ટમાં બેકઅપ લેવો હોય તે પસંદ કરો. આખું વૉલ્ટ ત્યાં શરૂઆતથી અપલોડ થશે; જૂનો બેકઅપ જેમ છે તેમ રહેશે.';

  @override
  String get syncSwitchChoose => 'એકાઉન્ટ પસંદ કરો';

  @override
  String syncSwitchedTo(String email) {
    return 'હવે $email માં બેકઅપ થઈ રહ્યો છે';
  }

  @override
  String syncConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'જોવા માટે $count સંઘર્ષ',
      one: 'જોવા માટે 1 સંઘર્ષ',
    );
    return '$_temp0';
  }

  @override
  String get syncKeysRotatedTitle => 'બીજા ડિવાઇસ પર કી બદલાઈ';

  @override
  String get syncKeysRotatedBody =>
      'બીજા ફોન પરના જૂના dokkiએ તે બદલી છે. તે વૉલ્ટનો પિન દાખલ કરો; ત્યાં સુધી બૅકઅપ રાહ જુએ છે.';

  @override
  String get syncNow => 'હમણાં બૅકઅપ લો';

  @override
  String get syncDisconnect => 'ડિસ્કનેક્ટ';

  @override
  String get syncDisconnectBody =>
      'સીલ કરેલો ડેટા Drive પર રહે છે; આ ડિવાઇસ સિંક કરવાનું બંધ કરે છે.';

  @override
  String get mergeKeysTitle => 'એન્ક્રિપ્શન કી અપડેટ કરો';

  @override
  String get mergeKeysBody =>
      'બીજા ફોને જૂના dokkiથી વૉલ્ટની કી બદલી. તે વૉલ્ટનો પિન નવી કી ખોલે છે, અને તમારા ફોનનો લૉક તેને આ ફોન પર સીલ કરે છે.';

  @override
  String get mergeKeysUpToDate => 'કી પહેલેથી અપ ટુ ડેટ હતી.';

  @override
  String get mergeKeysUpdated => 'કી અપડેટ થઈ. સિંક ફરી શરૂ થઈ રહ્યું છે.';

  @override
  String get mergeKeysUpdate => 'કી અપડેટ કરો';

  @override
  String get mergeKeysNotNow => 'હમણાં નહીં';

  @override
  String get rotateKeysBody =>
      'એક નવી માસ્ટર કી બને છે અને વૉલ્ટ તરત તેના પર ખસે છે. પછી તમારી ફાઇલો બૅકગ્રાઉન્ડમાં તેમાં ફરી લપેટાય છે (તેમની સામગ્રી ફરી એન્ક્રિપ્ટ થતી નથી); તે પૂરું ન થાય ત્યાં સુધી જૂની કી કામ કરે છે. પહેલાં તમારો ફોન તેનો લૉક ખોલવા કહે છે.';

  @override
  String get rotateKeysDone =>
      'કી બદલાઈ. ફાઇલો બૅકગ્રાઉન્ડમાં ફરી લપેટાઈ રહી છે.';

  @override
  String get rotateKeysRotating => 'બદલી રહ્યા છીએ…';

  @override
  String get rotateKeysRotate => 'કી બદલો';

  @override
  String scanTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ફોટો લો',
      'id': 'ID કાર્ડ સ્કેન કરો',
      'signature': 'સહી સ્કેન કરો',
      'thumbprint': 'અંગૂઠાની છાપ સ્કેન કરો',
      'document': 'દસ્તાવેજ સ્કેન કરો',
      'other': 'સ્કેન કરો',
    });
    return '$_temp0';
  }

  @override
  String get scanFindPage => 'કૅમેરા પેજ તરફ રાખો';

  @override
  String scanHoldSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'કાર્ડ મળી ગયું. સ્થિર રાખો અને શટર દબાવો.',
      'other': 'પેજ મળી ગયું. સ્થિર રાખો અને શટર દબાવો.',
    });
    return '$_temp0';
  }

  @override
  String scanHintFor(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ચહેરાને ફ્રેમની અંદર લો, પછી શટર દબાવો.',
      'id': 'કાર્ડને ફ્રેમની અંદર લો.',
      'signature': 'સહીને પહોળી ફ્રેમની અંદર લો.',
      'thumbprint': 'અંગૂઠાની છાપને પહોળી ફ્રેમની અંદર લો.',
      'document': 'કૅમેરા પેજ તરફ રાખો',
      'other': 'તૈયાર હો ત્યારે શટર દબાવો.',
    });
    return '$_temp0';
  }

  @override
  String get scanElse => 'બીજું કંઈક છે? ઉપરથી પસંદ કરો.';

  @override
  String get scanFrontFirst => 'પહેલાં આગળની બાજુ, પછી પાછળની.';

  @override
  String get scanBackTitle => 'હવે પાછળની બાજુ';

  @override
  String get scanBackHint => 'કાર્ડ ઊલટાવીને ફ્રેમની અંદર લો.';

  @override
  String get scanFrontOnly => 'ફક્ત આગળ';

  @override
  String get scanSeveral => 'ઘણાં પેજ';

  @override
  String scanNextPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count પેજ થઈ ગયાં. હવે પછીનું પેજ બતાવો.',
      one: '1 પેજ થઈ ગયું. હવે પછીનું પેજ બતાવો.',
    );
    return '$_temp0';
  }

  @override
  String get scanShutter => 'ફોટો લો';

  @override
  String get scanTorch => 'ફ્લૅશ';

  @override
  String get scanFailed => 'ફોટો લઈ શકાયો નહીં. ફરી પ્રયાસ કરો.';

  @override
  String get scanNoPermissionTitle => 'dokki ને કૅમેરાની જરૂર છે';

  @override
  String get scanNoPermissionBody =>
      'અહીં સ્કેન કરવા કૅમેરાની પરવાનગી આપો. ફોટા સીધા તમારા વૉલ્ટમાં જાય છે, ફોનની ગૅલરીમાં ક્યારેય નહીં. તમે ગૅલરીમાંથી પણ છબી પસંદ કરી શકો છો.';

  @override
  String get scanNoCameraTitle => 'કૅમેરા ઉપલબ્ધ નથી';

  @override
  String get scanNoCameraBody =>
      'આ ફોનનો કૅમેરા ખૂલી શક્યો નહીં. તેના બદલે ગૅલરીમાંથી છબી પસંદ કરો.';

  @override
  String editorNewTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'નવો ફોટો',
      'id': 'નવું ID કાર્ડ',
      'signature': 'નવી સહી',
      'thumbprint': 'નવી અંગૂઠાની છાપ',
      'document': 'નવો દસ્તાવેજ',
      'other': 'નવી આઇટમ',
    });
    return '$_temp0';
  }

  @override
  String editorPreparing(int done, int total) {
    return '$total માંથી $done તૈયાર થઈ રહ્યું છે…';
  }

  @override
  String get editorAddingPage => 'પેજ ઉમેરી રહ્યા છીએ…';

  @override
  String get editorTracing => 'પેજની કિનારીઓ શોધી રહ્યા છીએ…';

  @override
  String get editorHintNew => 'સેવ દબાવો નહીં ત્યાં સુધી કંઈ સેવ થતું નથી.';

  @override
  String get editorAddFront => 'આગળની બાજુ ઉમેરો';

  @override
  String get editorAddBack => 'પાછળની બાજુ ઉમેરો';

  @override
  String get editorAddBefore => 'પહેલાં એક પેજ ઉમેરો';

  @override
  String get editorAddAfter => 'પછી એક પેજ ઉમેરો';

  @override
  String get editorRemovePage => 'દૂર કરો';

  @override
  String get editorSaved => 'સેવ થયું. પાછલાં વર્ઝન ઇતિહાસમાં રાખ્યાં છે.';

  @override
  String get editorSavedNew => 'તમારા વૉલ્ટમાં સેવ થયું.';

  @override
  String editorSavedPartly(int count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'સેવ થયું, $count છબીઓ સિવાય ($reason).',
      one: 'સેવ થયું, એક છબી સિવાય ($reason).',
    );
    return '$_temp0';
  }

  @override
  String get editorDiscardNewTitle => 'સેવ કર્યા વિના બહાર નીકળવું છે?';

  @override
  String get editorDiscardNewBody =>
      'હજુ સુધી કંઈ સેવ થયું નથી. ફોટા ડિલીટ થઈ જશે.';

  @override
  String get peopleTitle => 'લોકો';

  @override
  String peopleItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count આઇટમ',
      one: '1 આઇટમ',
      zero: 'હજુ કંઈ નથી',
    );
    return '$_temp0';
  }

  @override
  String get peopleAdd => 'વ્યક્તિ ઉમેરો';

  @override
  String get personNewTitle => 'નવી વ્યક્તિ';

  @override
  String get personEditTitle => 'વ્યક્તિ એડિટ કરો';

  @override
  String get personPhotoHint => 'ફોટોથી તમે તેમને એક નજરમાં ઓળખી શકશો';

  @override
  String get personName => 'નામ';

  @override
  String get personRelation => 'સંબંધ (વૈકલ્પિક)';

  @override
  String personRelationName(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {
      'self': 'હું',
      'spouse': 'પતિ/પત્ની',
      'mother': 'માતા',
      'father': 'પિતા',
      'son': 'દીકરો',
      'daughter': 'દીકરી',
      'brother': 'ભાઈ',
      'sister': 'બહેન',
      'other': 'અન્ય',
    });
    return '$_temp0';
  }

  @override
  String get personBirthDateAdd => 'જન્મતારીખ ઉમેરો';

  @override
  String get personBirthDate => 'જન્મતારીખ';

  @override
  String get personCreate => 'વ્યક્તિ ઉમેરો';

  @override
  String get personRemovePhoto => 'ફોટો દૂર કરો';

  @override
  String folderBorn(String date) {
    return 'જન્મ $date';
  }

  @override
  String get folderEdit => 'વ્યક્તિ એડિટ કરો';

  @override
  String get folderDelete => 'વ્યક્તિ ડિલીટ કરો';

  @override
  String folderDeleted(String name) {
    return '$name ને દૂર કર્યા. તેમની આઇટમ તમારા વૉલ્ટમાં જ છે.';
  }

  @override
  String folderEmptyTitle(String name) {
    return '$name માટે હજુ કંઈ નથી';
  }

  @override
  String get folderEmptyMessage =>
      'તેમનાં ID કાર્ડ, દસ્તાવેજો અને ફોટા અહીં ઉમેરો. આ ફોલ્ડરમાંથી ઉમેરેલું બધું આમાં જ રહે છે.';

  @override
  String get folderGoneTitle => 'આ વ્યક્તિને દૂર કરવામાં આવી';

  @override
  String get folderGoneMessage =>
      'તેમનું ફોલ્ડર ડિલીટ થયું, કદાચ બીજા ડિવાઇસ પર. તેમની આઇટમ તમારા વૉલ્ટમાં જ છે.';

  @override
  String get moveTitle => 'ફોલ્ડરમાં ખસેડો';

  @override
  String get moveBody => 'આ કોના ફોલ્ડરમાં રહે તે પસંદ કરો.';

  @override
  String moveDone(String name) {
    return '$name ના ફોલ્ડરમાં ખસેડ્યું.';
  }

  @override
  String get moveTakenOut => 'ફોલ્ડરમાંથી બહાર કાઢ્યું.';

  @override
  String get moveOut => 'ફોલ્ડરમાંથી બહાર કાઢો';

  @override
  String get detailMoveToFolder => 'ફોલ્ડરમાં ખસેડો';

  @override
  String get restorePinTitle => 'તમારો વૉલ્ટ પિન દાખલ કરો';

  @override
  String get restorePinBody =>
      'આ વૉલ્ટ બનાવતી વખતે તમે પસંદ કરેલો છ અંકનો પિન.';

  @override
  String get restoreWrongPin =>
      'આનાથી આ વૉલ્ટ ખૂલ્યું નહીં. પિન તપાસીને ફરી પ્રયાસ કરો.';

  @override
  String get pinUseWords => 'તેના બદલે મારી પાસે રિકવરી શબ્દો છે';

  @override
  String get pinUsePin => 'તેના બદલે મારો વૉલ્ટ પિન વાપરો';

  @override
  String get pinDelete => 'ભૂંસો';

  @override
  String get scanAutoCapture => 'ઑટો કૅપ્ચર';

  @override
  String get scanCapturingSoon => 'હલાવશો નહીં, ફોટો લેવાઈ રહ્યો છે…';

  @override
  String scanKeepSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'કાર્ડ મળી ગયું. ફોન સ્થિર રાખો.',
      'other': 'પાનું મળી ગયું. ફોન સ્થિર રાખો.',
    });
    return '$_temp0';
  }

  @override
  String homeGreeting(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'સુપ્રભાત',
      'afternoon': 'નમસ્તે',
      'evening': 'શુભ સાંજ',
      'other': 'નમસ્તે',
    });
    return '$_temp0';
  }

  @override
  String homeStatusPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count લોકો',
      one: '1 વ્યક્તિ',
    );
    return '$_temp0';
  }

  @override
  String get homeBackupOff => 'બૅકઅપ બંધ';

  @override
  String homeBackedUp(String when) {
    return '$when બૅકઅપ થયું';
  }

  @override
  String get searchItems => 'આઇટમ';

  @override
  String get failureSafeNothingChanged => 'તમારા વૉલ્ટમાં કંઈ બદલાયું નથી.';

  @override
  String get failureSafeOriginal => 'તમારી મૂળ ફાઇલ જેમ હતી તેમ જ છે.';

  @override
  String get failureSafeOnPhone => 'આ ફોન પર બધું હજુ પણ સુરક્ષિત છે.';

  @override
  String get failureSafeEncrypted =>
      'તમારા દસ્તાવેજો હજુ પણ એન્ક્રિપ્ટેડ અને સુરક્ષિત છે.';

  @override
  String get commonUndo => 'પૂર્વવત્ કરો';

  @override
  String get commonBackToVault => 'તમારા વૉલ્ટ પર પાછા જાઓ';

  @override
  String get undoPageRemoved => 'પાનું દૂર કર્યું';

  @override
  String undoEntryDeleted(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ફોટો ડિલીટ કર્યો',
      'id': 'ID કાર્ડ ડિલીટ કર્યું',
      'signature': 'સહી ડિલીટ કરી',
      'thumbprint': 'અંગૂઠાની છાપ ડિલીટ કરી',
      'document': 'દસ્તાવેજ ડિલીટ કર્યો',
      'other': 'આઇટમ ડિલીટ કરી',
    });
    return '$_temp0';
  }

  @override
  String get exportShareInstead => 'તેના બદલે શેર કરો';

  @override
  String get savedNextAddPerson => 'કોઈ વ્યક્તિમાં ઉમેરો';

  @override
  String get savedNextKit => 'ફૉર્મ કિટમાં મૂકો';

  @override
  String get editorNoEdges =>
      'પાનાની કિનારીઓ મળી નહીં. ખૂણા ગોઠવવા ક્રૉપ પર ટૅપ કરો.';

  @override
  String backupRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ફેરફારોનું બૅકઅપ થઈ રહ્યું છે…',
      one: '1 ફેરફારનું બૅકઅપ થઈ રહ્યું છે…',
      zero: 'બૅકઅપ થઈ રહ્યું છે…',
    );
    return '$_temp0';
  }

  @override
  String get backupNeedsSignIn => 'બૅકઅપ અટક્યું છે: Googleમાં ફરી સાઇન ઇન કરો';

  @override
  String backupOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ઑફલાઇન. ઑનલાઇન થતાં જ $count ફેરફારોનું બૅકઅપ થશે.',
      one: 'ઑફલાઇન. ઑનલાઇન થતાં જ 1 ફેરફારનું બૅકઅપ થશે.',
      zero: 'ઑફલાઇન. ઑનલાઇન થતાં જ બૅકઅપ ફરી શરૂ થશે.',
    );
    return '$_temp0';
  }

  @override
  String get backupDriveFull =>
      'બૅકઅપ અટક્યું છે: તમારી Google Drive ભરાઈ ગઈ છે';

  @override
  String get backupKeysChanged => 'બૅકઅપ અટક્યું છે: આ ફોનની કી અપડેટ કરો';

  @override
  String get backupFailed =>
      'છેલ્લું બૅકઅપ પૂરું થયું નહીં. તે ફરી પ્રયાસ કરશે.';

  @override
  String backupWaitingFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ફેરફારોનું બૅકઅપ બાકી છે',
      one: '1 ફેરફારનું બૅકઅપ બાકી છે',
    );
    return '$_temp0';
  }

  @override
  String backupWaiting(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ફેરફાર બાકી · છેલ્લું બૅકઅપ $when',
      one: '1 ફેરફાર બાકી · છેલ્લું બૅકઅપ $when',
    );
    return '$_temp0';
  }

  @override
  String get backupNotYet => 'હજુ બૅકઅપ થયું નથી';

  @override
  String get backupJustNow => 'હમણાં જ બૅકઅપ થયું';

  @override
  String get exportSavesToDownloads =>
      'કોઈ એક પર ટૅપ કરો, ફાઇલ સીધી ડાઉનલોડ્સમાં સેવ થશે.';

  @override
  String formSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'photoPassport': 'પાસપોર્ટ સાઇઝ, મોટા ભાગનાં ફૉર્મ',
      'photoBank': 'બૅન્ક પરીક્ષાઓ',
      'photoPan': 'પૅન કાર્ડ',
      'photoVisa': 'વિઝા, 2 × 2 ઇંચ',
      'photoPostcard': 'પોસ્ટકાર્ડ, 4 × 6 ઇંચ',
      'signBox': 'મોટા ભાગનાં ફૉર્મ',
      'signBank': 'બૅન્ક પરીક્ષાઓ',
      'signWide': 'SSC',
      'signPan': 'પૅન કાર્ડ',
      'thumbBox': 'મોટા ભાગનાં ફૉર્મ',
      'thumbBank': 'બૅન્ક પરીક્ષાઓ',
      'declaration': 'હાથે લખેલું ઘોષણાપત્ર',
      'custom': 'મારી પોતાની સાઇઝ',
      'other': 'ફૉર્મની સાઇઝ',
    });
    return '$_temp0';
  }

  @override
  String get exportQuickOriginal => 'મૂળ માપ';

  @override
  String get exportQuickOriginalHint => 'પૂર્ણ ક્વૉલિટીમાં JPG';

  @override
  String get exportQuickPdf => 'A4 PDF';

  @override
  String get exportQuickPrintHint => 'મૂળ માપમાં પ્રિન્ટ માટે તૈયાર';

  @override
  String get exportQuickIdPdfHint =>
      'આગળ અને પાછળ એક જ પાના પર, ફોટોકૉપી જેવું';

  @override
  String exportQuickDocPdfHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'બધાં $count પાનાં એક જ ફાઇલમાં',
      one: 'એક A4 પાનું',
    );
    return '$_temp0';
  }

  @override
  String get exportMoreOptions => 'વધુ વિકલ્પો';

  @override
  String get exportFewerOptions => 'ઓછા વિકલ્પો';

  @override
  String get exportSavedTitle => 'ડાઉનલોડ્સમાં સેવ થયું';

  @override
  String get exportSavingToDownloads => 'ડાઉનલોડ્સમાં સેવ થઈ રહ્યું છે…';

  @override
  String get exportSaveFailed => 'ડાઉનલોડ્સમાં સેવ ન થઈ શક્યું';

  @override
  String get exportSaveAgain => 'ફરી સેવ કરો';

  @override
  String get exportInDownloadsUnencrypted =>
      'ડાઉનલોડ્સમાંની કૉપી એન્ક્રિપ્ટ થયેલી નથી';

  @override
  String get warnPaddedToMinimumSize =>
      'પિક્સેલ માપ બરાબર માગ્યા મુજબ છે. ફૉર્મના ન્યૂનતમ માપ સુધી પહોંચવા થોડા ખાલી બાઇટ ઉમેર્યા છે.';

  @override
  String get tabHome => 'હોમ';

  @override
  String get tabPeople => 'લોકો';

  @override
  String get tabFiles => 'ફાઇલો';

  @override
  String get searchHome => 'કાગળો અને લોકો શોધો';

  @override
  String get searchFiles => 'ફાઇલો શોધો';

  @override
  String get searchPeople => 'લોકો શોધો';

  @override
  String get searchSettings => 'સેટિંગ્સ શોધો';

  @override
  String settingsWords(String setting) {
    String _temp0 = intl.Intl.selectLogic(setting, {
      'profile': 'પ્રોફાઇલ, હું, મારું નામ, મારો ફોટો, ખાતું',
      'kit': 'ફૉર્મ કિટ, ફોટો, સહી, અંગૂઠો, માર્કશીટ, ડાઉનલોડ',
      'backup': 'બૅકઅપ, પાછું લાવવું, ગૂગલ ડ્રાઇવ, ખાતું, સાઇન ઇન, નવો ફોન',
      'phones': 'બીજા ફોન, જૂનો ફોન, ખોવાયેલો ફોન, ડિવાઇસ, દૂર કરો',
      'language': 'ભાષા, અનુવાદ',
      'sounds': 'અવાજ, ધ્વનિ, મ્યૂટ, બંધ',
      'share': 'શેર, મિત્રો, મોકલો, પ્લે સ્ટોર, લિંક',
      'lock': 'લૉક, અનલૉક, પાસવર્ડ, પિન, ફિંગરપ્રિન્ટ, ચહેરો',
      'keys': 'એન્ક્રિપ્શન, કી, સુરક્ષા',
      'storage': 'સ્ટોરેજ, જગ્યા, સાઇઝ, મેમરી, ખાલી',
      'other': 'વિશે, ગોપનીયતા, વર્ઝન, ડિવાઇસ, મદદ',
    });
    return '$_temp0';
  }

  @override
  String get settingsProfileAdd => 'તમારું નામ અને ફોટો ઉમેરો';

  @override
  String get filesSortByName => 'નામ મુજબ ગોઠવો';

  @override
  String get filesSortNewest => 'નવા પહેલાં';

  @override
  String addKindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'ફોટો',
      'id': 'ID કાર્ડ',
      'document': 'દસ્તાવેજ',
      'other': 'આઇટમ',
    });
    return '$_temp0';
  }

  @override
  String get settingsLockRuleTitle => 'ફોન લૉક થાય ત્યારે લૉક થાય છે';

  @override
  String get settingsLockRuleBody =>
      'ઍપ બદલવાથી કે dokki બંધ કરવાથી તે ખુલ્લું રહે છે. વહેલું લૉક કરવા હોમ પર હમણાં લૉક કરો પર ટૅપ કરો.';

  @override
  String get onboardingHeadline => 'દરેક ફૉર્મ તૈયાર,\nબસ એક ટૅપમાં';

  @override
  String get onboardingPitch =>
      'તમારો ફોટો, સહી, અંગૂઠાની છાપ, ID કાર્ડ અને માર્કશીટ, દરેક ફૉર્મ માગે એ જ સાઇઝમાં.';

  @override
  String get onboardingWelcomeBack => 'ફરી સ્વાગત છે';

  @override
  String get onboardingSigningIn => 'સાઇન ઇન થઈ રહ્યું છે…';

  @override
  String get onboardingPreparing => 'dokki તૈયાર થઈ રહ્યું છે…';

  @override
  String get onboardingRestoring => 'તમારી ફાઇલો પાછી આવી રહી છે…';

  @override
  String get onboardingOldBackupNote =>
      'આ બૅકઅપ જૂના dokkiથી બન્યો હતો. ત્યારે તમે પસંદ કરેલો પિન તેને ખોલે છે.';

  @override
  String get onboardingOtherAccount => 'બીજું Google એકાઉન્ટ પસંદ કરો';

  @override
  String get setupTitle => 'તમારો ફોટો અને કાગળો';

  @override
  String get setupBody =>
      'ફૉર્મમાં જે માગે છે તે ઉમેરો. આગલી વખતે એક ટૅપમાં મળશે. કંઈ પણ છોડીને પછી ઉમેરી શકો છો.';

  @override
  String get setupSkip => 'હમણાં છોડો';

  @override
  String get unlockNoBackup =>
      'તે એકાઉન્ટમાં dokkiનો કોઈ બૅકઅપ નથી. જે Google એકાઉન્ટમાં તમારો બૅકઅપ છે તે પસંદ કરો.';

  @override
  String get settingsApp => 'ઍપ';

  @override
  String get settingsSounds => 'અવાજ';

  @override
  String get settingsSoundsBody =>
      'ટૂંકા અને હળવા. ફોન સાઇલન્ટ હોય ત્યારે તે પણ શાંત રહે છે.';

  @override
  String get settingsShareApp => 'dokki શેર કરો';

  @override
  String get settingsShareAppBody => 'કોઈ મિત્રને ઍપની લિંક મોકલો';

  @override
  String get syncRestoreNote =>
      'નવા ફોન પર બધું પાછું મેળવવા આ જ Google એકાઉન્ટથી સાઇન ઇન કરો. બીજું કંઈ જોઈતું નથી, તેથી આ એકાઉન્ટને સુરક્ષિત રાખો.';

  @override
  String get backupPhonesTitle => 'આ બૅકઅપના બીજા ફોન';

  @override
  String backupPhonesNote(int days) {
    return 'તમે ડિલીટ કરેલી ફાઇલો $days દિવસ પછી Google Driveમાંથી પણ ડિલીટ થાય છે, પણ અહીં દેખાતા દરેક ફોન પરથી તે ડિલીટ થઈ જાય પછી જ. જે ફોન તમે હવે વાપરતા નથી તેને દૂર કરો.';
  }

  @override
  String backupPhoneLast(String when) {
    return 'છેલ્લો ફેરફાર: $when';
  }

  @override
  String get backupPhoneRemoveTitle => 'આ ફોન દૂર કરવો છે?';

  @override
  String get backupPhoneRemoveBody =>
      'તમે હવે વાપરતા ન હો તે જ ફોન દૂર કરો. પછી તમે ડિલીટ કરેલી ફાઇલો તેની રાહ જોયા વિના Google Driveમાંથી ડિલીટ થશે. તે ફોન પરનું કંઈ ડિલીટ નહીં થાય, અને તે ફરી બૅકઅપ લે તો આ યાદીમાં પાછો આવશે.';

  @override
  String get backupPhoneRemoved => 'ફોન દૂર કર્યો';

  @override
  String homeHello(String name) {
    return 'નમસ્તે, $name';
  }

  @override
  String get homeQuestion => 'આજે કયું ફૉર્મ ભરો છો?';

  @override
  String get homeMe => 'મારું પેજ';

  @override
  String get homeAddFamily => 'પરિવારના કાગળો પણ અહીં જ રાખો';

  @override
  String get homeRecent => 'તાજેતરનું';

  @override
  String get toolsTitle => 'ટૂલ';

  @override
  String toolName(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'એક PDF',
      'sign': 'સ્વ-પ્રમાણિત',
      'hide': 'વિગત છુપાવો',
      'named': 'ફોટા પર નામ',
      'other': 'ટૂલ',
    });
    return '$_temp0';
  }

  @override
  String toolBody(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'ઘણા કાગળ એક ફાઇલમાં',
      'sign': 'નકલ પર તમારી સહી',
      'hide': 'નકલ પર નંબર ઢાંકો',
      'named': 'તારીખ સાથે, ફોર્મ માગે તેમ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get copyOpen => 'નકલ પર સહી કે નિશાન કરો';

  @override
  String get copyOpenBody => 'સ્વ-પ્રમાણિત, “Only for KYC”, અથવા નંબર છુપાવેલો';

  @override
  String get copyOpenPhoto => 'તેના પર નામ, તારીખ કે સહી';

  @override
  String get copyOpenPhotoBody => 'કેટલીક પરીક્ષાઓ આ ફોટા પર માગે છે';

  @override
  String get copyPickPapers => 'કયા કાગળ?';

  @override
  String get copyPickPaper => 'કયો કાગળ?';

  @override
  String get copyPickPhoto => 'કયો ફોટો?';

  @override
  String get copyPickOrder => 'જે ક્રમમાં જોઈએ, તે ક્રમમાં ટૅપ કરો.';

  @override
  String copyContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'આગળ વધો ($count)',
      zero: 'આગળ વધો',
    );
    return '$_temp0';
  }

  @override
  String get copyKept => 'આ ફક્ત નકલ છે: અસલ જેમ છે તેમ જ રહેશે';

  @override
  String get copyFileName => 'ફાઇલનું નામ';

  @override
  String get copySeveral => 'ઘણા કાગળ';

  @override
  String copyTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'sign': 'સહી',
      'purpose': 'ફક્ત આ માટે…',
      'hide': 'છુપાવો',
      'add': 'કાગળ ઉમેરો',
      'named': 'નામ, તારીખ',
      'under': 'સહી',
      'other': 'ટૂલ',
    });
    return '$_temp0';
  }

  @override
  String copyPurpose(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {
      'kyc': 'KYC',
      'bank': 'બેંક ખાતું',
      'sim': 'સિમ કાર્ડ',
      'exam': 'પરીક્ષા ફોર્મ',
      'job': 'નોકરીની અરજી',
      'loan': 'લોન',
      'other': 'અન્ય',
    });
    return '$_temp0';
  }

  @override
  String get copyPurposeOwn => 'પોતાના શબ્દો…';

  @override
  String get copyPurposeTitle => 'આ નકલ શા માટે છે?';

  @override
  String get copyPurposeField => 'આખી નકલ પર લખાશે';

  @override
  String get copyWhichSignature => 'નકલ પર કઈ મૂકવી છે?';

  @override
  String get copyOtherSignature => 'બીજી સહી';

  @override
  String get copyEditWords => 'શબ્દો બદલો';

  @override
  String get copyStampWords => 'સહીની નીચે';

  @override
  String get copyNameField => 'પૂરું નામ';

  @override
  String get copyNameTitle => 'નામ, કાગળ પર છે તેમ';

  @override
  String get copyNameAdd => 'નામ ઉમેરો';

  @override
  String get copyNameChange => 'નામ બદલો';

  @override
  String get copyDateChange => 'તારીખ બદલો';

  @override
  String get copyStampHere => 'આ પાના પર સહી';

  @override
  String get copyStamp => 'પાના પરની સહી';

  @override
  String get copyStampHint => 'ખેંચીને ખસેડો';

  @override
  String get copyStampUp => 'ઉપર ખસેડો';

  @override
  String get copyStampDown => 'નીચે ખસેડો';

  @override
  String get copyStampOff => 'આ પાના પરથી દૂર કરો';

  @override
  String get copyHideTitle => 'વિગત છુપાવો';

  @override
  String get copyHideHint =>
      'જે કોઈએ જોવાની જરૂર નથી તેના પર આંગળી ફેરવો: નકલમાં તે હશે જ નહીં. બે આંગળીથી ઝૂમ કરો.';

  @override
  String get copyHideDigits => 'પહેલા 8 અંક છુપાવો';

  @override
  String get copyHideTap =>
      'ચિહ્નિત લીટી પર ટૅપ કરીને તેને ઢાંકો, અથવા કોઈ પણ વસ્તુ પર આંગળી ફેરવો: નકલમાં તે હશે જ નહીં.';

  @override
  String get copyHideRemove => 'આ પટ્ટી દૂર કરો';

  @override
  String get copyHideDiscard => 'તમે જે છુપાવ્યું છે તે સચવાશે નહીં.';

  @override
  String get copyLeaveTitle => 'નકલ લીધા વિના જવું છે?';

  @override
  String get closeUpOpen => 'નજીકથી જુઓ';

  @override
  String get closeUpHint => 'બે આંગળી કે ડબલ ટૅપથી ઝૂમ કરો';

  @override
  String get intakeTitle => 'dokkiમાં આ રૂપે ઉમેરો';

  @override
  String intakeWhichPages(int most) {
    String _temp0 = intl.Intl.pluralLogic(
      most,
      locale: localeName,
      other: 'કયાં પેજ?',
      one: 'કયું પેજ?',
    );
    return '$_temp0';
  }

  @override
  String intakeSome(int count, int total) {
    return '$totalમાંથી $count';
  }

  @override
  String get intakeNone => 'એકેય નહીં';

  @override
  String intakeAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count પેજ ઉમેરો',
      one: '1 પેજ ઉમેરો',
    );
    return '$_temp0';
  }

  @override
  String get intakeLocked => 'આ PDF લૉક છે';

  @override
  String get intakePassword => 'પાસવર્ડ';

  @override
  String get intakePasswordHint =>
      'ઇ-આધાર: નામના પહેલા ચાર અક્ષર (અંગ્રેજી કૅપિટલમાં) અને જન્મનું વર્ષ, જેમ કે RAVI1990.\nઇ-પાન: જન્મતારીખ, જેમ કે 05081990.';

  @override
  String get intakeWrongPassword => 'આ પાસવર્ડથી ખૂલતું નથી.';

  @override
  String get intakeOpen => 'ખોલો';

  @override
  String get intakeRefused => 'આ ફાઇલ ઉમેરી શકાતી નથી';

  @override
  String intakeProblem(String problem) {
    String _temp0 = intl.Intl.selectLogic(problem, {
      'otherLock':
          'આ PDF પાસવર્ડથી નહીં, જે ઍપ કે સર્ટિફિકેટ માટે બની છે તેનાથી જ ખૂલે છે.',
      'unsupported': 'dokki ફોટા અને PDF લે છે. આ બેમાંથી કંઈ નથી.',
      'unreadable': 'તે ખરાબ થઈ છે, અથવા આ ફોન માટે બહુ ભારે છે.',
      'tooLarge': 'તે 200 MBથી મોટી છે.',
      'gone':
          'બીજી ઍપે ફાઇલ આપી નહીં. પહેલાં તેને ફોનમાં સેવ કરો, પછી ત્યાંથી ઉમેરો.',
      'other': 'તે વાંચી શકાઈ નહીં. ફરી પ્રયાસ કરો.',
    });
    return '$_temp0';
  }

  @override
  String get intakeNext => 'નવી ફાઇલ આના પછી આવશે.';

  @override
  String get homeAllFiles => 'બધી ફાઇલો';

  @override
  String get homeBackupTitle => 'બૅકઅપ';

  @override
  String get homeBackupTurnOn =>
      'બંધ છે. તમારા Google Driveમાં નકલ રાખવા ટૅપ કરો.';

  @override
  String get kitTitle => 'ફૉર્મ કિટ';

  @override
  String get kitSeeAll => 'બધું જુઓ';

  @override
  String get kitSetUp => 'સેટ કરો';

  @override
  String kitOf(String name) {
    return '$nameની ફૉર્મ કિટ';
  }

  @override
  String get kitBody =>
      'તમે અહીં જે મૂકો તે જ ફૉર્મમાં જાય છે. દરેક અલગ ફાઇલ તરીકે ડાઉનલોડ થાય છે.';

  @override
  String kitSlotName(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'પાસપોર્ટ ફોટો',
      'signature': 'સહી',
      'thumb': 'અંગૂઠાની છાપ',
      'id': 'ID કાર્ડ',
      'marks10': 'ધોરણ 10ની માર્કશીટ',
      'marks12': 'ધોરણ 12ની માર્કશીટ',
      'certificate': 'પ્રમાણપત્ર',
      'other': 'આઇટમ',
    });
    return '$_temp0';
  }

  @override
  String kitSlotShort(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'ફોટો',
      'signature': 'સહી',
      'thumb': 'અંગૂઠો',
      'id': 'ID',
      'marks10': 'ધોરણ 10',
      'marks12': 'ધોરણ 12',
      'certificate': 'પ્રમાણપત્ર',
      'other': 'આઇટમ',
    });
    return '$_temp0';
  }

  @override
  String kitSlotTip(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'સાદી, આછી દીવાલ સામે, સરખા પ્રકાશમાં ઊભા રહો.',
      'signature': 'સાદા સફેદ કાગળ પર ઘાટી પેનથી સહી કરો.',
      'thumb': 'ડાબા અંગૂઠે શાહી લગાવી સફેદ કાગળ પર દબાવો.',
      'id': 'આધાર, પૅન અથવા ચૂંટણી કાર્ડ, આગળ અને પાછળ.',
      'marks10': 'સપાટ મૂકો. ધાર dokki શોધી લે છે.',
      'marks12': 'સપાટ મૂકો. ધાર dokki શોધી લે છે.',
      'certificate': 'ડિગ્રી, જાતિ, આવક અથવા રહેઠાણનું પ્રમાણપત્ર.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String kitBarReady(String name) {
    return '$name: તૈયાર';
  }

  @override
  String kitBarMissing(String name) {
    return '$name: હજુ ઉમેર્યું નથી';
  }

  @override
  String kitProgress(int ready, int total, String next) {
    return '$total માંથી $ready તૈયાર. હવે: $next';
  }

  @override
  String kitReady(int ready, int total) {
    return '$total માંથી $ready તૈયાર';
  }

  @override
  String get kitComplete => 'ફૉર્મ માટે જોઈતું બધું તૈયાર છે';

  @override
  String get kitPrevious => 'પાછલું';

  @override
  String get kitNext => 'આગલું';

  @override
  String get kitScan => 'હમણાં સ્કેન કરો';

  @override
  String get kitChoose => 'પસંદ કરો';

  @override
  String get kitChooseBody => 'તમારા ફૉર્મમાં કયું જાય?';

  @override
  String get kitChooseFiles => 'dokkiમાં પહેલેથી છે';

  @override
  String get kitChooseAll => 'બધી ફાઇલો બતાવો';

  @override
  String kitPut(String name) {
    return 'ફૉર્મ કિટમાં મૂક્યું: $name';
  }

  @override
  String get kitChange => 'બીજું પસંદ કરો';

  @override
  String get kitTakeOut => 'કિટમાંથી કાઢો';

  @override
  String get kitTakenOut => 'કિટમાંથી કાઢ્યું. તે તમારી ફાઇલોમાં હજુ છે.';

  @override
  String get kitUse => 'મારી ફૉર્મ કિટમાં મૂકો';

  @override
  String kitUseFor(String name) {
    return '$nameની ફૉર્મ કિટમાં મૂકો';
  }

  @override
  String get kitUsed => 'મારી ફૉર્મ કિટમાં છે';

  @override
  String kitUsedFor(String name) {
    return '$nameની ફૉર્મ કિટમાં છે';
  }

  @override
  String kitInsteadOf(String name) {
    return '“$name”ની જગ્યાએ';
  }

  @override
  String get kitWhichPlace => 'ફૉર્મ માટે આ શું છે?';

  @override
  String kitScanNext(String name) {
    return '$name ઉમેરો';
  }

  @override
  String get kitDownload => 'ડાઉનલોડ';

  @override
  String get kitDownloaded => 'ડાઉનલોડ થયું';

  @override
  String kitDownloadEach(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ફાઇલો ડાઉનલોડ કરો',
      one: '1 ફાઇલ ડાઉનલોડ કરો',
    );
    return '$_temp0';
  }

  @override
  String kitDownloadingOf(int at, int total) {
    return '$total માંથી $at ડાઉનલોડ થાય છે';
  }

  @override
  String get kitLimit => 'ફાઇલ સાઇઝ';

  @override
  String get kitSizeTitle => 'સાઇઝ';

  @override
  String kitSizeBody(String name) {
    return '$name: તમારું ફૉર્મ માગે તે પસંદ કરો. dokki તે યાદ રાખે છે.';
  }

  @override
  String get kitSizeChange => 'સાઇઝ બદલો';

  @override
  String get kitSizeOwn => 'મારી પોતાની સાઇઝ';

  @override
  String get kitSizeOwnHint => 'કોઈ પણ પહોળાઈ, ઊંચાઈ અને ફાઇલ સાઇઝ';

  @override
  String get kitSizeUse => 'આ સાઇઝ વાપરો';

  @override
  String get kitSizeCheck => 'આ આંકડો તપાસો';

  @override
  String get kitSizeImages => 'JPG, દરેક પેજની એક';

  @override
  String get kitSizeImagesShort => 'JPG';

  @override
  String shareCaption(String url) {
    return 'dokkiથી શેર કર્યું: દરેક ફૉર્મ માટે ફોટો, સહી અને દસ્તાવેજો તૈયાર. ઍપ અહીંથી મેળવો: $url';
  }

  @override
  String shareAppText(String url) {
    return 'મારો ફોટો, સહી, અંગૂઠાની છાપ અને માર્કશીટ dokkiમાં છે, દરેક ફૉર્મ માગે તે સાઇઝમાં તૈયાર. તમે પણ અહીંથી મેળવો: $url';
  }

  @override
  String get nameTitle => 'આ શું છે?';

  @override
  String get nameBody => 'તે આ જ નામથી સેવ, ડાઉનલોડ અને શેર થશે.';

  @override
  String get nameRead => 'કાગળ પરથી વાંચ્યું';

  @override
  String get nameField => 'નામ';

  @override
  String nameIdea(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passportPhoto': 'પાસપોર્ટ ફોટો',
      'signature': 'સહી',
      'leftThumb': 'ડાબો અંગૂઠો',
      'rightThumb': 'જમણો અંગૂઠો',
      'guardianSignature': 'વાલીની સહી',
      'aadhaar': 'આધાર',
      'pan': 'પૅન કાર્ડ',
      'voterId': 'ચૂંટણી કાર્ડ',
      'drivingLicence': 'ડ્રાઇવિંગ લાઇસન્સ',
      'passport': 'પાસપોર્ટ',
      'studentId': 'વિદ્યાર્થી ID',
      'rationCard': 'રેશન કાર્ડ',
      'marks10': 'ધોરણ 10ની માર્કશીટ',
      'marks12': 'ધોરણ 12ની માર્કશીટ',
      'degree': 'ડિગ્રી',
      'casteCertificate': 'જાતિનું પ્રમાણપત્ર',
      'incomeCertificate': 'આવકનું પ્રમાણપત્ર',
      'domicile': 'રહેઠાણનું પ્રમાણપત્ર',
      'birthCertificate': 'જન્મનું પ્રમાણપત્ર',
      'experience': 'અનુભવનું પ્રમાણપત્ર',
      'bankPassbook': 'બૅન્ક પાસબુક',
      'admitCard': 'ઍડમિટ કાર્ડ',
      'declaration': 'ઘોષણાપત્ર',
      'resume': 'રેઝ્યૂમે',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get scanFrame => 'ફ્રેમ';

  @override
  String shotFrameName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'ફોટો',
      'signature': 'સહી',
      'thumbprint': 'અંગૂઠો',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get filesPanelTitle => 'મારી ફાઇલો';

  @override
  String get filesGrid => 'ગ્રિડ';

  @override
  String get filesList => 'યાદી';

  @override
  String get peopleBody => 'દરેકના કાગળો, પોતપોતાની જગ્યાએ.';

  @override
  String get peopleAddHint => 'પરિવાર, મિત્રો, કોઈ પણ';

  @override
  String get commonMore => 'વધુ';

  @override
  String get statPicture => 'છબી';

  @override
  String get statSides => 'બાજુ';

  @override
  String get statKind => 'પ્રકાર';

  @override
  String get statAdded => 'ઉમેર્યું';

  @override
  String paperDetail(String kind, String label) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'aadhaar': 'આધાર નંબર',
      'virtualId': 'વર્ચ્યુઅલ આઈડી',
      'pan': 'પૅન',
      'voterId': 'ચૂંટણી કાર્ડ નંબર',
      'drivingLicence': 'લાઇસન્સ નંબર',
      'passport': 'પાસપોર્ટ નંબર',
      'ifsc': 'IFSC',
      'birthDate': 'જન્મતારીખ',
      'issueDate': 'જારી કર્યાની તારીખ',
      'expiryDate': 'મુદત પૂરી થવાની તારીખ',
      'address': 'સરનામું',
      'name': 'નામ',
      'fatherName': 'પિતાનું નામ',
      'motherName': 'માતાનું નામ',
      'other': '$label',
    });
    return '$_temp0';
  }

  @override
  String get paperAll => 'આખું લખાણ';

  @override
  String get paperCopied => 'કૉપિ થયું';

  @override
  String get paperCopy => 'લખાણ કૉપિ કરો';

  @override
  String get paperCopyAll => 'આખું લખાણ કૉપિ કરો';

  @override
  String get paperTapLine => 'કૉપિ કરવા લીટી પર ટૅપ કરો';

  @override
  String get paperReading => 'કાગળ વંચાઈ રહ્યો છે…';

  @override
  String get paperNone => 'છાપેલા અંગ્રેજી અક્ષર કે આંકડા મળ્યા નહીં';

  @override
  String get detailForForms => 'ફૉર્મ માટે તૈયાર';

  @override
  String get detailNotes => 'મારી નોંધ';

  @override
  String get detailAddNote => 'નોંધ ઉમેરો';

  @override
  String get detailNotesHint =>
      'રોલ નંબર, મુદત પૂરી થવાની તારીખ, કયા ફૉર્મમાં વાપર્યું: અહીં લખી રાખો.';

  @override
  String kitUpTo(String size) {
    return '$size સુધી';
  }

  @override
  String folderAddFor(String name) {
    return '$name માટે ઉમેરો';
  }

  @override
  String get failureOfflineDetail =>
      'તમારું ઇન્ટરનેટ કનેક્શન તપાસો, પછી ફરી પ્રયાસ કરો.';
}
