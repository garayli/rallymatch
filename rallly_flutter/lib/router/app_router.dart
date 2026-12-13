import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart' show supabase;
import '../screens/landing_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/main_shell.dart';
import '../screens/notifications_screen.dart';
import '../screens/player_profile_screen.dart';
import '../screens/messages_screen.dart';
import '../screens/lobby_link_screen.dart';
import '../models/models.dart';
import '../services/analytics_service.dart';
import '../services/clarity_service.dart';
import '../services/data_service.dart';
import '../services/push_service.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/terms_consent.dart';

// ── Auth refresh listenable ───────────────────────────────────────────────────

class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream() {
    _sub = supabase.auth.onAuthStateChange.listen((state) {
      unawaited(analyticsService.setUserId(state.session?.user.id));
      clarityService.onAuthStateChange(state);
      notifyListeners();
    });
  }

  late final StreamSubscription<AuthState> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

// ── Route paths ───────────────────────────────────────────────────────────────

class AppRoutes {
  static const landing = '/';
  static const authEmail = '/auth/email';
  static const authOtp = '/auth/otp';
  static const signup = '/signup';
  static const home = '/home';
  static const notifications = '/home/notifications';
  static const player = '/home/player';
  static const conversation = '/home/conversation';
  /// `/l/<lobbyId>` — invite links (`lobbyLink()` in config/app_links.dart).
  static const lobby = '/l';
}

// ── Invite links ──────────────────────────────────────────────────────────────

/// An invite link whose visitor went to sign up / sign in. Kept through OTP
/// and the signup wizard, then [redirect] sends them back to it instead of
/// /home; [LobbyLinkScreen] clears it once it shows signed in.
String? _pendingLobbyLink;

void rememberLobbyLink(String location) => _pendingLobbyLink = location;

void clearPendingLobbyLink() => _pendingLobbyLink = null;

// ── Router ────────────────────────────────────────────────────────────────────

final _refreshListenable = _GoRouterRefreshStream();

final appRouter = GoRouter(
  initialLocation: AppRoutes.landing,
  refreshListenable: _refreshListenable,
  observers: [analyticsService.observer],
  redirect: (context, state) {
    final isLoggedIn = supabase.auth.currentSession != null;
    // Signup is post-auth onboarding (only reached after OTP verification),
    // not a pre-auth route — it must not be in the "bounce logged-in users
    // away" set below, or the auth-state redirect fires before the signup
    // wizard ever renders and skips profile setup entirely.
    final onPreAuth = state.matchedLocation == AppRoutes.landing ||
        state.matchedLocation.startsWith('/auth');
    // Invite links are public: signed out they show a preview to sign up from.
    final onLobbyLink =
        state.matchedLocation.startsWith('${AppRoutes.lobby}/');
    final onPublic = onPreAuth ||
        state.matchedLocation == AppRoutes.signup ||
        onLobbyLink;

    final pending = _pendingLobbyLink;
    if (isLoggedIn &&
        pending != null &&
        (onPreAuth || state.matchedLocation == AppRoutes.home)) {
      return pending;
    }
    if (isLoggedIn && onPreAuth) return AppRoutes.home;
    if (!isLoggedIn && !onPublic) return AppRoutes.landing;
    return null;
  },
  routes: [
    // ── Public routes ────────────────────────────────────────────────────────
    GoRoute(
      path: AppRoutes.landing,
      builder: (context, state) => LandingScreen(
        onGetStarted: () => context.go(
          AppRoutes.authEmail,
          extra: {'isSignUp': true},
        ),
        onSignIn: () => context.go(
          AppRoutes.authEmail,
          extra: {'isSignUp': false},
        ),
      ),
    ),

    GoRoute(
      path: AppRoutes.authEmail,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        final isSignUp = extra['isSignUp'] as bool? ?? true;
        return AuthEmailScreen(
          isSignUp: isSignUp,
          onOtpSent: (email) => context.go(
            AppRoutes.authOtp,
            extra: {'email': email, 'isSignUp': isSignUp},
          ),
          onBack: () => context.go(AppRoutes.landing),
        );
      },
    ),

    GoRoute(
      path: AppRoutes.authOtp,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        final email = extra['email'] as String? ?? '';
        final isSignUp = extra['isSignUp'] as bool? ?? true;
        return AuthOtpScreen(
          email: email,
          isSignUp: isSignUp,
          // /home decides: ProfileGate sends users without a saved profile
          // to the wizard, so "Başla" on an existing account can't re-run it
          // (and overwrite the profile).
          onVerified: () => context.go(AppRoutes.home),
          onBack: () => context.go(
            AppRoutes.authEmail,
            extra: {'isSignUp': isSignUp},
          ),
        );
      },
    ),

    GoRoute(
      path: AppRoutes.signup,
      builder: (context, state) => SignupScreen(
        onComplete: () => context.go(AppRoutes.home),
      ),
    ),

    GoRoute(
      path: '${AppRoutes.lobby}/:id',
      builder: (context, state) {
        final screen = LobbyLinkScreen(lobbyId: state.pathParameters['id']!);
        // Joining needs a saved profile (the gate runs the wizard first and
        // the pending link brings the player back); signed out it's a preview.
        return supabase.auth.currentSession != null
            ? ProfileGate(child: screen)
            : screen;
      },
    ),

    // ── Authenticated routes ─────────────────────────────────────────────────
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const ProfileGate(child: MainShell()),
    ),

    GoRoute(
      path: AppRoutes.notifications,
      builder: (context, state) => const NotificationsScreen(),
    ),

    GoRoute(
      path: AppRoutes.player,
      builder: (context, state) {
        final player = state.extra as Player;
        return PlayerProfileScreen(player: player);
      },
    ),

    GoRoute(
      path: AppRoutes.conversation,
      builder: (context, state) {
        final conversation = state.extra as Conversation;
        return ConversationScreen(conversation: conversation);
      },
    ),
  ],
);

