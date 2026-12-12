import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/data/locations.dart';
import 'package:rallly/models/models.dart';
import 'package:rallly/services/data_service.dart';
import 'package:rallly/utils/player_pager.dart';

Player _p(String id, [double ntrp = 3.0]) =>
    Player(id: id, name: 'P$id', initials: 'P', ntrpRating: ntrp, location: '');

List<Player> _ps(Iterable<int> ids) => [for (final i in ids) _p('$i')];

void main() {
  group('Player.ntrpRangeOf', () {
    test('ranges match skillLabel thresholds', () {
      expect(Player.ntrpRangeOf('İleri Seviye'), (min: 4.5, max: null));
      expect(Player.ntrpRangeOf('Orta Seviye'), (min: 3.0, max: 4.5));
      expect(Player.ntrpRangeOf('Başlangıç'), (min: null, max: 3.0));
      expect(Player.ntrpRangeOf('Tümü'), (min: null, max: null));
      expect(Player.ntrpRangeOf(null), (min: null, max: null));
    });

    test('every rating falls in the range of its own label', () {
      for (final ntrp in [1.0, 2.5, 2.99, 3.0, 3.5, 4.49, 4.5, 5.0, 7.0]) {
        final r = Player.ntrpRangeOf(_p('x', ntrp).skillLabel);
        expect(r.min == null || ntrp >= r.min!, isTrue, reason: '$ntrp');
        expect(r.max == null || ntrp < r.max!, isTrue, reason: '$ntrp');
      }
    });
  });

  group('countryCodesMatching', () {
    test('finds a country by its name in any UI language', () {
      expect(countryCodesMatching('Azerbaijan'), contains('AZ'));
      expect(countryCodesMatching('azerbaycan'), contains('AZ'));
      expect(countryCodesMatching('AZERBAYCAN'), contains('AZ'));
    });

    test('KKTC by "Kuzey Kıbrıs" and English name; Cyprus by "kibris"', () {
      expect(countryCodesMatching('Kuzey Kıbrıs'), contains('KKTC'));
      expect(countryCodesMatching('northern cyprus'), contains('KKTC'));
      expect(countryCodesMatching('kibris'), containsAll(['CY', 'KKTC']));
    });

    test('blank query gives no codes; Türkiye is never included', () {
      expect(countryCodesMatching(''), isEmpty);
      expect(countryCodesMatching('   '), isEmpty);
      expect(countryCodesMatching('Türkiye'), isNot(contains('TR')));
    });

    test('a player name matches no country', () {
      expect(countryCodesMatching('Leyla'), isEmpty);
    });
  });

  group('PlayerPager', () {
    test('appends pages and stops at total', () async {
      final pager = PlayerPager(pageSize: 2);
      final offsets = <int>[];
      Future<PlayerPage> fetch(int offset, int limit) async {
        offsets.add(offset);
        return PlayerPage(
            players: _ps([offset + 1, offset + 2].where((i) => i <= 5)),
            total: 5);
      }

      await pager.loadMore(fetch);
      expect(pager.players.map((p) => p.id), ['1', '2']);
      expect(pager.count, 5);
      expect(pager.canLoadMore, isTrue);

      await pager.loadMore(fetch);
      await pager.loadMore(fetch);
      expect(pager.players.map((p) => p.id), ['1', '2', '3', '4', '5']);
      expect(pager.exhausted, isTrue);
      await pager.loadMore(fetch); // no-op
      expect(offsets, [0, 2, 4]);
    });

    test('dedupes by id but advances the offset by rows received', () {
      final pager = PlayerPager(pageSize: 2)
        ..apply(PlayerPage(players: _ps([1, 2]), total: 10))
        ..apply(PlayerPage(players: _ps([2, 3]), total: 10));
      expect(pager.players.map((p) => p.id), ['1', '2', '3']);
      expect(pager.exhausted, isFalse);
    });

    test('loaded >= total stops even with a full page', () {
      final pager = PlayerPager(pageSize: 2)
        ..apply(PlayerPage(players: _ps([1, 2]), total: 2));
      expect(pager.exhausted, isTrue);
    });

    test('a short page stops', () {
      final pager = PlayerPager(pageSize: 3)
        ..apply(PlayerPage(players: _ps([1, 2]), total: 9));
      expect(pager.exhausted, isTrue);
    });

    test('an empty later page keeps the total and stops', () {
      final pager = PlayerPager(pageSize: 2)
        ..apply(PlayerPage(players: _ps([1, 2]), total: 7))
        ..apply(const PlayerPage(players: []));
      expect(pager.total, 7);
      expect(pager.players.length, 2);
      expect(pager.exhausted, isTrue);
    });

    test('an empty first page means zero results', () {
      final pager = PlayerPager()..apply(const PlayerPage(players: []));
      expect(pager.total, 0);
      expect(pager.count, 0);
      expect(pager.exhausted, isTrue);
    });

    test('reset restarts at offset 0 and the new page replaces the list',
        () async {
      final pager = PlayerPager(pageSize: 2)
        ..apply(PlayerPage(players: _ps([1, 2]), total: 2));
      expect(pager.exhausted, isTrue);

      pager.reset();
      expect(pager.canLoadMore, isTrue);
      int? offset;
      await pager.loadMore((o, _) async {
        offset = o;
        return PlayerPage(players: _ps([8, 9]), total: 4);
      });
      expect(offset, 0);
      expect(pager.players.map((p) => p.id), ['8', '9']);
      expect(pager.total, 4);
    });

    test('a fetch for the old query is ignored after reset', () async {
      final pager = PlayerPager(pageSize: 2);
      final slow = pager.loadMore((_, __) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return PlayerPage(players: _ps([1, 2]), total: 50);
      });
      pager.reset();
      await pager.loadMore(
          (_, __) async => PlayerPage(players: _ps([7]), total: 1));
      await slow;
      expect(pager.players.map((p) => p.id), ['7']);
      expect(pager.total, 1);
      expect(pager.loading, isFalse);
    });

    test('an error stops paging until retried', () async {
      final pager = PlayerPager(pageSize: 2);
      await pager.loadMore((_, __) async => throw Exception('offline'));
      expect(pager.error, isNotNull);
      expect(pager.loading, isFalse);
      expect(pager.canLoadMore, isFalse);

      await pager.loadMore(
          (_, __) async => PlayerPage(players: _ps([1, 2]), total: 3));
      expect(pager.error, isNull);
      expect(pager.players.length, 2);
    });
  });
}
