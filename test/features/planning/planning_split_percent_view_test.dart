// Planning workspace Round 6, Task 8: the split as Equal / An amount / A
// percentage in the expense editor.
import 'package:attune/core/ui/glass/glass_select.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/features/planning/domain/planning_money.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> _line(String id, {int? pct, int? share}) => {
      ...fakeItemJson(id: id, text: 'Dinner'),
      'amount_minor': 10000,
      'currency': 'GHS',
      'paid_by': 'u-a',
      'split_share_minor': share,
      'split_pct': pct,
    };

FakePlanningGateway _gateway({List<Map<String, dynamic>> items = const []}) {
  final detail = fakeEntryDetailJson(blocks: [fakeBlockJson(id: 'x', type: 'expenses', items: items)]);
  (detail['entry'] as Map)['split'] = {'settled_at': null, 'balances': <Object>[]};
  return FakePlanningGateway({
    'get_planning_entry': (_) => detail,
    'save_planning_rich_item': (p) => _line(p['p_id'] as String),
  });
}

Future<void> _choose(WidgetTester tester, String mode) async {
  final select = find.byKey(const ValueKey('expense-split-mode'));
  await tester.ensureVisible(select);
  await tester.tap(select);
  await tester.pumpAndSettle();
  await tester.tap(find.text(mode).last);
  await tester.pumpAndSettle();
}

Map<String, dynamic> _sent(FakePlanningGateway g) =>
    Map<String, dynamic>.from(g.callsTo('save_planning_rich_item').last['p_fields'] as Map);

void main() {
  testWidgets('A percentage: 40% of 100.00 previews 40.00 and sends split_pct only; 101 is refused', (tester) async {
    final g = _gateway();
    await tester.pumpWidget(planningTestApp(g, _screen));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add expense'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(AppTextFormField, 'What for'), 'Dinner');
    await tester.enterText(find.widgetWithText(AppTextFormField, 'Amount'), '100');
    expect(find.byType(SwitchListTile), findsNothing, reason: 'the old switch is replaced');
    await _choose(tester, 'A percentage');
    final pct = find.byKey(const ValueKey('expense-split-pct'));
    await tester.enterText(find.descendant(of: pct, matching: find.byType(EditableText)), '101');
    await tester.pumpAndSettle();
    expect(find.text('Enter a percentage from 0 to 100'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(g.callsTo('save_planning_rich_item'), isEmpty, reason: 'Save is disabled');

    await tester.enterText(find.descendant(of: pct, matching: find.byType(EditableText)), '40');
    await tester.pumpAndSettle();
    expect(find.text('= ${formatPlanningMoney(4000, 'GHS')}'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(_sent(g)['split_pct'], 40);
    expect(_sent(g).containsKey('split_share_minor'), isFalse);
  });

  testWidgets('An amount sends split_share_minor', (tester) async {
    final g = _gateway();
    await tester.pumpWidget(planningTestApp(g, _screen));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add expense'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(AppTextFormField, 'What for'), 'Dinner');
    await tester.enterText(find.widgetWithText(AppTextFormField, 'Amount'), '100');
    await _choose(tester, 'An amount');
    await tester.enterText(find.widgetWithText(AppTextFormField, "The other person's share"), '25');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(_sent(g)['split_share_minor'], 2500);
    expect(_sent(g).containsKey('split_pct'), isFalse);
  });

  testWidgets('back to Equal from a percentage line clears both', (tester) async {
    final g = _gateway(items: [_line('l1', pct: 40)]);
    await tester.pumpWidget(planningTestApp(g, _screen));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dinner'));
    await tester.pumpAndSettle();
    expect(tester.widget<GlassSelect<dynamic>>(find.byKey(const ValueKey('expense-split-mode'))).value.toString(),
        contains('percent'));
    await _choose(tester, 'Equal');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(_sent(g)['split_share_minor'], isNull);
    expect(_sent(g).containsKey('split_pct'), isTrue);
    expect(_sent(g)['split_pct'], isNull);
  });

  testWidgets('Equal on a line without a percentage sends no split_pct', (tester) async {
    final g = _gateway(items: [_line('l1')]);
    await tester.pumpWidget(planningTestApp(g, _screen));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dinner'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(_sent(g).containsKey('split_pct'), isFalse);
    expect(_sent(g)['split_share_minor'], isNull);
  });

  testWidgets('R6 off: the old "Split equally" switch', (tester) async {
    final g = _gateway();
    await tester.pumpWidget(planningTestApp(g, _screen, workspaceR6: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add expense'));
    await tester.pumpAndSettle();
    expect(find.text('Split equally'), findsOneWidget);
    expect(find.byKey(const ValueKey('expense-split-mode')), findsNothing);
  });
}
