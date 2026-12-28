/// Wires platform lifecycle into the `UnlockSession` (§5.5, §8.4): the
/// vault stays open in the background and locks when the phone does —
/// not when the screen merely goes dark (2026-12-22). On every lock the
/// database handle, decrypted previews and decoded images go, so nothing
/// outlives the keys; the screens themselves stay, under the lock
/// (`LockGate`), and Back there leaves the app instead of walking back
/// through them.
library;

import 'dart:async';

import 'package:flutter/material.dart' hide LockState;
import 'package:flutter/services.dart';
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
  StreamSubscription<void>? _phoneLocked;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _phoneLocked = ref
        .read(appBootProvider)
        .phoneLocked
        .listen((_) => ref.read(sessionProvider).platformLockSignal());
  }

  @override
  void dispose() {
    unawaited(_phoneLocked?.cancel());
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The lock is up over kept screens (or a cold start's first unlock).
  bool get _gated =>
      ref.read(sessionProvider).hasVault && ref.read(openVaultProvider) == null;

  // Registered before the router's own back handling, so asked first.
  @override
  Future<bool> didPopRoute() async {
    if (!_gated) {
      return false;
    }
    await SystemNavigator.pop();
    return true;
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) => _gated;

  @override
  void handleCommitBackGesture() {
    if (_gated) {
      unawaited(SystemNavigator.pop());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Backgrounding does NOT lock: the vault stays open until the phone
    // locks. Coming back is only a cue to sweep the share cache, and a
    // copied number whose time was up while nobody could look.
    if (state == AppLifecycleState.resumed) {
      final boot = ref.read(appBootProvider);
      unawaited(boot.sweepShareCacheSoon());
      unawaited(boot.clipboard.resumed());
    }
    // Leaving the app ends every Undo window: what was removed is removed
    // now, while the vault is certainly still open.
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      unawaited(ref.read(pendingRemovalsProvider.notifier).commitAll());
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
      // `valueOrNull`: an AsyncError's `value` rethrows.
      final was = previous?.valueOrNull?.running ?? false;
      final now = next.valueOrNull?.running ?? false;
      if (was && !now && ref.read(openVaultProvider) != null) {
        // A cycle just finished: peers' edits and downloaded bytes may
        // have changed what every list and preview should show.
        ref
          ..invalidate(entriesStreamProvider)
          ..invalidate(entryStreamProvider)
          ..invalidate(thumbnailBytesProvider);
      }
    });
    ref.listen<AsyncValue<LockState>>(lockStateProvider, (previous, next) {
      if (next.value == LockState.locked &&
          previous?.value != LockState.locked) {
        _locked();
      }
    });
    return widget.child;
  }

  void _locked() {
    // A removal still waiting for its Undo never happens: the item is
    // there again after unlock (see PendingRemovals).
    ref.read(pendingRemovalsProvider.notifier).dropAll();
    // The lock goes up. Kept screens stop watching decrypted previews,
    // which lets every one of them be disposed (thumbnailBytesProvider);
    // the lists keep what they showed and reload on the next open.
    ref.read(openVaultProvider.notifier).state = null;
    // Decoded pixels in the image cache go with the keys too.
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    // A snack bar's Undo or Retry belongs to the vault that just closed.
    ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
    FocusManager.instance.primaryFocus?.unfocus();
    // SQLCipher must not stay open past the key.
    unawaited(ref.read(appBootProvider).closeVault());
  }
}
