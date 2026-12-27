import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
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

/// The sheet's search field (the court field is a TextField too).
final _sheetField = find.descendant(
    of: find.byType(BottomSheet), matching: find.byType(TextField));

bool _submitEnabled(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byType(FilledButton)).onPressed != null;

/// Inside the sheet: tap a player tile.
Future<void> _pickInSheet(WidgetTester tester, String name) async {
  await tester.tap(
      find.descendant(of: find.byType(BottomSheet), matching: find.text(name)));
  await tester.pumpAndSettle();
}

Future<void> _openSlot(WidgetTester tester, {int index = 0}) async {
  await tester.tap(find.text('İsim veya konum ara…').at(index));
  await tester.pumpAndSettle();
}

// ---- Real-font 360dp layout across all locales ----

const _allLangs = [
  'tr', 'en', 'de', 'fr', 'es', 'pt', 'it', 'ru', 'ar', 'hi', 'zh', 'ja'
];

const _longName =
    'Bartholomew Alexandrovich Konstantinopolitanos-Yamamoto Çelikkaya';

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

Widget _realApp(Widget child, Locale locale) {
  final t = RallyTheme.light;
  return CourtThemeProvider(
    child: MaterialApp(
      theme: t.copyWith(textTheme: t.textTheme.apply(fontFamily: 'Roboto')),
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
}

Future<AppLocalizations> _l10nFor(String lang) =>
    AppLocalizations.delegate.load(Locale(lang));

Future<void> _pumpReal(WidgetTester tester, String lang,
    {required bool singles, List<Player>? players}) async {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final search = _FakeSearch(players ?? _basePlayers());
  await tester.pumpWidget(_realApp(
      DoublesOrganiseScreen(isSingles: singles, fetchPlayers: search.call),
      Locale(lang)));
  await tester.pumpAndSettle();
}

/// Fails if any rendered Text, Icon or button sticks out horizontally.
void _expectInside(WidgetTester tester, String ctx) {
  for (final type in [Text, Icon, TextButton, IconButton, FilledButton]) {
    for (final e in find.byType(type).evaluate()) {
      final ro = e.renderObject;
      if (ro is! RenderBox || !ro.hasSize || !ro.attached) continue;
      final r = ro.localToGlobal(Offset.zero) & ro.size;
      if (r.isEmpty) continue;
      expect(r.left, greaterThanOrEqualTo(-0.5), reason: '$ctx $type $r');
      expect(r.right, lessThanOrEqualTo(360.5), reason: '$ctx $type $r');
    }
  }
}

void _noException(WidgetTester tester, String ctx) {
  final ex = tester.takeException();
  expect(ex, isNull, reason: '$ctx: $ex');
}

void _realFontTests() {
  group('real fonts at 360x740, all locales', () {
    setUpAll(_loadFonts);

    for (final lang in _allLangs) {
      for (final singles in [true, false]) {
        final mode = singles ? 'singles' : 'doubles';

        testWidgets('$lang $mode: empty slots + form, no overflow',
            (tester) async {
          await _pumpReal(tester, lang, singles: singles);
          final ctx = '$lang $mode empty';
          _noException(tester, ctx);
          _expectInside(tester, ctx);
          final r = tester.getRect(find.byType(FilledButton));
          expect(r.bottom, lessThanOrEqualTo(740), reason: ctx);
          expect(r.top, greaterThanOrEqualTo(0), reason: ctx);
          expect(r.left, greaterThanOrEqualTo(0), reason: ctx);
          expect(r.right, lessThanOrEqualTo(360), reason: ctx);
          // scroll the lower form into view and re-check
          await tester.ensureVisible(find.byType(SegmentedButton<CourtType>));
          await tester.pumpAndSettle();
          _noException(tester, '$ctx scrolled');
          _expectInside(tester, '$ctx scrolled');
        });

        testWidgets('$lang $mode: filled long-name slot(s), no overflow',
            (tester) async {
          final l = await _l10nFor(lang);
          await _pumpReal(tester, lang, singles: singles, players: [
            _p('1', _longName),
            _p('2', 'B$_longName'),
            _p('3', 'Zeynep Çelik'),
          ]);
          final ctx = '$lang $mode filled';
          await tester.tap(find.text(l.searchNameOrLocation).first);
          await tester.pumpAndSettle();
          await tester.tap(find.descendant(
              of: find.byType(BottomSheet), matching: find.text(_longName)));
          await tester.pumpAndSettle();
          expect(find.text(l.change), findsOneWidget, reason: ctx);
          if (!singles) {
            // partner slot is now the only empty one
            await tester.tap(find.text(l.searchNameOrLocation).first);
            await tester.pumpAndSettle();
            await tester.tap(find.descendant(
                of: find.byType(BottomSheet),
                matching: find.text('B$_longName')));
            await tester.pumpAndSettle();
            expect(find.byTooltip(l.clear), findsOneWidget, reason: ctx);
            expect(find.text(l.change), findsNWidgets(2), reason: ctx);
          }
          _noException(tester, ctx);
          _expectInside(tester, ctx);
          final btn = tester.getSize(find.text(l.change).first);
          expect(btn.width, greaterThan(0));
        });

        testWidgets('$lang $mode: sheet with results + 300dp keyboard',
            (tester) async {
          final l = await _l10nFor(lang);
          await _pumpReal(tester, lang, singles: singles, players: [
            _p('1', _longName),
            _p('2', 'Mehmet Demir'),
            _p('3', 'Zeynep Çelik'),
          ]);
          final ctx = '$lang $mode sheet';
          await tester.tap(find.text(l.searchNameOrLocation).first);
          await tester.pumpAndSettle();
          _noException(tester, '$ctx open');
          _expectInside(tester, '$ctx open');

          tester.view.viewInsets = const FakeViewPadding(bottom: 300);
          addTearDown(tester.view.resetViewInsets);
          await tester.pumpAndSettle();
          _noException(tester, '$ctx keyboard');
          _expectInside(tester, '$ctx keyboard');
          expect(find.text('Mehmet Demir'), findsOneWidget, reason: ctx);
          final list = find.descendant(
              of: find.byType(BottomSheet), matching: find.byType(ListView));
          expect(tester.getBottomLeft(list).dy, lessThanOrEqualTo(440),
              reason: ctx);
          expect(tester.getTopLeft(list).dy, greaterThanOrEqualTo(0),
              reason: ctx);
          final field = tester.getRect(find.descendant(
              of: find.byType(BottomSheet), matching: find.byType(TextField)));
          expect(field.bottom, lessThanOrEqualTo(440), reason: ctx);
          expect(field.top, greaterThanOrEqualTo(0), reason: ctx);
        });
      }
    }

    for (final singles in [true, false]) {
      testWidgets(
          '${singles ? 'singles opponent' : 'doubles partner'} sheet: '
          'status bar + 300dp keyboard', (tester) async {
        final l = await _l10nFor('en');
        await _pumpReal(tester, 'en', singles: singles);
        tester.view.padding = const FakeViewPadding(top: 24);
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        addTearDown(tester.view.resetPadding);
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpAndSettle();
        final hints = find.text(l.searchNameOrLocation);
        await tester.tap(singles ? hints.first : hints.last);
        await tester.pumpAndSettle();
        _noException(tester, 'safe area');
        final sheet = find.byType(BottomSheet);
        expect(sheet, findsOneWidget);
        expect(tester.getTopLeft(sheet).dy, greaterThanOrEqualTo(24));
        final list = find.descendant(
            of: sheet, matching: find.byType(ListView));
        expect(tester.getBottomLeft(list).dy, lessThanOrEqualTo(440));
        final field = tester.getRect(
            find.descendant(of: sheet, matching: find.byType(TextField)));
        expect(field.top, greaterThanOrEqualTo(24));
        expect(field.bottom, lessThanOrEqualTo(440));
        expect(find.text('Mehmet Demir'), findsOneWidget);
        _expectInside(tester, 'safe area');
      });
    }

    testWidgets('ar: RTL, empty slot content starts at the right',
        (tester) async {
      await _pumpReal(tester, 'ar', singles: false);
      expect(Directionality.of(tester.element(find.byType(DoublesOrganiseScreen))),
          TextDirection.rtl);
      final l = await _l10nFor('ar');
      final hint = find.text(l.searchNameOrLocation).first;
      final slot = find.ancestor(
          of: hint, matching: find.byType(Container)).first;
      final slotRect = tester.getRect(slot);
      final icon = tester.getRect(find
          .descendant(of: slot, matching: find.byIcon(Icons.search))
          .first);
      final chevron = tester.getRect(find
          .descendant(of: slot, matching: find.byIcon(Icons.keyboard_arrow_down))
          .first);
      expect(icon.center.dx, greaterThan(slotRect.center.dx));
      expect(chevron.center.dx, lessThan(slotRect.center.dx));
      expect(tester.getRect(hint).right, greaterThan(180));
    });

    testWidgets('ar: RTL, filled slot content starts at the right',
        (tester) async {
      await _pumpReal(tester, 'ar', singles: false, players: [
        _p('1', _longName),
        _p('2', 'Mehmet Demir'),
      ]);
      final l = await _l10nFor('ar');
      await tester.tap(find.text(l.searchNameOrLocation).first);
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(BottomSheet), matching: find.text('Mehmet Demir')));
      await tester.pumpAndSettle();
      _noException(tester, 'ar filled');
      final name = tester.getRect(find.text('Mehmet Demir'));
      final change = tester.getRect(find.text(l.change));
      expect(name.right, greaterThan(180));
      expect(change.center.dx, lessThan(name.center.dx));
      _expectInside(tester, 'ar filled');
    });
  });
}

