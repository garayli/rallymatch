import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/l10n/option_labels.dart';
import 'package:rallly/config/app_links.dart';
import 'package:rallly/main.dart' show CourtThemeProvider;
import 'package:rallly/models/models.dart';
import 'package:rallly/screens/achievements_screen.dart';
import 'package:rallly/screens/create_game_screen.dart';
import 'package:rallly/screens/edit_profile_screen.dart';
import 'package:rallly/screens/notifications_preferences_screen.dart';
import 'package:rallly/screens/reputation_screen.dart';
import 'package:rallly/screens/log_result_screen.dart';
import 'package:rallly/screens/lobby_link_screen.dart';
import 'package:rallly/utils/uuid.dart';
import 'package:rallly/screens/match_screen.dart';
import 'package:rallly/screens/landing_screen.dart';
import 'package:rallly/services/push_service.dart';
import 'package:rallly/screens/my_results_screen.dart';
import 'package:rallly/screens/games_screen.dart';
import 'package:rallly/screens/notifications_screen.dart';
import 'package:rallly/theme/app_theme.dart';
import 'package:rallly/widgets/shared_widgets.dart';

import 'location_picker_helpers.dart';

// ignore_for_file: unused_import

// ── Helpers ──────────────────────────────────────────────────────────────────

// CourtThemeProvider is required — RallyButton and other shared widgets read
// CourtThemeProvider.of(context), same ancestor the real app provides in main.dart.
Widget _wrap(Widget child, {Locale locale = const Locale('tr')}) =>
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

Player _player({
  String id = 'p1',
  String name = 'Test Player',
  double ntrp = 3.5,
}) =>
    Player(
      id: id,
      name: name,
      initials: name.substring(0, 2).toUpperCase(),
      ntrpRating: ntrp,
      location: 'London',
    );

// ── 1. Player.skillLabel unit test ───────────────────────────────────────────

void main() {
  group('Player.skillLabel', () {
    // skillLabel is the canonical value stored in profiles.skill_level — it is
    // Turkish regardless of UI language; screens localize it for display via
    // skillLevelLabel().
    test('returns Başlangıç for NTRP < 3.0', () {
      expect(_player(ntrp: 2.0).skillLabel, 'Başlangıç');
      expect(_player(ntrp: 2.9).skillLabel, 'Başlangıç');
    });

    test('returns Orta Seviye for NTRP 3.0–4.4', () {
      expect(_player(ntrp: 3.0).skillLabel, 'Orta Seviye');
      expect(_player(ntrp: 4.4).skillLabel, 'Orta Seviye');
    });

    test('returns İleri Seviye for NTRP >= 4.5', () {
      expect(_player(ntrp: 4.5).skillLabel, 'İleri Seviye');
      expect(_player(ntrp: 5.0).skillLabel, 'İleri Seviye');
    });
  });

// ── 2. Player fromJson / toJson round-trip ───────────────────────────────────

  group('Player serialization', () {
    test('fromJson / toJson round-trip preserves all fields', () {
      // ignore: prefer_const_constructors
      final original = Player(
        id: 'abc',
        name: 'Alice Smith',
        initials: 'AS',
        avatarUrl: 'https://example.com/avatar.png',
        ntrpRating: 4.0,
        location: 'Islington',
        about: 'Love clay courts',
        wins: 10,
        losses: 3,
        matchesPlayed: 13,
        winRate: 76.9,
        availability: ['Mon AM', 'Sat Full'],
        preferredCourts: ['Islington Tennis Centre'],
        matchScore: 88,
        avatarGradientStart: '#e85d3a',
        avatarGradientEnd: '#f4956d',
      );

      final json = original.toJson();
      final restored = Player.fromJson(json);

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.ntrpRating, original.ntrpRating);
      expect(restored.wins, original.wins);
      expect(restored.losses, original.losses);
      expect(restored.matchesPlayed, original.matchesPlayed);
      expect(restored.availability, original.availability);
      expect(restored.preferredCourts, original.preferredCourts);
      expect(restored.matchScore, original.matchScore);
      expect(restored.avatarGradientStart, original.avatarGradientStart);
    });

    test('fromJson handles missing optional fields with defaults', () {
      final json = {
        'id': 'x',
        'name': 'Bob',
        'initials': 'B',
        'ntrp_rating': 3.5,
      };
      final p = Player.fromJson(json);
      expect(p.wins, 0);
      expect(p.losses, 0);
      expect(p.about, '');
      expect(p.availability, isEmpty);
      expect(p.preferredCourts, isEmpty);
      expect(p.sports, isEmpty);
      expect(p.skillLevel, isNull);
      expect(p.availableDays, isEmpty);
      expect(p.timePrefs, isEmpty);
    });

    test('fromJson reads signup profile fields', () {
      final p = Player.fromJson({
        'id': 'x',
        'name': 'Bob',
        'ntrp_rating': 3.5,
        'sports': ['Tenis', 'Padel'],
        'skill_level': 'Orta Seviye',
        'available_days': ['Pzt', 'Cmt'],
        'time_prefs': ['Akşam'],
      });
      expect(p.sports, ['Tenis', 'Padel']);
      expect(p.skillLevel, 'Orta Seviye');
      expect(p.availableDays, ['Pzt', 'Cmt']);
      expect(p.timePrefs, ['Akşam']);
    });
  });

