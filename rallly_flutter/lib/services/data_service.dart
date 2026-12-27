import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show CountOption, PostgrestException, PostgrestFilterBuilder, PostgrestList;
import '../config/profile_options.dart';
import '../data/locations.dart' show countryCodesMatching;
import '../models/models.dart';
import '../utils/initials.dart';
import '../utils/profile_check.dart';
import '../utils/thread_merge.dart';
import '../utils/uuid.dart';
import '../main.dart' show supabase;
import 'analytics_service.dart';

/// Why a DataService write failed. The UI maps these to localized text with
/// `dataErrorMessage()` — never put user-facing strings in the data layer.
enum DataError {
  notSignedIn,
  recipientNotRegistered,
  matchUpdateDenied,
  ownLobby,
  alreadyRequested,
  lobbyQueueFull,
  lobbyFull,
  lobbyClosed,
  deleteAccountFailed,

  /// A block exists between the two players (either direction). Shown with
  /// a neutral text, so the blocked side never learns they were blocked.
  blocked,
}

class DataException implements Exception {
  final DataError error;
  const DataException(this.error);

  @override
  String toString() => 'DataException(${error.name})';
}

/// A page of [DataService.fetchPlayers]. [total] is the number of matching
/// players across all pages; null when the page came back empty.
class PlayerPage {
  final List<Player> players;
  final int? total;
  const PlayerPage({required this.players, this.total});
}

// ─── Abstract data interface ──────────────────────────────────────────────────
// All screens talk to DataService, never to MockData directly.
// To connect Supabase: implement SupabaseDataService and swap the global below.
abstract class DataService {
  /// The current user's real Supabase auth id; falls back to the 'me'
  /// sentinel only when there's no authenticated session (e.g. widget tests).
  String get currentUserId;

  /// One page of other players with a finished profile (server-side
  /// `list_players`). [skill] is a [Player.skillLabel] value (null = all);
  /// [query] matches name or location, including localized country names;
  /// [sort] is `match` (closest NTRP), `ntrp` or `wins`. Returns an empty
  /// page when signed out.
  Future<PlayerPage> fetchPlayers({
    String? skill,
    String query = '',
    String sort = 'match',
    int offset = 0,
    int limit = 20,
  });

  /// One player's profile by id; null for a guest/non-uuid id or no row.
  Future<Player?> getPlayer(String id);

  /// The signed-in user's own profile, populated by warmCache(); null before
  /// the first successful warmCache() or when there's no authenticated user.
  Player? getCurrentPlayer();

  /// The inbox (server-side `my_conversations`, newest 200): each entry
  /// carries only its last message and an unread count. Use [getThread] for
  /// the messages of one chat.
  List<Conversation> getConversations();

  /// Loaded messages with [otherId], oldest → newest (cached; empty until
  /// [refreshThread] has run). Works for any counterpart, in the inbox or not.
  List<ChatMessage> getThread(String otherId);

  /// Fetches the latest 50 messages with [otherId] and merges them by id into
  /// the loaded thread (older pages stay). Bumps [cacheVersion] only when
  /// something changed. Never throws.
  Future<void> refreshThread(String otherId);

  /// Loads up to 50 messages older than the oldest loaded one. Returns
  /// whether more may exist (true after a failed fetch, so a later scroll
  /// retries). Never throws.
  Future<bool> loadOlderMessages(String otherId);

  List<MatchSession> getUpcomingSessions();

  /// Fetches my profile/conversations/sessions from Supabase and populates the
  /// caches backing the getters above. Call once after login (before the
  /// tabbed shell builds) and again after any write that should be reflected
  /// live (e.g. sendMatchRequest). Never throws — failures leave caches empty.
  Future<void> warmCache();

  /// Bumped every time a cache refresh completes — screens kept alive by
  /// IndexedStack can listen to this to know when to re-read the getters.
  ValueNotifier<int> get cacheVersion;

  /// Re-fetches what *other* users can change under us — conversations,
  /// upcoming sessions, notifications — and bumps [cacheVersion] only when
  /// something actually changed. Polled by MainShell (and faster by an open
  /// ConversationScreen); there is no Realtime subscription yet. Never throws.
  Future<void> refreshLive();

  /// Inserts a message to [receiverId] and refreshes that thread and the
  /// inbox before returning. Throws on failure so the caller can mark it unsent.
  Future<void> sendMessage({required String receiverId, required String text});

  /// Permanently deletes the signed-in player's account and data (server-side
  /// `delete_my_account`, see ADR-014). Throws [DataException] on failure.
  Future<void> deleteAccount();

  /// Reads real notification rows from Supabase for the current user.
  Future<List<AppNotification>> getNotifications();

  /// Number of unread notifications — drives badge counts across the app.
  int getUnreadCount();

  /// Mark all notifications as read in Supabase.
  Future<void> markAllRead();

  /// Opponent explicitly confirms a pending result.
  Future<void> confirmResult({
    required String matchId,
    required String notificationId,
  });

  /// Opponent explicitly disputes a pending result.
  Future<void> disputeResult({
    required String matchId,
    required String notificationId,
  });

  /// Opponent accepts/declines a match request: sets `matches.status` to
  /// confirmed/cancelled, then rewrites the notification so the choice
  /// survives reloads. Throws if the match row couldn't be updated.
  ///
  /// [notificationId] is the request notification to retire; when null (the
  /// lobby management sheet has no notification in hand) it is looked up by
  /// `action_id`. Accepting into a full lobby throws [DataError.lobbyFull].
  Future<void> respondToMatchRequest({
    required String matchId,
    String? notificationId,
    required bool accept,
  });

  /// Reactive unread count — listen to this to auto-update badges anywhere.
  ValueNotifier<int> get unreadNotifier;

  /// Incoming chat messages not read yet (`messages.is_read`), for the
  /// Messages tab badge.
  ValueNotifier<int> get unreadMessagesNotifier;

  /// Notification preferences — persisted in memory (Supabase when ready).
  Map<String, bool> getNotifPrefs();
  void saveNotifPrefs(Map<String, bool> prefs);

  /// Mark a conversation as read (all incoming messages seen): saved to
  /// `messages.is_read`, so it holds across restarts and devices, and a new
  /// message in an already-opened chat shows as unread again. Real
  /// conversation ids are the counterpart's id. Does nothing (no server call)
  /// when neither the inbox entry nor the loaded thread has unread messages.
  void markConversationRead(String conversationId);
  bool isConversationRead(String conversationId);

  /// Saves the signed-in user's editable profile fields to `profiles`, then
  /// refreshes getCurrentPlayer() and bumps cacheVersion. Throws on failure
  /// so the caller can show an error.
  Future<void> updateMyProfile({
    required String name,
    required String location,
    required String about,
    required List<String> sports,
    required String? skillLevel,
    required List<String> availableDays,
    required List<String> timePrefs,
  });

  /// Whether the signed-in user already has a named profile row. Decides if a
  /// freshly verified login goes to the signup wizard or straight home. The
  /// `handle_new_user` trigger creates a placeholder row ('New Player') on
  /// auth signup, so a row alone doesn't count as a finished profile.
  Future<bool> hasCompletedProfile();

  /// Whether the signed-in user accepted the Terms of Use
  /// (`profiles.terms_accepted_at` set). Always true while
  /// [kTermsAcceptedColumn] is false. Throws on a failed read so the caller
  /// can decide (the profile gate fails open).
  Future<bool> hasAcceptedTerms();

  /// Records that the signed-in user accepted the Terms of Use now. Does
  /// nothing while [kTermsAcceptedColumn] is false. Throws on failure.
  Future<void> acceptTerms();

