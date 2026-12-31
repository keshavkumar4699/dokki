/// `ExportEngineImpl`: the §11.3 pipeline, orchestrated in Dart.
///
/// Validate → resolve → (raster: decode/raster → size-solve → encode) or
/// (pdf: layout → compose) → seal → record. Steps that touch pixels go
/// through the `RasterEngine` seam; the engine itself never holds a
/// bitmap. Every outcome after resolution — success, failure or
/// cancellation — leaves an `export_records` row, because the history is
/// the product (§11.7).
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:vault_domain/vault_domain.dart';

import 'error_boundary.dart';
import 'jpeg_padding.dart';
import 'layout_engine.dart';
import 'size_solver.dart';
import 'validation.dart';

/// Pipeline stages reported through the `ProgressSink` as `(stage, of)`.
enum ExportStage { validate, resolve, raster, solve, encode, seal, record }

final class ExportEngineImpl implements ExportEngine {
  const ExportEngineImpl({
    required this.entries,
    required this.blobStore,
    required this.raster,
    required this.resolver,
    required this.clock,
    required this.ids,
    required this.deviceId,
    this.pdf,
    this.painter,
    this.solver = const SizeSolver(),
    this.layout = const LayoutEngine(),
    this.artifactTtl = const Duration(days: 7),
    this.shareWindow = const Duration(hours: 1),
    this.liveRasterBudgetPixels = 16 * 1000 * 1000,
  });

  final EntryRepository entries;
  final BlobStore blobStore;
  final RasterEngine raster;
  final ExportSourceResolver resolver;

  /// `null` until Phase 6: PDF requests fail validation as unsupported.
  final PdfComposer? pdf;

  /// Draws what goes on the copy. Without one a request with marks fails:
  /// a copy that was to hide something never leaves without it.
  final MarkPainter? painter;
  final SizeSolver solver;
  final LayoutEngine layout;
  final Clock clock;
  final IdGenerator ids;
  final DeviceId deviceId;

  /// How long a retained artifact lives before GC releases it.
  final Duration artifactTtl;

  /// PDF pages whose prepared rasters, summed, fit under this many pixels
  /// stay alive across the size solver's quality probes (one decode per
  /// DPI round). Above it — a 50-page scan — each page is decoded, encoded
  /// and released on every compose, so peak native memory is one page,
  /// never the document (R2, §17 Phase 6 "without OOM").
  final int liveRasterBudgetPixels;

  /// How long an artifact that was *not* retained stays shareable from
  /// the history before GC releases it: long enough to cover the share
  /// that follows the export (and a lock/unlock in between), short enough
  /// that nothing lingers. Retention proper (§11.7) is opt-in.
  final Duration shareWindow;

  /// Print resolution: what a page starts at, and what a sheet of several
  /// pictures is worth in pixels.
  static const printDpi = 300;

  Set<OutputFormat> get supportedFormats => {
    OutputFormat.jpeg,
    OutputFormat.png,
    if (pdf != null) OutputFormat.pdf,
  };

  @override
  Future<Result<ExportResult, VaultFailure>> run(
    ExportRequest request, {
    ProgressSink? progress,
    CancellationToken? cancel,
    bool retainArtifact = false,
  }) async {
    final startedAt = clock.now();
    final exportId = ids.newEntityId();
    void stage(ExportStage s) =>
        progress?.call(s.index, ExportStage.values.length);

    stage(ExportStage.validate);
    final validated = validateExportRequest(
      request,
      supportedFormats: supportedFormats,
    );
    if (validated.isErr) {
      return Err(validated.errOrNull!);
    }
    final plan = validated.okOrNull!.plan;

    stage(ExportStage.resolve);
    final resolved = await _resolve(request);
    if (resolved.isErr) {
      return Err(resolved.errOrNull!);
    }
    final parts = resolved.okOrNull!;
    final pictures = [for (final part in parts) ...part.pictures];
    final sources = [for (final picture in pictures) ...picture.sources];
    final entryId = sources.first.entryId;

    final outcome = await guardExport('run', () async {
      cancel?.throwIfCancelled();
      final warnings = <ExportWarning>{
        for (final source in sources) ...source.warnings,
      };
      _checkMarks(request.marks, pictures);
      final marks = _Marks(painter, request.marks);
      if (request.format == OutputFormat.pdf) {
        return _runPdf(request, parts, marks, warnings, stage, cancel);
      }
      if (pictures.length > 1) {
        throw const ExportException(
          UnsupportedFormat('multi-image raster export; use pdf'),
        );
      }
      return _runRaster(
        request,
        plan!,
        pictures.single,
        marks,
        warnings,
        stage,
        cancel,
      );
    });

    stage(ExportStage.record);
    final finishedAt = clock.now();
    final duration = finishedAt.difference(startedAt);
    return switch (outcome) {
      Ok(:final value) => _recordSuccess(
        exportId,
        entryId,
        request,
        sources,
        value,
        startedAt,
        duration,
        retainArtifact,
      ),
      Err(:final error) => _recordFailure(
        exportId,
        entryId,
        request,
        sources,
        error,
        startedAt,
        duration,
      ),
    };
  }

