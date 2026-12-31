/// The editor (2026-10-15): one screen for a whole entry — every page or
/// side, swiped through on a dark canvas — and the one place pages are
/// added. Nothing reaches the vault until **Save**:
///
/// - a **new** entry (straight from the scanner or the gallery) exists
///   only here until then; Save makes it, with every edit baked in;
/// - on an **existing** entry, each edited page becomes one new version
///   (the old one stays in history) and new pages are added in place.
///
/// A document's pages get a **+** beside them — after the first page,
/// on both sides of a middle page, on both sides of the last — and an ID
/// one for its missing side. A new page or card has its corners traced
/// and is straightened by itself, the outline drawn before your eyes.
/// Tools along the bottom work on the page in view: straighten, crop,
/// rotate, the looks (each shown on this page before it is chosen, and
/// open by themselves on a fresh scan), backdrop (a photo, with a brush
/// over the cut-out), and the sliders, which the picture follows under the
/// finger. Holding **Before** shows the picture without any of it.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/export_copy.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/tight_label.dart';
import '../../core_ui/widgets/tool_button.dart';
import '../../l10n/l10n.dart';
import '../capture_import/name_sheet.dart';
import '../capture_import/scanner_screen.dart';
import '../kit/kit_providers.dart' show ownFoldersProvider;
import 'backdrop_panel.dart';
import 'brush_screen.dart';
import 'corner_editor.dart';
import 'crop_editor.dart';
import 'look_strip.dart';

/// What the editor opens on.
sealed class EditorTarget {
  const EditorTarget();
}

/// An entry already in the vault, starting on page [startIndex].
final class EditExisting extends EditorTarget {
  const EditExisting(this.entry, {this.startIndex = 0});

  final VaultEntry entry;
  final int startIndex;
}

/// A new entry of [type] from fresh images; it exists only in the editor
/// until Save, which asks what it is called. [folderId] is the person it
/// is saved under and [slot] the place in the form kit it was shot for,
/// if any.
final class EditNew extends EditorTarget {
  const EditNew(this.type, this.outcome, {this.folderId, this.slot});

  final EntryType type;
  final ScanOutcome outcome;
  final FolderId? folderId;
  final KitSlot? slot;
}

/// What Save did: the entry, and what to tell the user about it.
final class EditorResult {
  const EditorResult(this.entryId, this.message);

  final EntryId entryId;
  final String message;
}

Future<EditorResult?> showEntryEditor(
  NavigatorState navigator,
  EditorTarget target,
) => navigator.push<EditorResult>(
  PageRouteBuilder<EditorResult>(
    transitionDuration: DokkiDuration.slow,
    reverseTransitionDuration: DokkiDuration.normal,
    pageBuilder: (_, _, _) => EditScreen(target: target),
    transitionsBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: DokkiCurves.standard,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  ),
);

class EditScreen extends ConsumerStatefulWidget {
  const EditScreen({required this.target, super.key});

  final EditorTarget target;

  @override
  ConsumerState<EditScreen> createState() => _EditScreenState();
}

/// One thing lined up on a page — a filter is several ops but one edit; a
/// slider is the [tool] it moved and the sliders as they were.
final class _Edit {
  const _Edit.ops(this.label, this.ops, {this.pick})
    : tool = null,
      before = null;

  const _Edit.adjust(this.label, AdjustTool this.tool, AdjustOp this.before)
    : ops = const [],
      pick = null;

  final String label;
  final List<ImageOp> ops;

  /// The [DocumentFilter], [Backdrop] or [_TouchUp] this put on. A picture
  /// has one of each at most: the next one picked takes the last one's
  /// place.
  final Object? pick;
  final AdjustTool? tool;
  final AdjustOp? before;
}

/// What the brush did over the cut-out: it goes into the backdrop's op.
final class _TouchUp {
  const _TouchUp(this.strokes);

  final List<BrushStroke> strokes;
}

/// What was lined up on a page at some moment.
typedef _Step = ({List<_Edit> edits, AdjustOp sliders});

/// A page in the editor, with what the screen keeps about it.
final class _Page {
  _Page(this.page, {this.shot});

  final EditorPage page;

  /// The picture as it came from the camera or the gallery, with what the
  /// camera knew about it: the outline it was tracing, or the frame over
  /// the picture. `null` for a page the vault had already.
  final ScanShot? shot;
  Uint8List? preview;
  double aspect = 3 / 4;
  final List<_Edit> edits = [];
  bool opening = false;
  bool rendering = false;
  bool renderAgain = false;

  /// The render that is wanted next only has to keep up with a finger.
  bool quick = false;

  /// [preview] is such a quick one: the next takes its place without a
  /// fade.
  bool wasQuick = false;

  /// Counts the pictures that fade into each other.
  int look = 0;

  /// Its pending ops changed while it was out of view.
  bool stale = false;

  /// The page in every look, for the tiles.
  final LookPictures looks = LookPictures();

  /// The picture without its look, sliders and backdrop, and the frame it
  /// was made in.
  EditView? before;
  List<ImageOp>? beforeIn;

  /// The look the other pages have: a page added to them gets it, too, as
  /// soon as it has its frame.
  _Edit? inherits;

  /// A new page got its frame — or none could be found. Until then it is
  /// not what will be saved.
  bool framed = false;

  /// Corners found on a new page, being traced before the straighten
  /// lands.
  Quad? tracing;

  /// A new document page whose edges could not be found: the editor says
  /// so rather than leaving the user to guess whether it straightened.
  bool noEdges = false;

  bool get ready =>
      page.session != null && !page.session!.isClosed && preview != null;

  /// It has its frame: a place on it stays that place.
  bool get settled => framed || !page.isNew;

  /// The look, the backdrop or the brushwork that is on.
  T? on<T extends Object>() =>
      edits.map((edit) => edit.pick).whereType<T>().lastOrNull;

  /// Whether there is a "before" that differs.
  bool get isTouched =>
      ready && page.session!.ops.any((op) => !op.reframes || op is FilterOp);

  /// Decrypted pixels, all of them: gone with the lock.
  void forget() {
    preview = null;
    stale = true;
    tracing = null;
    before = null;
    beforeIn = null;
    looks.drop();
  }

  /// What the tile showed, until the full picture is there.
  void showAtOnce(EditView small) {
    look++;
    preview = small.bytes;
    aspect = small.aspectRatio;
    wasQuick = true;
  }

  /// What Undo goes back to, one user action at a time.
  final List<_Step> _past = [];

  bool get canUndo => _past.isNotEmpty;

  void _remember() =>
      _past.add((edits: [...edits], sliders: page.session!.adjustments));

  /// Lines [edit] up, in the place of the pick it replaces. [more]: the
  /// finger that chose the last one is still choosing, and one Undo is
  /// enough for all of it.
  void put(_Edit edit, {bool more = false}) {
    if (!more) {
      _remember();
    }
    _set(_with(edit));
  }

  /// The page as photographed again; what else was done to it stays.
  void takeLookOff() {
    final without = _withoutLook();
    if (without.length != edits.length) {
      _remember();
      _set(without);
    }
  }

  /// What the page's ops would be with [look] on, or with none.
  List<ImageOp> opsWith(DocumentFilter? look) => _ops(
    look == null
        ? _withoutLook()
        : _with(_Edit.ops(look.name, look.ops, pick: look)),
  );

  /// Where the eraser's strokes are; -1 when there are none, or when a crop
  /// or a turn was made since: they are places on the picture before that.
  int get _wipedAt {
    final at = edits.lastIndexWhere(
      (edit) => edit.ops.any((op) => op is EraseOp || op.reframes),
    );
    return at >= 0 && edits[at].ops.first is EraseOp ? at : -1;
  }

  /// What the eraser did to the picture in the frame it has now.
  List<BrushStroke> get wiped => switch (_wipedAt) {
    -1 => const [],
    final at => (edits[at].ops.first as EraseOp).strokes,
  };

  List<_Edit> _wiping(List<BrushStroke> strokes, String label) {
    final at = _wipedAt;
    final edit = _Edit.ops(label, [EraseOp(strokes)]);
    return [
      for (final (i, other) in edits.indexed)
        if (i != at) other else if (strokes.isNotEmpty) edit,
      if (at < 0 && strokes.isNotEmpty) edit,
    ];
  }

  /// [strokes] are all the eraser does to the picture in this frame.
  void wipe(List<BrushStroke> strokes, String label) {
    _remember();
    _set(_wiping(strokes, label));
  }

  /// What the page's ops would be with them.
  List<ImageOp> opsWiped(List<BrushStroke> strokes) =>
      _ops(_wiping(strokes, ''));

  /// The edits with [edit] in the place of the pick it replaces.
  List<_Edit> _with(_Edit edit) {
    if (edit.pick is DocumentFilter) {
      return [..._withoutLook(), edit];
    }
    final last = edit.pick == null
        ? -1
        : edits.lastIndexWhere(
            (e) => e.pick.runtimeType == edit.pick.runtimeType,
          );
    // Another colour is painted where the last one was, whatever was done
    // since: behind the same cut-out, under the same brushwork.
    return last < 0 ? [...edits, edit] : ([...edits]..[last] = edit);
  }

  List<_Edit> _withoutLook() {
    final last = edits.lastIndexWhere((e) => e.pick is DocumentFilter);
    return [
      for (final (i, edit) in edits.indexed)
        if (i != last || _framedOver(i)) edit,
    ];
  }