  /// Asks to join an open lobby. A lobby has no join table, so this is a
  /// match request to the lobby's creator (same RLS, notification and
  /// Kabul/Reddet flow as "Maç İste"). Throws [DataError.ownLobby] for the
  /// user's own lobby, [DataError.alreadyRequested] for a repeat request, and
  /// [DataError.lobbyQueueFull] / [lobbyFull] / [lobbyClosed] when the server
  /// refuses (10 pending requests, roster complete, organiser closed it).
  /// [source] (`list` or `link`) only feeds analytics.
  Future<void> joinLobby({
    required String lobbyId,
    required String creatorId,
    required DateTime dateTime,
    required String court,
    required String sport,
    String source = 'list',
  });

  /// Open/full lobbies visible to the user (cached; refreshed by [refreshLive]).
  List<Lobby> getLobbies();

  /// One lobby, for an opened invite link. Works signed out too: RLS shows
  /// public open/full lobbies to everyone. Null when it is closed, private,
  /// past its start time or gone.
  Future<Lobby?> getLobby(String lobbyId);

  /// Pending and accepted players of one of the user's own lobbies.
  Future<List<LobbyParticipant>> getLobbyParticipants(String lobbyId);

  /// Organiser takes an accepted player out again: the match is cancelled, the
  /// spot is freed (the DB reopens a full lobby) and the player is notified.
  Future<void> removeFromLobby({required String matchId});

  /// Organiser stops the lobby: no new requests, pending ones are declined by
  /// the DB (with notifications), accepted players keep their match.
  Future<void> closeLobby(String lobbyId);

  /// Sends a match request to [opponentId]. In mock mode this simulates a
  /// network call; SupabaseDataService will insert into `matches`.
  /// [courtType] is stored only while [kMatchCourtTypeColumn] is true.
  Future<void> sendMatchRequest({
    required String opponentId,
    required DateTime proposedDate,
    required String court,
    required String format,
    CourtType? courtType,
  });

  /// Blocks [userId]: neither side can message or send requests to the
  /// other, and they drop out of each other's player list and inbox (all
  /// enforced server-side, ADR-019). Pending requests between the two are
  /// cancelled on a best-effort basis. Does nothing while [kBlocksTable] is
  /// false. Throws on failure.
  Future<void> blockUser(String userId);

  /// Court names for the court field, from my own city (RPC
  /// `court_suggestions`). Loaded once per signed-in user and per
  /// [warmCache]; never throws — a failure (RPC missing, offline) returns
  /// [CourtSuggestions.empty] and is retried on the next call.
  Future<CourtSuggestions> courtSuggestions();

  /// Reloads [courtSuggestions] in the background (keeping the last good
  /// list until it lands), so a court just saved is offered next time.
  /// Never throws.
  void refreshCourtSuggestions();

  /// My city key from the last successful [courtSuggestions] load, e.g.
  /// "İstanbul, TR"; null until loaded or when my location has no city.
  String? get myCityKey;

  /// Removes my block on [userId]. Does nothing while [kBlocksTable] is
  /// false. Throws on failure.
  Future<void> unblockUser(String userId);

  /// Players I blocked, newest block first. Empty while [kBlocksTable] is
  /// false. Throws on a failed read.
  Future<List<Player>> getBlockedUsers();

  /// Whether I blocked [userId] (my own block rows only, cached by
  /// [warmCache] / [refreshLive]). Whether *they* blocked me is never known
  /// to the client.
  bool isBlockedByMe(String userId);

  /// Reports [userId] for moderation (ADR-020). [reason] is one of
  /// [kReportReasons]; [details] is trimmed and capped at
  /// [kReportDetailsMaxLength]. [messageId] / [messageText] point at a chat
  /// message I received from them, [lobbyId] at a lobby they created. Does
  /// nothing while [kReportsTable] is false. Throws on failure.
  Future<void> reportUser(
    String userId,
    String reason, {
    String? details,
    String? messageId,
    String? messageText,
    String? lobbyId,
  });
}

/// Whether `matches.court_type` exists in the live DB
/// (docs/migrations/2026-12-12_match_court_type_applied.sql, applied
/// 2026-12-13). Inserting an unknown column fails the whole insert, so only
/// set this back to false if that column is ever dropped.
const kMatchCourtTypeColumn = true;

/// Whether `profiles.terms_accepted_at` exists in the live DB
/// (docs/migrations/2026-12-13_terms_accepted_at.sql). While false the app
/// neither reads nor writes it: signup still requires the Terms checkbox but
/// doesn't store it, and existing users get no Terms step. Applied
/// 2026-12-13; only set back to false if the column is ever dropped.
const kTermsAcceptedColumn = true;

/// Whether the `blocks` table and its guards exist in the live DB
/// (docs/migrations/2026-12-13_blocks.sql). While false every Block entry
/// point is hidden and no `blocks` query is sent. Applied and verified
/// (blocks_verify.sql: OK) 2026-12-13; only set back to false if the table
/// is ever dropped (and update the tripwire in test/block_user_test.dart).
const kBlocksTable = true;

/// Whether the `reports` table exists in the live DB
/// (docs/migrations/2026-12-13_reports.sql). While false every Report entry
/// point is hidden and no `reports` insert is sent. Applied and verified
/// (reports_verify.sql: OK) 2026-12-13; only set back to false if the table
/// is ever dropped (and update the tripwire in test/report_user_test.dart).
const kReportsTable = true;

/// `reports.reason` values, in the order the report sheet shows them. Must
/// match the CHECK constraint in docs/migrations/2026-12-13_reports.sql.
const kReportReasons = [
  'harassment',
  'hate',
  'sexual',
  'spam',
  'fake_profile',
  'other',
];

/// `reports.details` CHECK limit.
const kReportDetailsMaxLength = 500;

/// `reports.message_text` CHECK limit (the DB copies the real message text
/// anyway; this only keeps the request within the constraint).
const kReportMessageTextMaxLength = 2000;

/// The fields of a `reports` insert, validated and trimmed. Throws
/// [DataError.recipientNotRegistered] for a guest/invalid id or myself and an
/// [ArgumentError] for an unknown [reason]. Lengths are counted in code
/// points, like Postgres `char_length`.
Map<String, Object> reportInsertFields({
  required String myId,
  required String userId,
  required String reason,
  String? details,
  String? messageId,
  String? messageText,
  String? lobbyId,
}) {
  if (!isUuid(userId) || userId == myId) {
    throw const DataException(DataError.recipientNotRegistered);
  }
  if (!kReportReasons.contains(reason)) {
    throw ArgumentError.value(reason, 'reason');
  }
  String? capped(String? text, int max) {
    final t = text?.trim() ?? '';
    if (t.isEmpty) return null;
    final runes = t.runes;
    return runes.length <= max ? t : String.fromCharCodes(runes.take(max));
  }

  final d = capped(details, kReportDetailsMaxLength);
  final hasMessage = messageId != null && isUuid(messageId);
  final text = hasMessage ? capped(messageText, kReportMessageTextMaxLength) : null;
  return {
    'reporter_id': myId,
    'reported_id': userId,
    'reason': reason,
    if (d != null) 'details': d,
    if (hasMessage) 'message_id': messageId,
    if (text != null) 'message_text': text,
    if (lobbyId != null && isUuid(lobbyId)) 'lobby_id': lobbyId,
  };
}

