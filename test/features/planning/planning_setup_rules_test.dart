// Journal onboarding Spec 2: the couples journal setup's pure rules and its
// three RPCs. Screen 3's picks are ordered by fit (engaged: wedding first;
// expecting: baby; long distance: trip) and leave out what screen 2 made;
// screen 2's answer is the payload complete_planning_setup expects.
import 'package:attune/features/couple_profile/presentation/about_us_journal_setup.dart';
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/features/planning/data/planning_setup.dart';
import 'package:attune/features/planning/domain/planning_setup_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';

const _default = [
  PlanningSetupPick.trip,
  PlanningSetupPick.saving,
  PlanningSetupPick.moving,
  PlanningSetupPick.wedding,
  PlanningSetupPick.baby,
  PlanningSetupPick.todos,
];

List<PlanningSetupPick> _order(
  AboutUsSetupFacts facts, [
  AboutUsSetupAsk screen2 = AboutUsSetupAsk.nothing,
]) => orderedSetupPicks(facts, screen2: screen2);

void main() {
  group('screen 3 picks: ordering and omission', () {
    test('nothing known: all six in their own order', () {
      expect(_order(AboutUsSetupFacts.unknown), _default);
    });

    test('engaged puts the wedding first', () {
      expect(_order(const AboutUsSetupFacts(known: true, engaged: true)), [
        PlanningSetupPick.wedding,
        PlanningSetupPick.trip,
        PlanningSetupPick.saving,
        PlanningSetupPick.moving,
        PlanningSetupPick.baby,
        PlanningSetupPick.todos,
      ]);
    });

    test('expecting puts the baby first', () {
      expect(_order(const AboutUsSetupFacts(known: true, expecting: true)), [
        PlanningSetupPick.baby,
        PlanningSetupPick.trip,
        PlanningSetupPick.saving,
        PlanningSetupPick.moving,
        PlanningSetupPick.wedding,
        PlanningSetupPick.todos,
      ]);
    });

    test('long distance puts the trip first (already first: unchanged)', () {
      expect(
        _order(const AboutUsSetupFacts(known: true, longDistance: true)),
        _default,
      );
    });

    test('several fit: wedding, then baby, then trip, each once', () {
      expect(
        _order(
          const AboutUsSetupFacts(
            known: true,
            engaged: true,
            expecting: true,
            longDistance: true,
          ),
        ),
        [
          PlanningSetupPick.wedding,
          PlanningSetupPick.baby,
          PlanningSetupPick.trip,
          PlanningSetupPick.saving,
          PlanningSetupPick.moving,
          PlanningSetupPick.todos,
        ],
      );
    });

    test('the wedding date on screen 2 leaves the wedding out', () {
      final engaged = const AboutUsSetupFacts(
        known: true,
        engaged: true,
        expecting: true,
      );
      expect(_order(engaged, AboutUsSetupAsk.weddingDate), [
        PlanningSetupPick.baby,
        PlanningSetupPick.trip,
        PlanningSetupPick.saving,
        PlanningSetupPick.moving,
        PlanningSetupPick.todos,
      ]);
    });

    test('no other screen-2 question leaves a pick out', () {
      for (final ask in AboutUsSetupAsk.values) {
        if (ask == AboutUsSetupAsk.weddingDate) continue;
        expect(
          _order(AboutUsSetupFacts.unknown, ask),
          _default,
          reason: '$ask',
        );
      }
    });
  });

  group('screen 2 answer payloads', () {
    test(
      'a date is a civil date; not sure is null (the plan is still made)',
      () {
        expect(
          planningSetupAnswer(
            AboutUsSetupAsk.weddingDate,
            date: DateTime(2027, 6, 2, 23, 59),
          ),
          {'wedding_date': '2027-06-02'},
        );
        expect(planningSetupAnswer(AboutUsSetupAsk.weddingDate), {
          'wedding_date': null,
        });
        expect(
          planningSetupAnswer(
            AboutUsSetupAsk.nextVisit,
            date: DateTime(2027, 1, 9),
          ),
          {'next_visit': '2027-01-09'},
        );
        expect(planningSetupAnswer(AboutUsSetupAsk.nextVisit), {
          'next_visit': null,
        });
      },
    );

    test('choices go in the list\'s own order; none chosen sends nothing', () {
      expect(
        planningSetupAnswer(
          AboutUsSetupAsk.bills,
          chosen: {'tv', 'rent', 'other'},
        ),
        {
          'bills': ['rent', 'tv', 'other'],
        },
      );
      expect(planningSetupAnswer(AboutUsSetupAsk.bills), isEmpty);
      expect(
        planningSetupAnswer(
          AboutUsSetupAsk.dateIdeas,
          chosen: {'new_food', 'dinner_out', 'walks'},
        ),
        {
          'date_ideas': ['dinner_out', 'walks', 'new_food'],
        },
      );
      expect(planningSetupAnswer(AboutUsSetupAsk.dateIdeas), isEmpty);
    });

    test('the anniversary (saved in About us) and no screen 2 send {}', () {
      expect(planningSetupAnswer(AboutUsSetupAsk.anniversary), isEmpty);
      expect(planningSetupAnswer(AboutUsSetupAsk.nothing), isEmpty);
    });

    test('the lists match the server\'s names', () {
      expect(planningSetupBills, [
        'rent',
        'electricity',
        'water',
        'internet',
        'tv',
        'other',
      ]);
      expect(planningSetupDateIdeas, [
        'dinner_out',
        'movies',
        'cooking',
        'walks',
        'live_music',
        'games_night',
        'new_food',
      ]);
      expect(
        [for (final p in PlanningSetupPick.values) p.name],
        ['trip', 'saving', 'moving', 'wedding', 'baby', 'todos'],
      );
    });
  });

  group('the setup RPCs', () {
    test('get, complete and skip send and read the server\'s shapes', () async {
      final g = FakePlanningGateway({
        'get_planning_setup':
            (_) => {
              'needs_setup': false,
              'state': 'completed',
              'by_name': 'Ama',
              'by_me': false,
            },
        'complete_planning_setup':
            (_) => {
              'needs_setup': false,
              'state': 'completed',
              'by_name': 'Kofi',
              'by_me': true,
              'already': false,
              'entry_ids': ['e1', 'e2'],
            },
        'skip_planning_setup':
            (_) => {
              'needs_setup': false,
              'state': 'skipped',
              'by_name': '  ',
              'by_me': true,
            },
      });
      final repo = PlanningRepository(g);

      final got = await repo.getSetup('r1');
      expect(g.callsTo('get_planning_setup').single, {
        'p_relationship_id': 'r1',
      });
      expect(
        (got.needsSetup, got.state, got.byName, got.byMe, got.setUpByPartner),
        (false, 'completed', 'Ama', false, true),
      );

      final done = await repo.completeSetup(
        relationshipId: 'r1',
        answer: const {'wedding_date': '2027-06-12'},
        picks: const [PlanningSetupPick.baby, PlanningSetupPick.trip],
        currency: 'GHS',
      );
      expect(g.callsTo('complete_planning_setup').single, {
        'p_relationship_id': 'r1',
        'p_answer': {'wedding_date': '2027-06-12'},
        'p_picks': ['baby', 'trip'],
        'p_currency': 'GHS',
      });
      expect(
        (done.completed, done.already, done.setUpByPartner),
        (true, false, false),
      );
      expect(done.entryIds, ['e1', 'e2']);

      final skipped = await repo.skipSetup('r1');
      expect(g.callsTo('skip_planning_setup').single, {
        'p_relationship_id': 'r1',
      });
      expect(
        (skipped.state, skipped.byName, skipped.completed),
        ('skipped', null, false),
        reason: 'a blank name is no name',
      );
    });

    test('the three RPCs are on the repository\'s allow-list', () {
      expect(
        PlanningRepository.rpcNames,
        containsAll([
          'get_planning_setup',
          'complete_planning_setup',
          'skip_planning_setup',
        ]),
      );
    });

    test('a refusal surfaces as the app\'s planning error', () async {
      final g = FakePlanningGateway({
        'complete_planning_setup': (_) => throw Exception('offline'),
      });
      expect(
        PlanningRepository(g).completeSetup(
          relationshipId: 'r1',
          answer: const {},
          picks: const [],
          currency: 'USD',
        ),
        throwsA(isNot(isA<TypeError>())),
      );
    });
  });
}
