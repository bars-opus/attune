import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/ui/glass/glass_select.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/charts/arc_gauge.dart';
import 'package:attune/core/widgets/circular_documentation_container.dart';
import 'package:attune/features/planning/domain/planning_money.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';
import '../../helpers/tap_in_reach.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> _budget({int? target, int spent = 3000, String currency = 'GHS', List<Map<String, dynamic>> others = const []}) => {
      ...fakeBlockJson(id: 'bud', type: 'budget', payload: {'title': 'Budget'}),
      'target_minor': target,
      'target_currency': currency,
      'computed': {'spent_minor': spent, 'other_currencies': others},
    };

FakePlanningGateway _gateway({int? target, int spent = 3000, List<Map<String, dynamic>> others = const []}) =>
    FakePlanningGateway({
      'get_planning_entry': (_) =>
          fakeEntryDetailJson(blocks: [_budget(target: target, spent: spent, others: others)]),
    });

/// Picks [c] in the Budget field's currency select.
Future<void> _pickCurrency(WidgetTester tester, String c) async {
  final select = find.descendant(
      of: find.widgetWithText(AppTextFormField, 'Budget'), matching: find.byType(GlassSelect<String>));
  tester.widget<GlassSelect<String>>(select).onChanged!(c);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets("Set budget opens the app's sheet: header, neutral colour, Done saves", (tester) async {
    final g = _gateway();
    g.handlers['update_planning_block_target'] = (p) => _budget(target: p['p_target_minor'] as int);
    await tester.pumpWidget(planningTestApp(g, _screen));
    await tester.pumpAndSettle();
    await tapInReach(tester, find.text('Set budget'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(DraggableScrollableSheet), findsOneWidget, reason: 'BottomSheetUtils');
    expect(find.widgetWithText(BottomSheetHeader, 'Set budget'), findsOneWidget);
    final sheet = tester.widget<CircularDocumentationContainer>(find.byType(CircularDocumentationContainer));
    expect(sheet.color, Theme.of(tester.element(find.byType(BottomSheetHeader))).colorScheme.neutral);

    await tester.enterText(find.widgetWithText(AppTextFormField, 'Budget'), '250');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheetHeader), findsNothing, reason: 'closed once saved');
    expect(g.callsTo('update_planning_block_target').single['p_target_minor'], 25000);
  });

  testWidgets('Done with no amount, or one it cannot read, keeps the sheet and says why', (tester) async {
    final g = _gateway();
    await tester.pumpWidget(planningTestApp(g, _screen));
    await tester.pumpAndSettle();
    await tapInReach(tester, find.text('Set budget'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheetHeader), findsOneWidget);
    expect(find.text('Enter an amount like 500'), findsOneWidget);
    await tester.enterText(find.widgetWithText(AppTextFormField, 'Budget'), '1.2.3');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheetHeader), findsOneWidget);
    expect(g.callsTo('update_planning_block_target'), isEmpty);
  });

  ArcGaugePainter gauge(WidgetTester tester) => tester
      .widget<CustomPaint>(find.descendant(of: find.byType(ArcGauge), matching: find.byType(CustomPaint)).first)
      .painter! as ArcGaugePainter;

  testWidgets('a set budget shows as a gauge: what is left in the middle, the track a light shade of the fill',
      (tester) async {
    await tester.pumpWidget(planningTestApp(_gateway(target: 10000), _screen));
    await tester.pumpAndSettle();
    final scheme = Theme.of(tester.element(find.byType(ArcGauge))).colorScheme;
    expect(find.byType(LinearProgressIndicator), findsNothing, reason: 'the gauge replaces the bar');
    expect(find.text('${formatPlanningMoney(7000, 'GHS')} left'), findsOneWidget);
    expect(find.text('of ${formatPlanningMoney(10000, 'GHS')}'), findsOneWidget);
    expect(gauge(tester).value, moreOrLessEquals(0.3));
    expect(gauge(tester).fill, scheme.primary);
    expect(gauge(tester).track, scheme.primary.withValues(alpha: 0.18));
  });

  testWidgets('over budget, the gauge is full and in the error colour', (tester) async {
    await tester.pumpWidget(planningTestApp(_gateway(target: 2000, spent: 3000), _screen));
    await tester.pumpAndSettle();
    final scheme = Theme.of(tester.element(find.byType(ArcGauge))).colorScheme;
    expect(find.text('${formatPlanningMoney(1000, 'GHS')} over budget'), findsOneWidget);
    expect(gauge(tester).value, 1);
    expect(gauge(tester).fill, scheme.error);
    expect(gauge(tester).track, scheme.error.withValues(alpha: 0.18));
  });

  testWidgets('with no budget set there is no gauge, just what is spent', (tester) async {
    await tester.pumpWidget(planningTestApp(_gateway(), _screen));
    await tester.pumpAndSettle();
    expect(find.byType(ArcGauge), findsNothing);
    expect(find.textContaining('No budget set'), findsOneWidget);
  });

  // The budget's currency is changeable, as an expense's (owner 2026-12-07).
  testWidgets('the currency can change, and is what saves', (tester) async {
    final g = _gateway();
    g.handlers['update_planning_block_target'] =
        (p) => _budget(target: p['p_target_minor'] as int, currency: p['p_currency'] as String);
    await tester.pumpWidget(planningTestApp(g, _screen));
    await tester.pumpAndSettle();
    await tapInReach(tester, find.text('Set budget'));
    await tester.pumpAndSettle();
    final select = find.descendant(
        of: find.widgetWithText(AppTextFormField, 'Budget'), matching: find.byType(GlassSelect<String>));
    expect(tester.widget<GlassSelect<String>>(select).value, 'GHS', reason: "starts on the budget's own");
    await _pickCurrency(tester, 'USD');
    await tester.enterText(find.widgetWithText(AppTextFormField, 'Budget'), '250');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final call = g.callsTo('update_planning_block_target').single;
    expect(call['p_currency'], 'USD');
    expect(call['p_target_minor'], 25000);
  });

  testWidgets('switching away from what is counted says what will be left out', (tester) async {
    final g = _gateway(spent: 3000, others: [
      {'currency': 'USD', 'minor': 1500},
    ]);
    await tester.pumpWidget(planningTestApp(g, _screen));
    await tester.pumpAndSettle();
    await tapInReach(tester, find.text('Set budget'));
    await tester.pumpAndSettle();
    expect(find.textContaining('will count'), findsNothing, reason: 'no hint before a switch');
    await _pickCurrency(tester, 'USD');
    expect(
      find.text("Only USD amounts will count. ${formatPlanningMoney(3000, 'GHS')} won't."),
      findsOneWidget,
      reason: 'the USD already spent counts; the GHS is named',
    );
    await _pickCurrency(tester, 'GHS');
    expect(find.textContaining('will count'), findsNothing, reason: 'back on its own: no hint');
  });

  testWidgets('nothing counted yet: a switch needs no hint', (tester) async {
    await tester.pumpWidget(planningTestApp(_gateway(spent: 0), _screen));
    await tester.pumpAndSettle();
    await tapInReach(tester, find.text('Set budget'));
    await tester.pumpAndSettle();
    await _pickCurrency(tester, 'EUR');
    expect(find.textContaining('will count'), findsNothing);
  });
}