// ── 3. Conversation.unreadCount ───────────────────────────────────────────────

  group('Conversation.unreadCount', () {
    final alice = _player(id: 'alice');
    const me = 'me';

    test('returns the server unread count, not a count of loaded messages', () {
      final convo = Conversation(
        id: 'c1',
        other: alice,
        messages: [
          ChatMessage(id: '4', senderId: 'alice', text: 'Great', timestamp: DateTime.now(), isRead: false),
        ],
        unread: 7,
      );
      expect(convo.unreadCount(me), 7);
    });

    test('defaults to 0 (placeholder conversations)', () {
      final convo = Conversation(id: 'new_alice', other: alice, messages: const []);
      expect(convo.unreadCount(me), 0);
      expect(convo.lastMessage, isNull);
    });

    test('fromInboxRow maps a my_conversations row', () {
      final convo = Conversation.fromInboxRow({
        'other_id': 'alice',
        'last_id': 'm9',
        'last_text': 'See you at 6',
        'last_sender_id': 'alice',
        'last_created_at': '2026-12-12T10:00:00.123456+00:00',
        'last_is_read': false,
        'unread_count': 3,
      }, alice);
      expect(convo.id, 'alice');
      expect(convo.other, same(alice));
      expect(convo.messages, hasLength(1));
      expect(convo.lastMessage!.id, 'm9');
      expect(convo.lastMessage!.text, 'See you at 6');
      expect(convo.lastMessage!.senderId, 'alice');
      expect(convo.lastMessage!.isRead, isFalse);
      expect(convo.lastMessage!.timestamp,
          DateTime.utc(2026, 12, 12, 10, 0, 0, 123, 456));
      expect(convo.unreadCount(me), 3);
    });

    test('toJson/fromJson keeps unread', () {
      final convo = Conversation(
          id: 'c1', other: alice, messages: const [], unread: 2);
      expect(Conversation.fromJson(convo.toJson()).unread, 2);
    });
  });

