/// Every line of print on a page lit up, a tap away from the clipboard
/// (2026-12-28): what a paper seen up close can also be used for.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsProperties;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/action_button.dart';
import '../../core_ui/widgets/close_up.dart';
import '../../l10n/l10n.dart';
import 'paper_text.dart';

/// [pages] in a close-up, to copy from.
CloseUpMode copyTextMode(
  AppLocalizations l,
  List<VersionId> pages, {
  bool on = false,
}) => CloseUpMode(
  icon: Icons.text_fields_rounded,
  label: l.paperCopy,
  on: on,
  over: (_, i) => PaperLines(page: pages[i]),
  hint: (_, i) => _Hint(page: pages[i]),
  action: (_, i) => _CopyAll(page: pages[i]),
);

/// The page's text, or `null` under the lock.
AsyncValue<PaperText>? _textOf(WidgetRef ref, VersionId page) =>
    ref.watch(vaultOpenProvider) ? ref.watch(paperTextProvider(page)) : null;

/// What a tap has just copied, for as long as it says so.
final _justCopied = NotifierProvider.autoDispose<_JustCopied, List<TextLine>>(
  _JustCopied.new,
);

final class _JustCopied extends AutoDisposeNotifier<List<TextLine>> {
  Timer? _back;

  @override
  List<TextLine> build() {
    ref.onDispose(() => _back?.cancel());
    return const [];
  }

  void show(List<TextLine> parts) {
    state = parts;
    _back?.cancel();
    _back = Timer(const Duration(milliseconds: 1600), () => state = const []);
  }
}

/// Something on the page a tap copies: [text], written at [parts].
typedef _Target = ({String text, List<TextLine> parts});

/// Fills the space the page is shown in.
class PaperLines extends ConsumerStatefulWidget {
  const PaperLines({required this.page, super.key});

  final VersionId page;

  @override
  ConsumerState<PaperLines> createState() => _PaperLinesState();
}

class _PaperLinesState extends ConsumerState<PaperLines> {
  /// How far beside a line a finger still means it, on the screen.
  static const _reach = 22.0;

  void _copy(_Target target) {
    unawaited(copyForForm(ref, target.text));
    ref.read(_justCopied.notifier).show(target.parts);
  }

  void _tap(PaperText text, Offset at, Size size) {
    // The page may be six times as near as it is large here.
    final near = context
        .findRenderObject()!
        .getTransformTo(null)
        .getMaxScaleOnAxis();
    double away(_Target target) => target.parts
        .map((part) => _LinesPainter.distance(part.place, size, at))
        .reduce(math.min);
    _Target? nearest(Iterable<_Target> of, double reach) {
      _Target? found;
      var least = reach / near;
      for (final target in of) {
        final distance = away(target);
        if (distance <= least && (found == null || distance < least)) {
          found = target;
          least = distance;
        }
      }
      return found;
    }

    // A number is what the user is after, not the words before it.
    final target = nearest(_details(text), 6) ?? nearest(_lines(text), _reach);
    if (target != null) {
      _copy(target);
    }
  }

  static Iterable<_Target> _details(PaperText text) => [
    for (final detail in text.details)
      (text: detail.value, parts: detail.parts),
  ];

  static Iterable<_Target> _lines(PaperText text) => [
    for (final line in text.lines) (text: line.text, parts: [line]),
  ];

  @override
  Widget build(BuildContext context) {
    final read = _textOf(ref, widget.page);
    if (read == null) {
      // Under the lock nothing moves, so what waited there to fade would
      // stay: it goes at once.
      return const SizedBox.expand();
    }
    final text = read.valueOrNull;
    final copied = ref.watch(_justCopied);
    return AnimatedSwitcher(
      duration: DokkiDuration.normal,
      child: text == null || text.isEmpty
          ? const SizedBox.expand()
          : LayoutBuilder(
              builder: (context, box) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapUp: (tap) => _tap(text, tap.localPosition, box.biggest),
                child: CustomPaint(
                  size: box.biggest,
                  painter: _LinesPainter(
                    text: text,
                    copied: copied,
                    onCopy: (line) => _copy((text: line.text, parts: [line])),
                  ),
                ),
              ),
            ),
    );
  }
}

class _LinesPainter extends CustomPainter {
  const _LinesPainter({
    required this.text,
    required this.copied,
    required this.onCopy,
  });

  final PaperText text;
  final List<TextLine> copied;
  final ValueChanged<TextLine> onCopy;

  static List<Offset> _corners(Quad place, Size size) => [
    for (final p in place.corners) Offset(p.x * size.width, p.y * size.height),
  ];

  static double _high(List<Offset> corners) =>
      ((corners[3] - corners[0]).distance +
          (corners[2] - corners[1]).distance) /
      2;

