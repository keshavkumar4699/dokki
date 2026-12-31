/// The brush (2026-12-28), for two kinds of work a finger does best:
///
/// - Over a **cut-out**. Where the phone took a part of somebody away, or
///   left a piece of the room in, Erase paints the backdrop and Restore
///   brings the photo back.
/// - On a **paper**, as the eraser: a finger, a stain, a stray mark is
///   clean paper again, or only the stain goes and the writing stays.
///
/// Two fingers zoom in. What leaves here are [BrushStroke]s, which the
/// recipe keeps; the pixels never do.
///
/// [BrushCanvas] is the pure widget (pictures in, strokes out) so it can
/// be tested without the vault; [showMatteBrush] and [showEraser] wrap it
/// in a full-screen route that asks the editor for the pictures.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart' show EditView;
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/insets.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';
import 'corner_editor.dart' show CornerEditor;
import 'loupe.dart';

/// The picture with these strokes on it; for `null`, the picture as it was
/// before anybody was cut out of it.
typedef BrushView =
    Future<Result<EditView, VaultFailure>> Function(List<BrushStroke>? strokes);

/// Opens the brush on a picture of [aspectRatio] whose backdrop is
/// [color], with the [strokes] made so far. Resolves to all strokes there
/// are now, or `null` when dismissed.
Future<List<BrushStroke>?> showMatteBrush(
  BuildContext context, {
  required Color color,
  required double aspectRatio,
  required List<BrushStroke> strokes,
  required BrushView view,
}) => Navigator.of(context).push<List<BrushStroke>>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _BrushScreen(
      backdrop: color,
      aspectRatio: aspectRatio,
      strokes: strokes,
      view: view,
    ),
  ),
);

/// Opens the eraser on a paper of [aspectRatio], with the [strokes] made so
/// far. Resolves to all strokes there are now, or `null` when dismissed.
Future<List<BrushStroke>?> showEraser(
  BuildContext context, {
  required double aspectRatio,
  required List<BrushStroke> strokes,
  required BrushView view,
}) => Navigator.of(context).push<List<BrushStroke>>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _BrushScreen(
      backdrop: null,
      aspectRatio: aspectRatio,
      strokes: strokes,
      view: view,
    ),
  ),
);

class _BrushScreen extends ConsumerStatefulWidget {
  const _BrushScreen({
    required this.backdrop,
    required this.aspectRatio,
    required this.strokes,
    required this.view,
  });

  /// What is behind the person who was cut out; `null` for the eraser on a
  /// paper.
  final Color? backdrop;
  final double aspectRatio;
  final List<BrushStroke> strokes;
  final BrushView view;

  @override
  ConsumerState<_BrushScreen> createState() => _BrushScreenState();
}

class _BrushScreenState extends ConsumerState<_BrushScreen> {
  late double _aspect = widget.aspectRatio;

  /// The photo nobody was cut out of; there is none of a paper.
  ui.Image? _original;
  ui.Image? _picture;

  late List<BrushStroke> _strokes = widget.strokes;

  /// The strokes [_picture] shows; those after them are drawn over it.
  List<BrushStroke> _painted = const [];

  /// What Undo goes back to.
  final List<List<BrushStroke>> _past = [];

  /// The second of the two brushes: what is under it stays.
  bool _keeps = false;

  /// A thumb over the edge of a page is wider than a lock of hair.
  late double _size = _onPaper ? 0.6 : 0.4;

  /// The size slider moves: the brush shows in the middle.
  bool _sizing = false;
  bool _painting = false;

  /// The pictures came and could not be shown.
  bool _unavailable = false;

