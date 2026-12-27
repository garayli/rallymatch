// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/main.dart' show CourtThemeProvider;
import 'package:rallly/router/app_router.dart' show AppRoutes;
import 'package:rallly/models/models.dart' show Lobby;
import 'package:rallly/screens/create_game_screen.dart';
import 'package:rallly/screens/lobby_link_screen.dart';
import 'package:rallly/screens/main_shell.dart';
import 'package:rallly/screens/match_screen.dart';
import 'package:rallly/screens/open_matches_screen.dart';
import 'package:rallly/services/push_service.dart';
import 'package:rallly/screens/open_lobby_screen.dart';
import 'package:rallly/services/data_service.dart';
import 'package:rallly/theme/app_theme.dart';
import 'package:rallly/widgets/court_field.dart';
import 'package:rallly/widgets/onboarding_overlay.dart';
import 'package:rallly/theme/design_tokens.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// The "Açık Maçlar" tab (OpenMatchesScreen), its nav slot in MainShell and the
// lobby-free Rakip Bul tab. dataService is a
// global MockDataService whose lobby and player caches are Supabase-backed, so
// the test signs in a fake session on a fake HTTP client that serves lobbies
// and players from the variables below.

const _me = 'aaaaaaaa-0000-4000-8000-000000000001';
const _other = 'bbbbbbbb-0000-4000-8000-000000000002';

List<Map<String, dynamic>> _lobbyRows = [];
int _playerCount = 30;
final lobbyPosts = <http.Request>[];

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
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final path = request.url.path;
    if (request.method == 'POST' && path.endsWith('/rest/v1/lobbies')) {
      lobbyPosts.add(request as http.Request);
      return http.StreamedResponse(Stream.value(<int>[]), 201,
          headers: {'content-type': 'application/json'}, request: request);
    }
    Object body = <Object>[];
    if (path.endsWith('/rest/v1/lobbies')) {
      body = _lobbyRows;
    } else if (path.endsWith('/rpc/list_players')) {
      body = [
        for (var i = 0; i < _playerCount; i++)
          {
            'match_score': 90 - i,
            'total_count': _playerCount,
            'profile': {
              'id': '00000000-0000-4000-8000-${i.toString().padLeft(12, '0')}',
              'name': 'Player Number $i',
              'initials': 'P$i',
              'ntrp_rating': 3.5,
              'location': 'Kadıköy, İstanbul',
            },
          },
      ];
    }
    return http.StreamedResponse(
      Stream.value(utf8.encode(jsonEncode(body))),
      200,
      headers: {'content-type': 'application/json'},
      request: request,
    );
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

List<Map<String, dynamic>> _lobbies() {
  final when = DateTime.now().toUtc().add(const Duration(days: 2));
  return [
    {
      'id': 'c0000000-0000-4000-8000-000000000001',
      'creator_id': _me,
      'sport': 'Tenis',
      'skill_level': 'Orta',
      'date_time': when.toIso8601String(),
      'court': 'Mine Court Alpha',
      'format': 'singles',
      'status': 'open',
    },
    {
      'id': 'c0000000-0000-4000-8000-000000000002',
      'creator_id': _other,
      'sport': 'Tenis',
      'skill_level': 'İleri',
      'date_time': null,
      'court': 'Joinable Court Beta',
      'format': 'doubles',
      'status': 'open',
    },
  ];
}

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

Future<void> _pump(WidgetTester tester, String lang, Widget home,
    {required bool withLobbies, int players = 30}) async {
  _lobbyRows = withLobbies ? _lobbies() : [];
  _playerCount = players;
  _phone(tester);
  await tester.runAsync(() => dataService.refreshLive());
  await tester.pumpWidget(_app(lang, home));
  await _settle(tester);
}

