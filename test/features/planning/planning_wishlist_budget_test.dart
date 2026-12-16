// Planning workspace Round 2, Task 10: a budget can follow a Wishlist and
// then counts only the viewer's own gifts (claimed wishes) and ideas.
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/expense_view.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'planning_wishlist_model_test.dart' show wishJson, wishlistBlockJson, ideaJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';
import '../../helpers/tap_in_reach.dart';

final _en = AppLocalizationsEn();

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> _budget({String source = 'all', String? sourceId}) => {
      ...fakeBlockJson(id: 'b1', type: 'budget', payload: {
        'title': 'Gift budget',
        if (sourceId != null) 'source_block_id': sourceId,
      }),
      'target_minor': 50000,
      'target_currency': 'GHS',
      'computed': {'spent_minor': 0, 'other_currencies': [], 'source': source, 'source_block_id': sourceId},
    };

final _wishlist = wishlistBlockJson(
  items: [
    wishJson(id: 'w1', text: 'Boots', owner: 'u-b', claimedByMe: true, amount: 20000),
    wishJson(id: 'w2', text: 'Watch', owner: 'u-b', amount: 90000), // not mine to get
    wishJson(id: 'w3', text: 'Necklace', owner: 'u-a', amount: 40000), // my own wish
  ],
  ideas: [ideaJson()], // Perfume, 3000
  gifts: 23000,
);

FakePlanningGateway _gateway(List<Map<String, dynamic>> blocks) => FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(blocks: blocks),
      'update_planning_block': (p) => {
            ..._budget(source: 'wishlist', sourceId: (p['p_payload'] as Map)['source_block_id'] as String?),
            'payload': p['p_payload'],
            'version': 2,
          },
    });

Future<void> _openCounts(WidgetTester t, String label) async {
  final counts = find.widgetWithText(InfoRowWidget, label);
  await t.scrollUntilVisible(counts, 300, scrollable: find.byType(Scrollable).first);
  await t.pumpAndSettle();
  await t.tap(counts);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('with the flag on, a Wishlist is a choice and choosing it saves the link', (t) async {
    final g = _gateway([_wishlist, _budget()]);
    await t.pumpWidget(planningTestApp(g, _screen));
    await t.pumpAndSettle();
    await _openCounts(t, 'Counts: All expenses');
    final sheet = find.byKey(const ValueKey('planning-budget-source-sheet'));
    final option = find.descendant(of: sheet, matching: find.widgetWithText(InfoRowWidget, 'Wishlist'));
    expect(option, findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text('Wishlist - your gifts and ideas')), findsOneWidget);
    await tapInReach(t, option);
    await t.pumpAndSettle();
    expect((g.callsTo('update_planning_block').single['p_payload'] as Map)['source_block_id'], 'wl');
    expect(find.widgetWithText(InfoRowWidget, 'Counts: Wishlist (your gifts)'), findsOneWidget);
  });

  testWidgets('with the flag off, no Wishlist choice', (t) async {
    await t.pumpWidget(planningTestApp(_gateway([_wishlist, _budget()]), _screen, workspaceR2: false));
    await t.pumpAndSettle();
    await _openCounts(t, 'Counts: All expenses');
    final sheet = find.byKey(const ValueKey('planning-budget-source-sheet'));
    expect(find.descendant(of: sheet, matching: find.text('Wishlist - your gifts and ideas')), findsNothing);
  });

  test('the breakdown is built only from my claimed wishes and my ideas', () {
    final blocks = [
      PlanningBlock.fromJson(_wishlist),
      PlanningBlock.fromJson({
        ..._budget(source: 'wishlist', sourceId: 'wl'),
        'target_minor': null,
      }),
    ];
    final chart = planningBudgetChart(_en, blocks.last, blocks, planCurrency: 'GHS')!;
    expect([for (final s in chart.slices) s.label], ['Boots', 'Perfume']);
    expect([for (final s in chart.slices) s.value], [200.0, 30.0]);
  });

  // Owner 2026-12-08: a Gift budget with one gift and room left showed
  // "Add at least two amounts" under Breakdown while Budget showed the gauge.
  test('one gift and room left in the Gift budget: a breakdown', () {
    final blocks = [
      PlanningBlock.fromJson(wishlistBlockJson(
        items: [wishJson(id: 'w1', text: 'Boots', owner: 'u-b', claimedByMe: true, amount: 30000)],
        gifts: 30000,
      )),
      PlanningBlock.fromJson({
        ..._budget(source: 'wishlist', sourceId: 'wl'),
        'computed': {'spent_minor': 30000, 'other_currencies': [], 'source': 'wishlist', 'source_block_id': 'wl'},
      }),
    ];
    final chart = planningBudgetChart(_en, blocks.last, blocks, planCurrency: 'GHS')!;
    expect([for (final s in chart.slices) s.label], ['Boots', 'Left in budget']);
    expect([for (final s in chart.slices) s.value], [300.0, 200.0]);
  });

  test('a given gift is paid; a planned one is not', () {
    final given = wishlistBlockJson(items: [
      wishJson(id: 'w1', text: 'Boots', owner: 'u-b', claimedByMe: true, amount: 20000, givenAt: '2026-12-05T10:00:00Z'),
    ], ideas: [ideaJson()]);
    final blocks = [
      PlanningBlock.fromJson(given),
      PlanningBlock.fromJson({..._budget(source: 'wishlist', sourceId: 'wl'), 'target_minor': null}),
    ];
    final chart = planningBudgetChart(_en, blocks.last, blocks, planCurrency: 'GHS')!;
    expect([for (final s in chart.slices) s.kind], [PlanningChartSlice.paid, PlanningChartSlice.unpaid]);
  });
}
