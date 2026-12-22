/// The manual corner editor (Phase 8 acceptance: "manual correction
/// always available"). Shows the current version's preview with the four
/// corners of the quad the detector proposed — or the full frame when it
/// had nothing confident — and lets the user drag them. The quad that
/// leaves here becomes a `PerspectiveOp`; the pixels never do.
///
/// [CornerEditor] is the pure widget (preview bytes in, quad out) so it
/// can be tested without the vault graph; [showCornerEditor] wraps it in
/// a full-screen route over the edit session's preview.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/material.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/insets.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';
import 'crop_editor.dart' show FrameAction;

/// What the corner screen hands back: quarter turns clockwise, then the
/// page's corners in the turned picture's frame.
final class CornerResult {
  const CornerResult({required this.turns, required this.quad});

  final int turns;
  final Quad quad;

  /// The corners are the picture's own: only the turns change anything.
  bool get isFullFrame => isWholeFrame(quad);
}

/// [quad] is the whole picture, give or take a rounding.
bool isWholeFrame(Quad quad) {
  const whole = Quad.fullFrame;
  for (final (i, c) in quad.corners.indexed) {
    final w = whole.corners[i];
    if ((c.x - w.x).abs() > 1e-6 || (c.y - w.y).abs() > 1e-6) {
      return false;
    }
  }
  return true;
}

/// [quad] as it sits in the picture after a quarter turn clockwise: a
/// point (x, y) lands at (1 − y, x), and the old bottom-left corner
/// becomes the top-left.
Quad turnQuad(Quad quad, [int turns = 1]) {
  var q = quad;
  for (var i = 0; i < turns % 4; i++) {
    PointN turn(PointN p) => PointN(1 - p.y, p.x);
    q = Quad(
      turn(q.bottomLeft),
      turn(q.topLeft),
      turn(q.topRight),
      turn(q.bottomRight),
    );
  }
  return q;
}

/// Opens the editor on [bytes] (the preview as the user sees it, pending
/// edits included). [detected] is what the detector found (null: nothing
/// confident). [redetect] runs the detector again for the "Auto" action.
/// Rotate turns the picture (and the corners with it) in quarter turns.
/// Resolves to what to apply, or null when dismissed.
Future<CornerResult?> showCornerEditor(
  BuildContext context, {
  required Uint8List bytes,
  required double aspectRatio,
  required Quad? detected,
  required Future<Quad?> Function() redetect,
  int turns = 0,
}) => Navigator.of(context).push<CornerResult>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _CornerEditorScreen(
      bytes: bytes,
      aspectRatio: aspectRatio,
      detected: detected,
      redetect: redetect,
      turns: turns,
    ),
  ),
);

class _CornerEditorScreen extends StatefulWidget {
  const _CornerEditorScreen({
    required this.bytes,
    required this.aspectRatio,
    required this.detected,
    required this.redetect,
    required this.turns,
  });

  final Uint8List bytes;
  final double aspectRatio;

  /// In the picture's own (unturned) frame, as the detector sees it.
  final Quad? detected;
  final Future<Quad?> Function() redetect;

  /// Quarter turns the screen opens at (from the crop screen's Rotate).
  final int turns;

  @override
  State<_CornerEditorScreen> createState() => _CornerEditorScreenState();
}

class _CornerEditorScreenState extends State<_CornerEditorScreen> {
  late int _turns = widget.turns % 4;
  late Quad _quad = turnQuad(widget.detected ?? Quad.fullFrame, _turns);
  late bool _nothingFound = widget.detected == null;
  bool _detecting = false;

  /// The picture's width ÷ height as shown, after the turns.
  double get _aspect =>
      _turns.isOdd ? 1 / widget.aspectRatio : widget.aspectRatio;

  Future<void> _auto() async {
    setState(() => _detecting = true);
    final found = await widget.redetect();
    if (!mounted) {
      return;
    }
    setState(() {
      _detecting = false;
      _nothingFound = found == null;
      if (found != null) {
        _quad = turnQuad(found, _turns);
      }
    });
  }

