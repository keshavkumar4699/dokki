/// The export sheet (§11 quick export): pick a preset — and, for a
/// document, which pages (all, or one by one) — set a size range, the
/// paper or the dimensions, export, read the honest summary, share. Two
/// taps from the entry to a shared file; no editor.
library;

import 'dart:async';

import 'package:flutter/material.dart' hide Orientation;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart'
    show A4PdfPreset, PrintSize, defaultPrintSizeFor, printSizesFor;
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/export_copy.dart';
import '../../core_ui/failure_messages.dart';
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

/// Re-runs a past export of [entryId] and offers to share it (§11.7
/// "Export Again").
Future<void> showExportAgainSheet(
  BuildContext context,
  EntryId entryId,
  ExportId exportId,
) => showModalBottomSheet<void>(
  context: context,
  sheetAnimationStyle: DokkiMotion.sheet,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _ExportSheet(entryId: entryId, again: exportId),
);

/// Decrypts a past export's artifact into the share cache and hands it to
/// the system share sheet — used by the sheet's Share button and by the
/// history list. A file nobody took is discarded at once; a delivered
/// one is left for the lifecycle sweep, since the receiver may still be
/// reading it when the sheet closes (§7.1).
/// Writes a past export into the phone's Downloads and says where it
/// went. The copy is plaintext from then on — the button that calls
/// this says so — and the share cache is swept as usual afterwards.
Future<void> saveExportToDownloads(
  BuildContext context,
  WidgetRef ref,
  ExportId exportId,
) async {
  final prepared = await ref.read(appGraphProvider).prepareShare(exportId);
  if (!context.mounted) {
    return;
  }
  await prepared.fold((handle) async {
    final save = handle.saveToDownloads;
    if (save == null) {
      await handle.discard();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(context.l10n.downloadsUnavailable)),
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
      (name) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.downloadsSaved(name))),
        ),
      (failure) => showFailureSnack(context, failure),
    );
  }, (failure) async => showFailureSnack(context, failure));
}