  // ── What leaves ─────────────────────────────────────────────────────────

  /// Each part's pictures, in the order they go out.
  Future<Result<List<_Part>, VaultFailure>> _resolve(
    ExportRequest request,
  ) async {
    final parts = <_Part>[];
    for (final ExportPart(:source, :sheet, :page) in partsOf(request)) {
      final resolved = await resolver.resolve(source);
      if (resolved case Err(:final error)) {
        return Err(error);
      }
      final found = resolved.okOrNull!;
      if (found.isEmpty) {
        return const Err(InvalidExportDimensions('nothing to export'));
      }
      if (sheet != null && sheet.cells.length < found.length) {
        return const Err(
          InvalidExportDimensions('the sheet has no place for every picture'),
        );
      }
      parts.add(
        _Part(
          sheet == null
              ? [
                  for (final one in found) _Picture([one]),
                ]
              : [_Picture(found, sheet: sheet)],
          page: page,
        ),
      );
    }
    return Ok(parts);
  }

  /// A mark must have its picture, and a bar that hides something must lie
  /// on the very picture it was laid on: on another version it could miss
  /// what it was to hide.
  static void _checkMarks(List<CopyMark> marks, List<_Picture> pictures) {
    for (final mark in marks) {
      final on = mark.on;
      if (on != null && (on < 0 || on >= pictures.length)) {
        throw const ExportException(
          InvalidExportDimensions('a mark has no picture to go on'),
        );
      }
      if (mark is! CoverMark) {
        continue;
      }
      for (final (index, picture) in pictures.indexed) {
        for (final source in picture.sources) {
          if (mark.isOn(index) &&
              source.versionId != source.requestedVersionId) {
            throw ExportException(MissingVersion(source.requestedVersionId));
          }
        }
      }
    }
  }

  Future<List<BlobHandle>> _open(_Picture picture) async => [
    for (final source in picture.sources)
      _unwrap(await blobStore.openRead(source.blobId)),
  ];

  /// [picture] decoded as [plan] says, put together first if it is made of
  /// several.
  Future<Result<PreparedRaster, VaultFailure>> _prepare(
    _Picture picture,
    List<BlobHandle> handles,
    RasterPlan plan,
    CancellationToken? cancel,
  ) {
    final sheet = picture.sheet;
    if (sheet == null) {
      return raster.prepare(handles.single, plan: plan, cancel: cancel);
    }
    return raster.prepareSheet(
      handles,
      plan: SheetPlan(
        width: plan.width!,
        height: plan.height!,
        cells: LayoutEngine.sheetCells(
          sheet,
          count: handles.length,
          width: plan.width!,
          height: plan.height!,
        ),
        color: plan.color,
        patches: plan.patches,
        maxDecodedPixels: plan.maxDecodedPixels,
      ),
      cancel: cancel,
    );
  }

  // ── Raster path ─────────────────────────────────────────────────────────

