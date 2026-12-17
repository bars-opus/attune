import 'package:attune/i10n/generated/app_localizations.dart';

// The guides' sections (owner 2026-11-26): the manual is listed by what
// people want to do, not as one long list. Every registered guide belongs to
// exactly one section (guarded by documentation_groups_test.dart), so a new
// guide only needs a line here to land in the right place.
//

/// A section of the guides, in display order.
// Headings name what the reader wants, in the same words as Welcome's paths
// where they overlap (owner 2026-11-28, the intent wording): "Meeting
// someone" and "Just for you" are the Read more titles.
enum DocumentationGroup {
  startHere,
  talking,
  understanding,
  together,
  dating,
  healing,
  relationship;

  /// The section's heading.
  String title(AppLocalizations l) => switch (this) {
    startHere => l.manual_groupStartHere,
    talking => l.manual_groupTalking,
    understanding => l.manual_groupUnderstanding,
    together => l.manual_groupTogether,
    dating => l.manual_groupDating,
    healing => l.manual_groupHealing,
    relationship => l.manual_groupRelationship,
  };
}

/// Each guide's section, by its DocumentationModule.id.
const Map<String, DocumentationGroup> documentationGroupOf = {
  // Start here
  'aboutAttune': DocumentationGroup.startHere,
  'howYouUseAttune': DocumentationGroup.startHere,
  'privacyData': DocumentationGroup.startHere,
  'plans': DocumentationGroup.startHere,
  'safety': DocumentationGroup.startHere,
  // Talking together
  'chat': DocumentationGroup.talking,
  'conflictTranslator': DocumentationGroup.talking,
  'hardMoment': DocumentationGroup.talking,
  'safetyCheck': DocumentationGroup.talking,
  // Understanding yourselves
  'pulse': DocumentationGroup.understanding,
  'verdict': DocumentationGroup.understanding,
  'attachmentStyleQuiz': DocumentationGroup.understanding,
  'attachmentStyles': DocumentationGroup.understanding,
  'communicationQuiz': DocumentationGroup.understanding,
  'conflictStyleQuiz': DocumentationGroup.understanding,
  'loveLanguageQuiz': DocumentationGroup.understanding,
  'coupleMap': DocumentationGroup.understanding,
  'anchors': DocumentationGroup.understanding,
  // Doing things together
  'games': DocumentationGroup.together,
  'thisOrThat': DocumentationGroup.together,
  'truthOrDare': DocumentationGroup.together,
  'thirtySixQuestions': DocumentationGroup.together,
  'wordHunt': DocumentationGroup.together,
  'snakesAndLadders': DocumentationGroup.together,
  'chess': DocumentationGroup.together,
  'pool': DocumentationGroup.together,
  'planning': DocumentationGroup.together,
  'contacts': DocumentationGroup.together,
  'together': DocumentationGroup.together,
  'appreciation': DocumentationGroup.together,
  'shareAWin': DocumentationGroup.together,
  'couplesJournal': DocumentationGroup.together,
  // Dating
  'datingMode': DocumentationGroup.dating,
  // Healing and just you
  'healing': DocumentationGroup.healing,
  'reflectionJournal': DocumentationGroup.healing,
  'opinions': DocumentationGroup.healing,
  'communityQuestions': DocumentationGroup.healing,
  // Your relationship
  'relationshipLifecycle': DocumentationGroup.relationship,
  'aboutUs': DocumentationGroup.relationship,
  'quietStates': DocumentationGroup.relationship,
  'streaks': DocumentationGroup.relationship,
};

/// A guide's section; one not listed yet goes to "Start here" rather than
/// disappearing (the guard test catches it first).
DocumentationGroup documentationGroupFor(String moduleId) =>
    documentationGroupOf[moduleId] ?? DocumentationGroup.startHere;
