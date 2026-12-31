/// First launch (2026-12-22): one button, Continue with Google, and dokki
/// is ready. The account says whose Drive holds the encrypted backup; the
/// phone's own lock opens the vault from then on. No PIN, no passphrase,
/// nothing to write down: dokki makes the recovery secret itself and keeps
/// it in that Drive (ADR 0011).
///
/// The other way in is the same button (§9.9, a new phone or a reinstall):
/// an account whose Drive already holds a vault gets that vault back at
/// once. Only a backup made before 2026-12-22 still asks for the PIN — or
/// the six words — its owner chose for it.
///
/// Debug/profile builds started with `DOKKI_DEV_LOCAL=true` also offer a
/// local vault without an account (emulators have none).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/app_boot.dart' show CloudBackup;
import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/passphrase.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/google_mark.dart';
import '../../core_ui/widgets/recovery_input.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import '../settings/language_sheet.dart' show LanguageButton;
import 'kit_fan.dart';

/// What the button is doing, said on it.
enum _Work { signingIn, looking, creating, restoring }

class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  _Work? _work;

  /// What the account's Drive holds, once that is known.
  CloudBackup? _backup;

  /// An old backup is being opened: its PIN (or words) is asked for.
  bool _askOldSecret = false;

  /// Signed in on this screen. `false` with a vault made is a dev build's
  /// local one.
  bool _signedIn = false;

  /// Why the last attempt stopped, and what gets past it.
  FailureCopy? _failure;

  /// Why the old PIN or words did not open the backup.
  String? _oldSecretError;

  @override
  void initState() {
    super.initState();
    unawaited(_lookQuietly());
  }

  /// A reinstall keeps its Google sign-in: if that account already holds a
  /// vault, the button brings it back. Nothing is shown while looking, and
  /// a look-up that fails (offline) says nothing — nobody asked yet, and
  /// the button looks again.
  Future<void> _lookQuietly() async {
    final found = await ref.read(appBootProvider).findCloudBackup();
    if (mounted && _work == null && !_askOldSecret) {
      setState(() => _backup = found.getOrElse((_) => null));
    }
  }

  void _start(_Work work) => setState(() {
    _work = work;
    _failure = null;
    _oldSecretError = null;
  });

  void _stop(VaultFailure failure) => setState(() {
    _work = null;
    // Backing out of the chooser or the phone's prompt is no error.
    _failure = failure is OperationCancelled
        ? null
        : describeSignInFailure(context.l10n, failure);
  });

  /// [another]: not the account this phone remembers — the chooser opens.
  Future<void> _signIn(AccountKind kind, {bool another = false}) async {
    _start(_Work.signingIn);
    final signedIn = await ref
        .read(appBootProvider)
        .signIn(kind, another: another);
    if (!mounted) {
      return;
    }
    if (signedIn case Err(:final error)) {
      _stop(error);
      return;
    }
    _signedIn = true;
    _backup = null;
    await _lookUp();
  }

  /// Whether that account already holds a vault decides the rest. If that
  /// cannot be found out, dokki stops here: a second vault beside one
  /// nobody mentioned would keep the first from ever being restored.
  Future<void> _lookUp() async {
    _start(_Work.looking);
    final found = await ref.read(appBootProvider).findCloudBackup();
    if (!mounted) {
      return;
    }
    switch (found) {
      case Ok(value: null):
        await _create();
      case Ok(value: final backup?):
        _backup = backup;
        await _bringBack();
      case Err(:final error):
        _stop(error);
    }
  }

  Future<void> _create() async {
    _start(_Work.creating);
    final boot = ref.read(appBootProvider)
      // The opening screen follows as soon as the keys are there, and
      // connects the backup to the account just signed in.
      ..connectSyncOnOpen = _signedIn
      ..introduceKit = true;
    final created = await boot.createVault();
    if (!mounted) {
      return;
    }
    if (created case Err(:final error)) {
      boot
        ..connectSyncOnOpen = false
        ..introduceKit = false;
      _stop(error);
    }
  }

  /// Restores [_backup]: at once, or — an old one — once its PIN is typed.
  Future<void> _bringBack() async {
    if (_backup?.needsPassphrase ?? false) {
      setState(() {
        _work = null;
        _failure = null;
        _askOldSecret = true;
      });
      return;
    }
    await _restore();
  }

  Future<void> _restore([String? oldSecret]) async {
    _start(_Work.restoring);
    final restored = await ref
        .read(appBootProvider)
        .restoreFromDrive(
          recoveryPassphrase: oldSecret == null
              ? null
              : normalisePassphrase(oldSecret),
        );
    if (!mounted) {
      return;
    }
    switch (restored) {
      case Ok():
        // The keys are open; the lock gate takes it from here (opening →
        // first sync → everything back).
        ref.read(sessionProvider).refresh();
      case Err(:final error) when oldSecret != null:
        setState(() {
          _work = null;
          _oldSecretError = switch (error) {
            OperationCancelled() => null,
            RemoteObjectMissing() => context.l10n.restoreNoVault,
            AuthenticationFailed() ||
            DecryptionFailed() => context.l10n.restoreWrongPin,
            _ => describeSignInFailure(context.l10n, error).detail,
          };
        });
      case Err(:final error):
        _stop(error);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DokkiGround(
      child: SafeArea(
        child: AnimatedSwitcher(
          duration: DokkiDuration.slow,
          switchInCurve: DokkiCurves.enter,
          switchOutCurve: DokkiCurves.exit,
          child: _askOldSecret
              ? _OldBackup(
                  key: const ValueKey('old'),
                  error: _oldSecretError,
                  busy: _work != null,
                  onSubmit: _restore,
                  onBack: () => setState(() {
                    _askOldSecret = false;
                    _oldSecretError = null;
                  }),
                )
              : _welcome(),
        ),
      ),
    ),
  );

  Widget _welcome() {
    final boot = ref.read(appBootProvider);
    final backup = _backup;
    return _Welcome(
      key: const ValueKey('welcome'),
      backup: backup,
      work: _work,
      failure: _failure,
      actions: [
        if (backup != null)
          _Act(
            context.l10n.onboardingRestoreMyVault,
            Icons.cloud_download_rounded,
            _bringBack,
          )
        else if (_signedIn)
          // Signed in, but what came after did not finish.
          _Act(context.l10n.openingTryAgain, Icons.refresh_rounded, _lookUp)
        else
          for (final kind in boot.accountKinds)
            _Act(
              switch (kind) {
                AccountKind.google => context.l10n.onboardingContinueWithGoogle,
                // The iOS build adds its own label with Apple.
                AccountKind.apple => 'Apple',
              },
              null,
              () => _signIn(kind),
            ),
      ],
      // The account at hand is not the one, or is no use right now.
      onOtherAccount: _work == null && (backup != null || _signedIn)
          ? () => unawaited(_signIn(boot.accountKinds.first, another: true))
          : null,
      // Dev builds only — not translated on purpose.
      onLocalOnly: boot.devLocalOnly && _work == null ? _create : null,
    );
  }
}

