/// Localization entry points for the app layer.
///
/// Strings live in `lib/l10n/app_*.arb`; `flutter gen-l10n` (run by
/// `flutter pub get` / any build, because `generate: true`) turns them into
/// [AppLocalizations]. Screens read them through `context.l10n`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

/// One choice in the language picker. [locale] null means "follow the phone".
final class AppLanguage {
  const AppLanguage(this.locale, this.nativeName, this.englishName);

  final Locale? locale;

  /// The name in its own script — what a speaker looks for in a list.
  final String nativeName;
  final String englishName;

  /// The stable id written to the preference file.
  String get id => locale?.toLanguageTag() ?? 'system';
}

/// Every language the app ships, in picker order: English first, then
/// the most-spoken languages of India. The order of
/// [AppLocalizations.supportedLocales] is irrelevant to this list.
const appLanguages = <AppLanguage>[
  AppLanguage(Locale('en'), 'English', 'English'),
  AppLanguage(Locale('hi'), 'हिन्दी', 'Hindi'),
  AppLanguage(Locale('bn'), 'বাংলা', 'Bengali'),
  AppLanguage(Locale('mr'), 'मराठी', 'Marathi'),
  AppLanguage(Locale('te'), 'తెలుగు', 'Telugu'),
  AppLanguage(Locale('ta'), 'தமிழ்', 'Tamil'),
  AppLanguage(Locale('gu'), 'ગુજરાતી', 'Gujarati'),
  AppLanguage(Locale('kn'), 'ಕನ್ನಡ', 'Kannada'),
  AppLanguage(Locale('ml'), 'മലയാളം', 'Malayalam'),
  AppLanguage(Locale('pa'), 'ਪੰਜਾਬੀ', 'Punjabi'),
];

/// Picks the app locale for a phone's preferred [device] locales when the
/// user has not chosen one: the first device language the app speaks, by
/// language code alone. English otherwise.
Locale resolveDeviceLocale(Iterable<Locale> device) {
  for (final wanted in device) {
    for (final language in appLanguages) {
      final locale = language.locale!;
      if (locale.languageCode == wanted.languageCode) {
        return locale;
      }
    }
  }
  return const Locale('en');
}

extension L10nContext on BuildContext {
  /// The strings for the current locale. Falls back to English when no
  /// delegate is installed — a test that pumps a bare MaterialApp, say.
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      lookupAppLocalizations(const Locale('en'));
}

/// The delegates every MaterialApp in the app installs, in order.
const appLocalizationsDelegates = <LocalizationsDelegate<Object?>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

/// Every locale the app can render.
List<Locale> get appSupportedLocales => [
  for (final language in appLanguages) language.locale!,
];