  void _set(List<_Edit> next) {
    edits
      ..clear()
      ..addAll(next);
    _tell();
  }

  /// The frame of a fresh picture ([edit]; `null`: it has none, or none
  /// was found where one was [sought]), and after it the look it
  /// [inherits].
  void frameWith(_Edit? edit, {required bool sought}) {
    framed = true;
    tracing = null;
    noEdges = sought && edit == null;
    if (edit != null) {
      put(edit);
    }
    if (inherits case final look?) {
      inherits = null;
      put(look);
    }
  }

  static bool _ofBackdrop(_Edit edit) =>
      edit.pick is Backdrop || edit.pick is _TouchUp;

  /// The photo's own background again.
  void takeBackdropOff() {
    _remember();
    edits.removeWhere(_ofBackdrop);
    _tell();
  }

  /// Nobody was found to put a backdrop behind: there never was one.
  void noBackdrop() {
    edits.removeWhere(_ofBackdrop);
    for (final step in _past) {
      step.edits.removeWhere(_ofBackdrop);
    }
    while (_past.isNotEmpty &&
        listEquals(_past.last.edits, edits) &&
        _past.last.sliders == page.session!.adjustments) {
      _past.removeLast();
    }
    _tell();
  }

  /// [tool] moved, from [before] to where the session has the sliders now.
  /// Moved again right after, it is still the one edit; back where it
  /// began, it is none.
  void slid(AdjustTool tool, AdjustOp before, String label) {
    final last = edits.lastOrNull;
    final again = last != null && last.tool == tool;
    if (again) {
      edits.removeLast();
    } else {
      _past.add((edits: [...edits], sliders: before));
    }
    final began = again ? last.before! : before;
    if (page.session!.adjustments == began) {
      _past.removeLast();
    } else {
      edits.add(_Edit.adjust(label, tool, began));
    }
  }

  /// Takes the last action back.
  void undo() {
    final was = _past.removeLast();
    edits
      ..clear()
      ..addAll(was.edits);
    page.session!.setAdjustments(was.sliders);
    _tell();
  }

  void _tell() => page.session!.setOps(_ops(edits));

  static List<ImageOp> _ops(List<_Edit> edits) {
    final strokes = edits
        .map((edit) => edit.pick)
        .whereType<_TouchUp>()
        .lastOrNull;
    return [
      for (final edit in edits)
        for (final op in edit.ops)
          if (op is BackgroundOp)
            BackgroundOp(
              op.spec.copyWith(strokes: strokes?.strokes ?? const []),
            )
          else
            op,
    ];
  }

  /// Sharpen also cuts a thumb impression square. A frame set after that
  /// was set in the square, the eraser's strokes were painted in it, and
  /// both would be wrong without it.
  bool _framedOver(int i) =>
      edits[i].pick == DocumentFilter.sharpen &&
      edits
          .skip(i + 1)
          .expand((edit) => edit.ops)
          .any((op) => op is CropOp || op is PerspectiveOp || op is EraseOp);
}

/// The sliders, each one field of the session's [AdjustOp]. All but
/// [sharpness] run both ways from the middle.
enum AdjustTool {
  brightness(Icons.brightness_6_outlined),
  contrast(Icons.contrast),
  exposure(Icons.exposure),
  highlights(Icons.flare),
  shadows(Icons.dark_mode_outlined),
  color(Icons.palette_outlined),
  warmth(Icons.thermostat),
  sharpness(Icons.deblur);

  const AdjustTool(this.icon);

  final IconData icon;

  bool get signed => this != sharpness;

  double read(AdjustOp a) => switch (this) {
    brightness => a.brightness,
    contrast => a.contrast,
    exposure => a.exposure,
    highlights => a.highlights,
    shadows => a.shadows,
    color => a.saturation,
    warmth => a.warmth,
    sharpness => a.sharpness,
  };

  AdjustOp write(AdjustOp a, double v) => switch (this) {
    brightness => a.copyWith(brightness: v),
    contrast => a.copyWith(contrast: v),
    exposure => a.copyWith(exposure: v),
    highlights => a.copyWith(highlights: v),
    shadows => a.copyWith(shadows: v),
    color => a.copyWith(saturation: v),
    warmth => a.copyWith(warmth: v),
    sharpness => a.copyWith(sharpness: v),
  };
}

/// A slider position as people read it: `+20`, `−35`, `0`.
String _signed(int value) => value > 0
    ? '+$value'
    : value < 0
    ? '−${-value}'
    : '0';

enum _Panel { none, filter, backdrop, adjust }

/// The canvas behind the image: dark whatever the app theme, the way
/// photo editors are, so the picture and not the chrome owns the eye.
const _canvas = DokkiColors.bar;

class _EditScreenState extends ConsumerState<EditScreen> {
  final List<_Page> _pages = [];
  late final PageController _pager;

  /// Taken from the graph that is open; swapped for the fresh one's when
  /// the vault opens again under this screen (2026-12-22).
  late SaveEditorUseCase _saveEditor;
  int _index = 0;

  /// A new entry's images are being sealed: [_prepared] of [_toPrepare].
  bool _preparing = false;
  int _prepared = 0;
  int _toPrepare = 0;

  /// A page is being added (sealed, opened) after the scanner returned.
  bool _adding = false;

  bool _saving = false;
  String? _savingWhat;

  /// Saved or discarded: nothing left to clean up on the way out.
  bool _closed = false;

  _Panel _panel = _Panel.none;
  AdjustTool _tool = AdjustTool.brightness;

  /// The slider's position while the finger is on it, −100…100, and the
  /// page it changes, with its sliders as they were when it came down.
  double? _dragging;
  ({_Page page, AdjustOp before})? _slid;

  /// A finger is choosing a colour on the pad.
  bool _mixing = false;

  /// A finger is on Before.
  bool _showsBefore = false;

  /// A look is on its way to the other pages.
  bool _spreading = false;

  /// The person is being cut out before a colour is picked.
  CancellationToken? _warming;

  /// The sessions are being opened again after a lock.
  Future<void> _resuming = Future.value();

  /// Fresh pages are getting their frames, one after the other.
  Future<void> _framing = Future.value();

  /// Which paper the new item says it is, for the question what to call
  /// it: read while the user looks at the first page.
  final _paper = ValueNotifier<PaperKind?>(null);
  CancellationToken? _reading;

  /// A new Photo cropped to a signature box or a thumb impression is
  /// saved as one (2026-12-22: the three are added as Photo, and the size
  /// picked says which).
  EntryType? _kind;

  EntryType get _type => switch (widget.target) {
    EditExisting(:final entry) => entry.type,
    EditNew(:final type) => _kind ?? type,
  };

  bool get _isNew => widget.target is EditNew;

  _Page? get _current =>
      _pages.isEmpty ? null : _pages[_index.clamp(0, _pages.length - 1)];

  bool get _dirty => _isNew || _pages.any((p) => p.page.isDirty);

  bool get _blocked => _preparing || _adding || _saving;

  bool get _ready => !_blocked && (_current?.ready ?? false);

  bool get _canSave => !_blocked && !_spreading && _pages.isNotEmpty && _dirty;

