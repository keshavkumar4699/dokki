/// `SyncApplyPort`: the write surface the sync merge reducer replays
/// remote ops against (§9.3, §9.5).
///
/// Unlike `EntryRepository`, these methods take the REMOTE op's own HLC
/// and origin device verbatim — replay never mints new timestamps. All
/// methods are idempotent: replaying the same op twice is a no-op (P6).
library;

import '../failures/vault_failure.dart';
import '../ids.dart';
import '../result.dart';
import '../sync/hlc.dart';
import '../sync/tombstone.dart';

/// What an asset's current pointer looks like before a remote
/// `SetCurrentOp` is considered.
final class PointerState {
  const PointerState({required this.versionId, required this.hlc});

  final VersionId versionId;
  final Hlc hlc;
}

/// What this phone has noted of the edits of an entry: the timestamps of
/// its details, its pages and their versions, and the pages it holds.
typedef EntryEdits = ({Set<AssetId> assets, List<Hlc> stamps});

/// Where an entry or an asset stands on this phone when a peer's op about
/// it arrives.
enum EntityStanding {
  /// Never heard of: the op that creates it has not arrived yet.
  unknown,

  /// Here, live or deleted (stage one).
  present,

  /// Deleted, and its rows are already gone (stage two).
  purged,
}

abstract interface class SyncApplyPort {
  // ── Reads for conflict detection ─────────────────────────────────────

  Future<Result<EntityStanding, VaultFailure>> entryStanding(EntryId id);

  Future<Result<EntityStanding, VaultFailure>> assetStanding(AssetId id);

  /// The entry's last-write HLC, or null if it does not exist locally.
  Future<Result<Hlc?, VaultFailure>> entryHlc(EntryId id);

  /// Every edit of an entry noted here, whichever phone made it; nothing
  /// when it does not exist locally. Not only its last write: that one
  /// says nothing of a page another phone went on with.
  Future<Result<EntryEdits, VaultFailure>> entryEdits(EntryId id);

  /// The asset's current pointer (version + when it was set), or null if
  /// the asset does not exist locally.
  Future<Result<PointerState?, VaultFailure>> currentPointer(AssetId id);

  /// Whether a version row exists (any state: materialized or evicted).
  Future<Result<bool, VaultFailure>> versionExists(VersionId id);

  /// The lineage of [id] from itself to the root original, bounded at 64
  /// hops. Used to tell a fast-forward (our pointer is inside the remote
  /// version's ancestry) from a genuine fork (§9.5). Empty when the
  /// version is unknown.
  Future<Result<List<VersionId>, VaultFailure>> versionLineage(VersionId id);

  // ── Idempotent remote application ────────────────────────────────────

  /// Insert or LWW-update an entry from a remote `UpsertEntryOp`. The
  /// sealed fields travel opaque (§6 column encryption). Returns true if
  /// the local row changed.
  ///
  /// A deleted entry stays deleted: one whose tombstone arrived first is
  /// inserted as deleted, and one that is already purged is left out.
  Future<Result<bool, VaultFailure>> upsertEntryRemote({
    required EntryId id,
    required String type,
    required List<int>? sealedTitle,
    required List<int>? sealedNote,
    required List<int>? sealedTags,
    required DateTime createdAt,
    required DateTime? deletedAt,
    required Hlc updatedHlc,
    required DeviceId originDevice,
    String? folderId,
  });

  /// Insert or LWW-update a person's folder from a remote
  /// `UpsertFolderOp`; `null` fields are unchanged. A folder deleted by
  /// the op takes its entries out of it here too. Returns true if the
  /// local row changed.
  Future<Result<bool, VaultFailure>> upsertFolderRemote({
    required FolderId id,
    required List<int>? sealedName,
    required List<int>? sealedRelation,
    required List<int>? sealedBirthDate,
    required List<int>? sealedPhoto,
    required DateTime createdAt,
    required DateTime? deletedAt,
    required Hlc updatedHlc,
    required DeviceId originDevice,
  });