  Future<_Produced> _runRaster(
    ExportRequest request,
    RasterPlan asked,
    _Picture picture,
    _Marks marks,
    Set<ExportWarning> warnings,
    void Function(ExportStage) stage,
    CancellationToken? cancel,
  ) async {
    stage(ExportStage.raster);
    final handles = await _open(picture);
    final out = picture.outputFor(asked);
    final plan = asked.copyWith(
      // A sheet has no pixels of its own to keep: its size is always said.
      width: picture.sheet == null ? null : out.width,
      height: picture.sheet == null ? null : out.height,
      patches: await marks.on(0, out.width, out.height),
    );
    final prepared = _unwrap(await _prepare(picture, handles, plan, cancel));
    try {
      if (prepared.width > prepared.sourceWidth ||
          prepared.height > prepared.sourceHeight) {
        warnings.add(ExportWarning.upscaledBeyondSource);
      }
      if (plan.fit == FitMode.stretch &&
          plan.width != null &&
          plan.height != null &&
          !_sameAspect(
            prepared.sourceWidth,
            prepared.sourceHeight,
            plan.width!,
            plan.height!,
          )) {
        warnings.add(ExportWarning.aspectRatioAdjusted);
      }

      stage(ExportStage.solve);
      final solution = await solver.solve(
        prepared,
        format: request.format,
        spec: request.quality,
        cancel: cancel,
      );
      try {
        switch (solution.outcome) {
          case SizeUnattainableOutcome(:final bestBytes):
            throw ExportException(
              SizeUnattainable(bestBytes, request.quality.maxBytes!),
            );
          case SizeApproximate():
            warnings.add(ExportWarning.targetSizeMissed);
          case SizeMet():
            break;
        }
        if (solution.minBytesMissed) {
          warnings.add(ExportWarning.belowMinimumSize);
        }
        if (solution.qualityFloorReached) {
          warnings.add(ExportWarning.qualityFloorReached);
        }
        if (solution.downscaleRounds > 0) {
          // The size range is the promise; the pixel count was the
          // preference. Say which one gave way.
          warnings.add(ExportWarning.dimensionsReducedForSize);
        }

        stage(ExportStage.encode);
        cancel?.throwIfCancelled();
        final encoded = await solution.raster.encode(
          request.format,
          solution.quality,
        );
        var bytes = encoded.bytes;
        final floor = request.quality.minBytes;
        if (floor != null &&
            bytes.length < floor &&
            request.format == OutputFormat.jpeg &&
            request.extensions[exportPadToMinimumBytes] == true) {
          bytes = padJpegTo(bytes, floor);
          warnings
            ..remove(ExportWarning.belowMinimumSize)
            ..add(ExportWarning.paddedToMinimumSize);
        }

        stage(ExportStage.seal);
        final artifact = _unwrap(
          await blobStore.write(
            Stream.value(bytes),
            storageClass: StorageClass.exportArtifact,
            expectedSize: bytes.length,
            cancel: cancel,
          ),
        );
        return _Produced(
          artifact: artifact,
          width: encoded.width,
          height: encoded.height,
          pageCount: 1,
          quality: solution.quality,
          dpi: _dpiOf(request.raster),
          warnings: warnings.toList(growable: false),
        );
      } finally {
        if (!identical(solution.raster, prepared)) {
          solution.raster.dispose();
        }
      }
    } finally {
      prepared.dispose();
    }
  }

  // ── PDF path ────────────────────────────────────────────────────────────

