import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/models/models.dart';
import 'package:rallly/utils/lobby_state.dart';

Lobby lobby({
  int capacity = 1,
  String status = 'open',
  int pending = 0,
  int accepted = 0,
}) =>
    Lobby(
      id: 'l1',
      creatorId: 'org',
      sport: 'Tenis',
      skillLevel: 'Her seviye',
      dateTime: DateTime(2026, 10, 10, 10),
      court: 'Kort 1',
      capacity: capacity,
      status: status,
      pendingCount: pending,
      acceptedCount: accepted,
    );

MatchSession request(MatchStatus status) => MatchSession(
      id: 'm1',
      opponent: const Player(
          id: 'org', name: 'Org', initials: 'O', ntrpRating: 3, location: ''),
      dateTime: DateTime(2026, 10, 10, 10),
      court: 'Kort 1',
      status: status,
      lobbyId: 'l1',
    );

void main() {
  test('capacity: players_needed, else the format rule (old builds)', () {
    Lobby parse(Map<String, dynamic> extra) => Lobby.fromJson(
        {'id': 'l1', 'creator_id': 'org', 'date_time': null, ...extra});
    expect(parse({'players_needed': 2, 'format': 'doubles'}).capacity, 2);
    expect(parse({'players_needed': 1, 'format': 'singles'}).capacity, 1);
    expect(parse({'players_needed': 3}).capacity, 3);
    // Lobbies created before players_needed existed (column NULL).
    expect(parse({'players_needed': null, 'format': 'doubles'}).capacity, 3);
    expect(parse({'format': 'singles'}).capacity, 1);
    expect(parse({}).capacity, 1);
  });

  test('organiser always sees own', () {
    expect(
        lobbyCardState(
            lobby(pending: 10, accepted: 1, status: 'full'), null, 'org'),
        LobbyCardState.own);
  });

  test('9 pending can still join, 10 cannot', () {
    expect(
        lobbyCardState(lobby(pending: 9), null, 'u'), LobbyCardState.canJoin);
    expect(lobbyCardState(lobby(pending: 10), null, 'u'),
        LobbyCardState.queueFull);
  });

  test('10 pending, 1 accepted (doubles) → 9 pending → one more can join', () {
    final b = lobby(capacity: 3, pending: 9, accepted: 1);
    expect(lobbyCardState(b, null, 'u'), LobbyCardState.canJoin);
  });

  test('roster full beats queue full for outsiders', () {
    final b = lobby(status: 'full', pending: 10, accepted: 1);
    expect(lobbyCardState(b, null, 'u'), LobbyCardState.rosterFull);
  });

  test('doubles needs 3 accepted to be full', () {
    expect(lobbyCardState(lobby(capacity: 3, accepted: 2), null, 'u'),
        LobbyCardState.canJoin);
    expect(lobbyCardState(lobby(capacity: 3, accepted: 3), null, 'u'),
        LobbyCardState.rosterFull);
  });

  test('own request wins over full', () {
    final full = lobby(status: 'full', pending: 10, accepted: 1);
    expect(lobbyCardState(full, request(MatchStatus.pending), 'u'),
        LobbyCardState.requested);
    expect(lobbyCardState(full, request(MatchStatus.confirmed), 'u'),
        LobbyCardState.joined);
  });
}
