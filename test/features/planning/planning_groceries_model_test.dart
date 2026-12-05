// Planning workspace Round 3, Task 4: groceries models, the shop-trip RPCs
// and the controller's groceries actions.
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/features/planning/domain/planning_item_details.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/planning_workspace_flag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

Map<String, dynamic> tripJson({
  String id = 't1',
  String shopper = 'u-b',
  bool homeBills = true,
}) => {
  'id': id,
  'block_id': 'gl',
  'shopper': shopper,
  'started_at': '2026-12-05T10:00:00Z',
  'expense_target': {
    'entry_id': homeBills ? 'hb' : 'e1',
    'block_id': homeBills ? 'bx' : null,
    'title': homeBills ? 'This month' : 'Saturday shop',
    'home_bills': homeBills,
  },
};

Map<String, dynamic> groceryBlockJson({
  List<Map<String, dynamic>> items = const [],
  Map<String, String> memory = const {},
  Map<String, dynamic>? trip,
}) => {
  ...fakeBlockJson(
    id: 'gl',
    payload: {'title': 'Shopping list', 'mode': 'groceries'},
    items: items,
  ),
  'aisle_memory': memory,
  'shop_trip': trip,
};

void main() {
  group('models', () {
    test('details carry the price; diff and patch use price_minor', () {
      final i = PlanningItem.fromJson({
        ...fakeItemJson(id: 'i1'),
        'amount_minor': 250,
        'currency': 'GHS',
      });
      expect(i.details.priceMinor, 250);
      final edited = i.details.copyWith(priceMinor: 300);
      expect(edited.diffJson(i.details), {'price_minor': 300});
      expect(i.details.copyWith(clearPriceMinor: true).diffJson(i.details), {
        'price_minor': null,
      });
      expect(i.details.diffJson(i.details), isEmpty);
      expect(i.details.withPatch({'price_minor': 120}).priceMinor, 120);
      expect(const PlanningItemDetails().priceMinor, isNull);
    });

    test('a shopping list carries its mode, memory and trip', () {
      final b = PlanningBlock.fromJson(
        groceryBlockJson(memory: {'milk': 'Drinks'}, trip: tripJson()),
      );
      expect(b.isGroceries, isTrue);
      expect(b.aisleMemory, {'milk': 'Drinks'});
      expect(b.shopTrip?.id, 't1');
      expect(b.shopTrip?.shopper, 'u-b');
      expect(b.shopTrip?.startedAt, DateTime.parse('2026-12-05T10:00:00Z'));
      expect(b.shopTrip?.target?.homeBills, isTrue);
      expect(b.shopTrip?.target?.title, 'This month');
      expect(b.copyWith(clearShopTrip: true).shopTrip, isNull);
      expect(PlanningEntryController.isBudgetSource(b), isTrue);
      final plain = PlanningBlock.fromJson(fakeBlockJson(id: 'c1'));
      expect(plain.isGroceries, isFalse);
      expect(plain.aisleMemory, isEmpty);
      expect(plain.shopTrip, isNull);
      expect(PlanningEntryController.isBudgetSource(plain), isFalse);
    });

    test('budget source groceries', () {
      final c = PlanningBudgetComputed.fromJson({
        'spent_minor': 750,
        'source': 'groceries',
        'source_block_id': 'gl',
      });
      expect(c.source, PlanningBudgetSource.groceries);
    });
  });

  test('repository sends the exact params', () async {
    final g = FakePlanningGateway({
      'start_planning_shop_trip': (_) => tripJson(),
      'end_planning_shop_trip':
          (_) => {
            'ended': true,
            'expense_entry_id': 'hb',
            'expense_item_id': 'x1',
          },
    });
    g.handlers['log_planning_shop_total'] = (_) => {
      'ended': true,
      'expense_entry_id': 'hb',
      'expense_item_id': 'x2',
      'total_minor': 900,
      'expense_title': 'This month',
    };
    final r = PlanningRepository(g);
    expect((await r.startShopTrip('gl')).id, 't1');
    final ended = await r.endShopTrip(tripId: 't1', totalMinor: 4210, log: true);
    expect(ended.expenseEntryId, 'hb');
    expect(ended.logged, isTrue);
    final logged = await r.logShopTotal(blockId: 'gl', totalMinor: 900, itemId: 'x2', paidBy: 'u-a');
    expect((logged.totalMinor, logged.title, logged.logged), (900, 'This month', true));
    expect(g.callsTo('log_planning_shop_total').single, {
      'p_block_id': 'gl',
      'p_total_minor': 900,
      'p_item_id': 'x2',
      'p_paid_by': 'u-a',
    });
    expect(PlanningShopResult.fromJson(const {'ended': true, 'expense_item_id': null}).logged, isFalse);
    expect(g.callsTo('start_planning_shop_trip').single, {'p_block_id': 'gl'});
    expect(g.callsTo('end_planning_shop_trip').single, {
      'p_trip_id': 't1',
      'p_total_minor': 4210,
      'p_log': true,
    });
  });

  group('controller', () {
    const args = (relationshipId: 'r1', entryId: 'e1');
    late FakePlanningGateway g;
    late ProviderContainer c;

    Future<PlanningEntryController> ready({bool r3 = true}) async {
      c = ProviderContainer(overrides: planningOverrides(g, workspaceR3: r3));
      addTearDown(c.dispose);
      c.listen(planningEntryProvider(args), (_, __) {});
      // The list's view watches the flag, so it is known before any add.
      c.listen(planningWorkspaceR3OnProvider, (_, __) {});
      await c.read(planningWorkspaceR3Provider.future);
      await c.read(planningEntryProvider(args).future);
      return c.read(planningEntryProvider(args).notifier);
    }

    PlanningBlock block() =>
        c.read(planningEntryProvider(args)).requireValue.blocks.single;

    setUp(() {
      g = FakePlanningGateway({
        'get_planning_entry':
            (_) => fakeEntryDetailJson(
              blocks: [
                groceryBlockJson(memory: {'oat milk': 'Drinks'}),
              ],
            ),
        'add_planning_block_item':
            (p) => fakeItemJson(
              id: p['p_id'] as String,
              text: p['p_text'] as String,
              section: p['p_section'] as String?,
            ),
      });
    });

    test('adding to a shopping list sorts into an aisle', () async {
      final ctl = await ready();
      await ctl.addItem('gl', 'Milk');
      expect(g.callsTo('add_planning_block_item').single['p_section'], 'Dairy');
    });

    test('remembered aisles win', () async {
      final ctl = await ready();
      await ctl.addItem('gl', 'Oat  Milk');
      expect(
        g.callsTo('add_planning_block_item').single['p_section'],
        'Drinks',
      );
    });

    test('with Round 3 off nothing is sorted', () async {
      final ctl = await ready(r3: false);
      await ctl.addItem('gl', 'Milk');
      expect(g.callsTo('add_planning_block_item').single['p_section'], isNull);
    });

    test('startShop sets the trip; endShop clears it', () async {
      g.handlers['start_planning_shop_trip'] = (_) => tripJson(shopper: 'u-a');
      g.handlers['end_planning_shop_trip'] =
          (_) => {
            'ended': true,
            'expense_entry_id': 'hb',
            'expense_item_id': 'x1',
          };
      final ctl = await ready();
      await ctl.startShop('gl');
      expect(block().shopTrip?.id, 't1');
      expect((await ctl.endShop('gl', totalMinor: 1500, log: true, logId: 'l1'))?.expenseEntryId, 'hb');
      expect(block().shopTrip, isNull);
      expect(g.callsTo('end_planning_shop_trip').single, {
        'p_trip_id': 't1',
        'p_total_minor': 1500,
        'p_log': true,
      });
    });
  });
}
