import 'package:attune/features/planning/data/planning_error.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_outbox.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'planning_todos_test.dart' show todoJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

void main() {
  late FakePlanningGateway gateway;
  late MemoryOutboxStore store;
  late ProviderContainer c;
  late List<Map<String, dynamic>> rows;

  final provider = planningTodosProvider('r1');

  PlanningTodos current() => c.read(provider).requireValue;
  List<String> ids() => [for (final t in current().todos) t.id];

  Future<PlanningTodosController> ready() async {
    await c.read(provider.future);
    return c.read(provider.notifier);
  }

  Map<String, dynamic> checked(Map<String, dynamic> p) =>
      fakeItemJson(id: p['p_id'] as String, checkedAt: '2026-12-03T09:00:00Z');

  setUp(() {
    rows = [
      todoJson('i1', assignedTo: 'u-a', due: '2026-12-05', entryId: 'e1'),
      todoJson('i2', due: '2026-12-06', entryId: 'e2'),
    ];
    gateway = FakePlanningGateway({
      'list_planning_todos':
          (_) => {
            'members': [
              {'id': 'u-a', 'display_name': 'Ama'},
              {'id': 'u-b', 'display_name': 'Kofi'},
            ],
            'todos': rows,
            'truncated': false,
          },
    });
    store = MemoryOutboxStore();
    c = ProviderContainer(overrides: planningOverrides(gateway, store: store));
    addTearDown(c.dispose);
    c.listen(provider, (_, __) {});
  });

  test("loads the couple's to-dos", () async {
    await ready();
    expect(ids(), ['i1', 'i2']);
    expect(current().members.length, 2);
    expect(gateway.callsTo('list_planning_todos').single, {
      'p_relationship_id': 'r1',
    });
  });

  test(
    'tick: the row goes at once and the RPC gets checked true with an op id',
    () async {
      final ctl = await ready();
      gateway.handlers['set_planning_block_item_checked'] = checked;
      final f = ctl.tick(current().todos.first);
      expect(ids(), ['i2'], reason: 'optimistic');
      expect(await f, TickOutcome.synced);
      final call = gateway.callsTo('set_planning_block_item_checked').single;
      expect(call['p_id'], 'i1');
      expect(call['p_checked'], isTrue);
      expect(call['p_op_id'], isA<String>());
      expect((call['p_op_id'] as String).isNotEmpty, isTrue);
      expect(ids(), ['i2']);
      expect(store.raw, isEmpty);
    },
  );

  test(
    'offline tick is queued and the row stays hidden after refetch',
    () async {
      final ctl = await ready();
      gateway.handlers['set_planning_block_item_checked'] =
          (_) => throw Exception('SocketException: offline');
      expect(await ctl.tick(current().todos.first), TickOutcome.queued);
      final ops =
          await PlanningOutbox(
            store: store,
            sleep: (_) async {},
            send: (_) async {},
          ).pending();
      final op = ops.single as CheckItemOp;
      expect(op.checked, isTrue);
      expect(op.itemId, 'i1');
      expect(op.entryId, 'e1');
      expect(op.relationshipId, 'r1');
      // The server still lists it (the tick hasn't reached it): the queued
      // op keeps it hidden.
      c.invalidate(provider);
      await c.read(provider.future);
      expect(ids(), ['i2']);
    },
  );

  test('a deleted item: the row goes, a calm message', () async {
    final ctl = await ready();
    gateway.handlers['set_planning_block_item_checked'] =
        (_) =>
            throw const PostgrestException(
              message: 'planning:not_found',
              code: 'P0001',
            );
    await expectLater(
      ctl.tick(current().todos.first),
      throwsA(isA<PlanningNotFound>()),
    );
    expect(ids(), ['i2']);
    expect(store.raw, isEmpty, reason: 'not_found is never retried');
    expect(planningErrorMessage(const PlanningNotFound()), isNotEmpty);
  });

  test('a refused tick puts the row back', () async {
    final ctl = await ready();
    gateway.handlers['set_planning_block_item_checked'] =
        (_) =>
            throw const PostgrestException(
              message: 'planning:inactive',
              code: 'P0001',
            );
    await expectLater(
      ctl.tick(current().todos.first),
      throwsA(isA<PlanningUnauthorized>()),
    );
    expect(ids().toSet(), {'i1', 'i2'});
    expect(store.raw, isEmpty);
  });

  test('a full outbox puts the row back', () async {
    final ctl = await ready();
    store.raw = [
      for (var k = 0; k < 200; k++)
        CheckItemOp(
          opId: 'o$k',
          relationshipId: 'r1',
          entryId: 'e-other',
          itemId: 'x$k',
          checked: true,
        ).toJson(),
    ];
    gateway.handlers['set_planning_block_item_checked'] =
        (_) => throw Exception('SocketException: offline');
    await expectLater(
      ctl.tick(current().todos.first),
      throwsA(isA<OutboxFullException>()),
    );
    expect(ids().toSet(), {'i1', 'i2'});
  });

  test(
    'undo sends checked false with a different op id and refetches',
    () async {
      final ctl = await ready();
      gateway.handlers['set_planning_block_item_checked'] = checked;
      final t = current().todos.first;
      await ctl.tick(t);
      rows = [rows.last]; // the server no longer lists the ticked one
      gateway.handlers['set_planning_block_item_checked'] =
          (p) => fakeItemJson(id: p['p_id'] as String);
      final before = gateway.callsTo('list_planning_todos').length;
      rows = [todoJson('i1', assignedTo: 'u-a', due: '2026-12-05'), ...rows];
      await ctl.undo(t);
      final calls = gateway.callsTo('set_planning_block_item_checked');
      expect(calls, hasLength(2));
      expect(calls.last['p_checked'], isFalse);
      expect(calls.last['p_op_id'], isNot(calls.first['p_op_id']));
      await c.read(provider.future);
      expect(
        gateway.callsTo('list_planning_todos').length,
        greaterThan(before),
      );
      expect(ids().toSet(), {'i1', 'i2'});
    },
  );

  test('a tick while the plan has queued ops joins the queue', () async {
    store.raw = [
      const CheckItemOp(
        opId: 'old',
        relationshipId: 'r1',
        entryId: 'e1',
        itemId: 'other',
        checked: true,
      ).toJson(),
    ];
    final ctl = await ready();
    // The replay that the queued tick starts stays offline.
    gateway.handlers['set_planning_block_item_checked'] =
        (_) => throw Exception('SocketException: offline');
    final callsBefore =
        gateway.callsTo('set_planning_block_item_checked').length;
    expect(await ctl.tick(current().todos.first), TickOutcome.queued);
    final ops =
        await PlanningOutbox(
          store: store,
          sleep: (_) async {},
          send: (_) async {},
        ).pending();
    expect(ops.map((o) => o.opId).first, 'old');
    expect(ops.whereType<CheckItemOp>().map((o) => o.itemId), ['other', 'i1']);
    // No direct call for the new tick: anything sent is the replay, oldest first.
    final sent = gateway
        .callsTo('set_planning_block_item_checked')
        .skip(callsBefore);
    expect(sent.every((p) => p['p_id'] == 'other'), isTrue);
    expect(ids(), ['i2']);
  });

  test(
    'queued ticks decide visibility on load: the last op for an item wins',
    () async {
      store.raw = [
        // i1 ticked, then unticked (an offline Undo): shown.
        const CheckItemOp(
          opId: 'a',
          relationshipId: 'r1',
          entryId: 'e1',
          itemId: 'i1',
          checked: true,
        ).toJson(),
        const CheckItemOp(
          opId: 'b',
          relationshipId: 'r1',
          entryId: 'e1',
          itemId: 'i1',
          checked: false,
        ).toJson(),
        // i2 ticked: hidden.
        const CheckItemOp(
          opId: 'c',
          relationshipId: 'r1',
          entryId: 'e2',
          itemId: 'i2',
          checked: true,
        ).toJson(),
      ];
      c.invalidate(
        provider,
      ); // setUp's listen already loaded once, before these ops
      await ready();
      expect(ids(), ['i1']);
    },
  );

  test('offline undo keeps the list: no refetch into an error', () async {
    final ctl = await ready();
    gateway.handlers['set_planning_block_item_checked'] =
        (_) => throw Exception('SocketException: offline');
    final t = current().todos.first;
    await ctl.tick(t);
    // Now every call fails, the list read included.
    gateway.handlers['list_planning_todos'] =
        (_) => throw Exception('SocketException: offline');
    await ctl.undo(t);
    await pumpEventQueue();
    final s = c.read(provider);
    expect(s.hasError, isFalse);
    expect(ids().toSet(), {'i1', 'i2'});
  });

  test('reapplyPending hides rows ticked elsewhere, without a fetch', () async {
    final ctl = await ready();
    final reads = gateway.callsTo('list_planning_todos').length;
    // A tick queued inside the plan while offline.
    store.raw = [
      const CheckItemOp(
        opId: 'p',
        relationshipId: 'r1',
        entryId: 'e1',
        itemId: 'i1',
        checked: true,
      ).toJson(),
    ];
    await ctl.reapplyPending();
    expect(ids(), ['i2']);
    // A tick the plan already saved (no queued op): named directly.
    await ctl.reapplyPending(alsoChecked: {'i2'});
    expect(ids(), isEmpty);
    expect(gateway.callsTo('list_planning_todos').length, reads);
  });

  // Owner 2026-12-03: a to-do made (or given a date or owner) inside a plan
  // vanished from the card: leaving the plan only hid rows, never fetched.
  test('afterPlan fetches what the plan added, still hiding its ticks', () async {
    final ctl = await ready();
    rows.add(todoJson('i3', assignedTo: 'u-a', due: '2026-12-07', entryId: 'e1'));
    final states = <AsyncValue<PlanningTodos>>[];
    c.listen(provider, (_, next) => states.add(next));
    // i2 is shown ticked in the plan; its tick may not have landed yet.
    await ctl.afterPlan(alsoChecked: {'i2'});
    expect(ids(), ['i1', 'i3']);
    expect(states.any((s) => s.isLoading), isFalse, reason: 'no flash');
  });

  test('afterPlan keeps the list when the fetch fails', () async {
    final ctl = await ready();
    gateway.handlers['list_planning_todos'] =
        (_) => throw const PlanningNetwork('offline');
    await ctl.afterPlan();
    final s = c.read(provider);
    expect(s.hasError, isFalse);
    expect(ids(), ['i1', 'i2']);
  });
}
