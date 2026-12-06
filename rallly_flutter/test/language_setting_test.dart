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
      expect(resolveAppLocale([const Locale('de', 'DE')], supported),
          const Locale('de'));
      expect(
          resolveAppLocale([
            const Locale.fromSubtags(
                languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN')
          ], supported),
          const Locale('zh'));
      expect(resolveAppLocale([const Locale('tr', 'TR')], supported),
          const Locale('tr'));
      expect(resolveAppLocale([const Locale('en', 'GB')], supported),
          const Locale('en'));
    });

    test('a later supported device language beats the fallback', () {
      expect(
          resolveAppLocale(
              [const Locale('ko', 'KR'), const Locale('tr')], supported),
          const Locale('tr'));
    });

    test('unsupported device language falls back to English', () {
      expect(resolveAppLocale([const Locale('ko', 'KR')], supported),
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

  testWidgets('the sheet lists every language by its own name, no System entry',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    localeNotifier.value = const Locale('tr');
    addTearDown(() => localeNotifier.value = null);

    await tester.pumpWidget(_app());
    expect(find.text('Dil'), findsOneWidget);

    await tester.tap(find.text('Dil'));
    await tester.pumpAndSettle();
    expect(find.text('Sistem dili'), findsNothing);
    for (final name in [
      'Türkçe',
      'English',
      'Deutsch',
      'Русский',
      'العربية',
      'Español',
      'Français',
      'Português',
      'Italiano',
      '中文',
      '日本語',
      'हिन्दी'
    ]) {
      expect(find.text(name), findsOneWidget, reason: name);
    }

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(localeNotifier.value, const Locale('en'));
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Dil'), findsNothing);
  });

  testWidgets('with nothing saved the device language is the checked one',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(_app());
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();

    final englishRow =
        find.ancestor(of: find.text('English'), matching: find.byType(Row));
    expect(
        find.descendant(
            of: englishRow, matching: find.byIcon(Icons.check_circle)),
        findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(localeNotifier.value, isNull);
  });
}
