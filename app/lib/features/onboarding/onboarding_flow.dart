/// First launch: sign in (Google on Android — the account whose Drive
/// holds the encrypted backup; mandatory) → choose a 6-digit vault PIN,
/// type it again, and acknowledge that nobody can reset it → the vault is
/// created behind the phone's own authentication. Day to day the phone's
/// fingerprint, face or screen lock opens the vault; the PIN is the
/// recovery secret (2026-10-16, replacing the six recovery words).
///
/// The other way in (§9.9 bootstrap on a new device or a reinstall): sign
/// in, and when that account's Drive already holds a vault, enter the vault
/// PIN — or, for a vault made before PINs, its six recovery words; the
/// keyring is fetched, opened with it and re-wrapped for this phone — then
/// the first sync replays the log.
///
/// Debug/profile builds started with `DOKKI_DEV_LOCAL=true` also offer a
/// local vault without an account (emulators have none).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/app_boot.dart' show CloudBackup;
import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/passphrase.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/pin_pad.dart';
import '../../core_ui/widgets/recovery_input.dart';
import '../../l10n/l10n.dart';
import '../settings/language_sheet.dart' show LanguageButton;

enum _Step {
  welcome,
  signingIn,
  choosePin,
  confirmPin,
  pinWarning,
  creating,
  restorePin,
  restoring,
}

/// PINs anyone would try first: one digit six times, or a run up or down.
bool isGuessablePin(String pin) {
  if (pin.split('').toSet().length == 1) {
    return true;
  }
  final digits = pin.codeUnits;
  bool run(int step) {
    for (var i = 1; i < digits.length; i++) {
      if (digits[i] - digits[i - 1] != step) {
        return false;
      }
    }
    return true;
  }

  return run(1) || run(-1);
}

