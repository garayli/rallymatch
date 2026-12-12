import 'package:flutter/material.dart';
import '../utils/text_direction.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/match_request_sheet.dart';
import '../models/models.dart';
import '../services/data_service.dart';
import '../main.dart' show CourtThemeProvider;
import 'player_profile_screen.dart';
import '../l10n/l10n.dart';
import '../data/locations.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _mapCtrl = MapController();

  // Used when the profile has no (or an unrecognised) location.
  static const _fallbackCenter = LatLng(41.0422, 29.0083); // Istanbul, Beşiktaş

  // The user's position, derived from profiles.location; null when unknown.
  LatLng? _userPos;
  // The location string _userPos was last resolved from.
  String? _resolvedLocation;
  // Bumped per lookup so a slow (city-list) lookup can't overwrite a newer one.
  int _lookup = 0;
  bool _mapReady = false;
  // First page of players (closest NTRP first) — only fills [_playerSpots].
  List<Player> _players = [];

  static LatLng? _toLatLng((double, double)? c) =>
      c == null ? null : LatLng(c.$1, c.$2);

  @override
  void initState() {
    super.initState();
    _resolvedLocation = dataService.getCurrentPlayer()?.location;
    // Türkiye/KKTC resolve at once; a city abroad needs the city list.
    _userPos = _toLatLng(locationCenterSync(_resolvedLocation));
    if (_userPos == null) _resolveUserPos(_resolvedLocation);
    dataService.cacheVersion.addListener(_onDataChanged);
    _loadPlayers();
  }

  Future<void> _loadPlayers() async {
    try {
      final page = await dataService.fetchPlayers(limit: _playerSpots.length);
      if (mounted) setState(() => _players = page.players);
    } catch (e) {
      debugPrint('MAP PLAYERS LOAD ERROR: $e');
    }
  }

  @override
  void dispose() {
    dataService.cacheVersion.removeListener(_onDataChanged);
    _mapCtrl.dispose();
    super.dispose();
  }

  // The profile can arrive (or change) after the screen is built.
  void _onDataChanged() {
    final location = dataService.getCurrentPlayer()?.location;
    if (location == _resolvedLocation) return;
    _resolvedLocation = location;
    _resolveUserPos(location);
  }

  Future<void> _resolveUserPos(String? location) async {
    final lookup = ++_lookup;
    final LatLng? pos;
    try {
      pos = _toLatLng(await locationCenter(location));
    } catch (e) {
      debugPrint('City list failed to load: $e');
      return;
    }
    if (!mounted || lookup != _lookup || pos == _userPos) return;
    setState(() => _userPos = pos);
    // Before the first frame the new initialCenter is enough.
    if (_mapReady) _mapCtrl.move(pos ?? _fallbackCenter, _mapCtrl.camera.zoom);
  }

  void _onMapReady() {
    _mapReady = true;
    // A lookup may have finished after initialCenter was applied.
    final pos = _userPos;
    if (pos != null && _mapCtrl.camera.center != pos) {
      _mapCtrl.move(pos, _mapCtrl.camera.zoom);
    }
  }

  // Placeholder pins until profiles carry real coordinates.
  static const _playerSpots = [
    LatLng(41.0422, 29.0083), // Beşiktaş
    LatLng(40.9901, 29.0278), // Kadıköy
    LatLng(41.0603, 28.9877), // Şişli
    LatLng(41.0230, 29.0154), // Üsküdar
  ];

  // Pairs spots with however many players are loaded — the live player list
  // can be shorter than the spot list.
  List<_MapPlayer> get _mapPlayers {
    final players = _players;
    return [
      for (var i = 0; i < players.length && i < _playerSpots.length; i++)
        _MapPlayer(pos: _playerSpots[i], player: players[i]),
    ];
  }

  static const _courts = [
    _MapCourt(pos: LatLng(41.0435, 29.0062), name: 'Beşiktaş JK Tenis Kortları'),
    _MapCourt(pos: LatLng(40.9755, 29.0540), name: 'Caddebostan Tenis Kortları'),
    _MapCourt(pos: LatLng(41.0680, 28.9989), name: 'Galatasaray Tenis Kulübü'),
    _MapCourt(pos: LatLng(41.0760, 29.0103), name: 'ENKA Spor Kortları'),
  ];

  @override
  Widget build(BuildContext context) {
    final userPos = _userPos;
    return Scaffold(
      backgroundColor: RallyColors.bg,
      appBar: AppBar(
        title: Text(context.l10n.nearbyPlayersTitle, style: const TextStyle(fontFamily: 'InstrumentSerif', fontSize: 22)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: userPos == null ? null : () => _mapCtrl.move(userPos, 14),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FlutterMap(
        mapController: _mapCtrl,
        options: MapOptions(
          initialCenter: userPos ?? _fallbackCenter,
          initialZoom: 13.5,
          onMapReady: _onMapReady,
          minZoom: 10,
          maxZoom: 18,
        ),
        children: [
          // OpenStreetMap tile layer
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'io.rallly.app',
          ),

          // Court markers
          MarkerLayer(
            markers: _courts.map((c) => Marker(
              point: c.pos,
              width: 36,
              height: 36,
              child: _CourtMarker(name: c.name),
            )).toList(),
          ),

          // Player markers
          MarkerLayer(
            markers: _mapPlayers.map((mp) => Marker(
              point: mp.pos,
              width: 56,
              height: 56,
              child: GestureDetector(
                onTap: () => _showPlayerSheet(mp.player),
                child: _PlayerMapMarker(player: mp.player),
              ),
            )).toList(),
          ),

          // "You are here" marker — only when the profile gives a position
          if (userPos != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: userPos,
                  width: 44,
                  height: 44,
                  child: const _YouMarker(),
                ),
              ],
            ),

          // Required credits for the tiles and the district coordinates
          const RichAttributionWidget(
            alignment: AttributionAlignment.bottomRight,
            attributions: [
              TextSourceAttribution('OpenStreetMap contributors'),
              TextSourceAttribution('GeoNames (CC BY 4.0)'),
            ],
          ),
        ],
      ),
    );
  }

  void _showPlayerSheet(Player player) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _PlayerMapSheet(
        player: player,
        onViewProfile: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PlayerProfileScreen(player: player)),
          );
        },
        onRequest: () {
          Navigator.pop(context);
          showMatchRequestSheet(context, player);
        },
      ),
    );
  }
}