  Future<_Produced> _runPdf(
    ExportRequest request,
    List<_Part> parts,
    _Marks marks,
    Set<ExportWarning> warnings,
    void Function(ExportStage) stage,
    CancellationToken? cancel,
  ) async {
    final composer = pdf;
    if (composer == null) {
      throw const ExportException(UnsupportedFormat('application/pdf'));
    }
    // A caption is printed under each image; the geometry reserves a
    // fixed strip for it inside every cell.
    final caption = request.caption != null && !request.caption!.isEmpty
        ? request.caption
        : null;
    final band = caption?.heightMm ?? 0.0;
    PageLayoutSpec banded(PageLayoutSpec spec) =>
        band > 0 ? spec.withCaptionBand(band) : spec;
    final page = banded(request.page!);
    const initialDpi = printDpi;
    // Every part starts a page of its own and sits on it its own way; the
    // paper is the same for all of them.
    final pictures = <_Picture>[];
    final placements = <PlacedCell>[];
    for (final part in parts) {
      final own = part.page;
      final placed = layout.layout(
        own == null ? page : banded(own.onPaperOf(page)),
        [for (final picture in part.pictures) picture.size],
      );
      final firstPage = LayoutEngine.pageCount(placements);
      for (final cell in placed) {
        placements.add(
          PlacedCell(
            pageIndex: firstPage + cell.pageIndex,
            frame: cell.frame,
            contentIndex: pictures.length + cell.contentIndex,
          ),
        );
      }
      pictures.addAll(part.pictures);
    }
    // A copy is another placement of the same image, so a picture's
    // raster plan comes from its first placement (they are all one size).
    final firstPlacement = <int, RectMm>{};
    for (final cell in placements) {
      firstPlacement.putIfAbsent(cell.contentIndex, () => cell.frame);
    }
    stage(ExportStage.raster);
    final handles = <List<BlobHandle>>[];
    for (final picture in pictures) {
      cancel?.throwIfCancelled();
      handles.add(await _open(picture));
    }

    // Pixels stay in the raster engine (native on device, M10): each
    // image is decoded at the smallest sufficient scale and sized to its
    // frame; every quality probe then costs one JPEG encode of that
    // bounded bitmap, and the composer only ever sees those bytes.
    //
    // Two regimes, chosen per DPI round by the pixel budget: a short
    // document keeps its rasters alive across the probes (one decode per
    // round); a long one gets streamed rasters that decode, encode and
    // release page by page inside every compose, so peak memory is one
    // page whatever the page count.
    ({int width, int height}) needFor(int i, int dpi) {
      final frame = firstPlacement[i] ?? placements[i].frame;
      final own = pictures[i].pixels;
      return embeddedPixels(
        band > 0
            ? RectMm(frame.left, frame.top, frame.width, frame.height - band)
            : frame,
        dpi,
        sourceWidth: own.width,
        sourceHeight: own.height,
      );
    }

    /// Picture [i] decoded at [size] with its marks on, or the failure
    /// that names it.
    Future<PreparedRaster> prepareAt(
      int i,
      ({int width, int height}) size,
    ) async {
      final prepared = await _prepare(
        pictures[i],
        handles[i],
        RasterPlan(
          width: size.width,
          height: size.height,
          color: request.color,
          patches: await marks.on(i, size.width, size.height),
        ),
        cancel,
      );
      return prepared.fold(
        (r) => r,
        (failure) => throw ExportException(
          PdfGenerationFailed(pageIndex: i, cause: failure),
        ),
      );
    }

    var rasters = <PreparedRaster>[];
    var rastersDpi = 0;
    void disposeRasters() {
      for (final r in rasters) {
        r.dispose();
      }
      rasters = [];
    }

    Future<void> prepareRound(int dpi) async {
      disposeRasters();
      final sizes = [for (var i = 0; i < pictures.length; i++) needFor(i, dpi)];
      var pixels = 0;
      for (final size in sizes) {
        pixels += size.width * size.height;
      }
      if (pixels > liveRasterBudgetPixels) {
        rasters = [
          for (final (i, size) in sizes.indexed)
            _StreamedRaster(
              () => prepareAt(i, size),
              width: size.width,
              height: size.height,
            ),
        ];
        rastersDpi = dpi;
        return;
      }
      final prepared = <PreparedRaster>[];
      var complete = false;
      try {
        for (final (i, size) in sizes.indexed) {
          cancel?.throwIfCancelled();
          prepared.add(await prepareAt(i, size));
        }
        complete = true;
      } finally {
        if (!complete) {
          // A later image failed or was cancelled: nothing keeps the
          // earlier bitmaps alive.
          for (final r in prepared) {
            r.dispose();
          }
        }
      }
      rasters = prepared;
      rastersDpi = dpi;
    }

    // §11.4 PDF size targeting, honestly: binary-search JPEG quality, then
    // shrink the effective DPI in rounds. `maxBytes` is a hard constraint
    // and exceeding it fails; `targetBytes` is best effort + a warning.
    final spec = request.quality;
    final target = spec.targetBytes;
    final max = spec.maxBytes;
    final limit = target ?? max;
    final floor = spec.minQualityFloor;
    final requested = spec.quality ?? solver.defaultQuality;

    // The composer's own per-image progress is not forwarded: the sink
    // speaks in pipeline stages (§11.3) and a page count would read as
    // one. Stages are reported around the search instead.
    Future<List<int>> composeAt(int quality, int dpi) async {
      cancel?.throwIfCancelled();
      if (rasters.isEmpty || rastersDpi != dpi) {
        await prepareRound(dpi);
      }
      return _unwrap(
        await composer.compose(
          PdfComposeRequest(
            spec: page,
            placements: placements,
            images: rasters,
            quality: quality,
            effectiveDpi: dpi,
            color: request.color,
            caption: band > 0 ? caption : null,
          ),
          cancel: cancel,
        ),
      );
    }

    bool withinTarget(int bytes) =>
        target != null &&
        (bytes - target).abs() <= target * solver.tolerance &&
        bytes <= target;

    List<int> accepted;
    var acceptedQ = requested;
    var acceptedDpi = initialDpi;

    try {
      if (limit == null) {
        stage(ExportStage.encode);
        accepted = await composeAt(requested, initialDpi);
      } else {
        stage(ExportStage.solve);
        var dpi = initialDpi;
        var rounds = 0;
        List<int>? chosen;
        while (chosen == null) {
          final first = await composeAt(requested, dpi);
          List<int>? under; // largest bytes ≤ limit (closest from below)
          var underQ = requested;
          var smallest = first; // smallest bytes seen this round
          var smallestQ = requested;
          if (first.length <= limit) {
            // Under the cap; if a target was set and missed by more than
            // the tolerance, that is a warning, not a search (M13).
            under = first;
          } else {
            // Binary search quality in [floor, requested - 1].
            var lo = floor;
            var hi = requested - 1;
            var probes = solver.maxProbes;
            while (lo <= hi && probes > 0) {
              final mid = (lo + hi) ~/ 2;
              final bytes = await composeAt(mid, dpi);
              probes--;
              if (bytes.length < smallest.length) {
                smallest = bytes;
                smallestQ = mid;
              }
              if (bytes.length <= limit) {
                if (under == null || bytes.length > under.length) {
                  under = bytes;
                  underQ = mid;
                }
                if (withinTarget(bytes.length)) {
                  break;
                }
                lo = mid + 1;
              } else {
                hi = mid - 1;
              }
            }
            if (under == null && smallestQ != floor) {
              // The search may have skipped the floor itself.
              final atFloor = await composeAt(floor, dpi);
              if (atFloor.length < smallest.length) {
                smallest = atFloor;
                smallestQ = floor;
              }
              if (atFloor.length <= limit) {
                under = atFloor;
                underQ = floor;
              }
            }
          }
          if (under != null) {
            chosen = under;
            acceptedQ = underQ;
            acceptedDpi = dpi;
            if (target != null && !withinTarget(under.length)) {
              warnings.add(ExportWarning.targetSizeMissed);
            }
            if (first.length > limit && underQ <= floor) {
              warnings.add(ExportWarning.qualityFloorReached);
            }
            break;
          }
          // Nothing at this DPI fits under the limit.
          if (max == null || smallest.length <= max) {
            // Only a best-effort target was missed (or the hard cap holds
            // anyway): return the smallest attempt with a warning (M13).
            chosen = smallest;
            acceptedQ = smallestQ;
            acceptedDpi = dpi;
            warnings
              ..add(ExportWarning.targetSizeMissed)
              ..add(ExportWarning.qualityFloorReached);
            break;
          }
          if (!spec.allowDownscale || rounds >= solver.maxDownscaleRounds) {
            throw ExportException(SizeUnattainable(smallest.length, max));
          }
          final shrink = (math.sqrt(limit / smallest.length) * 0.95).clamp(
            0.05,
            0.95,
          );
          final nextDpi = (dpi * shrink).round();
          if (nextDpi >= dpi) {
            throw ExportException(SizeUnattainable(smallest.length, max));
          }
          dpi = nextDpi;
          rounds++;
        }
        accepted = chosen;
      }

      // §11.4 the other direction: raised quality (never touched by the
      // search above once it lands under the cap) trying to clear
      // `minBytes`, on the same rasters/dpi so nothing re-decodes.
      // Skipped for a pinned `quality` — the same promise `targetBytes`
      // already keeps — same as the raster path.
      final min = spec.minBytes;
      if (min != null && spec.quality == null && accepted.length < min) {
        stage(ExportStage.solve);
        final grown = await _growPdfToMinimum(
          accepted,
          acceptedQ,
          acceptedDpi,
          min: min,
          max: max,
          composeAt: composeAt,
          cancel: cancel,
        );
        accepted = grown.bytes;
        acceptedQ = grown.quality;
        if (!grown.met) {
          warnings.add(ExportWarning.belowMinimumSize);
        }
      }
    } finally {
      disposeRasters();
    }

    stage(ExportStage.seal);
    final artifact = _unwrap(
      await blobStore.write(
        Stream.value(accepted),
        storageClass: StorageClass.exportArtifact,
        expectedSize: accepted.length,
        cancel: cancel,
      ),
    );
    final paper = orientedPaperMm(page);
    return _Produced(
      artifact: artifact,
      width: paper.width.round(),
      height: paper.height.round(),
      pageCount: LayoutEngine.pageCount(placements),
      quality: acceptedQ,
      dpi: acceptedDpi,
      warnings: warnings.toList(growable: false),
    );
  }

