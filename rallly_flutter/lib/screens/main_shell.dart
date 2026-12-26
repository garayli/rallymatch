import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/clarity_service.dart';
import '../services/data_service.dart';
import '../services/push_service.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/onboarding_overlay.dart';
import '../widgets/install_banner.dart';
import '../widgets/clarity_consent_dialog.dart';
import '../main.dart' show CourtThemeProvider;
import 'match_screen.dart';
import 'messages_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'create_game_screen.dart';
import 'open_lobby_screen.dart';
import 'open_matches_screen.dart';
import '../l10n/l10n.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  int _currentIndex = 0;

  // No Supabase Realtime yet — poll so messages, match requests and
  // notifications from the other player show up without an app restart.
  static const _livePollInterval = Duration(seconds: 10);
  Timer? _livePoll;

  // v2 key so users see the new onboarding tour once
  static const _prefsKey = 'onboarding_seen_v2';

  /// Prefs id of each tab's tour, in nav order. Ids were tab indices before
  /// Açık Maçlar came in as tab 1, so the old tabs keep theirs and the new
  /// one got '4': existing users only see the new tab's tour.
  static const _seenIds = ['0', '4', '1', '2', '3'];
  List<bool> _seen = List.filled(_seenIds.length, true);
  bool _prefsLoaded = false;
  bool _cacheLoaded = false;

  static const _screens = [
    MatchScreen(),
    OpenMatchesScreen(),
    MessagesScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // A push tap that cold-started the app asked for a tab already.
    _currentIndex = _takePushTab() ?? _currentIndex;
    pushService.openTab.addListener(_openPushTab);
    _loadSeenState();
    _warmCache();
  }

  @override
  void dispose() {
    pushService.openTab.removeListener(_openPushTab);
    WidgetsBinding.instance.removeObserver(this);
    _livePoll?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Don't poll in the background; catch up immediately on return.
    if (state == AppLifecycleState.resumed) {
      _startLivePoll();
      dataService.refreshLive();
    } else if (state == AppLifecycleState.paused) {
      _livePoll?.cancel();
    }
  }

  void _startLivePoll() {
    _livePoll?.cancel();
    _livePoll = Timer.periodic(
        _livePollInterval, (_) => dataService.refreshLive());
  }

  Future<void> _warmCache() async {
    await dataService.warmCache();
    if (!mounted) return;
    setState(() => _cacheLoaded = true);
    _startLivePoll();
    // Signed in with a saved profile: ask for push permission here, not on
    // the landing page, and save this device's token.
    unawaited(pushService.register());
    clarityService.start(context); // no-op unless the user opted in
    _maybeAskClarityConsent();
  }

  /// Asks about session recording once, after the Match-tab tour (two
  /// overlays at once would bury the question) and once the shell is ready.
  void _maybeAskClarityConsent() {
    if (!mounted || !_prefsLoaded || !_cacheLoaded || !_seen[0]) return;
    askClarityConsentIfNeeded(context);
  }

  /// A tapped push asks for a tab (Messages / Bildirimler).
  void _openPushTab() {
    final tab = _takePushTab();
    if (tab != null && mounted) setState(() => _currentIndex = tab);
  }

  int? _takePushTab() {
    final tab = pushService.openTab.value;
    if (tab != null) pushService.openTab.value = null;
    return tab;
  }

  Future<void> _loadSeenState() async {
    final prefs = await SharedPreferences.getInstance();
    final seenIndices = prefs.getStringList(_prefsKey) ?? [];
    if (!mounted) return;
    setState(() {
      _seen = [for (final id in _seenIds) seenIndices.contains(id)];
      _prefsLoaded = true;
    });
    _maybeAskClarityConsent();
  }

  Future<void> _dismissOverlay(int tabIndex) async {
    setState(() => _seen[tabIndex] = true);
    final prefs = await SharedPreferences.getInstance();
    final seenIndices = prefs.getStringList(_prefsKey) ?? [];
    final id = _seenIds[tabIndex];
    if (!seenIndices.contains(id)) {
      seenIndices.add(id);
      await prefs.setStringList(_prefsKey, seenIndices);
    }
    if (tabIndex == 0) _maybeAskClarityConsent();
  }

  @override
  Widget build(BuildContext context) {
    final cp = CourtThemeProvider.of(context);

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
    ));

    if (!_prefsLoaded || !_cacheLoaded) {
      return Scaffold(
        backgroundColor: cp.bg,
        body: Center(child: CircularProgressIndicator(color: cp.accent)),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),
          if (_prefsLoaded && !_seen[_currentIndex])
            OnboardingOverlay(
              content: tabOnboardingContent(context.l10n)[_currentIndex],
              onDismiss: () => _dismissOverlay(_currentIndex),
            ),
        ],
      ),

      // FAB on Rakip Bul (every kind of game) and Açık Maçlar (an open one).
      floatingActionButton: _currentIndex <= 1
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => _currentIndex == 0
                        ? const CreateGameScreen()
                        : const OpenLobbyScreen()),
              ),
              backgroundColor: cp.accent,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add, size: 20),
              label: Text(
                context.l10n.createMatchFab,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              elevation: 6,
              shape: const StadiumBorder(),
            )
          : null,

      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const InstallBanner(),
          Container(
            decoration: BoxDecoration(
              color: cp.surface,
              border: Border(top: BorderSide(color: cp.border)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x10000000),
                  blurRadius: 24,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 64,
                child: ValueListenableBuilder<int>(
                  valueListenable: dataService.unreadNotifier,
                  builder: (context, unreadCount, _) => Row(
                    children: [
                      _NavItem(
                        icon: Icons.sports_tennis_outlined,
                        activeIcon: Icons.sports_tennis,
                        label: context.l10n.navFindOpponent,
                        active: _currentIndex == 0,
                        cp: cp,
                        onTap: () => setState(() => _currentIndex = 0),
                      ),
                      _NavItem(
                        icon: Icons.groups_outlined,
                        activeIcon: Icons.groups,
                        label: context.l10n.navOpenMatches,
                        active: _currentIndex == 1,
                        cp: cp,
                        onTap: () => setState(() => _currentIndex = 1),
                      ),
                      // No render object in between, so _NavItem's Expanded
                      // still sizes against the Row.
                      ValueListenableBuilder<int>(
                        valueListenable: dataService.unreadMessagesNotifier,
                        builder: (context, unreadMessages, _) => _NavItem(
                          icon: Icons.chat_bubble_outline,
                          activeIcon: Icons.chat_bubble,
                          label: context.l10n.navMessages,
                          active: _currentIndex == 2,
                          badge: unreadMessages,
                          cp: cp,
                          onTap: () => setState(() => _currentIndex = 2),
                        ),
                      ),
                      _NavItem(
                        icon: Icons.notifications_outlined,
                        activeIcon: Icons.notifications,
                        label: context.l10n.navNotifications,
                        active: _currentIndex == 3,
                        badge: unreadCount,
                        cp: cp,
                        onTap: () => setState(() => _currentIndex = 3),
                      ),
                      _NavItem(
                        icon: Icons.person_outline,
                        activeIcon: Icons.person,
                        label: context.l10n.navProfile,
                        active: _currentIndex == 4,
                        cp: cp,
                        onTap: () => setState(() => _currentIndex = 4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final int badge;
  final CourtPalette cp;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.cp,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? cp.accent : cp.muted;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(active ? activeIcon : icon, color: color, size: 24),
                if (badge > 0)
                  PositionedDirectional(
                    top: -2, end: -4,
                    child: NotifBadge(count: badge),
                  ),
              ],
            ),
            const SizedBox(height: Spacing.xs),
            Text(
              label,
              // Five tabs at 360dp: long translations ellipsize, never wrap.
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                color: color,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