  @override
  void initState() {
    super.initState();
    _saveEditor = ref.read(appGraphProvider).saveEditor;
    switch (widget.target) {
      case EditExisting(:final entry, :final startIndex):
        for (final asset in entry.liveAssets) {
          _pages.add(_Page(EditorPage.existing(asset)));
        }
        _index = startIndex.clamp(0, math.max(0, _pages.length - 1));
      case EditNew(:final outcome):
        _preparing = true;
        _toPrepare = outcome.shots.length;
    }
    _pager = PageController(initialPage: _index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        // The message about the item before would lie over Save.
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        unawaited(_boot());
      }
    });
    // Kept under the lock (LockGate): the previews are decrypted pixels
    // and go with the keys; the unsaved edits stay, and carry over to the
    // fresh graph once the vault opens again.
    ref.listenManual<bool>(vaultOpenProvider, (_, open) {
      if (open) {
        _resuming = _resumeAfterLock();
      } else {
        _dropPreviews();
      }
    });
  }

  /// A failure worth saying — not one caused by the vault locking under
  /// a running render (the lock says that itself).
  void _failed(VaultFailure error) {
    if (mounted && ref.read(vaultOpenProvider)) {
      showFailureSnack(context, error);
    }
  }

  void _dropPreviews() {
    _letGo();
    for (final page in _pages) {
      page.forget();
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _resumeAfterLock() async {
    final graph = ref.read(appGraphProvider);
    _saveEditor = graph.saveEditor;
    for (final page in _pages) {
      final previous = page.page.session;
      if (previous == null || previous.isClosed) {
        continue;
      }
      final resumed = await graph.startEdit.resume(previous);
      if (!mounted || _closed) {
        await resumed.okOrNull?.discard();
        return;
      }
      switch (resumed) {
        case Ok(:final value):
          page.page.session = value;
        case Err(:final error):
          showFailureSnack(context, error);
      }
    }
    await _show(_index);
    // What the lock came in between of.
    await (_framing = _frame());
  }

  @override
  void dispose() {
    _reading?.cancel();
    _paper.dispose();
    _pager.dispose();
    for (final page in _pages) {
      page.looks.dispose();
    }
    // Left without Save or Discard (the route was killed): the scratch
    // copies and every unsaved capture go.
    if (!_closed) {
      _closed = true;
      unawaited(_saveEditor.discard([for (final p in _pages) p.page]));
    }
    super.dispose();
  }

  Future<void> _boot() async {
    if (widget.target case EditNew(:final outcome)) {
      await _prepare(outcome);
      return;
    }
    await _show(_index);
  }

  /// A picture in the vault's storage; the camera seals those itself that
  /// it takes one after the other.
  Future<Result<ImportedBlob, VaultFailure>> _seal(ScanShot shot) async =>
      shot.sealed == null
      ? await ref.read(appGraphProvider).sealCapture(shot.source)
      : Ok(shot.sealed!);

  /// A new entry: seal every image, then show the first. Pages and cards
  /// are straightened — the first with its outline traced on screen, the
  /// rest quietly behind it.
  Future<void> _prepare(ScanOutcome outcome) async {
    final first = firstRoleFor(_type);
    for (final (i, shot) in outcome.shots.indexed) {
      // A card's second picture is its back.
      final role = first == AssetRole.idFront && i > 0
          ? AssetRole.idBack
          : first;
      final sealed = await _seal(shot);
      if (!mounted) {
        if (sealed.okOrNull case final imported?) {
          unawaited(
            _saveEditor.discard([EditorPage.capture(imported, role: role)]),
          );
        }
        return;
      }
      switch (sealed) {
        case Ok(:final value):
          _pages.add(_Page(EditorPage.capture(value, role: role), shot: shot));
        case Err(:final error):
          _failed(error);
      }
      setState(() => _prepared++);
    }
    await outcome.discard?.call();
    if (!mounted) {
      return;
    }
    if (_pages.isEmpty) {
      _closed = true;
      Navigator.of(context).pop();
      return;
    }
    setState(() => _preparing = false);
    await (_framing = _frame());
  }

  /// Gives fresh pictures their frame: the edges of the page or card, or
  /// what was in the camera's frame. On the first the outline is drawn.
  Future<void> _frame() async {
    final sheets = _type == EntryType.document || _type == EntryType.id;
    final fresh = [
      for (final page in _pages)
        if (page.page.isNew && !page.framed) page,
    ];
    for (final page in fresh) {
      final session = _pages.contains(page) ? await _open(page) : null;
      if (session == null || session.isClosed || !mounted) {
        continue;
      }
      if (page.shot?.whole ?? false) {
        // Drawn from a PDF: straight, clean, and nothing around it.
        await _framed(page, null, looks: false);
      } else if (sheets) {
        await _autoStraighten(page, animate: identical(page, fresh.first));
      } else {
        await _framed(page, _cutToFrame(page));
      }
    }
  }

  /// A fresh picture got its frame ([edit]; `null`: none, although one was
  /// [sought] or because there is none to it). Then the [looks] come up to
  /// choose from, each on this very picture: a good scan is one tap away.
  /// A portrait needs its crop and its backdrop more.
  Future<void> _framed(
    _Page page,
    _Edit? edit, {
    bool sought = false,
    bool looks = true,
  }) async {
    setState(() => page.frameWith(edit, sought: sought));
    // Out of view it is drawn when its turn comes.
    if (!identical(page, _current)) {
      page.stale = true;
      return;
    }
    await _render(page);
    unawaited(_readPaper());
    if (mounted &&
        looks &&
        page.ready &&
        !page.noEdges &&
        !_blocked &&
        identical(page, _current) &&
        _type != EntryType.photo &&
        _panel == _Panel.none) {
      setState(() => _panel = _Panel.filter);
      _fillStrip();
    }
  }

  /// Reads the first page as it was shot, once, and the second where the
  /// first says nothing: one side of a card may be all Hindi. That it
  /// cannot be read is nobody's problem.
  Future<void> _readPaper() async {
    final read = ref.read(appGraphProvider).readPaper;
    if (!mounted ||
        !_isNew ||
        _reading != null ||
        !read.canRead ||
        (_type != EntryType.document && _type != EntryType.id)) {
      return;
    }
    final cancel = _reading = CancellationToken();
    for (final page in _pages.take(2).toList()) {
      final text = await read.capture(page.page.capture!, cancel: cancel);
      if (!mounted) {
        return;
      }
      if (text.okOrNull?.kind case final kind?) {
        _paper.value = kind;
        return;
      }
    }
  }

  /// A shot taken inside the camera's frame is cut to it — an edit like
  /// any other, so Undo brings the whole picture back. The still and the
  /// live picture show the same (ScannerChannel.kt); should a phone's not,
  /// the cut still has the frame's shape and its place in the middle.
  _Edit? _cutToFrame(_Page page) {
    final frame = page.shot?.frame;
    return frame == null
        ? null
        : _Edit.ops(context.l10n.editChipCropped, [
            CropOp(frame.within(page.page.session!.aspectRatio)),
          ]);
  }

  /// The page at [i] is in view: open it if it never was, and catch its
  /// preview up with edits made while it was away.
  Future<void> _show(int i) async {
    if (i < 0 || i >= _pages.length) {
      return;
    }
    final page = _pages[i];
    final session = await _open(page);
    if (session != null && (page.preview == null || page.stale)) {
      await _render(page);
    }
    _fillStrip();
  }

  /// The tiles of the page in view, while they are up.
  void _fillStrip() {
    final page = _current;
    for (final (i, other) in _pages.indexed) {
      if ((i - _index).abs() > 2) {
        other.looks.drop();
      } else if (!identical(other, page)) {
        other.looks.rest();
      }
    }
    if (_panel == _Panel.filter && page != null && page.ready) {
      unawaited(page.looks.make(page.page.session!, _looks, page.opsWith));
    }
  }

  List<DocumentFilter> get _looks => DocumentFilter.forType(_type);

  /// Has the picture as it was ready, so that it is there the moment a
  /// finger asks for it.
  Future<void> _readyBefore(_Page page) async {
    final session = page.page.session;
    if (session == null || session.isClosed || !page.isTouched) {
      return;
    }
    final frame = session.ops.where((op) => op.reframes).toList();
    if (listEquals(frame, page.beforeIn)) {
      return;
    }
    page
      ..before = null
      ..beforeIn = frame;
    final view = (await session.before()).okOrNull;
    if (!mounted || !identical(frame, page.beforeIn)) {
      return;
    }
    setState(() {
      page
        ..before = view
        ..beforeIn = view == null ? null : frame;
    });
    if (view != null) {
      await precacheImage(MemoryImage(view.bytes), context, onError: (_, _) {});
    }
  }

  Future<EditSession?> _open(_Page page) async {
    final existing = page.page.session;
    if (existing != null) {
      return existing;
    }
    if (page.opening) {
      return null;
    }
    page.opening = true;
    final start = ref.read(appGraphProvider).startEdit;
    final asset = page.page.asset;
    final opened = asset != null
        ? await start.execute(asset.id)
        : await start.executeOnCapture(page.page.capture!);
    page.opening = false;
    if (!mounted || _closed) {
      await opened.okOrNull?.discard();
      return null;
    }
    switch (opened) {
      case Ok(:final value):
        page.page.session = value;
        page.aspect = value.aspectRatio;
        return value;
      case Err(:final error):
        _failed(error);
        return null;
    }
  }

  /// Re-renders [page]'s preview; renders asked for while one runs fold
  /// into one more pass with the latest ops. A [quick] one is smaller, to
  /// keep up with a finger; the whole one follows when it lifts.
  Future<void> _render(_Page page, {bool quick = false}) async {
    final session = page.page.session;
    if (session == null || session.isClosed) {
      return;
    }
    page.quick = quick;
    if (page.rendering) {
      page.renderAgain = true;
      return;
    }
    page.rendering = true;
    if (mounted) {
      setState(() {});
    }
    do {
      page.renderAgain = false;
      final small = page.quick;
      final rendered = small
          ? await session.glance()
          : (await session.preview()).map(
              (bytes) =>
                  EditView(bytes: bytes, aspectRatio: session.aspectRatio),
            );
      if (!mounted) {
        return;
      }
      switch (rendered) {
        case Ok(:final value):
          if (!small && !page.wasQuick) {
            page.look++;
          }
          page
            ..wasQuick = small
            ..preview = value.bytes
            ..aspect = value.aspectRatio
            ..stale = false;
          // Under a finger every picture shows, not only the last.
          if (small && page.renderAgain) {
            setState(() {});
          }
        case Err(:final error):
          if (error is NobodyInPicture && page.on<Backdrop>() != null) {
            page
              ..noBackdrop()
              ..renderAgain = true;
          }
          _failed(error);
      }
    } while (page.renderAgain && !session.isClosed);
    page.rendering = false;
    if (mounted) {
      setState(() {});
      if (!page.quick) {
        unawaited(_readyBefore(page));
        _fillStrip();
      }
    }
  }

  /// A new page or card: find its corners and straighten it. In view, the
  /// outline is traced on the photo first and the straightened page
  /// follows; out of view it just happens. A card without edges to be
  /// found (white on white) was still inside the camera's frame.
  Future<void> _autoStraighten(_Page page, {required bool animate}) async {
    final session = page.page.session!;
    if (page.preview == null && identical(page, _current)) {
      await _render(page);
    }
    if (!mounted || session.isClosed) {
      return;
    }
    // The still's own corners (full detail), looked for with the outline
    // the camera was tracing in mind; failing those, that outline.
    final held = _quadFrom(page.shot?.outline);
    final found = session.canDetect
        ? (await session.detect(held: held)).okOrNull
        : null;
    // Taken out again meanwhile, or locked: then after the unlock.
    if (!mounted || session.isClosed || !ref.read(vaultOpenProvider)) {
      return;
    }
    final detected = (found ?? held)?.inset(_margin);
    if (detected != null && animate && identical(page, _current)) {
      setState(() => page.tracing = detected);
      return;
    }
    await _framed(
      page,
      detected == null ? _cutToFrame(page) : _flattened(session, detected),
      sought: true,
    );
  }

  /// The edit that lays the sheet at [quad] flat, in its true shape.
  _Edit _flattened(EditSession session, Quad quad) =>
      _Edit.ops(context.l10n.editChipStraightened, [_flatten(session, quad)]);

  /// At a slant a sheet looks shorter than it is. How much, the picture
  /// tells — as long as it is the whole one the camera took: a crop has
  /// lost the middle the lens looked through.
  PerspectiveOp _flatten(EditSession session, Quad quad) {
    final frame = session.aspectRatio;
    final long = math.max(frame, 1 / frame);
    final whole =
        ((long - 4 / 3).abs() < 0.02 || (long - 16 / 9).abs() < 0.03) &&
        !session.ops.any((op) => op is CropOp || op is PerspectiveOp);
    return PerspectiveOp(
      quad,
      aspect: whole
          ? quad.sheetAspect(
              frame,
              likely: switch (_type) {
                EntryType.document => const [_a4],
                EntryType.id => const [_card, _passport],
                _ => const [],
              },
            )
          : null,
    );
  }

  /// What an outline that was found is taken in by, 1 mm of an A4 page.
  /// Of 86 pages traced right, 88 % showed a sliver of the desk without
  /// it, 10 % with it.
  static const _margin = 0.005;

  /// Width ÷ height of what most pages and cards are cut to.
  static const _a4 = 210 / 297;
  static const _card = 85.6 / 54;
  static const _passport = 125 / 88;

  static Quad? _quadFrom(List<double>? p) {
    if (p == null || p.length != 8) {
      return null;
    }
    PointN at(int i) =>
        PointN(p[i * 2].clamp(0.0, 1.0), p[i * 2 + 1].clamp(0.0, 1.0));
    final quad = Quad(at(0), at(1), at(2), at(3));
    return quad.isProper(minArea: 0.08) ? quad : null;
  }

  void _finishTrace(_Page page) {
    final quad = page.tracing;
    final session = page.page.session;
    if (quad != null && session != null && !session.isClosed) {
      unawaited(_framed(page, _flattened(session, quad)));
    }
  }

  /// Puts [edit] on the page in view. An open tool stays open, so that the
  /// next look is one tap away.
  Future<void> _apply(_Edit edit) async {
    final page = _current;
    if (page == null || page.page.session == null) {
      return;
    }
    setState(() => page.put(edit));
    await _render(page);
  }

  Future<void> _undo() async {
    final page = _current;
    if (page == null || !page.canUndo) {
      return;
    }
    setState(() {
      _letGo();
      page.undo();
    });
    await _render(page);
  }

  /// No finger is on a slider or the pad any more. A slider left halfway
  /// goes back to where it was.
  void _letGo() {
    if (_slid case (:final page, :final before)?) {
      final session = page.page.session;
      if (session != null && !session.isClosed) {
        session.setAdjustments(before);
        page.stale = true;
      }
    }
    _dragging = null;
    _slid = null;
    _mixing = false;
    _showsBefore = false;
  }

  /// The shapes a picture is cropped to: its kind's main size first;
  /// for a photo, a signature or a thumb impression, the other two kinds'
  /// main sizes next to it (the quick choice of what this picture is
  /// for — picking one for a new item makes it that kind); then the rest
  /// of its own sizes.
  List<CropShape> _shapes() {
    final l = context.l10n;
    final type = _type;
    CropShape shape(PrintSize size, EntryType kind, {bool named = false}) =>
        CropShape(
          named
              ? '${l.entryTypeName(kind.name)} ${size.dimensions}'
              : describePrintSize(l, size),
          size.aspectRatio,
          hint: size.dimensions,
          kind: kind,
        );
    final own = printSizesFor(type);
    final others = switch (type) {
      EntryType.photo || EntryType.signature || EntryType.thumbprint => [
        for (final kind in const [
          EntryType.photo,
          EntryType.signature,
          EntryType.thumbprint,
        ])
          if (kind != type) (kind, printSizesFor(kind).first),
      ],
      _ => const <(EntryType, PrintSize)>[],
    };
    final shapes = [
      if (own.isNotEmpty) shape(own.first, type),
      for (final (kind, size) in others) shape(size, kind, named: true),
      for (final size in own.skip(1)) shape(size, type),
    ];
    return [
      ...shapes,
      if (!shapes.any((s) => s.aspectRatio == 1)) CropShape(l.cropSquare, 1),
      CropShape(l.cropA4Page, 210 / 297),
    ];
  }

  /// One tool for the picture's frame (2026-12-22): crop, rotate and
  /// straighten together. A page's or a card's frame is its corners, so
  /// those open on them; a photo opens on the crop, with the sizes it is
  /// asked for, Rotate and Straighten beside it.
  Future<void> _crop() async {
    final page = _current;
    final session = page?.page.session;
    final preview = page?.preview;
    if (page == null || session == null || preview == null) {
      return;
    }
    setState(() => _panel = _Panel.none);
    if (_type == EntryType.document || _type == EntryType.id) {
      await _straighten();
      return;
    }
    final result = await showCropEditor(
      context,
      bytes: preview,
      aspectRatio: session.aspectRatio,
      shapes: _shapes(),
      offerStraighten: true,
    );
    if (result == null || !mounted) {
      return;
    }
    if (result.straighten) {
      await _straighten(turns: result.turns);
      return;
    }
    if (result.isNoop) {
      return;
    }
    final kind = result.shape?.kind;
    if (_isNew && kind != null && kind != _type) {
      setState(() => _kind = kind);
    }
    final cropped = result.rect != const RectN(0, 0, 1, 1);
    await _apply(
      _Edit.ops(
        cropped ? context.l10n.editChipCropped : context.l10n.editChipRotated,
        [
          if (result.turns > 0) RotateOp(result.turns),
          if (cropped) CropOp(result.rect),
        ],
      ),
    );
  }

  _Edit _putOn(DocumentFilter look) =>
      _Edit.ops(lookName(context.l10n, look), look.ops, pick: look);

  /// A look goes on the moment its tile is tapped, in the place of the one
  /// before; `null` is the page as photographed. What the tile showed shows
  /// at once, the full picture follows.
  Future<void> _chooseLook(DocumentFilter? look) async {
    final page = _current;
    if (page == null || !page.ready || page.on<DocumentFilter>() == look) {
      return;
    }
    final small = page.looks[look];
    setState(() {
      if (look == null) {
        page.takeLookOff();
      } else {
        page.put(_putOn(look));
      }
      if (small != null) {
        page.showAtOnce(small);
      }
    });
    await _render(page);
  }

  void _showBefore(bool shows) {
    if (_showsBefore != shows) {
      setState(() => _showsBefore = shows);
    }
  }

  /// Whether every page has the look of the one in view.
  bool get _sameEverywhere {
    final look = _current?.on<DocumentFilter>();
    return _pages.every((page) => page.on<DocumentFilter>() == look);
  }

  /// The look of the page in view for all the others.
  Future<void> _lookEverywhere() async {
    final current = _current;
    final look = current?.on<DocumentFilter>();
    setState(() => _spreading = true);
    for (final page in _pages.toList()) {
      if (identical(page, current) || page.on<DocumentFilter>() == look) {
        continue;
      }
      final session = await _open(page);
      if (!mounted) {
        return;
      }
      if (session == null || session.isClosed) {
        continue;
      }
      if (!page.framed && page.page.isNew) {
        // It is still getting its frame, which the look goes on.
        page.inherits = look == null ? null : _putOn(look);
      } else if (look == null) {
        page.takeLookOff();
      } else {
        page.put(_putOn(look));
      }
      page.stale = true;
    }
    setState(() => _spreading = false);
  }

  /// Cuts the person out and paints [backdrop] behind them. While a finger
  /// is still [moving] over the colours, the picture follows it.
  Future<void> _paintBackdrop(Backdrop backdrop, {bool moving = false}) async {
    final page = _current;
    if (page == null || page.page.session == null) {
      return;
    }
    final more = _mixing;
    _mixing = moving;
    if (!more && page.on<Backdrop>() == backdrop) {
      return;
    }
    setState(
      () => page.put(
        _Edit.ops(context.l10n.editChipBackdrop(backdrop.label(context.l10n)), [
          _cutOut(backdrop),
        ], pick: backdrop),
        more: more,
      ),
    );
    await _render(page, quick: moving);
  }

  static BackgroundOp _cutOut(
    Backdrop backdrop, {
    List<BrushStroke> strokes = const [],
  }) => BackgroundOp(
    BackgroundSpec(
      color: backdrop.color,
      method: BackgroundMethod.segment,
      strokes: strokes,
    ),
  );

  Future<void> _removeBackdrop() async {
    final page = _current;
    if (page == null || page.on<Backdrop>() == null) {
      return;
    }
    setState(page.takeBackdropOff);
    await _render(page);
  }

  /// The brush over the cut-out. It works on the picture as it was when the
  /// backdrop went on; a crop made since stays out of its way.
  Future<void> _touchUp() async {
    final page = _current;
    final backdrop = page?.on<Backdrop>();
    if (page == null || backdrop == null) {
      return;
    }
    final before = page.on<_TouchUp>()?.strokes ?? const <BrushStroke>[];
    final after = await showMatteBrush(
      context,
      color: Color(backdrop.color),
      aspectRatio: page.aspect,
      strokes: before,
      view: (strokes) => _viewFor(
        page,
        (session) => session.viewBackdrop(
          strokes == null ? null : _cutOut(backdrop, strokes: strokes),
        ),
      ),
    );
    if (after == null || !mounted || listEquals(after, before)) {
      return;
    }
    await _apply(
      _Edit.ops(
        context.l10n.editChipTouchedUp,
        const [],
        pick: _TouchUp(after),
      ),
    );
  }

  /// The eraser on a paper. Another visit goes on with the strokes of the
  /// last one, unless the picture got another frame since.
  Future<void> _erase() async {
    final page = _current;
    if (page == null || page.page.session == null) {
      return;
    }
    setState(_letGo);
    final before = page.wiped;
    final after = await showEraser(
      context,
      aspectRatio: page.aspect,
      strokes: before,
      view: (strokes) => _viewFor(
        page,
        (session) => session.viewWith(page.opsWiped(strokes ?? const [])),
      ),
    );
    if (after == null || !mounted || listEquals(after, before)) {
      return;
    }
    setState(() => page.wipe(after, context.l10n.brushErase));
    await _render(page);
  }

  /// A picture of [page] for a screen that stays open over a lock: after it
  /// the page has a fresh session, once that is there.
  Future<Result<EditView, VaultFailure>> _viewFor(
    _Page page,
    Future<Result<EditView, VaultFailure>> Function(EditSession session) view,
  ) async {
    await Future<void>.value();
    await _resuming;
    final session = page.page.session;
    return session == null || session.isClosed
        ? const Err(OperationCancelled())
        : await view(session);
  }

  /// Cutting somebody out takes a phone a second or more: it starts when
  /// the colours come up, and is mostly done when one is tapped.
  void _warmUp() {
    final page = _current;
    final session = page?.page.session;
    _warming?.cancel();
    _warming = null;
    if (_panel == _Panel.backdrop &&
        session != null &&
        !session.isClosed &&
        page!.on<Backdrop>() == null) {
      final warming = _warming = CancellationToken();
      unawaited(
        session.viewBackdrop(_cutOut(Backdrop.usual.first), cancel: warming),
      );
    }
  }

  void _toggle(_Panel panel) {
    setState(() {
      _panel = _panel == panel ? _Panel.none : panel;
      _letGo();
    });
    _warmUp();
    unawaited(_show(_index));
  }

  /// Another slider in the Adjust panel; the panel stays open.
  void _pickTool(AdjustTool tool) {
    setState(() {
      _tool = tool;
      _letGo();
    });
    unawaited(_show(_index));
  }

  /// The slider under the finger: the picture follows it.
  void _slide(double position) {
    final page = _current;
    final session = page?.page.session;
    if (page == null || session == null || session.isClosed) {
      return;
    }
    final now = session.adjustments;
    _slid ??= (page: page, before: now);
    setState(() => _dragging = position);
    final next = _tool.write(now, _share(position));
    if (next != now) {
      session.setAdjustments(next);
      unawaited(_render(page, quick: true));
    }
  }

  static double _share(double position) =>
      (position.round() / 100).clamp(-1.0, 1.0);

  /// The slider let go at [position].
  Future<void> _commitAdjust(double position) async {
    final page = _current;
    final session = page?.page.session;
    if (page == null || session == null || session.isClosed) {
      return;
    }
    final tool = _tool;
    final before = _slid?.before ?? session.adjustments;
    final next = tool.write(session.adjustments, _share(position));
    session.setAdjustments(next);
    setState(() {
      _slid = null;
      _letGo();
      if (next != before) {
        page.slid(
          tool,
          before,
          '${context.l10n.adjustTool(tool.name)} '
          '${_signed(position.round())}',
        );
      }
    });
    // Also when it is back where it was: what shows is a quick one.
    if (next != before || page.quick || page.wasQuick) {
      await _render(page);
    }
  }

  /// Detect on the page as it stands, let the user adjust the corners
  /// (and turn it), add the warp — the pixels stay put until Save. With
  /// no detector the corners start at the picture's own.
  Future<void> _straighten({int turns = 0}) async {
    final page = _current;
    final session = page?.page.session;
    final preview = page?.preview;
    if (page == null || session == null || preview == null) {
      return;
    }
    setState(() => _panel = _Panel.none);
    Quad? initial;
    if (session.canDetect) {
      switch (await session.detect()) {
        case Ok(:final value):
          initial = value?.inset(_margin);
        case Err(:final error):
          if (!mounted) {
            return;
          }
          _failed(error);
          return;
      }
    }
    if (!mounted) {
      return;
    }
    final result = await showCornerEditor(
      context,
      bytes: preview,
      aspectRatio: session.aspectRatio,
      detected: initial,
      redetect: () async => session.canDetect
          ? (await session.detect()).okOrNull?.inset(_margin)
          : null,
      turns: turns,
    );
    if (result == null || !mounted) {
      return;
    }
    final ops = [
      if (result.turns > 0) RotateOp(result.turns),
      if (!result.isFullFrame) _flatten(session, result.quad),
    ];
    if (ops.isEmpty) {
      return;
    }
    await _apply(
      _Edit.ops(
        result.isFullFrame
            ? context.l10n.editChipRotated
            : context.l10n.editChipStraightened,
        ops,
      ),
    );
  }

  // ── Pages ──────────────────────────────────────────────────────────────

  /// Where a **+** goes beside the page in view. A document: after the
  /// first page, on both sides of a middle page and of the last. An ID:
  /// on the side its missing half belongs.
  ({bool before, bool after})? _addPlaces() {
    if (_blocked || _pages.isEmpty) {
      return null;
    }
    switch (_type) {
      case EntryType.document:
        return (before: _index > 0, after: true);
      case EntryType.id:
        if (_pages.length >= 2) {
          return null;
        }
        final front = _pages.single.page.role == AssetRole.idFront;
        return (before: !front, after: front);
      case EntryType.photo || EntryType.signature || EntryType.thumbprint:
        return null;
    }
  }

  Future<void> _addPage({required bool before}) async {
    final type = _type;
    final AssetRole role;
    if (type == EntryType.id) {
      role = before ? AssetRole.idFront : AssetRole.idBack;
    } else {
      role = AssetRole.page;
    }
    final outcome = await showScanner(
      Navigator.of(context),
      type: type,
      several: type == EntryType.document,
    );
    if (outcome == null || !mounted) {
      return;
    }
    // One look for the whole document, when that is what it has so far.
    final look = _sameEverywhere ? _current?.on<DocumentFilter>() : null;
    final inherits = look == null ? null : _putOn(look);
    setState(() => _adding = true);
    var at = switch (role) {
      AssetRole.idFront => 0,
      AssetRole.idBack => _pages.length,
      _ => before ? _index : _index + 1,
    };
    final added = <_Page>[];
    for (final shot in outcome.shots) {
      final sealed = await _seal(shot);
      if (!mounted) {
        return;
      }
      switch (sealed) {
        case Ok(:final value):
          final page = _Page(EditorPage.capture(value, role: role), shot: shot)
            ..inherits = inherits;
          _pages.insert(at++, page);
          added.add(page);
        case Err(:final error):
          _failed(error);
      }
    }
    await outcome.discard?.call();
    if (!mounted) {
      return;
    }
    setState(() => _adding = false);
    if (added.isEmpty) {
      return;
    }
    final target = _pages.indexOf(added.first);
    setState(() {
      _index = target;
      _panel = _Panel.none;
    });
    if (_pager.hasClients) {
      await _pager.animateToPage(
        target,
        duration: DokkiDuration.slow,
        curve: DokkiCurves.standard,
      );
    }
    // After the ones that are still at it.
    await (_framing = _framing.then((_) => _frame()));
  }

  /// Takes a page added in this editor back out (nothing of it was ever
  /// saved).
  Future<void> _removePage() async {
    final page = _current;
    if (page == null || !page.page.isNew || _pages.length < 2) {
      return;
    }
    final at = _pages.indexOf(page);
    setState(() {
      _pages.removeAt(at);
      _index = at.clamp(0, _pages.length - 1);
      _panel = _Panel.none;
    });
    page.looks.dispose();
    unawaited(_saveEditor.discard([page.page]));
    if (_pager.hasClients) {
      _pager.jumpToPage(_index);
    }
    await _show(_index);
  }

  String _label(int i) {
    final l = context.l10n;
    if (i < 0 || i >= _pages.length) {
      return EntryTypeStyle.of(_type).label(l);
    }
    return switch (_pages[i].page.role) {
      AssetRole.idFront => l.slotFront,
      AssetRole.idBack => l.slotBack,
      AssetRole.page => l.slotPageOf(i + 1, _pages.length),
      AssetRole.primary => EntryTypeStyle.of(_type).label(l),
    };
  }

  // ── Saving and leaving ─────────────────────────────────────────────────

  /// What a new entry is called: always asked, since it is also the
  /// file's name when shared or downloaded. `null`: back to the editor.
  Future<NamedItem?> _askName(EditNew target) async {
    final folders = ref.read(foldersProvider).valueOrNull ?? const <Folder>[];
    return askItemName(
      context,
      type: _type,
      slot: target.slot,
      folder: folders.where((f) => f.id == target.folderId).firstOrNull,
      fileName: target.outcome.shots.firstOrNull?.source.displayName,
      preview: _pages.firstOrNull?.preview,
      pages: _pages.length,
      paper: _paper,
    );
  }

  Future<void> _save() async {
    final l = context.l10n;
    setState(() => _panel = _Panel.none);
    NamedItem? named;
    if (widget.target case final EditNew target) {
      named = await _askName(target);
      if (named == null || !mounted) {
        return;
      }
      if (named.type != _type) {
        _kind = named.type;
      }
    }
    setState(() {
      _saving = true;
      _panel = _Panel.none;
      _savingWhat = l.editSaving;
    });
    // Pages at the back of a long scan may still be waiting to be
    // straightened; none is saved as it was photographed.
    await _framing;
    if (!mounted) {
      return;
    }
    _pages.where((page) => page.tracing != null).forEach(_finishTrace);
    final graph = ref.read(appGraphProvider);
    final pages = [for (final p in _pages) p.page];
    void progress(int done, int? total) {
      if (mounted && total != null && total > 1 && done < total) {
        setState(() => _savingWhat = l.editSavingOf(done + 1, total));
      }
    }

    final Result<EditorSaved, VaultFailure> saved;
    switch (widget.target) {
      case EditNew(:final folderId, :final slot):
        saved = await graph.saveEditor.createEntry(
          type: named!.type,
          pages: pages,
          title: named.title,
          tags: [
            ...named.tags,
            // Made for this place of the kit, so it is in it.
            if (slot != null)
              graph.kitPlaces.tagFor(
                slot,
                person: folderId,
                folder: folderId,
                own: ref.read(ownFoldersProvider),
              ),
          ],
          folderId: folderId,
          progress: progress,
        );
      case EditExisting(:final entry):
        saved = await graph.saveEditor.saveEntry(
          entry,
          pages,
          progress: progress,
        );
    }
    if (!mounted) {
      return;
    }
    switch (saved) {
      case Ok(:final value):
        _closed = true;
        if (_isNew) {
          graph.analytics.report(VaultEvent.entryCreated);
        }
        final message = value.failed.isEmpty
            ? (_isNew ? l.editorSavedNew : l.editorSaved)
            : l.editorSavedPartly(
                value.failed.length,
                describeFailure(l, value.failed.values.first).title,
              );
        Navigator.of(context).pop(EditorResult(value.entry.id, message));
      case Err(:final error):
        setState(() {
          _saving = false;
          _savingWhat = null;
        });
        _failed(error);
    }
  }

  Future<void> _close() async {
    if (_saving) {
      return;
    }
    if (_dirty && !_preparing) {
      final l = context.l10n;
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => QuestionDialog(
          title: _isNew ? l.editorDiscardNewTitle : l.editDiscardTitle,
          message: _isNew ? l.editorDiscardNewBody : l.editDiscardBody,
          answers: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.editKeepEditing),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.editDiscard),
            ),
          ],
        ),
      );
      if (!(discard ?? false) || !mounted) {
        return;
      }
    }
    _closed = true;
    unawaited(_saveEditor.discard([for (final p in _pages) p.page]));
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    final page = _current;
    final session = page?.page.session;
    final sliderValue =
        _dragging ??
        (session == null || session.isClosed
            ? 0.0
            : _tool.read(session.adjustments) * 100);
    final places = _addPlaces();
    final caption = _preparing
        ? l.editorPreparing(math.min(_prepared + 1, _toPrepare), _toPrepare)
        : _adding
        ? l.editorAddingPage
        : _savingWhat;
    final edits = page?.edits ?? const <_Edit>[];
    final hint = page?.tracing != null
        ? l.editorTracing
        // Nothing was straightened, and the user should know why and how.
        : (page?.noEdges ?? false) && edits.isEmpty
        ? l.editorNoEdges
        // A new entry has no "current version" to keep in history yet.
        : _isNew
        ? l.editorHintNew
        : edits.isEmpty
        ? l.editHintIdle
        : l.editHintPending(edits.length);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _close();
        }
      },
      // Light status-bar icons over the dark canvas, whatever the theme.
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: _canvas,
          body: Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      _TopBar(
                        title: _isNew
                            ? l.editorNewTitle(_type.name)
                            : l.editTitle,
                        label: _label(_index),
                        canUndo: _ready && (page?.canUndo ?? false),
                        onClose: _saving ? null : _close,
                        onUndo: _undo,
                      ),
                      Expanded(
                        child: Stack(
                          children: [
                            PageView.builder(
                              controller: _pager,
                              physics: _blocked
                                  ? const NeverScrollableScrollPhysics()
                                  : const PageScrollPhysics(),
                              itemCount: _pages.length,
                              findChildIndexCallback: (key) {
                                final i = _pages.indexWhere(
                                  (p) => ObjectKey(p) == key,
                                );
                                return i < 0 ? null : i;
                              },
                              onPageChanged: (i) {
                                setState(() {
                                  _index = i;
                                  // The looks and the sliders stay up for
                                  // the next page.
                                  if (_panel == _Panel.backdrop) {
                                    _panel = _Panel.none;
                                  }
                                  _letGo();
                                });
                                _warmUp();
                                unawaited(_show(i));
                              },
                              // A finger that stays on the picture asks for
                              // the same as the Before button.
                              itemBuilder: (context, i) => GestureDetector(
                                key: ObjectKey(_pages[i]),
                                onLongPressStart: (_) => _showBefore(true),
                                onLongPressEnd: (_) => _showBefore(false),
                                onLongPressCancel: () => _showBefore(false),
                                child: _PageCanvas(
                                  page: _pages[i],
                                  before:
                                      _showsBefore &&
                                      i == _index &&
                                      _pages[i].isTouched,
                                  onTraced: () => _finishTrace(_pages[i]),
                                ),
                              ),
                            ),
                            if (!_blocked &&
                                page != null &&
                                page.isTouched &&
                                page.tracing == null)
                              Positioned.fill(
                                child: LayoutBuilder(
                                  builder: (context, canvas) {
                                    // Where the picture is small the
                                    // button makes room for it.
                                    final low = canvas.maxHeight < 260;
                                    return Align(
                                      alignment: canvas.maxHeight < 170
                                          // Beside the + for a page before.
                                          ? const Alignment(-0.5, 1)
                                          : low
                                          ? Alignment.bottomLeft
                                          : Alignment.bottomCenter,
                                      child: BeforeButton(
                                        key: ObjectKey(page),
                                        compact: low,
                                        onChanged: _showBefore,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            if (places != null) ...[
                              if (places.before)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: _AddPageButton(
                                    key: ValueKey('before-$_index'),
                                    tooltip: _type == EntryType.id
                                        ? l.editorAddFront
                                        : l.editorAddBefore,
                                    onTap: () => _addPage(before: true),
                                  ),
                                ),
                              if (places.after)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: _AddPageButton(
                                    key: ValueKey('after-$_index'),
                                    tooltip: _type == EntryType.id
                                        ? l.editorAddBack
                                        : l.editorAddAfter,
                                    onTap: () => _addPage(before: false),
                                  ),
                                ),
                            ],
                            // Built only while it shows: a spinner at
                            // opacity 0 would keep the frame clock ticking.
                            if (_blocked)
                              Positioned.fill(child: _Busy(caption: caption)),
                          ],
                        ),
                      ),
                      if (_pages.length > 1)
                        Padding(
                          padding: const EdgeInsets.only(bottom: DokkiSpace.sm),
                          child: PageDots(
                            count: _pages.length,
                            index: _index,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // The panel's own surface runs under a three-button
              // navigation bar; its controls stop above it.
              ConstrainedBox(
                constraints: BoxConstraints(
                  // The photo keeps the rest: every tool is about it.
                  maxHeight: MediaQuery.sizeOf(context).height * 0.64,
                ),
                child: _BottomPanel(
                  edits: edits,
                  canDetect: session?.canDetect ?? false,
                  ready: _ready,
                  panel: _panel,
                  tool: _tool,
                  sliderValue: sliderValue,
                  sliderEnabled: _ready,
                  onSliderChanged: _slide,
                  onSliderEnd: _commitAdjust,
                  onPickTool: _pickTool,
                  onToggle: _toggle,
                  backdrop: page?.on<Backdrop>(),
                  onBackdrop: _paintBackdrop,
                  onTouchUp: _touchUp,
                  onRemoveBackdrop: _removeBackdrop,
                  showBackdrop: _type == EntryType.photo,
                  onErase: _ready && (page?.settled ?? false) ? _erase : null,
                  looks: page == null
                      ? const SizedBox.shrink()
                      : _LookPanel(
                          strip: LookStrip(
                            key: ObjectKey(page),
                            looks: _looks,
                            on: page.on<DocumentFilter>(),
                            pictures: page.looks,
                            page: page.preview,
                            aspect: page.aspect,
                            enabled: _ready,
                            onPick: _chooseLook,
                          ),
                          pages: _pages.length,
                          sides: _type == EntryType.id,
                          on: page.on<DocumentFilter>() != null,
                          everywhere: _sameEverywhere,
                          busy: _spreading,
                          onEverywhere: _ready && !_spreading
                              ? _lookEverywhere
                              : null,
                        ),
                  onCrop: _crop,
                  onRemovePage: (page?.page.isNew ?? false) && _pages.length > 1
                      ? _removePage
                      : null,
                  hint: hint,
                  scheme: scheme,
                  saving: _saving,
                  onSave: _canSave ? _save : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.label,
    required this.canUndo,
    required this.onClose,
    required this.onUndo,
  });

  final String title;
  final String label;
  final bool canUndo;
  final VoidCallback? onClose;
  final VoidCallback onUndo;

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
                FittingText(
                  title,
                  style: text.titleMedium!.copyWith(color: Colors.white),
                ),
                AnimatedSwitcher(
                  duration: DokkiDuration.fast,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.centerLeft,
                    children: [...previous, ?current],
                  ),
                  child: Text(
                    label,
                    key: ValueKey(label),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium?.copyWith(color: Colors.white60),
                  ),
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
        ],
      ),
    );
  }
}

