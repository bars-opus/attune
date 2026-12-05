// Planning workspace Round 5, Task 9: choosing a goal's kind — four kinds
// when Round 5 is on (the old three-row sheet when off), "Change kind" in the
// goal's menu offering only what its contributions allow, and "Times a week"
// for a habit (1 to 7).
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';
import '../../helpers/tap_in_reach.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> _goal(
  Map<String, dynamic> payload, {
  int? target,
  bool withItems = true,
}) => {
  ...fakeBlockJson(
    id: 'g',
    type: 'progress',
    payload: payload,
    items:
        withItems
            ? [
              {...fakeItemJson(id: 'c1', text: ''), 'amount_minor': 2},
            ]
            : const [],
  ),
  'target_minor': target,
  'computed': {'mode': payload['mode'], 'current': withItems ? 2 : 0},
};

FakePlanningGateway _gateway(List<Map<String, dynamic>> blocks) {
  final byId = {for (final b in blocks) b['id'] as String: b};
  return FakePlanningGateway({
    'get_planning_entry': (_) => fakeEntryDetailJson(blocks: blocks),
    'add_planning_block':
        (p) => fakeBlockJson(
          id: p['p_id'] as String,
          type: p['p_block_type'] as String,
          payload: Map<String, dynamic>.from(p['p_payload'] as Map),
        ),
    'update_planning_block':
        (p) => {...byId[p['p_id']]!, 'payload': p['p_payload'], 'version': 2},
    'update_planning_block_target':
        (p) => {
          ...(byId[p['p_id']] ??
              fakeBlockJson(
                id: p['p_id'] as String,
                type: 'progress',
                payload: {'mode': 'habit'},
              )),
          'target_minor': p['p_target_minor'],
          'version': 3,
        },
  });
}

Future<FakePlanningGateway> _open(
  WidgetTester t,
  List<Map<String, dynamic>> blocks, {
  bool r5 = true,
}) async {
  final g = _gateway(blocks);
  await t.pumpWidget(planningTestApp(g, _screen, workspaceR5: r5));
  await t.pumpAndSettle();
  return g;
}

Future<void> _addProgress(WidgetTester t) async {
  await t.tap(find.text('Insert'));
  await t.pumpAndSettle();
  await tapInReach(t, find.text('Progress'));
  await t.pumpAndSettle();
}

Future<void> _changeKind(WidgetTester t, {String name = 'Progress'}) async {
  await t.tap(find.byTooltip('Options for $name'));
  await t.pumpAndSettle();
  await t.tap(find.text('Change kind'));
  await t.pumpAndSettle();
}

const _kinds = [
  'Reach an amount',
  'Reach a number',
  'Finish steps',
  'Build a habit',
];

