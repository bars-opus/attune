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
/// 429 RATE_LIMITED; show a kind line from the language files, never the raw
/// exception or the server's own text.
///
/// The snackbar text for a failed Healing generation.
String healingGenerationErrorText(AppLocalizations loc, Object error) {
  if (error is FunctionException && error.status == 429) {
    return loc.healing_fairUse;
  }
  return loc.healing_generateFailed('$error');
}
