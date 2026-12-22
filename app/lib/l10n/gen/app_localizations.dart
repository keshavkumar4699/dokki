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
  /// **'The vault on this phone was made by a development version of dokki, which does not use the secure hardware. The released app will not open it. Clear dokki’s storage in Android settings to start fresh, or restore from your Google Drive backup with your vault PIN.'**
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
  /// **'Your vault PIN opens it; nothing else can.'**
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
  /// **'{account} · vault created {date}. Your vault PIN opens it.'**
  String onboardingBackupFoundBody(String account, String date);

  /// Small label at the top of the restore screen.
  ///
  /// In en, this message translates to:
  /// **'Restore from Google Drive'**
  String get restoreChip;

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
  /// **'Vault PIN'**
  String get passphraseChip;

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
  /// **'Enter your vault PIN to restore access.'**
  String get failureKeystoreInvalidatedDetail;

  /// Error title shown to the user (BiometricChanged).
  ///
  /// In en, this message translates to:
  /// **'Biometrics changed'**
  String get failureBiometricChangedTitle;

  /// Error explanation shown under the title (BiometricChanged).
  ///
  /// In en, this message translates to:
  /// **'This phone’s security settings changed, which removed its key for dokki. Enter your vault PIN.'**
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
  /// **'Enter your vault PIN in Settings → Sync to bring this phone’s keys up to date.'**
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

  /// Account switch refused: some files exist only in Drive.
  ///
  /// In en, this message translates to:
  /// **'Some files are only in Drive'**
  String get failureSwitchFilesTitle;

  /// No description provided for @failureSwitchFilesDetail.
  ///
  /// In en, this message translates to:
  /// **'Tap Sync now and let them download to this phone, then switch accounts.'**
  String get failureSwitchFilesDetail;

  /// Account switch refused: that account backs up a different vault.
  ///
  /// In en, this message translates to:
  /// **'That account holds another vault'**
  String get failureSwitchOtherVaultTitle;

  /// No description provided for @failureSwitchOtherVaultDetail.
  ///
  /// In en, this message translates to:
  /// **'It already backs up a different dokki vault. Pick another account so the two never mix.'**
  String get failureSwitchOtherVaultDetail;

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
  /// **'Wrong PIN'**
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
  /// **'{type, select, photo{A passport photo, a headshot, anything single-image.} id{Front and back of a card, edited together.} signature{Your signature on white, ready to place on forms.} thumbprint{Ink your thumb, press it on plain white paper, then photograph it from straight above in good light. Edit → Filter → Sharpen makes it crisp.} document{Multi-page: add pages, reorder, export as one PDF later.} other{}}'**
  String entryTypeHint(String type);

  /// Name of a new entry before the user names it; numbered with " 2", " 3"… when taken.
  ///
  /// In en, this message translates to:
  /// **'{type, select, photo{Untitled photo} id{Untitled ID} signature{Untitled signature} thumbprint{Untitled thumbprint} document{Untitled document} other{Untitled}}'**
  String untitledEntry(String type);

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

  /// Files with nothing in the vault yet.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a photo, an ID or a document. Everything is encrypted the moment it arrives.'**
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
  /// **'Search titles and people'**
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
  /// **'This phone’s screen lock changed, so its key for dokki was removed. Enter your vault PIN to set it up again.'**
  String get unlockKeyInvalidated;

  /// Lock screen subtitle after the user locked the vault ("until you do" = until you enter your PIN).
  ///
  /// In en, this message translates to:
  /// **'Your documents stay sealed until you unlock with your fingerprint, face or screen lock.'**
  String get unlockReasonUser;

  /// Unlock screen subtitle after the phone itself locked (dokki locks with it, not when the screen merely turns off).
  ///
  /// In en, this message translates to:
  /// **'Locked when your phone locked.'**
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

  /// Button/action that removes a page or the ID back.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get detailRemove;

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

  /// Editor slider names.
  ///
  /// In en, this message translates to:
  /// **'{tool, select, brightness{Brightness} contrast{Contrast} exposure{Exposure} highlights{Highlights} shadows{Shadows} color{Color} warmth{Warmth} sharpness{Sharpness} other{Adjust}}'**
  String adjustTool(String tool);

  /// Explanation in the filter panel before a filter is picked.
  ///
  /// In en, this message translates to:
  /// **'Tap a look to apply it.'**
  String get editFilterSubtitle;

  /// Scanner-style filter names.
  ///
  /// In en, this message translates to:
  /// **'{filter, select, magicColor{Magic color} lighten{Lighten} grayscale{Grayscale} blackAndWhite{Black & white} sharpen{Sharpen} other{}}'**
  String filterName(String filter);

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

  /// Label of a pending backdrop edit; {color} is a colour name like 'Light blue'.
  ///
  /// In en, this message translates to:
  /// **'Backdrop: {color}'**
  String editChipBackdrop(String color);

  /// Edit chip for a filter applied to every page of a document.
  ///
  /// In en, this message translates to:
  /// **'{name} · all pages'**
  String editChipAllPages(String name);

  /// Edit chip for a filter applied to both sides of an ID.
  ///
  /// In en, this message translates to:
  /// **'{name} · both sides'**
  String editChipBothSides(String name);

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

  /// Dialog after editing one page of a document.
  ///
  /// In en, this message translates to:
  /// **'Use this filter on every page?'**
  String get editApplyAllPagesTitle;

  /// Dialog text.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{It is added to all {count} pages when you save. Crops, turns and slider changes stay on this page.}}'**
  String editApplyAllPagesBody(int count);

  /// Dialog after editing one side of an ID card.
  ///
  /// In en, this message translates to:
  /// **'Use this filter on both sides?'**
  String get editApplyBothSidesTitle;

  /// Dialog text.
  ///
  /// In en, this message translates to:
  /// **'It is added to the other side too when you save. Crops, turns and slider changes stay on this side.'**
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
  /// **'{op, select, crop{Crop} perspective{Straighten} rotate{Rotate} brightness{Brightness} contrast{Contrast} exposure{Exposure} sharpen{Sharpen} denoise{Reduce noise} resize{Resize} filter{Filter} background{Backdrop} adjust{Adjustments} other{Edit}}'**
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

  /// Snack after several files were saved to Downloads.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} files saved to Downloads}}'**
  String downloadsSavedMany(int count);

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

  /// Export choice: every side/page as its own JPEG.
  ///
  /// In en, this message translates to:
  /// **'Separate images'**
  String get exportImagesTitle;

  /// Under the separate-images choice, for an ID.
  ///
  /// In en, this message translates to:
  /// **'Front and back as two JPEG files, compressed, at their original size.'**
  String get exportImagesHintSides;

  /// Under the separate-images choice, for a document.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} pages as {count} JPEG files, compressed, at their original size.}}'**
  String exportImagesHintPages(int count);

  /// Summary fact after a separate-images export.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 image} other{{count} images}}'**
  String exportImagesCount(int count);

  /// Progress while separate images are made.
  ///
  /// In en, this message translates to:
  /// **'Image {index} of {total}'**
  String exportImageOf(int index, int total);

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

  /// Trailing label on the account row: tap to use another Google account.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get syncSwitchAccount;

  /// Dialog title before choosing another backup account.
  ///
  /// In en, this message translates to:
  /// **'Back up to another account?'**
  String get syncSwitchTitle;

  /// Dialog body; email is the current backup account.
  ///
  /// In en, this message translates to:
  /// **'Pick the Google account to back up to. The whole vault uploads there from the start; the backup in {email} is left as it is.'**
  String syncSwitchBody(String email);

  /// Dialog body when the current account is not known.
  ///
  /// In en, this message translates to:
  /// **'Pick the Google account to back up to. The whole vault uploads there from the start; the old backup is left as it is.'**
  String get syncSwitchBodyUnknown;

  /// Dialog button that opens the account chooser.
  ///
  /// In en, this message translates to:
  /// **'Choose account'**
  String get syncSwitchChoose;

  /// Snack after switching the backup account.
  ///
  /// In en, this message translates to:
  /// **'Backing up to {email}'**
  String syncSwitchedTo(String email);

  /// Sync status: items edited on two devices.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 conflict to review} other{{count} conflicts to review}}'**
  String syncConflicts(int count);

  /// Settings row when another phone changed the vault's keys.
  ///
  /// In en, this message translates to:
  /// **'Keys were rotated on another device'**
  String get syncKeysRotatedTitle;

  /// Explanation under syncKeysRotatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your vault PIN to update this phone’s keys. Sync waits until then.'**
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
  /// **'Vault PIN (or recovery words)'**
  String get keysFieldPassphrase;

  /// Sheet title.
  ///
  /// In en, this message translates to:
  /// **'Update encryption keys'**
  String get mergeKeysTitle;

  /// Sheet explanation.
  ///
  /// In en, this message translates to:
  /// **'Another device rotated the vault’s keys. Your vault PIN opens the new keys from Drive, and your phone’s lock seals them to this phone. Nothing is downloaded or changed until then.'**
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
  /// **'A new master key is created and the vault follows it at once. Your files are then re-wrapped to it in the background (their contents are not re-encrypted); the old key stays readable until that finishes. Your vault PIN is checked first.'**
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

  /// Title at the top of dokki's own camera; {type} is the kind of item being added.
  ///
  /// In en, this message translates to:
  /// **'{type, select, photo{Take a photo} id{Scan an ID} signature{Scan a signature} thumbprint{Scan a thumbprint} document{Scan a document} other{Scan}}'**
  String scanTitle(String type);

  /// Camera hint while a document page's edges are being looked for.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the page'**
  String get scanFindPage;

  /// Camera hint once a document page's edges are traced.
  ///
  /// In en, this message translates to:
  /// **'Page found. Hold steady and tap the shutter.'**
  String get scanHoldSteady;

  /// Camera hint for each kind of item.
  ///
  /// In en, this message translates to:
  /// **'{type, select, photo{Frame the photo, then tap the shutter.} id{Fill the frame with the card. You can add the back next.} signature{Fill the frame with the signature on plain paper.} thumbprint{Hold the inked thumbprint close and in focus.} document{Point the camera at the page} other{Tap the shutter when ready.}}'**
  String scanHintFor(String type);

  /// Accessibility label of the camera's shutter button.
  ///
  /// In en, this message translates to:
  /// **'Take picture'**
  String get scanShutter;

  /// Button that turns the camera light on or off.
  ///
  /// In en, this message translates to:
  /// **'Flash'**
  String get scanTorch;

  /// Shown when the camera fails to take a picture.
  ///
  /// In en, this message translates to:
  /// **'The picture couldn’t be taken. Try again.'**
  String get scanFailed;

  /// Title when camera permission was refused.
  ///
  /// In en, this message translates to:
  /// **'dokki needs the camera'**
  String get scanNoPermissionTitle;

  /// Text when camera permission was refused.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access to scan here. Pictures go straight into your vault, never into the phone’s gallery. You can also pick an image from the gallery.'**
  String get scanNoPermissionBody;

  /// Title when the phone's camera cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'The camera isn’t available'**
  String get scanNoCameraTitle;

  /// Text when the phone's camera cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'This phone’s camera couldn’t be opened. Pick the image from the gallery instead.'**
  String get scanNoCameraBody;

  /// Editor title for an item that is not saved yet.
  ///
  /// In en, this message translates to:
  /// **'{type, select, photo{New photo} id{New ID} signature{New signature} thumbprint{New thumbprint} document{New document} other{New item}}'**
  String editorNewTitle(String type);

  /// Progress while new pictures are encrypted for the editor.
  ///
  /// In en, this message translates to:
  /// **'Preparing {done} of {total}…'**
  String editorPreparing(int done, int total);

  /// Progress while a new page or side is brought into the editor.
  ///
  /// In en, this message translates to:
  /// **'Adding the page…'**
  String get editorAddingPage;

  /// Shown while a new document page is traced and straightened.
  ///
  /// In en, this message translates to:
  /// **'Finding the page’s edges…'**
  String get editorTracing;

  /// Editor hint for an item that is not saved yet.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved until you tap Save.'**
  String get editorHintNew;

  /// Button in the editor that adds the front side of an ID card.
  ///
  /// In en, this message translates to:
  /// **'Add the front'**
  String get editorAddFront;

  /// Button in the editor that adds the back side of an ID card.
  ///
  /// In en, this message translates to:
  /// **'Add the back'**
  String get editorAddBack;

  /// Button in the editor that adds a document page before this one.
  ///
  /// In en, this message translates to:
  /// **'Add a page before'**
  String get editorAddBefore;

  /// Button in the editor that adds a document page after this one.
  ///
  /// In en, this message translates to:
  /// **'Add a page after'**
  String get editorAddAfter;

  /// Editor tool that removes a page or side that is not saved yet.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get editorRemovePage;

  /// Confirmation after saving edits to an item.
  ///
  /// In en, this message translates to:
  /// **'Saved. Earlier versions are kept in history.'**
  String get editorSaved;

  /// Confirmation after saving a new item.
  ///
  /// In en, this message translates to:
  /// **'Saved in your vault.'**
  String get editorSavedNew;

  /// Saving worked for all but some pages or sides; {reason} is a short error title.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Saved, except one image ({reason}).} other{Saved, except {count} images ({reason}).}}'**
  String editorSavedPartly(int count, String reason);

  /// Dialog when closing the editor of an item that is not saved yet.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get editorDiscardNewTitle;

  /// Dialog text.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been saved yet. The pictures will be deleted.'**
  String get editorDiscardNewBody;

  /// Heading of the row of people's folders on the home screen.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get peopleTitle;

  /// How many items a person's folder holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing yet} =1{1 item} other{{count} items}}'**
  String peopleItemCount(int count);

  /// Card or row that creates a new person's folder.
  ///
  /// In en, this message translates to:
  /// **'Add person'**
  String get peopleAdd;

  /// Title of the sheet that creates a person's folder.
  ///
  /// In en, this message translates to:
  /// **'New person'**
  String get personNewTitle;

  /// Title of the sheet that edits a person's folder.
  ///
  /// In en, this message translates to:
  /// **'Edit person'**
  String get personEditTitle;

  /// Hint under the person's photo picker.
  ///
  /// In en, this message translates to:
  /// **'A photo helps you find them at a glance'**
  String get personPhotoHint;

  /// Text field: the person's name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get personName;

  /// Text field: how the person is related to the user.
  ///
  /// In en, this message translates to:
  /// **'Relation (optional)'**
  String get personRelation;

  /// Quick choices for a person's relation to the user; 'Me' is the user themselves.
  ///
  /// In en, this message translates to:
  /// **'{relation, select, self{Me} spouse{Spouse} mother{Mother} father{Father} son{Son} daughter{Daughter} brother{Brother} sister{Sister} other{Other}}'**
  String personRelationName(String relation);

  /// Button that opens a date picker for the person's date of birth.
  ///
  /// In en, this message translates to:
  /// **'Add date of birth'**
  String get personBirthDateAdd;

  /// Label under the chosen date of birth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get personBirthDate;

  /// Button that creates the person's folder.
  ///
  /// In en, this message translates to:
  /// **'Add person'**
  String get personCreate;

  /// Removes the person's photo.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get personRemovePhoto;

  /// Part of a person's details; {date} is their date of birth.
  ///
  /// In en, this message translates to:
  /// **'born {date}'**
  String folderBorn(String date);

  /// Menu item in a person's folder.
  ///
  /// In en, this message translates to:
  /// **'Edit person'**
  String get folderEdit;

  /// Menu item in a person's folder.
  ///
  /// In en, this message translates to:
  /// **'Delete person'**
  String get folderDelete;

  /// Confirmation after deleting a person's folder.
  ///
  /// In en, this message translates to:
  /// **'{name} was removed. Their items are still in your vault.'**
  String folderDeleted(String name);

  /// Empty state of a person's folder.
  ///
  /// In en, this message translates to:
  /// **'Nothing for {name} yet'**
  String folderEmptyTitle(String name);

  /// Empty state of a person's folder.
  ///
  /// In en, this message translates to:
  /// **'Add their IDs, documents and photos here. Anything added from this folder is kept in it.'**
  String get folderEmptyMessage;

  /// Shown when opening a person's folder that was deleted.
  ///
  /// In en, this message translates to:
  /// **'This person was removed'**
  String get folderGoneTitle;

  /// Shown when opening a person's folder that was deleted.
  ///
  /// In en, this message translates to:
  /// **'Their folder was deleted, perhaps on another device. Their items are still in your vault.'**
  String get folderGoneMessage;

  /// Title of the sheet that files an item under a person.
  ///
  /// In en, this message translates to:
  /// **'Move to a folder'**
  String get moveTitle;

  /// Text of the sheet that files an item under a person.
  ///
  /// In en, this message translates to:
  /// **'Choose whose folder this belongs in.'**
  String get moveBody;

  /// Confirmation after filing an item under a person.
  ///
  /// In en, this message translates to:
  /// **'Moved to {name}’s folder.'**
  String moveDone(String name);

  /// Confirmation after taking an item out of a person's folder.
  ///
  /// In en, this message translates to:
  /// **'Taken out of the folder.'**
  String get moveTakenOut;

  /// Row that takes an item out of its person's folder.
  ///
  /// In en, this message translates to:
  /// **'Take out of the folder'**
  String get moveOut;

  /// Menu item on an item: file it under a person.
  ///
  /// In en, this message translates to:
  /// **'Move to folder'**
  String get detailMoveToFolder;

  /// Onboarding: title of the pad where the user picks the 6-digit vault PIN.
  ///
  /// In en, this message translates to:
  /// **'Choose your vault PIN'**
  String get pinChooseTitle;

  /// Onboarding: what the vault PIN is for.
  ///
  /// In en, this message translates to:
  /// **'Six digits you will remember. You need this PIN to restore your vault on a new phone or after reinstalling dokki. Day to day, your fingerprint, face or screen lock opens it.'**
  String get pinChooseBody;

  /// Onboarding: second pad, to confirm the PIN.
  ///
  /// In en, this message translates to:
  /// **'Enter the same PIN again'**
  String get pinConfirmTitle;

  /// Onboarding: text under the confirm title.
  ///
  /// In en, this message translates to:
  /// **'To make sure it is the PIN you meant.'**
  String get pinConfirmBody;

  /// The two PINs typed differed.
  ///
  /// In en, this message translates to:
  /// **'Those PINs didn’t match. Choose your PIN again.'**
  String get pinMismatch;

  /// A PIN like 111111 or 123456 was refused.
  ///
  /// In en, this message translates to:
  /// **'That PIN is too easy to guess. Choose another.'**
  String get pinTooEasy;

  /// Warning before the vault is created.
  ///
  /// In en, this message translates to:
  /// **'Don’t forget your PIN'**
  String get pinWarningTitle;

  /// Warning text: the PIN cannot be recovered.
  ///
  /// In en, this message translates to:
  /// **'Nobody can reset it — not dokki, not Google. Without it, your backup can’t be opened on a new phone or after a reinstall, and everything in it is lost for good.'**
  String get pinWarningBody;

  /// Tip under the PIN warning.
  ///
  /// In en, this message translates to:
  /// **'Avoid birthdays and phone numbers. If you need to, write it down and keep it somewhere safe.'**
  String get pinWarningTip;

  /// Checkbox the user must tick before creating the vault.
  ///
  /// In en, this message translates to:
  /// **'I’ll remember my PIN. I understand it can’t be reset.'**
  String get pinRemember;

  /// Restore / set-up-again: title above the PIN pad.
  ///
  /// In en, this message translates to:
  /// **'Enter your vault PIN'**
  String get restorePinTitle;

  /// Restore: which PIN is meant.
  ///
  /// In en, this message translates to:
  /// **'The 6-digit PIN you chose when you created this vault.'**
  String get restorePinBody;

  /// Restore: the PIN (or words) did not open the backup.
  ///
  /// In en, this message translates to:
  /// **'That didn’t open this vault. Check your PIN and try again.'**
  String get restoreWrongPin;

  /// Switches to typing the six recovery words of a vault made before PINs.
  ///
  /// In en, this message translates to:
  /// **'I have recovery words instead'**
  String get pinUseWords;

  /// Switches back to the PIN pad.
  ///
  /// In en, this message translates to:
  /// **'Use my vault PIN instead'**
  String get pinUsePin;

  /// PIN pad backspace button (accessibility label).
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get pinDelete;

  /// Camera: toggle that takes the shot by itself once the page holds still (tooltip).
  ///
  /// In en, this message translates to:
  /// **'Auto capture'**
  String get scanAutoCapture;

  /// Camera: the page is steady and the automatic shot is about to be taken.
  ///
  /// In en, this message translates to:
  /// **'Hold still, taking the photo…'**
  String get scanCapturingSoon;

  /// Camera: a page is found but still moving; auto capture waits for it to settle.
  ///
  /// In en, this message translates to:
  /// **'Page found. Hold steady.'**
  String get scanKeepSteady;

  /// Home: greeting by time of day.
  ///
  /// In en, this message translates to:
  /// **'{part, select, morning{Good morning} afternoon{Good afternoon} evening{Good evening} other{Hello}}'**
  String homeGreeting(String part);

  /// Home: big title under the greeting.
  ///
  /// In en, this message translates to:
  /// **'Your vault'**
  String get homeVaultTitle;

  /// Home status line: how many people have folders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String homeStatusPeople(int count);

  /// Home status line: encrypted backup is not on.
  ///
  /// In en, this message translates to:
  /// **'Backup off'**
  String get homeBackupOff;

  /// Home status line: last successful backup; {when} is like '2 h ago' or 'just now'.
  ///
  /// In en, this message translates to:
  /// **'Backed up {when}'**
  String homeBackedUp(String when);

  /// Home People row: opens the page with everyone.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get peopleSeeAll;

  /// Search: heading over the matching items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get searchItems;

  /// Search page before anything is typed.
  ///
  /// In en, this message translates to:
  /// **'Type a title or a person’s name.'**
  String get searchStartHint;

  /// Welcome card on a new vault, above the three add tiles.
  ///
  /// In en, this message translates to:
  /// **'Pick what to add below. The camera opens straight away, and everything is encrypted the moment it’s saved.'**
  String get homeWelcomeMessage;

  /// Failure reassurance: the failed action changed nothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing in your vault was changed.'**
  String get failureSafeNothingChanged;

  /// Failure reassurance (export, image processing): the stored original is untouched.
  ///
  /// In en, this message translates to:
  /// **'Your original is untouched.'**
  String get failureSafeOriginal;

  /// Failure reassurance (backup): the vault on this phone is intact.
  ///
  /// In en, this message translates to:
  /// **'Everything is still safe on this phone.'**
  String get failureSafeOnPhone;

  /// Failure reassurance (keys, lock): the documents stay encrypted.
  ///
  /// In en, this message translates to:
  /// **'Your documents are still encrypted and safe.'**
  String get failureSafeEncrypted;

  /// Snackbar action that takes the last action back.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// Button on a dead-end screen (item or person gone): back to the home screen.
  ///
  /// In en, this message translates to:
  /// **'Back to your vault'**
  String get commonBackToVault;

  /// Snackbar after removing a page (with Undo).
  ///
  /// In en, this message translates to:
  /// **'Page removed'**
  String get undoPageRemoved;

  /// Snackbar after deleting an item (with Undo).
  ///
  /// In en, this message translates to:
  /// **'{type, select, photo{Photo deleted} id{ID deleted} signature{Signature deleted} thumbprint{Thumbprint deleted} document{Document deleted} other{Item deleted}}'**
  String undoEntryDeleted(String type);

  /// Snackbar action when saving to Downloads is unavailable: share the file instead.
  ///
  /// In en, this message translates to:
  /// **'Share instead'**
  String get exportShareInstead;

  /// Snackbar action right after a new item is saved: file it under a person.
  ///
  /// In en, this message translates to:
  /// **'Add to a person'**
  String get savedNextAddPerson;

  /// Snackbar action right after a new item (already in a person's folder) is saved: export it.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get savedNextExport;

  /// Editor hint when the page's edges were not found; Crop opens the corners.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t find the page’s edges. Tap Crop to set the corners.'**
  String get editorNoEdges;

  /// Search: button on the no-matches screen that clears the query.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// Backup status: a backup is running, with the number of changes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Backing up…} =1{Backing up 1 change…} other{Backing up {count} changes…}}'**
  String backupRunning(int count);

  /// Backup status: stopped until the user signs in to Google again.
  ///
  /// In en, this message translates to:
  /// **'Backup paused: sign in to Google again'**
  String get backupNeedsSignIn;

  /// Backup status: no connection; changes wait.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Offline. The backup resumes when you’re back online.} =1{Offline. 1 change backs up when you’re back online.} other{Offline. {count} changes back up when you’re back online.}}'**
  String backupOffline(int count);

  /// Backup status: Google Drive has no space left.
  ///
  /// In en, this message translates to:
  /// **'Backup paused: your Google Drive is full'**
  String get backupDriveFull;

  /// Backup status: keys were rotated on another phone; this one must update them.
  ///
  /// In en, this message translates to:
  /// **'Backup paused: update this phone’s keys'**
  String get backupKeysChanged;

  /// Backup status: the last attempt failed for another reason; it retries by itself.
  ///
  /// In en, this message translates to:
  /// **'The last backup didn’t finish. It will try again.'**
  String get backupFailed;

  /// Backup status: changes waiting, never backed up before.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change waiting to back up} other{{count} changes waiting to back up}}'**
  String backupWaitingFirst(int count);

  /// Backup status: changes waiting, and when the last backup was ({when} like '2 h ago').
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change waiting · last backup {when}} other{{count} changes waiting · last backup {when}}}'**
  String backupWaiting(int count, String when);

  /// Backup status: on, but nothing has been backed up yet.
  ///
  /// In en, this message translates to:
  /// **'Not backed up yet'**
  String get backupNotYet;

  /// Backup status: the last backup finished less than a minute ago.
  ///
  /// In en, this message translates to:
  /// **'Backed up just now'**
  String get backupJustNow;

  /// Export sheet subtitle: tapping a choice exports and saves the file into the phone's Downloads at once.
  ///
  /// In en, this message translates to:
  /// **'Tap one and the file is saved straight to Downloads.'**
  String get exportSavesToDownloads;

  /// Name of a size that online application forms ask for (exact pixels and a KB range). id is formPhoto, formSignature, formThumb or formDeclaration.
  ///
  /// In en, this message translates to:
  /// **'{id, select, formPhoto{Photo for online forms} formSignature{Signature for online forms} formThumb{Thumb impression for online forms} formDeclaration{Declaration for online forms} other{Form size}}'**
  String formSizeName(String id);

  /// Export choice: the image at its own pixel size, as a JPG.
  ///
  /// In en, this message translates to:
  /// **'Original size'**
  String get exportQuickOriginal;

  /// Hint under 'Original size' in the export sheet.
  ///
  /// In en, this message translates to:
  /// **'JPG at full quality'**
  String get exportQuickOriginalHint;

  /// Export choice: an A4 PDF.
  ///
  /// In en, this message translates to:
  /// **'A4 PDF'**
  String get exportQuickPdf;

  /// Hint under 'A4 PDF' for a photo, signature or thumbprint: printed at its real size.
  ///
  /// In en, this message translates to:
  /// **'Ready to print at its real size'**
  String get exportQuickPrintHint;

  /// Hint under 'A4 PDF' for an ID card with both sides.
  ///
  /// In en, this message translates to:
  /// **'Front and back on one page, like a photocopy'**
  String get exportQuickIdPdfHint;

  /// Hint under 'A4 PDF' for a document of count pages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One A4 page} other{All {count} pages in one file}}'**
  String exportQuickDocPdfHint(int count);

  /// Export sheet: unfolds the full set of options (pages, sizes, paper).
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get exportMoreOptions;

  /// Export sheet: folds the full set of options away again.
  ///
  /// In en, this message translates to:
  /// **'Fewer options'**
  String get exportFewerOptions;

  /// Export summary title once the file is in the phone's Downloads.
  ///
  /// In en, this message translates to:
  /// **'Saved to Downloads'**
  String get exportSavedTitle;

  /// Export summary title while the file is being copied into Downloads.
  ///
  /// In en, this message translates to:
  /// **'Saving to Downloads…'**
  String get exportSavingToDownloads;

  /// Export summary title when the file was made but Downloads refused it.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save to Downloads'**
  String get exportSaveFailed;

  /// Button: try copying the finished export into Downloads again.
  ///
  /// In en, this message translates to:
  /// **'Try saving again'**
  String get exportSaveAgain;

  /// Chip on the export summary: the copy in Downloads is a normal, unencrypted file.
  ///
  /// In en, this message translates to:
  /// **'The copy in Downloads is not encrypted'**
  String get exportInDownloadsUnencrypted;

  /// Export note: the JPEG is exactly the pixel size asked for, and empty bytes were added so it meets the form's minimum file size.
  ///
  /// In en, this message translates to:
  /// **'Exactly the pixel size asked for. A few empty bytes were added so the file meets the form’s minimum size.'**
  String get warnPaddedToMinimumSize;

  /// Bottom tab: Home (recently opened and added).
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Bottom tab: People.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get tabPeople;

  /// Bottom tab and page title: every item in the vault.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get tabFiles;

  /// Home section: items this phone opened lately.
  ///
  /// In en, this message translates to:
  /// **'Recently opened'**
  String get homeRecentlyOpened;

  /// Home section: the newest items.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get homeRecentlyAdded;

  /// Files: button that sorts the items A to Z.
  ///
  /// In en, this message translates to:
  /// **'Sort by name'**
  String get filesSortByName;

  /// Files: button that sorts the newest items first.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get filesSortNewest;

  /// The three kinds offered when adding: photo (also signatures and thumb impressions), id, document.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, photo{Photo} id{ID} document{Document} other{Item}}'**
  String addKindName(String kind);

  /// Settings, Security: a read-only row saying when the vault locks by itself.
  ///
  /// In en, this message translates to:
  /// **'Locks when your phone locks'**
  String get settingsLockRuleTitle;

  /// Settings, Security: under 'Locks when your phone locks'. 'Lock now' and 'Home' are the labels of the lock button and the first tab.
  ///
  /// In en, this message translates to:
  /// **'Switching apps or closing dokki keeps it open. To lock it sooner, tap Lock now on Home.'**
  String get settingsLockRuleBody;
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
