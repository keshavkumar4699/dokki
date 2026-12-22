/// The export sheet (§11 quick export). One tap on a choice — a form's
/// exact size, the original JPG, an A4 PDF — exports and saves the file
/// into Downloads (2026-12-22: no "Save to Downloads" step, JPG for every
/// image). "More options" unfolds the full form: pages, presets, a size
/// range, paper, print size, dimensions, a footer. Two taps from the
/// entry to a file in Downloads; no editor.
library;

import 'dart:async';

import 'package:flutter/material.dart' hide Orientation;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart'
    show
        A4PdfPreset,
        FormSize,
        PrintSize,
        defaultPrintSizeFor,
        formSizesFor,
        printSizesFor;
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/export_copy.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/insets.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';

/// Opens the sheet for [entry]; [visible] is the page on screen — what a
/// document falls back to when every page is deselected.
Future<void> showExportSheet(
  BuildContext context,
  VaultEntry entry, {
  Asset? visible,
}) => showModalBottomSheet<void>(
  context: context,
  sheetAnimationStyle: DokkiMotion.sheet,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _ExportSheet(entry: entry, visible: visible),
);

/// Re-runs a past export of [entryId], saves it into Downloads under
/// [title] and offers to share it (§11.7 "Export Again").
Future<void> showExportAgainSheet(
  BuildContext context,
  EntryId entryId,
  ExportId exportId, {
  String? title,
}) => showModalBottomSheet<void>(
  context: context,
  sheetAnimationStyle: DokkiMotion.sheet,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) =>
      _ExportSheet(entryId: entryId, again: exportId, againTitle: title),
);

/// Writes a past export into the phone's Downloads and says where it
/// went. The copy is plaintext from then on — the button that calls
/// this says so — and the share cache is swept as usual afterwards.
Future<void> saveExportToDownloads(
  BuildContext context,
  WidgetRef ref,
  List<ExportId> exportIds, {
  String? title,
}) async {
  final prepared = await ref
      .read(appGraphProvider)
      .prepareShare(exportIds, title: title);
  if (!context.mounted) {
    return;
  }
  await prepared.fold(
    (handle) async {
      final save = handle.saveToDownloads;
      if (save == null) {
        await handle.discard();
        if (context.mounted) {
          showDone(
            ScaffoldMessenger.of(context),
            context.l10n.downloadsUnavailable,
            icon: Icons.info_outline_rounded,
            nextLabel: context.l10n.exportShareInstead,
            onNext: () => shareExport(context, ref, exportIds),
          );
        }
        return;
      }
      final saved = await save();
      // The file is in Downloads now; the share-cache copy has done its
      // job either way.
      await handle.discard();
      if (!context.mounted) {
        return;
      }
      saved.fold(
        (names) => showDone(
          ScaffoldMessenger.of(context),
          names.length == 1
              ? context.l10n.downloadsSaved(names.single)
              : context.l10n.downloadsSavedMany(names.length),
          icon: Icons.download_done_rounded,
        ),
        (failure) => showFailureSnack(
          context,
          failure,
          onRetry: () =>
              saveExportToDownloads(context, ref, exportIds, title: title),
        ),
      );
    },
    (failure) async => showFailureSnack(
      context,
      failure,
      onRetry: () =>
          saveExportToDownloads(context, ref, exportIds, title: title),
    ),
  );
}

/// Share in one tap (2026-12-22), from an item's page: the item as it is
/// — a photo, a signature or a thumb impression as a full-size JPG, an
/// ID or a document as a PDF on A4 — straight to the share sheet. Nothing
/// lands in Downloads (Export does that); like every export it is in the
/// item's history. Resolves once the share sheet is up (or failed).
Future<void> shareNow(
  BuildContext context,
  WidgetRef ref,
  VaultEntry entry,
) async {
  final made = await ref
      .read(appGraphProvider)
      .exports
      .quick(
        entry.id,
        presetId: switch (entry.type) {
          EntryType.id || EntryType.document => 'a4pdf',
          EntryType.photo ||
          EntryType.signature ||
          EntryType.thumbprint => 'full',
        },
      );
  ref.invalidate(exportHistoryProvider(entry.id));
  if (!context.mounted) {
    return;
  }
  switch (made) {
    case Ok(:final value):
      await shareExport(context, ref, [value.id]);
    case Err(:final error):
      showFailureSnack(
        context,
        error,
        onRetry: () => shareNow(context, ref, entry),
      );
  }
}

/// Decrypts a past export's artifact into the share cache and hands it to
/// the system share sheet — used by the sheet's Share button, by Share on
/// an item's page and by the history list. A file nobody took is
/// discarded at once; a delivered one is left for the lifecycle sweep,
/// since the receiver may still be reading it when the sheet closes
/// (§7.1).
Future<void> shareExport(
  BuildContext context,
  WidgetRef ref,
  List<ExportId> exportIds,
) async {
  final prepared = await ref.read(appGraphProvider).prepareShare(exportIds);
  if (!context.mounted) {
    return;
  }
  await prepared.fold(
    (handle) async {
      final shown = await handle.present();
      await shown.fold(
        (delivered) async {
          if (!delivered) {
            await handle.discard();
          }
        },
        (failure) async {
          await handle.discard();
          if (context.mounted) {
            showFailureSnack(
              context,
              failure,
              onRetry: () => shareExport(context, ref, exportIds),
            );
          }
        },
      );
    },
    (failure) async => showFailureSnack(
      context,
      failure,
      onRetry: () => shareExport(context, ref, exportIds),
    ),
  );
}

/// [all] — the entry as a whole (an ID's both sides, a single image);
/// [chosen] — a document's picked pages, in strip order.
enum _Scope { all, chosen }

/// The paper/layout choices a PDF export exposes (§17 Phase 6 "paper/
/// layout control"); everything else stays at the preset's defaults.
final class _PageChoice {
  const _PageChoice({
    this.paper = PaperSize.a4,
    this.orientation = Orientation.portrait,
    this.perPage = _PerPage.one,
    this.contentWidthMm,
  });

  final PaperSize paper;
  final Orientation orientation;
  final _PerPage perPage;

  /// The item width [_PerPage.cardSize] prints at, carried over from the
  /// preset's spec so a paper change keeps it; the ID-1 card width when
  /// the preset set none.
  final double? contentWidthMm;

  _PageChoice copyWith({
    PaperSize? paper,
    Orientation? orientation,
    _PerPage? perPage,
  }) => _PageChoice(
    paper: paper ?? this.paper,
    orientation: orientation ?? this.orientation,
    perPage: perPage ?? this.perPage,
    contentWidthMm: contentWidthMm,
  );

  /// The paper part of the request. [printSize] — a photo/signature/
  /// thumbprint printed at a fixed physical size — takes over the
  /// layout: [copies] of it tile the sheet from the top-left corner at
  /// exactly that width, ready to cut out.
  PageLayoutSpec toSpec({PrintSize? printSize, int copies = 1}) {
    if (printSize != null) {
      return PageLayoutSpec(
        paper: paper,
        orientation: orientation,
        layout: LayoutMode.tile,
        contentWidthMm: printSize.widthMm,
        copies: copies,
        centerContent: false,
      );
    }
    return PageLayoutSpec(
      paper: paper,
      orientation: orientation,
      layout: switch (perPage) {
        _PerPage.one => LayoutMode.single,
        _PerPage.sideBySide => LayoutMode.sideBySide,
        _PerPage.stacked => LayoutMode.vertical,
        _PerPage.four || _PerPage.eight => LayoutMode.grid,
        _PerPage.cardSize => LayoutMode.tile,
      },
      gridRows: perPage == _PerPage.eight ? 4 : 2,
      contentWidthMm: perPage == _PerPage.cardSize
          ? contentWidthMm ?? A4PdfPreset.idCardWidthMm
          : null,
      centerContent: perPage != _PerPage.cardSize,
    );
  }

  static _PageChoice fromSpec(PageLayoutSpec spec) => _PageChoice(
    paper: spec.paper == PaperSize.custom ? PaperSize.a4 : spec.paper,
    orientation: spec.orientation,
    perPage: switch (spec.layout) {
      LayoutMode.single => _PerPage.one,
      LayoutMode.sideBySide => _PerPage.sideBySide,
      LayoutMode.vertical => _PerPage.stacked,
      LayoutMode.grid => spec.gridRows > 2 ? _PerPage.eight : _PerPage.four,
      LayoutMode.flow || LayoutMode.tile => _PerPage.cardSize,
    },
    contentWidthMm: spec.contentWidthMm,
  );
}

/// Images per PDF page. [cardSize] is the ID photocopy: front then back
/// from the top-left corner at card width (`LayoutMode.flow`).
enum _PerPage { one, sideBySide, stacked, four, eight, cardSize }