  /// §11.4 min-size growth for the PDF path: [fromBytes] (composed at
  /// [fromQuality]/[dpi]) undershoots [min] — binary-search quality
  /// upward at the same DPI for the smallest one that clears it without
  /// stepping past [max] (`null` = no ceiling). Same monotonic-quality
  /// assumption, and the same "closest from the acceptable side" choice
  /// among candidates, as `SizeSolver._growToMinimum`; kept as a
  /// separate small routine rather than sharing that one because this
  /// path measures by actually composing (there is no cheaper
  /// measure-only step for a PDF the way there is for a raster).
  Future<({List<int> bytes, int quality, bool met})> _growPdfToMinimum(
    List<int> fromBytes,
    int fromQuality,
    int dpi, {
    required int min,
    required int? max,
    required Future<List<int>> Function(int quality, int dpi) composeAt,
    CancellationToken? cancel,
  }) async {
    var bestQuality = fromQuality;
    var best = fromBytes;
    var lo = fromQuality + 1;
    var hi = 100;
    var budget = solver.maxProbes;
    while (lo <= hi && budget > 0) {
      cancel?.throwIfCancelled();
      final mid = (lo + hi) ~/ 2;
      final candidate = await composeAt(mid, dpi);
      budget--;
      if (max != null && candidate.length > max) {
        hi = mid - 1;
        continue;
      }
      final candidateMeets = candidate.length >= min;
      final bestMeets = best.length >= min;
      final better = candidateMeets != bestMeets
          ? candidateMeets
          : (candidateMeets
                ? candidate.length < best.length
                : candidate.length > best.length);
      if (better) {
        bestQuality = mid;
        best = candidate;
      }
      if (candidateMeets) {
        hi = mid - 1;
      } else {
        lo = mid + 1;
      }
    }
    return (bytes: best, quality: bestQuality, met: best.length >= min);
  }

