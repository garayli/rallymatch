import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/main.dart' show CourtThemeProvider;
import 'package:rallly/screens/auth_screen.dart';
import 'package:rallly/theme/app_theme.dart';

/// Real-width fonts (Roboto from the Flutter SDK, the bundled InstrumentSerif)
/// so overflow here matches a 360dp phone, not the Ahem test font.
Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/development/flutter';
  final roboto = FontLoader('Roboto');
  for (final f in ['Regular', 'Medium', 'Bold']) {
    final bytes = File('$root/bin/cache/artifacts/material_fonts/Roboto-$f.ttf')
        .readAsBytesSync();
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

Widget _app(Locale locale) => CourtThemeProvider(
      child: MaterialApp(
        theme: RallyTheme.light.copyWith(
          textTheme: RallyTheme.light.textTheme.apply(fontFamily: 'Roboto'),
        ),
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: AuthOtpScreen(
          email: 'someone.with.a.long.address@example.com',
          isSignUp: true,
          onVerified: () {},
          onBack: () {},
        ),
      ),
    );

void main() {
  setUpAll(_loadFonts);

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('[$locale] OTP screen shows 6 code boxes in one row at 360dp',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_app(locale));
      await tester.pump();

      // Must match Supabase → Auth → Email → "Email OTP length".
      final boxes = find.byType(TextFormField);
      expect(boxes, findsNWidgets(6));

      final first = tester.getRect(boxes.first);
      final last = tester.getRect(boxes.last);
      expect(first.top, last.top, reason: 'boxes wrap onto a second row');
      expect(first.left, lessThan(last.left),
          reason: 'code boxes must stay left-to-right, even in Arabic');
      expect(last.right, lessThanOrEqualTo(360));
      expect(tester.takeException(), isNull);

      // The copy must not promise a different code length.
      final l = await AppLocalizations.delegate.load(locale);
      expect(l.authCodeSentTo, contains('6'));
      expect(l.authCodeSentTo, isNot(contains('8')));

      // Unmount so the 1s resend-countdown loop sees !mounted and stops.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });
  }
}
