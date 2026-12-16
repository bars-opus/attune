// Journal onboarding Spec 3: a saved attachment result (psych_profiles
// keeps its type and two scores) rebuilt for its existing result screen,
// the same words and spectrum the quiz showed when it was taken.
import 'package:attune/features/quiz/domain/attachment_copy.dart';
import 'package:attune/features/quiz/domain/services/attachment_scoring_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';

void main() {
  test('rebuilds the words and spectrum from the type and scores', () {
    final r = AttachmentScoringService.fromSaved(
      type: 'anxious',
      anxietyScore: 80,
      avoidanceScore: 20,
    );
    expect(r.resultType, 'anxious');
    expect(r.displayName, 'Anxious');
    // The words come from attachment_copy.dart, by type, in the person's language.
    expect(attachmentPoeticDescription(AppLocalizationsEn(), 'anxious'), isNotEmpty);
    expect(attachmentPracticeBullets(AppLocalizationsEn(), 'anxious'), hasLength(3));
    expect(attachmentDisplayName(AppLocalizationsEn(), 'anxious'), 'Anxious');
    expect(
      r.securePercentage +
          r.anxiousPercentage +
          r.avoidantPercentage +
          r.fearfulPercentage,
      100,
    );
    expect(r.anxietyScore, 80);
    expect(r.avoidanceScore, 20);
  });

  test('matches what the quiz itself computes for the same scores', () {
    // Every answer 4 (the middle): both scores 50, fearful_secure.
    final taken = AttachmentScoringService.calculateScore({
      for (var i = 0; i < 25; i++) i: 4,
    });
    final saved = AttachmentScoringService.fromSaved(
      type: taken.resultType,
      anxietyScore: taken.anxietyScore,
      avoidanceScore: taken.avoidanceScore,
    );
    expect(saved.displayName, taken.displayName);
    expect(saved.securePercentage, taken.securePercentage);
    expect(saved.anxiousPercentage, taken.anxiousPercentage);
    expect(saved.avoidantPercentage, taken.avoidantPercentage);
    expect(saved.fearfulPercentage, taken.fearfulPercentage);
  });
}
