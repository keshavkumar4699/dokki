/// The edit screen: the visible image on a dark canvas with the edits
/// lined up so far, tools along the bottom — straighten, crop, rotate,
/// reduce noise, filter, and (for a photo) backdrop — Undo, and one
/// **Save** that makes a single new version. On a document or a two-sided ID, Save
/// asks whether the same edits should reach the other pages / side.
/// Closing without saving discards everything; the version graph never
/// hears about an unsaved edit.
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/export_copy.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';
import 'corner_editor.dart';
import 'crop_editor.dart';

/// Opens the editor on [asset], one of [entry]'s images; [label] names
/// it ("Page 2 of 5", "Front"). Resolves to the message to show for what
/// was saved, or `null` when nothing was.
Future<String?> showEditScreen(
  BuildContext context, {
  required VaultEntry entry,
  required Asset asset,
  required String label,
}) => Navigator.of(context).push<String>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => EditScreen(entry: entry, asset: asset, label: label),
  ),
);

class EditScreen extends ConsumerStatefulWidget {
  const EditScreen({
    required this.entry,
    required this.asset,
    required this.label,
    super.key,
  });

  final VaultEntry entry;
  final Asset asset;
  final String label;

  @override
  ConsumerState<EditScreen> createState() => _EditScreenState();
}

/// One user action on the stack — a filter is several ops but one undo.
final class _Edit {
  const _Edit(this.label, this.ops);

  final String label;
  final int ops;
}

enum _Panel { none, denoise, filter, backdrop }

/// The colours a passport-style photo is asked to sit on. Light blue
/// first: it is what most forms want.
final class _Backdrop {
  const _Backdrop(this.id, this.color);

  /// Key for the colour's name in the translations.
  final String id;
  final int color;

  String label(AppLocalizations l) => l.backdropColor(id);
}

const _backdrops = [
  _Backdrop('lightBlue', 0xFFADD8E6),
  _Backdrop('white', 0xFFFFFFFF),
  _Backdrop('offWhite', 0xFFF2F2F2),
  _Backdrop('grey', 0xFFBFBFBF),
  _Backdrop('red', 0xFFD64545),
];

/// The canvas behind the image: dark whatever the app theme, the way
/// photo editors are, so the picture and not the chrome owns the eye.
const _canvas = Color(0xFF101114);

class _EditScreenState extends ConsumerState<EditScreen> {
  EditSession? _session;
  Uint8List? _preview;
  VaultFailure? _openFailure;
  final List<_Edit> _edits = [];

  /// A render or the save is running: tools wait, the preview dims.
  bool _busy = false;
  bool _saving = false;
  String? _savingWhat;

  _Panel _panel = _Panel.none;
  DenoiseStrength _strength = DenoiseStrength.medium;
  DocumentFilter? _filter;
  _Backdrop _backdrop = _backdrops.first;

  bool get _dirty => _edits.isNotEmpty;

  bool get _ready => _session != null && _preview != null && !_busy;

