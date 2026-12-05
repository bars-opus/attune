// Planning workspace Round 3, Task 6: Aisle and Price in the item details
// sheet, only for a shopping list with Round 3 on.
import 'package:attune/core/ui/glass/glass.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

FakePlanningGateway _gateway({bool groceries = true, int? price}) {
  final g = FakePlanningGateway({
    'get_planning_entry':
        (_) => fakeEntryDetailJson(
          blocks: [
            {
              ...fakeBlockJson(
                id: 'gl',
                payload: {
                  'title': 'Shopping list',
                  if (groceries) 'mode': 'groceries',
                },
                items: [
                  {
                    ...fakeItemJson(id: 'i1', text: 'Bananas'),
                    'amount_minor': price,
                    'currency': price == null ? null : 'GHS',
                  },
                ],
              ),
              'aisle_memory': <String, String>{},
              'shop_trip': null,
            },
          ],
        ),
  });
  g.handlers['update_planning_block_item'] =
      (p) => fakeItemJson(id: 'i1', text: 'Bananas', version: 2);
  return g;
}

Finder _inSheet(Finder f) =>
    find.descendant(of: find.byType(BottomSheet), matching: f);

Future<void> _open(WidgetTester tester, FakePlanningGateway g) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(planningTestApp(g, _screen));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Bananas'));
  await tester.pumpAndSettle();
}

Future<void> _pick(
  WidgetTester tester,
  String selectLabel,
  String choice,
) async {
  final select = find.ancestor(
    of: find.text(selectLabel),
    matching: find.byWidgetPredicate((w) => w is GlassSelect),
  );
  await tester.ensureVisible(select.first);
  await tester.pumpAndSettle();
  await tester.tap(select.first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(choice).last);
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(_inSheet(find.text('Save')));
  await tester.pumpAndSettle();
}

Finder _price() => find.ancestor(
  of: find.textContaining('Price'),
  matching: find.byType(AppTextFormField),
);

void main() {
  testWidgets(
    'a shopping list item has Aisle (preselected) instead of Section',
    (tester) async {
      await _open(tester, _gateway());
      expect(_inSheet(find.text('Section (optional)')), findsNothing);
      expect(_inSheet(find.text('Aisle')), findsOneWidget);
      final select = find.ancestor(
        of: find.text('Aisle'),
        matching: find.byWidgetPredicate((w) => w is GlassSelect<String>),
      );
      expect(tester.widget<GlassSelect<String>>(select.first).value, 'Produce');
    },
  );

  testWidgets('choosing an aisle saves it as the section', (tester) async {
    final g = _gateway();
    await _open(tester, g);
    await _pick(tester, 'Aisle', 'Dairy');
    await _save(tester);
    expect(
      g.callsTo('update_planning_block_item').single['p_section'],
      'Dairy',
    );
  });

  testWidgets('price 1.50 saves price_minor 150', (tester) async {
    final g = _gateway();
    await _open(tester, g);
    await tester.ensureVisible(_price().first);
    await tester.enterText(_price().first, '1.50');
    await _save(tester);
    expect(
      (g.callsTo('update_planning_block_item').single['p_details']
          as Map)['price_minor'],
      150,
    );
  });

  testWidgets(
    'clearing the price sends null; an untouched price sends nothing',
    (tester) async {
      final g = _gateway(price: 250);
      await _open(tester, g);
      await tester.ensureVisible(_price().first);
      await tester.enterText(_price().first, '');
      await _save(tester);
      final details =
          g.callsTo('update_planning_block_item').single['p_details'] as Map;
      expect(details.containsKey('price_minor'), isTrue);
      expect(details['price_minor'], isNull);
    },
  );

  testWidgets('an untouched price is not sent', (tester) async {
    final g = _gateway(price: 250);
    await _open(tester, g);
    await _save(tester);
    final details =
        g.callsTo('update_planning_block_item').single['p_details'] as Map;
    expect(details.containsKey('price_minor'), isFalse);
  });

  testWidgets('a bad price says so and does not save', (tester) async {
    final g = _gateway();
    await _open(tester, g);
    await tester.ensureVisible(_price().first);
    await tester.enterText(_price().first, 'abc');
    await _save(tester);
    expect(find.text('Type a price'), findsOneWidget);
    expect(g.callsTo('update_planning_block_item'), isEmpty);
  });

  testWidgets('with a unit the price is per unit', (tester) async {
    await _open(tester, _gateway());
    expect(_inSheet(find.text('Price each')), findsOneWidget);
    await _pick(tester, 'Unit', 'kg');
    expect(_inSheet(find.text('Price per kg')), findsOneWidget);
  });

  testWidgets('a plain checklist keeps Section and has no Price', (
    tester,
  ) async {
    final g = _gateway(groceries: false, price: 250);
    await _open(tester, g);
    expect(_inSheet(find.text('Section (optional)')), findsOneWidget);
    expect(_inSheet(find.text('Aisle')), findsNothing);
    expect(_inSheet(find.textContaining('Price')), findsNothing);
    await _save(tester);
    final details =
        g.callsTo('update_planning_block_item').single['p_details'] as Map;
    expect(
      details.containsKey('price_minor'),
      isFalse,
      reason: 'a hidden price is kept, never cleared',
    );
  });

  testWidgets('200% text, groceries sheet: no overflow, Save visible', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(tester, _gateway(price: 123456));
    expect(tester.takeException(), isNull);
    expect(_inSheet(find.text('Save')).hitTestable(), findsOneWidget);
  });

  testWidgets('tapping a blank part of the sheet puts the keyboard away', (
    tester,
  ) async {
    await _open(tester, _gateway());
    await tester.ensureVisible(_price().first);
    await tester.tap(_price().first);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.text("Who's on it"));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
