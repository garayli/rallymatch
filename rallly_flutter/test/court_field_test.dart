// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:rallly/config/court_options.dart';
import 'package:rallly/data/locations.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/main.dart' show CourtThemeProvider;
import 'package:rallly/models/models.dart';
import 'package:rallly/screens/open_lobby_screen.dart';
import 'package:rallly/screens/open_matches_screen.dart';
import 'package:rallly/services/data_service.dart';
import 'package:rallly/services/push_service.dart';
import 'package:rallly/theme/app_theme.dart';
import 'package:rallly/widgets/court_field.dart';
import 'package:rallly/widgets/match_request_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Typed courts: CourtField, its helpers, the three pickers and the Açık
// Maçlar city filter. dataService runs on a fake Supabase session whose HTTP
// client answers RPC court_suggestions from [_rpcStatus] / [_rpcBody].

const _me = 'aaaaaaaa-0000-4000-8000-000000000001';
const _other = 'bbbbbbbb-0000-4000-8000-000000000002';

List<Map<String, dynamic>> _lobbyRows = [];
int _rpcStatus = 200;
Object? _rpcBody = {'city': 'İstanbul, TR', 'courts': <String>[]};
int _rpcCalls = 0;
final _lobbyPosts = <http.Request>[];
int _matchPosts = 0;

String _jwt() {
  String b64(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${b64({'alg': 'HS256', 'typ': 'JWT'})}.'
      '${b64({'sub': _me, 'role': 'authenticated', 'exp': 4102444800})}.sig';
}

class _FakeStorage extends LocalStorage {
  @override
  Future<void> initialize() async {}
  @override
  Future<bool> hasAccessToken() async => true;
  @override
  Future<String?> accessToken() async => jsonEncode({
        'access_token': _jwt(),
        'token_type': 'bearer',
        'expires_in': 3600000,
        'expires_at': 4102444800,
        'refresh_token': 'r',
        'user': {
          'id': _me,
          'aud': 'authenticated',
          'role': 'authenticated',
          'email': 'me@example.com',
          'created_at': '2026-01-01T00:00:00Z',
          'app_metadata': <String, dynamic>{},
          'user_metadata': <String, dynamic>{},
        },
      });
  @override
  Future<void> removePersistedSession() async {}
  @override
  Future<void> persistSession(String s) async {}
}

class _FakeHttp extends http.BaseClient {
  http.StreamedResponse _resp(http.BaseRequest r, int status, Object body) =>
      http.StreamedResponse(Stream.value(utf8.encode(jsonEncode(body))), status,
          headers: {'content-type': 'application/json'}, request: r);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final path = request.url.path;
    if (request.method == 'POST' && path.endsWith('/rest/v1/lobbies')) {
      _lobbyPosts.add(request as http.Request);
      return http.StreamedResponse(Stream.value(<int>[]), 201,
          headers: {'content-type': 'application/json'}, request: request);
    }
    if (request.method == 'POST' && path.endsWith('/rest/v1/matches')) {
      _matchPosts++;
      return _resp(
          request, 201, {'id': 'm0000000-0000-4000-8000-000000000001'});
    }
    if (path.endsWith('/rpc/court_suggestions')) {
      _rpcCalls++;
      if (_rpcStatus != 200) {
        return _resp(request, _rpcStatus,
            {'code': 'PGRST202', 'message': 'not found', 'details': null});
      }
      return _resp(request, 200, _rpcBody ?? 'null');
    }
    if (path.endsWith('/rest/v1/lobbies')) {
      return _resp(request, 200, _lobbyRows);
    }
    return _resp(request, 200, <Object>[]);
  }
}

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
  return t.copyWith(textTheme: t.textTheme.apply(fontFamily: 'Roboto'));
}

