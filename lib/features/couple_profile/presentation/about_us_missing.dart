// Journal onboarding (plan docs/superpowers/plans/2026-12-03-journal-onboarding.md,
// Spec 1 "ask once"): About us is one shared couple profile, so a question
// either partner already answered is never asked again, wherever About us
// is entered (the empty chat's card, the couples journal's setup).
//
// Public for Spec 2: the couples journal's setup asks
// `aboutUsMissing(profile, core: aboutUsCoreQuestions)` through
// AboutUsQuestionFlow(questions: ...) and skips its first screen when that
// is empty.
import 'package:attune/features/couple_profile/domain/couple_profile.dart';
import 'package:attune/features/couple_profile/presentation/screens/about_us_question_flow.dart';

/// The core questions (where you are, how you live, children), in the
/// order they are asked: the ones plans, reminders and ideas need.
const List<AboutUsQuestion> aboutUsCoreQuestions = [
  AboutUsQuestion.stage,
  AboutUsQuestion.living,
  AboutUsQuestion.children,
];

/// True when [question] has an answer in [profile], whoever gave it.
/// "Something else" and "Prefer not to say" are answers. The anniversary
/// counts once a reminder source is chosen or someone has answered it
/// (turning it off is an answer too).
bool aboutUsAnswered(CoupleProfile profile, AboutUsQuestion question) =>
    switch (question) {
      AboutUsQuestion.stage => profile.stage != null,
      AboutUsQuestion.together => profile.togetherSince != null,
      AboutUsQuestion.married => profile.ceremonies.isNotEmpty,
      AboutUsQuestion.living => profile.living != null,
      AboutUsQuestion.children => profile.children != null,
      AboutUsQuestion.anniversary =>
        profile.anniversarySource != AnniversarySource.off ||
            profile.changes.containsKey(AboutUsField.anniversary),
    };

/// The questions in [core] (in its order) that neither partner has
/// answered yet.
///
/// A null [profile] (nothing read yet) knows no answers: every one of
/// [core]. A read-only profile (paused, inside the ending window) can't be
/// written, so it asks nothing. Callers that must not guess (the chat card)
/// wait for the profile before asking.
List<AboutUsQuestion> aboutUsMissing(
  CoupleProfile? profile, {
  required List<AboutUsQuestion> core,
}) {
  if (profile == null) return List.unmodifiable(core);
  if (profile.readOnly) return const [];
  return List.unmodifiable([
    for (final question in core)
      if (!aboutUsAnswered(profile, question)) question,
  ]);
}