  /// A quarter turn clockwise; the corners turn with the picture.
  void _rotate() => setState(() {
    _turns = (_turns + 1) % 4;
    _quad = turnQuad(_quad);
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final proper = _quad.isProper();
    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(context.l10n.cornerTitle),
        ),
        actions: [
          TextButton.icon(
            onPressed: _detecting ? null : _auto,
            icon: const Icon(Icons.auto_fix_high_outlined),
            label: Text(context.l10n.cornerAuto),
          ),
          TextButton(
            onPressed: () => setState(() {
              _turns = 0;
              _quad = Quad.fullFrame;
            }),
            child: Text(context.l10n.commonReset),
          ),
          const SizedBox(width: DokkiSpace.sm),
        ],
      ),
      // Off the navigation bar at the foot, and the handles clear of the
      // back-gesture strips on the sides: a corner dragged from the edge
      // must move the corner, not close the editor.
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: dragSurfacePadding(context),
                child: CornerEditor(
                  bytes: widget.bytes,
                  aspectRatio: _aspect,
                  quarterTurns: _turns,
                  quad: _quad,
                  onChanged: (q) => setState(() => _quad = q),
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
                  Center(
                    child: FrameAction(
                      icon: Icons.rotate_90_degrees_cw_rounded,
                      label: context.l10n.editToolRotate,
                      onTap: _rotate,
                    ),
                  ),
                  const SizedBox(height: DokkiSpace.sm),
                  Text(
                    !proper
                        ? context.l10n.cornerNotConvex
                        : _nothingFound
                        ? context.l10n.cornerNothingFound
                        : context.l10n.cornerDrag,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(
                      color: proper ? scheme.onSurfaceVariant : scheme.error,
                    ),
                  ),
                  const SizedBox(height: DokkiSpace.md),
                  FilledButton.icon(
                    onPressed: proper && !_detecting
                        ? () => Navigator.of(
                            context,
                          ).pop(CornerResult(turns: _turns, quad: _quad))
                        : null,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(context.l10n.commonDone),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Preview + draggable quad. Corners are normalised (0..1) throughout;
/// the widget only converts for hit-testing and painting.
class CornerEditor extends StatefulWidget {
  const CornerEditor({
    required this.bytes,
    required this.aspectRatio,
    required this.quad,
    required this.onChanged,
    this.quarterTurns = 0,
    super.key,
  });

  final Uint8List bytes;

  /// The picture's width ÷ height as shown, after [quarterTurns].
  final double aspectRatio;

  /// Quarter turns clockwise the picture is shown at; [quad] is in that
  /// turned frame.
  final int quarterTurns;
  final Quad quad;
  final ValueChanged<Quad> onChanged;

  /// How close (logical px) a touch must land to grab a corner.
  static const grabRadius = 36.0;

  /// A corner this close to the frame edge snaps onto it.
  static const snapDistance = 10.0;

  /// The image's rectangle inside [box]: contain-fitted at [aspect].
  static Rect imageRect(Size box, double aspect) {
    if (box.isEmpty) {
      return Rect.zero;
    }
    final w = math.min(box.width, box.height * aspect);
    final h = w / aspect;
    return Rect.fromLTWH((box.width - w) / 2, (box.height - h) / 2, w, h);
  }

  @override
  State<CornerEditor> createState() => _CornerEditorState();
}

class _CornerEditorState extends State<CornerEditor> {
  int? _dragging;

  /// Where the finger landed relative to the corner it grabbed: the
  /// corner follows the finger at that offset instead of jumping under
  /// it, so the user can keep the corner in view while dragging.
  Offset _grabOffset = Offset.zero;

  Offset _toPixels(PointN p, Rect rect) =>
      Offset(rect.left + p.x * rect.width, rect.top + p.y * rect.height);

  PointN _toNormalised(Offset px, Rect rect) {
    var x = px.dx;
    var y = px.dy;
    if ((x - rect.left).abs() < CornerEditor.snapDistance) {
      x = rect.left;
    }
    if ((rect.right - x).abs() < CornerEditor.snapDistance) {
      x = rect.right;
    }
    if ((y - rect.top).abs() < CornerEditor.snapDistance) {
      y = rect.top;
    }
    if ((rect.bottom - y).abs() < CornerEditor.snapDistance) {
      y = rect.bottom;
    }
    return PointN(
      ((x - rect.left) / rect.width).clamp(0.0, 1.0),
      ((y - rect.top) / rect.height).clamp(0.0, 1.0),
    );
  }

  void _start(Offset at, Rect rect) {
    var best = -1;
    var bestDist = CornerEditor.grabRadius;
    final corners = widget.quad.corners;
    for (var i = 0; i < 4; i++) {
      final d = (_toPixels(corners[i], rect) - at).distance;
      if (d < bestDist) {
        bestDist = d;
        best = i;
      }
    }
    setState(() {
      _dragging = best < 0 ? null : best;
      _grabOffset = best < 0
          ? Offset.zero
          : _toPixels(corners[best], rect) - at;
    });
  }

  void _move(Offset at, Rect rect) {
    final i = _dragging;
    if (i == null) {
      return;
    }
    final corners = [...widget.quad.corners];
    corners[i] = _toNormalised(at + _grabOffset, rect);
    widget.onChanged(Quad(corners[0], corners[1], corners[2], corners[3]));
  }

  void _end() => setState(() => _dragging = null);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final box = constraints.biggest;
        final rect = CornerEditor.imageRect(box, widget.aspectRatio);
        final active = _dragging;
        final activePx = active == null
            ? null
            : _toPixels(widget.quad.corners[active], rect);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          dragStartBehavior: DragStartBehavior.down,
          onPanStart: (d) => _start(d.localPosition, rect),
          onPanUpdate: (d) => _move(d.localPosition, rect),
          onPanEnd: (_) => _end(),
          onPanCancel: _end,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fromRect(
                rect: rect,
                child: RotatedBox(
                  quarterTurns: widget.quarterTurns,
                  child: Image.memory(
                    widget.bytes,
                    fit: BoxFit.fill,
                    gaplessPlayback: true,
                  ),
                ),
              ),
              CustomPaint(
                painter: _QuadPainter(
                  quad: widget.quad,
                  rect: rect,
                  active: active,
                  edge: widget.quad.isProper() ? scheme.tertiary : scheme.error,
                  handleFill: scheme.surface,
                  scrim: scheme.scrim.withValues(alpha: 0.45),
                ),
              ),
              // A loupe over the corner being dragged, held above the
              // finger so the edge under it stays visible.
              if (activePx != null) _Loupe(target: activePx, box: box),
            ],
          ),
        );
      },
    );
  }
}