/// Sentinel distinguishing "leave unchanged" from "set to null" in a
/// `copyWith`, same idiom as `AssetVersion.copyWith` (§10.3).
const _unset = Object();

/// The "Dimensions" control's unit (§17 "select the dimension of
/// export... in cms, pixels, ratio"), plus [common] — the sizes this
/// type is actually asked for, in millimetres.
enum _DimensionMode { source, common, pixels, cm, inch, ratio }

String _dimensionModeLabel(AppLocalizations l, _DimensionMode mode) =>
    l.dimensionMode(mode.name);

/// A named width:height ratio, offered as a chip (§17 "ratio").
final class _RatioPreset {
  const _RatioPreset(this.id, this.w, this.h);

  /// Key for the preset's name in the translations.
  final String id;
  final double w;
  final double h;

  String label(AppLocalizations l) => l.ratioPreset(id);
}

const _defaultRatioPreset = _RatioPreset('square', 1, 1);

const _ratioPresets = [
  _defaultRatioPreset,
  _RatioPreset('portrait34', 3, 4),
  _RatioPreset('landscape43', 4, 3),
  _RatioPreset('portrait23', 2, 3),
  _RatioPreset('widescreen916', 9, 16),
  _RatioPreset('passport', 35, 45),
];

/// What the sheet's "Dimensions" control has settled on. [toSpec] is
/// `null` for [_DimensionMode.source] — no override, the source's own
/// pixels — exactly today's default, unless the user opens the control.
final class _DimensionChoice {
  const _DimensionChoice({
    this.mode = _DimensionMode.source,
    this.width,
    this.height,
    this.dpi = 300,
    this.ratio = _defaultRatioPreset,
    this.ratioEdgePx = 1600,
    this.common,
  });

  /// What this type is usually exported for: a passport photo at
  /// 35 × 45 mm, a signature box at 35 × 15 mm — selected from the
  /// start, since that is what the export is nearly always for. A
  /// document keeps its scan's own pixels (no common sizes), and so
  /// does anything the catalogue has nothing for.
  factory _DimensionChoice.forType(EntryType type) {
    final size = defaultPrintSizeFor(type);
    return size == null
        ? const _DimensionChoice()
        : _DimensionChoice(mode: _DimensionMode.common, common: size);
  }

  final _DimensionMode mode;

  /// The chosen entry from [printSizesFor], when [mode] is
  /// [_DimensionMode.common].
  final PrintSize? common;

  /// In the unit [mode] names. Either may be blank — the domain
  /// preserves the source's aspect from whichever one is set — except in
  /// ratio mode, which sizes from [ratioEdgePx] instead.
  final int? width;
  final int? height;

  /// Needed by the domain whenever the unit isn't pixels (§11.1).
  final int dpi;

  final _RatioPreset ratio;

  /// The output's longer edge in pixels, when [mode] is [_DimensionMode.ratio].
  final int ratioEdgePx;

  bool get needsDpi =>
      mode == _DimensionMode.cm ||
      mode == _DimensionMode.inch ||
      mode == _DimensionMode.common;

  bool get isValid => switch (mode) {
    _DimensionMode.source => true,
    _DimensionMode.common => common != null,
    _DimensionMode.ratio => ratioEdgePx > 0,
    _ => (width ?? 0) > 0 || (height ?? 0) > 0,
  };

  _DimensionChoice copyWith({
    _DimensionMode? mode,
    Object? width = _unset,
    Object? height = _unset,
    int? dpi,
    _RatioPreset? ratio,
    int? ratioEdgePx,
    PrintSize? common,
  }) => _DimensionChoice(
    mode: mode ?? this.mode,
    width: identical(width, _unset) ? this.width : width as int?,
    height: identical(height, _unset) ? this.height : height as int?,
    dpi: dpi ?? this.dpi,
    ratio: ratio ?? this.ratio,
    ratioEdgePx: ratioEdgePx ?? this.ratioEdgePx,
    common: common ?? this.common,
  );

  RasterSpec? toSpec() {
    if (mode == _DimensionMode.source || !isValid) {
      return null;
    }
    if (mode == _DimensionMode.common) {
      final size = common!;
      return RasterSpec(
        width: size.widthMm.round(),
        height: size.heightMm.round(),
        unit: DimensionUnit.mm,
        dpi: dpi,
      );
    }
    if (mode == _DimensionMode.ratio) {
      final long = ratioEdgePx;
      final wide = ratio.w >= ratio.h;
      final short = (long * (wide ? ratio.h / ratio.w : ratio.w / ratio.h))
          .round();
      return RasterSpec(
        width: wide ? long : short,
        height: wide ? short : long,
      );
    }
    final w = (width ?? 0) > 0 ? width : null;
    final h = (height ?? 0) > 0 ? height : null;
    return RasterSpec(
      width: w,
      height: h,
      unit: switch (mode) {
        _DimensionMode.cm => DimensionUnit.cm,
        _DimensionMode.inch => DimensionUnit.inch,
        _ => DimensionUnit.px,
      },
      dpi: needsDpi ? dpi : null,
    );
  }
}

/// The sheet's minimum/maximum output size, in KB — what people think in
/// (§17 "select the maximum and minimum size for the export"). `null` in
/// either slot means no bound there.
final class _SizeRange {
  const _SizeRange({this.minKB, this.maxKB});

  final int? minKB;
  final int? maxKB;

  bool get isEmpty => minKB == null && maxKB == null;

  bool get isValid => minKB == null || maxKB == null || minKB! <= maxKB!;

  _SizeRange copyWith({Object? minKB = _unset, Object? maxKB = _unset}) =>
      _SizeRange(
        minKB: identical(minKB, _unset) ? this.minKB : minKB as int?,
        maxKB: identical(maxKB, _unset) ? this.maxKB : maxKB as int?,
      );

  /// `null` when neither bound is set: no override, [base] (the chosen
  /// preset's own spec) stands untouched. Otherwise [base] with the size
  /// goal replaced by this range — a preset's own `targetBytes` (e.g.
  /// "Email-friendly"'s ≈200 KB) is superseded by the range the user
  /// asked for instead, the same way a page override replaces a PDF
  /// preset's whole paper choice rather than patching one field.
  QualitySpec? override(QualitySpec base) => isEmpty || !isValid
      ? null
      : QualitySpec(
          quality: base.quality,
          maxBytes: maxKB == null ? base.maxBytes : maxKB! * 1024,
          minBytes: minKB == null ? null : minKB! * 1024,
          minQualityFloor: base.minQualityFloor,
          allowDownscale: base.allowDownscale,
        );
}

class _ExportSheet extends ConsumerStatefulWidget {
  const _ExportSheet({
    this.entry,
    this.visible,
    this.entryId,
    this.again,
    this.againTitle,
  });

  final VaultEntry? entry;
  final Asset? visible;

  /// The entry whose history to refresh; [entry] when opened from it.
  final EntryId? entryId;
  final ExportId? again;

  /// The entry's title, for the Downloads file name of a re-run.
  final String? againTitle;

