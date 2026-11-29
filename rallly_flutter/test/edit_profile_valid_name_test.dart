// One widget test only: RallyTheme's async google_fonts fetch error can land on
// a later test in the same file (see dark_text_field_test.dart).
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/l10n/app_localizations_tr.dart';
import 'package:rallly/main.dart' show CourtThemeProvider;
import 'package:rallly/models/models.dart';
import 'package:rallly/screens/edit_profile_screen.dart';
import 'package:rallly/theme/app_theme.dart';
import 'package:rallly/widgets/shared_widgets.dart';

void main() {
  testWidgets('edit profile: valid name opens clean; Save tracks name edits',
      (tester) async {
    const player = Player(
      id: 'me',
      name: 'Leyla Garaylı',
      initials: 'LG',
      ntrpRating: 3.0,
      location: 'Merkez, Adıyaman',
    );
    final l = AppLocalizationsTr();
    await tester.pumpWidget(CourtThemeProvider(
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
        home: const EditProfileScreen(player: player),
      ),
    ));
    await tester.pumpAndSettle();

    bool saveEnabled() => tester
        .widget<RallyButton>(find.widgetWithText(RallyButton, l.save))
        .onPressed != null;
    final name = find.byType(TextField).first;

    expect(find.text(l.signupNameNeedsSurname), findsNothing);
    expect(saveEnabled(), isTrue);

    await tester.enterText(name, 'Leyla Garaylı Öz');
    await tester.pump();
    expect(saveEnabled(), isTrue);

    await tester.enterText(name, 'Leyla');
    await tester.pump();
    expect(find.text(l.signupNameNeedsSurname), findsOneWidget);
    expect(saveEnabled(), isFalse);

    // Whitespace-only: no surname error (nothing typed) but still can't save.
    await tester.enterText(name, '   ');
    await tester.pump();
    expect(find.text(l.signupNameNeedsSurname), findsNothing);
    expect(saveEnabled(), isFalse);

    await tester.enterText(name, '  Leyla   Garaylı ');
    await tester.pump();
    expect(saveEnabled(), isTrue);
  });
}
