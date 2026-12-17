// lib/features/quiz/domain/services/attachment_scoring_service.dart
import 'dart:ui' show Locale;

import 'package:attune/features/quiz/domain/attachment_copy.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/quiz/data/attachment_questions.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/domain/models/question_data.dart';

class AttachmentScoringService {
  /// Calculate attachment style from raw answers (1-7 scale)
  /// Returns AttachmentResult with dimension scores, type, and display percentages
  static AttachmentResult calculateScore(Map<int, int?> answers) {
    // Step 1: Extract raw answers (ensure all 25 questions answered)
    final List<QuestionData> allQuestions =
        AttachmentQuestions.getAllQuestions();
    final List<int> rawScores = [];

    for (int i = 0; i < allQuestions.length; i++) {
      final answer = answers[i];
      if (answer == null) {
        throw Exception('Missing answer for question $i');
      }
      rawScores.add(answer);
    }

    // Step 2: Apply reverse scoring
    final List<int> adjustedScores = [];
    for (int i = 0; i < allQuestions.length; i++) {
      final question = allQuestions[i];
      final rawScore = rawScores[i];

      if (question.isReverseScored) {
        // Reverse score: 8 - raw_score (1→7, 2→6, 3→5, 4→4, 5→3, 6→2, 7→1)
        adjustedScores.add(8 - rawScore);
      } else {
        adjustedScores.add(rawScore);
      }
    }

    // Step 3: Separate by dimension
    final List<int> anxietyScores = [];
    final List<int> avoidanceScores = [];

    for (int i = 0; i < allQuestions.length; i++) {
      final question = allQuestions[i];
      final score = adjustedScores[i];

      if (question.dimension == 'A') {
        anxietyScores.add(score);
      } else if (question.dimension == 'V') {
        avoidanceScores.add(score);
      }
    }

    // Step 4: Calculate raw dimension averages (1.0 - 7.0)
    final double anxietyRaw =
        anxietyScores.reduce((a, b) => a + b) / anxietyScores.length;
    final double avoidanceRaw =
        avoidanceScores.reduce((a, b) => a + b) / avoidanceScores.length;

    // Step 5: Normalize to 0-100
    final int anxietyScore = _normalizeTo100(anxietyRaw);
    final int avoidanceScore = _normalizeTo100(avoidanceRaw);

    // Step 6: Determine attachment type
    final String resultType = _determineType(anxietyScore, avoidanceScore);

    // Step 7: Calculate display percentages (secure, anxious, avoidant, fearful)
    final Map<String, int> displayPercentages = _calculatePercentages(
      anxietyScore,
      avoidanceScore,
    );

    // Step 8: Get poetic description and practice bullets
    final String poeticDescription = _getPoeticDescription(resultType);
    final List<String> practiceBullets = _getPracticeBullets(resultType);
    final String displayName = _getDisplayName(resultType);

    return AttachmentResult(
      anxietyScore: anxietyScore,
      avoidanceScore: avoidanceScore,
      resultType: resultType,
      displayName: displayName,
      poeticDescription: poeticDescription,
      practiceBullets: practiceBullets,
      securePercentage: displayPercentages['secure'] ?? 0,
      anxiousPercentage: displayPercentages['anxious'] ?? 0,
      avoidantPercentage: displayPercentages['avoidant'] ?? 0,
      fearfulPercentage: displayPercentages['fearful'] ?? 0,
    );
  }

  static int _normalizeTo100(double rawScore) {
    // rawScore is between 1.0 and 7.0
    // Convert to 0-100: ((raw - 1) / 6) * 100
    final normalized = ((rawScore - 1) / 6) * 100;
    return normalized.round();
  }