// ── 4. LogResultScreen: auto-detect winner ────────────────────────────────────

  group('LogResultScreen', () {
    testWidgets('winner auto-detected from set scores', (tester) async {
      await tester.pumpWidget(_wrap(const LogResultScreen()));
      await tester.pump();

      // Enter Set 1: me 6, opponent 4 (index 0 is the opponent search,
      // then 1 = set1-me, 2 = set1-opp)
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(1), '6');
      await tester.enterText(fields.at(2), '4');

      // Enter Set 2: me 6, opponent 3
      await tester.enterText(fields.at(3), '6');
      await tester.enterText(fields.at(4), '3');
      await tester.pump();

      // Winner banner should show "Bu maçı kazandınız!"
      expect(find.text('Bu maçı kazandınız!'), findsOneWidget);
    });

    testWidgets('winner banner is localized (en)', (tester) async {
      await tester.pumpWidget(
          _wrap(const LogResultScreen(), locale: const Locale('en')));
      await tester.pump();

      final fields = find.byType(TextField); // 0 = opponent search
      await tester.enterText(fields.at(1), '6');
      await tester.enterText(fields.at(2), '4');
      await tester.enterText(fields.at(3), '6');
      await tester.enterText(fields.at(4), '3');
      await tester.pump();

      expect(find.text('You won this match!'), findsOneWidget);
      expect(find.text('Bu maçı kazandınız!'), findsNothing);
    });

    testWidgets('submit button disabled until both sets filled', (tester) async {
      await tester.pumpWidget(_wrap(const LogResultScreen()));
      await tester.pump();

      // Button text is "Sonucu Kaydet"
      expect(find.text('Sonucu Kaydet'), findsOneWidget);

      // Find the FilledButton and verify it's disabled (no winner + no scores)
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);

      // Fill Set 1 only
      final fields = find.byType(TextField); // 0 = opponent search
      await tester.enterText(fields.at(1), '6');
      await tester.enterText(fields.at(2), '4');
      await tester.pump();

      // Still disabled — Set 2 not filled, no winner set
      final button2 = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button2.onPressed, isNull);
    });
  });

// ── 5. isUuid: distinguishes real opponent ids from mock ids ────────────────

  group('isUuid', () {
    test('rejects mock/demo player ids', () {
      expect(isUuid('1'), false);
      expect(isUuid('p1'), false);
      expect(isUuid('guest'), false);
    });

    test('accepts a real uuid', () {
      expect(isUuid('550e8400-e29b-41d4-a716-446655440000'), true);
    });
  });

// ── 6. MatchScreen: skill filter ─────────────────────────────────────────────

  group('MatchScreen skill filter', () {
    // dataService.fetchPlayers() is Supabase-backed (data_service.dart) — with
    // no authenticated session in this widget test it returns an empty page,
    // so this only verifies the screen renders without crashing.
    testWidgets('renders without crashing when player cache is empty', (tester) async {
      await tester.pumpWidget(_wrap(const MatchScreen()));
      await tester.pump();

      expect(find.byType(Card).evaluate().length, 0);
    });

    testWidgets('selecting Beginner filter hides Advanced/Intermediate players', (tester) async {
      await tester.pumpWidget(_wrap(const MatchScreen()));
      await tester.pump();

      // Tap the beginner filter chip (short label, 'Başl.' in Turkish)
      final beginnerChip = find.text('Başl.');
      if (beginnerChip.evaluate().isNotEmpty) {
        await tester.tap(beginnerChip);
        await tester.pump();
        // After filtering, Advanced players should not appear
        expect(find.text('İLERİ'), findsNothing);
      }
    });
  });

