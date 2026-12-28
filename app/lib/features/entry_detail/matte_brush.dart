/// The brush over a cut-out (2026-12-28). Where the phone took a part of
/// somebody away, or left a piece of the room in, a finger puts it right:
/// Erase paints the backdrop, Restore brings the photo back, two fingers
/// zoom in. What leaves here are [MatteStroke]s, which the recipe keeps
/// with the backdrop; the pixels never do.
///
/// [BrushCanvas] is the pure widget (pictures in, strokes out) so it can
/// be tested without the vault; [showMatteBrush] wraps it in a full-screen
/// route that asks the editor for the pictures.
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

/// The picture with the backdrop on and these strokes over the cut-out;
/// for `null`, the picture as it was before anybody was cut out of it.
typedef BrushView =
    Future<Result<EditView, VaultFailure>> Function(List<MatteStroke>? strokes);

/// Opens the brush on a picture of [aspectRatio] whose backdrop is
/// [color], with the [strokes] made so far. Resolves to all strokes there
/// are now, or `null` when dismissed.
Future<List<MatteStroke>?> showMatteBrush(
  BuildContext context, {
  required Color color,
  required double aspectRatio,
  required List<MatteStroke> strokes,
  required BrushView view,
}) => Navigator.of(context).push<List<MatteStroke>>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _MatteBrushScreen(
      color: color,
      aspectRatio: aspectRatio,
      strokes: strokes,
      view: view,
    ),
  ),
);

class _MatteBrushScreen extends ConsumerStatefulWidget {
  const _MatteBrushScreen({
    required this.color,
    required this.aspectRatio,
    required this.strokes,
    required this.view,
  });

  final Color color;
  final double aspectRatio;
  final List<MatteStroke> strokes;
  final BrushView view;

  @override
  ConsumerState<_MatteBrushScreen> createState() => _MatteBrushScreenState();
}

class _MatteBrushScreenState extends ConsumerState<_MatteBrushScreen> {
  late double _aspect = widget.aspectRatio;
  ui.Image? _original;
  ui.Image? _cut;

  late List<MatteStroke> _strokes = widget.strokes;

  /// The strokes [_cut] shows; those after them are drawn over it.
  List<MatteStroke> _painted = const [];

  /// What Undo goes back to.
  final List<List<MatteStroke>> _past = [];

  bool _restoring = false;
  double _size = 0.4;

  /// The size slider moves: the brush shows in the middle.
  bool _sizing = false;
  bool _painting = false;

  /// The pictures came and could not be shown.
  bool _unavailable = false;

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
          _keep(cut: null, original: null);
          _painted = const [];
        });
      }
    });
  }

  @override
  void dispose() {
    _original?.dispose();
    _cut?.dispose();
    super.dispose();
  }

  void _keep({required ui.Image? cut, required ui.Image? original}) {
    if (!identical(cut, _cut)) {
      _cut?.dispose();
      _cut = cut;
    }
    if (!identical(original, _original)) {
      _original?.dispose();
      _original = original;
    }
  }

  bool get _open => ref.read(vaultOpenProvider);

  Future<void> _load() async {
    final original = await _ask(null);
    if (original == null || !mounted) {
      return;
    }
    setState(() => _keep(cut: _cut, original: original));
    await _paint();
  }

  /// One of the editor's pictures, or `null` when there is none: then the
  /// reason has been said and, without a picture to paint on, this screen
  /// has gone.
  Future<ui.Image?> _ask(List<MatteStroke>? strokes) async {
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
        if (_cut == null) {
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
    List<MatteStroke> asked;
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
        _keep(cut: image, original: _original);
        _painted = asked;
      });
    } while (!identical(asked, _strokes));
    _painting = false;
  }

  void _change(List<MatteStroke> next) {
    setState(() => _strokes = next);
    unawaited(_paint());
  }

  void _add(MatteStroke stroke) {
    _past.add(_strokes);
    _change([..._strokes, stroke]);
  }

  void _undo() => _change(_past.removeLast());

  void _reset() {
    _past.add(_strokes);
    _change(const []);
  }

  /// The strokes that [_cut] does not show yet. After an Undo there are
  /// none, and it shows one too many for a moment.
  List<MatteStroke> get _pending {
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

  /// The brush's radius on the screen, whatever the zoom: closer in, the
  /// same brush paints finer.
  double get _radius => 5 + 39 * _size * _size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l = context.l10n;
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
            child: Text(l.backdropTouchUp),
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
                    original: _original,
                    cut: _cut,
                    aspectRatio: _aspect,
                    color: widget.color,
                    restoring: _restoring,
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
                        ButtonSegment(
                          value: false,
                          icon: const Icon(Icons.remove_rounded),
                          label: SegmentLabel(l.brushErase),
                        ),
                        ButtonSegment(
                          value: true,
                          icon: const Icon(Icons.add_rounded),
                          label: SegmentLabel(l.brushRestore),
                        ),
                      ],
                      selected: {_restoring},
                      onSelectionChanged: (to) =>
                          setState(() => _restoring = to.single),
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
                      index: _restoring ? 1 : 0,
                      alignment: Alignment.topCenter,
                      children: [
                        for (final hint in [
                          l.brushEraseHint,
                          l.brushRestoreHint,
                        ])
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
    required this.original,
    required this.cut,
    required this.aspectRatio,
    required this.color,
    required this.restoring,
    required this.radius,
    required this.pending,
    required this.onStroke,
    this.showBrush = false,
    this.waiting,
    super.key,
  });

  /// The photo, and the person cut out of it on the backdrop. `null` while
  /// they are being made; there is [waiting] to see then, and nothing to
  /// paint on.
  final ui.Image? original;
  final ui.Image? cut;
  final Widget? waiting;

  /// Width ÷ height of both.
  final double aspectRatio;

  /// The backdrop's.
  final Color color;

  /// The brush brings the photo back rather than taking it away. What was
  /// cut away then shows faintly, to see where to paint.
  final bool restoring;

  /// On the screen, whatever the zoom.
  final double radius;

  /// The brush in the middle of the picture, while its size is chosen.
  final bool showBrush;

  /// Strokes [cut] does not show yet.
  final List<MatteStroke> pending;
  final ValueChanged<MatteStroke> onStroke;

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
    if (widget.cut == null) {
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
        MatteStroke.drawn(
          keep: widget.restoring,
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
                tween: Tween(end: widget.restoring ? 1 : 0),
                duration: DokkiDuration.normal,
                builder: (context, ghost, _) => CustomPaint(
                  painter: _BrushPainter(
                    original: widget.original,
                    cut: widget.cut,
                    color: widget.color,
                    ghost: ghost,
                    shown: _shown,
                    strokes: widget.pending,
                    keep: widget.restoring,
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
            if (widget.cut == null) Center(child: widget.waiting),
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
    required this.original,
    required this.cut,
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

  final ui.Image? original;
  final ui.Image? cut;
  final Color color;

  /// How much of what was cut away shows through, 0…1.
  final double ghost;
  final Rect shown;
  final List<MatteStroke> strokes;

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
    final person = cut;
    canvas
      ..save()
      ..clipRect(shown);
    if (person != null) {
      if (photo != null && ghost > 0) {
        _draw(canvas, photo, 1);
      }
      _draw(canvas, person, photo == null ? 1 : 1 - 0.4 * ghost);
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

  /// What the stroke will do, at once: the backdrop's colour, or the photo.
  /// The pipeline's own result, softer at the edges, follows.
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
    if (!keep) {
      paint.color = color;
    } else if (photo == null) {
      return;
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
      !identical(old.original, original) ||
      !identical(old.cut, cut) ||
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
