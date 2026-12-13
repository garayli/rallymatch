import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rallly/config/app_links.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/main.dart' show CourtThemeProvider;
import 'package:rallly/router/app_router.dart';
import 'package:rallly/screens/signup_screen.dart';
import 'package:rallly/services/data_service.dart';
import 'package:rallly/theme/app_theme.dart';
import 'package:rallly/widgets/shared_widgets.dart';
import 'package:rallly/widgets/terms_consent.dart';

import 'location_picker_helpers.dart';

/// Roboto from the Flutter SDK instead of the Ahem test font, so the 360dp
/// checks below track real text widths (see landing_overflow_test.dart).
Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/development/flutter';
  final dir = '$root/bin/cache/artifacts/material_fonts';
  final roboto = FontLoader('Roboto');
  for (final f in ['Regular', 'Medium', 'Bold']) {
    final bytes = File('$dir/Roboto-$f.ttf').readAsBytesSync();
    roboto.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await roboto.load();
  final serif = FontLoader('InstrumentSerif');
  for (final f in ['Regular', 'Italic']) {
    final bytes = File('assets/fonts/InstrumentSerif-$f.ttf').readAsBytesSync();
    serif.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await serif.load();
}

ThemeData _theme() {
  final t = RallyTheme.light;
  ButtonStyle? roboto(ButtonStyle? style) {
    final base = style?.textStyle?.resolve({}) ?? const TextStyle();
    return style?.copyWith(
      textStyle: WidgetStatePropertyAll(base.copyWith(fontFamily: 'Roboto')),
    );
  }

  return t.copyWith(
    textTheme: t.textTheme.apply(fontFamily: 'Roboto'),
    filledButtonTheme:
        FilledButtonThemeData(style: roboto(t.filledButtonTheme.style)),
    outlinedButtonTheme:
        OutlinedButtonThemeData(style: roboto(t.outlinedButtonTheme.style)),
    textButtonTheme:
        TextButtonThemeData(style: roboto(t.textButtonTheme.style)),
  );
}

Widget _app(Widget home, {ValueNotifier<Locale>? locale}) {
  final notifier = locale ?? ValueNotifier(const Locale('tr'));
  return CourtThemeProvider(
    child: ValueListenableBuilder<Locale>(
      valueListenable: notifier,
      builder: (context, l, _) => MaterialApp(
        theme: _theme(),
        locale: l,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

VoidCallback? _ctaOnPressed(WidgetTester tester) =>
    tester.widget<RallyButton>(find.byType(RallyButton)).onPressed;

/// Drives the (Turkish) signup wizard to its last step with a day picked.
Future<void> _toLastStep(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'Leyla Garayli');
  await tester.pump();
  await pickLocation(tester, ilce: 'Kadıköy');
  await tester.tap(find.byType(RallyButton));
  await tester.pumpAndSettle();
  await tester.tap(find.text('🎾'));
  await tester.pump();
  await tester.tap(find.byType(RallyButton));
  await tester.pumpAndSettle();
  await tester.tap(find.text('🟢'));
  await tester.pump();
  await tester.tap(find.byType(RallyButton));
  await tester.pumpAndSettle();
  expect(find.text('4/4'), findsOneWidget);
  await tester.tap(find.text('Pzt'));
  await tester.pump();
}

/// A gate wired to fakes; [log] records accept/sign-out calls.
ProfileGate _gate({
  required Future<bool> Function() accepted,
  List<String>? log,
  Future<bool> Function()? complete,
  UrlLauncher? launcher,
}) =>
    ProfileGate(
      hasCompletedProfile: complete ?? () async => true,
      hasAcceptedTerms: accepted,
      acceptTerms: () async => log?.add('accept'),
      signOut: () async => log?.add('signOut'),
      launcher: launcher ?? (_) async => true,
      child: const Text('HOME'),
    );

void main() {
  setUpAll(_loadFonts);

  test('the terms column stays off until the migration has run', () {
    // Flip together with docs/migrations/2026-12-13_terms_accepted_at.sql.
    expect(kTermsAcceptedColumn, isFalse);
  });

  test('with the flag off, DataService skips the terms column entirely',
      () async {
    // Supabase isn't initialized in tests, so any query would throw.
    expect(await dataService.hasAcceptedTerms(), isTrue);
    await dataService.acceptTerms();
  });

  testWidgets('gate sends an unfinished profile to /signup, no terms check',
      (tester) async {
    var termsChecked = false;
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => ProfileGate(
          hasCompletedProfile: () async => false,
          hasAcceptedTerms: () async {
            termsChecked = true;
            return false;
          },
          child: const Text('HOME'),
        ),
      ),
      GoRoute(path: '/signup', builder: (_, __) => const Text('SIGNUP')),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(CourtThemeProvider(
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('SIGNUP'), findsOneWidget);
    expect(find.text('HOME'), findsNothing);
    expect(termsChecked, isFalse);
  });

  testWidgets('signup cannot finish until the Terms box is ticked',
      (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(SignupScreen(onComplete: () {})));
    await tester.pumpAndSettle();

    // Earlier steps don't show the checkbox.
    expect(find.byType(TermsConsent), findsNothing);
    await _toLastStep(tester);

    expect(find.byType(TermsConsent), findsOneWidget);
    expect(_ctaOnPressed(tester), isNull);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(_ctaOnPressed(tester), isNotNull);

    // Unticking blocks it again.
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(_ctaOnPressed(tester), isNull);
  });

  for (final lang in ['tr', 'de', 'ar']) {
    testWidgets('signup last step fits 360x740 in $lang', (tester) async {
      _phone(tester);
      final locale = ValueNotifier(const Locale('tr'));
      await tester
          .pumpWidget(_app(SignupScreen(onComplete: () {}), locale: locale));
      await tester.pumpAndSettle();
      await _toLastStep(tester);

      locale.value = Locale(lang);
      await tester.pumpAndSettle();
      expect(find.byType(TermsConsent), findsOneWidget);
      final consent = tester.getRect(find.byType(TermsConsent));
      expect(consent.left, greaterThanOrEqualTo(0));
      expect(consent.right, lessThanOrEqualTo(360));
      expect(consent.bottom,
          lessThanOrEqualTo(tester.getRect(find.byType(RallyButton)).top));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('gate shows the Terms step and goes home after Continue',
      (tester) async {
    _phone(tester);
    final log = <String>[];
    await tester.pumpWidget(_app(_gate(accepted: () async => false, log: log)));
    await tester.pumpAndSettle();

    final l = await AppLocalizations.delegate.load(const Locale('tr'));
    expect(find.text('HOME'), findsNothing);
    expect(find.text(l.termsGateTitle), findsOneWidget);
    expect(_ctaOnPressed(tester), isNull);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.byType(RallyButton));
    await tester.pumpAndSettle();

    expect(log, ['accept']);
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('gate Sign out button signs out', (tester) async {
    _phone(tester);
    final log = <String>[];
    await tester.pumpWidget(_app(_gate(accepted: () async => false, log: log)));
    await tester.pumpAndSettle();

    final l = await AppLocalizations.delegate.load(const Locale('tr'));
    await tester.tap(find.text(l.signOut));
    await tester.pump();
    expect(log, ['signOut']);
  });

  testWidgets('gate goes straight home when the Terms were accepted',
      (tester) async {
    await tester.pumpWidget(_app(_gate(accepted: () async => true)));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
    expect(find.byType(TermsConsent), findsNothing);
  });

  testWidgets('gate fails open when the terms check throws', (tester) async {
    await tester.pumpWidget(
        _app(_gate(accepted: () async => throw Exception('offline'))));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('gate fails open when the profile check throws',
      (tester) async {
    await tester.pumpWidget(_app(_gate(
      accepted: () async => false,
      complete: () async => throw Exception('offline'),
    )));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('gate lets the user in when saving the acceptance fails',
      (tester) async {
    await tester.pumpWidget(_app(ProfileGate(
      hasCompletedProfile: () async => true,
      hasAcceptedTerms: () async => false,
      acceptTerms: () async => throw Exception('offline'),
      child: const Text('HOME'),
    )));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.byType(RallyButton));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
  });

  for (final lang in ['tr', 'de', 'ar']) {
    testWidgets('gate Terms card fits 360x740 in $lang', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(_gate(accepted: () async => false),
          locale: ValueNotifier(Locale(lang))));
      await tester.pumpAndSettle();
      expect(find.byType(TermsConsent), findsOneWidget);
      final consent = tester.getRect(find.byType(TermsConsent));
      expect(consent.left, greaterThanOrEqualTo(0));
      expect(consent.right, lessThanOrEqualTo(360));
      expect(tester.takeException(), isNull);
    });
  }

  for (final lang in ['en', 'tr', 'ar']) {
    testWidgets('consent links open the Terms and Privacy pages ($lang)',
        (tester) async {
      _phone(tester);
      final opened = <Uri>[];
      final l = await AppLocalizations.delegate.load(Locale(lang));
      var ticked = false;
      await tester.pumpWidget(_app(
        Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => TermsConsent(
              value: ticked,
              onChanged: (v) => setState(() => ticked = v),
              launcher: (u) async {
                opened.add(u);
                return true;
              },
            ),
          ),
        ),
        locale: ValueNotifier(Locale(lang)),
      ));
      await tester.pumpAndSettle();

      await tester
          .tapOnText(find.textRange.ofSubstring(l.termsConsentTermsLink));
      await tester.pump();
      await tester
          .tapOnText(find.textRange.ofSubstring(l.termsConsentPrivacyLink));
      await tester.pump();
      expect(opened, [Uri.parse(termsUrl), Uri.parse(privacyUrl)]);
      // Tapping a link doesn't tick the box.
      expect(ticked, isFalse);
    });
  }

  testWidgets('a failed link launch shows a floating snackbar',
      (tester) async {
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.pumpWidget(_app(
      Scaffold(
        body: TermsConsent(
          value: false,
          onChanged: (_) {},
          launcher: (_) async => false,
        ),
      ),
      locale: ValueNotifier(const Locale('en')),
    ));
    await tester.pumpAndSettle();
    await tester.tapOnText(find.textRange.ofSubstring(l.termsConsentTermsLink));
    await tester.pump();
    final bar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(bar.behavior, SnackBarBehavior.floating);
  });

  test('every language places both links in the consent sentences',
      () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = await AppLocalizations.delegate.load(locale);
      for (final text in [
        l.landingConsent('\u0001', '\u0002'),
        l.termsConsentLabel('\u0001', '\u0002'),
      ]) {
        expect('\u0001'.allMatches(text).length, 1, reason: '$locale: $text');
        expect('\u0002'.allMatches(text).length, 1, reason: '$locale: $text');
      }
    }
  });
}
