/// The editor's looks (2026-12-28): the page in every one of them, small and
/// side by side, so that what a look does is seen before it is chosen — and
/// the button that shows the picture as it was, to judge what was done.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show ChangeNotifier, listEquals;
import 'package:flutter/material.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/tight_label.dart';
import '../../l10n/l10n.dart';

/// A look's name; `null` is the page as it was photographed.
String lookName(AppLocalizations l, DocumentFilter? look) =>
    l.filterName(look?.name ?? 'original');

/// One page in every look, as small pictures made one after the other.
/// They are the vault's pixels: [drop] them when it locks.
final class LookPictures extends ChangeNotifier {
  final Map<DocumentFilter?, EditView> _made = {};

  /// What was done to the page besides the look when they were made.
  List<ImageOp>? _under;
  CancellationToken? _work;

  /// The page in [look], once it is made.
  EditView? operator [](DocumentFilter? look) => _made[look];

  /// Makes those of [looks] that are missing. [recipe] is what the page's
  /// ops would be with a look on. When anything else changed since the last
  /// time — another crop, a slider — all of them are made anew.
  Future<void> make(
    EditSession session,
    List<DocumentFilter> looks,
    List<ImageOp> Function(DocumentFilter? look) recipe,
  ) async {
    final under = [...recipe(null), session.adjustments];
    if (!listEquals(under, _under)) {
      drop();
      _under = under;
    } else if (_work != null) {
      return;
    }
    final work = _work = CancellationToken();
    for (final look in [null, ...looks]) {
      if (_made.containsKey(look)) {
        continue;
      }
      if (session.isClosed) {
        break;
      }
      final made = await session.glance(instead: recipe(look), cancel: work);
      if (!identical(work, _work)) {
        return;
      }
      if (made case Ok(:final value)) {
        _made[look] = value;
        notifyListeners();
      }
    }
    _work = null;
  }

  /// Leaves the rest for later: another page is in view.
  void rest() {
    _work?.cancel();
    _work = null;
  }

  void drop() {
    rest();
    _under = null;
    if (_made.isNotEmpty) {
      _made.clear();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    rest();
    super.dispose();
  }
}

/// The looks to choose from, the page as photographed first. One tap puts a
/// look on; the one that is on wears the ring.
class LookStrip extends StatefulWidget {
  const LookStrip({
    required this.looks,
    required this.on,
    required this.pictures,
    required this.page,
    required this.aspect,
    required this.enabled,
    required this.onPick,
    super.key,
  });

  final List<DocumentFilter> looks;
  final DocumentFilter? on;
  final LookPictures pictures;

  /// The page as it shows now, faintly in the tiles that are not made yet.
  final Uint8List? page;

  /// The page's width ÷ height, for the shape of the tiles.
  final double aspect;
  final bool enabled;
  final ValueChanged<DocumentFilter?> onPick;

  @override
  State<LookStrip> createState() => _LookStripState();
}

class _LookStripState extends State<LookStrip> {
  static const _gap = DokkiSpace.sm;

  /// As high as the screen allows: the page itself is what is judged.
  double get _height =>
      (MediaQuery.sizeOf(context).height * 0.1).clamp(60.0, 84.0);

  /// So that the look that is on is in view when the strip opens.
  ScrollController? _scroll;
  double _tile = 0;

  @override
  void didUpdateWidget(LookStrip old) {
    super.didUpdateWidget(old);
    if (widget.on != old.on) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _centre());
    }
  }

  /// The look that was tapped goes to the middle: the ones beside it are
  /// tried next.
  void _centre() {
    if (!mounted || !(_scroll?.hasClients ?? false)) {
      return;
    }
    final view = _scroll!.position;
    final at = _all.indexOf(widget.on) * (_tile + _gap) + DokkiSpace.gutter;
    unawaited(
      view.animateTo(
        (at + _tile / 2 - view.viewportDimension / 2).clamp(
          view.minScrollExtent,
          view.maxScrollExtent,
        ),
        duration: DokkiDuration.normal,
        curve: DokkiCurves.standard,
      ),
    );
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  List<DocumentFilter?> get _all => [
    null,
    // One that was put on as another kind of picture stays to be seen.
    if (widget.on case final on? when !widget.looks.contains(on)) on,
    ...widget.looks,
  ];

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final style = Theme.of(context).textTheme.labelMedium!;
    final all = _all;
    final names = [for (final look in all) lookName(l, look)];
    final (width, lines) = _measure(context, names, style);
    _tile = width;
    final line = MediaQuery.textScalerOf(context).scale(style.fontSize!) * 1.35;
    _scroll ??= ScrollController(
      initialScrollOffset: math.max(
        0,
        (all.indexOf(widget.on) - 1) * (width + _gap),
      ),
    );
    return ChipStrip(
      controller: _scroll,
      height: _height + DokkiSpace.xs + line * lines,
      children: [
        for (final (i, look) in all.indexed)
          LookTile(
            name: names[i],
            selected: look == widget.on,
            width: width,
            height: _height,
            pictures: widget.pictures,
            look: look,
            page: widget.page,
            aspect: widget.aspect,
            onTap: widget.enabled ? () => widget.onPick(look) : null,
          ),
      ],
    );
  }

  /// All tiles are of one width: the page's shape, and room for the longest
  /// name — on two lines where a language needs them.
  (double, int) _measure(
    BuildContext context,
    List<String> names,
    TextStyle style,
  ) {
    var longest = 0.0;
    for (final name in names) {
      final painter = TextPainter(
        text: TextSpan(
          text: name,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
        maxLines: 1,
      )..layout();
      longest = math.max(longest, painter.width);
      painter.dispose();
    }
    final shape = (_height * widget.aspect).clamp(64.0, 120.0);
    final width = math.max(shape, math.min<double>(longest + 2, 96));
    return (width, longest > width * 1.1 ? 2 : 1);
  }
}

