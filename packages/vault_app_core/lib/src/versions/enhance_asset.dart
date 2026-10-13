/// `EnhanceAssetUseCase` (Phase 8): find the document's corners, then
/// commit a perspective correction as a new derived version.
///
/// Detection and application are separate steps (§5.3) so the UI can
/// show the detected corners for adjustment first — manual correction is
/// always available (§17 Phase 8 acceptance). A `null` quad from
/// [detect] is honest "nothing confident", never an error; [execute] is
/// the one-shot path (detect → apply) that turns it into an
/// [ImageProcessingFailed] so callers cannot mistake it for success.
library;

import 'package:vault_domain/vault_domain.dart';

import '../error_boundary.dart';
import 'version_use_cases.dart';

final class EnhanceAssetUseCase {
  const EnhanceAssetUseCase({required this.services, required this.detector});

  final VersionServices services;
  final EdgeDetector detector;

  /// The corners the detector proposes for the current version, or
  /// `null` when it has none it trusts (or the quad it returned is not
  /// one a warp could accept — that counts as "no quad", not a crash).
  Future<Result<Quad?, VaultFailure>> detect(
    AssetId assetId, {
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    final loaded = await services.entries.findAsset(assetId);
    return loaded.asyncFlatMap((asset) async {
      final current = asset.currentVersion;
      if (current == null || current.blobId == null) {
        return Err(MissingVersion(asset.currentVersionId));
      }
      if (current.awaitingDownload) {
        return Err(BlobNotDownloaded(current.blobId!));
      }
      final opened = await services.blobStore.openRead(current.blobId!);
      return opened.asyncFlatMap((handle) async {
        cancel?.throwIfCancelled();
        final detected = await detector.detect(handle);
        return detected.map(
          (quad) => quad != null && quad.isProper() ? quad : null,
        );
      });
    });
  });

  /// Commits `PerspectiveOp(quad)` on the current version. A quad the
  /// warp cannot accept is refused here, before any pixels move.
  Future<Result<Asset, VaultFailure>> apply(
    AssetId assetId,
    Quad quad, {
    ProgressSink? progress,
    CancellationToken? cancel,
  }) {
    if (!quad.isProper()) {
      return Future.value(
        const Err(ImageProcessingFailed('perspective: degenerate quad')),
      );
    }
    return CommitEditUseCase(services).execute(
      assetId,
      EditRecipe([PerspectiveOp(quad)]),
      progress: progress,
      cancel: cancel,
    );
  }

  /// One shot: detect, then apply. No confident quad is a failure the
  /// caller must show, never a silent no-op.
  Future<Result<Asset, VaultFailure>> execute(
    AssetId assetId, {
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    final detected = await detect(assetId, cancel: cancel);
    return detected.asyncFlatMap((quad) async {
      if (quad == null) {
        return const Err(
          ImageProcessingFailed('detectDocument: no confident quad'),
        );
      }
      return apply(assetId, quad, cancel: cancel);
    });
  });
}