  /// From [at] to the nearest place in [place]; 0 inside it.
  static double distance(Quad place, Size size, Offset at) {
    final corners = _corners(place, size);
    if ((Path()..addPolygon(corners, true)).contains(at)) {
      return 0;
    }
    var least = double.infinity;
    for (var i = 0; i < 4; i++) {
      final (a, b) = (corners[i], corners[(i + 1) % 4]);
      final way = b - a;
      final along = way.distanceSquared == 0
          ? 0.0
          : (((at.dx - a.dx) * way.dx + (at.dy - a.dy) * way.dy) /
                    way.distanceSquared)
                .clamp(0.0, 1.0);
      least = math.min(least, (a + way * along - at).distance);
    }
    return least;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // The page in shade, and the light on what is printed: round at the
    // corners, and a little more than the letters.
    void on(TextLine part, Paint paint, {double around = 0.12}) {
      final corners = _corners(part.place, size);
      final path = Path()..addPolygon(corners, true);
      canvas
        ..drawPath(path, paint..style = PaintingStyle.fill)
        ..drawPath(
          path,
          paint
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = _high(corners) * 2 * around,
        );
    }

    final page = Offset.zero & size;
    canvas
      ..saveLayer(page, Paint())
      ..drawRect(page, Paint()..color = const Color(0x9E111113));
    for (final line in text.lines) {
      on(line, Paint()..blendMode = BlendMode.clear);
    }
    canvas.restore();
    for (final detail in text.details) {
      for (final part in detail.parts) {
        // Under the number, where one would draw the line oneself.
        final corners = _corners(part.place, size);
        final high = _high(corners);
        final down = (corners[3] - corners[0]) / high * high * 0.1;
        canvas.drawLine(
          corners[3] + down,
          corners[2] + down,
          Paint()
            ..color = const Color(0xFF3E6FBF)
            ..strokeCap = StrokeCap.round
            ..strokeWidth = math.max(1, high * 0.09),
        );
      }
    }
    if (copied.isNotEmpty) {
      // A frame, and a tint one still reads through.
      canvas.saveLayer(page, Paint());
      for (final part in copied) {
        on(part, Paint()..color = DokkiColors.sky, around: 0.22);
      }
      for (final part in copied) {
        on(
          part,
          Paint()
            ..color = DokkiColors.sky.withValues(alpha: 0.35)
            ..blendMode = BlendMode.src,
        );
      }
      canvas.restore();
    }
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder =>
      (size) => [
        for (final line in text.lines)
          CustomPainterSemantics(
            rect: (Path()..addPolygon(_corners(line.place, size), true))
                .getBounds(),
            properties: SemanticsProperties(
              button: true,
              label: line.text,
              textDirection: TextDirection.ltr,
              onTap: () => onCopy(line),
            ),
          ),
      ];

  @override
  bool shouldRepaint(_LinesPainter old) =>
      !identical(old.text, text) || !identical(old.copied, copied);

  @override
  bool shouldRebuildSemantics(_LinesPainter old) => !identical(old.text, text);
}

/// What to do, or what is being done, over the buttons.
class _Hint extends ConsumerWidget {
  const _Hint({required this.page});

  final VersionId page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final text = _textOf(ref, page);
    final copied = ref.watch(_justCopied).isNotEmpty;
    final (words, mark) = switch (text) {
      _ when copied => (l.paperCopied, _Mark.done),
      AsyncData(:final value) when value.isEmpty => (l.paperNone, null),
      AsyncData() => (l.paperTapLine, null),
      AsyncError(:final error) => (describeError(l, error).title, null),
      _ => (l.paperReading, _Mark.busy),
    };
    return Semantics(
      liveRegion: true,
      child: AnimatedSwitcher(
        duration: DokkiDuration.normal,
        child: CloseUpHint(
          words,
          key: ValueKey(words),
          leading: switch (mark) {
            _Mark.busy => const SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
            _Mark.done => const PopIn(
              child: Icon(
                Icons.check_rounded,
                size: 18,
                color: DokkiColors.sky,
              ),
            ),
            null => null,
          },
        ),
      ),
    );
  }
}

enum _Mark { busy, done }

/// Everything on the page at once.
class _CopyAll extends ConsumerWidget {
  const _CopyAll({required this.page});

  final VersionId page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = _textOf(ref, page)?.valueOrNull;
    if (text == null || text.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(right: DokkiSpace.sm),
      child: PopIn(
        child: ActionButton(
          label: context.l10n.paperCopyAll,
          doneLabel: context.l10n.paperCopied,
          icon: Icons.copy_all_rounded,
          compact: true,
          onPressed: () async {
            await copyForForm(ref, text.all);
            return true;
          },
        ),
      ),
    );
  }
}
