import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'firebase_options.dart';
import 'l10n/l10n.dart';
import 'theme/app_theme.dart';
import 'router/app_router.dart';
import 'services/clarity_sdk.dart' show ClarityMask;
import 'services/clarity_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Shared links are kortagel.com/l/<id>: without this the web router reads
  // only the #fragment and every link lands on the landing page. Firebase
  // Hosting already rewrites every path to index.html. No-op off the web.
  usePathUrlStrategy();

  // On Android the google-services plugin already creates [DEFAULT] natively
  // (google-services.json), so a second initializeApp throws duplicate-app.
  // On web Firebase is analytics-only: with no valid config, or when its SDK
  // can't load from gstatic (ad blockers), initializeApp throws or never
  // completes — run without analytics instead of a stuck splash screen.
  try {
    final init = Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await (kIsWeb ? init.timeout(const Duration(seconds: 4)) : init);
  } catch (e) {
    final duplicate = e is FirebaseException && e.code == 'duplicate-app';
    if (!duplicate && !kIsWeb) rethrow;
    if (!duplicate) debugPrint('Firebase disabled on web: $e');
  }

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnon,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
  );

  await initializeDateFormatting();
  await courtThemeNotifier.load();
  await localeNotifier.load();
  await clarityService.load();

  runApp(
    const CourtThemeProvider(
      child: ThemeModeProvider(
        child: RallyApp(),
      ),
    ),
  );
}

// Convenience accessor
final supabase = Supabase.instance.client;

// ── Court palette notifier ────────────────────────────────────────────────────
class CourtThemeNotifier extends ValueNotifier<CourtPalette> {
  CourtThemeNotifier() : super(CourtPalette.club);

  static const _prefsKey = 'court_theme';

  static const _byName = {
    'club': CourtPalette.club,
    'clay': CourtPalette.clay,
    'hard': CourtPalette.hard,
    'grass': CourtPalette.grass,
  };

  // Loads the last-selected court theme, called once before runApp.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKey);
    super.value = _byName[saved] ?? CourtPalette.club;
  }

  @override
  set value(CourtPalette newValue) {
    super.value = newValue;
    SharedPreferences.getInstance()
        .then((prefs) => prefs.setString(_prefsKey, newValue.theme.name));
  }
}

final courtThemeNotifier = CourtThemeNotifier();

class CourtThemeProvider extends StatelessWidget {
  final Widget child;
  const CourtThemeProvider({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<CourtPalette>(
      valueListenable: courtThemeNotifier,
      builder: (_, palette, __) => _CourtThemeScope(palette: palette, child: child),
    );
  }

  static CourtPalette of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CourtThemeScope>()!.palette;
}

class _CourtThemeScope extends InheritedWidget {
  final CourtPalette palette;
  const _CourtThemeScope({required this.palette, required super.child});

  @override
  bool updateShouldNotify(_CourtThemeScope old) => old.palette != palette;
}
// ─────────────────────────────────────────────────────────────────────────────

// ── App language ──────────────────────────────────────────────────────────────
/// The language picked in Profile → Language; null follows the device.
class LocaleNotifier extends ValueNotifier<Locale?> {
  LocaleNotifier() : super(null);

  static const _prefsKey = 'app_locale';

  // Loads the saved language, called once before runApp. A language that is
  // no longer supported falls back to the device's.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKey);
    super.value = AppLocalizations.supportedLocales
        .where((l) => l.languageCode == saved)
        .firstOrNull;
  }

  @override
  set value(Locale? newValue) {
    super.value = newValue;
    SharedPreferences.getInstance().then((prefs) => newValue == null
        ? prefs.remove(_prefsKey)
        : prefs.setString(_prefsKey, newValue.languageCode));
  }
}

final localeNotifier = LocaleNotifier();

/// The first of the device's languages the app supports (language code
/// match), else English — the most widely understood fallback.
Locale resolveAppLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  for (final p in preferred ?? const <Locale>[]) {
    for (final s in supported) {
      if (s.languageCode == p.languageCode) return s;
    }
  }
  return const Locale('en');
}
// ─────────────────────────────────────────────────────────────────────────────

// Lightweight ValueNotifier-based theme provider
class ThemeModeNotifier extends ValueNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system);
}

final themeModeNotifier = ThemeModeNotifier();

class ThemeModeProvider extends StatelessWidget {
  final Widget child;
  const ThemeModeProvider({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (_, mode, __) => _ThemeModeScope(mode: mode, child: child),
    );
  }
}

class _ThemeModeScope extends InheritedWidget {
  final ThemeMode mode;
  const _ThemeModeScope({required this.mode, required super.child});

  static _ThemeModeScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ThemeModeScope>()!;

  @override
  bool updateShouldNotify(_ThemeModeScope old) => old.mode != mode;
}

class RallyApp extends StatelessWidget {
  const RallyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = _ThemeModeScope.of(context).mode;

    // Rebuilds only the MaterialApp; appRouter (routerConfig) is a global.
    return ValueListenableBuilder<Locale?>(
      valueListenable: localeNotifier,
      builder: (_, locale, __) => MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appName,
        locale: locale,
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        // With [locale] set Flutter passes just that locale here.
        localeListResolutionCallback: resolveAppLocale,
        theme: RallyTheme.light,
        darkTheme: RallyTheme.dark,
        themeMode: themeMode,
        routerConfig: appRouter,
        // Mask every route, sheet and dialog from Clarity recordings (they all
        // render in the Navigator's overlay, inside this child). Pass-through
        // on web.
        builder: (context, child) =>
            ClarityMask(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
