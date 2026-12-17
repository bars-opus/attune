// Journal onboarding Spec 3: "Where you're starting" reads only the two
// ungated quizzes, and words a finished one as a private, self-facing line.
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/domain/models/love_language_result.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/reflection_journal/presentation/journal_starting_point.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';

const attachmentTypes = [
  'secure',
  'anxious',
  'avoidant',
  'fearful',
  'anxious_secure',
  'secure_avoidant',
  'anxious_avoidant',
  'avoidant_anxious',
  'fearful_secure',
];

AttachmentResult savedAttachment(String type) => AttachmentResult(
  anxietyScore: 30,
  avoidanceScore: 30,
  resultType: type,
  displayName: 'Secure',
  poeticDescription: '',
  practiceBullets: const [],
  securePercentage: 0,
  anxiousPercentage: 0,
  avoidantPercentage: 0,
  fearfulPercentage: 0,
);

LoveLanguageResult loving(Map<LovingWay, LovingRating> ratings) =>
    LoveLanguageResult(
      ratings: ratings,
      moments: const {},
      updatedAt: DateTime.utc(2026, 12, 1),
    );

void main() {
  test('nothing finished: nothing to show', () {
    final p = JournalStartingPoint.fromStatuses({
      'attachment': QuizCompletionStatus(completed: false),
      'love_language': QuizCompletionStatus(completed: false),
    });
    expect(p.loving, isNull);
    expect(p.attachment, isNull);
    expect(p.anyDone, isFalse);
  });

  test('reads only attachment and What feels loving, never the gated two', () {
    final p = JournalStartingPoint.fromStatuses({
      'attachment': QuizCompletionStatus(completed: false),
      'love_language': QuizCompletionStatus(completed: false),
      'communication': QuizCompletionStatus(
        completed: true,
        displayName: 'Direct',
      ),
      'conflict': QuizCompletionStatus(completed: true, displayName: 'Calm'),
    });
    expect(p.anyDone, isFalse);
  });

  test('a finished attachment result is rebuilt in full for its screen', () {
    final p = JournalStartingPoint.fromStatuses({
      'attachment': QuizCompletionStatus(
        completed: true,
        displayName: 'Anxious',
        result: savedAttachment('anxious'),
      ),
    });
    expect(p.attachment!.resultType, 'anxious');
    expect(p.attachment!.displayName, 'Anxious');
    expect(p.anyDone, isTrue);
  });

  test('What feels loving: the ways that help a lot, as one sentence', () {
    expect(
      lovingWays(
        AppLocalizationsEn(),
        loving({
          LovingWay.words: LovingRating.aLot,
          LovingWay.time: LovingRating.aLot,
          LovingWay.gifts: LovingRating.aLittle,
        }),
      ),
      (ways: 'words and time together', little: false),
    );
    expect(
      lovingWays(
        AppLocalizationsEn(),
        loving({
          LovingWay.words: LovingRating.aLot,
          LovingWay.help: LovingRating.aLot,
          LovingWay.touch: LovingRating.aLot,
        }),
      ),
      (ways: 'words, help and touch', little: false),
    );
    expect(lovingWays(AppLocalizationsEn(), loving({LovingWay.gifts: LovingRating.aLittle})), (
      ways: 'small gifts',
      little: true,
    ));
    expect(
      lovingWays(AppLocalizationsEn(), loving({LovingWay.gifts: LovingRating.notReally})),
      isNull,
    );
  });

  test('attachment: the first sentence of its own result, self-facing', () {
    expect(
      attachmentSentence(AppLocalizationsEn(), 'secure'),
      'you approach relationships from a place of groundedness.',
    );
    for (final type in attachmentTypes) {
      final s = attachmentSentence(AppLocalizationsEn(), type);
      expect(s, isNotEmpty, reason: type);
      expect(s, startsWith('you '), reason: type);
      expect(s.endsWith('.'), isTrue, reason: type);
      expect(s.toLowerCase().contains('partner'), isFalse, reason: type);
    }
    expect(attachmentSentence(AppLocalizationsEn(), 'unknown'), isEmpty);
  });
}
