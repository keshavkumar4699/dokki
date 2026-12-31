// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get appTitle => 'dokki';

  @override
  String get bootFailureKeystoreTitle => 'ఈ ఫోన్ వాల్ట్‌ను సురక్షితంగా ఉంచలేదు';

  @override
  String get bootFailureKeystoreBody =>
      'dokki తన మాస్టర్ కీని ఫోన్ సురక్షిత హార్డ్‌వేర్‌లో (Android Keystore) ఉంచుతుంది, ఈ పరికరం స్పందించలేదు. మీ పత్రాలను బలహీనమైన రక్షణలో ఉంచే బదులు dokki ప్రారంభం కాదు. ఫోన్‌ను రీస్టార్ట్ చేస్తే కొన్నిసార్లు సహాయపడుతుంది; లేకపోతే, ఈ పరికరానికి మద్దతు లేదు.';

  @override
  String get bootFailureDevVaultTitle => 'ఈ వాల్ట్ టెస్ట్ బిల్డ్‌తో తయారైంది';

  @override
  String get bootFailureDevVaultBody =>
      'ఈ ఫోన్‌లోని వాల్ట్ dokki డెవలప్‌మెంట్ వెర్షన్‌తో తయారైంది, అది సురక్షిత హార్డ్‌వేర్‌ను ఉపయోగించదు. విడుదలైన యాప్ దాన్ని తెరవదు. కొత్తగా ప్రారంభించడానికి Android సెట్టింగ్‌లలో dokki స్టోరేజ్‌ను క్లియర్ చేయండి, లేదా మీ Google Drive బ్యాకప్ నుండి రీస్టోర్ చేయండి.';

  @override
  String get bootFailureUnexpectedTitle => 'dokki ప్రారంభం కాలేదు';

  @override
  String get bootFailureUnexpectedBody =>
      'యాప్ తెరిచేటప్పుడు ఏదో తప్పు జరిగింది. మీ వాల్ట్‌లో ఏమీ మారలేదు. dokki మూసివేసి మళ్లీ తెరవండి.';

  @override
  String get languageTitle => 'భాష';

  @override
  String get languageFollowPhone => 'ఫోన్ భాష';

  @override
  String languageFollowPhoneCurrent(String language) {
    return 'ఫోన్ భాష ($language)';
  }

  @override
  String get languageMachineTranslated =>
      'ఇంగ్లీష్ కాకుండా ఇతర అనువాదాలు యంత్ర సహాయంతో చేసినవి. ఏదైనా వింతగా అనిపిస్తే, ఇంగ్లీష్ పదాలనే సరైనవిగా భావించండి.';

  @override
  String get commonBack => 'వెనుకకు';

  @override
  String get commonContinue => 'కొనసాగించండి';

  @override
  String get commonCopy => 'కాపీ చేయండి';

  @override
  String get onboardingLookingForBackup =>
      'Google Drive లో బ్యాకప్ కోసం వెతుకుతోంది…';

  @override
  String get onboardingRestoreMyVault => 'నా ఫైళ్లను తిరిగి తీసుకురండి';

  @override
  String get onboardingContinueWithGoogle => 'Google తో కొనసాగించండి';

  @override
  String get onboardingGoogleNote =>
      'అన్నీ ఎన్‌క్రిప్ట్ అయి మీ సొంత Google Drive లో బ్యాకప్ అవుతాయి. అదే ఖాతా ఏ ఫోన్‌లోనైనా అన్నీ తిరిగి తెస్తుంది, కాబట్టి ఆ ఖాతాను సురక్షితంగా ఉంచుకోండి.';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return 'మీ ఫైళ్ల బ్యాకప్ $account లో ఉంది, $date నుండి.';
  }

  @override
  String get restoreWordsLabel => 'ఆరు పదాలు, క్రమంలో';

  @override
  String get restoreWordsAlwaysEnglish =>
      'యాప్ భాష ఏదైనా, ఈ పదాలు ఇంగ్లీష్‌లో ఉంటాయి.';

  @override
  String get restoreWordsNext =>
      'తర్వాత, ఫోన్ వేలిముద్ర, ముఖం లేదా స్క్రీన్ లాక్‌తో ఇది మీరేనని నిర్ధారించండి.';

  @override
  String get restoreNoVault =>
      'ఈ Google ఖాతా Drive లో dokki వాల్ట్ ఏదీ దొరకలేదు.';

  @override
  String get restoringTitle => 'Drive నుండి రీస్టోర్ అవుతోంది…';

  @override
  String get restoringSubtitle =>
      'సైన్ ఇన్ అవుతోంది, సీల్ చేసిన కీరింగ్ తెస్తోంది, మీ కీని తెరుస్తోంది.';

  @override
  String get failureInvalidAssetTitle => 'అది పని చేయలేదు';

  @override
  String get failureInvalidAssetDetail =>
      'అంశాన్ని అభ్యర్థించిన విధంగా సేవ్ చేయలేకపోయాము.';

  @override
  String get failureCorruptFileTitle => 'ఫైల్ చదవలేము';

  @override
  String get failureCorruptFileDetail => 'ఈ చిత్రం డేటా పాడైంది, తెరవలేము.';

  @override
  String get failureUnsupportedFormatTitle => 'మద్దతు లేని చిత్రం';

  @override
  String get failureUnsupportedFormatDetail =>
      'JPEG, PNG లేదా WebP చిత్రాన్ని ఎంచుకోండి.';

  @override
  String get failureMissingVersionTitle => 'వెర్షన్ దొరకలేదు';

  @override
  String get failureMissingVersionDetail => 'ఆ వెర్షన్ ఇక ఈ వాల్ట్‌లో లేదు.';

  @override
  String get failureBlobNotDownloadedTitle => 'ఇంకా డౌన్‌లోడ్ అవుతోంది';

  @override
  String get failureBlobNotDownloadedDetail =>
      'ఇది మరో పరికరంలో జోడించబడింది, దాని ఫైల్ ఇంకా ఇక్కడికి చేరలేదు. సింక్ చేసి, మళ్లీ ప్రయత్నించండి.';

  @override
  String get failureVersionNotRematerializableTitle =>
      'ఈ వెర్షన్‌ను మళ్లీ నిర్మించలేము';

  @override
  String get failureVersionNotRematerializableDetail =>
      'దాని ఎడిట్‌లలో మళ్లీ చేయలేని ఒక దశ ఉంది, కాబట్టి అసలు డేటా పోయింది. ఇతర వెర్షన్లపై ప్రభావం లేదు.';

  @override
  String get failureEntryInvariantViolatedTitle => 'ఇక్కడ అనుమతి లేదు';

  @override
  String get failureEntryInvariantViolatedDetail =>
      'ఈ మార్పు వల్ల అంశం చెల్లని స్థితికి వెళ్లేది.';

  @override
  String get failureEncryptionFailedTitle => 'ఎన్‌క్రిప్ట్ చేయలేకపోయాము';

  @override
  String get failureEncryptionFailedDetail =>
      'ఏదీ సేవ్ కాలేదు. మళ్లీ ప్రయత్నించండి.';

  @override
  String get failureIntegrityFailedTitle => 'సమగ్రత తనిఖీ విఫలమైంది';

  @override
  String get failureIntegrityFailedDetail =>
      'ఈ ఫైల్ dokki బయట మార్చబడింది, చూపించబడదు.';

  @override
  String get failureDecryptionFailedTitle => 'డీక్రిప్ట్ చేయలేకపోయాము';

  @override
  String get failureDecryptionFailedDetail => 'వాల్ట్ కీ ఈ ఫైల్‌ను తెరవలేదు.';

  @override
  String get failureVaultLockedTitle => 'వాల్ట్ లాక్ అయింది';

  @override
  String get failureVaultLockedDetail => 'కొనసాగడానికి అన్‌లాక్ చేయండి.';

  @override
  String get failureKeystoreInvalidatedTitle => 'పరికరం కీ రీసెట్ అయింది';

  @override
  String get failureKeystoreInvalidatedDetail =>
      'మీ వాల్ట్‌ను మళ్లీ తెరవడానికి Google తో కొనసాగించండి.';

  @override
  String get failureBiometricChangedTitle => 'బయోమెట్రిక్ మారింది';

  @override
  String get failureBiometricChangedDetail =>
      'ఈ ఫోన్ భద్రతా సెట్టింగ్‌లు మారాయి, దాంతో dokki కీ తొలగిపోయింది. మళ్లీ సెట్ చేయడానికి Google తో కొనసాగించండి.';

  @override
  String get failureNoDeviceLockTitle => 'ముందు స్క్రీన్ లాక్ పెట్టండి';

  @override
  String get failureNoDeviceLockDetail =>
      'కీలను రక్షించడానికి dokki కి పరికరం PIN, ప్యాటర్న్ లేదా పాస్‌వర్డ్ అవసరం.';

  @override
  String get failureHardwareFailureTitle =>
      'సురక్షిత హార్డ్‌వేర్ అందుబాటులో లేదు';

  @override
  String get failureHardwareFailureDetail =>
      'ఈ పరికరం ఇప్పుడు వాల్ట్‌ను అన్‌లాక్ చేయలేదు.';

  @override
  String get failureKeyRotationFailedTitle => 'కీ మార్పు పూర్తి కాలేదు';

  @override
  String get failureKeyRotationFailedDetail =>
      'మీ డేటా ఇప్పటికీ పాత కీతో చదవవచ్చు.';

  @override
  String get failureKeyEpochUnknownTitle => 'మరో పరికరంలో కీలు మార్చబడ్డాయి';

  @override
  String get failureKeyEpochUnknownDetail =>
      'మరో ఫోన్‌లోని పాత dokki కీలను మార్చింది. కొనసాగడానికి సెట్టింగ్‌లలో ఆ వాల్ట్ పిన్‌ను నమోదు చేయండి.';

  @override
  String get failureInsufficientStorageTitle => 'తగినంత స్థలం లేదు';

  @override
  String get failureInsufficientStorageDetail =>
      'ఈ పరికరంలో స్థలం ఖాళీ చేసి, మళ్లీ ప్రయత్నించండి.';

  @override
  String get failureStorageIoTitle => 'స్టోరేజ్ లోపం';

  @override
  String get failureStorageIoDetail =>
      'ఫైల్‌ను రాయలేకపోయాము లేదా చదవలేకపోయాము.';

  @override
  String get failureDatabaseTitle => 'డేటాబేస్ లోపం';

  @override
  String get failureDatabaseDetail => 'మార్పు నమోదు కాలేదు.';

  @override
  String get failureMigrationFailedTitle => 'అప్‌గ్రేడ్ విఫలమైంది';

  @override
  String get failureMigrationFailedDetail =>
      'వాల్ట్ డేటాబేస్ అప్‌గ్రేడ్ కాలేదు. ఏదీ పోలేదు.';

  @override
  String get failureInvalidExportDimensionsTitle =>
      'ఎక్స్‌పోర్ట్ పరిమాణం చెల్లదు';

  @override
  String get failureInvalidExportDimensionsDetail =>
      'వెడల్పు, ఎత్తు, మార్జిన్‌లను తనిఖీ చేయండి.';

  @override
  String get failureSizeUnattainableTitle => 'ఆ ఫైల్ పరిమాణాన్ని చేరలేము';

  @override
  String get failureSizeUnattainableDetail =>
      'అత్యల్ప నాణ్యతలో కూడా ఫలితం పరిమితి కంటే పెద్దది. చిన్నదిగా చేయడానికి అనుమతించండి లేదా పరిమితిని పెంచండి.';

  @override
  String get failurePdfGenerationFailedTitle => 'PDF విఫలమైంది';

  @override
  String get failurePdfGenerationFailedDetail =>
      'ఒక పేజీని రెండర్ చేయలేకపోయాము.';

  @override
  String get failureImageProcessingFailedTitle => 'ఎడిట్ విఫలమైంది';

  @override
  String get failureImageProcessingFailedDetail =>
      'చిత్రంపై మార్పును వర్తింపజేయలేకపోయాము. ఏదీ మారలేదు.';

  @override
  String get failureNobodyInPictureTitle => 'ఈ ఫోటోలో ఎవరూ కనిపించలేదు';

  @override
  String get failureNobodyInPictureDetail =>
      'నేపథ్యం కోసం వ్యక్తి ముఖం, భుజాలు కనిపించే ఫోటో కావాలి.';

  @override
  String get failureSyncAuthRequiredTitle => 'మళ్లీ సైన్ ఇన్ చేయండి';

  @override
  String get failureSyncAuthRequiredDetail =>
      'Google Drive యాక్సెస్ గడువు ముగిసింది.';

  @override
  String get failureSwitchFilesTitle =>
      'కొన్ని ఫైళ్లు Drive‌లో మాత్రమే ఉన్నాయి';

  @override
  String get failureSwitchFilesDetail =>
      'ఇప్పుడే బ్యాకప్ చేయండి నొక్కి అవి ఈ ఫోన్‌కి డౌన్‌లోడ్ అయ్యేలా చేయండి, తర్వాత ఖాతా మార్చండి.';

  @override
  String get failureSwitchOtherVaultTitle => 'ఆ ఖాతాలో మరో వాల్ట్ ఉంది';

  @override
  String get failureSwitchOtherVaultDetail =>
      'అది ఇప్పటికే వేరే dokki వాల్ట్‌ను బ్యాకప్ చేస్తోంది. రెండూ కలవకుండా మరో ఖాతాను ఎంచుకోండి.';

  @override
  String get failureSyncTransportTitle => 'నెట్‌వర్క్ సమస్య';

  @override
  String get failureSyncTransportDetail =>
      'మీరు మళ్లీ ఆన్‌లైన్‌కి వచ్చాక సింక్ మళ్లీ మొదలవుతుంది.';

  @override
  String get failureCloudRateLimitedTitle => 'నెమ్మదిస్తోంది';

  @override
  String get failureCloudRateLimitedDetail =>
      'Google Drive ఆగమని చెప్పింది. సింక్ తనంతట తానే మళ్లీ ప్రయత్నిస్తుంది.';

  @override
  String get failureCloudQuotaExceededTitle => 'Drive నిండిపోయింది';

  @override
  String get failureCloudQuotaExceededDetail =>
      'Google Drive లో స్థలం ఖాళీ అయ్యే వరకు అప్‌లోడ్‌లు ఆగిపోయాయి.';

  @override
  String get failureRemoteObjectMissingTitle => 'Drive లో లేదు';

  @override
  String get failureRemoteObjectMissingDetail =>
      'సింక్ చేసిన ఒక ఫైల్ Drive నుండి తొలగించబడింది. అది మళ్లీ అప్‌లోడ్ అవుతుంది.';

  @override
  String get failureRemoteObjectTamperedTitle => 'Drive ఫైల్ తిరస్కరించబడింది';

  @override
  String get failureRemoteObjectTamperedDetail =>
      'సింక్ చేసిన ఒక ఫైల్ సమగ్రత తనిఖీలో విఫలమై వేరుచేయబడింది.';

  @override
  String get failureVersionConflictTitle => 'రెండు పరికరాల్లో ఎడిట్ చేయబడింది';

  @override
  String get failureVersionConflictDetail =>
      'రెండు వెర్షన్లూ ఉంచబడ్డాయి. ఏది చూపించాలో ఎంచుకోండి.';

  @override
  String get failureSyncRequiresUpgradeTitle => 'dokki అప్‌డేట్ చేయండి';

  @override
  String get failureSyncRequiresUpgradeDetail =>
      'ఈ వెర్షన్ ఇంకా చదవలేని డేటాను మరో పరికరం రాసింది.';

  @override
  String get failureCancelledTitle => 'రద్దు చేయబడింది';

  @override
  String get failureCancelledDetail => 'ఏదీ మారలేదు.';

  @override
  String get failureInterruptedTitle => 'మధ్యలో ఆగింది';

  @override
  String get failureInterruptedDetail => 'ఇది దానంతట అదే మళ్లీ మొదలవుతుంది.';

  @override
  String get failureUnknownTitle => 'ఏదో తప్పు జరిగింది';

  @override
  String get failureUnknownDetail => 'దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get failureWrongPassphraseTitle => 'తప్పు పిన్';

  @override
  String get failureActionChooseAnother => 'మరొకటి ఎంచుకోండి';

  @override
  String get failureActionRetry => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get failureActionUnlock => 'అన్‌లాక్ చేయండి';

  @override
  String get failureActionRecover => 'రికవర్ చేయండి';

  @override
  String get failureActionOpenSettings => 'సెట్టింగ్‌లు తెరవండి';

  @override
  String get failureActionFreeUpSpace => 'స్థలం ఖాళీ చేయండి';

  @override
  String get failureActionSignIn => 'సైన్ ఇన్ చేయండి';

  @override
  String get failureActionReview => 'చూడండి';

  @override
  String entryTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ఫోటో',
      'id': 'ఐడీ',
      'signature': 'సంతకం',
      'thumbprint': 'వేలిముద్ర',
      'document': 'పత్రం',
      'other': 'అంశం',
    });
    return '$_temp0';
  }

  @override
  String entryTypePlural(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ఫోటోలు',
      'id': 'ఐడీలు',
      'signature': 'సంతకాలు',
      'thumbprint': 'వేలిముద్రలు',
      'document': 'పత్రాలు',
      'other': 'అంశాలు',
    });
    return '$_temp0';
  }

  @override
  String entryTypeHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'పాస్‌పోర్ట్ ఫోటో, హెడ్‌షాట్, ఏదైనా ఒకే చిత్రం.',
      'id': 'కార్డు ముందు, వెనుక భాగాలు, కలిపి ఎడిట్ చేయబడతాయి.',
      'signature': 'తెలుపుపై మీ సంతకం, ఫారమ్‌లపై పెట్టడానికి సిద్ధం.',
      'thumbprint':
          'బొటనవేలికి సిరా రాసి తెల్లని కాగితంపై నొక్కండి, తర్వాత మంచి వెలుతురులో సరిగ్గా పై నుండి ఫోటో తీయండి. ఎడిట్ → ఫిల్టర్ → షార్పెన్ దాన్ని స్పష్టంగా చేస్తుంది.',
      'document':
          'అనేక పేజీలు: పేజీలు జోడించండి, క్రమం మార్చండి, తర్వాత ఒక PDF గా ఎక్స్‌పోర్ట్ చేయండి.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String entryUntitled(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'పేరులేని ఫోటో',
      'id': 'పేరులేని ఐడీ',
      'signature': 'పేరులేని సంతకం',
      'thumbprint': 'పేరులేని వేలిముద్ర',
      'document': 'పేరులేని పత్రం',
      'other': 'పేరులేనిది',
    });
    return '$_temp0';
  }

  @override
  String entryPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count పేజీలు',
      one: '1 పేజీ',
    );
    return '$_temp0';
  }

  @override
  String entrySideCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count వైపులు',
      one: '1 వైపు',
    );
    return '$_temp0';
  }

  @override
  String get homeLockNow => 'ఇప్పుడే లాక్ చేయండి';

  @override
  String get homeSettings => 'సెట్టింగ్‌లు';

  @override
  String get homeEmptyTitle => 'మీ వాల్ట్ ఖాళీగా ఉంది';

  @override
  String get homeEmptyMessage =>
      'ఫోటో, ఐడీ లేదా పత్రాన్ని జోడించడానికి + నొక్కండి. వచ్చిన వెంటనే ప్రతిదీ ఎన్‌క్రిప్ట్ అవుతుంది.';

  @override
  String homeEmptyFiltered(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ఇంకా ఫోటోలు లేవు',
      'id': 'ఇంకా ఐడీలు లేవు',
      'signature': 'ఇంకా సంతకాలు లేవు',
      'thumbprint': 'ఇంకా వేలిముద్రలు లేవు',
      'document': 'ఇంకా పత్రాలు లేవు',
      'other': 'ఇంకా ఏమీ లేదు',
    });
    return '$_temp0';
  }

  @override
  String get homeAdd => 'జోడించండి';

  @override
  String get homeNoMatches => 'ఏదీ సరిపోలలేదు';

  @override
  String get homeNoMatchesMessage => 'వేరేది వెతికి చూడండి.';

  @override
  String get homeFilterAll => 'అన్నీ';

  @override
  String get commonClear => 'క్లియర్ చేయండి';

  @override
  String get commonRetry => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get sourceCamera => 'కెమెరా';

  @override
  String get sourceGallery => 'గ్యాలరీ';

  @override
  String get sourcePdf => 'PDF';

  @override
  String get unlockTitle => 'dokki లాక్ అయింది';

  @override
  String get unlockButton => 'అన్‌లాక్ చేయండి';

  @override
  String get unlockPromptTitle => 'dokki అన్‌లాక్ చేయండి';

  @override
  String get unlockPromptSubtitle =>
      'మీ వేలిముద్ర, ముఖం లేదా స్క్రీన్ లాక్ ఉపయోగించండి';

  @override
  String get unlockKeyInvalidated =>
      'ఈ ఫోన్ స్క్రీన్ లాక్ మారింది, అందుకే Android dokki కీని తొలగించింది. మీ బ్యాకప్ ఉన్న Google ఖాతాతో కొనసాగించండి, అన్నీ మళ్లీ తెరుచుకుంటాయి.';

  @override
  String get unlockReasonUser =>
      'వేలిముద్ర, ముఖం లేదా స్క్రీన్ లాక్‌తో అన్‌లాక్ చేసే వరకు మీ పత్రాలు సీల్ అయి ఉంటాయి.';

  @override
  String get unlockReasonPlatform => 'ఫోన్ లాక్ అయినప్పుడు లాక్ అయింది.';

  @override
  String get openingVault => 'మీ వాల్ట్ తెరుచుకుంటోంది…';

  @override
  String get openingTryAgain => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get openingLock => 'లాక్ చేయండి';

  @override
  String get timeJustNow => 'ఇప్పుడే';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count నిమి. క్రితం',
      one: '1 నిమి. క్రితం',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count గంటల క్రితం',
      one: '1 గంట క్రితం',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'నిన్న';

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count రోజుల క్రితం',
      one: '1 రోజు క్రితం',
    );
    return '$_temp0';
  }

  @override
  String get commonCancel => 'రద్దు చేయండి';

  @override
  String get commonDelete => 'తొలగించండి';

  @override
  String get commonShare => 'షేర్ చేయండి';

  @override
  String get commonSaveToDownloads => 'డౌన్‌లోడ్స్‌లో సేవ్ చేయండి';

  @override
  String get detailRemove => 'తీసివేయండి';

  @override
  String get detailDeletedTitle => 'ఈ అంశం తొలగించబడింది';

  @override
  String get detailDeletedMessage => 'ఇది ఇక వాల్ట్‌లో లేదు.';

  @override
  String get detailEditDetails => 'వివరాలు ఎడిట్ చేయండి';

  @override
  String get detailActionEdit => 'ఎడిట్';

  @override
  String get detailActionHistory => 'చరిత్ర';

  @override
  String get detailSectionDetails => 'వివరాలు';

  @override
  String get detailSectionPages => 'పేజీలు';

  @override
  String get detailSectionRecentExports => 'ఇటీవలి ఎక్స్‌పోర్ట్‌లు';

  @override
  String get slotFront => 'ముందు';

  @override
  String get slotBack => 'వెనుక';

  @override
  String slotPageOf(int page, int total) {
    return 'పేజీ $page / $total';
  }

  @override
  String exportStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'CANCELLED': 'రద్దు',
      'FAILED': 'విఫలం',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportAgain => 'మళ్లీ ఎక్స్‌పోర్ట్ చేయండి';

  @override
  String get exportKeptUntilToday => 'ఈరోజు వరకు ఉంచబడింది';

  @override
  String get exportKeptUntilTomorrow => 'రేపటి వరకు ఉంచబడింది';

  @override
  String exportKeptForDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఇంకా $count రోజులు ఉంచబడుతుంది',
    );
    return '$_temp0';
  }

  @override
  String exportPaperName(String paper) {
    String _temp0 = intl.Intl.selectLogic(paper, {
      'A5': 'A5',
      'LETTER': 'Letter',
      'LEGAL': 'Legal',
      'CUSTOM': 'అనుకూల పరిమాణం',
      'other': 'A4',
    });
    return '$_temp0';
  }

  @override
  String exportPurposePdf(String layout, String paper) {
    String _temp0 = intl.Intl.selectLogic(layout, {
      'sideBySide': '$paper PDF, పక్కపక్కనే',
      'vertical': '$paper PDF, పైకి-కిందికి',
      'grid': '$paper PDF, ప్రతి పేజీలో 4',
      'flow': '$paper PDF, కార్డు పరిమాణంలో',
      'tile': '$paper PDF, ప్రింట్ షీట్',
      'other': '$paper PDF',
    });
    return '$_temp0';
  }

  @override
  String get exportPurposeLossless => 'లాస్‌లెస్ PNG';

  @override
  String exportPurposeEmail(String size) {
    return 'ఈమెయిల్‌కు అనుకూలం (≈$size)';
  }

  @override
  String get presetFullQuality => 'పూర్తి నాణ్యత';

  @override
  String get warnTargetSizeMissed =>
      'కోరిన పరిమాణంలో 10% లోపు రాలేదు; ఇదే అత్యంత దగ్గరిది.';

  @override
  String get warnQualityFloorReached =>
      'ఇక్కడికి చేరడానికి కనిష్ట నాణ్యత వరకు కంప్రెస్ చేయబడింది.';

  @override
  String get warnUpscaledBeyondSource =>
      'అసలు కంటే పెద్దది — పెద్దదిగా చేయబడింది.';

  @override
  String get warnSourceEvicted =>
      'ఈ వెర్షన్ ముందుగా దాని ఎడిట్ చరిత్ర నుండి మళ్లీ నిర్మించబడింది.';

  @override
  String get warnAspectRatioAdjusted => 'సరిపోయేలా నిష్పత్తి మార్చబడింది.';

  @override
  String get warnSourceChanged =>
      'ఖచ్చితమైన వెర్షన్ లేదు; దాని బదులు ప్రస్తుతది ఉపయోగించబడింది.';

  @override
  String get warnSuboptimalDpi =>
      'ఆ పరిమాణానికి ప్రింట్ రిజల్యూషన్ కంటే తక్కువ.';

  @override
  String get warnDimensionsReducedForSize =>
      'మీరు సెట్ చేసిన పరిమాణంలో సరిపోయేలా చిన్నదిగా చేయబడింది — అదే ఆకారం, తక్కువ పిక్సెల్‌లు.';

  @override
  String get warnBelowMinimumSize =>
      'మీరు సెట్ చేసిన కనిష్ట పరిమాణాన్ని చేరలేకపోయాము; అసలు దీనికంటే పెద్దది కాలేదు.';

  @override
  String get commonSave => 'సేవ్ చేయండి';

  @override
  String get commonClose => 'మూసివేయండి';

  @override
  String get commonReset => 'రీసెట్';

  @override
  String get editTitle => 'ఎడిట్';

  @override
  String get editUndo => 'చర్య రద్దు';

  @override
  String get editPreviewUnavailable => 'ప్రివ్యూ అందుబాటులో లేదు';

  @override
  String get editHintIdle =>
      'ఎడిట్‌లు ముందు ఇక్కడ కనిపిస్తాయి. సేవ్ చేసే వరకు ఏదీ మారదు.';

  @override
  String editHintPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ఎడిట్‌లు పెండింగ్‌లో ఉన్నాయి. సేవ్ చేస్తే ఒక కొత్త వెర్షన్ వస్తుంది; ప్రస్తుతది చరిత్రలో ఉంటుంది.',
      one:
          '1 ఎడిట్ పెండింగ్‌లో ఉంది. సేవ్ చేస్తే ఒక కొత్త వెర్షన్ వస్తుంది; ప్రస్తుతది చరిత్రలో ఉంటుంది.',
    );
    return '$_temp0';
  }

  @override
  String get editToolStraighten => 'నేరుగా చేయి';

  @override
  String get editToolCrop => 'క్రాప్';

  @override
  String get editToolRotate => 'తిప్పు';

  @override
  String get editToolFilter => 'ఫిల్టర్';

  @override
  String get editToolBackdrop => 'నేపథ్యం';

  @override
  String adjustTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'brightness': 'ప్రకాశం',
      'contrast': 'కాంట్రాస్ట్',
      'exposure': 'ఎక్స్‌పోజర్',
      'highlights': 'హైలైట్స్',
      'shadows': 'నీడలు',
      'color': 'రంగు',
      'warmth': 'వెచ్చదనం',
      'sharpness': 'పదును',
      'other': 'సర్దుబాటు',
    });
    return '$_temp0';
  }

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'original': 'అసలు',
      'magicColor': 'మ్యాజిక్ కలర్',
      'magicCard': 'మ్యాజిక్ కలర్',
      'noShadow': 'నీడ లేకుండా',
      'lighten': 'ప్రకాశవంతం',
      'grayscale': 'గ్రేస్కేల్',
      'blackAndWhite': 'నలుపు-తెలుపు',
      'boldPrint': 'ముదురు ముద్రణ',
      'inkSaver': 'తక్కువ సిరా',
      'cleanInk': 'శుభ్రమైన సిరా',
      'blackInk': 'నల్ల సిరా',
      'blueInk': 'నీలి సిరా',
      'sharpen': 'షార్పెన్',
      'auto': 'ఆటో',
      'bright': 'ప్రకాశవంతం',
      'vivid': 'గాఢ రంగులు',
      'crisp': 'స్పష్టం',
      'warm': 'వెచ్చని',
      'cool': 'చల్లని',
      'monochrome': 'నలుపు-తెలుపు',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String editUseOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'మొత్తం $count పేజీలకూ వేయండి',
    );
    return '$_temp0';
  }

  @override
  String get editUseOnBothSides => 'రెండు వైపులా వేయండి';

  @override
  String editOnAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'మొత్తం $count పేజీల్లో ఉంది',
    );
    return '$_temp0';
  }

  @override
  String get editOnBothSides => 'రెండు వైపులా ఉంది';

  @override
  String get editBefore => 'ముందు';

  @override
  String get editBeforeHint =>
      'చిత్రం ముందు ఎలా ఉందో చూడటానికి నొక్కి పట్టుకోండి';

  @override
  String get editBackdropSubtitle =>
      'వ్యక్తిని గుర్తించి, వెనుక ఉన్న ప్రతిదీ తీసివేసి, ఆ చోట మీరు ఎంచుకున్న రంగును నింపుతుంది. ఇది ఫోన్‌లోనే నడుస్తుంది; ఫోటో ఎక్కడికీ అప్‌లోడ్ కాదు.';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'లేత నీలం',
      'white': 'తెలుపు',
      'offWhite': 'ఆఫ్-వైట్',
      'grey': 'బూడిద',
      'red': 'ఎరుపు',
      'own': 'మీ రంగు',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get backdropTouchUp => 'చెరిపివేయండి లేదా తిరిగి తెండి';

  @override
  String get backdropRemove => 'తీసివేయండి';

  @override
  String get backdropWorking => 'వ్యక్తిని గుర్తిస్తోంది…';

  @override
  String get brushErase => 'చెరిపివేయండి';

  @override
  String get brushRestore => 'తిరిగి తెండి';

  @override
  String get brushSize => 'బ్రష్ పరిమాణం';

  @override
  String get brushWhole => 'మొత్తం చిత్రాన్ని చూపించండి';

  @override
  String get brushEraseHint =>
      'తీసివేయాల్సిన చోట వేలితో రుద్దండి. రెండు వేళ్లతో జూమ్ చేయండి.';

  @override
  String get brushRestoreHint =>
      'మిస్ అయిన చోట వేలితో రుద్దండి: అది మసకగా కనిపిస్తుంది. రెండు వేళ్లతో జూమ్ చేయండి.';

  @override
  String get eraserAll => 'అన్నీ';

  @override
  String get eraserAllHint =>
      'తీసివేయాల్సిన చోట వేలితో రుద్దండి: అక్కడ శుభ్రమైన కాగితం వస్తుంది. రెండు వేళ్లతో జూమ్ చేయండి.';

  @override
  String get eraserStains => 'మరకలు మాత్రమే';

  @override
  String get eraserStainsHint =>
      'మరకపై వేలితో రుద్దండి: రాత అలాగే ఉంటుంది, మిగతాది శుభ్రమవుతుంది. రెండు వేళ్లతో జూమ్ చేయండి.';

  @override
  String get editChipRotated => 'తిప్పబడింది';

  @override
  String get editChipCropped => 'క్రాప్ చేయబడింది';

  @override
  String get editChipStraightened => 'నేరుగా చేయబడింది';

  @override
  String editChipBackdrop(String color) {
    return 'నేపథ్యం: $color';
  }

  @override
  String get editChipTouchedUp => 'కటౌట్ సరిచేయబడింది';

  @override
  String get editSaving => 'సేవ్ అవుతోంది…';

  @override
  String editSavingOf(int done, int total) {
    return '$total లో $done సేవ్ అవుతోంది…';
  }

  @override
  String get editDiscardTitle => 'ఎడిట్‌లను వదిలేయాలా?';

  @override
  String get editDiscardBody => 'ఇంకా ఏదీ సేవ్ కాలేదు.';

  @override
  String get editKeepEditing => 'ఎడిట్ కొనసాగించండి';

  @override
  String get editDiscard => 'వదిలేయండి';

  @override
  String get cropFree => 'ఉచితం';

  @override
  String get cropHint =>
      'మూలలను లాగండి, లేదా ఆకారాన్ని లాక్ చేయడానికి ఒక ఆకృతిని ఎంచుకోండి.';

  @override
  String get cropSquare => 'చతురస్రం';

  @override
  String get cropA4Page => 'A4 పేజీ';

  @override
  String printSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passport': 'పాస్‌పోర్ట్ 35 × 45',
      'stamp': 'స్టాంప్ 20 × 25',
      'visa': 'వీసా 2 × 2 in',
      'square': 'చతురస్రం 1:1',
      'postcard': 'పోస్ట్‌కార్డ్ 4 × 6 in',
      'formBox': 'ఫారమ్ బాక్స్ 35 × 15',
      'wide': 'వెడల్పు 50 × 20',
      'cheque': 'చెక్ 60 × 15',
      'impression': 'ముద్ర 30 × 30',
      'small': 'చిన్నది 20 × 20',
      'box': 'బాక్స్ 35 × 35',
      'card': 'కార్డు 85.6 × 54',
      'halfCard': 'సగం కార్డు 43 × 54',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get cornerTitle => 'మూలలను సర్దండి';

  @override
  String get cornerAuto => 'ఆటో';

  @override
  String get cornerNotConvex =>
      'మూలలు ఒకదానినొకటి దాటకూడదు: ఆకారాన్ని కుంభాకారంగా ఉంచండి.';

  @override
  String get cornerNothingFound =>
      'అంచులు ఆటోమేటిక్‌గా దొరకలేదు — మూలలను పత్రంపైకి లాగండి.';

  @override
  String get cornerDrag => 'మూలలను పత్రం అంచులపైకి లాగండి.';

  @override
  String get historyExplain =>
      'అసలు ఎప్పటికీ ఉంచబడుతుంది. ఇటీవలి ఎడిట్‌లు తమ పిక్సెల్‌లను ఉంచుకుంటాయి; పాతవి తమ విధానాన్ని ఉంచుకుని అవసరమైనప్పుడు మళ్లీ నిర్మించబడతాయి.';

  @override
  String get historyOriginal => 'అసలు';

  @override
  String get historyDownloading => 'Drive నుండి డౌన్‌లోడ్ అవుతోంది';

  @override
  String get historyRebuilds => 'అవసరమైనప్పుడు మళ్లీ నిర్మించబడుతుంది';

  @override
  String get historyUnavailable => 'అందుబాటులో లేదు';

  @override
  String get historyCurrent => 'ప్రస్తుతం';

  @override
  String opName(String op) {
    String _temp0 = intl.Intl.selectLogic(op, {
      'crop': 'క్రాప్',
      'perspective': 'నేరుగా',
      'rotate': 'తిప్పడం',
      'brightness': 'ప్రకాశం',
      'contrast': 'కాంట్రాస్ట్',
      'exposure': 'ఎక్స్‌పోజర్',
      'sharpen': 'షార్ప్',
      'denoise': 'నాయిస్ తగ్గింపు',
      'resize': 'పరిమాణం మార్పు',
      'filter': 'ఫిల్టర్',
      'background': 'నేపథ్యం',
      'adjust': 'సర్దుబాట్లు',
      'erase': 'చెరపడం',
      'other': 'ఎడిట్',
    });
    return '$_temp0';
  }

  @override
  String get detailsFieldTitle => 'శీర్షిక';

  @override
  String get detailsFieldNote => 'గమనిక';

  @override
  String get detailsFieldTags => 'ట్యాగ్‌లు';

  @override
  String get detailsTagsHelper => 'కామాలతో వేరు చేయండి';

  @override
  String get commonDone => 'పూర్తయింది';

  @override
  String get downloadsUnavailable => 'ఈ పరికరంలో డౌన్‌లోడ్స్ ఫోల్డర్ లేదు.';

  @override
  String downloadsSaved(String name) {
    return 'డౌన్‌లోడ్స్‌లో సేవ్ అయింది: $name';
  }

  @override
  String downloadsSavedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఫైళ్లు డౌన్‌లోడ్స్‌లో సేవ్ అయ్యాయి',
    );
    return '$_temp0';
  }

  @override
  String dimensionMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'source': 'అసలు పరిమాణం',
      'common': 'సాధారణ పరిమాణాలు',
      'pixels': 'పిక్సెల్‌లు',
      'cm': 'సెంటీమీటర్లు',
      'inch': 'అంగుళాలు',
      'ratio': 'నిష్పత్తి',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ratioPreset(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'square': 'చతురస్రం 1:1',
      'portrait34': 'పోర్ట్రెయిట్ 3:4',
      'landscape43': 'ల్యాండ్‌స్కేప్ 4:3',
      'portrait23': 'పోర్ట్రెయిట్ 2:3',
      'widescreen916': 'వైడ్‌స్క్రీన్ 9:16',
      'passport': 'పాస్‌పోర్ట్ ఫోటో',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get exportTitle => 'ఎక్స్‌పోర్ట్';

  @override
  String get exportImagesTitle => 'విడివిడి చిత్రాలు';

  @override
  String get exportImagesHintSides =>
      'ముందు, వెనుక రెండు JPG ఫైళ్లుగా, కంప్రెస్ చేసి, అసలు పరిమాణంలో.';

  @override
  String exportImagesHintPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count పేజీలు $count JPG ఫైళ్లుగా, కంప్రెస్ చేసి, అసలు పరిమాణంలో.',
    );
    return '$_temp0';
  }

  @override
  String exportImagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count చిత్రాలు',
      one: '1 చిత్రం',
    );
    return '$_temp0';
  }

  @override
  String exportImageOf(int index, int total) {
    return 'చిత్రం $index / $total';
  }

  @override
  String get exportKeepTitle => 'ఫైల్‌ను 7 రోజులు ఉంచండి';

  @override
  String get exportKeepSubtitle =>
      'మళ్లీ ఎక్స్‌పోర్ట్ చేయకుండా చరిత్ర నుండి మళ్లీ షేర్ చేయండి. ఇది వాల్ట్‌లో ఎన్‌క్రిప్ట్ చేయబడి ఉంటుంది.';

  @override
  String get exportPagesNone => 'కనీసం ఒక పేజీని ఎంచుకోండి.';

  @override
  String exportPagesOne(int total) {
    return '$total లో 1 పేజీ · JPG లేదా PDF';
  }

  @override
  String exportPagesSome(int count, int total) {
    return '$total లో $count పేజీలు · PDF';
  }

  @override
  String get exportPages => 'పేజీలు';

  @override
  String get exportAllPages => 'అన్ని పేజీలు';

  @override
  String get exportPaper => 'కాగితం';

  @override
  String get exportLayout => 'లేఅవుట్';

  @override
  String get exportPortrait => 'పోర్ట్రెయిట్';

  @override
  String get exportLandscape => 'ల్యాండ్‌స్కేప్';

  @override
  String get exportPerPage => 'ప్రతి పేజీకి';

  @override
  String get exportPerPageCard => 'కార్డు';

  @override
  String get exportPerPageSide => '2 పక్కపక్క';

  @override
  String get exportPerPageStack => '2 పైకిందా';

  @override
  String exportEachCopyPrints(String size) {
    return 'ప్రతి కాపీ $size లో ప్రింట్ అవుతుంది.';
  }

  @override
  String exportCopyPrintsAtShape(int width, int height, String name) {
    return 'ఈ చిత్రం ఆకారంలో ప్రతి కాపీ $width × $height mm లో ప్రింట్ అవుతుంది. ఖచ్చితంగా సరిపోవడానికి ఎడిట్‌లో $name కి క్రాప్ చేయండి.';
  }

  @override
  String get exportPrintSize => 'ప్రింట్ పరిమాణం';

  @override
  String get exportFitPage => 'పేజీకి సరిపోయేలా';

  @override
  String get exportCopies => 'కాపీలు';

  @override
  String get exportDimensions => 'కొలతలు';

  @override
  String get exportPickSize => 'ఒక పరిమాణాన్ని ఎంచుకోండి.';

  @override
  String exportSizeAtDpi(String size, int dpi, int width, int height) {
    return '$size, $dpi dpi వద్ద — $width × $height px.';
  }

  @override
  String get exportLongEdge => 'పొడవైన వైపు (px)';

  @override
  String get exportWidth => 'వెడల్పు';

  @override
  String get exportHeight => 'ఎత్తు';

  @override
  String get exportDpi => 'DPI';

  @override
  String get exportNeedWidthOrHeight =>
      'వెడల్పు లేదా ఎత్తు (లేదా రెండూ) నమోదు చేయండి.';

  @override
  String get exportSizeRange => 'పరిమాణ పరిధి';

  @override
  String get exportMinKb => 'కనిష్టం (KB)';

  @override
  String get exportNoFloor => 'కనిష్టం లేదు';

  @override
  String get exportMaxKb => 'గరిష్టం (KB)';

  @override
  String get exportNoCeiling => 'గరిష్టం లేదు';

  @override
  String get exportRangeInvalid => 'కనిష్టం గరిష్టం కంటే పెద్దదిగా ఉండకూడదు.';

  @override
  String get exportRangeBestEffort =>
      'సాధ్యమైనంత ప్రయత్నం: కంటెంట్ ఖచ్చితంగా ఆ పరిధిని చేరలేకపోతే కంప్రెషన్ కొంచెం బయట పడవచ్చు.';

  @override
  String get footerTitle => 'ఫోటో కింద ఫుటర్';

  @override
  String get footerSubtitle =>
      'ప్రతి కాపీ కింది పట్టీలో ముద్రించబడుతుంది, ఫారమ్ అడిగినట్టు.';

  @override
  String get footerName => 'పేరు';

  @override
  String get footerNameHint => 'తేదీ మాత్రమే కావాలంటే ఖాళీగా వదిలేయండి';

  @override
  String get footerAddDate => 'ఈరోజు తేదీ జోడించండి';

  @override
  String get footerBandNote =>
      'ఈ లైన్ చిత్రం కింద 6 mm పట్టీలో ఉంటుంది; చిత్రం మీరు ఎంచుకున్న ప్రింట్ పరిమాణంలోనే ఉంటుంది.';

  @override
  String get footerLatinOnly =>
      'ముద్రించే ఫుటర్ లాటిన్ అక్షరాలను మాత్రమే తీసుకుంటుంది. సరిగ్గా ముద్రించబడేలా పేరును ఇంగ్లీష్ అక్షరాల్లో (A–Z) టైప్ చేయండి.';

  @override
  String presetName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'full': 'పూర్తి నాణ్యత',
      'a4pdf': 'A4 PDF (ప్రింట్‌కు సిద్ధం)',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String presetHint(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'a4pdf':
          'ప్రతి స్కాన్‌కు ఒక A4 పేజీ; ఐడీ ముందు, వెనుక కార్డు పరిమాణంలో, ఫోటోకాపీ లాగా.',
      'other': 'ప్రింటింగ్, రికార్డుల కోసం ఉత్తమం.',
    });
    return '$_temp0';
  }

  @override
  String get exportExporting => 'ఎక్స్‌పోర్ట్ అవుతోంది';

  @override
  String get exportReadyTitle => 'షేర్ చేయడానికి సిద్ధం';

  @override
  String get exportLeavesUnencrypted =>
      'షేర్ చేసినప్పుడు ఎన్‌క్రిప్షన్ లేకుండా వాల్ట్ బయటకు వెళ్తుంది';

  @override
  String get exportKeptSevenDays => '7 రోజుల పాటు ఉంచబడింది';

  @override
  String get exportStageChecking => 'అభ్యర్థనను తనిఖీ చేస్తోంది…';

  @override
  String get exportStagePages => 'పేజీలు వెతుకుతోంది…';

  @override
  String get exportStagePreparing => 'డీక్రిప్ట్ చేసి సిద్ధం చేస్తోంది…';

  @override
  String get exportStageSizing => 'సరైన పరిమాణం వెతుకుతోంది…';

  @override
  String get exportStageEncoding => 'ఎన్‌కోడ్ చేస్తోంది…';

  @override
  String get exportStageSealing => 'ఫలితాన్ని సీల్ చేస్తోంది…';

  @override
  String get exportStageRecording => 'నమోదు చేస్తోంది…';

  @override
  String get settingsSecurity => 'భద్రత';

  @override
  String settingsModifiedDevice(String signals) {
    return 'ఈ పరికరంలో మార్పుల సంకేతాలు ఉన్నాయి ($signals). రాజీపడిన పరికరంలో తెరిచిన వాల్ట్‌ను రక్షించలేము.';
  }

  @override
  String get settingsDevKeysTitle => 'డెవలప్‌మెంట్ బిల్డ్: సాఫ్ట్‌వేర్ కీలు';

  @override
  String get settingsDevKeysBody =>
      'కీలు ఫోన్ సురక్షిత హార్డ్‌వేర్‌లో కాకుండా సాఫ్ట్‌వేర్‌లో ఉంటాయి. ఈ బిల్డ్ పరీక్ష కోసం, అసలు పత్రాల కోసం కాదు.';

  @override
  String get settingsHardwareKeysTitle => 'హార్డ్‌వేర్-రక్షిత కీలు';

  @override
  String get settingsHardwareKeysBody =>
      'ఈ ఫోన్‌లో మీ ఫైళ్ల కీ దాని సురక్షిత హార్డ్‌వేర్‌లో ఉంటుంది, మీ వేలిముద్ర, ముఖం లేదా స్క్రీన్ లాక్‌తో మాత్రమే తెరుచుకుంటుంది.';

  @override
  String get settingsRotateKeys => 'ఎన్‌క్రిప్షన్ కీలు మార్చండి';

  @override
  String get settingsRotateKeysIdle =>
      'కొత్త మాస్టర్ కీ; ప్రతి ఫైల్ దానిలో మళ్లీ చుట్టబడుతుంది';

  @override
  String settingsRotateKeysRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ఫైళ్లు కొత్త కీలో చుట్టబడుతున్నాయి: $count మిగిలి ఉన్నాయి. ఈ సమయంలో వాల్ట్‌ను ఉపయోగించవచ్చు.',
    );
    return '$_temp0';
  }

  @override
  String get settingsStorage => 'స్టోరేజ్';

  @override
  String get settingsAbout => 'గురించి';

  @override
  String settingsDevice(String id) {
    return 'పరికరం $id';
  }

  @override
  String get settingsPrivacyNote =>
      'dokki ఏ సర్వర్‌నూ నడపదు: మాకు ఏదీ చేరదు. మీరు షేర్ లేదా సేవ్ చేసినప్పుడే ఫైళ్లు ఈ ఫోన్ నుండి బయటకు వెళ్తాయి, లేదా ఎన్‌క్రిప్ట్ అయి మీ సొంత Google Drive కి.';

  @override
  String get storageMeasuring => 'కొలుస్తోంది…';

  @override
  String get storageVault => 'వాల్ట్ స్టోరేజ్';

  @override
  String storageBreakdown(
    String documents,
    String thumbnails,
    String exports,
    String sync,
  ) {
    return 'పత్రాలు $documents · థంబ్‌నెయిల్‌లు $thumbnails · ఎక్స్‌పోర్ట్‌లు $exports · సింక్ $sync';
  }

  @override
  String storageTotal(String total) {
    return 'మొత్తం $total';
  }

  @override
  String storageTotalFree(String total, String free) {
    return 'మొత్తం $total · $free ఖాళీ';
  }

  @override
  String get storageNearlyFull =>
      'స్టోరేజ్ దాదాపు నిండిపోయింది. ముందుగా థంబ్‌నెయిల్‌లు చిన్నవవుతాయి; స్థలం వచ్చే వరకు కొత్త ఇంపోర్ట్‌లు ఆగుతాయి.';

  @override
  String get syncConnect => 'Google Drive లో బ్యాకప్ చేయండి';

  @override
  String get syncConnectBody =>
      'అన్నింటి ఎన్‌క్రిప్ట్ చేసిన కాపీలు మీ సొంత Drive కి వెళ్తాయి. అదే Google ఖాతా ఏ ఫోన్‌లోనైనా అన్నీ తిరిగి తెస్తుంది.';

  @override
  String get syncConnected => 'Google Drive కనెక్ట్ అయింది';

  @override
  String get syncSwitchAccount => 'మార్చండి';

  @override
  String get syncSwitchTitle => 'మరో ఖాతాలో బ్యాకప్ చేయాలా?';

  @override
  String syncSwitchBody(String email) {
    return 'బ్యాకప్ చేయాల్సిన Google ఖాతాను ఎంచుకోండి. మొత్తం వాల్ట్ అక్కడ మొదటి నుండి అప్‌లోడ్ అవుతుంది; $emailలోని బ్యాకప్ అలాగే ఉంటుంది.';
  }

  @override
  String get syncSwitchBodyUnknown =>
      'బ్యాకప్ చేయాల్సిన Google ఖాతాను ఎంచుకోండి. మొత్తం వాల్ట్ అక్కడ మొదటి నుండి అప్‌లోడ్ అవుతుంది; పాత బ్యాకప్ అలాగే ఉంటుంది.';

  @override
  String get syncSwitchChoose => 'ఖాతాను ఎంచుకోండి';

  @override
  String syncSwitchedTo(String email) {
    return 'ఇప్పుడు $emailలో బ్యాకప్ అవుతోంది';
  }

  @override
  String syncConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'చూడాల్సిన $count వైరుధ్యాలు',
      one: 'చూడాల్సిన 1 వైరుధ్యం',
    );
    return '$_temp0';
  }

  @override
  String get syncKeysRotatedTitle => 'మరో పరికరంలో కీలు మార్చబడ్డాయి';

  @override
  String get syncKeysRotatedBody =>
      'మరో ఫోన్‌లోని పాత dokki వీటిని మార్చింది. ఆ వాల్ట్ పిన్‌ను నమోదు చేయండి; అప్పటివరకు బ్యాకప్ ఆగి ఉంటుంది.';

  @override
  String get syncNow => 'ఇప్పుడే బ్యాకప్ చేయండి';

  @override
  String get syncDisconnect => 'డిస్‌కనెక్ట్ చేయండి';

  @override
  String get syncDisconnectBody =>
      'Drive లో సీల్ చేసిన డేటా అలాగే ఉంటుంది; ఈ పరికరం సింక్ చేయడం ఆపేస్తుంది.';

  @override
  String get mergeKeysTitle => 'ఎన్‌క్రిప్షన్ కీలు అప్‌డేట్ చేయండి';

  @override
  String get mergeKeysBody =>
      'మరో ఫోన్ పాత dokki తో వాల్ట్ కీలను మార్చింది. ఆ వాల్ట్ పిన్ కొత్త కీలను తెరుస్తుంది, మీ ఫోన్ లాక్ వాటిని ఈ ఫోన్‌లో సీల్ చేస్తుంది.';

  @override
  String get mergeKeysUpToDate => 'కీలు ఇప్పటికే తాజాగా ఉన్నాయి.';

  @override
  String get mergeKeysUpdated => 'కీలు అప్‌డేట్ అయ్యాయి. సింక్ కొనసాగుతోంది.';

  @override
  String get mergeKeysUpdate => 'కీలు అప్‌డేట్ చేయండి';

  @override
  String get mergeKeysNotNow => 'ఇప్పుడు కాదు';

  @override
  String get rotateKeysBody =>
      'కొత్త మాస్టర్ కీ సృష్టించబడుతుంది, వాల్ట్ వెంటనే దానికి మారుతుంది. ఆ తర్వాత మీ ఫైళ్లు నేపథ్యంలో దానితో మళ్లీ చుట్టబడతాయి (వాటి కంటెంట్ మళ్లీ ఎన్‌క్రిప్ట్ కాదు); అది పూర్తయ్యే వరకు పాత కీ కూడా పనిచేస్తుంది. ముందుగా మీ ఫోన్ తన లాక్ తెరవమని అడుగుతుంది.';

  @override
  String get rotateKeysDone =>
      'కీలు మార్చబడ్డాయి. ఫైళ్లు నేపథ్యంలో మళ్లీ చుట్టబడుతున్నాయి.';

  @override
  String get rotateKeysRotating => 'మారుస్తోంది…';

  @override
  String get rotateKeysRotate => 'కీలు మార్చండి';

  @override
  String scanTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ఫోటో తీయండి',
      'id': 'ఐడీని స్కాన్ చేయండి',
      'signature': 'సంతకాన్ని స్కాన్ చేయండి',
      'thumbprint': 'వేలిముద్రను స్కాన్ చేయండి',
      'document': 'పత్రాన్ని స్కాన్ చేయండి',
      'other': 'స్కాన్ చేయండి',
    });
    return '$_temp0';
  }

  @override
  String get scanFindPage => 'కెమెరాను పేజీ వైపు పెట్టండి';

  @override
  String scanHoldSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'కార్డు దొరికింది. కదలకుండా పట్టుకుని షట్టర్ నొక్కండి.',
      'other': 'పేజీ దొరికింది. కదలకుండా పట్టుకుని షట్టర్ నొక్కండి.',
    });
    return '$_temp0';
  }

  @override
  String scanHintFor(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ముఖాన్ని ఫ్రేమ్‌లోకి తెచ్చి, షట్టర్ నొక్కండి.',
      'id': 'కార్డును ఫ్రేమ్‌లోకి తీసుకురండి.',
      'signature': 'సంతకాన్ని వెడల్పు ఫ్రేమ్‌లోకి తీసుకురండి.',
      'thumbprint': 'బొటనవేలి ముద్రను వెడల్పు ఫ్రేమ్‌లోకి తీసుకురండి.',
      'document': 'కెమెరాను పేజీ వైపు పెట్టండి',
      'other': 'సిద్ధమైనప్పుడు షట్టర్ నొక్కండి.',
    });
    return '$_temp0';
  }

  @override
  String get scanElse => 'వేరే ఏదైనా? పైన ఎంచుకోండి.';

  @override
  String get scanFrontFirst => 'ముందుగా ముందు వైపు, తర్వాత వెనుక వైపు.';

  @override
  String get scanBackTitle => 'ఇప్పుడు వెనుక వైపు';

  @override
  String get scanBackHint => 'కార్డును తిప్పి ఫ్రేమ్‌లోకి తీసుకురండి.';

  @override
  String get scanFrontOnly => 'ముందు చాలు';

  @override
  String get scanSeveral => 'చాలా పేజీలు';

  @override
  String scanNextPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count పేజీలు అయ్యాయి. ఇప్పుడు తర్వాతి పేజీ చూపించండి.',
      one: '1 పేజీ అయింది. ఇప్పుడు తర్వాతి పేజీ చూపించండి.',
    );
    return '$_temp0';
  }

  @override
  String get scanShutter => 'ఫోటో తీయండి';

  @override
  String get scanTorch => 'ఫ్లాష్';

  @override
  String get scanFailed => 'ఫోటో తీయలేకపోయాం. మళ్లీ ప్రయత్నించండి.';

  @override
  String get scanNoPermissionTitle => 'dokkiకి కెమెరా కావాలి';

  @override
  String get scanNoPermissionBody =>
      'ఇక్కడ స్కాన్ చేయడానికి కెమెరా అనుమతి ఇవ్వండి. చిత్రాలు నేరుగా మీ వాల్ట్‌లోకి వెళ్తాయి, ఫోన్ గ్యాలరీలోకి ఎప్పుడూ కాదు. మీరు గ్యాలరీ నుండి కూడా చిత్రాన్ని ఎంచుకోవచ్చు.';

  @override
  String get scanNoCameraTitle => 'కెమెరా అందుబాటులో లేదు';

  @override
  String get scanNoCameraBody =>
      'ఈ ఫోన్ కెమెరాను తెరవలేకపోయాం. బదులుగా గ్యాలరీ నుండి చిత్రాన్ని ఎంచుకోండి.';

  @override
  String editorNewTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'కొత్త ఫోటో',
      'id': 'కొత్త ఐడీ',
      'signature': 'కొత్త సంతకం',
      'thumbprint': 'కొత్త వేలిముద్ర',
      'document': 'కొత్త పత్రం',
      'other': 'కొత్త అంశం',
    });
    return '$_temp0';
  }

  @override
  String editorPreparing(int done, int total) {
    return '$totalలో $done సిద్ధమవుతోంది…';
  }

  @override
  String get editorAddingPage => 'పేజీని జోడిస్తోంది…';

  @override
  String get editorTracing => 'పేజీ అంచులను వెతుకుతోంది…';

  @override
  String get editorHintNew => 'మీరు సేవ్ నొక్కే వరకు ఏదీ సేవ్ కాదు.';

  @override
  String get editorAddFront => 'ముందు భాగం జోడించండి';

  @override
  String get editorAddBack => 'వెనుక భాగం జోడించండి';

  @override
  String get editorAddBefore => 'ముందు ఒక పేజీ జోడించండి';

  @override
  String get editorAddAfter => 'తర్వాత ఒక పేజీ జోడించండి';

  @override
  String get editorRemovePage => 'తీసివేయండి';

  @override
  String get editorSaved =>
      'సేవ్ అయింది. మునుపటి వెర్షన్‌లు చరిత్రలో ఉంచబడ్డాయి.';

  @override
  String get editorSavedNew => 'మీ వాల్ట్‌లో సేవ్ అయింది.';

  @override
  String editorSavedPartly(int count, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'సేవ్ అయింది, $count చిత్రాలు తప్ప ($reason).',
      one: 'సేవ్ అయింది, ఒక చిత్రం తప్ప ($reason).',
    );
    return '$_temp0';
  }

  @override
  String get editorDiscardNewTitle => 'సేవ్ చేయకుండా బయటకు వెళ్లాలా?';

  @override
  String get editorDiscardNewBody =>
      'ఇంకా ఏదీ సేవ్ కాలేదు. చిత్రాలు తొలగించబడతాయి.';

  @override
  String get peopleTitle => 'వ్యక్తులు';

  @override
  String peopleItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count అంశాలు',
      one: '1 అంశం',
      zero: 'ఇంకా ఏమీ లేదు',
    );
    return '$_temp0';
  }

  @override
  String get peopleAdd => 'వ్యక్తిని జోడించండి';

  @override
  String get personNewTitle => 'కొత్త వ్యక్తి';

  @override
  String get personEditTitle => 'వ్యక్తిని ఎడిట్ చేయండి';

  @override
  String get personPhotoHint => 'ఫోటో ఉంటే ఒక్క చూపులోనే గుర్తుపట్టవచ్చు';

  @override
  String get personName => 'పేరు';

  @override
  String get personRelation => 'సంబంధం (ఐచ్ఛికం)';

  @override
  String personRelationName(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {
      'self': 'నేను',
      'spouse': 'జీవిత భాగస్వామి',
      'mother': 'అమ్మ',
      'father': 'నాన్న',
      'son': 'కొడుకు',
      'daughter': 'కూతురు',
      'brother': 'సోదరుడు',
      'sister': 'సోదరి',
      'other': 'ఇతర',
    });
    return '$_temp0';
  }

  @override
  String get personBirthDateAdd => 'పుట్టిన తేదీ జోడించండి';

  @override
  String get personBirthDate => 'పుట్టిన తేదీ';

  @override
  String get personCreate => 'వ్యక్తిని జోడించండి';

  @override
  String get personRemovePhoto => 'ఫోటోను తీసివేయండి';

  @override
  String folderBorn(String date) {
    return 'జననం $date';
  }

  @override
  String get folderEdit => 'వ్యక్తిని ఎడిట్ చేయండి';

  @override
  String get folderDelete => 'వ్యక్తిని తొలగించండి';

  @override
  String folderDeleted(String name) {
    return '$nameను తీసివేశాం. వారి అంశాలు మీ వాల్ట్‌లోనే ఉన్నాయి.';
  }

  @override
  String folderEmptyTitle(String name) {
    return '$name కోసం ఇంకా ఏమీ లేదు';
  }

  @override
  String get folderEmptyMessage =>
      'వారి ఐడీలు, పత్రాలు, ఫోటోలు ఇక్కడ జోడించండి. ఈ ఫోల్డర్ నుండి జోడించినవన్నీ ఇందులోనే ఉంటాయి.';

  @override
  String get folderGoneTitle => 'ఈ వ్యక్తిని తీసివేశారు';

  @override
  String get folderGoneMessage =>
      'వారి ఫోల్డర్ తొలగించబడింది, బహుశా వేరే పరికరంలో. వారి అంశాలు మీ వాల్ట్‌లోనే ఉన్నాయి.';

  @override
  String get moveTitle => 'ఫోల్డర్‌కి తరలించండి';

  @override
  String get moveBody => 'ఇది ఎవరి ఫోల్డర్‌లో ఉండాలో ఎంచుకోండి.';

  @override
  String moveDone(String name) {
    return '$name ఫోల్డర్‌కి తరలించబడింది.';
  }

  @override
  String get moveTakenOut => 'ఫోల్డర్ నుండి బయటకు తీయబడింది.';

  @override
  String get moveOut => 'ఫోల్డర్ నుండి బయటకు తీయండి';

  @override
  String get detailMoveToFolder => 'ఫోల్డర్‌కి తరలించండి';

  @override
  String get restorePinTitle => 'మీ వాల్ట్ పిన్‌ను నమోదు చేయండి';

  @override
  String get restorePinBody =>
      'ఈ వాల్ట్‌ను సృష్టించినప్పుడు మీరు ఎంచుకున్న ఆరు అంకెల పిన్.';

  @override
  String get restoreWrongPin =>
      'దీనితో ఈ వాల్ట్ తెరుచుకోలేదు. మీ పిన్‌ను సరిచూసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get pinUseWords => 'బదులుగా నా దగ్గర రికవరీ పదాలు ఉన్నాయి';

  @override
  String get pinUsePin => 'బదులుగా నా వాల్ట్ పిన్ ఉపయోగించండి';

  @override
  String get pinDelete => 'తొలగించండి';

  @override
  String get scanAutoCapture => 'ఆటో క్యాప్చర్';

  @override
  String get scanCapturingSoon => 'కదపకండి, ఫోటో తీస్తోంది…';

  @override
  String scanKeepSteady(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'id': 'కార్డు దొరికింది. ఫోన్‌ను స్థిరంగా పట్టుకోండి.',
      'other': 'పేజీ దొరికింది. ఫోన్‌ను స్థిరంగా పట్టుకోండి.',
    });
    return '$_temp0';
  }

  @override
  String homeGreeting(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'శుభోదయం',
      'afternoon': 'శుభ మధ్యాహ్నం',
      'evening': 'శుభ సాయంత్రం',
      'other': 'నమస్కారం',
    });
    return '$_temp0';
  }

  @override
  String homeStatusPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది',
      one: '1 వ్యక్తి',
    );
    return '$_temp0';
  }

  @override
  String get homeBackupOff => 'బ్యాకప్ ఆఫ్';

  @override
  String homeBackedUp(String when) {
    return '$when బ్యాకప్ అయింది';
  }

  @override
  String get searchItems => 'అంశాలు';

  @override
  String get failureSafeNothingChanged => 'మీ వాల్ట్‌లో ఏమీ మారలేదు.';

  @override
  String get failureSafeOriginal => 'మీ అసలు ఫైల్ అలాగే ఉంది.';

  @override
  String get failureSafeOnPhone =>
      'ఈ ఫోన్‌లో అన్నీ ఇప్పటికీ సురక్షితంగా ఉన్నాయి.';

  @override
  String get failureSafeEncrypted =>
      'మీ పత్రాలు ఇప్పటికీ ఎన్‌క్రిప్ట్ చేయబడి సురక్షితంగా ఉన్నాయి.';

  @override
  String get commonUndo => 'చర్య రద్దు చేయి';

  @override
  String get commonBackToVault => 'మీ వాల్ట్‌కు తిరిగి వెళ్లండి';

  @override
  String get undoPageRemoved => 'పేజీ తీసివేయబడింది';

  @override
  String undoEntryDeleted(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ఫోటో తొలగించబడింది',
      'id': 'ఐడీ తొలగించబడింది',
      'signature': 'సంతకం తొలగించబడింది',
      'thumbprint': 'వేలిముద్ర తొలగించబడింది',
      'document': 'పత్రం తొలగించబడింది',
      'other': 'అంశం తొలగించబడింది',
    });
    return '$_temp0';
  }

  @override
  String get exportShareInstead => 'బదులుగా షేర్ చేయండి';

  @override
  String get savedNextAddPerson => 'ఒక వ్యక్తికి జోడించండి';

  @override
  String get savedNextKit => 'ఫారమ్ కిట్‌లో పెట్టండి';

  @override
  String get editorNoEdges =>
      'పేజీ అంచులు కనిపించలేదు. మూలలను సెట్ చేయడానికి క్రాప్ నొక్కండి.';

  @override
  String backupRunning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మార్పులు బ్యాకప్ అవుతున్నాయి…',
      one: '1 మార్పు బ్యాకప్ అవుతోంది…',
      zero: 'బ్యాకప్ అవుతోంది…',
    );
    return '$_temp0';
  }

  @override
  String get backupNeedsSignIn =>
      'బ్యాకప్ ఆగింది: Googleకి మళ్లీ సైన్ ఇన్ చేయండి';

  @override
  String backupOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఆఫ్‌లైన్. ఆన్‌లైన్‌కి రాగానే $count మార్పులు బ్యాకప్ అవుతాయి.',
      one: 'ఆఫ్‌లైన్. ఆన్‌లైన్‌కి రాగానే 1 మార్పు బ్యాకప్ అవుతుంది.',
      zero: 'ఆఫ్‌లైన్. ఆన్‌లైన్‌కి రాగానే బ్యాకప్ కొనసాగుతుంది.',
    );
    return '$_temp0';
  }

  @override
  String get backupDriveFull => 'బ్యాకప్ ఆగింది: మీ Google Drive నిండిపోయింది';

  @override
  String get backupKeysChanged =>
      'బ్యాకప్ ఆగింది: ఈ ఫోన్ కీలను అప్‌డేట్ చేయండి';

  @override
  String get backupFailed =>
      'చివరి బ్యాకప్ పూర్తి కాలేదు. అది మళ్లీ ప్రయత్నిస్తుంది.';

  @override
  String backupWaitingFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మార్పులు బ్యాకప్ కోసం వేచి ఉన్నాయి',
      one: '1 మార్పు బ్యాకప్ కోసం వేచి ఉంది',
    );
    return '$_temp0';
  }

  @override
  String backupWaiting(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మార్పులు పెండింగ్ · చివరి బ్యాకప్ $when',
      one: '1 మార్పు పెండింగ్ · చివరి బ్యాకప్ $when',
    );
    return '$_temp0';
  }

  @override
  String get backupNotYet => 'ఇంకా బ్యాకప్ కాలేదు';

  @override
  String get backupJustNow => 'ఇప్పుడే బ్యాకప్ అయింది';

  @override
  String get exportSavesToDownloads =>
      'ఏదైనా ఒకదాన్ని నొక్కండి, ఫైల్ నేరుగా డౌన్‌లోడ్స్‌లో సేవ్ అవుతుంది.';

  @override
  String formSizeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'photoPassport': 'పాస్‌పోర్ట్ పరిమాణం, చాలా ఫారమ్‌లు',
      'photoBank': 'బ్యాంక్ పరీక్షలు',
      'photoPan': 'పాన్ కార్డ్',
      'photoVisa': 'వీసా, 2 × 2 అంగుళాలు',
      'photoPostcard': 'పోస్ట్‌కార్డ్, 4 × 6 అంగుళాలు',
      'signBox': 'చాలా ఫారమ్‌లు',
      'signBank': 'బ్యాంక్ పరీక్షలు',
      'signWide': 'SSC',
      'signPan': 'పాన్ కార్డ్',
      'thumbBox': 'చాలా ఫారమ్‌లు',
      'thumbBank': 'బ్యాంక్ పరీక్షలు',
      'declaration': 'చేతిరాత డిక్లరేషన్',
      'custom': 'నా సొంత పరిమాణం',
      'other': 'ఫారమ్ పరిమాణం',
    });
    return '$_temp0';
  }

  @override
  String get exportQuickOriginal => 'అసలు పరిమాణం';

  @override
  String get exportQuickOriginalHint => 'పూర్తి నాణ్యతతో JPG';

  @override
  String get exportQuickPdf => 'A4 PDF';

  @override
  String get exportQuickPrintHint => 'అసలు పరిమాణంలో ప్రింట్‌కు సిద్ధం';

  @override
  String get exportQuickIdPdfHint =>
      'ముందు, వెనుక వైపులు ఒకే పేజీలో, జిరాక్స్ లాగా';

  @override
  String exportQuickDocPdfHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'మొత్తం $count పేజీలు ఒకే ఫైల్‌లో',
      one: 'ఒక A4 పేజీ',
    );
    return '$_temp0';
  }

  @override
  String get exportMoreOptions => 'మరిన్ని ఎంపికలు';

  @override
  String get exportFewerOptions => 'తక్కువ ఎంపికలు';

  @override
  String get exportSavedTitle => 'డౌన్‌లోడ్స్‌లో సేవ్ అయింది';

  @override
  String get exportSavingToDownloads => 'డౌన్‌లోడ్స్‌లో సేవ్ అవుతోంది…';

  @override
  String get exportSaveFailed => 'డౌన్‌లోడ్స్‌లో సేవ్ చేయలేకపోయాం';

  @override
  String get exportSaveAgain => 'మళ్ళీ సేవ్ చేయండి';

  @override
  String get exportInDownloadsUnencrypted =>
      'డౌన్‌లోడ్స్‌లోని కాపీ ఎన్‌క్రిప్ట్ కాలేదు';

  @override
  String get warnPaddedToMinimumSize =>
      'పిక్సెల్ పరిమాణం అడిగినట్లే ఉంది. ఫారమ్ కనీస పరిమాణం చేరడానికి కొన్ని ఖాళీ బైట్లు జోడించాం.';

  @override
  String get tabHome => 'హోమ్';

  @override
  String get tabPeople => 'వ్యక్తులు';

  @override
  String get tabFiles => 'ఫైల్స్';

  @override
  String get searchHome => 'పత్రాలు, వ్యక్తులను వెతకండి';

  @override
  String get searchFiles => 'ఫైళ్లను వెతకండి';

  @override
  String get searchPeople => 'వ్యక్తులను వెతకండి';

  @override
  String get searchSettings => 'సెట్టింగ్‌లను వెతకండి';

  @override
  String settingsWords(String setting) {
    String _temp0 = intl.Intl.selectLogic(setting, {
      'profile': 'ప్రొఫైల్, నేను, నా పేరు, నా ఫోటో, ఖాతా',
      'kit': 'ఫారమ్ కిట్, ఫోటో, సంతకం, బొటనవేలు, మార్కుల జాబితా, డౌన్‌లోడ్',
      'backup':
          'బ్యాకప్, తిరిగి పొందడం, గూగుల్ డ్రైవ్, ఖాతా, సైన్ ఇన్, కొత్త ఫోన్',
      'phones': 'ఇతర ఫోన్లు, పాత ఫోన్, పోయిన ఫోన్, పరికరం, తీసివేయి',
      'language': 'భాష, అనువాదం',
      'sounds': 'శబ్దం, సౌండ్, మ్యూట్, ఆఫ్',
      'share': 'షేర్, స్నేహితులు, పంపండి, ప్లే స్టోర్, లింక్',
      'lock': 'లాక్, అన్‌లాక్, పాస్‌వర్డ్, పిన్, వేలిముద్ర, ముఖం',
      'keys': 'ఎన్‌క్రిప్షన్, కీ, భద్రత',
      'storage': 'స్టోరేజ్, స్థలం, సైజు, మెమరీ, ఖాళీ',
      'other': 'గురించి, గోప్యత, వెర్షన్, పరికరం, సహాయం',
    });
    return '$_temp0';
  }

  @override
  String get settingsProfileAdd => 'మీ పేరు, ఫోటో జోడించండి';

  @override
  String get filesSortByName => 'పేరు ప్రకారం క్రమపరచండి';

  @override
  String get filesSortNewest => 'కొత్తవి ముందు';

  @override
  String addKindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'ఫోటో',
      'id': 'ఐడీ',
      'document': 'పత్రం',
      'other': 'అంశం',
    });
    return '$_temp0';
  }

  @override
  String get settingsLockRuleTitle => 'ఫోన్ లాక్ అయినప్పుడు లాక్ అవుతుంది';

  @override
  String get settingsLockRuleBody =>
      'యాప్ మార్చినా లేదా dokki మూసినా ఇది తెరిచే ఉంటుంది. ముందే లాక్ చేయాలంటే హోమ్‌లో ఇప్పుడే లాక్ చేయండి నొక్కండి.';

  @override
  String get onboardingHeadline => 'ప్రతి ఫారమ్‌కు సిద్ధం,\nఒక్క ట్యాప్‌తో';

  @override
  String get onboardingPitch =>
      'మీ ఫోటో, సంతకం, బొటనవేలి ముద్ర, ఐడీ, మార్కుల మెమోలు, ప్రతి ఫారమ్ అడిగే సరైన పరిమాణంలో.';

  @override
  String get onboardingWelcomeBack => 'మళ్లీ స్వాగతం';

  @override
  String get onboardingSigningIn => 'సైన్ ఇన్ అవుతోంది…';

  @override
  String get onboardingPreparing => 'dokki సిద్ధమవుతోంది…';

  @override
  String get onboardingRestoring => 'మీ ఫైళ్లు తిరిగి వస్తున్నాయి…';

  @override
  String get onboardingOldBackupNote =>
      'ఈ బ్యాకప్ పాత dokki తో చేసినది. అప్పుడు మీరు ఎంచుకున్న పిన్ దీన్ని తెరుస్తుంది.';

  @override
  String get onboardingOtherAccount => 'మరో Google ఖాతాను ఎంచుకోండి';

  @override
  String get setupTitle => 'మీ ఫోటో, పత్రాలు';

  @override
  String get setupBody =>
      'ఫారమ్‌లు అడిగేవి జోడించండి. తర్వాతిసారి ఒక్క ట్యాప్ చాలు. ఏదైనా వదిలేసి తర్వాత జోడించవచ్చు.';

  @override
  String get setupSkip => 'ఇప్పటికి వదిలేయండి';

  @override
  String get unlockNoBackup =>
      'ఆ ఖాతాలో dokki బ్యాకప్ లేదు. మీ బ్యాకప్ ఉన్న Google ఖాతాను ఎంచుకోండి.';

  @override
  String get settingsApp => 'యాప్';

  @override
  String get settingsSounds => 'శబ్దాలు';

  @override
  String get settingsSoundsBody =>
      'చిన్నవి, మృదువైనవి. ఫోన్ సైలెంట్‌లో ఉంటే ఇవీ నిశ్శబ్దంగా ఉంటాయి.';

  @override
  String get settingsShareApp => 'dokki షేర్ చేయండి';

  @override
  String get settingsShareAppBody => 'స్నేహితులకు యాప్ లింక్ పంపండి';

  @override
  String get syncRestoreNote =>
      'కొత్త ఫోన్‌లో అన్నీ తిరిగి పొందడానికి ఇదే Google ఖాతాతో సైన్ ఇన్ చేయండి. ఇంకేమీ అవసరం లేదు, కాబట్టి ఈ ఖాతాను సురక్షితంగా ఉంచుకోండి.';

  @override
  String get backupPhonesTitle => 'ఈ బ్యాకప్‌లోని ఇతర ఫోన్‌లు';

  @override
  String backupPhonesNote(int days) {
    return 'మీరు తొలగించిన ఫైళ్లు $days రోజుల తర్వాత Google Drive నుండి కూడా తొలగిపోతాయి, కానీ ఇక్కడ కనిపించే ప్రతి ఫోన్‌లోనూ అవి తొలగిపోయిన తర్వాతే. మీరు ఇక వాడని ఫోన్‌ను తీసివేయండి.';
  }

  @override
  String backupPhoneLast(String when) {
    return 'చివరి మార్పు: $when';
  }

  @override
  String get backupPhoneRemoveTitle => 'ఈ ఫోన్‌ను తీసివేయాలా?';

  @override
  String get backupPhoneRemoveBody =>
      'మీరు ఇక వాడని ఫోన్‌ను మాత్రమే తీసివేయండి. అప్పుడు మీరు తొలగించిన ఫైళ్లు దాని కోసం వేచి ఉండకుండా Google Drive నుండి తొలగిపోతాయి. ఆ ఫోన్‌లో ఏదీ తొలగిపోదు, అది మళ్లీ బ్యాకప్ చేస్తే ఈ జాబితాలోకి తిరిగి వస్తుంది.';

  @override
  String get backupPhoneRemoved => 'ఫోన్‌ను తీసివేశాం';

  @override
  String homeHello(String name) {
    return 'నమస్తే, $name';
  }

  @override
  String get homeQuestion => 'ఈరోజు ఏ ఫారమ్ నింపుతున్నారు?';

  @override
  String get homeMe => 'నా పేజీ';

  @override
  String get homeAddFamily => 'కుటుంబ సభ్యుల పత్రాలూ ఇక్కడే ఉంచండి';

  @override
  String get homeRecent => 'ఇటీవలివి';

  @override
  String get toolsTitle => 'టూల్స్';

  @override
  String toolName(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'ఒకే PDF',
      'sign': 'స్వీయ ధృవీకరణ',
      'hide': 'వివరాలు దాచండి',
      'named': 'ఫోటోపై పేరు',
      'other': 'టూల్',
    });
    return '$_temp0';
  }

  @override
  String toolBody(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'add': 'చాలా పత్రాలు ఒకే ఫైల్‌లో',
      'sign': 'కాపీపై మీ సంతకం',
      'hide': 'కాపీపై నంబర్ కప్పండి',
      'named': 'తేదీతో, ఫారం అడిగినట్లు',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get copyOpen => 'కాపీపై సంతకం లేదా గుర్తు పెట్టండి';

  @override
  String get copyOpenBody =>
      'స్వీయ ధృవీకరణ, “Only for KYC”, లేదా నంబర్ దాచినది';

  @override
  String get copyOpenPhoto => 'దీనిపై పేరు, తేదీ లేదా సంతకం';

  @override
  String get copyOpenPhotoBody => 'కొన్ని పరీక్షలు వీటిని ఫోటోపై అడుగుతాయి';

  @override
  String get copyPickPapers => 'ఏ పత్రాలు?';

  @override
  String get copyPickPaper => 'ఏ పత్రం?';

  @override
  String get copyPickPhoto => 'ఏ ఫోటో?';

  @override
  String get copyPickOrder => 'మీకు కావలసిన క్రమంలో నొక్కండి.';

  @override
  String copyContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'కొనసాగించండి ($count)',
      zero: 'కొనసాగించండి',
    );
    return '$_temp0';
  }

  @override
  String get copyKept => 'ఇది కాపీ మాత్రమే: అసలు అలాగే ఉంటుంది';

  @override
  String get copyFileName => 'ఫైల్ పేరు';

  @override
  String get copySeveral => 'చాలా పత్రాలు';

  @override
  String copyTool(String tool) {
    String _temp0 = intl.Intl.selectLogic(tool, {
      'sign': 'సంతకం',
      'purpose': 'దీనికి మాత్రమే…',
      'hide': 'దాచండి',
      'add': 'పత్రం చేర్చండి',
      'named': 'పేరు, తేదీ',
      'under': 'సంతకం',
      'other': 'టూల్',
    });
    return '$_temp0';
  }

  @override
  String copyPurpose(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {
      'kyc': 'KYC',
      'bank': 'బ్యాంక్ ఖాతా',
      'sim': 'సిమ్ కార్డ్',
      'exam': 'పరీక్ష ఫారం',
      'job': 'ఉద్యోగ దరఖాస్తు',
      'loan': 'రుణం',
      'other': 'ఇతరం',
    });
    return '$_temp0';
  }

  @override
  String get copyPurposeOwn => 'సొంత మాటలు…';

  @override
  String get copyPurposeTitle => 'ఈ కాపీ దేనికి?';

  @override
  String get copyPurposeField => 'కాపీ అంతటా రాస్తారు';

  @override
  String get copyWhichSignature => 'కాపీపై ఏది పెట్టాలి?';

  @override
  String get copyOtherSignature => 'వేరే సంతకం';

  @override
  String get copyEditWords => 'మాటలు మార్చండి';

  @override
  String get copyStampWords => 'సంతకం కింద';

  @override
  String get copyNameField => 'పూర్తి పేరు';

  @override
  String get copyNameTitle => 'పేరు, పత్రాలలో ఉన్నట్లు';

  @override
  String get copyNameAdd => 'పేరు చేర్చండి';

  @override
  String get copyNameChange => 'పేరు మార్చండి';

  @override
  String get copyDateChange => 'తేదీ మార్చండి';

  @override
  String get copyStampHere => 'ఈ పేజీపై సంతకం';

  @override
  String get copyStamp => 'పేజీపై సంతకం';

  @override
  String get copyStampHint => 'లాగి జరపండి';

  @override
  String get copyStampUp => 'పైకి జరపండి';

  @override
  String get copyStampDown => 'కిందికి జరపండి';

  @override
  String get copyStampOff => 'ఈ పేజీ నుండి తీసేయండి';

  @override
  String get copyHideTitle => 'వివరాలు దాచండి';

  @override
  String get copyHideHint =>
      'ఎవరూ చూడనవసరం లేని దానిపై వేలితో గీయండి: అది కాపీలో అసలు ఉండదు. రెండు వేళ్లతో జూమ్ చేయండి.';

  @override
  String get copyHideDigits => 'మొదటి 8 అంకెలు దాచండి';

  @override
  String get copyHideTap =>
      'గుర్తించిన లైన్‌పై ట్యాప్ చేసి దాన్ని కప్పండి, లేదా దేనిపైనైనా వేలితో గీయండి: అది కాపీలో అసలు ఉండదు.';

  @override
  String get copyHideRemove => 'ఈ పట్టీ తీసేయండి';

  @override
  String get copyHideDiscard => 'మీరు దాచినవి భద్రపరచబడవు.';

  @override
  String get copyLeaveTitle => 'కాపీ తీసుకోకుండా వెళ్లాలా?';

  @override
  String get closeUpOpen => 'దగ్గరగా చూడండి';

  @override
  String get closeUpHint => 'రెండు వేళ్లతో లేదా డబుల్ ట్యాప్‌తో జూమ్ చేయండి';

  @override
  String get intakeTitle => 'dokki లో ఇలా జోడించండి';

  @override
  String intakeWhichPages(int most) {
    String _temp0 = intl.Intl.pluralLogic(
      most,
      locale: localeName,
      other: 'ఏ పేజీలు?',
      one: 'ఏ పేజీ?',
    );
    return '$_temp0';
  }

  @override
  String intakeSome(int count, int total) {
    return '$total లో $count';
  }

  @override
  String get intakeNone => 'ఏదీ వద్దు';

  @override
  String intakeAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count పేజీలు జోడించండి',
      one: '1 పేజీ జోడించండి',
    );
    return '$_temp0';
  }

  @override
  String get intakeLocked => 'ఈ PDF లాక్ అయింది';

  @override
  String get intakePassword => 'పాస్‌వర్డ్';

  @override
  String get intakePasswordHint =>
      'ఇ-ఆధార్: పేరులోని మొదటి నాలుగు అక్షరాలు (ఇంగ్లీష్ పెద్ద అక్షరాల్లో), పుట్టిన సంవత్సరం, ఉదా. RAVI1990.\nఇ-పాన్: పుట్టిన తేదీ, ఉదా. 05081990.';

  @override
  String get intakeWrongPassword => 'ఈ పాస్‌వర్డ్‌తో తెరుచుకోలేదు.';

  @override
  String get intakeOpen => 'తెరవండి';

  @override
  String get intakeRefused => 'ఈ ఫైల్‌ను జోడించలేము';

  @override
  String intakeProblem(String problem) {
    String _temp0 = intl.Intl.selectLogic(problem, {
      'otherLock':
          'ఈ PDF పాస్‌వర్డ్‌తో తెరుచుకోదు; ఏ యాప్ లేదా సర్టిఫికెట్ కోసం చేశారో దానితోనే తెరుచుకుంటుంది.',
      'unsupported': 'dokki చిత్రాలు, PDFలు తీసుకుంటుంది. ఇది రెండూ కాదు.',
      'unreadable': 'ఇది పాడైంది, లేదా ఈ ఫోన్‌కు చాలా పెద్దది.',
      'tooLarge': 'ఇది 200 MB కంటే పెద్దది.',
      'gone':
          'ఇతర యాప్ ఫైల్ ఇవ్వలేదు. ముందు ఫోన్‌లో సేవ్ చేసి, అక్కడి నుండి జోడించండి.',
      'other': 'దీన్ని చదవలేకపోయాము. మళ్లీ ప్రయత్నించండి.',
    });
    return '$_temp0';
  }

  @override
  String get intakeNext => 'కొత్త ఫైల్ దీని తర్వాత వస్తుంది.';

  @override
  String get homeAllFiles => 'అన్ని ఫైళ్లు';

  @override
  String get homeBackupTitle => 'బ్యాకప్';

  @override
  String get homeBackupTurnOn =>
      'ఆఫ్‌లో ఉంది. మీ Google Drive లో కాపీ ఉంచడానికి ట్యాప్ చేయండి.';

  @override
  String get kitTitle => 'ఫారమ్ కిట్';

  @override
  String get kitSeeAll => 'అన్నీ చూడండి';

  @override
  String get kitSetUp => 'సెట్ చేయండి';

  @override
  String kitOf(String name) {
    return '$name ఫారమ్ కిట్';
  }

  @override
  String get kitBody =>
      'మీరు ఇక్కడ పెట్టినవి మాత్రమే ఫారమ్‌లకు వెళ్తాయి. ఒక్కొక్కటి వేరే ఫైల్‌గా డౌన్‌లోడ్ అవుతుంది.';

  @override
  String kitSlotName(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'పాస్‌పోర్ట్ ఫోటో',
      'signature': 'సంతకం',
      'thumb': 'బొటనవేలి ముద్ర',
      'id': 'ఐడీ కార్డ్',
      'marks10': '10వ తరగతి మార్కుల మెమో',
      'marks12': '12వ తరగతి మార్కుల మెమో',
      'certificate': 'సర్టిఫికెట్',
      'other': 'అంశం',
    });
    return '$_temp0';
  }

  @override
  String kitSlotShort(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'ఫోటో',
      'signature': 'సంతకం',
      'thumb': 'వేలిముద్ర',
      'id': 'ఐడీ',
      'marks10': '10వ',
      'marks12': '12వ',
      'certificate': 'సర్టిఫికెట్',
      'other': 'అంశం',
    });
    return '$_temp0';
  }

  @override
  String kitSlotTip(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      'photo': 'సాదా, లేత రంగు గోడ ముందు, సమానమైన వెలుతురులో నిలబడండి.',
      'signature': 'తెల్ల కాగితంపై ముదురు రంగు పెన్‌తో సంతకం చేయండి.',
      'thumb': 'ఎడమ బొటనవేలికి ఇంకు రాసి, తెల్ల కాగితంపై నొక్కండి.',
      'id': 'ఆధార్, పాన్ లేదా ఓటర్ ఐడీ, ముందు, వెనుక.',
      'marks10': 'చదునుగా పెట్టండి. అంచులను dokki కనుగొంటుంది.',
      'marks12': 'చదునుగా పెట్టండి. అంచులను dokki కనుగొంటుంది.',
      'certificate': 'డిగ్రీ, కుల, ఆదాయ లేదా నివాస ధృవీకరణ పత్రం.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String kitBarReady(String name) {
    return '$name: సిద్ధం';
  }

  @override
  String kitBarMissing(String name) {
    return '$name: ఇంకా జోడించలేదు';
  }

  @override
  String kitProgress(int ready, int total, String next) {
    return '$totalలో $ready సిద్ధం. తర్వాత: $next';
  }

  @override
  String kitReady(int ready, int total) {
    return '$totalలో $ready సిద్ధం';
  }

  @override
  String get kitComplete => 'ఫారమ్‌కు కావలసినవన్నీ సిద్ధంగా ఉన్నాయి';

  @override
  String get kitPrevious => 'మునుపటిది';

  @override
  String get kitNext => 'తర్వాతిది';

  @override
  String get kitScan => 'ఇప్పుడే స్కాన్ చేయండి';

  @override
  String get kitChoose => 'ఎంచుకోండి';

  @override
  String get kitChooseBody => 'మీ ఫారమ్‌లకు ఏది వెళ్లాలి?';

  @override
  String get kitChooseFiles => 'dokki లో ఇప్పటికే ఉన్నవి';

  @override
  String get kitChooseAll => 'అన్ని ఫైళ్లూ చూపించు';

  @override
  String kitPut(String name) {
    return 'ఫారమ్ కిట్‌లో పెట్టబడింది: $name';
  }

  @override
  String get kitChange => 'మరొకటి ఎంచుకోండి';

  @override
  String get kitTakeOut => 'కిట్ నుండి తీసివేయండి';

  @override
  String get kitTakenOut =>
      'కిట్ నుండి తీసివేయబడింది. అది మీ ఫైళ్లలో ఇంకా ఉంది.';

  @override
  String get kitUse => 'నా ఫారమ్ కిట్‌లో పెట్టండి';

  @override
  String kitUseFor(String name) {
    return '$name ఫారమ్ కిట్‌లో పెట్టండి';
  }

  @override
  String get kitUsed => 'నా ఫారమ్ కిట్‌లో ఉంది';

  @override
  String kitUsedFor(String name) {
    return '$name ఫారమ్ కిట్‌లో ఉంది';
  }

  @override
  String kitInsteadOf(String name) {
    return '“$name”కు బదులుగా';
  }

  @override
  String get kitWhichPlace => 'ఫారమ్‌లకు ఇది ఏమిటి?';

  @override
  String kitScanNext(String name) {
    return '$name జోడించండి';
  }

  @override
  String get kitDownload => 'డౌన్‌లోడ్';

  @override
  String get kitDownloaded => 'డౌన్‌లోడ్ అయింది';

  @override
  String kitDownloadEach(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఫైళ్లు డౌన్‌లోడ్ చేయండి',
      one: '1 ఫైల్ డౌన్‌లోడ్ చేయండి',
    );
    return '$_temp0';
  }

  @override
  String kitDownloadingOf(int at, int total) {
    return '$totalలో $at డౌన్‌లోడ్ అవుతోంది';
  }

  @override
  String get kitLimit => 'ఫైల్ పరిమాణం';

  @override
  String get kitSizeTitle => 'పరిమాణం';

  @override
  String kitSizeBody(String name) {
    return '$name: మీ ఫారమ్ అడిగేది ఎంచుకోండి. dokki గుర్తుంచుకుంటుంది.';
  }

  @override
  String get kitSizeChange => 'పరిమాణం మార్చండి';

  @override
  String get kitSizeOwn => 'నా సొంత పరిమాణం';

  @override
  String get kitSizeOwnHint => 'ఏ వెడల్పు, ఎత్తు, ఫైల్ పరిమాణమైనా';

  @override
  String get kitSizeUse => 'ఈ పరిమాణం వాడండి';

  @override
  String get kitSizeCheck => 'ఈ సంఖ్యను సరిచూడండి';

  @override
  String get kitSizeImages => 'JPG, ప్రతి పేజీకి ఒకటి';

  @override
  String get kitSizeImagesShort => 'JPG';

  @override
  String shareCaption(String url) {
    return 'dokki నుండి షేర్ చేసినది: ప్రతి ఫారమ్‌కు ఫోటో, సంతకం, పత్రాలు సిద్ధం. యాప్ ఇక్కడ పొందండి: $url';
  }

  @override
  String shareAppText(String url) {
    return 'నా ఫోటో, సంతకం, బొటనవేలి ముద్ర, మార్కుల మెమోలు dokki లో ఉన్నాయి, ప్రతి ఫారమ్ అడిగే పరిమాణంలో సిద్ధంగా. మీరూ ఇక్కడ పొందండి: $url';
  }

  @override
  String get nameTitle => 'ఇది ఏమిటి?';

  @override
  String get nameBody => 'ఇదే పేరుతో సేవ్, డౌన్‌లోడ్, షేర్ అవుతుంది.';

  @override
  String get nameRead => 'పత్రం నుండి చదివినది';

  @override
  String get nameField => 'పేరు';

  @override
  String nameIdea(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'passportPhoto': 'పాస్‌పోర్ట్ ఫోటో',
      'signature': 'సంతకం',
      'leftThumb': 'ఎడమ బొటనవేలు',
      'rightThumb': 'కుడి బొటనవేలు',
      'guardianSignature': 'సంరక్షకుల సంతకం',
      'aadhaar': 'ఆధార్',
      'pan': 'పాన్ కార్డ్',
      'voterId': 'ఓటర్ ఐడీ',
      'drivingLicence': 'డ్రైవింగ్ లైసెన్స్',
      'passport': 'పాస్‌పోర్ట్',
      'studentId': 'విద్యార్థి ఐడీ',
      'rationCard': 'రేషన్ కార్డ్',
      'marks10': '10వ తరగతి మార్కుల మెమో',
      'marks12': '12వ తరగతి మార్కుల మెమో',
      'degree': 'డిగ్రీ',
      'casteCertificate': 'కుల ధృవీకరణ పత్రం',
      'incomeCertificate': 'ఆదాయ ధృవీకరణ పత్రం',
      'domicile': 'నివాస ధృవీకరణ పత్రం',
      'birthCertificate': 'జనన ధృవీకరణ పత్రం',
      'experience': 'అనుభవ ధృవీకరణ పత్రం',
      'bankPassbook': 'బ్యాంక్ పాస్‌బుక్',
      'admitCard': 'హాల్ టికెట్',
      'declaration': 'డిక్లరేషన్',
      'resume': 'రెజ్యూమె',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get scanFrame => 'ఫ్రేమ్';

  @override
  String shotFrameName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'photo': 'ఫోటో',
      'signature': 'సంతకం',
      'thumbprint': 'బొటనవేలు',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get filesPanelTitle => 'నా ఫైళ్లు';

  @override
  String get filesGrid => 'గ్రిడ్';

  @override
  String get filesList => 'జాబితా';

  @override
  String get peopleBody => 'అందరి పత్రాలు, ఎవరివి వారి చోట.';

  @override
  String get peopleAddHint => 'కుటుంబం, స్నేహితులు, ఎవరైనా';

  @override
  String get commonMore => 'మరిన్ని';

  @override
  String get statPicture => 'చిత్రం';

  @override
  String get statSides => 'వైపులు';

  @override
  String get statKind => 'రకం';

  @override
  String get statAdded => 'జోడించినది';

  @override
  String paperDetail(String kind, String label) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'aadhaar': 'ఆధార్ నంబర్',
      'virtualId': 'వర్చువల్ ఐడీ',
      'pan': 'పాన్',
      'voterId': 'ఓటర్ ఐడీ నంబర్',
      'drivingLicence': 'లైసెన్స్ నంబర్',
      'passport': 'పాస్‌పోర్ట్ నంబర్',
      'ifsc': 'IFSC',
      'birthDate': 'పుట్టిన తేదీ',
      'issueDate': 'జారీ తేదీ',
      'expiryDate': 'గడువు తేదీ',
      'address': 'చిరునామా',
      'name': 'పేరు',
      'fatherName': 'తండ్రి పేరు',
      'motherName': 'తల్లి పేరు',
      'other': '$label',
    });
    return '$_temp0';
  }

  @override
  String get paperAll => 'మొత్తం టెక్స్ట్';

  @override
  String get paperCopied => 'కాపీ అయింది';

  @override
  String get paperCopy => 'టెక్స్ట్ కాపీ చేయండి';

  @override
  String get paperCopyAll => 'మొత్తం టెక్స్ట్ కాపీ చేయండి';

  @override
  String get paperTapLine => 'కాపీ చేయడానికి ఒక లైన్‌పై ట్యాప్ చేయండి';

  @override
  String get paperReading => 'పత్రం చదువుతోంది…';

  @override
  String get paperNone => 'ముద్రించిన ఇంగ్లీష్ అక్షరాలు లేదా అంకెలు దొరకలేదు';

  @override
  String get detailForForms => 'ఫారమ్‌లకు సిద్ధం';

  @override
  String get detailNotes => 'నా గమనికలు';

  @override
  String get detailAddNote => 'గమనిక జోడించండి';

  @override
  String get detailNotesHint =>
      'రోల్ నంబర్, గడువు తేదీ, ఏ ఫారమ్‌కు వాడారు: ఇక్కడ రాసి ఉంచుకోండి.';

  @override
  String kitUpTo(String size) {
    return '$size వరకు';
  }

  @override
  String folderAddFor(String name) {
    return '$name కోసం జోడించండి';
  }

  @override
  String get failureOfflineDetail =>
      'మీ ఇంటర్నెట్ కనెక్షన్ చూసి, మళ్లీ ప్రయత్నించండి.';
}
