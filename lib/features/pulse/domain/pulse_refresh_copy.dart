// lib/features/pulse/domain/pulse_refresh_copy.dart
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FunctionException;

/// What the Pulse screen says when a refresh fails. The server enforces the
/// 24 h limit (429 with `retry_after_seconds`); nothing else about the error
/// is ever shown.
String pulseRefreshMessage(AppLocalizations loc, Object error) {
  if (error is FunctionException && error.status == 429) {
    final details = error.details;
    final seconds =
        details is Map
            ? (details['retry_after_seconds'] as num?)?.toInt()
            : null;
    final s = seconds ?? 86400;
    if (s <= 3600) return loc.pulse_refreshUnderHour;
    return loc.pulse_refreshInHours((s / 3600).ceil());
  }
  return loc.pulse_refreshFailed;
}
