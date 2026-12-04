// Journal onboarding Spec 2: what About us tells the couples journal setup
// (aboutUsSetupFacts). The rule that picks screen 2's one question, in the
// plan's order: engaged -> wedding date; else long distance -> next visit;
// else living together -> bills; else married -> the anniversary (unless
// answered); else dating -> date ideas; else nothing. Plus the missing core
// questions (screen 1) and the life events that order screen 3.
import 'package:attune/features/couple_profile/domain/couple_profile.dart';
import 'package:attune/features/couple_profile/presentation/about_us_journal_setup.dart';
import 'package:attune/features/couple_profile/presentation/screens/about_us_question_flow.dart';
import 'package:flutter_test/flutter_test.dart';

AboutUsSetupAsk _ask({
  CoupleStage? stage,
  Living? living,
  Children? children,
}) =>
    aboutUsSetupFacts(
      CoupleProfile(stage: stage, living: living, children: children),
    ).ask;

void main() {
  group('screen 2: one question by profile', () {
    test('engaged asks the wedding date, whatever the living', () {
      for (final living in [null, ...Living.values]) {
        expect(
          _ask(stage: CoupleStage.engaged, living: living),
          AboutUsSetupAsk.weddingDate,
          reason: '$living',
        );
      }
    });

    test('not engaged and long distance asks the next visit', () {
      for (final stage in [
        null,
        CoupleStage.dating,
        CoupleStage.married,
        CoupleStage.other,
      ]) {
        expect(
          _ask(stage: stage, living: Living.longDistance),
          AboutUsSetupAsk.nextVisit,
          reason: '$stage',
        );
      }
    });

    test('not engaged and living together asks the bills (before married)', () {
      for (final stage in [
        null,
        CoupleStage.dating,
        CoupleStage.married,
        CoupleStage.other,
      ]) {
        expect(
          _ask(stage: stage, living: Living.together),
          AboutUsSetupAsk.bills,
          reason: '$stage',
        );
      }
    });

    test('married, apart nearby or living unknown, asks the anniversary', () {
      expect(
        _ask(stage: CoupleStage.married, living: Living.apartNearby),
        AboutUsSetupAsk.anniversary,
      );
      expect(_ask(stage: CoupleStage.married), AboutUsSetupAsk.anniversary);
    });

    test(
      'married with the anniversary already answered (either partner) asks nothing',
      () {
        final answered = CoupleProfile(
          stage: CoupleStage.married,
          anniversarySource: AnniversarySource.togetherSince,
        );
        expect(aboutUsSetupFacts(answered).ask, AboutUsSetupAsk.nothing);
        final turnedOff = CoupleProfile(
          stage: CoupleStage.married,
          changes: {
            AboutUsField.anniversary: FieldChange(
              byMe: false,
              byFirstName: 'Ama',
              at: DateTime(2026, 12, 1),
            ),
          },
        );
        expect(aboutUsSetupFacts(turnedOff).ask, AboutUsSetupAsk.nothing);
      },
    );

    test('dating, apart nearby or living unknown, asks date ideas', () {
      expect(
        _ask(stage: CoupleStage.dating, living: Living.apartNearby),
        AboutUsSetupAsk.dateIdeas,
      );
      expect(_ask(stage: CoupleStage.dating), AboutUsSetupAsk.dateIdeas);
    });

    test(
      'nothing that fits (other, apart nearby, or nothing answered) skips screen 2',
      () {
        expect(
          _ask(stage: CoupleStage.other, living: Living.apartNearby),
          AboutUsSetupAsk.nothing,
        );
        expect(_ask(), AboutUsSetupAsk.nothing);
        expect(_ask(children: Children.expecting), AboutUsSetupAsk.nothing);
      },
    );
  });

  test('nothing known (no profile) is the unknown facts: no screen 1 or 2', () {
    final facts = aboutUsSetupFacts(null);
    expect(facts, AboutUsSetupFacts.unknown);
    expect(facts.known, isFalse);
    expect(facts.missing, isEmpty);
    expect(facts.ask, AboutUsSetupAsk.nothing);
  });

  test('screen 1: the core questions neither partner answered, in order', () {
    expect(aboutUsSetupFacts(const CoupleProfile()).missing, [
      AboutUsQuestion.stage,
      AboutUsQuestion.living,
      AboutUsQuestion.children,
    ]);
    expect(
      aboutUsSetupFacts(const CoupleProfile(living: Living.together)).missing,
      [AboutUsQuestion.stage, AboutUsQuestion.children],
    );
    expect(
      aboutUsSetupFacts(
        const CoupleProfile(
          stage: CoupleStage.dating,
          living: Living.together,
          children: Children.preferNotToSay,
        ),
      ).missing,
      isEmpty,
    );
  });

  test('a read-only profile (paused) asks nothing on screens 1 and 2', () {
    final facts = aboutUsSetupFacts(
      const CoupleProfile(readOnly: true, stage: CoupleStage.married),
    );
    expect(facts.missing, isEmpty);
    expect(facts.ask, AboutUsSetupAsk.nothing);
  });

  test('screen 3 life events: engaged, expecting, long distance', () {
    final all = aboutUsSetupFacts(
      const CoupleProfile(
        stage: CoupleStage.engaged,
        living: Living.longDistance,
        children: Children.expecting,
      ),
    );
    expect(
      (all.known, all.engaged, all.expecting, all.longDistance),
      (true, true, true, true),
    );
    final none = aboutUsSetupFacts(
      const CoupleProfile(
        stage: CoupleStage.married,
        living: Living.together,
        children: Children.yes,
      ),
    );
    expect(
      (none.engaged, none.expecting, none.longDistance),
      (false, false, false),
    );
  });
}
