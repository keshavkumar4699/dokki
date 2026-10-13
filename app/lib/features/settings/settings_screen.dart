/// Settings: security status (honest about the dev backend), auto-lock,
/// language, sync, storage and about — as grouped inset lists.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bootstrap/app_graph.dart';
import '../../bootstrap/providers.dart';
import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../l10n/l10n.dart';
import 'language_sheet.dart';
import 'rotate_keys_sheet.dart';
import 'sync_section.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boot = ref.watch(appBootProvider);
    final graph = ref.watch(appGraphProvider);
    final scheme = Theme.of(context).colorScheme;
    final isDev = boot.cryptoBackend == CryptoBackend.softwareDev;
    final signals = ref.watch(securitySignalsProvider).value ?? const [];

    final l = context.l10n;
    final rows = <Widget>[
      if (signals.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            DokkiSpace.lg,
            DokkiSpace.sm,
            DokkiSpace.lg,
            0,
          ),
          child: _StatusCard(
            icon: Icons.gpp_maybe_outlined,
            background: scheme.errorContainer,
            foreground: scheme.onErrorContainer,
            body: l.settingsModifiedDevice(signals.join(', ').toLowerCase()),
          ),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          DokkiSpace.lg,
          DokkiSpace.sm,
          DokkiSpace.lg,
          0,
        ),
        child: _StatusCard(
          icon: isDev
              ? Icons.warning_amber_rounded
              : Icons.verified_user_outlined,
          background: isDev ? scheme.errorContainer : scheme.tertiaryContainer,
          foreground: isDev
              ? scheme.onErrorContainer
              : scheme.onTertiaryContainer,
          title: isDev ? l.settingsDevKeysTitle : l.settingsHardwareKeysTitle,
          body: isDev ? l.settingsDevKeysBody : l.settingsHardwareKeysBody,
        ),
      ),
      SectionHeader(l.settingsSecurity),
      ListGroup(
        children: [
          ListTile(
            leading: const TileIcon(Icons.timer_outlined),
            title: Text(l.settingsAutoLock),
            subtitle: Text(l.settingsAutoLockScreenOff),
          ),
          ListTile(
            leading: const TileIcon(Icons.vpn_key_outlined),
            title: Text(l.settingsRotateKeys),
            subtitle: Text(switch (ref.watch(rotationRemainingProvider).value) {
              final n? when n > 0 => l.settingsRotateKeysRunning(n),
              _ => l.settingsRotateKeysIdle,
            }),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showRotateKeysSheet(context),
          ),
          ListTile(
            leading: const TileIcon(Icons.lock_outline_rounded),
            title: Text(l.settingsLockNow),
            onTap: () => ref.read(sessionProvider).lock(),
          ),
        ],
      ),
      // One row, self-explanatory: no header above it.
      const SizedBox(height: DokkiSpace.lg),
      ListGroup(
        children: [
          ListTile(
            leading: const TileIcon(Icons.translate_rounded),
            title: Text(l.languageTitle),
            subtitle: Text(currentLanguageName(context, ref)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showLanguagePicker(context),
          ),
        ],
      ),
      const SyncSection(),
      SectionHeader(l.settingsStorage),
      const _StorageCard(),
      SectionHeader(l.settingsAbout),
      ListGroup(
        children: [
          ListTile(
            leading: const TileIcon(Icons.info_outline_rounded),
            title: Text(l.appTitle),
            subtitle: Text(
              l.settingsDevice(graph.context.deviceId.substring(0, 8)),
            ),
          ),
          ListTile(
            leading: const TileIcon(Icons.shield_outlined),
            title: Text(
              l.settingsPrivacyNote,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          ListTile(
            leading: const TileIcon(Icons.description_outlined),
            title: Text(l.settingsLicenses),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () =>
                showLicensePage(context: context, applicationName: l.appTitle),
          ),
        ],
      ),
      const SizedBox(height: DokkiSpace.xxxl),
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(title: Text(l.homeSettings)),
          SliverList.builder(
            itemCount: rows.length,
            itemBuilder: (context, i) =>
                FadeSlideIn.staggered(i, child: rows[i]),
          ),
        ],
      ),
    );
  }
}

/// A tinted card that states one fact about the vault's security.
class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.body,
    this.title,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final String? title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      color: background,
      child: Padding(
        padding: const EdgeInsets.all(DokkiSpace.lg + 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: foreground),
            const SizedBox(width: DokkiSpace.md + 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) ...[
                    Text(
                      title!,
                      style: text.titleSmall?.copyWith(color: foreground),
                    ),
                    const SizedBox(height: DokkiSpace.xs),
                  ],
                  Text(
                    body,
                    style: text.bodySmall?.copyWith(color: foreground),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// §7.6 storage accounting: what the vault holds and how much room is
/// left, honestly broken down by class — and drawn as one stacked bar.
class _StorageCard extends ConsumerWidget {
  const _StorageCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(storageBudgetProvider).value;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    if (report == null) {
      return ListGroup(
        children: [
          ListTile(
            leading: const TileIcon(Icons.pie_chart_outline_rounded),
            title: Text(context.l10n.settingsStorage),
            subtitle: Text(context.l10n.storageMeasuring),
          ),
        ],
      );
    }
    String mb(int bytes) => '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    final free = report.freeBytes;
    final parts = [
      (report.assetBytes, scheme.primary),
      (report.thumbnailBytes, scheme.outline),
      (report.exportBytes, scheme.tertiary),
      (report.logBytes, scheme.outlineVariant),
    ];
    final used = parts.fold<int>(0, (sum, p) => sum + p.$1);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.lg),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(DokkiSpace.lg + 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.storageVault,
                      style: text.titleSmall,
                    ),
                  ),
                  Text(
                    mb(report.totalBytes),
                    style: text.titleSmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DokkiSpace.md),
              // Each class grows in from nothing on first show.
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  height: 8,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: reduceMotion(context) ? 1 : 0, end: 1),
                    duration: DokkiDuration.page,
                    curve: DokkiCurves.enter,
                    builder: (context, t, _) => Row(
                      // A colour box with no child is as small as it is
                      // allowed to be; stretch gives every segment the
                      // bar's full height.
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (used > 0)
                          for (final (bytes, color) in parts)
                            if (bytes > 0)
                              Flexible(
                                flex: (bytes * 1000 ~/ used).clamp(1, 1000),
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: t,
                                  child: ColoredBox(color: color),
                                ),
                              ),
                        if (used == 0)
                          Expanded(
                            child: ColoredBox(
                              color: scheme.surfaceContainerHighest,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: DokkiSpace.md),
              Text(
                context.l10n.storageBreakdown(
                  mb(report.assetBytes),
                  mb(report.thumbnailBytes),
                  mb(report.exportBytes),
                  mb(report.logBytes),
                ),
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              if (free != null) ...[
                const SizedBox(height: DokkiSpace.xs),
                Text(
                  context.l10n.storageTotalFree(
                    mb(report.totalBytes),
                    mb(free),
                  ),
                  style: text.bodySmall?.copyWith(
                    color: report.underPressure
                        ? scheme.error
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (report.underPressure) ...[
                const SizedBox(height: DokkiSpace.xs),
                Text(
                  context.l10n.storageNearlyFull,
                  style: text.bodySmall?.copyWith(color: scheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
