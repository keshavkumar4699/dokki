/// The lock, drawn over whatever screen was open (see `LockGate`).
///
/// There is no app PIN: one button asks for the phone's own
/// authentication (fingerprint, face, or the screen-lock PIN / pattern /
/// password). When dokki comes back to the front after the phone locked
/// — or starts cold — the system prompt opens by itself; a vault the
/// user locked on purpose waits for the button.
///
/// If the phone threw its key for dokki away (the screen lock was removed
/// or changed), the Google account the vault backs up to sets it up again
/// (ADR 0011). Only a vault whose last backup is older than 2026-12-22
/// still needs its PIN — or its six recovery words — for that.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/passphrase.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/google_mark.dart';
import '../../core_ui/widgets/recovery_input.dart';
import '../../core_ui/widgets/sparkle.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';

/// What opens the vault from here.
enum _Way {
  /// The phone's own lock: every day.
  phone,

  /// The phone's key is gone: the Google account brings it back.
  google,

  /// …and that backup is an old one: its PIN, or its six words.
  oldSecret,
}

class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen>
    with WidgetsBindingObserver {
  _Way _way = _Way.phone;
  bool _busy = false;
  bool _unlocked = false;

  /// The Google account that was tried holds no backup: offer another.
  bool _wrongAccount = false;

  /// Why the last attempt did not work, and what gets past it.
  FailureCopy? _failure;

  /// Why the old PIN (or words) did not open the vault.
  String? _oldSecretError;

  /// The old backup's words are being typed, not its PIN.
  bool _words = false;

  /// The automatic prompt runs once per visit, and only once dokki is
  /// actually in front (never behind the phone's lock screen).
  bool _autoPrompted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAutoPrompt());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _maybeAutoPrompt();
    }
  }

  void _maybeAutoPrompt() {
    if (!mounted || _autoPrompted || _busy || _way != _Way.phone) {
      return;
    }
    // `null` is a cold start before the first lifecycle report: dokki was
    // just opened, so it is in front. Anything but resumed waits.
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) {
      return;
    }
    // Locked on purpose: the user tapped Lock and is still here.
    if (ref.read(sessionProvider).lastLockReason == LockReason.user) {
      return;
    }
    _autoPrompted = true;
    unawaited(_unlock());
  }

  /// Runs [attempt] with the mark turning; the lock springs open when it
  /// works. What did not work goes to [onFailure] first.
  Future<void> _try(
    Future<Result<void, VaultFailure>> Function() attempt, {
    required bool Function(VaultFailure failure) onFailure,
  }) async {
    setState(() {
      _busy = true;
      _failure = null;
      _oldSecretError = null;
    });
    final result = await attempt();
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      result.fold(
        // The gate replaces this screen on the next frame; the open lock
        // is what the eye catches during the fade.
        (_) => _unlocked = true,
        (failure) {
          if (!onFailure(failure) && failure is! OperationCancelled) {
            _failure = describeSignInFailure(context.l10n, failure);
          }
        },
      );
    });
  }

  Future<void> _unlock() => _try(
    ref.read(sessionProvider).unlock,
    onFailure: (failure) {
      if (failure case KeyUnavailable(
        reason: KeyUnavailableReason.keystoreInvalidated,
      )) {
        _way = _Way.google;
        return true;
      }
      return false;
    },
  );

  Future<void> _recover({bool another = false}) => _try(
    () async {
      final boot = ref.read(appBootProvider);
      if (another) {
        final picked = await boot.signIn(AccountKind.google, another: true);
        if (picked case Err(:final error)) {
          return Err(error);
        }
      }
      return boot.recoverWithAccount();
    },
    onFailure: (failure) {
      _wrongAccount = failure is RemoteObjectMissing;
      if (failure is AuthenticationFailed) {
        _way = _Way.oldSecret;
        return true;
      }
      return _wrongAccount;
    },
  );

  Future<void> _recoverWithOldSecret(String secret) => _try(
    () => ref.read(sessionProvider).recover(normalisePassphrase(secret)),
    onFailure: (failure) {
      _oldSecretError = switch (failure) {
        OperationCancelled() => null,
        AuthenticationFailed() ||
        DecryptionFailed() => context.l10n.restoreWrongPin,
        _ => describeSignInFailure(context.l10n, failure).detail,
      };
      return true;
    },
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final session = ref.watch(sessionProvider);
    ref.watch(lockStateProvider);
    final failure = _failure;
    final heading = recoveryHeading(l, words: _words);
    final title = _way == _Way.oldSecret ? heading.title : l.unlockTitle;
    final subtitle = switch (_way) {
      _ when failure != null => failure.detail,
      _Way.phone => switch (session.lastLockReason) {
        LockReason.initial || LockReason.user => l.unlockReasonUser,
        LockReason.phoneLocked => l.unlockReasonPlatform,
      },
      _Way.google when _wrongAccount => l.unlockNoBackup,
      _Way.google => l.unlockKeyInvalidated,
      _Way.oldSecret => heading.body,
    };

    return Scaffold(
      body: DokkiGround(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: DokkiSpace.gutter,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // The pad needs the room, and its dots show the work.
                      if (_way == _Way.oldSecret)
                        const SizedBox(height: DokkiSpace.xxl)
                      else ...[
                        const Spacer(),
                        Center(
                          child: PopIn(
                            child: LockMark(
                              verifying: _busy,
                              unlocked: _unlocked,
                            ),
                          ),
                        ),
                        const SizedBox(height: DokkiSpace.xl),
                      ],
                      FadeSlideIn.staggered(
                        1,
                        child: Text(
                          title,
                          style: text.headlineMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: DokkiSpace.sm),
                      FadeSlideIn.staggered(
                        2,
                        child: AnimatedSwitcher(
                          duration: DokkiDuration.normal,
                          child: Text(
                            subtitle,
                            key: ValueKey(subtitle),
                            textAlign: TextAlign.center,
                            style: text.bodyLarge?.copyWith(
                              color: failure != null
                                  ? scheme.error
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      if (_way == _Way.oldSecret)
                        const SizedBox(height: DokkiSpace.xl)
                      else ...[
                        const Spacer(flex: 2),
                        const SizedBox(height: DokkiSpace.xl),
                      ],
                      AnimatedSwitcher(
                        duration: DokkiDuration.normal,
                        switchInCurve: DokkiCurves.enter,
                        child: _buttons(l, failure),
                      ),
                      const SizedBox(height: DokkiSpace.xl),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buttons(AppLocalizations l, FailureCopy? failure) {
    if (_way == _Way.oldSecret) {
      return RecoverySecretInput(
        key: const ValueKey(_Way.oldSecret),
        busy: _busy,
        error: _oldSecretError,
        onSubmit: _recoverWithOldSecret,
        onWords: (words) => setState(() => _words = words),
      );
    }
    // A failure the phone's settings fix ("no screen lock") says so.
    final fix = failure == null
        ? null
        : failureAction(failure, openSettings: openSettingsFrom(context));
    final google = _way == _Way.google;
    return Column(
      key: ValueKey((_way, _wrongAccount)),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (fix != null && failure?.action != null) ...[
          TextButton(onPressed: fix, child: Text(failure!.action!)),
          const SizedBox(height: DokkiSpace.sm),
        ],
        FadeSlideIn.staggered(
          3,
          child: PressScale(
            enabled: !_busy,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(60),
              ),
              onPressed: _busy
                  ? null
                  : google
                  ? () => _recover(another: _wrongAccount)
                  : _unlock,
              icon: google
                  ? const GoogleMark()
                  : const Icon(Icons.fingerprint_rounded, size: 26),
              label: Text(
                google
                    ? _wrongAccount
                          ? l.onboardingOtherAccount
                          : l.onboardingContinueWithGoogle
                    : l.unlockButton,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The lock: closed at rest, ringed by a turning arc while the phone's
/// authentication is checked, and swung open — with a small burst — the
/// instant the vault unlocks.
class LockMark extends StatelessWidget {
  const LockMark({
    required this.verifying,
    required this.unlocked,
    this.size = 44,
    super.key,
  });

  final bool verifying;
  final bool unlocked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final diameter = size * 2.5;
    return Sparkle(
      trigger: unlocked ? true : null,
      child: SizedBox.square(
        dimension: diameter + 20,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedOpacity(
              duration: DokkiDuration.normal,
              opacity: verifying ? 1 : 0,
              child: SizedBox.square(
                dimension: diameter + 18,
                child: verifying
                    ? const CircularProgressIndicator(
                        strokeWidth: 3,
                        color: DokkiColors.sky,
                        backgroundColor: Colors.transparent,
                      )
                    : null,
              ),
            ),
            AnimatedContainer(
              duration: DokkiDuration.slow,
              curve: DokkiCurves.enter,
              width: diameter,
              height: diameter,
              decoration: BoxDecoration(
                color: unlocked ? DokkiColors.sky : DokkiColors.cream,
                shape: BoxShape.circle,
              ),
              child: AnimatedSwitcher(
                duration: DokkiDuration.normal,
                switchInCurve: DokkiCurves.pop,
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: animation,
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: Icon(
                  unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                  key: ValueKey(unlocked),
                  size: size,
                  color: DokkiColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
