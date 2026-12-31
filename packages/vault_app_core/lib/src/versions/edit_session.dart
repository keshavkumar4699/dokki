/// An edit in progress: the ops the user lines up on an asset's current
/// version, previewed on a ≤1024 px scratch copy, committed as ONE
/// derived version by [EditSession.save] — the version graph is untouched
/// until then, and [EditSession.discard] leaves no trace. The previous
/// version stays in history exactly as a single commit would leave it
/// (§2.1, §10.5).
///
/// Each op is pending for this image alone, or — a filter the user chose
/// for every page of a document or both sides of an ID — for its
/// siblings too; the editor's sliders are one [AdjustOp] slot at the end
/// of the recipe, changed in place rather than stacked.
///
/// The preview is the one bounded plaintext the Dart side may hold (§8.4,
/// the same ≤1024 px JPEG class as thumbnails); the full-resolution pixels
/// are only ever touched natively, on Save.
library;

import 'dart:typed_data';

import 'package:vault_domain/vault_domain.dart';

import '../assets/asset_importer.dart';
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
            source: current.blobId!,
            basePreview: scratch.blobRef.id,
            baseMeta: scratch.meta,
          ),
        );
      });
    });
  });

  /// The same edit again after the vault was locked and opened since
  /// (2026-12-22: the editor is kept under the lock). The lock closed the
  /// graph [previous] read through, so it can no longer render; this
  /// opens the same picture through this use case — the fresh graph's —
  /// and carries the unsaved edits over. [previous] is closed, and its
  /// scratch copies are purged through the fresh store (same files).
  ///
  /// Refused, and [previous] left as it was, when the picture moved on
  /// meanwhile (a peer's edit arrived): its edits were made on pixels
  /// that are no longer the current ones.
  Future<Result<EditSession, VaultFailure>> resume(
    EditSession previous, {
    CancellationToken? cancel,
  }) async {
    if (previous.isClosed) {
      throw StateError('edit session is closed');
    }
    final capture = previous.capture;
    final reopened = capture != null
        ? await executeOnCapture(capture, cancel: cancel)
        : await execute(previous.assetId!, cancel: cancel);
    switch (reopened) {
      case Err(:final error):
        return Err(error);
      case Ok(value: final session):
        if (session.baseVersionId != previous.baseVersionId) {
          await session.discard();
          return Err(
            InvalidAsset(
              'current version moved from ${previous.baseVersionId} to '
              '${session.baseVersionId} while the vault was locked',
            ),
          );
        }
        session._ops.addAll(previous._ops);
        session._adjust = previous._adjust;
        previous._closed = true;
        final stale = [previous._basePreview, ?previous._rendered];
        previous._rendered = null;
        for (final id in stale) {
          await services.blobStore.purge(id);
        }
        return Ok(session);
    }
  }

  /// Opens a session on a fresh capture that is not in the vault yet — a
  /// scanned page, a picked photo. Nothing is committed from it: the
  /// editor hands its ops to `SaveEditorUseCase`, which bakes them into
  /// the capture when the user saves.
  Future<Result<EditSession, VaultFailure>> executeOnCapture(
    ImportedBlob capture, {
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    final opened = await services.blobStore.openRead(capture.blob.id);
    return opened.asyncFlatMap((handle) async {
      cancel?.throwIfCancelled();
      final preview = await services.images.preview(handle);
      return preview.map(
        (scratch) => EditSession._(
          services: services,
          detector: detector,
          assetId: null,
          baseVersionId: null,
          source: capture.blob.id,
          basePreview: scratch.blobRef.id,
          baseMeta: scratch.meta,
          capture: capture,
        ),
      );
    });
  });
}

/// One pending op, and whether the siblings get it too.
final class _Pending {
  const _Pending(this.op, {required this.shared});

  final ImageOp op;
  final bool shared;
}

/// What [EditSession.save] did: the session's asset with its new
/// version current, and how the shared ops fared on the siblings they
/// were also asked to reach.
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

/// A picture to look at that is not the session's preview.
final class EditView {
  const EditView({required this.bytes, required this.aspectRatio});

