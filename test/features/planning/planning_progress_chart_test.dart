// Planning workspace Round 5, Task 11: a goal's progress over time — a
// stepped line for a number or steps goal, weekly bars for a habit; nothing
// when there is too little to draw or the read fails. No names.
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/charts/app_bar_chart.dart';
import 'package:attune/core/widgets/charts/app_line_chart.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> _numeric({int version = 1, int current = 35}) => {
  ...fakeBlockJson(
    id: 'g',
    type: 'progress',
    payload: {'mode': 'numeric', 'unit': 'count'},
    version: version,
  ),
  'target_minor': 100,
  'computed': {'mode': 'numeric', 'current': current},
};

Map<String, dynamic> _habit() => {
  ...fakeBlockJson(id: 'h', type: 'progress', payload: {'mode': 'habit'}),
  'target_minor': 5,
  'computed': {
    'mode': 'habit',
    'current': 3,
    'per_week': 5,
    'week_start': '2026-11-30',
    'marked_days': [],
  },
};

final _points = {
  'mode': 'numeric',
  'started_on': '2026-12-01',
  'points': [
    {'at': '2026-12-02T10:00:00Z', 'value': 10, 'total': 100},
    {'at': '2026-12-03T10:00:00Z', 'value': 30, 'total': 100},
    {'at': '2026-12-05T10:00:00Z', 'value': 35, 'total': 100},
  ],
};

Future<FakePlanningGateway> _open(
  WidgetTester t,
  List<Map<String, dynamic>> Function() blocks, {
  Object? Function(Map<String, dynamic>)? history,
  bool r5 = true,
  double scale = 1,
  TextDirection? dir,
}) async {
  final g = FakePlanningGateway({
    'get_planning_entry': (_) => fakeEntryDetailJson(blocks: blocks()),
    'get_planning_progress_history': history ?? (_) => _points,
  });
  Widget app = planningTestApp(g, _screen, workspaceR5: r5);
  if (dir != null) app = Directionality(textDirection: dir, child: app);
  await t.pumpWidget(
    MediaQuery(
      data: MediaQueryData.fromView(
        t.view,
      ).copyWith(textScaler: TextScaler.linear(scale)),
      child: app,
    ),
  );
  await t.pumpAndSettle();
  return g;
}

String _d(String ymd) => MyDateFormat.toDateShort(DateTime.parse(ymd));

void main() {
  testWidgets('a number goal: a line, its summary heard', (t) async {
    await _open(t, () => [_numeric()]);
    expect(find.text('Progress over time'), findsOneWidget);
    final chart = t.widget<AppLineChart>(find.byType(AppLineChart));
    expect(chart.target, 100);
    expect(
      chart.semanticLabel.startsWith('From 0 on ${_d('2026-12-01')} to 35 on '),
      isTrue,
      reason: chart.semanticLabel,
    );
    expect(chart.semanticLabel.endsWith(', target 100'), isTrue);
    // Taller than the chart's default (owner 2026-12-06).
    expect(chart.height, 220);
  });

  testWidgets('a habit: twelve weekly bars, target 5', (t) async {
    await _open(
      t,
      () => [_habit()],
      history:
          (_) => {
            'mode': 'habit',
            'per_week': 5,
            'weeks': [
              for (var i = 0; i < 12; i++)
                {'week_start': planningWeek(i), 'count': i % 4},
            ],
          },
    );
    final chart = t.widget<AppBarChart>(find.byType(AppBarChart));
    expect(chart.bars.length, 12);
    expect(chart.height, 200);
    // Final review I2: short week labels ("30 Nov").
    expect(chart.bars.last.label, MyDateFormat.toDayMonth(DateTime(2026, 11, 30)));
    expect(chart.target, 5);
    expect(chart.semanticLabel, 'This week 3 of 5; 12 weeks shown');
  });

  testWidgets('one point: no section', (t) async {
    await _open(
      t,
      () => [_numeric()],
      history:
          (_) => {
            'mode': 'numeric',
            'points': [
              {'at': '2026-12-02T10:00:00Z', 'value': 10, 'total': 100},
            ],
          },
    );
    expect(find.text('Progress over time'), findsNothing);
    expect(find.byType(AppLineChart), findsNothing);
  });

  testWidgets('a failed read: no section, no error', (t) async {
    await _open(
      t,
      () => [_numeric()],
      history: (_) => throw StateError('offline'),
    );
    expect(find.text('Progress over time'), findsNothing);
    expect(find.textContaining('wrong'), findsNothing);
  });

  testWidgets('the goal moves: the history is read again', (t) async {
    // A phone's height: the taller chart pushes Add to it down.
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    var blocks = [_numeric()];
    final g = await _open(t, () => blocks);
    g.handlers['save_planning_rich_item'] = (p) {
      blocks = [_numeric(version: 2, current: 40)];
      return {
        ...fakeItemJson(id: p['p_id'] as String, text: ''),
        'amount_minor': 5,
      };
    };
    await t.ensureVisible(find.byKey(const ValueKey('goal-add')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('goal-add')));
    await t.pumpAndSettle();
    await t.enterText(find.descendant(of: find.byType(Dialog), matching: find.byType(TextField)).first, '5');
    await t.pump();
    await t.tap(find.widgetWithText(FilledButton, 'Add'));
    await t.pumpAndSettle();
    expect(g.callsTo('get_planning_progress_history').length, 2);
  });

  testWidgets('Round 5 off: no section, no read', (t) async {
    final g = await _open(t, () => [_numeric()], r5: false);
    expect(find.text('Progress over time'), findsNothing);
    expect(g.callsTo('get_planning_progress_history'), isEmpty);
  });

  testWidgets('200% text, RTL: the chart section does not overflow', (t) async {
    await _open(t, () => [_numeric()], scale: 2, dir: TextDirection.rtl);
    await t.ensureVisible(find.byType(AppLineChart));
    expect(t.takeException(), isNull);
  });
}

/// Week i of 12 ending the week of 30 Nov 2026.
String planningWeek(int i) {
  final d = DateTime(2026, 11, 30).subtract(Duration(days: 7 * (11 - i)));
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