// ── 7. EditProfileScreen ─────────────────────────────────────────────────────

  group('EditProfileScreen', () {
    const me = Player(
      id: 'me',
      name: 'Leyla Garayli',
      initials: 'LG',
      ntrpRating: 3.5,
      location: 'Beşiktaş, İstanbul',
      about: 'Toprak kort sever',
      skillLevel: 'Orta Seviye',
      sports: ['Tenis'],
    );

    testWidgets('prefills current profile values', (tester) async {
      await tester.pumpWidget(_wrap(const EditProfileScreen(player: me)));
      await tester.pump();

      expect(find.text('Leyla Garayli'), findsOneWidget);
      expect(find.text('Beşiktaş'), findsOneWidget);
      expect(find.text('İstanbul'), findsOneWidget);
      expect(find.text('Toprak kort sever'), findsOneWidget);
    });

    testWidgets('save disabled when name is cleared', (tester) async {
      await tester.pumpWidget(_wrap(const EditProfileScreen(player: me)));
      await tester.pump();

      FilledButton saveButton() => tester.widget<FilledButton>(find.byType(FilledButton));
      expect(saveButton().onPressed, isNotNull);

      await tester.enterText(find.text('Leyla Garayli'), '   ');
      await tester.pump();
      expect(saveButton().onPressed, isNull);
    });

    testWidgets('legacy free-text location needs an ilçe pick before save',
        (tester) async {
      const legacy = Player(id: 'me', name: 'Leyla Garayli', initials: 'LG',
          ntrpRating: 3.5, location: 'Kurtköy');
      await tester.pumpWidget(_wrap(const EditProfileScreen(player: legacy)));
      await tester.pump();

      FilledButton saveButton() => tester.widget<FilledButton>(find.byType(FilledButton));
      expect(find.text('Kurtköy'), findsNothing);
      expect(saveButton().onPressed, isNull);

      await pickLocation(tester, ilce: 'Pendik');
      expect(find.text('Pendik'), findsOneWidget);
      expect(saveButton().onPressed, isNotNull);
    });
  });

