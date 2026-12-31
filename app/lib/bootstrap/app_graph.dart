/// The wired object graph the presentation layer consumes. Only ports and
/// use cases — no concrete infrastructure type appears here, so features
/// can depend on this file without breaching §3.1.
library;

import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

/// Which crypto backend the composition root selected.
enum CryptoBackend {
  /// Kotlin + Keystore (§8): auth-bound KEK, Argon2id, AES-GCM session.
  native,

  /// Pure Dart, keys in the heap, PIN-derived (M1). Development only.
  softwareDev,
}

/// Plaintext copies of one or more export artifacts in the share cache
/// (§7.1 "export output") — one file, or an ID's sides / a document's
/// pages as separate images. [present] opens the system share sheet on
/// all of them at once and says whether an app took them; [discard]
/// deletes them. Delivered files are left for the lifecycle sweep (the
/// receiver may still be reading them when the sheet closes); dismissed
/// ones go at once.
final class ShareHandle {
  const ShareHandle({
    required this.paths,
    required this.mimeType,
    required this.fileNames,
    required this.present,
    required this.discard,
    this.saveToDownloads,
  });

  final List<String> paths;

  /// Common to every file, or `*/*` when they differ.
  final String mimeType;
  final List<String> fileNames;

  /// Shows the share sheet; `true` when the user picked a receiver.
  /// [text] goes along as the caption or the mail's body.
  final Future<Result<bool, VaultFailure>> Function({String? text}) present;

  /// Copies the files into the phone's Downloads and answers with the
  /// names they landed under. The copies are plaintext and outside the
  /// vault from then on — the export sheet says so. `null` where the
  /// platform has no such folder (tests, desktop hosts).
  final Future<Result<List<String>, VaultFailure>> Function()? saveToDownloads;
  final Future<void> Function() discard;
}

/// Decrypts export artifacts for the share sheet and Downloads, in order.
///
/// The files carry the name the user gave the item ([title], "Anita
/// passport.jpg"): whoever receives one sees what it is, and an upload
/// dialog shows it under that name. [titles] names files of different
/// items, one by one; files that would share a name are numbered.
typedef PrepareShare =
    Future<Result<ShareHandle, VaultFailure>> Function(
      List<ExportId> exportIds, {
      String? title,
      Map<ExportId, String>? titles,
    });

/// The UI-facing Google Drive link: connect, disconnect, and the current
/// auth state. Sync engine internals stay behind [SyncController].
abstract interface class SyncLink {
  Future<CloudAuthState> authState();

  /// The signed-in account's email, or null when signed out — the same
  /// account the Drive uploads go to.
  Future<String?> accountEmail();

  /// Interactive sign-in (user tapped Connect); then uploads the keyring.
  Future<Result<void, VaultFailure>> connect({required DeviceId deviceId});

  /// Moves the backup to another Google account: the chooser opens, and
  /// the account picked gets this whole vault uploaded from the start
  /// (the old account's copy stays where it is). Answers with the new
  /// account's email. Refused — [AccountSwitchRefused] — while some file
  /// exists only in the current Drive, or when the account picked already
  /// backs up a different vault; backing out of the chooser is
  /// [OperationCancelled] and leaves no account signed in.
  Future<Result<String, VaultFailure>> switchAccount({
    required DeviceId deviceId,
  });

  Future<Result<void, VaultFailure>> disconnect();
}

final class AppGraph {
  const AppGraph({
    required this.context,
    required this.queries,
    required this.createEntry,
    required this.addAsset,
    required this.reorderPages,
    required this.deleteAsset,
    required this.updateEntryDetails,
    required this.deleteEntry,
    required this.commitEdit,
    required this.startEdit,
    required this.switchVersion,
    required this.thumbnails,
    required this.blobStore,
    required this.exports,
    required this.prepareShare,
    required this.sync,
    required this.syncSetup,
    required this.syncLink,
    required this.backupPhones,
    required this.rotateKeys,
    required this.rotation,
    required this.mergeCloudKeyring,
    required this.storage,
    required this.analytics,
    required this.sealCapture,
    required this.saveEditor,
    required this.folders,
    required this.recents,
    required this.kitSizes,
    required this.kitPlaces,
    required this.signatureInk,
    required this.copyMemory,
    required this.readPaper,
  });

  final VaultContext context;

  /// A shot or a picked file, sealed into the vault's storage (and made
  /// compact) but not yet part of any entry: the editor's raw material.
  final Future<Result<ImportedBlob, VaultFailure>> Function(ImportSource)
  sealCapture;

  /// Saves the editor: a new entry from captures, or an existing one's
  /// edits and new pages — nothing before the user taps Save.
  final SaveEditorUseCase saveEditor;

  /// People's folders.
  final FolderUseCases folders;

  /// What this phone opened lately (never synced).
  final RecentsUseCases recents;

  /// The size picked for each place in the form kit (never synced).
  final KitSizes kitSizes;

  /// What the user put into the form kits.
  final KitPlaces kitPlaces;

  /// The ink of a signature, for the copies that are signed.
  final SignatureInk signatureInk;

  /// How the user marks their copies (never synced).
  final CopyMemory copyMemory;

  /// What is printed on a paper, read on the phone and kept nowhere.
  final ReadPaperUseCase readPaper;
  final VaultQueries queries;
  final CreateEntryUseCase createEntry;
  final AddAssetUseCase addAsset;
  final ReorderPagesUseCase reorderPages;
  final DeleteAssetUseCase deleteAsset;
  final UpdateEntryDetailsUseCase updateEntryDetails;
  final DeleteEntryUseCase deleteEntry;
  final CommitEditUseCase commitEdit;

  /// Opens an edit session on an asset (ops preview, one version on
  /// Save). Carries the edge detector where native CV is available;
  /// `canDetect` is false under the Dart imaging fallback.
  final StartEditSessionUseCase startEdit;
  final SwitchCurrentVersionUseCase switchVersion;
  final ThumbnailProvider thumbnails;

  /// Exposed only for the thumbnail bridge (`readSmall` of ≤1024 px
  /// previews). Widgets never call `write` or `openRead`.
  final BlobStore blobStore;

  final ExportUseCases exports;
  final PrepareShare prepareShare;

  /// Drives sync cycles and exposes status. Kick-debounced by persistence.
  final SyncController sync;

  /// The keyring's cloud round trip (§9.9).
  final SyncSetup syncSetup;

  /// The Google Drive connect/disconnect surface.
  final SyncLink syncLink;

  /// The other phones that share this backup, and letting one go (§9.8).
  final BackupPhones backupPhones;

  /// §8.6 key rotation: new master key, database rekeyed at once, the
  /// cloud keyring republished, then every blob header rewrapped in the
  /// background ([rotation] reports progress). Asks for the phone's own
  /// lock and nothing else.
  final Future<Result<void, VaultFailure>> Function() rotateKeys;

  /// Blobs still on retired epochs, as the background rewrap proceeds.
  final KeyRotationDriver rotation;

  /// Keys were rotated on another device whose dokki is older than
  /// 2026-12-22 (`KeyEpochUnknown` from sync): merge the newer epochs from
  /// the cloud keyring with the PIN or words that open it. Every other
  /// rotation is taken in by the sync itself, unasked.
  final Future<Result<int, VaultFailure>> Function({
    required String recoveryPassphrase,
  })
  mergeCloudKeyring;

  /// §7.6 storage accounting, for the settings card.
  final StorageBudget storage;

  /// §8.5: the allowlist of content-free events. No SDK behind it in v1
  /// (`NoopAnalytics`); a backend later implements the port and nothing
  /// else changes.
  final AnalyticsPort analytics;
}
