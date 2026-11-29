import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthChangeEvent, AuthState;
import '../config/clarity_config.dart';
import 'clarity_sdk.dart';

/// Opt-in session recording through Microsoft Clarity (ADR-017).
///
/// Nothing is captured until the user says yes: [consent] is `null` until they
/// answer, and the SDK is only initialised once it is `true`. Turning it off
/// later pauses capture and tells Clarity the consent was withdrawn. Like
/// [AnalyticsService], every call swallows its own errors so a recording
/// problem can never break a user flow.
class ClarityService {
  ClarityService._();
  static final ClarityService instance = ClarityService._();

  static const _prefsKey = 'clarity_consent';

  /// Clarity has no web SDK, and without a project ID there is nothing to
  /// send to — in both cases the whole feature (including the prompt) is off.
  bool get available =>
      clarityProjectId.isNotEmpty &&
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// `null` = not asked yet, `true` = recording allowed, `false` = declined.
  final ValueNotifier<bool?> consent = ValueNotifier<bool?>(null);

  bool _started = false;

  // SDK calls, swappable so tests can see what was sent.
  @visibleForTesting
  bool Function(BuildContext, String) sdkInitialize = clarityInitialize;
  @visibleForTesting
  bool Function(bool) sdkConsent = clarityConsent;
  @visibleForTesting
  bool Function() sdkPause = clarityPause;
  @visibleForTesting
  bool Function() sdkResume = clarityResume;

  /// Reads the saved answer. Called once before `runApp`.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      consent.value = prefs.getBool(_prefsKey);
    } catch (e) {
      debugPrint('CLARITY ERROR (load): $e');
    }
  }

  /// Saves the user's answer and starts or pauses recording to match.
  /// [context] must belong to a mounted widget under the app (the SDK needs
  /// it to find the screen to record).
  Future<void> setConsent(bool allowed, BuildContext context) async {
    consent.value = allowed;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefsKey, allowed);
    } catch (e) {
      debugPrint('CLARITY ERROR (save): $e');
    }
    if (!allowed) {
      _stop(); // withdrawing must work even if the screen has gone
    } else if (context.mounted) {
      start(context);
    }
  }

  /// Fed every auth event by the router's listener. Consent belongs to a
  /// person, not the device, so any sign-out — tapped, account deleted, token
  /// revoked elsewhere, failed refresh — forgets it and the next user is
  /// asked. A cold start with no usable saved session counts too: a corrupt
  /// saved session signs out during `Supabase.initialize`, before the router
  /// subscribes, and the stream only replays the latest event
  /// (`initialSession` with no session). An expired one that can't be
  /// refreshed emits `signedOut` later.
  void onAuthStateChange(AuthState state) {
    final signedOut = state.event == AuthChangeEvent.signedOut ||
        (state.event == AuthChangeEvent.initialSession &&
            state.session == null);
    if (signedOut) unawaited(reset());
  }

  /// Stops recording (synchronously, before any await) and forgets the answer.
  Future<void> reset() async {
    _stop();
    consent.value = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsKey);
    } catch (e) {
      debugPrint('CLARITY ERROR (reset): $e');
    }
  }

  /// Starts recording if the user has opted in. Safe to call repeatedly.
  void start(BuildContext context) {
    if (!available || consent.value != true) return;
    try {
      if (!_started) {
        _started = sdkInitialize(context, clarityProjectId);
      } else {
        sdkResume();
      }
      sdkConsent(true);
    } catch (e) {
      debugPrint('CLARITY ERROR (start): $e');
    }
  }

  void _stop() {
    if (!_started) return;
    try {
      sdkConsent(false);
      sdkPause();
    } catch (e) {
      debugPrint('CLARITY ERROR (stop): $e');
    }
  }
}

final clarityService = ClarityService.instance;
