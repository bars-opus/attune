// Planning workspace Round 3, Task 5: the shopping list (ChecklistBlockView
// with Round 3 on): aisles, prices, Estimated total, Bought before, the shop.
import 'package:attune/features/planning/domain/planning_money.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_shop_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_item_meta.dart' show PlanningItemLine;
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> _item(
  String id,
  String text, {
  String? section,
  String? checkedAt,
  int? price,
  double? qty,
}) => {
  ...fakeItemJson(
    id: id,
    text: text,
    section: section,
    checkedAt: checkedAt,
    sortKey: 'V$id',
  ),
  'amount_minor': price,
  'currency': price == null ? null : 'GHS',
  'quantity': qty,
};

Map<String, dynamic> _trip(String shopper) => {
  'id': 't1',
  'block_id': 'gl',
  'shopper': shopper,
  'started_at': '2026-12-05T10:42:00Z',
  'expense_target': {
    'entry_id': 'e1',
    'block_id': null,
    'title': 'Saturday shop',
    'home_bills': false,
  },
};

FakePlanningGateway _gateway({
  List<Map<String, dynamic>>? items,
  Map<String, dynamic>? trip,
  bool template = false,
}) => FakePlanningGateway({
  'get_planning_entry':
      (_) => fakeEntryDetailJson(
        isTemplate: template,
        blocks: [
          {
            ...fakeBlockJson(
              id: 'gl',
              payload: {'title': 'Shopping list', 'mode': 'groceries'},
              items:
                  items ??
                  [
                    _item('1', 'Zorblax'),
                    _item('2', 'Milk', section: 'Dairy', price: 150, qty: 2),
                    _item('3', 'Bananas'),
                    _item('4', 'Eggs', checkedAt: '2026-12-01T10:00:00Z'),
                    _item('5', 'Bread', checkedAt: '2026-12-02T10:00:00Z'),
                    _item('6', 'Milk', checkedAt: '2026-12-03T10:00:00Z'),
                  ],
            ),
            'aisle_memory': <String, String>{},
            'shop_trip': trip,
          },
        ],
      ),
});

Future<void> _pump(
  WidgetTester tester,
  FakePlanningGateway g, {
  bool r3 = true,
}) async {
  // Tall enough that the whole list is built (the plan page is lazy).
  tester.view.physicalSize = const Size(1200, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(planningTestApp(g, _screen, workspaceR3: r3));
  await tester.pumpAndSettle();
}

double _y(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text).first).dy;