// ── Profile gate ──────────────────────────────────────────────────────────────

/// What [ProfileGate] shows: the app, the signup wizard, or the one-time Terms
/// of Use step for an existing profile that never accepted them.
enum GateState { ok, needsProfile, needsTerms }

/// Sends a signed-in user whose profile was never saved (signup abandoned or
/// its save failed) back to the signup wizard instead of into an app that has
/// no profile to show, and asks a finished profile that hasn't accepted the
/// Terms of Use to accept them first (inline, no route). Works for every
/// entry — fresh OTP login, "sign in" on an unfinished account, or a restored
/// session on app start. The DataService calls are injectable for tests.
class ProfileGate extends StatefulWidget {
  final Widget child;
  final Future<bool> Function()? hasCompletedProfile;
  final Future<bool> Function()? hasAcceptedTerms;
  final Future<void> Function()? acceptTerms;
  final Future<void> Function()? signOut;
  final UrlLauncher launcher;

  const ProfileGate({
    super.key,
    required this.child,
    @visibleForTesting this.hasCompletedProfile,
    @visibleForTesting this.hasAcceptedTerms,
    @visibleForTesting this.acceptTerms,
    @visibleForTesting this.signOut,
    @visibleForTesting this.launcher = launchExternal,
  });

  @override
  State<ProfileGate> createState() => _ProfileGateState();
}

class _ProfileGateState extends State<ProfileGate> {
  GateState? _state;
  bool _ticked = false;
  bool _accepting = false;

  @override
  void initState() {
    super.initState();
    _check().then((s) {
      if (mounted) setState(() => _state = s);
    });
  }

  Future<GateState> _check() async {
    try {
      final complete =
          await (widget.hasCompletedProfile ?? dataService.hasCompletedProfile)();
      if (!complete) return GateState.needsProfile;
      final accepted =
          await (widget.hasAcceptedTerms ?? dataService.hasAcceptedTerms)();
      return accepted ? GateState.ok : GateState.needsTerms;
    } catch (e) {
      // Offline or a transient error must not lock anyone out of the app.
      debugPrint('PROFILE CHECK ERROR: $e');
      return GateState.ok;
    }
  }

  Future<void> _accept() async {
    setState(() => _accepting = true);
    try {
      await (widget.acceptTerms ?? dataService.acceptTerms)();
    } catch (e) {
      // Fail open like _check(): the step comes back on the next launch.
      debugPrint('ACCEPT TERMS ERROR: $e');
    }
    if (mounted) setState(() => _state = GateState.ok);
  }

  Future<void> _signOut() async {
    final hook = widget.signOut;
    if (hook != null) return hook();
    // Same as Profile → Sign out: drop the push token while the session is
    // still there. The auth listener then redirects to the landing page.
    try {
      await pushService.unregister();
    } catch (_) {}
    try {
      await supabase.auth.signOut();
    } catch (e) {
      // The local session is cleared even when the server call fails.
      debugPrint('SIGN OUT ERROR: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_state) {
      case null:
        return const Scaffold(
          backgroundColor: RallyColors.bg,
          body: Center(
              child: CircularProgressIndicator(color: RallyColors.accent)),
        );
      case GateState.needsProfile:
        // Can't navigate during build; hop to the next frame.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.go(AppRoutes.signup);
        });
        return const Scaffold(backgroundColor: RallyColors.bg);
      case GateState.needsTerms:
        return _termsStep(context);
      case GateState.ok:
        return widget.child;
    }
  }

  Widget _termsStep(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: RallyColors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                decoration: BoxDecoration(
                  color: RallyColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: RallyColors.border2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l.termsGateTitle,
                      style: const TextStyle(
                          fontFamily: 'InstrumentSerif',
                          fontSize: 28,
                          height: 1.1),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.termsGateBody,
                      style: const TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: RallyColors.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    TermsConsent(
                      value: _ticked,
                      onChanged: (v) => setState(() => _ticked = v),
                      launcher: widget.launcher,
                    ),
                    const SizedBox(height: 12),
                    RallyButton(
                      label: l.termsGateContinue,
                      onPressed: _ticked && !_accepting ? _accept : null,
                      loading: _accepting,
                    ),
                    const SizedBox(height: 4),
                    TextButton(
                      onPressed: _accepting ? null : _signOut,
                      child: Text(l.signOut),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
