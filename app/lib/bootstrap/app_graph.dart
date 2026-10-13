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

/// A plaintext copy of an export artifact in the share cache (§7.1
/// "export output"). [present] opens the system share sheet on it and
/// says whether an app took it; [discard] deletes it. A delivered file
/// is left for the lifecycle sweep (the receiver may still be reading
/// it when the sheet closes); a dismissed one goes at once.
final class ShareHandle {
  const ShareHandle({
    required this.path,
    required this.mimeType,
    required this.fileName,
    required this.present,
    required this.discard,
    this.saveToDownloads,
  });

  final String path;
  final String mimeType;
  final String fileName;

  /// Shows the share sheet; `true` when the user picked a receiver.
  final Future<Result<bool, VaultFailure>> Function() present;

  /// Copies the file into the phone's Downloads and answers with the
  /// name it landed under. The copy is plaintext and outside the vault
  /// from then on — the UI says so before offering it. `null` where the
  /// platform has no such folder (tests, desktop hosts).
  final Future<Result<String, VaultFailure>> Function()? saveToDownloads;
  final Future<void> Function() discard;
}

/// Decrypts an export's artifact for the system share sheet.
typedef PrepareShare =
    Future<Result<ShareHandle, VaultFailure>> Function(ExportId exportId);

/// The UI-facing Google Drive link: connect, disconnect, and the current
/// auth state. Sync engine internals stay behind [SyncController].
abstract interface class SyncLink {
  Future<CloudAuthState> authState();

  /// The signed-in account's email, or null when signed out — the same
  /// account the Drive uploads go to.
  Future<String?> accountEmail();

  /// Interactive sign-in (user tapped Connect); then uploads the keyring.
  Future<Result<void, VaultFailure>> connect({required DeviceId deviceId});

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
    required this.rotateKeys,
    required this.rotation,
    required this.mergeCloudKeyring,
    required this.storage,
    required this.analytics,
  });

  final VaultContext context;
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

  /// §8.6 key rotation: new master key, database rekeyed at once, the
  /// cloud keyring republished, then every blob header rewrapped in the
  /// background ([rotation] reports progress). Needs both factors (PIN +
  /// recovery passphrase), verified before anything is stored.
  final Future<Result<void, VaultFailure>> Function({
    required String recoveryPassphrase,
  })
  rotateKeys;

  /// Blobs still on retired epochs, as the background rewrap proceeds.
  final KeyRotationDriver rotation;

  /// Keys were rotated on another device (`KeyEpochUnknown` from sync):
  /// merge the newer epochs from the cloud keyring. Both factors again —
  /// the passphrase opens the keyring, the PIN wraps the keys here.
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
