import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/main.dart' show CourtThemeProvider;
import 'package:rallly/models/models.dart';
import 'package:rallly/screens/messages_screen.dart';
import 'package:rallly/services/data_service.dart';
import 'package:rallly/theme/app_theme.dart';
import 'package:rallly/widgets/block_user.dart';
import 'package:rallly/widgets/report_user.dart';
import 'package:rallly/widgets/shared_widgets.dart' show RallyButton;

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

Widget _app(Widget home, {String lang = 'en'}) => CourtThemeProvider(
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
const _msgId = '66666666-7777-4888-9999-000000000000';
const _ownMsgId = '77777777-8888-4999-8000-111111111111';
const _lobbyId = '88888888-9999-4000-8111-222222222222';
const _me = '99999999-0000-4111-8222-333333333333';

Player _player({String id = _id, String name = 'Ayşe Yılmaz'}) =>
    Player(id: id, name: name, initials: 'AY', ntrpRating: 3.5, location: '');

const _longName = 'Maximiliane Konstantinopoulou-Schwarzenberger';

/// One call to the injected report action.
class _Call {
  final String userId;
  final String reason;
  final String? details;
  final String? messageId;
  final String? messageText;
  final String? lobbyId;
  _Call(this.userId, this.reason, this.details, this.messageId,
      this.messageText, this.lobbyId);
}

/// A fake reportUser that records its arguments.
class _FakeReports {
  final calls = <_Call>[];
  Object? error;

  Future<void> report(
    String userId,
    String reason, {
    String? details,
    String? messageId,
    String? messageText,
    String? lobbyId,
  }) async {
    calls.add(_Call(userId, reason, details, messageId, messageText, lobbyId));
    final e = error;
    if (e != null) throw e;
  }
}

/// A button that opens the real report flow.
Widget _opener({
  required _FakeReports fake,
  Player? player,
  String? messageId,
  String? messageText,
  String? lobbyId,
  bool blocksEnabled = false,
  bool Function(String)? isBlocked,
  UserAction? block,
}) =>
    Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () => showReportSheet(
              context,
              player ?? _player(),
              messageId: messageId,
              messageText: messageText,
              lobbyId: lobbyId,
              report: fake.report,
              blocksEnabled: blocksEnabled,
              isBlocked: isBlocked,
              block: block,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );

VoidCallback? _sendButton(WidgetTester tester) =>
    tester.widget<RallyButton>(find.byType(RallyButton)).onPressed;

void main() {
  setUpAll(_loadFonts);

  test('the reports table stays off until the migration has run', () {
    // Flip together with docs/migrations/2026-12-13_reports.sql.
    expect(kReportsTable, isFalse);
  });

  test('with the flag off, DataService sends no reports insert', () async {
    // Supabase isn't initialized in tests, so any query would throw.
    await dataService.reportUser(_id, 'spam', details: 'x');
  });

  group('report insert fields', () {
    test('the reasons match the CHECK constraint in the migration', () {
      final sql =
          File('../docs/migrations/2026-12-13_reports.sql').readAsStringSync();
      final check = RegExp(r"reason\s+text NOT NULL CHECK \(reason IN\s*\(([^)]*)\)")
          .firstMatch(sql);
      expect(check, isNotNull);
      final inSql = RegExp(r"'([a-z_]+)'")
          .allMatches(check!.group(1)!)
          .map((m) => m.group(1))
          .toList();
      expect(inSql, kReportReasons);
      expect(sql, contains('char_length(details) <= $kReportDetailsMaxLength'));
      expect(sql,
          contains('char_length(message_text) <= $kReportMessageTextMaxLength'));
    });

    test('a plain report', () {
      expect(
        reportInsertFields(myId: _me, userId: _id, reason: 'spam'),
        {'reporter_id': _me, 'reported_id': _id, 'reason': 'spam'},
      );
    });

    test('a message report with a lobby', () {
      expect(
        reportInsertFields(
          myId: _me,
          userId: _id,
          reason: 'harassment',
          details: '  rude  ',
          messageId: _msgId,
          messageText: ' hello ',
          lobbyId: _lobbyId,
        ),
        {
          'reporter_id': _me,
          'reported_id': _id,
          'reason': 'harassment',
          'details': 'rude',
          'message_id': _msgId,
          'message_text': 'hello',
          'lobby_id': _lobbyId,
        },
      );
    });

    test('blank details, local message ids and bad lobby ids are dropped', () {
      final f = reportInsertFields(
        myId: _me,
        userId: _id,
        reason: 'other',
        details: '   ',
        messageId: 'local_123',
        messageText: 'not on the server yet',
        lobbyId: 'nope',
      );
      expect(f.keys, unorderedEquals(['reporter_id', 'reported_id', 'reason']));
    });

    test('details are capped at 500 code points', () {
      // Emoji are 2 UTF-16 units each; the DB counts code points.
      final f = reportInsertFields(
          myId: _me, userId: _id, reason: 'other', details: '🎾' * 600);
      final details = f['details'] as String;
      expect(details.runes.length, kReportDetailsMaxLength);
      expect(details, '🎾' * kReportDetailsMaxLength);
      final g = reportInsertFields(
          myId: _me,
          userId: _id,
          reason: 'other',
          messageId: _msgId,
          messageText: 'a' * 2500);
      expect((g['message_text'] as String).length, kReportMessageTextMaxLength);
    });

    test('guests, invalid ids and myself are refused', () {
      for (final id in ['guest:05551234567', '1', _me]) {
        expect(
          () => reportInsertFields(myId: _me, userId: id, reason: 'spam'),
          throwsA(isA<DataException>().having(
              (e) => e.error, 'error', DataError.recipientNotRegistered)),
          reason: id,
        );
      }
    });

    test('an unknown reason is refused', () {
      expect(
          () => reportInsertFields(myId: _me, userId: _id, reason: 'bogus'),
          throwsArgumentError);
    });
  });

  test('every language labels every reason, all distinct', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = await AppLocalizations.delegate.load(locale);
      final labels = [for (final r in kReportReasons) reportReasonLabel(l, r)];
      expect(labels.every((s) => s.trim().isNotEmpty), isTrue,
          reason: '$locale');
      expect(labels.toSet().length, kReportReasons.length, reason: '$locale');
      expect(l.reportSheetTitle('X'), contains('X'), reason: '$locale');
      expect(l.reportAlsoBlockTitle('X'), contains('X'), reason: '$locale');
    }
  });

  group('report sheet', () {
    testWidgets('Send stays disabled until a reason is picked, then sends',
        (tester) async {
      final fake = _FakeReports();
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(_app(_opener(fake: fake, lobbyId: _lobbyId)));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text(l.reportSheetTitle('Ayşe Yılmaz')), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNWidgets(kReportReasons.length));
      expect(_sendButton(tester), isNull);

      // Details alone don't enable it.
      await tester.enterText(find.byType(TextField), '  keeps spamming  ');
      await tester.pump();
      expect(_sendButton(tester), isNull);

      await tester.tap(find.text(l.reportReasonSpam));
      await tester.pump();
      expect(_sendButton(tester), isNotNull);

      // Tapping the chosen chip again clears it.
      await tester.tap(find.text(l.reportReasonSpam));
      await tester.pump();
      expect(_sendButton(tester), isNull);

      await tester.tap(find.text(l.reportReasonFakeProfile));
      await tester.pump();
      await tester.tap(find.text(l.reportSend));
      await tester.pumpAndSettle();

      expect(fake.calls, hasLength(1));
      final c = fake.calls.single;
      expect(c.userId, _id);
      expect(c.reason, 'fake_profile');
      expect(c.details, '  keeps spamming  '); // trimmed by DataService
      expect(c.messageId, isNull);
      expect(c.messageText, isNull);
      expect(c.lobbyId, _lobbyId);

      // Sheet closed, floating thanks; blocks off → no "Also block".
      expect(find.byType(ReportSheet), findsNothing);
      expect(find.text(l.reportSentToast), findsOneWidget);
      expect(tester.widget<SnackBar>(find.byType(SnackBar)).behavior,
          SnackBarBehavior.floating);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('a message report passes the message and quotes it',
        (tester) async {
      final fake = _FakeReports();
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(_app(_opener(
          fake: fake, messageId: _msgId, messageText: 'you are terrible')));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text(l.reportMessage), findsOneWidget);
      expect(find.text('you are terrible'), findsOneWidget);

      await tester.tap(find.text(l.reportReasonHarassment));
      await tester.pump();
      await tester.tap(find.text(l.reportSend));
      await tester.pumpAndSettle();
      final c = fake.calls.single;
      expect(c.reason, 'harassment');
      expect(c.messageId, _msgId);
      expect(c.messageText, 'you are terrible');
      expect(c.lobbyId, isNull);
    });

    testWidgets('the details field stops at 500 characters', (tester) async {
      final fake = _FakeReports();
      await tester.pumpWidget(_app(_opener(fake: fake)));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.maxLength, kReportDetailsMaxLength);
      await tester.enterText(find.byType(TextField), 'x' * 600);
      await tester.pump();
      expect(field.controller!.text.length, kReportDetailsMaxLength);
    });

    testWidgets('a failed report keeps the sheet open and says why',
        (tester) async {
      final fake = _FakeReports()..error = Exception('offline');
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(_app(_opener(fake: fake)));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.reportReasonOther));
      await tester.pump();
      await tester.tap(find.text(l.reportSend));
      await tester.pumpAndSettle();
      expect(find.byType(ReportSheet), findsOneWidget);
      expect(find.text(l.errorUnknown), findsOneWidget);
      expect(find.text(l.reportSentToast), findsNothing);
      // Still sendable for a retry.
      expect(_sendButton(tester), isNotNull);
    });

    testWidgets('offers "Also block" when blocks are on, then blocks',
        (tester) async {
      final fake = _FakeReports();
      final blocked = <String>[];
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(_app(_opener(
        fake: fake,
        blocksEnabled: true,
        isBlocked: (_) => false,
        block: (id) async => blocked.add(id),
      )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.reportReasonHate));
      await tester.pump();
      await tester.tap(find.text(l.reportSend));
      await tester.pumpAndSettle();

      expect(find.text(l.reportAlsoBlockTitle('Ayşe Yılmaz')), findsOneWidget);
      await tester.tap(find.descendant(
          of: find.byType(AlertDialog), matching: find.text(l.blockUser)));
      await tester.pumpAndSettle();
      expect(blocked, [_id]);
      expect(find.text(l.blockedToast('Ayşe Yılmaz')), findsOneWidget);
    });

    testWidgets('declining "Also block" blocks nobody', (tester) async {
      final fake = _FakeReports();
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(_app(_opener(
        fake: fake,
        blocksEnabled: true,
        isBlocked: (_) => false,
        block: (_) async => fail('block'),
      )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.reportReasonSexual));
      await tester.pump();
      await tester.tap(find.text(l.reportSend));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('no "Also block" for someone I already blocked',
        (tester) async {
      final fake = _FakeReports();
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(_app(_opener(
        fake: fake,
        blocksEnabled: true,
        isBlocked: (_) => true,
        block: (_) async => fail('block'),
      )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.reportReasonSpam));
      await tester.pump();
      await tester.tap(find.text(l.reportSend));
      await tester.pumpAndSettle();
      expect(find.text(l.reportSentToast), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    });
  });

  group('entry points', () {
    testWidgets('menu: Report only while reports are on', (tester) async {
      final fake = _FakeReports();
      final l = await AppLocalizations.delegate.load(const Locale('en'));

      // Both flags at their defaults (off): no menu at all.
      await tester.pumpWidget(_app(Scaffold(
        appBar: AppBar(actions: [BlockMenuButton(player: _player())]),
      )));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.more_vert), findsNothing);

      // Reports on, blocks off: the menu has Report and no Block.
      await tester.pumpWidget(_app(Scaffold(
        appBar: AppBar(actions: [
          BlockMenuButton(
            player: _player(),
            reportsEnabled: true,
            report: fake.report,
          ),
        ]),
      )));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      expect(find.text(l.reportUser), findsOneWidget);
      expect(find.text(l.blockUser), findsNothing);

      await tester.tap(find.text(l.reportUser));
      await tester.pumpAndSettle();
      expect(find.byType(ReportSheet), findsOneWidget);
      await tester.tap(find.text(l.reportReasonSpam));
      await tester.pump();
      await tester.tap(find.text(l.reportSend));
      await tester.pumpAndSettle();
      expect(fake.calls.single.userId, _id);
      expect(fake.calls.single.messageId, isNull);
    });

    testWidgets('menu: Report and Block side by side', (tester) async {
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(_app(Scaffold(
        appBar: AppBar(actions: [
          BlockMenuButton(
            player: _player(),
            enabled: true,
            reportsEnabled: true,
            isBlocked: (_) => false,
          ),
        ]),
      )));
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      expect(find.text(l.reportUser), findsOneWidget);
      expect(find.text(l.blockUser), findsOneWidget);
    });

    testWidgets('menu: nothing to report for guests or myself',
        (tester) async {
      await tester.pumpWidget(_app(Scaffold(
        appBar: AppBar(actions: [
          BlockMenuButton(
              player: _player(id: 'guest:05551234567'), reportsEnabled: true),
          // 'me' is the signed-out currentUserId in tests
          BlockMenuButton(player: _player(id: 'me'), reportsEnabled: true),
        ]),
      )));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.more_vert), findsNothing);
    });

    testWidgets('lobby Report button only while reports are on',
        (tester) async {
      final fake = _FakeReports();
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(_app(Scaffold(
        body: Column(children: [
          ReportUserButton(player: _player(), lobbyId: _lobbyId),
          ReportUserButton(
              player: _player(id: 'me'), lobbyId: _lobbyId, enabled: true),
        ]),
      )));
      expect(find.text(l.reportUser), findsNothing);

      await tester.pumpWidget(_app(Scaffold(
        body: ReportUserButton(
            player: _player(),
            lobbyId: _lobbyId,
            enabled: true,
            report: fake.report),
      )));
      expect(tester.getSize(find.byType(TextButton)).height,
          greaterThanOrEqualTo(48));
      await tester.tap(find.text(l.reportUser));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.reportReasonOther));
      await tester.pump();
      await tester.tap(find.text(l.reportSend));
      await tester.pumpAndSettle();
      expect(fake.calls.single.lobbyId, _lobbyId);
      expect(fake.calls.single.userId, _id);
    });

    Conversation conversation() => Conversation(
          id: _id,
          other: _player(),
          messages: [
            ChatMessage(
              id: _msgId,
              senderId: _id,
              text: 'their message',
              timestamp: DateTime(2026, 12, 1, 10),
            ),
            ChatMessage(
              id: _ownMsgId,
              senderId: 'me', // signed-out currentUserId in tests
              text: 'my message',
              timestamp: DateTime(2026, 12, 1, 11),
            ),
          ],
        );

    testWidgets('long-press a received message to report it, not my own',
        (tester) async {
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(_app(ConversationScreen(
        conversation: conversation(),
        reportsEnabled: true,
      )));
      await tester.pump();

      await tester.longPress(find.text('my message'));
      await tester.pumpAndSettle();
      expect(find.text(l.reportMessage), findsNothing);

      await tester.longPress(find.text('their message'));
      await tester.pumpAndSettle();
      expect(find.text(l.reportMessage), findsOneWidget);
      await tester.tap(find.text(l.reportMessage));
      await tester.pumpAndSettle();
      // The report sheet, titled for a message and quoting it.
      expect(find.byType(ReportSheet), findsOneWidget);
      final sheet = tester.widget<ReportSheet>(find.byType(ReportSheet));
      expect(sheet.messageId, _msgId);
      expect(sheet.messageText, 'their message');
      expect(sheet.player.id, _id);

      // Dispose the screen so its poll timer stops.
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('no long-press report while reports are off', (tester) async {
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(_app(ConversationScreen(
        conversation: conversation(),
      )));
      await tester.pump();
      await tester.longPress(find.text('their message'));
      await tester.pumpAndSettle();
      expect(find.text(l.reportMessage), findsNothing);
      expect(find.byIcon(Icons.more_vert), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  for (final lang in ['tr', 'de', 'ar']) {
    group('fits 360x740 in $lang', () {
      testWidgets('report sheet with a quoted message', (tester) async {
        _phone(tester);
        final fake = _FakeReports();
        await tester.pumpWidget(_app(
          _opener(
            fake: fake,
            player: _player(name: _longName),
            messageId: _msgId,
            messageText: 'x' * 400,
          ),
          lang: lang,
        ));
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        final sheet = tester.getRect(find.byType(ReportSheet));
        expect(sheet.left, greaterThanOrEqualTo(0));
        expect(sheet.right, lessThanOrEqualTo(360));
        for (final chip in tester.widgetList(find.byType(ChoiceChip))) {
          final r = tester.getRect(find.byWidget(chip));
          expect(r.left, greaterThanOrEqualTo(0));
          expect(r.right, lessThanOrEqualTo(360));
        }
        expect(tester.getSize(find.byType(RallyButton)).height,
            greaterThanOrEqualTo(48));
        expect(tester.takeException(), isNull);
      });

      testWidgets('report sheet titled with a long name', (tester) async {
        _phone(tester);
        await tester.pumpWidget(_app(
          _opener(fake: _FakeReports(), player: _player(name: _longName)),
          lang: lang,
        ));
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    });
  }
}