  static String _determineType(int anxiety, int avoidance) {
    final bool lowAnxiety = anxiety < 40;
    final bool midAnxiety = anxiety >= 40 && anxiety <= 60;
    final bool highAnxiety = anxiety > 60;

    final bool lowAvoidance = avoidance < 40;
    final bool midAvoidance = avoidance >= 40 && avoidance <= 60;
    final bool highAvoidance = avoidance > 60;

    // Pure quadrants
    if (lowAnxiety && lowAvoidance) return 'secure';
    if (highAnxiety && lowAvoidance) return 'anxious';
    if (lowAnxiety && highAvoidance) return 'avoidant';
    if (highAnxiety && highAvoidance) return 'fearful';

    // Mixed types
    if (midAnxiety && lowAvoidance) return 'anxious_secure';
    if (lowAnxiety && midAvoidance) return 'secure_avoidant';
    if (highAnxiety && midAvoidance) return 'anxious_avoidant';
    if (midAnxiety && highAvoidance) return 'avoidant_anxious';
    if (midAnxiety && midAvoidance) return 'fearful_secure';

    // Fallback (should not happen)
    return 'secure';
  }

  static Map<String, int> _calculatePercentages(int anxiety, int avoidance) {
    // Formula from spec Section 3 Step 6
    final int securePct = (((100 - anxiety) + (100 - avoidance)) / 4).round();
    final int anxiousPct = ((anxiety * (100 - avoidance)) / 5000).round();
    final int avoidantPct = ((avoidance * (100 - anxiety)) / 5000).round();
    final int fearfulPct = ((anxiety * avoidance) / 5000).round();

    // Normalize to ensure sum is exactly 100
    int sum = securePct + anxiousPct + avoidantPct + fearfulPct;
    if (sum != 100) {
      // Find the largest value and add the remainder
      final remainder = 100 - sum;
      final values = {
        'secure': securePct,
        'anxious': anxiousPct,
        'avoidant': avoidantPct,
        'fearful': fearfulPct,
      };
      final largestKey =
          values.entries.reduce((a, b) => a.value > b.value ? a : b).key;

      final adjusted = <String, int>{...values};
      adjusted[largestKey] = adjusted[largestKey]! + remainder;

      return adjusted;
    }

    return {
      'secure': securePct,
      'anxious': anxiousPct,
      'avoidant': avoidantPct,
      'fearful': fearfulPct,
    };
  }

  /// The words are the app's English here: this result carries them for the
  /// server (display_name) and for callers with no BuildContext; the screens
  /// show the person's language through attachment_copy.dart.
  static final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

  static String _getDisplayName(String type) => attachmentDisplayName(_en, type);

  /// A saved result rebuilt for its result screen (journal onboarding
  /// Spec 3): psych_profiles keeps the type and the two scores; the words
  /// and the spectrum come from them, as when the quiz was taken.
  static AttachmentResult fromSaved({
    required String type,
    required int anxietyScore,
    required int avoidanceScore,
  }) {
    final percentages = _calculatePercentages(anxietyScore, avoidanceScore);
    return AttachmentResult(
      anxietyScore: anxietyScore,
      avoidanceScore: avoidanceScore,
      resultType: type,
      displayName: _getDisplayName(type),
      poeticDescription: _getPoeticDescription(type),
      practiceBullets: _getPracticeBullets(type),
      securePercentage: percentages['secure'] ?? 0,
      anxiousPercentage: percentages['anxious'] ?? 0,
      avoidantPercentage: percentages['avoidant'] ?? 0,
      fearfulPercentage: percentages['fearful'] ?? 0,
    );
  }

  static String getDisplayNameFromType(String type) => _getDisplayName(type);

  static String getPoeticDescriptionFromType(String type) =>
      _getPoeticDescription(type);

  static List<String> getPracticeBulletsFromType(String type) =>
      _getPracticeBullets(type);

  static String _getPoeticDescription(String type) =>
      attachmentPoeticDescription(_en, type);

  static List<String> _getPracticeBullets(String type) =>
      attachmentPracticeBullets(_en, type);
}
