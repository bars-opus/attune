// A countdown starts at the top of the plan (owner 2026-12-06), wherever it
// is added from; the couple can still move it.
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _args = (relationshipId: 'r1', entryId: 'e1');

FakePlanningGateway _gateway() => FakePlanningGateway({
  'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [
    fakeBlockJson(id: 't1', type: 'text'),
    fakeBlockJson(id: 'k1', type: 'checklist'),
  ]),
  'add_planning_block': (p) => fakeBlockJson(id: p['p_id'] as String, type: p['p_block_type'] as String),
  'move_planning_block': (p) => fakeBlockJson(id: p['p_id'] as String, type: 'countdown'),
});

Future<(ProviderContainer, FakePlanningGateway)> _open() async {
  final g = _gateway();
  final c = ProviderContainer(overrides: planningOverrides(g));
  addTearDown(c.dispose);
  await c.read(planningEntryProvider(_args).future);
  return (c, g);
}

void main() {
  test('a new countdown goes first, even when added after a block', () async {
    final (c, g) = await _open();
    await c.read(planningEntryProvider(_args).notifier).addBlock(PlanningBlockType.countdown, afterId: 'k1');
    expect(g.callsTo('add_planning_block').single['p_after_id'], isNull, reason: 'the top');
    final blocks = c.read(planningEntryProvider(_args)).value!.blocks;
    expect(blocks.first.type, PlanningBlockType.countdown);
  });

  test('other blocks still go where they are added', () async {
    final (c, g) = await _open();
    await c.read(planningEntryProvider(_args).notifier).addBlock(PlanningBlockType.text, afterId: 't1');
    expect(g.callsTo('add_planning_block').single['p_after_id'], 't1');
  });

  test('the couple can still move a countdown down', () async {
    final (c, g) = await _open();
    final ctl = c.read(planningEntryProvider(_args).notifier);
    final cd = await ctl.addBlock(PlanningBlockType.countdown);
    await ctl.moveBlock(cd.id, 2);
    final blocks = c.read(planningEntryProvider(_args)).value!.blocks;
    expect(blocks.last.id, cd.id);
    expect(g.callsTo('move_planning_block').single['p_after_id'], 'k1');
  });
}