  final Uint8List bytes;

  /// Width ÷ height.
  final double aspectRatio;
}

final class EditSession {
  EditSession._({
    required VersionServices services,
    required EdgeDetector? detector,
    required this.assetId,
    required this.baseVersionId,
    required BlobId source,
    required BlobId basePreview,
    required ImageMeta baseMeta,
    this.capture,
  }) : _services = services,
       _detector = detector,
       _source = source,
       _basePreview = basePreview,
       _baseMeta = baseMeta;

  final VersionServices _services;
  final EdgeDetector? _detector;

  /// The asset being edited; `null` for a [capture].
  final AssetId? assetId;

  /// The version the recipe will derive from — the current one when the
  /// session opened. Save refuses to run over a version that moved.
  /// `null` for a [capture].
  final VersionId? baseVersionId;

  /// A fresh capture the session edits instead of an asset: never saved
  /// by [save] — its ops are baked in by `SaveEditorUseCase`.
  final ImportedBlob? capture;

  bool get isCapture => capture != null;

  /// The picture at its full size, which the preview was made from.
  final BlobId _source;
  final BlobId _basePreview;
  final ImageMeta _baseMeta;

  /// The scratch blob holding the preview of [_ops] applied, or `null`
  /// while no op is pending (the base is the preview then).
  BlobId? _rendered;
  ImageMeta? _renderedMeta;
  final List<_Pending> _ops = [];
  AdjustOp? _adjust;
  bool _closed = false;

  /// The pending recipe for this image, in order: the ops as added, then
  /// the sliders. Two of them stand elsewhere.
  ///
  /// The eraser goes before the looks that were on already: it finds the
  /// paper, and the writing under a stain, best in the picture as it was
  /// photographed, and whatever look is chosen then meets clean paper.
  ///
  /// A backdrop waits for the looks — filters and sliders — chosen
  /// after it. Its colour is then the one that was picked, however dark
  /// the photo is made, and the person is cut out once for all of them.
  /// What moves pixels (a crop, a turn) keeps its side of both: the brush's
  /// strokes are places on the picture as it was there.
  List<ImageOp> get ops => _recipe(_ops.map((pending) => pending.op));

  /// The recipe with [linedUp] as the ops added so far.
  List<ImageOp> _recipe(Iterable<ImageOp> linedUp) {
    final ops = <ImageOp>[];
    for (final op in [...linedUp, ?_adjust]) {
      final to = op is EraseOp
          ? ops.lastIndexWhere((o) => o.reframes || o is EraseOp) + 1
          : ops.length;
      ops.insert(to, op);
    }
    final at = ops.lastIndexWhere((op) => op is BackgroundOp);
    if (at < 0) {
      return List.unmodifiable(ops);
    }
    final after = ops.skip(at + 1);
    return List.unmodifiable([
      ...ops.take(at),
      ...after.where((op) => !op.reframes),
      ops[at],
      ...after.where((op) => op.reframes),
    ]);
  }

  /// What the siblings get on [save]: the ops added with
  /// `alsoToSiblings`, in order. Never the sliders, a crop or a turn —
  /// those were made for this image.
  List<ImageOp> get sharedOps => List.unmodifiable([
    for (final pending in _ops)
      if (pending.shared) pending.op,
  ]);

  bool get hasSharedOps => _ops.any((pending) => pending.shared);

  /// The sliders as they stand; all zero when untouched.
  AdjustOp get adjustments => _adjust ?? const AdjustOp();

  bool get isDirty => _ops.isNotEmpty || _adjust != null;

  bool get canDetect => _detector != null;

  /// Once saved or discarded; every other call throws.
  bool get isClosed => _closed;

  /// The preview's aspect after the pending ops (a quarter turn swaps
  /// it), for laying the image out before its bytes arrive.
  double get aspectRatio {
    final meta = _renderedMeta ?? _baseMeta;
    return meta.width <= 0 || meta.height <= 0 ? 1 : meta.width / meta.height;
  }

