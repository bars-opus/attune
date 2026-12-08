// The countdown and its date are one item (owner 2026-12-06): tap the
// countdown and the date choices open — the plan's dates, a single date,
// or a start and an end. With no date it shows empty, with Pick a date.
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/buttons/pill_text_button.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/countdown_block_view.dart';
import 'package:attune/features/planning/presentation/widgets/countdown_panel.dart';
import 'dart:ui' show SemanticsAction;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
final _clock = DateTime(2027, 3, 10, 10);

Map<String, dynamic> _countdown({String? target, String? linked, String? start, String? end}) => {
  ...fakeBlockJson(
    id: 'cd',
    type: 'countdown',
    payload: {'title': 'Until Lisbon', if (linked != null) 'date_block_id': linked},
    dateStart: start,
    dateEnd: end,
  ),
  'created_at': '2027-03-01T09:00:00Z',
  'computed': {'target_date': target, 'date_block_id': linked},
};

final _trip = fakeBlockJson(id: 'd1', type: 'date', payload: {'title': 'Trip dates'}, dateStart: '2027-03-20');
final _bookBy = fakeBlockJson(id: 'd2', type: 'date', payload: {'title': 'Book by'}, dateStart: '2027-03-15');

Future<FakePlanningGateway> _pump(WidgetTester t, List<Map<String, dynamic>> blocks) async {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  final g = FakePlanningGateway({
    'get_planning_entry': (_) => fakeEntryDetailJson(seedKey: 'next_visit', blocks: blocks),
    'update_planning_block': (p) => _countdown(target: '2027-03-20'),
  });
  await t.pumpWidget(planningTestApp(g, _screen, overrides: [planningClockProvider.overrideWithValue(() => _clock)]));
  await t.pumpAndSettle();
  return g;
}

Finder get _panel => find.byType(PlanningCountdownPanel);
Finder _inPanel(Finder f) => find.descendant(of: _panel, matching: f);

