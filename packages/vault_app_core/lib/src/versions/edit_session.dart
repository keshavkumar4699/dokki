/// An edit in progress: the ops the user lines up on an asset's current
/// version, previewed on a ≤1024 px scratch copy, committed as ONE
/// derived version by [EditSession.save] — the version graph is untouched
/// until then, and [EditSession.discard] leaves no trace. The previous
/// version stays in history exactly as a single commit would leave it
/// (§2.1, §10.5).
///
/// The preview is the one bounded plaintext the Dart side may hold (§8.4,
/// the same ≤1024 px JPEG class as thumbnails); the full-resolution pixels
/// are only ever touched natively, on Save.
library;

import 'dart:typed_data';

import 'package:vault_domain/vault_domain.dart';

import '../error_boundary.dart';
import 'version_use_cases.dart';

/// Opens an [EditSession] on an asset's current version.
final class StartEditSessionUseCase {
  const StartEditSessionUseCase({required this.services, this.detector});

  final VersionServices services;

  /// `null` where no edge detector is wired: the session then has no
  /// [EditSession.detect], and the UI leaves straightening out.
  final EdgeDetector? detector;

  bool get canDetect => detector != null;

  Future<Result<EditSession, VaultFailure>> execute(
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
        final preview = await services.images.preview(handle);
        return preview.map(
          (scratch) => EditSession._(
            services: services,
            detector: detector,
            assetId: assetId,
            baseVersionId: current.id,
            basePreview: scratch.blobRef.id,
            baseMeta: scratch.meta,
          ),
        );
      });
    });
  });
}

/// What [EditSession.save] did: the session's asset with its new
/// version current, and how the recipe fared on the siblings it was
/// also asked to reach.
final class EditSaved {
  const EditSaved({
    required this.asset,
    this.appliedAlsoTo = const [],
    this.failed = const {},
  });

  final Asset asset;
  final List<AssetId> appliedAlsoTo;
  final Map<AssetId, VaultFailure> failed;
}

final class EditSession {
  EditSession._({
    required VersionServices services,
    required EdgeDetector? detector,
    required this.assetId,
    required this.baseVersionId,
    required BlobId basePreview,
    required ImageMeta baseMeta,
  }) : _services = services,
       _detector = detector,
       _basePreview = basePreview,
       _baseMeta = baseMeta;

  final VersionServices _services;
  final EdgeDetector? _detector;
  final AssetId assetId;

  /// The version the recipe will derive from — the current one when the
  /// session opened. Save refuses to run over a version that moved.
  final VersionId baseVersionId;

  final BlobId _basePreview;
  final ImageMeta _baseMeta;

  /// The scratch blob holding the preview of [_ops] applied, or `null`
  /// while no op is pending (the base is the preview then).
  BlobId? _rendered;
  ImageMeta? _renderedMeta;
  final List<ImageOp> _ops = [];
  bool _closed = false;

  /// The pending recipe, in order.
  List<ImageOp> get ops => List.unmodifiable(_ops);

  bool get isDirty => _ops.isNotEmpty;

  bool get canDetect => _detector != null;

  /// Once saved or discarded; every other call throws.
  bool get isClosed => _closed;

  /// The preview's aspect after the pending ops (a quarter turn swaps
  /// it), for laying the image out before its bytes arrive.
  double get aspectRatio {
    final meta = _renderedMeta ?? _baseMeta;
    return meta.width <= 0 || meta.height <= 0 ? 1 : meta.width / meta.height;
  }

  void add(ImageOp op) {
    _assertOpen();
    _ops.add(op);
  }

  void addAll(Iterable<ImageOp> ops) {
    _assertOpen();
    _ops.addAll(ops);
  }

  /// Drops the last op; `null` when there was none.
  ImageOp? undo() {
    _assertOpen();
    return _ops.isEmpty ? null : _ops.removeLast();
  }

  /// The preview with every pending op applied, ≤1024 px on the long
  /// edge. Each call re-renders from the base, so the ops stay a plain
  /// list (an undo is just a shorter one); the previous scratch is
  /// purged.
  Future<Result<Uint8List, VaultFailure>> preview({
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    _assertOpen();
    final rendered = await _render(cancel: cancel);
    return rendered.asyncFlatMap(
      (blobId) => _services.blobStore
          .readSmall(blobId, maxBytes: previewReadCapBytes)
          .map(Uint8List.fromList),
    );
  });

