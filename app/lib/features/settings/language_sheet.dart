/// The language picker, shared by Settings and the welcome screen.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core_ui/motion.dart';
import '../../core_ui/tokens.dart';
import '../../l10n/l10n.dart';
import '../../l10n/language_providers.dart';

/// Opens the picker. The switch is immediate: the whole app redraws in the
/// new language behind the sheet, so the user sees the result before
/// they let go of it.
Future<void> showLanguagePicker(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      sheetAnimationStyle: DokkiMotion.sheet,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _LanguageSheet(),
    );

/// The language the app is speaking right now, by its own name — the
/// label a speaker of it can find in a list.
String currentLanguageName(BuildContext context, WidgetRef ref) {
  final chosen = languageForTag(ref.watch(languageProvider));
  if (chosen != null) {
    return chosen.nativeName;
  }
  final locale = Localizations.localeOf(context);
  final resolved = appLanguages.firstWhere(
    (l) =>
        l.locale!.languageCode == locale.languageCode &&
        l.locale!.scriptCode == locale.scriptCode,
    orElse: () => appLanguages.first,
  );
  return context.l10n.languageFollowPhoneCurrent(resolved.nativeName);
}

/// A compact "हिन्दी ▾" button for screens that come before Settings exist.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = languageForTag(ref.watch(languageProvider));
    final locale = Localizations.localeOf(context);
    final label =
        chosen?.nativeName ??
        appLanguages
            .firstWhere(
              (l) =>
                  l.locale!.languageCode == locale.languageCode &&
                  l.locale!.scriptCode == locale.scriptCode,
              orElse: () => appLanguages.first,
            )
            .nativeName;
    return TextButton.icon(
      onPressed: () => showLanguagePicker(context),
      icon: const Icon(Icons.translate_rounded, size: 18),
      label: Text(label),
    );
  }
}

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final chosen = ref.watch(languageProvider);
    final controller = ref.read(languageProvider.notifier);

    Widget option({
      required AppLanguage? language,
      required String title,
      String? subtitle,
    }) {
      final selected = language?.id == chosen;
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DokkiSpace.gutter,
        ),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle),
        trailing: AnimatedSwitcher(
          duration: DokkiDuration.normal,
          switchInCurve: DokkiCurves.spring,
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: selected
              ? Icon(
                  Icons.check_circle_rounded,
                  key: const ValueKey(true),
                  color: scheme.primary,
                )
              : Icon(
                  Icons.circle_outlined,
                  key: const ValueKey(false),
                  color: scheme.outlineVariant,
                ),
        ),
        selected: selected,
        selectedColor: scheme.onSurface,
        onTap: () async {
          await controller.choose(language);
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        },
      );
    }

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        builder: (context, scroll) => ListView(
          controller: scroll,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DokkiSpace.gutter,
                0,
                DokkiSpace.gutter,
                DokkiSpace.md,
              ),
              child: Text(l10n.languageTitle, style: text.headlineSmall),
            ),
            option(language: null, title: l10n.languageFollowPhone),
            const Divider(
              indent: DokkiSpace.gutter,
              endIndent: DokkiSpace.gutter,
            ),
            for (final language in appLanguages)
              option(
                language: language,
                title: language.nativeName,
                // The English name too, unless it would say the same thing.
                subtitle: language.nativeName == language.englishName
                    ? null
                    : language.englishName,
              ),
            Padding(
              padding: const EdgeInsets.all(DokkiSpace.gutter),
              child: Text(
                l10n.languageMachineTranslated,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
