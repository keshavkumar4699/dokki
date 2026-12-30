/// The last tab (2026-12-28): the user themselves and their form kit, the
/// backup, then what people come here to change — language, sounds,
/// telling someone about dokki — and below that how the vault is
/// protected, what it takes up, and which build this is.
///
/// The search on top picks out single settings, by what they are called
/// and by the words people have for them ("password", "new phone"). Lock
/// sits on Home.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../bootstrap/app_graph.dart';
import '../../bootstrap/providers.dart';
import '../../core_ui/export_copy.dart' show formatBytes;
import '../../core_ui/motion.dart';
import '../../core_ui/search_query.dart';
import '../../core_ui/sounds.dart';
import '../../core_ui/tokens.dart';
import '../../core_ui/widgets/common.dart';
import '../../core_ui/widgets/surfaces.dart';
import '../../l10n/l10n.dart';
import '../../routing/routes.dart';
import '../exporting/deliver.dart';
import '../folders/own_face.dart';
import '../kit/kit_providers.dart';
import '../shell/search_tab.dart';
import '../vault_list/entry_search.dart' show searchLanguages;
import 'backup_phones_section.dart';
import 'language_sheet.dart';
import 'rotate_keys_sheet.dart';
import 'sync_section.dart';

/// One thing on the page.
typedef _Setting = ({
  Widget row,

  /// What the search knows it by, besides the title of its part.
  List<String> words,
});

/// Things that belong together, under one title.
final class _Part {
  const _Part(this.settings, {this.title, this.framed = true});

  final List<_Setting> settings;
  final String? title;

  /// Rows on one card; otherwise each is a card of its own.
  final bool framed;

  /// What of it answers [query]; `null` when nothing does.
  _Part? answering(SearchQuery query) {
    final found = [
      for (final setting in settings)
        if (query.matches([?title, ...setting.words])) setting,
    ];
    return found.isEmpty ? null : _Part(found, title: title, framed: framed);
  }

  List<Widget> get widgets => [
    if (title case final title?)
      SectionHeader(title)
    else
      const SizedBox(height: DokkiSpace.md),
    if (framed)
      ListGroup(children: [for (final setting in settings) setting.row])
    else
      for (final setting in settings) setting.row,
  ];
}

