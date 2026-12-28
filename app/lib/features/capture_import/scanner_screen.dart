/// dokki's own camera: point it at the thing, tap the shutter. What is
/// being taken — a document, an ID, a photo — is said large when the
/// camera opens and stays above the picture, one tap from the others.
///
/// The edges of a page or a card are traced live. The camera says with
/// every frame where they are, and the outline is drawn exactly there, so
/// it sits on the page as if it were printed on it; once the page has held
/// still the shot takes itself (Auto, on by default: no tap to shake the
/// phone). A card's back follows its front, and a document's pages one
/// another, without leaving the camera. The pictures go straight to the
/// editor, where each is straightened. Nothing passes through another
/// camera app, so nothing lands in the phone's gallery.
library;

import 'dart:async';
import 'dart:math' as math;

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
import '../../core_ui/widgets/tight_label.dart';
import '../../l10n/l10n.dart';
import '../intake/pick_files.dart';
import 'image_source_picker.dart';
import 'scan_outcome.dart';
import 'shot_frame.dart';

export 'scan_outcome.dart';

final imageSourcePickerProvider = Provider<ImageSourcePicker>(
  (_) => ImageSourcePicker(),
);

/// Whether a document is scanned as several pages one after the other, as
/// the camera was last left.
final scanSeveralProvider = StateProvider<bool>((_) => false);

