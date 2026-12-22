/// The crop editor: a rectangle over the preview, dragged by its corners
/// or moved whole, with the shapes these documents are actually asked
/// for — a passport photo at 35 × 45, a signature box at 35 × 15 — so a
/// crop matches the size it will be printed at. Rotate and Straighten
/// sit in the same screen (2026-12-22: one tool for the frame, like
/// Instagram's); Cancel drops all of it. What leaves here becomes a
/// `RotateOp` and a `CropOp`; the pixels never do.
///
/// [CropEditor] is the pure widget (preview bytes in, rect out) so it can
/// be tested without the vault graph; [showCropEditor] wraps it in a
/// full-screen route.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/material.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/insets.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';

/// A shape the crop can be locked to. `null` [aspectRatio] is "Free".
final class CropShape {
  const CropShape(this.label, this.aspectRatio, {this.hint, this.kind});

  final String label;
  final double? aspectRatio;
  final String? hint;

  /// The kind of item this size is for (a signature box → a signature),
  /// when it says.
  final EntryType? kind;
}

/// What the crop screen hands back: quarter turns clockwise, then the
/// crop in the turned picture's frame ([rect] covers it all when
/// untouched). [straighten]: the user asked to set the page's corners
/// next, after the turns.
final class CropResult {
  const CropResult({
    required this.turns,
    required this.rect,
    this.shape,
    this.straighten = false,
  });

  final int turns;
  final RectN rect;

  /// The shape the crop was locked to, if any.
  final CropShape? shape;
  final bool straighten;

  /// Nothing to apply: no turn, and the whole picture.
  bool get isNoop => turns == 0 && rect == const RectN(0, 0, 1, 1);
}

/// Opens the editor on [bytes] (the preview as the user sees it, pending
/// edits included). [shapes] are offered as chips, [initialShape] is
/// selected to begin with. With [offerStraighten], a Straighten button
/// hands over to the corner editor. Resolves to what to apply, or null
/// when dismissed.
Future<CropResult?> showCropEditor(
  BuildContext context, {
  required Uint8List bytes,
  required double aspectRatio,
  required List<CropShape> shapes,
  CropShape? initialShape,
  bool offerStraighten = false,
}) => Navigator.of(context).push<CropResult>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _CropEditorScreen(
      bytes: bytes,
      aspectRatio: aspectRatio,
      shapes: shapes,
      initialShape: initialShape,
      offerStraighten: offerStraighten,
    ),
  ),
);

class _CropEditorScreen extends StatefulWidget {
  const _CropEditorScreen({
    required this.bytes,
    required this.aspectRatio,
    required this.shapes,
    required this.initialShape,
    required this.offerStraighten,
  });

  final Uint8List bytes;
  final double aspectRatio;
  final List<CropShape> shapes;
  final CropShape? initialShape;
  final bool offerStraighten;

  @override
  State<_CropEditorScreen> createState() => _CropEditorScreenState();
}

class _CropEditorScreenState extends State<_CropEditorScreen> {
  late CropShape? _shape = widget.initialShape;
  int _turns = 0;

  /// The picture's width ÷ height as shown, after the turns.
  double get _aspect =>
      _turns.isOdd ? 1 / widget.aspectRatio : widget.aspectRatio;

  late RectN _rect = CropEditor.fit(
    widget.initialShape?.aspectRatio,
    widget.aspectRatio,
  );

  void _pick(CropShape? shape) {
    setState(() {
      _shape = shape;
      _rect = CropEditor.fit(shape?.aspectRatio, _aspect);
    });
  }

  /// A quarter turn clockwise; the crop starts again in the new frame.
  void _rotate() {
    setState(() {
      _turns = (_turns + 1) % 4;
      _rect = CropEditor.fit(_shape?.aspectRatio, _aspect);
    });
  }

  void _reset() {
    setState(() {
      _turns = 0;
      _rect = CropEditor.fit(_shape?.aspectRatio, _aspect);
    });
  }

