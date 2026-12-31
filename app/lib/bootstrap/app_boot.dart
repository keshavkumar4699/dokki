/// What exists BEFORE the vault is unlocked: the keyring, the key manager,
/// the lock session, and a way to open the encrypted vault once keys are
/// available. Features depend on this file; nothing here names concrete
/// infrastructure.
library;

import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../core_ui/clipboard.dart';
import 'app_graph.dart';
import 'intake.dart';
import 'scanner.dart';
import 'sounds.dart';

final class AppBoot {
  AppBoot({
    required this.session,
    required this.keyManager,
    required this.cryptoBackend,
    required this.securitySignals,
    required this.openVault,
    required this.closeVault,
    required this.sweepShareCacheSoon,
    required this.createVault,
    required this.restoreFromDrive,
    required this.recoverWithAccount,
    required this.findCloudBackup,
    required this.accountKinds,
    required this.signIn,
    required this.clipboard,
    required this.log,
    required this.phoneLocked,
    required this.setAuthPromptText,
    required this.scanner,
    this.intake = const NoIntake(),
    this.devLocalOnly = false,
    this.openSystemSettings = _noSystemSettings,
    this.shareText = _noShareText,
    this.sounds = const SilentSounds(),
  });

  /// dokki's own camera: preview, live page corners, stills straight into
  /// the vault.
  final DocumentScanner scanner;

  /// Pictures and PDFs that come from outside: shared to dokki, or picked
  /// among the phone's files.
  final FileIntake intake;

  final UnlockSession session;
  final KeyManager keyManager;

  /// The one logging facade (§12.4): failure codes only, never paths or
  /// content; causes only in debug builds.
  final VaultLog log;

  final CryptoBackend cryptoBackend;

  /// Advisory root/emulator/test-key signals (§8.7 T4, Phase 9): the app
  /// warns, it does not refuse. Empty on a clean device or a non-Android
  /// host.
  final Future<List<String>> securitySignals;

  /// Derives `K_db`, opens the SQLCipher database and builds the graph.
  /// Only valid while [session] is unlocked.
  final Future<Result<AppGraph, VaultFailure>> Function() openVault;

  /// Closes the database and drops the graph (on lock).
  final Future<void> Function() closeVault;

  /// The app is back in the foreground: whatever the last share sheet
  /// handed out has been read by its receiver, so the plaintext copy can
  /// go — after a short grace, in case that receiver is still finishing.
  final Future<void> Function() sweepShareCacheSoon;

  /// Makes this phone's vault and leaves it open, behind the phone's own
  /// lock. Nothing else is asked: dokki makes the recovery secret itself
  /// and the first backup takes it to the user's Drive (ADR 0011).
  final Future<Result<void, VaultFailure>> Function() createVault;

  /// §9.9 bootstrap: download the keyring of the signed-in account, unwrap
  /// MK and rewrap it under this device's keys. After this succeeds,
  /// [openVault] opens the restored vault and the first sync cycle replays
  /// the log.
  ///
  /// [recoveryPassphrase] is only for a backup from before 2026-12-22
  /// ([CloudBackup.needsPassphrase]): its vault PIN, or its six words.
  final Future<Result<void, VaultFailure>> Function({
    String? recoveryPassphrase,
  })
  restoreFromDrive;

  /// The phone's screen lock changed, so its key for this vault is gone:
  /// sets the phone up again with what the user's Drive holds, asking for
  /// the Google account if it is not signed in. [AuthenticationFailed]
  /// when that backup still opens with a PIN or words, [RemoteObjectMissing]
  /// when the account holds none.
  final Future<Result<void, VaultFailure>> Function() recoverWithAccount;

  /// The identity providers this build signs in with, in the order the
  /// welcome screen offers them: Google on Android; Apple joins on iOS.
  final List<AccountKind> accountKinds;

