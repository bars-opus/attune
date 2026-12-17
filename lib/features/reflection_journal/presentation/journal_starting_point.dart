// Journal onboarding Spec 3 (plan 2026-12-03-journal-onboarding): what the
// Patterns tab's "Where you're starting" card knows. Only the two ungated
// quizzes are read (What feels loving, attachment); the communication and
// conflict quizzes wait for clinical sign-off and are never offered or
// shown here. Every line is about the writer only: a personal insight
// never names or implies a partner (permanent constraint).
import 'package:attune/features/quiz/domain/attachment_copy.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/domain/models/love_language_result.dart';
import 'package:attune/features/quiz/domain/services/attachment_scoring_service.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    show QuizCompletionStatus;
import 'package:attune/i10n/generated/app_localizations.dart';

class JournalStartingPoint {
  const JournalStartingPoint({this.loving, this.attachment});

  /// The person's own "What feels loving", when they have one.
  final LoveLanguageResult? loving;

  /// The person's own attachment result, rebuilt in full for its existing
  /// result screen, when they have one.
  final AttachmentResult? attachment;

  bool get anyDone => loving != null || attachment != null;

  factory JournalStartingPoint.fromStatuses(
    Map<String, QuizCompletionStatus> statuses,
  ) {
    final loving = statuses['love_language'];
    final attachment = statuses['attachment'];
    final saved = attachment?.result;
    return JournalStartingPoint(
      loving: loving?.completed == true ? loving!.loveLanguageResult : null,
      attachment:
          attachment?.completed == true && saved != null
              ? AttachmentScoringService.fromSaved(
                type: saved.resultType,
                anxietyScore: saved.anxietyScore,
                avoidanceScore: saved.avoidanceScore,
              )
              : null,
    );
  }
}

/// The ways that feel loving to the person, as words for one sentence
/// ("words and time together"): those that help a lot, else those that
/// help a little ([little] true). Null when none do.
({String ways, bool little})? lovingWays(
  AppLocalizations loc,
  LoveLanguageResult result,
) {
  var ways = result.rated(LovingRating.aLot);
  var little = false;
  if (ways.isEmpty) {
    ways = result.rated(LovingRating.aLittle);
    little = true;
  }
  if (ways.isEmpty) return null;
  final words = [for (final way in ways) way.inlineLabelFor(loc)];
  final joined =
      words.length == 1
          ? words.single
          : loc.reflectionJournal_listJoin(
            words.sublist(0, words.length - 1).join(', '),
            words.last,
          );
  return (ways: joined, little: little);
}

/// The first sentence of the attachment result's own words, to follow
/// "How you tend to connect:" ("you approach relationships from a place of
/// groundedness."). Empty for a type with no words.
String attachmentSentence(AppLocalizations loc, String type) {
  final words = attachmentPoeticDescription(loc, type);
  if (words.isEmpty) return '';
  final end = words.indexOf('. ');
  final sentence = end < 0 ? words : words.substring(0, end + 1);
  return sentence[0].toLowerCase() + sentence.substring(1);
}
