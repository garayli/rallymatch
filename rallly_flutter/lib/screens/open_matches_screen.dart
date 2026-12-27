import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/locations.dart' show displayCityKey;
import '../l10n/l10n.dart';
import '../l10n/option_labels.dart';
import '../main.dart' show CourtThemeProvider;
import '../models/models.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import '../utils/lobby_state.dart';
import '../widgets/lobby_actions.dart';
import '../widgets/lobby_manage_sheet.dart';
import 'open_lobby_screen.dart';

/// "Açık Maçlar" tab: the user's own open matches first, then everyone
/// else's, which can be filtered and sorted (client-side over the cached
/// list; the query already returns them soonest first). Creating one is the
/// shell's FAB on this tab.
class OpenMatchesScreen extends StatefulWidget {
  const OpenMatchesScreen({super.key});

  @override
  State<OpenMatchesScreen> createState() => _OpenMatchesScreenState();
}

enum _DateFilter { all, today, next7Days }

enum _Sort { soonest, mostSpots }

/// Filters for other players' open matches. Values are the raw lobby values
/// written to Supabase ('Tenis', 'Orta Seviye', …), never localized labels.
class _Filters {
  final String? sport;
  final _DateFilter date;
  final String? level;

  /// Players the organiser looks for (the lobby's capacity), 1–3.
  final int? players;

  /// Every city, or (the default) only my city — see [cityKey].
  final bool allCities;
  const _Filters({
    this.sport,
    this.date = _DateFilter.all,
    this.level,
    this.players,
    this.allCities = false,
  });

  bool get isDefault => !hasNonCityFilter && !allCities;

  /// Whether anything besides the city is set.
  bool get hasNonCityFilter =>
      sport != null ||
      date != _DateFilter.all ||
      level != null ||
      players != null;

  /// These filters, over every city.
  _Filters withAllCities() => _Filters(
      sport: sport,
      date: date,
      level: level,
      players: players,
      allCities: true);

  /// The city lobbies must be in: [myCity] unless [allCities] (null = any
  /// city; also while my city is unknown).
  String? cityKey(String? myCity) => allCities ? null : myCity;

  bool matches(Lobby lobby, DateTime now, String? myCity) {
    final city = cityKey(myCity);
    // Lobbies without a city (older rows) show only under "all cities".
    if (city != null && lobby.city != city) return false;
    if (sport != null && lobby.sport != sport) return false;
    // An open-level match ('Her seviye') suits every level.
    if (level != null &&
        lobby.skillLevel != level &&
        lobby.skillLevel != 'Her seviye') {
      return false;
    }
    if (players != null && lobby.capacity != players) return false;
    final dt = lobby.dateTime;
    return switch (date) {
      _DateFilter.all => true,
      _DateFilter.today => dt != null &&
          dt.year == now.year &&
          dt.month == now.month &&
          dt.day == now.day,
      _DateFilter.next7Days =>
        dt != null && dt.isBefore(now.add(const Duration(days: 7))),
    };
  }
}

class _OpenMatchesScreenState extends State<OpenMatchesScreen> {
  _Filters _filters = const _Filters();
  _Sort _sort = _Sort.soonest;

  /// Others' matches after filters and sort. The cached list is soonest
  /// first; "most spots" keeps that order among equals.
  List<Lobby> _visible(List<Lobby> others, String? myCity) {
    final now = DateTime.now();
    final list = [
      for (final (i, lobby) in others.indexed)
        if (_filters.matches(lobby, now, myCity)) (i, lobby)
    ];
    if (_sort == _Sort.mostSpots) {
      int spots(Lobby l) => l.capacity - l.acceptedCount;
      list.sort((a, b) {
        final bySpots = spots(b.$2).compareTo(spots(a.$2));
        return bySpots != 0 ? bySpots : a.$1.compareTo(b.$1);
      });
    }
    return [for (final (_, lobby) in list) lobby];
  }

