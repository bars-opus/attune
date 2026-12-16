// Planning workspace Round 7, Task 6: the itinerary grouped by day (pure).
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_itinerary.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';

final _en = AppLocalizationsEn();

PlanningItem row(String id, String? day) => PlanningItem.fromJson({
  ...fakeItemJson(id: id, text: id),
  'cells': {if (day != null) 'c4': day, 'c1': id},
});

PlanningEntryDetail detail(List<Map<String, dynamic>> blocks) =>
    PlanningEntryDetail.fromJson(
      fakeEntryDetailJson(seedKey: 'trips', blocks: blocks),
    );

void main() {
  final trip = (start: DateTime(2027, 3, 14), end: DateTime(2027, 3, 16));
  List<String?> days(List<PlanningItineraryDay> g) => [
    for (final d in g) d.day == null ? null : '${d.day!.month}-${d.day!.day}',
  ];

  test('groups by day, fills the trip, numbers trip days, undated last', () {
    final rows = [
      row('a', '2027-03-16'),
      row('b', '2027-03-14'),
      row('c', null),
      row('d', '2027-03-16'),
      row('e', '2027-03-20'),
    ];
    final g = planningItineraryGroups(rows, dayKey: 'c4', trip: trip);
    expect(days(g), ['3-14', '3-15', '3-16', '3-20', null]);
    expect([for (final d in g) d.dayNumber], [1, 2, 3, null, null]);
    expect(
      [
        for (final d in g) [for (final r in d.rows) r.id],
      ],
      [
        ['b'],
        [],
        ['a', 'd'],
        ['e'],
        ['c'],
      ],
    );
  });

  test('a long trip shows no empty days; no trip means no numbers', () {
    final rows = [row('a', '2027-03-20'), row('b', '2027-03-14')];
    final long = planningItineraryGroups(
      rows,
      dayKey: 'c4',
      trip: (start: DateTime(2027, 3, 1), end: DateTime(2027, 4, 9)),
    );
    expect(days(long), ['3-14', '3-20']);
    expect([for (final d in long) d.dayNumber], [14, 20]);
    final none = planningItineraryGroups(rows, dayKey: 'c4');
    expect(days(none), ['3-14', '3-20']);
    expect([for (final d in none) d.dayNumber], [null, null]);
    expect(
      days(
        planningItineraryGroups(
          rows,
          dayKey: 'c4',
          trip: trip,
          fillEmptyDays: false,
        ),
      ),
      ['3-14', '3-20'],
    );
  });

  test('a bad date is undated; no rows and no trip is empty', () {
    final g = planningItineraryGroups([
      row('a', 'Mon'),
      row('b', '2027-02-31x'),
    ], dayKey: 'c4');
    expect(days(g), [null]);
    expect(g.single.rows.length, 2);
    expect(planningItineraryGroups(const [], dayKey: 'c4'), isEmpty);
  });

  test('headers', () {
    expect(
      planningItineraryHeader(
        _en,
        PlanningItineraryDay(
          day: DateTime(2027, 3, 14),
          dayNumber: 1,
          rows: const [],
        ),
      ),
      'Day 1 - Sun, 14 Mar',
    );
    expect(
      planningItineraryHeader(
        _en,
        PlanningItineraryDay(
          day: DateTime(2027, 3, 20),
          dayNumber: null,
          rows: const [],
        ),
      ),
      'Sat, 20 Mar',
    );
    expect(
      planningItineraryHeader(
        _en,
        const PlanningItineraryDay(day: null, dayNumber: null, rows: []),
      ),
      'No day yet',
    );
  });

  test('the trip range prefers the countdown\'s date block', () {
    final d = detail([
      fakeBlockJson(
        id: 'leave',
        type: 'date',
        sortKey: 'A',
        dateStart: '2027-06-01',
      ),
      fakeBlockJson(
        id: 'poll',
        type: 'date',
        sortKey: 'B',
        dateStart: '2027-03-14',
        dateEnd: '2027-03-16',
      ),
      {
        ...fakeBlockJson(id: 'cd', type: 'countdown', sortKey: 'C'),
        'computed': {'target_date': '2027-03-14', 'date_block_id': 'poll'},
      },
    ]);
    expect(planningTripRange(d), (
      start: DateTime(2027, 3, 14),
      end: DateTime(2027, 3, 16),
    ));
    final first = detail([
      fakeBlockJson(id: 'x', type: 'date', sortKey: 'A'),
      fakeBlockJson(
        id: 'leave',
        type: 'date',
        sortKey: 'B',
        dateStart: '2027-06-01',
      ),
    ]);
    expect(planningTripRange(first), (
      start: DateTime(2027, 6, 1),
      end: DateTime(2027, 6, 1),
    ));
    expect(planningTripRange(detail(const [])), isNull);
  });
}