Future<void> _pumpShell(WidgetTester tester, String lang,
    {required bool withLobbies, List<String>? seen}) async {
  SharedPreferences.setMockInitialValues({
    'onboarding_seen_v2': seen ?? ['0', '1', '2', '3', '4'],
  });
  _lobbyRows = withLobbies ? _lobbies() : [];
  _phone(tester);
  await tester.pumpWidget(_app(lang, const MainShell()));
  // warmCache does real async HTTP.
  for (var i = 0; i < 6; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Removes MainShell so its 10s poll Timer is cancelled before the test ends.
Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}

AppLocalizations _l(WidgetTester tester, Type t) =>
    AppLocalizations.of(tester.element(find.byType(t)));

const _locales = [
  'tr',
  'en',
  'de',
  'fr',
  'es',
  'pt',
  'it',
  'ru',
  'ar',
  'hi',
  'zh',
  'ja'
];

/// The 5 nav label Texts (inside the 64dp-high nav row), in widget order.
Finder _navLabels() {
  final bar = find.byWidgetPredicate((w) => w is SizedBox && w.height == 64);
  return find.descendant(of: bar, matching: find.byType(Text));
}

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

  testWidgets('open matches: own lobby -> manage, other -> join, null date ok',
      (tester) async {
    await _pump(tester, 'en', const OpenMatchesScreen(), withLobbies: true);
    final l = _l(tester, OpenMatchesScreen);
    expect(dataService.currentUserId, _me);
    expect(dataService.getLobbies(), hasLength(2));
    expect(find.text(l.openMatchesTitle), findsOneWidget);
    expect(find.text('Mine Court Alpha'), findsOneWidget);
    expect(find.text('Joinable Court Beta'), findsOneWidget);
    expect(find.text(l.lobbyManage), findsOneWidget);
    expect(find.text(l.join), findsOneWidget);
    expect(find.text(l.openLobbiesEmpty), findsNothing);
    // The null-date lobby can't be joined (button disabled).
    final joinBtn = find.ancestor(
        of: find.text(l.join), matching: find.byType(FilledButton));
    expect(tester.widget<FilledButton>(joinBtn).onPressed, isNull);
    // Full-width vertical cards.
    final w0 = tester.getSize(find.text('Mine Court Alpha')).width;
    expect(w0, greaterThan(0));
    // Some decorated ancestor of the card's court text (the card itself) spans
    // the screen minus the gutters.
    final cardWidths = find
        .ancestor(
            of: find.text('Mine Court Alpha'),
            matching: find.byType(DecoratedBox))
        .evaluate()
        .map((e) => e.size!.width);
    expect(cardWidths, contains(360 - 2 * Spacing.gutter));
    // And the action button is inside it, not wider than the card.
    expect(tester.getSize(find.byType(FilledButton).first).width,
        lessThan(360 - 2 * Spacing.gutter));
    expect(tester.getTopLeft(find.text('Mine Court Alpha')).dy,
        lessThan(tester.getTopLeft(find.text('Joinable Court Beta')).dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets('open matches: empty tile shown and tap pushes OpenLobbyScreen',
      (tester) async {
    await _pump(tester, 'en', const OpenMatchesScreen(), withLobbies: false);
    final l = _l(tester, OpenMatchesScreen);
    final empty = find.text(l.openLobbiesEmpty);
    expect(empty, findsOneWidget);
    expect(find.text('Mine Court Alpha'), findsNothing);
    await tester.tap(empty);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(OpenLobbyScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final withLobbies in [true, false]) {
    for (final lang in _locales) {
      testWidgets(
          'open matches 360x740 real fonts: $lang ${withLobbies ? 'with' : 'without'} lobbies',
          (tester) async {
        await _pump(tester, lang, const OpenMatchesScreen(),
            withLobbies: withLobbies);
        final l = _l(tester, OpenMatchesScreen);
        expect(tester.takeException(), isNull);
        final title = find.text(l.openMatchesTitle);
        expect(title, findsOneWidget);
        if (withLobbies) {
          expect(find.text(l.lobbyManage), findsOneWidget);
          expect(find.text(l.join), findsOneWidget);
          final buttons = find.byType(FilledButton);
          expect(buttons, findsNWidgets(2));
          for (final b in [buttons.at(0), buttons.at(1)]) {
            expect(tester.getRect(b).right, lessThanOrEqualTo(360));
            expect(tester.getRect(b).left, greaterThanOrEqualTo(0));
          }
        } else {
          expect(find.text(l.openLobbiesEmpty), findsOneWidget);
        }
        if (lang == 'ar') {
          expect(Directionality.of(tester.element(title)), TextDirection.rtl);
          // Title sits at the start (right) edge in RTL.
          expect(tester.getRect(title).right, greaterThan(300));
        } else {
          expect(Directionality.of(tester.element(title)), TextDirection.ltr);
        }
      });
    }
  }

  testWidgets('Rakip Bul (MatchScreen) shows no lobbies any more',
      (tester) async {
    await _pump(tester, 'en', const MatchScreen(), withLobbies: true);
    final l = _l(tester, MatchScreen);
    expect(dataService.getLobbies(), hasLength(2));
    expect(find.text('Mine Court Alpha'), findsNothing);
    expect(find.text('Joinable Court Beta'), findsNothing);
    expect(find.text(l.openLobbiesEmpty), findsNothing);
    expect(find.text(l.lobbyManage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Rakip Bul with zero lobbies has no empty-lobby tile',
      (tester) async {
    await _pump(tester, 'en', const MatchScreen(), withLobbies: false);
    final l = _l(tester, MatchScreen);
    expect(find.text(l.openLobbiesEmpty), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final lang in _locales) {
    testWidgets('nav bar 360dp real fonts: $lang (full MainShell)',
        (tester) async {
      await _pumpShell(tester, lang, withLobbies: true);
      expect(find.byType(MainShell), findsOneWidget);
      final l = _l(tester, MainShell);
      expect(tester.takeException(), isNull);

      final labels = _navLabels();
      expect(labels, findsNWidgets(5));
      final expected = [
        l.navFindOpponent,
        l.navOpenMatches,
        l.navMessages,
        l.navNotifications,
        l.navProfile,
      ];
      const slot = 360 / 5;
      final latin =
          ['tr', 'en', 'de', 'fr', 'es', 'pt', 'it', 'ru'].contains(lang);
      for (var i = 0; i < 5; i++) {
        final f = labels.at(i);
        final t = tester.widget<Text>(f);
        expect(t.data, expected[i], reason: '$lang label $i');
        final rp = tester.renderObject<RenderParagraph>(f);
        final w = tester.getSize(f).width;
        expect(w, lessThanOrEqualTo(slot + 0.01),
            reason: '$lang "${t.data}" wider than slot');
        expect(tester.getSize(f).height, lessThan(20),
            reason: '$lang "${t.data}" wrapped');
        // The test font is Roboto; the app's real font, Plus Jakarta Sans, is
        // wider but unavailable offline, so the Latin/Cyrillic labels were
        // measured separately in it (they fit after the en/de shortening).
        // Roboto-only check: no label is truncated. ar/hi/zh/ja are fallback
        // fonts here, so they only get the one-line / inside-slot checks.
        if (latin) {
          expect(rp.didExceedMaxLines, isFalse,
              reason: '$lang "${t.data}" ellipsized');
        }
        final rtl = Directionality.of(tester.element(f)) == TextDirection.rtl;
        final s = rtl ? 4 - i : i;
        final r = tester.getRect(f);
        expect(r.left, greaterThanOrEqualTo(s * slot - 0.01),
            reason: '$lang "${t.data}" outside slot');
        expect(r.right, lessThanOrEqualTo((s + 1) * slot + 0.01),
            reason: '$lang "${t.data}" outside slot');
      }
      expect(tester.takeException(), isNull);
      await _unmount(tester);
    });
  }

  testWidgets('MainShell tab 1 shows Open Matches, FAB opens OpenLobbyScreen',
      (tester) async {
    await _pumpShell(tester, 'en', withLobbies: true);
    final l = _l(tester, MainShell);
    expect(find.text(l.createMatchFab), findsOneWidget);
    await tester.tap(find.text(l.navOpenMatches));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(l.openMatchesTitle), findsWidgets);
    expect(find.text('Mine Court Alpha'), findsOneWidget);
    await tester.tap(find.text(l.createMatchFab));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(OpenLobbyScreen), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('pushService.openTab = openMatchesTab selects Açık Maçlar',
      (tester) async {
    pushService.openTab.value = openMatchesTab;
    addTearDown(() => pushService.openTab.value = null);
    await _pumpShell(tester, 'en', withLobbies: true);
    expect(find.text('Mine Court Alpha'), findsOneWidget);
    expect(pushService.openTab.value, isNull);
    await _unmount(tester);
  });

  testWidgets(
      'legacy prefs [0,1,2,3]: tour only on Açık Maçlar; dismiss stores 4',
      (tester) async {
    await _pumpShell(tester, 'en',
        withLobbies: true, seen: ['0', '1', '2', '3']);
    final l = _l(tester, MainShell);
    final overlay = find.byType(OnboardingOverlay);

    Future<void> goTab(String label) async {
      await tester.tap(find.text(label).last);
      await tester.pump(const Duration(milliseconds: 300));
    }

    expect(overlay, findsNothing, reason: 'tab 0 seen');
    await goTab(l.navMessages);
    expect(overlay, findsNothing, reason: 'messages seen');
    await goTab(l.navNotifications);
    expect(overlay, findsNothing, reason: 'notifications seen');
    await goTab(l.navProfile);
    expect(overlay, findsNothing, reason: 'profile seen');

    await goTab(l.navOpenMatches);
    expect(overlay, findsOneWidget, reason: 'open matches tour is new');
    expect(find.text(l.onboardingOpenMatches1), findsOneWidget);
    expect(find.text(l.onboardingOpenMatches2), findsOneWidget);

    await tester.tapAt(const Offset(5, 5)); // scrim
    await tester.pump(const Duration(milliseconds: 300));
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(overlay, findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('onboarding_seen_v2'), contains('4'));
    await _unmount(tester);
  });

  testWidgets('fresh prefs: Rakip Bul tour first; each tab has own tour',
      (tester) async {
    await _pumpShell(tester, 'en', withLobbies: true, seen: []);
    expect(find.byType(OnboardingOverlay), findsOneWidget);
    final l = _l(tester, MainShell);
    expect(find.text(l.onboardingFind3), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets(
      'create open lobby from Rakip Bul: pops to shell, selects Açık Maçlar, snackbar',
      (tester) async {
    addTearDown(() => pushService.openTab.value = null);
    lobbyPosts.clear();
    await _pumpShell(tester, 'en', withLobbies: false);
    final l = _l(tester, MainShell);
    // Tab 0 FAB -> CreateGameScreen -> "publish open match" -> OpenLobbyScreen.
    await tester.tap(find.text(l.createMatchFab));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CreateGameScreen), findsOneWidget);
    await tester.tap(find.text(l.createGamePublishOpen));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(OpenLobbyScreen), findsOneWidget);

    final create = find.text(l.openLobbyCreateButton);
    await tester.ensureVisible(create);
    await tester.pump();
    // Disabled until date, time and court are chosen.
    expect(
        tester
            .widget<ButtonStyleButton>(find.ancestor(
                of: create,
                matching:
                    find.byWidgetPredicate((w) => w is ButtonStyleButton)))
            .onPressed,
        isNull);

    // Real pickers: initial date is tomorrow and time 10:00, so just confirm.
    await tester.tap(find.text(l.pickDate));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text(l.pickTime));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await _enterCourt(tester, 'Beşiktaş JK Tenis Kortları');

    await tester.ensureVisible(create);
    await tester.pump();
    await tester.tap(create);
    // The insert is a real async HTTP call on the fake client.
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 400));
    }

    expect(lobbyPosts, hasLength(1));
    final posted = jsonDecode(lobbyPosts.single.body) as Map<String, dynamic>;
    expect(posted['court'], 'Beşiktaş JK Tenis Kortları');
    expect(posted['creator_id'], _me);
    // All pushed routes are gone; the shell is back on Açık Maçlar.
    expect(find.byType(OpenLobbyScreen), findsNothing);
    expect(find.byType(CreateGameScreen), findsNothing);
    expect(find.byType(MainShell), findsOneWidget);
    expect(pushService.openTab.value, isNull, reason: 'consumed by the shell');
    expect(find.text(l.openMatchesTitle), findsWidgets);
    expect(find.text(l.openLobbiesEmpty), findsOneWidget,
        reason: 'tab 1 (OpenMatchesScreen) is the visible tab');
    expect(find.text(l.lobbyCreated), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });

  group('LobbyLinkScreen signed-in browse action', () {
    const id = 'c0000000-0000-4000-8000-000000000009';

    Future<void> pumpLink(WidgetTester tester) async {
      _lobbyRows = []; // no row -> "unavailable" -> browse action
      _phone(tester);
      final router = GoRouter(
        initialLocation: '${AppRoutes.lobby}/$id',
        routes: [
          GoRoute(
              path: AppRoutes.home,
              builder: (_, __) => const Scaffold(body: Text('HOME-STUB'))),
          GoRoute(
              path: '${AppRoutes.lobby}/:id',
              builder: (_, s) =>
                  LobbyLinkScreen(lobbyId: s.pathParameters['id']!)),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(CourtThemeProvider(
        child: MaterialApp.router(
          routerConfig: router,
          theme: _theme(),
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ));
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    testWidgets('browse sets openTab = openMatchesTab and goes home',
        (tester) async {
      addTearDown(() => pushService.openTab.value = null);
      pushService.openTab.value = null;
      await pumpLink(tester);
      final l = _l(tester, LobbyLinkScreen);
      expect(find.text(l.lobbyLinkUnavailable), findsOneWidget);
      await tester.tap(find.text(l.lobbyLinkBrowse));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(pushService.openTab.value, openMatchesTab);
      expect(find.text('HOME-STUB'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('close X goes home without selecting a tab', (tester) async {
      addTearDown(() => pushService.openTab.value = null);
      pushService.openTab.value = null;
      await pumpLink(tester);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(pushService.openTab.value, isNull);
      expect(find.text('HOME-STUB'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Open matches: split, filter, sort', () {
    String iso(DateTime d) => d.toUtc().toIso8601String();
    Map<String, dynamic> row(int n,
            {String creator = _other,
            String sport = 'Tenis',
            String level = 'Orta Seviye',
            DateTime? when,
            bool doubles = false,
            int accepted = 0}) =>
        {
          'id':
              'c0000000-0000-4000-8000-0000000001${n.toString().padLeft(2, '0')}',
          'creator_id': creator,
          'sport': sport,
          'skill_level': level,
          'date_time': when == null ? null : iso(when),
          'court': 'Court $n',
          'format': doubles ? 'doubles' : 'singles',
          'status': 'open',
          'accepted_count': accepted,
        };

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 12);
    DateTime inDays(int d) => now.add(Duration(days: d));

    // Court 1 mine; 2 today singles Başlangıç; 3 +3d doubles Padel
    // Her seviye; 4 +10d singles İleri; 5 null date singles Orta.
    List<Map<String, dynamic>> rows({bool mine = true, bool others = true}) => [
          if (mine) row(1, creator: _me, when: inDays(2)),
          if (others) ...[
            row(2, level: 'Başlangıç', when: today),
            row(3,
                sport: 'Padel',
                level: 'Her seviye',
                when: inDays(3),
                doubles: true),
            row(4, level: 'İleri Seviye', when: inDays(10)),
          ],
        ];

    Future<AppLocalizations> pumpTab(
        WidgetTester tester, List<Map<String, dynamic>> data,
        {String lang = 'en'}) async {
      await _pump(tester, lang, const OpenMatchesScreen(), withLobbies: false);
      _lobbyRows = data;
      await tester.runAsync(() => dataService.refreshLive());
      await tester.pump();
      await _settle(tester);
      return _l(tester, OpenMatchesScreen);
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

    // Each filter row has its own "All" pill: sport 0, date 1, level 2, format 3.
    Future<void> filter(WidgetTester tester, AppLocalizations l,
        List<(String, int)> taps) async {
      await tester.tap(find.text(l.filterTitle));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      for (final (t, at) in taps) {
        await tapSheet(tester, t, at: at);
      }
      await tapSheet(tester, l.apply);
      await _settle(tester);
    }

    void shown(List<int> yes, List<int> no) {
      for (final n in yes) {
        expect(find.text('Court $n'), findsOneWidget, reason: 'Court $n shown');
      }
      for (final n in no) {
        expect(find.text('Court $n'), findsNothing, reason: 'Court $n hidden');
      }
    }

    double y(WidgetTester t, int n) => t.getTopLeft(find.text('Court $n')).dy;

    bool pillActive(WidgetTester tester, String label) {
      final c = find.ancestor(
          of: find.text(label), matching: find.byType(AnimatedContainer));
      final deco =
          tester.widget<AnimatedContainer>(c.first).decoration as BoxDecoration;
      return deco.color ==
          CourtThemeProvider.of(tester.element(c.first)).accent;
    }

    testWidgets('split: 1 own + 3 others -> mine header above others header',
        (tester) async {
      final l = await pumpTab(tester, rows());
      expect(find.text(l.openMatchesMine), findsOneWidget);
      expect(find.text(l.openMatchesOthers), findsOneWidget);
      expect(find.text(l.filterTitle), findsOneWidget);
      expect(find.text(l.sort), findsOneWidget);
      final mineY = tester.getTopLeft(find.text(l.openMatchesMine)).dy;
      final othersY = tester.getTopLeft(find.text(l.openMatchesOthers)).dy;
      expect(mineY, lessThan(y(tester, 1)));
      expect(y(tester, 1), lessThan(othersY));
      expect(othersY, lessThan(y(tester, 2)));
      expect(find.text(l.lobbyManage), findsOneWidget);
      expect(find.text(l.openLobbiesEmpty), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('split: 0 own -> no mine header, others header + pills',
        (tester) async {
      final l = await pumpTab(tester, rows(mine: false));
      expect(find.text(l.openMatchesMine), findsNothing);
      expect(find.text(l.openMatchesOthers), findsOneWidget);
      expect(find.text(l.filterTitle), findsOneWidget);
      expect(find.text(l.sort), findsOneWidget);
      shown([2, 3, 4], []);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'split: only own -> others header with "no other matches", no pills',
        (tester) async {
      final l = await pumpTab(tester, rows(others: false));
      expect(find.text(l.openMatchesMine), findsOneWidget);
      // Always shown, so the tab doesn't read as "only my matches".
      expect(find.text(l.openMatchesOthers), findsOneWidget);
      expect(find.text(l.openMatchesNoOthers), findsOneWidget);
      expect(tester.getTopLeft(find.text(l.openMatchesMine)).dy,
          lessThan(tester.getTopLeft(find.text(l.openMatchesOthers)).dy));
      expect(find.text(l.filterTitle), findsNothing);
      expect(find.text(l.sort), findsNothing);
      expect(find.text(l.openMatchesNoFilterMatch), findsNothing);
      expect(find.text(l.openLobbiesEmpty), findsNothing);
      shown([1], []);
    });

    testWidgets('no matches at all -> only the create tile, no section headers',
        (tester) async {
      final l = await pumpTab(tester, const []);
      expect(find.text(l.openLobbiesEmpty), findsOneWidget);
      expect(find.text(l.openMatchesMine), findsNothing);
      expect(find.text(l.openMatchesOthers), findsNothing);
      expect(find.text(l.openMatchesNoOthers), findsNothing);
      expect(find.text(l.filterTitle), findsNothing);
    });

    testWidgets('others exist -> no "no other matches" line', (tester) async {
      final l = await pumpTab(tester, rows());
      expect(find.text(l.openMatchesNoOthers), findsNothing);
    });

    testWidgets('filter by sport, own section unaffected, pill turns active',
        (tester) async {
      final l = await pumpTab(tester, rows());
      expect(pillActive(tester, l.filterTitle), isFalse);
      await filter(tester, l, [(l.sportPadel, 0)]);
      shown([1, 3], [2, 4]); // own (Tenis) still shown under a Padel filter
      expect(find.text(l.openMatchesMine), findsOneWidget);
      expect(pillActive(tester, l.filterTitle), isTrue);
      expect(pillActive(tester, l.sort), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'filter by players wanted (players_needed, else the format rule)',
        (tester) async {
      final l = await pumpTab(tester, [
        ...rows(),
        // Padel lobby from the new form: 2 players besides the organiser.
        {
          ...row(6, sport: 'Padel', when: inDays(4), doubles: true),
          'players_needed': 2
        },
      ]);
      await filter(tester, l, [('3', 0)]);
      shown([1, 3], [2, 4, 6]); // court 3: doubles, no players_needed -> 3
      await filter(tester, l, [('1', 0)]);
      shown([1, 2, 4], [3, 6]);
      await filter(tester, l, [('2', 0)]);
      shown([1, 6], [2, 3, 4]);
      expect(find.text(l.lobbyPlayersWanted(2)), findsOneWidget);
    });

    testWidgets('filter by level keeps a "Her seviye" lobby visible',
        (tester) async {
      final l = await pumpTab(tester, rows());
      await filter(tester, l, [(l.skillBeginner, 0)]);
      // Court 3 is 'Her seviye' (Padel doubles): matches every level.
      shown([1, 2, 3], [4]);
      await filter(tester, l, [(l.skillAdvanced, 0)]);
      shown([1, 3, 4], [2]);
    });

    testWidgets(
        'date filter today / next 7 days; null date hidden, shown under All',
        (tester) async {
      final data = [...rows(), row(5, level: 'Orta Seviye', when: null)];
      final l = await pumpTab(tester, data);
      tester.view.physicalSize = const Size(360, 1600); // build every card
      await tester.pump();
      shown([1, 2, 3, 4, 5], []);
      await filter(tester, l, [(l.groupToday, 0)]);
      shown([1, 2], [3, 4, 5]);
      await filter(tester, l, [(l.openMatchesNext7Days, 0)]);
      shown([1, 2, 3], [4, 5]);
      await filter(tester, l, [(l.all, 1)]);
      shown([1, 2, 3, 4, 5], []);
      expect(pillActive(tester, l.filterTitle), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'sort: most spots puts doubles (3) before singles (1); soonest restores',
        (tester) async {
      final l = await pumpTab(tester, rows());
      expect(y(tester, 2), lessThan(y(tester, 3)));
      expect(y(tester, 3), lessThan(y(tester, 4)));

      await tester.tap(find.text(l.sort));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(inSheet(l.openMatchesSortMostSpots));
      await _settle(tester);
      expect(find.byType(BottomSheet), findsNothing, reason: 'closes on pick');
      expect(y(tester, 3), lessThan(y(tester, 2)));
      expect(y(tester, 2), lessThan(y(tester, 4)), reason: 'ties keep order');
      expect(pillActive(tester, l.sort), isTrue);

      await tester.tap(find.text(l.sort));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(inSheet(l.openMatchesSortSoonest));
      await _settle(tester);
      expect(y(tester, 2), lessThan(y(tester, 3)));
      expect(y(tester, 3), lessThan(y(tester, 4)));
      expect(pillActive(tester, l.sort), isFalse);
    });

    testWidgets('sort: accepted players reduce spots', (tester) async {
      final data = [
        row(2, doubles: true, accepted: 3, when: inDays(1)), // 0 left
        row(3, doubles: true, accepted: 1, when: inDays(2)), // 2 left
        row(4, when: inDays(3)), // 1 left
      ];
      final l = await pumpTab(tester, data);
      await tester.tap(find.text(l.sort));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(inSheet(l.openMatchesSortMostSpots));
      await _settle(tester);
      expect(y(tester, 3), lessThan(y(tester, 4)));
      expect(y(tester, 4), lessThan(y(tester, 2)));
    });

    testWidgets('filtered-empty shows message; Clear restores the list',
        (tester) async {
      final l = await pumpTab(tester, rows());
      await filter(tester, l, [(l.sportSquash, 0)]);
      expect(find.text(l.openMatchesNoFilterMatch), findsOneWidget);
      shown([1], [2, 3, 4]);
      expect(find.text(l.openMatchesOthers), findsOneWidget);
      expect(find.text(l.filterTitle), findsOneWidget, reason: 'pills stay');
      await tester.tap(find.text(l.clear));
      await _settle(tester);
      expect(find.text(l.openMatchesNoFilterMatch), findsNothing);
      shown([1, 2, 3, 4], []);
      expect(pillActive(tester, l.filterTitle), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('filter sheet: Clear inside the sheet resets selections',
        (tester) async {
      final l = await pumpTab(tester, rows());
      await filter(tester, l, [(l.sportPadel, 0)]);
      shown([], [2, 4]);
      await tester.tap(find.text(l.filterTitle));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tapSheet(tester, l.clear);
      await tapSheet(tester, l.apply);
      await _settle(tester);
      shown([1, 2, 3, 4], []);
    });

    for (final lang in _locales) {
      testWidgets(
          '360x740 real fonts: both sections, pills, filter + sort sheets: $lang',
          (tester) async {
        final l = await pumpTab(tester, rows(), lang: lang);
        expect(tester.takeException(), isNull);
        final mine = find.text(l.openMatchesMine);
        final others = find.text(l.openMatchesOthers);
        expect(mine, findsOneWidget);
        expect(others, findsOneWidget);
        for (final p in [find.text(l.filterTitle), find.text(l.sort)]) {
          expect(p, findsOneWidget);
          final r = tester.getRect(p);
          expect(r.left, greaterThanOrEqualTo(0));
          expect(r.right, lessThanOrEqualTo(360));
          final rp = tester.renderObject<RenderParagraph>(p);
          expect(rp.didExceedMaxLines, isFalse,
              reason: '$lang pill ellipsized');
        }
        final rtl = lang == 'ar';
        expect(Directionality.of(tester.element(mine)),
            rtl ? TextDirection.rtl : TextDirection.ltr);
        if (rtl) {
          expect(tester.getRect(mine).right, greaterThan(300));
          expect(tester.getRect(find.text(l.filterTitle)).center.dx,
              greaterThan(tester.getRect(find.text(l.sort)).center.dx),
              reason: 'Filtrele pill is first = rightmost in RTL');
        }

        await tester.tap(find.text(l.filterTitle));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(BottomSheet), findsOneWidget);
        expect(tester.takeException(), isNull);
        final sheet = tester.getRect(find.byType(BottomSheet));
        expect(sheet.left, greaterThanOrEqualTo(0));
        expect(sheet.right, lessThanOrEqualTo(360));
        for (final t in tester
            .widgetList<Text>(find.descendant(
                of: find.byType(BottomSheet), matching: find.byType(Text)))
            .toList()) {
          expect(t.data, isNotNull);
        }
        for (final e in find
            .descendant(
                of: find.byType(BottomSheet), matching: find.byType(Text))
            .evaluate()) {
          final box = e.renderObject as RenderBox;
          if (!box.attached) continue;
          // Scrolled-off rows may be outside the viewport vertically only.
          final left = box.localToGlobal(Offset.zero).dx;
          expect(left, greaterThanOrEqualTo(-0.01),
              reason: '$lang sheet text left');
          expect(left + box.size.width, lessThanOrEqualTo(360.01),
              reason: '$lang sheet text overflows right');
        }
        await tapSheet(tester, l.apply);
        await _settle(tester);

        await tester.tap(find.text(l.sort));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(BottomSheet), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('OpenLobbyScreen players-needed chips', () {
    // Selected chips are filled with the accent colour.
    bool selected(WidgetTester tester, String label) {
      final c = find.ancestor(
          of: find.text(label, skipOffstage: false),
          matching: find.byType(AnimatedContainer));
      final deco =
          tester.widget<AnimatedContainer>(c.first).decoration as BoxDecoration;
      return deco.color == RallyColors.accent;
    }

    Future<AppLocalizations> pumpForm(WidgetTester tester,
        {String lang = 'en'}) async {
      lobbyPosts.clear();
      _phone(tester);
      await tester.pumpWidget(_app(lang, const OpenLobbyScreen()));
      await _settle(tester);
      return _l(tester, OpenLobbyScreen);
    }

    Future<void> tapChip(WidgetTester tester, String text) async {
      final f = find.text(text);
      await tester.ensureVisible(f.first);
      await tester.pump();
      await tester.tap(f.first);
      await tester.pump(const Duration(milliseconds: 300));
    }

    // Players chips share the labels '1','2','3' with nothing else on screen.
    void expectPlayers(WidgetTester tester, int n) {
      for (final i in [1, 2, 3]) {
        expect(selected(tester, '$i'), i == n, reason: 'chip $i, wanted $n');
      }
    }

    testWidgets('default follows sport and resets on sport change',
        (tester) async {
      final l = await pumpForm(tester);
      expect(find.text(l.openLobbyPlayersNeeded), findsOneWidget);
      expect(find.text(l.formatSingles), findsNothing);
      expect(find.text(l.formatDoubles), findsNothing);
      expectPlayers(tester, 1);
      await tapChip(tester, l.sportPadel);
      expectPlayers(tester, 3);
      await tapChip(tester, '2');
      expectPlayers(tester, 2);
      await tapChip(tester, l.sportTennis);
      expectPlayers(tester, 1);
      await tapChip(tester, l.sportBadminton);
      expectPlayers(tester, 1);
      await tapChip(tester, l.sportPadel);
      expectPlayers(tester, 3);
      await tapChip(tester, l.sportSquash);
      expectPlayers(tester, 1);
      expect(tester.takeException(), isNull);
    });

    Future<Map<String, dynamic>> submit(WidgetTester tester,
        {String? sport, String? players}) async {
      final l = await pumpForm(tester);
      if (sport != null) await tapChip(tester, sport);
      if (players != null) await tapChip(tester, players);
      await tester.tap(find.text(l.pickDate));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('OK'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text(l.pickTime));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('OK'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await _enterCourt(tester, 'Beşiktaş JK Tenis Kortları');
      final create = find.text(l.openLobbyCreateButton);
      await tester.ensureVisible(create);
      await tester.pump();
      await tester.tap(create);
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(lobbyPosts, hasLength(1));
      return jsonDecode(lobbyPosts.single.body) as Map<String, dynamic>;
    }

    testWidgets('submit Padel with 2 -> players_needed 2, doubles',
        (tester) async {
      addTearDown(() => pushService.openTab.value = null);
      final body = await submit(tester, sport: 'Padel', players: '2');
      expect(body['sport'], 'Padel');
      expect(body['players_needed'], 2);
      expect(body['format'], 'doubles');
      expect(tester.takeException(), isNull);
    });

    testWidgets('submit Padel default -> 3 doubles', (tester) async {
      addTearDown(() => pushService.openTab.value = null);
      final body = await submit(tester, sport: 'Padel');
      expect(body['players_needed'], 3);
      expect(body['format'], 'doubles');
    });

    testWidgets('submit Tenis default -> players_needed 1, singles',
        (tester) async {
      addTearDown(() => pushService.openTab.value = null);
      final body = await submit(tester);
      expect(body['sport'], 'Tenis');
      expect(body['players_needed'], 1);
      expect(body['format'], 'singles');
    });

    testWidgets('submit Tenis with 3 -> doubles', (tester) async {
      addTearDown(() => pushService.openTab.value = null);
      final body = await submit(tester, players: '3');
      expect(body['players_needed'], 3);
      expect(body['format'], 'doubles');
    });

    for (final lang in _locales) {
      testWidgets('360x740 real fonts: form, $lang', (tester) async {
        final l = await pumpForm(tester, lang: lang);
        expect(tester.takeException(), isNull);
        final label = find.text(l.openLobbyPlayersNeeded);
        expect(label, findsOneWidget);
        final rp = tester.renderObject<RenderParagraph>(label);
        expect(rp.didExceedMaxLines, isFalse);
        final r = tester.getRect(label);
        expect(r.left, greaterThanOrEqualTo(0));
        expect(r.right, lessThanOrEqualTo(360.01),
            reason: '$lang label overflows');
        final rtl = lang == 'ar';
        expect(Directionality.of(tester.element(label)),
            rtl ? TextDirection.rtl : TextDirection.ltr);
        if (rtl) expect(r.right, greaterThan(300));
        for (final n in ['1', '2', '3']) {
          final c = tester.getRect(find.text(n));
          expect(c.left, greaterThanOrEqualTo(0));
          expect(c.right, lessThanOrEqualTo(360.01));
        }
        // Chips are tappable in every locale.
        await tapChip(tester, '2');
        expect(selected(tester, '2'), isTrue);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('lobbyPlayersWanted on manage sheet and invite card', () {
    testWidgets('manage sheet shows players wanted (players_needed 2)',
        (tester) async {
      final rows = _lobbies();
      rows[0]['players_needed'] = 2;
      rows[0]['format'] = 'doubles';
      _lobbyRows = rows;
      _playerCount = 30;
      _phone(tester);
      await tester.runAsync(() => dataService.refreshLive());
      await tester.pumpWidget(_app('en', const OpenMatchesScreen()));
      await _settle(tester);
      final l = _l(tester, OpenMatchesScreen);
      expect(find.text(l.lobbyPlayersWanted(2)), findsWidgets);
      await tester.tap(find.text(l.lobbyManage));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text(l.lobbyManageTitle), findsOneWidget);
      expect(find.textContaining(l.lobbyPlayersWanted(2)), findsWidgets);
      expect(
          find.descendant(
              of: find.byType(BottomSheet),
              matching: find.textContaining(l.lobbyPlayersWanted(2))),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final c in [
      (null, 'singles', 1),
      (null, 'doubles', 3),
      (2, 'singles', 2)
    ]) {
      testWidgets(
          'invite card: players_needed ${c.$1} format ${c.$2} -> ${c.$3}',
          (tester) async {
        _phone(tester);
        final lobby = Lobby.fromJson({
          'id': 'c0000000-0000-4000-8000-000000000001',
          'creator_id': _other,
          'sport': 'Padel',
          'skill_level': 'Orta',
          'date_time': DateTime.now()
              .toUtc()
              .add(const Duration(days: 2))
              .toIso8601String(),
          'court': 'Court X',
          'format': c.$2,
          'players_needed': c.$1,
          'status': 'open',
        });
        await tester.pumpWidget(_app(
            'en',
            Scaffold(
                body: SingleChildScrollView(
                    child: LobbyInviteCard(lobby: lobby)))));
        await tester.pump(const Duration(milliseconds: 300));
        final l = _l(tester, LobbyInviteCard);
        expect(lobby.capacity, c.$3);
        expect(find.text(l.lobbyPlayersWanted(c.$3)), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}

/// Types [name] into the court field.
Future<void> _enterCourt(WidgetTester tester, String name) async {
  final field = find.descendant(
      of: find.byType(CourtField), matching: find.byType(TextField));
  await tester.ensureVisible(field);
  await tester.pump();
  await tester.enterText(field, name);
  await tester.pump(const Duration(milliseconds: 300));
}
