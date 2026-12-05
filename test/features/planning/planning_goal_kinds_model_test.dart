// Planning workspace Round 5, Task 7: a goal's kinds, check-ins and the
// celebration fields as the app reads them, the habit mark's wire shape,
// and the taken-day error.
import 'package:attune/features/planning/data/planning_error.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/planning_workspace_flag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

Map<String, dynamic> _habit({
  int current = 3,
  int? perWeek = 5,
  Map<String, dynamic> extra = const {},
}) => {
  ...fakeBlockJson(
    id: 'h',
    type: 'progress',
    payload: {'mode': 'habit', 'title': 'Cook at home', ...extra},
  ),
  'target_minor': perWeek,
  'computed': {
    'mode': 'habit',
    'current': current,
    'per_week': perWeek,
    'week_start': '2026-11-30',
    'marked_days': ['2026-11-30', '2026-12-01', '2026-12-03'],
  },
};

void main() {
  test('a habit block reads as a habit', () {
    final p = PlanningBlock.fromJson(_habit()).progress!;
    expect(p.isHabit, isTrue);
    expect(p.isChecklist, isFalse);
    expect(p.isMoney, isFalse);
    expect(p.perWeek, 5);
    expect(p.weekStart, DateTime(2026, 11, 30));
    expect(p.markedDays, [
      DateTime(2026, 11, 30),
      DateTime(2026, 12, 1),
      DateTime(2026, 12, 3),
    ]);
    expect(p.isComplete, isFalse);
    expect(p.weekDone, isFalse);
    expect(p.fraction, closeTo(0.6, 0.001));
  });

  test('a habit with its week counted is weekDone, never complete', () {
    final p = PlanningBlock.fromJson(_habit(current: 5)).progress!;
    expect(p.weekDone, isTrue);
    expect(p.isComplete, isFalse);
  });

  test('a leftover unit on a habit is not money; a money goal still is', () {
    expect(
      PlanningBlock.fromJson(
        _habit(extra: {'unit': 'money'}),
      ).progress!.isMoney,
      isFalse,
    );
    final money =
        PlanningBlock.fromJson({
          ...fakeBlockJson(
            id: 'm',
            type: 'progress',
            payload: {'mode': 'numeric', 'unit': 'money'},
          ),
          'computed': {'mode': 'numeric', 'current': 10},
        }).progress!;
    expect(money.isMoney, isTrue);
    expect(money.isHabit, isFalse);
  });

  test('check-ins, my check-in this week and items_more parse', () {
    final b = PlanningBlock.fromJson({
      ..._habit(extra: {'checkin': true}),
      'items_more': true,
      'checkin_mine_this_week': 'c1',
      'checkins': [
        {
          'id': 'c1',
          'user_id': 'u-a',
          'week_start': '2026-11-30',
          'line': 'Cooked 4 times',
          'feeling': 'great',
          'created_at': '2026-12-02T10:00:00Z',
          'updated_at': '2026-12-02T10:00:00Z',
        },
        {
          'id': 'c2',
          'user_id': 'u-b',
          'week_start': '2026-11-23',
          'line': 'Hard week',
          'feeling': 'hard',
          'created_at': '2026-11-25T10:00:00Z',
          'updated_at': '2026-11-25T10:00:00Z',
        },
      ],
    });
    final p = b.progress!;
    expect(p.checkinOn, isTrue);
    expect(p.itemsMore, isTrue);
    expect(p.myCheckinThisWeek, 'c1');
    expect(p.checkins.map((c) => c.feeling), [
      PlanningFeeling.great,
      PlanningFeeling.hard,
    ]);
    expect(p.checkins.first.weekStart, DateTime(2026, 11, 30));
    // copyWith keeps them.
    expect(b.copyWith(version: 9).checkins.length, 2);
  });

  test('a mark carries the day it counts for', () {
    final i = PlanningItem.fromJson({
      ...fakeItemJson(id: 'i1'),
      'counts_for': '2026-12-04',
    });
    expect(i.countsFor, DateTime(2026, 12, 4));
    expect(PlanningItem.fromJson(fakeItemJson(id: 'i2')).countsFor, isNull);
  });

  test(
    'the entry reads celebrated_at / celebration_seen; absent means seen',
    () {
      final j = fakeEntryDetailJson(seedKey: 'goals');
      final entry = Map<String, dynamic>.from(j['entry'] as Map);
      expect(PlanningEntry.fromJson(entry).celebrationSeen, isTrue);
      expect(PlanningEntry.fromJson(entry).celebratedAt, isNull);
      final reached = PlanningEntry.fromJson({
        ...entry,
        'celebrated_at': '2026-12-05T10:00:00Z',
        'celebration_seen': false,
      });
      expect(reached.celebratedAt, DateTime.utc(2026, 12, 5, 10));
      expect(reached.celebrationSeen, isFalse);
    },
  );

  test('a taken day maps to PlanningHabitDayTaken with who and when', () {
    final e = mapPlanningError(
      const PostgrestException(
        message: 'planning:invalid_input',
        code: 'P0001',
        hint:
            '{"field": "day", "reason": "taken", "by": "u-b", "at": "2026-12-05T19:40:00+00:00"}',
      ),
    );
    expect(e, isA<PlanningHabitDayTaken>());
    final t = e as PlanningHabitDayTaken;
    expect(t.by, 'u-b');
    expect(t.at, DateTime.utc(2026, 12, 5, 19, 40));
    expect(t.field, 'day');
    expect(planningErrorMessage(t), 'Already counted for that day.');
    // Any other day refusal is a plain invalid input.
    final plain = mapPlanningError(
      const PostgrestException(
        message: 'planning:invalid_input',
        code: 'P0001',
        hint: '{"field": "day"}',
      ),
    );
    expect(plain, isNot(isA<PlanningHabitDayTaken>()));
  });

  test('the goal RPCs send what the server expects', () async {
    final gw = FakePlanningGateway({
      'get_planning_progress_history':
          (_) => {'mode': 'habit', 'per_week': 5, 'weeks': []},
      'save_planning_goal_checkin': (_) => {'id': 'c1'},
      'delete_planning_goal_checkin': (_) => null,
      'mark_planning_goal_celebration_seen': (_) => null,
    });
    final repo = PlanningRepository(gw);
    expect((await repo.progressHistory('h')).isHabit, isTrue);
    await repo.saveGoalCheckin(
      'h',
      line: 'Going well',
      feeling: PlanningFeeling.good,
    );
    await repo.deleteGoalCheckin('c1');
    await repo.markCelebrationSeen('e1');
    expect(gw.callsTo('save_planning_goal_checkin').single, {
      'p_block_id': 'h',
      'p_line': 'Going well',
      'p_feeling': 'good',
    });
    expect(gw.callsTo('delete_planning_goal_checkin').single, {'p_id': 'c1'});
    expect(gw.callsTo('mark_planning_goal_celebration_seen').single, {
      'p_entry_id': 'e1',
    });
  });

  test('markHabit sends the day, or nothing for today', () async {
    final gw = FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [_habit()]),
      'save_planning_rich_item':
          (p) => {
            ...fakeItemJson(id: p['p_id'] as String),
            'counts_for': '2026-12-04',
          },
    });
    final c = ProviderContainer(overrides: planningOverrides(gw));
    addTearDown(c.dispose);
    const args = (relationshipId: 'r1', entryId: 'e1');
    await c.read(planningEntryProvider(args).future);
    final n = c.read(planningEntryProvider(args).notifier);
    final mark = await n.markHabit('h', day: DateTime(2026, 12, 4));
    expect(mark.countsFor, DateTime(2026, 12, 4));
    await n.markHabit('h');
    final sent =
        gw
            .callsTo('save_planning_rich_item')
            .map((p) => p['p_fields'])
            .toList();
    expect(sent, [
      {'day': '2026-12-04'},
      <String, dynamic>{},
    ]);
  });

  test('the R5 flag is read through planningOverrides', () async {
    for (final on in [true, false]) {
      final c = ProviderContainer(
        overrides: planningOverrides(FakePlanningGateway(), workspaceR5: on),
      );
      addTearDown(c.dispose);
      await c.read(planningWorkspaceR5Provider.future);
      expect(c.read(planningWorkspaceR5OnProvider), on);
    }
  });
}
