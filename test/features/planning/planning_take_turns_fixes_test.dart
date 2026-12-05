// Round 4 final review fixes
// (.superpowers/sdd/2026-12-05-planning-workspace-round4/final-review.md):
// I1 a tick names the occurrence it saw (p_due_date), offline too;
// M1/M5 a tick the server ignored ("noop") gets no petals and no Undo;
// I2 no save fails over turns (the client sends turns only with a member
// owner; asking with turns keeps Me as the owner).
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/features/planning/domain/planning_item_details.dart';
import 'package:attune/features/planning/domain/planning_outbox.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_todos_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_item_details_sheet.dart';
import 'package:attune/core/ui/glass/glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'planning_todos_test.dart' show todoJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

Map<String, dynamic> _repeatTodo(String id, String due, {String who = 'u-a'}) =>
    {
      ...fakeItemJson(id: id, text: 'Walk the dog', assignedTo: who),
      ...todoJson(
        id,
        text: 'Walk the dog',
        assignedTo: who,
        due: due,
        entryId: 'e1',
      ),
      'repeat_rule': {'freq': 'daily', 'turns': true},
    };

Map<String, dynamic> _list(List<Map<String, dynamic>> rows) => {
  'members': [
    {'id': 'u-a', 'display_name': 'Ama'},
    {'id': 'u-b', 'display_name': 'Kofi'},
  ],
  'todos': rows,
  'truncated': false,
};

