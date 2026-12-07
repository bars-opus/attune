// Planning workspace Round 3, Task 7: the shop view ("I'm at the shop") and
// Done shopping.
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/features/planning/domain/planning_money.dart';
import 'package:attune/features/planning/domain/planning_outbox.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_shop_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_item_meta.dart' show PlanningItemBox, PlanningItemCheckbox, PlanningItemLine;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _args = (relationshipId: 'r1', entryId: 'e1');
const _screen = PlanningShopScreen(args: _args, blockId: 'gl');

Map<String, dynamic> _item(
  String id,
  String text, {
  String? section,
  String? checkedAt,
  int? price,
  double? qty,
  String by = 'u-a',
  String at = '2026-12-05T09:00:00Z',
}) => {
  ...fakeItemJson(id: id, text: text, section: section, checkedAt: checkedAt, sortKey: 'V$id'),
  'amount_minor': price,
  'currency': price == null ? null : 'GHS',
  'quantity': qty,
  'created_by': by,
  'created_at': at,
};

List<Map<String, dynamic>> _items = [];
bool _homeBills = true;
bool _withTrip = true;

Map<String, dynamic> _entry() => fakeEntryDetailJson(
  blocks: [
    {
      ...fakeBlockJson(id: 'gl', payload: {'title': 'Shopping list', 'mode': 'groceries'}, items: _items),
      'aisle_memory': <String, String>{},
      if (_withTrip)
        'shop_trip': {
        'id': 't1',
        'block_id': 'gl',
        'shopper': 'u-a',
        'started_at': '2020-01-01T10:00:00Z',
        'expense_target': {
          'entry_id': _homeBills ? 'hb' : 'e1',
          'block_id': _homeBills ? 'bx' : null,
          'title': _homeBills ? 'This month' : 'Saturday shop',
          'home_bills': _homeBills,
        },
      },
    },
  ],
);

Map<String, dynamic> _logged(int total) => {
  'ended': true,
  'expense_entry_id': 'hb',
  'expense_item_id': 'x1',
  'total_minor': total,
  'expense_title': 'This month',
};

FakePlanningGateway _gateway() {
  _homeBills = true;
  _withTrip = true;
  _items = [
    _item('1', 'Bananas', price: 100, qty: 6),
    _item('2', 'Milk', price: 150, qty: 2, checkedAt: '2026-12-05T10:30:00Z'),
    _item('3', 'Old soap', checkedAt: '2019-12-05T09:00:00Z'),
    _item('4', 'Plantain', by: 'u-b', at: '2026-12-05T10:20:00Z'),
    _item('5', 'Bread', price: 250),
  ];
  return FakePlanningGateway({
    'get_planning_entry': (_) => _entry(),
    'set_planning_block_item_checked':
        (p) => {
          ..._item(p['p_id'] as String, 'Bananas', price: 100, qty: 6),
          'checked_at': p['p_checked'] == true ? '2026-12-05T10:40:00Z' : null,
          'checked_by': p['p_checked'] == true ? 'u-a' : null,
        },
    'end_planning_shop_trip': (p) => _logged(p['p_total_minor'] as int? ?? 0),
    'log_planning_shop_total': (p) => {..._logged(p['p_total_minor'] as int), 'expense_item_id': p['p_item_id']},
  });
}

