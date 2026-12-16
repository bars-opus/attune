import 'package:attune/i10n/generated/app_localizations.dart';

enum OnboardingMode { personal, couplesPending, couples }

extension OnboardingModeLabel on OnboardingMode {
  String labelOf(AppLocalizations loc) {
    switch (this) {
      case OnboardingMode.personal:
        return loc.onboarding_modeSingle;
      case OnboardingMode.couplesPending:
        return loc.onboarding_modeWaitingForPartner;
      case OnboardingMode.couples:
        return loc.onboarding_modeInRelationship;
    }
  }

  bool get isRelationshipTrack {
    return this == OnboardingMode.couples ||
        this == OnboardingMode.couplesPending;
  }

  String get remoteModeName {
    return this == OnboardingMode.personal ? 'personal' : 'couples';
  }
}

class OnboardingQuestion {
  const OnboardingQuestion(this.index);

  /// Position of the question in [attachmentQuestions]; the text itself lives
  /// in the localizations (onboarding_quizPromptNN / onboarding_quizSceneNN).
  final int index;

  String promptOf(AppLocalizations loc) => _quizPrompts(loc)[index];

  /// Plain-language explanation of what the item is asking about: the kind of
  /// situation it refers to and where it commonly shows up, so a user can
  /// recognise themselves in it rather than guessing at the wording.
  ///
  /// Describes the SITUATION only. It must never tell the user what an answer
  /// says about them, name an attachment style, or imply a "better" answer —
  /// scoring does that, and per ATTUNE_MASTER_SPEC the interpretive layer is
  /// clinically gated (ATTUNE_CLINICAL.md Section 3.3's "what the AI is never
  /// allowed to conclude" list; Section 12 tracks the still-open instrument
  /// choice, not this wording rule).
  String descriptionOf(AppLocalizations loc) => _quizScenes(loc)[index];

}

List<String> _quizPrompts(AppLocalizations loc) => [
  loc.onboarding_quizPrompt01,
  loc.onboarding_quizPrompt02,
  loc.onboarding_quizPrompt03,
  loc.onboarding_quizPrompt04,
  loc.onboarding_quizPrompt05,
  loc.onboarding_quizPrompt06,
  loc.onboarding_quizPrompt07,
  loc.onboarding_quizPrompt08,
  loc.onboarding_quizPrompt09,
  loc.onboarding_quizPrompt10,
  loc.onboarding_quizPrompt11,
  loc.onboarding_quizPrompt12,
  loc.onboarding_quizPrompt13,
  loc.onboarding_quizPrompt14,
  loc.onboarding_quizPrompt15,
  loc.onboarding_quizPrompt16,
  loc.onboarding_quizPrompt17,
  loc.onboarding_quizPrompt18,
  loc.onboarding_quizPrompt19,
  loc.onboarding_quizPrompt20,
  loc.onboarding_quizPrompt21,
  loc.onboarding_quizPrompt22,
  loc.onboarding_quizPrompt23,
  loc.onboarding_quizPrompt24,
  loc.onboarding_quizPrompt25,
];

List<String> _quizScenes(AppLocalizations loc) => [
  loc.onboarding_quizScene01,
  loc.onboarding_quizScene02,
  loc.onboarding_quizScene03,
  loc.onboarding_quizScene04,
  loc.onboarding_quizScene05,
  loc.onboarding_quizScene06,
  loc.onboarding_quizScene07,
  loc.onboarding_quizScene08,
  loc.onboarding_quizScene09,
  loc.onboarding_quizScene10,
  loc.onboarding_quizScene11,
  loc.onboarding_quizScene12,
  loc.onboarding_quizScene13,
  loc.onboarding_quizScene14,
  loc.onboarding_quizScene15,
  loc.onboarding_quizScene16,
  loc.onboarding_quizScene17,
  loc.onboarding_quizScene18,
  loc.onboarding_quizScene19,
  loc.onboarding_quizScene20,
  loc.onboarding_quizScene21,
  loc.onboarding_quizScene22,
  loc.onboarding_quizScene23,
  loc.onboarding_quizScene24,
  loc.onboarding_quizScene25,
];

