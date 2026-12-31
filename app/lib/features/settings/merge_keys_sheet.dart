/// Keys were rotated on another phone whose dokki is older than
/// 2026-12-22 (`KeyEpochUnknown` from a sync cycle): the keyring in Drive
/// opens only with that vault's PIN — or its six recovery words — and this
/// phone's own lock then seals the new keys here. Keys rotated by today's
/// dokki are taken in by the sync itself, unasked (ADR 0011).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/feedback.dart';
import '../../core_ui/insets.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/passphrase.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/recovery_input.dart';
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
  bool _busy = false;
  String? _error;

  Future<void> _merge(String secret) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await ref
        .read(appGraphProvider)
        .mergeCloudKeyring(recoveryPassphrase: normalisePassphrase(secret));
    if (!mounted) {
      return;
    }
    result.fold(
      (added) {
        Navigator.of(context).pop();
        showDone(
          ScaffoldMessenger.of(context),
          added == 0
              ? context.l10n.mergeKeysUpToDate
              : context.l10n.mergeKeysUpdated,
          icon: Icons.vpn_key_rounded,
        );
      },
      (failure) => setState(() {
        _busy = false;
        _error = switch (failure) {
          OperationCancelled() => null,
          AuthenticationFailed() ||
          DecryptionFailed() => context.l10n.restoreWrongPin,
          _ => describeFailure(context.l10n, failure).detail,
        };
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        DokkiSpace.gutter,
        0,
        DokkiSpace.gutter,
        DokkiSpace.lg + sheetBottomInset(context),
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
          RecoverySecretInput(busy: _busy, error: _error, onSubmit: _merge),
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            child: Text(context.l10n.mergeKeysNotNow),
          ),
        ],
      ),
    );
  }
}