/// One page on the canvas: its preview, cross-fading when it changes,
/// dimmed under a spinner while it renders, and — on a page just
/// scanned — the outline of its corners being traced.
class _PageCanvas extends StatelessWidget {
  const _PageCanvas({
    required this.page,
    required this.before,
    required this.onTraced,
  });

  final _Page page;

  /// Shows the picture as it was instead.
  final bool before;
  final VoidCallback onTraced;

  /// Nearly square, unlike the app's cards: whether a page was cut right
  /// shows in its corners.
  static final _corners = BorderRadius.circular(4);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final preview = page.preview;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DokkiSpace.xxl + DokkiSpace.md,
        DokkiSpace.md,
        DokkiSpace.xxl + DokkiSpace.md,
        DokkiSpace.md,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final was = before ? page.before : null;
          Rect fit(double aspect) => CornerEditor.imageRect(
            constraints.biggest,
            aspect <= 0 ? 3 / 4 : aspect,
          );
          final rect = fit(page.aspect);
          return Stack(
            fit: StackFit.expand,
            children: [
              if (was != null)
                // At once and in the same place: that is how a difference
                // is seen.
                Positioned.fromRect(
                  rect: fit(was.aspectRatio),
                  child: ClipRRect(
                    borderRadius: _corners,
                    child: Image.memory(
                      was.bytes,
                      key: const ValueKey('before'),
                      fit: BoxFit.fill,
                      gaplessPlayback: true,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                )
              else if (preview != null)
                Positioned.fromRect(
                  rect: rect,
                  child: ClipRRect(
                    borderRadius: _corners,
                    child: AnimatedSwitcher(
                      duration: DokkiDuration.normal,
                      child: Image.memory(
                        preview,
                        key: ValueKey(page.look),
                        fit: BoxFit.fill,
                        width: rect.width,
                        height: rect.height,
                        gaplessPlayback: true,
                        errorBuilder: (_, _, _) => Center(
                          child: Text(
                            context.l10n.editPreviewUnavailable,
                            style: text.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (page.tracing case final quad?)
                Positioned.fromRect(
                  rect: rect,
                  child: _TraceOverlay(quad: quad, onDone: onTraced),
                ),
              if (preview == null ||
                  (page.rendering && !page.quick && !page.wasQuick))
                _Working(
                  caption: page.on<Backdrop>() == null
                      ? null
                      : context.l10n.backdropWorking,
                  late: preview != null,
                ),
            ],
          );
        },
      ),
    );
  }
}

/// The page's corners, traced edge by edge, then a beat to see them —
/// and [onDone], which straightens the page.
class _TraceOverlay extends StatefulWidget {
  const _TraceOverlay({required this.quad, required this.onDone});

  final Quad quad;
  final VoidCallback onDone;

  @override
  State<_TraceOverlay> createState() => _TraceOverlayState();
}

class _TraceOverlayState extends State<_TraceOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _trace = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void initState() {
    super.initState();
    _trace.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onDone();
      }
    });
  }

