/// The app speaks the languages it lists and follows the phone sensibly.
library;

import 'package:dokki/l10n/l10n.dart';
import 'package:dokki/l10n/language_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Locale locale, Widget child) => MaterialApp(
  locale: locale,
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: Scaffold(body: child),
);

/// Shows one app string and one framework string for [locale].
class _Probe extends StatelessWidget {
  const _Probe();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(context.l10n.homeEmptyTitle),
      Text(MaterialLocalizations.of(context).okButtonLabel),
    ],
  );
}

void main() {
  group('the phone’s language', () {
    test('a Hindi phone gets Hindi', () {
      expect(
        resolveDeviceLocale(const [Locale('hi', 'IN')]),
        const Locale('hi'),
      );
    });

    test('the first language the app speaks wins', () {
      expect(
        resolveDeviceLocale(const [Locale('fr', 'FR'), Locale('ta', 'IN')]),
        const Locale('ta'),
      );
    });

    test('anything else is English', () {
      expect(resolveDeviceLocale(const [Locale('fr')]), const Locale('en'));
      expect(resolveDeviceLocale(const []), const Locale('en'));
    });
  });

  group('rendering', () {
    testWidgets('Hindi', (tester) async {
      await tester.pumpWidget(_host(const Locale('hi'), const _Probe()));
      await tester.pumpAndSettle();
      expect(find.text('आपका वॉल्ट खाली है'), findsOneWidget);
    });

    testWidgets('without delegates, screens fall back to English', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: _Probe())),
      );
      await tester.pumpAndSettle();
      expect(find.text('Your vault is empty'), findsOneWidget);
    });

    for (final language in appLanguages) {
      testWidgets('${language.englishName} loads every message', (
        tester,
      ) async {
        final strings = await AppLocalizations.delegate.load(language.locale!);
        // A spot check across the file; tool/check_translations.py checks
        // every key, placeholder and ICU case.
        expect(strings.appTitle, 'dokki');
        expect(strings.unlockTitle, isNotEmpty);
        expect(strings.entryPageCount(3), contains('3'));
        expect(strings.detailDeleteTitle('photo'), isNotEmpty);
      });
    }
  });

  group('the choice', () {
    test('a saved tag maps back to its language', () {
      expect(languageForTag('hi')?.englishName, 'Hindi');
      // Hinglish was dropped: a phone that had it saved follows its own
      // language again.
      expect(languageForTag('hi-Latn'), isNull);
      expect(languageForTag('ta')?.englishName, 'Tamil');
      expect(languageForTag('system'), isNull);
      expect(languageForTag('xx'), isNull, reason: 'dropped from this build');
    });

    test('choosing switches at once; “phone’s language” clears it', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(languageProvider.notifier);
      await controller.choose(languageForTag('bn'));
      expect(container.read(appLocaleProvider), const Locale('bn'));
      await controller.choose(null);
      expect(container.read(languageProvider), isNull);
      expect(container.read(appLocaleProvider), isNull);
    });

    test('an unknown saved tag is ignored, not trusted', () {
      final container = ProviderContainer(
        overrides: [initialLanguageTagProvider.overrideWithValue('xx-Fake')],
      );
      addTearDown(container.dispose);
      expect(container.read(languageProvider), isNull);
    });
  });
}
