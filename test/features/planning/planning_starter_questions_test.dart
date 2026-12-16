// One question when a plan starts from a template (owner 2026-12-06): which
// question each template asks, the exact answer sent to the server, and the
// category's template key (a starter's seed key or a gallery key).
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/features/planning/domain/planning_starter_questions.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';

final _en = AppLocalizationsEn();

void main() {
  group('the question for each template', () {
    test('Goals: what are you working toward', () {
      final q = planningStarterQuestion('goals');
      expect(q, isA<GoalQuestion>());
      expect(q!.prompt(_en), 'What are you working toward?');
    });

    test('Trips and Next visit: the dates', () {
      for (final key in ['trips', 'next_visit']) {
        final q = planningStarterQuestion(key);
        expect(q, isA<DatesQuestion>(), reason: key);
        expect(q!.prompt(_en), 'Do you know your dates?');
      }
    });

    test('Events: what you are celebrating; Baby: the due date', () {
      expect(planningStarterQuestion('events'), isA<EventQuestion>());
      expect(
        planningStarterQuestion('events')!.prompt(_en),
        'What are you celebrating?',
      );
      expect(planningStarterQuestion('wedding'), isNull, reason: 'gone');
      expect(planningEventAnswer('birthday', null), {
        'event_type': 'birthday',
        'date': null,
      });
      expect(planningEventAnswer('wedding', DateTime(2027, 6, 12)), {
        'event_type': 'wedding',
        'date': '2027-06-12',
      });
      expect(planningStarterQuestion('baby'), isA<DateQuestion>());
      expect(planningStarterQuestion('baby')!.prompt(_en), "When's the due date?");
    });

    test('Diet: times a week', () {
      expect(planningStarterQuestion('diet'), isA<TimesAWeekQuestion>());
      expect(
        planningStarterQuestion('diet')!.prompt(_en),
        'How many times a week do you want to cook at home?',
      );
    });

    test('Groceries, Wishlist, Home & bills: a budget', () {
      expect(
        planningStarterQuestion('groceries')!.prompt(_en),
        "What's your budget for the shop?",
      );
      expect(
        planningStarterQuestion('wishlist')!.prompt(_en),
        "What's your gift budget?",
      );
      expect(
        planningStarterQuestion('home_bills')!.prompt(_en),
        "What's your monthly budget?",
      );
      for (final key in ['groceries', 'wishlist', 'home_bills']) {
        expect(
          planningStarterQuestion(key),
          isA<BudgetQuestion>(),
          reason: key,
        );
      }
    });

    test('everything else asks nothing', () {
      for (final key in [
        'notes',
        'todos',
        'everyday',
        'family',
        'moving_house',
        null,
      ]) {
        expect(planningStarterQuestion(key), isNull, reason: '$key');
      }
    });
  });

  group('the answer sent', () {
    test('goal', () {
      expect(planningGoalAnswer('money', 50000), {
        'kind': 'money',
        'target': 50000,
      });
      expect(planningGoalAnswer('habit', 3), {'kind': 'habit', 'target': 3});
      expect(planningGoalAnswer('count', null), {
        'kind': 'count',
        'target': null,
      });
    });

    test('with how far along and the target date (2026-12-06)', () {
      expect(
        planningGoalAnswer(
          'money',
          50000,
          current: 12000,
          date: DateTime(2027, 6, 30),
        ),
        {
          'kind': 'money',
          'target': 50000,
          'current': 12000,
          'date': '2027-06-30',
        },
      );
      expect(
        planningGoalAnswer('checklist', null, date: DateTime(2027, 2, 1)),
        {'kind': 'steps', 'target': null, 'date': '2027-02-01'},
      );
      expect(
        planningGoalAnswer('habit', 3, date: DateTime(2027, 2, 1)),
        {'kind': 'habit', 'target': 3},
        reason: 'a habit has no target date',
      );
    });

    test("the app's checklist kind is the answer's steps", () {
      expect(planningGoalAnswer('checklist', null), {
        'kind': 'steps',
        'target': null,
      });
    });

    test('a trip: dates, where, both or neither (101400)', () {
      const lisbon = PlanningPlace(name: 'Lisbon', address: 'Lisbon, Portugal', lat: 38.72, lng: -9.14);
      expect(planningTripAnswer(start: DateTime(2027, 3, 1), end: DateTime(2027, 3, 8)), {
        'start': '2027-03-01',
        'end': '2027-03-08',
      });
      expect(planningTripAnswer(place: const PlanningPlace(name: 'Zanzibar')), {
        'place': {'name': 'Zanzibar'},
      });
      expect(planningTripAnswer(start: DateTime(2027, 3, 1), place: lisbon), {
        'start': '2027-03-01',
        'end': null,
        'place': {'name': 'Lisbon', 'address': 'Lisbon, Portugal', 'lat': 38.72, 'lng': -9.14},
      });
      expect(planningTripAnswer(), isNull);
    });

    test('dates', () {
      expect(planningDatesAnswer(DateTime(2027, 3, 1), null), {
        'start': '2027-03-01',
        'end': null,
      });
      expect(planningDatesAnswer(DateTime(2027, 3, 1), DateTime(2027, 3, 8)), {
        'start': '2027-03-01',
        'end': '2027-03-08',
      });
      expect(
        planningDatesAnswer(DateTime(2027, 3, 1), DateTime(2027, 3, 1)),
        {'start': '2027-03-01', 'end': null},
        reason: 'one day is a start only',
      );
    });

    test('a day, times a week, a budget', () {
      expect(planningDateAnswer(DateTime(2027, 6, 1)), {'date': '2027-06-01'});
      expect(planningTimesAWeekAnswer(4), {'per_week': 4});
      expect(planningBudgetAnswer(20000), {'budget': 20000});
    });
  });

  test(
    'the default target date: three months out, the month\'s last day when shorter',
    () {
      expect(
        planningGoalDefaultDate(DateTime(2026, 12, 6, 15)),
        DateTime(2027, 3, 6),
      );
      expect(
        planningGoalDefaultDate(DateTime(2026, 11, 30)),
        DateTime(2027, 2, 28),
      );
    },
  );

  group('template key', () {
    test('read from the home', () {
      final c = PlanningCategory.fromJson({
        ...fakeCategoryJson(id: 'c1'),
        'template_key': 'events',
      });
      expect(c.seedKey, isNull);
      expect(c.templateKey, 'events');
    });

    test('a raw row: the gallery key, else the seed key', () {
      expect(
        PlanningCategory.fromJson({
          ...fakeCategoryJson(id: 'c1'),
          'gallery_key': 'baby',
        }).templateKey,
        'baby',
      );
      expect(
        PlanningCategory.fromJson(
          fakeCategoryJson(id: 'c1', seedKey: 'goals'),
        ).templateKey,
        'goals',
      );
      expect(
        PlanningCategory.fromJson(fakeCategoryJson(id: 'c1')).templateKey,
        isNull,
      );
    });

    test('kept by copyWith', () {
      final c = PlanningCategory.fromJson({
        ...fakeCategoryJson(id: 'c1'),
        'template_key': 'events',
      });
      expect(c.copyWith(name: 'Ours').templateKey, 'events');
    });
  });

  group('createEntry', () {
    FakePlanningGateway gateway() => FakePlanningGateway({
      'create_planning_entry': (_) => fakeEntryDetailJson(),
    });

    test('sends the answer', () async {
      final g = gateway();
      await PlanningRepository(g).createEntry(
        id: 'e1',
        categoryId: 'c1',
        title: 'Sofa',
        useTemplate: true,
        currency: 'GHS',
        answers: {'kind': 'money', 'target': 50000},
      );
      expect(g.callsTo('create_planning_entry').single['p_answers'], {
        'kind': 'money',
        'target': 50000,
      });
    });

    test('no answer: no p_answers at all', () async {
      final g = gateway();
      await PlanningRepository(g).createEntry(
        id: 'e1',
        categoryId: 'c1',
        title: 'Sofa',
        useTemplate: true,
        currency: 'GHS',
      );
      expect(
        g.callsTo('create_planning_entry').single.containsKey('p_answers'),
        isFalse,
      );
    });
  });
}
