import 'dart:io';

import 'package:attune/features/healing/domain/services/readiness_scoring_service.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

/// A language whose result lines differ from English, so a test can tell
/// an ARB line from the server's English text.
class _OtherLoc extends AppLocalizationsEn {
  @override
  String get healing_resultMoreToExplore => 'MORE (translated)';
  @override
  String get healing_resultComplete => 'COMPLETE (translated)';
}

void main() {
  // i18n wave 6 (Opus check): submit_healing_readiness stays the source of
  // truth for the result words. The app maps the server's known lines to
  // their ARB keys; it never re-derives the band from the score.
  group('resultMessageFor (server-driven)', () {
    test('the server "more to explore" line maps to its key', () {
      expect(
        ReadinessScoringService.resultMessageFor(_OtherLoc(), {
          'score': 50,
          'message': ReadinessScoringService.serverMoreToExplore,
        }),
        'MORE (translated)',
      );
    });

    test('the server "complete" line maps to its key', () {
      expect(
        ReadinessScoringService.resultMessageFor(_OtherLoc(), {
          'score': 90,
          'message': ReadinessScoringService.serverComplete,
        }),
        'COMPLETE (translated)',
      );
    });

    test('the band comes from the server, never from the score', () {
      expect(
        ReadinessScoringService.resultMessageFor(_OtherLoc(), {
          'score': 100,
          'message': ReadinessScoringService.serverMoreToExplore,
        }),
        'MORE (translated)',
      );
    });

    test('an unknown server line is shown as the server wrote it', () {
      expect(
        ReadinessScoringService.resultMessageFor(_OtherLoc(), {
          'score': 90,
          'message': 'Take a pause and reach out to someone you trust.',
        }),
        'Take a pause and reach out to someone you trust.',
      );
    });

    test('no server line shows nothing, as before', () {
      expect(
        ReadinessScoringService.resultMessageFor(_OtherLoc(), {'score': 90}),
        '',
      );
    });

    test('the English ARB lines are the server lines word for word', () {
      final en = AppLocalizationsEn();
      expect(en.healing_resultMoreToExplore,
          ReadinessScoringService.serverMoreToExplore);
      expect(en.healing_resultComplete, ReadinessScoringService.serverComplete);
    });

    test('the latest submit_healing_readiness sends exactly these lines', () {
      final files = Directory('supabase/migrations')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.sql'))
          .where(
            (f) => f.readAsStringSync().contains(
              'FUNCTION public.submit_healing_readiness',
            ),
          )
          .map((f) => f.path)
          .toList()
        ..sort();
      final sql = File(files.last).readAsStringSync();
      final body = sql.substring(
        sql.indexOf('FUNCTION public.submit_healing_readiness'),
      );
      final lines = RegExp(r"THEN '([^']+)'|ELSE '([^']+)'")
          .allMatches(body.substring(0, body.indexOf(r'$function$;')))
          .map((m) => m.group(1) ?? m.group(2))
          .toSet();
      expect(lines, {
        ReadinessScoringService.serverMoreToExplore,
        ReadinessScoringService.serverComplete,
      });
    });
  });

  group('ReadinessScoringService', () {
    test('returns 0 when every answer is 1', () {
      final score = ReadinessScoringService.calculateScore({
        'q1': 1,
        'q2': 1,
        'q3': 1,
        'q4': 1,
        'q5': 1,
        'q6': 1,
        'q7': 1,
      });

      expect(score, 0);
    });

    test('returns 100 when every answer is 5', () {
      final score = ReadinessScoringService.calculateScore({
        'q1': 5,
        'q2': 5,
        'q3': 5,
        'q4': 5,
        'q5': 5,
        'q6': 5,
        'q7': 5,
      });

      expect(score, 100);
    });

    test('uses the v1.1 answer minus one formula', () {
      final score = ReadinessScoringService.calculateScore({
        'q1': 3,
        'q2': 3,
        'q3': 3,
        'q4': 3,
        'q5': 3,
        'q6': 3,
        'q7': 3,
      });

      expect(score, 50);
    });

    test('rejects an incomplete answer set rather than scoring it', () {
      // A partial submission must not be scored: six answers out of seven
      // would produce a number that looks like a readiness score and is
      // not one. The gate depends on the instrument being complete.
      expect(
        () => ReadinessScoringService.calculateScore({
          'q1': 5,
          'q2': 5,
          'q3': 5,
          'q4': 5,
          'q5': 5,
          'q6': 5,
        }),
        throwsA(isA<Exception>()),
      );
    });

    test('rejects out-of-range answers', () {
      // Answers are 1-5. A 9 would inflate the score past the threshold,
      // so it is dropped, which leaves the set incomplete and throws.
      expect(
        () => ReadinessScoringService.calculateScore({
          'q1': 9,
          'q2': 5,
          'q3': 5,
          'q4': 5,
          'q5': 5,
          'q6': 5,
          'q7': 5,
        }),
        throwsA(isA<Exception>()),
      );
    });

    test('the retake date is a week after the attempt', () {
      final attempt = DateTime(2026, 3, 1);
      expect(
        ReadinessScoringService.getNextRetakeDate(attempt),
        DateTime(2026, 3, 8),
      );
    });

    test('a sub-threshold result never names a date', () {
      // Copy check: someone who did not pass must not be handed a countdown
      // to when they will. The message points at the work, not the clock.
      final message = ReadinessScoringService.getResultMessage(AppLocalizationsEn(), 40);
      expect(message, isNot(contains('until')));
    });

    // Spec 2 W2 (§2.1, R7): Healing never decides anything about Dating.
    test('no result message names Dating or a date', () {
      for (final score in [0, 40, 70, 71, 100]) {
        final message = ReadinessScoringService.getResultMessage(AppLocalizationsEn(), score);
        expect(message.toLowerCase(), isNot(contains('dating')));
        expect(message, isNot(contains('until')));
      }
      expect(
        ReadinessScoringService.getResultMessage(AppLocalizationsEn(), 71),
        'Your check-in is complete. Healing stays here whenever you want it.',
      );
      expect(
        ReadinessScoringService.getResultMessage(AppLocalizationsEn(), 70),
        'Your answers suggest there may be more you want to explore. Go at your own pace.',
      );
    });

    test('the service has no Dating eligibility left', () {
      final source =
          File(
            'lib/features/healing/domain/services/readiness_scoring_service.dart',
          ).readAsStringSync();
      expect(source, isNot(contains('isEligibleForDating')));
      expect(source, isNot(contains('getEligibilityDate')));
      expect(source, isNot(contains('minimumWeeks')));
    });
  });
}
