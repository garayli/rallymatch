import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/data_service.dart';

/// Debounced player search for the opponent pickers: only the first page of
/// [DataService.fetchPlayers] for the typed query. A failed fetch keeps the
/// previous results; an answer to an older query is dropped.
class PlayerSearch {
  final void Function(List<Player> players) onResults;
  final Duration debounce;

  /// Defaults to [DataService.fetchPlayers]; tests pass their own.
  final Future<PlayerPage> Function(String query)? fetch;
  PlayerSearch(this.onResults,
      {this.debounce = const Duration(milliseconds: 300), this.fetch});

  Timer? _timer;
  int _seq = 0;

  /// Searches [query] after the debounce ([immediate]: right away).
  void search(String query, {bool immediate = false}) {
    _timer?.cancel();
    if (immediate) {
      _run(query);
    } else {
      _timer = Timer(debounce, () => _run(query));
    }
  }

  Future<void> _run(String query) async {
    final seq = ++_seq;
    try {
      final q = query.trim();
      final page =
          await (fetch?.call(q) ?? dataService.fetchPlayers(query: q));
      if (seq == _seq) onResults(page.players);
    } catch (e) {
      debugPrint('PLAYER SEARCH ERROR: $e');
    }
  }

  /// Cancels the pending search and ignores any answer still in flight.
  void dispose() {
    _timer?.cancel();
    _seq++;
  }
}

/// Loads one page: rows [offset] .. [offset] + [limit] of the current query.
typedef PlayerPageFetcher = Future<PlayerPage> Function(int offset, int limit);

/// Paging state for an infinite player list. Pure state — the caller supplies
/// the fetch and calls setState around [loadMore].
class PlayerPager {
  final int pageSize;
  PlayerPager({this.pageSize = 20});

  /// Loaded players, deduped by id, in server order.
  List<Player> players = const [];

  /// Matching players across all pages; null before the first page arrives.
  int? total;

  bool loading = false;

  /// The last fetch's error; cleared by [loadMore] (the retry).
  Object? error;

  /// No more pages: loaded >= [total], or a page came back short/empty.
  bool exhausted = false;

  int _offset = 0; // rows the server has given us for the current query
  int _generation = 0;

  /// Header count: [total], or what's loaded before it is known.
  int get count => total ?? players.length;

  /// Whether a scroll near the end should fetch the next page.
  bool get canLoadMore => !loading && !exhausted && error == null;

  /// Start over (filter, sort or query changed). The loaded players stay
  /// until the first new page replaces them, so the list doesn't flash empty;
  /// a fetch still in flight for the old query is ignored.
  void reset() {
    _generation++;
    _offset = 0;
    loading = false;
    error = null;
    exhausted = false;
  }

  /// Fetches the next page and merges it. No-op while loading or exhausted.
  Future<void> loadMore(PlayerPageFetcher fetch) async {
    if (loading || exhausted) return;
    final gen = _generation;
    loading = true;
    error = null;
    try {
      final page = await fetch(_offset, pageSize);
      if (gen == _generation) apply(page);
    } catch (e) {
      if (gen == _generation) error = e;
    } finally {
      if (gen == _generation) loading = false;
    }
  }

  /// Merges a page fetched at the current offset. Public for tests.
  void apply(PlayerPage page) {
    final first = _offset == 0;
    final base = first ? const <Player>[] : players;
    final seen = {for (final p in base) p.id};
    players = [
      ...base,
      for (final p in page.players)
        if (seen.add(p.id)) p,
    ];
    _offset += page.players.length;
    // An empty page has no total: 0 for a fresh query, else keep the last.
    total = page.total ?? (first ? 0 : total);
    final t = total;
    exhausted = page.players.length < pageSize || (t != null && _offset >= t);
  }
}
