// Round 1 Task 11: offline edits, deletes, moves and expense lines queue in
// the outbox, show at once, survive a restart and replay in order; a clash
// asks "Keep mine" or "Use theirs"; an edit to an item the partner removed
// is dropped with one message.
import 'dart:async';
import 'dart:convert';

import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_outbox.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const args = (relationshipId: 'r1', entryId: 'e1');

Object _offline(Map<String, dynamic> _) => throw Exception('SocketException: offline');

PostgrestException _stale(Map<String, dynamic> current) => PostgrestException(
    message: 'planning:stale_version', code: 'P0001', hint: jsonEncode({'current': current}));

const _notFound = PostgrestException(message: 'planning:not_found', code: 'P0001');

FakePlanningGateway _gateway() => FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [
            fakeBlockJson(id: 'b1', items: [
              fakeItemJson(id: 'i1', text: 'Milk', sortKey: 'a', version: 3),
              fakeItemJson(id: 'i2', text: 'Eggs', sortKey: 'b'),
              fakeItemJson(id: 'i3', text: 'Bread', sortKey: 'c'),
            ]),
            fakeBlockJson(id: 'x1', type: 'expenses', sortKey: 'k'),
          ]),
    });

EditItemOp _edit(String id, {int base = 1, String text = 'Oat milk'}) => EditItemOp(
    opId: 'op-$id', relationshipId: 'r1', entryId: 'e1', blockId: 'b1', itemId: id,
    baseVersion: base, text: text, section: 'Dairy', assignedTo: 'u-b',
    dueDate: DateTime(2026, 12, 10), detailsJson: const {'quantity': 2, 'unit': 'L'});

/// A store whose next write waits on [gate] (review I3's interleaving).
class _GateStore extends MemoryOutboxStore {
  Completer<void>? gate;
  @override
  Future<void> write(List<Map<String, dynamic>> ops) async {
    final g = gate;
    if (g != null) {
      gate = null;
      await g.future;
    }
    return super.write(ops);
  }
}

/// Lets background replays started inside `runAsync` finish there: real
/// async work never advances in the widget test's fake time.
Future<void> _drain() => Future<void>.delayed(const Duration(milliseconds: 50));