// Descriptions describe the SITUATION an item refers to — never what an answer
// means about the person. See OnboardingQuestion.descriptionOf.
//
// INSTRUMENT NOTE (interim — diverges from ATTACHMENT_STYLE_QUIZ.md on purpose):
// This is the lightweight ONBOARDING reflection set — 26 plain-language
// questions answered on a 5-point yes/no scale (see QuizLikertScale.points
// default = 5). It is NOT the canonical clinical instrument: that is the
// SEPARATE standalone quiz in lib/features/quiz/ (25 ECR-R-adapted questions,
// A/V/R dimension tags + reverse-score markers, 7-point scale, scored by
// AttachmentScoringService's 7-point `8 - raw` / `/6` math). The two do not
// cross: onboarding answers here are stored raw in
// onboarding_profiles.attachment_answers and are never fed into that 7-point
// scorer, so the 5-point scale is safe and self-contained.
//
// The final onboarding instrument (25 vs 26 vs 36 items, 5- vs 7-point,
// whether to carry dimension tags) is an OPEN launch decision blocked on
// clinical-advisor sign-off — see ATTUNE_CLINICAL.md §12 and
// ATTACHMENT_STYLE_QUIZ.md §10. Do not "align" this to the 7-point spec
// instrument without that sign-off; doing so would also require wiring the
// A/V/R scoring this set deliberately omits.
const attachmentQuestions = <OnboardingQuestion>[
  OnboardingQuestion(0),
  OnboardingQuestion(1),
  OnboardingQuestion(2),
  OnboardingQuestion(3),
  OnboardingQuestion(4),
  OnboardingQuestion(5),
  OnboardingQuestion(6),
  OnboardingQuestion(7),
  OnboardingQuestion(8),
  OnboardingQuestion(9),
  OnboardingQuestion(10),
  OnboardingQuestion(11),
  OnboardingQuestion(12),
  OnboardingQuestion(13),
  OnboardingQuestion(14),
  OnboardingQuestion(15),
  OnboardingQuestion(16),
  OnboardingQuestion(17),
  OnboardingQuestion(18),
  OnboardingQuestion(19),
  OnboardingQuestion(20),
  OnboardingQuestion(21),
  OnboardingQuestion(22),
  OnboardingQuestion(23),
  OnboardingQuestion(24),
];

/// The anchor questions for a person on their own, in order.
List<String> personalAnchorPromptsOf(AppLocalizations loc) => [
  loc.onboarding_anchorsPersonalPrompt1,
  loc.onboarding_anchorsPersonalPrompt2,
  loc.onboarding_anchorsPersonalPrompt3,
];

/// Three example answers per [personalAnchorPromptsOf] entry, same index order.
/// Shown as a bulleted hint under the field so an empty box never has to
/// carry the full weight of "what kind of answer goes here."
List<List<String>> personalAnchorExamplesOf(AppLocalizations loc) => [
  [
    loc.onboarding_anchorsPersonalExample1a,
    loc.onboarding_anchorsPersonalExample1b,
    loc.onboarding_anchorsPersonalExample1c,
  ],
  [
    loc.onboarding_anchorsPersonalExample2a,
    loc.onboarding_anchorsPersonalExample2b,
    loc.onboarding_anchorsPersonalExample2c,
  ],
  [
    loc.onboarding_anchorsPersonalExample3a,
    loc.onboarding_anchorsPersonalExample3b,
    loc.onboarding_anchorsPersonalExample3c,
  ],
];

/// The anchor questions for a person in a relationship, in order.
List<String> relationshipAnchorPromptsOf(AppLocalizations loc) => [
  loc.onboarding_anchorsCouplePrompt1,
  loc.onboarding_anchorsCouplePrompt2,
  loc.onboarding_anchorsCouplePrompt3,
];

/// Three example answers per [relationshipAnchorPromptsOf] entry, same index
/// order. See [personalAnchorExamplesOf] for why these exist.
List<List<String>> relationshipAnchorExamplesOf(AppLocalizations loc) => [
  [
    loc.onboarding_anchorsCoupleExample1a,
    loc.onboarding_anchorsCoupleExample1b,
    loc.onboarding_anchorsCoupleExample1c,
  ],
  [
    loc.onboarding_anchorsCoupleExample2a,
    loc.onboarding_anchorsCoupleExample2b,
    loc.onboarding_anchorsCoupleExample2c,
  ],
  [
    loc.onboarding_anchorsCoupleExample3a,
    loc.onboarding_anchorsCoupleExample3b,
    loc.onboarding_anchorsCoupleExample3c,
  ],
];
