/// dokki's own camera (2026-10-15): point it at the thing, tap the
/// shutter. For a document the page's corners are traced live while the
/// camera moves — steadied natively, so the outline holds still on the
/// page instead of shivering — and once the page has held still the shot
/// takes itself (Auto, on by default: no tap to shake the phone). The
/// shot goes straight to the editor, where the page is straightened.
/// Nothing passes through another camera app, so nothing lands in the
/// phone's gallery.
library;

import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/app_boot.dart';
import '../../bootstrap/providers.dart';
import '../../bootstrap/scanner.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/sounds.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';
import 'image_source_picker.dart';
import 'shot_frame.dart';

final imageSourcePickerProvider = Provider<ImageSourcePicker>(
  (_) => ImageSourcePicker(),
);

/// What the scanner hands back: images for pages, and how to drop the
/// plaintext files behind them once they are sealed.
final class ScanOutcome {
  const ScanOutcome(
    this.sources, {
    this.discard,
    this.hints,
    this.type,
    this.frame,
  });

  final List<ImportSource> sources;
  final Future<void> Function()? discard;

  /// The kind chosen on the camera's kind strip (the Add button's camera,
  /// 2026-12-22); `null` when the kind was fixed by the caller.
  final EntryType? type;

  /// The frame that was over the picture: the shot is cut to it. `null`
  /// for a page, a picked file, or no frame.
  final ShotFrame? frame;

  ScanOutcome withType(EntryType type) => ScanOutcome(
    sources,
    discard: discard,
    hints: hints,
    type: type,
    frame: frame,
  );

  /// Per source, the page's corners the scanner was holding when the shot
  /// was taken (normalised, upright): the straightening to fall back on
  /// when the still itself gives none.
  final List<List<double>?>? hints;
}

/// Opens the scanner for [type] on [navigator]. With [pickMany], the
/// gallery button takes several images (a document's pages). With
/// [chooseKind], a strip under the picture switches between Photo, ID and
/// Document, and the outcome says which ([ScanOutcome.type]).
Future<ScanOutcome?> showScanner(
  NavigatorState navigator, {
  required EntryType type,
  bool pickMany = false,
  bool chooseKind = false,
}) => navigator.push<ScanOutcome>(
  PageRouteBuilder<ScanOutcome>(
    transitionDuration: DokkiDuration.slow,
    reverseTransitionDuration: DokkiDuration.normal,
    pageBuilder: (_, _, _) =>
        ScannerScreen(type: type, pickMany: pickMany, chooseKind: chooseKind),
    transitionsBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: DokkiCurves.standard,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  ),
);

