// The goal pace rule, Dart <-> SQL parity (plan 2026-12-03, Task 3).
//
// A seeded grid of goals (Random(20261203)) is run through
// planningGoalPace and written to
// supabase/tests/fixtures/planning_goal_pace_grid.csv as
// done,total,started_on,target_date,today,behind. The SQL contract
// (supabase/tests/planning_goal_pace_contracts.sql) checks that
// planning_goal_behind_pace agrees on every row, so the weekly nudge says
// "behind" exactly when the app does.
//
// Regenerate with: UPDATE_PACE_GRID=1 flutter test <this file>.
// Otherwise the test fails when the file and the rule disagree.
import 'dart:io';
import 'dart:math';

import 'package:attune/features/planning/domain/goal_pace.dart';
import 'package:flutter_test/flutter_test.dart';

const _fixture = 'supabase/tests/fixtures/planning_goal_pace_grid.csv';

class _Case {
  const _Case({
    required this.done,
    required this.total,
    required this.startedOn,
    required this.targetDate,
    required this.today,
  });

  final int done;
  final int total;
  final DateTime? startedOn;
  final DateTime? targetDate;
  final DateTime today;

  PlanningPace? get pace => planningGoalPace(
    done: done,
    total: total,
    startedOn: startedOn,
    targetDate: targetDate,
    today: today,
  );

  bool get behind => pace is PaceBehind;

  _Case copyWith({int? done, DateTime? targetDate}) => _Case(
    done: done ?? this.done,
    total: total,
    startedOn: startedOn,
    targetDate: targetDate ?? this.targetDate,
    today: today,
  );
}

// Calendar arithmetic (never 24-hour steps) so a DST change can't shift a date.
DateTime _plus(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

String _iso(DateTime? d) =>
    d == null
        ? ''
        : '${d.year.toString().padLeft(4, '0')}-'
            '${d.month.toString().padLeft(2, '0')}-'
            '${d.day.toString().padLeft(2, '0')}';

List<_Case> _grid() {
  final rnd = Random(20261203);
  final today = DateTime(2026, 12, 3);
  final cases = <_Case>[];
  for (var n = 0; n < 1500; n++) {
    // Every tenth case is money in minor units.
    final total =
        n % 10 == 9
            ? 1000000 + rnd.nextInt(1000000000 - 1000000 + 1)
            : 1 + rnd.nextInt(60);
    final done = rnd.nextInt(total + 3); // 0 .. total + 2
    final startedAgo = rnd.nextInt(401); // 0 .. 400
    final dueIn = -3 + rnd.nextInt(404); // -3 .. 400
    cases.add(
      _Case(
        done: done,
        total: total,
        startedOn: _plus(today, -startedAgo),
        targetDate: _plus(today, dueIn),
        today: today,
      ),
    );
  }

  // The hand cases of planning_goal_pace_test.dart (today 2026-10-18,
  // started 10 days before unless stated).
  final hand = DateTime(2026, 10, 18);
  _Case h({
    int done = 0,
    int total = 10,
    int startedDaysAgo = 10,
    int? dueIn = 30,
  }) => _Case(
    done: done,
    total: total,
    startedOn: _plus(hand, -startedDaysAgo),
    targetDate: dueIn == null ? null : _plus(hand, dueIn),
    today: hand,
  );
  cases.addAll([
    h(done: 3, dueIn: null),
    h(total: 0),
    h(done: 10),
    h(done: 12),
    h(done: 0),
    h(done: 4, dueIn: -1),
    h(done: 8, dueIn: 0),
    h(done: 4, dueIn: 18),
    h(done: 5, dueIn: 60),
    h(done: 2, dueIn: 28),
    h(done: 1, dueIn: 3),
    h(done: 1, startedDaysAgo: 0, dueIn: 30),
    h(done: 1, dueIn: 63),
    h(done: 1, total: 14, dueIn: 120),
    // Across the spring-forward change (the DST fix).
    _Case(
      done: 1,
      total: 10,
      startedOn: DateTime(2026, 3, 7),
      targetDate: DateTime(2026, 3, 20),
      today: DateTime(2026, 3, 9),
    ),
    // No pace: nothing to do, or no date.
    _Case(
      done: 0,
      total: 0,
      startedOn: _plus(today, -5),
      targetDate: _plus(today, 10),
      today: today,
    ),
    _Case(
      done: 2,
      total: 10,
      startedOn: _plus(today, -10),
      targetDate: null,
      today: today,
    ),
    // No start date: a goal counts one day.
    _Case(
      done: 1,
      total: 10,
      startedOn: null,
      targetDate: _plus(today, 5),
      today: today,
    ),
  ]);
  return cases;
}

String _csv(List<_Case> cases) {
  final b = StringBuffer('done,total,started_on,target_date,today,behind\n');
  for (final c in cases) {
    b.writeln(
      '${c.done},${c.total},${_iso(c.startedOn)},${_iso(c.targetDate)},'
      '${_iso(c.today)},${c.behind}',
    );
  }
  return b.toString();
}

// A real verdict on pace (not "not started", "due today", "overdue",
// "reached" or none): the rows where more done or more time can only help.
bool _onPace(_Case c) {
  final p = c.pace;
  return p is PaceOnTrack || p is PaceAhead;
}

void main() {
  final cases = _grid();

  test('the grid matches the SQL fixture', () {
    final text = _csv(cases);
    final file = File(_fixture);
    if (Platform.environment['UPDATE_PACE_GRID'] == '1') {
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(text);
    }
    expect(file.existsSync(), isTrue, reason: 'run with UPDATE_PACE_GRID=1');
    expect(file.readAsStringSync(), text);
    expect(cases.length, greaterThanOrEqualTo(1500));
    // The grid exercises both answers.
    expect(cases.where((c) => c.behind).length, greaterThan(100));
    expect(cases.where((c) => !c.behind).length, greaterThan(100));
  });

  test('more done never makes a goal more behind', () {
    for (final c in cases.where((c) => _onPace(c) && c.done < c.total)) {
      expect(
        c.copyWith(done: c.done + 1).behind,
        isFalse,
        reason: '${c.done}/${c.total} from ${c.startedOn} to ${c.targetDate}',
      );
    }
  });

  test('a later date never makes a goal more behind', () {
    for (final c in cases.where((c) => _onPace(c) && c.targetDate != null)) {
      expect(
        c.copyWith(targetDate: _plus(c.targetDate!, 1)).behind,
        isFalse,
        reason: '${c.done}/${c.total} from ${c.startedOn} to ${c.targetDate}',
      );
    }
  });
}
