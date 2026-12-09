// A template's countdown and its When are one thing (owner 2026-12-07): a
// countdown with no date of its own stands in for the Date block it follows,
// so that Date is not shown again as a block of its own, and the countdown
// sets it.
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_countdown.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/countdown_panel.dart';
import 'package:attune/features/planning/presentation/widgets/date_block_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
final _clock = DateTime(2027, 3, 10, 10);

Map<String, dynamic> _countdown({String? target, String? linked, String? start}) => {
  ...fakeBlockJson(id: 'cd', type: 'countdown', payload: {}, dateStart: start),
  'created_at': '2027-03-01T09:00:00Z',
  'computed': {'target_date': target, 'date_block_id': linked},
};

Map<String, dynamic> _when({String? start}) =>
    fakeBlockJson(id: 'd1', type: 'date', payload: {'title': 'When'}, dateStart: start);

PlanningEntryDetail _detail(List<Map<String, dynamic>> blocks) =>
    PlanningEntryDetail.fromJson(fakeEntryDetailJson(seedKey: 'date_nights', blocks: blocks));

Future<FakePlanningGateway> _pump(WidgetTester t, List<Map<String, dynamic>> blocks) async {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  final g = FakePlanningGateway({
    'get_planning_entry': (_) => fakeEntryDetailJson(seedKey: 'date_nights', blocks: blocks),
    'update_planning_block': (_) => _when(start: '2027-03-20'),
  });
  await t.pumpWidget(planningTestApp(g, _screen, overrides: [planningClockProvider.overrideWithValue(() => _clock)]));
  await t.pumpAndSettle();
  return g;
}

void main() {
  group('planningCountdownMergedDate', () {
    PlanningBlock cd(PlanningEntryDetail d) => d.blocks.firstWhere((b) => b.id == 'cd');

    test('a countdown following When stands in for it', () {
      final d = _detail([_countdown(target: '2027-03-20', linked: 'd1'), _when(start: '2027-03-20')]);
      expect(planningCountdownMergedDate(cd(d), d)?.id, 'd1');
      expect(planningCountdownMergedDateIds(d), {'d1'});
    });

    test('no date yet anywhere: it stands in for the first Date block', () {
      final d = _detail([_countdown(), _when()]);
      expect(planningCountdownMergedDate(cd(d), d)?.id, 'd1');
    });

    test('its own date: it stands in for nothing, When shows', () {
      final d = _detail([_countdown(target: '2027-04-01', start: '2027-04-01'), _when(start: '2027-03-20')]);
      expect(planningCountdownMergedDate(cd(d), d), isNull);
      expect(planningCountdownMergedDateIds(d), isEmpty);
    });

    test('no Date block: nothing to stand in for', () {
      final d = _detail([_countdown()]);
      expect(planningCountdownMergedDateIds(d), isEmpty);
    });
  });

  testWidgets('the plan shows the countdown, not When again', (t) async {
    await _pump(t, [_countdown(target: '2027-03-20', linked: 'd1'), _when(start: '2027-03-20')]);
    expect(find.byType(PlanningCountdownPanel), findsOneWidget);
    expect(find.byType(DateBlockView), findsNothing);
    expect(find.textContaining('Counts to'), findsNothing);
  });

  testWidgets('a countdown with its own date: When stays', (t) async {
    await _pump(t, [_countdown(target: '2027-04-01', start: '2027-04-01'), _when(start: '2027-03-20')]);
    expect(find.byType(DateBlockView), findsOneWidget);
  });

  testWidgets('no date yet: Pick a date sets When, not the countdown', (t) async {
    final g = await _pump(t, [_countdown(), _when()]);
    expect(find.byType(DateBlockView), findsNothing);
    final pick = find.descendant(of: find.byType(PlanningCountdownPanel), matching: find.text('Pick a date'));
    await t.ensureVisible(pick);
    await t.tap(pick);
    await t.pumpAndSettle();
    expect(find.text('A single date'), findsOneWidget);
    expect(find.text('Remove the date'), findsNothing, reason: 'nothing to remove yet');
    await t.tap(find.text('A single date'));
    await t.pumpAndSettle();
    final wheel = find.byType(CupertinoDatePicker);
    expect(wheel, findsOneWidget);
    t.widget<CupertinoDatePicker>(wheel).onDateTimeChanged(DateTime(2027, 3, 20));
    await t.pump();
    Navigator.of(t.element(wheel)).pop();
    await t.pumpAndSettle();
    final call = g.callsTo('update_planning_block').single;
    expect(call['p_id'], 'd1', reason: 'saved on When; the countdown keeps following it');
    expect(call['p_date_start'], '2027-03-20');
    expect(g.callsTo('get_planning_entry').length, greaterThan(1), reason: 'the countdown re-reads its target');
  });
}