/// Opens the scanner for [type] on [navigator]. With [several], more than
/// one picture may come back: a document's pages, a card's two sides. With
/// [chooseKind], Document, ID and Photo stand over the picture to choose
/// from, and the outcome says which it became ([ScanOutcome.type]).
Future<ScanOutcome?> showScanner(
  NavigatorState navigator, {
  required EntryType type,
  bool several = false,
  bool chooseKind = false,
}) => navigator.push<ScanOutcome>(
  PageRouteBuilder<ScanOutcome>(
    transitionDuration: DokkiDuration.slow,
    reverseTransitionDuration: DokkiDuration.normal,
    pageBuilder: (_, _, _) =>
        ScannerScreen(type: type, several: several, chooseKind: chooseKind),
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

/// Picks from the gallery straight away — up to [most] images at once — as
/// the same outcome the scanner gives.
Future<ScanOutcome?> pickFromGallery(
  ImageSourcePicker picker, {
  int? most = 1,
}) async {
  if (most == 1) {
    final one = await picker.pick(CaptureSource.gallery);
    return one == null ? null : ScanOutcome([ScanShot(one)]);
  }
  final picked = await picker.pickMany(most: most);
  return picked.isEmpty
      ? null
      : ScanOutcome([for (final source in picked) ScanShot(source)]);
}

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({
    required this.type,
    this.several = false,
    this.chooseKind = false,
    super.key,
  });

  final EntryType type;

  /// More than one picture may be taken.
  final bool several;

  /// Document · ID · Photo to choose from, without leaving.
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

  /// The corners of the page as the camera's last frame has them. Only
  /// the outline is painted again for them, thirty times a second.
  final ValueNotifier<List<double>?> _outline = ValueNotifier(null);

  /// There is an outline, and what it is round has held still (the native
  /// tracker says so).
  bool _seen = false;
  bool _steady = false;
  StreamSubscription<ScanFrame>? _corners;

  /// Line and fill grow bolder while the page holds still.
  late final AnimationController _held = AnimationController(
    vsync: this,
    duration: DokkiDuration.fast,
  );

  /// How often the camera was refused. After the second time Android shows
  /// no question any more, and "Try again" would do nothing.
  int _refusals = 0;

  /// The user is in the phone's settings, allowing the camera there.
  bool _inSettings = false;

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

  /// What is being taken, said over the picture: in, a good look at it
  /// once the camera runs, and out towards the kinds above.
  late final AnimationController _notice =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2600),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() {});
          _countDown();
        }
      });

  bool get _saying => _notice.value < 1;

  /// The kind was changed here: the way to change it needs no saying.
  bool _chosen = false;

  /// Nothing of dokki's lies over the camera: no sheet asks which pages of
  /// a PDF, no file that another app shared is in the editor.
  bool _inFront = true;

  /// The question is up whether to leave. The camera waits behind it.
  bool _asking = false;

  /// The user is choosing from the gallery or among the phone's files: no
  /// shot is taken, and the camera only comes back if nothing is.
  bool _picking = false;

  /// The shutter's white flash.
  bool _flash = false;

  /// The kind being shot: fixed by the caller, or chosen here.
  late EntryType _type = widget.type;

  /// Taken and sealed so far, while the camera goes on to the next.
  final List<ScanShot> _shots = [];

  /// Where the outline was for the last of [_shots]: a page does not take
  /// itself twice, so it has to go, or another to come in its place.
  List<double>? _last;

  /// Since there is no outline.
  final Stopwatch _gone = Stopwatch();

  /// Drops [_shots] should they not be wanted after all.
  Future<void> Function(List<EditorPage>)? _drop;

  /// The edges of a page or a card are looked for; a face, a signature and
  /// a thumb impression have a frame instead.
  bool get _traces => _type == EntryType.document || _type == EntryType.id;

  /// The frame in the shape a form wants, unless it is switched off for
  /// the whole picture. A card's stands in until its edges are found.
  bool _framing = true;

  ShotFrame? get _frame =>
      _framing || _type == EntryType.id ? ShotFrame.of(_type) : null;

  bool get _several => widget.several || widget.chooseKind;

  /// A card's back is what the camera waits for.
  bool get _back => _type == EntryType.id && _shots.isNotEmpty;

  /// After this shot the camera goes on to another.
  bool get _goesOn =>
      _several &&
      switch (_type) {
        EntryType.id => _shots.isEmpty,
        EntryType.document =>
          _shots.isNotEmpty || ref.read(scanSeveralProvider),
        _ => false,
      };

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
        unawaited(_notice.animateTo(_Notice.arrived));
        unawaited(_start());
      }
    });
    // Kept under the lock (LockGate), the camera is let go too, and taken
    // up again only once the vault is open: nothing is shot blind.
    ref.listenManual<bool>(vaultOpenProvider, (_, open) {
      if (!open) {
        unawaited(_scanner.stop());
        if (mounted) {
          setState(_letGo);
        }
      } else {
        _maybeRestart();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final inFront = ModalRoute.isCurrentOf(context) ?? true;
    // Leaving, the picture stays until the screen has faded out.
    if (inFront == _inFront || !(ModalRoute.isActiveOf(context) ?? true)) {
      return;
    }
    _inFront = inFront;
    if (inFront) {
      _maybeRestart();
    } else if (_asking) {
      _countDown();
    } else {
      unawaited(_scanner.stop());
      _letGo();
    }
  }

  void _maybeRestart() {
    final resumed =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    if (mounted &&
        resumed &&
        _inFront &&
        !_picking &&
        _view == null &&
        _problem == null &&
        ref.read(vaultOpenProvider)) {
      unawaited(_start());
    }
  }

  /// The camera is gone, and with it what it saw.
  void _letGo() {
    _view = null;
    _seen = false;
    _steady = false;
    _held.value = 0;
    _autoShot.value = 0;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_corners?.cancel());
    unawaited(_scanner.stop());
    if (_shots.isNotEmpty) {
      unawaited(_drop?.call(_pages(_shots)));
    }
    _notice.dispose();
    _autoShot.dispose();
    _held.dispose();
    _outline.dispose();
    SystemChrome.setPreferredOrientations(const []);
    super.dispose();
  }

  static List<EditorPage> _pages(List<ScanShot> shots) => [
    for (final shot in shots)
      if (shot.sealed case final sealed?)
        EditorPage.capture(sealed, role: AssetRole.page),
  ];

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The camera is let go while dokki is out of sight, and opened again
    // on return.
    if (state == AppLifecycleState.paused) {
      unawaited(_scanner.stop());
      setState(_letGo);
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
    final traced = _traces;
    final started = await _scanner.start(traceDocuments: traced);
    if (!mounted) {
      return;
    }
    if (!_inFront || _picking) {
      // Something came up over it meanwhile.
      unawaited(_scanner.stop());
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
    if (!started.isOk) {
      return;
    }
    // Another kind was chosen while the camera was opening.
    if (_traces != traced) {
      unawaited(_scanner.trace(on: _traces));
    }
    await _corners?.cancel();
    _corners = _scanner.corners().listen(_onCorners);
    if (_saying) {
      unawaited(_notice.forward());
    }
  }

  void _onCorners(ScanFrame frame) {
    if (!mounted || !_traces) {
      return;
    }
    final points = frame.points;
    // Gone here means gone: the native tracker already rode out a missed
    // frame or two. The last outline stays where it is while it fades.
    if (points == null) {
      _gone.start();
    } else {
      _outline.value = points;
      if (_last case final last?
          when _apart(last, points) > _nextPage ||
              _gone.elapsedMilliseconds > 500) {
        _last = null;
      }
      _gone
        ..stop()
        ..reset();
    }
    final steady = points != null && frame.steady;
    if (_seen != (points != null) || _steady != steady) {
      setState(() {
        _seen = points != null;
        _steady = steady;
      });
      unawaited(steady ? _held.forward() : _held.reverse());
    }
    _countDown();
  }

  /// How far, in shares of the picture, the outline has to have moved for
  /// what is in it to be another page or side.
  static const _nextPage = 0.12;

  static double _apart(List<double> a, List<double> b) {
    var most = 0.0;
    for (var i = 0; i < 8; i++) {
      most = math.max(most, (a[i] - b[i]).abs());
    }
    return most;
  }

  /// The picture may take itself: the page is there and still, it is not
  /// the one just taken, and nothing is said over it.
  bool get _mayShoot =>
      _auto &&
      _inFront &&
      !_picking &&
      _traces &&
      _steady &&
      !_capturing &&
      _last == null &&
      !_saying;

  void _countDown() {
    if (!_mayShoot) {
      _drainAutoShot();
    } else if (!_filling(AnimationStatus.forward) && _autoShot.value < 1) {
      unawaited(_autoShot.forward());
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

  Future<void> _shutter() async {
    if (_capturing || _picking) {
      return;
    }
    // Nothing is said over a picture being taken.
    _notice.value = 1;
    setState(() {
      _capturing = true;
      _flash = true;
    });
    unawaited(HapticFeedback.mediumImpact());
    playSound(context, DokkiSound.snap);
    final traced = _traces && _seen ? _outline.value : null;
    final shot = await _scanner.capture();
    if (!mounted) {
      return;
    }
    switch (shot) {
      case Ok(:final value):
        // The camera needs a moment to focus and expose: the outline of
        // now fits the picture better than the one from before it.
        final outline = _traces && _seen ? _outline.value : traced;
        await _took(
          value,
          outline: outline,
          frame: outline == null ? _frame : null,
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

  /// A picture is there: the camera goes on to the next, or hands it over.
  Future<void> _took(
    ScannedShot shot, {
    required List<double>? outline,
    required ShotFrame? frame,
  }) async {
    if (!_goesOn) {
      _finish([
        ScanShot(shot.source, outline: outline, frame: frame),
      ], discard: shot.discard);
      return;
    }
    final graph = ref.read(appGraphProvider);
    _drop = graph.saveEditor.discard;
    final sealed = await graph.sealCapture(shot.source);
    await shot.discard();
    if (!mounted) {
      if (sealed.okOrNull case final blob?) {
        unawaited(_drop!([EditorPage.capture(blob, role: AssetRole.page)]));
      }
      return;
    }
    _autoShot.value = 0;
    setState(() {
      _capturing = false;
      if (sealed.okOrNull case final blob?) {
        _shots.add(
          ScanShot(shot.source, sealed: blob, outline: outline, frame: frame),
        );
        _last = outline;
      }
    });
    if (sealed.errOrNull case final error?) {
      showFailureSnack(context, error);
    } else if (_back) {
      unawaited(_notice.forward(from: 0));
    }
  }

  /// Leaves with all that was taken, and [more].
  void _finish(List<ScanShot> more, {Future<void> Function()? discard}) {
    final shots = [..._shots, ...more];
    _shots.clear();
    Navigator.of(context).pop(
      ScanOutcome(
        shots,
        type: widget.chooseKind ? _type : null,
        discard: discard,
      ),
    );
  }

  /// How many pictures there is room for beside those that are taken.
  int? get _room => !_several
      ? 1
      : switch (mostPicturesOf(_type)) {
          final most? => most - _shots.length,
          null => null,
        };

  Future<void> _gallery() => _pick(
    () => pickFromGallery(ref.read(imageSourcePickerProvider), most: _room),
  );

  /// A PDF, or a picture that the gallery does not show.
  Future<void> _files() => _pick(
    () => pickFromFiles(Navigator.of(context), type: _type, most: _room),
  );

  Future<void> _pick(Future<ScanOutcome?> Function() choose) async {
    if (_capturing || _picking) {
      return;
    }
    setState(() => _picking = true);
    _countDown();
    final picked = await choose();
    if (!mounted) {
      await picked?.discard?.call();
      return;
    }
    if (picked != null) {
      _finish(picked.shots, discard: picked.discard);
      return;
    }
    setState(() => _picking = false);
    _maybeRestart();
  }

  /// Leaving with pictures taken: they would be gone.
  Future<void> _close() async {
    if (_shots.isNotEmpty) {
      final l = context.l10n;
      _asking = true;
      final leave = await showDialog<bool>(
        context: context,
        builder: (context) => QuestionDialog(
          title: l.editorDiscardNewTitle,
          message: l.editorDiscardNewBody,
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
      _asking = false;
      if (!(leave ?? false) || !mounted) {
        return;
      }
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  /// Another kind: the same live camera, a new frame and new hints.
  void _choose(EntryType type) {
    if (type == _type || _capturing || _shots.isNotEmpty) {
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    _autoShot.value = 0;
    _held.value = 0;
    setState(() {
      _type = type;
      _chosen = true;
      _seen = false;
      _steady = false;
    });
    if (_view != null) {
      unawaited(_scanner.trace(on: _traces));
      // On screen already, the notice only changes what it says.
      unawaited(
        _notice.forward(from: math.min(_notice.value, _Notice.arrived)),
      );
    }
  }

  Future<void> _toggleTorch() async {
    final on = !_torch;
    setState(() => _torch = on);
    await _scanner.torch(on: on);
  }

  /// What to do now, under the picture.
  String? _hint(AppLocalizations l) {
    if (_problem != null) {
      return null;
    }
    if (!_traces) {
      return l.scanHintFor(_type.name);
    }
    if (_seen && _last == null) {
      return !_auto
          ? l.scanHoldSteady(_type.name)
          : _steady && !_saying
          ? l.scanCapturingSoon
          : l.scanKeepSteady(_type.name);
    }
    if (_back) {
      return l.scanBackHint;
    }
    return _shots.isNotEmpty
        ? l.scanNextPage(_shots.length)
        : _type == EntryType.id
        ? l.scanHintFor(_type.name)
        : l.scanFindPage;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final view = _view;
    final hint = _hint(l);
    final title = _back ? l.scanBackTitle : l.scanTitle(_type.name);
    return PopScope(
      canPop: _shots.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          unawaited(_close());
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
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
                      padding: const EdgeInsets.all(DokkiSpace.xs),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: l.commonClose,
                            onPressed: _close,
                            icon: const Icon(Icons.close),
                            color: Colors.white,
                          ),
                          EntryTypeMark(_type, size: 32),
                          const SizedBox(width: DokkiSpace.sm),
                          Expanded(
                            child: PageTitle(
                              title,
                              style: text.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (view == null)
                            const SizedBox(width: DokkiSpace.md),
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
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (widget.chooseKind) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DokkiSpace.lg,
                      ),
                      child: _KindBar(
                        selected: _type,
                        onSelect: _capturing || _shots.isNotEmpty
                            ? null
                            : _choose,
                      ),
                    ),
                    // What of a photo: a face, a signature, a thumb.
                    AnimatedSize(
                      duration: reduceMotion(context)
                          ? Duration.zero
                          : DokkiDuration.normal,
                      curve: DokkiCurves.enter,
                      child: _traces
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(
                                top: DokkiSpace.sm,
                              ),
                              child: _FrameStrip(
                                selected: _type,
                                onSelect: _capturing ? null : _choose,
                              ),
                            ),
                    ),
                  ],
                  const SizedBox(height: DokkiSpace.sm),
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedSwitcher(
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
                                  onFiles: _traces ? _files : null,
                                )
                              : view == null && (_picking || !_inFront)
                              // Behind what lies over it, nothing turns.
                              ? const SizedBox.shrink()
                              : view == null
                              ? const SizedBox.square(
                                  key: ValueKey('starting'),
                                  dimension: 32,
                                  child: CircularProgressIndicator(
                                    color: Colors.white54,
                                    strokeWidth: 2,
                                  ),
                                )
                              : _picture(view, scheme.tertiary),
                        ),
                        if (_problem == null)
                          _Notice(
                            animation: _notice,
                            type: _type,
                            title: title,
                            hint: _back
                                ? l.scanBackHint
                                : _type == EntryType.id && _several
                                ? l.scanFrontFirst
                                : l.scanHintFor(_type.name),
                            more: widget.chooseKind && !_chosen && !_back
                                ? l.scanElse
                                : null,
                            onTap: () => _notice.forward(from: _Notice.leaving),
                          ),
                      ],
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        DokkiSpace.lg,
                        DokkiSpace.md,
                        DokkiSpace.lg,
                        DokkiSpace.lg,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (hint != null)
                            Semantics(
                              liveRegion: true,
                              child: AnimatedSwitcher(
                                duration: DokkiDuration.normal,
                                child: Text(
                                  hint,
                                  key: ValueKey(hint),
                                  textAlign: TextAlign.center,
                                  style: text.bodyLarge?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          // Without a camera there is nothing to press: what
                          // is wrong, and the gallery, have the room.
                          if (_problem == null || _shots.isNotEmpty) ...[
                            const SizedBox(height: DokkiSpace.lg),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _FromThePhone(
                                    // A face or a signature is no PDF.
                                    pdf: _traces,
                                    onGallery: _capturing ? null : _gallery,
                                    onPdf: _capturing ? null : _files,
                                  ),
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
                                Expanded(
                                  child: Center(child: _besideShutter(l)),
                                ),
                              ],
                            ),
                          ],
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
      ),
    );
  }

  /// What the camera sees, with the frame or the outline over it.
  Widget _picture(ScannerView view, Color outline) => AspectRatio(
    key: const ValueKey('live'),
    aspectRatio: view.uprightAspect,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(DokkiRadius.card),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RotatedBox(
            quarterTurns: view.handlesRotation ? 0 : view.rotationDegrees ~/ 90,
            child: Texture(textureId: view.textureId),
          ),
          if (_frame case final frame?)
            // A card's own edges, once found, say it better.
            AnimatedOpacity(
              duration: DokkiDuration.normal,
              opacity: _traces && _seen ? 0 : 1,
              child: ShotFrameOverlay(frame: frame, aspect: view.uprightAspect),
            ),
          if (_traces)
            AnimatedOpacity(
              duration: DokkiDuration.normal,
              opacity: _seen ? 1 : 0,
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _OutlinePainter(
                    corners: _outline,
                    held: _held,
                    color: outline,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  /// The button on the shutter's right: on with what is taken, one page or
  /// several, or the frame.
  Widget _besideShutter(AppLocalizations l) {
    if (_shots.isNotEmpty) {
      return _RoundButton(
        icon: Icons.check_rounded,
        label: _back ? l.scanFrontOnly : l.commonDone,
        count: _back ? null : _shots.length,
        on: true,
        onTap: _capturing ? null : () => _finish(const []),
      );
    }
    if (_type == EntryType.document && _several) {
      final several = ref.watch(scanSeveralProvider);
      return _RoundButton(
        icon: Icons.auto_awesome_motion_outlined,
        label: l.scanSeveral,
        on: several,
        onTap: _capturing
            ? null
            : () => ref.read(scanSeveralProvider.notifier).state = !several,
      );
    }
    if (_traces) {
      return const SizedBox.shrink();
    }
    return _RoundButton(
      icon: _framing ? Icons.crop_rounded : Icons.crop_free_rounded,
      label: l.scanFrame,
      on: _framing,
      onTap: _capturing ? null : () => setState(() => _framing = !_framing),
    );
  }
}

/// What is being taken, large in the middle of the picture, for as long as
/// it takes to read. It leaves upwards, where it can be changed.
class _Notice extends StatelessWidget {
  const _Notice({
    required this.animation,
    required this.type,
    required this.title,
    required this.hint,
    required this.more,
    required this.onTap,
  });

  /// Where in [animation] it is all there, and where it starts to leave.
  static const arrived = 0.1;
  static const leaving = 0.88;

  final Animation<double> animation;
  final EntryType type;
  final String title;
  final String hint;

  /// How to change it; `null` where that is not possible, or known.
  final String? more;

  /// Read already: it leaves at once.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final still = reduceMotion(context);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, card) {
        final at = animation.value;
        if (at == 0 || at == 1) {
          return const SizedBox.shrink();
        }
        final into = DokkiCurves.enter.transform(
          (at / arrived).clamp(0.0, 1.0),
        );
        final out = Curves.easeInCubic.transform(
          ((at - leaving) / (1 - leaving)).clamp(0.0, 1.0),
        );
        return Opacity(
          opacity: into * (1 - out),
          child: still
              ? card
              : Transform.translate(
                  offset: Offset(0, -140 * out),
                  child: Transform.scale(
                    scale: (0.9 + 0.1 * into) * (1 - 0.5 * out),
                    child: card,
                  ),
                ),
        );
      },
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Semantics(
          liveRegion: true,
          container: true,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: 296,
              margin: const EdgeInsets.all(DokkiSpace.md),
              padding: const EdgeInsets.all(DokkiSpace.xl),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(DokkiRadius.sheet),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  EntryTypeMark(type, size: 72),
                  const SizedBox(height: DokkiSpace.lg),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: text.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: DokkiSpace.xs),
                  Text(
                    hint,
                    textAlign: TextAlign.center,
                    style: text.bodyLarge?.copyWith(color: Colors.white70),
                  ),
                  if (more case final more?) ...[
                    const SizedBox(height: DokkiSpace.lg),
                    const Icon(
                      Icons.keyboard_double_arrow_up_rounded,
                      color: DokkiColors.cream,
                    ),
                    Text(
                      more,
                      textAlign: TextAlign.center,
                      style: text.titleSmall?.copyWith(
                        color: DokkiColors.cream,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What is being taken — Document, ID or Photo (a photo, signature or
/// thumb impression: [_FrameStrip] says which) — above the picture, large
/// enough to be read at arm's length: one tap, the same live picture.
class _KindBar extends StatelessWidget {
  const _KindBar({required this.selected, required this.onSelect});

  static const _kinds = [EntryType.document, EntryType.id, EntryType.photo];

  final EntryType selected;

  /// `null` while it cannot be changed: a picture of this kind is taken.
  final ValueChanged<EntryType>? onSelect;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final at = math.max(0, _kinds.indexOf(selected));
    final chosen = _kinds.contains(selected) ? at : _kinds.length - 1;
    final words = MediaQuery.textScalerOf(context).scale(20);
    Color ink(int i) => i == chosen ? DokkiColors.ink : Colors.white;
    return AnimatedOpacity(
      duration: DokkiDuration.fast,
      opacity: onSelect == null ? 0.5 : 1,
      child: Container(
        // The icon over the word: "ID" is four times as long in Tamil.
        height: math.max(60, words + 40),
        padding: const EdgeInsets.all(DokkiSpace.xs),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(DokkiRadius.button),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: reduceMotion(context)
                  ? Duration.zero
                  : DokkiDuration.slow,
              curve: DokkiSprings.gentle,
              alignment: AlignmentDirectional(chosen - 1, 0),
              child: FractionallySizedBox(
                widthFactor: 1 / _kinds.length,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: DokkiColors.cream,
                    borderRadius: BorderRadius.circular(DokkiRadius.chip),
                  ),
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, kind) in _kinds.indexed)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: i == chosen,
                      inMutuallyExclusiveGroup: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onSelect == null || i == chosen
                            ? null
                            : () => onSelect!(kind),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                EntryTypeStyle.of(kind).icon,
                                size: 22,
                                color: ink(i),
                              ),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    context.l10n.addKindName(kind.name),
                                    style: text.titleSmall?.copyWith(
                                      color: ink(i),
                                      fontWeight: i == chosen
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
                  ),
              ],
            ),
          ],
        ),
      ),
    );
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
    // Cream is the one that is on, here as in the bar above.
    Color ink(EntryType kind) =>
        kind == selected ? DokkiColors.ink : Colors.white;
    final chips = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: DokkiSpace.sm,
      children: [
        for (final kind in kinds)
          ChoiceChip(
            avatar: Icon(
              EntryTypeStyle.of(kind).icon,
              size: 16,
              color: ink(kind),
            ),
            label: Text(
              l.shotFrameName(kind.name),
              style: TextStyle(color: ink(kind)),
            ),
            color: WidgetStatePropertyAll(
              kind == selected
                  ? DokkiColors.cream
                  : Colors.white.withValues(alpha: 0.16),
            ),
            side: BorderSide.none,
            selected: kind == selected,
            onSelected: onSelect == null ? null : (_) => onSelect!(kind),
          ),
      ],
    );
    // One line, however long the words: a second would take its room from
    // the picture.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.lg),
      child: FittedBox(fit: BoxFit.scaleDown, child: chips),
    );
  }
}

/// The page's outline: a soft fill and a line through the four corners,
/// with a dot on each. It paints itself anew with every camera frame, and
/// bolder the longer the page has [held] still: "got it".
class _OutlinePainter extends CustomPainter {
  _OutlinePainter({
    required this.corners,
    required this.held,
    required this.color,
  }) : super(repaint: Listenable.merge([corners, held]));

  final ValueNotifier<List<double>?> corners;
  final Animation<double> held;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = corners.value;
    if (p == null) {
      return;
    }
    final at = [
      for (var i = 0; i < 4; i++)
        Offset(p[i * 2] * size.width, p[i * 2 + 1] * size.height),
    ];
    final path = Path()..addPolygon(at, true);
    final bold = Curves.easeOut.transform(held.value);
    canvas
      ..drawPath(
        path,
        Paint()..color = color.withValues(alpha: 0.16 + 0.14 * bold),
      )
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 + 1.5 * bold
          ..strokeJoin = StrokeJoin.round,
      );
    for (final corner in at) {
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
      old.color != color || old.corners != corners || old.held != held;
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

  /// With its ring.
  static const double size = 86;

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
              // Room for the ring from the start: nothing moves when it
              // comes.
              SizedBox.square(
                dimension: size,
                child: progress > 0
                    ? CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 4,
                        color: ringColor,
                        backgroundColor: Colors.white12,
                      )
                    : null,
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

/// What is on the phone already, on the shutter's left: the gallery, and
/// for papers a PDF. The gallery makes room as the other comes and goes.
class _FromThePhone extends StatelessWidget {
  const _FromThePhone({
    required this.onGallery,
    required this.pdf,
    required this.onPdf,
  });

  final VoidCallback? onGallery;
  final bool pdf;
  final VoidCallback? onPdf;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = math.min(_RoundButton.wide, box.maxWidth / 2);
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RoundButton(
            icon: Icons.photo_library_outlined,
            label: context.l10n.sourceGallery,
            width: width,
            onTap: onGallery,
          ),
          IgnorePointer(
            ignoring: !pdf,
            child: ExcludeSemantics(
              excluding: !pdf,
              child: ClipRect(
                child: AnimatedAlign(
                  duration: reduceMotion(context)
                      ? Duration.zero
                      : DokkiDuration.normal,
                  curve: DokkiCurves.enter,
                  alignment: Alignment.topCenter,
                  widthFactor: pdf ? 1 : 0,
                  child: _RoundButton(
                    icon: Icons.picture_as_pdf_outlined,
                    label: context.l10n.sourcePdf,
                    width: width,
                    onTap: onPdf,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.width = wide,
    this.on = false,
    this.count,
  });

  static const double wide = 84;

  /// Its middle on the shutter's.
  static const double _down = (_Shutter.size - kMinInteractiveDimension) / 2;

  final IconData icon;
  final String label;
  final double width;
  final VoidCallback? onTap;

  /// Lit: what it switches is on, or it is the way on.
  final bool on;

  /// How many pictures it goes on with.
  final int? count;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: _down),
        Badge(
          isLabelVisible: count != null,
          label: Text('${count ?? ''}'),
          backgroundColor: DokkiColors.sky,
          textColor: DokkiColors.ink,
          child: IconButton.filledTonal(
            tooltip: label,
            onPressed: onTap,
            style: IconButton.styleFrom(
              backgroundColor: on ? DokkiColors.cream : Colors.white12,
              foregroundColor: on ? DokkiColors.ink : Colors.white,
            ),
            icon: Icon(icon),
          ),
        ),
        const SizedBox(height: DokkiSpace.xs),
        TightLabel(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: Colors.white),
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
    required this.onFiles,
    super.key,
  });

  final ScannerProblem problem;
  final VoidCallback onRetry;

  /// In place of [onRetry], where asking again cannot help.
  final VoidCallback? onSettings;
  final VoidCallback onGallery;

  /// `null` for what is no PDF.
  final VoidCallback? onFiles;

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
              if (onFiles case final onFiles?)
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(0, 44),
                  ),
                  onPressed: onFiles,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(l.sourcePdf),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
