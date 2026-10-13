/// The language the app speaks, as Riverpod state.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../bootstrap/language_preference.dart';
import 'l10n.dart';

/// Overridden in `main()` with the opened preference file. Null in tests
/// and when the file could not be opened: choices then last for the run.
final languagePreferenceProvider = Provider<LanguagePreference?>((_) => null);

/// The tag read from disk before `runApp`, so the first frame is already
/// in the right language. Overridden in `main()`.
final initialLanguageTagProvider = Provider<String?>((_) => null);

/// The user's choice: a language tag, or null to follow the phone.
final languageProvider = StateNotifierProvider<LanguageController, String?>(
  (ref) => LanguageController(
    ref.watch(languagePreferenceProvider),
    ref.watch(initialLanguageTagProvider),
  ),
);

/// What `MaterialApp.locale` gets: the chosen language, or null so that
/// [resolveDeviceLocale] picks from the phone's own list.
final appLocaleProvider = Provider<Locale?>((ref) {
  final tag = ref.watch(languageProvider);
  return tag == null ? null : languageForTag(tag)?.locale;
});

final class LanguageController extends StateNotifier<String?> {
  LanguageController(this._store, String? initial)
    : super(languageForTag(initial) == null ? null : initial);

  final LanguagePreference? _store;

  /// Switches the app to [language] at once and remembers it. A failed
  /// write is not worth interrupting anyone over: the switch still holds
  /// until the app is closed.
  Future<void> choose(AppLanguage? language) async {
    state = language?.id == 'system' ? null : language?.id;
    await _store?.write(state);
  }
}

/// The shipped language for a saved [tag], or null for "system" or for a
/// tag this build no longer ships.
AppLanguage? languageForTag(String? tag) {
  if (tag == null) {
    return null;
  }
  for (final language in appLanguages) {
    if (language.id == tag) {
      return language;
    }
  }
  return null;
}
