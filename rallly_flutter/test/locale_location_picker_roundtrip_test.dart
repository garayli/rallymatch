import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/data/locations.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/main.dart' show CourtThemeProvider;
import 'package:rallly/theme/app_theme.dart';
import 'package:rallly/widgets/location_picker.dart';

import 'location_picker_helpers.dart';

Widget _app(Widget child) => CourtThemeProvider(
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
        home: Scaffold(body: child),
      ),
    );

// Separate file from locale_location_edge_cases_test.dart on purpose: the city
// asset must be first loaded inside the widget test's fake-async zone, and a
// list cached there never completes for later plain tests (and vice versa).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('picker round trip: Germany -> Berlin parses and has a centre',
      (tester) async {
    String? value;
    await tester.pumpWidget(_app(LocationPicker(
        initialValue: 'Pendik, İstanbul', onChanged: (v) => value = v)));
    await tester.tap(openField('Ülke'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'almanya');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Almanya'));
    await tester.pumpAndSettle();
    await tester.tap(openField('Şehir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Berlin');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Berlin').first);
    await tester.pumpAndSettle();

    expect(value, isNotNull);
    final loc = parseLocation(value);
    expect(loc, isA<AbroadLocation>());
    expect((loc as AbroadLocation).country, 'DE');
    expect(loc.city, 'Berlin');
    final c = await locationCenter(value);
    expect(c, isNotNull);
    expect(c!.$1, closeTo(52.5, 0.5));
    expect(c.$2, closeTo(13.4, 0.5));
  });
}
