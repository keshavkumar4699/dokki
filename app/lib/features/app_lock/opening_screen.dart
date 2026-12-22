/// Shown between "unlocked" and "vault open": derives K_db, opens the
/// SQLCipher database, builds the graph. Usually a few hundred ms; the
/// first open after a Phase-1 install also encrypts the legacy database.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import '../../bootstrap/app_graph.dart';
import '../../bootstrap/providers.dart';
import '../../core_ui/failure_messages.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/sounds.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import 'unlock_screen.dart' show LockMark;

class OpeningScreen extends ConsumerStatefulWidget {
  const OpeningScreen({super.key});

  @override
  ConsumerState<OpeningScreen> createState() => _OpeningScreenState();
}

class _OpeningScreenState extends ConsumerState<OpeningScreen> {
  VaultFailure? _failure;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    setState(() => _failure = null);
    final boot = ref.read(appBootProvider);
    // Loaded while the database opens, so the first one is on time.
    boot.sounds.prepare();
    final result = await boot.openVault();
    if (!mounted) {
      return;
    }
    result.fold((graph) {
      playSound(context, DokkiSound.open);
      ref.read(openVaultProvider.notifier).state = graph;
      // Foreground sync on app open (§16 R15): background jobs are a
      // bonus, never the only path. Fire-and-forget; the controller
      // debounces overlapping kicks from the first edits.
      _kickSync(graph);
    }, (failure) => setState(() => _failure = failure));
  }

  Future<void> _kickSync(AppGraph graph) async {
    final boot = ref.read(appBootProvider);
    if (boot.connectSyncOnOpen) {
      // Onboarding signed in before this vault existed: publish the
      // keyring and announce the device now, so the account chosen on
      // the first screen is the one holding the backup.
      boot.connectSyncOnOpen = false;
      await graph.syncLink.connect(deviceId: graph.context.deviceId);
    }
    if (await graph.syncLink.authState() == CloudAuthState.signedIn) {
      // Whatever the last session left in the open segment goes up now:
      // this is the only scheduled moment without a background worker
      // (R15), so it must not wait for the five-minute seal.
      await graph.sync.syncNow(sealNow: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final failure = _failure;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: DokkiGround(
        child: failure == null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const LockMark(verifying: true, unlocked: true),
                    const SizedBox(height: DokkiSpace.lg),
                    FadeSlideIn.staggered(
                      2,
                      child: Text(
                        context.l10n.openingVault,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : _Closed(
                failure: failure,
                onRetry: _open,
                onLock: () => ref.read(sessionProvider).lock(),
              ),
      ),
    );
  }
}

/// The database would not open: why, and both ways on — never a dead end.
class _Closed extends StatelessWidget {
  const _Closed({
    required this.failure,
    required this.onRetry,
    required this.onLock,
  });

  final VaultFailure failure;
  final VoidCallback onRetry;
  final VoidCallback onLock;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final copy = describeFailure(l, failure);
    return EmptyState(
      icon: Icons.lock_person_rounded,
      title: copy.title,
      message: copy.detail,
      action: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton(onPressed: onRetry, child: Text(l.openingTryAgain)),
          const SizedBox(height: DokkiSpace.sm),
          TextButton(onPressed: onLock, child: Text(l.openingLock)),
        ],
      ),
    );
  }
}
