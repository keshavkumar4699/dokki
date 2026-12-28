/// Hides details on a copy (2026-12-28): the first eight digits of an
/// Aadhaar number, an account number, an address. A finger drawn over them
/// leaves a solid bar; two fingers zoom in on small print.
///
/// What leaves here are places. The bars go into the pixels of the file
/// that leaves, so what is under one is not in that file at all; the paper
/// in the vault keeps everything.
///
/// [CoverCanvas] is the pure widget, so it can be tested without the
/// vault; [showCoverEditor] wraps it in a full-screen route.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/copy_marks.dart';
import '../../core_ui/insets.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../entry_detail/corner_editor.dart' show CornerEditor;
import '../entry_detail/loupe.dart';
import 'copy_page.dart';

/// The bars on every picture, by [CopyPictureKey.key].
typedef Covers = Map<VersionId, List<RectN>>;

extension CopyPictureKey on CopyPicture {
  /// What stays the same about a picture when papers are added or put in
  /// another order.
  VersionId get key => sources.first.id;
}

/// Opens the editor on [pictures] at [index], with the [covers] there are.
/// Resolves to all of them, or `null` when dismissed.
Future<Covers?> showCoverEditor(
  BuildContext context, {
  required List<CopyPicture> pictures,
  required List<EntryType> types,
  required Covers covers,
  int index = 0,
}) => Navigator.of(context, rootNavigator: true).push<Covers>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _CoverEditorScreen(
      pictures: pictures,
      types: types,
      covers: covers,
      index: index,
    ),
  ),
);

class _CoverEditorScreen extends StatefulWidget {
  const _CoverEditorScreen({
    required this.pictures,
    required this.types,
    required this.covers,
    required this.index,
  });

  final List<CopyPicture> pictures;
  final List<EntryType> types;
  final Covers covers;
  final int index;

  @override
  State<_CoverEditorScreen> createState() => _CoverEditorScreenState();
}

class _CoverEditorScreenState extends State<_CoverEditorScreen> {
  late int _index = widget.index;
  late Covers _covers = widget.covers;

  /// What Undo goes back to, and on which picture that was.
  final List<(int, Covers)> _past = [];

  /// The bar that can be moved, resized and removed.
  int? _picked;

  VersionId get _key => widget.pictures[_index].key;
  List<RectN> get _here => _covers[_key] ?? const [];

  /// The bars as a finger moves one of them; [keep] once it lets go.
  void _change(List<RectN> next, {required bool keep}) => setState(() {
    if (keep) {
      _past.add((_index, _settled));
    }
    _covers = {..._covers, _key: next};
    if (keep) {
      _settled = _covers;
    }
  });

  /// The bars at the last time no finger was on them.
  late Covers _settled = widget.covers;

  void _undo() => setState(() {
    final (index, covers) = _past.removeLast();
    _index = index;
    _covers = _settled = covers;
    _picked = null;
  });

  void _remove() {
    final picked = _picked;
    if (picked != null) {
      _change([..._here]..removeAt(picked), keep: true);
      setState(() => _picked = null);
    }
  }

  void _turn(int by) => setState(() {
    _index += by;
    _picked = null;
  });

