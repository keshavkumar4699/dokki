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
      'ఈ ఫోన్‌లోని వాల్ట్ dokki డెవలప్‌మెంట్ వెర్షన్‌తో తయారైంది, అది సురక్షిత హార్డ్‌వేర్‌ను ఉపయోగించదు. విడుదలైన యాప్ దాన్ని తెరవదు. కొత్తగా ప్రారంభించడానికి Android సెట్టింగ్‌లలో dokki స్టోరేజ్‌ను క్లియర్ చేయండి, లేదా మీ వాల్ట్ పిన్‌తో Google Drive బ్యాకప్ నుండి రీస్టోర్ చేయండి.';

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
  String get onboardingRestoreMyVault => 'నా వాల్ట్‌ను రీస్టోర్ చేయండి';

  @override
  String get onboardingContinueWithGoogle => 'Google తో కొనసాగించండి';

  @override
  String get onboardingGoogleNote =>
      'ఎన్‌క్రిప్ట్ చేసిన బ్యాకప్ ఎక్కడికి వెళ్లాలో మీ Google ఖాతా నిర్ణయిస్తుంది. dokki కి, Google కి రెండింటికీ ఎన్‌క్రిప్ట్ చేసిన డేటా మాత్రమే కనిపిస్తుంది.';

  @override
  String onboardingBackupFoundBody(String account, String date) {
    return '$account · వాల్ట్ $date న సృష్టించబడింది. దీన్ని మీ వాల్ట్ పిన్ తెరుస్తుంది.';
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
      'యాక్సెస్ తిరిగి పొందడానికి మీ వాల్ట్ పిన్‌ను నమోదు చేయండి.';

  @override
  String get failureBiometricChangedTitle => 'బయోమెట్రిక్ మారింది';

  @override
  String get failureBiometricChangedDetail =>
      'ఈ ఫోన్ భద్రతా సెట్టింగ్‌లు మారాయి, దాంతో dokki కీ తొలగిపోయింది. మీ వాల్ట్ పిన్‌ను నమోదు చేయండి.';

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
      'ఈ ఫోన్ కీలను అప్‌డేట్ చేయడానికి సెట్టింగ్‌లు → సింక్ లో మీ వాల్ట్ పిన్‌ను నమోదు చేయండి.';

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
  String get failureSyncAuthRequiredTitle => 'మళ్లీ సైన్ ఇన్ చేయండి';

  @override
  String get failureSyncAuthRequiredDetail =>
      'Google Drive యాక్సెస్ గడువు ముగిసింది.';

  @override
  String get failureSwitchFilesTitle =>
      'కొన్ని ఫైళ్లు Drive‌లో మాత్రమే ఉన్నాయి';

  @override
  String get failureSwitchFilesDetail =>
      'ఇప్పుడే సింక్ చేయండి నొక్కి అవి ఈ ఫోన్‌కి డౌన్‌లోడ్ అయ్యేలా చేయండి, తర్వాత ఖాతా మార్చండి.';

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
  String get homeSearchHint => 'శీర్షికలు, వ్యక్తులను వెతకండి';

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
      'ఈ ఫోన్ స్క్రీన్ లాక్ మారింది, అందుకే dokki కీ తొలగించబడింది. దాన్ని మళ్లీ సెట్ చేయడానికి మీ వాల్ట్ పిన్‌ను నమోదు చేయండి.';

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
      other: '$count నిమిషాల క్రితం',
      one: '1 నిమిషం క్రితం',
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
  String get editFilterSubtitle => 'వేయడానికి ఒక లుక్‌పై నొక్కండి.';

  @override
  String filterName(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'magicColor': 'మ్యాజిక్ కలర్',
      'lighten': 'ప్రకాశవంతం',
      'grayscale': 'గ్రేస్కేల్',
      'blackAndWhite': 'నలుపు-తెలుపు',
      'sharpen': 'షార్పెన్',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editBackdropSubtitle =>
      'వ్యక్తిని గుర్తించి, వెనుక ఉన్న ప్రతిదీ తీసివేసి, ఆ చోట మీరు ఎంచుకున్న రంగును నింపుతుంది — చిందరవందరగా ఉన్న గది కూడా పోతుంది. ఇది ఫోన్‌లోనే నడుస్తుంది; ఫోటో ఎక్కడికీ అప్‌లోడ్ కాదు.';

  @override
  String backdropColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'lightBlue': 'లేత నీలం',
      'white': 'తెలుపు',
      'offWhite': 'ఆఫ్-వైట్',
      'grey': 'బూడిద',
      'red': 'ఎరుపు',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get editReplaceBackground => 'నేపథ్యం మార్చండి';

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
  String editChipAllPages(String name) {
    return '$name · అన్ని పేజీలు';
  }

  @override
  String editChipBothSides(String name) {
    return '$name · రెండు వైపులూ';
  }

  @override
  String get editSaving => 'సేవ్ అవుతోంది…';

  @override
  String editSavingOf(int done, int total) {
    return '$total లో $done సేవ్ అవుతోంది…';
  }

  @override
  String get editApplyAllPagesTitle => 'ఈ ఫిల్టర్‌ను ప్రతి పేజీకీ వేయాలా?';

  @override
  String editApplyAllPagesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'సేవ్ చేసినప్పుడు ఇది మొత్తం $count పేజీలకూ వేయబడుతుంది. క్రాప్, తిప్పడం, స్లయిడర్ మార్పులు ఈ పేజీకే పరిమితం.',
    );
    return '$_temp0';
  }

  @override
  String get editApplyBothSidesTitle => 'ఈ ఫిల్టర్‌ను రెండు వైపులా వేయాలా?';

  @override
  String get editApplyBothSidesBody =>
      'సేవ్ చేసినప్పుడు ఇది మరో వైపుకూ వేయబడుతుంది. క్రాప్, తిప్పడం, స్లయిడర్ మార్పులు ఈ వైపుకే పరిమితం.';

  @override
  String get editThisPageOnly => 'ఈ పేజీ మాత్రమే';

  @override
  String get editThisSideOnly => 'ఈ వైపు మాత్రమే';

  @override
  String editAllPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'మొత్తం $count పేజీలు',
    );
    return '$_temp0';
  }

  @override
  String get editBothSides => 'రెండు వైపులూ';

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
      'impression': 'ముద్ర 25 × 25',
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
      'ముందు, వెనుక రెండు JPEG ఫైళ్లుగా, కంప్రెస్ చేసి, అసలు పరిమాణంలో.';

  @override
  String exportImagesHintPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count పేజీలు $count JPEG ఫైళ్లుగా, కంప్రెస్ చేసి, అసలు పరిమాణంలో.',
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
    return '$total లో 1 పేజీ · JPEG, PNG లేదా PDF';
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
      'కీలు సాఫ్ట్‌వేర్‌లో మీ PIN నుండి తయారవుతాయి. డేటా ఎన్‌క్రిప్ట్ చేయబడింది, కానీ దొంగిలించిన డేటాబేస్‌ను ఆఫ్‌లైన్‌లో ఛేదించవచ్చు. Keystore ఆధారిత బిల్డ్ ఈ ప్రమాదాన్ని తొలగిస్తుంది.';

  @override
  String get settingsHardwareKeysTitle => 'హార్డ్‌వేర్-రక్షిత కీలు';

  @override
  String get settingsHardwareKeysBody =>
      'మీ మాస్టర్ కీ ఈ పరికరం సురక్షిత హార్డ్‌వేర్‌తో, మీ PIN తో బంధించబడింది.';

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
      'dokki ఏ సర్వర్‌నూ నడపదు, ఏ డేటానూ సేకరించదు. మీరు Google Drive కనెక్ట్ చేసే వరకు ఏదీ ఈ ఫోన్ నుండి బయటకు వెళ్లదు, అప్పుడు కూడా ఎన్‌క్రిప్ట్ చేసిన రూపంలో మాత్రమే.';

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
  String get syncConnect => 'Google Drive కనెక్ట్ చేయండి';

  @override
  String get syncConnectBody =>
      'మీ సొంత Drive కి ఎన్‌క్రిప్ట్ చేసిన సింక్. ప్రతిదీ ఈ పరికరం నుండి ముందే సీల్ అయి బయటకు వెళ్తుంది — Google కి ఎన్‌క్రిప్ట్ చేసిన డేటా మాత్రమే కనిపిస్తుంది, కంటెంట్ ఎప్పుడూ కాదు.';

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
      'ఈ ఫోన్ కీలను అప్‌డేట్ చేయడానికి మీ వాల్ట్ పిన్‌ను నమోదు చేయండి. అప్పటివరకు సింక్ ఆగి ఉంటుంది.';

  @override
  String get syncNow => 'ఇప్పుడే సింక్ చేయండి';

  @override
  String get syncDisconnect => 'డిస్‌కనెక్ట్ చేయండి';

  @override
  String get syncDisconnectBody =>
      'Drive లో సీల్ చేసిన డేటా అలాగే ఉంటుంది; ఈ పరికరం సింక్ చేయడం ఆపేస్తుంది.';

  @override
  String get mergeKeysTitle => 'ఎన్‌క్రిప్షన్ కీలు అప్‌డేట్ చేయండి';

  @override
  String get mergeKeysBody =>
      'మరో పరికరం వాల్ట్ కీలను మార్చింది. మీ వాల్ట్ పిన్ Drive నుండి కొత్త కీలను తెరుస్తుంది, మీ ఫోన్ లాక్ వాటిని ఈ ఫోన్‌లో సీల్ చేస్తుంది. అప్పటివరకు ఏదీ డౌన్‌లోడ్ కాదు, మారదు.';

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
      'కొత్త మాస్టర్ కీ సృష్టించబడుతుంది, వాల్ట్ వెంటనే దానికి మారుతుంది. ఆ తర్వాత మీ ఫైళ్లు నేపథ్యంలో దానితో మళ్లీ చుట్టబడతాయి (వాటి కంటెంట్ మళ్లీ ఎన్‌క్రిప్ట్ కాదు); అది పూర్తయ్యే వరకు పాత కీ కూడా పనిచేస్తుంది. ముందుగా మీ వాల్ట్ పిన్ తనిఖీ చేయబడుతుంది.';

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
  String get scanHoldSteady =>
      'పేజీ దొరికింది. కదలకుండా పట్టుకుని షట్టర్ నొక్కండి.';

  @override
  String scanHintFor(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'photo': 'ఫోటోను ఫ్రేమ్‌లోకి తెచ్చి షట్టర్ నొక్కండి.',
      'id': 'కార్డుతో ఫ్రేమ్ నింపండి. వెనుక భాగాన్ని తర్వాత జోడించవచ్చు.',
      'signature': 'తెల్ల కాగితంపై చేసిన సంతకంతో ఫ్రేమ్ నింపండి.',
      'thumbprint': 'సిరా వేలిముద్రను దగ్గరగా, స్పష్టమైన ఫోకస్‌లో పట్టుకోండి.',
      'document': 'కెమెరాను పేజీ వైపు పెట్టండి',
      'other': 'సిద్ధమైనప్పుడు షట్టర్ నొక్కండి.',
    });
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
  String get scanKeepSteady => 'పేజీ దొరికింది. ఫోన్‌ను స్థిరంగా పట్టుకోండి.';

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
  String get searchStartHint => 'శీర్షిక లేదా వ్యక్తి పేరు టైప్ చేయండి.';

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
  String get editorNoEdges =>
      'పేజీ అంచులు కనిపించలేదు. మూలలను సెట్ చేయడానికి క్రాప్ నొక్కండి.';

  @override
  String get searchClear => 'శోధనను క్లియర్ చేయండి';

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
      'formPhoto': 'ఆన్‌లైన్ ఫారమ్ కోసం ఫోటో',
      'formSignature': 'ఆన్‌లైన్ ఫారమ్ కోసం సంతకం',
      'formThumb': 'ఆన్‌లైన్ ఫారమ్ కోసం బొటనవేలి ముద్ర',
      'formDeclaration': 'ఆన్‌లైన్ ఫారమ్ కోసం డిక్లరేషన్',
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
