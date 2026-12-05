// Round 4 Task 4 (docs/superpowers/plans/2026-12-05-planning-workspace-round4.md):
// "Take turns" in the shared details sheet.
import 'package:attune/core/ui/glass/glass.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/widgets/planning_item_details_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _two = [
  PlanningMember(id: 'u-a', displayName: 'Ama Mensah'),
  PlanningMember(id: 'u-b', displayName: 'Kofi'),
];

PlanningItem _item({
  String? assignedTo,
  Map<String, dynamic>? rule,
}) => PlanningItem.fromJson({
  ...fakeItemJson(id: 'i1', text: 'Bins', assignedTo: assignedTo),
  'due_date': '2026-12-10',
  if (rule != null) 'repeat_rule': rule,
});

Future<List<PlanningItemEdit?>> _open(
  WidgetTester tester,
  PlanningItem item, {
  bool r4 = true,
  List<PlanningMember> members = _two,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
}) async {
  final results = <PlanningItemEdit?>[];
  await tester.pumpWidget(
    planningTestApp(
      FakePlanningGateway({}),
      Builder(
        builder:
            (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: Directionality(
                textDirection: direction,
                child: Scaffold(
                  body: Center(
                    child: Builder(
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
                ),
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

Finder _inSheet(Finder f) =>
    find.descendant(of: find.byType(BottomSheet), matching: f);

final _turnsRow = find.byKey(const ValueKey('planning-item-take-turns'));

Future<void> _pickRepeat(WidgetTester tester, String choice) async {
  final select = find.ancestor(
    of: find.text('Repeat'),
    matching: find.byWidgetPredicate((w) => w is GlassSelect),
  );
  await tester.ensureVisible(select.first);
  await tester.pumpAndSettle();
  await tester.tap(select.first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(choice).last);
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f.first);
  await tester.pumpAndSettle();
  await tester.tap(f.first);
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(_inSheet(find.text('Save')));
  await tester.pumpAndSettle();
}

Map<String, dynamic> _diff(PlanningItem item, PlanningItemEdit e) =>
    e.details.diffJson(item.details);

void main() {
  testWidgets('no repeat, no row; a weekly repeat shows it', (tester) async {
    await _open(tester, _item(assignedTo: 'u-a'));
    expect(_turnsRow, findsNothing);
    await _pickRepeat(tester, 'Every week');
    expect(_turnsRow, findsOneWidget);
  });

  testWidgets('no partner, no row', (tester) async {
    await _open(
      tester,
      _item(assignedTo: 'u-a', rule: {'freq': 'weekly'}),
      members: const [PlanningMember(id: 'u-a', displayName: 'Ama Mensah')],
    );
    expect(_turnsRow, findsNothing);
  });

  testWidgets('switching on with Us picks Me, and saves turns', (tester) async {
    final item = _item(rule: {'freq': 'weekly'});
    final results = await _open(tester, item);
    await _tapVisible(tester, _turnsRow);
    expect(find.text('Swaps between you and Kofi each time it\'s done'), findsOneWidget);
    await _save(tester);
    final e = results.single!;
    expect(e.assignedTo, 'u-a');
    expect(_diff(item, e), {
      'repeat': {'freq': 'weekly', 'turns': true},
    });
  });

  testWidgets("choosing the couple's segment turns it off", (tester) async {
    final item = _item(assignedTo: 'u-a', rule: {'freq': 'weekly', 'turns': true});
    final results = await _open(tester, item);
    final sw = find.descendant(of: _turnsRow, matching: find.byType(Switch));
    await tester.ensureVisible(sw);
    expect(tester.widget<Switch>(sw).value, isTrue);
    await _tapVisible(tester, find.text('The Harolds'));
    expect(tester.widget<Switch>(sw).value, isFalse);
    await _save(tester);
    final e = results.single!;
    expect(e.assignedTo, isNull);
    expect(_diff(item, e), {
      'repeat': {'freq': 'weekly'},
    });
  });

  testWidgets('switching a stored rule off sends the rule without turns', (tester) async {
    final item = _item(assignedTo: 'u-b', rule: {'freq': 'weekly', 'turns': true});
    final results = await _open(tester, item);
    expect(find.text('Swaps between Kofi and you each time it\'s done'), findsOneWidget);
    await _tapVisible(tester, _turnsRow);
    await _save(tester);
    expect(_diff(item, results.single!), {
      'repeat': {'freq': 'weekly'},
    });
  });

  testWidgets('Never ends taking turns', (tester) async {
    final item = _item(assignedTo: 'u-a', rule: {'freq': 'weekly', 'turns': true});
    final results = await _open(tester, item);
    await _pickRepeat(tester, 'Never');
    expect(_turnsRow, findsNothing);
    await _save(tester);
    expect(_diff(item, results.single!), {'repeat': null});
  });

  testWidgets('R4 off: no row, and a stored rule survives a new frequency', (tester) async {
    final item = _item(assignedTo: 'u-a', rule: {'freq': 'weekly', 'turns': true});
    final results = await _open(tester, item, r4: false);
    expect(_turnsRow, findsNothing);
    await _pickRepeat(tester, 'Every day');
    await _save(tester);
    expect(_diff(item, results.single!), {
      'repeat': {'freq': 'daily', 'turns': true},
    });
  });

  testWidgets('no digit in the turn line', (tester) async {
    await _open(tester, _item(assignedTo: 'u-a', rule: {'freq': 'weekly', 'turns': true}));
    final line = find.textContaining('Swaps between');
    expect(line, findsOneWidget);
    expect(tester.widget<Text>(line).data, isNot(matches(RegExp(r'\d'))));
  });

  testWidgets('200% text, RTL: Take turns row no overflow, Save visible', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await _open(
      tester,
      _item(assignedTo: 'u-a', rule: {'freq': 'weekly', 'turns': true}),
      textScale: 2,
      direction: TextDirection.rtl,
    );
    await tester.ensureVisible(_turnsRow);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_inSheet(find.text('Save')).hitTestable(), findsOneWidget);
  });
}