  bool get _onPaper => widget.backdrop == null;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    // Decrypted pixels go with the keys; the strokes stay.
    ref.listenManual<bool>(vaultOpenProvider, (_, open) {
      if (open) {
        unawaited(_load());
      } else {
        setState(() {
          _hold(picture: null, original: null);
          _painted = const [];
        });
      }
    });
  }

  @override
  void dispose() {
    _original?.dispose();
    _picture?.dispose();
    super.dispose();
  }

  void _hold({required ui.Image? picture, required ui.Image? original}) {
    if (!identical(picture, _picture)) {
      _picture?.dispose();
      _picture = picture;
    }
    if (!identical(original, _original)) {
      _original?.dispose();
      _original = original;
    }
  }

  bool get _open => ref.read(vaultOpenProvider);

  Future<void> _load() async {
    if (!_onPaper) {
      final original = await _ask(null);
      if (original == null || !mounted) {
        return;
      }
      setState(() => _hold(picture: _picture, original: original));
    }
    await _paint();
  }

  /// One of the editor's pictures, or `null` when there is none: then the
  /// reason has been said and, without a picture to paint on, this screen
  /// has gone.
  Future<ui.Image?> _ask(List<BrushStroke>? strokes) async {
    final view = await widget.view(strokes);
    if (!mounted || !_open) {
      return null;
    }
    switch (view) {
      case Ok(:final value):
        final image = await _decode(value.bytes);
        if (!mounted || !_open) {
          image?.dispose();
          return null;
        }
        if (_aspect != value.aspectRatio || image == null) {
          setState(() {
            _aspect = value.aspectRatio;
            _unavailable = image == null;
          });
        }
        return image;
      case Err(:final error):
        showFailureSnack(context, error);
        if (_picture == null) {
          Navigator.of(context).pop();
        }
        return null;
    }
  }

  static Future<ui.Image?> _decode(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      codec.dispose();
      return frame.image;
    } on Exception {
      return null;
    }
  }

  /// Has the strokes painted by the pipeline that saves them, one job at a
  /// time and always the latest.
  Future<void> _paint() async {
    if (_painting) {
      return;
    }
    _painting = true;
    List<BrushStroke> asked;
    do {
      asked = _strokes;
      final image = await _ask(asked);
      if (!mounted) {
        return;
      }
      if (image == null) {
        break;
      }
      setState(() {
        _hold(picture: image, original: _original);
        _painted = asked;
      });
    } while (!identical(asked, _strokes));
    _painting = false;
  }

  void _change(List<BrushStroke> next) {
    setState(() => _strokes = next);
    unawaited(_paint());
  }

  void _add(BrushStroke stroke) {
    _past.add(_strokes);
    _change([..._strokes, stroke]);
  }

  void _undo() => _change(_past.removeLast());

  void _reset() {
    _past.add(_strokes);
    _change(const []);
  }

  /// The strokes that [_picture] does not show yet. After an Undo there are
  /// none, and it shows one too many for a moment.
  List<BrushStroke> get _pending {
    final n = _painted.length;
    if (_strokes.length <= n) {
      return const [];
    }
    for (var i = 0; i < n; i++) {
      if (_strokes[i] != _painted[i]) {
        return const [];
      }
    }
    return _strokes.sublist(n);
  }

  Future<void> _leave() async {
    if (_past.isNotEmpty) {
      final l = context.l10n;
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => QuestionDialog(
          title: l.editDiscardTitle,
          message: l.editDiscardBody,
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
    Navigator.of(context).pop();
  }

  /// Shows where the eraser went, and what is under it, until the clean
  /// paper is there.
  static final _mark = DokkiColors.sky.withValues(alpha: 0.5);

  /// The brush's radius on the screen, whatever the zoom: closer in, the
  /// same brush paints finer.
  double get _radius => 5 + 39 * _size * _size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l = context.l10n;
    // What is under the first goes, what is under the second stays.
    final brushes = _onPaper
        ? [
            (l.eraserAll, Icons.cleaning_services_rounded, l.eraserAllHint),
            (l.eraserStains, Icons.opacity_rounded, l.eraserStainsHint),
          ]
        : [
            (l.brushErase, Icons.remove_rounded, l.brushEraseHint),
            (l.brushRestore, Icons.add_rounded, l.brushRestoreHint),
          ];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _leave();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(_onPaper ? l.brushErase : l.backdropTouchUp),
          ),
          actions: [
            IconButton(
              tooltip: l.editUndo,
              onPressed: _past.isEmpty ? null : _undo,
              icon: const Icon(Icons.undo_rounded),
            ),
            IconButton(
              tooltip: l.commonReset,
              onPressed: _strokes.isEmpty ? null : _reset,
              icon: const Icon(Icons.restart_alt_rounded),
            ),
            const SizedBox(width: DokkiSpace.xs),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: dragSurfacePadding(context),
                  child: BrushCanvas(
                    picture: _picture,
                    original: _original,
                    aspectRatio: _aspect,
                    color: widget.backdrop ?? _mark,
                    keep: _keeps,
                    radius: _radius,
                    showBrush: _sizing,
                    pending: _pending,
                    onStroke: _add,
                    waiting: _unavailable
                        ? Text(l.editPreviewUnavailable)
                        : const SizedBox.square(
                            dimension: 32,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  DokkiSpace.gutter,
                  0,
                  DokkiSpace.gutter,
                  DokkiSpace.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: [
                        for (final (i, (label, icon, _)) in brushes.indexed)
                          ButtonSegment(
                            value: i == 1,
                            icon: Icon(icon),
                            label: SegmentLabel(label),
                          ),
                      ],
                      selected: {_keeps},
                      onSelectionChanged: (to) =>
                          setState(() => _keeps = to.single),
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.circle,
                          size: 8,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: DokkiSpace.md),
                        Expanded(
                          child: Semantics(
                            label: l.brushSize,
                            child: Slider(
                              value: _size,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              onChangeStart: (_) =>
                                  setState(() => _sizing = true),
                              onChanged: (v) => setState(() => _size = v),
                              onChangeEnd: (_) =>
                                  setState(() => _sizing = false),
                            ),
                          ),
                        ),
                        const SizedBox(width: DokkiSpace.md),
                        Icon(
                          Icons.circle,
                          size: 22,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                    // Room for the longer of the two, so that the picture
                    // holds still when the brush is changed.
                    IndexedStack(
                      index: _keeps ? 1 : 0,
                      alignment: Alignment.topCenter,
                      children: [
                        for (final (_, _, hint) in brushes)
                          Text(
                            hint,
                            textAlign: TextAlign.center,
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: DokkiSpace.md),
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).pop(_strokes),
                      icon: const Icon(Icons.check_rounded),
                      label: Text(l.commonDone),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The picture under the brush. One finger paints; two zoom and move it.
class BrushCanvas extends StatefulWidget {
  const BrushCanvas({
    required this.picture,
    required this.original,
    required this.aspectRatio,
    required this.color,
    required this.keep,
    required this.radius,
    required this.pending,
    required this.onStroke,
    this.showBrush = false,
    this.waiting,
    super.key,
  });

  /// What the strokes made of it so far. `null` while it is being made;
  /// there is [waiting] to see then, and nothing to paint on.
  final ui.Image? picture;
  final Widget? waiting;

  /// The photo a person was cut out of, for the brush that brings it back;
  /// `null` when nobody was.
  final ui.Image? original;

  /// Width ÷ height of both.
  final double aspectRatio;

  /// What a stroke paints until [picture] has it: the backdrop, or a mark
  /// to see where the brush went.
  final Color color;

  /// What is under the brush stays ([BrushStroke.keep]). When there is an
  /// [original], what was cut away shows faintly then, to see where to
  /// paint.
  final bool keep;

  /// On the screen, whatever the zoom.
  final double radius;

  /// The brush in the middle of the picture, while its size is chosen.
  final bool showBrush;

  /// Strokes [picture] does not show yet.
  final List<BrushStroke> pending;
  final ValueChanged<BrushStroke> onStroke;

  static const maxZoom = 8.0;

  @override
  State<BrushCanvas> createState() => _BrushCanvasState();
}

class _BrushCanvasState extends State<BrushCanvas> {
  Size _box = Size.zero;
  double _zoom = 1;

  /// How far the picture's middle is from the canvas's.
  Offset _pan = Offset.zero;

  /// Every finger on the canvas, where it is now.
  final Map<int, Offset> _fingers = {};
  Duration _since = Duration.zero;

  /// The stroke being painted, as shares of the picture; `null` while two
  /// fingers are at it, and until all of them are up again.
  List<double>? _line;
  Offset? _last;

  /// A second finger that lands this soon after the first was on its way
  /// all along: a pinch, and no stroke to keep.
  static const _pinch = Duration(milliseconds: 300);

  Rect get _whole =>
      CornerEditor.imageRect(_box, math.max(0.05, widget.aspectRatio));

  /// Where the picture is on the canvas.
  Rect get _shown => Rect.fromCenter(
    center: _box.center(Offset.zero) + _pan,
    width: _whole.width * _zoom,
    height: _whole.height * _zoom,
  );

  void _down(PointerDownEvent event) {
    _fingers[event.pointer] = event.localPosition;
    if (widget.picture == null) {
      return;
    }
    if (_fingers.length == 1) {
      setState(() {
        _since = event.timeStamp;
        _line = [];
        _extend(event.localPosition);
      });
      return;
    }
    if (_line != null && event.timeStamp - _since > _pinch) {
      _finish();
    }
    setState(() {
      _line = null;
      _last = null;
    });
  }

  void _move(PointerMoveEvent event) {
    final from = _fingers[event.pointer];
    if (from == null) {
      return;
    }
    final before = _fingers.values.take(2).toList();
    _fingers[event.pointer] = event.localPosition;
    if (_line != null) {
      if ((event.localPosition - _last!).distance >= 1.5) {
        setState(() => _extend(event.localPosition));
      }
      return;
    }
    if (_fingers.length >= 2) {
      _zoomBy(before, _fingers.values.take(2).toList());
    }
  }

  void _up(PointerEvent event) {
    if (_fingers.remove(event.pointer) == null) {
      return;
    }
    if (_line != null && event is PointerUpEvent) {
      _finish();
    }
    setState(() {
      _line = null;
      _last = null;
    });
  }

  void _extend(Offset at) {
    final shown = _shown;
    if (shown.isEmpty) {
      return;
    }
    _last = at;
    _line!
      ..add((at.dx - shown.left) / shown.width)
      ..add((at.dy - shown.top) / shown.height);
  }

  /// Hands the stroke over — one that never touched the picture is none.
  void _finish() {
    final line = _line;
    final shown = _shown;
    if (line == null || line.isEmpty || shown.isEmpty) {
      return;
    }
    final reach = Offset(
      widget.radius / shown.width,
      widget.radius / shown.height,
    );
    var met = false;
    for (var i = 0; i < line.length; i += 2) {
      met |=
          line[i] > -reach.dx &&
          line[i] < 1 + reach.dx &&
          line[i + 1] > -reach.dy &&
          line[i + 1] < 1 + reach.dy;
    }
    if (met) {
      widget.onStroke(
        BrushStroke.drawn(
          keep: widget.keep,
          radius: widget.radius / shown.longestSide,
          points: line,
          aspect: widget.aspectRatio,
        ),
      );
    }
  }

  /// Two fingers went from [before] to [after]: what was under them stays
  /// under them.
  void _zoomBy(List<Offset> before, List<Offset> after) {
    final from = (before[0] + before[1]) / 2;
    final to = (after[0] + after[1]) / 2;
    final apart = (before[0] - before[1]).distance;
    final middle = _box.center(Offset.zero);
    final zoom = apart < 1
        ? _zoom
        : (_zoom * (after[0] - after[1]).distance / apart).clamp(
            1.0,
            BrushCanvas.maxZoom,
          );
    final held = (from - middle - _pan) / _zoom;
    setState(() {
      _zoom = zoom;
      _pan = _within(to - middle - held * zoom);
    });
  }

  /// The picture cannot be pushed out of sight; its rim can be brought in
  /// a little, away from the edge of the screen.
  Offset _within(Offset pan) {
    double limit(double picture, double room) =>
        picture * _zoom <= room ? 0 : (picture * _zoom - room) / 2 + 32;
    final x = limit(_whole.width, _box.width);
    final y = limit(_whole.height, _box.height);
    return Offset(pan.dx.clamp(-x, x), pan.dy.clamp(-y, y));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (_box != constraints.biggest) {
        _box = constraints.biggest;
        _pan = _within(_pan);
      }
      final finger = _line == null ? null : _last;
      return ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Only the picture is painted on, not what floats over it.
            Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: _down,
              onPointerMove: _move,
              onPointerUp: _up,
              onPointerCancel: _up,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: widget.keep ? 1 : 0),
                duration: DokkiDuration.normal,
                builder: (context, ghost, _) => CustomPaint(
                  painter: _BrushPainter(
                    picture: widget.picture,
                    original: widget.original,
                    color: widget.color,
                    ghost: ghost,
                    shown: _shown,
                    strokes: widget.pending,
                    keep: widget.keep,
                    line: _line,
                    points: _line?.length ?? 0,
                    radius: widget.radius,
                    brushAt:
                        finger ??
                        (widget.showBrush ? _box.center(Offset.zero) : null),
                  ),
                ),
              ),
            ),
            if (widget.picture == null) Center(child: widget.waiting),
            // Beside the finger rather than under it, in the corner the
            // finger is not in.
            if (finger != null)
              Loupe(
                target: finger,
                centre: Offset(
                  finger.dx < _box.width / 2 && finger.dy < 170
                      ? _box.width - 60
                      : 60,
                  60,
                ),
                size: 112,
                magnification: 1.75,
              ),
            if (_zoom > 1.01 && _fingers.isEmpty)
              Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.all(DokkiSpace.xs),
                  child: IconButton.filledTonal(
                    tooltip: context.l10n.brushWhole,
                    onPressed: () => setState(() {
                      _zoom = 1;
                      _pan = Offset.zero;
                    }),
                    icon: const Icon(Icons.zoom_out_map_rounded),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _BrushPainter extends CustomPainter {
  const _BrushPainter({
    required this.picture,
    required this.original,
    required this.color,
    required this.ghost,
    required this.shown,
    required this.strokes,
    required this.keep,
    required this.line,
    required this.points,
    required this.radius,
    required this.brushAt,
  });

  final ui.Image? picture;
  final ui.Image? original;
  final Color color;

  /// How much of what was cut away shows through, 0…1.
  final double ghost;
  final Rect shown;
  final List<BrushStroke> strokes;

  /// The stroke under the finger: what it does, and its places.
  final bool keep;
  final List<double>? line;

  /// How many of them: the list is the same one while it grows.
  final int points;
  final double radius;
  final Offset? brushAt;

  @override
  void paint(Canvas canvas, Size size) {
    if (shown.isEmpty) {
      return;
    }
    final photo = original;
    final made = picture;
    canvas
      ..save()
      ..clipRect(shown);
    if (made != null) {
      if (photo != null && ghost > 0) {
        _draw(canvas, photo, 1);
      }
      _draw(canvas, made, photo == null ? 1 : 1 - 0.4 * ghost);
      for (final stroke in strokes) {
        _stroke(
          canvas,
          stroke.points,
          stroke.radius * shown.longestSide,
          keep: stroke.keep,
        );
      }
      if (line case final line?) {
        _stroke(canvas, line, radius, keep: keep);
      }
    }
    canvas.restore();
    if (brushAt case final at?) {
      canvas
        ..drawCircle(
          at,
          radius,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5
            ..color = const Color(0x66000000),
        )
        ..drawCircle(
          at,
          radius,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.75
            ..color = Colors.white,
        );
    }
  }

  void _draw(Canvas canvas, ui.Image image, double opacity) =>
      canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        shown,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(0, 0, 0, opacity),
      );

  /// What the stroke will do, at once: the backdrop's colour, or the photo;
  /// on a paper, where it went. The pipeline's own result follows.
  void _stroke(
    Canvas canvas,
    List<double> places,
    double radius, {
    required bool keep,
  }) {
    if (places.length < 2) {
      return;
    }
    final paint = Paint()
      ..strokeWidth = 2 * radius
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final photo = original;
    if (!keep || photo == null) {
      paint.color = color;
    } else {
      paint.shader = ui.ImageShader(
        photo,
        TileMode.clamp,
        TileMode.clamp,
        (Matrix4.translationValues(shown.left, shown.top, 0)..scaleByDouble(
              shown.width / photo.width,
              shown.height / photo.height,
              1,
              1,
            ))
            .storage,
        filterQuality: FilterQuality.medium,
      );
    }
    Offset at(int i) => Offset(
      shown.left + places[i] * shown.width,
      shown.top + places[i + 1] * shown.height,
    );
    if (places.length == 2) {
      canvas.drawCircle(at(0), radius, paint);
      return;
    }
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 2; i + 1 < places.length; i += 2) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(path, paint..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(_BrushPainter old) =>
      !identical(old.picture, picture) ||
      !identical(old.original, original) ||
      old.color != color ||
      old.ghost != ghost ||
      old.shown != shown ||
      !identical(old.strokes, strokes) ||
      old.keep != keep ||
      !identical(old.line, line) ||
      old.points != points ||
      old.radius != radius ||
      old.brushAt != brushAt;
}
