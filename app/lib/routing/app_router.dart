/// GoRouter configuration (§15.2). One `redirect`: no vault exists →
/// onboarding; a vault exists → never onboarding, but on to Home — or, for
/// a vault made a moment ago, to the page that asks for the user's own
/// photo and papers. Locking is not a place
/// any more (2026-12-22): `LockGate` draws the lock over whatever screen
/// is open and keeps it for the next unlock.
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../bootstrap/providers.dart';
import '../features/copies/copy_screen.dart';
import '../features/copies/copy_tools.dart';
import '../features/entry_detail/entry_detail_screen.dart';
import '../features/folders/folder_screen.dart';
import '../features/folders/people_screen.dart';
import '../features/home/home_tab.dart';
import '../features/kit/kit_screen.dart';
import '../features/onboarding/onboarding_flow.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/vault_list/files_tab.dart';
import 'routes.dart';
import 'transitions.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _LockRefresh(ref);
  ref.onDispose(refresh.dispose);
  return GoRouter(
    initialLocation: Routes.vault,
    refreshListenable: refresh,
    // When Android stops dokki in the background, the stack of screens
    // comes back with it (Flutter state restoration: Android's saved
    // state, not a file). Swiping dokki away still starts on Home.
    restorationScopeId: 'router',
    extraCodec: const _PlaceExtras(),
    redirect: (context, state) {
      // Read the session directly, not through a derived provider: this
      // runs synchronously inside listener callbacks, and Riverpod
      // notifies `ref.listen` callbacks *before* it invalidates providers
      // that `watch` the same source.
      final hasVault = ref.read(sessionProvider).hasVault;
      final at = state.matchedLocation;
      if (!hasVault) {
        return at == Routes.onboarding ? null : Routes.onboarding;
      }
      if (at == Routes.onboarding) {
        return ref.read(appBootProvider).introduceKit
            ? Routes.start
            : Routes.vault;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.onboarding,
        pageBuilder: (_, state) =>
            FadeThroughPage(key: state.pageKey, child: const OnboardingFlow()),
      ),
      GoRoute(
        path: Routes.start,
        pageBuilder: (_, state) => FadeThroughPage(
          key: state.pageKey,
          child: const KitScreen(first: true),
        ),
      ),
      // The four tabs (2026-12-28): each keeps its own stack and scroll
      // position while another is in front.
      StatefulShellRoute(
        restorationScopeId: 'tabs',
        builder: (_, _, shell) => AppShell(shell: shell),
        navigatorContainerBuilder: (_, shell, children) =>
            ShellBranches(index: shell.currentIndex, children: children),
        branches: [
          StatefulShellBranch(
            restorationScopeId: 'home',
            routes: [
              GoRoute(
                path: Routes.vault,
                pageBuilder: (_, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const HomeTab(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            restorationScopeId: 'files',
            routes: [
              GoRoute(
                path: Routes.files,
                pageBuilder: (_, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const FilesTab(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            restorationScopeId: 'people',
            routes: [
              GoRoute(
                path: Routes.people,
                pageBuilder: (_, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const PeopleTab(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            restorationScopeId: 'settings',
            routes: [
              GoRoute(
                path: Routes.settings,
                pageBuilder: (_, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const SettingsTab(),
                ),
              ),
            ],
          ),
        ],
      ),
      // Everything else opens full-screen above the tabs.
      GoRoute(
        path: Routes.entryPattern,
        builder: (_, state) => EntryDetailScreen(
          entryId: state.pathParameters['id']!,
          // Set when the entry is opened from a person's folder, or was
          // just added for one.
          fromFolder: switch (state.extra) {
            final String folderId => folderId,
            JustSaved(:final folderId) => folderId,
            _ => null,
          },
          justSaved: switch (state.extra) {
            JustSaved(:final message) => message,
            _ => null,
          },
        ),
      ),
      GoRoute(
        path: Routes.folderPattern,
        builder: (_, state) =>
            FolderScreen(folderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.copyPattern,
        builder: (_, state) => CopyScreen(
          items: [
            ...?state.uri.queryParameters['of']
                ?.split(',')
                .where((id) => id.isNotEmpty),
          ],
          start: CopyTool.values
              .asNameMap()[state.uri.queryParameters['start']],
        ),
      ),
      GoRoute(path: Routes.kit, builder: (_, _) => const KitScreen()),
      GoRoute(
        path: Routes.kitOfPattern,
        builder: (_, state) => KitScreen(person: state.pathParameters['id']),
      ),
    ],
  );
});

/// What of a route's extra survives a restart: a folder id (a string).
/// A "just saved" note belongs to the moment it was said, not to a
/// restored screen.
final class _PlaceExtras extends Codec<Object?, Object?> {
  const _PlaceExtras();

  @override
  Converter<Object?, Object?> get encoder => const _KeepStrings();

  @override
  Converter<Object?, Object?> get decoder => const _KeepStrings();
}

final class _KeepStrings extends Converter<Object?, Object?> {
  const _KeepStrings();

  @override
  Object? convert(Object? input) => input is String ? input : null;
}

/// Bridges the lock-state stream into a `Listenable` for GoRouter.
final class _LockRefresh extends ChangeNotifier {
  _LockRefresh(Ref ref) {
    _subs = [
      ref.listen<AsyncValue<Object?>>(
        lockStateProvider,
        (_, _) => notifyListeners(),
      ),
      ref.listen<Object?>(openVaultProvider, (_, _) => notifyListeners()),
    ];
  }

  late final List<ProviderSubscription<Object?>> _subs;

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.close();
    }
    super.dispose();
  }
}
