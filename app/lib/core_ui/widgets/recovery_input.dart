/// How a vault's recovery secret is typed back: the 6-digit vault PIN on
/// a pad — or, for a vault made before PINs, its six recovery words.
/// Shared by the restore step of onboarding and the unlock screen's
/// "set this phone up again" path, so the two never drift.
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../motion.dart';
import '../tokens.dart';
import 'pin_pad.dart';

/// The vault PIN's length.
const vaultPinLength = 6;

/// What a page says over [RecoverySecretInput]: which secret it wants.
({String title, String body}) recoveryHeading(
  AppLocalizations l, {
  required bool words,
}) => words
    ? (title: l.restoreWordsLabel, body: l.restoreWordsAlwaysEnglish)
    : (title: l.restorePinTitle, body: l.restorePinBody);

class RecoverySecretInput extends StatefulWidget {
  const RecoverySecretInput({
    required this.onSubmit,
    this.busy = false,
    this.error,
    this.onWords,
    super.key,
  });

  /// Called with the PIN, or the words as typed (the caller normalises).
  final Future<void> Function(String secret) onSubmit;

  /// The secret is being checked (the pad's dots ripple meanwhile).
  final bool busy;

  /// Why the last attempt failed; a new one shakes the pad.
  final String? error;

  /// Told whether the words are typed instead of the PIN, by a page whose
  /// [recoveryHeading] says which; the field then does not say it again.
  final ValueChanged<bool>? onWords;

  @override
  State<RecoverySecretInput> createState() => _RecoverySecretInputState();
}

class _RecoverySecretInputState extends State<RecoverySecretInput> {
  bool _words = false;
  String _typed = '';

  bool get _wordsComplete =>
      _typed.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length ==
      6;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final error = widget.error;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSwitcher(
          duration: DokkiDuration.normal,
          switchInCurve: DokkiCurves.enter,
          child: _words
              ? Column(
                  key: const ValueKey('words'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      autofocus: true,
                      enabled: !widget.busy,
                      autocorrect: false,
                      enableSuggestions: false,
                      keyboardType: TextInputType.visiblePassword,
                      textInputAction: TextInputAction.done,
                      minLines: 2,
                      maxLines: 3,
                      onChanged: (v) => setState(() => _typed = v),
                      onSubmitted: (_) =>
                          _wordsComplete ? widget.onSubmit(_typed) : null,
                      decoration: InputDecoration(
                        labelText: widget.onWords == null
                            ? l.restoreWordsLabel
                            : null,
                        // Example words stay English: the words always are.
                        hintText: 'apple river stone …',
                        helperText: widget.onWords == null
                            ? l.restoreWordsAlwaysEnglish
                            : null,
                        helperMaxLines: 4,
                        errorMaxLines: 4,
                        errorText: error,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: DokkiSpace.lg),
                    FilledButton(
                      onPressed: _wordsComplete && !widget.busy
                          ? () => widget.onSubmit(_typed)
                          : null,
                      child: widget.busy
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l.commonContinue),
                    ),
                  ],
                )
              : Column(
                  key: const ValueKey('pin'),
                  children: [
                    // Above the dots: under the pad it would be off the
                    // screen on a small phone.
                    AnimatedSize(
                      duration: DokkiDuration.normal,
                      child: error == null
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(
                                bottom: DokkiSpace.lg,
                              ),
                              child: Text(
                                error,
                                textAlign: TextAlign.center,
                                style: text.bodyMedium?.copyWith(
                                  color: scheme.error,
                                ),
                              ),
                            ),
                    ),
                    PinPad(
                      length: vaultPinLength,
                      enabled: !widget.busy,
                      error: error != null,
                      onCompleted: widget.onSubmit,
                    ),
                  ],
                ),
        ),
        const SizedBox(height: DokkiSpace.sm),
        TextButton(
          onPressed: widget.busy
              ? null
              : () {
                  setState(() {
                    _words = !_words;
                    _typed = '';
                  });
                  widget.onWords?.call(_words);
                },
          child: Text(_words ? l.pinUsePin : l.pinUseWords),
        ),
      ],
    );
  }
}