class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  _Step _step = _Step.welcome;

  /// The PIN chosen on the first pad, until the second one agrees.
  String? _pin;

  /// Why the choose step is shown again (a mismatch, a guessable PIN).
  String? _pinMessage;
  bool _understood = false;
  String? _createError;

  /// Restore path: the failure to show on the PIN step when the round
  /// trip does not work out.
  String? _restoreError;

  /// What Drive held for the account on this device, once the look-up
  /// is done; [_lookingForBackup] while it runs. A look-up that fails
  /// (offline) just leaves the welcome as it is — Restore stays a tap
  /// away either way.
  CloudBackup? _backup;
  bool _lookingForBackup = true;

  /// The account the vault will back up to, once signed in. `null` only
  /// for a dev local vault.
  CloudAccount? _account;

  /// Why the last sign-in did not take; shown on the welcome step.
  String? _signInError;

  @override
  void initState() {
    super.initState();
    unawaited(_findBackup());
  }

  Future<void> _findBackup() async {
    final found = await ref.read(appBootProvider).findCloudBackup();
    if (!mounted) {
      return;
    }
    setState(() {
      _lookingForBackup = false;
      _backup = found.getOrElse((_) => null);
    });
  }

  /// Sign in, then look once more with that account's grant: a vault
  /// already in this Drive means restore, not create.
  Future<void> _signIn(AccountKind kind) async {
    setState(() {
      _step = _Step.signingIn;
      _signInError = null;
    });
    final boot = ref.read(appBootProvider);
    final signedIn = await boot.signIn(kind);
    if (!mounted) {
      return;
    }
    switch (signedIn) {
      case Ok(:final value):
        _account = value;
      case Err(:final error):
        setState(() {
          _step = _Step.welcome;
          // Backing out of the chooser is not an error worth shouting.
          _signInError = error is OperationCancelled
              ? null
              : describeFailure(context.l10n, error).detail;
        });
        return;
    }
    final found = await boot.findCloudBackup();
    if (!mounted) {
      return;
    }
    setState(() {
      _backup = found.getOrElse((_) => null);
      _step = _backup == null ? _Step.choosePin : _Step.restorePin;
    });
  }

  /// §9.9 steps 1–4, then the normal unlock: the router takes it from
  /// there (opening → first sync → replay).
  Future<void> _restore(String secret) async {
    setState(() {
      _step = _Step.restoring;
      _restoreError = null;
    });
    final boot = ref.read(appBootProvider);
    final restored = await boot.restoreFromDrive(
      recoveryPassphrase: normalisePassphrase(secret),
    );
    if (!mounted) {
      return;
    }
    if (restored.isErr) {
      final failure = restored.errOrNull!;
      setState(() {
        _step = _Step.restorePin;
        _restoreError = switch (failure) {
          OperationCancelled() => null,
          RemoteObjectMissing() => context.l10n.restoreNoVault,
          AuthenticationFailed() ||
          DecryptionFailed() => context.l10n.restoreWrongPin,
          _ => describeFailure(context.l10n, failure).detail,
        };
      });
      return;
    }
    // The restore left the keys open; the router moves on once the
    // session says so.
    ref.read(sessionProvider).refresh();
  }

  Future<void> _create() async {
    setState(() {
      _step = _Step.creating;
      _createError = null;
    });
    final result = await ref
        .read(sessionProvider)
        .createVault(recoveryPassphrase: _pin!);
    if (!mounted) {
      return;
    }
    result.fold(
      (_) {
        // Signed in at the first step: the vault connects to that same
        // account as soon as it opens, so the first backup needs no trip
        // through Settings. The opening screen runs it — the graph only
        // exists after the database is open.
        ref.read(appBootProvider).connectSyncOnOpen = _account != null;
      },
      (failure) {
        setState(() {
          _step = _Step.pinWarning;
          _createError = describeFailure(context.l10n, failure).detail;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: AnimatedSwitcher(
        duration: DokkiDuration.slow,
        switchInCurve: DokkiCurves.enter,
        switchOutCurve: DokkiCurves.exit,
        // Incoming step slides in from the right; the outgoing one only
        // fades, so the two never cross each other mid-screen.
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0.06, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [...previous, if (current != null) current],
        ),
        child: KeyedSubtree(key: ValueKey(_step), child: _body()),
      ),
    ),
  );

  Widget _body() => switch (_step) {
    _Step.welcome || _Step.signingIn => _Welcome(
      backup: _backup,
      lookingForBackup: _lookingForBackup,
      signingIn: _step == _Step.signingIn,
      error: _signInError,
      accountKinds: ref.read(appBootProvider).accountKinds,
      onSignIn: _signIn,
      onLocalOnly: ref.read(appBootProvider).devLocalOnly
          ? () => setState(() => _step = _Step.choosePin)
          : null,
      onRestore: () => setState(() => _step = _Step.restorePin),
    ),
    _Step.restorePin || _Step.restoring => _RestorePinStep(
      error: _restoreError,
      busy: _step == _Step.restoring,
      onSubmit: _restore,
      onBack: () => setState(() => _step = _Step.welcome),
    ),
    _Step.choosePin => _ChoosePinStep(
      key: const ValueKey('choose'),
      title: context.l10n.pinChooseTitle,
      body: context.l10n.pinChooseBody,
      message: _pinMessage,
      onCompleted: (pin) async {
        setState(() {
          if (isGuessablePin(pin)) {
            _pinMessage = context.l10n.pinTooEasy;
          } else {
            _pin = pin;
            _pinMessage = null;
            _step = _Step.confirmPin;
          }
        });
      },
      onBack: () => setState(() => _step = _Step.welcome),
    ),
    _Step.confirmPin => _ChoosePinStep(
      key: const ValueKey('confirm'),
      title: context.l10n.pinConfirmTitle,
      body: context.l10n.pinConfirmBody,
      message: null,
      onCompleted: (pin) async {
        setState(() {
          if (pin == _pin) {
            _understood = false;
            _step = _Step.pinWarning;
          } else {
            _pin = null;
            _pinMessage = context.l10n.pinMismatch;
            _step = _Step.choosePin;
          }
        });
      },
      onBack: () => setState(() {
        _pin = null;
        _step = _Step.choosePin;
      }),
    ),
    _Step.pinWarning || _Step.creating => _PinWarningStep(
      understood: _understood,
      busy: _step == _Step.creating,
      error: _createError,
      onUnderstood: (v) => setState(() => _understood = v),
      onContinue: _create,
      onBack: () => setState(() {
        _pin = null;
        _step = _Step.choosePin;
      }),
    ),
  };
}

class _Welcome extends StatelessWidget {
  const _Welcome({
    required this.backup,
    required this.lookingForBackup,
    required this.signingIn,
    required this.error,
    required this.accountKinds,
    required this.onSignIn,
    required this.onLocalOnly,
    required this.onRestore,
  });

  final CloudBackup? backup;
  final bool lookingForBackup;
  final bool signingIn;
  final String? error;

  /// One sign-in button per provider this build supports.
  final List<AccountKind> accountKinds;
  final ValueChanged<AccountKind> onSignIn;

  /// A dev build's local vault; `null` (no button) everywhere else.
  final VoidCallback? onLocalOnly;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final backup = this.backup;
    // Spacers fill a tall screen; a short one (or a found backup on a
    // small phone) scrolls instead of overflowing.
    // A scroll view, not a stretched column: the welcome grew a sign-in
    // row and a note, and an intrinsic-height layout mis-measures
    // wrapped text by a few pixels on a short screen.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(DokkiSpace.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: DokkiSpace.xxl),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PopIn(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: BorderRadius.circular(
                              DokkiRadius.card,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(DokkiSpace.lg),
                            child: Icon(
                              Icons.lock_outline,
                              color: scheme.onPrimary,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Before anything else: someone who does not read
                      // English has to be able to change it on the very
                      // first screen — beside the mark, so it costs no height.
                      const LanguageButton(),
                    ],
                  ),
                  const SizedBox(height: DokkiSpace.xl),
                  FadeSlideIn.staggered(
                    1,
                    child: Text(l10n.appTitle, style: text.displaySmall),
                  ),
                  const SizedBox(height: DokkiSpace.sm),
                  FadeSlideIn.staggered(
                    2,
                    child: Text(
                      l10n.onboardingTagline,
                      style: text.titleMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  const SizedBox(height: DokkiSpace.xl),
                  FadeSlideIn.staggered(
                    4,
                    child: _Point(
                      icon: Icons.enhanced_encryption_outlined,
                      text: l10n.onboardingPointEncrypted,
                    ),
                  ),
                  FadeSlideIn.staggered(
                    5,
                    child: _Point(
                      icon: Icons.cloud_done_outlined,
                      text: l10n.onboardingPointBackup,
                    ),
                  ),
                  FadeSlideIn.staggered(
                    6,
                    child: _Point(
                      icon: Icons.key_outlined,
                      text: l10n.onboardingPointKeys,
                    ),
                  ),
                  const SizedBox(height: DokkiSpace.xl),
                  // The vault this install may be a reinstall of, found in the
                  // account's Drive: restoring leads, creating is the fallback.
                  AnimatedSize(
                    duration: DokkiDuration.normal,
                    curve: DokkiCurves.standard,
                    alignment: Alignment.bottomCenter,
                    child: switch ((lookingForBackup, backup)) {
                      (true, _) => Padding(
                        padding: const EdgeInsets.only(bottom: DokkiSpace.md),
                        child: Row(
                          children: [
                            const SizedBox.square(
                              dimension: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            const SizedBox(width: DokkiSpace.sm),
                            Text(
                              l10n.onboardingLookingForBackup,
                              style: text.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      (false, final CloudBackup found) => Padding(
                        padding: const EdgeInsets.only(bottom: DokkiSpace.md),
                        child: _BackupFound(backup: found),
                      ),
                      _ => const SizedBox(width: double.infinity),
                    },
                  ),
                  if (error != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: DokkiSpace.sm),
                      child: Text(
                        error!,
                        style: text.bodySmall?.copyWith(color: scheme.error),
                      ),
                    ),
                  ],
                  if (backup != null)
                    FadeSlideIn.staggered(
                      8,
                      child: FilledButton.icon(
                        onPressed: signingIn ? null : onRestore,
                        icon: const Icon(Icons.cloud_download_outlined),
                        label: Text(l10n.onboardingRestoreMyVault),
                      ),
                    )
                  else
                    for (final (i, kind) in accountKinds.indexed)
                      FadeSlideIn.staggered(
                        8 + i,
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: i == 0 ? 0 : DokkiSpace.sm,
                          ),
                          child: FilledButton.icon(
                            onPressed: signingIn ? null : () => onSignIn(kind),
                            icon: signingIn
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.account_circle_outlined),
                            label: Text(switch (kind) {
                              AccountKind.google =>
                                l10n.onboardingContinueWithGoogle,
                              // The iOS build adds its own label with Apple.
                              AccountKind.apple => 'Apple',
                            }),
                          ),
                        ),
                      ),
                  if (onLocalOnly != null) ...[
                    const SizedBox(height: DokkiSpace.sm),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: signingIn ? null : onLocalOnly,
                        // Dev builds only — not translated on purpose.
                        child: const Text('Developer: local vault, no account'),
                      ),
                    ),
                  ],
                  const SizedBox(height: DokkiSpace.md),
                  FadeSlideIn.staggered(
                    10,
                    child: Text(
                      backup != null
                          ? l10n.onboardingRestoreNote
                          : l10n.onboardingGoogleNote,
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
}

/// "Backup found" — whose Drive and when the vault's keyring was made,
/// so the user knows which vault they are about to restore.
class _BackupFound extends StatelessWidget {
  const _BackupFound({required this.backup});

  final CloudBackup backup;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final at = backup.createdAt.toLocal();
    final date =
        '${at.year}-${at.month.toString().padLeft(2, '0')}-'
        '${at.day.toString().padLeft(2, '0')}';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(DokkiRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DokkiSpace.md),
        child: Row(
          children: [
            Icon(Icons.cloud_done_outlined, color: scheme.tertiary),
            const SizedBox(width: DokkiSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.onboardingBackupFoundTitle,
                    style: text.titleSmall,
                  ),
                  Text(
                    context.l10n.onboardingBackupFoundBody(
                      backup.account,
                      date,
                    ),
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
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

/// §9.9 step 3: the vault PIN (or, for an older vault, its six words).
class _RestorePinStep extends StatelessWidget {
  const _RestorePinStep({
    required this.error,
    required this.busy,
    required this.onSubmit,
    required this.onBack,
  });

  final String? error;

  /// Fetching the keyring and re-wrapping it (the phone's prompt shows).
  final bool busy;
  final Future<void> Function(String secret) onSubmit;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            onPressed: busy ? null : onBack,
            icon: const Icon(Icons.arrow_back),
            tooltip: context.l10n.commonBack,
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.xl),
            children: [
              // A list stretches its children; the chip keeps its own width.
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: SecurityChip(
                  context.l10n.restoreChip,
                  icon: Icons.cloud_download_outlined,
                ),
              ),
              const SizedBox(height: DokkiSpace.lg),
              Text(context.l10n.restorePinTitle, style: text.headlineSmall),
              const SizedBox(height: DokkiSpace.sm),
              Text(
                context.l10n.restorePinBody,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: DokkiSpace.xl),
              RecoverySecretInput(error: error, busy: busy, onSubmit: onSubmit),
              const SizedBox(height: DokkiSpace.md),
              Text(
                context.l10n.restoreWordsNext,
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: DokkiSpace.xl),
            ],
          ),
        ),
      ],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: DokkiSpace.md),
      child: Row(
        children: [
          Icon(icon, size: 20, color: scheme.tertiary),
          const SizedBox(width: DokkiSpace.md),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}

/// One pad of the PIN choice: first the new PIN, then the same again.
class _ChoosePinStep extends StatelessWidget {
  const _ChoosePinStep({
    required this.title,
    required this.body,
    required this.message,
    required this.onCompleted,
    required this.onBack,
    super.key,
  });

  final String title;
  final String body;

  /// Why the user is choosing again; a new one shakes the pad.
  final String? message;
  final Future<void> Function(String pin) onCompleted;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
            tooltip: context.l10n.commonBack,
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.xl),
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: SecurityChip(
                  context.l10n.passphraseChip,
                  icon: Icons.pin_outlined,
                ),
              ),
              const SizedBox(height: DokkiSpace.lg),
              Text(title, style: text.headlineSmall),
              const SizedBox(height: DokkiSpace.sm),
              Text(
                body,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: DokkiSpace.xl),
              PinPad(
                length: vaultPinLength,
                error: message != null,
                onCompleted: onCompleted,
              ),
              AnimatedSize(
                duration: DokkiDuration.normal,
                child: message == null
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: DokkiSpace.md),
                        child: Text(
                          message!,
                          textAlign: TextAlign.center,
                          style: text.bodyMedium?.copyWith(color: scheme.error),
                        ),
                      ),
              ),
              const SizedBox(height: DokkiSpace.xl),
            ],
          ),
        ),
      ],
    );
  }
}