/// The page in one look, with the look's name under it.
class LookTile extends StatelessWidget {
  const LookTile({
    required this.name,
    required this.selected,
    required this.width,
    required this.height,
    required this.pictures,
    required this.look,
    required this.page,
    required this.aspect,
    required this.onTap,
    super.key,
  });

  final String name;
  final bool selected;
  final double width;
  final double height;
  final LookPictures pictures;
  final DocumentFilter? look;
  final Uint8List? page;
  final double aspect;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // As high as it is drawn when it covers the tile, and no higher: a
    // strip of these is in memory.
    final covers = math.max(height, width / (aspect <= 0 ? 1 : aspect));
    final pixels = (covers * MediaQuery.devicePixelRatioOf(context)).round();
    Widget picture(Uint8List bytes) => Image.memory(
      bytes,
      fit: BoxFit.cover,
      width: width,
      height: height,
      cacheHeight: pixels,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: name,
      excludeSemantics: true,
      onTap: onTap,
      child: PressScale(
        scale: 0.94,
        enabled: onTap != null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: width,
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: DokkiDuration.fast,
                      width: width,
                      height: height,
                      padding: EdgeInsets.all(selected ? 5 : 0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected
                              ? scheme.primary
                              : scheme.primary.withValues(alpha: 0),
                          width: selected ? 2.5 : 0,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(selected ? 10 : 16),
                        child: ColoredBox(
                          color: scheme.surfaceContainerHighest,
                          child: ListenableBuilder(
                            listenable: pictures,
                            builder: (context, _) {
                              final made = pictures[look];
                              return AnimatedSwitcher(
                                duration: DokkiDuration.normal,
                                layoutBuilder: (current, previous) => Stack(
                                  fit: StackFit.expand,
                                  children: [...previous, ?current],
                                ),
                                child: KeyedSubtree(
                                  key: ValueKey(made != null),
                                  child: made != null
                                      ? picture(made.bytes)
                                      : page != null
                                      ? Opacity(
                                          opacity: 0.3,
                                          child: picture(page!),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    if (selected)
                      PositionedDirectional(
                        end: -3,
                        bottom: -3,
                        child: PopIn(
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: scheme.surface,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: scheme.onPrimary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: DokkiSpace.xs),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: TightLabel(
                      name,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows the picture as it was for as long as a finger is on it, to judge
/// what the look, the sliders and the backdrop did. A short tap — and a
/// screen reader's — shows it for a moment.
class BeforeButton extends StatefulWidget {
  const BeforeButton({
    required this.onChanged,
    this.compact = false,
    super.key,
  });

  final ValueChanged<bool> onChanged;

  /// The picture alone, without the word.
  final bool compact;

  @override
  State<BeforeButton> createState() => _BeforeButtonState();
}

class _BeforeButtonState extends State<BeforeButton> {
  static const _moment = Duration(milliseconds: 1100);
  static const _tap = Duration(milliseconds: 300);

  bool _shows = false;
  Duration _downAt = Duration.zero;
  Timer? _until;

  void _show(bool shows) {
    _until?.cancel();
    _until = null;
    if (_shows != shows) {
      setState(() => _shows = shows);
      widget.onChanged(shows);
    }
  }

  void _forAMoment() {
    _show(true);
    _until = Timer(_moment, () => _show(false));
  }

  void _down(PointerDownEvent event) {
    _downAt = event.timeStamp;
    _show(true);
  }

  void _up(PointerUpEvent event) =>
      event.timeStamp - _downAt < _tap ? _forAMoment() : _show(false);

  @override
  void dispose() {
    _until?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fore = _shows ? DokkiColors.ink : Colors.white;
    return Semantics(
      container: true,
      button: true,
      label: l.editBefore,
      hint: l.editBeforeHint,
      excludeSemantics: true,
      onTap: _forAMoment,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _down,
        onPointerUp: _up,
        onPointerCancel: (_) => _show(false),
        // As high as a finger, though it looks smaller.
        child: Padding(
          padding: const EdgeInsets.all(DokkiSpace.sm),
          child: AnimatedContainer(
            duration: DokkiDuration.fast,
            padding: const EdgeInsets.symmetric(
              horizontal: DokkiSpace.md,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: _shows ? DokkiColors.cream : const Color(0xB3111113),
              borderRadius: BorderRadius.circular(DokkiRadius.pill),
              border: Border.all(color: Colors.white24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.compare_rounded,
                  size: widget.compact ? 22 : 18,
                  color: fore,
                ),
                if (!widget.compact) ...[
                  const SizedBox(width: 6),
                  Text(
                    l.editBefore,
                    style: Theme.of(
                      context,
                    ).textTheme.labelLarge?.copyWith(color: fore),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
