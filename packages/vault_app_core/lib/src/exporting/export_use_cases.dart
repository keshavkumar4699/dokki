/// Export use cases (§11): quick export in one call, configured export,
/// "Export Again" from history, and the artifact GC. Plus the built-in
/// presets — a registry of request builders, never new domain (§11.6).
library;

import 'package:vault_domain/vault_domain.dart';

import '../context/vault_context.dart';
import '../error_boundary.dart';
import '../kit/form_kit.dart';
import 'form_sizes.dart';

// ── Presets ─────────────────────────────────────────────────────────────

/// Full quality: JPEG at 92 for every image (2026-12-22: forms and
/// upload portals ask for JPG, so a signature is a JPEG too — a
/// transparent one is flattened onto white by the encoder).
final class FullQualityPreset implements ExportPreset {
  const FullQualityPreset();

  @override
  String get id => 'full';

  @override
  String get displayName => 'Full quality';

  @override
  bool appliesTo(EntryType type) => true;

  @override
  ExportRequest build(ExportContext context) => ExportRequest(
    source: context.source,
    format: OutputFormat.jpeg,
    quality: const QualitySpec(quality: 92),
  );
}

/// Print-ready A4 PDF (§11.6, Phase 6). An ID with both sides lands
/// like a photocopy: front and back side by side from the page's
/// top-left corner, each at card width, inside the normal margins — two
/// 85.6 mm cards and 8 mm between them are 179.2 mm, so an A4's 190 mm
/// of printable width takes both. A single side, a photo or a document
/// page gets the whole page; a document becomes one page per scan.
final class A4PdfPreset implements ExportPreset {
  const A4PdfPreset();

  /// ISO/IEC 7810 ID-1 — the width of a bank card, driving licence or
  /// national ID, so a straightened scan prints at its real size.
  static const idCardWidthMm = 85.6;

  @override
  String get id => 'a4pdf';

  @override
  String get displayName => 'A4 PDF (print-ready)';

  @override
  bool appliesTo(EntryType type) => true;

  @override
  ExportRequest build(ExportContext context) => ExportRequest(
    source: context.source,
    format: OutputFormat.pdf,
    quality: const QualitySpec(quality: 90),
    page: _bothSides(context)
        ? const PageLayoutSpec(
            paper: PaperSize.a4,
            layout: LayoutMode.tile,
            contentWidthMm: idCardWidthMm,
            centerContent: false,
          )
        : const PageLayoutSpec(paper: PaperSize.a4),
  );

  /// The photocopy layout only when two sides will actually be on the
  /// page; one image on its own gets the whole page instead of a card-
  /// sized corner of it.
  static bool _bothSides(ExportContext context) {
    if (context.entryType != EntryType.id) {
      return false;
    }
    return switch (context.source) {
      CurrentOfEntrySource() =>
        context.currentFor(AssetRole.idFront.dbValue) != null &&
            context.currentFor(AssetRole.idBack.dbValue) != null,
      IdPairSource(:final front, :final back) => front != null && back != null,
      DocumentPagesSource(:final pages) => pages.length >= 2,
      SingleVersionSource() || SeveralSource() => false,
    };
  }
}

/// The presets every build ships with: full quality (JPEG) and the
/// print-ready PDF. Size and dimensions are the
/// sheet's own controls on top of either, not presets of their own.
ExportPresetRegistry builtInExportPresets() =>
    ExportPresetRegistry(const [FullQualityPreset(), A4PdfPreset()]);

// ── Use cases ───────────────────────────────────────────────────────────

final class ExportUseCases {
  const ExportUseCases({
    required this.context,
    required this.engine,
    required this.entries,
    required this.blobStore,
    required this.presets,
  });

  final VaultContext context;
  final ExportEngine engine;
  final EntryRepository entries;
  final BlobStore blobStore;
  final ExportPresetRegistry presets;

