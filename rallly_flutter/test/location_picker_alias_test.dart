import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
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

// Own file: the city list is loaded (and cached) once per test isolate, and a
// Future cached in another testWidgets' fake-async zone never completes here.
void main() {
  testWidgets('city search finds local and Turkish spellings (aliases)',
      (tester) async {
    String? value;
    await tester.pumpWidget(_app(LocationPicker(onChanged: (v) => value = v)));

    Future<void> pickCountry(String name) async {
      await tester.tap(openField('Ülke'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), name);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, name));
      await tester.pumpAndSettle();
    }

    // Searches in the City sheet; expects [city] listed with [alias] as
    // its subtitle, then closes the sheet (or picks the city).
    Future<void> search(String query, String city, String alias,
        {bool pick = false}) async {
      await tester.tap(openField('Şehir'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), query);
      await tester.pumpAndSettle();
      final tile = find.widgetWithText(ListTile, city);
      expect(tile, findsOneWidget, reason: query);
      expect(find.descendant(of: tile, matching: find.text(alias)),
          findsOneWidget, reason: query);
      if (pick) {
        await tester.tap(tile);
      } else {
        Navigator.pop(tester.element(find.byType(TextField)));
      }
      await tester.pumpAndSettle();
    }

    await pickCountry('Almanya');
    await search('münchen', 'Munich', 'München');
    await search('MÜNİH', 'Munich', 'Münih', pick: true);
    // The stored value and the label stay the GeoNames name.
    expect(value, 'Munich, DE');
    expect(find.text('Munich'), findsOneWidget);

    await pickCountry('Avusturya');
    await search('wien', 'Vienna', 'Wien');
    await search('viyana', 'Vienna', 'Viyana');

    await pickCountry('İtalya');
    await search('roma', 'Rome', 'Roma', pick: true);
    expect(value, 'Rome, IT');
  });
}