  /// First launch asks who this vault belongs to: the account whose cloud
  /// will hold the encrypted backup. Signing in is mandatory. Interactive
  /// — the chooser opens — and the email it answers with is the one every
  /// later Drive call uses, because `google_sign_in` hands the same
  /// account's token to the Drive client (§9.2). Backing out is
  /// [OperationCancelled], not a failure to shout about.
  ///
  /// With `another` the account in use is let go first, so the chooser
  /// opens instead of handing back the same one.
  final Future<Result<CloudAccount, VaultFailure>> Function(
    AccountKind kind, {
    bool another,
  })
  signIn;

  /// Debug/profile builds started with `DOKKI_DEV_LOCAL=true` only: the
  /// welcome offers a local vault with no account (emulators have no
  /// Google account). Always false in a release build.
  final bool devLocalOnly;

  /// A fresh install looks for the vault it may be a reinstall of: the
  /// Google account already on the device (silent sign-in — no prompt,
  /// no new consent) and the keyring it holds in Drive, if any. `Ok(null)`
  /// when there is no account, no grant, or no vault; a failure only for
  /// a real error (offline, Drive down). Finding it is all this does;
  /// bringing it back is [restoreFromDrive].
  final Future<Result<CloudBackup?, VaultFailure>> Function() findCloudBackup;

  /// Fires when the phone's own lock comes on — the one moment the vault
  /// locks by itself (the native side has already dropped the keys). A
  /// dark screen on a phone that is still unlocked is not that moment.
  /// Never fires on hosts without the platform plugin.
  final Stream<void> phoneLocked;

  /// Sets what the phone's authentication prompt says, in the app's
  /// language. Called whenever the language changes.
  final void Function({required String title, String? subtitle})
  setAuthPromptText;

  /// §8.5: the only way a secret goes onto the clipboard — flagged
  /// sensitive where the platform can, cleared after 30 s.
  final ClipboardFuse clipboard;

  /// Opens one of the phone's own settings pages, so a failure's fix is
  /// one tap away ("Open settings" when there is no screen lock, "Free up
  /// space" when the phone is full, camera access refused). False when
  /// nothing could open (no platform plugin).
  final Future<bool> Function(SystemSettingsPage page) openSystemSettings;

  /// Opens the share sheet on words alone — telling someone about dokki.
  /// `true` when the user picked an app to send them with.
  final Future<Result<bool, VaultFailure>> Function(String text) shareText;

  /// The app's few short sounds. Through `playSound`, which asks the
  /// user's switch first.
  final SoundPlayer sounds;

  /// Set by onboarding when the user signed in before the vault
  /// existed: the opening screen connects sync (publish the keyring,
  /// announce the device) the moment the graph exists, then clears it.
  /// Mutable because it is a hand-off between two screens that never
  /// share a widget tree.
  bool connectSyncOnOpen = false;

  /// Set by onboarding when it made a new vault: once it is open, the user
  /// is asked for their own photo and papers (`KitScreen.first`), before
  /// Home. Cleared when they are through with that, or skip it. A vault
  /// that was brought back has them already.
  bool introduceKit = false;
}

Future<bool> _noSystemSettings(SystemSettingsPage page) async => false;

Future<Result<bool, VaultFailure>> _noShareText(String text) async =>
    const Ok(false);

/// The phone settings pages a failure can send the user to.
enum SystemSettingsPage {
  /// Screen lock (PIN, pattern, password, fingerprint).
  security,

  /// Storage: what is filling the phone.
  storage,

  /// This app's own page: permissions such as the camera.
  app,
}

/// What [AppBoot.findCloudBackup] found: whose Drive, and how old the
/// vault's keyring is.
final class CloudBackup {
  const CloudBackup({
    required this.account,
    required this.createdAt,
    required this.epochs,
    this.needsPassphrase = false,
  });

  /// The Google account's email — shown so the user knows which vault.
  final String account;
  final DateTime createdAt;

  /// Key epochs in the keyring (≥1; more after rotations).
  final int epochs;

  /// Made before 2026-12-22 and not backed up since: it opens with the
  /// vault PIN or the six recovery words its owner chose, not with the
  /// account alone.
  final bool needsPassphrase;
}