  void _done({bool straighten = false}) => Navigator.of(context).pop(
    CropResult(
      turns: _turns,
      rect: straighten ? const RectN(0, 0, 1, 1) : _rect,
      shape: straighten ? null : _shape,
      straighten: straighten,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final shape = _shape;
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.editToolCrop),
        actions: [
          TextButton(onPressed: _reset, child: Text(l.commonReset)),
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
                child: CropEditor(
                  bytes: widget.bytes,
                  aspectRatio: _aspect,
                  quarterTurns: _turns,
                  rect: _rect,
                  lockedAspect: shape?.aspectRatio,
                  onChanged: (r) => setState(() => _rect = r),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DokkiSpace.lg,
                0,
                DokkiSpace.lg,
                DokkiSpace.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The frame's other tools, big and at the thumb.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FrameAction(
                        icon: Icons.rotate_90_degrees_cw_rounded,
                        label: l.editToolRotate,
                        onTap: _rotate,
                      ),
                      if (widget.offerStraighten) ...[
                        const SizedBox(width: DokkiSpace.xl),
                        FrameAction(
                          icon: Icons.document_scanner_outlined,
                          label: l.editToolStraighten,
                          onTap: () => _done(straighten: true),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: DokkiSpace.md),
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.shapes.length + 1,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: DokkiSpace.xs),
                      itemBuilder: (context, i) {
                        if (i == 0) {
                          return ChoiceChip(
                            label: Text(context.l10n.cropFree),
                            selected: shape == null,
                            onSelected: (_) => _pick(null),
                          );
                        }
                        final option = widget.shapes[i - 1];
                        return ChoiceChip(
                          label: Text(option.label),
                          selected: identical(shape, option),
                          onSelected: (_) => _pick(option),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: DokkiSpace.sm),
                  Text(
                    shape?.hint ??
                        (shape == null ? context.l10n.cropHint : shape.label),
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: DokkiSpace.md),
                  FilledButton.icon(
                    onPressed: _done,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l.commonDone),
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

/// Preview + draggable crop rectangle. The rect is normalised (0..1) in
/// the image's own frame throughout; the widget only converts for
/// hit-testing and painting.
class CropEditor extends StatefulWidget {
  const CropEditor({
    required this.bytes,
    required this.aspectRatio,
    required this.rect,
    required this.onChanged,
    this.lockedAspect,
    this.quarterTurns = 0,
    super.key,
  });

  final Uint8List bytes;

  /// The picture's width ÷ height as shown (after [quarterTurns]), so a
  /// locked crop aspect can be held in pixels rather than in normalised
  /// space.
  final double aspectRatio;

  /// Quarter turns clockwise the picture is shown at; [rect] is in that
  /// turned frame.
  final int quarterTurns;
  final RectN rect;

  /// Width ÷ height the crop must keep, in pixels; `null` = free.
  final double? lockedAspect;
  final ValueChanged<RectN> onChanged;

  /// How close (logical px) a touch must land to grab a corner.
  static const grabRadius = 40.0;

  /// The smallest crop, as a fraction of the shorter edge — below this a
  /// drag has nothing left to grab.
  static const minSide = 0.08;

  /// The image's rectangle inside [box]: contain-fitted at [aspect].
  static Rect imageRect(Size box, double aspect) {
    if (box.isEmpty) {
      return Rect.zero;
    }
    final w = math.min(box.width, box.height * aspect);
    return Rect.fromLTWH(
      (box.width - w) / 2,
      (box.height - w / aspect) / 2,
      w,
      w / aspect,
    );
  }

  /// The largest centred rect of [crop] (w÷h in pixels) inside an image
  /// of [imageAspect]; the whole frame when [crop] is null.
  static RectN fit(double? crop, double imageAspect) {
    if (crop == null) {
      return const RectN(0, 0, 1, 1);
    }
    // Normalised height for a full-width crop of this pixel aspect.
    final h = imageAspect / crop;
    if (h <= 1) {
      return RectN(0, (1 - h) / 2, 1, (1 + h) / 2);
    }
    final w = 1 / h;
    return RectN((1 - w) / 2, 0, (1 + w) / 2, 1);
  }

  @override
  State<CropEditor> createState() => _CropEditorState();
}

/// Which handle a drag grabbed; [move] slides the whole rectangle.
enum _Grab { topLeft, topRight, bottomLeft, bottomRight, move }

class _CropEditorState extends State<CropEditor> {
  _Grab? _grab;
  Offset _last = Offset.zero;

  RectN get _rect => widget.rect;

  void _down(Offset local, Rect image) {
    if (image.isEmpty) {
      return;
    }
    Offset at(double nx, double ny) =>
        Offset(image.left + nx * image.width, image.top + ny * image.height);
    final corners = {
      _Grab.topLeft: at(_rect.left, _rect.top),
      _Grab.topRight: at(_rect.right, _rect.top),
      _Grab.bottomLeft: at(_rect.left, _rect.bottom),
      _Grab.bottomRight: at(_rect.right, _rect.bottom),
    };
    var best = _Grab.move;
    var bestDistance = CropEditor.grabRadius;
    for (final entry in corners.entries) {
      final distance = (entry.value - local).distance;
      if (distance <= bestDistance) {
        best = entry.key;
        bestDistance = distance;
      }
    }
    _grab = best;
    _last = local;
  }

  void _update(Offset local, Rect image) {
    final grab = _grab;
    if (grab == null || image.isEmpty) {
      return;
    }
    final dx = (local.dx - _last.dx) / image.width;
    final dy = (local.dy - _last.dy) / image.height;
    _last = local;
    widget.onChanged(
      grab == _Grab.move ? _moved(dx, dy) : _resized(grab, local, image),
    );
  }

  RectN _moved(double dx, double dy) {
    final w = _rect.width;
    final h = _rect.height;
    final left = (_rect.left + dx).clamp(0.0, 1 - w);
    final top = (_rect.top + dy).clamp(0.0, 1 - h);
    return RectN(left, top, left + w, top + h);
  }

  /// The dragged corner follows the finger; the opposite one stays put.
  /// With a locked aspect the height follows the width, and the corner
  /// is pulled back until the whole rectangle is inside the frame.
  RectN _resized(_Grab grab, Offset local, Rect image) {
    final right = grab == _Grab.topRight || grab == _Grab.bottomRight;
    final bottom = grab == _Grab.bottomLeft || grab == _Grab.bottomRight;
    final anchorX = right ? _rect.left : _rect.right;
    final anchorY = bottom ? _rect.top : _rect.bottom;
    var x = ((local.dx - image.left) / image.width).clamp(0.0, 1.0);
    var y = ((local.dy - image.top) / image.height).clamp(0.0, 1.0);

    final aspect = widget.lockedAspect;
    if (aspect != null) {
      // Normalised height per unit width for this pixel aspect.
      final ratio = widget.aspectRatio / aspect;
      var w = (x - anchorX).abs();
      var h = w * ratio;
      // Shrink to whatever still fits towards the dragged corner.
      final roomX = right ? 1 - anchorX : anchorX;
      final roomY = bottom ? 1 - anchorY : anchorY;
      w = math.min(w, roomX);
      h = math.min(w * ratio, roomY);
      w = h / ratio;
      w = math.max(w, CropEditor.minSide);
      h = w * ratio;
      x = right ? anchorX + w : anchorX - w;
      y = bottom ? anchorY + h : anchorY - h;
    } else {
      if ((x - anchorX).abs() < CropEditor.minSide) {
        x = right ? anchorX + CropEditor.minSide : anchorX - CropEditor.minSide;
      }
      if ((y - anchorY).abs() < CropEditor.minSide) {
        y = bottom
            ? anchorY + CropEditor.minSide
            : anchorY - CropEditor.minSide;
      }
      x = x.clamp(0.0, 1.0);
      y = y.clamp(0.0, 1.0);
    }
    return RectN(
      math.min(anchorX, x),
      math.min(anchorY, y),
      math.max(anchorX, x),
      math.max(anchorY, y),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final box = constraints.biggest;
        final image = CropEditor.imageRect(box, widget.aspectRatio);
        return GestureDetector(
          dragStartBehavior: DragStartBehavior.down,
          onPanDown: (d) => _down(d.localPosition, image),
          onPanUpdate: (d) => _update(d.localPosition, image),
          onPanEnd: (_) => _grab = null,
          onPanCancel: () => _grab = null,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: AspectRatio(
                  aspectRatio: widget.aspectRatio,
                  child: RotatedBox(
                    quarterTurns: widget.quarterTurns,
                    child: Image.memory(
                      widget.bytes,
                      fit: BoxFit.fill,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
              ),
              CustomPaint(
                painter: _CropPainter(
                  rect: _rect,
                  aspectRatio: widget.aspectRatio,
                  color: scheme.primary,
                  scrim: scheme.scrim,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CropPainter extends CustomPainter {
  const _CropPainter({
    required this.rect,
    required this.aspectRatio,
    required this.color,
    required this.scrim,
  });

  final RectN rect;
  final double aspectRatio;
  final Color color;
  final Color scrim;

  @override
  void paint(Canvas canvas, Size size) {
    final image = CropEditor.imageRect(size, aspectRatio);
    if (image.isEmpty) {
      return;
    }
    final crop = Rect.fromLTRB(
      image.left + rect.left * image.width,
      image.top + rect.top * image.height,
      image.left + rect.right * image.width,
      image.top + rect.bottom * image.height,
    );
    // Everything outside the crop dims.
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(image),
        Path()..addRect(crop),
      ),
      Paint()..color = scrim.withValues(alpha: 0.55),
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color;
    canvas.drawRect(crop, line);
    // Thirds, the usual framing guide.
    final thin = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: 0.4);
    for (var i = 1; i < 3; i++) {
      final x = crop.left + crop.width * i / 3;
      final y = crop.top + crop.height * i / 3;
      canvas
        ..drawLine(Offset(x, crop.top), Offset(x, crop.bottom), thin)
        ..drawLine(Offset(crop.left, y), Offset(crop.right, y), thin);
    }
    final handle = Paint()..color = color;
    final pip = Paint()..color = Colors.white;
    for (final corner in [
      crop.topLeft,
      crop.topRight,
      crop.bottomLeft,
      crop.bottomRight,
    ]) {
      canvas
        ..drawCircle(corner, 9, handle)
        ..drawCircle(corner, 4, pip);
    }
  }

  @override
  bool shouldRepaint(_CropPainter old) =>
      old.rect != rect || old.aspectRatio != aspectRatio || old.color != color;
}

/// One of the frame's tools in the crop and corner screens: a big round
/// button with its name under it — thumb-sized, as in a photo editor.
class FrameAction extends StatelessWidget {
  const FrameAction({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DokkiSpace.sm,
            vertical: DokkiSpace.xs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: 56,
                  child: Icon(icon, size: 26, color: scheme.onSurface),
                ),
              ),
              const SizedBox(height: DokkiSpace.xs),
              Text(label, style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}
