/// The lock gate. Every route redirects here while the vault is locked.
///
/// There is no app PIN: one button asks for the phone's own
/// authentication (fingerprint, face, or the screen-lock PIN / pattern /
/// password). When dokki comes back to the front after the screen turned
/// off — or starts cold — the system prompt opens by itself; a vault the
/// user locked on purpose waits for the button.
///
/// If the phone threw its key for dokki away (the screen lock was removed
/// or changed), the six recovery words set it up again on this phone.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/passphrase.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';

class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen>
    with WidgetsBindingObserver {
  bool _busy = false;
  bool _unlocked = false;

  /// The phone's key for dokki is gone: only the recovery words help.
  bool _invalidated = false;
  String _words = '';
  String? _message;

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
    if (!mounted || _autoPrompted || _busy || _invalidated) {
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

  Future<void> _unlock() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final result = await ref.read(sessionProvider).unlock();
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      result.fold(
        // The router replaces this screen on the next frame; the open
        // lock is what the eye catches during the fade-through.
        (_) => _unlocked = true,
        (failure) => switch (failure) {
          OperationCancelled() => null,
          KeyUnavailable(reason: KeyUnavailableReason.keystoreInvalidated) =>
            _invalidated = true,
          _ => _message = describeFailure(context.l10n, failure).detail,
        },
      );
    });
  }

  Future<void> _recover() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final result = await ref
        .read(sessionProvider)
        .recover(normalisePassphrase(_words));
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      result.fold(
        (_) => _unlocked = true,
        (failure) => _message = switch (failure) {
          OperationCancelled() => null,
          AuthenticationFailed() ||
          DecryptionFailed() => context.l10n.restoreWrongWords,
          _ => describeFailure(context.l10n, failure).detail,
        },
      );
    });
  }

  bool get _wordsComplete =>
      _words.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length ==
      6;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final session = ref.watch(sessionProvider);
    ref.watch(lockStateProvider);
    final l = context.l10n;
    final subtitle =
        _message ??
        (_invalidated
            ? l.unlockKeyInvalidated
            : _subtitleFor(l, session.lastLockReason));

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.xl),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                children: [
                  SizedBox(height: constraints.maxHeight * 0.18),
                  PopIn(
                    child: LockMark(verifying: _busy, unlocked: _unlocked),
                  ),
                  const SizedBox(height: DokkiSpace.xl),
                  FadeSlideIn.staggered(
                    1,
                    child: Text(
                      l.unlockTitle,
                      style: text.headlineSmall,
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
                        style: text.bodyMedium?.copyWith(
                          color: _message != null
                              ? scheme.error
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: DokkiSpace.xxl),
                  AnimatedSize(
                    duration: DokkiDuration.normal,
                    curve: DokkiCurves.standard,
                    alignment: Alignment.topCenter,
                    child: _invalidated
                        ? Column(
                            key: const ValueKey('recover'),
                            children: [
                              TextField(
                                enabled: !_busy,
                                autocorrect: false,
                                enableSuggestions: false,
                                keyboardType: TextInputType.visiblePassword,
                                minLines: 2,
                                maxLines: 3,
                                onChanged: (v) => setState(() => _words = v),
                                decoration: InputDecoration(
                                  labelText: l.restoreWordsLabel,
                                  helperText: l.restoreWordsAlwaysEnglish,
                                  helperMaxLines: 2,
                                ),
                              ),
                              const SizedBox(height: DokkiSpace.lg),
                              FilledButton(
                                onPressed: _wordsComplete && !_busy
                                    ? _recover
                                    : null,
                                child: Text(l.failureActionRecover),
                              ),
                            ],
                          )
                        : FadeSlideIn.staggered(
                            3,
                            child: FilledButton.icon(
                              key: const ValueKey('unlock'),
                              onPressed: _busy ? null : _unlock,
                              icon: const Icon(Icons.fingerprint_rounded),
                              label: Text(l.unlockButton),
                            ),
                          ),
                  ),
                  const SizedBox(height: DokkiSpace.xxl),
                  FadeSlideIn.staggered(
                    5,
                    child: SecurityChip(
                      l.unlockEncryptedChip,
                      icon: Icons.shield_outlined,
                    ),
                  ),
                  const SizedBox(height: DokkiSpace.xl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _subtitleFor(AppLocalizations l, LockReason reason) =>
      switch (reason) {
        LockReason.initial || LockReason.user => l.unlockReasonUser,
        LockReason.screenOff => l.unlockReasonPlatform,
      };
}

/// The brass lock: closed at rest, ringed by a progress arc while the
/// phone's authentication is checked, and swung open the instant the
/// vault unlocks.
class LockMark extends StatelessWidget {
  const LockMark({
    required this.verifying,
    required this.unlocked,
    this.size = 32,
    super.key,
  });

  final bool verifying;
  final bool unlocked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final diameter = size + DokkiSpace.lg * 2;
    return SizedBox.square(
      dimension: diameter + 8,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedOpacity(
            duration: DokkiDuration.normal,
            opacity: verifying ? 1 : 0,
            child: SizedBox.square(
              dimension: diameter + 8,
              child: verifying
                  ? CircularProgressIndicator(
                      strokeWidth: 2,
                      color: scheme.tertiary,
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
              color: unlocked ? scheme.tertiary : scheme.tertiaryContainer,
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
                unlocked ? Icons.lock_open_rounded : Icons.lock_outline,
                key: ValueKey(unlocked),
                size: size,
                color: unlocked
                    ? scheme.onTertiary
                    : scheme.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
