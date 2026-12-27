import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/main.dart' show CourtThemeProvider;
import 'package:rallly/models/models.dart';
import 'package:rallly/screens/doubles_organise_screen.dart';
import 'package:rallly/services/data_service.dart' show PlayerPage;
import 'package:rallly/theme/app_theme.dart';
import 'package:rallly/widgets/court_field.dart';

Player _p(String id, String name) => Player(
      id: id,
      name: name,
      initials: name.substring(0, 2).toUpperCase(),
      ntrpRating: 3.5,
      location: 'Kadıköy, İstanbul',
    );

List<Player> _basePlayers() => [
      _p('1', 'Ayşe Kaya'),
      _p('2', 'Mehmet Demir'),
      _p('3', 'Zeynep Çelik'),
    ];

/// Fake player search over [players]; records every query it is asked.
class _FakeSearch {
  final List<Player> players;
  final queries = <String>[];
  _FakeSearch(this.players);

  Future<PlayerPage> call(String q) async {
    queries.add(q);
    final lower = q.toLowerCase();
    return PlayerPage(players: [
      for (final p in players)
        if (p.name.toLowerCase().contains(lower)) p
    ]);
  }
}

Widget _app(Widget child, {Locale locale = const Locale('tr')}) =>
    CourtThemeProvider(
      child: MaterialApp(
        theme: RallyTheme.light,
        locale: locale,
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

Future<_FakeSearch> _pumpScreen(WidgetTester tester,
    {bool isSingles = true,
    List<Player>? players,
    Locale locale = const Locale('tr')}) async {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final search = _FakeSearch(players ?? _basePlayers());
  await tester.pumpWidget(_app(
    DoublesOrganiseScreen(isSingles: isSingles, fetchPlayers: search.call),
    locale: locale,
  ));
  await tester.pumpAndSettle();
  return search;
}

Future<void> _tapVisible(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// The player search field (the court field is a TextField too).
final _searchField = find.descendant(
    of: find.byType(PlayerPickerSection), matching: find.byType(TextField));

bool _submitEnabled(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byType(FilledButton)).onPressed != null;

void main() {
  group('player picker', () {
    testWidgets('selecting collapses the list; Değiştir restores it',
        (tester) async {
      final players = _basePlayers();
      await _pumpScreen(tester, players: players);
      expect(_searchField, findsOneWidget);
      for (final p in players) {
        expect(find.text(p.name), findsOneWidget);
      }
      expect(find.text('Değiştir'), findsNothing);

      await _tapVisible(tester, find.text('Mehmet Demir'));
      expect(find.text('Mehmet Demir'), findsOneWidget);
      expect(find.text('Ayşe Kaya'), findsNothing);
      expect(find.text('Zeynep Çelik'), findsNothing);
      expect(_searchField, findsNothing);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.text('Değiştir'), findsOneWidget);

      await _tapVisible(tester, find.text('Değiştir'));
      for (final p in players) {
        expect(find.text(p.name), findsOneWidget);
      }
      expect(_searchField, findsOneWidget);
      expect(find.text('Değiştir'), findsNothing);
    });

    testWidgets('Değiştir is at least 48dp tall', (tester) async {
      await _pumpScreen(tester);
      await _tapVisible(tester, find.text('Ayşe Kaya'));
      final size = tester.getSize(find.widgetWithText(TextButton, 'Değiştir'));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(48));
    });

    testWidgets(
        'doubles: picking the opponent clears the search, so the partner '
        'list is not stuck on the opponent query', (tester) async {
      final search = await _pumpScreen(tester, isSingles: false);
      await tester.enterText(_searchField, 'Mehmet');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(search.queries.last, 'Mehmet');
      // Opponent list and partner list both show only the match.
      expect(find.text('Ayşe Kaya'), findsNothing);

      await _tapVisible(tester, find.text('Mehmet Demir').first);
      expect(search.queries.last, '');
      expect(_searchField, findsNothing); // opponent collapsed
      // Partner list: everyone but the opponent.
      expect(find.text('Ayşe Kaya'), findsOneWidget);
      expect(find.text('Zeynep Çelik'), findsOneWidget);
      expect(find.text('Mehmet Demir'), findsOneWidget); // the opponent card
    });

    testWidgets('no new search when the query is already empty',
        (tester) async {
      final search = await _pumpScreen(tester);
      final before = search.queries.length;
      await _tapVisible(tester, find.text('Ayşe Kaya'));
      expect(search.queries.length, before);
    });

    testWidgets('long name does not overflow at 360dp', (tester) async {
      await _pumpScreen(tester, players: [
        ..._basePlayers(),
        _p('4', 'Çok Uzun Bir Oyuncu Adı Soyadı Ve Daha Da Uzun Bir Ek'),
      ]);
      await _tapVisible(tester, find.textContaining('Çok Uzun'));
      expect(tester.takeException(), isNull);
      expect(find.text('Değiştir'), findsOneWidget);
    });
  });

  group('court and court type', () {
    testWidgets('court is a text field, not a horizontal carousel',
        (tester) async {
      await _pumpScreen(tester);
      expect(find.byType(CourtField), findsOneWidget);
      expect(find.text('Kortun adını yaz'), findsOneWidget);
      expect(
          find.byWidgetPredicate(
              (w) => w is ListView && w.scrollDirection == Axis.horizontal),
          findsNothing);
      expect(find.text('Caddebostan Tenis Kortları'), findsNothing);
    });

    testWidgets('submit needs a court', (tester) async {
      await _pumpScreen(tester);
      final ok = MaterialLocalizations.of(
              tester.element(find.byType(DoublesOrganiseScreen)))
          .okButtonLabel;

      await _tapVisible(tester, find.text('Ayşe Kaya'));
      await _tapVisible(tester, find.byIcon(Icons.calendar_today_outlined));
      await tester.tap(find.text(ok));
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.byIcon(Icons.access_time_outlined));
      await tester.tap(find.text(ok));
      await tester.pumpAndSettle();
      expect(_submitEnabled(tester), isFalse,
          reason: 'opponent, date and time set, court missing');

      final court = find.descendant(
          of: find.byType(CourtField), matching: find.byType(TextField));
      await tester.ensureVisible(court);
      await tester.enterText(court, '   ');
      await tester.pumpAndSettle();
      expect(_submitEnabled(tester), isFalse, reason: 'blank court');
      await tester.enterText(court, 'Caddebostan Tenis Kortları');
      await tester.pumpAndSettle();
      expect(_submitEnabled(tester), isTrue);
    });

    testWidgets('court type defaults to Fark etmez and can be changed',
        (tester) async {
      await _pumpScreen(tester);
      Set<CourtType> selected() => tester
          .widget<SegmentedButton<CourtType>>(
              find.byType(SegmentedButton<CourtType>))
          .selected;
      expect(find.text('KORT TİPİ'), findsOneWidget);
      expect(find.text('Açık'), findsOneWidget);
      expect(find.text('Kapalı'), findsOneWidget);
      expect(find.text('Fark etmez'), findsOneWidget);
      expect(selected(), {CourtType.any});

      await _tapVisible(tester, find.text('Kapalı'));
      expect(selected(), {CourtType.indoor});
    });

    for (final lang in ['tr', 'de', 'fr', 'es', 'it', 'pt', 'ru', 'ar', 'hi']) {
      testWidgets('$lang: court sections fit at 360dp', (tester) async {
        await _pumpScreen(tester, locale: Locale(lang));
        await tester.ensureVisible(find.byType(SegmentedButton<CourtType>));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
