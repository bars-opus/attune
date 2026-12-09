// The countdown as a panel (owner 2026-12-06, after the "Active flow" card):
// an icon tile, the title with a status chip, the date, then lines — lit
// for the days gone since it was added, dark for the days left — and the
// share gone at the end. About as tall as the reference card.
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/countdown_block_view.dart';
import 'package:attune/features/planning/presentation/widgets/countdown_panel.dart';
import 'package:attune/core/ui/glass/glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
final _clock = DateTime(2027, 3, 10, 10);

Map<String, dynamic> _countdown(
  String target, {
  String? linked,
  String created = '2027-03-01T09:00:00Z',
}) => {
  ...fakeBlockJson(
    id: 'cd',
    type: 'countdown',
    payload: {
      'title': "Until we're together",
      if (linked != null) 'date_block_id': linked,
    },
  ),
  'created_at': created,
  'computed': {'target_date': target, 'date_block_id': linked},
};

Future<void> _pump(
  WidgetTester t,
  List<Map<String, dynamic>> blocks, {
  double textScale = 1,
  ThemeMode themeMode = ThemeMode.light,
}) async {
  final g = FakePlanningGateway({
    'get_planning_entry':
        (_) => fakeEntryDetailJson(seedKey: 'next_visit', blocks: blocks),
  });
  await t.pumpWidget(
    planningTestApp(
      g,
      Builder(
        builder:
            (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: _screen,
            ),
      ),
      themeMode: themeMode,
      overrides: [planningClockProvider.overrideWithValue(() => _clock)],
    ),
  );
  await t.pumpAndSettle();
}

Finder _in(Finder f) =>
    find.descendant(of: find.byType(PlanningCountdownPanel), matching: f);
PlanningCountdownLinesBar _bar(WidgetTester t) =>
    t.widget<PlanningCountdownLinesBar>(
      _in(find.byType(PlanningCountdownLinesBar)),
    );

