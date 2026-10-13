/// The crop editor: a rectangle over the preview, dragged by its corners
/// or moved whole, with the shapes these documents are actually asked
/// for — a passport photo at 35 × 45, a signature box at 35 × 15 — so a
/// crop matches the size it will be printed at. The rectangle that
/// leaves here becomes a `CropOp`; the pixels never do.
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

import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';

/// A shape the crop can be locked to. `null` [aspectRatio] is "Free".
final class CropShape {
  const CropShape(this.label, this.aspectRatio, {this.hint});

  final String label;
  final double? aspectRatio;
  final String? hint;
}

/// Opens the editor on [bytes] (the preview as the user sees it, pending
/// edits included). [shapes] are offered as chips, [initialShape] is
/// selected to begin with. Resolves to the crop to apply, or null when
/// dismissed.
Future<RectN?> showCropEditor(
  BuildContext context, {
  required Uint8List bytes,
  required double aspectRatio,
  required List<CropShape> shapes,
  CropShape? initialShape,
}) => Navigator.of(context).push<RectN>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _CropEditorScreen(
      bytes: bytes,
      aspectRatio: aspectRatio,
      shapes: shapes,
      initialShape: initialShape,
    ),
  ),
);

class _CropEditorScreen extends StatefulWidget {
  const _CropEditorScreen({
    required this.bytes,
    required this.aspectRatio,
    required this.shapes,
    required this.initialShape,
  });

  final Uint8List bytes;
  final double aspectRatio;
  final List<CropShape> shapes;
  final CropShape? initialShape;

  @override
  State<_CropEditorScreen> createState() => _CropEditorScreenState();
}

class _CropEditorScreenState extends State<_CropEditorScreen> {
  late CropShape? _shape = widget.initialShape;
  late RectN _rect = CropEditor.fit(
    widget.initialShape?.aspectRatio,
    widget.aspectRatio,
  );

  void _pick(CropShape? shape) {
    setState(() {
      _shape = shape;
      _rect = CropEditor.fit(shape?.aspectRatio, widget.aspectRatio);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final shape = _shape;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.editToolCrop),
        actions: [
          TextButton(
            onPressed: () => _pick(_shape),
            child: Text(context.l10n.commonReset),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(DokkiSpace.lg),
              child: CropEditor(
                bytes: widget.bytes,
                aspectRatio: widget.aspectRatio,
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
                  onPressed: () => Navigator.of(context).pop(_rect),
                  icon: const Icon(Icons.crop),
                  label: Text(context.l10n.editToolCrop),
                ),
              ],
            ),
          ),
        ],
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
    super.key,
  });

  final Uint8List bytes;

  /// The image's own width ÷ height, so a locked crop aspect can be held
  /// in pixels rather than in normalised space.
  final double aspectRatio;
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
                  child: Image.memory(
                    widget.bytes,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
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
