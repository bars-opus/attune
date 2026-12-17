// Planning workspace Round 5, Task 7: the history read, the habit week
// maths and the chart series / summary (no names, ever).
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/features/planning/domain/goal_history.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = AppLocalizationsEn();

void main() {
  group('week buckets at the boundary', () {
    test('Sunday 23:59 belongs to that Monday', () {
      expect(
        planningWeekStart(DateTime(2026, 12, 6, 23, 59)),
        DateTime(2026, 11, 30),
      );
    });
    test('Monday 00:00 is its own week', () {
      expect(planningWeekStart(DateTime(2026, 12, 7)), DateTime(2026, 12, 7));
    });
    test('across a month and a year', () {
      expect(planningWeekStart(DateTime(2027, 1, 2)), DateTime(2026, 12, 28));
    });
    test('the seven days, Monday first', () {
      final days = planningWeekDays(DateTime(2026, 11, 30));
      expect(days.length, 7);
      expect(days.first, DateTime(2026, 11, 30));
      expect(days.last, DateTime(2026, 12, 6));
    });
  });

  final numeric = PlanningProgressHistory.fromJson({
    'mode': 'numeric',
    'started_on': '2026-12-01',
    'points': [
      {'at': '2026-12-02T10:00:00Z', 'value': 10, 'total': 100},
      {'at': '2026-12-03T10:00:00Z', 'value': 30, 'total': 100},
      {'at': '2026-12-05T10:00:00Z', 'value': 35, 'total': 100},
    ],
  });

  test('the series starts at 0 on the start day and ends now', () {
    final s = planningChartSeries(numeric, now: DateTime.utc(2026, 12, 5, 12));
    expect(s.first, (at: DateTime(2026, 12, 1), y: 0.0));
    expect(s.map((p) => p.y), [0, 10, 30, 35, 35]);
    expect(s.last.at, DateTime.utc(2026, 12, 5, 12));
  });

  test('no points: no series', () {
    expect(
      planningChartSeries(
        const PlanningProgressHistory(mode: 'numeric'),
        now: DateTime(2026),
      ),
      isEmpty,
    );
  });

  String d(DateTime x) => '${x.day}/${x.month}';

  test('summary for a number goal', () {
    expect(
      planningHistorySummary(
        _en,
        numeric,
        value: (v) => '$v',
        date: d,
        now: DateTime.utc(2026, 12, 5, 12),
      ),
      'From 0 on 1/12 to 35 on 5/12, target 100',
    );
  });

  test('summary for a steps goal (no target)', () {
    final steps = PlanningProgressHistory.fromJson({
      'mode': 'checklist',
      'points': [
        {'at': '2026-12-02T10:00:00Z', 'value': 1, 'total': null},
        {'at': '2026-12-04T10:00:00Z', 'value': 2, 'total': null},
      ],
    });
    expect(
      planningHistorySummary(
        _en,
        steps,
        value: (v) => '$v steps',
        date: d,
        now: DateTime.utc(2026, 12, 4, 10),
      ),
      'From 1 steps on 2/12 to 2 steps on 4/12',
    );
  });

  test('summary for a habit', () {
    final habit = PlanningProgressHistory.fromJson({
      'mode': 'habit',
      'per_week': 5,
      'weeks': [
        for (var i = 0; i < 12; i++)
          {
            'week_start': '2026-09-${(14 + i).toString().padLeft(2, '0')}',
            'count': i == 11 ? 3 : 0,
          },
      ],
    });
    expect(habit.isHabit, isTrue);
    expect(habit.weeks.length, 12);
    final text = planningHistorySummary(_en, habit, value: (v) => '$v', date: d);
    expect(text, 'This week 3 of 5; 12 weeks shown');
    expect(text, isNot(matches(RegExp(r'Ama|Kofi|You'))));
  });
}