void main() {
  _realFontTests();
  group('player picker sheet', () {
    testWidgets('nothing is listed in the form; the slot opens a sheet',
        (tester) async {
      final players = _basePlayers();
      await _pumpScreen(tester, players: players);
      expect(find.byType(BottomSheet), findsNothing);
      for (final p in players) {
        expect(find.text(p.name), findsNothing);
      }
      await _openSlot(tester);
      expect(find.byType(BottomSheet), findsOneWidget);
      for (final p in players) {
        expect(find.text(p.name), findsOneWidget);
      }
    });

    testWidgets('search, pick; slot shows the player; change via sheet',
        (tester) async {
      final search = await _pumpScreen(tester);
      await _openSlot(tester);
      await tester.enterText(_sheetField, 'Mehmet');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(search.queries.last, 'Mehmet');
      expect(find.text('Ayşe Kaya'), findsNothing);

      await _pickInSheet(tester, 'Mehmet Demir');
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Mehmet Demir'), findsOneWidget);
      expect(find.text('Değiştir'), findsOneWidget);
      expect(find.text('İsim veya konum ara…'), findsNothing);

      // Fresh state per opening: full list again, empty search field.
      await tester.tap(find.text('Değiştir'));
      await tester.pumpAndSettle();
      expect(search.queries.last, '');
      expect(tester.widget<TextField>(_sheetField).controller!.text, '');
      expect(find.text('Zeynep Çelik'), findsOneWidget);
      await _pickInSheet(tester, 'Zeynep Çelik');
      expect(find.text('Zeynep Çelik'), findsOneWidget);
      expect(find.text('Mehmet Demir'), findsNothing);
    });

    testWidgets('tapping the filled tile reopens the sheet', (tester) async {
      await _pumpScreen(tester);
      await _openSlot(tester);
      await _pickInSheet(tester, 'Ayşe Kaya');
      await tester.tap(find.text('Ayşe Kaya'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
    });

    testWidgets('dismissing the sheet keeps the current pick', (tester) async {
      await _pumpScreen(tester);
      await _openSlot(tester);
      await tester.tapAt(const Offset(180, 20)); // barrier
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('İsim veya konum ara…'), findsOneWidget);

      await _openSlot(tester);
      await _pickInSheet(tester, 'Ayşe Kaya');
      await tester.tap(find.text('Değiştir'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(180, 20));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Ayşe Kaya'), findsOneWidget);
    });

    testWidgets('Değiştir is at least 48dp', (tester) async {
      await _pumpScreen(tester);
      await _openSlot(tester);
      await _pickInSheet(tester, 'Ayşe Kaya');
      final size = tester.getSize(find.widgetWithText(TextButton, 'Değiştir'));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(48));
    });

    testWidgets('doubles: the other slot\'s player is not offered',
        (tester) async {
      await _pumpScreen(tester, isSingles: false);
      await _openSlot(tester);
      await _pickInSheet(tester, 'Mehmet Demir');
      // Partner slot is the remaining hint row.
      await _openSlot(tester);
      expect(
          find.descendant(
              of: find.byType(BottomSheet),
              matching: find.text('Mehmet Demir')),
          findsNothing);
      await _pickInSheet(tester, 'Ayşe Kaya');
      expect(find.text('Ayşe Kaya'), findsOneWidget);
      expect(find.text('Mehmet Demir'), findsOneWidget);

      // Opponent sheet hides the partner.
      await tester.tap(find.text('Değiştir').first);
      await tester.pumpAndSettle();
      expect(
          find.descendant(
              of: find.byType(BottomSheet), matching: find.text('Ayşe Kaya')),
          findsNothing);
    });

    testWidgets('doubles: partner can be cleared', (tester) async {
      await _pumpScreen(tester, isSingles: false);
      await _openSlot(tester, index: 1);
      await _pickInSheet(tester, 'Ayşe Kaya');
      expect(find.text('Ayşe Kaya'), findsOneWidget);
      await tester.tap(find.byTooltip('Temizle'));
      await tester.pumpAndSettle();
      expect(find.text('Ayşe Kaya'), findsNothing);
      expect(find.text('İsim veya konum ara…'), findsNWidgets(2));
    });

    testWidgets('no results shows the empty text', (tester) async {
      await _pumpScreen(tester);
      await _openSlot(tester);
      await tester.enterText(_sheetField, 'zzz');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.text('Sonuç bulunamadı'), findsOneWidget);
    });

    testWidgets('long name does not overflow at 360dp', (tester) async {
      await _pumpScreen(tester, players: [
        ..._basePlayers(),
        _p('4', 'Çok Uzun Bir Oyuncu Adı Soyadı Ve Daha Da Uzun Bir Ek'),
      ]);
      await _openSlot(tester);
      expect(tester.takeException(), isNull);
      await _pickInSheet(
          tester, 'Çok Uzun Bir Oyuncu Adı Soyadı Ve Daha Da Uzun Bir Ek');
      expect(tester.takeException(), isNull);
      expect(find.text('Değiştir'), findsOneWidget);
    });

    testWidgets('sheet with the keyboard up does not overflow', (tester) async {
      await _pumpScreen(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await _openSlot(tester);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Ayşe Kaya'), findsOneWidget);
      expect(
          tester
              .getBottomLeft(find.descendant(
                  of: find.byType(BottomSheet),
                  matching: find.byType(ListView)))
              .dy,
          lessThanOrEqualTo(740 - 300));
    });

    testWidgets('ar: sheet and slots render RTL without overflow',
        (tester) async {
      await _pumpScreen(tester, isSingles: false, locale: const Locale('ar'));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.search).first);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Ayşe Kaya'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Ayşe Kaya'), findsOneWidget);
    });
  });

  group('form reachable without scrolling', () {
    for (final singles in [true, false]) {
      testWidgets(
          '${singles ? 'singles' : 'doubles'}: send button on screen '
          'with nothing picked', (tester) async {
        await _pumpScreen(tester, isSingles: singles);
        final r = tester.getRect(find.byType(FilledButton));
        expect(r.bottom, lessThanOrEqualTo(740));
        expect(r.top, greaterThanOrEqualTo(0));
        expect(_submitEnabled(tester), isFalse);
      });
    }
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

      await _openSlot(tester);
      await _pickInSheet(tester, 'Ayşe Kaya');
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
