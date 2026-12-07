import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/budget_block_view.dart';
import 'package:attune/features/planning/presentation/widgets/checklist_block_view.dart';
import 'package:attune/features/planning/presentation/widgets/expenses_block_view.dart';
import 'package:attune/features/planning/presentation/widgets/progress_block_view.dart';
import 'package:attune/features/planning/presentation/widgets/table_block_view.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

FakePlanningGateway _gateway(Map<String, dynamic> block) => FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [block]),
    });

void main() {
  testWidgets('the table menu sits in its heading row, so the grid gets the full width', (tester) async {
    await tester.pumpWidget(planningTestApp(
        _gateway(fakeBlockJson(id: 't', type: 'table', payload: {
          'title': 'Itinerary',
          'columns': [
            {'key': 'c0', 'label': 'Day', 'type': 'text'},
          ],
        })),
        _screen));
    await tester.pumpAndSettle();
    final menu = find.byTooltip('Options for Itinerary');
    expect(find.descendant(of: find.byType(TableBlockView), matching: menu), findsOneWidget);
    final grid = find.byKey(const ValueKey('planning-table-grid'));
    expect(tester.getTopLeft(grid).dy, greaterThanOrEqualTo(tester.getBottomLeft(menu).dy), reason: 'menu above the grid');
    expect(tester.getTopRight(grid).dx, greaterThan(tester.getTopLeft(menu).dx), reason: 'grid runs under the menu');
  });

  testWidgets('the checklist menu sits in its heading row, so the items get the full width', (tester) async {
    await tester.pumpWidget(planningTestApp(_gateway(fakeBlockJson(id: 'c', payload: {'title': 'Packing'})), _screen));
    await tester.pumpAndSettle();
    final menu = find.byTooltip('Options for Packing');
    expect(find.descendant(of: find.byType(ChecklistBlockView), matching: menu), findsOneWidget);
    final add = find.widgetWithText(TextField, 'Add item');
    expect(tester.getTopRight(add).dx, greaterThan(tester.getTopLeft(menu).dx), reason: 'items run under the menu');
  });

  // Owner 2026-12-07: the app's field, with a border thick enough to see.
  testWidgets('Add item is the app field with a visible 1.5 border', (tester) async {
    await tester.pumpWidget(planningTestApp(_gateway(fakeBlockJson(id: 'c', payload: {'title': 'Packing'})), _screen));
    await tester.pumpAndSettle();
    final app = find.ancestor(of: find.widgetWithText(TextField, 'Add item'), matching: find.byType(AppTextFormField));
    expect(app, findsOneWidget);
    final field = tester.widget<TextField>(find.widgetWithText(TextField, 'Add item'));
    final border = field.decoration!.enabledBorder! as OutlineInputBorder;
    expect(border.borderSide.width, 1.5);
    expect(border.borderRadius, BorderRadiusTokens.mdAll, reason: "the items' corners");
  });

  testWidgets('the progress menu sits in its heading row, and the goal spans its card (owner 2026-12-06)', (tester) async {
    await tester.pumpWidget(planningTestApp(
        _gateway({
          ...fakeBlockJson(id: 'p', type: 'progress', payload: {'title': 'Savings', 'mode': 'numeric', 'unit': 'count'}),
          'target_minor': 10,
          'computed': {'mode': 'numeric', 'current': 4},
        }),
        _screen));
    await tester.pumpAndSettle();
    final menu = find.byTooltip('Options for Savings');
    expect(find.descendant(of: find.byType(ProgressBlockView), matching: menu), findsOneWidget);
    final card = find.ancestor(of: find.byType(ProgressBlockView), matching: find.byType(CardInkWell)).first;
    final body = find.byType(ProgressBlockView);
    // The card's own padding each side, no more.
    expect(tester.getTopLeft(body).dx - tester.getTopLeft(card).dx, lessThanOrEqualTo(Spacing.lg + 1));
    expect(tester.getTopRight(card).dx - tester.getTopRight(body).dx, lessThanOrEqualTo(Spacing.lg + 1));
  });

  testWidgets('a checklist spans its card, as the progress does (owner 2026-12-06)', (tester) async {
    await tester.pumpWidget(planningTestApp(_gateway(fakeBlockJson(id: 'c', payload: {'title': 'Packing'})), _screen));
    await tester.pumpAndSettle();
    final card = find.ancestor(of: find.byType(ChecklistBlockView), matching: find.byType(CardInkWell)).first;
    final body = find.byType(ChecklistBlockView);
    expect(tester.getTopLeft(body).dx - tester.getTopLeft(card).dx, lessThanOrEqualTo(Spacing.lg + 1));
    expect(tester.getTopRight(card).dx - tester.getTopRight(body).dx, lessThanOrEqualTo(Spacing.lg + 1));
  });

  // Expenses and a budget too: the menu beside the title, the body across
  // the card (owner 2026-12-06).
  for (final (type, title, view, extra) in [
    ('expenses', 'Trip costs', ExpensesBlockView, <String, dynamic>{}),
    (
      'budget',
      'Trip budget',
      BudgetBlockView,
      <String, dynamic>{
        'target_minor': null,
        'target_currency': 'GHS',
        'computed': {'spent_minor': 0, 'other_currencies': [], 'source': 'all', 'source_block_id': null},
      },
    ),
  ]) {
    testWidgets('$type: menu beside its title, and it spans its card', (tester) async {
      await tester.pumpWidget(planningTestApp(
          _gateway({...fakeBlockJson(id: 'x', type: type, payload: {'title': title}), ...extra}), _screen));
      await tester.pumpAndSettle();
      final body = find.byType(view);
      final menu = find.byTooltip('Options for $title');
      expect(find.descendant(of: body, matching: menu), findsOneWidget, reason: 'in its heading row');
      final card = find.ancestor(of: body, matching: find.byType(CardInkWell)).first;
      expect(tester.getTopLeft(body).dx - tester.getTopLeft(card).dx, lessThanOrEqualTo(Spacing.lg + 1));
      expect(tester.getTopRight(card).dx - tester.getTopRight(body).dx, lessThanOrEqualTo(Spacing.lg + 1));
    });
  }
}
