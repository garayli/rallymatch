// Pre-deploy edge cases for PRs #31-#33 (pure logic, no theme / google_fonts).
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/data/locations.dart';
import 'package:rallly/l10n/app_localizations_en.dart';
import 'package:rallly/l10n/app_localizations_tr.dart';
import 'package:rallly/services/clarity_service.dart';
import 'package:rallly/utils/auth_errors.dart';
import 'package:rallly/utils/name_input.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('authErrorMessage extra cases', () {
    for (final l in [AppLocalizationsTr(), AppLocalizationsEn()]) {
      final loc = l.localeName;
      String m(String msg, [String? code]) =>
          authErrorMessage(l, AuthException(msg, code: code));

      test('[$loc] signup_disabled -> no account', () {
        expect(m('Signups not allowed for this instance', 'signup_disabled'),
            l.authErrorNoAccount);
        expect(m('Signups not allowed for this instance'), l.authErrorNoAccount);
      });

      test('[$loc] code wins over message wording', () {
        expect(m('Email rate limit exceeded', 'otp_expired'),
            l.authErrorCodeInvalidOrExpired);
        expect(m('Token has expired or is invalid', 'over_email_send_rate_limit'),
            l.authErrorRateLimit);
      });

      test('[$loc] unknown code falls back to narrow message match', () {
        expect(m('Token has expired or is invalid', 'some_new_code'),
            l.authErrorCodeInvalidOrExpired);
        expect(m('EMAIL RATE LIMIT EXCEEDED', 'x'), l.authErrorRateLimit);
      });

      test('[$loc] OTP-screen validation_failed / network-ish -> generic', () {
        expect(m('Verify requires either a token or a token hash',
            'validation_failed'), l.authErrorGeneric);
        expect(m('', null), l.authErrorGeneric);
        expect(m('Failed host lookup', null), l.authErrorGeneric);
      });
    }

    test('all mapped messages are distinct within and differ across tr/en', () {
      final tr = AppLocalizationsTr(), en = AppLocalizationsEn();
      final trMsgs = [
        tr.authErrorRateLimit, tr.authErrorNoAccount, tr.authErrorInvalidEmail,
        tr.authErrorCodeInvalidOrExpired, tr.authErrorGeneric,
      ];
      final enMsgs = [
        en.authErrorRateLimit, en.authErrorNoAccount, en.authErrorInvalidEmail,
        en.authErrorCodeInvalidOrExpired, en.authErrorGeneric,
      ];
      expect(trMsgs.toSet().length, trMsgs.length);
      expect(enMsgs.toSet().length, enMsgs.length);
      for (var i = 0; i < trMsgs.length; i++) {
        expect(trMsgs[i], isNot(enMsgs[i]), reason: 'key #$i is not localized');
      }
    });
  });

  group('hasFullName extra cases', () {
    const cases = <String, bool>{
      'Özge Çelik': true,
      'İpek Işıl': true,
      'Ada\tYılmaz': true,
      'Ada\nYılmaz': true,
      'A Yılmaz': true,
      'A Y': true,
      '\t\n': false,
      'Ada\t': false,
      "Ada '": false,
      'Ada ’’': false,
      'Ada-Yılmaz': false, // hyphenated is one word
    };
    cases.forEach((input, expected) {
      test('${input.replaceAll('\t', r'\t').replaceAll('\n', r'\n')} -> $expected',
          () => expect(hasFullName(input), expected));
    });
  });

  group('displayLocation (Türkiye) extra cases', () {
    test('uppercase / lowercase dotless-ı / extra spaces still map Merkez', () {
      expect(displayLocation('MERKEZ, ADIYAMAN', 'tr'), 'Adıyaman');
      expect(displayLocation('  Merkez ,   Adıyaman  ', 'tr'), 'Adıyaman');
      expect(displayLocation('Merkez,Adıyaman', 'tr'), 'Adıyaman');
      expect(displayLocation('merkez, adıyaman', 'tr'), 'Adıyaman');
    });

    test('non-Merkez canonicalisation is not applied (display unchanged)', () {
      expect(displayLocation('pendik, istanbul', 'tr'), 'pendik, istanbul');
    });

    test('Merkez in a province without a Merkez district stays', () {
      expect(displayLocation('Merkez, İstanbul', 'tr'), 'Merkez, İstanbul');
    });

    test('legacy / malformed text unchanged', () {
      expect(displayLocation('Merkez', 'tr'), 'Merkez');
      expect(displayLocation('Merkez, Adıyaman, Türkiye', 'tr'),
          'Merkez, Adıyaman, Türkiye');
      expect(displayLocation(', Adıyaman', 'tr'), ', Adıyaman');
      expect(displayLocation('   ', 'tr'), '   ');
    });
  });

  group('clarity onAuthStateChange for every event', () {
    final session = Session(
      accessToken: 't',
      tokenType: 'bearer',
      user: const User(
          id: 'u', appMetadata: {}, userMetadata: {}, aud: 'authenticated',
          createdAt: '2026-01-01T00:00:00Z'),
    );

    // Only these (event / session) pairs reset consent; userDeleted
    // intentionally does not (signOut emits signedOut, which resets).
    const resetting = {
      'signedOut/no session',
      'signedOut/session',
      'initialSession/no session',
    };

    late List<String> calls;
    setUp(() {
      clarityService.consent.value = null;
      calls = [];
      clarityService
        ..sdkInitialize = ((_, __) => true)
        ..sdkResume = (() => true)
        ..sdkConsent = ((a) {
          calls.add('consent:$a');
          return true;
        })
        ..sdkPause = (() {
          calls.add('pause');
          return true;
        });
    });

    for (final event in AuthChangeEvent.values) {
      for (final s in [null, 'session']) {
        final resets = resetting.contains('${event.name}/${s ?? 'no session'}');
        test('${event.name} with ${s ?? 'no session'} -> '
            '${resets ? 'reset' : 'kept'}', () async {
          SharedPreferences.setMockInitialValues({'clarity_consent': true});
          await clarityService.load();
          expect(clarityService.consent.value, isTrue);
          clarityService.onAuthStateChange(
              AuthState(event, s == null ? null : session));
          await Future<void>.delayed(Duration.zero);
          final prefs = await SharedPreferences.getInstance();
          if (resets) {
            expect(clarityService.consent.value, isNull);
            expect(prefs.containsKey('clarity_consent'), isFalse);
          } else {
            expect(clarityService.consent.value, isTrue);
            expect(prefs.getBool('clarity_consent'), isTrue);
            expect(calls, isEmpty);
          }
        });
      }
    }
  });
}