class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final boot = ref.watch(appBootProvider);
    final signals = ref.watch(securitySignalsProvider).value ?? const [];
    final isDev = boot.cryptoBackend == CryptoBackend.softwareDev;
    final parts = _parts(context, ref, isDev: isDev);
    final page = <Widget>[
      if (signals.isNotEmpty)
        _Warning(l.settingsModifiedDevice(signals.join(', ').toLowerCase())),
      if (isDev) _Warning(l.settingsDevKeysBody, title: l.settingsDevKeysTitle),
      for (final part in parts) ...part.widgets,
    ];

    return SearchTab(
      route: Routes.settings,
      hint: l.searchSettings,
      results: (context, query) {
        final found = [
          for (final part in parts) ...?part.answering(query)?.widgets,
        ];
        return SearchResults(
          slivers: [
            if (found.isEmpty)
              const NothingFound()
            else
              SliverList.list(children: found),
          ],
        );
      },
      page: (context) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              DokkiSpace.gutter,
              DokkiSpace.sm + MediaQuery.paddingOf(context).top,
              DokkiSpace.gutter,
              DokkiSpace.xs,
            ),
            sliver: SliverToBoxAdapter(child: PageTitle(l.homeSettings)),
          ),
          SliverList.builder(
            itemCount: page.length,
            itemBuilder: (context, i) =>
                FadeSlideIn.staggered(i, child: page[i]),
          ),
          // Clear of the bar (the shell's padding counts it).
          SliverToBoxAdapter(
            child: SizedBox(
              height: DokkiSpace.xxl + MediaQuery.paddingOf(context).bottom,
            ),
          ),
        ],
      ),
    );
  }

  List<_Part> _parts(
    BuildContext context,
    WidgetRef ref, {
    required bool isDev,
  }) {
    final l = context.l10n;
    final languages = searchLanguages(l);
    final sounds = ref.watch(soundsOnProvider);
    final kit = ref.watch(kitProvider(null));
    final phones = watchBackupPhones(ref);

    /// A setting under its name, and the other words for it ([id] in
    /// `settingsWords`), in the app's language and in English.
    _Setting setting(
      String id,
      String Function(AppLocalizations) name,
      Widget row,
    ) => (
      row: row,
      words: [
        for (final language in languages) ...[
          name(language),
          language.settingsWords(id),
        ],
      ],
    );

    return [
      _Part([
        setting('profile', (l) => l.homeMe, const _ProfileRow()),
        setting(
          'kit',
          (l) => l.kitTitle,
          ListTile(
            leading: const TileIcon(Icons.assignment_ind_rounded),
            title: Text(l.kitTitle),
            subtitle: Text(l.kitReady(kit.ready, kit.total)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => unawaited(context.push(Routes.kit)),
          ),
        ),
      ]),
      _Part([
        setting('backup', (l) => l.homeBackupTitle, const SyncSection()),
      ], framed: false),
      if (phones.isNotEmpty)
        _Part(title: l.backupPhonesTitle, [
          for (final phone in phones)
            setting(
              'phones',
              (l) => backupPhoneName(l, phone),
              BackupPhoneRow(phone),
            ),
          setting(
            'phones',
            (l) => l.backupPhonesTitle,
            const BackupPhonesNote(),
          ),
        ]),
      _Part(title: l.settingsApp, [
        setting(
          'language',
          (l) => l.languageTitle,
          ListTile(
            leading: const TileIcon(Icons.translate_rounded),
            title: Text(l.languageTitle),
            subtitle: Text(currentLanguageName(context, ref)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showLanguagePicker(context),
          ),
        ),
        setting(
          'sounds',
          (l) => l.settingsSounds,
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
        ),
        setting(
          'share',
          (l) => l.settingsShareApp,
          ListTile(
            leading: const TileIcon(Icons.ios_share_rounded),
            title: Text(l.settingsShareApp),
            subtitle: Text(l.settingsShareAppBody),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => shareDokki(context, ref),
          ),
        ),
      ]),
      _Part(title: l.settingsSecurity, [
        // Locking with the phone is rare on Android (most vaults lock on
        // every switch), so the rule is said where people look for it.
        setting(
          'lock',
          (l) => l.settingsLockRuleTitle,
          ListTile(
            leading: const TileIcon(Icons.phonelink_lock_rounded),
            title: Text(l.settingsLockRuleTitle),
            subtitle: Text(l.settingsLockRuleBody),
          ),
        ),
        if (!isDev)
          setting(
            'keys',
            (l) => l.settingsHardwareKeysTitle,
            ListTile(
              leading: const TileIcon(Icons.verified_user_rounded),
              title: Text(l.settingsHardwareKeysTitle),
              subtitle: Text(l.settingsHardwareKeysBody),
            ),
          ),
        setting(
          'keys',
          (l) => l.settingsRotateKeys,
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
        ),
      ]),
      _Part(title: l.settingsStorage, [
        setting('storage', (l) => l.storageVault, const _StorageCard()),
      ], framed: false),
      _Part(title: l.settingsAbout, [
        setting(
          'other',
          (l) => l.settingsPrivacyNote,
          ListTile(
            leading: const TileIcon(Icons.shield_rounded),
            title: Text(
              l.settingsPrivacyNote,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        setting(
          'other',
          (l) => l.appTitle,
          ListTile(
            leading: const TileIcon(Icons.info_rounded),
            title: Text(l.appTitle),
            subtitle: Text(
              l.settingsDevice(
                ref.watch(appGraphProvider).context.deviceId.substring(0, 8),
              ),
            ),
          ),
        ),
      ]),
    ];
  }
}

/// Who is using dokki, and the way to their own page.
class _ProfileRow extends ConsumerWidget {
  const _ProfileRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final own = ref.watch(ownFolderProvider);
    return InkWell(
      onTap: () => openOwnPage(context, ref),
      child: Padding(
        padding: const EdgeInsets.all(DokkiSpace.lg),
        child: Row(
          children: [
            const ExcludeSemantics(child: OwnFace()),
            const SizedBox(width: DokkiSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    own?.name ?? l.settingsProfileAdd,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (own != null)
                    Text(
                      l.homeMe,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: DokkiSpace.sm),
            Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
          ],
        ),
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