void main() {
  testWidgets(
    'counting: the title, "10 days to go", the date, 9 of 19 lines lit, 47%',
    (t) async {
      final semantics = t.ensureSemantics();
      await _pump(t, [_countdown('2027-03-20')]);
      expect(find.byType(PlanningCountdownPanel), findsOneWidget);
      expect(_in(find.text("Until we're together")), findsOneWidget);
      expect(_in(find.text('10 days to go')), findsOneWidget);
      // The date is on the heading line now, not in the panel.
      expect(_in(find.text('Saturday, March 20, 2027')), findsNothing);
      expect(
        find.descendant(
          of: find.byType(CountdownBlockView),
          matching: find.text('Saturday, March 20, 2027'),
        ),
        findsOneWidget,
      );
      expect((_bar(t).lit, _bar(t).total), (9, 19));
      expect(_in(find.text('47%')), findsOneWidget);
      // The title shows once, in the panel.
      expect(
        find.descendant(
          of: find.byType(CountdownBlockView),
          matching: find.text("Until we're together"),
        ),
        findsOneWidget,
      );
      // Read as one sentence, with the days in words.
      expect(
        find.bySemanticsLabel(
          "Countdown, Until we're together. 10 days to go, Saturday, March 20, 2027. 9 of 19 days gone.",
        ),
        findsOneWidget,
      );
      // About the reference's height: two compact rows.
      expect(
        t.getSize(find.byType(PlanningCountdownPanel)).height,
        lessThanOrEqualTo(112),
      );
      semantics.dispose();
    },
  );

  testWidgets('tomorrow', (t) async {
    await _pump(t, [_countdown('2027-03-11')]);
    expect(_in(find.text('Tomorrow')), findsOneWidget);
  });

  testWidgets('today: every line lit, 100%', (t) async {
    await _pump(t, [_countdown('2027-03-10')]);
    expect(_in(find.text('Today')), findsOneWidget);
    expect(_bar(t).lit, _bar(t).total);
    expect(_in(find.text('100%')), findsOneWidget);
  });

  testWidgets('inside the dates: Together now, Day 3 of 5, 3 of 5 lines', (
    t,
  ) async {
    await _pump(t, [
      _countdown('2027-03-08', linked: 'd1'),
      fakeBlockJson(
        id: 'd1',
        type: 'date',
        payload: {'title': 'Visit'},
        dateStart: '2027-03-08',
        dateEnd: '2027-03-12',
      ),
    ]);
    expect(_in(find.text('Together now')), findsOneWidget);
    expect(_in(find.text('Day 3 of 5')), findsOneWidget);
    expect((_bar(t).lit, _bar(t).total), (3, 5));
  });

  testWidgets('past: "1 day ago", the date, every line lit', (t) async {
    await _pump(t, [
      _countdown('2027-03-09', linked: 'd1'),
      fakeBlockJson(
        id: 'd1',
        type: 'date',
        payload: {'title': 'Dinner'},
        dateStart: '2027-03-09',
      ),
    ]);
    expect(_in(find.text('1 day ago')), findsOneWidget);
    // The date on the heading line.
    expect(find.text('Tuesday, March 9, 2027'), findsOneWidget);
    expect(_in(find.text('Tuesday, March 9, 2027')), findsNothing);
    expect(_bar(t).lit, _bar(t).total);
  });

  testWidgets('200% text: no overflow, the chip under the title, the lines under that', (
    t,
  ) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await _pump(t, [_countdown('2027-03-20')], textScale: 2);
    expect(t.takeException(), isNull);
    final title = t.getRect(_in(find.text("Until we're together")));
    final lines = t.getRect(_in(find.byType(PlanningCountdownLinesBar)));
    expect(lines.top, greaterThan(title.bottom));
  });

  testWidgets('a phone: no overflow', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await _pump(t, [_countdown('2027-03-20')]);
    expect(t.takeException(), isNull);
  });

  testWidgets('the date on the more icon\'s line, left; the panel under both, full width', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await _pump(t, [
      _countdown('2027-03-20', linked: 'd1'),
      fakeBlockJson(id: 'd1', type: 'date', payload: {'title': 'Visit'}, dateStart: '2027-03-20'),
    ]);
    final view = find.byType(CountdownBlockView);
    final menu = t.getRect(find.descendant(of: view, matching: find.byType(GlassMenuButton<Object>)));
    expect(find.textContaining('Counts to'), findsNothing);
    final counts = t.getRect(find.descendant(of: view, matching: find.text('Saturday, March 20, 2027')));
    final panel = t.getRect(find.byType(PlanningCountdownPanel));
    // Same line as the more icon, at the left.
    expect((counts.center.dy - menu.center.dy).abs(), lessThan(4));
    expect(counts.left, lessThan(panel.left + 60));
    // The panel under both, reaching under the more icon.
    expect(panel.top, greaterThan(menu.bottom));
    expect(panel.right, greaterThan(menu.center.dx));
  });

  testWidgets('follows the theme: light in light mode, dark in dark mode', (t) async {
    Color top(WidgetTester t) {
      final box = t.widget<Container>(find.byKey(const ValueKey('countdown-panel-box')));
      return ((box.decoration! as BoxDecoration).gradient! as LinearGradient).colors.first;
    }

    await _pump(t, [_countdown('2027-03-20')]);
    expect(top(t).computeLuminance(), greaterThan(0.6), reason: 'light mode');
  });

  testWidgets('dark mode: the dark panel', (t) async {
    await _pump(t, [_countdown('2027-03-20')], themeMode: ThemeMode.dark);
    final box = t.widget<Container>(find.byKey(const ValueKey('countdown-panel-box')));
    final top = ((box.decoration! as BoxDecoration).gradient! as LinearGradient).colors.first;
    expect(top.computeLuminance(), lessThan(0.1));
  });

  // Owner 2026-12-06 (second round): no icon before "Counts to", less room
  // around the panel, one line per day — more days, more and thinner lines.
  Finder lines() => find.byWidgetPredicate(
    (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('countdown-line-'),
  );
  void phone(WidgetTester t) {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
  }

  // Owner 2026-12-07: a passed day is filled in, with no glow around it.
  testWidgets('today: every line lit, none glowing', (t) async {
    await _pump(t, [_countdown('2027-03-10')]);
    await t.pumpAndSettle();
    final bars = t.widgetList<Container>(lines()).toList();
    expect(bars, isNotEmpty);
    for (final c in bars) {
      expect((c.decoration! as BoxDecoration).boxShadow, isNull);
    }
  });

  testWidgets('"Counts to" has no icon; the panel sits close to the card edges', (t) async {
    phone(t);
    await _pump(t, [
      _countdown('2027-03-20', linked: 'd1'),
      fakeBlockJson(id: 'd1', type: 'date', payload: {'title': 'Visit'}, dateStart: '2027-03-20'),
    ]);
    final view = find.byType(CountdownBlockView);
    expect(find.descendant(of: view, matching: find.byIcon(Icons.event_rounded)), findsNothing);
    final card = t.getRect(find.ancestor(of: view, matching: find.byType(Card)).first);
    final panel = t.getRect(find.byType(PlanningCountdownPanel));
    expect(panel.left - card.left, lessThanOrEqualTo(12));
    expect(card.right - panel.right, lessThanOrEqualTo(12));
  });

  testWidgets('60 days: 60 thin lines, 50 lit from the day it was added', (t) async {
    phone(t);
    await _pump(t, [_countdown('2027-03-20', created: '2027-01-19T09:00:00Z')]);
    expect((_bar(t).lit, _bar(t).total), (50, 60));
    expect(lines(), findsNWidgets(60));
    expect(t.getSize(lines().first).width, lessThanOrEqualTo(3));
  });

  testWidgets('5 days: 5 wide bars across the row (owner 2026-12-06)', (t) async {
    phone(t);
    await _pump(t, [_countdown('2027-03-15', created: '2027-03-10T09:00:00Z')]);
    expect(lines(), findsNWidgets(5));
    final row = t.getRect(find.byType(PlanningCountdownLinesBar));
    expect(t.getSize(lines().first).width, greaterThan(row.width / 5 - 8));
  });

  testWidgets('2 days: two rectangles filling the row, square-ish corners', (t) async {
    phone(t);
    await _pump(t, [_countdown('2027-03-12', created: '2027-03-10T09:00:00Z')]);
    expect(lines(), findsNWidgets(2));
    final row = t.getRect(find.byType(PlanningCountdownLinesBar));
    final first = t.getRect(lines().first);
    final last = t.getRect(lines().last);
    expect(first.width, greaterThan(row.width / 2 - 8));
    expect(first.left, moreOrLessEquals(row.left, epsilon: 0.5));
    expect(last.right, moreOrLessEquals(row.right, epsilon: 0.5));
    final deco = t.widget<Container>(lines().first).decoration! as BoxDecoration;
    expect((deco.borderRadius! as BorderRadius).topLeft.x, lessThanOrEqualTo(4), reason: 'a rectangle, not a pill');
  });

  testWidgets('more days, narrower bars', (t) async {
    phone(t);
    await _pump(t, [_countdown('2027-03-12', created: '2027-03-10T09:00:00Z')]);
    final two = t.getSize(lines().first).width;
    await t.pumpWidget(const SizedBox());
    await _pump(t, [_countdown('2027-03-20', created: '2027-03-10T09:00:00Z')]);
    final ten = t.getSize(lines().first).width;
    expect(ten, lessThan(two));
  });

  testWidgets('400 days: as many lines as fit, none overflow', (t) async {
    phone(t);
    await _pump(t, [_countdown('2027-12-01', created: '2026-10-27T09:00:00Z')]);
    expect(t.takeException(), isNull);
    final n = lines().evaluate().length;
    expect(n, greaterThan(40));
    expect(n, lessThan(400));
  });

  testWidgets('the title at the left end, the days at the right end', (t) async {
    phone(t);
    await _pump(t, [_countdown('2027-03-20')]);
    final panel = t.getRect(find.byType(PlanningCountdownPanel));
    final title = t.getRect(_in(find.text("Until we're together")));
    final chip = t.getRect(_in(find.text('10 days to go')));
    expect(panel.right - chip.right, lessThanOrEqualTo(24));
    // (The test font is wide, so the title fills its share; on a phone
    // the space sits between them.)
    expect(title.left, lessThan(panel.left + 80));
    expect(chip.left, greaterThan(title.right));
  });

  testWidgets('together: "Day 3 of 5" stays in the panel', (t) async {
    await _pump(t, [
      _countdown('2027-03-08', linked: 'd1'),
      fakeBlockJson(id: 'd1', type: 'date', payload: {'title': 'Visit'}, dateStart: '2027-03-08', dateEnd: '2027-03-12'),
    ]);
    expect(_in(find.text('Day 3 of 5')), findsOneWidget);
  });
}
