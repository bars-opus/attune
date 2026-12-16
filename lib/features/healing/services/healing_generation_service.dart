import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HealingGenerationService {
  HealingGenerationService({required SupabaseClient supabase})
    : _supabase = supabase;

  final SupabaseClient _supabase;

  Future<Map<String, dynamic>?> generatePostMortem({
    required String journeyId,
  }) async {
    final response = await _supabase.functions.invoke(
      'generate-healing-post-mortem',
      body: {'journey_id': journeyId},
    );

    final data = response.data;
    if (data is! Map<String, dynamic>) {
      return null;
    }

    return data;
  }

  Future<Map<String, dynamic>?> generatePortrait({
    required String journeyId,
  }) async {
    final response = await _supabase.functions.invoke(
      'generate-healing-portrait',
      body: {'journey_id': journeyId},
    );

    final data = response.data;
    if (data is! Map<String, dynamic>) {
      return null;
    }

    return data;
  }
}

/// Subscriptions phase 1 (final review I-3): the daily AI allowance answers
/// 429 RATE_LIMITED with FAIR_USE_MESSAGE (_shared/healing_ai_gate.ts); show
/// that kind line from the language files, never the raw exception. A 429
/// carrying any other code is not the fair-use limit and is never shown as
/// one: its server text is shown as sent (i18n wave 6, Opus check).
///
/// The snackbar text for a failed Healing generation.
String healingGenerationErrorText(AppLocalizations loc, Object error) {
  if (error is FunctionException && error.status == 429) {
    final details = error.details;
    final code = details is Map ? details['code'] : null;
    final message = details is Map ? details['message'] : null;
    if (code is String &&
        code != 'RATE_LIMITED' &&
        message is String &&
        message.trim().isNotEmpty) {
      return message;
    }
    return loc.healing_fairUse;
  }
  return loc.healing_generateFailed('$error');
}