  /// Quick export (§11.1): the entry's current versions — or just
  /// [onlyVersion], or the selected [pages] in that order (§17 Phase 6
  /// "page selection") — through [presetId]. ≤2 taps, no editor.
  ///
  /// [page] overrides the paper/orientation/layout a PDF preset chose
  /// ("paper/layout control") and only applies to PDF presets; [raster]
  /// overrides the output dimensions ("select the dimension of export...
  /// in cms, pixels, ratio") and only applies to raster (non-PDF)
  /// presets; [quality] overrides quality/size targeting — including the
  /// `minBytes`/`maxBytes` range ("select the maximum and minimum size
  /// for the export") — for either, since both pipelines take one. Each
  /// override replaces that whole part of the preset's request, the same
  /// way [page] always has; [caption] prints a line under each image on
  /// a PDF page (a name and date beneath a photo) and is ignored by the
  /// raster formats, which have no page to put it on; a caller that wants to change only a field
  /// or two reads the preset's own spec first via `preset.build(context)`
  /// and builds the override from that. The request that ran is what the
  /// record replays, overrides included.
  Future<Result<ExportResult, VaultFailure>> quick(
    EntryId entryId, {
    required String presetId,
    VersionId? onlyVersion,
    List<VersionId>? pages,
    PageLayoutSpec? page,
    RasterSpec? raster,
    QualitySpec? quality,
    CaptionSpec? caption,
    Map<String, Object?>? extensions,
    bool retainArtifact = false,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    final preset = presets.byId(presetId);
    if (preset == null) {
      return Err(InvalidAsset('unknown export preset $presetId'));
    }
    if (onlyVersion != null && pages != null) {
      return const Err(InvalidAsset('onlyVersion and pages are exclusive'));
    }
    return entries.findEntry(entryId).asyncFlatMap((entry) {
      if (!preset.appliesTo(entry.type)) {
        return Future.value(
          Err<ExportResult, VaultFailure>(
            InvalidAsset('preset $presetId does not apply to ${entry.type}'),
          ),
        );
      }
      final ExportSource source;
      if (onlyVersion != null) {
        source = SingleVersionSource(onlyVersion);
      } else if (pages != null) {
        source = pages.length == 1
            ? SingleVersionSource(pages.single)
            : DocumentPagesSource(pages);
      } else {
        source = CurrentOfEntrySource(entryId);
      }
      final built = preset.build(
        ExportContext(
          entryType: entry.type,
          currentVersionIds: {
            for (final asset in entry.liveAssets)
              asset.role.dbValue: asset.currentVersionId,
          },
          source: source,
        ),
      );
      final overridePage = page != null && built.format == OutputFormat.pdf;
      final overrideRaster = raster != null && built.format != OutputFormat.pdf;
      final overrideQuality = quality != null;
      // A caption is printed on a page; a raster export has none.
      final overrideCaption =
          caption != null && built.format == OutputFormat.pdf;
      final overrideExtensions = extensions != null && extensions.isNotEmpty;
      final request =
          !overridePage &&
              !overrideRaster &&
              !overrideQuality &&
              !overrideCaption &&
              !overrideExtensions
          ? built
          : ExportRequest(
              source: built.source,
              format: built.format,
              quality: overrideQuality ? quality : built.quality,
              raster: overrideRaster ? raster : built.raster,
              page: overridePage ? page : built.page,
              color: built.color,
              caption: overrideCaption ? caption : built.caption,
              extensions: overrideExtensions
                  ? {...built.extensions, ...extensions}
                  : built.extensions,
              requestSchemaVersion: built.requestSchemaVersion,
            );
      return engine.run(
        request,
        progress: progress,
        cancel: cancel,
        retainArtifact: retainArtifact,
      );
    });
  });

