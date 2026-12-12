// Regression tests for the four test-plan bugs (docs/test-senaryolari.md §4):
// inbox search folding, past-time rejection, Log Result opponent
// preselection, and result notifications keeping their buttons after reload.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/main.dart' show CourtThemeProvider;
import 'package:rallly/models/models.dart';
import 'package:rallly/screens/log_result_screen.dart';
import 'package:rallly/screens/messages_screen.dart' show searchConversations;
import 'package:rallly/services/data_service.dart'
    show answeredResultNotificationUpdate;
import 'package:rallly/theme/app_theme.dart';
import 'package:rallly/utils/past_time.dart';

Widget _wrap(Widget child) => CourtThemeProvider(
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
        home: child,
      ),
    );

Player _player(String id, String name) => Player(
      id: id,
      name: name,
      initials: name.substring(0, 2).toUpperCase(),
      ntrpRating: 3.5,
      location: 'Kadıköy, İstanbul',
    );

Conversation _convo(String id, String name, [String? last]) => Conversation(
      id: id,
      other: _player('p$id', name),
      messages: [
        if (last != null)
          ChatMessage(
              id: 'm$id',
              senderId: 'p$id',
              text: last,
              timestamp: DateTime(2026, 12, 1)),
      ],
    );

void main() {
  group('searchConversations (Turkish folding)', () {
    final convos = [
      _convo('1', 'İpek Yılmaz'),
      _convo('2', 'Çağla Demir'),
      _convo('3', 'Işık Kaya'),
      _convo('4', 'Ali Veli', 'Yarın istanbul kortunda?'),
      _convo('5', 'Mehmet Öz'),
    ];
    List<String> ids(String q) =>
        searchConversations(convos, q).map((c) => c.id).toList();

    test('ipek finds İpek', () => expect(ids('ipek'), ['1']));
    test('cagla finds Çağla', () => expect(ids('cagla'), ['2']));
    test('isik finds Işık', () => expect(ids('isik'), ['3']));
    test('ISTANBUL finds istanbul in the last message',
        () => expect(ids('ISTANBUL'), ['4']));
    test('diacritic query still matches', () => expect(ids('ÇAĞLA'), ['2']));
    test('no match and no last message', () => expect(ids('zeynep'), isEmpty));
  });

  group('isPastDateTime', () {
    final now = DateTime(2026, 12, 12, 15, 30);

    test('an earlier hour today is past', () {
      final dt = combineDateAndTime(
          DateTime(2026, 12, 12), const TimeOfDay(hour: 10, minute: 0));
      expect(isPastDateTime(dt, now: now), isTrue);
    });

    test('a later hour today is not past', () {
      final dt = combineDateAndTime(
          DateTime(2026, 12, 12), const TimeOfDay(hour: 18, minute: 0));
      expect(isPastDateTime(dt, now: now), isFalse);
    });

    test('an earlier hour tomorrow is not past', () {
      final dt = combineDateAndTime(
          DateTime(2026, 12, 13), const TimeOfDay(hour: 8, minute: 0));
      expect(isPastDateTime(dt, now: now), isFalse);
    });

    test('combineDateAndTime ignores the time part of the date', () {
      expect(
          combineDateAndTime(DateTime(2026, 12, 12, 23, 59),
              const TimeOfDay(hour: 9, minute: 5)),
          DateTime(2026, 12, 12, 9, 5));
    });
  });

  group('answered result notification', () {
    AppNotification rewritten(bool confirmed) {
      final update = answeredResultNotificationUpdate(confirmed: confirmed);
      return AppNotification(
        id: 'n1',
        type: NotifType.values.byName(update['type'] as String),
        title: update['title'] as String,
        body: update['body'] as String,
        timestamp: DateTime(2026, 12, 1),
        isRead: update['is_read'] as bool,
        actionId: 'match-1',
      );
    }

    test('pending result has actions before answering', () {
      final pending = AppNotification(
        id: 'n1',
        type: NotifType.resultPending,
        title: 't',
        body: 'b',
        timestamp: DateTime(2026, 12, 1),
        actionId: 'match-1',
      );
      expect(pending.hasActions, isTrue);
    });

    test('confirm → resultConfirmed, read, no actions', () {
      final n = rewritten(true);
      expect(n.type, NotifType.resultConfirmed);
      expect(n.title, 'Sonuç Onaylandı');
      expect(n.body, 'Maç sonucunu onayladın.');
      expect(n.isRead, isTrue);
      expect(n.hasActions, isFalse);
    });

    test('dispute → resultDisputed, read, no actions', () {
      final n = rewritten(false);
      expect(n.type, NotifType.resultDisputed);
      expect(n.title, 'Sonuca İtiraz Edildi');
      expect(n.body, 'Maç sonucuna itiraz ettin.');
      expect(n.isRead, isTrue);
      expect(n.hasActions, isFalse);
    });
  });

  group('LogResultScreen opponent', () {
    Future<void> fillSets(WidgetTester tester) async {
      final fields = find.byType(TextField); // 0 = opponent search
      await tester.enterText(fields.at(1), '6');
      await tester.enterText(fields.at(2), '4');
      await tester.enterText(fields.at(3), '6');
      await tester.enterText(fields.at(4), '3');
      await tester.pump();
    }

    FilledButton saveButton(WidgetTester tester) =>
        tester.widget<FilledButton>(find.byType(FilledButton));

    testWidgets('starts empty: "RAKİP SEÇ" and save stays disabled',
        (tester) async {
      await tester.pumpWidget(_wrap(const LogResultScreen()));
      await tester.pump();
      expect(find.text('RAKİP SEÇ'), findsOneWidget);
      await fillSets(tester);
      expect(find.text('Bu maçı kazandınız!'), findsOneWidget);
      expect(saveButton(tester).onPressed, isNull);
    });

    testWidgets('opened with an opponent: preselected and savable',
        (tester) async {
      await tester.pumpWidget(_wrap(
          LogResultScreen(opponent: _player('x', 'Deniz Ak'))));
      await tester.pump();
      expect(find.text('RAKİP'), findsOneWidget);
      expect(find.text('RAKİP SEÇ'), findsNothing);
      await fillSets(tester);
      expect(saveButton(tester).onPressed, isNotNull);
    });

    testWidgets('guest with a valid phone enables save', (tester) async {
      await tester.pumpWidget(_wrap(const LogResultScreen()));
      await tester.pump();
      await tester.tap(find.text('Kayıtsız Oyuncu'));
      await tester.pump();
      expect(find.text('RAKİP'), findsOneWidget);
      // Guest mode inserts phone (1) and name (2) after the search field.
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(1), '05321234567');
      await tester.enterText(fields.at(3), '6');
      await tester.enterText(fields.at(4), '4');
      await tester.enterText(fields.at(5), '6');
      await tester.enterText(fields.at(6), '3');
      await tester.pump();
      expect(saveButton(tester).onPressed, isNotNull);
    });
  });
}