/// Maps the `guard_block` trigger's `RAISE EXCEPTION 'user_blocked'` to
/// [DataError.blocked]; null for any other error.
DataException? blockedErrorOf(Object error) {
  if (error is! PostgrestException) return null;
  const marker = 'user_blocked';
  final details = error.details;
  return error.message.contains(marker) ||
          (details is String && details.contains(marker))
      ? const DataException(DataError.blocked)
      : null;
}

/// The `court_type` part of a `matches` insert: empty when there is no type
/// or the column doesn't exist yet.
Map<String, Object> courtTypeInsertFields(CourtType? type,
        {bool columnExists = kMatchCourtTypeColumn}) =>
    {if (columnExists && type != null) 'court_type': type.name};

/// The court as written into the opponent's request notification. Turkish
/// only, like all notification text (ADR-011); "any" adds nothing.
String courtWithTypeTr(String court, CourtType? type) => switch (type) {
      CourtType.outdoor => '$court (açık kort)',
      CourtType.indoor => '$court (kapalı kort)',
      _ => court,
    };

// ─── Mock implementation ──────────────────────────────────────────────────────
class MockDataService implements DataService {
  // Notifications are the one real (Supabase-backed) slice of this
  // otherwise-mock DataService — see CLAUDE.md's Data Layer section and
  // the result-confirmation feature that needed opponents to actually
  // see their "please confirm" alert in the running app.
  List<AppNotification> _cachedNotifs = [];
  Player? _currentPlayer;
  List<Conversation> _cachedConversations = [];
  List<MatchSession> _cachedUpcomingSessions = [];
  List<Lobby> _cachedLobbies = [];

  final ValueNotifier<int> _unreadNotifier = ValueNotifier(0);
  final ValueNotifier<int> _unreadMessagesNotifier = ValueNotifier(0);
  final ValueNotifier<int> _cacheVersion = ValueNotifier(0);

  MockDataService() {
    unawaited(_refreshNotifications());
  }

  @override
  ValueNotifier<int> get unreadNotifier => _unreadNotifier;

  @override
  ValueNotifier<int> get unreadMessagesNotifier => _unreadMessagesNotifier;

  void _countUnreadMessages() {
    final uid = currentUserId;
    _unreadMessagesNotifier.value = _cachedConversations.fold(
        0, (sum, c) => sum + c.unreadCount(uid));
  }

  @override
  ValueNotifier<int> get cacheVersion => _cacheVersion;

  Player _playerFromRow(Map<String, dynamic> row, double myNtrp) {
    final ntrp = (row['ntrp_rating'] as num?)?.toDouble() ?? 3.0;
    final diff = (ntrp - myNtrp).abs();
    final score = (100 - diff * 40).clamp(0, 100).round();
    return Player.fromJson({...row, 'ntrp_rating': ntrp, 'match_score': score});
  }


  Player _guestPlayer(String? name, String? phone) {
    final displayName = (name != null && name.isNotEmpty) ? name : 'Misafir Oyuncu';
    return Player(
      id: 'guest:${phone ?? displayName}',
      name: displayName,
      initials: initialsOf(displayName),
      ntrpRating: 3.0,
      location: '',
    );
  }

  Future<double> _fetchMyNtrp(String uid) async {
    try {
      final me = await supabase
          .from('profiles')
          .select('ntrp_rating')
          .eq('id', uid)
          .maybeSingle();
      return (me?['ntrp_rating'] as num?)?.toDouble() ?? 3.0;
    } catch (_) {
      return 3.0;
    }
  }

  @override
  Future<void> warmCache() async {
    try {
      final uid = supabase.auth.currentUser?.id;
      final myNtrp = uid == null ? 3.0 : await _fetchMyNtrp(uid);
      _myNtrp = myNtrp;
      await Future.wait([
        // Reload: my location (and so my city) may have just changed.
        _reloadCourtSuggestions(),
        _refreshCurrentPlayer(uid),
        _refreshConversations(myNtrp),
        _refreshUpcomingSessions(myNtrp),
        _refreshLobbies(),
        // The constructor's fetch can run before login (uid == null) and
        // cache an empty list — reload once we know who's signed in.
        _refreshNotifications(),
        _refreshBlocks(),
      ]);
    } catch (e) {
      debugPrint('CACHE WARM ERROR: $e');
    } finally {
      _cacheVersion.value++;
    }
  }

  double _myNtrp = 3.0;
  bool _liveRefreshing = false;

  @override
  Future<void> refreshLive() async {
    if (_liveRefreshing) return; // a slow poll must not stack up behind itself
    _liveRefreshing = true;
    try {
      final before = _liveSignature();
      await Future.wait([
        _refreshConversations(_myNtrp),
        _refreshUpcomingSessions(_myNtrp),
        _refreshLobbies(),
        _refreshNotifications(),
        _refreshBlocks(),
      ]);
      // Only rebuild the IndexedStack tabs when a poll actually saw a change.
      if (_liveSignature() != before) _cacheVersion.value++;
    } catch (e) {
      debugPrint('LIVE REFRESH ERROR: $e');
    } finally {
      _liveRefreshing = false;
    }
  }

  String _liveSignature() => [
        for (final c in _cachedConversations)
          '${c.id}:${c.lastMessage?.id}:${c.lastMessage?.isRead}:${c.unread}',
        for (final s in _cachedUpcomingSessions)
          '${s.id}:${s.status.name}:${s.result != null}',
        for (final n in _cachedNotifs) '${n.id}:${n.isRead}',
        for (final b in _cachedLobbies)
          '${b.id}:${b.status}:${b.pendingCount}:${b.acceptedCount}',
        ...(_blockedByMe.toList()..sort()),
      ].join('|');

  @override
  Future<void> deleteAccount() async {
    if (supabase.auth.currentUser == null) {
      throw const DataException(DataError.notSignedIn);
    }
    try {
      await supabase.rpc('delete_my_account');
    } catch (e) {
      debugPrint('DELETE ACCOUNT ERROR: $e');
      throw const DataException(DataError.deleteAccountFailed);
    }
    unawaited(analyticsService.logAccountDeleted());
  }

