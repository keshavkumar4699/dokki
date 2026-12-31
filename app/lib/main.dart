/// Entry point: compose the graph, then hand it to Riverpod and the router.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vault_domain/vault_domain.dart';

import 'bootstrap/app_lifecycle.dart';
import 'bootstrap/composition_root.dart';
import 'bootstrap/error_boundary.dart';
import 'bootstrap/language_preference.dart';
import 'bootstrap/providers.dart';
import 'bootstrap/sounds.dart';
import 'core_ui/sounds.dart';
import 'core_ui/theme.dart';
import 'features/app_lock/boot_failure_screen.dart';
import 'features/app_lock/lock_gate.dart';
import 'l10n/l10n.dart';
import 'l10n/language_providers.dart';
import 'routing/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();
  // The language first: even the "couldn't start" screen should speak it.
  final languages = (await guardBoot(LanguagePreference.open)).value;
  final languageTag = await languages?.read();
  final sounds = (await guardBoot(SoundPreference.open)).value;
  final soundsOn = await sounds?.isOn() ?? true;
  final booted = await guardBoot(composeBoot);
  final boot = booted.value;
  if (boot == null) {
    runApp(
      BootFailureApp(
        failure: booted.failure!,
        locale: languageForTag(languageTag)?.locale,
      ),
    );
    return;
  }
  runApp(
    ProviderScope(
      overrides: [
        appBootProvider.overrideWithValue(boot),
        languagePreferenceProvider.overrideWithValue(languages),
        initialLanguageTagProvider.overrideWithValue(languageTag),
        soundPreferenceProvider.overrideWithValue(sounds),
        initialSoundsOnProvider.overrideWithValue(soundsOn),
      ],
      child: const DokkiApp(),
    ),
  );
}

/// Errors nobody caught. In a debug build they stay loud; in a release
/// build they are logged — by type only, never by message, because a
/// message can carry a file path (§12.4) — and the app keeps running
/// instead of dying on an error the user cannot do anything about.
void _installErrorHandlers() {
  final log = VaultLog(
    sink: const DeveloperLogSink(),
    debugEnabled: kDebugMode,
  );
  final presentInDebug = FlutterError.onError;
  FlutterError.onError = (details) {
    log.e(
      'uncaught (framework)',
      failureCode: details.exception.runtimeType.toString(),
    );
    if (kDebugMode) {
      presentInDebug?.call(details);
    }
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    log.e('uncaught (async)', failureCode: error.runtimeType.toString());
    // Handled: a stray async error must not take the vault down with it.
    return !kDebugMode;
  };
}

class DokkiApp extends ConsumerWidget {
  const DokkiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    // The place comes back after Android stops dokki in the background
    // (see routerProvider).
    restorationScopeId: 'dokki',
    onGenerateTitle: (context) => context.l10n.appTitle,
    debugShowCheckedModeBanner: false,
    // One look, day and night (docs/DESIGN.md, "Visual design").
    theme: DokkiTheme.dark(),
    locale: ref.watch(appLocaleProvider),
    supportedLocales: appSupportedLocales,
    localizationsDelegates: appLocalizationsDelegates,
    localeListResolutionCallback: (device, _) =>
        resolveDeviceLocale(device ?? const []),
    routerConfig: ref.watch(routerProvider),
    // The lock is drawn over the screens, never routed to (LockGate).
    builder: (context, child) => AppLifecycle(child: LockGate(child: child!)),
  );
}
