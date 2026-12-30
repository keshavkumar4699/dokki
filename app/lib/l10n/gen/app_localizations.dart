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
  /// **'The vault on this phone was made by a development version of dokki, which does not use the secure hardware. The released app will not open it. Clear dokki’s storage in Android settings to start fresh, or restore from your Google Drive backup.'**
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

  /// Progress note while checking Google Drive for an existing backup.
  ///
  /// In en, this message translates to:
  /// **'Looking for a backup in Google Drive…'**
  String get onboardingLookingForBackup;

  /// Main button when a backup was found in Google Drive.
  ///
  /// In en, this message translates to:
  /// **'Restore my files'**
  String get onboardingRestoreMyVault;

  /// Main sign-in button. Follows Google's own wording for sign-in buttons.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get onboardingContinueWithGoogle;

  /// Welcome screen, small print under the button: where the backup goes and what brings it back. Whoever gets into that Google account could open the backup, hence the last words.
  ///
  /// In en, this message translates to:
  /// **'Everything is encrypted, then backed up to your own Google Drive. The same account brings it back on any phone, so keep that account safe.'**
  String get onboardingGoogleNote;

  /// Welcome screen when the signed-in Google account already holds a backup. {account} is an email address, {date} when the vault was created.
  ///
  /// In en, this message translates to:
  /// **'Your files are backed up in {account}, since {date}.'**
  String onboardingBackupFoundBody(String account, String date);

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
  /// **'Continue with Google to open your vault again.'**
  String get failureKeystoreInvalidatedDetail;

  /// Error title shown to the user (BiometricChanged).
  ///
  /// In en, this message translates to:
  /// **'Biometrics changed'**
  String get failureBiometricChangedTitle;

  /// Error explanation shown under the title (BiometricChanged).
  ///
  /// In en, this message translates to:
  /// **'This phone’s security settings changed, which removed its key for dokki. Continue with Google to set it up again.'**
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
  /// **'An older dokki on another phone changed the keys. Enter that vault’s PIN in Settings to go on.'**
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

  /// Error title shown to the user (NobodyInPicture).
  ///
  /// In en, this message translates to:
  /// **'Nobody found in this photo'**
  String get failureNobodyInPictureTitle;

  /// Error explanation shown under the title (NobodyInPicture).
  ///
  /// In en, this message translates to:
  /// **'A backdrop needs a photo of a person, with the face and shoulders in view.'**
  String get failureNobodyInPictureDetail;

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
  /// **'Tap Back up now and let them download to this phone, then switch accounts.'**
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

  /// Button beside Camera and Gallery: takes a PDF from the phone’s files. Very little room.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get sourcePdf;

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
  /// **'This phone’s screen lock changed, so Android removed dokki’s key. Continue with the Google account you back up to, and everything opens again.'**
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

  /// The looks in the editor's Filter tool, under small pictures of the page: one or two short words each. noShadow takes shadows and uneven light away; boldPrint is black and white with faint print made dark; inkSaver prints with little ink; cleanInk, blackInk and blueInk are for a signature or thumb impression.
  ///
  /// In en, this message translates to:
  /// **'{filter, select, original{Original} magicColor{Magic color} magicCard{Magic color} noShadow{No shadow} lighten{Lighten} grayscale{Grayscale} blackAndWhite{Black & white} boldPrint{Bold print} inkSaver{Ink saver} cleanInk{Clean ink} blackInk{Black ink} blueInk{Blue ink} sharpen{Sharpen} auto{Auto} bright{Bright} vivid{Vivid} crisp{Crisp} warm{Warm} cool{Cool} monochrome{Black & white} other{}}'**
  String filterName(String filter);

  /// Button under the looks: puts the one on this page on every page of the document.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Use on all {count} pages}}'**
  String editUseOnAllPages(int count);

  /// The same button for an ID card with a front and a back.
  ///
  /// In en, this message translates to:
  /// **'Use on both sides'**
  String get editUseOnBothSides;

  /// Stands in the place of that button once every page has the look.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{On all {count} pages}}'**
  String editOnAllPages(int count);

  /// The same for an ID card.
  ///
  /// In en, this message translates to:
  /// **'On both sides'**
  String get editOnBothSides;

  /// Small button on the picture in the editor: while it is held, the picture shows as it was before the look, the sliders and the backdrop.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get editBefore;

  /// Read out for that button by a screen reader.
  ///
  /// In en, this message translates to:
  /// **'Hold to see the picture as it was'**
  String get editBeforeHint;

  /// Explanation in the backdrop panel.
  ///
  /// In en, this message translates to:
  /// **'Finds the person, removes everything behind them and paints the colour you pick in its place. Runs on the phone; the photo is not uploaded anywhere.'**
  String get editBackdropSubtitle;

  /// Background colours for passport-style photos.
  ///
  /// In en, this message translates to:
  /// **'{color, select, lightBlue{Light blue} white{White} offWhite{Off-white} grey{Grey} red{Red} own{Own colour} other{}}'**
  String backdropColor(String color);

  /// Button under the backdrop colours, and the title of the screen it opens: a brush that takes parts of the cut-out away or brings them back.
  ///
  /// In en, this message translates to:
  /// **'Erase or restore'**
  String get backdropTouchUp;

  /// Button: takes the painted backdrop off again; the photo keeps its own background.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get backdropRemove;

  /// Shown over the photo while the phone cuts the person out, which can take a few seconds.
  ///
  /// In en, this message translates to:
  /// **'Finding the person…'**
  String get backdropWorking;

  /// A tool in the editor for papers, the title of the screen it opens, and one of two brushes over a person cut out of a photo: takes away what is painted over.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get brushErase;

  /// One of two brushes over a person cut out of a photo: brings back what is painted over.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get brushRestore;

  /// Name of the slider for the size of the brush, for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Brush size'**
  String get brushSize;

  /// Tooltip of the button that zooms out until the whole picture shows.
  ///
  /// In en, this message translates to:
  /// **'Show the whole picture'**
  String get brushWhole;

  /// Under the brush that takes parts of the cut-out away.
  ///
  /// In en, this message translates to:
  /// **'Paint over what should go. Two fingers zoom in.'**
  String get brushEraseHint;

  /// Under the brush that brings parts of the cut-out back. What was cut away shows faintly behind the backdrop.
  ///
  /// In en, this message translates to:
  /// **'Paint over what is missing: it shows faintly. Two fingers zoom in.'**
  String get brushRestoreHint;

  /// One of two brushes of the eraser on a paper: everything painted over goes, writing too, and clean paper takes its place. Very short.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get eraserAll;

  /// Under the brush of the eraser that takes everything away.
  ///
  /// In en, this message translates to:
  /// **'Paint over what should go: clean paper takes its place. Two fingers zoom in.'**
  String get eraserAllHint;

  /// One of two brushes of the eraser on a paper: stains go, what is written under them stays. Very short.
  ///
  /// In en, this message translates to:
  /// **'Only stains'**
  String get eraserStains;

  /// Under the brush of the eraser that takes only stains away.
  ///
  /// In en, this message translates to:
  /// **'Paint over a stain: it goes, the writing stays. Two fingers zoom in.'**
  String get eraserStainsHint;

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

  /// Chip in the editor: the user corrected the cut-out person with the brush.
  ///
  /// In en, this message translates to:
  /// **'Cut-out corrected'**
  String get editChipTouchedUp;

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
  /// **'{id, select, passport{Passport 35 × 45} stamp{Stamp 20 × 25} visa{Visa 2 × 2 in} square{Square 1:1} postcard{Postcard 4 × 6 in} formBox{Form box 35 × 15} wide{Wide 50 × 20} cheque{Cheque 60 × 15} impression{Impression 30 × 30} small{Small 20 × 20} box{Box 35 × 35} card{Card 85.6 × 54} halfCard{Half card 43 × 54} other{}}'**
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
  /// **'{op, select, crop{Crop} perspective{Straighten} rotate{Rotate} brightness{Brightness} contrast{Contrast} exposure{Exposure} sharpen{Sharpen} denoise{Reduce noise} resize{Resize} filter{Filter} background{Backdrop} adjust{Adjustments} erase{Erase} other{Edit}}'**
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
  /// **'Front and back as two JPG files, compressed, at their original size.'**
  String get exportImagesHintSides;

  /// Under the separate-images choice, for a document.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} pages as {count} JPG files, compressed, at their original size.}}'**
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
  /// **'1 of {total} pages · JPG or PDF'**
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

  /// Per-page option: two images next to each other. Keep it short: it is a chip.
  ///
  /// In en, this message translates to:
  /// **'2 side by side'**
  String get exportPerPageSide;

  /// Per-page option: two images one above the other. Keep it short: it is a chip.
  ///
  /// In en, this message translates to:
  /// **'2 stacked'**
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
  /// **'Keys are kept in software, not in the phone’s secure hardware. This build is for testing, not for real documents.'**
  String get settingsDevKeysBody;

  /// Card title: the vault key is protected by the phone's secure hardware.
  ///
  /// In en, this message translates to:
  /// **'Hardware-backed keys'**
  String get settingsHardwareKeysTitle;

  /// Card text.
  ///
  /// In en, this message translates to:
  /// **'On this phone, the key to your files is kept by its secure hardware and opens only with your fingerprint, face or screen lock.'**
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
  /// **'dokki runs no server: nothing is sent to us. Files leave this phone only when you share or save them, or encrypted, to your own Google Drive.'**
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

  /// Settings row: start backing up to Google Drive.
  ///
  /// In en, this message translates to:
  /// **'Back up to Google Drive'**
  String get syncConnect;

  /// Explanation under syncConnect.
  ///
  /// In en, this message translates to:
  /// **'Encrypted copies of everything go to your own Drive. The same Google account brings them back on any phone.'**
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
  /// **'An older dokki on another phone changed them. Enter that vault’s PIN; the backup waits until then.'**
  String get syncKeysRotatedBody;

  /// Button in Settings: upload everything now.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get syncNow;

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

  /// Sheet title.
  ///
  /// In en, this message translates to:
  /// **'Update encryption keys'**
  String get mergeKeysTitle;

  /// Sheet explanation.
  ///
  /// In en, this message translates to:
  /// **'Another phone changed the vault’s keys with an older dokki. That vault’s PIN opens the new keys, and your phone’s lock seals them to this phone.'**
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
  /// **'A new master key is created and the vault follows it at once. Your files are then re-wrapped to it in the background (their contents are not re-encrypted); the old key stays readable until that finishes. Your phone asks for its lock first.'**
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

  /// Camera hint once a page's (or an ID card's) edges are traced and the picture is not taken by itself.
  ///
  /// In en, this message translates to:
  /// **'{type, select, id{Card found. Hold steady and tap the shutter.} other{Page found. Hold steady and tap the shutter.}}'**
  String scanHoldSteady(String type);

  /// One line under the camera's picture, telling how to hold it for this kind of thing. There is a frame on the screen for all but documents.
  ///
  /// In en, this message translates to:
  /// **'{type, select, photo{Fit the face inside the frame, then tap the shutter.} id{Fit the card inside the frame.} signature{Fit the signature inside the wide frame.} thumbprint{Fit the thumb impression inside the wide frame.} document{Point the camera at the page} other{Tap the shutter when ready.}}'**
  String scanHintFor(String type);

  /// Shown for two seconds over the camera's picture when it opens, under "Scan a document": the kinds to choose from (Document, ID, Photo) are right above it.
  ///
  /// In en, this message translates to:
  /// **'Something else? Choose above.'**
  String get scanElse;

  /// Camera, when an ID card is about to be scanned: both sides are taken, one after the other.
  ///
  /// In en, this message translates to:
  /// **'Front first, then the back.'**
  String get scanFrontFirst;

  /// Camera title once an ID card's front is taken: its back is next.
  ///
  /// In en, this message translates to:
  /// **'Now the back'**
  String get scanBackTitle;

  /// Camera hint once an ID card's front is taken.
  ///
  /// In en, this message translates to:
  /// **'Turn the card over and fit it inside the frame.'**
  String get scanBackHint;

  /// Small button beside the shutter once an ID card's front is taken: goes on without the back. As short as possible.
  ///
  /// In en, this message translates to:
  /// **'Front only'**
  String get scanFrontOnly;

  /// Small switch beside the shutter for a document: several pages are taken one after the other. As short as possible.
  ///
  /// In en, this message translates to:
  /// **'Many pages'**
  String get scanSeveral;

  /// Camera hint between the pages of one document, when several are taken one after the other.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page taken. Point at the next one.} other{{count} pages taken. Point at the next one.}}'**
  String scanNextPage(int count);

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

  /// Camera: a page (or an ID card) is found but still moving; auto capture waits for it to settle.
  ///
  /// In en, this message translates to:
  /// **'{type, select, id{Card found. Hold steady.} other{Page found. Hold steady.}}'**
  String scanKeepSteady(String type);

  /// Home: greeting by time of day.
  ///
  /// In en, this message translates to:
  /// **'{part, select, morning{Good morning} afternoon{Good afternoon} evening{Good evening} other{Hello}}'**
  String homeGreeting(String part);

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

  /// Search: heading over the matching items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get searchItems;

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

  /// Button on the "Saved" message after adding something that would fit an empty place of the form kit.
  ///
  /// In en, this message translates to:
  /// **'Use in form kit'**
  String get savedNextKit;

  /// Editor hint when the page's edges were not found; Crop opens the corners.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t find the page’s edges. Tap Crop to set the corners.'**
  String get editorNoEdges;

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

  /// What a form size is for, in the list of sizes. photo…, sign… and thumb… ids are the same few places: most forms, bank recruitment exams, India's PAN card, SSC (Staff Selection Commission), a visa, a postcard-size photo. The size itself is printed beside it. 'custom' is a size the user typed in.
  ///
  /// In en, this message translates to:
  /// **'{id, select, photoPassport{Passport size, most forms} photoBank{Bank exams} photoPan{PAN card} photoVisa{Visa, 2 × 2 in} photoPostcard{Postcard, 4 × 6 in} signBox{Most forms} signBank{Bank exams} signWide{SSC} signPan{PAN card} thumbBox{Most forms} thumbBank{Bank exams} declaration{Handwritten declaration} custom{My own size} other{Form size}}'**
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

  /// In the empty search bar on top of Home: it finds papers and people.
  ///
  /// In en, this message translates to:
  /// **'Search papers and people'**
  String get searchHome;

  /// In the empty search bar on top of Files.
  ///
  /// In en, this message translates to:
  /// **'Search files'**
  String get searchFiles;

  /// In the empty search bar on top of People.
  ///
  /// In en, this message translates to:
  /// **'Search people'**
  String get searchPeople;

  /// In the empty search bar on top of Settings.
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get searchSettings;

  /// Never shown: words people may type to find a setting, separated by commas, besides what the row itself says.
  ///
  /// In en, this message translates to:
  /// **'{setting, select, profile{profile, me, my name, my photo, account} kit{form kit, photo, signature, thumb, marksheet, download} backup{backup, restore, Google Drive, cloud, account, sign in, new phone} phones{phones, other phones, old phone, lost phone, sold phone, device, remove} language{language, translate} sounds{sound, volume, mute, ringtone} share{share, invite, friends, Play Store, link} lock{lock, unlock, password, PIN, fingerprint, face} keys{encryption, key, security} storage{storage, space, size, memory, free} other{about, privacy, version, device, help}}'**
  String settingsWords(String setting);

  /// On top of Settings while the user has not told dokki their name yet; opens the sheet for it.
  ///
  /// In en, this message translates to:
  /// **'Add your name and photo'**
  String get settingsProfileAdd;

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

  /// Welcome screen headline: what dokki does for someone who fills exam, bank and government forms. Short; it must be understood in three seconds. Two lines of about the same length: \n is the break.
  ///
  /// In en, this message translates to:
  /// **'Every form,\nready in one tap'**
  String get onboardingHeadline;

  /// Welcome screen, one sentence under the headline.
  ///
  /// In en, this message translates to:
  /// **'Your photo, signature, thumb impression, ID and marksheets, in the exact size each form asks for.'**
  String get onboardingPitch;

  /// Welcome screen headline when this Google account already holds a backup.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get onboardingWelcomeBack;

  /// On the button while the Google sign-in runs.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get onboardingSigningIn;

  /// On the button while a new vault is created.
  ///
  /// In en, this message translates to:
  /// **'Getting dokki ready…'**
  String get onboardingPreparing;

  /// On the button while the backup is restored.
  ///
  /// In en, this message translates to:
  /// **'Bringing your files back…'**
  String get onboardingRestoring;

  /// Welcome screen, small print when the backup found is from an older version and still needs its PIN.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by an older dokki. The PIN you chose then opens it.'**
  String get onboardingOldBackupNote;

  /// Button: opens the Google account chooser again.
  ///
  /// In en, this message translates to:
  /// **'Use another Google account'**
  String get onboardingOtherAccount;

  /// First page after signing up: asks for the user's own photo, signature and papers. Everything on it can be skipped.
  ///
  /// In en, this message translates to:
  /// **'Your photo and papers'**
  String get setupTitle;

  /// Under that title.
  ///
  /// In en, this message translates to:
  /// **'Add what forms ask you for. Next time it is one tap. Skip anything and add it later.'**
  String get setupBody;

  /// Button that leaves that page with nothing added.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get setupSkip;

  /// Unlock screen: the chosen Google account holds no backup.
  ///
  /// In en, this message translates to:
  /// **'There is no dokki backup in that account. Pick the Google account you back up to.'**
  String get unlockNoBackup;

  /// Settings section: language, sounds, sharing the app.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsApp;

  /// Settings switch: short sounds when something is done.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get settingsSounds;

  /// Explanation under the Sounds switch: they do not play while the phone is on silent.
  ///
  /// In en, this message translates to:
  /// **'Short and soft. Silent when your phone is.'**
  String get settingsSoundsBody;

  /// Settings row: send someone the link to the app.
  ///
  /// In en, this message translates to:
  /// **'Share dokki'**
  String get settingsShareApp;

  /// Explanation under Share dokki.
  ///
  /// In en, this message translates to:
  /// **'Send a friend the link to get the app'**
  String get settingsShareAppBody;

  /// Settings, under the backup: what a restore needs. Also a warning: that account opens the backup.
  ///
  /// In en, this message translates to:
  /// **'To get everything back on a new phone, sign in with this Google account. Nothing else is needed, so keep the account safe.'**
  String get syncRestoreNote;

  /// Settings: heading over the other phones that share this Google Drive backup. Shown only when there are any.
  ///
  /// In en, this message translates to:
  /// **'Other phones in this backup'**
  String get backupPhonesTitle;

  /// Settings, under the list of the other phones: when a deleted item also leaves Google Drive, and what the Remove button beside each phone is for.
  ///
  /// In en, this message translates to:
  /// **'Files you delete leave Google Drive after {days} days, but only once every phone here has deleted them too. Remove a phone you no longer use.'**
  String backupPhonesNote(int days);

  /// Settings, under another phone in the backup: when that phone last changed something ({when} like '2 h ago', 'Yesterday' or '12/3/2026').
  ///
  /// In en, this message translates to:
  /// **'Last change: {when}'**
  String backupPhoneLast(String when);

  /// Dialog title before another phone is taken off the list of the backup.
  ///
  /// In en, this message translates to:
  /// **'Remove this phone?'**
  String get backupPhoneRemoveTitle;

  /// Dialog body: for a lost, sold or replaced phone. Deleting from Google Drive then no longer waits for it; the phone itself is not touched.
  ///
  /// In en, this message translates to:
  /// **'Only remove a phone you no longer use. Files you delete then leave Google Drive without waiting for it. Nothing is deleted on that phone, and if it backs up again it returns to this list.'**
  String get backupPhoneRemoveBody;

  /// Snack after another phone was taken off the list of the backup.
  ///
  /// In en, this message translates to:
  /// **'Phone removed'**
  String get backupPhoneRemoved;

  /// Home greeting in large type; {name} is the first name of the user. Keep it very short.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String homeHello(String name);

  /// Home, under the greeting.
  ///
  /// In en, this message translates to:
  /// **'What form are you filling today?'**
  String get homeQuestion;

  /// Home, the user's own picture: opens their own folder. Read out by screen readers only.
  ///
  /// In en, this message translates to:
  /// **'My page'**
  String get homeMe;

  /// Home, the row for people while there is nobody but the user yet.
  ///
  /// In en, this message translates to:
  /// **'Keep your family’s papers here too'**
  String get homeAddFamily;

  /// Home heading: items opened or added lately.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get homeRecent;

  /// Heading on Home above four tiles: One PDF, Self-attest, Hide details, Name on photo.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get toolsTitle;

  /// A tile on Home. add: puts several papers in one PDF; sign: puts the user's signature with "Self attested" on a copy; hide: covers details such as a number on a copy; named: puts name and date on a photo.
  ///
  /// In en, this message translates to:
  /// **'{tool, select, add{One PDF} sign{Self-attest} hide{Hide details} named{Name on photo} other{Tool}}'**
  String toolName(String tool);

  /// The line under toolName on the tile: a few words on what the tool does.
  ///
  /// In en, this message translates to:
  /// **'{tool, select, add{Several papers in one file} sign{Your signature on a copy} hide{Cover a number on a copy} named{With the date, as forms ask} other{}}'**
  String toolBody(String tool);

  /// A row on a paper's page: opens a copy of it to sign, mark or hide something on.
  ///
  /// In en, this message translates to:
  /// **'Sign or mark a copy'**
  String get copyOpen;

  /// Under copyOpen: what can be done there.
  ///
  /// In en, this message translates to:
  /// **'Self attested, “Only for KYC”, or a number hidden'**
  String get copyOpenBody;

  /// A row on a photo's page: opens it to put the name, the date or the signature on the copy a form gets.
  ///
  /// In en, this message translates to:
  /// **'Name, date or signature on it'**
  String get copyOpenPhoto;

  /// Under copyOpenPhoto.
  ///
  /// In en, this message translates to:
  /// **'Some exams want them on the photo'**
  String get copyOpenPhotoBody;

  /// Title of the page where the user picks one or more papers for a file.
  ///
  /// In en, this message translates to:
  /// **'Which papers?'**
  String get copyPickPapers;

  /// The same page when only one paper is needed.
  ///
  /// In en, this message translates to:
  /// **'Which paper?'**
  String get copyPickPaper;

  /// The same page when one photo is needed.
  ///
  /// In en, this message translates to:
  /// **'Which photo?'**
  String get copyPickPhoto;

  /// Under copyPickPapers.
  ///
  /// In en, this message translates to:
  /// **'Tap them in the order you want them.'**
  String get copyPickOrder;

  /// The button under the papers to pick from. 0: nothing picked yet (the button is off).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Continue} other{Continue ({count})}}'**
  String copyContinue(int count);

  /// On top of the copy, under the name of the file: nothing done here changes what is stored.
  ///
  /// In en, this message translates to:
  /// **'Only a copy: the original stays as it is'**
  String get copyKept;

  /// Title of the sheet, and what the pencil beside the file's name says: change what the file is called.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get copyFileName;

  /// What the size sheet calls a file made of several papers; it stands before ": pick what your form asks for".
  ///
  /// In en, this message translates to:
  /// **'Several papers'**
  String get copySeveral;

  /// A round button under the copy, one or two words. sign: put the signature on it; purpose: write what the copy is for across it; hide: cover details; add: more papers; named: name and date on the photo; under: the signature below the photo.
  ///
  /// In en, this message translates to:
  /// **'{tool, select, sign{Sign} purpose{Only for…} hide{Hide} add{Add papers} named{Name, date} under{Signature} other{Tool}}'**
  String copyTool(String tool);

  /// What a copy is given out for; a chip under the copy. The words written on the copy itself are English.
  ///
  /// In en, this message translates to:
  /// **'{purpose, select, kyc{KYC} bank{Bank account} sim{SIM card} exam{Exam form} job{Job application} loan{Loan} other{Other}}'**
  String copyPurpose(String purpose);

  /// The last chip after copyPurpose: the user writes what the copy is for.
  ///
  /// In en, this message translates to:
  /// **'Own words…'**
  String get copyPurposeOwn;

  /// Title of the sheet behind copyPurposeOwn.
  ///
  /// In en, this message translates to:
  /// **'What is this copy for?'**
  String get copyPurposeTitle;

  /// The field on that sheet: what is written faintly across the whole copy.
  ///
  /// In en, this message translates to:
  /// **'Written across the copy'**
  String get copyPurposeField;

  /// Under "Signature" on the sheet that asks which of the user's signatures goes on the copy.
  ///
  /// In en, this message translates to:
  /// **'Which one goes on the copy?'**
  String get copyWhichSignature;

  /// A chip: use another signature.
  ///
  /// In en, this message translates to:
  /// **'Other signature'**
  String get copyOtherSignature;

  /// A chip, and the title of the sheet it opens: change the words and the name under the signature.
  ///
  /// In en, this message translates to:
  /// **'Change the words'**
  String get copyEditWords;

  /// A field: what stands under the signature on the copy ("Self attested").
  ///
  /// In en, this message translates to:
  /// **'Under the signature'**
  String get copyStampWords;

  /// A field: a person's full name.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get copyNameField;

  /// Title of the sheet that asks for the name to put on the photo.
  ///
  /// In en, this message translates to:
  /// **'The name, as on your papers'**
  String get copyNameTitle;

  /// A chip while there is no name for the photo yet.
  ///
  /// In en, this message translates to:
  /// **'Add the name'**
  String get copyNameAdd;

  /// A chip: write the name on the photo another way.
  ///
  /// In en, this message translates to:
  /// **'Change the name'**
  String get copyNameChange;

  /// A chip: another date on the photo (the day it was taken).
  ///
  /// In en, this message translates to:
  /// **'Change the date'**
  String get copyDateChange;

  /// A chip while the page in view has no signature on it: put it there as well.
  ///
  /// In en, this message translates to:
  /// **'Sign this page'**
  String get copyStampHere;

  /// Read by screen readers: the signature that lies on the page.
  ///
  /// In en, this message translates to:
  /// **'Signature on the page'**
  String get copyStamp;

  /// Read by screen readers after copyStamp.
  ///
  /// In en, this message translates to:
  /// **'Drag to move it'**
  String get copyStampHint;

  /// An action for screen readers: move the signature up the page.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get copyStampUp;

  /// An action for screen readers: move the signature down the page.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get copyStampDown;

  /// An action for screen readers: take the signature off this page.
  ///
  /// In en, this message translates to:
  /// **'Take it off this page'**
  String get copyStampOff;

  /// Title of the page where a finger draws bars over details of a copy.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get copyHideTitle;

  /// Under the page: how to hide something, and that it is really gone from the copy.
  ///
  /// In en, this message translates to:
  /// **'Draw over what nobody needs to see: it is not in the copy at all. Two fingers zoom in.'**
  String get copyHideHint;

  /// Button that covers the first eight digits of the Aadhaar number on the page, as on a masked Aadhaar.
  ///
  /// In en, this message translates to:
  /// **'Hide the first 8 digits'**
  String get copyHideDigits;

  /// Hint while hiding details, once the lines of print on the page are marked.
  ///
  /// In en, this message translates to:
  /// **'Tap a marked line or draw over anything: what you cover is not in the copy at all.'**
  String get copyHideTap;

  /// Button: take away the black bar that is selected.
  ///
  /// In en, this message translates to:
  /// **'Remove this bar'**
  String get copyHideRemove;

  /// In the question before leaving: the black bars the user drew would be lost.
  ///
  /// In en, this message translates to:
  /// **'What you hid is not kept.'**
  String get copyHideDiscard;

  /// The question itself: leave the copy, which was not downloaded or shared yet?
  ///
  /// In en, this message translates to:
  /// **'Leave without the copy?'**
  String get copyLeaveTitle;

  /// Read by screen readers on a picture: a tap shows it on the whole screen, to zoom in.
  ///
  /// In en, this message translates to:
  /// **'Look closer'**
  String get closeUpOpen;

  /// At the foot of a picture that fills the screen: how to zoom in.
  ///
  /// In en, this message translates to:
  /// **'Two fingers or a double tap zoom in'**
  String get closeUpHint;

  /// Over a file that another app shared to dokki. Buttons follow that finish the sentence: Document, ID, Photo, Signature, Thumbprint.
  ///
  /// In en, this message translates to:
  /// **'Add to dokki as'**
  String get intakeTitle;

  /// Over the pages of a PDF, to choose one or several from.
  ///
  /// In en, this message translates to:
  /// **'{most, plural, =1{Which page?} other{Which pages?}}'**
  String intakeWhichPages(int most);

  /// How many of the pictures or pages above are chosen: "3 of 12".
  ///
  /// In en, this message translates to:
  /// **'{count} of {total}'**
  String intakeSome(int count, int total);

  /// Small button beside "3 of 12": none of the pages is chosen any more. Its opposite says "All".
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get intakeNone;

  /// Button: takes the chosen pages of a PDF.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 page} other{Add {count} pages}}'**
  String intakeAdd(int count);

  /// Over the field for a PDF’s password.
  ///
  /// In en, this message translates to:
  /// **'This PDF is locked'**
  String get intakeLocked;

  /// Label of the field for a PDF’s password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get intakePassword;

  /// Under the field: what the password of the two PDFs is that nearly everyone in India has. Keep RAVI1990 and 05081990 as they are.
  ///
  /// In en, this message translates to:
  /// **'e-Aadhaar: the first four letters of the name in capitals and the year of birth, like RAVI1990.\ne-PAN: the date of birth, like 05081990.'**
  String get intakePasswordHint;

  /// Under the field, after a try.
  ///
  /// In en, this message translates to:
  /// **'That password doesn’t open it.'**
  String get intakeWrongPassword;

  /// Button under the field for a PDF’s password.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get intakeOpen;

  /// A file that was shared or picked cannot be taken in. Under it: why.
  ///
  /// In en, this message translates to:
  /// **'This file can’t be added'**
  String get intakeRefused;

  /// Why a file cannot be taken in, under "This file can’t be added".
  ///
  /// In en, this message translates to:
  /// **'{problem, select, otherLock{No password opens this PDF, only the app or certificate it was made for.} unsupported{dokki takes pictures and PDFs. This is neither.} unreadable{It is damaged, or too much for this phone.} tooLarge{It is larger than 200 MB.} gone{The other app did not hand it over. Save it on the phone first, then add it from there.} other{It couldn’t be read. Try again.}}'**
  String intakeProblem(String problem);

  /// Shown when another app shares a file while the one before it is still being worked on.
  ///
  /// In en, this message translates to:
  /// **'The new file comes after this one.'**
  String get intakeNext;

  /// Button beside the Recent heading: opens the Files tab.
  ///
  /// In en, this message translates to:
  /// **'All files'**
  String get homeAllFiles;

  /// Title of the backup card on Home and in Settings.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get homeBackupTitle;

  /// Home backup card while the backup is off.
  ///
  /// In en, this message translates to:
  /// **'Off. Tap to keep a copy in your Google Drive.'**
  String get homeBackupTurnOn;

  /// The seven things an application form asks for, shown together with how many are ready.
  ///
  /// In en, this message translates to:
  /// **'Form kit'**
  String get kitTitle;

  /// Button on the form kit card on Home: opens the page with everything in the kit.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get kitSeeAll;

  /// The same button while nothing is in the kit yet.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get kitSetUp;

  /// Title of another person's form kit.
  ///
  /// In en, this message translates to:
  /// **'{name}’s form kit'**
  String kitOf(String name);

  /// Under the title of the form kit page: dokki never puts anything in the kit by itself, and files are never bundled.
  ///
  /// In en, this message translates to:
  /// **'Only what you put here goes to your forms. Each one downloads as its own file.'**
  String get kitBody;

  /// One of the seven things in the form kit. 10th and 12th are the Indian school board exams.
  ///
  /// In en, this message translates to:
  /// **'{slot, select, photo{Passport photo} signature{Signature} thumb{Thumb impression} id{ID card} marks10{10th marksheet} marks12{12th marksheet} certificate{Certificate} other{Item}}'**
  String kitSlotName(String slot);

  /// The same, short enough for a narrow bar (about 7 letters; it shrinks to fit).
  ///
  /// In en, this message translates to:
  /// **'{slot, select, photo{Photo} signature{Sign} thumb{Thumb} id{ID} marks10{10th} marks12{12th} certificate{Certificate} other{Item}}'**
  String kitSlotShort(String slot);

  /// How to get a good one, shown while that place in the form kit is still empty. Short: three lines of about 24 letters.
  ///
  /// In en, this message translates to:
  /// **'{slot, select, photo{Stand before a plain, light wall in even light.} signature{Sign with a dark pen on plain white paper.} thumb{Ink the left thumb and press it on white paper.} id{Aadhaar, PAN or voter ID, front and back.} marks10{Lay it flat. dokki finds the edges.} marks12{Lay it flat. dokki finds the edges.} certificate{Degree, caste, income or domicile certificate.} other{}}'**
  String kitSlotTip(String slot);

  /// Screen reader only: a filled place in the form kit. {name} is like 'Signature'.
  ///
  /// In en, this message translates to:
  /// **'{name}: ready'**
  String kitBarReady(String name);

  /// Screen reader only: an empty place in the form kit. {name} is like 'Signature'.
  ///
  /// In en, this message translates to:
  /// **'{name}: not added yet'**
  String kitBarMissing(String name);

  /// Under 'Form kit'. {next} is the first thing missing, like '10th marksheet'.
  ///
  /// In en, this message translates to:
  /// **'{ready} of {total} ready. Next: {next}'**
  String kitProgress(int ready, int total, String next);

  /// How much of a person's form kit is there.
  ///
  /// In en, this message translates to:
  /// **'{ready} of {total} ready'**
  String kitReady(int ready, int total);

  /// Under 'Form kit' when nothing is missing.
  ///
  /// In en, this message translates to:
  /// **'Everything a form asks for is ready'**
  String get kitComplete;

  /// Arrow on the left of the form-kit card.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get kitPrevious;

  /// Arrow on the right of the form-kit card.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get kitNext;

  /// Button on an empty place in the form kit: opens the camera.
  ///
  /// In en, this message translates to:
  /// **'Scan now'**
  String get kitScan;

  /// Button beside "Scan now" on an empty place of the form kit: pick a picture or an item that is already on the phone or in dokki.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get kitChoose;

  /// In the sheet that fills a place of the form kit; the sheet is titled with the place, such as "Passport photo".
  ///
  /// In en, this message translates to:
  /// **'Which one should your forms get?'**
  String get kitChooseBody;

  /// Heading in that sheet, over the items already in the user's vault.
  ///
  /// In en, this message translates to:
  /// **'Already in dokki'**
  String get kitChooseFiles;

  /// Button in that sheet: list every item, not only the kind that fits the place.
  ///
  /// In en, this message translates to:
  /// **'Show all files'**
  String get kitChooseAll;

  /// Said after an item was put into the form kit; name is the place, such as "Passport photo".
  ///
  /// In en, this message translates to:
  /// **'In the form kit: {name}'**
  String kitPut(String name);

  /// In the menu of a filled place: pick another item for it.
  ///
  /// In en, this message translates to:
  /// **'Choose another'**
  String get kitChange;

  /// Takes an item out of the form kit; the item itself stays.
  ///
  /// In en, this message translates to:
  /// **'Take out of the kit'**
  String get kitTakeOut;

  /// Said after that.
  ///
  /// In en, this message translates to:
  /// **'Taken out of the kit. It is still in your files.'**
  String get kitTakenOut;

  /// On an item's page: put it into the user's own form kit.
  ///
  /// In en, this message translates to:
  /// **'Use in my form kit'**
  String get kitUse;

  /// The same for the person whose folder the item is in.
  ///
  /// In en, this message translates to:
  /// **'Use in {name}’s form kit'**
  String kitUseFor(String name);

  /// On the page of an item that is in the user's own form kit.
  ///
  /// In en, this message translates to:
  /// **'In my form kit'**
  String get kitUsed;

  /// The same for another person's kit.
  ///
  /// In en, this message translates to:
  /// **'In {name}’s form kit'**
  String kitUsedFor(String name);

  /// Under "Use in my form kit" when that place already holds another item; name is that item's name.
  ///
  /// In en, this message translates to:
  /// **'Instead of “{name}”'**
  String kitInsteadOf(String name);

  /// Title of the sheet that asks which place of the form kit a document goes in: 10th marksheet, 12th marksheet or certificate.
  ///
  /// In en, this message translates to:
  /// **'What is it for your forms?'**
  String get kitWhichPlace;

  /// Button after saving an item: opens the camera for the next thing missing from the form kit. {name} is like 'Sign' or '10th'.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String kitScanNext(String name);

  /// Button: saves the item, in the size forms ask for, into the phone’s Downloads.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get kitDownload;

  /// The same button for two seconds after it worked.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get kitDownloaded;

  /// Button at the foot of the form kit page: downloads the items that are ready one after another, each as a file of its own.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Download 1 file} other{Download {count} files}}'**
  String kitDownloadEach(int count);

  /// On that button while it works.
  ///
  /// In en, this message translates to:
  /// **'Downloading {at} of {total}'**
  String kitDownloadingOf(int at, int total);

  /// The slider under the form-kit card and the bar on an item: how many KB the file may have, like 20–50 KB or Up to 20 KB.
  ///
  /// In en, this message translates to:
  /// **'File size'**
  String get kitLimit;

  /// Title of the sheet where the size of a photo, signature, … for forms is picked.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get kitSizeTitle;

  /// Under the title of the size sheet. {name} is like 'Signature'.
  ///
  /// In en, this message translates to:
  /// **'{name}: pick what your form asks for. dokki remembers it.'**
  String kitSizeBody(String name);

  /// Button on an item: opens the size sheet.
  ///
  /// In en, this message translates to:
  /// **'Change size'**
  String get kitSizeChange;

  /// Row in the size sheet: type any width, height and file size.
  ///
  /// In en, this message translates to:
  /// **'My own size'**
  String get kitSizeOwn;

  /// Under My own size.
  ///
  /// In en, this message translates to:
  /// **'Any width, height and file size'**
  String get kitSizeOwnHint;

  /// Button in the size sheet after typing a size.
  ///
  /// In en, this message translates to:
  /// **'Use this size'**
  String get kitSizeUse;

  /// Under a number field in the size sheet that is empty or cannot work.
  ///
  /// In en, this message translates to:
  /// **'Check this number'**
  String get kitSizeCheck;

  /// Choice for an ID or a document: separate pictures instead of one PDF.
  ///
  /// In en, this message translates to:
  /// **'JPG, one for each page'**
  String get kitSizeImages;

  /// The same, beside a file-size limit. 'JPG' stays as it is.
  ///
  /// In en, this message translates to:
  /// **'JPG'**
  String get kitSizeImagesShort;

  /// Text that goes along with every file shared from dokki. {url} is the Play Store link.
  ///
  /// In en, this message translates to:
  /// **'Shared with dokki: photo, signature and documents ready for every form. Get the app: {url}'**
  String shareCaption(String url);

  /// Message a user sends to a friend to recommend the app. {url} is the Play Store link.
  ///
  /// In en, this message translates to:
  /// **'I keep my photo, signature, thumb impression and marksheets in dokki, ready in the size every form asks for. Get it here: {url}'**
  String shareAppText(String url);

  /// Title of the sheet that asks for the name of a new item before it is saved.
  ///
  /// In en, this message translates to:
  /// **'What is this?'**
  String get nameTitle;

  /// Under What is this?
  ///
  /// In en, this message translates to:
  /// **'It is saved, downloaded and shared under this name.'**
  String get nameBody;

  /// On the name that is put forward because the paper says so itself; heard with a screen reader, or shown when a finger stays on it.
  ///
  /// In en, this message translates to:
  /// **'Read on the paper'**
  String get nameRead;

  /// Field for the item’s name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameField;

  /// Names offered for a new item, one tap each. They become the file’s name, so use the word people write on forms.
  ///
  /// In en, this message translates to:
  /// **'{id, select, passportPhoto{Passport photo} signature{Signature} leftThumb{Left thumb} rightThumb{Right thumb} guardianSignature{Guardian’s signature} aadhaar{Aadhaar} pan{PAN card} voterId{Voter ID} drivingLicence{Driving licence} passport{Passport} studentId{Student ID} rationCard{Ration card} marks10{10th marksheet} marks12{12th marksheet} degree{Degree} casteCertificate{Caste certificate} incomeCertificate{Income certificate} domicile{Domicile certificate} birthCertificate{Birth certificate} experience{Experience certificate} bankPassbook{Bank passbook} admitCard{Admit card} declaration{Declaration} resume{Resume} other{}}'**
  String nameIdea(String id);

  /// Switch in the camera: a frame in the shape forms ask for; what is inside it is kept.
  ///
  /// In en, this message translates to:
  /// **'Frame'**
  String get scanFrame;

  /// Which frame the camera shows: an upright passport photo, or a wide box for a signature or a thumb impression.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, photo{Photo} signature{Signature} thumbprint{Thumb} other{}}'**
  String shotFrameName(String kind);

  /// Title of the panel on the Files tab, above the number of files.
  ///
  /// In en, this message translates to:
  /// **'My files'**
  String get filesPanelTitle;

  /// Files tab: show covers side by side.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get filesGrid;

  /// Files tab: show one row for each file.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get filesList;

  /// People tab, under the title.
  ///
  /// In en, this message translates to:
  /// **'Everyone’s papers, each in their own place.'**
  String get peopleBody;

  /// On the card that adds a person: whose papers can be kept here. Two short lines at most, about 25 letters.
  ///
  /// In en, this message translates to:
  /// **'Family, friends, anyone'**
  String get peopleAddHint;

  /// Button with three dots: more actions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get commonMore;

  /// Item page: the picture’s size in pixels.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get statPicture;

  /// Item page: how many sides of a card are there, like 2/2.
  ///
  /// In en, this message translates to:
  /// **'Sides'**
  String get statSides;

  /// Item page: photo, ID, document, …
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get statKind;

  /// Item page: when it was added, like 3 days ago.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get statAdded;

  /// What a number, date or name read off a paper is; in a small tile over the value. A tap copies it. For any other one: what the paper itself calls it.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, aadhaar{Aadhaar number} virtualId{Virtual ID} pan{PAN} voterId{Voter ID number} drivingLicence{Licence number} passport{Passport number} ifsc{IFSC} birthDate{Date of birth} issueDate{Date of issue} expiryDate{Valid until} address{Address} name{Name} fatherName{Father’s name} motherName{Mother’s name} other{{label}}}'**
  String paperDetail(String kind, String label);

  /// The last tile after the numbers read off a paper: opens the paper with every line of print ready to copy.
  ///
  /// In en, this message translates to:
  /// **'All text'**
  String get paperAll;

  /// Said for a moment after a tap copied a number or a line off a paper.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get paperCopied;

  /// Button under a paper seen up close: lights up the lines of print on it, so that a tap copies one.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get paperCopy;

  /// Button: copies everything that was read on this page.
  ///
  /// In en, this message translates to:
  /// **'Copy all text'**
  String get paperCopyAll;

  /// Hint over the button, while the lines of print are lit up.
  ///
  /// In en, this message translates to:
  /// **'Tap a line to copy it'**
  String get paperTapLine;

  /// While the phone reads what is printed on the paper; takes a second or two.
  ///
  /// In en, this message translates to:
  /// **'Reading the paper…'**
  String get paperReading;

  /// Instead of the hint when nothing could be read. dokki reads printed English letters and digits only.
  ///
  /// In en, this message translates to:
  /// **'No printed English letters or numbers found'**
  String get paperNone;

  /// Item page: the size this item is downloaded and shared in.
  ///
  /// In en, this message translates to:
  /// **'Ready for forms'**
  String get detailForForms;

  /// Item page: heading over the user’s note.
  ///
  /// In en, this message translates to:
  /// **'My notes'**
  String get detailNotes;

  /// Item page: the button beside My notes.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get detailAddNote;

  /// Item page: shown while there is no note.
  ///
  /// In en, this message translates to:
  /// **'Roll number, expiry date, which form you used it for: keep it here.'**
  String get detailNotesHint;

  /// The largest file size, where a form names no smallest one. {size} is like 20 KB.
  ///
  /// In en, this message translates to:
  /// **'Up to {size}'**
  String kitUpTo(String size);

  /// Button at the foot of a person’s page: opens the camera, and what is added is filed under them. {name} is their first name.
  ///
  /// In en, this message translates to:
  /// **'Add for {name}'**
  String folderAddFor(String name);

  /// Under Network problem, while signing in or looking for the backup.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection, then try again.'**
  String get failureOfflineDetail;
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