  @override
  ConsumerState<_ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends ConsumerState<_ExportSheet> {
  String _presetId = 'full';
  _Scope _scope = _Scope.all;

  /// A document's picked pages, as asset ids in strip order — every
  /// page to begin with.
  final Set<AssetId> _chosen = {};

  /// Paper/layout for PDF presets; `null` until the user touches it, so
  /// the preset's own choice (card size for a two-sided ID) stands.
  _PageChoice? _pageChoice;

  /// The export's output dimensions (§17 "select the dimension of
  /// export... in cms, pixels, ratio"), for a photo/signature/thumbprint
  /// or any other single-image export. Starts at what the type is
  /// usually for — a passport photo at 35 × 45 mm — and "Original size"
  /// is one chip away. Unlike [_pageChoice] there is no preset default
  /// to merge with (no built-in preset sets a raster spec), so this is
  /// plain, persistent sheet state.
  late _DimensionChoice _dimensionChoice = _DimensionChoice.forType(
    widget.entry?.type ?? EntryType.photo,
  );

  /// A line printed under each image on the page — the name and date a
  /// form wants beneath a photo. Off until asked for; the text starts
  /// from the entry's own title.
  bool _footer = false;
  late final TextEditingController _footerName = TextEditingController(
    text: widget.entry?.title ?? '',
  );
  bool _footerDate = true;

  /// Printing a photo/signature/thumbprint at a fixed physical size, so
  /// many to a sheet to cut out; `null` = fit the page, the old way.
  late PrintSize? _printSize = defaultPrintSizeFor(
    widget.entry?.type ?? EntryType.photo,
  );
  int _copies = 1;

  /// The export's minimum/maximum file size (§17 "select the maximum and
  /// minimum size for the export"), on top of whichever preset is
  /// chosen — higher for one export of a document, lower for the next,
  /// without leaving the sheet. Empty (no override) until touched.
  _SizeRange _sizeRange = const _SizeRange();

  /// §11.7 retention: keep the sealed file (and pin its sources) for a
  /// week so it can be shared again from the history without re-running.
  bool _keep = false;

  /// An ID's sides or a document's chosen pages as separate JPEGs, at
  /// their own pixel size, instead of the selected preset.
  bool _asImages = false;

  late bool _busy = widget.again != null;
  int _stage = 0;
  int _stages = 1;

  /// "Image 2 of 5" while separate images run; `null` otherwise.
  String? _item;
  List<ExportResult>? _results;
  VaultFailure? _failure;
  bool _sharing = false;
  CancellationToken? _cancel;

  /// "More options": the full form, folded away until asked for.
  bool _more = false;

  /// The form size the last run was made at, for the file's name.
  FormSize? _formSize;

  /// What Retry runs: the last export, whichever way it was started.
  Future<void> Function()? _retry;

  /// The file going into Downloads after every export (2026-12-22).
  bool _saving = false;
  List<String>? _savedNames;
  VaultFailure? _saveFailure;

  /// The platform has no Downloads (tests, desktop): Share only.
  bool _saveUnavailable = false;

  bool get _multi => (widget.entry?.liveAssets.length ?? 0) > 1;

  /// How many images the run will contain, for the format rules.
  int get _imageCount => switch (_scope) {
    _Scope.all => widget.entry?.liveAssets.length ?? 1,
    _Scope.chosen => _chosen.length,
  };

  /// The format a preset produces, found by building its request — the
  /// honest way, since presets are just request builders (§11.6).
  bool _isPdfPreset(VaultEntry? entry, [String? presetId]) {
    if (entry == null) {
      return false;
    }
    final presets = ref.read(appGraphProvider).exports.presets;
    final preset = presets.byId(presetId ?? _presetId);
    if (preset == null) {
      return false;
    }
    return preset.build(_exportContext(entry)).format == OutputFormat.pdf;
  }

  /// The "Dimensions" control only makes sense for a single raster image
  /// (§17 "photo, signature or thumbprint"): a PDF has a paper size
  /// instead, several images can only leave as a PDF, and a document
  /// page keeps its scan's own pixels — it gets pages and a size range.
  bool _showDimensionControls(VaultEntry entry) =>
      entry.type != EntryType.document &&
      !_isPdfPreset(entry) &&
      _imageCount <= 1;

  /// A PDF of one photo/signature/thumbprint can be printed at a fixed
  /// size, several to the sheet. A document's scans and an ID's sides
  /// have their own paper rules.
  bool _showPrintSize(VaultEntry entry) =>
      _pdfOut(entry) &&
      _imageCount <= 1 &&
      entry.type != EntryType.id &&
      printSizesFor(entry.type).isNotEmpty;

  /// The run makes a PDF: a PDF preset, and not separate images.
  bool _pdfOut(VaultEntry entry) => !_asImages && _isPdfPreset(entry);

  /// Separate images are for several images of an ID or a document; one
  /// image is already what "Full quality" makes.
  bool _canExportImages(VaultEntry? entry) =>
      entry != null &&
      (entry.type == EntryType.id || entry.type == EntryType.document) &&
      _imageCount > 1;

  /// The versions separate images are made of, in strip order.
  List<VersionId> _imageVersions(VaultEntry entry) => switch (_scope) {
    _Scope.all => [for (final a in entry.liveAssets) a.currentVersionId],
    _Scope.chosen => _chosenVersions(entry),
  };

  List<ExportPreset> _pdfPresets(VaultEntry entry) => [
    for (final preset
        in ref.read(appGraphProvider).exports.presets.forType(entry.type))
      if (_isPdfPreset(entry, preset.id)) preset,
  ];

  /// Several images need a multi-image format, so only PDF presets are
  /// offered then; a single page/side allows every preset.
  List<ExportPreset> _visiblePresets(VaultEntry? entry) {
    final presets = ref
        .read(appGraphProvider)
        .exports
        .presets
        .forType(entry?.type ?? EntryType.photo);
    if (entry == null || !_multi || _imageCount <= 1) {
      return presets;
    }
    return [
      for (final preset in presets)
        if (_isPdfPreset(entry, preset.id)) preset,
    ];
  }

  /// What the selected PDF preset would use, before any override.
  PageLayoutSpec? _presetPage(VaultEntry entry) {
    final preset = ref.read(appGraphProvider).exports.presets.byId(_presetId);
    return preset?.build(_exportContext(entry)).page;
  }

  /// What the selected preset would use for quality/size — the base
  /// [_sizeRange] layers its bounds on top of (§17): a chosen preset
  /// quality (e.g. "Full quality"'s 92) or `allowDownscale: false` still
  /// applies alongside the user's range.
  QualitySpec _presetQuality(VaultEntry entry) {
    final preset = ref.read(appGraphProvider).exports.presets.byId(_presetId);
    return preset?.build(_exportContext(entry)).quality ?? const QualitySpec();
  }

  /// The visible image's width ÷ height, for saying how a print size
  /// will actually come out; 0 when the metadata is missing.
  double _sourceAspect(VaultEntry entry) {
    final asset = widget.visible ?? entry.liveAssets.firstOrNull;
    final meta = asset?.currentVersion?.meta;
    if (meta == null || meta.width <= 0 || meta.height <= 0) {
      return 0;
    }
    return meta.width / meta.height;
  }

  /// The pages to export under "Choose pages", in strip order.
  List<VersionId> _chosenVersions(VaultEntry entry) => [
    for (final asset in entry.liveAssets)
      if (_chosen.contains(asset.id)) asset.currentVersionId,
  ];

  /// A page picked or dropped. Several pages can only be a PDF, so the
  /// preset hops to the PDF one when a second page joins a raster pick.
  void _togglePage(VaultEntry entry, AssetId id) {
    setState(() {
      if (!_chosen.remove(id)) {
        _chosen.add(id);
      }
      _hopToPdfIfNeeded(entry);
    });
  }

  /// "All pages" on → every page; off → just the one on screen, so the
  /// picker never empties itself (dropping every chip by hand still can,
  /// and then Export waits).
  void _toggleAllPages(VaultEntry entry, {required bool all}) {
    setState(() {
      _chosen.clear();
      if (all) {
        _chosen.addAll(entry.liveAssets.map((a) => a.id));
      } else {
        _chosen.add(widget.visible?.id ?? entry.liveAssets.first.id);
      }
      _hopToPdfIfNeeded(entry);
    });
  }

  void _hopToPdfIfNeeded(VaultEntry entry) {
    if (_imageCount > 1 && !_isPdfPreset(entry)) {
      _presetId = _pdfPresets(entry).first.id;
    }
    if (!_canExportImages(entry)) {
      _asImages = false;
    }
  }

  /// The source the run will use under the current scope — the same one
  /// the preset sees, so what the sheet shows (card size or not) is
  /// what the export does.
  ExportSource _effectiveSource(VaultEntry entry) {
    if (!_multi) {
      return CurrentOfEntrySource(entry.id);
    }
    return switch (_scope) {
      _Scope.all => CurrentOfEntrySource(entry.id),
      _Scope.chosen => switch (_chosenVersions(entry)) {
        [final only] => SingleVersionSource(only),
        final many => DocumentPagesSource(many),
      },
    };
  }

  ExportContext _exportContext(VaultEntry entry) => ExportContext(
    entryType: entry.type,
    currentVersionIds: {
      for (final asset in entry.liveAssets)
        asset.role.dbValue: asset.currentVersionId,
    },
    source: _effectiveSource(entry),
  );

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    // A document starts with every page picked; an ID leaves as a whole
    // — both sides — never one side on its own; a photo, signature or
    // thumbprint is one image. Two or more images can only be a PDF.
    if (entry != null) {
      if (entry.type == EntryType.document) {
        _scope = _Scope.chosen;
        _chosen.addAll(entry.liveAssets.map((a) => a.id));
      }
      _hopToPdfIfNeeded(entry);
    }
    if (widget.again != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _run());
    }
  }

  @override
  void dispose() {
    _cancel?.cancel();
    _footerName.dispose();
    super.dispose();
  }

  /// A photo or signature printed on paper can carry a line under it; a
  /// document's scan is the page, and an ID's sides are a card.
  bool _showFooter(VaultEntry entry) =>
      _pdfOut(entry) &&
      entry.type != EntryType.document &&
      entry.type != EntryType.id;

  /// `ANITA SHARMA · 2026-09-23`, or just one of the two.
  CaptionSpec? _captionSpec(VaultEntry entry) {
    if (!_footer || !_showFooter(entry)) {
      return null;
    }
    final now = ref.read(appGraphProvider).context.now().toLocal();
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    final name = _footerName.text.trim();
    final text = [if (name.isNotEmpty) name, if (_footerDate) date].join(' · ');
    return text.isEmpty ? null : CaptionSpec(text: text);
  }

  /// The form as it stands (or the re-run of a past export).
  Future<void> _run() async {
    _retry = _run;
    final entry = widget.entry;
    if (_asImages && entry != null && widget.again == null) {
      return _runImages(entry);
    }
    _formSize = null;
    final exports = ref.read(appGraphProvider).exports;
    final again = widget.again;
    await _execute(
      (progress, cancel) => again != null
          ? exports.again(again, progress: progress, cancel: cancel)
          : exports.quick(
              entry!.id,
              presetId: _presetId,
              pages: _multi && _scope == _Scope.chosen
                  ? _chosenVersions(entry)
                  : null,
              page: _pageOverride(entry),
              raster: _showDimensionControls(entry)
                  ? _dimensionChoice.toSpec()
                  : null,
              caption: _captionSpec(entry),
              quality: _sizeRange.override(_presetQuality(entry)),
              retainArtifact: _keep,
              progress: progress,
              cancel: cancel,
            ),
    );
  }

  /// A quick choice: [presetId] at its defaults — the original pixels for
  /// a JPG, the type's print layout for the PDF.
  Future<void> _runPreset(VaultEntry entry, String presetId) {
    setState(() {
      _presetId = presetId;
      _asImages = false;
      _dimensionChoice = const _DimensionChoice();
    });
    return _run();
  }

  /// A quick choice: every side or page as its own JPG.
  Future<void> _runSeparateImages(VaultEntry entry) {
    setState(() => _asImages = true);
    return _run();
  }

  /// A quick choice: exactly [size]'s pixels inside its KB window. A
  /// document's declaration is the page on screen.
  Future<void> _runForm(VaultEntry entry, FormSize size) {
    _retry = () => _runForm(entry, size);
    _formSize = size;
    final exports = ref.read(appGraphProvider).exports;
    final only = entry.liveAssets.length > 1
        ? (widget.visible ?? entry.liveAssets.first).currentVersionId
        : null;
    return _execute(
      (progress, cancel) => exports.forForm(
        entry.id,
        size,
        onlyVersion: only,
        retainArtifact: _keep,
        progress: progress,
        cancel: cancel,
      ),
    );
  }

  /// Runs one export with progress, then saves it into Downloads.
  Future<void> _execute(
    Future<Result<ExportResult, VaultFailure>> Function(
      ProgressSink progress,
      CancellationToken cancel,
    )
    job,
  ) async {
    final cancel = CancellationToken();
    setState(() {
      _busy = true;
      _failure = null;
      _results = null;
      _item = null;
      _stage = 0;
      _cancel = cancel;
      _savedNames = null;
      _saveFailure = null;
      _saveUnavailable = false;
    });
    void progress(int done, int? total) {
      if (mounted) {
        setState(() {
          _stage = done;
          _stages = total ?? 1;
        });
      }
    }

    final result = await job(progress, cancel);
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      _cancel = null;
      result.fold((r) => _results = [r], (f) => _failure = f);
    });
    final entryId = widget.entry?.id ?? widget.entryId;
    if (entryId != null) {
      ref.invalidate(exportHistoryProvider(entryId));
    }
    if (result.isOk) {
      ref.read(appGraphProvider).analytics.report(VaultEvent.exportCompleted);
      await _saveToDownloads();
    }
  }

  /// One "Full quality" JPEG per side or page, at the image's own pixel
  /// size: compressed (JPEG 85, or whatever fits the size range), never
  /// scaled down. Each is its own export in the history; the summary
  /// shares them together. A failure stops the run and says why — what
  /// was already made stays in the history.
  Future<void> _runImages(VaultEntry entry) async {
    _formSize = null;
    final exports = ref.read(appGraphProvider).exports;
    final versions = _imageVersions(entry);
    final cancel = CancellationToken();
    final range = _sizeRange;
    final quality = range.isEmpty || !range.isValid
        ? const QualitySpec(quality: 85, allowDownscale: false)
        : QualitySpec(
            maxBytes: range.maxKB == null ? null : range.maxKB! * 1024,
            minBytes: range.minKB == null ? null : range.minKB! * 1024,
            allowDownscale: false,
          );
    setState(() {
      _busy = true;
      _failure = null;
      _results = null;
      _stage = 0;
      _cancel = cancel;
      _savedNames = null;
      _saveFailure = null;
      _saveUnavailable = false;
    });
    final made = <ExportResult>[];
    VaultFailure? failed;
    for (final (i, version) in versions.indexed) {
      if (!mounted) {
        return;
      }
      setState(() {
        _stage = 0;
        _item = context.l10n.exportImageOf(i + 1, versions.length);
      });
      final result = await exports.quick(
        entry.id,
        presetId: 'full',
        pages: [version],
        quality: quality,
        retainArtifact: _keep,
        progress: (done, total) {
          if (mounted) {
            setState(() {
              _stage = done;
              _stages = total ?? 1;
            });
          }
        },
        cancel: cancel,
      );
      if (result case Err(:final error)) {
        failed = error;
        break;
      }
      made.add(result.okOrNull!);
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      _cancel = null;
      _item = null;
      if (failed != null) {
        _failure = failed;
      } else {
        _results = made;
      }
    });
    ref.invalidate(exportHistoryProvider(entry.id));
    if (failed == null) {
      ref.read(appGraphProvider).analytics.report(VaultEvent.exportCompleted);
      await _saveToDownloads();
    }
  }

  /// The paper override the run will carry: the user's paper choice
  /// (or the preset's, once a print size needs it), with the sheet's
  /// print size and copy count folded in.
  PageLayoutSpec? _pageOverride(VaultEntry entry) {
    final printSize = _showPrintSize(entry) ? _printSize : null;
    final choice = _pageChoice;
    if (printSize == null) {
      return choice?.toSpec();
    }
    final base =
        choice ??
        _PageChoice.fromSpec(
          _presetPage(entry) ?? const PageLayoutSpec(paper: PaperSize.a4),
        );
    return base.toSpec(printSize: printSize, copies: _copies);
  }

  Future<void> _share() async {
    final results = _results;
    if (results == null || _sharing) {
      return;
    }
    setState(() => _sharing = true);
    await shareExport(context, ref, [for (final r in results) r.id]);
    if (mounted) {
      setState(() => _sharing = false);
    }
  }

  /// Every export lands in Downloads by itself (2026-12-22); the summary
  /// says under which name, and Share stays one tap away.
  Future<void> _saveToDownloads() async {
    final results = _results;
    if (results == null || !mounted) {
      return;
    }
    setState(() {
      _saving = true;
      _savedNames = null;
      _saveFailure = null;
      _saveUnavailable = false;
    });
    final prepared = await ref.read(appGraphProvider).prepareShare([
      for (final r in results) r.id,
    ], title: _fileTitle());
    List<String>? names;
    VaultFailure? failure;
    var unavailable = false;
    switch (prepared) {
      case Ok(value: final handle):
        final save = handle.saveToDownloads;
        if (save == null) {
          unavailable = true;
        } else {
          final saved = await save();
          saved.fold((n) => names = n, (f) => failure = f);
        }
        // In Downloads now (or not at all): the share-cache copy is done.
        await handle.discard();
      case Err(:final error):
        failure = error;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _saving = false;
      _savedNames = names;
      _saveFailure = failure;
      _saveUnavailable = unavailable;
    });
  }

  /// "Anita", or "Anita 200x230" for a form size: the Downloads name.
  String? _fileTitle() {
    final entry = widget.entry;
    if (entry == null) {
      return widget.againTitle;
    }
    final title = entry.title?.trim() ?? '';
    final base = title.isNotEmpty
        ? title
        : EntryTypeStyle.of(entry.type).label(context.l10n);
    final size = _formSize;
    return size == null ? base : '$base ${size.widthPx}x${size.heightPx}';
  }

  /// The one-tap choices, best first, for what [entry] is.
  List<Widget> _quickChoices(VaultEntry entry) {
    final l = context.l10n;
    final pages = entry.liveAssets.length;
    final choices = switch (entry.type) {
      EntryType.photo ||
      EntryType.signature ||
      EntryType.thumbprint => <_QuickChoice>[
        for (final size in formSizesFor(entry.type))
          _QuickChoice(
            icon: _formIcon(size),
            title: l.formSizeName(size.id),
            hint: '${size.pixelLabel} · ${size.sizeLabel} · JPG',
            onTap: () => _runForm(entry, size),
          ),
        _QuickChoice(
          icon: Icons.photo_size_select_actual_outlined,
          title: l.exportQuickOriginal,
          hint: l.exportQuickOriginalHint,
          onTap: () => _runPreset(entry, 'full'),
        ),
        _QuickChoice(
          icon: Icons.print_outlined,
          title: l.exportQuickPdf,
          hint: l.exportQuickPrintHint,
          onTap: () => _runPreset(entry, 'a4pdf'),
        ),
      ],
      EntryType.id => <_QuickChoice>[
        _QuickChoice(
          icon: Icons.picture_as_pdf_outlined,
          title: l.exportQuickPdf,
          hint: pages > 1 ? l.exportQuickIdPdfHint : l.exportQuickPrintHint,
          onTap: () => _runPreset(entry, 'a4pdf'),
        ),
        if (pages > 1)
          _QuickChoice(
            icon: Icons.collections_outlined,
            title: l.exportImagesTitle,
            hint: l.exportImagesHintSides,
            onTap: () => _runSeparateImages(entry),
          )
        else
          _QuickChoice(
            icon: Icons.photo_size_select_actual_outlined,
            title: l.exportQuickOriginal,
            hint: l.exportQuickOriginalHint,
            onTap: () => _runPreset(entry, 'full'),
          ),
      ],
      EntryType.document => <_QuickChoice>[
        _QuickChoice(
          icon: Icons.picture_as_pdf_outlined,
          title: l.exportQuickPdf,
          hint: l.exportQuickDocPdfHint(pages),
          onTap: () => _runPreset(entry, 'a4pdf'),
        ),
        if (pages > 1)
          _QuickChoice(
            icon: Icons.collections_outlined,
            title: l.exportImagesTitle,
            hint: l.exportImagesHintPages(pages),
            onTap: () => _runSeparateImages(entry),
          )
        else
          _QuickChoice(
            icon: Icons.photo_size_select_actual_outlined,
            title: l.exportQuickOriginal,
            hint: l.exportQuickOriginalHint,
            onTap: () => _runPreset(entry, 'full'),
          ),
        for (final size in formSizesFor(entry.type))
          _QuickChoice(
            icon: _formIcon(size),
            title: l.formSizeName(size.id),
            hint: '${size.pixelLabel} · ${size.sizeLabel} · JPG',
            onTap: () => _runForm(entry, size),
          ),
      ],
    };
    return [
      for (final (i, choice) in choices.indexed)
        FadeSlideIn.staggered(
          i,
          child: _QuickTile(choice: choice, primary: i == 0),
        ),
    ];
  }

  static IconData _formIcon(FormSize size) => switch (size.id) {
    'formSignature' => Icons.draw_outlined,
    'formThumb' => Icons.fingerprint,
    'formDeclaration' => Icons.edit_note_outlined,
    _ => Icons.account_box_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final entry = widget.entry;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        DokkiSpace.lg,
        0,
        DokkiSpace.lg,
        DokkiSpace.xl + sheetBottomInset(context),
      ),
      child: AnimatedSize(
        duration: DokkiDuration.normal,
        curve: DokkiCurves.standard,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: DokkiDuration.normal,
          // Top-aligned, so a short state fading in under a tall one does
          // not float in the middle of the old height.
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, ?current],
          ),
          child: switch ((_busy, _results, _failure)) {
            (true, _, _) => _Progress(
              key: const ValueKey('busy'),
              stage: _stage,
              stages: _stages,
              item: _item,
              onCancel: () => _cancel?.cancel(),
            ),
            (_, final List<ExportResult> results, _) => _Summary(
              key: const ValueKey('done'),
              results: results,
              kept: _keep,
              sharing: _sharing,
              saving: _saving,
              savedNames: _savedNames,
              saveFailure: _saveFailure,
              saveUnavailable: _saveUnavailable,
              onShare: _share,
              onRetrySave: _saveToDownloads,
              onDone: () => Navigator.of(context).pop(),
            ),
            (_, _, final VaultFailure failure) => _Failed(
              key: const ValueKey('failed'),
              failure: failure,
              onRetry: _retry ?? _run,
              onClose: () => Navigator.of(context).pop(),
            ),
            // A long document's page chips can outgrow the screen: the
            // form scrolls within the sheet instead of overflowing it.
            _ => ConstrainedBox(
              key: const ValueKey('form'),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.82,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.exportTitle, style: text.titleLarge),
                    const SizedBox(height: DokkiSpace.xs),
                    Text(
                      context.l10n.exportSavesToDownloads,
                      style: text.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (entry != null) ...[
                      const SizedBox(height: DokkiSpace.lg),
                      ..._quickChoices(entry),
                    ],
                    _MoreOptions(
                      open: _more,
                      onTap: () => setState(() => _more = !_more),
                    ),
                    if (_more &&
                        entry != null &&
                        entry.type == EntryType.document) ...[
                      const SizedBox(height: DokkiSpace.lg),
                      _PagePicker(
                        entry: entry,
                        chosen: _chosen,
                        onToggle: (id) => _togglePage(entry, id),
                        onToggleAll: (all) => _toggleAllPages(entry, all: all),
                      ),
                    ],
                    if (_more) ...[
                      const SizedBox(height: DokkiSpace.lg),
                      for (final preset in _visiblePresets(entry))
                        _PresetTile(
                          preset: preset,
                          selected: preset.id == _presetId && !_asImages,
                          onTap: () => setState(() {
                            _presetId = preset.id;
                            _asImages = false;
                          }),
                        ),
                      if (entry != null && _canExportImages(entry))
                        _ImagesTile(
                          selected: _asImages,
                          hint: entry.type == EntryType.id
                              ? context.l10n.exportImagesHintSides
                              : context.l10n.exportImagesHintPages(_imageCount),
                          onTap: () => setState(() => _asImages = true),
                        ),
                      // Size first, then the shape of the output: paper for
                      // a PDF, pixels/cm/ratio for a single image.
                      if (entry != null)
                        _SizeRangeControls(
                          range: _sizeRange,
                          onChanged: (r) => setState(() => _sizeRange = r),
                        ),
                      if (entry != null && _showPrintSize(entry))
                        _PrintSizeControls(
                          entry: entry,
                          size: _printSize,
                          copies: _copies,
                          sourceAspect: _sourceAspect(entry),
                          onSize: (s) => setState(() {
                            _printSize = s;
                            if (s == null) {
                              _copies = 1;
                            }
                          }),
                          onCopies: (n) => setState(() => _copies = n),
                        ),
                      if (entry != null && _pdfOut(entry))
                        _PaperControls(
                          entryType: entry.type,
                          choice:
                              _pageChoice ??
                              _PageChoice.fromSpec(
                                _presetPage(entry) ??
                                    const PageLayoutSpec(paper: PaperSize.a4),
                              ),
                          // A print size lays the sheet out itself; the
                          // per-page row would be saying nothing.
                          showPerPage:
                              !_showPrintSize(entry) || _printSize == null,
                          onChanged: (c) => setState(() => _pageChoice = c),
                        ),
                      if (entry != null && _showFooter(entry))
                        _FooterControls(
                          on: _footer,
                          name: _footerName,
                          withDate: _footerDate,
                          onToggle: (v) => setState(() => _footer = v),
                          onDate: (v) => setState(() => _footerDate = v),
                          onNameChanged: () => setState(() {}),
                        ),
                      if (entry != null && _showDimensionControls(entry))
                        _DimensionControls(
                          entry: entry,
                          choice: _dimensionChoice,
                          onChanged: (c) =>
                              setState(() => _dimensionChoice = c),
                        ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(context.l10n.exportKeepTitle),
                        subtitle: Text(context.l10n.exportKeepSubtitle),
                        value: _keep,
                        onChanged: (v) => setState(() => _keep = v),
                      ),
                      const SizedBox(height: DokkiSpace.md),
                      FilledButton.icon(
                        onPressed:
                            (_scope == _Scope.chosen && _chosen.isEmpty) ||
                                !_sizeRange.isValid ||
                                (entry != null &&
                                    _showDimensionControls(entry) &&
                                    !_dimensionChoice.isValid) ||
                                (entry != null &&
                                    _footer &&
                                    _showFooter(entry) &&
                                    !CaptionSpec.canRender(_footerName.text))
                            ? null
                            : _run,
                        icon: const Icon(Icons.download_rounded),
                        label: Text(context.l10n.exportTitle),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          },
        ),
      ),
    );
  }
}

