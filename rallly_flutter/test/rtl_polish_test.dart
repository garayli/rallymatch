import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rallly/config/profile_options.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/l10n/option_labels.dart';
import 'package:rallly/main.dart' show CourtThemeProvider;
import 'package:rallly/screens/landing_screen.dart';
import 'package:rallly/screens/match_screen.dart';
import 'package:rallly/theme/app_theme.dart';
import 'package:rallly/utils/initials.dart';
import 'package:rallly/utils/text_direction.dart';
import 'package:rallly/widgets/rally_primitives.dart';

Widget _app(String lang, Widget child) => CourtThemeProvider(
      child: MaterialApp(
        theme: RallyTheme.light,
        locale: Locale(lang),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );

void main() {
  setUpAll(() async => initializeDateFormatting());

  test('textDirectionOf follows content', () {
    expect(textDirectionOf('Ahmet GÖ'), TextDirection.ltr);
    expect(textDirectionOf('أحمد'), TextDirection.rtl);
    expect(textDirectionOf(''), TextDirection.ltr);
  });

  test('initialsOf handles Arabic/Chinese/emoji names', () {
    expect(initialsOf('أحمد علي'), isNotEmpty);
    expect(initialsOf('王 小明'), '王小');
    expect(initialsOf('😀 Bob').length, greaterThan(0));
  });

  test('narrow day strip has 7 distinct labels in non-Latin locales', () {
    for (final l in ['ar', 'zh', 'hi', 'ja']) {
      final labels = dayOptions.map((d) => dayNarrowLabel(l, d)).toSet();
      expect(labels.length, 7, reason: l);
    }
  });

  for (final lang in ['es', 'fr']) {
    testWidgets('landing top bar fits at 320dp in $lang', (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(
          lang, LandingScreen(onGetStarted: () {}, onSignIn: () {})));
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  }

  for (final lang in ['en', 'ar']) {
    testWidgets('wordmark is LTR under $lang', (tester) async {
      await tester.pumpWidget(_app(lang, const Scaffold(body: RallyWordmark())));
      final rt = tester.widget<RichText>(find.descendant(
          of: find.byType(RallyWordmark), matching: find.byType(RichText)));
      expect(rt.textDirection, TextDirection.ltr);
    });
  }

  for (final lang in ['en', 'ar']) {
    testWidgets('match section action sits at the row end in $lang',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(lang, const MatchScreen()));
      await tester.pump(const Duration(seconds: 1));
      final l = await AppLocalizations.delegate.load(Locale(lang));
      final f = find.text(l.map);
      expect(f, findsWidgets);
      final r = tester.getRect(f.first);
      const gutter = 20.0; // Spacing.gutter
      if (lang == 'ar') {
        expect(r.left, closeTo(gutter, 2));
      } else {
        expect(r.right, closeTo(360 - gutter, 2));
      }
    });
  }

  // The test font (Ahem) is much wider than the real one, so these use
  // relative checks: a label or title must get all the free space in its
  // row, not just half of it.
  for (final lang in ['tr', 'en']) {
    testWidgets('landing language label is not ellipsized in $lang',
        (tester) async {
      tester.view.physicalSize = const Size(640, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(
          lang, LandingScreen(onGetStarted: () {}, onSignIn: () {})));
      await tester.pump(const Duration(seconds: 2));
      final l = await AppLocalizations.delegate.load(Locale(lang));
      final f = find.text(l.languageName);
      expect(f, findsOneWidget);
      expect(tester.renderObject<RenderParagraph>(f).didExceedMaxLines,
          isFalse);
      // Sits at the end of the free space, next to the sign-in button.
      expect(tester.getRect(f).right,
          lessThanOrEqualTo(tester.getRect(find.text(l.landingSignInButton)).left));
      expect(tester.takeException(), isNull);
    });
  }

  for (final lang in ['de', 'fr']) {
    testWidgets('match section title gets the free space at 360dp in $lang',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(lang, const MatchScreen()));
      await tester.pump(const Duration(seconds: 1));
      final l = await AppLocalizations.delegate.load(Locale(lang));
      final title = find.byWidgetPredicate((w) =>
          w is Text &&
          (w.data ?? '').endsWith(l.nearbyPlayersHeader(0).substring(1)));
      expect(title, findsWidgets);
      final action = tester.getRect(find.text(l.map).first);
      // Title fills everything left of the action (gutter 20, gap 8).
      expect(tester.getRect(title.first).right, closeTo(action.left - 8, 1));
      expect(tester.takeException(), isNull);
    });
  }
}