// ─── Map marker widgets ───────────────────────────────────────────────────────
class _PlayerMapMarker extends StatelessWidget {
  final Player player;
  const _PlayerMapMarker({required this.player});

  static Color _hex(String hex) {
    final h = hex.replaceFirst('#', '');
    return Color(int.parse('FF$h', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_hex(player.avatarGradientStart), _hex(player.avatarGradientEnd)],
            ),
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))],
          ),
          child: Center(
            child: Text(player.initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
          ),
        ),
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 3)],
          ),
        ),
      ],
    );
  }
}

class _CourtMarker extends StatelessWidget {
  final String name;
  const _CourtMarker({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: RallyColors.accent3,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
      ),
      child: const Center(child: Text('🎾', style: TextStyle(fontSize: 14))),
    );
  }
}

class _YouMarker extends StatelessWidget {
  const _YouMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.blue.shade600,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
      ),
      child: Center(
        child: Text(context.l10n.mapMeMarker, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 10)),
      ),
    );
  }
}

// ─── Player bottom sheet ──────────────────────────────────────────────────────
class _PlayerMapSheet extends StatelessWidget {
  final Player player;
  final VoidCallback onViewProfile;
  final VoidCallback onRequest;

  const _PlayerMapSheet({
    required this.player,
    required this.onViewProfile,
    required this.onRequest,
  });

  @override
  Widget build(BuildContext context) {
    final cp = CourtThemeProvider.of(context);
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cp.bg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 6),
          Container(width: 36, height: 4, decoration: BoxDecoration(color: cp.muted2, borderRadius: BorderRadius.circular(2))),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    PlayerAvatar(
                      initials: player.initials,
                      gradientStart: player.avatarGradientStart,
                      gradientEnd: player.avatarGradientEnd,
                      size: 56,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(player.name, textDirection: textDirectionOf(player.name), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: cp.text), overflow: TextOverflow.ellipsis, maxLines: 1),
                              ),
                              const SizedBox(width: 8),
                              SkillBadge(label: player.skillLabel),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(displayLocation(player.location, context.languageCode), style: TextStyle(fontSize: 13, color: cp.muted), overflow: TextOverflow.ellipsis, maxLines: 1),
                        ],
                      ),
                    ),
                    MatchScoreBadge(score: player.matchScore),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: RallyButton(
                        label: context.l10n.viewProfile,
                        outlined: true,
                        onPressed: onViewProfile,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: RallyButton(
                        label: context.l10n.requestMatch,
                        onPressed: onRequest,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    ).animate().slideY(begin: 0.1, end: 0).fadeIn();
  }
}

// ─── Data classes ─────────────────────────────────────────────────────────────
class _MapPlayer {
  final LatLng pos;
  final Player player;
  const _MapPlayer({required this.pos, required this.player});
}

class _MapCourt {
  final LatLng pos;
  final String name;
  const _MapCourt({required this.pos, required this.name});
}