  @override
  Future<void> sendMessage({
    required String receiverId,
    required String text,
  }) async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) throw const DataException(DataError.notSignedIn);
    if (!isUuid(receiverId)) {
      throw const DataException(DataError.recipientNotRegistered);
    }
    try {
      await supabase.from('messages').insert({
        'sender_id': uid,
        'receiver_id': receiverId,
        'text': text,
      });
    } on PostgrestException catch (e) {
      throw blockedErrorOf(e) ?? e;
    }
    unawaited(analyticsService.logMessageSent());
    // The insert succeeded — a failed re-read must not surface as "unsent"
    // (the user would retry and duplicate it); the next poll catches up.
    try {
      await Future.wait([
        _refreshThread(receiverId),
        _refreshConversations(_myNtrp),
      ]);
    } catch (e) {
      debugPrint('CONVERSATIONS REFRESH ERROR: $e');
    }
    _cacheVersion.value++;
  }

  // ─── Threads ───────────────────────────────────────────────────────────────
  static const _threadPageSize = 50;

  /// Loaded messages per counterpart, oldest → newest.
  final Map<String, List<ChatMessage>> _threads = {};

  /// Whose threads [_threads] holds — a different signed-in user must never
  /// see them (a merge never drops messages, so they'd stick around).
  String? _threadsOwner;

  /// Per counterpart: only the most recently started refresh may write.
  final Map<String, int> _threadFetchSeq = {};

  Map<String, List<ChatMessage>> get _threadCache {
    final uid = currentUserId;
    if (_threadsOwner != uid) {
      _threads.clear();
      _threadFetchSeq.clear();
      _threadsOwner = uid;
    }
    return _threads;
  }

  /// Messages between me and [otherId], newest first.
  PostgrestFilterBuilder<PostgrestList> _threadQuery(
          String uid, String otherId) =>
      supabase
      .from('messages')
      .select()
      .or('and(sender_id.eq.$uid,receiver_id.eq.$otherId),'
          'and(sender_id.eq.$otherId,receiver_id.eq.$uid)');

  @override
  List<ChatMessage> getThread(String otherId) =>
      List.unmodifiable(_threadCache[otherId] ?? const <ChatMessage>[]);

  @override
  Future<void> refreshThread(String otherId) async {
    try {
      if (await _refreshThread(otherId)) _cacheVersion.value++;
    } catch (e) {
      debugPrint('THREAD REFRESH ERROR: $e');
    }
  }

  /// Latest page merged into the cache; true when the thread changed.
  Future<bool> _refreshThread(String otherId) async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null || !isUuid(otherId)) return false;
    final seq = (_threadFetchSeq[otherId] ?? 0) + 1;
    _threadFetchSeq[otherId] = seq;
    final rows = await _threadQuery(uid, otherId)
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .limit(_threadPageSize);
    // Superseded, or another user signed in meanwhile (which resets seq).
    if (currentUserId != uid || _threadFetchSeq[otherId] != seq) return false;
    return _applyToThread(
        otherId,
        rows,
        (before, page) =>
            applyLatestPage(before, page, pageSize: _threadPageSize));
  }

  bool _applyToThread(
    String otherId,
    List rows,
    List<ChatMessage> Function(List<ChatMessage> before, List<ChatMessage> page)
        apply,
  ) {
    final cache = _threadCache;
    final before = cache[otherId] ?? const <ChatMessage>[];
    final after = apply(before, [
      for (final r in rows) ChatMessage.fromRow(Map<String, dynamic>.from(r as Map)),
    ]);
    cache[otherId] = after;
    return threadSignature(after) != threadSignature(before);
  }

  @override
  Future<bool> loadOlderMessages(String otherId) async {
    try {
      final uid = supabase.auth.currentUser?.id;
      final loaded = _threadCache[otherId];
      if (uid == null) return false;
      // Nothing loaded yet (first fetch pending or failed): nothing to page
      // back from, but older messages may well exist.
      if (loaded == null || loaded.isEmpty) return true;
      // `lte` on the oldest timestamp rounded up a millisecond: web's
      // DateTime drops microseconds, so a strict `lt` could skip a message
      // in the same millisecond. Already-loaded rows are deduped by id.
      final cursor = loaded.first.timestamp
          .toUtc()
          .add(const Duration(milliseconds: 1))
          .toIso8601String();
      final rows = await _threadQuery(uid, otherId)
          .lte('created_at', cursor)
          .order('created_at', ascending: false)
          .order('id', ascending: false)
          .limit(_threadPageSize);
      if (currentUserId != uid) return false; // another user signed in meanwhile
      final countBefore = (_threadCache[otherId] ?? const []).length;
      final changed = _applyToThread(otherId, rows, mergeThread);
      final added = (_threadCache[otherId] ?? const []).length - countBefore;
      if (changed) _cacheVersion.value++;
      return added > 0 && rows.length == _threadPageSize;
    } catch (e) {
      debugPrint('OLDER MESSAGES ERROR: $e');
      return true;
    }
  }

  Future<void> _refreshCurrentPlayer(String? uid) async {
    if (uid == null) {
      _currentPlayer = null;
      return;
    }
    try {
      final row =
          await supabase.from('profiles').select().eq('id', uid).maybeSingle();
      _currentPlayer =
          row != null ? Player.fromJson(Map<String, dynamic>.from(row)) : null;
    } catch (e) {
      debugPrint('CURRENT PLAYER FETCH ERROR: $e');
    }
  }

  // A poll that started before sendMessage() can finish after it; only the
  // most recently *started* fetch may overwrite the cache.
  int _conversationsFetchSeq = 0;

  Future<void> _refreshConversations(double myNtrp) async {
    final seq = ++_conversationsFetchSeq;
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) {
      _cachedConversations = [];
      _countUnreadMessages();
      return;
    }
    // One row per counterpart, newest first; rows with no receiver yet
    // (guest opponents) are skipped server-side.
    final rows = [
      for (final r in await supabase
          .rpc('my_conversations', params: {'p_limit': 200}) as List)
        Map<String, dynamic>.from(r as Map),
    ];
    if (rows.isEmpty) {
      if (seq == _conversationsFetchSeq) {
        _cachedConversations = [];
        _countUnreadMessages();
      }
      return;
    }
    // Chunks of 50 ids keep each request URL short (200 uuids ≈ 7.5 KB).
    final ids = [for (final r in rows) r['other_id'] as String];
    final profileChunks = await Future.wait([
      for (var i = 0; i < ids.length; i += 50)
        supabase
            .from('profiles')
            .select()
            .inFilter('id', ids.sublist(i, (i + 50).clamp(0, ids.length))),
    ]);
    if (seq != _conversationsFetchSeq) return; // superseded by a newer fetch
    final profileById = {
      for (final chunk in profileChunks)
        for (final r in chunk)
          r['id'] as String: _playerFromRow(Map<String, dynamic>.from(r), myNtrp),
    };
    _cachedConversations = [
      for (final r in rows)
        // Skip a counterpart whose profile is missing/deleted.
        if (profileById[r['other_id']] case final other?)
          Conversation.fromInboxRow(r, other),
    ];
    _countUnreadMessages();
  }

  Future<void> _refreshUpcomingSessions(double myNtrp) async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) {
      _cachedUpcomingSessions = [];
      return;
    }
    final rows = await supabase
        .from('matches')
        .select()
        .or('player1_id.eq.$uid,player2_id.eq.$uid')
        .order('date_time');
    final opponentIds = <String>{};
    for (final r in rows as List) {
      final row = Map<String, dynamic>.from(r as Map);
      final oppId = row['player1_id'] == uid
          ? row['player2_id'] as String?
          : row['player1_id'] as String?;
      if (oppId != null) opponentIds.add(oppId);
    }
    var profileById = <String, Player>{};
    if (opponentIds.isNotEmpty) {
      final profileRows =
          await supabase.from('profiles').select().inFilter('id', opponentIds.toList());
      profileById = {
        for (final r in profileRows as List)
          (r as Map)['id'] as String: _playerFromRow(Map<String, dynamic>.from(r), myNtrp),
      };
    }
    _cachedUpcomingSessions = (rows as List).map((r) {
      final row = Map<String, dynamic>.from(r as Map);
      final oppId = row['player1_id'] == uid
          ? row['player2_id'] as String?
          : row['player1_id'] as String?;
      final opponent = (oppId != null ? profileById[oppId] : null) ??
          _guestPlayer(row['opponent_name'] as String?, row['opponent_phone'] as String?);
      final sets = row['sets'];
      return MatchSession(
        id: row['id'] as String,
        opponent: opponent,
        isRequester: row['player1_id'] == uid,
        lobbyId: row['lobby_id'] as String?,
        dateTime: DateTime.parse(row['date_time'] as String),
        court: row['court'] as String? ?? '',
        courtType: courtTypeFromDb(row['court_type']),
        status: MatchStatus.values.firstWhere(
          (e) => e.name == row['status'],
          orElse: () => MatchStatus.pending,
        ),
        format: MatchFormat.values.firstWhere(
          (e) => e.name == row['format'],
          orElse: () => MatchFormat.singles,
        ),
        result: sets != null
            ? MatchResult(
                winnerId: row['winner_id'] as String? ?? '',
                sets: (sets as List)
                    .map((s) => SetScore.fromJson(Map<String, dynamic>.from(s as Map)))
                    .toList(),
                ratingDelta: (row['rating_delta'] as num?)?.toDouble() ?? 0,
              )
            : null,
      );
    }).toList();
  }

  AppNotification _notifFromRow(Map<String, dynamic> r) => AppNotification(
        id: r['id'] as String,
        type: NotifType.values.firstWhere(
          (e) => e.name == r['type'],
          orElse: () => NotifType.reminder,
        ),
        title: r['title'] as String,
        body: r['body'] as String,
        timestamp: DateTime.parse(r['created_at'] as String),
        isRead: r['is_read'] as bool? ?? false,
        avatarInitials: r['avatar_initials'] as String?,
        avatarColor: r['avatar_color'] as String?,
        actionId: r['action_id'] as String?,
      );

  Future<void> _refreshNotifications() async {
    // Wraps the `supabase` access itself, not just the query — Supabase
    // may not be initialized yet (e.g. widget tests never call
    // Supabase.initialize()), which throws synchronously on first touch.
    try {
      final uid = supabase.auth.currentUser?.id;
      if (uid == null) {
        _cachedNotifs = [];
        _unreadNotifier.value = 0;
        return;
      }
      // The list is capped, so the badge comes from its own count query.
      final (rows, unread) = await (
        supabase
            .from('notifications')
            .select()
            .eq('user_id', uid)
            .order('created_at', ascending: false)
            .limit(50),
        supabase
            .from('notifications')
            .count(CountOption.exact)
            .eq('user_id', uid)
            .eq('is_read', false),
      ).wait;
      _cachedNotifs = rows.map(_notifFromRow).toList();
      _unreadNotifier.value = unread;
    } catch (e) {
      debugPrint('NOTIFICATIONS FETCH ERROR: $e');
    }
  }

  @override
  String get currentUserId {
    // Supabase isn't initialized in widget tests; the getter touching it
    // throws there, so fall back to the 'me' sentinel like "no session".
    try {
      return supabase.auth.currentUser?.id ?? 'me';
    } catch (_) {
      return 'me';
    }
  }

  @override
  Future<PlayerPage> fetchPlayers({
    String? skill,
    String query = '',
    String sort = 'match',
    int offset = 0,
    int limit = 20,
  }) async {
    final String? uid;
    try {
      uid = supabase.auth.currentUser?.id;
    } catch (_) {
      return const PlayerPage(players: []); // Supabase not initialized (tests)
    }
    if (uid == null) return const PlayerPage(players: []);
    final range = Player.ntrpRangeOf(skill);
    final q = query.trim();
    final rows = await supabase.rpc('list_players', params: {
      'p_min_ntrp': range.min,
      'p_max_ntrp': range.max,
      'p_query': q.isEmpty ? null : q,
      'p_location_codes': q.isEmpty ? null : countryCodesMatching(q),
      'p_sort': sort,
      'p_limit': limit,
      'p_offset': offset,
    }) as List;
    if (rows.isEmpty) return const PlayerPage(players: []);
    final page = [
      for (final r in rows) Map<String, dynamic>.from(r as Map),
    ];
    return PlayerPage(
      players: page.map(_playerFromListRow).toList(),
      total: (page.first['total_count'] as num?)?.toInt(),
    );
  }

  /// A `list_players` row: the profile row plus the server's match score.
  Player _playerFromListRow(Map<String, dynamic> row) {
    final profile = Map<String, dynamic>.from(row['profile'] as Map);
    return Player.fromJson({
      ...profile,
      'ntrp_rating': (profile['ntrp_rating'] as num?)?.toDouble() ?? 3.0,
      'match_score': (row['match_score'] as num?)?.toInt() ?? 0,
    });
  }

  @override
  Future<Player?> getPlayer(String id) async {
    if (!isUuid(id)) return null;
    final row =
        await supabase.from('profiles').select().eq('id', id).maybeSingle();
    if (row == null) return null;
    return _playerFromRow(Map<String, dynamic>.from(row), _myNtrp);
  }

  @override
  Player? getCurrentPlayer() => _currentPlayer;

  @override
  List<Conversation> getConversations() => _cachedConversations;

  @override
  List<MatchSession> getUpcomingSessions() => _cachedUpcomingSessions;

  @override
  List<Lobby> getLobbies() => _cachedLobbies;

  @override
  Future<Lobby?> getLobby(String lobbyId) async {
    if (!isUuid(lobbyId)) return null;
    final row = await supabase
        .from('lobbies')
        .select()
        .eq('id', lobbyId)
        .maybeSingle();
    if (row == null) return null;
    final lobby = Lobby.fromJson(Map<String, dynamic>.from(row));
    // RLS also returns the creator's own closed/cancelled lobbies, and
    // nothing closes a lobby whose time has passed — an old link must not
    // offer to join a game that's over.
    final over = lobby.dateTime?.isBefore(DateTime.now()) ?? false;
    final open = lobby.status == 'open' || lobby.status == 'full';
    return open && !over ? lobby : null;
  }

  Future<void> _refreshLobbies() async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) {
      _cachedLobbies = [];
      return;
    }
    try {
      // Nothing closes a lobby once its time has passed, so leave those out
      // here (as getLobby does for invite links) — no Join on a game that's over.
      final rows = await supabase
          .from('lobbies')
          .select()
          .inFilter('status', ['open', 'full'])
          .or('is_public.eq.true,creator_id.eq.$uid')
          .gte('date_time', DateTime.now().toUtc().toIso8601String())
          .order('date_time');
      _cachedLobbies = (rows as List)
          .map((r) => Lobby.fromJson(Map<String, dynamic>.from(r as Map)))
          .toList();
    } catch (e) {
      // Keep the last good list: a flaky poll must not blank the lobby row.
      debugPrint('LOBBIES REFRESH ERROR: $e');
    }
  }

  @override
  Future<List<AppNotification>> getNotifications() async {
    await _refreshNotifications();
    return List.from(_cachedNotifs);
  }

  @override
  int getUnreadCount() => _unreadNotifier.value;

  @override
  Future<void> markAllRead() async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) return;
    await supabase
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', uid)
        .eq('is_read', false);
    await _refreshNotifications();
  }

  @override
  Future<void> confirmResult({
    required String matchId,
    required String notificationId,
  }) async {
    await supabase.from('matches').update({
      'result_status': 'confirmed',
      'result_confirmed_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', matchId);
    unawaited(analyticsService.logResultConfirmed());
    await _retireResultNotification(notificationId, confirmed: true);
    await _refreshNotifications();
  }

  /// Rewrites the answered `resultPending` notification (like
  /// [respondToMatchRequest] does for requests) so the Onayla / İtiraz Et
  /// buttons don't come back on reload. The match is already updated, so a
  /// failure here must not throw.
  Future<void> _retireResultNotification(String notificationId,
      {required bool confirmed}) async {
    try {
      await supabase
          .from('notifications')
          .update(answeredResultNotificationUpdate(confirmed: confirmed))
          .eq('id', notificationId);
    } catch (e) {
      debugPrint('RESULT NOTIFICATION UPDATE ERROR: $e');
      try {
        await supabase
            .from('notifications')
            .update({'is_read': true}).eq('id', notificationId);
      } catch (e) {
        debugPrint('RESULT NOTIFICATION MARK READ ERROR: $e');
      }
    }
  }

  @override
  Future<void> respondToMatchRequest({
    required String matchId,
    String? notificationId,
    required bool accept,
  }) async {
    // RLS filters UPDATEs silently (0 rows, no error) — select the row back
    // so a policy that doesn't let player2 update is reported, not hidden.
    // Only a still-pending request can be answered (a lobby close or a
    // withdrawn request must not be revived by a stale Kabul button).
    final List updated;
    try {
      updated = await supabase
          .from('matches')
          .update({'status': accept ? 'confirmed' : 'cancelled'})
          .eq('id', matchId)
          .eq('status', 'pending')
          .select('player1_id, court');
    } on PostgrestException catch (e) {
      throw _lobbyError(e) ?? e;
    }
    if (updated.isEmpty) {
      throw const DataException(DataError.matchUpdateDenied);
    }
    unawaited(analyticsService.logMatchRequestResponded(accepted: accept));
    notificationId ??= await _requestNotificationId(matchId);
    final match = Map<String, dynamic>.from(updated.first as Map);
    await _notifyRequesterOfResponse(
      matchId: matchId,
      requesterId: match['player1_id'] as String,
      court: match['court'] as String? ?? '',
      accept: accept,
    );
    // The match is already updated, so a failure here must not throw.
    // Rewriting the type is what hides the accept/decline buttons on reload.
    final nid = notificationId;
    if (nid != null) {
      try {
        await supabase.from('notifications').update({
          'type': accept ? 'matchConfirmed' : 'matchDeclined',
          'title': accept ? 'Maç Kabul Edildi' : 'Maç Reddedildi',
          'is_read': true,
        }).eq('id', nid);
      } catch (e) {
        debugPrint('MATCH REQUEST NOTIFICATION UPDATE ERROR: $e');
        try {
          await supabase
              .from('notifications')
              .update({'is_read': true}).eq('id', nid);
        } catch (e) {
          debugPrint('MATCH REQUEST NOTIFICATION MARK READ ERROR: $e');
        }
      }
    }
    await refreshLive();
  }

  @override
  Future<void> disputeResult({
    required String matchId,
    required String notificationId,
  }) async {
    await supabase.from('matches').update({
      'result_status': 'disputed',
    }).eq('id', matchId);
    unawaited(analyticsService.logResultDisputed());
    await _retireResultNotification(notificationId, confirmed: false);
    await _refreshNotifications();
  }

  final Map<String, bool> _notifPrefs = {
    'match_requests': true,
    'match_confirmations': true,
    'match_reminders': true,
    'match_cancellations': true,
    'messages': true,
    'new_reviews': true,
    'result_confirmed': true,
    'nearby_players': false,
    'marketing': false,
  };

  @override
  Map<String, bool> getNotifPrefs() => Map.from(_notifPrefs);

  @override
  void saveNotifPrefs(Map<String, bool> prefs) => _notifPrefs.addAll(prefs);

  @override
  void markConversationRead(String conversationId) {
    final uid = currentUserId;
    bool unreadIn(ChatMessage m) => m.senderId != uid && !m.isRead;
    ChatMessage read(ChatMessage m) => unreadIn(m)
        ? ChatMessage(
            id: m.id,
            senderId: m.senderId,
            text: m.text,
            timestamp: m.timestamp,
            isRead: true,
          )
        : m;
    final i = _cachedConversations.indexWhere((c) => c.id == conversationId);
    final thread = _threadCache[conversationId];
    final inboxUnread = i >= 0 && _cachedConversations[i].unread > 0;
    final threadUnread = thread?.any(unreadIn) ?? false;
    // Show it read at once; the server catches up (RLS: "Receiver can mark
    // as read"). Called on every chat refresh, so only when something's new.
    if (!inboxUnread && !threadUnread) return;
    if (i >= 0) {
      final c = _cachedConversations[i];
      _cachedConversations[i] = Conversation(
        id: c.id,
        other: c.other,
        isOnline: c.isOnline,
        messages: c.messages.map(read).toList(),
      );
    }
    if (thread != null) _threads[conversationId] = thread.map(read).toList();
    _countUnreadMessages();
    _cacheVersion.value++;
    unawaited(supabase
        .from('messages')
        .update({'is_read': true})
        .eq('receiver_id', uid)
        .eq('sender_id', conversationId)
        .eq('is_read', false)
        .then((_) {}, onError: (Object e) {
      debugPrint('MARK MESSAGES READ ERROR: $e');
    }));
  }

  @override
  bool isConversationRead(String conversationId) =>
      _cachedConversations
          .where((c) => c.id == conversationId)
          .every((c) => c.unreadCount(currentUserId) == 0);

  @override
  Future<void> updateMyProfile({
    required String name,
    required String location,
    required String about,
    required List<String> sports,
    required String? skillLevel,
    required List<String> availableDays,
    required List<String> timePrefs,
  }) async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) throw const DataException(DataError.notSignedIn);
    // Only reset ntrp_rating when the self-reported level actually changes,
    // so an unrelated edit (e.g. bio) doesn't wipe a rating earned in matches.
    final levelChanged =
        skillLevel != null && skillLevel != _currentPlayer?.skillLevel;
    await supabase.from('profiles').update({
      'name': name,
      'initials': initialsOf(name),
      'location': location,
      'about': about,
      'sports': sports,
      'skill_level': skillLevel,
      if (levelChanged) 'ntrp_rating': ntrpBySkillLevel[skillLevel],
      'available_days': availableDays,
      'time_prefs': timePrefs,
    }).eq('id', uid);
    await _refreshCurrentPlayer(uid);
    _cacheVersion.value++;
  }

  @override
  Future<bool> hasCompletedProfile() async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) return false;
    final row = await supabase
        .from('profiles')
        .select('name, location')
        .eq('id', uid)
        .maybeSingle();
    return isProfileComplete(
        row == null ? null : Map<String, dynamic>.from(row));
  }

  @override
  Future<bool> hasAcceptedTerms() async {
    if (!kTermsAcceptedColumn) return true;
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) throw const DataException(DataError.notSignedIn);
    final row = await supabase
        .from('profiles')
        .select('terms_accepted_at')
        .eq('id', uid)
        .maybeSingle();
    return row?['terms_accepted_at'] != null;
  }

  @override
  Future<void> acceptTerms() async {
    if (!kTermsAcceptedColumn) return;
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) throw const DataException(DataError.notSignedIn);
    await supabase.from('profiles').update({
      'terms_accepted_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', uid);
  }

  /// Maps the lobby trigger's `RAISE EXCEPTION 'lobby_…'` to a [DataError].
  DataException? _lobbyError(PostgrestException e) {
    final m = e.message;
    if (m.contains('lobby_queue_full')) {
      return const DataException(DataError.lobbyQueueFull);
    }
    if (m.contains('lobby_full')) return const DataException(DataError.lobbyFull);
    if (m.contains('lobby_closed') || m.contains('lobby_request_ended')) {
      return const DataException(DataError.lobbyClosed);
    }
    if (m.contains('lobby_already_requested')) {
      return const DataException(DataError.alreadyRequested);
    }
    if (m.contains('lobby_own')) return const DataException(DataError.ownLobby);
    return null;
  }

  Future<String?> _requestNotificationId(String matchId) async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) return null;
    try {
      final rows = await supabase
          .from('notifications')
          .select('id')
          .eq('user_id', uid)
          .eq('action_id', matchId)
          .eq('type', 'matchRequest')
          .limit(1);
      return (rows as List).isEmpty ? null : (rows.first as Map)['id'] as String;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> joinLobby({
    required String lobbyId,
    required String creatorId,
    required DateTime dateTime,
    required String court,
    required String sport,
    String source = 'list',
  }) async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) throw const DataException(DataError.notSignedIn);
    if (creatorId == uid) throw const DataException(DataError.ownLobby);
    if (!isUuid(creatorId)) {
      throw const DataException(DataError.recipientNotRegistered);
    }
    // The DB trigger enforces closed / full / 10-pending / duplicate under a
    // row lock, so two people tapping the last slot can't both get in.
    final Map<String, dynamic> inserted;
    try {
      inserted = await supabase.from('matches').insert({
        'player1_id': uid,
        'player2_id': creatorId,
        'lobby_id': lobbyId,
        'date_time': dateTime.toUtc().toIso8601String(),
        'court': court,
        'format': 'singles',
        'status': 'pending',
      }).select('id').single();
    } on PostgrestException catch (e) {
      throw blockedErrorOf(e) ?? _lobbyError(e) ?? e;
    }
    unawaited(analyticsService.logLobbyJoined(sport: sport, source: source));
    await _notifyMatchRequest(
      matchId: inserted['id'] as String,
      opponentId: creatorId,
      requesterId: uid,
      court: court,
      body: (name) => '$name, açtığın $sport maçına katılmak istiyor ($court).',
    );
    await _refreshUpcomingSessions(await _fetchMyNtrp(uid));
    await _refreshLobbies();
    _cacheVersion.value++;
  }

  @override
  Future<List<LobbyParticipant>> getLobbyParticipants(String lobbyId) async {
    final rows = await supabase
        .from('matches')
        .select('id, player1_id, status')
        .eq('lobby_id', lobbyId)
        .inFilter('status', ['pending', 'confirmed'])
        .order('created_at');
    final list = (rows as List).map((r) => Map<String, dynamic>.from(r as Map)).toList();
    if (list.isEmpty) return [];
    final profiles = await supabase
        .from('profiles')
        .select()
        .inFilter('id', list.map((r) => r['player1_id'] as String).toList());
    final byId = {
      for (final r in profiles as List)
        (r as Map)['id'] as String: _playerFromRow(Map<String, dynamic>.from(r), _myNtrp),
    };
    return [
      for (final r in list)
        if (byId[r['player1_id']] != null)
          LobbyParticipant(
            matchId: r['id'] as String,
            player: byId[r['player1_id']]!,
            accepted: r['status'] == 'confirmed',
          ),
    ];
  }

  @override
  Future<void> removeFromLobby({required String matchId}) async {
    final updated = await supabase
        .from('matches')
        .update({'status': 'cancelled'})
        .eq('id', matchId)
        .eq('status', 'confirmed')
        .select('player1_id, court');
    if ((updated as List).isEmpty) {
      throw const DataException(DataError.matchUpdateDenied);
    }
    final requesterId = (updated.first as Map)['player1_id'] as String;
    // Same insert path as accept/decline replies (RLS: player2 → player1).
    try {
      final name = _currentPlayer?.name ?? 'Organizatör';
      await supabase.from('notifications').insert({
        'user_id': requesterId,
        'type': 'matchDeclined',
        'title': 'Maçtan Çıkarıldın',
        'body': '$name seni maçtan çıkardı.',
        'avatar_initials': _currentPlayer?.initials,
        'avatar_color': _currentPlayer?.avatarGradientStart,
        'action_id': matchId,
      });
    } catch (e) {
      debugPrint('LOBBY REMOVE NOTIFICATION ERROR: $e');
    }
    await refreshLive();
    _cacheVersion.value++;
  }

  @override
  Future<void> closeLobby(String lobbyId) async {
    final updated = await supabase
        .from('lobbies')
        .update({'status': 'closed'})
        .eq('id', lobbyId)
        .select('id');
    if ((updated as List).isEmpty) {
      throw const DataException(DataError.matchUpdateDenied);
    }
    await refreshLive();
    _cacheVersion.value++;
  }

  @override
  Future<void> sendMatchRequest({
    required String opponentId,
    required DateTime proposedDate,
    required String court,
    required String format,
    CourtType? courtType,
  }) async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) throw const DataException(DataError.notSignedIn);
    final Map<String, dynamic> inserted;
    try {
      inserted = await supabase.from('matches').insert({
        'player1_id': uid,
        if (isUuid(opponentId)) 'player2_id': opponentId,
        'date_time': proposedDate.toUtc().toIso8601String(),
        'court': court,
        ...courtTypeInsertFields(courtType),
        'format': format,
        'status': 'pending',
      }).select('id').single();
    } on PostgrestException catch (e) {
      throw blockedErrorOf(e) ?? e;
    }
    unawaited(analyticsService.logMatchRequested(
      format: format,
      opponentType: isUuid(opponentId) ? 'registered' : 'guest',
    ));
    refreshCourtSuggestions();

    if (isUuid(opponentId)) {
      await _notifyMatchRequest(
        matchId: inserted['id'] as String,
        opponentId: opponentId,
        requesterId: uid,
        court: courtWithTypeTr(court, courtType),
      );
    }

    await _refreshUpcomingSessions(await _fetchMyNtrp(uid));
    _cacheVersion.value++;
  }

  // ─── Blocks (ADR-019) ───────────────────────────────────────────────────────
  /// Ids I blocked. Only my own rows: RLS hides who blocked me.
  Set<String> _blocks = {};

  /// Whose blocks [_blocks] holds — after an account switch a failed first
  /// refresh must not show the previous user's blocks.
  String? _blocksOwner;

  Set<String> get _blockedByMe {
    final uid = currentUserId;
    if (_blocksOwner != uid) {
      _blocks = {};
      _blocksOwner = uid;
    }
    return _blocks;
  }

  set _blockedByMe(Set<String> ids) {
    _blocksOwner = currentUserId;
    _blocks = ids;
  }

  Future<void> _refreshBlocks() async {
    if (!kBlocksTable) return;
    try {
      final uid = supabase.auth.currentUser?.id;
      if (uid == null) {
        _blockedByMe = {};
        return;
      }
      final rows = await supabase
          .from('blocks')
          .select('blocked_id')
          .eq('blocker_id', uid);
      if (currentUserId != uid) return; // another user signed in meanwhile
      _blockedByMe = {
        for (final r in rows) r['blocked_id'] as String,
      };
    } catch (e) {
      // Keep the last good set: a flaky poll must not bring the input back.
      debugPrint('BLOCKS REFRESH ERROR: $e');
    }
  }

  // Court suggestions: per user ([_courtSuggestionsUid]); a failed load
  // isn't cached, so the next call retries.
  String? _courtSuggestionsUid;
  CourtSuggestions? _courtSuggestions;
  Future<CourtSuggestions?>? _courtSuggestionsLoad;

  /// Drops the cache when another user signed in.
  void _checkCourtSuggestionsUser() {
    final uid = currentUserId;
    if (uid == _courtSuggestionsUid) return;
    _courtSuggestionsUid = uid;
    _courtSuggestions = null;
    _courtSuggestionsLoad = null;
  }

  @override
  String? get myCityKey =>
      _courtSuggestionsUid == currentUserId ? _courtSuggestions?.city : null;

  @override
  Future<CourtSuggestions> courtSuggestions() async {
    _checkCourtSuggestionsUser();
    return _courtSuggestions ?? await _loadCourtSuggestions();
  }

  @override
  void refreshCourtSuggestions() => unawaited(_reloadCourtSuggestions());

  /// Fetches again, keeping the last good value (and [myCityKey]) until the
  /// new one lands.
  Future<CourtSuggestions> _reloadCourtSuggestions() {
    _checkCourtSuggestionsUser();
    _courtSuggestionsLoad = null;
    return _loadCourtSuggestions();
  }

  Future<CourtSuggestions> _loadCourtSuggestions() async {
    final load = _courtSuggestionsLoad ??= _fetchCourtSuggestions();
    final result = await load;
    // A sign-out/sign-in or warmCache meanwhile started a newer load.
    if (identical(load, _courtSuggestionsLoad)) {
      _courtSuggestionsLoad = null;
      if (result != null) {
        final cityChanged = result.city != _courtSuggestions?.city;
        _courtSuggestions = result;
        // Açık Maçlar's city filter reads myCityKey.
        if (cityChanged) _cacheVersion.value++;
      }
    }
    return result ?? _courtSuggestions ?? CourtSuggestions.empty;
  }

  Future<CourtSuggestions?> _fetchCourtSuggestions() async {
    try {
      final res =
          await supabase.rpc('court_suggestions', params: {'p_limit': 30});
      return CourtSuggestions.fromJson(res);
    } catch (e) {
      debugPrint('COURT SUGGESTIONS ERROR: $e');
      return null;
    }
  }

  @override
  bool isBlockedByMe(String userId) => _blockedByMe.contains(userId);

  @override
  Future<void> blockUser(String userId) async {
    if (!kBlocksTable) return;
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) throw const DataException(DataError.notSignedIn);
    if (!isUuid(userId) || userId == uid) {
      throw const DataException(DataError.recipientNotRegistered);
    }
    try {
      await supabase
          .from('blocks')
          .insert({'blocker_id': uid, 'blocked_id': userId});
    } on PostgrestException catch (e) {
      if (e.code != '23505') rethrow; // unique violation: already blocked
    }
    _blockedByMe = {..._blockedByMe, userId};
    // Requests between the two would otherwise stay answerable. The block
    // already holds, so a refused update must not fail it.
    try {
      await supabase
          .from('matches')
          .update({'status': 'cancelled'})
          .eq('status', 'pending')
          .or('and(player1_id.eq.$uid,player2_id.eq.$userId),'
              'and(player1_id.eq.$userId,player2_id.eq.$uid)');
    } catch (e) {
      debugPrint('BLOCK CANCEL PENDING ERROR: $e');
    }
    try {
      await Future.wait([
        _refreshConversations(_myNtrp),
        _refreshUpcomingSessions(_myNtrp),
      ]);
    } catch (e) {
      debugPrint('BLOCK REFRESH ERROR: $e');
    }
    _cacheVersion.value++;
  }

  @override
  Future<void> unblockUser(String userId) async {
    if (!kBlocksTable) return;
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) throw const DataException(DataError.notSignedIn);
    await supabase
        .from('blocks')
        .delete()
        .eq('blocker_id', uid)
        .eq('blocked_id', userId);
    _blockedByMe = {..._blockedByMe}..remove(userId);
    try {
      await _refreshConversations(_myNtrp);
    } catch (e) {
      debugPrint('UNBLOCK REFRESH ERROR: $e');
    }
    _cacheVersion.value++;
  }

  @override
  Future<List<Player>> getBlockedUsers() async {
    if (!kBlocksTable) return [];
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) return [];
    final rows = await supabase
        .from('blocks')
        .select('blocked_id')
        .eq('blocker_id', uid)
        .order('created_at', ascending: false);
    final ids = [for (final r in rows) r['blocked_id'] as String];
    if (currentUserId != uid) return []; // another user signed in meanwhile
    _blockedByMe = ids.toSet();
    if (ids.isEmpty) return [];
    final profileRows =
        await supabase.from('profiles').select().inFilter('id', ids);
    final byId = {
      for (final r in profileRows)
        r['id'] as String: _playerFromRow(Map<String, dynamic>.from(r), _myNtrp),
    };
    return [for (final id in ids) if (byId[id] case final p?) p];
  }

  @override
  Future<void> reportUser(
    String userId,
    String reason, {
    String? details,
    String? messageId,
    String? messageText,
    String? lobbyId,
  }) async {
    if (!kReportsTable) return;
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) throw const DataException(DataError.notSignedIn);
    // No .select(): clients have no SELECT on reports, so asking for the row
    // back would fail the insert.
    await supabase.from('reports').insert(reportInsertFields(
          myId: uid,
          userId: userId,
          reason: reason,
          details: details,
          messageId: messageId,
          messageText: messageText,
          lobbyId: lobbyId,
        ));
  }

  /// Tells the requester (player1) that their request was accepted/declined.
  /// Allowed by the "Opponent can notify requester of response" RLS policy
  /// (player2 of [matchId] → player1, matchConfirmed/matchDeclined only).
  Future<void> _notifyRequesterOfResponse({
    required String matchId,
    required String requesterId,
    required String court,
    required bool accept,
  }) async {
    try {
      final me = _currentPlayer;
      final name = me?.name ?? 'Rakibiniz';
      await supabase.from('notifications').insert({
        'user_id': requesterId,
        'type': accept ? 'matchConfirmed' : 'matchDeclined',
        'title': accept ? 'Maç İsteğin Kabul Edildi' : 'Maç İsteğin Reddedildi',
        'body': accept
            ? '$name $court maçını kabul etti. 🎾'
            : '$name $court maç isteğini reddetti.',
        'avatar_initials': me?.initials,
        'avatar_color': me?.avatarGradientStart,
        'action_id': matchId,
      });
    } catch (e) {
      // The response itself already succeeded; don't fail it over this.
      debugPrint('MATCH RESPONSE NOTIFICATION ERROR: $e');
    }
  }

  Future<void> _notifyMatchRequest({
    required String matchId,
    required String opponentId,
    required String requesterId,
    required String court,
    String Function(String name)? body,
  }) async {
    try {
      final me = await supabase
          .from('profiles')
          .select('name, initials, avatar_gradient_start')
          .eq('id', requesterId)
          .maybeSingle();
      final name = me?['name'] as String? ?? 'Bir oyuncu';
      await supabase.from('notifications').insert({
        'user_id': opponentId,
        'type': 'matchRequest',
        'title': 'Yeni Maç İsteği',
        'body': body?.call(name) ?? '$name sizinle $court için maç yapmak istiyor.',
        'avatar_initials': me?['initials'],
        'avatar_color': me?['avatar_gradient_start'],
        'action_id': matchId,
      });
    } catch (e) {
      // Match request itself already succeeded; a failed notification
      // insert shouldn't surface as a failure to the requester.
      debugPrint('MATCH REQUEST NOTIFICATION ERROR: $e');
    }
  }
}

/// Fields written to a `resultPending` notification once its result is
/// confirmed or disputed: the `notif_type` values `resultConfirmed` /
/// `resultDisputed` have no actions. Text is Turkish by design (ADR-011).
Map<String, Object> answeredResultNotificationUpdate(
        {required bool confirmed}) =>
    {
      'type': confirmed
          ? NotifType.resultConfirmed.name
          : NotifType.resultDisputed.name,
      'title': confirmed ? 'Sonuç Onaylandı' : 'Sonuca İtiraz Edildi',
      'body': confirmed
          ? 'Maç sonucunu onayladın.'
          : 'Maç sonucuna itiraz ettin.',
      'is_read': true,
    };

// ─── Global accessor ──────────────────────────────────────────────────────────
// Swap MockDataService → SupabaseDataService here when ready.
// ignore: library_private_types_in_public_api
final DataService dataService = MockDataService();
