/// One picture of a copy, as it will leave (2026-12-28): the vault's own
/// pictures where they go on it, and the marks drawn over them by the code
/// that also draws them into the file.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/copy_marks.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/thumbnail_image.dart';
import '../../l10n/l10n.dart';

/// What the marks are drawn with. Whoever makes one lets go of it.
final class MarkArts {
  const MarkArts({this.stamp, this.across, this.strip});

  final StampArt? stamp;
  final AcrossArt? across;
  final StripArt? strip;
}

/// [picture] with [marks] on it, filling the space it is given: that space
/// has to have the picture's shape.
class CopyPage extends StatelessWidget {
  const CopyPage({
    required this.picture,
    required this.type,
    this.marks = const [],
    this.arts = const MarkArts(),
    this.size = ThumbnailSizeClass.l,
    super.key,
  });

  final CopyPicture picture;
  final EntryType type;

  /// In the order they are drawn, all of them for this picture.
  final List<CopyMark> marks;
  final MarkArts arts;
  final ThumbnailSizeClass size;

  @override
  Widget build(BuildContext context) {
    final sheet = picture.sheet;
    return ColoredBox(
      color: Colors.white,
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          fit: StackFit.expand,
          children: [
            for (final (i, source) in picture.sources.indexed)
              if (sheet == null)
                _picture(source.id, BoxFit.fill)
              else
                Positioned.fromRect(
                  rect: _on(box.biggest, sheet, sheet.cells[i].frame),
                  child: _picture(
                    source.id,
                    sheet.cells[i].fit == FitMode.cover
                        ? BoxFit.cover
                        : BoxFit.contain,
                  ),
                ),
            RepaintBoundary(
              child: CustomPaint(painter: _MarksPainter(marks, arts)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _picture(VersionId id, BoxFit fit) => ThumbnailImage(
    versionId: id,
    size: size,
    standIn: ThumbnailSizeClass.m,
    type: type,
    fit: fit,
  );

  static Rect _on(Size size, SheetSpec sheet, RectMm area) => Rect.fromLTWH(
    area.left / sheet.widthMm * size.width,
    area.top / sheet.heightMm * size.height,
    area.width / sheet.widthMm * size.width,
    area.height / sheet.heightMm * size.height,
  );
}

class _MarksPainter extends CustomPainter {
  const _MarksPainter(this.marks, this.arts);

  final List<CopyMark> marks;
  final MarkArts arts;

  @override
  void paint(Canvas canvas, Size size) {
    for (final mark in marks) {
      switch (mark) {
        case CoverMark(:final area):
          canvas.drawRect(
            Rect.fromLTRB(
              area.left * size.width,
              area.top * size.height,
              area.right * size.width,
              area.bottom * size.height,
            ),
            Paint()..color = markCover,
          );
        case AcrossMark():
          arts.across?.paint(canvas, size);
        case StripMark():
          if (arts.strip case final strip?) {
            strip.paint(canvas, strip.boxOf(mark, size));
          }
        case StampMark():
          if (arts.stamp case final stamp?) {
            stamp.paint(canvas, stamp.boxOf(mark, size));
          }
      }
    }
  }

  @override
  bool shouldRepaint(_MarksPainter old) =>
      !listEquals(old.marks, marks) ||
      old.arts.stamp != arts.stamp ||
      old.arts.across != arts.across ||
      old.arts.strip != arts.strip;
}

/// What a finger does to the stamp on a picture: moves it, pulls it larger
/// or smaller by its corner, takes it off this one page.
///
/// It lies over the whole space around the picture too: the corner of a
/// stamp at the very edge can still be held.
class StampHandle extends StatefulWidget {
  const StampHandle({
    required this.page,
    required this.mark,
    required this.art,
    required this.framed,
    required this.onChanged,
    required this.onRemove,
    this.onTouched,
    super.key,
  });

  /// Where the picture is in the space this fills.
  final Rect page;
  final StampMark mark;
  final StampArt art;

  /// It has its frame, corner and × on: the tool is open.
  final bool framed;
  final ValueChanged<StampMark> onChanged;
  final VoidCallback onRemove;

  /// A finger was put on it.
  final VoidCallback? onTouched;

  /// The smallest and largest it gets, as shares of the picture's width.
  static const least = 0.12;
  static const most = 0.9;

  @override
  State<StampHandle> createState() => _StampHandleState();
}

class _StampHandleState extends State<StampHandle> {
  /// The finger at it, where it landed, and the stamp as it was then.
  int? _finger;
  Offset _from = Offset.zero;
  late StampMark _was;
  bool _pulls = false;

  static const _reach = 24.0;

  void _down(PointerDownEvent event, {required bool pulls}) {
    if (_finger != null) {
      return;
    }
    _finger = event.pointer;
    _from = event.position;
    _was = widget.mark;
    _pulls = pulls;
    HapticFeedback.selectionClick().ignore();
    widget.onTouched?.call();
  }

  /// How high the stamp is for its width, both as shares of the picture.
  double get _ratio =>
      widget.art.ratio * widget.page.width / widget.page.height;

  void _move(PointerMoveEvent event) {
    final size = widget.page.size;
    if (event.pointer != _finger || size.isEmpty) {
      return;
    }
    final way = event.position - _from;
    final ratio = _ratio;
    if (_pulls) {
      // By whichever way the finger went further; the top-left corner
      // stays, and the rest stays on the picture.
      final wide = way.dx / size.width;
      final high = way.dy / size.height / ratio;
      final most = [
        StampHandle.most,
        1 - _was.left,
        (1 - _was.top) / ratio,
      ].reduce(math.min);
      final width = (_was.width + (wide.abs() > high.abs() ? wide : high))
          .clamp(math.min(StampHandle.least, most), most)
          .toDouble();
      widget.onChanged(_was.at(_was.left, _was.top, width: width));
      return;
    }
    widget.onChanged(
      _was.at(
        _within(_was.left + way.dx / size.width, _was.width),
        _within(_was.top + way.dy / size.height, _was.width * ratio),
      ),
    );
  }

  static double _within(double at, double size) =>
      at.clamp(0, math.max<double>(0, 1 - size)).toDouble();

  void _up(PointerEvent event) {
    if (event.pointer == _finger) {
      _finger = null;
    }
  }

  /// Takes the finger from the pages, which would turn under it.
  Widget _grip({required bool pulls, Widget? child}) => RawGestureDetector(
    behavior: HitTestBehavior.opaque,
    gestures: {
      EagerGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
            EagerGestureRecognizer.new,
            (_) {},
          ),
    },
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) => _down(event, pulls: pulls),
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: child,
    ),
  );

  /// For those who cannot drag.
  void _nudge(double down) => widget.onChanged(
    widget.mark.at(
      widget.mark.left,
      _within(widget.mark.top + down, widget.mark.width * _ratio),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final box = widget.art
        .boxOf(widget.mark, widget.page.size)
        .shift(widget.page.topLeft)
        .inflate(6);
    Widget knob(Offset at, Widget child) => Positioned(
      left: at.dx - _reach,
      top: at.dy - _reach,
      width: 2 * _reach,
      height: 2 * _reach,
      child: ExcludeSemantics(child: child),
    );
    return Stack(
      children: [
        Positioned.fromRect(
          rect: box,
          child: Semantics(
            label: l.copyStamp,
            hint: l.copyStampHint,
            customSemanticsActions: {
              CustomSemanticsAction(label: l.copyStampUp): () => _nudge(-0.05),
              CustomSemanticsAction(label: l.copyStampDown): () => _nudge(0.05),
              CustomSemanticsAction(label: l.copyStampOff): widget.onRemove,
            },
            child: _grip(
              pulls: false,
              child: AnimatedOpacity(
                duration: DokkiDuration.fast,
                opacity: widget.framed ? 1 : 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: DokkiColors.sky, width: 1.5),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.framed) ...[
          knob(
            box.bottomRight,
            _grip(pulls: true, child: const _Knob(Icons.open_in_full_rounded)),
          ),
          knob(
            box.topLeft,
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onRemove,
              child: const _Knob(Icons.close_rounded),
            ),
          ),
        ],
      ],
    );
  }
}

/// A small round handle in the middle of what a finger can hit.
class _Knob extends StatelessWidget {
  const _Knob(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(
        color: DokkiColors.sky,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 4)],
      ),
      // The arrows' own way is up to the right; the corner goes down.
      child: Transform.flip(
        flipX: icon == Icons.open_in_full_rounded,
        child: Icon(icon, size: 15, color: DokkiColors.ink),
      ),
    ),
  );
}
