// Subscriptions phase 1 (final review I-3): at the daily AI allowance the
// Healing functions answer 429 with a kind line; the screens show that line,
// never the raw exception. Every other error reads as it did before.
import 'dart:io';

import 'package:attune/features/healing/services/healing_generation_service.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A language whose fair-use line differs from English, so a test can tell
/// the ARB line from the server's English text.
class _OtherLoc extends AppLocalizationsEn {
  @override
  String get healing_fairUse => 'FAIR-USE (translated)';
}

void main() {
  // i18n wave 6 (Opus check): the server's only 429 is RATE_LIMITED with
  // FAIR_USE_MESSAGE, so the app shows the translated line for it. A 429
  // with any other code is not a fair-use limit and must never be shown as
  // one: the server's own words are shown instead.
  test('a 429 RATE_LIMITED shows the translated fair-use line', () {
    const e = FunctionException(
      status: 429,
      details: {
        'error': true,
        'code': 'RATE_LIMITED',
        'message': "That's a lot for today — more tomorrow.",
      },
    );
    expect(healingGenerationErrorText(_OtherLoc(), e), 'FAIR-USE (translated)');
  });

  test('a 429 with another code shows the server text, not fair use', () {
    const e = FunctionException(
      status: 429,
      details: {
        'error': true,
        'code': 'SAFETY_PAUSE',
        'message': 'Healing is paused for now.',
      },
    );
    expect(
      healingGenerationErrorText(_OtherLoc(), e),
      'Healing is paused for now.',
    );
  });

  test('the server fair-use line is the English ARB line', () {
    final gate =
        File('supabase/functions/_shared/healing_ai_gate.ts').readAsStringSync();
    expect(
      gate,
      contains(
        'FAIR_USE_MESSAGE = "${AppLocalizationsEn().healing_fairUse}"',
      ),
    );
    for (final f in [
      'supabase/functions/generate-healing-portrait/portrait_handler.ts',
      'supabase/functions/generate-healing-post-mortem/post_mortem_handler.ts',
    ]) {
      final src = File(f).readAsStringSync();
      final codes = RegExp(r'code: "([A-Z_]+)"[^\n]*429')
          .allMatches(src)
          .map((m) => m.group(1))
          .toSet();
      expect(codes, {'RATE_LIMITED'}, reason: f);
    }
  });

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
