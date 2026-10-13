/// Wires platform lifecycle into the `UnlockSession` (§5.5, §8.4): the
/// vault stays open in the background and locks when the phone does (the
/// screen turns off); on every lock, cached plaintext previews and the
/// database handle go, so nothing outlives the keys.
library;

import 'dart:async';

import 'package:flutter/widgets.dart' hide LockState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_app_core/vault_app_core.dart' show SyncStatus;
import 'package:vault_domain/vault_domain.dart';

import '../l10n/l10n.dart';
import 'providers.dart';

final class AppLifecycle extends ConsumerStatefulWidget {
  const AppLifecycle({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppLifecycle> createState() => _AppLifecycleState();
}

class _AppLifecycleState extends ConsumerState<AppLifecycle>
    with WidgetsBindingObserver {
  StreamSubscription<void>? _screenOff;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _screenOff = ref
        .read(appBootProvider)
        .screenOff
        .listen((_) => ref.read(sessionProvider).platformLockSignal());
  }

  @override
  void dispose() {
    unawaited(_screenOff?.cancel());
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Backgrounding does NOT lock: the vault stays open until the phone
    // locks. Coming back is only a cue to sweep the share cache.
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(appBootProvider).sweepShareCacheSoon());
    }
  }

  @override
  Widget build(BuildContext context) {
    // The phone's authentication prompt speaks the app's language; this
    // rebuilds whenever the language changes.
    ref
        .read(appBootProvider)
        .setAuthPromptText(
          title: context.l10n.unlockPromptTitle,
          subtitle: context.l10n.unlockPromptSubtitle,
        );
    ref.listen<AsyncValue<SyncStatus>>(syncStatusProvider, (previous, next) {
      // `valueOrNull`: while locked the provider is in error (no graph),
      // and an AsyncError's `value` rethrows.
      final was = previous?.valueOrNull?.running ?? false;
      final now = next.valueOrNull?.running ?? false;
      if (was && !now && ref.read(openVaultProvider) != null) {
        // A cycle just finished: peers' edits and downloaded bytes may
        // have changed what every list and preview should show.
        ref
          ..invalidate(entriesProvider)
          ..invalidate(entryProvider)
          ..invalidate(thumbnailBytesProvider);
      }
    });
    ref.listen<AsyncValue<LockState>>(lockStateProvider, (previous, next) {
      if (next.value == LockState.locked &&
          previous?.value != LockState.locked) {
        // Every decrypted preview goes with the keys, and so does the
        // database handle: SQLCipher must not stay open past the key.
        ref
          ..invalidate(thumbnailBytesProvider)
          ..invalidate(entriesProvider)
          ..invalidate(entryProvider);
        ref.read(openVaultProvider.notifier).state = null;
        unawaited(ref.read(appBootProvider).closeVault());
      }
    });
    return widget.child;
  }
}