Future<void> _settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  group('the ops', () {
    test('review I3: an enqueue between the replay\'s re-read and its save is not lost', () async {
      final store = _GateStore();
      final held = Completer<void>();
      final sent = <String>[];
      final o = PlanningOutbox(
          store: store,
          sleep: (_) async {},
          send: (op) async {
            sent.add(op.opId);
            if (op.opId == 'op-x') store.gate = held; // hold the save after this send
          });
      await o.enqueue(_edit('x'));
      final replay = o.replay();
      await _settle(); // the replay is now waiting to save
      final queued = o.enqueue(_edit('n'));
      await _settle();
      held.complete();
      await replay;
      await queued;
      final left = (await o.pending()).map((x) => x.opId).toList();
      expect([...sent, ...left], containsAll(['op-x', 'op-n']));
      expect(left.where((id) => id == 'op-x'), isEmpty, reason: 'the sent op is not put back');
    });

    test('edit, delete, move and an expense line survive a restart (prefs) and replay in order', () async {
      SharedPreferences.setMockInitialValues({});
      final sent = <OutboxOp>[];
      PlanningOutbox make() => PlanningOutbox(
          store: SharedPreferencesOutboxStore(), send: (op) async => sent.add(op), sleep: (_) async {});
      final first = make();
      await first.enqueue(_edit('i1', base: 3));
      await first.enqueue(const DeleteItemOp(
          opId: 'op-d', relationshipId: 'r1', entryId: 'e1', blockId: 'b1', itemId: 'i2'));
      await first.enqueue(const MoveItemOp(
          opId: 'op-m', relationshipId: 'r1', entryId: 'e1', blockId: 'b1', itemId: 'i3', afterId: null));
      await first.enqueue(const SaveRichItemOp(
          opId: 'x9', relationshipId: 'r1', entryId: 'e1', blockId: 'x1', itemId: 'x9',
          baseVersion: null, afterId: null, fieldsJson: {'label': 'Fuel', 'amount_minor': 4000}));

      final again = make(); // the app restarted
      final ops = await again.pending();
      expect(ops.map((o) => o.runtimeType), [EditItemOp, DeleteItemOp, MoveItemOp, SaveRichItemOp]);
      final edit = ops.first as EditItemOp;
      expect(edit.baseVersion, 3);
      expect(edit.text, 'Oat milk');
      expect(edit.section, 'Dairy');
      expect(edit.assignedTo, 'u-b');
      expect(edit.dueDate, DateTime(2026, 12, 10));
      expect(edit.detailsJson, {'quantity': 2, 'unit': 'L'});
      expect((ops.last as SaveRichItemOp).fieldsJson['amount_minor'], 4000);

      final r = await again.replay();
      expect(r.sent, 4);
      expect(sent.map((o) => o.opId), ['op-i1', 'op-d', 'op-m', 'x9']);
      expect(await again.pending(), isEmpty);
    });

    test('an op queued while a replay is sending is not lost', () async {
      late PlanningOutbox o;
      final sent = <String>[];
      o = PlanningOutbox(
          store: MemoryOutboxStore(),
          sleep: (_) async {},
          send: (op) async {
            sent.add(op.opId);
            if (op.opId == 'op-i1') await o.enqueue(_edit('i2'));
          });
      await o.enqueue(_edit('i1'));
      await o.replay();
      expect(sent, ['op-i1', 'op-i2'], reason: 'sent in the same batch, after the one in flight');
      expect(await o.pending(), isEmpty);
    });

    test('a second offline edit of one item folds into the first: one send, first base, merged details', () async {
      final sent = <OutboxOp>[];
      final o = PlanningOutbox(store: MemoryOutboxStore(), send: (op) async => sent.add(op), sleep: (_) async {});
      await o.enqueue(_edit('i1', base: 3));
      await o.enqueueEdit(EditItemOp(
          opId: 'op-later', relationshipId: 'r1', entryId: 'e1', blockId: 'b1', itemId: 'i1',
          baseVersion: 3, text: 'Soy milk', section: null, assignedTo: null, dueDate: null,
          detailsJson: const {'notes': 'cold'}));
      await o.replay();
      final edit = sent.single as EditItemOp;
      expect(edit.baseVersion, 3);
      expect(edit.text, 'Soy milk');
      expect(edit.detailsJson, {'quantity': 2, 'unit': 'L', 'notes': 'cold'});
    });

    test('the bound still holds at 200', () async {
      final o = PlanningOutbox(store: MemoryOutboxStore(), send: (_) async {}, sleep: (_) async {});
      for (var i = 0; i < 200; i++) {
        await o.enqueue(_edit('i$i'));
      }
      expect(() => o.enqueue(_edit('overflow')), throwsA(isA<OutboxFullException>()));
    });
  });

  group('the entry, offline', () {
    late FakePlanningGateway gateway;
    late MemoryOutboxStore store;
    late ProviderContainer c;

    Future<PlanningEntryController> ready() async {
      await c.read(planningEntryProvider(args).future);
      return c.read(planningEntryProvider(args).notifier);
    }

    PlanningEntryDetail current() => c.read(planningEntryProvider(args)).requireValue;
    List<PlanningItem> items([String block = 'b1']) => current().blocks.firstWhere((b) => b.id == block).items;
    PlanningItem item(String id) => items().firstWhere((i) => i.id == id);

    Future<void> refetch() async {
      c.invalidate(planningEntryProvider(args));
      await c.read(planningEntryProvider(args).future);
    }

    setUp(() {
      gateway = _gateway();
      store = MemoryOutboxStore();
      c = ProviderContainer(overrides: planningOverrides(gateway, store: store));
      addTearDown(c.dispose);
      c.listen(planningEntryProvider(args), (_, __) {});
    });

    test('an edit, a delete, a move and an expense line queue, show at once, outlast a refetch, and replay in order',
        () async {
      final ctl = await ready();
      for (final f in ['update_planning_block_item', 'delete_planning_block_item', 'move_planning_block_item',
        'save_planning_rich_item']) {
        gateway.handlers[f] = _offline;
      }

      await ctl.updateItem('b1', item('i1'),
          text: 'Oat milk', section: 'Dairy', dueDate: DateTime(2026, 12, 10),
          details: item('i1').details.copyWith(quantity: 2, unit: 'L'));
      await ctl.deleteItem('b1', 'i2');
      await ctl.moveItem('b1', item('i3'), null);
      await ctl.saveRichItem('x1', id: 'x9', fields: {'label': 'Fuel', 'amount_minor': 4000, 'currency': 'GHS'});

      void expectLocal() {
        expect(items().map((i) => i.text), ['Bread', 'Oat milk']);
        expect(item('i1').section, 'Dairy');
        expect(item('i1').dueDate, DateTime(2026, 12, 10));
        expect(item('i1').details.quantity, 2);
        expect(item('i1').details.unit, 'L');
        final line = items('x1').single;
        expect(line.text, 'Fuel');
        expect(line.amountMinor, 4000);
      }

      expectLocal();
      expect(store.raw.map((o) => o['kind']), ['edit', 'delete', 'move', 'rich']);
      await refetch();
      expectLocal();

      // Back online.
      gateway.handlers['update_planning_block_item'] = (p) => fakeItemJson(id: 'i1', text: 'Oat milk', version: 4);
      gateway.handlers['delete_planning_block_item'] = (_) => <String, dynamic>{};
      gateway.handlers['move_planning_block_item'] = (p) => fakeItemJson(id: 'i3', text: 'Bread', sortKey: '0');
      gateway.handlers['save_planning_rich_item'] =
          (p) => {...fakeItemJson(id: 'x9', text: 'Fuel'), 'amount_minor': 4000};
      gateway.calls.clear();
      final r = await c.read(planningOutboxProvider).replay();
      expect(r.sent, 4);
      expect(gateway.calls.map((x) => x.$1).where((f) => f != 'get_planning_entry'),
          ['update_planning_block_item', 'delete_planning_block_item', 'move_planning_block_item',
            'save_planning_rich_item']);
      final upd = gateway.callsTo('update_planning_block_item').single;
      expect(upd['p_version'], 3);
      expect(upd['p_text'], 'Oat milk');
      expect(upd['p_due_date'], '2026-12-10');
      expect(upd['p_details'], {'quantity': 2.0, 'unit': 'L'});
      expect(gateway.callsTo('save_planning_rich_item').single['p_id'], 'x9');
      expect(store.raw, isEmpty);
    });

    test('a stale replay becomes a conflict; "Keep mine" re-sends on their version', () async {
      final ctl = await ready();
      gateway.handlers['update_planning_block_item'] = _offline;
      await ctl.updateItem('b1', item('i1'), text: 'Oat milk');

      gateway.handlers['update_planning_block_item'] =
          (_) => throw _stale(fakeItemJson(id: 'i1', text: 'Soy milk', version: 5));
      await c.read(planningOutboxProvider).replay();
      final conflict = c.read(planningItemConflictsProvider)['e1']!.single;
      expect(conflict.mine.text, 'Oat milk');
      expect(conflict.theirs.text, 'Soy milk');
      expect(conflict.theirs.version, 5);
      expect(c.read(planningOutboxProvider).droppedCount.value, 0, reason: 'a clash is asked, not reported as lost');

      gateway.handlers['update_planning_block_item'] = (_) => fakeItemJson(id: 'i1', text: 'Oat milk', version: 6);
      await c.read(planningItemConflictsProvider.notifier).keepMine(conflict);
      final resent = gateway.callsTo('update_planning_block_item').last;
      expect(resent['p_version'], 5);
      expect(resent['p_text'], 'Oat milk');
      expect(c.read(planningItemConflictsProvider)['e1'] ?? const [], isEmpty);
      expect(store.raw, isEmpty);
    });

    test('review I4: a clash outlives an app restart', () async {
      final conflictStore = MemoryOutboxStore();
      c.dispose();
      c = ProviderContainer(overrides: [
        ...planningOverrides(gateway, store: store),
        planningConflictStoreProvider.overrideWithValue(conflictStore),
      ]);
      c.listen(planningEntryProvider(args), (_, __) {});
      final ctl = await ready();
      gateway.handlers['update_planning_block_item'] = _offline;
      await ctl.updateItem('b1', item('i1'), text: 'Oat milk');
      gateway.handlers['update_planning_block_item'] =
          (_) => throw _stale(fakeItemJson(id: 'i1', text: 'Soy milk', version: 5));
      await c.read(planningOutboxProvider).replay();
      expect(conflictStore.raw, hasLength(1));

      final c2 = ProviderContainer(overrides: [
        ...planningOverrides(gateway, store: store),
        planningConflictStoreProvider.overrideWithValue(conflictStore),
      ]);
      addTearDown(c2.dispose);
      c2.listen(planningItemConflictsProvider, (_, __) {});
      await Future<void>.delayed(Duration.zero);
      final back = c2.read(planningItemConflictsProvider)['e1']!.single;
      expect(back.mine.text, 'Oat milk');
      expect(back.theirs.version, 5);
      c2.read(planningItemConflictsProvider.notifier).useTheirs(back);
      await Future<void>.delayed(Duration.zero);
      expect(conflictStore.raw, isEmpty);
    });

    test('"Use theirs" drops mine', () async {
      final ctl = await ready();
      gateway.handlers['update_planning_block_item'] = _offline;
      await ctl.updateItem('b1', item('i1'), text: 'Oat milk');
      gateway.handlers['update_planning_block_item'] =
          (_) => throw _stale(fakeItemJson(id: 'i1', text: 'Soy milk', version: 5));
      await c.read(planningOutboxProvider).replay();
      final conflict = c.read(planningItemConflictsProvider)['e1']!.single;
      final before = gateway.callsTo('update_planning_block_item').length;

      c.read(planningItemConflictsProvider.notifier).useTheirs(conflict);
      await c.read(planningOutboxProvider).replay();
      expect(gateway.callsTo('update_planning_block_item'), hasLength(before));
      expect(c.read(planningItemConflictsProvider)['e1'] ?? const [], isEmpty);
      await refetch();
      expect(item('i1').text, 'Milk', reason: "the server's row, not mine");
    });
  });

  group('the entry screen', () {
    Future<(ProviderContainer, FakePlanningGateway)> open(WidgetTester tester) async {
      final g = _gateway();
      await tester.pumpWidget(planningTestApp(g, const PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1')));
      await tester.pumpAndSettle();
      final c = ProviderScope.containerOf(tester.element(find.byType(PlanningEntryScreen)));
      return (c, g);
    }

    PlanningItem itemIn(ProviderContainer c, String id) =>
        c.read(planningEntryProvider(args)).requireValue.blocks.first.items.firstWhere((i) => i.id == id);

    testWidgets('a clash asks "Kofi changed this too": Keep mine re-sends on their version', (tester) async {
      final (c, g) = await open(tester);
      final ctl = c.read(planningEntryProvider(args).notifier);
      g.handlers['update_planning_block_item'] = _offline;
      await tester.runAsync(() async {
        await ctl.updateItem('b1', itemIn(c, 'i1'), text: 'Oat milk');
        await _drain();
      });
      g.handlers['update_planning_block_item'] =
          (_) => throw _stale(fakeItemJson(id: 'i1', text: 'Soy milk', version: 5));
      await tester.runAsync(() async {
        await c.read(planningOutboxProvider).replay();
        await _drain();
      });
      await tester.pumpAndSettle();

      expect(find.text('Kofi changed this too'), findsOneWidget);
      expect(find.text('Soy milk'), findsWidgets);
      expect(find.text('Oat milk'), findsWidgets);
      g.handlers['update_planning_block_item'] = (_) => fakeItemJson(id: 'i1', text: 'Oat milk', version: 6);
      await tester.tap(find.text('Keep mine'));
      await tester.pumpAndSettle();
      expect(g.callsTo('update_planning_block_item').last['p_version'], 5);
      expect(find.text('Kofi changed this too'), findsNothing);
    });

    testWidgets('a clash: Use theirs closes it and sends nothing', (tester) async {
      final (c, g) = await open(tester);
      final ctl = c.read(planningEntryProvider(args).notifier);
      g.handlers['update_planning_block_item'] = _offline;
      await tester.runAsync(() async {
        await ctl.updateItem('b1', itemIn(c, 'i1'), text: 'Oat milk');
        await _drain();
      });
      g.handlers['update_planning_block_item'] =
          (_) => throw _stale(fakeItemJson(id: 'i1', text: 'Soy milk', version: 5));
      await tester.runAsync(() async {
        await c.read(planningOutboxProvider).replay();
        await _drain();
      });
      await tester.pumpAndSettle();
      final calls = g.callsTo('update_planning_block_item').length;
      await tester.tap(find.text('Use theirs'));
      await tester.pumpAndSettle();
      expect(find.text('Kofi changed this too'), findsNothing);
      expect(g.callsTo('update_planning_block_item'), hasLength(calls));
    });

    testWidgets('review I4: removed while no plan was open: told when a plan opens', (tester) async {
      final g = _gateway();
      await tester.pumpWidget(planningTestApp(
          g,
          Builder(
              builder: (context) => TextButton(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => const PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1'))),
                  child: const Text('open plan')))));
      await tester.pumpAndSettle();
      final c = ProviderScope.containerOf(tester.element(find.text('open plan')));
      final sub = c.listen(planningEntryProvider(args), (_, __) {});
      await tester.runAsync(() async {
        await c.read(planningEntryProvider(args).future);
        g.handlers['update_planning_block_item'] = _offline;
        final it = c.read(planningEntryProvider(args)).requireValue.blocks.first.items.first;
        await c.read(planningEntryProvider(args).notifier).updateItem('b1', it, text: 'Oat milk');
        g.handlers['update_planning_block_item'] = (_) => throw _notFound;
        await c.read(planningOutboxProvider).replay();
        await _drain();
      });
      sub.close();
      await tester.tap(find.text('open plan'));
      await tester.pumpAndSettle();
      expect(find.text('Something you changed offline was removed by Kofi.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10)); // the snackbar times out
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('open plan'));
      await tester.pumpAndSettle();
      expect(find.text('Something you changed offline was removed by Kofi.'), findsNothing, reason: 'told once');
    });

    testWidgets('replay of an edit to a deleted item drops it with one message', (tester) async {
      final (c, g) = await open(tester);
      final ctl = c.read(planningEntryProvider(args).notifier);
      g.handlers['update_planning_block_item'] = _offline;
      g.handlers['move_planning_block_item'] = _offline;
      await tester.runAsync(() async {
        await ctl.updateItem('b1', itemIn(c, 'i1'), text: 'Oat milk');
        await ctl.updateItem('b1', itemIn(c, 'i2'), text: 'Brown eggs');
        await ctl.moveItem('b1', itemIn(c, 'i3'), null);
        await _drain();
      });
      g.handlers['update_planning_block_item'] = (_) => throw _notFound;
      g.handlers['move_planning_block_item'] = (_) => throw _notFound;
      await tester.runAsync(() async {
        await c.read(planningOutboxProvider).replay();
        await _drain();
      });
      await tester.pumpAndSettle();
      expect(find.text('Something you changed offline was removed by Kofi.'), findsOneWidget);
      expect(c.read(planningOutboxProvider).droppedCount.value, 0, reason: 'told once, not twice');
      expect(find.textContaining("couldn't be saved"), findsNothing);
    });
  });
}
