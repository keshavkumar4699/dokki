/// First launch: sign in (Google on Android — the account whose Drive
/// holds the encrypted backup; mandatory) → write down the six recovery
/// words → the vault is created behind the phone's own authentication.
/// There is no app PIN: the phone's fingerprint, face or screen lock opens
/// the vault from then on.
///
/// The other way in (§9.9 bootstrap on a new device or a reinstall): sign
/// in, and when that account's Drive already holds a vault, type the six
/// recovery words; the keyring is fetched, opened with them and re-wrapped
/// for this phone — then the first sync replays the log.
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
import '../../l10n/l10n.dart';
import '../settings/language_sheet.dart' show LanguageButton;
import 'passphrase_words.dart';

enum _Step { welcome, signingIn, passphrase, creating, restoreWords, restoring }

class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  _Step _step = _Step.welcome;
  late final List<String> _words = generatePassphrase(
    ref.read(appBootProvider).random,
  );
  bool _writtenDown = false;
  String? _createError;

  /// Restore path: the six words the user typed, and the failure to show
  /// on the words step when the round trip does not work out.
  String _restoreWords = '';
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
      _step = _backup == null ? _Step.passphrase : _Step.restoreWords;
    });
  }

  /// §9.9 steps 1–4, then the normal unlock: the router takes it from
  /// there (opening → first sync → replay).
  Future<void> _restore() async {
    setState(() {
      _step = _Step.restoring;
      _restoreError = null;
    });
    final boot = ref.read(appBootProvider);
    final restored = await boot.restoreFromDrive(
      recoveryPassphrase: normalisePassphrase(_restoreWords),
    );
    if (!mounted) {
      return;
    }
    if (restored.isErr) {
      final failure = restored.errOrNull!;
      setState(() {
        _step = _Step.restoreWords;
        _restoreError = switch (failure) {
          OperationCancelled() => null,
          RemoteObjectMissing() => context.l10n.restoreNoVault,
          AuthenticationFailed() ||
          DecryptionFailed() => context.l10n.restoreWrongWords,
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
        .createVault(recoveryPassphrase: _words.join(' '));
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
          _step = _Step.passphrase;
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
          ? () => setState(() => _step = _Step.passphrase)
          : null,
      onRestore: () => setState(() => _step = _Step.restoreWords),
    ),
    _Step.restoreWords || _Step.restoring => _RestoreWordsStep(
      words: _restoreWords,
      error: _restoreError,
      busy: _step == _Step.restoring,
      onChanged: (v) => setState(() => _restoreWords = v),
      onContinue: _restore,
      onBack: () => setState(() => _step = _Step.welcome),
    ),
    _Step.passphrase || _Step.creating => _PassphraseStep(
      words: _words,
      writtenDown: _writtenDown,
      busy: _step == _Step.creating,
      error: _createError,
      onWrittenDown: (v) => setState(() => _writtenDown = v),
      onCopy: ref.read(appBootProvider).clipboard.copy,
      onContinue: _create,
      onBack: () => setState(() => _step = _Step.welcome),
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

/// §9.9 step 3: the six recovery words. Typed, not picked — the list is
/// long and the words were written down, so a text field is the honest
/// input.
class _RestoreWordsStep extends StatelessWidget {
  const _RestoreWordsStep({
    required this.words,
    required this.error,
    required this.busy,
    required this.onChanged,
    required this.onContinue,
    required this.onBack,
  });

  final String words;
  final String? error;

  /// Fetching the keyring and re-wrapping it (the phone's prompt shows).
  final bool busy;
  final ValueChanged<String> onChanged;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  bool get _complete =>
      words.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length == 6;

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
              Text(context.l10n.restoreWordsTitle, style: text.headlineSmall),
              const SizedBox(height: DokkiSpace.sm),
              Text(
                context.l10n.restoreWordsBody,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: DokkiSpace.lg),
              TextField(
                autofocus: true,
                enabled: !busy,
                autocorrect: false,
                enableSuggestions: false,
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.done,
                minLines: 2,
                maxLines: 3,
                onChanged: onChanged,
                onSubmitted: (_) => _complete ? onContinue() : null,
                decoration: InputDecoration(
                  labelText: context.l10n.restoreWordsLabel,
                  // Example words stay English: the recovery words always are.
                  hintText: 'apple river stone …',
                  helperText: context.l10n.restoreWordsAlwaysEnglish,
                  helperMaxLines: 2,
                  errorText: error,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: DokkiSpace.lg),
              Text(
                context.l10n.restoreWordsNext,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: DokkiSpace.xl),
              FilledButton(
                onPressed: _complete && !busy ? onContinue : null,
                child: busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(context.l10n.commonContinue),
              ),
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

class _PassphraseStep extends StatelessWidget {
  const _PassphraseStep({
    required this.words,
    required this.writtenDown,
    required this.busy,
    required this.error,
    required this.onWrittenDown,
    required this.onCopy,
    required this.onContinue,
    required this.onBack,
  });

  final List<String> words;
  final bool writtenDown;
  final bool busy;
  final String? error;
  final ValueChanged<bool> onWrittenDown;

  /// The §8.5 clipboard fuse (sensitive flag, 30 s clear).
  final Future<void> Function(String) onCopy;
  final VoidCallback onContinue;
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
                  context.l10n.passphraseChip,
                  icon: Icons.key_outlined,
                ),
              ),
              const SizedBox(height: DokkiSpace.lg),
              Text(context.l10n.passphraseTitle, style: text.headlineSmall),
              const SizedBox(height: DokkiSpace.sm),
              Text(
                context.l10n.passphraseBody,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: DokkiSpace.xl),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(DokkiRadius.card),
                  border: Border.all(
                    color: scheme.tertiary.withValues(alpha: 0.5),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(DokkiSpace.lg),
                  child: Wrap(
                    spacing: DokkiSpace.sm,
                    runSpacing: DokkiSpace.sm,
                    children: [
                      for (var i = 0; i < words.length; i++)
                        FadeSlideIn.staggered(
                          i + 2,
                          offset: const Offset(0, 0.3),
                          child: _WordChip(index: i + 1, word: words[i]),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: DokkiSpace.sm),
              Text(
                context.l10n.passphraseAlwaysEnglish,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () async {
                    // §8.5: flagged sensitive, cleared after 30 s — only
                    // if it is still ours by then.
                    await onCopy(words.join(' '));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(context.l10n.passphraseCopied)),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy_outlined, size: 18),
                  label: Text(context.l10n.commonCopy),
                ),
              ),
              const SizedBox(height: DokkiSpace.md),
              CheckboxListTile(
                value: writtenDown,
                onChanged: busy ? null : (v) => onWrittenDown(v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: Text(context.l10n.passphraseWrittenDown),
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
                onPressed: writtenDown && !busy ? onContinue : null,
                child: AnimatedSwitcher(
                  duration: DokkiDuration.fast,
                  child: busy
                      ? const SizedBox.square(
                          key: ValueKey('busy'),
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          context.l10n.passphraseCreateVault,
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

class _WordChip extends StatelessWidget {
  const _WordChip({required this.index, required this.word});

  final int index;
  final String word;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(DokkiRadius.chip),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: DokkiSpace.md,
          vertical: DokkiSpace.sm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$index',
              style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(width: DokkiSpace.sm),
            Text(
              word,
              style: text.titleMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