  // ── Recording (step 8) ──────────────────────────────────────────────────

  Future<Result<ExportResult, VaultFailure>> _recordSuccess(
    ExportId exportId,
    EntryId entryId,
    ExportRequest request,
    List<ResolvedSource> sources,
    _Produced produced,
    DateTime createdAt,
    Duration duration,
    bool retainArtifact,
  ) async {
    final record = ExportRecord(
      id: exportId,
      entryId: entryId,
      request: request,
      format: request.format.dbValue,
      layout: request.page?.layout.dbValue,
      paperSize: request.page?.paper.name.toUpperCase(),
      outWidth: produced.width,
      outHeight: produced.height,
      dpi: produced.dpi,
      quality: produced.quality,
      targetBytes: request.quality.targetBytes,
      maxBytes: request.quality.maxBytes,
      actualBytes: produced.artifact.plaintextSize,
      pageCount: produced.pageCount,
      status: ExportStatus.success.dbValue,
      warningsJson: jsonEncode([for (final w in produced.warnings) w.name]),
      durationMs: duration.inMilliseconds,
      artifactBlobId: produced.artifact.id,
      artifactBlob: produced.artifact,
      retainArtifact: retainArtifact,
      artifactExpiresAt: createdAt.add(
        retainArtifact ? artifactTtl : shareWindow,
      ),
      createdAt: createdAt,
      originDevice: deviceId,
      sources: _sourceRows(sources),
    );
    final stored = await entries.recordExport(record);
    if (stored.isErr) {
      // An unrecorded artifact is an orphan; don't leave it on disk.
      await blobStore.purge(produced.artifact.id);
      return Err(stored.errOrNull!);
    }
    return Ok(
      ExportResult(
        id: exportId,
        artifactBlobId: produced.artifact.id,
        format: request.format,
        actualBytes: produced.artifact.plaintextSize,
        outWidth: produced.width,
        outHeight: produced.height,
        effectiveDpi: produced.dpi,
        pageCount: produced.pageCount,
        appliedQuality: produced.quality,
        warnings: produced.warnings,
        duration: duration,
      ),
    );
  }

