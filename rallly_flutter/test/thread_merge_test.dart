import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/models/models.dart';
import 'package:rallly/utils/thread_merge.dart';

ChatMessage _m(String id, int minute, {bool isRead = false, String from = 'a'}) =>
    ChatMessage(
      id: id,
      senderId: from,
      text: 'msg $id',
      timestamp: DateTime.utc(2026, 12, 12, 10, minute),
      isRead: isRead,
    );

List<String> _ids(List<ChatMessage> l) => [for (final m in l) m.id];

void main() {
  group('mergeThread', () {
    test('first page into an empty thread comes out oldest first', () {
      // The server returns newest first.
      final merged = mergeThread([], [_m('3', 3), _m('2', 2), _m('1', 1)]);
      expect(_ids(merged), ['1', '2', '3']);
    });

    test('a refresh of the latest page keeps older pages loaded', () {
      final loaded = [for (var i = 1; i <= 6; i++) _m('$i', i)];
      // Latest page now: 5, 6 and a new 7 (1–4 are outside it).
      final merged = mergeThread(loaded, [_m('7', 7), _m('6', 6), _m('5', 5)]);
      expect(_ids(merged), ['1', '2', '3', '4', '5', '6', '7']);
    });

    test('the fetched copy wins, so is_read updates show', () {
      final loaded = [_m('1', 1), _m('2', 2)];
      final merged = mergeThread(loaded, [_m('2', 2, isRead: true)]);
      expect(merged.firstWhere((m) => m.id == '2').isRead, isTrue);
      expect(merged.firstWhere((m) => m.id == '1').isRead, isFalse);
      expect(merged, hasLength(2));
    });

    test('an older page is prepended', () {
      final loaded = [_m('3', 3), _m('4', 4)];
      final merged = mergeThread(loaded, [_m('2', 2), _m('1', 1)]);
      expect(_ids(merged), ['1', '2', '3', '4']);
    });

    test('an overlapping older page (lte cursor) is deduped by id', () {
      final loaded = [_m('3', 3), _m('4', 4)];
      final merged = mergeThread(loaded, [_m('3', 3), _m('2', 2), _m('1', 1)]);
      expect(_ids(merged), ['1', '2', '3', '4']);
    });

    test('equal timestamps are ordered by id', () {
      final merged = mergeThread([_m('b', 1)], [_m('c', 1), _m('a', 1)]);
      expect(_ids(merged), ['a', 'b', 'c']);
    });

    test('does not mutate the loaded list', () {
      final loaded = [_m('1', 1)];
      mergeThread(loaded, [_m('2', 2)]);
      expect(_ids(loaded), ['1']);
    });
  });

  group('applyLatestPage', () {
    List<ChatMessage> page(int from, int to) =>
        [for (var i = to; i >= from; i--) _m('$i'.padLeft(3, '0'), i)];

    test('overlapping page merges and keeps older pages', () {
      final loaded = page(1, 5);
      final merged = applyLatestPage(loaded, page(4, 6), pageSize: 3);
      expect(merged, hasLength(6));
      expect(merged.first.id, '001');
      expect(merged.last.id, '006');
    });

    test('a full page with no shared id replaces the thread (no hole)', () {
      final loaded = page(1, 3);
      // 4 and 5 arrived too, but the latest page of 3 is 6..8.
      final result = applyLatestPage(loaded, page(6, 8), pageSize: 3);
      expect(_ids(result), ['006', '007', '008']);
    });

    test('a short page with no shared id still merges', () {
      final loaded = page(1, 3);
      final result = applyLatestPage(loaded, page(6, 7), pageSize: 3);
      expect(result, hasLength(5));
    });

    test('a full page into an empty thread is just that page, oldest first', () {
      expect(_ids(applyLatestPage([], page(1, 3), pageSize: 3)),
          ['001', '002', '003']);
    });

    test('is_read updates win in the overlap', () {
      final loaded = [_m('1', 1), _m('2', 2)];
      final result = applyLatestPage(
          loaded, [_m('2', 2, isRead: true)], pageSize: 50);
      expect(result.last.isRead, isTrue);
      expect(result, hasLength(2));
    });
  });

  group('threadSignature', () {
    test('changes with a new message or a read flag, not otherwise', () {
      final a = [_m('1', 1), _m('2', 2)];
      expect(threadSignature(mergeThread(a, [_m('2', 2)])), threadSignature(a));
      expect(threadSignature(mergeThread(a, [_m('3', 3)])),
          isNot(threadSignature(a)));
      expect(threadSignature(mergeThread(a, [_m('2', 2, isRead: true)])),
          isNot(threadSignature(a)));
    });
  });
}