  /// Runs the edge detector over the preview as it stands — after the
  /// pending ops, so the quad it returns is in the frame the user sees
  /// and a `PerspectiveOp` of it lands where the corners were dragged.
  /// `Ok(null)` is "nothing confident"; without a detector the session
  /// says so as a failure, not a guess.
  Future<Result<Quad?, VaultFailure>> detect({CancellationToken? cancel}) =>
      guardUseCase(() async {
        _assertOpen();
        final detector = _detector;
        if (detector == null) {
          return const Err(
            ImageProcessingFailed('detectDocument: no detector'),
          );
        }
        final rendered = await _render(cancel: cancel);
        return rendered.asyncFlatMap((blobId) async {
          final opened = await _services.blobStore.openRead(blobId);
          return opened.asyncFlatMap((handle) async {
            cancel?.throwIfCancelled();
            final detected = await detector.detect(handle);
            return detected.map(
              (quad) => quad != null && quad.isProper() ? quad : null,
            );
          });
        });
      });

  /// Commits the pending ops as one derived version of [baseVersionId]
  /// and closes the session. An empty recipe is a no-op that still
  /// closes. Refused when the asset's current version is no longer the
  /// one the session opened on (a peer's edit arrived, or history was
  /// switched underneath) — the user would be saving over pixels they
  /// never previewed.
  ///
  /// [applyAlsoTo] — the entry's other pages, or an ID's other side —
  /// each get the same recipe as a new version of their own current
  /// version, after this asset's commit; [progress] counts assets done
  /// over the total. A sibling that fails is reported in
  /// [EditSaved.failed] and the rest still run: what was saved stays
  /// saved, and the caller can say exactly which page did not take it.
  Future<Result<EditSaved, VaultFailure>> save({
    List<AssetId> applyAlsoTo = const [],
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    _assertOpen();
    final loaded = await _services.entries.findAsset(assetId);
    return loaded.asyncFlatMap((asset) async {
      if (asset.currentVersionId != baseVersionId) {
        return Err(
          InvalidAsset(
            'current version moved from $baseVersionId to '
            '${asset.currentVersionId} during the edit',
          ),
        );
      }
      final recipe = EditRecipe(List.unmodifiable(_ops));
      final commit = CommitEditUseCase(_services);
      final total = 1 + applyAlsoTo.length;
      final committed = await commit.execute(assetId, recipe, cancel: cancel);
      return committed.asyncMap((saved) async {
        await _dispose();
        progress?.call(1, total);
        final applied = <AssetId>[];
        final failed = <AssetId, VaultFailure>{};
        for (final (i, other) in applyAlsoTo.indexed) {
          cancel?.throwIfCancelled();
          final result = await commit.execute(other, recipe, cancel: cancel);
          result.fold((_) => applied.add(other), (f) => failed[other] = f);
          progress?.call(i + 2, total);
        }
        return EditSaved(asset: saved, appliedAlsoTo: applied, failed: failed);
      });
    });
  });

  /// Throws the pending ops and the scratch copies away.
  Future<void> discard() async {
    if (!_closed) {
      await _dispose();
    }
  }

  /// Read cap for the preview bytes: a ≤1024 px JPEG is well under it.
  static const previewReadCapBytes = 4 * 1024 * 1024;

  Future<Result<BlobId, VaultFailure>> _render({
    CancellationToken? cancel,
  }) async {
    if (_ops.isEmpty) {
      await _purgeRendered();
      return Ok(_basePreview);
    }
    final opened = await _services.blobStore.openRead(_basePreview);
    return opened.asyncFlatMap((handle) async {
      cancel?.throwIfCancelled();
      final applied = await _services.images.apply(
        handle,
        ops: List.unmodifiable(_ops),
        cancel: cancel,
      );
      return applied.asyncMap((image) async {
        await _purgeRendered();
        _rendered = image.blobRef.id;
        _renderedMeta = image.meta;
        return image.blobRef.id;
      });
    });
  }

  Future<void> _purgeRendered() async {
    final rendered = _rendered;
    _rendered = null;
    _renderedMeta = null;
    if (rendered != null) {
      await _services.blobStore.purge(rendered);
    }
  }

  Future<void> _dispose() async {
    _closed = true;
    await _purgeRendered();
    await _services.blobStore.purge(_basePreview);
  }

  void _assertOpen() {
    if (_closed) {
      throw StateError('edit session is closed');
    }
  }
}
