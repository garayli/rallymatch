import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/config/app_links.dart';
import 'package:rallly/main.dart' show CourtThemeProvider;
import 'package:rallly/screens/landing_screen.dart';
import 'package:rallly/theme/app_theme.dart';

/// The default test font (Ahem) is a full em wide per character, which makes
/// every string far wider than in a browser. Roboto from the Flutter SDK is a
/// realistic stand-in, so overflow results here track what users see.
Future<void> _loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/development/flutter';
  final dir = '$root/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final f in ['Regular', 'Medium', 'Bold']) {
    final bytes = File('$dir/Roboto-$f.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();

  // The wordmark's display face; flutter test does not load it by itself.
  final serif = FontLoader('InstrumentSerif');
  for (final f in ['Regular', 'Italic']) {
    final bytes = File('assets/fonts/InstrumentSerif-$f.ttf').readAsBytesSync();
    serif.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await serif.load();
}

ButtonStyle? _roboto(ButtonStyle? style) {
  final base = style?.textStyle?.resolve({}) ?? const TextStyle();
  return style?.copyWith(
    textStyle: WidgetStatePropertyAll(base.copyWith(fontFamily: 'Roboto')),
  );
}

// The theme's GoogleFonts styles fall back to Ahem offline, so point the body
// text and the button labels at Roboto.
ThemeData _theme() {
  final t = RallyTheme.light;
  return t.copyWith(
    textTheme: t.textTheme.apply(fontFamily: 'Roboto'),
    filledButtonTheme:
        FilledButtonThemeData(style: _roboto(t.filledButtonTheme.style)),
    outlinedButtonTheme:
        OutlinedButtonThemeData(style: _roboto(t.outlinedButtonTheme.style)),
    textButtonTheme:
        TextButtonThemeData(style: _roboto(t.textButtonTheme.style)),
  );
}

Widget _app(Locale locale,
        {double scale = 1.0, UrlLauncher? launcher}) => CourtThemeProvider(
      child: MaterialApp(
        theme: _theme(),
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: LandingScreen(
          onGetStarted: () {},
          onSignIn: () {},
          launcher: launcher ?? (_) async => true,
        ),
      ),
    );

void main() {
  setUpAll(_loadRoboto);

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('LandingScreen has no overflow at 360x740, 1.3x text, $locale',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_app(locale, scale: 1.3));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 100));

      // The CTA can sit below the fold (it is only painted, and so only
      // reports overflow, once on screen), so scroll it into view first.
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.pump(const Duration(milliseconds: 100));

      // Overflow is only reported when the clipped child is painted, so also
      // assert the label geometry: it must sit inside its button.
      final cta = find.byType(FilledButton);
      final button = tester.getRect(cta);
      final label =
          tester.getRect(find.descendant(of: cta, matching: find.byType(Text)));
      expect(label.left, greaterThanOrEqualTo(button.left));
      expect(label.right, lessThanOrEqualTo(button.right));
      expect(tester.takeException(), isNull);
    });
  }

  for (final lang in ['tr', 'en', 'de', 'ar', 'ru', 'fr']) {
    for (final scale in [1.0, 1.3, 1.5]) {
      testWidgets('consent line links to the privacy policy, no top-bar '
          'sign-in, $lang at ${scale}x', (tester) async {
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_app(Locale(lang), scale: scale));
        await tester.pump(const Duration(seconds: 2));
        await tester.ensureVisible(find.byType(FilledButton));
        await tester.pump(const Duration(milliseconds: 100));

        final l = await AppLocalizations.delegate.load(Locale(lang));
        final consent =
            find.textContaining(l.landingPrivacyPolicyLink, findRichText: true);
        expect(consent, findsOneWidget);

        // The old top-bar sign-in is gone: only the card's outlined button
        // remains next to the language button.
        expect(find.byWidgetPredicate((w) => w is TextButton), findsOneWidget);
        expect(find.byType(OutlinedButton), findsOneWidget);
        expect(find.text(l.landingHaveAccount), findsOneWidget);

        // Inside the card (20dp margin + 24dp padding on a 360dp screen).
        final rect = tester.getRect(consent);
        expect(rect.left, greaterThanOrEqualTo(44 - 0.5));
        expect(rect.right, lessThanOrEqualTo(316 + 0.5));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('tapping the privacy link opens privacyUrl',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final opened = <Uri>[];
    await tester.pumpWidget(_app(const Locale('en'), launcher: (u) async {
      opened.add(u);
      return true;
    }));
    await tester.pump(const Duration(seconds: 2));
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tapOnText(find.textRange.ofSubstring('Privacy Policy'));
    await tester.pump();
    expect(opened, [Uri.parse(privacyUrl)]);
  });

  testWidgets('tapping the terms link opens termsUrl', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final opened = <Uri>[];
    await tester.pumpWidget(_app(const Locale('en'), launcher: (u) async {
      opened.add(u);
      return true;
    }));
    await tester.pump(const Duration(seconds: 2));
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tapOnText(find.textRange.ofSubstring('Terms of Use'));
    await tester.pump();
    expect(opened, [Uri.parse(termsUrl)]);
  });

  testWidgets('a failed launch shows a floating snackbar', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
        _app(const Locale('en'), launcher: (_) async => false));
    await tester.pump(const Duration(seconds: 2));
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tapOnText(find.textRange.ofSubstring('Privacy Policy'));
    await tester.pump();
    final bar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(bar.behavior, SnackBarBehavior.floating);
  });
}
