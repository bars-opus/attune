// Subscriptions phase 1 (final review I-3): at the daily AI allowance the
// Healing functions answer 429 with a kind line; the screens show that line,
// never the raw exception. Every other error reads as it did before.
import 'package:attune/features/healing/services/healing_generation_service.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('a 429 RATE_LIMITED shows the server line', () {
    const e = FunctionException(
      status: 429,
      details: {
        'error': true,
        'code': 'RATE_LIMITED',
        'message': "That's a lot for today — more tomorrow.",
      },
    );
    expect(
      healingGenerationErrorText(AppLocalizationsEn(), e),
      "That's a lot for today — more tomorrow.",
    );
  });

  test(
    'a 429 without our code, or with no message, falls back to the kind line',
    () {
      expect(
        healingGenerationErrorText(AppLocalizationsEn(), 
          const FunctionException(
            status: 429,
            details: {'code': 'RATE_LIMITED'},
          ),
        ),
        "That's a lot for today — more tomorrow.",
      );
      expect(
        healingGenerationErrorText(AppLocalizationsEn(), 
          const FunctionException(status: 429, details: 'Too Many Requests'),
        ),
        "That's a lot for today — more tomorrow.",
      );
    },
  );

  test('any other error reads as before', () {
    final e = Exception('boom');
    expect(healingGenerationErrorText(AppLocalizationsEn(), e), 'Failed to generate: $e');
    const f = FunctionException(status: 500, details: {'error': 'x'});
    expect(healingGenerationErrorText(AppLocalizationsEn(), f), 'Failed to generate: $f');
  });
}
