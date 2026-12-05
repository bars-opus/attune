// Planning workspace Round 5, Task 10: a habit on screen — this week's count,
// seven day dots, "Did it today" (once a day for the two of you), another
// day from the last week, times a week; never finished, never petals.
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/planning/domain/goal_history.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';
import '../../helpers/tap_in_reach.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
final _today = DateUtils.dateOnly(DateTime.now());
final _week = planningWeekDays(planningWeekStart(_today));
final _others = [
  for (final d in _week)
    if (!planningSameDay(d, _today)) d,
];

Map<String, dynamic> _mark(
  String id,
  DateTime day, {
  String by = 'u-a',
  DateTime? at,
}) => {
  ...fakeItemJson(id: id, text: ''),
  'amount_minor': 1,
  'counts_for': planningYmd(day),
  'created_by': by,
  'created_at':
      (at ?? DateTime(day.year, day.month, day.day, 12))
          .toUtc()
          .toIso8601String(),
};

Map<String, dynamic> _habit({
  required List<DateTime> marked,
  int perWeek = 5,
  List<Map<String, dynamic>>? items,
}) => {
  ...fakeBlockJson(
    id: 'h',
    type: 'progress',
    payload: {'mode': 'habit', 'title': 'Cook at home', 'date_block_id': 'd1'},
    items: items ?? [for (final (i, d) in marked.indexed) _mark('m$i', d)],
  ),
  'target_minor': perWeek,
  'computed': {
    'mode': 'habit',
    'current': marked.length,
    'per_week': perWeek,
    'week_start': planningYmd(_week.first),
    'marked_days': [for (final d in marked) planningYmd(d)],
    'date_block_id': 'd1',
    'target_date': planningYmd(_today.add(const Duration(days: 30))),
    'started_on': planningYmd(_today.subtract(const Duration(days: 10))),
  },
};

final _date = fakeBlockJson(
  id: 'd1',
  type: 'date',
  payload: {'title': 'Target date'},
  dateStart: '2027-01-01',
);

