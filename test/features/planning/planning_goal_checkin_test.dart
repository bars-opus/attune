// Planning workspace Round 5, Task 12: "How's it going?" — a weekly line and
// a feeling, off by default, kept as the goal's story for both of you. No
// counts, nothing about whether the partner has written.
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/goal_history.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';
import '../../helpers/tap_in_reach.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
final _today = DateUtils.dateOnly(DateTime.now());
final _week = planningWeekStart(_today);

Map<String, dynamic> _checkin(
  String id,
  String user,
  String line,
  String feeling,
  DateTime week,
) => {
  'id': id,
  'user_id': user,
  'week_start': planningYmd(week),
  'line': line,
  'feeling': feeling,
  'created_at': week.toUtc().toIso8601String(),
  'updated_at': week.toUtc().toIso8601String(),
};

Map<String, dynamic> _goal({
  bool on = false,
  List<Map<String, dynamic>> checkins = const [],
  String? mine,
}) => {
  ...fakeBlockJson(
    id: 'g',
    type: 'progress',
    payload: {'mode': 'numeric', 'unit': 'count', if (on) 'checkin': true},
  ),
  'target_minor': 10,
  'computed': {'mode': 'numeric', 'current': 2},
  'checkins': checkins,
  'checkin_mine_this_week': mine,
};

