import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/main.dart' show CourtThemeProvider;
import 'package:rallly/models/models.dart';
import 'package:rallly/screens/create_game_screen.dart';
import 'package:rallly/screens/games_screen.dart';
import 'package:rallly/screens/landing_screen.dart';
import 'package:rallly/screens/match_screen.dart';
import 'package:rallly/theme/app_theme.dart';
import 'package:rallly/widgets/language_sheet.dart';
import 'package:rallly/widgets/location_picker.dart';
import 'package:rallly/widgets/shared_widgets.dart';

Widget _rtlApp(Widget child) => CourtThemeProvider(
      child: MaterialApp(
        theme: RallyTheme.light,
        locale: const Locale('ar'),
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

void _phone(WidgetTester tester, {Size size = const Size(360, 740)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}


void main() {
  const player = Player(
    id: 'p1',
    name: 'Test Player',
    initials: 'TP',
    ntrpRating: 3.5,
    location: 'London',
  );

  final screens = <String, Widget Function()>{
    'LandingScreen': () => LandingScreen(onGetStarted: () {}, onSignIn: () {}),
    'MatchScreen': () => const MatchScreen(),
    'GamesScreen': () => const GamesScreen(),
    'CreateGameScreen': () => const CreateGameScreen(),
    'PlayerCard': () => const Scaffold(body: PlayerCard(player: player)),
    'LocationPicker': () =>
        Scaffold(body: LocationPicker(onChanged: (_) {})),
  };

  for (final entry in screens.entries) {
    testWidgets('${entry.key} renders RTL under ar', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_rtlApp(entry.value()));
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull);
      expect(Directionality.of(tester.element(find.byType(Scaffold).first)),
          TextDirection.rtl);
    });
  }

  testWidgets('language sheet opens RTL under ar', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_rtlApp(Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => showLanguageSheet(context),
          child: const Text('open'),
        ),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(BottomSheet))),
        TextDirection.rtl);
  });

  testWidgets('leading edge is on the right in RTL', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_rtlApp(Scaffold(
      body: Padding(
        padding: const EdgeInsetsDirectional.only(start: 40),
        child: Container(key: const Key('box'), height: 10),
      ),
    )));
    final box = tester.getRect(find.byKey(const Key('box')));
    expect(box.left, 0);
    expect(box.right, 320);
    expect(Directionality.of(tester.element(find.byType(Scaffold).first)),
        TextDirection.rtl);
  });
}