/// Picks from the gallery straight away — one image, or a document's
/// pages — as the same outcome the scanner gives.
Future<ScanOutcome?> pickFromGallery(
  WidgetRef ref, {
  required bool many,
}) async {
  final picker = ref.read(imageSourcePickerProvider);
  if (many) {
    final picked = await picker.pickMany();
    return picked.isEmpty ? null : ScanOutcome(picked);
  }
  final one = await picker.pick(CaptureSource.gallery);
  return one == null ? null : ScanOutcome([one]);
}

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({
    required this.type,
    this.pickMany = false,
    this.chooseKind = false,
    super.key,
  });

  final EntryType type;
  final bool pickMany;

  /// Photo · ID · Document on a strip, switchable without leaving.
  final bool chooseKind;

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  ScannerView? _view;
  ScannerProblem? _problem;
  bool _capturing = false;
  bool _torch = false;

  /// The outline on screen glides from where it was to where the page
  /// now is, instead of jumping with every frame.
  List<double>? _from;
  List<double>? _to;
  bool _seen = false;
  late final AnimationController _glide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
  );
  StreamSubscription<ScanFrame>? _corners;

  /// How often the camera was refused. After the second time Android shows
  /// no question any more, and "Try again" would do nothing.
  int _refusals = 0;

  /// The user is in the phone's settings, allowing the camera there.
  bool _inSettings = false;

  /// The page has held still (the native tracker says so).
  bool _steady = false;

  /// Take the shot by itself once the page holds still.
  bool _auto = true;

  /// Fills the ring round the shutter while the page holds still; full,
  /// it takes the shot. Any movement drains it.
  late final AnimationController _autoShot =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 900),
        reverseDuration: const Duration(milliseconds: 180),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          unawaited(_shutter());
        }
      });

  /// The shutter's white flash.
  bool _flash = false;

  /// The kind being shot: fixed by the caller, or chosen on the strip.
  late EntryType _type = widget.type;

  bool get _traces => _type == EntryType.document;

  /// The frame in the shape a form wants, unless it is switched off for
  /// the whole picture.
  bool _framing = true;

  ShotFrame? get _frame => _framing ? ShotFrame.of(_type) : null;

  /// A document takes several pages from the gallery.
  bool get _pickMany =>
      widget.chooseKind ? _type == EntryType.document : widget.pickMany;

  /// With the strip the camera always traces pages, so switching to
  /// Document needs no restart; the outline shows only there.
  bool get _tracing => widget.chooseKind || _traces;

  /// Held from the start: `dispose` lets the camera go, and `ref` is gone
  /// by then.
  late final DocumentScanner _scanner;

  @override
  void initState() {
    super.initState();
    _scanner = ref.read(appBootProvider).scanner;
    WidgetsBinding.instance.addObserver(this);
    // The viewfinder and the traced outline are laid out upright.
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        // The message about the item before would lie over the shutter.
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        unawaited(_start());
      }
    });
    // Kept under the lock (LockGate), the camera is let go too, and taken
    // up again only once the vault is open: nothing is shot blind.
    ref.listenManual<bool>(vaultOpenProvider, (_, open) {
      if (!open) {
        unawaited(_scanner.stop());
        if (mounted) {
          setState(() => _view = null);
        }
      } else {
        _maybeRestart();
      }
    });
  }

  void _maybeRestart() {
    final inFront =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    if (mounted &&
        inFront &&
        _view == null &&
        _problem == null &&
        ref.read(vaultOpenProvider)) {
      unawaited(_start());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_corners?.cancel());
    unawaited(_scanner.stop());
    _glide.dispose();
    _autoShot.dispose();
    SystemChrome.setPreferredOrientations(const []);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The camera is let go while dokki is out of sight, and opened again
    // on return.
    if (state == AppLifecycleState.paused) {
      unawaited(_scanner.stop());
      setState(() => _view = null);
    } else if (state == AppLifecycleState.resumed) {
      if (_inSettings) {
        _inSettings = false;
        setState(() => _problem = null);
      }
      _maybeRestart();
    }
  }

  /// The way out once Android has stopped asking for the camera: dokki's
  /// page in the phone's settings. The camera starts by itself on return.
  Future<void> _allowInSettings() async {
    _inSettings = await openSettingsFrom(context)(SystemSettingsPage.app);
  }

  Future<void> _start() async {
    final started = await _scanner.start(traceDocuments: _tracing);
    if (!mounted) {
      return;
    }
    setState(() {
      switch (started) {
        case Ok(:final value):
          _view = value;
          _problem = null;
          _refusals = 0;
        case Err(:final error):
          _problem = error;
          if (error == ScannerProblem.permissionDenied) {
            _refusals++;
          }
      }
    });
    if (_tracing && started.isOk) {
      await _corners?.cancel();
      _corners = _scanner.corners().listen(_onCorners);
    }
  }

  void _onCorners(ScanFrame frame) {
    if (!mounted || !_traces) {
      return;
    }
    final points = frame.points;
    if (points == null) {
      // The native tracker already rode out a missed frame or two: gone
      // here means gone.
      if (_seen || _steady) {
        setState(() {
          _seen = false;
          _steady = false;
        });
      }
      _drainAutoShot();
      return;
    }
    setState(() {
      _from = _seen ? _current() : points;
      _to = points;
      _seen = true;
      _steady = frame.steady;
    });
    _glide.forward(from: 0);
    if (frame.steady && _auto && !_capturing) {
      if (!_filling(AnimationStatus.forward) && _autoShot.value < 1) {
        unawaited(_autoShot.forward());
      }
    } else {
      _drainAutoShot();
    }
  }

  /// The ring is moving in [direction] right now.
  bool _filling(AnimationStatus direction) =>
      _autoShot.isAnimating && _autoShot.status == direction;

  /// Movement: the countdown stops and the ring empties — even when the
  /// countdown started only this frame and has nothing to empty yet.
  void _drainAutoShot() {
    if (_autoShot.value == 0) {
      _autoShot.stop();
    } else if (!_filling(AnimationStatus.reverse)) {
      unawaited(_autoShot.reverse());
    }
  }

  /// Where the outline is drawn right now.
  List<double>? _current() {
    final to = _to;
    if (to == null) {
      return null;
    }
    final from = _from ?? to;
    final t = Curves.easeOut.transform(_glide.value);
    return [for (var i = 0; i < 8; i++) lerpDouble(from[i], to[i], t)!];
  }

  Future<void> _shutter() async {
    if (_capturing) {
      return;
    }
    setState(() {
      _capturing = true;
      _flash = true;
    });
    unawaited(HapticFeedback.mediumImpact());
    playSound(context, DokkiSound.snap);
    final frame = _frame;
    final shot = await _scanner.capture();
    if (!mounted) {
      return;
    }
    switch (shot) {
      case Ok(:final value):
        Navigator.of(context).pop(
          ScanOutcome(
            [value.source],
            discard: value.discard,
            hints: [if (_traces && _seen) _to else null],
            type: widget.chooseKind ? _type : null,
            frame: frame,
          ),
        );
      case Err():
        _autoShot.value = 0;
        setState(() {
          _capturing = false;
          _flash = false;
        });
        // The camera is still live: the way out is simply another shot.
        showDone(
          ScaffoldMessenger.of(context),
          context.l10n.scanFailed,
          icon: Icons.error_outline_rounded,
          nextLabel: context.l10n.commonRetry,
          onNext: _shutter,
        );
    }
  }

  Future<void> _gallery() async {
    final picked = await pickFromGallery(ref, many: _pickMany);
    if (picked != null && mounted) {
      Navigator.of(
        context,
      ).pop(widget.chooseKind ? picked.withType(_type) : picked);
    }
  }

  /// Another kind on the strip: the same live camera, new hints.
  void _choose(EntryType type) {
    if (type == _type || _capturing) {
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    _autoShot.value = 0;
    setState(() {
      _type = type;
      _seen = false;
      _steady = false;
      _from = null;
      _to = null;
    });
  }

  Future<void> _toggleTorch() async {
    final on = !_torch;
    setState(() => _torch = on);
    await _scanner.torch(on: on);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final view = _view;
    final hint = _problem != null
        ? null
        : !_traces
        ? l.scanHintFor(_type.name)
        : !_seen
        ? l.scanFindPage
        : !_auto
        ? l.scanHoldSteady
        : _steady
        ? l.scanCapturingSoon
        : l.scanKeepSteady;
    final scheme = Theme.of(context).colorScheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DokkiSpace.xs,
                      vertical: DokkiSpace.xs,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: l.commonClose,
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close),
                          color: Colors.white,
                        ),
                        Expanded(
                          child: Text(
                            l.scanTitle(_type.name),
                            textAlign: TextAlign.center,
                            style: text.titleMedium?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (_traces && view != null)
                          IconButton(
                            tooltip: l.scanAutoCapture,
                            isSelected: _auto,
                            onPressed: () => setState(() {
                              _auto = !_auto;
                              _autoShot.value = 0;
                            }),
                            icon: const Icon(
                              Icons.motion_photos_off_outlined,
                              color: Colors.white70,
                            ),
                            selectedIcon: Icon(
                              Icons.motion_photos_auto_outlined,
                              color: scheme.tertiary,
                            ),
                          ),
                        if (view?.hasTorch ?? false)
                          IconButton(
                            tooltip: l.scanTorch,
                            onPressed: _toggleTorch,
                            icon: AnimatedSwitcher(
                              duration: DokkiDuration.fast,
                              child: Icon(
                                _torch
                                    ? Icons.flash_on_rounded
                                    : Icons.flash_off_rounded,
                                key: ValueKey(_torch),
                              ),
                            ),
                            color: Colors.white,
                          )
                        else
                          const SizedBox(width: 48),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: DokkiDuration.normal,
                      child: _problem != null
                          ? _Problem(
                              key: const ValueKey('problem'),
                              problem: _problem!,
                              onRetry: _start,
                              onSettings: _refusals > 1
                                  ? _allowInSettings
                                  : null,
                              onGallery: _gallery,
                            )
                          : view == null
                          ? const SizedBox.square(
                              key: ValueKey('starting'),
                              dimension: 32,
                              child: CircularProgressIndicator(
                                color: Colors.white54,
                                strokeWidth: 2,
                              ),
                            )
                          : AspectRatio(
                              key: const ValueKey('live'),
                              aspectRatio: view.uprightAspect,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  DokkiRadius.card,
                                ),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    RotatedBox(
                                      quarterTurns: view.handlesRotation
                                          ? 0
                                          : view.rotationDegrees ~/ 90,
                                      child: Texture(textureId: view.textureId),
                                    ),
                                    if (_frame case final frame?)
                                      ShotFrameOverlay(
                                        frame: frame,
                                        aspect: view.uprightAspect,
                                      ),
                                    if (_traces)
                                      AnimatedOpacity(
                                        duration: DokkiDuration.normal,
                                        opacity: _seen ? 1 : 0,
                                        child: AnimatedBuilder(
                                          animation: _glide,
                                          builder: (context, _) => CustomPaint(
                                            painter: _OutlinePainter(
                                              points: _current(),
                                              color: scheme.tertiary,
                                              locked: _steady,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DokkiSpace.xl,
                      DokkiSpace.md,
                      DokkiSpace.xl,
                      DokkiSpace.lg,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSwitcher(
                          duration: DokkiDuration.normal,
                          child: Text(
                            hint ?? '',
                            key: ValueKey(hint),
                            textAlign: TextAlign.center,
                            style: text.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ),
                        if (widget.chooseKind) ...[
                          const SizedBox(height: DokkiSpace.md),
                          // What of a photo: a face, a signature, a thumb.
                          AnimatedSize(
                            duration: reduceMotion(context)
                                ? Duration.zero
                                : DokkiDuration.normal,
                            curve: DokkiCurves.enter,
                            child: _KindStrip.asPhoto(_type)
                                ? Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: DokkiSpace.sm,
                                    ),
                                    child: _FrameStrip(
                                      selected: _type,
                                      onSelect: _capturing ? null : _choose,
                                    ),
                                  )
                                : const SizedBox(width: double.infinity),
                          ),
                          _KindStrip(
                            selected: _type,
                            onSelect: _capturing ? null : _choose,
                          ),
                        ],
                        const SizedBox(height: DokkiSpace.lg),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _RoundButton(
                              icon: Icons.photo_library_outlined,
                              label: l.sourceGallery,
                              onTap: _capturing ? null : _gallery,
                            ),
                            AnimatedBuilder(
                              animation: _autoShot,
                              builder: (context, _) => _Shutter(
                                busy: _capturing,
                                ready: view != null,
                                label: l.scanShutter,
                                progress: _autoShot.value,
                                ringColor: scheme.tertiary,
                                onTap: view == null ? null : _shutter,
                              ),
                            ),
                            if (ShotFrame.of(_type) == null)
                              const SizedBox(width: 56)
                            else
                              _RoundButton(
                                icon: _framing
                                    ? Icons.crop_rounded
                                    : Icons.crop_free_rounded,
                                label: l.scanFrame,
                                on: _framing,
                                onTap: _capturing
                                    ? null
                                    : () =>
                                          setState(() => _framing = !_framing),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // The shutter's flash: a white veil that fades as the shot is
            // taken.
            IgnorePointer(
              child: AnimatedOpacity(
                duration: _flash
                    ? const Duration(milliseconds: 60)
                    : DokkiDuration.normal,
                opacity: _flash ? 0.65 : 0,
                onEnd: () {
                  if (_flash && mounted) {
                    setState(() => _flash = false);
                  }
                },
                child: const ColoredBox(
                  color: Colors.white,
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What is being added — Photo (a photo, signature or thumb impression:
/// [_FrameStrip] says which), ID or Document — as a camera's mode strip:
/// one tap, the same live picture.
class _KindStrip extends StatelessWidget {
  const _KindStrip({required this.selected, required this.onSelect});

  static const kinds = [EntryType.photo, EntryType.id, EntryType.document];

  /// Shot under Photo.
  static bool asPhoto(EntryType type) =>
      type != EntryType.id && type != EntryType.document;

  final EntryType selected;
  final ValueChanged<EntryType>? onSelect;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final selected = asPhoto(this.selected) ? EntryType.photo : this.selected;
    final strip = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final kind in kinds)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.xs),
            child: Semantics(
              selected: kind == selected,
              button: true,
              child: AnimatedContainer(
                duration: DokkiDuration.normal,
                curve: DokkiSprings.snappy,
                decoration: BoxDecoration(
                  color: kind == selected
                      ? Colors.white.withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(DokkiRadius.pill),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(DokkiRadius.pill),
                  onTap: onSelect == null ? null : () => onSelect!(kind),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DokkiSpace.lg,
                      vertical: DokkiSpace.sm,
                    ),
                    child: Text(
                      context.l10n.addKindName(kind.name),
                      style: text.labelLarge?.copyWith(
                        color: kind == selected ? Colors.white : Colors.white60,
                        fontWeight: kind == selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    // All three in reach, however long the words are.
    return FittedBox(fit: BoxFit.scaleDown, child: strip);
  }
}

/// The three things a "photo" is on a form, each with its own frame.
class _FrameStrip extends StatelessWidget {
  const _FrameStrip({required this.selected, required this.onSelect});

  static const kinds = [
    EntryType.photo,
    EntryType.signature,
    EntryType.thumbprint,
  ];

  final EntryType selected;
  final ValueChanged<EntryType>? onSelect;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ChipRows(
      alignment: WrapAlignment.center,
      children: [
        for (final kind in kinds)
          ChoiceChip(
            avatar: Icon(
              EntryTypeStyle.of(kind).icon,
              size: 16,
              color: kind == selected ? DokkiColors.cream : DokkiColors.ink,
            ),
            label: Text(l.shotFrameName(kind.name)),
            selected: kind == selected,
            onSelected: onSelect == null ? null : (_) => onSelect!(kind),
          ),
      ],
    );
  }
}

/// The page's outline: a soft fill and a line through the four corners,
/// with a dot on each.
class _OutlinePainter extends CustomPainter {
  const _OutlinePainter({
    required this.points,
    required this.color,
    this.locked = false,
  });

  final List<double>? points;
  final Color color;

  /// The page is holding still: a bolder line and fill say "got it".
  final bool locked;

  @override
  void paint(Canvas canvas, Size size) {
    final p = points;
    if (p == null) {
      return;
    }
    final corners = [
      for (var i = 0; i < 4; i++)
        Offset(p[i * 2] * size.width, p[i * 2 + 1] * size.height),
    ];
    final path = Path()..addPolygon(corners, true);
    canvas
      ..drawPath(
        path,
        Paint()..color = color.withValues(alpha: locked ? 0.3 : 0.16),
      )
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = locked ? 4.5 : 3
          ..strokeJoin = StrokeJoin.round,
      );
    for (final corner in corners) {
      canvas
        ..drawCircle(corner, 7, Paint()..color = Colors.white)
        ..drawCircle(
          corner,
          7,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
    }
  }

  @override
  bool shouldRepaint(_OutlinePainter old) =>
      old.points != points || old.color != color || old.locked != locked;
}

/// The big round shutter. It shrinks under the finger and shows a ring
/// while the shot is being taken.
class _Shutter extends StatelessWidget {
  const _Shutter({
    required this.busy,
    required this.ready,
    required this.label,
    required this.onTap,
    this.progress = 0,
    this.ringColor = Colors.white,
  });

  final bool busy;
  final bool ready;
  final String label;
  final VoidCallback? onTap;

  /// Auto capture's countdown, 0..1, drawn as a ring round the button.
  final double progress;
  final Color ringColor;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: PressScale(
      scale: 0.88,
      enabled: onTap != null && !busy,
      child: GestureDetector(
        onTap: busy ? null : onTap,
        child: AnimatedOpacity(
          duration: DokkiDuration.fast,
          opacity: ready ? 1 : 0.4,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (progress > 0)
                SizedBox.square(
                  dimension: 86,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 4,
                    color: ringColor,
                    backgroundColor: Colors.white12,
                  ),
                ),
              Container(
                width: 76,
                height: 76,
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white24,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: Colors.black26),
                  ),
                  child: busy
                      ? const Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.on = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  /// Lit: what it switches is on.
  final bool on;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 56,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filledTonal(
          tooltip: label,
          onPressed: onTap,
          style: IconButton.styleFrom(
            backgroundColor: on ? DokkiColors.cream : Colors.white12,
            foregroundColor: on ? DokkiColors.ink : Colors.white,
          ),
          icon: Icon(icon),
        ),
        const SizedBox(height: DokkiSpace.xs),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: Colors.white70),
          ),
        ),
      ],
    ),
  );
}

/// Why there is no viewfinder, and the ways on from here.
class _Problem extends StatelessWidget {
  const _Problem({
    required this.problem,
    required this.onRetry,
    required this.onSettings,
    required this.onGallery,
    super.key,
  });

  final ScannerProblem problem;
  final VoidCallback onRetry;

  /// In place of [onRetry], where asking again cannot help.
  final VoidCallback? onSettings;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final (title, body) = switch (problem) {
      ScannerProblem.permissionDenied => (
        l.scanNoPermissionTitle,
        l.scanNoPermissionBody,
      ),
      ScannerProblem.noCamera => (l.scanNoCameraTitle, l.scanNoCameraBody),
      ScannerProblem.failed => (l.scanNoCameraTitle, l.scanFailed),
    };
    final settings = onSettings;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DokkiSpace.xl,
        vertical: DokkiSpace.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // With large text the words scroll, and have the picture's room
          // too; the ways on stay in sight.
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (!largeText(MediaQuery.textScalerOf(context))) ...[
                    const Icon(
                      Icons.no_photography_outlined,
                      color: Colors.white54,
                      size: 48,
                    ),
                    const SizedBox(height: DokkiSpace.lg),
                  ],
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: text.titleMedium?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: DokkiSpace.sm),
                  Text(
                    body,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: DokkiSpace.xl),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: DokkiSpace.md,
            runSpacing: DokkiSpace.sm,
            children: [
              if (problem != ScannerProblem.noCamera)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 44),
                  ),
                  onPressed: settings ?? onRetry,
                  child: Text(
                    settings == null
                        ? l.openingTryAgain
                        : l.failureActionOpenSettings,
                  ),
                ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(0, 44),
                ),
                onPressed: onGallery,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l.sourceGallery),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
