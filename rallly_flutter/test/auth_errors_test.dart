import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/l10n/app_localizations_tr.dart';
import 'package:rallly/utils/auth_errors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  final l = AppLocalizationsTr();

  final cases = <(String?, String, String)>[
    ('over_email_send_rate_limit',
        'For security purposes, you can only request this after 49 seconds.',
        l.authErrorRateLimit),
    ('over_request_rate_limit', 'Request rate limit reached', l.authErrorRateLimit),
    (null, 'Email rate limit exceeded', l.authErrorRateLimit),
    (null, 'For security purposes, you can only request this after 5 seconds.',
        l.authErrorRateLimit),
    (null, 'Too many requests', l.authErrorRateLimit),
    ('otp_disabled', 'Signups not allowed for otp', l.authErrorNoAccount),
    ('user_not_found', 'whatever', l.authErrorNoAccount),
    (null, 'User not found', l.authErrorNoAccount),
    ('otp_expired', 'Token has expired or is invalid',
        l.authErrorCodeInvalidOrExpired),
    ('otp_invalid', 'nope', l.authErrorCodeInvalidOrExpired),
    (null, 'Token has expired or is invalid', l.authErrorCodeInvalidOrExpired),
    // Generic validation code: also returned by verify, so no email-specific text.
    ('validation_failed', 'Unable to validate email address: invalid format',
        l.authErrorGeneric),
    ('email_address_invalid', 'Email address "x" is invalid',
        l.authErrorInvalidEmail),
    // Code-less email-format message must not read as a bad OTP code.
    (null, 'Unable to validate email address: invalid format',
        l.authErrorGeneric),
    // Unmapped errors must not leak raw English.
    ('unexpected_failure', 'Database error saving new user', l.authErrorGeneric),
    (null, 'Something exploded', l.authErrorGeneric),
  ];

  for (final (code, message, expected) in cases) {
    test('[$code] "$message"', () {
      expect(
          authErrorMessage(l, AuthException(message, code: code)), expected);
    });
  }
}