  @override
  void dispose() {
    _trace.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _trace,
      builder: (context, _) => CustomPaint(
        painter: _TracePainter(
          quad: widget.quad,
          // Drawn in the first two thirds, held for the last.
          t: Curves.easeInOut.transform((_trace.value * 1.5).clamp(0, 1)),
          color: Theme.of(context).colorScheme.tertiary,
        ),
      ),
    ),
  );
}

class _TracePainter extends CustomPainter {
  const _TracePainter({
    required this.quad,
    required this.t,
    required this.color,
  });

  final Quad quad;
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final points = [
      for (final p in quad.corners) Offset(p.x * size.width, p.y * size.height),
    ];
    final outline = Path()..addPolygon(points, true);
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & size),
        outline,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.35 * t),
    );
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final metric in outline.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * t), stroke);
    }
    for (var i = 0; i < points.length; i++) {
      // Each corner lands as the line reaches it.
      final reached = ((t * 4) - i).clamp(0.0, 1.0);
      if (reached <= 0) {
        continue;
      }
      canvas
        ..drawCircle(points[i], 7 * reached, Paint()..color = Colors.white)
        ..drawCircle(
          points[i],
          7 * reached,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
    }
  }

  @override
  bool shouldRepaint(_TracePainter old) => old.t != t || old.quad != quad;
}

