// An amount goal (owner 2026-12-06): money can be deducted as well as
// added, never more than it holds; with a target set, "Change target" opens
// with it filled in. And in a goal, "Why this matters to us" stays last
// when a block is added below it.
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/features/planning/data/planning_error.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_money.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
const _args = (relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> _goal({int current = 60000, int? target = 100000, List<Map<String, dynamic>> items = const []}) => {
  ...fakeBlockJson(id: 'g', type: 'progress', payload: {'title': 'Sofa', 'mode': 'numeric', 'unit': 'money'}, items: items),
  'target_minor': target,
  'target_currency': 'GHS',
  'computed': {'mode': 'numeric', 'current': current},
};

Map<String, dynamic> _money(String id, int minor, {String text = ''}) =>
    {...fakeItemJson(id: id, text: text), 'amount_minor': minor, 'currency': 'GHS'};

FakePlanningGateway _gateway(Map<String, dynamic> goal) => FakePlanningGateway({
  'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [goal]),
  'save_planning_rich_item':
      (p) => {..._money(p['p_id'] as String, (p['p_fields'] as Map)['amount_minor'] as int)},
});

Future<FakePlanningGateway> _open(WidgetTester t, Map<String, dynamic> goal) async {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  final g = _gateway(goal);
  await t.pumpWidget(planningTestApp(g, _screen));
  await t.pumpAndSettle();
  return g;
}

Finder _dialogField() => find.descendant(of: find.byType(Dialog), matching: find.byType(AppTextFormField)).first;
FilledButton _dialogAction(WidgetTester t) =>
    t.widget<FilledButton>(find.descendant(of: find.byType(Dialog), matching: find.byType(FilledButton)));

void main() {
  testWidgets('Add, Deduct and Change target on one line (owner 2026-12-06)', (t) async {
    await _open(t, _goal());
    final add = find.byKey(const ValueKey('goal-add'));
    final deduct = find.byKey(const ValueKey('goal-deduct'));
    final target = find.byKey(const ValueKey('goal-target'));
    expect(find.descendant(of: add, matching: find.text('Add')), findsOneWidget);
    expect(find.descendant(of: deduct, matching: find.text('Deduct')), findsOneWidget);
    expect(find.descendant(of: target, matching: find.text('Change target')), findsOneWidget);
    expect(t.getCenter(deduct).dy, t.getCenter(add).dy);
    expect(t.getCenter(target).dy, t.getCenter(add).dy);
    expect(t.getCenter(add).dx, lessThan(t.getCenter(deduct).dx));
    expect(t.getCenter(deduct).dx, lessThan(t.getCenter(target).dx));
  });

  testWidgets('Change target takes its full width; Deduct and a deducted amount in grey, not red', (t) async {
    // 600 wide: the test font's wide glyphs squeeze an equal share to two
    // lines; given the rest of the row, it fits on one.
    t.view.physicalSize = const Size(1800, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(planningTestApp(_gateway(_goal(current: 7000, items: [_money('a', 10000), _money('b', -3000)])), _screen));
    await t.pumpAndSettle();
    final label = find.descendant(of: find.byKey(const ValueKey('goal-target')), matching: find.text('Change target'));
    // One line, its whole width: not squeezed to a share.
    final para = t.renderObject<RenderParagraph>(label);
    expect(para.didExceedMaxLines, isFalse);
    expect(t.getSize(label).height, lessThan(30), reason: 'one line');
    final scheme = Theme.of(t.element(label)).colorScheme;
    final deduct = find.byKey(const ValueKey('goal-deduct'));
    final deductText = t.widget<Text>(find.descendant(of: deduct, matching: find.text('Deduct')));
    final deductColor = DefaultTextStyle.of(t.element(find.descendant(of: deduct, matching: find.text('Deduct')))).style
        .merge(deductText.style).color;
    expect(deductColor, scheme.onSurfaceVariant);
    final minus = t.widget<Text>(find.text('−${formatPlanningMoney(3000, 'GHS')}'));
    expect(minus.style?.color, scheme.onSurfaceVariant);
    expect(minus.style?.color, isNot(scheme.error));
  });

  testWidgets('Deduct saves the amount below zero', (t) async {
    final g = await _open(t, _goal());
    await t.tap(find.byKey(const ValueKey('goal-deduct')));
    await t.pumpAndSettle();
    expect(find.text('Deduct from the goal'), findsOneWidget);
    await t.enterText(_dialogField(), '25.50');
    await t.pump();
    await t.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(FilledButton)));
    await t.pumpAndSettle();
    final fields = g.callsTo('save_planning_rich_item').single['p_fields'] as Map;
    expect(fields['amount_minor'], -2550);
  });

  testWidgets('never more than the goal holds: the button stays off, and says how much there is', (t) async {
    await _open(t, _goal(current: 3000));
    await t.tap(find.byKey(const ValueKey('goal-deduct')));
    await t.pumpAndSettle();
    expect(find.textContaining('${formatPlanningMoney(3000, 'GHS')} in this goal'), findsOneWidget);
    await t.enterText(_dialogField(), '30.01');
    await t.pump();
    expect(_dialogAction(t).onPressed, isNull);
    await t.enterText(_dialogField(), '30.00');
    await t.pump();
    expect(_dialogAction(t).onPressed, isNotNull);
  });

  testWidgets('nothing in it yet: no Deduct', (t) async {
    await _open(t, _goal(current: 0));
    expect(find.byKey(const ValueKey('goal-add')), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-deduct')), findsNothing);
  });

  testWidgets('a deducted line reads as one, with a minus', (t) async {
    await _open(t, _goal(current: 7000, items: [_money('a', 10000), _money('b', -3000)]));
    expect(find.text('+${formatPlanningMoney(10000, 'GHS')}'), findsOneWidget);
    expect(find.text('−${formatPlanningMoney(3000, 'GHS')}'), findsOneWidget);
    expect(find.text('Deducted'), findsOneWidget);
  });

  testWidgets('a target set: Change target, opening with it filled in', (t) async {
    await _open(t, _goal());
    expect(find.text('Set target'), findsNothing);
    await t.tap(find.byKey(const ValueKey('goal-target')));
    await t.pumpAndSettle();
    expect(find.text('Change the target'), findsOneWidget);
    final field = t.widget<EditableText>(find.descendant(of: _dialogField(), matching: find.byType(EditableText)));
    expect(parsePlanningMoney(field.controller.text, 'GHS'), 100000);
  });

  testWidgets('no target yet: Set target, empty', (t) async {
    await _open(t, _goal(target: null));
    expect(find.text('Change target'), findsNothing);
    expect(find.descendant(of: find.byKey(const ValueKey('goal-target')), matching: find.text('Set target')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('goal-target')));
    await t.pumpAndSettle();
    final field = t.widget<EditableText>(find.descendant(of: _dialogField(), matching: find.byType(EditableText)));
    expect(field.controller.text, isEmpty);
  });

  test('the server refusing a total below zero says what to do', () {
    final e = mapPlanningError(
      const PostgrestException(
        message: 'planning:invalid_input',
        code: 'P0001',
        hint: '{"field": "amount_minor", "reason": "below_zero"}',
      ),
    );
    expect(e, isA<PlanningGoalBelowZero>());
    expect(planningErrorMessage(e), 'That would take this goal below zero. Take back a "Deducted" line first.');
  });

  group('Why this matters to us stays last (owner 2026-12-06)', () {
    final why = fakeBlockJson(id: 'why', type: 'text', plainText: 'Why this matters to us\n\n');
    Future<(ProviderContainer, FakePlanningGateway)> open(List<Map<String, dynamic>> blocks) async {
      final g = FakePlanningGateway({
        'get_planning_entry': (_) => fakeEntryDetailJson(blocks: blocks),
        'add_planning_block': (p) => fakeBlockJson(id: p['p_id'] as String, type: p['p_block_type'] as String),
      });
      final c = ProviderContainer(overrides: planningOverrides(g));
      addTearDown(c.dispose);
      await c.read(planningEntryProvider(_args).future);
      return (c, g);
    }

    test('added at the end, or after it: it goes above it', () async {
      final (c, g) = await open([fakeBlockJson(id: 's', payload: {'title': 'Steps'}), why]);
      final ctl = c.read(planningEntryProvider(_args).notifier);
      await ctl.addBlock(PlanningBlockType.checklist);
      await ctl.addBlock(PlanningBlockType.date, afterId: 'why');
      expect([for (final call in g.callsTo('add_planning_block')) call['p_after_id']], ['s', isNot('why')]);
      expect(c.read(planningEntryProvider(_args)).value!.blocks.last.id, 'why');
    });

    test('moved up by the couple: blocks go where they are added', () async {
      final (c, g) = await open([why, fakeBlockJson(id: 's', payload: {'title': 'Steps'})]);
      await c.read(planningEntryProvider(_args).notifier).addBlock(PlanningBlockType.checklist, afterId: 'why');
      expect(g.callsTo('add_planning_block').single['p_after_id'], 'why');
    });
  });
}
