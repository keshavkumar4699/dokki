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

class RecoverySecretInput extends StatefulWidget {
  const RecoverySecretInput({
    required this.onSubmit,
    this.busy = false,
    this.error,
    super.key,
  });

  /// Called with the PIN, or the words as typed (the caller normalises).
  final Future<void> Function(String secret) onSubmit;

  /// The secret is being checked (the pad's dots ripple meanwhile).
  final bool busy;

  /// Why the last attempt failed; a new one shakes the pad.
  final String? error;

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
                        labelText: l.restoreWordsLabel,
                        // Example words stay English: the words always are.
                        hintText: 'apple river stone …',
                        helperText: l.restoreWordsAlwaysEnglish,
                        helperMaxLines: 2,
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
                    PinPad(
                      length: vaultPinLength,
                      enabled: !widget.busy,
                      error: error != null,
                      onCompleted: widget.onSubmit,
                    ),
                    AnimatedSize(
                      duration: DokkiDuration.normal,
                      child: error == null
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(
                                top: DokkiSpace.sm,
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
                  ],
                ),
        ),
        const SizedBox(height: DokkiSpace.sm),
        TextButton(
          onPressed: widget.busy
              ? null
              : () => setState(() {
                  _words = !_words;
                  _typed = '';
                }),
          child: Text(_words ? l.pinUsePin : l.pinUseWords),
        ),
      ],
    );
  }
}