Future<void> shareExport(
  BuildContext context,
  WidgetRef ref,
  ExportId exportId,
) async {
  final prepared = await ref.read(appGraphProvider).prepareShare(exportId);
  if (!context.mounted) {
    return;
  }
  await prepared.fold((handle) async {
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
          showFailureSnack(context, failure);
        }
      },
    );
  }, (failure) async => showFailureSnack(context, failure));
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
  const _ExportSheet({this.entry, this.visible, this.entryId, this.again});

  final VaultEntry? entry;
  final Asset? visible;

  /// The entry whose history to refresh; [entry] when opened from it.
  final EntryId? entryId;
  final ExportId? again;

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
  late bool _busy = widget.again != null;
  int _stage = 0;
  int _stages = 1;
  ExportResult? _result;
  VaultFailure? _failure;
  bool _sharing = false;
  CancellationToken? _cancel;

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
      _isPdfPreset(entry) &&
      _imageCount <= 1 &&
      entry.type != EntryType.id &&
      printSizesFor(entry.type).isNotEmpty;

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
      _isPdfPreset(entry) &&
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

  Future<void> _run() async {
    final exports = ref.read(appGraphProvider).exports;
    final cancel = CancellationToken();
    setState(() {
      _busy = true;
      _failure = null;
      _result = null;
      _stage = 0;
      _cancel = cancel;
    });
    void progress(int done, int? total) {
      if (mounted) {
        setState(() {
          _stage = done;
          _stages = total ?? 1;
        });
      }
    }

    final again = widget.again;
    final entry = widget.entry;
    final result = again != null
        ? await exports.again(again, progress: progress, cancel: cancel)
        : await exports.quick(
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
          );
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      _cancel = null;
      result.fold((r) => _result = r, (f) => _failure = f);
    });
    if (result.isOk) {
      ref.read(appGraphProvider).analytics.report(VaultEvent.exportCompleted);
    }
    final entryId = widget.entry?.id ?? widget.entryId;
    if (entryId != null) {
      ref.invalidate(exportHistoryProvider(entryId));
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
    final result = _result;
    if (result == null || _sharing) {
      return;
    }
    setState(() => _sharing = true);
    await shareExport(context, ref, result.id);
    if (mounted) {
      setState(() => _sharing = false);
    }
  }

  Future<void> _saveToDownloads() async {
    final result = _result;
    if (result == null || _sharing) {
      return;
    }
    setState(() => _sharing = true);
    await saveExportToDownloads(context, ref, result.id);
    if (mounted) {
      setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final entry = widget.entry;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DokkiSpace.lg,
        0,
        DokkiSpace.lg,
        DokkiSpace.xl,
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
          child: switch ((_busy, _result, _failure)) {
            (true, _, _) => _Progress(
              key: const ValueKey('busy'),
              stage: _stage,
              stages: _stages,
              onCancel: () => _cancel?.cancel(),
            ),
            (_, final ExportResult result, _) => _Summary(
              key: const ValueKey('done'),
              result: result,
              kept: _keep,
              sharing: _sharing,
              onShare: _share,
              onSave: _saveToDownloads,
              onDone: () => Navigator.of(context).pop(),
            ),
            (_, _, final VaultFailure failure) => _Failed(
              key: const ValueKey('failed'),
              failure: failure,
              onRetry: _run,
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
                      context.l10n.exportSubtitle,
                      style: text.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (entry != null && entry.type == EntryType.document) ...[
                      const SizedBox(height: DokkiSpace.lg),
                      _PagePicker(
                        entry: entry,
                        chosen: _chosen,
                        onToggle: (id) => _togglePage(entry, id),
                        onToggleAll: (all) => _toggleAllPages(entry, all: all),
                      ),
                    ],
                    const SizedBox(height: DokkiSpace.lg),
                    for (final preset in _visiblePresets(entry))
                      _PresetTile(
                        preset: preset,
                        selected: preset.id == _presetId,
                        onTap: () => setState(() => _presetId = preset.id),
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
                    if (entry != null && _isPdfPreset(entry))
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
                        onChanged: (c) => setState(() => _dimensionChoice = c),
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
                      icon: const Icon(Icons.ios_share_outlined),
                      label: Text(context.l10n.exportTitle),
                    ),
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
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final icon = preset.id == 'a4pdf'
        ? Icons.picture_as_pdf_outlined
        : Icons.high_quality_outlined;
    final hint = context.l10n.presetHint(preset.id);
    final name = context.l10n.presetName(preset.id);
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
                        Text(
                          name.isEmpty ? preset.displayName : name,
                          style: text.titleSmall,
                        ),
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
    super.key,
  });

  final int stage;
  final int stages;
  final VoidCallback onCancel;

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
    required this.result,
    required this.kept,
    required this.sharing,
    required this.onShare,
    required this.onSave,
    required this.onDone,
    super.key,
  });

  final ExportResult result;
  final bool kept;
  final bool sharing;
  final VoidCallback onShare;
  final VoidCallback onSave;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final facts = [
      formatLabel(result.format),
      formatBytes(result.actualBytes),
      if (result.format != OutputFormat.pdf)
        '${result.outWidth} × ${result.outHeight}',
      if (result.pageCount > 1) context.l10n.entryPageCount(result.pageCount),
    ].join(' · ');
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            PopIn(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.tertiaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(DokkiSpace.sm),
                  child: Icon(
                    Icons.check_rounded,
                    color: scheme.onTertiaryContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(width: DokkiSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.exportReadyTitle, style: text.titleLarge),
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
        if (result.warnings.isNotEmpty) ...[
          const SizedBox(height: DokkiSpace.lg),
          for (var i = 0; i < result.warnings.length; i++)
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
                        describeExportWarning(context.l10n, result.warnings[i]),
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
            SecurityChip(
              context.l10n.exportLeavesUnencrypted,
              icon: Icons.lock_open_outlined,
            ),
            if (kept)
              SecurityChip(
                context.l10n.exportKeptSevenDays,
                icon: Icons.inventory_2_outlined,
              ),
          ],
        ),
        const SizedBox(height: DokkiSpace.lg),
        FilledButton.icon(
          onPressed: sharing ? null : onShare,
          icon: sharing
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.share_outlined),
          label: Text(context.l10n.commonShare),
        ),
        const SizedBox(height: DokkiSpace.sm),
        OutlinedButton.icon(
          onPressed: sharing ? null : onSave,
          icon: const Icon(Icons.download_outlined),
          label: Text(context.l10n.commonSaveToDownloads),
        ),
        const SizedBox(height: DokkiSpace.sm),
        OutlinedButton(onPressed: onDone, child: Text(context.l10n.commonDone)),
      ],
    );
  }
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