  void _openFilters(CourtPalette cp, String? myCity) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _FilterSheet(
          cp: cp,
          myCity: myCity,
          initial: _filters,
          onApply: (f) => setState(() => _filters = f),
        ),
      );

  void _openSort(CourtPalette cp) => showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (_) => _SortSheet(
          cp: cp,
          current: _sort,
          onPick: (s) => setState(() => _sort = s),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final cp = CourtThemeProvider.of(context);
    final l = context.l10n;
    return Scaffold(
      backgroundColor: cp.bg,
      appBar: AppBar(
        backgroundColor: cp.bg.withValues(alpha: 0.96),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          l.openMatchesTitle,
          style: TextStyle(
            fontFamily: 'InstrumentSerif',
            fontSize: 22,
            color: cp.text,
          ),
        ),
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: dataService.cacheVersion,
        builder: (context, _, __) {
          final lobbies = dataService.getLobbies();
          final me = dataService.currentUserId;
          final mine = [
            for (final x in lobbies)
              if (x.creatorId == me) x
          ];
          final others = [
            for (final x in lobbies)
              if (x.creatorId != me) x
          ];
          final myCity = dataService.myCityKey;
          final cityFilter = _filters.cityKey(myCity);
          final visible = _visible(others, myCity);
          Widget card(Lobby lobby, {bool showCity = false}) => Padding(
                padding: const EdgeInsets.only(bottom: Spacing.sm),
                child: _LobbyCard(
                    key: ValueKey(lobby.id),
                    lobby: lobby,
                    cp: cp,
                    showCity: showCity),
              );
          return RefreshIndicator(
            onRefresh: dataService.refreshLive,
            color: cp.accent,
            child: ListView(
              // Scrollable even when empty, so pull-to-refresh still works.
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsetsDirectional.fromSTEB(
                  Spacing.gutter, Spacing.md, Spacing.gutter, 100),
              children: [
                if (lobbies.isEmpty) _EmptyTile(cp: cp),
                if (mine.isNotEmpty) ...[
                  _Header(l.openMatchesMine, cp: cp),
                  for (final lobby in mine) card(lobby),
                  const SizedBox(height: Spacing.md),
                ],
                // Shown whenever the tab isn't empty, so a user with only
                // their own match sees the tab also lists other players'.
                if (lobbies.isNotEmpty) _Header(l.openMatchesOthers, cp: cp),
                if (mine.isNotEmpty && others.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Spacing.md),
                    child: Text(l.openMatchesNoOthers,
                        style: RallyType.bodySM.copyWith(color: cp.muted)),
                  ),
                // Nothing to filter without other matches: no pills then.
                if (others.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: Spacing.md),
                    child: Row(children: [
                      Expanded(
                        child: _Pill(
                          icon: Icons.tune,
                          label: l.filterTitle,
                          active: !_filters.isDefault,
                          cp: cp,
                          onTap: () => _openFilters(cp, myCity),
                        ),
                      ),
                      const SizedBox(width: Spacing.sm),
                      Expanded(
                        child: _Pill(
                          icon: Icons.swap_vert,
                          label: l.sort,
                          active: _sort != _Sort.soonest,
                          cp: cp,
                          onTap: () => _openSort(cp),
                        ),
                      ),
                    ]),
                  ),
                  if (visible.isEmpty)
                    _NoFilterMatch(
                      cp: cp,
                      city: cityFilter,
                      // Clearing keeps the default city filter: useless when
                      // that is all that's set.
                      onClear: cityFilter == null || _filters.hasNonCityFilter
                          ? () => setState(() => _filters = const _Filters())
                          : null,
                      onAllCities: cityFilter == null
                          ? null
                          : () => setState(
                              () => _filters = _filters.withAllCities()),
                    )
                  else
                    for (final lobby in visible)
                      card(lobby, showCity: cityFilter == null),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  final CourtPalette cp;
  const _Header(this.text, {required this.cp});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: Spacing.sm),
        child: Text(text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: RallyType.eyebrow
                .copyWith(color: cp.muted, letterSpacing: 1.4)),
      );
}

/// Filtrele / Sırala button, filled while it differs from the default.
class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final CourtPalette cp;
  final VoidCallback onTap;
  const _Pill({
    required this.icon,
    required this.label,
    required this.active,
    required this.cp,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = active ? Colors.white : cp.text2;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: active ? cp.accent : cp.surface,
          borderRadius: BorderRadius.circular(RallyRadius.pill),
          border: Border.all(color: active ? cp.accent : cp.border2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RallyType.bodySM
                      .copyWith(fontWeight: FontWeight.w600, color: fg)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Others exist but none pass the filters. [city] is the active city
/// filter; [onClear] / [onAllCities] are null when they wouldn't help.
class _NoFilterMatch extends StatelessWidget {
  final CourtPalette cp;
  final String? city;
  final VoidCallback? onClear;
  final VoidCallback? onAllCities;
  const _NoFilterMatch({
    required this.cp,
    required this.city,
    required this.onClear,
    required this.onAllCities,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final city = this.city;
    final onClear = this.onClear;
    final onAllCities = this.onAllCities;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
      child: Column(children: [
        Text(
            city != null && onClear == null
                ? l.openMatchesNoneInCity(
                    displayCityKey(city, context.languageCode))
                : l.openMatchesNoFilterMatch,
            textAlign: TextAlign.center,
            style: RallyType.bodySM.copyWith(color: cp.muted)),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: Spacing.sm,
          children: [
            if (onAllCities != null)
              TextButton(
                onPressed: onAllCities,
                child: Text(l.openMatchesAllCities,
                    style: TextStyle(color: cp.accent)),
              ),
            if (onClear != null)
              TextButton(
                onPressed: onClear,
                child: Text(l.clear, style: TextStyle(color: cp.accent)),
              ),
          ],
        ),
      ]),
    );
  }
}

/// Bottom-sheet frame shared by the filter and sort sheets.
class _Sheet extends StatelessWidget {
  final CourtPalette cp;
  final String title;
  final Widget? trailing;
  final List<Widget> children;
  const _Sheet({
    required this.cp,
    required this.title,
    required this.children,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Container(
      decoration: BoxDecoration(color: cp.bg, borderRadius: RR.sheetTop),
      padding: EdgeInsetsDirectional.fromSTEB(
          24, 12, 24, mq.viewInsets.bottom + mq.padding.bottom + 28),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: cp.muted2, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: Text(title,
                    style: RallyType.displaySM.copyWith(color: cp.text)),
              ),
              if (trailing != null) trailing!,
            ]),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// One single-choice row of pills (value null = "Tümü").
class _ChoiceRow<T> extends StatelessWidget {
  final CourtPalette cp;
  final String label;
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelect;
  const _ChoiceRow({
    required this.cp,
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: RallyType.titleSM.copyWith(color: cp.text)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (value, text) in options)
                GestureDetector(
                  onTap: () => onSelect(value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: value == selected ? cp.accent : cp.surface,
                      borderRadius: BorderRadius.circular(RallyRadius.pill),
                      border: Border.all(
                          color: value == selected ? cp.accent : cp.border2),
                    ),
                    child: Text(text,
                        style: RallyType.bodySM.copyWith(
                            fontWeight: FontWeight.w600,
                            color:
                                value == selected ? Colors.white : cp.text2)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  final CourtPalette cp;

  /// My city key; null hides the city row.
  final String? myCity;
  final _Filters initial;
  final ValueChanged<_Filters> onApply;
  const _FilterSheet({
    required this.cp,
    required this.myCity,
    required this.initial,
    required this.onApply,
  });

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late _Filters _f = widget.initial;

  static const _levels = ['Başlangıç', 'Orta Seviye', 'İleri Seviye'];

  _Filters _with({
    Object? sport = _keep,
    _DateFilter? date,
    Object? level = _keep,
    Object? players = _keep,
    bool? allCities,
  }) =>
      _Filters(
        sport: identical(sport, _keep) ? _f.sport : sport as String?,
        date: date ?? _f.date,
        level: identical(level, _keep) ? _f.level : level as String?,
        players: identical(players, _keep) ? _f.players : players as int?,
        allCities: allCities ?? _f.allCities,
      );
  static const _keep = Object();

  @override
  Widget build(BuildContext context) {
    final cp = widget.cp;
    final l = context.l10n;
    final myCity = widget.myCity;
    return _Sheet(
      cp: cp,
      title: l.filterTitle,
      trailing: GestureDetector(
        onTap: () => setState(() => _f = const _Filters()),
        child: Text(l.clear,
            style: RallyType.bodySM
                .copyWith(color: cp.accent, fontWeight: FontWeight.w600)),
      ),
      children: [
        if (myCity != null)
          _ChoiceRow<bool>(
            cp: cp,
            label: l.openMatchesCityFilter,
            options: [
              (
                false,
                l.openMatchesMyCity(
                    displayCityKey(myCity, context.languageCode))
              ),
              (true, l.all),
            ],
            selected: _f.allCities,
            onSelect: (v) => setState(() => _f = _with(allCities: v)),
          ),
        _ChoiceRow<String?>(
          cp: cp,
          label: l.openMatchesSport,
          options: [
            (null, l.all),
            for (final s in lobbySportEmojis.keys) (s, sportLabel(l, s)),
          ],
          selected: _f.sport,
          onSelect: (v) => setState(() => _f = _with(sport: v)),
        ),
        _ChoiceRow<_DateFilter>(
          cp: cp,
          label: l.openMatchesDate,
          options: [
            (_DateFilter.all, l.all),
            (_DateFilter.today, l.groupToday),
            (_DateFilter.next7Days, l.openMatchesNext7Days),
          ],
          selected: _f.date,
          onSelect: (v) => setState(() => _f = _with(date: v)),
        ),
        _ChoiceRow<String?>(
          cp: cp,
          label: l.level,
          options: [
            (null, l.all),
            for (final s in _levels) (s, skillLevelLabel(l, s)),
          ],
          selected: _f.level,
          onSelect: (v) => setState(() => _f = _with(level: v)),
        ),
        _ChoiceRow<int?>(
          cp: cp,
          label: l.openMatchesPlayersFilter,
          options: [
            (null, l.all),
            for (final n in const [1, 2, 3]) (n, '$n'),
          ],
          selected: _f.players,
          onSelect: (v) => setState(() => _f = _with(players: v)),
        ),
        const SizedBox(height: 4),
        FilledButton(
          onPressed: () {
            widget.onApply(_f);
            Navigator.pop(context);
          },
          style: FilledButton.styleFrom(
            backgroundColor: cp.accent,
            minimumSize: const Size(double.infinity, 50),
          ),
          child: Text(l.apply),
        ),
      ],
    );
  }
}

class _SortSheet extends StatelessWidget {
  final CourtPalette cp;
  final _Sort current;
  final ValueChanged<_Sort> onPick;
  const _SortSheet(
      {required this.cp, required this.current, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _Sheet(
      cp: cp,
      title: l.sort,
      children: [
        for (final (value, text) in [
          (_Sort.soonest, l.openMatchesSortSoonest),
          (_Sort.mostSpots, l.openMatchesSortMostSpots),
        ])
          GestureDetector(
            onTap: () {
              onPick(value);
              Navigator.pop(context);
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: Spacing.sm),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: value == current ? cp.accentTint : cp.surface,
                borderRadius: BorderRadius.circular(RallyRadius.lg),
                border: Border.all(
                  color: value == current ? cp.accent : cp.border,
                  width: value == current ? 1.5 : 1,
                ),
              ),
              child: Row(children: [
                Expanded(
                  child: Text(text,
                      style: RallyType.titleMD.copyWith(
                          color: value == current ? cp.accentStrong : cp.text)),
                ),
                if (value == current)
                  Icon(Icons.check_circle, color: cp.accent, size: 20),
              ]),
            ),
          ),
      ],
    );
  }
}

/// No open lobbies: one tappable line that opens [OpenLobbyScreen].
class _EmptyTile extends StatelessWidget {
  final CourtPalette cp;
  const _EmptyTile({required this.cp});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cp.surface,
      borderRadius: BorderRadius.circular(RallyRadius.xl),
      child: InkWell(
        borderRadius: BorderRadius.circular(RallyRadius.xl),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const OpenLobbyScreen())),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(RallyRadius.xl),
            border: Border.all(color: cp.border),
          ),
          child: Row(children: [
            Icon(Icons.add_circle_outline, size: 20, color: cp.accent),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: Text(context.l10n.openLobbiesEmpty,
                  style: RallyType.bodySM.copyWith(color: cp.muted)),
            ),
          ]),
        ),
      ),
    );
  }
}

