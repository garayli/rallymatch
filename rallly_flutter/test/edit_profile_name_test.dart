import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/l10n/app_localizations_tr.dart';
import 'package:rallly/main.dart' show CourtThemeProvider;
import 'package:rallly/models/models.dart';
import 'package:rallly/screens/edit_profile_screen.dart';
import 'package:rallly/theme/app_theme.dart';
import 'package:rallly/utils/name_input.dart';
import 'package:rallly/widgets/shared_widgets.dart';

Widget _app(Player player) => CourtThemeProvider(
      child: MaterialApp(
        theme: RallyTheme.light,
        locale: const Locale('tr'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: EditProfileScreen(player: player),
      ),
    );

void main() {
  group('hasFullName', () {
    const cases = <String, bool>{
      '': false,
      '   ': false,
      'Leyla': false,
      'Leyla ': false,
      '- -': false,
      "' '": false,
      'Leyla -': false,
      'Leyla Garaylı': true,
      '  Leyla   Garaylı  ': true,
      "Ağaoğlu Şükrü İlkay-Öz": true,
      "Ali O'Neil": true,
    };
    cases.forEach((input, expected) {
      test('"$input" -> $expected', () => expect(hasFullName(input), expected));
    });
  });

  group('edit profile name', () {
    const player = Player(
      id: 'me',
      name: 'Leyla',
      initials: 'L',
      ntrpRating: 3.0,
      location: 'Kadıköy, İstanbul',
    );
    final l = AppLocalizationsTr();

    bool saveEnabled(WidgetTester tester) => tester
        .widget<RallyButton>(find.widgetWithText(RallyButton, l.save))
        .onPressed != null;

    testWidgets('Save is disabled with a one-word name and explains why',
        (tester) async {
      await tester.pumpWidget(_app(player));
      await tester.pumpAndSettle();

      expect(find.text(l.signupNameNeedsSurname), findsOneWidget);
      expect(saveEnabled(tester), isFalse);
    });

    testWidgets('Save enables once a surname is added', (tester) async {
      await tester.pumpWidget(_app(player));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Leyla Garaylı');
      await tester.pump();

      expect(find.text(l.signupNameNeedsSurname), findsNothing);
      expect(saveEnabled(tester), isTrue);
    });
  });
}
