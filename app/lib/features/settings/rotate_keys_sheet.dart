/// The §8.6 key-rotation flow: what it does, one button, the phone's own
/// authentication, then rotate → rewrap → rekey, with honest progress and
/// failure copy. Nothing to type (ADR 0011).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/insets.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';

Future<void> showRotateKeysSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      sheetAnimationStyle: DokkiMotion.sheet,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _RotateKeysSheet(),
    );

class _RotateKeysSheet extends ConsumerStatefulWidget {
  const _RotateKeysSheet();

  @override
  ConsumerState<_RotateKeysSheet> createState() => _RotateKeysSheetState();
}

class _RotateKeysSheetState extends ConsumerState<_RotateKeysSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _rotate() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await ref.read(appGraphProvider).rotateKeys();
    if (!mounted) {
      return;
    }
    result.fold(
      (_) {
        Navigator.of(context).pop();
        showDone(
          ScaffoldMessenger.of(context),
          context.l10n.rotateKeysDone,
          icon: Icons.vpn_key_rounded,
        );
      },
      // Backing out of the phone's prompt is no error.
      (failure) => setState(
        () => _error = failure is OperationCancelled
            ? null
            : describeFailure(context.l10n, failure).detail,
      ),
    );
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        DokkiSpace.gutter,
        0,
        DokkiSpace.gutter,
        sheetBottomInset(context) + DokkiSpace.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.l10n.settingsRotateKeys, style: text.titleLarge),
          const SizedBox(height: DokkiSpace.sm),
          Text(
            context.l10n.rotateKeysBody,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (_error != null) ...[
            const SizedBox(height: DokkiSpace.md),
            Text(_error!, style: text.bodySmall?.copyWith(color: scheme.error)),
          ],
          const SizedBox(height: DokkiSpace.lg),
          FilledButton.icon(
            onPressed: _busy ? null : _rotate,
            icon: _busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.vpn_key_rounded),
            label: Text(
              _busy
                  ? context.l10n.rotateKeysRotating
                  : context.l10n.rotateKeysRotate,
            ),
          ),
          const SizedBox(height: DokkiSpace.sm),
          OutlinedButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            child: Text(context.l10n.commonCancel),
          ),
        ],
      ),
    );
  }
}