  /// One image at a form's size (2026-12-22): exactly [size]'s pixels
  /// as a JPEG inside its file-size window — [onlyVersion], or the
  /// entry's current image.
  Future<Result<ExportResult, VaultFailure>> forForm(
    EntryId entryId,
    FormSize size, {
    VersionId? onlyVersion,
    bool retainArtifact = false,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => quick(
    entryId,
    presetId: 'full',
    onlyVersion: onlyVersion,
    raster: size.raster,
    quality: size.quality,
    extensions: size.extensions,
    retainArtifact: retainArtifact,
    progress: progress,
    cancel: cancel,
  );

  /// An item of the form kit in the size chosen for it (2026-12-22): one
  /// file, or one per side or page ([KitFormat.images]). A failure half
  /// way through leaves what was made in the history and says why.
  Future<Result<List<ExportResult>, VaultFailure>> forKit(
    EntryId entryId,
    KitSize size, {
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    Result<List<ExportResult>, VaultFailure> one(
      Result<ExportResult, VaultFailure> made,
    ) => made.map((result) => [result]);
    switch (size.format) {
      case KitFormat.image:
        return one(
          await forForm(
            entryId,
            size.form!,
            progress: progress,
            cancel: cancel,
          ),
        );
      case KitFormat.pdf:
        return one(
          await quick(
            entryId,
            presetId: 'a4pdf',
            quality: QualitySpec(quality: 90, maxBytes: size.maxKB * 1024),
            progress: progress,
            cancel: cancel,
          ),
        );
      case KitFormat.images:
        final found = await entries.findEntry(entryId);
        return found.asyncFlatMap((entry) async {
          final made = <ExportResult>[];
          for (final asset in entry.liveAssets) {
            final result = await quick(
              entryId,
              presetId: 'full',
              onlyVersion: asset.currentVersionId,
              quality: QualitySpec(quality: 90, maxBytes: size.maxKB * 1024),
              progress: progress,
              cancel: cancel,
            );
            if (result case Err(:final error)) {
              return Err(error);
            }
            made.add(result.okOrNull!);
          }
          return Ok(made);
        });
    }
  });

  /// A caller-built request (the configured editor, or a preset with
  /// overrides).
  Future<Result<ExportResult, VaultFailure>> configured(
    ExportRequest request, {
    bool retainArtifact = false,
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => engine.run(
    request,
    progress: progress,
    cancel: cancel,
    retainArtifact: retainArtifact,
  );

  /// "Export Again" (§11.7): replays a record against the exact versions
  /// it recorded, so a materialized source reproduces the same file. The
  /// resolver applies the fallbacks and reports them as warnings.
  Future<Result<ExportResult, VaultFailure>> again(
    ExportId exportId, {
    ProgressSink? progress,
    CancellationToken? cancel,
  }) => guardUseCase(() async {
    final found = await entries.findExportRecord(exportId);
    return found.asyncFlatMap((record) {
      if (record == null) {
        return Future.value(
          Err<ExportResult, VaultFailure>(
            InvalidAsset('no export record $exportId'),
          ),
        );
      }
      final original = record.request;
      return engine.run(
        original.copyWith(
          source: replaySource(record),
          // An older export made as PNG comes out as JPEG now: the same
          // pixels in the format forms accept (2026-12-22).
          format: original.format == OutputFormat.png
              ? OutputFormat.jpeg
              : original.format,
        ),
        progress: progress,
        cancel: cancel,
        retainArtifact: record.retainArtifact,
      );
    });
  });

  /// The exact versions a record exported, as a source the resolver can
  /// take through the §11.7 ladder. `CurrentOfEntrySource` is never
  /// replayed as such: "again" means *those* pixels, not today's.
  static ExportSource replaySource(ExportRecord record) {
    final versions =
        ([...record.sources]..sort((a, b) => a.ordinal.compareTo(b.ordinal)))
            .map((s) => s.versionId)
            .toList(growable: false);
    if (versions.isEmpty) {
      return record.request.source;
    }
    return switch (record.request.source) {
      IdPairSource() when versions.length <= 2 => IdPairSource(
        front: versions.first,
        back: versions.length == 2 ? versions[1] : null,
      ),
      DocumentPagesSource() => DocumentPagesSource(versions),
      SeveralSource(:final parts) => _replayParts(parts, versions),
      _ when versions.length == 1 => SingleVersionSource(versions.single),
      _ => DocumentPagesSource(versions),
    };
  }

  /// Hands [versions] back out to the [parts] they were made from. A part
  /// names its versions one by one, so how many are its own is known;
  /// where the count does not come out, the request runs as it was.
  static ExportSource _replayParts(
    List<ExportPart> parts,
    List<VersionId> versions,
  ) {
    var next = 0;
    final replayed = <ExportPart>[];
    for (final part in parts) {
      final count = switch (part.source) {
        SingleVersionSource() => 1,
        IdPairSource(:final front, :final back) => [?front, ?back].length,
        DocumentPagesSource(:final pages) => pages.length,
        CurrentOfEntrySource() || SeveralSource() => 0,
      };
      if (count == 0 || next + count > versions.length) {
        return SeveralSource(parts);
      }
      final own = versions.sublist(next, next += count);
      replayed.add(
        ExportPart(
          own.length == 1
              ? SingleVersionSource(own.single)
              : DocumentPagesSource(own),
          sheet: part.sheet,
          page: part.page,
        ),
      );
    }
    return SeveralSource(next == versions.length ? replayed : parts);
  }

  Future<Result<List<ExportRecordSummary>, VaultFailure>> history(
    EntryId entryId,
  ) => entries.listExportRecords(entryId);

  Future<Result<ExportRecord?, VaultFailure>> record(ExportId exportId) =>
      entries.findExportRecord(exportId);

  /// Artifact GC (§11.7): drops artifacts that were never retained or whose
  /// retention expired, then purges their files. Returns how many.
  Future<Result<int, VaultFailure>> releaseArtifacts() =>
      entries.releaseExportArtifacts(now: context.now()).asyncMap((ids) async {
        for (final id in ids) {
          await blobStore.purge(id);
        }
        return ids.length;
      });
}
