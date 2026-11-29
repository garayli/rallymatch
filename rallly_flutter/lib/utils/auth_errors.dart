import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../l10n/l10n.dart';

/// Localized text for a Supabase [AuthException]. Matches `e.code` first, then
/// message wording; anything unknown becomes the generic message (the raw
/// English text is only logged).
String authErrorMessage(AppLocalizations l, AuthException e) {
  switch (e.code) {
    // "For security purposes, you can only request this after N seconds"
    // (a second tap within 60s) carries no "rate limit" wording, only a code.
    case 'over_email_send_rate_limit':
    case 'over_request_rate_limit':
      return l.authErrorRateLimit;
    // shouldCreateUser:false + unknown email → 422 otp_disabled.
    case 'otp_disabled':
    case 'user_not_found':
    case 'signup_disabled':
      return l.authErrorNoAccount;
    // Not 'validation_failed': it's Supabase's generic request-validation code
    // and can come back from the OTP screen too.
    case 'email_address_invalid':
      return l.authErrorInvalidEmail;
    case 'otp_expired':
    case 'otp_invalid':
      return l.authErrorCodeInvalidOrExpired;
  }
  final lower = e.message.toLowerCase();
  if (lower.contains('rate limit') ||
      lower.contains('email rate') ||
      lower.contains('too many') ||
      lower.contains('for security purposes')) {
    return l.authErrorRateLimit;
  }
  if (lower.contains('signups not allowed') ||
      lower.contains('user not found')) {
    return l.authErrorNoAccount;
  }
  if (lower.contains('token has expired') ||
      lower.contains('expired or is invalid')) {
    return l.authErrorCodeInvalidOrExpired;
  }
  debugPrint('Unmapped auth error: ${e.code} ${e.message}');
  return l.authErrorGeneric;
}