void main() {
  testWidgets('aisles in walking order; an item without a section is sorted', (
    tester,
  ) async {
    await _pump(tester, _gateway());
    expect(find.text('Produce'), findsOneWidget);
    expect(find.text('Dairy'), findsOneWidget);
    expect(find.text('Other'), findsOneWidget);
    expect(_y(tester, 'Produce') < _y(tester, 'Bananas'), isTrue);
    expect(_y(tester, 'Bananas') < _y(tester, 'Dairy'), isTrue);
    expect(_y(tester, 'Dairy') < _y(tester, 'Other'), isTrue);
    expect(_y(tester, 'Other') < _y(tester, 'Zorblax'), isTrue);
  });

  testWidgets('a priced row shows price × quantity; the Estimated total shows', (
    tester,
  ) async {
    await _pump(tester, _gateway());
    expect(find.text('2 × Milk'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('item-2')),
        matching: find.text(formatPlanningMoney(300, 'GHS')),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('groceries-total')), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        RegExp(
          '2 × Milk, ${RegExp.escape(formatPlanningMoney(300, 'GHS'))}, not done',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'Bought before: no count, newest first, hides what is on the list, Add again unticks',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final g = _gateway();
      g.handlers['set_planning_block_item_checked'] =
          (p) => _item(p['p_id'] as String, 'Bread');
      await _pump(tester, g);
      expect(find.text('Bought before'), findsOneWidget);
      expect(find.text('3 done'), findsNothing);
      await tester.tap(find.text('Bought before'));
      await tester.pumpAndSettle();
      expect(
        find.text('Add again'),
        findsNWidgets(2),
        reason: 'Bread and Eggs; Milk is on the list',
      );
      expect(_y(tester, 'Bread') < _y(tester, 'Eggs'), isTrue);
      await tester.tap(find.bySemanticsLabel('Add Bread again'));
      await tester.pumpAndSettle();
      expect(
        g.callsTo('set_planning_block_item_checked').single['p_checked'],
        false,
      );
      expect(g.callsTo('set_planning_block_item_checked').single['p_id'], '5');
      semantics.dispose();
    },
  );

  testWidgets("I'm at the shop starts the trip and opens the shop view", (
    tester,
  ) async {
    final g = _gateway();
    g.handlers['start_planning_shop_trip'] = (_) => _trip('u-a');
    await _pump(tester, g);
    await tester.tap(find.text("I'm at the shop"));
    await tester.pumpAndSettle();
    expect(g.callsTo('start_planning_shop_trip').single, {'p_block_id': 'gl'});
    expect(find.byType(PlanningShopScreen), findsOneWidget);
  });

  testWidgets("the partner's trip shows by first name, with Open shop view", (
    tester,
  ) async {
    await _pump(tester, _gateway(trip: _trip('u-b')));
    expect(find.textContaining("Kofi's at the shop - since"), findsOneWidget);
    expect(find.text('Open shop view'), findsOneWidget);
    expect(find.text("I'm at the shop"), findsNothing);
  });

  testWidgets('my own trip says so', (tester) async {
    await _pump(tester, _gateway(trip: _trip('u-a')));
    expect(find.text("You're at the shop"), findsOneWidget);
  });

  // Owner 2026-12-07: the trip bar is the app's SemanticContainerWidget,
  // in the tint it had.
  testWidgets('the trip bar is the shared container, in its tint', (
    tester,
  ) async {
    await _pump(tester, _gateway(trip: _trip('u-a')));
    final bar = find.ancestor(
      of: find.text("You're at the shop"),
      matching: find.byType(SemanticContainerWidget),
    );
    expect(bar, findsOneWidget);
    expect(
      find.descendant(of: bar, matching: find.text('Open shop view')),
      findsOneWidget,
    );
    final w = tester.widget<SemanticContainerWidget>(bar);
    final scheme = Theme.of(tester.element(bar)).colorScheme;
    expect(w.backgroundColor, scheme.primaryContainer.withValues(alpha: 0.45));
    expect(w.iconColor, scheme.primary);
  });

  // Owner 2026-12-07: the list's own total, under its last item, so it
  // isn't missed (the Estimated total card sits below as a budget).
  testWidgets('the total sits under the last item, above Add item', (
    tester,
  ) async {
    await _pump(tester, _gateway());
    final total = find.byKey(const ValueKey('groceries-total'));
    expect(
      find.descendant(of: total, matching: find.text('Estimated total')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: total,
        matching: find.text(formatPlanningMoney(300, 'GHS')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: total,
        matching: find.text('3 still to buy · 2 without a price'),
      ),
      findsOneWidget,
      reason: 'the total leaves out what has no price: say so',
    );
    final top = tester.getTopLeft(total).dy;
    expect(top, greaterThan(_y(tester, 'Bananas')));
    expect(top, lessThan(tester.getTopLeft(find.text('Add item').last).dy));
  });

  testWidgets('every item priced: just how many are left', (tester) async {
    await _pump(
      tester,
      _gateway(
        items: [
          _item('1', 'Milk', price: 150, qty: 2),
          _item('2', 'Rice', price: 1000),
        ],
      ),
    );
    expect(find.text('2 still to buy'), findsOneWidget);
    expect(find.text(formatPlanningMoney(1300, 'GHS')), findsOneWidget);
  });

  testWidgets('no prices yet: no total', (tester) async {
    await _pump(tester, _gateway(items: [_item('1', 'Milk')]));
    expect(find.byKey(const ValueKey('groceries-total')), findsNothing);
  });

  testWidgets('a template has no shop button', (tester) async {
    await _pump(tester, _gateway(template: true));
    expect(find.text("I'm at the shop"), findsNothing);
  });

  testWidgets('Round 3 off: the plain checklist', (tester) async {
    await _pump(tester, _gateway(), r3: false);
    expect(find.text('Produce'), findsNothing);
    expect(find.text('Dairy'), findsOneWidget, reason: 'the stored section');
    expect(find.text('3 done'), findsOneWidget);
    expect(find.text("I'm at the shop"), findsNothing);
    expect(find.textContaining('Estimated total'), findsNothing);
    expect(find.text(formatPlanningMoney(300, 'GHS')), findsNothing);
  });

  testWidgets('200% text, RTL: groceries list no overflow', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      planningTestApp(
        _gateway(
          items: [
            _item(
              '1',
              'A very long grocery item name that keeps going for quite a while indeed',
              section: 'Dairy',
              price: 123456,
              qty: 12.5,
            ),
            _item('2', 'Bread', checkedAt: '2026-12-02T10:00:00Z'),
          ],
          trip: _trip('u-b'),
        ),
        const Directionality(textDirection: TextDirection.rtl, child: _screen),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bought before'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  // Final review I4: a screen reader can use Add again and tick a row.
  testWidgets('screen reader: Add again and the row checkbox have a tap action', (tester) async {
    final semantics = tester.ensureSemantics();
    final g = _gateway();
    g.handlers['set_planning_block_item_checked'] = (p) => _item(p['p_id'] as String, 'Bread');
    await _pump(tester, g);
    await tester.tap(find.text('Bought before'));
    await tester.pumpAndSettle();
    tester.semantics.tap(find.semantics.byLabel('Add Bread again'));
    await tester.pumpAndSettle();
    expect(g.callsTo('set_planning_block_item_checked').single, containsPair('p_id', '5'));
    expect(g.callsTo('set_planning_block_item_checked').single['p_checked'], false);
    g.calls.clear();
    tester.semantics.tap(find.semantics.byLabel(RegExp(r'^Bananas, not done')));
    await tester.pumpAndSettle();
    expect(g.callsTo('set_planning_block_item_checked').single, containsPair('p_id', '3'));
    semantics.dispose();
  });

  // Final review I5: one item line, shared with the shop view.
  testWidgets('the list draws its items with the shared PlanningItemLine', (tester) async {
    await _pump(tester, _gateway());
    expect(find.widgetWithText(PlanningItemLine, '2 × Milk'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(PlanningItemLine), matching: find.text(formatPlanningMoney(300, 'GHS'))),
      findsOneWidget,
    );
  });
}
