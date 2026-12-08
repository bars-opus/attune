import 'package:attune/features/planning/data/planning_error.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/features/planning/domain/planning_item_details.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:attune/features/planning/presentation/planning_providers.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _u1 = '11111111-1111-1111-1111-111111111111';
const _u2 = '22222222-2222-2222-2222-222222222222';

Map<String, dynamic> _full() => {
  ...fakeItemJson(id: 'i1'),
  'created_at': '2026-12-01T08:00:00Z',
  'created_by': _u1,
  'notes': 'Ripe ones',
  'quantity': 2.5,
  'unit': 'kg',
  'important': true,
  'subitems': [
    {'id': 's1', 'text': 'Wash', 'done': true},
    {'id': 's2', 'text': 'Dry', 'done': false},
  ],
  'asked_by': _u2,
  'ask_state': 'pending',
  'ask_note': 'Can you?',
  'cheered_by': [_u2],
  'repeat_rule': {
    'freq': 'weekdays',
    'days': [1, 3],
  },
  'last_done': {'by': _u2, 'at': '2026-12-02T10:00:00Z'},
  'reminder': 'day_before',
  'reminder_time': '07:05',
};

void main() {
  group('PlanningItem.fromJson', () {
    test('round-trips every new field', () {
      final i = PlanningItem.fromJson(_full());
      expect(i.createdAt, DateTime.parse('2026-12-01T08:00:00Z'));
      expect(i.createdBy, _u1);
      expect(i.details.notes, 'Ripe ones');
      expect(i.details.quantity, 2.5);
      expect(i.details.unit, 'kg');
      expect(i.details.important, isTrue);
      expect(i.details.subitems.map((s) => (s.id, s.text, s.done)), [
        ('s1', 'Wash', true),
        ('s2', 'Dry', false),
      ]);
      expect(i.askedBy, _u2);
      expect(i.askState, PlanningAskState.pending);
      expect(i.askNote, 'Can you?');
      expect(i.cheeredBy, [_u2]);
      expect(i.details.repeat, PlanningRepeat.weekdays({1, 3}));
      expect(i.lastDone, (by: _u2, at: DateTime.parse('2026-12-02T10:00:00Z'), dueDate: null, paidBy: null, amountMinor: null));
      expect(i.details.reminder, PlanningReminder.dayBefore);
      expect(i.details.reminderTime, const TimeOfDay(hour: 7, minute: 5));
    });

    test('missing fields give defaults', () {
      final i = PlanningItem.fromJson(fakeItemJson(id: 'i1'));
      expect(i.details.important, isFalse);
      expect(i.details.reminder, PlanningReminder.byDefault);
      expect(i.details.subitems, isEmpty);
      expect(i.details.notes, isNull);
      expect(i.details.repeat, isNull);
      expect(i.details.reminderTime, isNull);
      expect(i.askState, isNull);
      expect(i.cheeredBy, isEmpty);
      expect(i.lastDone, isNull);
    });

    test('ask states and reminders parse; unknown values fall back', () {
      expect(
        PlanningItem.fromJson({
          ...fakeItemJson(id: 'a'),
          'ask_state': 'returned',
        }).askState,
        PlanningAskState.returned,
      );
      final i = PlanningItem.fromJson({
        ...fakeItemJson(id: 'a'),
        'ask_state': 'x',
        'reminder': 'none',
      });
      expect(i.askState, isNull);
      expect(i.details.reminder, PlanningReminder.none);
    });

    test('copyWith keeps the new fields', () {
      final i = PlanningItem.fromJson(_full()).copyWith(text: 'New');
      expect(i.details.notes, 'Ripe ones');
      expect(i.cheeredBy, [_u2]);
      expect(i.withVotes(const ['x']).details.unit, 'kg');
    });
  });

  group('PlanningRepeat wire shapes', () {
    test('toJson', () {
      expect(PlanningRepeat.daily.toJson(), {'freq': 'daily'});
      expect(PlanningRepeat.weekly.toJson(), {'freq': 'weekly'});
      expect(PlanningRepeat.monthly().toJson(), {'freq': 'monthly'});
      expect(PlanningRepeat.monthly(anchorDay: 31).toJson(), {
        'freq': 'monthly',
        'anchor_day': 31,
      });
      expect(PlanningRepeat.weekdays({3, 1}).toJson(), {
        'freq': 'weekdays',
        'days': [1, 3],
      });
    });

    test('fromJson', () {
      expect(PlanningRepeat.fromJson({'freq': 'daily'}), PlanningRepeat.daily);
      expect(
        PlanningRepeat.fromJson({'freq': 'monthly', 'anchor_day': 15}),
        PlanningRepeat.monthly(anchorDay: 15),
      );
      expect(
        PlanningRepeat.fromJson({
          'freq': 'weekdays',
          'days': [2, 4],
        }),
        PlanningRepeat.weekdays({2, 4}),
      );
      expect(PlanningRepeat.fromJson(null), isNull);
      expect(PlanningRepeat.fromJson({'freq': 'fortnightly'}), isNull);
      // Bills v2: every 3 months and every year are known now.
      expect(PlanningRepeat.fromJson({'freq': 'yearly'}), isA<PlanningRepeatYearly>());
      expect(PlanningRepeat.fromJson({'freq': 'quarterly'}), isA<PlanningRepeatQuarterly>());
    });
  });

  group('diffJson', () {
    const base = PlanningItemDetails(
      notes: 'n',
      quantity: 2,
      unit: 'kg',
      important: true,
      subitems: [PlanningSubitem(id: 's1', text: 'a', done: false)],
      repeat: PlanningRepeat.daily,
      reminder: PlanningReminder.dayOf,
      reminderTime: TimeOfDay(hour: 9, minute: 0),
    );

    test('no change sends nothing', () {
      expect(base.copyWith().diffJson(base), isEmpty);
      expect(
        const PlanningItemDetails().diffJson(const PlanningItemDetails()),
        isEmpty,
      );
    });

    test('only changed keys are sent', () {
      expect(base.copyWith(notes: 'm', important: false).diffJson(base), {
        'notes': 'm',
        'important': false,
      });
    });

    test('cleared values are null; reminder cleared is null (default)', () {
      final cleared = base.copyWith(
        clearNotes: true,
        clearQuantity: true,
        clearUnit: true,
        clearRepeat: true,
        reminder: PlanningReminder.byDefault,
        clearReminderTime: true,
        subitems: const [],
      );
      expect(cleared.diffJson(base), {
        'notes': null,
        'quantity': null,
        'unit': null,
        'repeat': null,
        'reminder': null,
        'reminder_time': null,
        'subitems': <Object>[],
      });
    });

    test('reminder values and time use wire strings', () {
      final d = base.copyWith(
        reminder: PlanningReminder.dayBefore,
        reminderTime: const TimeOfDay(hour: 7, minute: 5),
      );
      expect(d.diffJson(base), {
        'reminder': 'day_before',
        'reminder_time': '07:05',
      });
      expect(base.copyWith(reminder: PlanningReminder.none).diffJson(base), {
        'reminder': 'none',
      });
    });

    test('subitems and repeat serialise', () {
      final d = base.copyWith(
        subitems: const [PlanningSubitem(id: 's1', text: 'a', done: true)],
        repeat: PlanningRepeat.weekdays({5, 1}),
      );
      expect(d.diffJson(base), {
        'subitems': [
          {'id': 's1', 'text': 'a', 'done': true},
        ],
        'repeat': {
          'freq': 'weekdays',
          'days': [1, 5],
        },
      });
    });

    test('a server-set monthly anchor does not count as a change', () {
      final b = base.copyWith(repeat: PlanningRepeat.monthly(anchorDay: 12));
      expect(b.copyWith(repeat: PlanningRepeat.monthly()).diffJson(b), isEmpty);
      expect(base.copyWith(repeat: PlanningRepeat.monthly()).diffJson(base), {
        'repeat': {'freq': 'monthly'},
      });
    });
  });

  test('entry detail parses activity_muted, default false', () {
    expect(
      PlanningEntryDetail.fromJson(fakeEntryDetailJson()).activityMuted,
      isFalse,
    );
    final j = fakeEntryDetailJson();
    j['activity_muted'] = true;
    expect(PlanningEntryDetail.fromJson(j).activityMuted, isTrue);
  });

  group('repository', () {
    test(
      'updateItem sends the diff as p_details, empty without details',
      () async {
        final g = FakePlanningGateway({
          'update_planning_block_item':
              (_) => fakeItemJson(id: 'i1', version: 2),
        });
        final repo = PlanningRepository(g);
        await repo.updateItem(id: 'i1', version: 1, text: 'x');
        await repo.updateItem(
          id: 'i1',
          version: 1,
          text: 'x',
          details: const PlanningItemDetails(
            notes: 'hi',
            reminder: PlanningReminder.none,
          ),
          base: const PlanningItemDetails(unit: 'kg'),
        );
        final calls = g.callsTo('update_planning_block_item');
        expect(calls[0]['p_details'], isEmpty);
        expect(calls[1]['p_details'], {
          'notes': 'hi',
          'unit': null,
          'reminder': 'none',
        });
      },
    );

    test('the new RPCs send their params', () async {
      final g = FakePlanningGateway({
        'ask_planning_item': (_) => fakeItemJson(id: 'i1'),
        'answer_planning_item_ask': (_) => fakeItemJson(id: 'i1'),
        'set_planning_item_cheer': (_) => fakeItemJson(id: 'i1'),
        'snooze_planning_item_reminder': (_) => null,
        'set_planning_activity_muted': (_) => null,
      });
      final repo = PlanningRepository(g);
      await repo.askItem('i1', 3);
      await repo.answerAsk('i1', 3, accept: false, note: 'busy');
      await repo.setCheer('i1', true);
      await repo.snoozeReminder('i1', DateTime.utc(2026, 12, 5, 9));
      await repo.setActivityMuted('e1', true);
      expect(g.callsTo('ask_planning_item').single, {
        'p_id': 'i1',
        'p_version': 3,
      });
      expect(g.callsTo('answer_planning_item_ask').single, {
        'p_id': 'i1',
        'p_version': 3,
        'p_accept': false,
        'p_note': 'busy',
      });
      expect(g.callsTo('set_planning_item_cheer').single, {
        'p_id': 'i1',
        'p_on': true,
      });
      expect(g.callsTo('snooze_planning_item_reminder').single, {
        'p_id': 'i1',
        'p_until': '2026-12-05T09:00:00.000Z',
      });
      expect(g.callsTo('set_planning_activity_muted').single, {
        'p_entry_id': 'e1',
        'p_muted': true,
      });
    });
  });

  group('controller', () {
    const args = (relationshipId: 'r1', entryId: 'e1');
    late FakePlanningGateway g;
    late ProviderContainer c;

    Future<PlanningEntryController> ready() async {
      await c.read(planningEntryProvider(args).future);
      return c.read(planningEntryProvider(args).notifier);
    }

    PlanningEntryDetail now() =>
        c.read(planningEntryProvider(args)).requireValue;
    PlanningItem item() => now().blocks.first.items.first;

    setUp(() {
      g = FakePlanningGateway({
        'get_planning_entry':
            (_) => fakeEntryDetailJson(
              blocks: [
                fakeBlockJson(id: 'b1', items: [fakeItemJson(id: 'i1')]),
              ],
            ),
      });
      c = ProviderContainer(overrides: planningOverrides(g));
      addTearDown(c.dispose);
      c.listen(planningEntryProvider(args), (_, __) {});
    });

    test(
      'updateItem with details is optimistic and rolls back on refusal',
      () async {
        final ctl = await ready();
        // A refusal: offline edits queue instead (Task 11).
        g.handlers['update_planning_block_item'] =
            (_) => throw const PostgrestException(message: 'planning:invalid_input', code: 'P0001');
        final before = item();
        final f = ctl.updateItem(
          'b1',
          before,
          text: 'Milk',
          details: const PlanningItemDetails(notes: 'oat'),
        );
        expect(item().details.notes, 'oat', reason: 'optimistic');
        await expectLater(f, throwsA(isA<PlanningError>()));
        expect(item().details.notes, isNull, reason: 'rolled back');
        expect(g.callsTo('update_planning_block_item').single['p_details'], {
          'notes': 'oat',
        });
      },
    );

    test('setActivityMuted is optimistic and rolls back on refusal', () async {
      final ctl = await ready();
      g.handlers['set_planning_activity_muted'] =
          (_) => throw const PostgrestException(message: 'm', code: 'P0001');
      final f = ctl.setActivityMuted(true);
      expect(now().activityMuted, isTrue);
      await expectLater(f, throwsA(isA<PlanningError>()));
      expect(now().activityMuted, isFalse);
    });

    test('ask is optimistic, then the server item replaces it', () async {
      final ctl = await ready();
      g.handlers['ask_planning_item'] =
          (_) => {
            ...fakeItemJson(id: 'i1', version: 2),
            'asked_by': 'u-a',
            'ask_state': 'pending',
          };
      final f = ctl.askItem('b1', item());
      expect(item().askState, PlanningAskState.pending);
      await f;
      expect(item().version, 2);
    });
  });
}
