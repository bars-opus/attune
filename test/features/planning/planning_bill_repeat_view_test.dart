// Planning workspace Round 6, Task 8: bills that repeat every month in the
// expense editor and rows.
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/features/planning/domain/planning_money.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';
import '../../helpers/info_row_value.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> _bill(String id, String text, int minor,
        {String? due, bool repeat = true, String? paidFor, String by = 'u-b', String? monthPaidBy, int version = 1, String sort = 'a'}) =>
    {
      ...fakeItemJson(id: id, text: text, sortKey: sort, version: version),
      'amount_minor': minor,
      'currency': 'GHS',
      'paid_by': 'u-a',
      'due_date': due,
      'repeat_rule': repeat ? {'freq': 'monthly', 'anchor_day': 1} : null,
      'last_done': paidFor == null
          ? null
          : {'at': '2026-12-01T09:00:00Z', 'by': by, 'due_date': paidFor, if (monthPaidBy != null) 'paid_by': monthPaidBy},
    };

FakePlanningGateway _gateway({String seedKey = 'home_bills', List<Map<String, dynamic>>? items}) =>
    FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(
            seedKey: seedKey,
            categoryName: 'Home & bills',
            blocks: [fakeBlockJson(id: 'x', type: 'expenses', payload: {'title': 'Bills'}, items: items ?? const [])],
          ),
      'save_planning_rich_item': (p) => _bill(p['p_id'] as String, 'Rent', 150000, due: '2026-12-05'),
    });

Widget _app(FakePlanningGateway g, {bool r6 = true}) => planningTestApp(g, _screen,
    workspaceR6: r6, overrides: [planningClockProvider.overrideWithValue(() => DateTime(2026, 12, 5, 10))]);

Future<void> _add(WidgetTester tester, FakePlanningGateway g, {bool r6 = true}) async {
  await tester.pumpWidget(_app(g, r6: r6));
  await tester.pumpAndSettle();
  // A Trips plan opens on its cover: the block can be below the fold.
  await Scrollable.ensureVisible(tester.element(find.text('Add expense')), alignment: 0.5);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Add expense'));
  await tester.pumpAndSettle();
  await tester.enterText(find.widgetWithText(AppTextFormField, 'What for'), 'Rent');
  await tester.enterText(find.widgetWithText(AppTextFormField, 'Amount'), '1500');
}

Future<void> _pickDue(WidgetTester tester) async {
  final row = find.text('No due date');
  await tester.ensureVisible(row);
  await tester.tap(row);
  await tester.pumpAndSettle();
  await tester.tapAt(const Offset(20, 20)); // close the wheel: today
  await tester.pumpAndSettle();
}

Switch _repeatSwitch(WidgetTester tester) => tester.widget<Switch>(
    find.descendant(of: find.byKey(const ValueKey('expense-repeat-row')), matching: find.byType(Switch)));

Map<String, dynamic> _sent(FakePlanningGateway g) =>
    Map<String, dynamic>.from(g.callsTo('save_planning_rich_item').single['p_fields'] as Map);