  /// Insert (or no-op update) an asset row from a remote `UpsertAssetOp`;
  /// its entry must be here. Deleted assets stay deleted, as for entries.
  /// When two phones each added a page in the same place, the one that
  /// arrives here second goes to the end.
  Future<Result<bool, VaultFailure>> upsertAssetRemote({
    required AssetId id,
    required EntryId entryId,
    required String role,
    required int ordinal,
    required DateTime createdAt,
    required DateTime? deletedAt,
    required Hlc updatedHlc,
    required DeviceId originDevice,
  });

  /// Insert a version row from a remote `AddVersionOp`; no-op when the
  /// version already exists (P6). Its asset, its parent version and its
  /// blob row ([markBlobRemoteOnly]) must be here.
  Future<Result<void, VaultFailure>> addVersionRemote({
    required VersionId id,
    required AssetId assetId,
    required VersionId? parentVersionId,
    required String kind,
    required int seq,
    required String? blobId,
    required String? recipeJson,
    required bool recipeDeterministic,
    required int width,
    required int height,
    required String mime,
    required String plaintextSha256,
    required int plaintextSize,
    required DateTime createdAt,
    required Hlc createdHlc,
    required DeviceId originDevice,
    required DateTime? evictedAt,
  });

  /// Move the current pointer after the reducer decided the remote op
  /// wins (fast-forward or provisional conflict winner). A version whose
  /// file was evicted here cannot be current (I3): the pointer stays.
  Future<Result<void, VaultFailure>> setCurrentRemote({
    required AssetId assetId,
    required VersionId versionId,
    required Hlc hlc,
  });

  /// Apply a remote page order (the reducer checked it is newer). Pages
  /// the order does not name, because the other phone did not know them,
  /// follow after the ones it does.
  Future<Result<void, VaultFailure>> reorderPagesRemote({
    required EntryId entryId,
    required List<AssetId> order,
    required Hlc hlc,
  });

  /// Soft-evict a version's binary (§10.3). Returns the blob the version
  /// held so the caller can drop its local file, or `null` when the row
  /// was unknown or already evicted (P6 idempotence reporting), or when
  /// the version is current here (I3).
  Future<Result<BlobId?, VaultFailure>> evictVersionRemote(
    VersionId id, {
    required DateTime evictedAt,
  });

  /// Record a remote tombstone and mark the entity deleted (stage one of
  /// two-stage deletion, §6.5). The first tombstone counts: another one
  /// for the same entity changes nothing here.
  Future<Result<void, VaultFailure>> applyTombstoneRemote({
    required TombstoneEntityKind entityKind,
    required String entityId,
    required Hlc deletedHlc,
    required DeviceId originDevice,
    required DateTime purgeAfter,
  });

  /// Pin a version (e.g. both sides of an `ASSET_CURRENT` conflict,
  /// §9.5). Idempotent by (versionId, reason, refId).
  Future<Result<void, VaultFailure>> pinVersion({
    required VersionId versionId,
    required String reason,
    required String refId,
  });

  /// Whether this device holds key [epoch] (`key_epochs` row). A peer's
  /// blob sealed under an epoch we do not have cannot be registered — the
  /// reducer turns that into [KeyEpochUnknown] instead of a foreign-key
  /// crash, so the UI can ask for the passphrase and merge the keyring.
  Future<Result<bool, VaultFailure>> keyEpochKnown(int epoch);

  /// Register a blob of [assetId] that the remote references but we have
  /// not downloaded: `blobs.local_state = REMOTE_ONLY`, no file on disk
  /// (§9.9 step 7).
  Future<Result<void, VaultFailure>> markBlobRemoteOnly({
    required BlobId blobId,
    required AssetId assetId,
    required int keyEpoch,
    required int plaintextSize,
    required String plaintextSha256,
    required String ciphertextSha256,
    required DateTime now,
  });

  /// A peer added a version to an asset that is already purged here: it
  /// had not heard of the deletion yet. Nothing is stored but the note
  /// that the cloud may hold one more file of the deleted item (§9.8).
  Future<Result<void, VaultFailure>> noteOrphanBlob({
    required AssetId assetId,
    required BlobId blobId,
  });
}
