/// Shown instead of the app when stage-1 boot refuses to go on.
library;

import 'package:flutter/material.dart';

import '../../bootstrap/boot_failure.dart';
import '../../core_ui/theme.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';

class BootFailureApp extends StatelessWidget {
  const BootFailureApp({required this.failure, this.locale, super.key});

  final BootFailure failure;

  /// The saved language, if one was readable; otherwise the phone's.
  final Locale? locale;

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => context.l10n.appTitle,
    debugShowCheckedModeBanner: false,
    // One look, day and night (docs/DESIGN.md, "Visual design").
    theme: DokkiTheme.dark(),
    locale: locale,
    supportedLocales: appSupportedLocales,
    localizationsDelegates: appLocalizationsDelegates,
    localeListResolutionCallback: (device, _) =>
        resolveDeviceLocale(device ?? const []),
    home: BootFailureScreen(failure: failure),
  );
}

class BootFailureScreen extends StatelessWidget {
  const BootFailureScreen({required this.failure, super.key});

  final BootFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final (title, body) = switch (failure.reason) {
      BootFailureReason.keystoreUnavailable => (
        l10n.bootFailureKeystoreTitle,
        l10n.bootFailureKeystoreBody,
      ),
      BootFailureReason.developmentVault => (
        l10n.bootFailureDevVaultTitle,
        l10n.bootFailureDevVaultBody,
      ),
      BootFailureReason.unexpected => (
        l10n.bootFailureUnexpectedTitle,
        l10n.bootFailureUnexpectedBody,
      ),
    };
    return Scaffold(
      body: DokkiGround(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(DokkiSpace.gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.gpp_bad_rounded, size: 48, color: scheme.error),
                  const SizedBox(height: DokkiSpace.md),
                  Text(title, style: text.headlineMedium),
                  const SizedBox(height: DokkiSpace.sm),
                  Text(
                    body,
                    style: text.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
