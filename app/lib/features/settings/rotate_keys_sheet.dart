/// The §8.6 key-rotation flow: the recovery passphrase (checked first),
/// the phone's own authentication, then rotate → rewrap → rekey, with
/// honest progress and failure copy.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/insets.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/passphrase.dart';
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
  final _passphrase = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _passphrase.dispose();
    super.dispose();
  }

  Future<void> _rotate() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await ref
        .read(appGraphProvider)
        .rotateKeys(recoveryPassphrase: normalisePassphrase(_passphrase.text));
    if (!mounted) {
      return;
    }
    result.fold(
      (_) {
        Navigator.of(context).pop();
        showDone(
          ScaffoldMessenger.of(context),
          context.l10n.rotateKeysDone,
          icon: Icons.key_outlined,
        );
      },
      (failure) => setState(
        () => _error = describeFailure(context.l10n, failure).detail,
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
        DokkiSpace.lg,
        0,
        DokkiSpace.lg,
        sheetBottomInset(context) + DokkiSpace.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.settingsRotateKeys, style: text.titleLarge),
          const SizedBox(height: DokkiSpace.xs),
          Text(
            context.l10n.rotateKeysBody,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: DokkiSpace.lg),
          TextField(
            controller: _passphrase,
            obscureText: true,
            decoration: InputDecoration(
              labelText: context.l10n.keysFieldPassphrase,
            ),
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
                : const Icon(Icons.vpn_key_outlined),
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