Future<FakePlanningGateway> _open(
  WidgetTester t,
  List<Map<String, dynamic>> Function() blocks, {
  bool r5 = true,
  DateTime? today,
  double scale = 1,
  TextDirection? dir,
}) async {
  final g = FakePlanningGateway({
    'get_planning_entry': (_) => fakeEntryDetailJson(blocks: blocks()),
    'update_planning_block':
        (p) => {...blocks().first, 'payload': p['p_payload'], 'version': 2},
    'save_planning_goal_checkin': (p) => {'id': 'new'},
    'delete_planning_goal_checkin': (_) => null,
  });
  Widget app = planningTestApp(
    g,
    _screen,
    workspaceR5: r5,
    overrides: [
      if (today != null) planningTodayProvider.overrideWith((ref) => today),
    ],
  );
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

Future<void> _openMenu(WidgetTester t) async {
  await t.tap(find.byTooltip('Options for Progress'));
  await t.pumpAndSettle();
}

const _prompt = "How's it going?";

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('off: no prompt; the menu turns it on', (t) async {
    final g = await _open(t, () => [_goal()]);
    expect(find.text(_prompt), findsNothing);
    await _openMenu(t);
    await t.tap(find.text('Weekly check-in'));
    await t.pumpAndSettle();
    expect(
      g.callsTo('update_planning_block').single['p_payload']['checkin'],
      true,
    );
  });

  testWidgets(
    'on and none of mine: the prompt; Not this week puts it off for the week',
    (t) async {
      await _open(t, () => [_goal(on: true)]);
      expect(find.text(_prompt), findsOneWidget);
      expect(find.text('Add a line for this week'), findsOneWidget);
      await t.ensureVisible(find.text('Not this week'));
      await t.tap(find.text('Not this week'));
      await t.pumpAndSettle();
      expect(find.text(_prompt), findsNothing);
      // A fresh screen, same week: still put off.
      await t.pumpWidget(const SizedBox());
      await _open(t, () => [_goal(on: true)]);
      expect(find.text(_prompt), findsNothing);
      // Next week: it asks again.
      await t.pumpWidget(const SizedBox());
      await _open(
        t,
        () => [_goal(on: true)],
        today: _today.add(const Duration(days: 7)),
      );
      expect(find.text(_prompt), findsOneWidget);
    },
  );

  testWidgets(
    'the sheet: Save needs a line and a feeling; a pasted newline is dropped',
    (t) async {
      final g = await _open(t, () => [_goal(on: true)]);
      await t.ensureVisible(find.widgetWithText(TextButton, 'Add').first);
      await t.tap(find.widgetWithText(TextButton, 'Add').first);
      await t.pumpAndSettle();
      expect(find.text(_prompt), findsWidgets);
      Finder save() => find.text('Save');
      await t.tap(save(), warnIfMissed: false);
      await t.pump();
      expect(g.callsTo('save_planning_goal_checkin'), isEmpty);
      await t.enterText(
        find.byType(AppTextFormField),
        'Cooked 4 times\nfelt good',
      );
      await t.pump();
      await t.tap(save(), warnIfMissed: false);
      await t.pump();
      expect(
        g.callsTo('save_planning_goal_checkin'),
        isEmpty,
        reason: 'no feeling yet',
      );
      await t.tap(find.textContaining('Good'));
      await t.pump();
      await t.ensureVisible(save());
      await t.tap(save());
      await t.pumpAndSettle();
      final call = g.callsTo('save_planning_goal_checkin').single;
      expect(call['p_feeling'], 'good');
      expect(call['p_line'], isNot(contains('\n')));
      expect(call['p_line'], startsWith('Cooked 4 times'));
    },
  );

  testWidgets(
    'the story: newest first, who and the week; mine opens to edit and delete',
    (t) async {
      final last = _week.subtract(const Duration(days: 7));
      final g = await _open(
        t,
        () => [
          _goal(
            on: true,
            mine: 'c1',
            checkins: [
              _checkin('c1', 'u-a', 'Back on it', 'great', _week),
              _checkin('c2', 'u-b', 'Hard week', 'hard', last),
            ],
          ),
        ],
      );
      expect(find.text("How it's been going"), findsOneWidget);
      final mine = find.text(
        MyDateFormat.join([
          'You',
          'Week of ${MyDateFormat.toDateShort(_week)}',
        ]),
      );
      final theirs = find.text(
        MyDateFormat.join([
          'Kofi',
          'Week of ${MyDateFormat.toDateShort(last)}',
        ]),
      );
      expect(mine, findsOneWidget);
      expect(theirs, findsOneWidget);
      expect(t.getTopLeft(mine).dy, lessThan(t.getTopLeft(theirs).dy));
      expect(find.text(_prompt), findsNothing, reason: 'mine is in');
      await t.ensureVisible(find.textContaining('Back on it'));
      await t.tap(find.textContaining('Back on it'));
      await t.pumpAndSettle();
      expect(
        find.widgetWithText(AppTextFormField, 'Back on it'),
        findsOneWidget,
      );
      await t.ensureVisible(find.text('Delete'));
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      expect(g.callsTo('delete_planning_goal_checkin').single, {'p_id': 'c1'});
    },
  );

  testWidgets('story shows no counts', (t) async {
    await _open(
      t,
      () => [
        _goal(
          on: true,
          checkins: [
            _checkin('c1', 'u-a', 'Fine', 'okay', _week),
            _checkin('c2', 'u-b', 'Good', 'good', _week),
          ],
        ),
      ],
    );
    final dates = MyDateFormat.toDateShort(_week);
    final texts = [
      for (final w in t.widgetList<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('goal-story')),
          matching: find.byType(Text),
        ),
      ))
        (w.data ?? '').replaceAll(dates, ''),
    ];
    expect(
      texts.where((s) => RegExp(r'\d').hasMatch(s)),
      isEmpty,
      reason: '$texts',
    );
  });

  testWidgets(
    "the partner's check-in alone: the prompt says nothing about them",
    (t) async {
      await _open(
        t,
        () => [
          _goal(
            on: true,
            checkins: [_checkin('c2', 'u-b', 'Hard week', 'hard', _week)],
          ),
        ],
      );
      expect(find.text(_prompt), findsOneWidget);
      final card = find.byKey(const ValueKey('goal-checkin-prompt'));
      expect(
        find.descendant(of: card, matching: find.textContaining('Kofi')),
        findsNothing,
      );
    },
  );

  testWidgets('Round 5 off: no menu item, prompt or story', (t) async {
    await _open(
      t,
      () => [
        _goal(
          on: true,
          checkins: [_checkin('c2', 'u-b', 'Hard week', 'hard', _week)],
        ),
      ],
      r5: false,
    );
    expect(find.text(_prompt), findsNothing);
    expect(find.text("How it's been going"), findsNothing);
    await _openMenu(t);
    expect(find.text('Weekly check-in'), findsNothing);
  });

  testWidgets('200% text, RTL: the sheet saves, the feelings wrap', (t) async {
    await _open(t, () => [_goal(on: true)], scale: 2, dir: TextDirection.rtl);
    // At this size the prompt starts below the fold of the plan's list.
    await t.scrollUntilVisible(find.text('Not this week'), 200,
        scrollable: find.descendant(of: find.byType(ReorderableListView), matching: find.byType(Scrollable)).first);
    await tapInReach(t, find.widgetWithText(TextButton, 'Add').first);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await t.ensureVisible(find.text('Save'));
    expect(find.text('Save'), findsOneWidget);
    expect(find.textContaining('Hard'), findsOneWidget);
  });
}