  List<Asset> get _siblings => [
    for (final a in widget.entry.liveAssets)
      if (a.id != widget.asset.id) a,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  @override
  void dispose() {
    // Left without Save (back, swipe, the app killing the route): the
    // scratch copies go, the pending ops with them.
    _session?.discard();
    super.dispose();
  }

  Future<void> _open() async {
    final started = await ref
        .read(appGraphProvider)
        .startEdit
        .execute(widget.asset.id);
    if (!mounted) {
      return;
    }
    switch (started) {
      case Ok(:final value):
        _session = value;
        await _render();
      case Err(:final error):
        setState(() => _openFailure = error);
    }
  }

  Future<void> _render() async {
    final session = _session!;
    setState(() => _busy = true);
    final rendered = await session.preview();
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      rendered.fold((bytes) => _preview = bytes, (failure) {
        showFailureSnack(context, failure);
      });
    });
  }

  Future<void> _apply(String label, List<ImageOp> ops) async {
    _session!.addAll(ops);
    setState(() {
      _edits.add(_Edit(label, ops.length));
      _panel = _Panel.none;
    });
    await _render();
  }

  Future<void> _undo() async {
    if (_edits.isEmpty) {
      return;
    }
    final last = _edits.removeLast();
    for (var i = 0; i < last.ops; i++) {
      _session!.undo();
    }
    await _render();
  }

  Future<void> _rotate() =>
      _apply(context.l10n.editChipRotated, const [RotateOp(1)]);

  /// Crop to one of the shapes this type is asked for — a passport
  /// photo, a signature box — or freehand. The rectangle is normalised,
  /// so it means the same at preview size and at full resolution.
  Future<void> _crop() async {
    final preview = _preview;
    if (preview == null) {
      return;
    }
    setState(() => _panel = _Panel.none);
    final shapes = [
      for (final size in printSizesFor(widget.entry.type))
        CropShape(
          describePrintSize(context.l10n, size),
          size.aspectRatio,
          hint: size.dimensions,
        ),
      CropShape(context.l10n.cropSquare, 1),
      CropShape(context.l10n.cropA4Page, 210 / 297),
    ];
    final rect = await showCropEditor(
      context,
      bytes: preview,
      aspectRatio: _session!.aspectRatio,
      shapes: shapes,
    );
    if (rect == null || !mounted) {
      return;
    }
    await _apply(context.l10n.editChipCropped, [CropOp(rect)]);
  }

  Future<void> _denoise() => _apply(
    context.l10n.editChipDenoised(_strength.name),
    [DenoiseOp(_strength)],
  );

  Future<void> _applyFilter() =>
      _apply(context.l10n.filterName(_filter!.name), _filter!.ops);

  /// Cut the subject out and paint the new colour behind them. The
  /// segmenter finds the person, so a cluttered room goes with the rest
  /// of the background instead of confusing a border fill. A soft edge
  /// (2 px) rather than a cut-out staircase.
  Future<void> _applyBackdrop() =>
      _apply(context.l10n.editChipBackdrop(_backdrop.label(context.l10n)), [
        BackgroundOp(
          BackgroundSpec(
            color: _backdrop.color,
            blurRadius: 2,
            method: BackgroundMethod.segment,
          ),
        ),
      ]);

  void _toggle(_Panel panel) =>
      setState(() => _panel = _panel == panel ? _Panel.none : panel);

  /// Detect on the preview as it stands, let the user adjust, add the
  /// warp to the session — the pixels stay put until Save.
  Future<void> _straighten() async {
    final session = _session!;
    final preview = _preview;
    if (preview == null) {
      return;
    }
    setState(() {
      _busy = true;
      _panel = _Panel.none;
    });
    final detected = await session.detect();
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    final Quad? initial;
    switch (detected) {
      case Ok(:final value):
        initial = value;
      case Err(:final error):
        showFailureSnack(context, error);
        return;
    }
    final quad = await showCornerEditor(
      context,
      bytes: preview,
      aspectRatio: session.aspectRatio,
      detected: initial,
      redetect: () async => (await session.detect()).okOrNull,
    );
    if (quad == null || !mounted) {
      return;
    }
    await _apply(context.l10n.editChipStraightened, [PerspectiveOp(quad)]);
  }

  /// One version here — and, if the user says so, one on every other
  /// page (or the other side) too.
  Future<void> _save() async {
    final session = _session!;
    final siblings = _siblings;
    var alsoTo = const <AssetId>[];
    if (siblings.isNotEmpty) {
      final all = await _askApplyToAll(siblings.length + 1);
      if (all == null || !mounted) {
        return;
      }
      if (all) {
        alsoTo = [for (final a in siblings) a.id];
      }
    }
    final total = 1 + alsoTo.length;
    setState(() {
      _busy = true;
      _saving = true;
      _savingWhat = total > 1
          ? context.l10n.editSavingOf(1, total)
          : context.l10n.editSaving;
    });
    final saved = await session.save(
      applyAlsoTo: alsoTo,
      progress: (done, _) {
        if (mounted && done < total) {
          setState(
            () => _savingWhat = context.l10n.editSavingOf(done + 1, total),
          );
        }
      },
    );
    if (!mounted) {
      return;
    }
    switch (saved) {
      case Ok(:final value):
        _session = null; // closed by save; nothing to discard
        Navigator.of(context).pop(_message(value, total));
      case Err(:final error) when session.isClosed:
        // This image was saved before the failure; only what came after
        // (a sibling) is lost, and the entry says so.
        _session = null;
        Navigator.of(context).pop(describeFailure(context.l10n, error).detail);
      case Err(:final error):
        setState(() {
          _busy = false;
          _saving = false;
          _savingWhat = null;
        });
        showFailureSnack(context, error);
    }
  }

  String _message(EditSaved saved, int total) {
    final l = context.l10n;
    final sides = widget.entry.type == EntryType.id;
    if (total == 1) {
      return l.editSavedOne;
    }
    final done = 1 + saved.appliedAlsoTo.length;
    if (saved.failed.isEmpty) {
      return sides ? l.editSavedAllSides(done) : l.editSavedAllPages(done);
    }
    final first = describeFailure(l, saved.failed.values.first).title;
    final failed = saved.failed.length;
    return sides
        ? l.editSavedSomeSides(done, total, failed, first)
        : l.editSavedSomePages(done, total, failed, first);
  }

  Future<bool?> _askApplyToAll(int count) {
    final isId = widget.entry.type == EntryType.id;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isId
              ? context.l10n.editApplyBothSidesTitle
              : context.l10n.editApplyAllPagesTitle,
        ),
        content: Text(
          isId
              ? context.l10n.editApplyBothSidesBody
              : context.l10n.editApplyAllPagesBody(count),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              isId
                  ? context.l10n.editThisSideOnly
                  : context.l10n.editThisPageOnly,
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              isId
                  ? context.l10n.editBothSides
                  : context.l10n.editAllPages(count),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _close() async {
    final session = _session;
    if (session == null || !_dirty) {
      Navigator.of(context).pop();
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.editDiscardTitle),
        content: Text(context.l10n.editDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.editKeepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.editDiscard),
          ),
        ],
      ),
    );
    if ((discard ?? false) && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) {
          _close();
        }
      },
      // Light status-bar icons over the dark canvas, whatever the theme.
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: _canvas,
          body: SafeArea(
            child: Column(
              children: [
                _TopBar(
                  label: widget.label,
                  canUndo: _ready && _dirty,
                  canSave: _ready && _dirty,
                  saving: _saving,
                  onClose: _saving ? null : _close,
                  onUndo: _undo,
                  onSave: _save,
                ),
                Expanded(
                  child: _openFailure != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(DokkiSpace.xl),
                            child: Text(
                              describeFailure(
                                context.l10n,
                                _openFailure!,
                              ).detail,
                              textAlign: TextAlign.center,
                              style: text.bodyMedium?.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        )
                      : _Canvas(
                          preview: _preview,
                          busy: _busy,
                          caption: _savingWhat,
                        ),
                ),
                _BottomPanel(
                  edits: _edits,
                  canDetect: _session?.canDetect ?? false,
                  ready: _ready,
                  panel: _panel,
                  strength: _strength,
                  filter: _filter,
                  onStrength: (s) => setState(() => _strength = s),
                  onFilter: (f) => setState(() => _filter = f),
                  onToggle: _toggle,
                  backdrop: _backdrop,
                  onBackdrop: (b) => setState(() => _backdrop = b),
                  onApplyBackdrop: _applyBackdrop,
                  showBackdrop: widget.entry.type == EntryType.photo,
                  filters: DocumentFilter.forType(widget.entry.type),
                  onStraighten: _straighten,
                  onCrop: _crop,
                  onRotate: _rotate,
                  onDenoise: _denoise,
                  onApplyFilter: _filter == null ? null : _applyFilter,
                  hint: !_dirty
                      ? context.l10n.editHintIdle
                      : context.l10n.editHintPending(_edits.length),
                  scheme: scheme,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.label,
    required this.canUndo,
    required this.canSave,
    required this.saving,
    required this.onClose,
    required this.onUndo,
    required this.onSave,
  });

  final String label;
  final bool canUndo;
  final bool canSave;
  final bool saving;
  final VoidCallback? onClose;
  final VoidCallback onUndo;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DokkiSpace.xs,
        DokkiSpace.xs,
        DokkiSpace.md,
        DokkiSpace.xs,
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: context.l10n.commonClose,
            onPressed: onClose,
            icon: const Icon(Icons.close),
            color: Colors.white,
          ),
          const SizedBox(width: DokkiSpace.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.editTitle,
                  style: text.titleMedium?.copyWith(color: Colors.white),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium?.copyWith(color: Colors.white60),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: context.l10n.editUndo,
            onPressed: canUndo ? onUndo : null,
            icon: const Icon(Icons.undo),
            color: Colors.white,
            disabledColor: Colors.white24,
          ),
          const SizedBox(width: DokkiSpace.xs),
          // Sized here on purpose: the app's FilledButton theme is
          // full-width (`Size.fromHeight`), which in a row means "as wide
          // as the row" — this stays a pill.
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.lg),
              shape: const StadiumBorder(),
              backgroundColor: Colors.white,
              foregroundColor: _canvas,
              disabledBackgroundColor: Colors.white12,
              disabledForegroundColor: Colors.white38,
            ),
            onPressed: canSave ? onSave : null,
            child: saving
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(context.l10n.commonSave),
          ),
        ],
      ),
    );
  }
}

