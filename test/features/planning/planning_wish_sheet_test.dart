// Planning workspace Round 2, Task 9: the wish and idea sheets.
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'planning_wishlist_model_test.dart' show wishJson, wishlistBlockJson, ideaJson;
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

FakePlanningGateway _gateway() => FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(seedKey: 'wishlist', blocks: [
            wishlistBlockJson(items: [wishJson(id: 'w1', text: 'Necklace', owner: 'u-a')], ideas: [ideaJson()]),
          ]),
      'save_planning_wish': (p) => wishJson(
          id: p['p_id'] as String, text: (p['p_fields'] as Map)['text'] as String, owner: 'u-a'),
      'save_planning_wish_idea': (p) => ideaJson(id: p['p_id'] as String, text: (p['p_fields'] as Map)['text'] as String),
      'delete_planning_wish': (_) => {'deleted': true},
      'get_planning_entry_computed': (_) => [],
    });

bool _inField() =>
    FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<EditableText>() != null;

Finder _field(String label) => find.widgetWithText(AppTextFormField, label);

Future<void> _tapVisible(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<FakePlanningGateway> _openAddWish(WidgetTester tester) async {
  final g = _gateway();
  await tester.pumpWidget(planningTestApp(g, _screen));
  await tester.pumpAndSettle();
  await _tapVisible(tester, find.text('Add a wish'));
  return g;
}

void main() {
  testWidgets('Save sends every field to save_planning_wish', (tester) async {
    final g = await _openAddWish(tester);
    expect(find.widgetWithText(BottomSheetHeader, 'Add a wish'), findsOneWidget);
    await tester.enterText(_field('Name'), '  Headphones ');
    await tester.enterText(_field('Link (optional)'), 'shop.example/h');
    await tester.enterText(_field('Price (optional)'), '12.50');
    await tester.enterText(_field('Size, colour or notes'), 'Black');
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final p = g.callsTo('save_planning_wish').single;
    expect(p['p_block_id'], 'wl');
    expect(p['p_version'], isNull);
    // Exactly the keys save_planning_wish accepts (its whitelist; pinned on
    // the server by planning_wish_final_contracts.sql): no 'currency' — a
    // price is in the plan's currency, stamped by the server.
    expect(p['p_fields'], {
      'text': 'Headphones',
      'url': 'https://shop.example/h',
      'amount_minor': 1250,
      'notes': 'Black',
      'important': true,
    });
    expect(find.byType(BottomSheet), findsNothing, reason: 'closed once saved');
  });

  testWidgets('an empty name says so and saves nothing', (tester) async {
    final g = await _openAddWish(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Name the wish'), findsOneWidget);
    expect(g.callsTo('save_planning_wish'), isEmpty);
  });

  testWidgets('a bad link says so and saves nothing', (tester) async {
    final g = await _openAddWish(tester);
    await tester.enterText(_field('Name'), 'Hat');
    await tester.enterText(_field('Link (optional)'), 'not a link');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a web address, like airbnb.com/rooms/1'), findsOneWidget);
    expect(g.callsTo('save_planning_wish'), isEmpty);
  });

  testWidgets('a refusal keeps the sheet open with the message', (tester) async {
    final g = await _openAddWish(tester);
    g.handlers['save_planning_wish'] = (_) => throw Exception('offline');
    await tester.enterText(_field('Name'), 'Hat');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.widgetWithText(BottomSheetHeader, 'Add a wish'), findsOneWidget);
  });

  testWidgets('the idea sheet: titled for Kofi, no Most wanted, saves an idea', (tester) async {
    final g = _gateway();
    await tester.pumpWidget(planningTestApp(g, _screen));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Add an idea'));
    expect(find.widgetWithText(BottomSheetHeader, 'Add an idea for Kofi'), findsOneWidget);
    expect(find.text('Most wanted'), findsNothing);
    await tester.enterText(_field('Name'), 'Candle');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final p = g.callsTo('save_planning_wish_idea').single;
    expect(p['p_fields'], {'text': 'Candle', 'url': null, 'amount_minor': null, 'notes': null});
  });

  testWidgets('a priced idea sends only the keys save_planning_wish_idea accepts', (tester) async {
    final g = _gateway();
    await tester.pumpWidget(planningTestApp(g, _screen));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Add an idea'));
    await tester.enterText(_field('Name'), 'Candle');
    await tester.enterText(_field('Price (optional)'), '30');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(g.callsTo('save_planning_wish_idea').single['p_fields'],
        {'text': 'Candle', 'url': null, 'amount_minor': 3000, 'notes': null});
  });

  testWidgets('Edit wish fills the fields and sends the version', (tester) async {
    final g = _gateway();
    await tester.pumpWidget(planningTestApp(g, _screen));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byTooltip('Wish options'));
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(BottomSheetHeader, 'Edit wish'), findsOneWidget);
    expect(find.widgetWithText(AppTextFormField, 'Necklace'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final p = g.callsTo('save_planning_wish').single;
    expect(p['p_id'], 'w1');
    expect(p['p_version'], 1);
    expect((p['p_fields'] as Map)['amount_minor'], 5000);
  });

  testWidgets('Remove asks first, then deletes', (tester) async {
    final g = _gateway();
    await tester.pumpWidget(planningTestApp(g, _screen));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byTooltip('Wish options'));
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Remove this wish?'), findsOneWidget);
    expect(g.callsTo('delete_planning_wish'), isEmpty);
    await tester.tap(find.text('Remove').last);
    await tester.pumpAndSettle();
    expect(g.callsTo('delete_planning_wish').single, {'p_id': 'w1'});
    expect(find.text('Necklace'), findsNothing);
  });

  testWidgets('a tap outside the fields puts the keyboard away', (tester) async {
    await _openAddWish(tester);
    await tester.tap(_field('Name'));
    await tester.pumpAndSettle();
    expect(_inField(), isTrue);
    await tester.tap(find.text('Most wanted'));
    await tester.pumpAndSettle();
    expect(_inField(), isFalse);
  });

  testWidgets('200% text: no overflow, Save visible', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _openAddWish(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Save').hitTestable(), findsOneWidget);
  });
}