// ─── Open lobby card ──────────────────────────────────────────────────────────
class _LobbyCard extends StatefulWidget {
  final Lobby lobby;
  final CourtPalette cp;

  /// Adds the lobby's city to the court line (when listing every city).
  final bool showCity;
  const _LobbyCard(
      {super.key,
      required this.lobby,
      required this.cp,
      this.showCity = false});

  @override
  State<_LobbyCard> createState() => _LobbyCardState();
}

class _LobbyCardState extends State<_LobbyCard> {
  bool _joining = false;

  Lobby get lobby => widget.lobby;
  CourtPalette get cp => widget.cp;

  /// The viewer's own pending/confirmed request to this lobby, if any. State
  /// comes from the shared sessions cache, so it survives a reload and follows
  /// the organiser's accept/decline/remove.
  MatchSession? get _mine => dataService
      .getUpcomingSessions()
      .where((s) =>
          s.lobbyId == lobby.id &&
          s.isRequester &&
          (s.status == MatchStatus.pending ||
              s.status == MatchStatus.confirmed))
      .firstOrNull;

  Future<void> _join() async {
    setState(() => _joining = true);
    await joinLobbyWithFeedback(context, lobby, source: 'list');
    if (mounted) setState(() => _joining = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dt = lobby.dateTime;
    final state = lobbyCardState(lobby, _mine, dataService.currentUserId);
    final label = switch (state) {
      LobbyCardState.own => l.lobbyManage,
      LobbyCardState.canJoin => l.join,
      LobbyCardState.requested => l.lobbyRequested,
      LobbyCardState.joined => l.lobbyJoined,
      LobbyCardState.queueFull => l.lobbyQueueFull,
      LobbyCardState.rosterFull => l.lobbyRosterFull,
    };
    final VoidCallback? onPressed = switch (state) {
      LobbyCardState.own => () => showLobbyManageSheet(context, lobby),
      LobbyCardState.canJoin => (_joining || dt == null) ? null : _join,
      _ => null,
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cp.surface,
        borderRadius: BorderRadius.circular(RallyRadius.xl),
        border: Border.all(color: cp.border),
        boxShadow: RallyElevation.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(lobbySportEmojis[lobby.sport] ?? '🎾',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(sportLabel(l, lobby.sport),
                  style: RallyType.titleSM.copyWith(color: cp.text),
                  overflow: TextOverflow.ellipsis),
            ),
            if (dt != null) ...[
              const SizedBox(width: Spacing.sm),
              Text(
                  DateFormat('EEE d MMM, HH:mm', context.localeName).format(dt),
                  style: RallyType.caption
                      .copyWith(fontWeight: FontWeight.w700, color: cp.text)),
            ],
          ]),
          const SizedBox(height: 6),
          Wrap(spacing: 4, runSpacing: 4, children: [
            _chip(skillLevelLabel(l, lobby.skillLevel)),
            _chip(l.lobbyPlayersWanted(lobby.capacity)),
          ]),
          const SizedBox(height: 8),
          Text(
              switch (lobby.city) {
                final city? when widget.showCity =>
                  '${lobby.court} · ${displayCityKey(city, context.languageCode)}',
                _ => lobby.court,
              },
              style: RallyType.bodySM.copyWith(color: cp.muted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 3),
          Text(
            state == LobbyCardState.queueFull
                ? l.lobbyQueueFullHint
                : l.lobbyCounts(
                    lobby.acceptedCount, lobby.capacity, lobby.pendingCount),
            style: RallyType.caption.copyWith(color: cp.muted),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: FilledButton(
                onPressed: onPressed,
                style: FilledButton.styleFrom(
                  backgroundColor: cp.accent,
                  minimumSize: const Size(0, 36),
                  maximumSize: const Size(double.infinity, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: EdgeInsets.zero,
                  textStyle: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600),
                ),
                child: Text(label),
              ),
            ),
            const SizedBox(width: 6),
            Tooltip(
              message: l.lobbyShare,
              child: OutlinedButton(
                onPressed: () => shareLobby(context, lobby),
                style: OutlinedButton.styleFrom(
                  foregroundColor: cp.accentStrong,
                  side: BorderSide(color: cp.border),
                  minimumSize: const Size(36, 36),
                  maximumSize: const Size(36, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: EdgeInsets.zero,
                ),
                child: const Icon(Icons.ios_share, size: 16),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _chip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: cp.accentTint,
          borderRadius: BorderRadius.circular(RallyRadius.pill),
        ),
        child:
            Text(text, style: RallyType.micro.copyWith(color: cp.accentStrong)),
      );
}