Widget _app(String lang, Widget home) => CourtThemeProvider(
      child: MaterialApp(
        theme: _theme(),
        locale: Locale(lang),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

/// Lets the fake HTTP client answer, then renders.
Future<void> _async(WidgetTester tester, [int rounds = 6]) async {
  for (var i = 0; i < rounds; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Loads (or fails to load) court suggestions into dataService.
Future<void> _warm(WidgetTester tester,
    {int status = 200,
    Object? body = const {
      'city': 'İstanbul, TR',
      'courts': <String>[]
    }}) async {
  _rpcStatus = status;
  _rpcBody = body;
  await tester.runAsync(() => dataService.warmCache());
}

Finder _courtInput() => find.descendant(
    of: find.byType(CourtField), matching: find.byType(TextField));

Future<void> _type(WidgetTester tester, String text) async {
  final f = _courtInput();
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.enterText(f, text);
  await tester.pump(const Duration(milliseconds: 300));
}

String _fieldText(WidgetTester tester) =>
    tester.widget<TextField>(_courtInput()).controller!.text;

const _locales = [
  'tr', 'en', 'de', 'fr', 'es', 'pt', 'it', 'ru', 'ar', 'hi', 'zh', 'ja' //
];

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting();
    await _loadFonts();
    await Supabase.initialize(
      url: 'https://fake.supabase.test',
      anonKey: 'anon',
      httpClient: _FakeHttp(),
      authOptions: FlutterAuthClientOptions(
        localStorage: _FakeStorage(),
        autoRefreshToken: false,
      ),
    );
  });

  setUp(() {
    _rpcStatus = 200;
    _rpcBody = {'city': 'İstanbul, TR', 'courts': <String>[]};
    _lobbyPosts.clear();
    _lobbyRows = [];
  });

  group('unit', () {
    test('normaliseCourtName trims and collapses whitespace', () {
      expect(normaliseCourtName('  Kort   Bir \t Yeri  '), 'Kort Bir Yeri');
      expect(normaliseCourtName('   '), '');
      expect(normaliseCourtName(''), '');
      expect(normaliseCourtName('a\n b'), 'a b');
    });

    test('normaliseCourtName adopts a suggestion spelling (foldTr)', () {
      expect(
          normaliseCourtName(
              '  caddebostan  TENIS kortlari', ['Caddebostan Tenis Kortları']),
          'Caddebostan Tenis Kortları');
      expect(normaliseCourtName('izmir tenis kulubu', ['İzmir Tenis Kulübü']),
          'İzmir Tenis Kulübü');
      expect(normaliseCourtName('İZMİR TENİS KULÜBÜ', ['İzmir Tenis Kulübü']),
          'İzmir Tenis Kulübü');
      expect(
          normaliseCourtName('ıhlamur kort', ['Ihlamur Kort']), 'Ihlamur Kort');
      // No match: typed spelling kept (only whitespace cleaned).
      expect(
          normaliseCourtName(' Başka  Kort ', ['Caddebostan']), 'Başka Kort');
      // Prefix is not a match.
      expect(normaliseCourtName('Caddebostan', ['Caddebostan Tenis Kortları']),
          'Caddebostan');
    });

    test('normaliseCourtName truncates an over-long prefill to 60', () {
      final long = '${'ab ' * 30}tail'; // 94 chars
      final n = normaliseCourtName(long);
      expect(n.length, lessThanOrEqualTo(kCourtNameMaxLength));
      expect(n, equals(n.trim()));
      expect(long.startsWith(n), isTrue);
      // Cut lands on a space: trailing space is trimmed.
      final spaced = '${'x' * 59} yyy';
      expect(normaliseCourtName(spaced), 'x' * 59);
      expect(normaliseCourtName('x' * 80).length, 60);
    });

    test('courtSuggestionList seeds Istanbul only for "İstanbul, TR"', () {
      final ist = courtSuggestionList(
          const CourtSuggestions(city: 'İstanbul, TR', courts: ['Yeni Kort']));
      expect(ist.first, 'Yeni Kort');
      expect(ist, containsAll(courtOptions));
      expect(courtOptions, hasLength(6));
      for (final city in ['Ankara, TR', 'Baku, AZ', 'Girne, KKTC', null]) {
        final l = courtSuggestionList(
            CourtSuggestions(city: city, courts: const ['Yeni Kort']));
        expect(l, ['Yeni Kort'], reason: '$city');
      }
      expect(courtSuggestionList(CourtSuggestions.empty), isEmpty);
    });

    test('courtSuggestionList dedupes case/space-insensitively', () {
      final l =
          courtSuggestionList(CourtSuggestions(city: 'İstanbul, TR', courts: [
        courtOptions.first.toUpperCase(),
        '  ${courtOptions[1]}  ',
        'Kort  A',
        'kort a',
        'KORT A',
      ]));
      // Server spelling wins over the seed; no duplicates left.
      expect(l.where((c) => c.toLowerCase().startsWith('kort')).length, 1);
      expect(l.where((c) => c.trim() == courtOptions[1]).length, 1);
      expect(
          l.map((c) => c.toLowerCase().replaceAll(RegExp(r'\s+'), ' ')).toSet(),
          hasLength(l.length));
      expect(l.every((c) => c == c.trim() && !c.contains('  ')), isTrue);
    });

    test('CourtSuggestions.fromJson is tolerant', () {
      for (final bad in [null, 'x', 5, <Object>[], true]) {
        expect(CourtSuggestions.fromJson(bad).city, isNull, reason: '$bad');
        expect(CourtSuggestions.fromJson(bad).courts, isEmpty);
      }
      final s = CourtSuggestions.fromJson({
        'city': 'Baku, AZ',
        'courts': ['A', '', '   ', null, 5, 'B']
      });
      expect(s.city, 'Baku, AZ');
      expect(s.courts, ['A', 'B']);
      expect(CourtSuggestions.fromJson({'city': '  ', 'courts': 'nope'}).city,
          isNull);
      expect(CourtSuggestions.fromJson({'city': 3, 'courts': null}).courts,
          isEmpty);
      expect(CourtSuggestions.fromJson({}).city, isNull);
    });

    test('displayCityKey', () {
      expect(displayCityKey('İstanbul, TR', 'tr'), 'İstanbul');
      expect(displayCityKey('İstanbul, TR', 'ar'), 'İstanbul');
      expect(displayCityKey('Ankara, tr', 'en'), 'Ankara');
      expect(
          displayCityKey('Baku, AZ', 'en'), displayLocation('Baku, AZ', 'en'));
      expect(displayCityKey('Baku, AZ', 'en'), isNot(contains('AZ')));
      expect(
          displayCityKey('Baku, AZ', 'tr'), displayLocation('Baku, AZ', 'tr'));
      expect(displayCityKey('Girne, KKTC', 'en'),
          displayLocation('Girne, KKTC', 'en'));
      expect(displayCityKey('Girne, KKTC', 'en'), contains('Girne'));
      // Garbage never throws.
      expect(displayCityKey('', 'en'), '');
      expect(displayCityKey('Nowhere', 'en'), 'Nowhere');
    });

    test('Lobby.fromJson city', () {
      Map<String, dynamic> row(Object? city) => {
            'id': 'x',
            'creator_id': 'y',
            'sport': 'Tenis',
            'skill_level': 'Orta',
            'court': 'C',
            'city': city,
          };
      expect(Lobby.fromJson(row('Baku, AZ')).city, 'Baku, AZ');
      expect(Lobby.fromJson(row(null)).city, isNull);
      final noKey = row(null)..remove('city');
      expect(Lobby.fromJson(noKey).city, isNull);
    });
  });

  group('CourtField widget', () {
    Future<List<String>> pumpField(WidgetTester tester,
        {Future<CourtSuggestions> Function()? load,
        String initial = '',
        String lang = 'tr'}) async {
      final emitted = <String>[];
      _phone(tester);
      await tester.pumpWidget(_app(
        lang,
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: CourtField(
              initialValue: initial,
              onChanged: emitted.add,
              loadSuggestions: load ??
                  () async => const CourtSuggestions(
                      city: 'Baku, AZ', courts: ['Alpha Kort', 'Beta Kort']),
            ),
          ),
        ),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      return emitted;
    }

    testWidgets('suggestions on typing; picking one fills the field',
        (tester) async {
      final emitted = await pumpField(tester);
      await _type(tester, 'bet');
      expect(find.text('Beta Kort'), findsOneWidget);
      expect(find.text('Alpha Kort'), findsNothing);
      await tester.tap(find.text('Beta Kort'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(_fieldText(tester), 'Beta Kort');
      expect(emitted.last, 'Beta Kort');
      expect(find.text('Alpha Kort'), findsNothing, reason: 'list closed');
    });

    testWidgets('empty focused field lists suggestions (max 8)',
        (tester) async {
      await pumpField(tester,
          load: () async => CourtSuggestions(
              city: 'Baku, AZ',
              courts: [for (var i = 0; i < 12; i++) 'Kort $i']));
      await tester.tap(_courtInput());
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Kort 0'), findsOneWidget);
      final delegate = tester
          .widget<ListView>(find.byType(ListView))
          .childrenDelegate as SliverChildBuilderDelegate;
      expect(delegate.estimatedChildCount, 8);
    });

    testWidgets('Turkish folded match: "izmir" finds "İzmir Kort"',
        (tester) async {
      await pumpField(tester,
          load: () async => const CourtSuggestions(
              city: null, courts: ['İzmir Kort', 'Bursa']));
      await _type(tester, 'izmir');
      expect(find.text('İzmir Kort'), findsOneWidget);
      expect(find.text('Bursa'), findsNothing);
    });

    testWidgets('emits normalised value, adopting suggestion spelling',
        (tester) async {
      final emitted = await pumpField(tester);
      await _type(tester, '  ALPHA   kort ');
      expect(emitted.last, 'Alpha Kort');
      await _type(tester, '  Elsewhere   Court ');
      expect(emitted.last, 'Elsewhere Court');
      await _type(tester, '   ');
      expect(emitted.last, '');
    });

    testWidgets('60 char cap', (tester) async {
      final emitted = await pumpField(tester);
      await _type(tester, 'x' * 80);
      expect(_fieldText(tester).length, kCourtNameMaxLength);
      expect(kCourtNameMaxLength, 60);
      expect(emitted.last.length, 60);
    });

    testWidgets('Enter keeps the typed text, no auto-pick', (tester) async {
      final emitted = await pumpField(tester);
      await _type(tester, 'a');
      expect(find.text('Alpha Kort'), findsOneWidget);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump(const Duration(milliseconds: 300));
      expect(_fieldText(tester), 'a');
      expect(emitted.last, 'a');
    });

    testWidgets('suggestions arriving late re-emit the adopted spelling',
        (tester) async {
      final done = Completer<void>();
      final emitted = await pumpField(tester, load: () async {
        await done.future;
        return const CourtSuggestions(city: null, courts: ['Alpha Kort']);
      });
      await _type(tester, 'alpha kort');
      expect(emitted.last, 'alpha kort');
      done.complete();
      await tester.pump();
      await tester.pump();
      expect(emitted.last, 'Alpha Kort');
    });

    testWidgets('initialValue shown; empty suggestions still accept typing',
        (tester) async {
      final emitted = await pumpField(tester,
          load: () async => CourtSuggestions.empty, initial: 'Mine');
      expect(_fieldText(tester), 'Mine');
      await _type(tester, 'Typed Court');
      expect(find.byType(ListView), findsNothing, reason: 'no options');
      expect(emitted.last, 'Typed Court');
      expect(tester.takeException(), isNull);
    });

    testWidgets('RPC 404 via dataService: no suggestions, typed value accepted',
        (tester) async {
      await _warm(tester, status: 404);
      expect(dataService.myCityKey, isNull);
      final emitted = <String>[];
      _phone(tester);
      await tester.pumpWidget(
          _app('tr', Scaffold(body: CourtField(onChanged: emitted.add))));
      await _async(tester, 3);
      await tester.tap(_courtInput());
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.place_outlined), findsOneWidget,
          reason: 'only the field icon; no option rows');
      await _type(tester, 'Caddebostan');
      expect(find.byIcon(Icons.place_outlined), findsOneWidget);
      expect(emitted.last, 'Caddebostan');
      expect(tester.takeException(), isNull);
    });

    testWidgets('RPC 404 is not cached: next call retries and succeeds',
        (tester) async {
      await _warm(tester, status: 404);
      _rpcStatus = 200;
      _rpcBody = {
        'city': 'Baku, AZ',
        'courts': ['Heydar Court']
      };
      final before = _rpcCalls;
      final s = await tester.runAsync(() => dataService.courtSuggestions());
      expect(_rpcCalls, before + 1);
      expect(s!.courts, ['Heydar Court']);
      expect(dataService.myCityKey, 'Baku, AZ');
      await tester.runAsync(() => dataService.courtSuggestions());
      expect(_rpcCalls, before + 1, reason: 'cached after success');
    });

    testWidgets('garbage RPC body gives empty suggestions, no throw',
        (tester) async {
      await _warm(tester, body: 'garbage');
      expect(dataService.myCityKey, isNull);
      final s = await tester.runAsync(() => dataService.courtSuggestions());
      expect(s!.courts, isEmpty);
    });

    testWidgets('Istanbul user gets the seed list via dataService',
        (tester) async {
      await _warm(tester, body: {
        'city': 'İstanbul, TR',
        'courts': ['Zeta Kort']
      });
      _phone(tester);
      await tester.pumpWidget(
          _app('tr', Scaffold(body: CourtField(onChanged: (_) {}))));
      await _async(tester, 3);
      await tester.tap(_courtInput());
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Zeta Kort'), findsOneWidget);
      expect(find.text(courtOptions.first), findsOneWidget);
    });

    testWidgets('Ankara user does not get the Istanbul seeds', (tester) async {
      await _warm(tester, body: {
        'city': 'Ankara, TR',
        'courts': ['Zeta Kort']
      });
      _phone(tester);
      await tester.pumpWidget(
          _app('tr', Scaffold(body: CourtField(onChanged: (_) {}))));
      await _async(tester, 3);
      await tester.tap(_courtInput());
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Zeta Kort'), findsOneWidget);
      expect(find.text(courtOptions.first), findsNothing);
    });
  });

  group('pickers', () {
    ButtonStyleButton submit(WidgetTester tester, Finder label) =>
        tester.widget<ButtonStyleButton>(find.ancestor(
            of: label,
            matching: find.byWidgetPredicate((w) => w is ButtonStyleButton)));

    Future<void> confirmPicker(WidgetTester tester, String openLabel) async {
      await tester.tap(find.text(openLabel));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('OK'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets('open match: submit needs a court; POST has court, no city',
        (tester) async {
      addTearDown(() => pushService.openTab.value = null);
      await _warm(tester, body: {
        'city': 'İstanbul, TR',
        'courts': ['Zeta Kort']
      });
      _phone(tester);
      await tester.pumpWidget(_app('en', const OpenLobbyScreen()));
      await _async(tester, 2);
      final l =
          AppLocalizations.of(tester.element(find.byType(OpenLobbyScreen)));
      final create = find.text(l.openLobbyCreateButton);

      await confirmPicker(tester, l.pickDate);
      await confirmPicker(tester, l.pickTime);
      await tester.ensureVisible(create);
      await tester.pump();
      expect(submit(tester, create).onPressed, isNull, reason: 'no court');
      await _type(tester, '   ');
      expect(submit(tester, create).onPressed, isNull, reason: 'blank court');
      await _type(tester, '  zeta   KORT ');
      expect(submit(tester, create).onPressed, isNotNull);

      await tester.ensureVisible(create);
      await tester.pump();
      await tester.tap(create);
      await _async(tester, 6);
      expect(_lobbyPosts, hasLength(1));
      final body = jsonDecode(_lobbyPosts.single.body);
      final map = body is List ? body.single as Map : body as Map;
      expect(map['court'], 'Zeta Kort');
      expect(map.containsKey('city'), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('open match: unknown court keeps normalised typed text',
        (tester) async {
      addTearDown(() => pushService.openTab.value = null);
      await _warm(tester, status: 404);
      _phone(tester);
      await tester.pumpWidget(_app('en', const OpenLobbyScreen()));
      await _async(tester, 2);
      final l =
          AppLocalizations.of(tester.element(find.byType(OpenLobbyScreen)));
      await confirmPicker(tester, l.pickDate);
      await confirmPicker(tester, l.pickTime);
      await _type(tester, '  My   Own Court ');
      final create = find.text(l.openLobbyCreateButton);
      await tester.ensureVisible(create);
      await tester.pump();
      await tester.tap(create);
      await _async(tester, 6);
      expect(_lobbyPosts, hasLength(1));
      final body = jsonDecode(_lobbyPosts.single.body);
      final map = body is List ? body.single as Map : body as Map;
      expect(map['court'], 'My Own Court');
      expect(map.containsKey('city'), isFalse);
    });

    Player opponent({List<String> courts = const []}) => Player(
          id: _other,
          name: 'Ayşe Kaya',
          initials: 'AK',
          ntrpRating: 3.5,
          location: 'Kadıköy, İstanbul',
          preferredCourts: courts,
        );

    Future<void> pumpSheet(WidgetTester tester, Player p) async {
      await _warm(tester, body: {'city': 'İstanbul, TR', 'courts': <String>[]});
      _phone(tester);
      await tester.pumpWidget(_app(
          'en',
          Scaffold(
              body: SingleChildScrollView(
                  child: MatchRequestSheet(
                      player: p, alreadySent: false, onSent: () {})))));
      await _async(tester, 2);
    }

    testWidgets('match request sheet: send disabled until a court is typed',
        (tester) async {
      await pumpSheet(tester, opponent());
      final l =
          AppLocalizations.of(tester.element(find.byType(MatchRequestSheet)));
      final send = find.text(l.sendRequest);
      expect(submit(tester, send).onPressed, isNull);
      await _type(tester, '   ');
      expect(submit(tester, send).onPressed, isNull, reason: 'blank');
      await _type(tester, 'Some Court');
      expect(submit(tester, send).onPressed, isNotNull);
      await _type(tester, '');
      expect(submit(tester, send).onPressed, isNull, reason: 'cleared again');
    });

    testWidgets('match request sheet: opponent preferred court prefilled',
        (tester) async {
      await pumpSheet(tester, opponent(courts: ['  ', 'Their   Court']));
      final l =
          AppLocalizations.of(tester.element(find.byType(MatchRequestSheet)));
      expect(_fieldText(tester), 'Their Court');
      expect(submit(tester, find.text(l.sendRequest)).onPressed, isNotNull);
    });
  });

  group('Açık Maçlar city filter', () {
    Map<String, dynamic> row(int n,
        {String? creator, String? city, DateTime? when}) {
      return {
        'id':
            'c0000000-0000-4000-8000-0000000002${n.toString().padLeft(2, '0')}',
        'creator_id': creator ?? _other,
        'sport': 'Tenis',
        'skill_level': 'Orta Seviye',
        'date_time': (when ?? DateTime.now().add(const Duration(days: 2)))
            .toUtc()
            .toIso8601String(),
        'court': 'Court $n',
        'format': 'singles',
        'status': 'open',
        'city': city,
      };
    }

    // 1 Istanbul, 2 Baku, 3 no city, 9 mine (no city).
    List<Map<String, dynamic>> mixed() => [
          row(9, creator: _me),
          row(1, city: 'İstanbul, TR'),
          row(2, city: 'Baku, AZ'),
          row(3),
        ];

    Future<AppLocalizations> pumpTab(
        WidgetTester tester, List<Map<String, dynamic>> data,
        {String lang = 'en',
        int rpcStatus = 200,
        String city = 'İstanbul, TR'}) async {
      _lobbyRows = data;
      await _warm(tester,
          status: rpcStatus, body: {'city': city, 'courts': <String>[]});
      _phone(tester);
      await tester.pumpWidget(_app(lang, const OpenMatchesScreen()));
      await _async(tester, 3);
      await _settle(tester);
      return AppLocalizations.of(
          tester.element(find.byType(OpenMatchesScreen)));
    }

    Finder inSheet(String t) =>
        find.descendant(of: find.byType(BottomSheet), matching: find.text(t));

    Future<void> tapSheet(WidgetTester tester, String t, {int at = 0}) async {
      final f = inSheet(t).at(at);
      await tester.ensureVisible(f);
      await tester.pump();
      await tester.tap(f);
      await tester.pump(const Duration(milliseconds: 200));
    }

    Future<void> openSheet(WidgetTester tester, AppLocalizations l) async {
      await tester.tap(find.text(l.filterTitle));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    Future<void> allCities(WidgetTester tester, AppLocalizations l) async {
      await openSheet(tester, l);
      await tapSheet(tester, l.all, at: 0); // city row is first
      await tapSheet(tester, l.apply);
      await _settle(tester);
    }

    bool pillActive(WidgetTester tester, String label) {
      final c = find.ancestor(
          of: find.text(label), matching: find.byType(AnimatedContainer));
      final deco =
          tester.widget<AnimatedContainer>(c.first).decoration as BoxDecoration;
      return deco.color ==
          CourtThemeProvider.of(tester.element(c.first)).accent;
    }

    void shown(List<int> yes, List<int> no) {
      for (final n in yes) {
        expect(find.textContaining('Court $n'), findsOneWidget,
            reason: 'Court $n shown');
      }
      for (final n in no) {
        expect(find.textContaining('Court $n'), findsNothing,
            reason: 'Court $n hidden');
      }
    }

    testWidgets('default: my city only; other-city and NULL-city hidden',
        (tester) async {
      final l = await pumpTab(tester, mixed());
      expect(dataService.myCityKey, 'İstanbul, TR');
      shown([9, 1], [2, 3]);
      expect(pillActive(tester, l.filterTitle), isFalse,
          reason: 'default city does not mark the pill active');
      expect(find.text('Court 1 · İstanbul'), findsNothing,
          reason: 'no city suffix in single-city mode');
    });

    testWidgets('Tümü shows every city with "court · city"', (tester) async {
      final l = await pumpTab(tester, mixed());
      await openSheet(tester, l);
      expect(find.text(l.openMatchesCityFilter), findsOneWidget);
      expect(find.text(l.openMatchesMyCity('İstanbul')), findsOneWidget);
      await tapSheet(tester, l.all, at: 0);
      await tapSheet(tester, l.apply);
      await _settle(tester);
      shown([9, 1, 2, 3], []);
      expect(find.text('Court 1 · İstanbul'), findsOneWidget);
      expect(find.text('Court 2 · ${displayCityKey('Baku, AZ', 'en')}'),
          findsOneWidget);
      expect(find.text('Court 3'), findsOneWidget,
          reason: 'NULL city: no suffix');
      expect(find.text('Court 9'), findsOneWidget, reason: 'own: no suffix');
      expect(pillActive(tester, l.filterTitle), isTrue);
    });

    testWidgets('city-only empty state: message + button switches to all',
        (tester) async {
      final l = await pumpTab(tester, [
        row(9, creator: _me),
        row(2, city: 'Baku, AZ'),
        row(3),
      ]);
      shown([9], [2, 3]);
      expect(find.text(l.openMatchesNoneInCity('İstanbul')), findsOneWidget);
      expect(find.text(l.openMatchesNoFilterMatch), findsNothing);
      expect(find.text(l.clear), findsNothing,
          reason: 'Temizle would not help with only the city set');
      await tester.tap(find.text(l.openMatchesAllCities));
      await tester.pump();
      await _settle(tester);
      shown([9, 2, 3], []);
      expect(find.text(l.openMatchesNoneInCity('İstanbul')), findsNothing);
    });

    testWidgets('empty state with another filter set offers Temizle',
        (tester) async {
      final l = await pumpTab(tester, mixed());
      await openSheet(tester, l);
      // Padel: no lobby matches it.
      await tapSheet(tester, 'Padel');
      await tapSheet(tester, l.apply);
      await _settle(tester);
      expect(find.text(l.openMatchesNoFilterMatch), findsOneWidget);
      expect(find.text(l.clear), findsOneWidget);
      expect(find.text(l.openMatchesAllCities), findsOneWidget);
      await tester.tap(find.text(l.clear));
      await tester.pump();
      await _settle(tester);
      shown([9, 1], [2, 3]);
      expect(pillActive(tester, l.filterTitle), isFalse);
    });

    testWidgets('Temizle in the sheet resets to my city', (tester) async {
      final l = await pumpTab(tester, mixed());
      await allCities(tester, l);
      shown([9, 1, 2, 3], []);
      await openSheet(tester, l);
      await tapSheet(tester, l.clear);
      await tapSheet(tester, l.apply);
      await _settle(tester);
      shown([9, 1], [2, 3]);
      expect(pillActive(tester, l.filterTitle), isFalse);
    });

    testWidgets('RPC fails: no city row, everything shows, no suffix',
        (tester) async {
      // Last good value is a profile without a city; the reload then fails.
      await _warm(tester, body: {'city': null, 'courts': <String>[]});
      final l = await pumpTab(tester, mixed(), rpcStatus: 404);
      expect(dataService.myCityKey, isNull);
      shown([9, 1, 2, 3], []);
      // City unknown = no city filter, so the cards name their city.
      expect(find.text('Court 1 · İstanbul'), findsOneWidget);
      expect(find.text('Court 3'), findsOneWidget);
      await openSheet(tester, l);
      expect(find.text(l.openMatchesCityFilter), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('failed reload keeps the last good city', (tester) async {
      await _warm(tester, body: {
        'city': 'Baku, AZ',
        'courts': ['Heydar']
      });
      expect(dataService.myCityKey, 'Baku, AZ');
      await _warm(tester, status: 404);
      expect(dataService.myCityKey, 'Baku, AZ');
      final s = await tester.runAsync(() => dataService.courtSuggestions());
      expect(s!.city, 'Baku, AZ');
      // A later good reload with another city replaces it.
      await _warm(tester, body: {'city': 'İstanbul, TR', 'courts': <String>[]});
      expect(dataService.myCityKey, 'İstanbul, TR');
    });

    testWidgets('profile without a city (city null): same as RPC failure',
        (tester) async {
      _rpcBody = {'city': null, 'courts': <String>[]};
      _lobbyRows = mixed();
      await tester.runAsync(() => dataService.warmCache());
      _phone(tester);
      await tester.pumpWidget(_app('en', const OpenMatchesScreen()));
      await _async(tester, 3);
      expect(dataService.myCityKey, isNull);
      shown([9, 1, 2, 3], []);
    });
  });

  group('360x740 real fonts', () {
    const longList = CourtSuggestions(city: 'İstanbul, TR', courts: [
      'Çok Uzun Bir Tenis Kulübü Adı Ve Daha Da Uzun Bir Spor Kompleksi Kortları',
      'Kısa',
      ...courtOptions,
    ]);

    for (final lang in ['tr', 'ar']) {
      testWidgets('CourtField options open: $lang', (tester) async {
        _phone(tester);
        await tester.pumpWidget(_app(
            lang,
            Scaffold(
                body: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                CourtField(
                  onChanged: (_) {},
                  loadSuggestions: () async => longList,
                ),
              ]),
            ))));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(_courtInput());
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
        final list = find.byType(ListView);
        expect(list, findsOneWidget);
        final field = tester.getRect(find.byType(TextField));
        final opts = tester.getRect(
            find.ancestor(of: list, matching: find.byType(Material)).first);
        expect(opts.left, greaterThanOrEqualTo(0));
        expect(opts.right, lessThanOrEqualTo(360));
        expect(opts.left, closeTo(field.left, 1.5),
            reason: '$lang options start-aligned with field');
        expect(opts.right, closeTo(field.right, 1.5),
            reason: '$lang options as wide as field');
        final long = find.textContaining('Çok Uzun');
        expect(long, findsOneWidget);
        expect(tester.renderObject<RenderParagraph>(long).didExceedMaxLines,
            isTrue,
            reason: 'ellipsized');
        expect(tester.getRect(long).right, lessThanOrEqualTo(opts.right));
        expect(tester.getRect(long).left, greaterThanOrEqualTo(opts.left));
        if (lang == 'ar') {
          expect(Directionality.of(tester.element(find.byType(TextField))),
              TextDirection.rtl);
          // Icon leads on the right in RTL.
          final icon = tester.getRect(find.byIcon(Icons.place_outlined).last);
          expect(icon.center.dx, greaterThan(opts.center.dx));
        }
      });
    }

    for (final lang in _locales) {
      testWidgets('filter sheet with city row: $lang', (tester) async {
        _lobbyRows = [
          {
            'id': 'c0000000-0000-4000-8000-000000000301',
            'creator_id': _other,
            'sport': 'Tenis',
            'skill_level': 'Orta Seviye',
            'date_time': DateTime.now()
                .add(const Duration(days: 2))
                .toUtc()
                .toIso8601String(),
            'court': 'Court A',
            'format': 'singles',
            'status': 'open',
            'city': 'İstanbul, TR',
          },
        ];
        await _warm(tester,
            body: {'city': 'İstanbul, TR', 'courts': <String>[]});
        _phone(tester);
        await tester.pumpWidget(_app(lang, const OpenMatchesScreen()));
        await _async(tester, 3);
        await _settle(tester);
        final l =
            AppLocalizations.of(tester.element(find.byType(OpenMatchesScreen)));
        await tester.tap(find.text(l.filterTitle));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
        expect(find.text(l.openMatchesCityFilter), findsOneWidget);
        final mine = find.text(l.openMatchesMyCity('İstanbul'));
        expect(mine, findsOneWidget);
        for (final f in [find.text(l.openMatchesCityFilter), mine]) {
          final r = tester.getRect(f);
          expect(r.left, greaterThanOrEqualTo(-0.01), reason: '$lang left');
          expect(r.right, lessThanOrEqualTo(360.01), reason: '$lang right');
        }
        for (final e in find
            .descendant(
                of: find.byType(BottomSheet), matching: find.byType(Text))
            .evaluate()) {
          final box = e.renderObject as RenderBox;
          if (!box.attached) continue;
          final left = box.localToGlobal(Offset.zero).dx;
          expect(left, greaterThanOrEqualTo(-0.01), reason: '$lang sheet text');
          expect(left + box.size.width, lessThanOrEqualTo(360.01),
              reason: '$lang sheet text overflow');
        }
        // City-only empty state text fits too.
      });
    }

    for (final lang in _locales) {
      testWidgets('city empty state fits: $lang', (tester) async {
        _lobbyRows = [
          {
            'id': 'c0000000-0000-4000-8000-000000000302',
            'creator_id': _other,
            'sport': 'Tenis',
            'skill_level': 'Orta Seviye',
            'date_time': DateTime.now()
                .add(const Duration(days: 2))
                .toUtc()
                .toIso8601String(),
            'court': 'Court B',
            'format': 'singles',
            'status': 'open',
            'city': 'Baku, AZ',
          },
        ];
        await _warm(tester,
            body: {'city': 'İstanbul, TR', 'courts': <String>[]});
        _phone(tester);
        await tester.pumpWidget(_app(lang, const OpenMatchesScreen()));
        await _async(tester, 3);
        await _settle(tester);
        final l =
            AppLocalizations.of(tester.element(find.byType(OpenMatchesScreen)));
        expect(tester.takeException(), isNull);
        for (final t in [
          l.openMatchesNoneInCity('İstanbul'),
          l.openMatchesAllCities
        ]) {
          final f = find.text(t);
          expect(f, findsOneWidget);
          final r = tester.getRect(f);
          expect(r.left, greaterThanOrEqualTo(-0.01));
          expect(r.right, lessThanOrEqualTo(360.01), reason: '$lang $t');
        }
      });
    }
  });

  group('did you mean (matcher)', () {
    test('user example: "club sporyum" -> Club Sporium', () {
      expect(closeCourtSuggestion('club sporyum', ['Club Sporium']),
          'Club Sporium');
      expect(closeCourtSuggestion('  CLUB   SPORYUM ', ['Club Sporium']),
          'Club Sporium');
    });

    test('Turkish İ/ı folding', () {
      expect(closeCourtSuggestion('İZMİR TENİS KULUB', ['İzmir Tenis Kulübü']),
          'İzmir Tenis Kulübü');
      expect(closeCourtSuggestion('ıhlamur kortu', ['Ihlamur Kort']),
          'Ihlamur Kort');
      // Folded exact match: nothing to suggest.
      expect(closeCourtSuggestion('IZMIR TENIS KULUBU', ['İzmir Tenis Kulübü']),
          isNull);
    });

    test('different digit sequences never match', () {
      expect(closeCourtSuggestion('Kort 1', ['Kort 2']), isNull);
      expect(closeCourtSuggestion('Saha 3', ['Saha 13']), isNull);
      expect(closeCourtSuggestion('Saha 13', ['Saha 3']), isNull);
      expect(closeCourtSuggestion('Kort 1 A', ['Kort 1 B 2']), isNull);
      // Same digits, one letter off: fine.
      expect(closeCourtSuggestion('Kort 12', ['Kort 12A']), 'Kort 12A');
    });

    test('short names never match', () {
      expect(closeCourtSuggestion('abc', ['abd']), isNull);
      expect(closeCourtSuggestion('abcd', ['abc']), isNull,
          reason: 'suggestion key under 4');
      expect(closeCourtSuggestion('', ['Alpha']), isNull);
      expect(closeCourtSuggestion('abcd', ['abce']), 'abce');
    });

    test('distance thresholds: 1 up to 8 chars, 2 above', () {
      expect(closeCourtSuggestion('moda kor', ['Moda Kort']), 'Moda Kort',
          reason: '8 chars, distance 1');
      expect(closeCourtSuggestion('mod kor', ['Moda Kort']), isNull,
          reason: '7 chars, distance 2');
      expect(closeCourtSuggestion('cadebostan tenis', ['Caddebostan Tenis']),
          'Caddebostan Tenis');
      expect(closeCourtSuggestion('cadebosan tenis', ['Caddebostan Tenis']),
          'Caddebostan Tenis',
          reason: 'long, distance 2');
      expect(
          closeCourtSuggestion('cadbosan tenis', ['Caddebostan Tenis']), isNull,
          reason: 'long, distance 3');
    });

    test('smallest distance wins; ties keep the suggestion order', () {
      expect(closeCourtSuggestion('kort alfa', ['Kort Alxx', 'Kort Alfx']),
          'Kort Alfx');
      expect(closeCourtSuggestion('kort alfa', ['Kort Alfx', 'Kort Alfy']),
          'Kort Alfx');
      expect(closeCourtSuggestion('kort alfa', ['Kort Alfy', 'Kort Alfx']),
          'Kort Alfy');
    });
  });

  group('did you mean (CourtField)', () {
    const list = CourtSuggestions(
        city: 'Baku, AZ', courts: ['Club Sporium', 'Alpha Kort']);

    Future<List<String>> pump(WidgetTester tester,
        {String lang = 'tr', CourtSuggestions suggestions = list}) async {
      final emitted = <String>[];
      _phone(tester);
      await tester.pumpWidget(_app(
          lang,
          Scaffold(
              body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              CourtField(
                onChanged: emitted.add,
                loadSuggestions: () async => suggestions,
              ),
            ]),
          ))));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      return emitted;
    }

    Finder prompt() => find.descendant(
        of: find.byType(CourtField), matching: find.byType(TextButton));

    testWidgets('appears for a near miss; tapping adopts the suggestion',
        (tester) async {
      final emitted = await pump(tester);
      await _type(tester, 'club sporyum');
      expect(prompt(), findsOneWidget);
      expect(find.textContaining('Club Sporium', findRichText: true),
          findsOneWidget);
      expect(find.byType(ListView), findsNothing,
          reason: 'no options list competing with the prompt');
      expect(emitted.last, 'club sporyum');

      await tester.tap(prompt());
      await tester.pump(const Duration(milliseconds: 300));
      expect(_fieldText(tester), 'Club Sporium');
      expect(emitted.last, 'Club Sporium');
      expect(prompt(), findsNothing);
      expect(find.byType(ListView), findsNothing);
    });

    testWidgets('ignoring it keeps the typed value', (tester) async {
      final emitted = await pump(tester);
      await _type(tester, 'club sporyum');
      expect(prompt(), findsOneWidget);
      // Focus leaves; the typed name stays what the caller has.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 300));
      expect(_fieldText(tester), 'club sporyum');
      expect(emitted.last, 'club sporyum');
      expect(prompt(), findsOneWidget);
    });

    testWidgets('disappears on an exact match, an option match or no match',
        (tester) async {
      await pump(tester);
      await _type(tester, 'club sporyum');
      expect(prompt(), findsOneWidget);
      await _type(tester, 'CLUB SPORIUM');
      expect(prompt(), findsNothing, reason: 'exact (folded) match');
      await _type(tester, 'club sporyum');
      expect(prompt(), findsOneWidget);
      await _type(tester, 'club spor');
      expect(prompt(), findsNothing, reason: 'options list offers it');
      await _type(tester, 'Tamamen Başka Bir Yer');
      expect(prompt(), findsNothing, reason: 'nothing close');
      await _type(tester, 'Alpha Kort 2');
      expect(prompt(), findsNothing, reason: 'digits differ');
    });

    for (final lang in ['tr', 'ar']) {
      testWidgets('prompt fits at 360dp: $lang', (tester) async {
        const longName =
            'Club Sporium Tenis ve Spor Kulübü Kortları Ataşehir Şubesi';
        await pump(tester,
            lang: lang,
            suggestions: const CourtSuggestions(
                city: 'İstanbul, TR', courts: [longName]));
        await _type(
            tester,
            'Club Sporyum Tenis ve Spor Kulübü Kortları '
            'Ataşehir Şubesi');
        expect(tester.takeException(), isNull);
        expect(prompt(), findsOneWidget);
        final r = tester.getRect(prompt());
        expect(r.left, greaterThanOrEqualTo(0));
        expect(r.right, lessThanOrEqualTo(360));
        final field = tester.getRect(find.byType(TextField));
        if (lang == 'ar') {
          expect(r.right, closeTo(field.right, 1.5),
              reason: 'starts at the RTL start');
        } else {
          expect(r.left, closeTo(field.left, 1.5));
        }
        final l = AppLocalizations.of(tester.element(find.byType(CourtField)));
        final para = tester.renderObject<RenderParagraph>(
            find.descendant(of: prompt(), matching: find.byType(RichText)));
        expect(para.text.toPlainText(),
            l.courtDidYouMean('\u2068$longName\u2069'));
        await tester.tap(prompt());
        await tester.pump(const Duration(milliseconds: 300));
        expect(_fieldText(tester), longName);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('refresh suggestions after a create', () {
    testWidgets('open lobby create reloads suggestions; reload failure is fine',
        (tester) async {
      for (final rpcAfter in [200, 404]) {
        addTearDown(() => pushService.openTab.value = null);
        _lobbyPosts.clear();
        await _warm(tester, body: {
          'city': 'İstanbul, TR',
          'courts': ['Zeta Kort']
        });
        _phone(tester);
        await tester.pumpWidget(_app('en', const OpenLobbyScreen()));
        await _async(tester, 2);
        final l =
            AppLocalizations.of(tester.element(find.byType(OpenLobbyScreen)));
        for (final label in [l.pickDate, l.pickTime]) {
          await tester.tap(find.text(label));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          await tester.tap(find.text('OK'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
        }
        await _type(tester, 'New Court');
        _rpcStatus = rpcAfter;
        final callsBefore = _rpcCalls;
        final create = find.text(l.openLobbyCreateButton);
        await tester.ensureVisible(create);
        await tester.pump();
        await tester.tap(create);
        await _async(tester, 6);
        expect(_lobbyPosts, hasLength(1), reason: 'rpc $rpcAfter');
        expect(_rpcCalls, greaterThan(callsBefore),
            reason: 'reload after create (rpc $rpcAfter)');
        expect(find.text(l.lobbyCreated), findsOneWidget,
            reason: 'create succeeded (rpc $rpcAfter)');
        expect(tester.takeException(), isNull);
        if (rpcAfter == 404) {
          expect(dataService.myCityKey, 'İstanbul, TR',
              reason: 'a failed reload keeps the last good value');
        }
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('sendMatchRequest reloads suggestions, even if that fails',
        (tester) async {
      for (final rpcAfter in [200, 404]) {
        await _warm(tester,
            body: {'city': 'İstanbul, TR', 'courts': <String>[]});
        _rpcStatus = rpcAfter;
        final postsBefore = _matchPosts;
        final callsBefore = _rpcCalls;
        await tester.runAsync(() async {
          await dataService.sendMatchRequest(
            opponentId: 'guest:+900000000000',
            proposedDate: DateTime.now().add(const Duration(days: 2)),
            court: 'Some Court',
            format: 'singles',
          );
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        expect(_matchPosts, postsBefore + 1, reason: 'rpc $rpcAfter');
        expect(_rpcCalls, greaterThan(callsBefore), reason: 'rpc $rpcAfter');
      }
    });
  });
}
