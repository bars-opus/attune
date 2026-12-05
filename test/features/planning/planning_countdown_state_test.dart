// Planning workspace Round 7, Task 6: the countdown's state (pure).
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_countdown.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';

Map<String, dynamic> countdown({String? target, String? dateBlock}) => {
  ...fakeBlockJson(id: 'cd', type: 'countdown', sortKey: 'A'),
  'computed': {'target_date': target, 'date_block_id': dateBlock},
};

Map<String, dynamic> option(String id, List<String> votes) => {
  ...fakeItemJson(id: id),
  'date_start': '2027-03-14',
  'date_end': '2027-03-18',
  'votes': votes,
};

PlanningCountdownState state(
  List<Map<String, dynamic>> blocks,
  DateTime today,
) {
  final d = PlanningEntryDetail.fromJson(
    fakeEntryDetailJson(seedKey: 'next_visit', blocks: blocks),
  );
  return planningCountdownState(
    d.blocks.firstWhere((b) => b.type == PlanningBlockType.countdown),
    d,
    today,
  );
}

void main() {
  final today = DateTime(2027, 3, 10);

  test('no poll and no date', () {
    expect(state([countdown()], today), isA<PlanningCountdownNoDate>());
  });

  test('pick your dates: empty, voting, ready', () {
    final empty = state([
      countdown(),
      fakeBlockJson(id: 'p', type: 'date_poll', sortKey: 'B'),
    ], today);
    expect(empty, isA<PlanningCountdownPickDates>());
    expect(
      (empty as PlanningCountdownPickDates).stage,
      PlanningPollStage.empty,
    );
    expect(empty.poll.id, 'p');
    final voting =
        state([
              countdown(),
              fakeBlockJson(
                id: 'p',
                type: 'date_poll',
                sortKey: 'B',
                items: [
                  option('o1', ['u-a']),
                ],
              ),
            ], today)
            as PlanningCountdownPickDates;
    expect((voting.stage, voting.ready), (PlanningPollStage.voting, null));
    final ready =
        state([
              countdown(),
              fakeBlockJson(
                id: 'p',
                type: 'date_poll',
                sortKey: 'B',
                items: [
                  option('o1', ['u-a']),
                  option('o2', ['u-b', 'u-a']),
                ],
              ),
            ], today)
            as PlanningCountdownPickDates;
    expect((ready.stage, ready.ready?.id), (PlanningPollStage.ready, 'o2'));
  });

  test('counting, today, together, past', () {
    PlanningCountdownState at(String start, String? end, {DateTime? on}) =>
        state([
          countdown(target: start, dateBlock: 'd'),
          fakeBlockJson(
            id: 'd',
            type: 'date',
            sortKey: 'B',
            dateStart: start,
            dateEnd: end,
          ),
        ], on ?? today);
    final c = at('2027-03-14', null) as PlanningCountdownCounting;
    expect((c.days, c.target), (4, DateTime(2027, 3, 14)));
    expect((at('2027-03-10', null) as PlanningCountdownCounting).days, 0);
    final t = at('2027-03-08', '2027-03-12') as PlanningCountdownTogether;
    expect((t.dayNumber, t.totalDays), (3, 5));
    expect(
      (at('2027-03-10', '2027-03-12') as PlanningCountdownTogether).dayNumber,
      1,
    );
    expect(
      (at('2027-03-01', '2027-03-05') as PlanningCountdownPast).daysAgo,
      5,
    );
    expect((at('2027-03-09', null) as PlanningCountdownPast).daysAgo, 1);
  });

  test('a target with no linked block counts as a single day', () {
    final c =
        state([countdown(target: '2027-03-12')], today)
            as PlanningCountdownCounting;
    expect(c.days, 2);
  });
}
