// Journal onboarding Spec 1 ("ask once"): aboutUsMissing is the one rule
// for which About us questions are still to ask. A question either partner
// already answered is never asked again, wherever About us is entered.
import 'package:attune/features/couple_profile/domain/couple_profile.dart';
import 'package:attune/features/couple_profile/presentation/about_us_missing.dart';
import 'package:attune/features/couple_profile/presentation/screens/about_us_question_flow.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const core = aboutUsCoreQuestions;

  test('the core questions are stage, living and children, in that order', () {
    expect(core, [
      AboutUsQuestion.stage,
      AboutUsQuestion.living,
      AboutUsQuestion.children,
    ]);
  });

  test('nothing known (no profile yet): every core question', () {
    expect(aboutUsMissing(null, core: core), core);
  });

  test('an empty profile: every core question, in the order given', () {
    expect(aboutUsMissing(const CoupleProfile(), core: core), core);
    expect(
      aboutUsMissing(
        const CoupleProfile(),
        core: const [AboutUsQuestion.children, AboutUsQuestion.stage],
      ),
      [AboutUsQuestion.children, AboutUsQuestion.stage],
    );
  });

  test('an answered question is left out, whoever answered it', () {
    final byPartner = CoupleProfile(
      stage: CoupleStage.dating,
      changes: {
        AboutUsField.stage: FieldChange(
          byMe: false,
          byFirstName: 'Yaw',
          at: DateTime(2026, 12, 1),
        ),
      },
    );
    expect(aboutUsMissing(byPartner, core: core), [
      AboutUsQuestion.living,
      AboutUsQuestion.children,
    ]);
    const byMe = CoupleProfile(living: Living.longDistance);
    expect(aboutUsMissing(byMe, core: core), [
      AboutUsQuestion.stage,
      AboutUsQuestion.children,
    ]);
  });

  test('"Prefer not to say" and "Something else" are answers', () {
    const profile = CoupleProfile(
      stage: CoupleStage.other,
      stageWords: 'Figuring it out',
      children: Children.preferNotToSay,
    );
    expect(aboutUsMissing(profile, core: core), [AboutUsQuestion.living]);
  });

  test('all core answered: nothing to ask', () {
    const profile = CoupleProfile(
      stage: CoupleStage.engaged,
      living: Living.together,
      children: Children.none,
    );
    expect(aboutUsMissing(profile, core: core), isEmpty);
  });

  test('a read-only profile (paused, ending) asks nothing', () {
    const profile = CoupleProfile(readOnly: true);
    expect(aboutUsMissing(profile, core: core), isEmpty);
  });

  test('the other questions are known too (for later callers)', () {
    final profile = CoupleProfile(
      togetherSince: TogetherSince(DateTime(2019, 3, 14), DatePrecision.day),
      ceremonies: const [Ceremony(year: 2022)],
      anniversarySource: AnniversarySource.togetherSince,
    );
    expect(
      aboutUsMissing(
        profile,
        core: const [
          AboutUsQuestion.together,
          AboutUsQuestion.married,
          AboutUsQuestion.anniversary,
        ],
      ),
      isEmpty,
    );
    expect(
      aboutUsMissing(
        const CoupleProfile(),
        core: const [AboutUsQuestion.together, AboutUsQuestion.anniversary],
      ),
      [AboutUsQuestion.together, AboutUsQuestion.anniversary],
    );
  });
}