Future<FakePlanningGateway> _open(
  WidgetTester t,
  List<Map<String, dynamic>> Function() blocks, {
  bool r5 = true,
  double scale = 1,
  TextDirection? dir,
}) async {
  final g = FakePlanningGateway({
    'get_planning_entry': (_) => fakeEntryDetailJson(blocks: blocks()),
    'update_planning_block_target':
        (p) => {
          ...blocks().first,
          'target_minor': p['p_target_minor'],
          'version': 2,
        },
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

String _takenWhen(DateTime at) =>
    planningSameDay(at, DateTime.now()) ? MyDateFormat.toTime(at) : MyDateFormat.toDateShort(at);

void main() {
  final three = _others.take(3).toList();

  testWidgets(
    '3 of 5 this week, three dots filled, today outlined, Did it today',
    (t) async {
      await _open(t, () => [_habit(marked: three)]);
      expect(find.textContaining('of 5 this week'), findsOneWidget);
      expect(find.byKey(const ValueKey('habit-day-filled')), findsNWidgets(3));
      expect(find.byKey(const ValueKey('habit-day-today')), findsOneWidget);
      expect(find.text('Did it today'), findsOneWidget);
      expect(find.text("That's this week done"), findsNothing);
    },
  );

  testWidgets('Did it today sends no day; the refetch shows who and when', (
    t,
  ) async {
    var blocks = [_habit(marked: three)];
    final at = DateTime(_today.year, _today.month, _today.day, 19, 40);
    final g = await _open(t, () => blocks);
    g.handlers['save_planning_rich_item'] = (p) {
      final mark = _mark(p['p_id'] as String, _today, at: at);
      blocks = [
        _habit(
          marked: [...three, _today],
          items: [for (final (i, d) in three.indexed) _mark('m$i', d), mark],
        ),
      ];
      return mark;
    };
    await t.ensureVisible(find.text('Did it today'));
    await t.tap(find.text('Did it today'));
    await t.pumpAndSettle();
    expect(
      g.callsTo('save_planning_rich_item').single['p_fields'],
      <String, dynamic>{},
    );
    expect(find.text('Counted today'), findsOneWidget);
    expect(
      find.text(MyDateFormat.join(['You', MyDateFormat.toTime(at)])),
      findsWidgets,
    );
  });

  testWidgets('a taken day says so', (t) async {
    final g = await _open(t, () => [_habit(marked: three)]);
    g.handlers['save_planning_rich_item'] =
        (_) =>
            throw const PostgrestException(
              message: 'planning:invalid_input',
              code: 'P0001',
              hint:
                  '{"field": "day", "reason": "taken", "by": "u-b", "at": "2026-12-05T19:40:00+00:00"}',
            );
    await t.ensureVisible(find.text('Did it today'));
    await t.tap(find.text('Did it today'));
    await t.pumpAndSettle();
    // Final review M8: who counted it and when.
    final at = DateTime.utc(2026, 12, 5, 19, 40).toLocal();
    expect(
      find.text(MyDateFormat.join(['Kofi already counted that day', _takenWhen(at)])),
      findsOneWidget,
    );
    expect(
      g.callsTo('get_planning_entry').length,
      greaterThanOrEqualTo(2),
      reason: 'refetched',
    );
  });

  testWidgets('final review M3: Undo onto a day counted since says who and when', (t) async {
    final at = DateTime(_today.year, _today.month, _today.day, 8, 5);
    final g = await _open(t, () => [_habit(marked: [..._others.take(1), _today])]);
    g.handlers['delete_planning_block_item'] = (_) => {'deleted': true};
    g.handlers['restore_planning_block_item'] = (_) => throw PostgrestException(
          message: 'planning:invalid_input',
          code: 'P0001',
          hint: '{"field": "day", "reason": "taken", "by": "u-b", "at": "${at.toUtc().toIso8601String()}"}',
        );
    final row = find.byKey(const ValueKey('contribution-m1'));
    await bringIntoReach(t, row);
    await t.drag(row, const Offset(500, 0));
    await t.pumpAndSettle();
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(find.text(MyDateFormat.join(['Kofi already counted that day', MyDateFormat.toTime(at)])), findsOneWidget);
  });

  testWidgets('Another day: only the last 7 days; a free one sends its day', (
    t,
  ) async {
    final g = await _open(t, () => [_habit(marked: three)]);
    g.handlers['save_planning_rich_item'] =
        (p) => _mark(p['p_id'] as String, _today);
    await t.ensureVisible(find.text('Another day'));
    await t.tap(find.text('Another day'));
    await t.pumpAndSettle();
    final days = [
      for (var i = 0; i < 7; i++) _today.subtract(Duration(days: i)),
    ];
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    for (final d in days.skip(2)) {
      expect(find.text(MyDateFormat.toDateShort(d)), findsOneWidget);
    }
    expect(
      find.text(
        MyDateFormat.toDateShort(_today.subtract(const Duration(days: 7))),
      ),
      findsNothing,
    );
    final free = days
        .skip(1)
        .firstWhere((d) => !three.any((m) => planningSameDay(m, d)));
    final label =
        planningSameDay(free, _today.subtract(const Duration(days: 1)))
            ? 'Yesterday'
            : MyDateFormat.toDateShort(free);
    await t.tap(find.text(label));
    await t.pumpAndSettle();
    expect(g.callsTo('save_planning_rich_item').single['p_fields'], {
      'day': planningYmd(free),
    });
  });

  testWidgets('a week done: said quietly, no petals', (t) async {
    await _open(t, () => [_habit(marked: _others.take(5).toList())]);
    expect(find.text("That's this week done"), findsOneWidget);
    expect(find.byKey(const ValueKey('petal-bloom')), findsNothing);
    expect(find.textContaining('Reached'), findsNothing);
  });

  testWidgets('no pace line for a habit, even with a date', (t) async {
    await _open(t, () => [_habit(marked: three), _date]);
    for (final s in [
      'On track',
      'Ahead of pace',
      'A little behind',
      'Add a first amount',
      'to see your pace',
    ]) {
      expect(find.textContaining(s), findsNothing, reason: s);
    }
  });

  testWidgets('Round 5 off: a habit shows the number layout', (t) async {
    await _open(t, () => [_habit(marked: three)], r5: false);
    expect(find.textContaining('of 5'), findsOneWidget);
    expect(find.textContaining('this week'), findsNothing);
    expect(find.text('Did it today'), findsNothing);
  });

  testWidgets('200% text, RTL: the week wraps, the buttons are reachable', (
    t,
  ) async {
    await _open(
      t,
      () => [_habit(marked: three)],
      scale: 2,
      dir: TextDirection.rtl,
    );
    expect(t.takeException(), isNull);
    for (final b in ['Did it today', 'Another day', 'Times a week']) {
      await t.ensureVisible(find.text(b));
      expect(find.text(b), findsOneWidget, reason: b);
    }
  });
}
