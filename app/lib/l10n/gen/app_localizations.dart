import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
    Locale('kn'),
    Locale('ml'),
    Locale('mr'),
    Locale('pa'),
    Locale('ta'),
    Locale('te'),
  ];

  /// The app's name. A brand: do not translate.
  ///
  /// In en, this message translates to:
  /// **'dokki'**
  String get appTitle;

  /// Startup error title: the phone's secure hardware (Android Keystore) did not respond.
  ///
  /// In en, this message translates to:
  /// **'This phone can’t protect a vault'**
  String get bootFailureKeystoreTitle;

  /// Startup error explanation for bootFailureKeystoreTitle.
  ///
  /// In en, this message translates to:
  /// **'dokki keeps its master key in the phone’s secure hardware (Android Keystore), and this device did not answer. Rather than store your documents with weaker protection, dokki will not start. Restarting the phone sometimes helps; if it does not, this device is not supported.'**
  String get bootFailureKeystoreBody;

  /// Startup error title: the vault on the phone was created by a development build.
  ///
  /// In en, this message translates to:
  /// **'This vault came from a test build'**
  String get bootFailureDevVaultTitle;

  /// Startup error explanation for bootFailureDevVaultTitle.
  ///
  /// In en, this message translates to:
  /// **'The vault on this phone was made by a development version of dokki, which does not use the secure hardware. The released app will not open it. Clear dokki’s storage in Android settings to start fresh, or restore from your Google Drive backup with your six recovery words.'**
  String get bootFailureDevVaultBody;

  /// Startup error title for any other failure.
  ///
  /// In en, this message translates to:
  /// **'dokki couldn’t start'**
  String get bootFailureUnexpectedTitle;

  /// Startup error explanation for bootFailureUnexpectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while opening the app. Nothing in your vault has been changed. Close dokki and open it again.'**
  String get bootFailureUnexpectedBody;

  /// Settings row and picker title for choosing the app language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// Language picker option: use whatever language the phone is set to.
  ///
  /// In en, this message translates to:
  /// **'Phone’s language'**
  String get languageFollowPhone;

  /// Settings subtitle when following the phone; {language} is the resolved language's own name, e.g. हिन्दी.
  ///
  /// In en, this message translates to:
  /// **'Phone’s language ({language})'**
  String languageFollowPhoneCurrent(String language);

  /// Note under the language list, honest about translation quality.
  ///
  /// In en, this message translates to:
  /// **'Translations other than English were machine-assisted. If something reads oddly, the English wording is the reference.'**
  String get languageMachineTranslated;

  /// Tooltip on a back arrow button.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// Button that moves to the next step.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// Button that copies text to the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// Welcome screen subtitle under the app name.
  ///
  /// In en, this message translates to:
  /// **'A vault for the documents you can’t afford to lose or leak.'**
  String get onboardingTagline;

  /// Welcome screen bullet point.
  ///
  /// In en, this message translates to:
  /// **'Everything is encrypted before it touches storage.'**
  String get onboardingPointEncrypted;

  /// Welcome screen point about the encrypted Google Drive backup.
  ///
  /// In en, this message translates to:
  /// **'An encrypted backup goes to your own Google Drive.'**
  String get onboardingPointBackup;

  /// Welcome screen bullet point. 'dokki' is the app name; keep it lowercase.
  ///
  /// In en, this message translates to:
  /// **'Your keys are yours. dokki cannot read your vault.'**
  String get onboardingPointKeys;

  /// Progress note while checking Google Drive for an existing backup.
  ///
  /// In en, this message translates to:
  /// **'Looking for a backup in Google Drive…'**
  String get onboardingLookingForBackup;

  /// Main button when a backup was found in Google Drive.
  ///
  /// In en, this message translates to:
  /// **'Restore my vault'**
  String get onboardingRestoreMyVault;

  /// Main sign-in button. Follows Google's own wording for sign-in buttons.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get onboardingContinueWithGoogle;

  /// Small note under the buttons when a backup was found.
  ///
  /// In en, this message translates to:
  /// **'Your six recovery words open it; nothing else can.'**
  String get onboardingRestoreNote;

  /// Small note under the sign-in buttons. 'Ciphertext' = encrypted, unreadable data.
  ///
  /// In en, this message translates to:
  /// **'Your Google account says where the encrypted backup goes. dokki and Google both only ever see ciphertext.'**
  String get onboardingGoogleNote;

  /// Card title when a vault backup exists in the user's Google Drive.
  ///
  /// In en, this message translates to:
  /// **'Backup found'**
  String get onboardingBackupFoundTitle;

  /// Card text: which Google account and when the vault was created.
  ///
  /// In en, this message translates to:
  /// **'{account} · vault created {date}. Your six recovery words open it.'**
  String onboardingBackupFoundBody(String account, String date);

  /// Small label at the top of the restore screen.
  ///
  /// In en, this message translates to:
  /// **'Restore from Google Drive'**
  String get restoreChip;

  /// Restore screen heading.
  ///
  /// In en, this message translates to:
  /// **'Your six recovery words'**
  String get restoreWordsTitle;

  /// Restore screen explanation.
  ///
  /// In en, this message translates to:
  /// **'The words you wrote down when the vault was created. They are the only thing that can open the sealed keyring in your Drive — dokki cannot, and neither can Google.'**
  String get restoreWordsBody;

  /// Label of the text field where the recovery words are typed.
  ///
  /// In en, this message translates to:
  /// **'Six words, in order'**
  String get restoreWordsLabel;

  /// Helper under the recovery-word field: the recovery words are always English words and must not be translated.
  ///
  /// In en, this message translates to:
  /// **'The words are in English, whatever language dokki is set to.'**
  String get restoreWordsAlwaysEnglish;

  /// Restore screen: what happens after Continue.
  ///
  /// In en, this message translates to:
  /// **'Next, confirm it’s you with your phone’s fingerprint, face or screen lock.'**
  String get restoreWordsNext;

  /// Restore error: nothing to restore in that account.
  ///
  /// In en, this message translates to:
  /// **'No dokki vault was found in this Google account’s Drive.'**
  String get restoreNoVault;

  /// Restore error: the recovery words were wrong.
  ///
  /// In en, this message translates to:
  /// **'Those words did not open the vault. Check the six words and their order.'**
  String get restoreWrongWords;

  /// Progress title while restoring a vault from Google Drive.
  ///
  /// In en, this message translates to:
  /// **'Restoring from Drive…'**
  String get restoringTitle;

  /// Progress subtitle while restoring.
  ///
  /// In en, this message translates to:
  /// **'Signing in, fetching the sealed keyring, unwrapping your key.'**
  String get restoringSubtitle;

  /// Small label above the recovery words.
  ///
  /// In en, this message translates to:
  /// **'Recovery passphrase'**
  String get passphraseChip;

  /// Heading of the recovery words screen.
  ///
  /// In en, this message translates to:
  /// **'Write these six words down'**
  String get passphraseTitle;

  /// Why the recovery words matter.
  ///
  /// In en, this message translates to:
  /// **'If this phone is lost or reset, or its screen lock changes, this passphrase is the only way back into your vault. dokki cannot recover it for you.'**
  String get passphraseBody;

  /// Note under the recovery words: they are English words by design and are never translated.
  ///
  /// In en, this message translates to:
  /// **'The words are always English, whatever language dokki is in — write them exactly as shown.'**
  String get passphraseAlwaysEnglish;

  /// Confirmation after copying the recovery words. 30 s = thirty seconds.
  ///
  /// In en, this message translates to:
  /// **'Copied. The clipboard clears in 30 s.'**
  String get passphraseCopied;

  /// Checkbox the user must tick before creating the vault.
  ///
  /// In en, this message translates to:
  /// **'I’ve written these words down somewhere safe.'**
  String get passphraseWrittenDown;

  /// Button that creates the encrypted vault.
  ///
  /// In en, this message translates to:
  /// **'Create vault'**
  String get passphraseCreateVault;

  /// Error title shown to the user (InvalidAsset).
  ///
  /// In en, this message translates to:
  /// **'That didn’t work'**
  String get failureInvalidAssetTitle;

  /// Error explanation shown under the title (InvalidAsset).
  ///
  /// In en, this message translates to:
  /// **'The item couldn’t be saved as requested.'**
  String get failureInvalidAssetDetail;

  /// Error title shown to the user (CorruptFile).
  ///
  /// In en, this message translates to:
  /// **'File unreadable'**
  String get failureCorruptFileTitle;

  /// Error explanation shown under the title (CorruptFile).
  ///
  /// In en, this message translates to:
  /// **'This image’s data is damaged and can’t be opened.'**
  String get failureCorruptFileDetail;

  /// Error title shown to the user (UnsupportedFormat).
  ///
  /// In en, this message translates to:
  /// **'Unsupported image'**
  String get failureUnsupportedFormatTitle;

  /// Error explanation shown under the title (UnsupportedFormat).
  ///
  /// In en, this message translates to:
  /// **'Pick a JPEG, PNG or WebP image.'**
  String get failureUnsupportedFormatDetail;

  /// Error title shown to the user (MissingVersion).
  ///
  /// In en, this message translates to:
  /// **'Version not found'**
  String get failureMissingVersionTitle;

  /// Error explanation shown under the title (MissingVersion).
  ///
  /// In en, this message translates to:
  /// **'That version no longer exists in this vault.'**
  String get failureMissingVersionDetail;

  /// Error title shown to the user (BlobNotDownloaded).
  ///
  /// In en, this message translates to:
  /// **'Still downloading'**
  String get failureBlobNotDownloadedTitle;

  /// Error explanation shown under the title (BlobNotDownloaded).
  ///
  /// In en, this message translates to:
  /// **'This was added on another device and its file has not arrived here yet. Sync, then try again.'**
  String get failureBlobNotDownloadedDetail;

  /// Error title shown to the user (VersionNotRematerializable).
  ///
  /// In en, this message translates to:
  /// **'Can’t rebuild this version'**
  String get failureVersionNotRematerializableTitle;

  /// Error explanation shown under the title (VersionNotRematerializable).
  ///
  /// In en, this message translates to:
  /// **'Its edits included a step that can’t be replayed, so the original bytes are gone. Other versions are unaffected.'**
  String get failureVersionNotRematerializableDetail;

  /// Error title shown to the user (EntryInvariantViolated).
  ///
  /// In en, this message translates to:
  /// **'Not allowed here'**
  String get failureEntryInvariantViolatedTitle;

  /// Error explanation shown under the title (EntryInvariantViolated).
  ///
  /// In en, this message translates to:
  /// **'That change would leave the item in an invalid state.'**
  String get failureEntryInvariantViolatedDetail;

  /// Error title shown to the user (EncryptionFailed).
  ///
  /// In en, this message translates to:
  /// **'Couldn’t encrypt'**
  String get failureEncryptionFailedTitle;

  /// Error explanation shown under the title (EncryptionFailed).
  ///
  /// In en, this message translates to:
  /// **'Nothing was saved. Try again.'**
  String get failureEncryptionFailedDetail;

  /// Error title shown to the user (IntegrityFailed).
  ///
  /// In en, this message translates to:
  /// **'Integrity check failed'**
  String get failureIntegrityFailedTitle;

  /// Error explanation shown under the title (IntegrityFailed).
  ///
  /// In en, this message translates to:
  /// **'This file was modified outside dokki and will not be shown.'**
  String get failureIntegrityFailedDetail;

  /// Error title shown to the user (DecryptionFailed).
  ///
  /// In en, this message translates to:
  /// **'Couldn’t decrypt'**
  String get failureDecryptionFailedTitle;

  /// Error explanation shown under the title (DecryptionFailed).
  ///
  /// In en, this message translates to:
  /// **'The vault key can’t open this file.'**
  String get failureDecryptionFailedDetail;

  /// Error title shown to the user (VaultLocked).
  ///
  /// In en, this message translates to:
  /// **'Vault is locked'**
  String get failureVaultLockedTitle;

  /// Error explanation shown under the title (VaultLocked).
  ///
  /// In en, this message translates to:
  /// **'Unlock to continue.'**
  String get failureVaultLockedDetail;

  /// Error title shown to the user (KeystoreInvalidated).
  ///
  /// In en, this message translates to:
  /// **'Device key was reset'**
  String get failureKeystoreInvalidatedTitle;

  /// Error explanation shown under the title (KeystoreInvalidated).
  ///
  /// In en, this message translates to:
  /// **'Use your recovery passphrase to restore access.'**
  String get failureKeystoreInvalidatedDetail;

  /// Error title shown to the user (BiometricChanged).
  ///
  /// In en, this message translates to:
  /// **'Biometrics changed'**
  String get failureBiometricChangedTitle;

  /// Error explanation shown under the title (BiometricChanged).
  ///
  /// In en, this message translates to:
  /// **'This phone’s security settings changed, which removed its key for dokki. Use your recovery passphrase.'**
  String get failureBiometricChangedDetail;

  /// Error title shown to the user (NoDeviceLock).
  ///
  /// In en, this message translates to:
  /// **'Set a screen lock first'**
  String get failureNoDeviceLockTitle;

  /// Error explanation shown under the title (NoDeviceLock).
  ///
  /// In en, this message translates to:
  /// **'dokki needs a device PIN, pattern or password to protect keys.'**
  String get failureNoDeviceLockDetail;

  /// Error title shown to the user (HardwareFailure).
  ///
  /// In en, this message translates to:
  /// **'Secure hardware unavailable'**
  String get failureHardwareFailureTitle;

  /// Error explanation shown under the title (HardwareFailure).
  ///
  /// In en, this message translates to:
  /// **'This device can’t unlock the vault right now.'**
  String get failureHardwareFailureDetail;

  /// Error title shown to the user (KeyRotationFailed).
  ///
  /// In en, this message translates to:
  /// **'Key rotation didn’t finish'**
  String get failureKeyRotationFailedTitle;

  /// Error explanation shown under the title (KeyRotationFailed).
  ///
  /// In en, this message translates to:
  /// **'Your data is still readable with the previous key.'**
  String get failureKeyRotationFailedDetail;

  /// Error title shown to the user (KeyEpochUnknown).
  ///
  /// In en, this message translates to:
  /// **'Keys were rotated on another device'**
  String get failureKeyEpochUnknownTitle;

  /// Error explanation shown under the title (KeyEpochUnknown).
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN and recovery passphrase in Settings → Sync to bring this phone’s keys up to date.'**
  String get failureKeyEpochUnknownDetail;

  /// Error title shown to the user (InsufficientStorage).
  ///
  /// In en, this message translates to:
  /// **'Not enough space'**
  String get failureInsufficientStorageTitle;

  /// Error explanation shown under the title (InsufficientStorage).
  ///
  /// In en, this message translates to:
  /// **'Free up storage on this device, then try again.'**
  String get failureInsufficientStorageDetail;

  /// Error title shown to the user (StorageIo).
  ///
  /// In en, this message translates to:
  /// **'Storage error'**
  String get failureStorageIoTitle;

  /// Error explanation shown under the title (StorageIo).
  ///
  /// In en, this message translates to:
  /// **'The file couldn’t be written or read.'**
  String get failureStorageIoDetail;

  /// Error title shown to the user (Database).
  ///
  /// In en, this message translates to:
  /// **'Database error'**
  String get failureDatabaseTitle;

  /// Error explanation shown under the title (Database).
  ///
  /// In en, this message translates to:
  /// **'The change wasn’t recorded.'**
  String get failureDatabaseDetail;

  /// Error title shown to the user (MigrationFailed).
  ///
  /// In en, this message translates to:
  /// **'Upgrade failed'**
  String get failureMigrationFailedTitle;

  /// Error explanation shown under the title (MigrationFailed).
  ///
  /// In en, this message translates to:
  /// **'The vault database couldn’t be upgraded. Nothing was lost.'**
  String get failureMigrationFailedDetail;

  /// Error title shown to the user (InvalidExportDimensions).
  ///
  /// In en, this message translates to:
  /// **'Invalid export size'**
  String get failureInvalidExportDimensionsTitle;

  /// Error explanation shown under the title (InvalidExportDimensions).
  ///
  /// In en, this message translates to:
  /// **'Check the width, height and margins.'**
  String get failureInvalidExportDimensionsDetail;

  /// Error title shown to the user (SizeUnattainable).
  ///
  /// In en, this message translates to:
  /// **'Can’t reach that file size'**
  String get failureSizeUnattainableTitle;

  /// Error explanation shown under the title (SizeUnattainable).
  ///
  /// In en, this message translates to:
  /// **'Even at the lowest quality the result is larger than the limit. Allow downscaling or raise the limit.'**
  String get failureSizeUnattainableDetail;

  /// Error title shown to the user (PdfGenerationFailed).
  ///
  /// In en, this message translates to:
  /// **'PDF failed'**
  String get failurePdfGenerationFailedTitle;

  /// Error explanation shown under the title (PdfGenerationFailed).
  ///
  /// In en, this message translates to:
  /// **'One of the pages couldn’t be rendered.'**
  String get failurePdfGenerationFailedDetail;

  /// Error title shown to the user (ImageProcessingFailed).
  ///
  /// In en, this message translates to:
  /// **'Edit failed'**
  String get failureImageProcessingFailedTitle;

  /// Error explanation shown under the title (ImageProcessingFailed).
  ///
  /// In en, this message translates to:
  /// **'The image operation couldn’t be applied. Nothing was changed.'**
  String get failureImageProcessingFailedDetail;

  /// Error title shown to the user (SyncAuthRequired).
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get failureSyncAuthRequiredTitle;

  /// Error explanation shown under the title (SyncAuthRequired).
  ///
  /// In en, this message translates to:
  /// **'Google Drive access expired.'**
  String get failureSyncAuthRequiredDetail;

  /// Error title shown to the user (SyncTransport).
  ///
  /// In en, this message translates to:
  /// **'Network problem'**
  String get failureSyncTransportTitle;

  /// Error explanation shown under the title (SyncTransport).
  ///
  /// In en, this message translates to:
  /// **'Sync will resume when you’re back online.'**
  String get failureSyncTransportDetail;

  /// Error title shown to the user (CloudRateLimited).
  ///
  /// In en, this message translates to:
  /// **'Slowing down'**
  String get failureCloudRateLimitedTitle;

  /// Error explanation shown under the title (CloudRateLimited).
  ///
  /// In en, this message translates to:
  /// **'Google Drive asked us to wait. Sync will retry on its own.'**
  String get failureCloudRateLimitedDetail;

  /// Error title shown to the user (CloudQuotaExceeded).
  ///
  /// In en, this message translates to:
  /// **'Drive is full'**
  String get failureCloudQuotaExceededTitle;

  /// Error explanation shown under the title (CloudQuotaExceeded).
  ///
  /// In en, this message translates to:
  /// **'Uploads are paused until space is freed in Google Drive.'**
  String get failureCloudQuotaExceededDetail;

  /// Error title shown to the user (RemoteObjectMissing).
  ///
  /// In en, this message translates to:
  /// **'Missing in Drive'**
  String get failureRemoteObjectMissingTitle;

  /// Error explanation shown under the title (RemoteObjectMissing).
  ///
  /// In en, this message translates to:
  /// **'A synced file was deleted from Drive. It will be re-uploaded.'**
  String get failureRemoteObjectMissingDetail;

  /// Error title shown to the user (RemoteObjectTampered).
  ///
  /// In en, this message translates to:
  /// **'Drive file rejected'**
  String get failureRemoteObjectTamperedTitle;

  /// Error explanation shown under the title (RemoteObjectTampered).
  ///
  /// In en, this message translates to:
  /// **'A synced file failed its integrity check and was quarantined.'**
  String get failureRemoteObjectTamperedDetail;

  /// Error title shown to the user (VersionConflict).
  ///
  /// In en, this message translates to:
  /// **'Edited on two devices'**
  String get failureVersionConflictTitle;

  /// Error explanation shown under the title (VersionConflict).
  ///
  /// In en, this message translates to:
  /// **'Both versions were kept. Choose which one to show.'**
  String get failureVersionConflictDetail;

  /// Error title shown to the user (SyncRequiresUpgrade).
  ///
  /// In en, this message translates to:
  /// **'Update dokki'**
  String get failureSyncRequiresUpgradeTitle;

  /// Error explanation shown under the title (SyncRequiresUpgrade).
  ///
  /// In en, this message translates to:
  /// **'Another device wrote data this version can’t read yet.'**
  String get failureSyncRequiresUpgradeDetail;

  /// Error title shown to the user (Cancelled).
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get failureCancelledTitle;

  /// Error explanation shown under the title (Cancelled).
  ///
  /// In en, this message translates to:
  /// **'Nothing was changed.'**
  String get failureCancelledDetail;

  /// Error title shown to the user (Interrupted).
  ///
  /// In en, this message translates to:
  /// **'Interrupted'**
  String get failureInterruptedTitle;

  /// Error explanation shown under the title (Interrupted).
  ///
  /// In en, this message translates to:
  /// **'It will resume automatically.'**
  String get failureInterruptedDetail;

  /// Error title shown to the user (Unknown).
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get failureUnknownTitle;

  /// Error explanation shown under the title (Unknown).
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get failureUnknownDetail;

  /// A recovery passphrase that did not open the vault.
  ///
  /// In en, this message translates to:
  /// **'Wrong recovery words'**
  String get failureWrongPassphraseTitle;

  /// Short button label on an error message.
  ///
  /// In en, this message translates to:
  /// **'Choose another'**
  String get failureActionChooseAnother;

  /// Short button label on an error message.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get failureActionRetry;

  /// Short button label on an error message.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get failureActionUnlock;

  /// Short button label on an error message.
  ///
  /// In en, this message translates to:
  /// **'Recover'**
  String get failureActionRecover;

  /// Short button label on an error message.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get failureActionOpenSettings;

  /// Short button label on an error message.
  ///
  /// In en, this message translates to:
  /// **'Free up space'**
  String get failureActionFreeUpSpace;

  /// Short button label on an error message.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get failureActionSignIn;

  /// Short button label on an error message.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get failureActionReview;

  /// An error in a one-line snackbar: title, dash, explanation.
  ///
  /// In en, this message translates to:
  /// **'{title} — {detail}'**
  String failureSnack(String title, String detail);

  /// Name of one kind of item in the vault. ID = identity card. Keep each short: it appears on small badges.
  ///
  /// In en, this message translates to:
  /// **'{type, select, photo{Photo} id{ID} signature{Signature} thumbprint{Thumbprint} document{Document} other{Item}}'**
  String entryTypeName(String type);

  /// Plural name of a kind of item; used on filter chips.
  ///
  /// In en, this message translates to:
  /// **'{type, select, photo{Photos} id{IDs} signature{Signatures} thumbprint{Thumbprints} document{Documents} other{Items}}'**
  String entryTypePlural(String type);

  /// One line explaining each kind of item, shown when adding one.
  ///
  /// In en, this message translates to:
  /// **'{type, select, photo{A passport photo, a headshot, anything single-image.} id{Front and back of a card, edited together.} signature{Your signature on white, ready to place on forms.} thumbprint{Ink your thumb, press it on plain white paper, then photograph it from straight above in good light. dokki cleans it up into a crisp impression.} document{Multi-page: add pages, reorder, export as one PDF later.} other{}}'**
  String entryTypeHint(String type);

  /// Shown in place of a title the user has not given.
  ///
  /// In en, this message translates to:
  /// **'{type, select, photo{Untitled photo} id{Untitled ID} signature{Untitled signature} thumbprint{Untitled thumbprint} document{Untitled document} other{Untitled}}'**
  String entryUntitled(String type);

  /// Small badge on a document's card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String entryPageCount(int count);

  /// Small badge on an ID card's card (front and back).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 side} other{{count} sides}}'**
  String entrySideCount(int count);

  /// Tooltip: lock the vault immediately.
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get homeLockNow;

  /// Tooltip and screen title for the app settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeSettings;

  /// Home screen when nothing has been added yet.
  ///
  /// In en, this message translates to:
  /// **'Your vault is empty'**
  String get homeEmptyTitle;

  /// Home screen when nothing has been added yet.
  ///
  /// In en, this message translates to:
  /// **'Add a photo, an ID, a signature, a thumbprint or a document. Everything is encrypted the moment it arrives.'**
  String get homeEmptyMessage;

  /// Home screen filtered to one kind with nothing in it.
  ///
  /// In en, this message translates to:
  /// **'{type, select, photo{No photos yet} id{No IDs yet} signature{No signatures yet} thumbprint{No thumbprints yet} document{No documents yet} other{Nothing yet}}'**
  String homeEmptyFiltered(String type);

  /// Button to add a new item to the vault.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get homeAdd;

  /// Search found nothing.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get homeNoMatches;

  /// Search found nothing.
  ///
  /// In en, this message translates to:
  /// **'Try a different search.'**
  String get homeNoMatchesMessage;

  /// Placeholder in the search box.
  ///
  /// In en, this message translates to:
  /// **'Search titles'**
  String get homeSearchHint;

  /// Filter chip that shows every kind of item.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeFilterAll;

  /// Tooltip: clear the text field.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// Button to try a failed action again.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// Title of the sheet for adding a new item.
  ///
  /// In en, this message translates to:
  /// **'Add to vault'**
  String get addSheetTitle;

  /// Progress while a picked image is encrypted and stored.
  ///
  /// In en, this message translates to:
  /// **'Encrypting and saving…'**
  String get addSheetSaving;

  /// Take a new picture with the camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get sourceCamera;

  /// Pick an existing picture from the phone's gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get sourceGallery;

  /// Small reassurance label at the bottom of the lock screen.
  ///
  /// In en, this message translates to:
  /// **'Encrypted on this device'**
  String get unlockEncryptedChip;

  /// Unlock screen title.
  ///
  /// In en, this message translates to:
  /// **'dokki is locked'**
  String get unlockTitle;

  /// The one button on the unlock screen; opens the phone's own authentication prompt.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlockButton;

  /// Title of the system authentication prompt.
  ///
  /// In en, this message translates to:
  /// **'Unlock dokki'**
  String get unlockPromptTitle;

  /// Subtitle of the system authentication prompt.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint, face or screen lock'**
  String get unlockPromptSubtitle;

  /// The phone removed dokki's hardware key (screen lock changed); asks for the recovery words.
  ///
  /// In en, this message translates to:
  /// **'This phone’s screen lock changed, so its key for dokki was removed. Enter your six recovery words to set it up again.'**
  String get unlockKeyInvalidated;

  /// Lock screen subtitle after the user locked the vault ("until you do" = until you enter your PIN).
  ///
  /// In en, this message translates to:
  /// **'Your documents stay sealed until you unlock with your fingerprint, face or screen lock.'**
  String get unlockReasonUser;

  /// Lock screen subtitle after the phone's screen turned off.
  ///
  /// In en, this message translates to:
  /// **'Locked when the screen turned off.'**
  String get unlockReasonPlatform;

  /// Progress after a correct PIN, while the encrypted database opens.
  ///
  /// In en, this message translates to:
  /// **'Opening your vault…'**
  String get openingVault;

  /// Button after the vault failed to open.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get openingTryAgain;

  /// Button that locks the vault again.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get openingLock;

  /// Relative time: less than a minute ago.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// Relative time in minutes; keep it short.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 min ago} other{{count} min ago}}'**
  String timeMinutesAgo(int count);

  /// Relative time in hours; keep it short.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 h ago} other{{count} h ago}}'**
  String timeHoursAgo(int count);

  /// Relative time: one day ago.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get timeYesterday;

  /// Relative time in days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String timeDaysAgo(int count);

  /// Button that dismisses a dialog without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Button or menu item that deletes something.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// Tooltip/button: open the share sheet.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get commonShare;

  /// Copy the exported file into the phone's Downloads folder.
  ///
  /// In en, this message translates to:
  /// **'Save to Downloads'**
  String get commonSaveToDownloads;

  /// Title of the sheet asking camera or gallery for new document pages.
  ///
  /// In en, this message translates to:
  /// **'Add pages'**
  String get detailAddPages;

  /// Title of the sheet asking camera or gallery for the back of an ID card.
  ///
  /// In en, this message translates to:
  /// **'Add the back'**
  String get detailAddTheBack;

  /// Confirmation after adding document pages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Page added.} other{{count} pages added.}}'**
  String detailPagesAdded(int count);

  /// Confirmation after adding the back of an ID card.
  ///
  /// In en, this message translates to:
  /// **'Back added.'**
  String get detailBackAdded;

  /// Confirmation dialog title.
  ///
  /// In en, this message translates to:
  /// **'Remove this page?'**
  String get detailRemovePageTitle;

  /// Confirmation dialog text.
  ///
  /// In en, this message translates to:
  /// **'It goes to the vault’s trash and is purged after 180 days.'**
  String get detailRemovePageBody;

  /// Button/action that removes a page or the ID back.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get detailRemove;

  /// Confirmation dialog title before deleting a whole item.
  ///
  /// In en, this message translates to:
  /// **'{type, select, photo{Delete this photo?} id{Delete this ID?} signature{Delete this signature?} thumbprint{Delete this thumbprint?} document{Delete this document?} other{Delete this item?}}'**
  String detailDeleteTitle(String type);

  /// Confirmation dialog text before deleting a whole item.
  ///
  /// In en, this message translates to:
  /// **'It disappears from the vault now and is purged for good after 180 days, so an offline device can still catch up.'**
  String get detailDeleteBody;

  /// Shown when opening an item that was deleted.
  ///
  /// In en, this message translates to:
  /// **'This item was deleted'**
  String get detailDeletedTitle;

  /// Shown when opening an item that was deleted.
  ///
  /// In en, this message translates to:
  /// **'It is no longer in the vault.'**
  String get detailDeletedMessage;

  /// Tooltip: edit the title and tags.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get detailEditDetails;

  /// Action button: open the image editor.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get detailActionEdit;

  /// Action button: list of earlier versions of the image.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get detailActionHistory;

  /// Action button: make a file to share or print.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get detailActionExport;

  /// Action button on a document.
  ///
  /// In en, this message translates to:
  /// **'Add page'**
  String get detailActionAddPage;

  /// Action button on an ID card: add the back side.
  ///
  /// In en, this message translates to:
  /// **'Add back'**
  String get detailActionAddBack;

  /// Section heading.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailSectionDetails;

  /// Section heading above a document's page strip.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get detailSectionPages;

  /// Section heading above past exports.
  ///
  /// In en, this message translates to:
  /// **'Recent exports'**
  String get detailSectionRecentExports;

  /// When the item was created and last changed; values are relative times like 'Just now'.
  ///
  /// In en, this message translates to:
  /// **'Added {added} · Updated {updated}'**
  String detailAddedUpdated(String added, String updated);

  /// The front side of an ID card.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get slotFront;

  /// The back side of an ID card.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get slotBack;

  /// Which page of a document.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String slotPageOf(int page, int total);

  /// State of an export that did not succeed, shown in lowercase in a list row.
  ///
  /// In en, this message translates to:
  /// **'{status, select, CANCELLED{cancelled} FAILED{failed} other{}}'**
  String exportStatus(String status);

  /// Tooltip: run the same export again.
  ///
  /// In en, this message translates to:
  /// **'Export again'**
  String get exportAgain;

  /// How long an exported file is kept; part of a list row, lowercase.
  ///
  /// In en, this message translates to:
  /// **'kept until today'**
  String get exportKeptUntilToday;

  /// How long an exported file is kept; part of a list row, lowercase.
  ///
  /// In en, this message translates to:
  /// **'kept until tomorrow'**
  String get exportKeptUntilTomorrow;

  /// How long an exported file is kept; part of a list row, lowercase.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{kept for {count} more days}}'**
  String exportKeptForDays(int count);

  /// Paper size names. A4/A5/Letter/Legal are standard names; translate only if your language uses other names.
  ///
  /// In en, this message translates to:
  /// **'{paper, select, A5{A5} LETTER{Letter} LEGAL{Legal} CUSTOM{Custom size} other{A4}}'**
  String exportPaperName(String paper);

  /// What a past PDF export was. {paper} is a paper name like A4.
  ///
  /// In en, this message translates to:
  /// **'{layout, select, sideBySide{{paper} PDF, side by side} vertical{{paper} PDF, stacked} grid{{paper} PDF, 4 per page} flow{{paper} PDF, card size} tile{{paper} PDF, print sheet} other{{paper} PDF}}'**
  String exportPurposePdf(String layout, String paper);

  /// A past export made with an older 'lossless PNG' setting.
  ///
  /// In en, this message translates to:
  /// **'Lossless PNG'**
  String get exportPurposeLossless;

  /// A past export made small for email; {size} is like '200 KB'.
  ///
  /// In en, this message translates to:
  /// **'Email-friendly (≈{size})'**
  String exportPurposeEmail(String size);

  /// Export setting: the image at its best quality.
  ///
  /// In en, this message translates to:
  /// **'Full quality'**
  String get presetFullQuality;

  /// Export setting: a PDF on A4 paper, ready to print.
  ///
  /// In en, this message translates to:
  /// **'A4 PDF (print-ready)'**
  String get presetA4Pdf;

  /// Note after an export.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t get within 10% of the requested size; this is the closest.'**
  String get warnTargetSizeMissed;

  /// Note after an export: the lowest allowed quality was used.
  ///
  /// In en, this message translates to:
  /// **'Compressed to the quality floor to get here.'**
  String get warnQualityFloorReached;

  /// Note after an export.
  ///
  /// In en, this message translates to:
  /// **'Larger than the original — it was upscaled.'**
  String get warnUpscaledBeyondSource;

  /// Note after an export.
  ///
  /// In en, this message translates to:
  /// **'This version was rebuilt from its edit history first.'**
  String get warnSourceEvicted;

  /// Note after an export.
  ///
  /// In en, this message translates to:
  /// **'The aspect ratio was changed to fit.'**
  String get warnAspectRatioAdjusted;

  /// Note after an export.
  ///
  /// In en, this message translates to:
  /// **'The exact version was gone; the current one was used instead.'**
  String get warnSourceChanged;

  /// Note after an export: may print blurry at that size.
  ///
  /// In en, this message translates to:
  /// **'Lower than print resolution for that size.'**
  String get warnSuboptimalDpi;

  /// Note after an export: the file size limit won over the requested pixel size.
  ///
  /// In en, this message translates to:
  /// **'Scaled down to fit the size you set — same shape, fewer pixels.'**
  String get warnDimensionsReducedForSize;

  /// Note after an export.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach the minimum size you set; this is the largest the source supports.'**
  String get warnBelowMinimumSize;

  /// Button that saves changes.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Tooltip on a close (X) button.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// Button that undoes all adjustments in an editor.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get commonReset;

  /// Title of the image editor.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editTitle;

  /// Tooltip: undo the last edit.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get editUndo;

  /// Shown when the edited preview could not be drawn.
  ///
  /// In en, this message translates to:
  /// **'Preview unavailable'**
  String get editPreviewUnavailable;

  /// Editor note before any edit is made.
  ///
  /// In en, this message translates to:
  /// **'Edits show here first. Nothing changes until you save.'**
  String get editHintIdle;

  /// Editor note once there are unsaved edits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 edit pending. Save makes one new version; the current one stays in history.} other{{count} edits pending. Save makes one new version; the current one stays in history.}}'**
  String editHintPending(int count);

  /// Editor tool: find the document's edges and make it flat and rectangular.
  ///
  /// In en, this message translates to:
  /// **'Straighten'**
  String get editToolStraighten;

  /// Editor tool: cut the image to a rectangle.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get editToolCrop;

  /// Editor tool: turn the image 90 degrees.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get editToolRotate;

  /// Editor tool: smooth out camera grain.
  ///
  /// In en, this message translates to:
  /// **'Reduce noise'**
  String get editToolReduceNoise;

  /// Editor tool: scanner-style looks for documents.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get editToolFilter;

  /// Editor tool (photos): replace the background behind a person with a plain colour.
  ///
  /// In en, this message translates to:
  /// **'Backdrop'**
  String get editToolBackdrop;

  /// Explanation in the reduce-noise panel.
  ///
  /// In en, this message translates to:
  /// **'Smooths sensor grain while keeping edges and text sharp.'**
  String get editDenoiseSubtitle;

  /// How strongly to reduce noise.
  ///
  /// In en, this message translates to:
  /// **'{strength, select, light{Light} medium{Medium} strong{Strong} other{}}'**
  String denoiseStrength(String strength);

  /// Explanation in the filter panel before a filter is picked.
  ///
  /// In en, this message translates to:
  /// **'The looks document scanners use.'**
  String get editFilterSubtitle;

  /// Button in the filter panel.
  ///
  /// In en, this message translates to:
  /// **'Apply filter'**
  String get editApplyFilter;

  /// Scanner-style filter names.
  ///
  /// In en, this message translates to:
  /// **'{filter, select, magicColor{Magic color} lighten{Lighten} grayscale{Grayscale} blackAndWhite{Black & white} thumbImpression{Thumb impression} other{}}'**
  String filterName(String filter);

  /// One line describing each filter.
  ///
  /// In en, this message translates to:
  /// **'{filter, select, magicColor{Brighter, punchier colours and sharper text.} lighten{Lifts a dim photo of a page.} grayscale{Drops the colour, keeps the shading.} blackAndWhite{Crisp black on white, like a fax.} thumbImpression{Dark ridges on pure white, cropped square around the print.} other{}}'**
  String filterHint(String filter);

  /// Explanation in the backdrop panel.
  ///
  /// In en, this message translates to:
  /// **'Finds the person, removes everything behind them and paints the colour you pick in its place — a cluttered room goes too. Runs on the phone; the photo is not uploaded anywhere.'**
  String get editBackdropSubtitle;

  /// Background colours for passport-style photos.
  ///
  /// In en, this message translates to:
  /// **'{color, select, lightBlue{Light blue} white{White} offWhite{Off-white} grey{Grey} red{Red} other{}}'**
  String backdropColor(String color);

  /// Button in the backdrop panel.
  ///
  /// In en, this message translates to:
  /// **'Replace background'**
  String get editReplaceBackground;

  /// Label of a pending edit in the editor's list.
  ///
  /// In en, this message translates to:
  /// **'Rotated'**
  String get editChipRotated;

  /// Label of a pending edit in the editor's list.
  ///
  /// In en, this message translates to:
  /// **'Cropped'**
  String get editChipCropped;

  /// Label of a pending edit in the editor's list.
  ///
  /// In en, this message translates to:
  /// **'Straightened'**
  String get editChipStraightened;

  /// Label of a pending noise-reduction edit.
  ///
  /// In en, this message translates to:
  /// **'{strength, select, light{Denoised (light)} medium{Denoised (medium)} strong{Denoised (strong)} other{Denoised}}'**
  String editChipDenoised(String strength);

  /// Label of a pending backdrop edit; {color} is a colour name like 'Light blue'.
  ///
  /// In en, this message translates to:
  /// **'Backdrop: {color}'**
  String editChipBackdrop(String color);

  /// Progress while saving an edit.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get editSaving;

  /// Progress while saving the same edit to several pages.
  ///
  /// In en, this message translates to:
  /// **'Saving {done} of {total}…'**
  String editSavingOf(int done, int total);

  /// Confirmation after saving an edit.
  ///
  /// In en, this message translates to:
  /// **'Saved. The previous version is kept in history.'**
  String get editSavedOne;

  /// Confirmation after applying an edit to every page.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Saved to all {count} pages. The previous versions are kept in history.}}'**
  String editSavedAllPages(int count);

  /// Confirmation after applying an edit to both sides of an ID.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Saved to all {count} sides. The previous versions are kept in history.}}'**
  String editSavedAllSides(int count);

  /// Partial success applying an edit to pages; {reason} is a short error title.
  ///
  /// In en, this message translates to:
  /// **'Saved to {done} of {total} pages; {failed} could not take it ({reason}).'**
  String editSavedSomePages(int done, int total, int failed, String reason);

  /// Partial success applying an edit to ID sides; {reason} is a short error title.
  ///
  /// In en, this message translates to:
  /// **'Saved to {done} of {total} sides; {failed} could not take it ({reason}).'**
  String editSavedSomeSides(int done, int total, int failed, String reason);

  /// Dialog after editing one page of a document.
  ///
  /// In en, this message translates to:
  /// **'Apply to all pages?'**
  String get editApplyAllPagesTitle;

  /// Dialog text.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{The same edits become a new version of each of the {count} pages.}}'**
  String editApplyAllPagesBody(int count);

  /// Dialog after editing one side of an ID card.
  ///
  /// In en, this message translates to:
  /// **'Apply to both sides?'**
  String get editApplyBothSidesTitle;

  /// Dialog text.
  ///
  /// In en, this message translates to:
  /// **'The same edits become a new version of the other side too.'**
  String get editApplyBothSidesBody;

  /// Dialog button.
  ///
  /// In en, this message translates to:
  /// **'This page only'**
  String get editThisPageOnly;

  /// Dialog button.
  ///
  /// In en, this message translates to:
  /// **'This side only'**
  String get editThisSideOnly;

  /// Dialog button.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{All {count} pages}}'**
  String editAllPages(int count);

  /// Dialog button.
  ///
  /// In en, this message translates to:
  /// **'Both sides'**
  String get editBothSides;

  /// Dialog when closing the editor with unsaved edits.
  ///
  /// In en, this message translates to:
  /// **'Discard the edits?'**
  String get editDiscardTitle;

  /// Dialog text.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been saved yet.'**
  String get editDiscardBody;

  /// Dialog button: stay in the editor.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get editKeepEditing;

  /// Dialog button: throw away the unsaved edits.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get editDiscard;

  /// Crop shape chip: any rectangle, no fixed shape.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get cropFree;

  /// Crop editor instruction.
  ///
  /// In en, this message translates to:
  /// **'Drag the corners, or pick a shape to lock it.'**
  String get cropHint;

  /// Crop shape chip.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get cropSquare;

  /// Crop shape chip: the proportions of an A4 sheet.
  ///
  /// In en, this message translates to:
  /// **'A4 page'**
  String get cropA4Page;

  /// Common print sizes; keep every number and unit exactly as written (mm unless 'in').
  ///
  /// In en, this message translates to:
  /// **'{id, select, passport{Passport 35 × 45} stamp{Stamp 20 × 25} visa{Visa 2 × 2 in} square{Square 1:1} postcard{Postcard 4 × 6 in} formBox{Form box 35 × 15} wide{Wide 50 × 20} cheque{Cheque 60 × 15} impression{Impression 25 × 25} small{Small 20 × 20} box{Box 35 × 35} card{Card 85.6 × 54} halfCard{Half card 43 × 54} other{}}'**
  String printSizeName(String id);

  /// Title of the editor for a document's four corners.
  ///
  /// In en, this message translates to:
  /// **'Adjust corners'**
  String get cornerTitle;

  /// Button: find the corners automatically.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get cornerAuto;

  /// Error when the four corners form a crossed shape.
  ///
  /// In en, this message translates to:
  /// **'The corners must not cross: keep the shape convex.'**
  String get cornerNotConvex;

  /// When automatic edge detection found nothing.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t find the edges automatically — drag the corners onto the document.'**
  String get cornerNothingFound;

  /// Corner editor instruction.
  ///
  /// In en, this message translates to:
  /// **'Drag the corners onto the document’s edges.'**
  String get cornerDrag;

  /// Explanation at the top of the version history.
  ///
  /// In en, this message translates to:
  /// **'The original is kept forever. Recent edits keep their pixels; older ones keep their recipe and are rebuilt on demand.'**
  String get historyExplain;

  /// The first, unedited version.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get historyOriginal;

  /// Status of a version whose file is still coming from Google Drive.
  ///
  /// In en, this message translates to:
  /// **'Downloading from Drive'**
  String get historyDownloading;

  /// Status of an old version whose file is recreated from its edits when needed.
  ///
  /// In en, this message translates to:
  /// **'Rebuilds on demand'**
  String get historyRebuilds;

  /// Status of a version whose file cannot be recreated.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get historyUnavailable;

  /// Marks the version currently shown.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get historyCurrent;

  /// Name of one step in an edit, listed in the version history.
  ///
  /// In en, this message translates to:
  /// **'{op, select, crop{Crop} perspective{Straighten} rotate{Rotate} brightness{Brightness} contrast{Contrast} exposure{Exposure} sharpen{Sharpen} denoise{Reduce noise} resize{Resize} filter{Filter} background{Backdrop} other{Edit}}'**
  String opName(String op);

  /// Text field label: the item's name.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get detailsFieldTitle;

  /// Text field label: a free-text note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get detailsFieldNote;

  /// Text field label: comma-separated keywords.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get detailsFieldTags;

  /// Helper under the tags field.
  ///
  /// In en, this message translates to:
  /// **'Separate with commas'**
  String get detailsTagsHelper;

  /// Button that closes a finished flow.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// Error when the phone has no Downloads folder to save into.
  ///
  /// In en, this message translates to:
  /// **'This device has no Downloads folder.'**
  String get downloadsUnavailable;

  /// Confirmation; {name} is the saved file's name.
  ///
  /// In en, this message translates to:
  /// **'Saved to Downloads: {name}'**
  String downloadsSaved(String name);

  /// Ways to set an exported image's size.
  ///
  /// In en, this message translates to:
  /// **'{mode, select, source{Original size} common{Common sizes} pixels{Pixels} cm{Centimeters} inch{Inches} ratio{Ratio} other{}}'**
  String dimensionMode(String mode);

  /// Named width:height shapes; keep the ratio numbers as written.
  ///
  /// In en, this message translates to:
  /// **'{id, select, square{Square 1:1} portrait34{Portrait 3:4} landscape43{Landscape 4:3} portrait23{Portrait 2:3} widescreen916{Widescreen 9:16} passport{Passport photo} other{}}'**
  String ratioPreset(String id);

  /// Title of the export sheet.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportTitle;

  /// Reminder under the export title: an exported file is not encrypted.
  ///
  /// In en, this message translates to:
  /// **'The file leaves the vault when you share it.'**
  String get exportSubtitle;

  /// Switch: keep an encrypted copy of the export to share again later.
  ///
  /// In en, this message translates to:
  /// **'Keep the file for 7 days'**
  String get exportKeepTitle;

  /// Explanation under exportKeepTitle.
  ///
  /// In en, this message translates to:
  /// **'Share it again from the history without re-exporting. It stays encrypted in the vault.'**
  String get exportKeepSubtitle;

  /// Page picker: nothing selected.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one page.'**
  String get exportPagesNone;

  /// Page picker summary: one page chosen, any format possible.
  ///
  /// In en, this message translates to:
  /// **'1 of {total} pages · JPEG, PNG or PDF'**
  String exportPagesOne(int total);

  /// Page picker summary: several pages chosen, so the export is a PDF.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} pages · PDF'**
  String exportPagesSome(int count, int total);

  /// Label above the page picker.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get exportPages;

  /// Chip that selects every page.
  ///
  /// In en, this message translates to:
  /// **'All pages'**
  String get exportAllPages;

  /// Label: paper size.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get exportPaper;

  /// Label: page orientation.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get exportLayout;

  /// Page orientation: tall.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get exportPortrait;

  /// Page orientation: wide.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get exportLandscape;

  /// Label: how many images on each sheet.
  ///
  /// In en, this message translates to:
  /// **'Per page'**
  String get exportPerPage;

  /// Per-page option for IDs: both sides at real card size.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get exportPerPageCard;

  /// Per-page option: two images next to each other. Keep it very short.
  ///
  /// In en, this message translates to:
  /// **'2 side'**
  String get exportPerPageSide;

  /// Per-page option: two images one above the other. Keep it very short.
  ///
  /// In en, this message translates to:
  /// **'2 stack'**
  String get exportPerPageStack;

  /// Print preview note; {size} is like '35 × 45 mm'.
  ///
  /// In en, this message translates to:
  /// **'Each copy prints {size}.'**
  String exportEachCopyPrints(String size);

  /// Print preview note when the image's shape differs from the chosen size.
  ///
  /// In en, this message translates to:
  /// **'At this image’s shape each copy prints {width} × {height} mm. Crop to {name} in Edit for an exact fit.'**
  String exportCopyPrintsAtShape(int width, int height, String name);

  /// Label: the physical size each copy is printed at.
  ///
  /// In en, this message translates to:
  /// **'Print size'**
  String get exportPrintSize;

  /// Print-size option: stretch to the page instead of a fixed size.
  ///
  /// In en, this message translates to:
  /// **'Fit page'**
  String get exportFitPage;

  /// Label: how many copies on the sheet.
  ///
  /// In en, this message translates to:
  /// **'Copies'**
  String get exportCopies;

  /// Label: the exported image's pixel size.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get exportDimensions;

  /// Dimension control: no common size chosen yet.
  ///
  /// In en, this message translates to:
  /// **'Pick a size.'**
  String get exportPickSize;

  /// What a common size means in pixels.
  ///
  /// In en, this message translates to:
  /// **'{size} at {dpi} dpi — {width} × {height} px.'**
  String exportSizeAtDpi(String size, int dpi, int width, int height);

  /// Field label: length of the longer side in pixels.
  ///
  /// In en, this message translates to:
  /// **'Long edge (px)'**
  String get exportLongEdge;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get exportWidth;

  /// Field label.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get exportHeight;

  /// Field label: dots per inch. Usually left as DPI.
  ///
  /// In en, this message translates to:
  /// **'DPI'**
  String get exportDpi;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Enter a width or a height (or both).'**
  String get exportNeedWidthOrHeight;

  /// Label: smallest and largest allowed file size.
  ///
  /// In en, this message translates to:
  /// **'Size range'**
  String get exportSizeRange;

  /// Field label: smallest file size in kilobytes.
  ///
  /// In en, this message translates to:
  /// **'Min (KB)'**
  String get exportMinKb;

  /// Placeholder: no minimum size.
  ///
  /// In en, this message translates to:
  /// **'No floor'**
  String get exportNoFloor;

  /// Field label: largest file size in kilobytes.
  ///
  /// In en, this message translates to:
  /// **'Max (KB)'**
  String get exportMaxKb;

  /// Placeholder: no maximum size.
  ///
  /// In en, this message translates to:
  /// **'No ceiling'**
  String get exportNoCeiling;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'The minimum must not be larger than the maximum.'**
  String get exportRangeInvalid;

  /// Note under a filled-in size range.
  ///
  /// In en, this message translates to:
  /// **'Best effort: compression may land a little outside this range if the content can’t reach it exactly.'**
  String get exportRangeBestEffort;

  /// Switch: print a line of text under each printed photo.
  ///
  /// In en, this message translates to:
  /// **'Footer under the photo'**
  String get footerTitle;

  /// Explanation under footerTitle.
  ///
  /// In en, this message translates to:
  /// **'Printed in the band below each copy, the way a form asks for it.'**
  String get footerSubtitle;

  /// Field label: the name printed under the photo.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get footerName;

  /// Placeholder in the footer name field.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for the date alone'**
  String get footerNameHint;

  /// Switch: also print today's date in the footer.
  ///
  /// In en, this message translates to:
  /// **'Add today’s date'**
  String get footerAddDate;

  /// Explanation of where the footer goes.
  ///
  /// In en, this message translates to:
  /// **'The line sits in a 6 mm band under the picture; the picture keeps the print size you chose.'**
  String get footerBandNote;

  /// Validation: the PDF font cannot print other scripts, so the footer name must be typed in English (Latin) letters.
  ///
  /// In en, this message translates to:
  /// **'The printed footer uses Latin letters only. Type the name in English letters (A–Z) so it prints correctly.'**
  String get footerLatinOnly;

  /// Export presets.
  ///
  /// In en, this message translates to:
  /// **'{id, select, full{Full quality} a4pdf{A4 PDF (print-ready)} other{}}'**
  String presetName(String id);

  /// One line under each export preset.
  ///
  /// In en, this message translates to:
  /// **'{id, select, a4pdf{One A4 page per scan; an ID lands front and back at card size, like a photocopy.} other{Best for printing and records.}}'**
  String presetHint(String id);

  /// Title while an export runs.
  ///
  /// In en, this message translates to:
  /// **'Exporting'**
  String get exportExporting;

  /// Title when an export has finished.
  ///
  /// In en, this message translates to:
  /// **'Ready to share'**
  String get exportReadyTitle;

  /// Warning chip on a finished export.
  ///
  /// In en, this message translates to:
  /// **'Leaves the vault unencrypted when shared'**
  String get exportLeavesUnencrypted;

  /// Chip on a finished export that is kept.
  ///
  /// In en, this message translates to:
  /// **'Kept for 7 days'**
  String get exportKeptSevenDays;

  /// Progress message while exporting (one of seven steps, in order).
  ///
  /// In en, this message translates to:
  /// **'Checking the request…'**
  String get exportStageChecking;

  /// Progress message while exporting (one of seven steps, in order).
  ///
  /// In en, this message translates to:
  /// **'Finding the pages…'**
  String get exportStagePages;

  /// Progress message while exporting (one of seven steps, in order).
  ///
  /// In en, this message translates to:
  /// **'Decrypting and preparing…'**
  String get exportStagePreparing;

  /// Progress message while exporting (one of seven steps, in order).
  ///
  /// In en, this message translates to:
  /// **'Finding the right size…'**
  String get exportStageSizing;

  /// Progress message while exporting (one of seven steps, in order).
  ///
  /// In en, this message translates to:
  /// **'Encoding…'**
  String get exportStageEncoding;

  /// Progress message while exporting (one of seven steps, in order).
  ///
  /// In en, this message translates to:
  /// **'Sealing the result…'**
  String get exportStageSealing;

  /// Progress message while exporting (one of seven steps, in order).
  ///
  /// In en, this message translates to:
  /// **'Recording…'**
  String get exportStageRecording;

  /// Settings section heading.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// Warning when the phone looks rooted or tampered with; {signals} is a list of technical signal names.
  ///
  /// In en, this message translates to:
  /// **'This device shows signs of being modified ({signals}). An unlocked vault on a compromised device cannot be protected.'**
  String settingsModifiedDevice(String signals);

  /// Shown only on development builds.
  ///
  /// In en, this message translates to:
  /// **'Development build: software keys'**
  String get settingsDevKeysTitle;

  /// Shown only on development builds.
  ///
  /// In en, this message translates to:
  /// **'Keys are derived from your PIN in software. Data is encrypted at rest, but a stolen database could be brute-forced offline. The Keystore-backed build removes this.'**
  String get settingsDevKeysBody;

  /// Card title: the vault key is protected by the phone's secure hardware.
  ///
  /// In en, this message translates to:
  /// **'Hardware-backed keys'**
  String get settingsHardwareKeysTitle;

  /// Card text.
  ///
  /// In en, this message translates to:
  /// **'Your master key is bound to this device’s secure hardware and your PIN.'**
  String get settingsHardwareKeysBody;

  /// Settings row title.
  ///
  /// In en, this message translates to:
  /// **'Auto-lock'**
  String get settingsAutoLock;

  /// When the vault locks itself.
  ///
  /// In en, this message translates to:
  /// **'Locks when your phone’s screen turns off'**
  String get settingsAutoLockScreenOff;

  /// Settings row title and sheet title.
  ///
  /// In en, this message translates to:
  /// **'Rotate encryption keys'**
  String get settingsRotateKeys;

  /// Settings row subtitle.
  ///
  /// In en, this message translates to:
  /// **'New master key; every file is re-wrapped to it'**
  String get settingsRotateKeysIdle;

  /// Progress while files are moved to a new key.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Re-wrapping files to the new key: {count} left. The vault stays usable meanwhile.}}'**
  String settingsRotateKeysRunning(int count);

  /// Settings row: lock the vault.
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get settingsLockNow;

  /// Settings section heading and row title.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get settingsStorage;

  /// Settings section heading.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// Short identifier of this phone in the vault.
  ///
  /// In en, this message translates to:
  /// **'Device {id}'**
  String settingsDevice(String id);

  /// Settings row that opens the list of third-party licenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get settingsLicenses;

  /// Short privacy statement in the About section.
  ///
  /// In en, this message translates to:
  /// **'dokki runs no server and collects no data. Nothing leaves this phone unless you connect Google Drive, and then only encrypted.'**
  String get settingsPrivacyNote;

  /// While storage use is being calculated.
  ///
  /// In en, this message translates to:
  /// **'Measuring…'**
  String get storageMeasuring;

  /// Card title.
  ///
  /// In en, this message translates to:
  /// **'Vault storage'**
  String get storageVault;

  /// Space used by each kind of data; values are like '12.3 MB'.
  ///
  /// In en, this message translates to:
  /// **'Documents {documents} · thumbnails {thumbnails} · exports {exports} · sync {sync}'**
  String storageBreakdown(
    String documents,
    String thumbnails,
    String exports,
    String sync,
  );

  /// Total space used.
  ///
  /// In en, this message translates to:
  /// **'Total {total}'**
  String storageTotal(String total);

  /// Total space used and free space left on the phone.
  ///
  /// In en, this message translates to:
  /// **'Total {total} · {free} free'**
  String storageTotalFree(String total, String free);

  /// Warning when the phone is almost out of space.
  ///
  /// In en, this message translates to:
  /// **'Storage is nearly full. Thumbnails shrink first; new imports pause until there is room.'**
  String get storageNearlyFull;

  /// Settings section heading for Google Drive backup.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// Settings row: start backing up to Google Drive.
  ///
  /// In en, this message translates to:
  /// **'Connect Google Drive'**
  String get syncConnect;

  /// Explanation under syncConnect.
  ///
  /// In en, this message translates to:
  /// **'Encrypted sync to your own Drive. Everything leaves this device already sealed — Google sees ciphertext, never content.'**
  String get syncConnectBody;

  /// Shown when connected but the account name is unknown.
  ///
  /// In en, this message translates to:
  /// **'Google Drive connected'**
  String get syncConnected;

  /// Status while a sync runs.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncSyncing;

  /// Sync status: changes waiting to upload, and edits made on two devices.
  ///
  /// In en, this message translates to:
  /// **'{pending} pending · {conflicts} conflicts'**
  String syncPendingConflicts(int pending, int conflicts);

  /// Sync status: changes waiting to upload.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} pending}}'**
  String syncPending(int count);

  /// Sync status: items edited on two devices.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 conflict to review} other{{count} conflicts to review}}'**
  String syncConflicts(int count);

  /// Sync status before anything has synced.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the first sync'**
  String get syncWaitingFirst;

  /// Sync status; {when} is a relative time like '3 min ago'.
  ///
  /// In en, this message translates to:
  /// **'Up to date · last synced {when}'**
  String syncUpToDate(String when);

  /// Settings row when another phone changed the vault's keys.
  ///
  /// In en, this message translates to:
  /// **'Keys were rotated on another device'**
  String get syncKeysRotatedTitle;

  /// Explanation under syncKeysRotatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN and recovery passphrase to update this phone’s keys. Sync waits until then.'**
  String get syncKeysRotatedBody;

  /// Settings row: upload changes immediately.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// Explanation under syncNow.
  ///
  /// In en, this message translates to:
  /// **'Uploads every change right away.'**
  String get syncNowBody;

  /// Settings row: stop syncing with Google Drive.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get syncDisconnect;

  /// Explanation under syncDisconnect.
  ///
  /// In en, this message translates to:
  /// **'The sealed data in Drive stays; this device stops syncing.'**
  String get syncDisconnectBody;

  /// Field label for the six recovery words.
  ///
  /// In en, this message translates to:
  /// **'Recovery passphrase'**
  String get keysFieldPassphrase;

  /// Sheet title.
  ///
  /// In en, this message translates to:
  /// **'Update encryption keys'**
  String get mergeKeysTitle;

  /// Sheet explanation.
  ///
  /// In en, this message translates to:
  /// **'Another device rotated the vault’s keys. Your recovery passphrase opens the new keys from Drive, and your phone’s lock seals them to this phone. Nothing is downloaded or changed until then.'**
  String get mergeKeysBody;

  /// Result message.
  ///
  /// In en, this message translates to:
  /// **'Keys were already up to date.'**
  String get mergeKeysUpToDate;

  /// Result message.
  ///
  /// In en, this message translates to:
  /// **'Keys updated. Sync continues.'**
  String get mergeKeysUpdated;

  /// Button while working.
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get mergeKeysUpdating;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Update keys'**
  String get mergeKeysUpdate;

  /// Button that closes the sheet.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get mergeKeysNotNow;

  /// Sheet explanation. 'Both factors' = the PIN and the recovery passphrase.
  ///
  /// In en, this message translates to:
  /// **'A new master key is created and the vault follows it at once. Your files are then re-wrapped to it in the background (their contents are not re-encrypted); the old key stays readable until that finishes. Your recovery passphrase is checked first.'**
  String get rotateKeysBody;

  /// Result message.
  ///
  /// In en, this message translates to:
  /// **'Keys rotated. Files are being re-wrapped in the background.'**
  String get rotateKeysDone;

  /// Button while working.
  ///
  /// In en, this message translates to:
  /// **'Rotating…'**
  String get rotateKeysRotating;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Rotate keys'**
  String get rotateKeysRotate;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bn',
    'en',
    'gu',
    'hi',
    'kn',
    'ml',
    'mr',
    'pa',
    'ta',
    'te',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'ml':
      return AppLocalizationsMl();
    case 'mr':
      return AppLocalizationsMr();
    case 'pa':
      return AppLocalizationsPa();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