void main() {
  testWidgets('a new Home & bills line repeats once a due date is picked', (tester) async {
    final g = _gateway();
    await _add(tester, g);
    expect(_repeatSwitch(tester).value, isFalse);
    await _pickDue(tester);
    expect(_repeatSwitch(tester).value, isTrue);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(_sent(g)['repeat'], {'freq': 'monthly'});
  });

  testWidgets('in another plan it stays off; turning it on with no date picks today', (tester) async {
    final g = _gateway(seedKey: 'trips');
    await _add(tester, g);
    await _pickDue(tester);
    expect(_repeatSwitch(tester).value, isFalse);
    await tester.tap(find.byTooltip('Clear due date'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('expense-repeat-row')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Due '), findsWidgets, reason: 'today, as the server would');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(_sent(g)['repeat'], {'freq': 'monthly'});
    expect(_sent(g)['due_date'], '2026-12-05');
  });

  testWidgets('editing without touching the switch sends no repeat; turning it off sends null', (tester) async {
    final g = _gateway(items: [_bill('b1', 'Rent', 150000, due: '2026-12-01')]);
    await tester.pumpWidget(_app(g));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rent'));
    await tester.pumpAndSettle();
    expect(_repeatSwitch(tester).value, isTrue);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(_sent(g).containsKey('repeat'), isFalse);

    g.calls.clear();
    await tester.tap(find.text('Rent'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('expense-repeat-row')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(_sent(g).containsKey('repeat'), isTrue);
    expect(_sent(g)['repeat'], isNull);
  });

  testWidgets('paid for this month reads as paid with "Paid for December - Kofi"; last month does not',
      (tester) async {
    // Final review M2: the name is who PAID the month (Kofi), not who ticked it (Ama, me).
    final g = _gateway(items: [
      _bill('b1', 'Rent', 150000, due: '2027-01-01', paidFor: '2026-12-01', by: 'u-a', monthPaidBy: 'u-b', sort: 'a'),
      _bill('b2', 'Water', 5000, due: '2026-12-01', paidFor: '2026-11-01', sort: 'b'),
    ]);
    await tester.pumpWidget(_app(g));
    await tester.pumpAndSettle();
    expect(find.textContaining('Paid for December - Kofi'), findsOneWidget);
    expect(find.textContaining('Paid for November'), findsNothing);
    final rent = tester.widget<Text>(find.text(formatPlanningMoney(150000, 'GHS')).first);
    expect(rent.style?.decoration, TextDecoration.lineThrough);
    final water = tester.widget<Text>(find.text(formatPlanningMoney(5000, 'GHS')).first);
    expect(water.style?.decoration, isNot(TextDecoration.lineThrough));
    expect(find.byKey(const ValueKey('expense-repeat-b1')), findsOneWidget);
    expect(find.textContaining('Paid for December - You'), findsNothing);
    // Totals: only this month's paid bill counts as paid.
    expect(infoRowValue(tester, 'Paid'), formatPlanningMoney(150000, 'GHS'));
  });

  testWidgets('paying sends the shown due date, moves to next month, and Undo unticks', (tester) async {
    final g = _gateway(items: [_bill('b1', 'Rent', 150000, due: '2026-11-01')]);
    g.handlers['set_planning_block_item_checked'] = (p) => p['p_checked'] == true
        ? _bill('b1', 'Rent', 150000, due: '2026-12-01', paidFor: '2026-11-01', by: 'u-a', version: 2)
        : _bill('b1', 'Rent', 150000, due: '2026-11-01', version: 3);
    await tester.pumpWidget(_app(g));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Rent'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    final tick = g.callsTo('set_planning_block_item_checked').single;
    expect(tick['p_checked'], isTrue);
    expect(tick['p_due_date'], '2026-11-01');
    expect(find.text('Rent paid for November. Next due 1 Dec'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(g.callsTo('set_planning_block_item_checked').last['p_checked'], isFalse);
  });

  testWidgets('a noop reply says so and refetches', (tester) async {
    final g = _gateway(items: [_bill('b1', 'Rent', 150000, due: '2026-11-01')]);
    g.handlers['set_planning_block_item_checked'] =
        (p) => {..._bill('b1', 'Rent', 150000, due: '2026-12-01', paidFor: '2026-11-01'), 'noop': true};
    await tester.pumpWidget(_app(g));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Rent'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Already paid. Showing the latest.'), findsOneWidget);
    expect(g.callsTo('get_planning_entry').length, greaterThan(1));
  });

  testWidgets('a month with no payer recorded names the line\'s payer, never the ticker', (tester) async {
    final g = _gateway(items: [
      _bill('b1', 'Rent', 150000, due: '2027-01-01', paidFor: '2026-12-01', by: 'u-b', sort: 'a'),
    ]);
    await tester.pumpWidget(_app(g));
    await tester.pumpAndSettle();
    expect(find.textContaining('Paid for December - You'), findsOneWidget); // the line's paid_by is u-a (me)
    expect(find.textContaining('Kofi'), findsNothing);
  });

  testWidgets('R6 off: no repeat row, no glyph, no "Paid for"', (tester) async {
    final g = _gateway(items: [_bill('b1', 'Rent', 150000, due: '2027-01-01', paidFor: '2026-12-01')]);
    await tester.pumpWidget(_app(g, r6: false));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('expense-repeat-b1')), findsNothing);
    expect(find.textContaining('Paid for'), findsNothing);
    await tester.tap(find.text('Rent'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('expense-repeat-row')), findsNothing);
  });

  testWidgets('200% text, RTL: editor Save visible, rows no overflow', (tester) async {
    final g = _gateway(items: [_bill('b1', 'Rent for the flat in Osu', 150000, due: '2027-01-01', paidFor: '2026-12-01')]);
    await tester.pumpWidget(MediaQuery(
      data: MediaQueryData.fromView(tester.view).copyWith(textScaler: const TextScaler.linear(2)),
      child: Directionality(textDirection: TextDirection.rtl, child: _app(g)),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.textContaining('Rent for'));
    await tester.pumpAndSettle();
    final save = find.descendant(of: find.byType(BottomSheetHeader), matching: find.text('Save'));
    await tester.ensureVisible(save);
    expect(save, findsOneWidget);
    expect(tester.getRect(save).bottom, lessThanOrEqualTo(tester.view.physicalSize.height / tester.view.devicePixelRatio));
    await tester.ensureVisible(find.byKey(const ValueKey('expense-repeat-row')));
    expect(tester.takeException(), isNull);
  });
}