class _Canvas extends StatelessWidget {
  const _Canvas({
    required this.preview,
    required this.busy,
    required this.caption,
  });

  final Uint8List? preview;
  final bool busy;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (preview != null)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DokkiSpace.lg,
              vertical: DokkiSpace.md,
            ),
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(DokkiRadius.card),
                child: Image.memory(
                  preview!,
                  fit: BoxFit.contain,
                  // The bytes swap on every render; keep the last frame up
                  // until the next decodes.
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => Text(
                    context.l10n.editPreviewUnavailable,
                    style: text.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                ),
              ),
            ),
          ),
        // Built only while it shows: an indeterminate spinner at opacity 0
        // would keep the frame clock ticking.
        if (busy || preview == null)
          IgnorePointer(
            child: ColoredBox(
              color: Colors.black38,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    if (caption != null) ...[
                      const SizedBox(height: DokkiSpace.md),
                      Text(
                        caption!,
                        style: text.labelLarge?.copyWith(color: Colors.white),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.edits,
    required this.canDetect,
    required this.ready,
    required this.panel,
    required this.strength,
    required this.filter,
    required this.onStrength,
    required this.onFilter,
    required this.onToggle,
    required this.backdrop,
    required this.onBackdrop,
    required this.onApplyBackdrop,
    required this.showBackdrop,
    required this.filters,
    required this.onStraighten,
    required this.onCrop,
    required this.onRotate,
    required this.onDenoise,
    required this.onApplyFilter,
    required this.hint,
    required this.scheme,
  });

  final List<_Edit> edits;
  final bool canDetect;
  final bool ready;
  final _Panel panel;
  final DenoiseStrength strength;
  final DocumentFilter? filter;
  final ValueChanged<DenoiseStrength> onStrength;
  final ValueChanged<DocumentFilter> onFilter;
  final ValueChanged<_Panel> onToggle;
  final _Backdrop backdrop;
  final ValueChanged<_Backdrop> onBackdrop;
  final VoidCallback onApplyBackdrop;

  /// A backdrop is a portrait idea: only a photo offers it.
  final bool showBackdrop;

  /// The filter chips for this entry's type.
  final List<DocumentFilter> filters;
  final VoidCallback onStraighten;
  final VoidCallback onCrop;
  final VoidCallback onRotate;
  final VoidCallback onDenoise;
  final VoidCallback? onApplyFilter;
  final String hint;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(DokkiRadius.sheet),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          DokkiSpace.lg,
          DokkiSpace.md,
          DokkiSpace.lg,
          DokkiSpace.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // What is lined up, newest last — the Undo target.
            AnimatedSize(
              duration: DokkiDuration.fast,
              alignment: Alignment.topCenter,
              child: edits.isEmpty
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(bottom: DokkiSpace.sm),
                      child: SizedBox(
                        height: 32,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: edits.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: DokkiSpace.xs),
                          itemBuilder: (context, i) => Chip(
                            label: Text(edits[i].label),
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            avatar: Icon(
                              Icons.check,
                              size: 16,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: DokkiSpace.md),
            Row(
              children: [
                if (canDetect)
                  _Tool(
                    icon: Icons.document_scanner_outlined,
                    label: context.l10n.editToolStraighten,
                    onTap: ready ? onStraighten : null,
                  ),
                _Tool(
                  icon: Icons.crop,
                  label: context.l10n.editToolCrop,
                  onTap: ready ? onCrop : null,
                ),
                _Tool(
                  icon: Icons.rotate_90_degrees_cw_outlined,
                  label: context.l10n.editToolRotate,
                  onTap: ready ? onRotate : null,
                ),
                _Tool(
                  icon: Icons.blur_on,
                  label: context.l10n.editToolReduceNoise,
                  active: panel == _Panel.denoise,
                  onTap: ready ? () => onToggle(_Panel.denoise) : null,
                ),
                _Tool(
                  icon: Icons.auto_fix_high_outlined,
                  label: context.l10n.editToolFilter,
                  active: panel == _Panel.filter,
                  onTap: ready ? () => onToggle(_Panel.filter) : null,
                ),
                if (showBackdrop)
                  _Tool(
                    icon: Icons.format_paint_outlined,
                    label: context.l10n.editToolBackdrop,
                    active: panel == _Panel.backdrop,
                    onTap: ready ? () => onToggle(_Panel.backdrop) : null,
                  ),
              ],
            ),
            AnimatedSize(
              duration: DokkiDuration.normal,
              curve: DokkiCurves.standard,
              alignment: Alignment.topCenter,
              child: switch (panel) {
                _Panel.none => const SizedBox(width: double.infinity),
                _Panel.denoise => _PanelBody(
                  key: const ValueKey('denoise'),
                  subtitle: context.l10n.editDenoiseSubtitle,
                  control: SegmentedButton<DenoiseStrength>(
                    segments: [
                      for (final s in DenoiseStrength.values)
                        ButtonSegment(
                          value: s,
                          label: Text(context.l10n.denoiseStrength(s.name)),
                        ),
                    ],
                    selected: {strength},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) => onStrength(s.single),
                  ),
                  action: context.l10n.editToolReduceNoise,
                  onApply: ready ? onDenoise : null,
                ),
                _Panel.filter => _PanelBody(
                  key: const ValueKey('filter'),
                  subtitle: filter == null
                      ? context.l10n.editFilterSubtitle
                      : context.l10n.filterHint(filter!.name),
                  control: Wrap(
                    spacing: DokkiSpace.sm,
                    runSpacing: DokkiSpace.xs,
                    children: [
                      for (final f in filters)
                        ChoiceChip(
                          label: Text(context.l10n.filterName(f.name)),
                          selected: filter == f,
                          onSelected: (_) => onFilter(f),
                        ),
                    ],
                  ),
                  action: context.l10n.editApplyFilter,
                  onApply: ready ? onApplyFilter : null,
                ),
                _Panel.backdrop => _PanelBody(
                  key: const ValueKey('backdrop'),
                  subtitle: context.l10n.editBackdropSubtitle,
                  control: Wrap(
                    spacing: DokkiSpace.sm,
                    runSpacing: DokkiSpace.xs,
                    children: [
                      for (final b in _backdrops)
                        ChoiceChip(
                          avatar: CircleAvatar(
                            backgroundColor: Color(b.color),
                            radius: 8,
                          ),
                          label: Text(b.label(context.l10n)),
                          selected: backdrop.id == b.id,
                          onSelected: (_) => onBackdrop(b),
                        ),
                    ],
                  ),
                  action: context.l10n.editReplaceBackground,
                  onApply: ready ? onApplyBackdrop : null,
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelBody extends StatelessWidget {
  const _PanelBody({
    required this.subtitle,
    required this.control,
    required this.action,
    required this.onApply,
    super.key,
  });

  final String subtitle;
  final Widget control;
  final String action;
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: DokkiSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          control,
          const SizedBox(height: DokkiSpace.sm),
          Text(
            subtitle,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: DokkiSpace.sm),
          FilledButton.tonal(onPressed: onApply, child: Text(action)),
        ],
      ),
    );
  }
}

/// A round tool button with its name under it; [active] while its
/// panel is open.
class _Tool extends StatelessWidget {
  const _Tool({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: PressScale(
        scale: 0.92,
        enabled: onTap != null,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(DokkiRadius.tile),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: DokkiSpace.xs),
            child: AnimatedOpacity(
              duration: DokkiDuration.fast,
              opacity: onTap == null ? 0.4 : 1,
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: DokkiDuration.normal,
                    curve: DokkiCurves.standard,
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: active
                          ? scheme.primary
                          : scheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: active ? scheme.onPrimary : scheme.primary,
                    ),
                  ),
                  const SizedBox(height: DokkiSpace.xs),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelSmall,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