void main() {
  group('I1: the tick names its occurrence', () {
    test('the repository sends p_due_date and reads noop', () async {
      final g = FakePlanningGateway({
        'set_planning_block_item_checked':
            (_) => {...fakeItemJson(id: 'i1'), 'noop': true},
      });
      final repo = PlanningRepository(g);
      final r = await repo.checkItem(
        id: 'i1',
        checked: true,
        opId: 'op1',
        dueDate: DateTime(2026, 12, 5),
      );
      expect(g.callsTo('set_planning_block_item_checked').single, {
        'p_id': 'i1',
        'p_checked': true,
        'p_op_id': 'op1',
        'p_due_date': '2026-12-05',
      });
      expect(r.noop, isTrue);
      expect(r.item.id, 'i1');
    });

    test('a queued tick keeps the date it was shown, and replays it', () async {
      const op = CheckItemOp(
        opId: 'o1',
        relationshipId: 'r1',
        entryId: 'e1',
        itemId: 'i1',
        checked: true,
        dueDate: '2026-12-05',
      );
      final back = OutboxOp.fromJson(op.toJson())! as CheckItemOp;
      expect(back.dueDate, '2026-12-05');

      final store = MemoryOutboxStore()..raw = [op.toJson()];
      final g = FakePlanningGateway({
        'set_planning_block_item_checked':
            (p) => fakeItemJson(id: p['p_id'] as String),
      });
      final c = ProviderContainer(
        overrides: planningOverrides(g, store: store),
      );
      addTearDown(c.dispose);
      await c.read(planningOutboxProvider).replay();
      expect(
        g.callsTo('set_planning_block_item_checked').single['p_due_date'],
        '2026-12-05',
      );
    });

    test(
      'To-dos: a tick sends its due date; offline it queues with it',
      () async {
        final rows = [_repeatTodo('d1', '2026-12-05')];
        final g = FakePlanningGateway({
          'list_planning_todos': (_) => _list(rows),
          'set_planning_block_item_checked':
              (p) => fakeItemJson(id: p['p_id'] as String),
        });
        final store = MemoryOutboxStore();
        final c = ProviderContainer(
          overrides: planningOverrides(g, store: store),
        );
        addTearDown(c.dispose);
        final provider = planningTodosProvider('r1');
        c.listen(provider, (_, __) {});
        await c.read(provider.future);
        await c
            .read(provider.notifier)
            .tick(c.read(provider).requireValue.todos.single);
        expect(
          g.callsTo('set_planning_block_item_checked').single['p_due_date'],
          '2026-12-05',
        );

        g.handlers['set_planning_block_item_checked'] =
            (_) => throw Exception('SocketException: offline');
        c.invalidate(provider);
        await c.read(provider.future);
        await c
            .read(provider.notifier)
            .tick(c.read(provider).requireValue.todos.single);
        final queued = [
          for (final op in await c.read(planningOutboxProvider).pending())
            op as CheckItemOp,
        ];
        expect(queued.single.dueDate, '2026-12-05');
      },
    );

    test('To-dos: a tick the server ignored is TickOutcome.ignored', () async {
      final rows = [_repeatTodo('d1', '2026-12-05')];
      final g = FakePlanningGateway({
        'list_planning_todos': (_) => _list(rows),
        'set_planning_block_item_checked':
            (p) => {
              ...fakeItemJson(id: 'd1', assignedTo: 'u-b'),
              'due_date': '2026-12-06',
              'noop': true,
            },
      });
      final c = ProviderContainer(overrides: planningOverrides(g));
      addTearDown(c.dispose);
      final provider = planningTodosProvider('r1');
      c.listen(provider, (_, __) {});
      await c.read(provider.future);
      final out = await c
          .read(provider.notifier)
          .tick(c.read(provider).requireValue.todos.single);
      expect(out, TickOutcome.ignored);
    });

    test(
      'the plan: a repeating tick sends its due date; a noop is ignored',
      () async {
        final g = FakePlanningGateway({
          'get_planning_entry':
              (_) => fakeEntryDetailJson(
                seedKey: 'home',
                blocks: [
                  fakeBlockJson(
                    id: 'cl',
                    payload: {'title': 'Chores'},
                    items: [
                      {
                        ...fakeItemJson(
                          id: 'i1',
                          text: 'Bins',
                          assignedTo: 'u-a',
                        ),
                        'due_date': '2026-12-05',
                        'repeat_rule': {'freq': 'weekly', 'turns': true},
                      },
                    ],
                  ),
                ],
              ),
          'set_planning_block_item_checked':
              (_) => {
                ...fakeItemJson(id: 'i1', text: 'Bins', assignedTo: 'u-b'),
                'due_date': '2026-12-12',
                'noop': true,
              },
        });
        final c = ProviderContainer(overrides: planningOverrides(g));
        addTearDown(c.dispose);
        const args = (relationshipId: 'r1', entryId: 'e1');
        final provider = planningEntryProvider(args);
        c.listen(provider, (_, __) {});
        final d = await c.read(provider.future);
        final item = d.blocks.single.items.single;
        final out = await c
            .read(provider.notifier)
            .setChecked('cl', item, true);
        expect(
          g.callsTo('set_planning_block_item_checked').single['p_due_date'],
          '2026-12-05',
        );
        expect(out, TickOutcome.ignored);
        final now = c.read(provider).requireValue.blocks.single.items.single;
        expect(now.isChecked, isFalse);
        expect(now.assignedTo, 'u-b');
      },
    );
  });

  testWidgets('M5: a tick the server ignored gets no Undo, and says so', (
    t,
  ) async {
    final rows = [
      _repeatTodo('d1', DateTime.now().toIso8601String().substring(0, 10)),
    ];
    final g = FakePlanningGateway({
      'list_planning_todos': (_) => _list(rows),
      'list_planning_done_todos': (_) => _list(const []),
      'set_planning_block_item_checked':
          (p) => {...fakeItemJson(id: 'd1', assignedTo: 'u-b'), 'noop': true},
    });
    await t.pumpWidget(
      planningTestApp(
        g,
        const PlanningTodosScreen(relationshipId: 'r1'),
        coupleName: 'The Harolds',
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byType(Checkbox).first);
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Undo'), findsNothing);
    expect(find.text('Already done. It has moved on.'), findsOneWidget);
    await t.pumpAndSettle();
  });

  group('I2: no save fails over turns', () {
    test(
      'asking with turns on an item that was ours keeps Me as the owner',
      () {
        final item = PlanningItem.fromJson({
          ...fakeItemJson(id: 'i1'),
          'due_date': '2026-12-05',
        });
        const members = [
          PlanningMember(id: 'u-a', displayName: 'Ama'),
          PlanningMember(id: 'u-b', displayName: 'Kofi'),
        ];
        PlanningItemEdit edit({required bool turns, bool ask = true}) => (
          text: 'x',
          section: null,
          assignedTo: 'u-b',
          dueDate: DateTime(2026, 12, 5),
          details: PlanningItemDetails(
            repeat: PlanningRepeat.weekly,
            takeTurns: turns,
          ),
          askPartner: ask,
        );
        expect(
          planningEditOwner(
            item,
            edit(turns: true),
            me: 'u-a',
            members: members,
          ),
          'u-a',
        );
        expect(
          planningEditOwner(
            item,
            edit(turns: false),
            me: 'u-a',
            members: members,
          ),
          isNull,
        );
        expect(
          planningEditOwner(
            item,
            edit(turns: true, ask: false),
            me: 'u-a',
            members: members,
          ),
          'u-b',
        );
      },
    );

    test('Us → Take turns → Ask: saves a member owner, then asks', () async {
      final item = {
        ...fakeItemJson(id: 't1', text: 'Bins'),
        'due_date': '2026-12-05',
      };
      final g = FakePlanningGateway({
        'list_planning_todos':
            (_) => _list([
              {
                ...item,
                ...todoJson(
                  't1',
                  text: 'Bins',
                  due: '2026-12-05',
                  entryId: 'e1',
                ),
              },
            ]),
        'get_planning_entry':
            (_) => fakeEntryDetailJson(
              blocks: [
                fakeBlockJson(
                  id: 'cl',
                  payload: {'title': 'Chores'},
                  items: [item],
                ),
              ],
            ),
        'update_planning_block_item':
            (p) => {...item, 'assigned_to': p['p_assigned_to'], 'version': 2},
        'ask_planning_item':
            (_) => {...item, 'assigned_to': 'u-b', 'version': 3},
      });
      final c = ProviderContainer(overrides: planningOverrides(g));
      addTearDown(c.dispose);
      final provider = planningTodosProvider('r1');
      c.listen(provider, (_, __) {});
      await c.read(provider.future);
      final todo = c.read(provider).requireValue.todos.single;
      final ctl = c.read(provider.notifier);
      final loaded = await ctl.loadItem(todo);
      await ctl.editDetails(todo, loaded, (
        text: 'Bins',
        section: null,
        assignedTo: 'u-b',
        dueDate: DateTime(2026, 12, 5),
        details: const PlanningItemDetails(
          repeat: PlanningRepeat.weekly,
          takeTurns: true,
        ),
        askPartner: true,
      ));
      final save = g.callsTo('update_planning_block_item').single;
      expect(save['p_assigned_to'], 'u-a');
      expect(save['p_details'], {
        'repeat': {'freq': 'weekly', 'turns': true},
      });
      expect(g.callsTo('ask_planning_item'), hasLength(1));
    });

    Future<List<PlanningItemEdit?>> openSheet(
      WidgetTester tester,
      PlanningItem item, {
      required bool r4,
      required List<PlanningMember> members,
    }) async {
      final results = <PlanningItemEdit?>[];
      await tester.pumpWidget(
        planningTestApp(
          FakePlanningGateway({}),
          Scaffold(
            body: Builder(
              builder:
                  (context) => TextButton(
                    onPressed: () async {
                      results.add(
                        await showPlanningItemDetails(
                          context,
                          relationshipId: 'r1',
                          item: item,
                          members: members,
                          meId: 'u-a',
                          asks: true,
                        ),
                      );
                    },
                    child: const Text('open'),
                  ),
            ),
          ),
          coupleName: 'The Harolds',
          workspaceR4: r4,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return results;
    }

    Future<void> pickDaily(WidgetTester tester) async {
      final select = find.ancestor(
        of: find.text('Repeat'),
        matching: find.byWidgetPredicate((w) => w is GlassSelect),
      );
      await tester.ensureVisible(select.first);
      await tester.pumpAndSettle();
      await tester.tap(select.first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Every day').last);
      await tester.pumpAndSettle();
    }

    final turnsItem = PlanningItem.fromJson({
      ...fakeItemJson(id: 'i1', text: 'Bins', assignedTo: 'u-a'),
      'due_date': '2026-12-10',
      'repeat_rule': {'freq': 'weekly', 'turns': true},
    });

    testWidgets('flag off: Us plus a repeat change sends no turns', (
      tester,
    ) async {
      final results = await openSheet(
        tester,
        turnsItem,
        r4: false,
        members: const [
          PlanningMember(id: 'u-a', displayName: 'Ama'),
          PlanningMember(id: 'u-b', displayName: 'Kofi'),
        ],
      );
      final us = find.text('The Harolds');
      await tester.ensureVisible(us);
      await tester.pumpAndSettle();
      await tester.tap(us);
      await tester.pumpAndSettle();
      await pickDaily(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Save'),
        ),
      );
      await tester.pumpAndSettle();
      final e = results.single!;
      expect(e.assignedTo, isNull);
      expect(e.details.diffJson(turnsItem.details), {
        'repeat': {'freq': 'daily'},
      });
    });

    testWidgets('partner gone: a repeat change sends no turns', (tester) async {
      final results = await openSheet(
        tester,
        turnsItem,
        r4: true,
        members: const [PlanningMember(id: 'u-a', displayName: 'Ama')],
      );
      await pickDaily(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Save'),
        ),
      );
      await tester.pumpAndSettle();
      expect(results.single!.details.diffJson(turnsItem.details), {
        'repeat': {'freq': 'daily'},
      });
    });
  });
}