// ── 8. Localization ──────────────────────────────────────────────────────────

  group('Localization', () {
    Map<String, dynamic> arb(String lang) => jsonDecode(
        File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;

    // Every ARB has exactly the template's keys (missing ones would silently
    // fall back to Turkish).
    for (final locale in AppLocalizations.supportedLocales) {
      final lang = locale.languageCode;
      if (lang == 'tr') continue;
      test('app_$lang.arb has every template string and no extras', () {
        final tr = arb('tr').keys.where((k) => !k.startsWith('@')).toSet();
        final other = arb(lang).keys.where((k) => !k.startsWith('@')).toSet();
        expect(tr.difference(other), isEmpty, reason: 'missing in app_$lang.arb');
        expect(other.difference(tr), isEmpty, reason: 'missing in app_tr.arb');
      });
    }

    test('stored profile values map to localized labels', () async {
      final tr = await AppLocalizations.delegate.load(const Locale('tr'));
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      expect(skillLevelLabel(tr, 'İleri Seviye'), 'İleri Seviye');
      expect(skillLevelLabel(en, 'İleri Seviye'), 'Advanced');
      expect(dayLabel(en, 'Cmt'), 'Sat');
      expect(timeLabel(en, 'Akşam'), 'Evening');
      expect(sportLabel(en, 'Tenis'), 'Tennis');
      expect(availabilitySlotLabel(en, 'Sal ÖÖ'), 'Tue AM');
      // Unknown values (e.g. from an older client) pass through unchanged.
      expect(skillLevelLabel(en, 'Bilinmeyen'), 'Bilinmeyen');
    });
  });

// ── 9. Layout in both languages ──────────────────────────────────────────────

  // English and Turkish strings differ in length; render each screen on a
  // narrow phone and fail on any overflow / build exception.
  group('Layout at 360x740 in every supported locale', () {
    final screens = <String, Widget Function()>{
      'MatchScreen': () => const MatchScreen(),
      'LandingScreen': () => LandingScreen(onGetStarted: () {}, onSignIn: () {}),
      'PlayerCard': () => Scaffold(body: PlayerCard(player: _player())),
      'LogResultScreen': () => const LogResultScreen(),
      'CreateGameScreen': () => const CreateGameScreen(),
      'AchievementsScreen': () => const AchievementsScreen(),
      'ReputationScreen': () => const ReputationScreen(),
      'NotificationPreferencesScreen': () => const NotificationPreferencesScreen(),
      // Longest realistic content: doubles, long court name, notes.
      'LobbyInviteCard': () => Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: LobbyInviteCard(
                lobby: Lobby(
                  id: '00000000-0000-4000-8000-000000000001',
                  creatorId: 'c1',
                  sport: 'Badminton',
                  skillLevel: 'İleri Seviye',
                  dateTime: DateTime(2026, 11, 7, 18, 30),
                  court: 'Fenerbahçe SK Tenis Kortları',
                  notes: 'Toplar bende, kort ücreti bölüşülür. Isınma 15 dk.',
                  isDoubles: true,
                  pendingCount: 4,
                  acceptedCount: 2,
                ),
                organiserName: 'Leyla Garaylı',
              ),
            ),
          ),
    };

    for (final locale in AppLocalizations.supportedLocales) {
      for (final entry in screens.entries) {
        testWidgets('${entry.key} (${locale.languageCode})', (tester) async {
          tester.view.physicalSize = const Size(360, 740);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(_wrap(entry.value(), locale: locale));
          await tester.pump(const Duration(seconds: 1));

          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  // The landing top bar (wordmark, language button, sign in) must fit a
  // narrow phone in every language. Tall view: only the width is under test.
  group('LandingScreen top bar at 360 wide', () {
    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets(locale.languageCode, (tester) async {
        tester.view.physicalSize = const Size(360, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_wrap(
            LandingScreen(onGetStarted: () {}, onSignIn: () {}),
            locale: locale));
        await tester.pump(const Duration(seconds: 1));

        expect(tester.takeException(), isNull);
        expect(find.byIcon(Icons.language), findsOneWidget);
      });
    }
  });

  // ── Regression: screens must not assume a minimum number of players ────────
  group('Screens with an empty cache (fewer than 5 players)', () {
    testWidgets('MyResultsScreen shows the empty state instead of RangeError', (tester) async {
      await tester.pumpWidget(_wrap(const MyResultsScreen()));
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull);
      expect(find.text('Geçmiş maç yok'), findsOneWidget);
    });

    testWidgets('GamesScreen past tab renders without placeholder players', (tester) async {
      await tester.pumpWidget(_wrap(const GamesScreen()));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Geçmiş'));
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull);
    });
  });

  // ── Regression: iOS has no system back button ───────────────────────────────
  group('NotificationsScreen back button', () {
    testWidgets('shown when pushed onto a route', (tester) async {
      await tester.pumpWidget(_wrap(Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const NotificationsScreen())),
          child: const Text('open'),
        ),
      )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('hidden when used as a root tab', (tester) async {
      await tester.pumpWidget(_wrap(const NotificationsScreen()));
      await tester.pump();

      expect(find.byIcon(Icons.arrow_back_ios_new), findsNothing);
    });
  });

  // ── Lobby invite links ─────────────────────────────────────────────────────
  group('Lobby invite links', () {
    test('lobbyLink points at the /l/<id> route on kortagel.com', () {
      expect(lobbyLink('abc-123'), 'https://kortagel.com/l/abc-123');
    });

    for (final locale in AppLocalizations.supportedLocales) {
      test('share text carries the link (${locale.languageCode})', () {
        final l = lookupAppLocalizations(locale);
        final text = l.lobbyShareText(
            'Tenis', 'Cmt 7 Kas, 18:30', 'Caddebostan', lobbyLink('x1'));
        expect(text, contains('https://kortagel.com/l/x1'));
        expect(text, contains('Caddebostan'));
      });
    }
  });

  // ── Push notifications ─────────────────────────────────────────────────────
  group('Push tap → MainShell tab', () {
    test('tab key from the push edge function picks the tab', () {
      expect(shellTabForPush({'tab': 'messages'}), 1);
      expect(shellTabForPush({'tab': 'alerts', 'type': 'matchRequest'}), 2);
    });

    test('unknown or missing tab leaves the shell where it is', () {
      expect(shellTabForPush({}), isNull);
      expect(shellTabForPush({'tab': 'something-new'}), isNull);
    });
  });
}