/// The last word before the vault is made: the PIN cannot be reset by
/// anyone, so forgetting it loses the backup. The user says so, in so
/// many words, before Create.
class _PinWarningStep extends StatelessWidget {
  const _PinWarningStep({
    required this.understood,
    required this.busy,
    required this.error,
    required this.onUnderstood,
    required this.onContinue,
    required this.onBack,
  });

  final bool understood;
  final bool busy;
  final String? error;
  final ValueChanged<bool> onUnderstood;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l = context.l10n;
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            onPressed: busy ? null : onBack,
            icon: const Icon(Icons.arrow_back),
            tooltip: l.commonBack,
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.xl),
            children: [
              const SizedBox(height: DokkiSpace.lg),
              PopIn(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(DokkiSpace.lg),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        size: 32,
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: DokkiSpace.lg),
              FadeSlideIn.staggered(
                1,
                child: Text(l.pinWarningTitle, style: text.headlineSmall),
              ),
              const SizedBox(height: DokkiSpace.sm),
              FadeSlideIn.staggered(
                2,
                child: Text(l.pinWarningBody, style: text.bodyLarge),
              ),
              const SizedBox(height: DokkiSpace.md),
              FadeSlideIn.staggered(
                3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(DokkiRadius.card),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(DokkiSpace.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          size: 20,
                          color: scheme.tertiary,
                        ),
                        const SizedBox(width: DokkiSpace.md),
                        Expanded(
                          child: Text(
                            l.pinWarningTip,
                            style: text.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: DokkiSpace.lg),
              CheckboxListTile(
                value: understood,
                onChanged: busy ? null : (v) => onUnderstood(v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: Text(l.pinRemember),
              ),
              if (error != null) ...[
                const SizedBox(height: DokkiSpace.sm),
                Text(
                  error!,
                  style: text.bodyMedium?.copyWith(color: scheme.error),
                ),
              ],
              const SizedBox(height: DokkiSpace.xl),
              FilledButton(
                onPressed: understood && !busy ? onContinue : null,
                child: AnimatedSwitcher(
                  duration: DokkiDuration.fast,
                  child: busy
                      ? const SizedBox.square(
                          key: ValueKey('busy'),
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          l.passphraseCreateVault,
                          key: const ValueKey('label'),
                        ),
                ),
              ),
              const SizedBox(height: DokkiSpace.xl),
            ],
          ),
        ),
      ],
    );
  }
}