  Future<Result<ExportResult, VaultFailure>> _recordFailure(
    ExportId exportId,
    EntryId entryId,
    ExportRequest request,
    List<ResolvedSource> sources,
    VaultFailure failure,
    DateTime createdAt,
    Duration duration,
  ) async {
    final cancelled = failure is OperationCancelled;
    await entries.recordExport(
      ExportRecord(
        id: exportId,
        entryId: entryId,
        request: request,
        format: request.format.dbValue,
        layout: request.page?.layout.dbValue,
        paperSize: request.page?.paper.name.toUpperCase(),
        targetBytes: request.quality.targetBytes,
        maxBytes: request.quality.maxBytes,
        status:
            (cancelled ? ExportStatus.cancelled : ExportStatus.failed).dbValue,
        failureCode: cancelled ? null : failure.code,
        durationMs: duration.inMilliseconds,
        createdAt: createdAt,
        originDevice: deviceId,
        sources: _sourceRows(sources),
      ),
    );
    return Err(failure);
  }

  static List<({String versionId, int ordinal})> _sourceRows(
    List<ResolvedSource> sources,
  ) => [
    for (var i = 0; i < sources.length; i++)
      (versionId: sources[i].versionId, ordinal: i),
  ];

  /// The pixel size an image needs for [frame] at [dpi] (§11.4): a
  /// 4000 px scan in a 90 mm cell at 300 DPI needs about 1063 px — anything
  /// beyond that is pure waste. Shrink only: upscaling buys nothing but
  /// bytes. Pure geometry; unit-tested directly.
  static ({int width, int height}) embeddedPixels(
    RectMm frame,
    int dpi, {
    required int sourceWidth,
    required int sourceHeight,
  }) {
    final wantW = (frame.width / 25.4 * dpi).round().clamp(1, 1 << 20);
    final wantH = (frame.height / 25.4 * dpi).round().clamp(1, 1 << 20);
    if (sourceWidth <= wantW && sourceHeight <= wantH) {
      return (width: sourceWidth, height: sourceHeight);
    }
    final scale = wantW / sourceWidth < wantH / sourceHeight
        ? wantW / sourceWidth
        : wantH / sourceHeight;
    return (
      width: (sourceWidth * scale).round().clamp(1, 1 << 20),
      height: (sourceHeight * scale).round().clamp(1, 1 << 20),
    );
  }

  static int? _dpiOf(RasterSpec? raster) =>
      raster == null || raster.unit == DimensionUnit.px ? null : raster.dpi;

  static bool _sameAspect(int w1, int h1, int w2, int h2) =>
      ((w1 / h1) - (w2 / h2)).abs() < 0.01;

  static T _unwrap<T>(Result<T, VaultFailure> result) => result.fold(
    (value) => value,
    (failure) => throw ExportException(failure),
  );
}

/// One item of what leaves, on pages of its own.
final class _Part {
  const _Part(this.pictures, {this.page});

  final List<_Picture> pictures;
  final PageLayoutSpec? page;
}

/// One picture that leaves: a source as it is, or several put together.
final class _Picture {
  const _Picture(this.sources, {this.sheet});

  /// A single one unless there is a [sheet] for them.
  final List<ResolvedSource> sources;
  final SheetSpec? sheet;