Future<void> _pump(WidgetTester tester, FakePlanningGateway g, {MemoryOutboxStore? store}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  // Opened from a page underneath, as from the plan.
  await tester.pumpWidget(
    planningTestApp(
      g,
      Scaffold(
        body: Builder(
          builder:
              (c) => TextButton(
                onPressed: () => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => _screen)),
                child: const Text('open'),
              ),
        ),
      ),
      store: store,
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

/// Opens Done shopping, types [total] with Log it on, and taps Done.
Future<void> _doneWith(WidgetTester tester, String total) async {
  await tester.tap(find.text('Done shopping'));
  await tester.pumpAndSettle();
  await tester.enterText(find.widgetWithText(AppTextFormField, 'What it came to'), total);
  await tester.pumpAndSettle();
  if (!tester.widget<Switch>(find.byType(Switch)).value) {
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text('Done').last);
  await tester.pumpAndSettle();
}

TextStyle? _style(WidgetTester tester, String text) => tester.widget<Text>(find.text(text)).style;

void main() {
  testWidgets('aisles; ticked-this-trip stays struck; ticked before is hidden; partner adds are New', (tester) async {
    await _pump(tester, _gateway());
    expect(find.text('Produce'), findsOneWidget);
    expect(find.text('6 × Bananas'), findsOneWidget);
    expect(find.text('2 × Milk'), findsOneWidget);
    expect(_style(tester, '2 × Milk')?.decoration, TextDecoration.lineThrough);
    expect(find.text('Old soap'), findsNothing);
    expect(find.text('New'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('new from Kofi')), findsOneWidget);
  });

  testWidgets('a tap anywhere on the row ticks it and it stays in place', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    expect(_style(tester, '6 × Bananas')?.decoration, isNot(TextDecoration.lineThrough));
    await tester.tap(find.text('6 × Bananas'));
    await tester.pumpAndSettle();
    expect(g.callsTo('set_planning_block_item_checked').single['p_checked'], true);
    expect(find.text('6 × Bananas'), findsOneWidget);
    expect(_style(tester, '6 × Bananas')?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('a new item from a refetch shows (live)', (tester) async {
    await _pump(tester, _gateway());
    _items = [..._items, _item('9', 'Okra', by: 'u-b', at: '2026-12-05T10:45:00Z')];
    final c = ProviderScope.containerOf(tester.element(find.byType(PlanningShopScreen)));
    c.invalidate(planningEntryProvider(_args));
    await tester.pumpAndSettle();
    expect(find.text('Okra'), findsOneWidget);
    expect(find.text('New'), findsNWidgets(2));
  });

  testWidgets('the footer shows the estimate of what is left', (tester) async {
    await _pump(tester, _gateway());
    expect(find.text('Estimated total ${formatPlanningMoney(850, 'GHS')}'), findsOneWidget);
  });

  testWidgets('Done shopping prefills what was ticked this trip and logs to Home & bills', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await tester.tap(find.text('Done shopping'));
    await tester.pumpAndSettle();
    final total = find.widgetWithText(AppTextFormField, 'What it came to');
    expect(
      tester.widget<EditableText>(find.descendant(of: total, matching: find.byType(EditableText))).controller.text,
      '3.00',
    );
    expect(find.text('Goes to This month in Home & bills'), findsOneWidget);
    await tester.enterText(total, '42.10');
    await tester.tap(find.text('Done').last);
    await tester.pumpAndSettle();
    expect(g.callsTo('end_planning_shop_trip').single, {'p_trip_id': 't1', 'p_total_minor': 4210, 'p_log': true});
    expect(find.text('Logged ${formatPlanningMoney(4210, 'GHS')} in This month'), findsOneWidget);
    expect(find.byType(PlanningShopScreen), findsNothing);
  });

  testWidgets('switch off: nothing is logged', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await tester.tap(find.text('Done shopping'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done').last);
    await tester.pumpAndSettle();
    expect(g.callsTo('end_planning_shop_trip').single['p_log'], false);
  });

  testWidgets('logging with no total says so', (tester) async {
    final g = _gateway();
    _items = [_item('1', 'Bananas')];
    await _pump(tester, g);
    await tester.tap(find.text('Done shopping'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done').last);
    await tester.pumpAndSettle();
    expect(find.text('Type the total'), findsOneWidget);
    expect(g.callsTo('end_planning_shop_trip'), isEmpty);
  });

  testWidgets("without Home & bills it goes to this plan's expenses", (tester) async {
    final g = _gateway();
    _homeBills = false;
    await _pump(tester, g);
    await tester.tap(find.text('Done shopping'));
    await tester.pumpAndSettle();
    expect(find.text("Goes to this plan's expenses"), findsOneWidget);
  });

  testWidgets('offline tick queues and stays ticked', (tester) async {
    final g = _gateway();
    g.handlers['set_planning_block_item_checked'] = (_) => throw Exception('SocketException: offline');
    final store = MemoryOutboxStore();
    await _pump(tester, g, store: store);
    await tester.tap(find.text('6 × Bananas'));
    await tester.pumpAndSettle();
    expect(store.raw.where((o) => o['kind'] == 'check' || o.toString().contains('check')), isNotEmpty);
    expect(_style(tester, '6 × Bananas')?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('200% text, RTL: no overflow, Done visible', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final g = _gateway();
    _items = [
      ..._items,
      _item(
        '8',
        'An extremely long grocery item name that goes on and on for a while',
        by: 'u-b',
        at: '2026-12-05T10:50:00Z',
        price: 123456,
        qty: 12.5,
      ),
    ];
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(planningTestApp(g, const Directionality(textDirection: TextDirection.rtl, child: _screen)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Done shopping').hitTestable(), findsOneWidget);
  });

  // Final review C1: "Logged" only for a line the server really made.
  testWidgets('started offline (no trip): Done logs the total, once per id, paid by me', (tester) async {
    final g = _gateway();
    _withTrip = false;
    await _pump(tester, g);
    expect(find.text("Goes to Home & bills if you have it, or this plan's expenses"), findsNothing);
    await _doneWith(tester, '42.10');
    expect(g.callsTo('end_planning_shop_trip'), isEmpty);
    final call = g.callsTo('log_planning_shop_total').single;
    expect(call['p_block_id'], 'gl');
    expect(call['p_total_minor'], 4210);
    expect(call['p_paid_by'], isNull);
    expect(call['p_item_id'], isA<String>());
    expect(find.text('Logged ${formatPlanningMoney(4210, 'GHS')} in This month'), findsOneWidget);
    expect(find.byType(PlanningShopScreen), findsNothing);
  });

  testWidgets('no trip: the sheet does not claim where it goes', (tester) async {
    final g = _gateway();
    _withTrip = false;
    // With no trip, "ticked this trip" means since the view opened: a tick
    // just after now (a fixed time made this test pass only before 10:30 UTC).
    _items = [
      _item('2', 'Milk', price: 150, qty: 2,
          checkedAt: DateTime.now().toUtc().add(const Duration(minutes: 1)).toIso8601String()),
    ];
    await _pump(tester, g);
    await tester.tap(find.text('Done shopping'));
    await tester.pumpAndSettle();
    expect(find.text("Goes to Home & bills if you have it, or this plan's expenses"), findsOneWidget);
  });

  testWidgets('the trip had already ended without a log: the total is still logged, paid by the shopper', (tester) async {
    final g = _gateway();
    g.handlers['end_planning_shop_trip'] = (_) => {'ended': true, 'expense_entry_id': null, 'expense_item_id': null};
    await _pump(tester, g);
    await _doneWith(tester, '42.10');
    expect(g.callsTo('end_planning_shop_trip'), hasLength(1));
    final call = g.callsTo('log_planning_shop_total').single;
    expect(call['p_paid_by'], 'u-a');
    expect(call['p_total_minor'], 4210);
    expect(find.text('Logged ${formatPlanningMoney(4210, 'GHS')} in This month'), findsOneWidget);
  });

  testWidgets("the partner's log won: it says what was really logged", (tester) async {
    final g = _gateway();
    g.handlers['end_planning_shop_trip'] = (_) => _logged(9900);
    await _pump(tester, g);
    await _doneWith(tester, '42.10');
    expect(g.callsTo('log_planning_shop_total'), isEmpty);
    expect(find.text('Logged ${formatPlanningMoney(9900, 'GHS')} in This month'), findsOneWidget);
  });

  testWidgets('nothing logged: says so and stays open', (tester) async {
    final g = _gateway();
    _withTrip = false;
    g.handlers['log_planning_shop_total'] = (_) => {'ended': true, 'expense_entry_id': null, 'expense_item_id': null};
    await _pump(tester, g);
    await _doneWith(tester, '42.10');
    expect(find.textContaining('Logged'), findsNothing);
    expect(find.text('Nothing was logged. Try again.'), findsOneWidget);
    expect(find.byType(PlanningShopScreen), findsOneWidget);
  });

  testWidgets('offline, then retried: the same id, so one line', (tester) async {
    final g = _gateway();
    _withTrip = false;
    var fail = true;
    g.handlers['log_planning_shop_total'] = (p) {
      if (fail) {
        fail = false;
        throw Exception('SocketException: offline');
      }
      return {..._logged(p['p_total_minor'] as int), 'expense_item_id': p['p_item_id']};
    };
    await _pump(tester, g);
    await _doneWith(tester, '42.10');
    expect(find.byType(PlanningShopScreen), findsOneWidget);
    expect(find.text("You're offline. The trip stays open until you're back."), findsOneWidget);
    // The offline note clears before the retry.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    await _doneWith(tester, '42.10');
    final calls = g.callsTo('log_planning_shop_total');
    expect(calls, hasLength(2));
    expect(calls.first['p_item_id'], calls.last['p_item_id']);
    expect(find.byType(PlanningShopScreen), findsNothing);
  });

  // Final review I4: the whole row is one screen-reader target that ticks.
  testWidgets('screen reader: a row has a tap action that ticks it', (tester) async {
    final semantics = tester.ensureSemantics();
    final g = _gateway();
    await _pump(tester, g);
    tester.semantics.tap(find.semantics.byLabel(RegExp(r'^6 × Bananas')));
    await tester.pumpAndSettle();
    expect(g.callsTo('set_planning_block_item_checked').single['p_checked'], true);
    semantics.dispose();
  });

  // Owner 2026-12-07: the shop's items look exactly like the list's: the
  // same box, checkbox and line (shared widgets, not a second version).
  testWidgets('rows are the list\'s item: shared box, checkbox and line', (tester) async {
    await _pump(tester, _gateway());
    final row = find.byKey(const ValueKey('shop-1'));
    expect(find.descendant(of: row, matching: find.byType(PlanningItemBox)), findsOneWidget);
    expect(find.descendant(of: row, matching: find.byType(PlanningItemCheckbox)), findsOneWidget);
    final line = tester.widget<PlanningItemLine>(find.widgetWithText(PlanningItemLine, '6 × Bananas'));
    expect(line.large, isFalse, reason: 'the list\'s size');
    expect(find.widgetWithText(PlanningItemLine, 'New'), findsOneWidget, reason: 'the chip rides in the line');
  });

  testWidgets('tapping anywhere on a row ticks it', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await tester.tap(find.text('6 × Bananas'));
    await tester.pumpAndSettle();
    expect(g.callsTo('set_planning_block_item_checked').single['p_checked'], true);
    g.calls.clear();
    await tester.tap(find.descendant(of: find.byKey(const ValueKey('shop-5')), matching: find.byType(Checkbox)));
    await tester.pumpAndSettle();
    expect(g.callsTo('set_planning_block_item_checked').single['p_id'], '5');
  });
}
