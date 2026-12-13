import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/l10n/data_error_message.dart';
import 'package:rallly/main.dart' show CourtThemeProvider;
import 'package:rallly/models/models.dart';
import 'package:rallly/screens/messages_screen.dart';
import 'package:rallly/screens/player_profile_screen.dart';
import 'package:rallly/screens/privacy_settings_screen.dart';
import 'package:rallly/services/data_service.dart';
import 'package:rallly/theme/app_theme.dart';
import 'package:rallly/widgets/block_user.dart';
import 'package:rallly/widgets/shared_widgets.dart' show RallyButton;
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

/// Roboto from the Flutter SDK instead of the Ahem test font, so the 360dp
/// checks below track real text widths (see landing_overflow_test.dart).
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

Widget _app(Widget home, {String lang = 'tr'}) => CourtThemeProvider(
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

const _id = '11111111-2222-4333-8444-555555555555';
const _id2 = '66666666-7777-4888-9999-000000000000';

Player _player({String id = _id, String name = 'Ayşe Yılmaz'}) =>
    Player(id: id, name: name, initials: 'AY', ntrpRating: 3.5, location: '');

/// A long name, to push the layouts at 360dp.
const _longName = 'Maximiliane Konstantinopoulou-Schwarzenberger';

void main() {
  setUpAll(_loadFonts);

  test('the blocks table stays off until the migration has run', () {
    // Flip together with docs/migrations/2026-12-13_blocks.sql.
    expect(kBlocksTable, isFalse);
  });

  test('with the flag off, DataService sends no blocks query', () async {
    // Supabase isn't initialized in tests, so any query would throw.
    await dataService.blockUser(_id);
    await dataService.unblockUser(_id);
    expect(await dataService.getBlockedUsers(), isEmpty);
    expect(dataService.isBlockedByMe(_id), isFalse);
  });

  group('blocked error mapping', () {
    test("the guard trigger's exception becomes DataError.blocked", () {
      const e = PostgrestException(message: 'user_blocked', code: 'P0001');
      expect(blockedErrorOf(e)?.error, DataError.blocked);
      const inDetails =
          PostgrestException(message: 'error', details: 'user_blocked');
      expect(blockedErrorOf(inDetails)?.error, DataError.blocked);
    });

    test('other errors are left alone', () {
      expect(blockedErrorOf(const PostgrestException(message: 'lobby_full')),
          isNull);
      expect(blockedErrorOf(Exception('user_blocked')), isNull);
    });

    test('every language has a neutral blocked message', () async {
      for (final locale in AppLocalizations.supportedLocales) {
        final l = await AppLocalizations.delegate.load(locale);
        final text =
            dataErrorMessage(l, const DataException(DataError.blocked));
        expect(text, l.errorBlocked);
        expect(text, isNot(l.errorUnknown), reason: '$locale');
        // The blocked side must not be told they were blocked.
        expect(text.contains(l.blockUser), isFalse, reason: '$locale: $text');
      }
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      expect(en.errorBlocked.toLowerCase(), isNot(contains('block')));
    });
  });

  group('block menu', () {
    testWidgets('Block asks first, then calls blockUser', (tester) async {
      final blocked = <String>[];
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(_app(
        Scaffold(
          appBar: AppBar(actions: [
            BlockMenuButton(
              player: _player(),
              enabled: true,
              isBlocked: (_) => false,
              block: (id) async => blocked.add(id),
              unblock: (_) async => fail('unblock'),
            ),
          ]),
        ),
        lang: 'en',
      ));
      await tester.pumpAndSettle();

      // Cancel: nothing happens.
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.blockUser));
      await tester.pumpAndSettle();
      expect(find.text(l.blockConfirmTitle('Ayşe Yılmaz')), findsOneWidget);
      expect(find.text(l.blockConfirmBody), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(blocked, isEmpty);

      // Confirm: blocked, with a floating confirmation.
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.blockUser));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(AlertDialog), matching: find.text(l.blockUser)));
      await tester.pumpAndSettle();
      expect(blocked, [_id]);
      expect(find.text(l.blockedToast('Ayşe Yılmaz')), findsOneWidget);
      expect(tester.widget<SnackBar>(find.byType(SnackBar)).behavior,
          SnackBarBehavior.floating);
    });

    testWidgets('an already blocked player gets Unblock, no dialog',
        (tester) async {
      final unblocked = <String>[];
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(_app(
        Scaffold(
          appBar: AppBar(actions: [
            BlockMenuButton(
              player: _player(),
              enabled: true,
              isBlocked: (_) => true,
              block: (_) async => fail('block'),
              unblock: (id) async => unblocked.add(id),
            ),
          ]),
        ),
        lang: 'en',
      ));
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      expect(find.text(l.blockUser), findsNothing);
      await tester.tap(find.text(l.unblockUser));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(unblocked, [_id]);
    });

    testWidgets('a failed block shows the error, floating', (tester) async {
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(_app(
        Scaffold(
          appBar: AppBar(actions: [
            BlockMenuButton(
              player: _player(),
              enabled: true,
              isBlocked: (_) => false,
              block: (_) async => throw Exception('offline'),
            ),
          ]),
        ),
        lang: 'en',
      ));
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.blockUser));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(AlertDialog), matching: find.text(l.blockUser)));
      await tester.pumpAndSettle();
      expect(find.text(l.actionFailed(l.errorUnknown)), findsOneWidget);
      expect(tester.widget<SnackBar>(find.byType(SnackBar)).behavior,
          SnackBarBehavior.floating);
    });

    testWidgets('no menu for guests or while the flag is off',
        (tester) async {
      await tester.pumpWidget(_app(Scaffold(
        appBar: AppBar(actions: [
          // default enabled = kBlocksTable (false)
          BlockMenuButton(player: _player()),
          BlockMenuButton(
              player: _player(id: 'guest:05551234567'), enabled: true),
          // 'me' is the signed-out currentUserId in tests
          BlockMenuButton(player: _player(id: 'me'), enabled: true),
        ]),
      )));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.more_vert), findsNothing);
    });

    testWidgets('player profile shows no menu while the flag is off',
        (tester) async {
      await tester.pumpWidget(_app(PlayerProfileScreen(player: _player())));
      await tester.pumpAndSettle();
      expect(find.byType(BlockMenuButton), findsOneWidget);
      expect(find.byIcon(Icons.more_vert), findsNothing);
    });

    testWidgets('profile disables request and message once I blocked them',
        (tester) async {
      _phone(tester);
      Future<void> pump(bool blocked) async {
        await tester.pumpWidget(_app(PlayerProfileScreen(
          key: ValueKey(blocked),
          player: _player(),
          isBlocked: (_) => blocked,
        )));
        await tester.pumpAndSettle();
      }

      VoidCallback? chatButton() => tester
          .widget<OutlinedButton>(find.ancestor(
              of: find.byIcon(Icons.chat_bubble_outline),
              matching: find.byType(OutlinedButton)))
          .onPressed;

      await pump(false);
      expect(tester.widget<RallyButton>(find.byType(RallyButton)).onPressed,
          isNotNull);
      expect(chatButton(), isNotNull);

      await pump(true);
      expect(tester.widget<RallyButton>(find.byType(RallyButton)).onPressed,
          isNull);
      expect(chatButton(), isNull);
    });

    testWidgets('chat shows the normal input and no menu while the flag is off',
        (tester) async {
      await tester.pumpWidget(_app(ConversationScreen(
        conversation:
            Conversation(id: _id, other: _player(), messages: const []),
      )));
      await tester.pump();
      expect(find.byIcon(Icons.more_vert), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(BlockedChatBar), findsNothing);
      // Dispose the screen so its poll timer stops.
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('blocked chat bar', () {
    testWidgets('names the player and unblocks', (tester) async {
      var calls = 0;
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(_app(
        Scaffold(
          bottomNavigationBar: BlockedChatBar(
            name: 'Ayşe Yılmaz',
            onUnblock: () async => calls++,
          ),
        ),
        lang: 'en',
      ));
      expect(find.text(l.blockedChatBar('Ayşe Yılmaz')), findsOneWidget);
      await tester.tap(find.text(l.unblockUser));
      await tester.pumpAndSettle();
      expect(calls, 1);
    });
  });

  group('blocked users list', () {
    testWidgets('empty state', (tester) async {
      final l = await AppLocalizations.delegate.load(const Locale('tr'));
      await tester.pumpWidget(_app(Scaffold(
        body: BlockedUsersList(load: () async => const []),
      )));
      await tester.pumpAndSettle();
      expect(find.text(l.blockedUsersTitle), findsOneWidget);
      expect(find.text(l.blockedUsersEmpty), findsOneWidget);
    });

    testWidgets('Unblock removes the row', (tester) async {
      final l = await AppLocalizations.delegate.load(const Locale('tr'));
      final unblocked = <String>[];
      await tester.pumpWidget(_app(Scaffold(
        body: BlockedUsersList(
          load: () async =>
              [_player(), _player(id: _id2, name: 'Mehmet Kaya')],
          unblock: (id) async => unblocked.add(id),
        ),
      )));
      await tester.pumpAndSettle();
      expect(find.text('Ayşe Yılmaz'), findsOneWidget);
      expect(find.text('Mehmet Kaya'), findsOneWidget);

      await tester.tap(find.text(l.unblockUser).first);
      await tester.pumpAndSettle();
      expect(unblocked, [_id]);
      expect(find.text('Ayşe Yılmaz'), findsNothing);
      expect(find.text('Mehmet Kaya'), findsOneWidget);

      await tester.tap(find.text(l.unblockUser));
      await tester.pumpAndSettle();
      expect(unblocked, [_id, _id2]);
      expect(find.text(l.blockedUsersEmpty), findsOneWidget);
    });

    testWidgets('a failed unblock keeps the row and says why',
        (tester) async {
      final l = await AppLocalizations.delegate.load(const Locale('tr'));
      await tester.pumpWidget(_app(Scaffold(
        body: BlockedUsersList(
          load: () async => [_player()],
          unblock: (_) async => throw Exception('offline'),
        ),
      )));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.unblockUser));
      await tester.pumpAndSettle();
      expect(find.text('Ayşe Yılmaz'), findsOneWidget);
      expect(find.text(l.errorUnknown), findsOneWidget);
    });

    testWidgets('a failed load offers a retry', (tester) async {
      final l = await AppLocalizations.delegate.load(const Locale('tr'));
      var loads = 0;
      await tester.pumpWidget(_app(Scaffold(
        body: BlockedUsersList(load: () async {
          loads++;
          if (loads == 1) throw Exception('offline');
          return const [];
        }),
      )));
      await tester.pumpAndSettle();
      expect(find.text(l.errorUnknown), findsOneWidget);
      await tester.tap(find.text(l.tryAgain));
      await tester.pumpAndSettle();
      expect(loads, 2);
      expect(find.text(l.blockedUsersEmpty), findsOneWidget);
    });

    testWidgets('Privacy lists it only once blocks are on', (tester) async {
      final l = await AppLocalizations.delegate.load(const Locale('tr'));
      await tester.pumpWidget(_app(const PrivacySettingsScreen()));
      await tester.pumpAndSettle();
      expect(find.text(l.blockedUsersTitle), findsNothing);

      await tester
          .pumpWidget(_app(const PrivacySettingsScreen(blocksEnabled: true)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.blockedUsersTitle));
      await tester.pumpAndSettle();
      // The sheet, via DataService (flag off → empty list, no query).
      expect(find.byType(BlockedUsersList), findsOneWidget);
      expect(find.text(l.blockedUsersEmpty), findsOneWidget);
    });
  });

  for (final lang in ['tr', 'de', 'ar']) {
    group('fits 360x740 in $lang', () {
      testWidgets('chat bar', (tester) async {
        _phone(tester);
        await tester.pumpWidget(_app(
          Scaffold(
            bottomNavigationBar: BlockedChatBar(
                name: _longName, onUnblock: () async {}),
          ),
          lang: lang,
        ));
        await tester.pumpAndSettle();
        final bar = tester.getRect(find.byType(BlockedChatBar));
        expect(bar.left, greaterThanOrEqualTo(0));
        expect(bar.right, lessThanOrEqualTo(360));
        expect(tester.getRect(find.byType(TextButton)).right,
            lessThanOrEqualTo(360));
        expect(tester.takeException(), isNull);
      });

      testWidgets('blocked users sheet', (tester) async {
        _phone(tester);
        await tester.pumpWidget(_app(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showBlockedUsersSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
          lang: lang,
        ));
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        // The real sheet with DataService: flag off → empty state.
        expect(find.byType(BlockedUsersList), findsOneWidget);
        final sheet = tester.getRect(find.byType(BlockedUsersList));
        expect(sheet.left, greaterThanOrEqualTo(0));
        expect(sheet.right, lessThanOrEqualTo(360));
        expect(tester.takeException(), isNull);
      });

      testWidgets('blocked users list with long names', (tester) async {
        _phone(tester);
        await tester.pumpWidget(_app(
          Scaffold(
            body: BlockedUsersList(
              load: () async => [
                _player(name: _longName),
                _player(id: _id2, name: 'Mehmet Kaya'),
              ],
            ),
          ),
          lang: lang,
        ));
        await tester.pumpAndSettle();
        for (final button in tester.widgetList(find.byType(TextButton))) {
          final r = tester.getRect(find.byWidget(button));
          expect(r.left, greaterThanOrEqualTo(0));
          expect(r.right, lessThanOrEqualTo(360));
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('menu and confirm dialog', (tester) async {
        _phone(tester);
        final l = await AppLocalizations.delegate.load(Locale(lang));
        await tester.pumpWidget(_app(
          Scaffold(
            appBar: AppBar(actions: [
              BlockMenuButton(
                key: const Key('bar'),
                player: _player(name: _longName),
                enabled: true,
                isBlocked: (_) => false,
                block: (_) async {},
              ),
            ]),
            // Like the profile header: next to Back, full touch target.
            body: Row(
              children: [
                const Text('Back'),
                const Spacer(),
                BlockMenuButton(
                  key: const Key('header'),
                  player: _player(),
                  enabled: true,
                  isBlocked: (_) => true,
                ),
              ],
            ),
          ),
          lang: lang,
        ));
        await tester.pumpAndSettle();
        final header = tester.getSize(find.byKey(const Key('header')));
        expect(header.height, greaterThanOrEqualTo(48));
        expect(header.width, greaterThanOrEqualTo(48));

        await tester.tap(find.descendant(
            of: find.byKey(const Key('bar')),
            matching: find.byIcon(Icons.more_vert)));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.blockUser));
        await tester.pumpAndSettle();
        final dialog = tester.getRect(find.byType(AlertDialog));
        expect(dialog.left, greaterThanOrEqualTo(0));
        expect(dialog.right, lessThanOrEqualTo(360));
        expect(tester.takeException(), isNull);
      });
    });
  }
}