  /// Its size before it is fitted anywhere: a source's own pixels, a
  /// sheet's at print resolution.
  ({int width, int height}) get pixels {
    final sheet = this.sheet;
    if (sheet == null) {
      final meta = sources.single.meta;
      return (width: meta.width, height: meta.height);
    }
    int px(double mm) =>
        math.max(1, (mm / 25.4 * ExportEngineImpl.printDpi).round());
    return (width: px(sheet.widthMm), height: px(sheet.heightMm));
  }

  /// The same in millimetres at print resolution: the layout only needs
  /// the aspect ratio for `fitCell`/`fillCell`, but `actualSize` places
  /// the image at the size it would print at.
  SizeMm get size {
    final own = pixels;
    return SizeMm(
      own.width * 25.4 / ExportEngineImpl.printDpi,
      own.height * 25.4 / ExportEngineImpl.printDpi,
    );
  }

  /// The pixels [plan] makes of it.
  ({int width, int height}) outputFor(RasterPlan plan) {
    final own = pixels;
    final (width, height) = (plan.width, plan.height);
    if (width == null && height == null) {
      return own;
    }
    final aspect = own.width / own.height;
    final wide = width ?? math.max(1, (height! * aspect).round());
    final high = height ?? math.max(1, (width! / aspect).round());
    if (sheet == null && plan.fit != FitMode.contain) {
      return (width: wide, height: high);
    }
    final scale = math.min(wide / own.width, high / own.height);
    return (
      width: (own.width * scale).round().clamp(1, wide),
      height: (own.height * scale).round().clamp(1, high),
    );
  }
}

/// The drawings for a request's marks. Each set of them is painted once
/// for a size: a search for the right quality asks for the same page again
/// and again.
final class _Marks {
  _Marks(this._painter, this._marks);

  final MarkPainter? _painter;
  final List<CopyMark> _marks;
  final _painted = <(String, int, int), List<RasterPatch>>{};

  /// What goes on picture [index], which comes out at [width] × [height].
  Future<List<RasterPatch>> on(int index, int width, int height) async {
    final here = [
      for (final (i, mark) in _marks.indexed)
        if (mark.isOn(index)) i,
    ];
    if (here.isEmpty) {
      return const [];
    }
    final painter = _painter;
    if (painter == null) {
      throw const ExportException(
        InvalidExportDimensions('nobody to draw the marks'),
      );
    }
    return _painted[(
      here.join(','),
      width,
      height,
    )] ??= ExportEngineImpl._unwrap(
      await painter.paint(
        [for (final i in here) _marks[i]],
        width: width,
        height: height,
      ),
    );
  }
}

/// A PDF page raster that exists only while it is being encoded: the
/// native bitmap is prepared on demand and released before `encode`
/// returns, so a 100-page document never holds more than one page.
/// Dimensions are known up front from the frame's pixel need.
final class _StreamedRaster implements PreparedRaster {
  const _StreamedRaster(
    this._prepare, {
    required this.width,
    required this.height,
  });

  final Future<PreparedRaster> Function() _prepare;

  @override
  final int width;

  @override
  final int height;

  @override
  int get sourceWidth => width;

  @override
  int get sourceHeight => height;

  Future<T> _withLive<T>(Future<T> Function(PreparedRaster live) body) async {
    final live = await _prepare();
    try {
      return await body(live);
    } finally {
      live.dispose();
    }
  }

  @override
  Future<int> measure(OutputFormat format, int quality) =>
      _withLive((live) => live.measure(format, quality));

  @override
  Future<EncodedRaster> encode(OutputFormat format, int quality) =>
      _withLive((live) => live.encode(format, quality));

  @override
  Future<PreparedRaster> downscale(double factor) =>
      _withLive((live) => live.downscale(factor));

  @override
  void dispose() {}
}

final class _Produced {
  const _Produced({
    required this.artifact,
    required this.width,
    required this.height,
    required this.pageCount,
    required this.quality,
    required this.dpi,
    required this.warnings,
  });

  final BlobRef artifact;
  final int width;
  final int height;
  final int pageCount;
  final int quality;
  final int? dpi;
  final List<ExportWarning> warnings;
}
