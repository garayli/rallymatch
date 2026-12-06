import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/main.dart'
    show CourtThemeProvider, localeNotifier, resolveAppLocale;
import 'package:rallly/theme/app_theme.dart';
import 'package:rallly/widgets/language_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Mirrors RallyApp's locale wiring without the router / Supabase.
Widget _app() => CourtThemeProvider(
      child: ValueListenableBuilder<Locale?>(
        valueListenable: localeNotifier,
        builder: (_, locale, __) => MaterialApp(
          theme: RallyTheme.light,
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          localeListResolutionCallback: resolveAppLocale,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showLanguageSheet(context),
                child: Text(AppLocalizations.of(context).languageTitle),
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  group('resolveAppLocale', () {
    const supported = AppLocalizations.supportedLocales;

    test('exact language match wins', () {
      expect(resolveAppLocale([const Locale('tr', 'TR')], supported),
          const Locale('tr'));
      expect(resolveAppLocale([const Locale('en', 'GB')], supported),
          const Locale('en'));
    });

    test('a later supported device language beats the fallback', () {
      expect(
          resolveAppLocale(
              [const Locale('de', 'DE'), const Locale('tr')], supported),
          const Locale('tr'));
    });

    test('unsupported device language falls back to English', () {
      expect(resolveAppLocale([const Locale('de', 'DE')], supported),
          const Locale('en'));
      expect(resolveAppLocale(null, supported), const Locale('en'));
      expect(resolveAppLocale(const [], supported), const Locale('en'));
    });
  });

  group('LocaleNotifier', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));
    tearDown(() => localeNotifier.value = null);

    test('persists the choice and restores it on load', () async {
      localeNotifier.value = const Locale('en');
      await Future<void>.delayed(Duration.zero);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_locale'), 'en');

      localeNotifier.value = null;
      await Future<void>.delayed(Duration.zero);
      expect(prefs.getString('app_locale'), isNull);

      await prefs.setString('app_locale', 'en');
      await localeNotifier.load();
      expect(localeNotifier.value, const Locale('en'));

      await prefs.setString('app_locale', 'xx');
      await localeNotifier.load();
      expect(localeNotifier.value, isNull);
    });
  });

  testWidgets('choosing English in the sheet switches the UI',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    localeNotifier.value = const Locale('tr');
    addTearDown(() => localeNotifier.value = null);

    await tester.pumpWidget(_app());
    expect(find.text('Dil'), findsOneWidget);

    await tester.tap(find.text('Dil'));
    await tester.pumpAndSettle();
    // System language + every supported locale by its own name.
    expect(find.text('Sistem dili'), findsOneWidget);
    expect(find.text('Türkçe'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(localeNotifier.value, const Locale('en'));
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Dil'), findsNothing);
  });
}
