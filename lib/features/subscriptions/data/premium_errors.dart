import 'package:supabase_flutter/supabase_flutter.dart';

/// What a premium start needs: Solo, or Couples (which includes Solo).
enum PremiumNeed { solo, couples }

PremiumNeed? _needNamed(Object? name) => switch (name) {
  'solo' => PremiumNeed.solo,
  'couples' => PremiumNeed.couples,
  _ => null,
};

/// An app error type that carries a premium refusal (the AI sheets' typed
/// errors), so [premiumNeedOf] recognises it once it has been mapped.
abstract interface class PremiumRequired {
  PremiumNeed get need;
}

/// Reads a server envelope's `need`; Couples when missing or unknown.
PremiumNeed premiumNeedNamed(Object? name) =>
    _needNamed(name) ?? PremiumNeed.couples;

/// The server refused a start for want of a plan: an edge function's 402
/// `{code: PREMIUM_REQUIRED, need}` or the database's
/// `subscriptions:premium_required:<need>`. Anything else is null, so the
/// caller shows its usual error.
PremiumNeed? premiumNeedOf(Object error) {
  if (error is PremiumRequired) return error.need;
  if (error is FunctionException) {
    final details = error.details;
    if (error.status != 402 || details is! Map) return null;
    if (details['code'] != 'PREMIUM_REQUIRED') return null;
    return _needNamed(details['need']);
  }
  if (error is PostgrestException) {
    final match = RegExp(
      r'subscriptions:premium_required:(solo|couples)',
    ).firstMatch(error.message);
    return match == null ? null : _needNamed(match.group(1));
  }
  return null;
}
