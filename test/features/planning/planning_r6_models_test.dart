// Planning workspace Round 6, Task 7: models, the repository's heart and
// pick RPCs, the controller's heart, and the R6 flag providers.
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

Map<String, dynamic> pickJson(String id, String label,
        {bool mine = false, bool matched = false, String? matchedAt, String? note}) =>
    {
      ...fakeItemJson(id: id, text: label),
      'created_by': null,
      'notes': note,
      'liked_by_me': mine,
      'matched': matched,
      'matched_at': matchedAt,
    };

Map<String, dynamic> pickBlockJson(List<Map<String, dynamic>> items, {String kind = 'names'}) =>
    fakeBlockJson(id: 'pk', type: 'pick_list', payload: {'title': 'Names we like', 'kind': kind}, items: items);

void main() {
  group('models', () {
    test('a choice column with options round-trips; other types write no options', () {
      final c = PlanningTableColumn.fromJson({
        'key': 'c4',
        'label': 'RSVP',
        'type': 'choice',
        'options': ['Invited', 'Coming', 'Not coming', 'No reply'],
      });
      expect(c.type, PlanningColumnType.choice);
      expect(c.options, ['Invited', 'Coming', 'Not coming', 'No reply']);
      expect(c.toJson(), {
        'key': 'c4',
        'label': 'RSVP',
        'type': 'choice',
        'options': ['Invited', 'Coming', 'Not coming', 'No reply'],
      });
      final t = PlanningTableColumn.fromJson({'key': 'c0', 'label': 'Name', 'type': 'text'});
      expect(t.options, isEmpty);
      expect(t.toJson().containsKey('options'), isFalse);
      expect(PlanningTableColumn.fromJson({'key': 'c9', 'label': 'X', 'type': 'stars'}).type, PlanningColumnType.text);
    });

    test('a pick_list block parses its kind (names by default)', () {
      final b = PlanningBlock.fromJson(pickBlockJson(const []));
      expect(b.type, PlanningBlockType.pickList);
      expect(b.pickKind, PlanningPickKind.names);
      expect(PlanningBlock.fromJson(pickBlockJson(const [], kind: 'ideas')).pickKind, PlanningPickKind.ideas);
      expect(
          PlanningBlock.fromJson(fakeBlockJson(id: 'x', type: 'pick_list', payload: {'title': 'T'})).pickKind,
          PlanningPickKind.names);
      expect(planningBlockTypeToWire(PlanningBlockType.pickList), 'pick_list');
    });

    test('an item parses split_pct, hearts and last_done.due_date; absent → defaults', () {
      final i = PlanningItem.fromJson({
        ...fakeItemJson(id: 'i1'),
        'split_pct': 40,
        'liked_by_me': true,
        'matched': true,
        'matched_at': '2026-12-05T10:00:00Z',
        'last_done': {'at': '2026-12-01T09:00:00Z', 'by': 'u-b', 'due_date': '2026-12-01', 'paid_by': 'u-a'},
      });
      expect(i.splitPct, 40);
      expect(i.likedByMe, isTrue);
      expect(i.matched, isTrue);
      expect(i.matchedAt, DateTime.parse('2026-12-05T10:00:00Z'));
      expect(i.lastDone?.dueDate, DateTime(2026, 12, 1));
      expect(i.lastDone?.paidBy, 'u-a'); // who paid the month, not who ticked it (M2)
      final d = PlanningItem.fromJson(fakeItemJson(id: 'i2'));
      expect(d.splitPct, isNull);
      expect(d.likedByMe, isFalse);
      expect(d.matched, isFalse);
      expect(d.matchedAt, isNull);
      // copyWith and withVotes keep the new fields.
      expect(i.copyWith(text: 'x').splitPct, 40);
      expect(i.withVotes(const []).matched, isTrue);
      final un = i.withLike(likedByMe: false, matched: false, matchedAt: i.matchedAt);
      expect((un.likedByMe, un.matched, un.matchedAt), (false, false, null));
    });
  });

  group('repository', () {
    test('setLike sends p_id/p_on and parses the state', () async {
      final g = FakePlanningGateway({
        'set_planning_item_like': (_) => fakeLikeJson('n1', on: true, matched: true, matchedAt: '2026-12-05T10:00:00Z'),
      });
      final r = await PlanningRepository(g).setLike('n1', true);
      expect(g.callsTo('set_planning_item_like').single, {'p_id': 'n1', 'p_on': true});
      expect((r.likedByMe, r.matched, r.matchedAt), (true, true, DateTime.parse('2026-12-05T10:00:00Z')));
    });

    test('savePick sends the label (and the note when given); a duplicate maps', () async {
      final g = FakePlanningGateway({'save_planning_rich_item': (p) => pickJson(p['p_id'] as String, 'Esi')});
      final repo = PlanningRepository(g);
      await repo.savePick(id: 'n9', blockId: 'pk', label: 'Esi');
      await repo.savePick(id: 'n9', blockId: 'pk', version: 1, label: 'Esi', note: 'Born on Sunday');
      expect(g.callsTo('save_planning_rich_item')[0]['p_fields'], {'label': 'Esi'});
      expect(g.callsTo('save_planning_rich_item')[1]['p_fields'], {'label': 'Esi', 'note': 'Born on Sunday'});
      g.handlers['save_planning_rich_item'] = (_) => throw const PostgrestException(
          message: 'planning:invalid_input', code: 'P0001', hint: '{"field":"label","reason":"duplicate"}');
      await expectLater(repo.savePick(id: 'n8', blockId: 'pk', label: 'Esi'), throwsA(isA<PlanningPickDuplicate>()));
      expect(planningErrorMessage(const PlanningPickDuplicate()), "That's already on the list.");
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

    PlanningBlock block() => c.read(planningEntryProvider(args)).requireValue.blocks.single;

    setUp(() {
      g = FakePlanningGateway({
        'get_planning_entry': (_) => fakeEntryDetailJson(seedKey: 'baby', blocks: [
              pickBlockJson([pickJson('n1', 'Esi'), pickJson('n2', 'Kwame', mine: true)]),
            ]),
        'set_planning_item_like': fakeLikeHandler(matchedBy: {'n1'}),
      });
      c = ProviderContainer(overrides: planningOverrides(g));
      addTearDown(c.dispose);
      c.listen(planningEntryProvider(args), (_, __) {});
    });

    test('setLike patches only that row, without a refetch', () async {
      final ctl = await ready();
      final other = block().items[1];
      final r = await ctl.setLike('pk', block().items[0], true);
      expect(r.matched, isTrue);
      expect(block().items[0].matched, isTrue);
      expect(block().items[0].likedByMe, isTrue);
      expect(identical(block().items[1], other), isTrue);
      expect(g.callsTo('get_planning_entry'), hasLength(1));
    });

    test('setLike reverts on failure and rethrows', () async {
      final ctl = await ready();
      g.handlers['set_planning_item_like'] =
          (_) => throw const PostgrestException(message: 'planning:not_found', code: 'P0001');
      await expectLater(ctl.setLike('pk', block().items[1], false), throwsA(isA<PlanningNotFound>()));
      expect(block().items[1].likedByMe, isTrue);
    });

    test('savePick adds through saveRichItem; a duplicate throws PlanningPickDuplicate', () async {
      final ctl = await ready();
      g.handlers['save_planning_rich_item'] = (p) => pickJson(p['p_id'] as String, 'Yaa');
      await ctl.savePick('pk', id: 'n3', label: 'Yaa');
      expect(block().items.map((i) => i.text), ['Esi', 'Kwame', 'Yaa']);
      g.handlers['save_planning_rich_item'] = (_) => throw const PostgrestException(
          message: 'planning:invalid_input', code: 'P0001', hint: '{"field":"label","reason":"duplicate"}');
      await expectLater(ctl.savePick('pk', id: 'n4', label: 'Esi'), throwsA(isA<PlanningPickDuplicate>()));
    });
  });

  test('the R6 providers read the flag (overridden in planningOverrides)', () async {
    for (final on in [true, false]) {
      final c = ProviderContainer(overrides: planningOverrides(FakePlanningGateway(), workspaceR6: on));
      addTearDown(c.dispose);
      expect(await c.read(planningWorkspaceR6Provider.future), on);
      expect(c.read(planningWorkspaceR6OnProvider), on);
    }
    expect(kPlanningWorkspaceR6Flag, 'planning_workspace_r6');
  });
}