class _Loupe extends StatelessWidget {
  const _Loupe({required this.target, required this.box});

  final Offset target;
  final Size box;

  static const size = 104.0;
  static const lift = 84.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Centre the loupe above the target, kept inside the box; the focal
    // offset then points it back at the corner wherever it ended up.
    final cx = target.dx.clamp(
      size / 2,
      math.max(size / 2, box.width - size / 2),
    );
    final cy = (target.dy - lift).clamp(
      size / 2,
      math.max(size / 2, box.height - size / 2),
    );
    return Positioned(
      left: cx - size / 2,
      top: cy - size / 2,
      child: IgnorePointer(
        child: RawMagnifier(
          size: const Size(size, size),
          magnificationScale: 2.5,
          focalPointOffset: Offset(target.dx - cx, target.dy - cy),
          decoration: MagnifierDecoration(
            shape: CircleBorder(
              side: BorderSide(color: scheme.tertiary, width: 2),
            ),
            shadows: const [BoxShadow(blurRadius: 8, color: Color(0x40000000))],
          ),
          child: Center(
            child: Icon(Icons.add, size: 16, color: scheme.tertiary),
          ),
        ),
      ),
    );
  }
}

class _QuadPainter extends CustomPainter {
  const _QuadPainter({
    required this.quad,
    required this.rect,
    required this.active,
    required this.edge,
    required this.handleFill,
    required this.scrim,
  });

  final Quad quad;
  final Rect rect;
  final int? active;
  final Color edge;
  final Color handleFill;
  final Color scrim;

  @override
  void paint(Canvas canvas, Size size) {
    if (rect.isEmpty) {
      return;
    }
    final points = [
      for (final p in quad.corners)
        Offset(rect.left + p.x * rect.width, rect.top + p.y * rect.height),
    ];
    final quadPath = Path()..addPolygon(points, true);
    // Dim everything outside the quad (even-odd: frame minus quad).
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(rect)
      ..addPath(quadPath, Offset.zero);
    final stroke = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final ring = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final fill = Paint()..color = handleFill;
    canvas
      ..drawPath(outside, Paint()..color = scrim)
      ..drawPath(quadPath, stroke);
    for (var i = 0; i < 4; i++) {
      // The dragged corner is an open ring so the loupe above it shows
      // the edge under the finger, not a white disc.
      if (i == active) {
        canvas.drawCircle(points[i], 14, ring);
        continue;
      }
      canvas
        ..drawCircle(points[i], 10, fill)
        ..drawCircle(points[i], 10, ring);
    }
  }

  @override
  bool shouldRepaint(_QuadPainter old) =>
      old.quad != quad ||
      old.rect != rect ||
      old.active != active ||
      old.edge != edge;
}