  Future<void> _leave() async {
    if (_past.isNotEmpty) {
      final l = context.l10n;
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => QuestionDialog(
          title: l.editDiscardTitle,
          message: l.copyHideDiscard,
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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final picture = widget.pictures[_index];
    final total = widget.pictures.length;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _leave();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: FittedBox(fit: BoxFit.scaleDown, child: Text(l.copyHideTitle)),
          actions: [
            IconButton(
              tooltip: l.editUndo,
              onPressed: _past.isEmpty ? null : _undo,
              icon: const Icon(Icons.undo_rounded),
            ),
            IconButton(
              tooltip: l.copyHideRemove,
              onPressed: _picked == null ? null : _remove,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
            const SizedBox(width: DokkiSpace.xs),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: CoverCanvas(
                  key: ValueKey(_key),
                  aspectRatio: picture.aspect,
                  padding: dragSurfacePadding(context),
                  covers: _here,
                  picked: _picked,
                  onPick: (i) => setState(() => _picked = i),
                  onChanged: _change,
                  child: CopyPage(picture: picture, type: widget.types[_index]),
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
                    if (total > 1)
                      PageTurner(index: _index, total: total, onTurn: _turn),
                    Text(
                      l.copyHideHint,
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: DokkiSpace.md),
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).pop(_covers),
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

/// "‹ Page 2 of 5 ›".
class PageTurner extends StatelessWidget {
  const PageTurner({
    required this.index,
    required this.total,
    required this.onTurn,
    this.color,
    super.key,
  });

  final int index;
  final int total;

  /// By -1 or 1.
  final ValueChanged<int> onTurn;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final words = MaterialLocalizations.of(context);
    final color = this.color ?? Theme.of(context).colorScheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: words.previousPageTooltip,
          onPressed: index == 0 ? null : () => onTurn(-1),
          color: color,
          disabledColor: color.withValues(alpha: 0.24),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l.slotPageOf(index + 1, total),
              maxLines: 1,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: color),
            ),
          ),
        ),
        IconButton(
          tooltip: words.nextPageTooltip,
          onPressed: index == total - 1 ? null : () => onTurn(1),
          color: color,
          disabledColor: color.withValues(alpha: 0.24),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

/// The picture under the finger. One finger draws a bar, or moves the one
/// that is picked, or pulls it by a corner; two zoom and move the picture.
class CoverCanvas extends StatefulWidget {
  const CoverCanvas({
    required this.child,
    required this.aspectRatio,
    required this.covers,
    required this.picked,
    required this.onPick,
    required this.onChanged,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  /// The picture.
  final Widget child;

  /// Its width ÷ height.
  final double aspectRatio;

  /// Kept free around it while it is not zoomed in.
  final EdgeInsets padding;
  final List<RectN> covers;
  final int? picked;
  final ValueChanged<int?> onPick;

  /// The bars as they are now; `keep` is off while the finger still moves.
  final void Function(List<RectN> covers, {required bool keep}) onChanged;

  static const maxZoom = 8.0;

  /// A finger drawn along a line of print covers the line: no bar is
  /// thinner than this on the screen when it is drawn.
  static const thickness = 26.0;

  @override
  State<CoverCanvas> createState() => _CoverCanvasState();
}

/// What the finger is doing.
enum _Act { draw, move, pull }

class _CoverCanvasState extends State<CoverCanvas> {
  Size _box = Size.zero;
  double _zoom = 1;

  /// How far the picture's middle is from the canvas's.
  Offset _pan = Offset.zero;

  /// Every finger on the canvas, where it is now.
  final Map<int, Offset> _fingers = {};
  Duration _since = Duration.zero;

  _Act? _act;
  Offset _from = Offset.zero;
  Offset? _last;

  /// The bars before this finger came down, the one it is at, and which of
  /// its corners.
  List<RectN> _before = const [];
  int _at = 0;
  int _corner = 0;

  /// Two fingers are at it, or were: nothing is drawn until all are up.
  bool _pinching = false;

  /// A second finger that lands this soon after the first was on its way
  /// all along: a pinch, and no bar to keep.
  static const _pinch = Duration(milliseconds: 300);

  /// How far a finger may slip and still have only touched.
  static const _slip = 6.0;

  /// How near a corner a finger has to land to hold it.
  static const _hold = 26.0;

  Rect get _whole => widget.padding.deflateRect(Offset.zero & _box);

  Rect get _fitted {
    final whole = _whole;
    return CornerEditor.imageRect(
      whole.size,
      math.max(0.05, widget.aspectRatio),
    ).shift(whole.topLeft);
  }

  /// Where the picture is on the canvas.
  Rect get _shown {
    final fitted = _fitted;
    return Rect.fromCenter(
      center: fitted.center + _pan,
      width: fitted.width * _zoom,
      height: fitted.height * _zoom,
    );
  }

  Rect _onScreen(RectN area) {
    final shown = _shown;
    return Rect.fromLTRB(
      shown.left + area.left * shown.width,
      shown.top + area.top * shown.height,
      shown.left + area.right * shown.width,
      shown.top + area.bottom * shown.height,
    );
  }

  /// [rect] as shares of the picture, cut to it; `null` where nothing of it
  /// is on the picture.
  RectN? _onPicture(Rect rect) {
    final shown = _shown;
    final cut = rect.intersect(shown);
    if (shown.isEmpty || cut.width <= 0 || cut.height <= 0) {
      return null;
    }
    return RectN(
      ((cut.left - shown.left) / shown.width).clamp(0, 1),
      ((cut.top - shown.top) / shown.height).clamp(0, 1),
      ((cut.right - shown.left) / shown.width).clamp(0, 1),
      ((cut.bottom - shown.top) / shown.height).clamp(0, 1),
    );
  }

  static List<Offset> _cornersOf(Rect rect) => [
    rect.topLeft,
    rect.topRight,
    rect.bottomRight,
    rect.bottomLeft,
  ];

  void _down(PointerDownEvent event) {
    final at = event.localPosition;
    _fingers[event.pointer] = at;
    if (_fingers.length > 1) {
      // The first finger's work stands only if it was at it for a while.
      if (_act != null) {
        if (event.timeStamp - _since > _pinch) {
          _finish();
        } else {
          widget.onChanged(_before, keep: false);
        }
      }
      setState(() {
        _act = null;
        _last = null;
        _pinching = true;
      });
      return;
    }
    _pinching = false;
    _since = event.timeStamp;
    _from = at;
    _before = widget.covers;
    final picked = widget.picked;
    if (picked != null && picked < widget.covers.length) {
      final rect = _onScreen(widget.covers[picked]);
      final corners = _cornersOf(rect);
      var nearest = 0;
      for (var i = 1; i < 4; i++) {
        if ((corners[i] - at).distance < (corners[nearest] - at).distance) {
          nearest = i;
        }
      }
      // From inside a thin bar its corners are all near: there it is moved.
      final hold = rect.contains(at)
          ? math.min(_hold, rect.shortestSide * 0.35)
          : _hold;
      if ((corners[nearest] - at).distance <= hold) {
        _start(_Act.pull, at, bar: picked, corner: nearest);
        return;
      }
      if (rect.inflate(4).contains(at)) {
        _start(_Act.move, at, bar: picked);
        return;
      }
    }
    _start(_Act.draw, at, bar: widget.covers.length);
  }

  void _start(_Act act, Offset at, {required int bar, int corner = 0}) =>
      setState(() {
        _act = act;
        _last = at;
        _at = bar;
        _corner = corner;
      });

  void _move(PointerMoveEvent event) {
    final from = _fingers[event.pointer];
    if (from == null) {
      return;
    }
    final before = _fingers.values.take(2).toList();
    _fingers[event.pointer] = event.localPosition;
    if (_pinching) {
      if (_fingers.length >= 2) {
        _zoomBy(before, _fingers.values.take(2).toList());
      }
      return;
    }
    if (_act == null) {
      return;
    }
    setState(() => _last = event.localPosition);
    final next = _asDragged();
    if (next != null) {
      widget.onChanged(next, keep: false);
    }
  }

  /// The bars with what the finger has done so far, or `null` while that is
  /// nothing.
  List<RectN>? _asDragged() {
    final last = _last;
    if (last == null || (last - _from).distance < _slip) {
      return null;
    }
    switch (_act) {
      case _Act.draw:
        final drawn = _onPicture(_stroke(_from, last));
        return drawn == null ? _before : [..._before, drawn];
      case _Act.move:
        final shown = _shown;
        final was = _before[_at];
        final dx = ((last.dx - _from.dx) / shown.width).clamp(
          -was.left,
          1 - was.right,
        );
        final dy = ((last.dy - _from.dy) / shown.height).clamp(
          -was.top,
          1 - was.bottom,
        );
        return _with(
          RectN(was.left + dx, was.top + dy, was.right + dx, was.bottom + dy),
        );
      case _Act.pull:
        final rect = _onScreen(_before[_at]);
        final fixed = _cornersOf(rect)[(_corner + 2) % 4];
        final to = _cornersOf(rect)[_corner] + (last - _from);
        final pulled = _onPicture(Rect.fromPoints(fixed, to));
        return pulled == null ? _before : _with(pulled);
      case null:
        return null;
    }
  }

  List<RectN> _with(RectN bar) => [..._before]..[_at] = bar;

  /// From corner to corner of what the finger went over, and no thinner
  /// than a line of print.
  static Rect _stroke(Offset from, Offset to) {
    final drawn = Rect.fromPoints(from, to);
    double more(double size) => math.max(0, (CoverCanvas.thickness - size) / 2);
    return Rect.fromLTRB(
      drawn.left - more(drawn.width),
      drawn.top - more(drawn.height),
      drawn.right + more(drawn.width),
      drawn.bottom + more(drawn.height),
    );
  }

  void _up(PointerEvent event) {
    if (_fingers.remove(event.pointer) == null) {
      return;
    }
    if (_act != null) {
      if (event is PointerUpEvent) {
        _finish();
      } else {
        widget.onChanged(_before, keep: false);
      }
    }
    setState(() {
      _act = null;
      _last = null;
    });
  }

  /// The finger is done: a bar, or a touch that picks one.
  void _finish() {
    final next = _asDragged();
    if (next != null) {
      if (!identical(next, _before)) {
        HapticFeedback.selectionClick().ignore();
        widget.onChanged(next, keep: true);
        widget.onPick(_at < next.length ? _at : null);
      }
      return;
    }
    // The last one drawn lies on top.
    for (var i = widget.covers.length - 1; i >= 0; i--) {
      if (_onScreen(widget.covers[i]).inflate(8).contains(_from)) {
        HapticFeedback.selectionClick().ignore();
        widget.onPick(i);
        return;
      }
    }
    widget.onPick(null);
  }

  /// Two fingers went from [before] to [after]: what was under them stays
  /// under them.
  void _zoomBy(List<Offset> before, List<Offset> after) {
    final from = (before[0] + before[1]) / 2;
    final to = (after[0] + after[1]) / 2;
    final apart = (before[0] - before[1]).distance;
    final middle = _fitted.center;
    final zoom = apart < 1
        ? _zoom
        : (_zoom * (after[0] - after[1]).distance / apart).clamp(
            1.0,
            CoverCanvas.maxZoom,
          );
    final held = (from - middle - _pan) / _zoom;
    setState(() {
      _zoom = zoom;
      _pan = _within(to - middle - held * zoom);
    });
  }

  /// The picture cannot be pushed out of sight.
  Offset _within(Offset pan) {
    final fitted = _fitted;
    double limit(double picture, double room) =>
        picture * _zoom <= room ? 0 : (picture * _zoom - room) / 2 + 32;
    final x = limit(fitted.width, _box.width);
    final y = limit(fitted.height, _box.height);
    return Offset(pan.dx.clamp(-x, x), pan.dy.clamp(-y, y));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (_box != constraints.biggest) {
        _box = constraints.biggest;
        _pan = _within(_pan);
      }
      final finger = _act == null ? null : _last;
      final picked = widget.picked;
      return ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fromRect(rect: _shown, child: widget.child),
            Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: _down,
              onPointerMove: _move,
              onPointerUp: _up,
              onPointerCancel: _up,
              child: CustomPaint(
                painter: _CoversPainter(
                  covers: [for (final bar in widget.covers) _onScreen(bar)],
                  picked: picked != null && picked < widget.covers.length
                      ? picked
                      : null,
                ),
              ),
            ),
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
                  padding: const EdgeInsets.all(DokkiSpace.sm),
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

class _CoversPainter extends CustomPainter {
  const _CoversPainter({required this.covers, required this.picked});

  /// On the canvas.
  final List<Rect> covers;
  final int? picked;

  @override
  void paint(Canvas canvas, Size size) {
    final bar = Paint()..color = markCover;
    for (final rect in covers) {
      canvas.drawRect(rect, bar);
    }
    if (picked case final i?) {
      final rect = covers[i];
      canvas.drawRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = DokkiColors.sky,
      );
      for (final corner in _CoverCanvasState._cornersOf(rect)) {
        canvas
          ..drawCircle(corner, 8, Paint()..color = DokkiColors.ink)
          ..drawCircle(corner, 6.5, Paint()..color = DokkiColors.sky);
      }
    }
  }

  @override
  bool shouldRepaint(_CoversPainter old) => true;
}
