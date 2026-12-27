/// Settings (2026-12-22): the backup first, then what a user comes here to
/// change — language, sounds, telling someone about dokki — and below that
/// how the vault is protected, what it takes up, and which build this is.
/// Lock now sits on Home.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bootstrap/app_graph.dart';
import '../../bootstrap/providers.dart';
import '../../core_ui/export_copy.dart' show formatBytes;
import '../../core_ui/motion.dart';
import '../../core_ui/sounds.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import '../exporting/deliver.dart';
import 'backup_phones_section.dart';
import 'language_sheet.dart';
import 'rotate_keys_sheet.dart';
import 'sync_section.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final boot = ref.watch(appBootProvider);
    final graph = ref.watch(appGraphProvider);
    final scheme = Theme.of(context).colorScheme;
    final isDev = boot.cryptoBackend == CryptoBackend.softwareDev;
    final signals = ref.watch(securitySignalsProvider).value ?? const [];
    final sounds = ref.watch(soundsOnProvider);

    final parts = <Widget>[
      if (signals.isNotEmpty)
        _Warning(l.settingsModifiedDevice(signals.join(', ').toLowerCase())),
      if (isDev) _Warning(l.settingsDevKeysBody, title: l.settingsDevKeysTitle),
      const SyncSection(),
      const BackupPhonesSection(),
      SectionHeader(l.settingsApp),
      ListGroup(
        children: [
          ListTile(
            leading: const TileIcon(Icons.translate_rounded),
            title: Text(l.languageTitle),
            subtitle: Text(currentLanguageName(context, ref)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showLanguagePicker(context),
          ),
          SwitchListTile(
            secondary: TileIcon(
              sounds ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            ),
            title: Text(l.settingsSounds),
            subtitle: Text(l.settingsSoundsBody),
            value: sounds,
            onChanged: (on) {
              unawaited(ref.read(soundsOnProvider.notifier).set(on: on));
              // On: the sound it is about, at once.
              playSound(context, DokkiSound.done);
            },
          ),
          ListTile(
            leading: const TileIcon(Icons.ios_share_rounded),
            title: Text(l.settingsShareApp),
            subtitle: Text(l.settingsShareAppBody),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => shareDokki(context, ref),
          ),
        ],
      ),
      SectionHeader(l.settingsSecurity),
      ListGroup(
        children: [
          // Locking with the phone is rare on Android (most vaults lock on
          // every switch), so the rule is said where people look for it.
          ListTile(
            leading: const TileIcon(Icons.phonelink_lock_rounded),
            title: Text(l.settingsLockRuleTitle),
            subtitle: Text(l.settingsLockRuleBody),
          ),
          if (!isDev)
            ListTile(
              leading: const TileIcon(Icons.verified_user_rounded),
              title: Text(l.settingsHardwareKeysTitle),
              subtitle: Text(l.settingsHardwareKeysBody),
            ),
          ListTile(
            leading: const TileIcon(Icons.vpn_key_rounded),
            title: Text(l.settingsRotateKeys),
            subtitle: Text(switch (ref.watch(rotationRemainingProvider).value) {
              final n? when n > 0 => l.settingsRotateKeysRunning(n),
              _ => l.settingsRotateKeysIdle,
            }),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showRotateKeysSheet(context),
          ),
        ],
      ),
      SectionHeader(l.settingsStorage),
      const _StorageCard(),
      SectionHeader(l.settingsAbout),
      ListGroup(
        children: [
          ListTile(
            leading: const TileIcon(Icons.shield_rounded),
            title: Text(
              l.settingsPrivacyNote,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          ListTile(
            leading: const TileIcon(Icons.info_rounded),
            title: Text(l.appTitle),
            subtitle: Text(
              l.settingsDevice(graph.context.deviceId.substring(0, 8)),
            ),
          ),
        ],
      ),
      // Clear of a three-button navigation bar at the very end.
      SizedBox(height: DokkiSpace.xxxl + MediaQuery.paddingOf(context).bottom),
    ];

    return Scaffold(
      body: DokkiGround(
        child: CustomScrollView(
          slivers: [
            SliverSafeArea(
              bottom: false,
              sliver: SliverToBoxAdapter(child: _Top(title: l.homeSettings)),
            ),
            SliverList.builder(
              itemCount: parts.length,
              itemBuilder: (context, i) =>
                  FadeSlideIn.staggered(i, child: parts[i]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Back, and the title.
class _Top extends StatelessWidget {
  const _Top({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DokkiSpace.gutter,
        DokkiSpace.md,
        DokkiSpace.gutter,
        DokkiSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KeyButton(
            icon: Icons.arrow_back_rounded,
            tooltip: l.commonBack,
            size: const Size(62, 42),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(height: DokkiSpace.lg),
          PageTitle(title, style: Theme.of(context).textTheme.headlineLarge),
        ],
      ),
    );
  }
}

/// Something about this phone or this build the user has to know.
class _Warning extends StatelessWidget {
  const _Warning(this.body, {this.title});

  final String? title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DokkiSpace.gutter,
        DokkiSpace.sm,
        DokkiSpace.gutter,
        DokkiSpace.sm,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(DokkiRadius.card),
        ),
        child: Padding(
          padding: const EdgeInsets.all(DokkiSpace.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.gpp_maybe_rounded, color: scheme.onErrorContainer),
              const SizedBox(width: DokkiSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null) ...[
                      Text(
                        title!,
                        style: text.titleSmall?.copyWith(
                          color: scheme.onErrorContainer,
                        ),
                      ),
                      const SizedBox(height: DokkiSpace.xs),
                    ],
                    Text(
                      body,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
    final l = context.l10n;
    final report = ref.watch(storageBudgetProvider).value;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    if (report == null) {
      return ListGroup(
        children: [
          ListTile(
            leading: const TileIcon(Icons.pie_chart_rounded),
            title: Text(l.settingsStorage),
            subtitle: Text(l.storageMeasuring),
          ),
        ],
      );
    }
    final free = report.freeBytes;
    final parts = [
      (report.assetBytes, DokkiColors.sky),
      (report.thumbnailBytes, DokkiColors.stone),
      (report.exportBytes, DokkiColors.cream),
      (report.logBytes, scheme.outline),
    ];
    final used = parts.fold<int>(0, (sum, p) => sum + p.$1);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DokkiSpace.gutter),
      child: DokkiPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(l.storageVault, style: text.titleSmall)),
                Text(
                  formatBytes(report.totalBytes),
                  style: text.titleSmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: DokkiSpace.md),
            // Each class grows in from nothing on first show.
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: SizedBox(
                height: 10,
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
              l.storageBreakdown(
                formatBytes(report.assetBytes),
                formatBytes(report.thumbnailBytes),
                formatBytes(report.exportBytes),
                formatBytes(report.logBytes),
              ),
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (free != null) ...[
              const SizedBox(height: DokkiSpace.xs),
              Text(
                l.storageTotalFree(
                  formatBytes(report.totalBytes),
                  formatBytes(free),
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
                l.storageNearlyFull,
                style: text.bodySmall?.copyWith(color: scheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
