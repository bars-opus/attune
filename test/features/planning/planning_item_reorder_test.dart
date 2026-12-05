// Round 1 Task 10: reorder open checklist items within a section, by the
// drag handle or the Move up / Move down actions. afterId comes from the
// displayed order; flag off = today's list.
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> _it(
  String id,
  String text,
  String sortKey, {
  String? section,
  String? checkedAt,
}) => fakeItemJson(
  id: id,
  text: text,
  sortKey: sortKey,
  section: section,
  checkedAt: checkedAt,
);

Future<FakePlanningGateway> _open(
  WidgetTester tester,
  List<Map<String, dynamic>> items, {
  bool flag = true,
  bool failMove = false,
}) async {
  final g = FakePlanningGateway({
    'get_planning_entry':
        (_) => fakeEntryDetailJson(
          blocks: [
            fakeBlockJson(id: 'c', payload: {'title': 'Packing'}, items: items),
          ],
        ),
    'move_planning_block_item': (p) {
      // A refusal (offline moves queue instead: Task 11).
      if (failMove) throw const PostgrestException(message: 'planning:not_found', code: 'P0001');
      final id = p['p_id'] as String;
      return items.firstWhere((i) => i['id'] == id)..['sort_key'] = 'NEWKEY';
    },
  });
  await tester.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(size: Size(400, 800)),
      child: planningTestApp(g, _screen, workspaceR1: flag),
    ),
  );
  await tester.pumpAndSettle();
  return g;
}

double _y(WidgetTester t, String text) => t.getTopLeft(find.text(text)).dy;

/// Runs the row's custom action called [label].
void _perform(WidgetTester tester, String rowLabel, String label) {
  final node = tester.getSemantics(find.bySemanticsLabel(rowLabel));
  final ids = node.getSemanticsData().customSemanticsActionIds ?? const <int>[];
  final id = ids.firstWhere(
    (i) => CustomSemanticsAction.getAction(i)!.label == label,
  );
  tester.semantics.performAction(find.semantics.byLabel(rowLabel), SemanticsAction.customAction, args: id);
}

List<String> _actions(WidgetTester tester, String rowLabel) {
  final node = tester.getSemantics(find.bySemanticsLabel(rowLabel));
  return [
    for (final i
        in node.getSemanticsData().customSemanticsActionIds ?? const <int>[])
      CustomSemanticsAction.getAction(i)!.label!,
  ];
}

final _three = [
  _it('a', 'Apples', 'a'),
  _it('b', 'Bananas', 'b'),
  _it('c', 'Cherries', 'c'),
];

void main() {
  testWidgets('dragging the 3rd above the 1st moves it first (afterId null)', (
    tester,
  ) async {
    final g = await _open(tester, _three);
    await tester.drag(
      find.byIcon(Icons.drag_indicator_rounded).at(2),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(g.callsTo('move_planning_block_item').single, {
      'p_id': 'c',
      'p_after_id': null,
    });
    expect(_y(tester, 'Cherries'), lessThan(_y(tester, 'Apples')));
  });

  testWidgets('Move down on the 1st goes after the 2nd', (tester) async {
    final handle = tester.ensureSemantics();
    final g = await _open(tester, _three);
    _perform(tester, 'Apples, not done', 'Move down');
    await tester.pumpAndSettle();
    expect(g.callsTo('move_planning_block_item').single, {
      'p_id': 'a',
      'p_after_id': 'b',
    });
    expect(_y(tester, 'Bananas'), lessThan(_y(tester, 'Apples')));
    handle.dispose();
  });

  testWidgets('a failure rolls the order back and shows the error', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _open(tester, _three, failMove: true);
    _perform(tester, 'Apples, not done', 'Move down');
    await tester.pumpAndSettle();
    expect(_y(tester, 'Apples'), lessThan(_y(tester, 'Bananas')));
    expect(
      find.text('That was removed by your partner.'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('flag off: no handle, no Move actions', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(tester, _three, flag: false);
    expect(find.byIcon(Icons.drag_indicator_rounded), findsNothing);
    expect(_actions(tester, 'Apples, not done'), isEmpty);
    handle.dispose();
  });

  testWidgets(
    'no Move up on a section\'s first item, no Move down on its last',
    (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester, [
        _it('a', 'Apples', 'a', section: 'Fruit'),
        _it('b', 'Bananas', 'b', section: 'Fruit'),
        _it('c', 'Cheese', 'c', section: 'Dairy'),
        _it('d', 'Yoghurt', 'd', section: 'Dairy'),
      ]);
      expect(_actions(tester, 'Apples, not done'), ['Move down']);
      expect(_actions(tester, 'Bananas, not done'), ['Move up']);
      expect(_actions(tester, 'Cheese, not done'), ['Move down']);
      expect(_actions(tester, 'Yoghurt, not done'), ['Move up']);
      handle.dispose();
    },
  );

  testWidgets(
    'a section\'s first item lands after the previous section\'s last',
    (tester) async {
      final handle = tester.ensureSemantics();
      final g = await _open(tester, [
        _it('a', 'Apples', 'a', section: 'Fruit'),
        _it('c', 'Cheese', 'c', section: 'Dairy'),
        _it('d', 'Yoghurt', 'd', section: 'Dairy'),
      ]);
      // Yoghurt up: it lands first in Dairy, i.e. right after Apples.
      _perform(tester, 'Yoghurt, not done', 'Move up');
      await tester.pumpAndSettle();
      expect(g.callsTo('move_planning_block_item').single, {
        'p_id': 'd',
        'p_after_id': 'a',
      });
      handle.dispose();
    },
  );

  testWidgets('done items get no handle', (tester) async {
    await _open(tester, [
      _it('a', 'Apples', 'a'),
      _it('b', 'Bananas', 'b', checkedAt: '2026-12-01T10:00:00Z'),
    ]);
    expect(find.byIcon(Icons.drag_indicator_rounded), findsOneWidget);
  });
}