/// A round **+** beside the page: a new page goes in on that side.
class _AddPageButton extends StatelessWidget {
  const _AddPageButton({required this.tooltip, required this.onTap, super.key});

  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.xs),
      child: PopIn(
        child: PressScale(
          child: Material(
            color: scheme.surface,
            shape: const CircleBorder(),
            elevation: 3,
            child: IconButton(
              tooltip: tooltip,
              onPressed: onTap,
              icon: Icon(Icons.add_rounded, color: scheme.primary),
            ),
          ),
        ),
      ),
    );
  }
}

/// The picture is being made: a spinner over the last one — [late], so
/// that what takes no time shows none — and, when it does take a while,
/// what the phone is busy with.
class _Working extends StatelessWidget {
  const _Working({required this.caption, required this.late});

  final String? caption;
  final bool late;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: late ? 0 : 0.5, end: 1),
      duration: const Duration(milliseconds: 1200),
      builder: (context, t, child) => Opacity(
        opacity: ((t - 0.2) * 5).clamp(0, 1),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black38,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: EdgeInsets.all(DokkiSpace.md),
                child: SizedBox.square(
                  dimension: 32,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                ),
              ),
            ),
            if (caption case final caption?)
              Opacity(
                opacity: ((t - 0.7) * 5).clamp(0, 1),
                child: Container(
                  margin: const EdgeInsets.only(top: DokkiSpace.md),
                  padding: const EdgeInsets.symmetric(
                    horizontal: DokkiSpace.md,
                    vertical: DokkiSpace.xs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(DokkiRadius.chip),
                  ),
                  child: Text(
                    caption,
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.labelLarge?.copyWith(color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Work in progress over the canvas: a veil, a spinner and what is
/// happening.
class _Busy extends StatelessWidget {
  const _Busy({required this.caption});

  final String? caption;

  @override
  Widget build(BuildContext context) => IgnorePointer(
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
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: Colors.white),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// The looks as tiles, and with several pages the one button that gives the
/// chosen look to all of them.
class _LookPanel extends StatelessWidget {
  const _LookPanel({
    required this.strip,
    required this.pages,
    required this.sides,
    required this.on,
    required this.everywhere,
    required this.busy,
    required this.onEverywhere,
  });

  final Widget strip;
  final int pages;

  /// The pages are the two sides of a card.
  final bool sides;

  /// The page in view has a look, and [everywhere]: all of them have the
  /// same one.
  final bool on;
  final bool everywhere;
  final bool busy;
  final VoidCallback? onEverywhere;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final several = pages > 1 && (on || !everywhere);
    return Padding(
      padding: const EdgeInsets.only(top: DokkiSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          strip,
          AnimatedSize(
            duration: DokkiDuration.fast,
            alignment: Alignment.topCenter,
            child: !several
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: DokkiSpace.sm),
                    child: AnimatedSwitcher(
                      duration: DokkiDuration.fast,
                      child: everywhere
                          ? SizedBox(
                              key: const ValueKey('done'),
                              height: 48,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check_rounded,
                                    size: 18,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: DokkiSpace.sm),
                                  Flexible(
                                    child: TightLabel(
                                      sides
                                          ? l.editOnBothSides
                                          : l.editOnAllPages(pages),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : SizedBox(
                              key: const ValueKey('offer'),
                              height: 48,
                              child: FilledButton.tonalIcon(
                                onPressed: onEverywhere,
                                icon: busy
                                    ? const SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.library_add_check_outlined,
                                        size: 20,
                                      ),
                                label: TightLabel(
                                  sides
                                      ? l.editUseOnBothSides
                                      : l.editUseOnAllPages(pages),
                                ),
                              ),
                            ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.edits,
    required this.canDetect,
    required this.ready,
    required this.panel,
    required this.tool,
    required this.sliderValue,
    required this.sliderEnabled,
    required this.onSliderChanged,
    required this.onSliderEnd,
    required this.onPickTool,
    required this.onToggle,
    required this.backdrop,
    required this.onBackdrop,
    required this.onTouchUp,
    required this.onRemoveBackdrop,
    required this.showBackdrop,
    required this.onErase,
    required this.looks,
    required this.onCrop,
    required this.onRemovePage,
    required this.hint,
    required this.scheme,
    required this.saving,
    required this.onSave,
  });

  final List<_Edit> edits;
  final bool canDetect;
  final bool ready;
  final _Panel panel;
  final AdjustTool tool;
  final double sliderValue;
  final bool sliderEnabled;
  final ValueChanged<double> onSliderChanged;
  final ValueChanged<double> onSliderEnd;
  final ValueChanged<AdjustTool> onPickTool;
  final ValueChanged<_Panel> onToggle;

  /// What is behind the person now; a tap on another colour paints that.
  final Backdrop? backdrop;
  final void Function(Backdrop backdrop, {bool moving}) onBackdrop;
  final VoidCallback onTouchUp;
  final VoidCallback onRemoveBackdrop;

  /// A backdrop is a portrait idea: only a photo offers it. Everything else
  /// is on paper, and has the eraser there.
  final bool showBackdrop;
  final VoidCallback? onErase;

  /// What the Filter tool opens.
  final Widget looks;

  /// The frame: crop, rotate and straighten in one place.
  final VoidCallback onCrop;

  /// A page added in this editor can be taken out again; `null` hides it.
  final VoidCallback? onRemovePage;
  final String hint;
  final ColorScheme scheme;
  final bool saving;

  /// `null` while there is nothing to save yet, or work is under way.
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = context.l10n;
    // The rows of chips are as high as their words need.
    final textScale = math.max<double>(
      1,
      MediaQuery.textScalerOf(context).scale(1),
    );
    // Few and big (2026-12-22, like Instagram's editor): the frame, the
    // looks, the fine-tuning, and a photo's backdrop or a paper's eraser.
    // Rotate and Straighten live in Crop; the sliders live in Adjust.
    final tools = <Widget>[
      // A page just added (and so never saved) can go again; first in the
      // row, where a retake is looked for.
      if (onRemovePage != null)
        ToolButton(
          icon: Icons.delete_outline_rounded,
          label: l.editorRemovePage,
          onTap: ready ? onRemovePage : null,
        ),
      ToolButton(
        icon: Icons.crop_rotate_rounded,
        label: l.editToolCrop,
        onTap: ready ? onCrop : null,
      ),
      ToolButton(
        icon: Icons.auto_fix_high_outlined,
        label: l.editToolFilter,
        active: panel == _Panel.filter,
        onTap: ready ? () => onToggle(_Panel.filter) : null,
      ),
      ToolButton(
        icon: Icons.tune_rounded,
        label: l.adjustTool('adjust'),
        active: panel == _Panel.adjust,
        onTap: sliderEnabled ? () => onToggle(_Panel.adjust) : null,
      ),
      if (showBackdrop)
        ToolButton(
          icon: Icons.format_paint_outlined,
          label: l.editToolBackdrop,
          active: panel == _Panel.backdrop,
          onTap: ready ? () => onToggle(_Panel.backdrop) : null,
        )
      else
        ToolButton(
          icon: Icons.cleaning_services_outlined,
          label: l.brushErase,
          onTap: onErase,
        ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(DokkiRadius.sheet),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: DokkiSpace.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // On a small phone, or with large text, an open tool can need
              // more than its share: then this part scrolls, from the foot
              // up so the tool shows first, and Save stays where it is.
              Flexible(
                child: SingleChildScrollView(
                  reverse: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // What is lined up on this page, newest last — the Undo
                      // target.
                      AnimatedSize(
                        duration: DokkiDuration.fast,
                        alignment: Alignment.topCenter,
                        // The tile with the ring says it, and the
                        // picture can use the room.
                        child: edits.isEmpty || panel == _Panel.filter
                            ? const SizedBox(width: double.infinity)
                            : Padding(
                                padding: const EdgeInsets.only(
                                  bottom: DokkiSpace.sm,
                                ),
                                child: SizedBox(
                                  height: 12 + 20 * textScale,
                                  child: ListView.separated(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: DokkiSpace.gutter,
                                    ),
                                    scrollDirection: Axis.horizontal,
                                    itemCount: edits.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(width: DokkiSpace.xs),
                                    itemBuilder: (context, i) => Chip(
                                      label: Text(edits[i].label),
                                      // The tick stands in a square of its own, so
                                      // it brings the space before the word along.
                                      labelPadding:
                                          const EdgeInsetsDirectional.only(
                                            end: DokkiSpace.md,
                                          ),
                                      visualDensity: VisualDensity.compact,
                                      padding: const EdgeInsetsDirectional.only(
                                        start: DokkiSpace.xs,
                                        top: DokkiSpace.xs,
                                        bottom: DokkiSpace.xs,
                                      ),
                                      avatar: const Icon(
                                        Icons.check,
                                        size: 16,
                                        color: DokkiColors.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                      // What the picture is and what Save does — until a tool is
                      // open, which says what it does itself.
                      AnimatedSize(
                        duration: DokkiDuration.fast,
                        alignment: Alignment.topCenter,
                        child: panel != _Panel.none
                            ? const SizedBox(width: double.infinity)
                            : Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  DokkiSpace.gutter,
                                  0,
                                  DokkiSpace.gutter,
                                  DokkiSpace.md,
                                ),
                                child: AnimatedSwitcher(
                                  duration: DokkiDuration.fast,
                                  child: Text(
                                    hint,
                                    key: ValueKey(hint),
                                    textAlign: TextAlign.center,
                                    style: text.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DokkiSpace.sm,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final tool in tools) Expanded(child: tool),
                          ],
                        ),
                      ),
                      AnimatedSize(
                        duration: DokkiDuration.normal,
                        curve: DokkiCurves.standard,
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DokkiSpace.gutter,
                          ),
                          child: switch (panel) {
                            _Panel.none => const SizedBox(
                              width: double.infinity,
                            ),
                            _Panel.adjust => Column(
                              key: const ValueKey('adjust'),
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const SizedBox(height: DokkiSpace.md),
                                // Which slider: one tap apart, the panel stays.
                                ChipStrip(
                                  children: [
                                    for (final t in AdjustTool.values)
                                      ChoiceChip(
                                        avatar: Icon(
                                          t.icon,
                                          size: 18,
                                          color: t == tool
                                              ? DokkiColors.cream
                                              : DokkiColors.ink,
                                        ),
                                        showCheckmark: false,
                                        label: Text(l.adjustTool(t.name)),
                                        selected: t == tool,
                                        onSelected: sliderEnabled
                                            ? (_) => onPickTool(t)
                                            : null,
                                      ),
                                  ],
                                ),
                                _AdjustPanel(
                                  key: ValueKey(tool),
                                  tool: tool,
                                  value: sliderValue,
                                  enabled: sliderEnabled,
                                  onChanged: onSliderChanged,
                                  onChangeEnd: onSliderEnd,
                                ),
                              ],
                            ),
                            _Panel.filter => KeyedSubtree(
                              key: const ValueKey('filter'),
                              child: looks,
                            ),
                            _Panel.backdrop => BackdropPanel(
                              key: const ValueKey('backdrop'),
                              on: backdrop,
                              enabled: ready,
                              onPick: onBackdrop,
                              onTouchUp: onTouchUp,
                              onRemove: onRemoveBackdrop,
                            ),
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: DokkiSpace.md),
              // Where the thumb is, the size of the app's other main
              // buttons.
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DokkiSpace.gutter,
                ),
                child: FilledButton(
                  onPressed: onSave,
                  child: saving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l.commonSave),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One slider: its name and value, the track, and Reset back to the
/// middle.
class _AdjustPanel extends StatelessWidget {
  const _AdjustPanel({
    required this.tool,
    required this.value,
    required this.enabled,
    required this.onChanged,
    required this.onChangeEnd,
    super.key,
  });

  final AdjustTool tool;

  /// −100…100 (0…100 for sharpness).
  final double value;
  final bool enabled;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final min = tool.signed ? -100.0 : 0.0;
    final shown = value.clamp(min, 100.0);
    return Padding(
      padding: const EdgeInsets.only(top: DokkiSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(context.l10n.adjustTool(tool.name), style: text.titleSmall),
              const SizedBox(width: DokkiSpace.sm),
              Text(
                _signed(shown.round()),
                style: text.titleSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: enabled && shown.round() != 0
                    ? () => onChangeEnd(0)
                    : null,
                child: Text(context.l10n.commonReset),
              ),
            ],
          ),
          Slider(
            value: shown,
            min: min,
            max: 100,
            divisions: tool.signed ? 200 : 100,
            // As wide as the row above it and Save below.
            padding: const EdgeInsets.symmetric(vertical: 14),
            label: _signed(shown.round()),
            onChanged: enabled ? onChanged : null,
            onChangeEnd: enabled ? onChangeEnd : null,
          ),
        ],
      ),
    );
  }
}