  /// Lines [op] up; [alsoToSiblings] makes [save] apply it to the
  /// siblings named there as well.
  void add(ImageOp op, {bool alsoToSiblings = false}) {
    _assertOpen();
    _ops.add(_Pending(op, shared: alsoToSiblings));
  }

  void addAll(Iterable<ImageOp> ops, {bool alsoToSiblings = false}) {
    _assertOpen();
    _ops.addAll([for (final op in ops) _Pending(op, shared: alsoToSiblings)]);
  }

  /// Replaces every op lined up so far, for an editor that keeps the list
  /// itself — picking another filter takes the last one's place wherever
  /// it stands. The sliders stay as they are.
  void setOps(Iterable<ImageOp> ops) {
    _assertOpen();
    final next = [for (final op in ops) _Pending(op, shared: false)];
    _ops
      ..clear()
      ..addAll(next);
  }

  /// Drops the last added op; `null` when there was none. The sliders
  /// are not on this stack: [setAdjustments] puts them back.
  ImageOp? undo() {
    _assertOpen();
    return _ops.isEmpty ? null : _ops.removeLast().op;
  }

  /// Replaces the sliders; all zero clears them from the recipe.
  void setAdjustments(AdjustOp adjustments) {
    _assertOpen();
    _adjust = adjustments.isIdentity ? null : adjustments;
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

  /// The preview at half its size: quick enough to follow a finger on a
  /// slider. The full [preview] takes over when the finger lifts.
  ///
  /// With [instead], the picture as it would be with those ops lined up in
  /// the place of the ones that are, which stay: what a look not chosen yet
  /// would make of it.
  Future<Result<EditView, VaultFailure>> glance({
    Iterable<ImageOp>? instead,
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    _assertOpen();
    return _view(
      instead == null ? ops : _recipe(instead),
      decode: _half,
      cancel: cancel,
    );
  });

  /// The preview as it would be with [linedUp] in the place of the ops that
  /// are, which stay: what the eraser's brush makes of the picture, stroke
  /// by stroke.
  Future<Result<EditView, VaultFailure>> viewWith(
    Iterable<ImageOp> linedUp, {
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    _assertOpen();
    return _view(_recipe(linedUp), cancel: cancel);
  });

  /// The picture in the frame it has now and nothing else done to it — no
  /// look, no sliders, nothing erased, its own background: what all of those are judged
  /// against. It has the preview's size and, but for a thumb impression that
  /// Sharpen cut square, its shape.
  Future<Result<EditView, VaultFailure>> before({CancellationToken? cancel}) =>
      guardUseCase(() async {
        _assertOpen();
        final frame = ops.where((op) => op.reframes).toList();
        // What was framed inside the square Sharpen cuts has its place there.
        final framed = frame.lastIndexWhere(
          (op) => op is CropOp || op is PerspectiveOp,
        );
        return _view([
          for (final (i, op) in frame.indexed)
            if (op is! FilterOp || i < framed) op,
        ], cancel: cancel);
      });

  /// The decoder halves as long as this many pixels are left: once, for a
  /// 1024 px preview of any usual shape.
  static const _half = DecodeSpec(targetMaxPixels: 100 * 1000);

  /// The picture as far as its backdrop, for the brush over the cut-out:
  /// every op up to there, with [backdrop] in the place of the one that is
  /// on (at the end, when none is) — or without any, for the picture
  /// nobody was cut out of. A crop made after the backdrop is left out, so
  /// a place on this picture is a place in [BackgroundSpec.strokes].
  ///
  /// The pending ops stay as they are. The first picture with a backdrop
  /// takes the phone a second or more; it remembers the cut, and those
  /// after it are quick.
  Future<Result<EditView, VaultFailure>> viewBackdrop(
    BackgroundOp? backdrop, {
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    _assertOpen();
    final ops = this.ops;
    final at = ops.lastIndexWhere((op) => op is BackgroundOp);
    return _view([...at < 0 ? ops : ops.take(at), ?backdrop], cancel: cancel);
  });

  /// The preview with [ops] applied, as bytes; its scratch copy is gone
  /// again when this returns.
  Future<Result<EditView, VaultFailure>> _view(
    List<ImageOp> ops, {
    DecodeSpec? decode,
    CancellationToken? cancel,
  }) async {
    if (ops.isEmpty && decode == null) {
      return _services.blobStore
          .readSmall(_basePreview, maxBytes: previewReadCapBytes)
          .map(
            (bytes) => EditView(
              bytes: Uint8List.fromList(bytes),
              aspectRatio: _baseMeta.width / _baseMeta.height,
            ),
          );
    }
    final opened = await _services.blobStore.openRead(_basePreview);
    return opened.asyncFlatMap((handle) async {
      cancel?.throwIfCancelled();
      final applied = await _services.images.apply(
        handle,
        ops: ops,
        decode: decode,
        cancel: cancel,
      );
      return applied.asyncFlatMap((image) async {
        try {
          return await _services.blobStore
              .readSmall(image.blobRef.id, maxBytes: previewReadCapBytes)
              .map(
                (bytes) => EditView(
                  bytes: Uint8List.fromList(bytes),
                  aspectRatio: image.meta.width / image.meta.height,
                ),
              );
        } finally {
          await _services.blobStore.purge(image.blobRef.id);
        }
      });
    });
  }

  /// Runs the edge detector over the picture as it stands — after the
  /// pending ops, so the quad it returns is in the frame the user sees
  /// and a `PerspectiveOp` of it lands where the corners were dragged.
  /// While nothing is pending it reads the full-size picture, not the
  /// preview: a page is then cut to within a pixel or two of its edge.
  /// [held] is the outline the scanner was holding when this picture was
  /// taken. `Ok(null)` is "nothing confident"; without a detector the
  /// session says so as a failure, not a guess.
  Future<Result<Quad?, VaultFailure>> detect({
    Quad? held,
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    _assertOpen();
    final detector = _detector;
    if (detector == null) {
      return const Err(ImageProcessingFailed('detectDocument: no detector'));
    }
    final picture = ops.isEmpty
        ? Ok<BlobId, VaultFailure>(_source)
        : await _render(cancel: cancel);
    return picture.asyncFlatMap((blobId) async {
      final opened = await _services.blobStore.openRead(blobId);
      return opened.asyncFlatMap((handle) async {
        cancel?.throwIfCancelled();
        final detected = await detector.detect(handle, held: held);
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
  /// each get [sharedOps] as a new version of their own current version,
  /// after this asset's commit (nothing, when no op was shared);
  /// [progress] counts assets done over the total. A sibling that fails is reported in
  /// [EditSaved.failed] and the rest still run: what was saved stays
  /// saved, and the caller can say exactly which page did not take it.
  Future<Result<EditSaved, VaultFailure>> save({
    List<AssetId> applyAlsoTo = const [],
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    _assertOpen();
    final assetId = this.assetId;
    if (assetId == null) {
      throw StateError('a capture is saved by SaveEditorUseCase');
    }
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
      final recipe = EditRecipe(ops);
      final shared = sharedOps;
      final siblings = shared.isEmpty ? const <AssetId>[] : applyAlsoTo;
      final siblingRecipe = EditRecipe(shared);
      final commit = CommitEditUseCase(_services);
      final total = 1 + siblings.length;
      final committed = await commit.execute(assetId, recipe, cancel: cancel);
      return committed.asyncMap((saved) async {
        await _dispose();
        progress?.call(1, total);
        final applied = <AssetId>[];
        final failed = <AssetId, VaultFailure>{};
        for (final (i, other) in siblings.indexed) {
          cancel?.throwIfCancelled();
          final result = await commit.execute(
            other,
            siblingRecipe,
            cancel: cancel,
          );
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
    final ops = this.ops;
    if (ops.isEmpty) {
      await _purgeRendered();
      return Ok(_basePreview);
    }
    final opened = await _services.blobStore.openRead(_basePreview);
    return opened.asyncFlatMap((handle) async {
      cancel?.throwIfCancelled();
      final applied = await _services.images.apply(
        handle,
        ops: ops,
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
