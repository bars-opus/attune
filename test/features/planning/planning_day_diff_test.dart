// Planning workspace Round 7 final review I3: day maths counts calendar
// days, so a 23- or 25-hour day across a clock change is still one day.
// The domain cases fail under TZ=Europe/London with plain
// `difference().inDays`; the helper cases skew the hours so they fail in
// any zone.
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/features/planning/domain/planning_countdown.dart';
import 'package:attune/features/planning/domain/planning_days.dart';
import 'package:attune/features/planning/domain/planning_itinerary.dart';
import 'package:attune/features/planning/presentation/widgets/countdown_block_view.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';

PlanningEntryDetail _visit() => PlanningEntryDetail.fromJson(
  fakeEntryDetailJson(
    seedKey: 'next_visit',
    blocks: [
      {
        ...fakeBlockJson(id: 'cd', type: 'countdown', sortKey: 'A'),
        'computed': {'target_date': '2027-03-26', 'date_block_id': 'd1'},
      },
      fakeBlockJson(
        id: 'd1',
        type: 'date',
        sortKey: 'B',
        dateStart: '2027-03-26',
        dateEnd: '2027-04-01',
      ),
    ],
  ),
);

void main() {
  group('planningDayDiff', () {
    test('a 23-hour day (spring forward) is one day', () {
      // 26 Mar 01:00 to 29 Mar 00:00 is 71 hours: three calendar days.
      expect(
        planningDayDiff(DateTime(2027, 3, 29), DateTime(2027, 3, 26, 1)),
        3,
      );
    });

    test('a 25-hour day (fall back) is one day', () {
      expect(
        planningDayDiff(DateTime(2027, 10, 31, 23), DateTime(2027, 10, 30)),
        1,
      );
    });

    test('backwards is negative; the same day is 0', () {
      expect(
        planningDayDiff(DateTime(2027, 3, 26), DateTime(2027, 3, 29, 5)),
        -3,
      );
      expect(
        planningDayDiff(DateTime(2027, 3, 28, 23), DateTime(2027, 3, 28)),
        0,
      );
    });
  });

  test('a visit across the March change: Day 4 of 7 on 29 Mar', () {
    final d = _visit();
    final s = planningCountdownState(d.blocks.first, d, DateTime(2027, 3, 29));
    expect(s, isA<PlanningCountdownTogether>());
    s as PlanningCountdownTogether;
    expect((s.dayNumber, s.totalDays), (4, 7));
  });

  test('counting across the change: 6 days to go', () {
    final d = _visit();
    final s = planningCountdownState(d.blocks.first, d, DateTime(2027, 3, 20));
    expect((s as PlanningCountdownCounting).days, 6);
    expect(
      planningCountdownLabel(AppLocalizationsEn(), DateTime(2027, 3, 26), DateTime(2027, 3, 20)),
      '6 days',
    );
  });

  test('past across the change counts from the last day', () {
    final d = _visit();
    final s = planningCountdownState(d.blocks.first, d, DateTime(2027, 4, 3));
    expect((s as PlanningCountdownPast).daysAgo, 2);
  });

  test('the itinerary fills every trip day, the last one too', () {
    final days = planningItineraryGroups(
      [
        PlanningItem.fromJson({
          ...fakeItemJson(id: 'r1'),
          'cells': {'c4': '2027-04-01'},
        }),
      ],
      dayKey: 'c4',
      trip: (start: DateTime(2027, 3, 26), end: DateTime(2027, 4, 1)),
    );
    expect(days.length, 7);
    expect(days.last.day, DateTime(2027, 4, 1));
    expect(days.last.dayNumber, 7);
    expect(days[3].dayNumber, 4);
  });
}