/// Which pages of a document to export: "All pages", or the numbers
/// one by one, in strip order. One page may go out as a JPEG/PNG,
/// several as a PDF; none, and Export waits.
class _PagePicker extends StatelessWidget {
  const _PagePicker({
    required this.entry,
    required this.chosen,
    required this.onToggle,
    required this.onToggleAll,
  });

  final VaultEntry entry;
  final Set<AssetId> chosen;
  final ValueChanged<AssetId> onToggle;
  final ValueChanged<bool> onToggleAll;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final pages = entry.liveAssets.toList(growable: false);
    final all = chosen.length == pages.length;
    final caption = switch (chosen.length) {
      0 => context.l10n.exportPagesNone,
      1 => context.l10n.exportPagesOne(pages.length),
      final n => context.l10n.exportPagesSome(n, pages.length),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.exportPages,
          style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: DokkiSpace.xs),
        Wrap(
          spacing: DokkiSpace.xs,
          runSpacing: DokkiSpace.xs,
          children: [
            FilterChip(
              label: Text(context.l10n.exportAllPages),
              selected: all,
              onSelected: onToggleAll,
            ),
            for (var i = 0; i < pages.length; i++)
              FilterChip(
                label: Text('${i + 1}'),
                selected: chosen.contains(pages[i].id),
                onSelected: (_) => onToggle(pages[i].id),
              ),
          ],
        ),
        const SizedBox(height: DokkiSpace.xs),
        Text(
          caption,
          style: text.bodySmall?.copyWith(
            color: chosen.isEmpty ? scheme.error : scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Paper, orientation and images-per-page for a PDF export. Compact:
/// three rows of segmented buttons, defaults from the preset. An ID's
/// per-page choices are the ways two sides can share a page — card size
/// from the corner (the default), side by side, stacked — or one each.
class _PaperControls extends StatelessWidget {
  const _PaperControls({
    required this.entryType,
    required this.choice,
    required this.onChanged,
    this.showPerPage = true,
  });

  final EntryType entryType;
  final _PageChoice choice;
  final bool showPerPage;
  final ValueChanged<_PageChoice> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    Widget row(String label, Widget control) => Padding(
      padding: const EdgeInsets.only(bottom: DokkiSpace.sm),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          Expanded(child: control),
        ],
      ),
    );
    const dense = ButtonStyle(
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return Padding(
      padding: const EdgeInsets.only(top: DokkiSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row(
            context.l10n.exportPaper,
            SegmentedButton<PaperSize>(
              style: dense,
              showSelectedIcon: false,
              segments: [
                for (final (paper, key) in const [
                  (PaperSize.a4, 'A4'),
                  (PaperSize.a5, 'A5'),
                  (PaperSize.letter, 'LETTER'),
                  (PaperSize.legal, 'LEGAL'),
                ])
                  ButtonSegment(
                    value: paper,
                    label: Text(context.l10n.exportPaperName(key)),
                  ),
              ],
              selected: {choice.paper},
              onSelectionChanged: (v) =>
                  onChanged(choice.copyWith(paper: v.single)),
            ),
          ),
          row(
            context.l10n.exportLayout,
            SegmentedButton<Orientation>(
              style: dense,
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: Orientation.portrait,
                  label: Text(context.l10n.exportPortrait),
                ),
                ButtonSegment(
                  value: Orientation.landscape,
                  label: Text(context.l10n.exportLandscape),
                ),
              ],
              selected: {choice.orientation},
              onSelectionChanged: (v) =>
                  onChanged(choice.copyWith(orientation: v.single)),
            ),
          ),
          if (showPerPage)
            row(
              context.l10n.exportPerPage,
              SegmentedButton<_PerPage>(
                style: dense,
                showSelectedIcon: false,
                segments: entryType == EntryType.id
                    ? [
                        ButtonSegment(
                          value: _PerPage.cardSize,
                          label: Text(context.l10n.exportPerPageCard),
                        ),
                        ButtonSegment(
                          value: _PerPage.sideBySide,
                          label: Text(context.l10n.exportPerPageSide),
                        ),
                        ButtonSegment(
                          value: _PerPage.stacked,
                          label: Text(context.l10n.exportPerPageStack),
                        ),
                        const ButtonSegment(
                          value: _PerPage.one,
                          label: Text('1'),
                        ),
                      ]
                    : [
                        const ButtonSegment(
                          value: _PerPage.one,
                          label: Text('1'),
                        ),
                        ButtonSegment(
                          value: _PerPage.sideBySide,
                          label: Text(context.l10n.exportPerPageSide),
                        ),
                        ButtonSegment(
                          value: _PerPage.stacked,
                          label: Text(context.l10n.exportPerPageStack),
                        ),
                        const ButtonSegment(
                          value: _PerPage.four,
                          label: Text('4'),
                        ),
                        const ButtonSegment(
                          value: _PerPage.eight,
                          label: Text('8'),
                        ),
                      ],
                selected: {choice.perPage},
                onSelectionChanged: (v) =>
                    onChanged(choice.copyWith(perPage: v.single)),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Print size": what one copy measures on the sheet, and how many
/// copies go on it — a page of passport photos to cut out. The line
/// underneath is honest about the shape: at 35 mm wide, an uncropped
/// snapshot prints taller or shorter than 45 mm, and says so.
class _PrintSizeControls extends StatelessWidget {
  const _PrintSizeControls({
    required this.entry,
    required this.size,
    required this.copies,
    required this.sourceAspect,
    required this.onSize,
    required this.onCopies,
  });

  final VaultEntry entry;
  final PrintSize? size;
  final int copies;
  final double sourceAspect;
  final ValueChanged<PrintSize?> onSize;
  final ValueChanged<int> onCopies;

  /// What a copy will really measure: the chosen width, and the height
  /// the image's own shape gives it.
  String _actual(AppLocalizations l, PrintSize chosen) {
    if (sourceAspect <= 0) {
      return l.exportEachCopyPrints(chosen.dimensions);
    }
    final height = chosen.widthMm / sourceAspect;
    if ((height - chosen.heightMm).abs() <= chosen.heightMm * 0.02) {
      return l.exportEachCopyPrints(chosen.dimensions);
    }
    return l.exportCopyPrintsAtShape(
      chosen.widthMm.round(),
      height.round(),
      describePrintSize(l, chosen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final chosen = size;
    const dense = ButtonStyle(
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return Padding(
      padding: const EdgeInsets.only(top: DokkiSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.exportPrintSize,
            style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: DokkiSpace.xs),
          Wrap(
            spacing: DokkiSpace.xs,
            runSpacing: DokkiSpace.xs,
            children: [
              for (final option in printSizesFor(entry.type))
                ChoiceChip(
                  label: Text(describePrintSize(context.l10n, option)),
                  selected: chosen?.id == option.id,
                  onSelected: (_) => onSize(option),
                ),
              ChoiceChip(
                label: Text(context.l10n.exportFitPage),
                selected: chosen == null,
                onSelected: (_) => onSize(null),
              ),
            ],
          ),
          if (chosen != null) ...[
            const SizedBox(height: DokkiSpace.sm),
            Row(
              children: [
                SizedBox(
                  width: 72,
                  child: Text(
                    context.l10n.exportCopies,
                    style: text.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: SegmentedButton<int>(
                    style: dense,
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 1, label: Text('1')),
                      ButtonSegment(value: 2, label: Text('2')),
                      ButtonSegment(value: 4, label: Text('4')),
                      ButtonSegment(value: 6, label: Text('6')),
                      ButtonSegment(value: 8, label: Text('8')),
                    ],
                    selected: {copies},
                    onSelectionChanged: (v) => onCopies(v.single),
                  ),
                ),
              ],
            ),
            const SizedBox(height: DokkiSpace.xs),
            Text(
              _actual(context.l10n, chosen),
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

/// The "Dimensions" control (§17 "select the dimension of export... in
/// cms, pixels, ratio") for a single raster image. Owns its own text
/// controllers — [choice] is the source of truth the field text always
/// agrees with, since every edit flows out through [onChanged] and back
/// in as the very same keystroke's result, never a later rebuild.
class _DimensionControls extends StatefulWidget {
  const _DimensionControls({
    required this.entry,
    required this.choice,
    required this.onChanged,
  });

  /// Whose common sizes the first mode offers.
  final VaultEntry entry;
  final _DimensionChoice choice;
  final ValueChanged<_DimensionChoice> onChanged;

  @override
  State<_DimensionControls> createState() => _DimensionControlsState();
}

class _DimensionControlsState extends State<_DimensionControls> {
  late final _width = TextEditingController(
    text: widget.choice.width?.toString() ?? '',
  );
  late final _height = TextEditingController(
    text: widget.choice.height?.toString() ?? '',
  );
  late final _dpi = TextEditingController(text: widget.choice.dpi.toString());
  late final _edge = TextEditingController(
    text: widget.choice.ratioEdgePx.toString(),
  );

  @override
  void dispose() {
    _width.dispose();
    _height.dispose();
    _dpi.dispose();
    _edge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final choice = widget.choice;
    final sizes = printSizesFor(widget.entry.type);

    Widget field(
      TextEditingController controller,
      String label,
      ValueChanged<String> onChanged,
    ) => Expanded(
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label, isDense: true),
        onChanged: onChanged,
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(top: DokkiSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.exportDimensions,
            style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: DokkiSpace.xs),
          Wrap(
            spacing: DokkiSpace.xs,
            runSpacing: DokkiSpace.xs,
            children: [
              for (final mode in _DimensionMode.values)
                if (mode != _DimensionMode.common || sizes.isNotEmpty)
                  ChoiceChip(
                    label: Text(_dimensionModeLabel(context.l10n, mode)),
                    selected: choice.mode == mode,
                    // Switching mode keeps whatever was already typed — a
                    // tap to compare pixels against centimetres is not a
                    // re-entry.
                    onSelected: (_) =>
                        widget.onChanged(choice.copyWith(mode: mode)),
                  ),
            ],
          ),
          if (choice.mode == _DimensionMode.common) ...[
            const SizedBox(height: DokkiSpace.sm),
            Wrap(
              spacing: DokkiSpace.xs,
              runSpacing: DokkiSpace.xs,
              children: [
                for (final size in sizes)
                  ChoiceChip(
                    label: Text(describePrintSize(context.l10n, size)),
                    selected: choice.common?.id == size.id,
                    onSelected: (_) =>
                        widget.onChanged(choice.copyWith(common: size)),
                  ),
              ],
            ),
            const SizedBox(height: DokkiSpace.xs),
            Text(
              choice.common == null
                  ? context.l10n.exportPickSize
                  : context.l10n.exportSizeAtDpi(
                      choice.common!.dimensions,
                      choice.dpi,
                      choice.common!.pixelsAt(choice.dpi).width,
                      choice.common!.pixelsAt(choice.dpi).height,
                    ),
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ] else if (choice.mode == _DimensionMode.ratio) ...[
            const SizedBox(height: DokkiSpace.sm),
            Wrap(
              spacing: DokkiSpace.xs,
              runSpacing: DokkiSpace.xs,
              children: [
                for (final preset in _ratioPresets)
                  ChoiceChip(
                    label: Text(preset.label(context.l10n)),
                    selected: identical(choice.ratio, preset),
                    onSelected: (_) =>
                        widget.onChanged(choice.copyWith(ratio: preset)),
                  ),
              ],
            ),
            const SizedBox(height: DokkiSpace.sm),
            Row(
              children: [
                field(
                  _edge,
                  context.l10n.exportLongEdge,
                  (v) => widget.onChanged(
                    choice.copyWith(ratioEdgePx: int.tryParse(v) ?? 0),
                  ),
                ),
              ],
            ),
          ] else if (choice.mode != _DimensionMode.source) ...[
            const SizedBox(height: DokkiSpace.sm),
            Row(
              children: [
                field(
                  _width,
                  context.l10n.exportWidth,
                  (v) =>
                      widget.onChanged(choice.copyWith(width: int.tryParse(v))),
                ),
                const SizedBox(width: DokkiSpace.sm),
                field(
                  _height,
                  context.l10n.exportHeight,
                  (v) => widget.onChanged(
                    choice.copyWith(height: int.tryParse(v)),
                  ),
                ),
              ],
            ),
            if (choice.needsDpi) ...[
              const SizedBox(height: DokkiSpace.sm),
              Row(
                children: [
                  field(
                    _dpi,
                    context.l10n.exportDpi,
                    (v) => widget.onChanged(
                      choice.copyWith(dpi: int.tryParse(v) ?? choice.dpi),
                    ),
                  ),
                ],
              ),
            ],
          ],
          if (choice.mode != _DimensionMode.source && !choice.isValid) ...[
            const SizedBox(height: DokkiSpace.xs),
            Text(
              context.l10n.exportNeedWidthOrHeight,
              style: text.bodySmall?.copyWith(color: scheme.error),
            ),
          ],
        ],
      ),
    );
  }
}

/// The "Size range" control (§17 "select the maximum and minimum size
/// for the export"). Same controller ownership rule as
/// [_DimensionControls]: [range] and the field text never disagree.
class _SizeRangeControls extends StatefulWidget {
  const _SizeRangeControls({required this.range, required this.onChanged});

  final _SizeRange range;
  final ValueChanged<_SizeRange> onChanged;

  @override
  State<_SizeRangeControls> createState() => _SizeRangeControlsState();
}

class _SizeRangeControlsState extends State<_SizeRangeControls> {
  late final _min = TextEditingController(
    text: widget.range.minKB?.toString() ?? '',
  );
  late final _max = TextEditingController(
    text: widget.range.maxKB?.toString() ?? '',
  );

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final range = widget.range;
    return Padding(
      padding: const EdgeInsets.only(top: DokkiSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.exportSizeRange,
            style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: DokkiSpace.xs),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _min,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.l10n.exportMinKb,
                    hintText: context.l10n.exportNoFloor,
                    isDense: true,
                  ),
                  onChanged: (v) =>
                      widget.onChanged(range.copyWith(minKB: int.tryParse(v))),
                ),
              ),
              const SizedBox(width: DokkiSpace.sm),
              Expanded(
                child: TextField(
                  controller: _max,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.l10n.exportMaxKb,
                    hintText: context.l10n.exportNoCeiling,
                    isDense: true,
                  ),
                  onChanged: (v) =>
                      widget.onChanged(range.copyWith(maxKB: int.tryParse(v))),
                ),
              ),
            ],
          ),
          if (!range.isValid) ...[
            const SizedBox(height: DokkiSpace.xs),
            Text(
              context.l10n.exportRangeInvalid,
              style: text.bodySmall?.copyWith(color: scheme.error),
            ),
          ] else if (!range.isEmpty) ...[
            const SizedBox(height: DokkiSpace.xs),
            Text(
              context.l10n.exportRangeBestEffort,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Footer": the line printed under each copy — a name, the date, or
/// both. Print-only, because that is where a form asks for it.
class _FooterControls extends StatelessWidget {
  const _FooterControls({
    required this.on,
    required this.name,
    required this.withDate,
    required this.onToggle,
    required this.onDate,
    required this.onNameChanged,
  });

  final bool on;
  final TextEditingController name;
  final bool withDate;
  final ValueChanged<bool> onToggle;
  final ValueChanged<bool> onDate;
  final VoidCallback onNameChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: DokkiSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.footerTitle),
            subtitle: Text(context.l10n.footerSubtitle),
            value: on,
            onChanged: onToggle,
          ),
          if (on) ...[
            TextField(
              controller: name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: context.l10n.footerName,
                hintText: context.l10n.footerNameHint,
                // The PDF footer font is Latin-only: say so before export
                // rather than print boxes where the letters should be.
                errorText: CaptionSpec.canRender(name.text)
                    ? null
                    : context.l10n.footerLatinOnly,
                errorMaxLines: 3,
                isDense: true,
              ),
              onChanged: (_) => onNameChanged(),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(context.l10n.footerAddDate),
              value: withDate,
              onChanged: onDate,
            ),
            Text(
              context.l10n.footerBandNote,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  final ExportPreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = context.l10n.presetName(preset.id);
    return _ChoiceTile(
      icon: preset.id == 'a4pdf'
          ? Icons.picture_as_pdf_outlined
          : Icons.high_quality_outlined,
      title: name.isEmpty ? preset.displayName : name,
      hint: context.l10n.presetHint(preset.id),
      selected: selected,
      onTap: onTap,
    );
  }
}

/// "Separate images": every side or page as its own compressed JPEG.
class _ImagesTile extends StatelessWidget {
  const _ImagesTile({
    required this.selected,
    required this.hint,
    required this.onTap,
  });

  final bool selected;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _ChoiceTile(
    icon: Icons.collections_outlined,
    title: context.l10n.exportImagesTitle,
    hint: hint,
    selected: selected,
    onTap: onTap,
  );
}

/// One way to export, as a selectable card.
class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.icon,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: DokkiSpace.sm),
      child: PressScale(
        child: AnimatedContainer(
          duration: DokkiDuration.fast,
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer.withValues(alpha: 0.45)
                : scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(DokkiRadius.tile),
            border: Border.all(
              color: selected
                  ? scheme.primary
                  : scheme.outlineVariant.withValues(alpha: 0.6),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(DokkiRadius.tile),
            child: Padding(
              padding: const EdgeInsets.all(DokkiSpace.md),
              child: Row(
                children: [
                  Icon(icon, color: scheme.primary),
                  const SizedBox(width: DokkiSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: text.titleSmall),
                        Text(
                          hint,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedOpacity(
                    duration: DokkiDuration.fast,
                    opacity: selected ? 1 : 0,
                    child: Icon(Icons.check_circle, color: scheme.primary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({
    required this.stage,
    required this.stages,
    required this.onCancel,
    this.item,
    super.key,
  });

  final int stage;
  final int stages;
  final VoidCallback onCancel;

  /// Which of several images is being made, when there are several.
  final String? item;

  static List<String> _labels(AppLocalizations l) => [
    l.exportStageChecking,
    l.exportStagePages,
    l.exportStagePreparing,
    l.exportStageSizing,
    l.exportStageEncoding,
    l.exportStageSealing,
    l.exportStageRecording,
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.exportExporting, style: text.titleLarge),
        if (item != null)
          Text(
            item!,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        const SizedBox(height: DokkiSpace.lg),
        TweenAnimationBuilder<double>(
          tween: Tween(end: (stage + 1) / (stages + 1)),
          duration: DokkiDuration.normal,
          curve: DokkiCurves.standard,
          builder: (context, value, _) => LinearProgressIndicator(
            value: value,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: DokkiSpace.md),
        AnimatedSwitcher(
          duration: DokkiDuration.fast,
          child: Text(
            _labels(context.l10n)[stage.clamp(0, 6)],
            key: ValueKey(stage),
            style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: DokkiSpace.lg),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: onCancel,
            child: Text(context.l10n.commonCancel),
          ),
        ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.results,
    required this.kept,
    required this.sharing,
    required this.saving,
    required this.savedNames,
    required this.saveFailure,
    required this.saveUnavailable,
    required this.onShare,
    required this.onRetrySave,
    required this.onDone,
    super.key,
  });

  /// One export, or one per side / page for separate images.
  final List<ExportResult> results;
  final bool kept;
  final bool sharing;

  /// Still copying into Downloads.
  final bool saving;

  /// The names the files landed under in Downloads, once there.
  final List<String>? savedNames;

  /// Downloads refused the file; Share still works.
  final VaultFailure? saveFailure;
  final bool saveUnavailable;
  final VoidCallback onShare;
  final VoidCallback onRetrySave;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final result = results.first;
    final names = savedNames;
    final facts = results.length > 1
        ? [
            formatLabel(result.format),
            l.exportImagesCount(results.length),
            formatBytes(results.fold(0, (sum, r) => sum + r.actualBytes)),
          ].join(' · ')
        : [
            formatLabel(result.format),
            formatBytes(result.actualBytes),
            if (result.format != OutputFormat.pdf)
              '${result.outWidth} × ${result.outHeight}',
            if (result.pageCount > 1) l.entryPageCount(result.pageCount),
          ].join(' · ');
    final warnings = {for (final r in results) ...r.warnings}.toList();
    final title = saving
        ? l.exportSavingToDownloads
        : names != null
        ? l.exportSavedTitle
        : saveFailure != null
        ? l.exportSaveFailed
        : l.exportReadyTitle;
    final where = names == null
        ? null
        : names.length == 1
        ? names.single
        : l.downloadsSavedMany(names.length);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox.square(
              dimension: 48,
              child: AnimatedSwitcher(
                duration: DokkiDuration.normal,
                switchInCurve: DokkiCurves.pop,
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: saving
                    ? const Padding(
                        key: ValueKey('saving'),
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(strokeWidth: 3),
                      )
                    : DecoratedBox(
                        key: ValueKey(saveFailure != null),
                        decoration: BoxDecoration(
                          color: saveFailure != null
                              ? scheme.errorContainer
                              : scheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            saveFailure != null
                                ? Icons.priority_high_rounded
                                : names != null
                                ? Icons.download_done_rounded
                                : Icons.check_rounded,
                            color: saveFailure != null
                                ? scheme.onErrorContainer
                                : scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(width: DokkiSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSwitcher(
                    duration: DokkiDuration.fast,
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.centerLeft,
                      children: [...previous, ?current],
                    ),
                    child: Text(
                      title,
                      key: ValueKey(title),
                      style: text.titleLarge,
                    ),
                  ),
                  if (where != null)
                    Text(
                      where,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  Text(
                    facts,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (saveUnavailable) ...[
          const SizedBox(height: DokkiSpace.md),
          Text(l.downloadsUnavailable, style: text.bodySmall),
        ],
        if (warnings.isNotEmpty) ...[
          const SizedBox(height: DokkiSpace.lg),
          for (var i = 0; i < warnings.length; i++)
            FadeSlideIn.staggered(
              i + 1,
              child: Padding(
                padding: const EdgeInsets.only(bottom: DokkiSpace.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: DokkiSpace.sm),
                    Expanded(
                      child: Text(
                        describeExportWarning(l, warnings[i]),
                        style: text.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        const SizedBox(height: DokkiSpace.lg),
        Wrap(
          spacing: DokkiSpace.sm,
          runSpacing: DokkiSpace.sm,
          children: [
            // The plain copy goes to Downloads by itself, so that is
            // said from the moment it starts; "when shared" only when
            // nothing reached Downloads.
            SecurityChip(
              saving || names != null
                  ? l.exportInDownloadsUnencrypted
                  : l.exportLeavesUnencrypted,
              icon: Icons.lock_open_outlined,
            ),
            if (kept)
              SecurityChip(
                l.exportKeptSevenDays,
                icon: Icons.inventory_2_outlined,
              ),
          ],
        ),
        const SizedBox(height: DokkiSpace.lg),
        if (saveFailure != null) ...[
          FilledButton.icon(
            onPressed: onRetrySave,
            icon: const Icon(Icons.download_rounded),
            label: Text(l.exportSaveAgain),
          ),
          const SizedBox(height: DokkiSpace.sm),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onDone,
                child: Text(l.commonDone),
              ),
            ),
            const SizedBox(width: DokkiSpace.sm),
            Expanded(
              child: FilledButton.icon(
                onPressed: sharing || saving ? null : onShare,
                icon: sharing
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.share_outlined),
                label: Text(l.commonShare),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One of the sheet's one-tap ways out.
final class _QuickChoice {
  const _QuickChoice({
    required this.icon,
    required this.title,
    required this.hint,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback onTap;
}

/// A large, labelled row: tap it and the file is made and saved. The
/// first (the likeliest) is filled with the accent so the eye lands on
/// it.
class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.choice, required this.primary});

  final _QuickChoice choice;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final background = primary
        ? scheme.primaryContainer
        : scheme.surfaceContainerHigh;
    final foreground = primary ? scheme.onPrimaryContainer : scheme.onSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: DokkiSpace.sm),
      child: PressScale(
        child: Material(
          color: background,
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: choice.onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DokkiSpace.lg,
                  vertical: DokkiSpace.md,
                ),
                child: Row(
                  children: [
                    Icon(choice.icon, color: foreground, size: 26),
                    const SizedBox(width: DokkiSpace.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            choice.title,
                            style: text.titleSmall?.copyWith(color: foreground),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            choice.hint,
                            style: text.bodySmall?.copyWith(
                              color: foreground.withValues(alpha: 0.72),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: DokkiSpace.sm),
                    Icon(
                      Icons.download_rounded,
                      color: foreground.withValues(alpha: 0.8),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Folds the full form in and out.
class _MoreOptions extends StatelessWidget {
  const _MoreOptions({required this.open, required this.onTap});

  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: onTap,
      icon: AnimatedRotation(
        turns: open ? 0.5 : 0,
        duration: DokkiDuration.normal,
        curve: DokkiCurves.spring,
        child: const Icon(Icons.expand_more_rounded),
      ),
      label: Text(
        open ? context.l10n.exportFewerOptions : context.l10n.exportMoreOptions,
      ),
    ),
  );
}

class _Failed extends StatelessWidget {
  const _Failed({
    required this.failure,
    required this.onRetry,
    required this.onClose,
    super.key,
  });

  final VaultFailure failure;
  final VoidCallback onRetry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final copy = describeFailure(context.l10n, failure);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(copy.title, style: text.titleLarge),
        const SizedBox(height: DokkiSpace.sm),
        Text(
          copy.detail,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: DokkiSpace.lg),
        if (failure is! OperationCancelled)
          FilledButton(
            onPressed: onRetry,
            child: Text(context.l10n.openingTryAgain),
          ),
        const SizedBox(height: DokkiSpace.sm),
        OutlinedButton(
          onPressed: onClose,
          child: Text(context.l10n.commonClose),
        ),
      ],
    );
  }
}