Future<void> _tapPanel(WidgetTester t) async {
  await t.ensureVisible(_panel);
  await t.pumpAndSettle();
  await t.tap(find.byKey(const ValueKey('countdown-panel-box')));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('no date: the panel shows empty, with Pick a date', (t) async {
    await _pump(t, [_countdown()]);
    expect(_panel, findsOneWidget);
    expect(_inPanel(find.text('Until Lisbon')), findsOneWidget);
    expect(_inPanel(find.text('No date yet')), findsOneWidget);
    expect(_inPanel(find.text('Pick a date')), findsOneWidget);
    expect(find.text('Add a date to this plan and the countdown starts.'), findsNothing);
  });

  testWidgets('no date: Pick a date opens the date choices', (t) async {
    await _pump(t, [_countdown()]);
    await t.ensureVisible(_inPanel(find.text('Pick a date')));
    await t.tap(_inPanel(find.text('Pick a date')));
    await t.pumpAndSettle();
    expect(find.text('A single date'), findsOneWidget);
    expect(find.text('A start and an end date'), findsOneWidget);
  });

  testWidgets('tapping the countdown lists the plan\'s dates and both choices', (t) async {
    await _pump(t, [_trip, _bookBy, _countdown(target: '2027-03-20', linked: 'd1')]);
    await _tapPanel(t);
    for (final label in ['Trip dates', 'Book by', 'A single date', 'A start and an end date']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('one Date block in the plan: tapping still opens the choices', (t) async {
    await _pump(t, [_trip, _countdown(target: '2027-03-20', linked: 'd1')]);
    await _tapPanel(t);
    expect(find.text('A single date'), findsOneWidget);
  });

  testWidgets('choosing a plan date links it and clears its own date', (t) async {
    final g = await _pump(t, [_trip, _bookBy, _countdown(target: '2027-03-20', linked: 'd1')]);
    await _tapPanel(t);
    await t.tap(find.text('Book by'));
    await t.pumpAndSettle();
    final call = g.callsTo('update_planning_block').single;
    expect((call['p_payload'] as Map)['date_block_id'], 'd2');
    expect((call['p_date_start'], call['p_date_end']), (null, null));
  });

  testWidgets('A single date: the wheel; closing it saves the countdown\'s own date', (t) async {
    final g = await _pump(t, [_countdown()]);
    await _tapPanel(t);
    await t.tap(find.text('A single date'));
    await t.pumpAndSettle();
    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    Navigator.of(t.element(find.byType(CupertinoDatePicker))).pop();
    await t.pumpAndSettle();
    final call = g.callsTo('update_planning_block').single;
    expect(call['p_id'], 'cd');
    expect(call['p_date_start'], '2027-03-10');
    expect(call['p_payload'], {'title': 'Until Lisbon'}, reason: 'no Date block followed; the title kept');
  });

  testWidgets('turning the wheel moves the countdown live behind the sheet; only closing saves (owner 2026-12-06)', (t) async {
    final g = await _pump(t, [_countdown()]);
    await _tapPanel(t);
    await t.tap(find.text('A single date'));
    await t.pumpAndSettle();
    final wheel = t.widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker));
    wheel.onDateTimeChanged(DateTime(2027, 3, 15));
    await t.pump();
    expect(_inPanel(find.text('5 days to go')), findsOneWidget);
    expect(t.widget<PlanningCountdownLinesBar>(find.byType(PlanningCountdownLinesBar)).total, 14);
    wheel.onDateTimeChanged(DateTime(2027, 3, 20));
    await t.pump();
    expect(_inPanel(find.text('10 days to go')), findsOneWidget);
    expect(t.widget<PlanningCountdownLinesBar>(find.byType(PlanningCountdownLinesBar)).total, 19);
    expect(g.callsTo('update_planning_block'), isEmpty, reason: 'a preview, not saved');
    Navigator.of(t.element(find.byType(CupertinoDatePicker))).pop();
    await t.pumpAndSettle();
    expect(g.callsTo('update_planning_block').single['p_date_start'], '2027-03-20');
  });

  testWidgets('turning the wheel, then the save failing: the countdown goes back', (t) async {
    final g = await _pump(t, [_countdown(target: '2027-03-20', start: '2027-03-20')]);
    g.handlers['update_planning_block'] = (_) => throw Exception('offline');
    await _tapPanel(t);
    await t.tap(find.text('A single date'));
    await t.pumpAndSettle();
    t.widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker)).onDateTimeChanged(DateTime(2027, 3, 15));
    await t.pump();
    expect(_inPanel(find.text('5 days to go')), findsOneWidget);
    Navigator.of(t.element(find.byType(CupertinoDatePicker))).pop();
    await t.pumpAndSettle();
    expect(_inPanel(find.text('10 days to go')), findsOneWidget);
  });

  testWidgets('its own date: counting, the date on the heading line', (t) async {
    await _pump(t, [_countdown(target: '2027-03-20', start: '2027-03-20')]);
    expect(_inPanel(find.text('10 days to go')), findsOneWidget);
    expect(
      find.descendant(of: find.byType(CountdownBlockView), matching: find.text('Saturday, March 20, 2027')),
      findsOneWidget,
    );
  });

  testWidgets('its own start and end: Together now, Day 3 of 5', (t) async {
    await _pump(t, [_countdown(target: '2027-03-08', start: '2027-03-08', end: '2027-03-12')]);
    expect(_inPanel(find.text('Together now')), findsOneWidget);
    expect(_inPanel(find.text('Day 3 of 5')), findsOneWidget);
  });

  testWidgets('the countdown is one button for screen readers', (t) async {
    final s = t.ensureSemantics();
    await _pump(t, [_countdown(target: '2027-03-20', start: '2027-03-20')]);
    final node = t.getSemantics(find.byKey(const ValueKey('countdown-panel-box')));
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    s.dispose();
  });

  testWidgets('Pick a date: an InfoRowWidget in the panel, not a button', (t) async {
    await _pump(t, [_countdown()]);
    expect(_inPanel(find.byType(AppButton)), findsNothing);
    expect(_inPanel(find.widgetWithText(InfoRowWidget, 'Pick a date')), findsOneWidget);
    expect(_inPanel(find.byIcon(Icons.event_rounded)), findsNothing, reason: 'no icon');
  });

  testWidgets('the date choices: a short sheet, every choice on one flat card, no Done, gaps above and below', (t) async {
    // Two dates, so it lists them (one When is set in the countdown itself).
    await _pump(t, [_trip, _bookBy, _countdown(target: '2027-03-20', linked: 'd1')]);
    await _tapPanel(t);
    final sheet = find.byKey(const ValueKey('planning-block-picker-sheet'));
    final cards = find.descendant(of: sheet, matching: find.byType(CardInkWell));
    expect(cards, findsOneWidget);
    for (final label in ['Trip dates', 'Book by', 'A single date', 'A start and an end date']) {
      expect(find.descendant(of: cards, matching: find.text(label)), findsOneWidget, reason: label);
    }
    final c = t.widget<CardInkWell>(cards);
    // Recent's vertical padding (owner 2026-12-06).
    expect(c.elevation, 0, reason: 'flat (owner 2026-12-06)');
    // Choosing closes it: no Done.
    expect(find.descendant(of: sheet, matching: find.byType(PillTextButton)), findsNothing);
    expect(find.descendant(of: sheet, matching: find.text('Done')), findsNothing);
    expect((c.padding! as EdgeInsets).top, Spacing.lg);
    expect((c.padding! as EdgeInsets).bottom, Spacing.lg);
    final screen = t.view.physicalSize.height / t.view.devicePixelRatio;
    expect(t.getSize(find.byType(DraggableScrollableSheet)).height, lessThan(screen * 0.6), reason: 'short');
    final header = t.getRect(find.descendant(of: sheet, matching: find.byType(BottomSheetHeader)));
    final card = t.getRect(cards);
    expect(card.top - header.bottom, greaterThanOrEqualTo(8));
    final sheetRect = t.getRect(find.byType(DraggableScrollableSheet));
    expect(sheetRect.bottom - card.bottom, greaterThanOrEqualTo(8));
  });
}