/// One of the welcome's buttons.
final class _Act {
  const _Act(this.label, this.icon, this.run);

  final String label;

  /// `null`: Google's own mark, on the button that signs in with it.
  final IconData? icon;
  final Future<void> Function() run;
}

class _Welcome extends StatefulWidget {
  const _Welcome({
    required this.backup,
    required this.work,
    required this.failure,
    required this.actions,
    required this.onOtherAccount,
    required this.onLocalOnly,
    super.key,
  });

  final CloudBackup? backup;
  final _Work? work;
  final FailureCopy? failure;
  final List<_Act> actions;

  /// Opens the account chooser; `null` while there is nothing to change.
  final VoidCallback? onOtherAccount;

  /// A dev build's local vault; `null` (no button) everywhere else.
  final VoidCallback? onLocalOnly;

  @override
  State<_Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<_Welcome> {
  final _button = GlobalKey();

  /// What went wrong takes room above the button. Where the screen is too
  /// short for both — large text, a small phone — it scrolls by itself, so
  /// trying again is still one tap.
  void _showButton() {
    final button = _button.currentContext;
    if (widget.failure == null || button == null) {
      return;
    }
    unawaited(
      Scrollable.ensureVisible(
        button,
        duration: reduceMotion(context) ? Duration.zero : DokkiDuration.normal,
        curve: DokkiCurves.standard,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final backup = widget.backup;
    final failure = widget.failure;
    final onOtherAccount = widget.onOtherAccount;
    final onLocalOnly = widget.onLocalOnly;
    // A scroll view, so a short screen or large text scrolls instead of
    // overflowing; on a tall one the button sits at the thumb.
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                DokkiSpace.gutter,
                DokkiSpace.md,
                DokkiSpace.gutter,
                DokkiSpace.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(l.appTitle, style: text.titleLarge),
                      // Before anything else: someone who does not read
                      // English changes it on the very first screen.
                      const Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: LanguageButton(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Makes room for what went wrong, and takes it back.
                  TweenAnimationBuilder<double>(
                    tween: Tween(
                      end: _fanHeight(
                        box.maxHeight - (failure == null ? 0 : 110),
                        MediaQuery.textScalerOf(context).scale(1),
                      ),
                    ),
                    duration: reduceMotion(context)
                        ? Duration.zero
                        : DokkiDuration.slow,
                    curve: DokkiCurves.standard,
                    builder: (_, height, _) => height < 1
                        ? const SizedBox.shrink()
                        : KitFan(height: height),
                  ),
                  const SizedBox(height: DokkiSpace.xl),
                  FadeSlideIn.staggered(
                    4,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        backup == null
                            ? l.onboardingHeadline
                            : l.onboardingWelcomeBack,
                        textAlign: TextAlign.center,
                        // Its own lines only; it would be measured with
                        // one more, and take that room.
                        softWrap: false,
                        style: text.headlineLarge,
                      ),
                    ),
                  ),
                  const SizedBox(height: DokkiSpace.md),
                  FadeSlideIn.staggered(
                    5,
                    child: Text(
                      backup == null
                          ? l.onboardingPitch
                          : l.onboardingBackupFoundBody(
                              backup.account,
                              _date(context, backup.createdAt),
                            ),
                      textAlign: TextAlign.center,
                      style: text.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(height: DokkiSpace.xl),
                  AnimatedSize(
                    duration: DokkiDuration.normal,
                    curve: DokkiCurves.enter,
                    alignment: Alignment.bottomCenter,
                    onEnd: _showButton,
                    child: failure == null
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(
                              bottom: DokkiSpace.md,
                            ),
                            child: _Problem(failure),
                          ),
                  ),
                  for (final (i, act) in widget.actions.indexed)
                    FadeSlideIn.staggered(
                      6 + i,
                      key: ValueKey(act.label),
                      child: Padding(
                        key: i == 0 ? _button : null,
                        padding: EdgeInsets.only(
                          top: i == 0 ? 0 : DokkiSpace.sm,
                        ),
                        child: _BigButton(act: act, work: widget.work),
                      ),
                    ),
                  if (onOtherAccount != null)
                    TextButton(
                      onPressed: onOtherAccount,
                      child: Text(
                        l.onboardingOtherAccount,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  if (onLocalOnly != null)
                    TextButton(
                      onPressed: onLocalOnly,
                      child: const Text('Developer: local vault, no account'),
                    ),
                  const SizedBox(height: DokkiSpace.md),
                  FadeSlideIn.staggered(
                    8,
                    child: Text(
                      backup?.needsPassphrase ?? false
                          ? l.onboardingOldBackupNote
                          : l.onboardingGoogleNote,
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// What the words and the button leave: the button has to be on the
  /// first screen without scrolling, also on a small phone or with large
  /// text — with both, at the price of the picture.
  static double _fanHeight(double screen, double textScale) {
    final room = screen - 430 * textScale;
    return room < -80 ? 0 : math.min(screen * 0.36, room).clamp(120, 330);
  }

  static String _date(BuildContext context, DateTime at) =>
      MaterialLocalizations.of(context).formatMediumDate(at.toLocal());
}

/// The one button. While it works it says what it is doing, so the wait is
/// never a blank one.
class _BigButton extends StatelessWidget {
  const _BigButton({required this.act, required this.work});

  final _Act act;
  final _Work? work;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final work = this.work;
    final label = switch (work) {
      null => act.label,
      _Work.signingIn => l.onboardingSigningIn,
      _Work.looking => l.onboardingLookingForBackup,
      _Work.creating => l.onboardingPreparing,
      _Work.restoring => l.onboardingRestoring,
    };
    return PressScale(
      enabled: work == null,
      child: FilledButton(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(60),
          // Working is not "off": the button keeps its colour.
          disabledBackgroundColor: DokkiColors.cream.withValues(alpha: 0.86),
          disabledForegroundColor: DokkiColors.ink,
        ),
        onPressed: work == null ? () => unawaited(act.run()) : null,
        child: AnimatedSwitcher(
          duration: DokkiDuration.normal,
          child: Row(
            key: ValueKey(label),
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (work == null && act.icon == null)
                const GoogleMark()
              else if (work == null)
                Icon(act.icon, size: 24)
              else
                const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: DokkiColors.ink,
                  ),
                ),
              const SizedBox(width: DokkiSpace.md),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, maxLines: 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What stopped it, and — for a phone without a screen lock, or a full one
/// — the way to that setting.
class _Problem extends StatelessWidget {
  const _Problem(this.copy);

  final FailureCopy copy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fix = failureAction(copy, openSettings: openSettingsFrom(context));
    return DokkiPanel(
      radius: DokkiRadius.tile,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: scheme.error),
          const SizedBox(width: DokkiSpace.md),
          Expanded(
            child: FailureMessage(
              FailureCopy(title: copy.title, detail: copy.detail),
            ),
          ),
          if (fix != null && copy.action != null)
            TextButton(onPressed: fix, child: Text(copy.action!)),
        ],
      ),
    );
  }
}

/// A backup from before 2026-12-22: the PIN — or the six words — its owner
/// chose opens it once more. From the next backup on the account is
/// enough.
class _OldBackup extends StatefulWidget {
  const _OldBackup({
    required this.error,
    required this.busy,
    required this.onSubmit,
    required this.onBack,
    super.key,
  });

  final String? error;

  /// Fetching the keyring and re-wrapping it (the phone's prompt shows).
  final bool busy;
  final Future<void> Function(String secret) onSubmit;
  final VoidCallback onBack;

  @override
  State<_OldBackup> createState() => _OldBackupState();
}

class _OldBackupState extends State<_OldBackup> {
  bool _words = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final heading = recoveryHeading(l, words: _words);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        DokkiSpace.gutter,
        DokkiSpace.sm,
        DokkiSpace.gutter,
        DokkiSpace.xl,
      ),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: KeyButton(
            icon: Icons.arrow_back_rounded,
            tooltip: l.commonBack,
            size: const Size(62, 42),
            onPressed: widget.busy ? null : widget.onBack,
          ),
        ),
        const SizedBox(height: DokkiSpace.xl),
        Text(
          heading.title,
          textAlign: TextAlign.center,
          style: text.headlineSmall,
        ),
        const SizedBox(height: DokkiSpace.sm),
        Text(
          heading.body,
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: DokkiSpace.xl),
        RecoverySecretInput(
          error: widget.error,
          busy: widget.busy,
          onSubmit: widget.onSubmit,
          onWords: (words) => setState(() => _words = words),
        ),
        const SizedBox(height: DokkiSpace.md),
        Text(
          l.restoreWordsNext,
          textAlign: TextAlign.center,
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
