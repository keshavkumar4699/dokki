/// Keys were rotated on another device (`KeyEpochUnknown` from a sync
/// cycle): the cloud keyring holds epochs this phone lacks. Both factors
/// again — the recovery passphrase opens the keyring, the PIN wraps the
/// new keys under this device's Keystore — then sync continues.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/passphrase.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';

Future<void> showMergeKeysSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      sheetAnimationStyle: DokkiMotion.sheet,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _MergeKeysSheet(),
    );

class _MergeKeysSheet extends ConsumerStatefulWidget {
  const _MergeKeysSheet();

  @override
  ConsumerState<_MergeKeysSheet> createState() => _MergeKeysSheetState();
}

class _MergeKeysSheetState extends ConsumerState<_MergeKeysSheet> {
  final _passphrase = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _passphrase.dispose();
    super.dispose();
  }

  Future<void> _merge() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await ref
        .read(appGraphProvider)
        .mergeCloudKeyring(
          recoveryPassphrase: normalisePassphrase(_passphrase.text),
        );
    if (!mounted) {
      return;
    }
    result.fold(
      (added) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                added == 0
                    ? context.l10n.mergeKeysUpToDate
                    : context.l10n.mergeKeysUpdated,
              ),
            ),
          );
      },
      (failure) => setState(() {
        _busy = false;
        _error = describeFailure(context.l10n, failure).detail;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        DokkiSpace.lg,
        DokkiSpace.md,
        DokkiSpace.lg,
        DokkiSpace.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.l10n.mergeKeysTitle, style: text.titleLarge),
          const SizedBox(height: DokkiSpace.sm),
          Text(
            context.l10n.mergeKeysBody,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: DokkiSpace.lg),
          TextField(
            controller: _passphrase,
            enabled: !_busy,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: context.l10n.keysFieldPassphrase,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: DokkiSpace.sm),
            Text(_error!, style: text.bodySmall?.copyWith(color: scheme.error)),
          ],
          const SizedBox(height: DokkiSpace.lg),
          FilledButton.icon(
            onPressed: _busy ? null : _merge,
            icon: const Icon(Icons.key_outlined),
            label: Text(
              _busy
                  ? context.l10n.mergeKeysUpdating
                  : context.l10n.mergeKeysUpdate,
            ),
          ),
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            child: Text(context.l10n.mergeKeysNotNow),
          ),
        ],
      ),
    );
  }
}
