import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/circular_documentation_container.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/core/ui/glass/glass_select.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

FakePlanningGateway _gateway() => FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [fakeBlockJson(id: 'x', type: 'expenses')]),
      'save_planning_rich_item': (p) =>
          {...fakeItemJson(id: p['p_id'] as String, text: 'Taxi'), 'amount_minor': 1250, 'currency': 'GHS'},
    });

Future<void> _open(WidgetTester tester, FakePlanningGateway g) async {
  await tester.pumpWidget(planningTestApp(g, _screen));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Add expense'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets("the expense sheet is the app's sheet: header, neutral colour, Done saves, no Save button", (tester) async {
    final g = _gateway();
    await _open(tester, g);
    expect(find.byType(DraggableScrollableSheet), findsOneWidget, reason: 'BottomSheetUtils');
    expect(find.byType(BottomSheetHeader), findsOneWidget);
    final sheet = tester.widget<CircularDocumentationContainer>(find.byType(CircularDocumentationContainer));
    expect(sheet.color, Theme.of(tester.element(find.byType(BottomSheetHeader))).colorScheme.neutral);
    expect(find.widgetWithText(FilledButton, 'Save'), findsNothing);

    await tester.enterText(find.widgetWithText(AppTextFormField, 'What for'), 'Taxi');
    await tester.enterText(find.widgetWithText(AppTextFormField, 'Amount'), '12.50');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheetHeader), findsNothing, reason: 'closed once saved');
    expect(g.callsTo('save_planning_rich_item').single['p_fields']['amount_minor'], 1250);
  });

  testWidgets('Done with something missing keeps the sheet and says what', (tester) async {
    final g = _gateway();
    await _open(tester, g);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheetHeader), findsOneWidget, reason: 'still open');
    expect(find.text('Say what it was for'), findsOneWidget);
    expect(find.text('Enter an amount'), findsOneWidget);
    expect(g.callsTo('save_planning_rich_item'), isEmpty);
  });

  testWidgets('the fields sit close together, and the currency lines up inside the amount field', (tester) async {
    await _open(tester, _gateway());
    final what = find.widgetWithText(AppTextFormField, 'What for');
    final amount = find.widgetWithText(AppTextFormField, 'Amount');
    expect(tester.getTopLeft(amount).dy - tester.getBottomLeft(what).dy, lessThanOrEqualTo(8.0 + 0.5),
        reason: 'Spacing.sm between fields');
    expect(tester.getSize(what).height, lessThan(80), reason: 'compact: no room held for a counter it never shows');
    final box = tester.getRect(find.descendant(of: amount, matching: find.byType(InputDecorator)));
    final currency = find.descendant(of: amount, matching: find.byType(GlassSelect<String>));
    expect(currency, findsOneWidget, reason: 'inside the amount field');
    expect(tester.getCenter(currency).dy, moreOrLessEquals(box.center.dy, epsilon: 1));
  });

  testWidgets('the labels are softened to 60% of the text colour', (tester) async {
    await _open(tester, _gateway());
    final soft = Theme.of(tester.element(find.byType(BottomSheetHeader))).colorScheme.onSurface.withValues(alpha: 0.6);
    for (final label in ['What for', 'Amount']) {
      final text = find.descendant(of: find.widgetWithText(AppTextFormField, label), matching: find.text(label));
      expect(tester.widget<Text>(text).style?.color, soft, reason: label);
    }
  });

  testWidgets('Paid by is a segmented choice, like the checklist and new-plan sheets', (tester) async {
    final g = _gateway();
    await _open(tester, g);
    expect(find.byType(ChoiceChip), findsNothing);
    final picker = find.byType(SegmentedButton<String>);
    expect(picker, findsOneWidget);
    expect(find.descendant(of: picker, matching: find.text('Me')), findsOneWidget);
    expect(find.descendant(of: picker, matching: find.text('Kofi')), findsOneWidget);
    expect(tester.widget<SegmentedButton<String>>(picker).selected, {'u-a'}, reason: 'me by default');

    // The fields sit on cards now (2026-12-06): Paid by may be below the fold.
    await tester.ensureVisible(find.descendant(of: picker, matching: find.text('Kofi')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: picker, matching: find.text('Kofi')));
    await tester.pump();
    await tester.enterText(find.widgetWithText(AppTextFormField, 'What for'), 'Taxi');
    await tester.enterText(find.widgetWithText(AppTextFormField, 'Amount'), '12.50');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(g.callsTo('save_planning_rich_item').single['p_fields']['paid_by'], 'u-b');
  });

  testWidgets('What for and Amount on one flat card, the due date and repeat on another, Paid by on a third (owner 2026-12-06)',
      (tester) async {
    await _open(tester, _gateway());
    final sheet = find.byType(BottomSheet);
    final cards = find.descendant(of: sheet, matching: find.byType(CardInkWell));
    expect(cards, findsNWidgets(3));
    Finder on(int i, Finder f) => find.descendant(of: cards.at(i), matching: f);
    expect(on(0, find.widgetWithText(AppTextFormField, 'What for')), findsOneWidget);
    expect(on(0, find.widgetWithText(AppTextFormField, 'Amount')), findsOneWidget);
    expect(on(1, find.text('No due date')), findsOneWidget);
    expect(on(1, find.text('Repeats every month')), findsOneWidget);
    expect(on(2, find.text('Paid by')), findsOneWidget);
    expect(on(2, find.byType(SegmentedButton<String>)), findsOneWidget);
    for (final c in tester.widgetList<CardInkWell>(cards)) {
      expect(c.elevation, 0, reason: 'flat');
    }
    // Room before Paid by.
    // One gap between all three.
    final gap1 = tester.getTopLeft(cards.at(1)).dy - tester.getBottomLeft(cards.at(0)).dy;
    final gap2 = tester.getTopLeft(cards.at(2)).dy - tester.getBottomLeft(cards.at(1)).dy;
    expect(gap2, moreOrLessEquals(gap1, epsilon: 0.5));
  });

  testWidgets('with the keyboard up the fields still scroll into view (owner 2026-12-06)', (tester) async {
    await _open(tester, _gateway());
    // A keyboard over the lower part of the screen.
    tester.view.viewInsets = FakeViewPadding(bottom: tester.view.physicalSize.height * 0.45);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    final scroll = find.descendant(of: find.byType(BottomSheet), matching: find.byType(Scrollable)).first;
    expect(tester.state<ScrollableState>(scroll).position.maxScrollExtent, greaterThan(0));
    // Paid by can be brought up above the keyboard.
    final paidBy = find.byType(SegmentedButton<String>);
    await tester.ensureVisible(paidBy);
    await tester.pumpAndSettle();
    final keyboardTop = tester.view.physicalSize.height / tester.view.devicePixelRatio * 0.55;
    expect(tester.getBottomLeft(paidBy).dy, lessThanOrEqualTo(keyboardTop + 1));
  });

  testWidgets('Paid by is centred; a divider between the due date and its repeat', (tester) async {
    await _open(tester, _gateway());
    final label = tester.widget<Text>(find.text('Paid by').last);
    expect(label.textAlign, TextAlign.center);
    final card = find.ancestor(of: find.text('Repeats every month'), matching: find.byType(CardInkWell));
    final divider = find.descendant(of: card, matching: find.byType(AppDivider));
    expect(divider, findsOneWidget);
    expect(tester.getTopLeft(divider).dy, greaterThan(tester.getBottomLeft(find.text('No due date')).dy - 1));
    expect(tester.getBottomLeft(divider).dy, lessThan(tester.getTopLeft(find.text('Repeats every month')).dy));
  });
}