void main() {
  testWidgets('adding a goal offers four kinds; a habit asks times a week', (
    t,
  ) async {
    final g = await _open(t, const []);
    await _addProgress(t);
    expect(find.text('What kind of goal?'), findsOneWidget);
    for (final k in _kinds) {
      expect(find.text(k), findsOneWidget, reason: k);
    }
    await t.tap(find.text('Build a habit'));
    await t.pumpAndSettle();
    expect(find.text('Times a week'), findsWidgets);
    await t.enterText(find.byType(AppTextFormField), '5');
    await t.pump();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(g.callsTo('add_planning_block').single['p_payload'], {
      'mode': 'habit',
    });
    expect(
      g.callsTo('update_planning_block_target').single['p_target_minor'],
      5,
    );
  });

  testWidgets('Round 5 off: the old three-row sheet', (t) async {
    await _open(t, const [], r5: false);
    await _addProgress(t);
    for (final k in [
      'Saving money',
      'Counting something',
      'Following a checklist',
    ]) {
      expect(find.text(k), findsOneWidget, reason: k);
    }
    expect(find.text('Build a habit'), findsNothing);
  });

  testWidgets(
    'Change kind on a count with contributions: no money; habit over 7 asks',
    (t) async {
      final g = await _open(t, [
        _goal({'mode': 'numeric', 'unit': 'count'}, target: 12),
      ]);
      await _changeKind(t);
      expect(find.text('Reach an amount'), findsNothing);
      for (final k in ['Reach a number', 'Finish steps', 'Build a habit']) {
        expect(find.text(k), findsOneWidget, reason: k);
      }
      expect(find.bySemanticsLabel('Selected'), findsOneWidget);
      await t.tap(find.text('Build a habit'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(AppTextFormField), '8');
      await t.pump();
      final save = t.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Save'),
      );
      expect(save.onPressed, isNull, reason: 'more than 7 a week');
      await t.enterText(find.byType(AppTextFormField), '4');
      await t.pump();
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(g.callsTo('update_planning_block').single['p_payload'], {
        'mode': 'habit',
      });
      expect(
        g.callsTo('update_planning_block_target').single['p_target_minor'],
        4,
      );
    },
  );

  testWidgets('Change kind on money with contributions: no habit, no number', (
    t,
  ) async {
    await _open(t, [
      _goal({'mode': 'numeric', 'unit': 'money'}, target: 1000),
    ]);
    await _changeKind(t);
    expect(find.text('Reach an amount'), findsOneWidget);
    expect(find.text('Finish steps'), findsOneWidget);
    expect(find.text('Build a habit'), findsNothing);
    expect(find.text('Reach a number'), findsNothing);
  });

  testWidgets('a habit back to a number keeps its target, drops nothing else', (
    t,
  ) async {
    final g = await _open(t, [
      _goal({'mode': 'habit', 'title': 'Cook'}, target: 5),
    ]);
    await _changeKind(t, name: 'Cook');
    await t.tap(find.text('Reach a number'));
    await t.pumpAndSettle();
    expect(g.callsTo('update_planning_block').single['p_payload'], {
      'mode': 'numeric',
      'unit': 'count',
      'title': 'Cook',
    });
    expect(g.callsTo('update_planning_block_target'), isEmpty);
  });

  testWidgets('final review I1: money through Finish steps stays money', (t) async {
    // Money -> Finish steps keeps the unit, so the money contributions can't
    // then be read as a habit or a number.
    final g = await _open(t, [_goal({'mode': 'numeric', 'unit': 'money'}, target: 1000)]);
    await _changeKind(t);
    await t.tap(find.text('Finish steps'));
    await t.pumpAndSettle();
    expect(g.callsTo('update_planning_block').single['p_payload'], {'mode': 'checklist', 'unit': 'money'});
  });

  testWidgets('final review I1: a checklist holding money offers no habit or number', (t) async {
    await _open(t, [_goal({'mode': 'checklist', 'unit': 'money'})]);
    await _changeKind(t);
    expect(find.text('Reach an amount'), findsOneWidget);
    expect(find.text('Build a habit'), findsNothing);
    expect(find.text('Reach a number'), findsNothing);
  });

  testWidgets('final review I1: a checklist holding counts offers no money', (t) async {
    await _open(t, [_goal({'mode': 'checklist'})]);
    await _changeKind(t);
    expect(find.text('Reach an amount'), findsNothing);
    expect(find.text('Build a habit'), findsOneWidget);
    expect(find.text('Reach a number'), findsOneWidget);
  });

  testWidgets('a server mode refusal says so', (t) async {
    final g = await _open(t, [
      _goal({'mode': 'numeric', 'unit': 'count'}, target: 3),
    ]);
    g.handlers['update_planning_block'] =
        (_) =>
            throw const PostgrestException(
              message: 'planning:invalid_input',
              code: 'P0001',
              hint: '{"field": "mode"}',
            );
    await _changeKind(t);
    await t.tap(find.text('Finish steps'));
    await t.pumpAndSettle();
    expect(
      find.text("That kind can't hold what's already added."),
      findsOneWidget,
    );
  });

  testWidgets('200% text, RTL: picker rows no overflow', (t) async {
    final g = _gateway(const []);
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData.fromView(
          t.view,
        ).copyWith(textScaler: const TextScaler.linear(2)),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: planningTestApp(g, _screen),
        ),
      ),
    );
    await t.pumpAndSettle();
    await _addProgress(t);
    expect(find.text('Build a habit'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
