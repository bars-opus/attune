// Planning workspace Round 7, Task 8: the countdown's states — "Pick your
// dates" while a poll is open, the count, "Together now", and the past.
import 'package:attune/core/widgets/app_days_count.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/countdown_block_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

final _clock = DateTime(2027, 3, 10, 10);

Map<String, dynamic> _countdown({String? target, String? linked}) => {
  ...fakeBlockJson(
    id: 'cd',
    type: 'countdown',
    payload: {
      'title': "Until we're together",
      if (linked != null) 'date_block_id': linked,
    },
  ),
  'computed': {'target_date': target, 'date_block_id': linked},
};

Map<String, dynamic> _option(
  String id,
  String start,
  String end, {
  List<String> votes = const [],
}) => {
  ...fakeItemJson(id: id, text: ''),
  'date_start': start,
  'date_end': end,
  'votes': votes,
};

Map<String, dynamic> _poll(List<Map<String, dynamic>> options) => fakeBlockJson(
  id: 'pl',
  type: 'date_poll',
  payload: {'title': 'When works?'},
  items: options,
);

Map<String, dynamic> _filler(int i) => fakeBlockJson(
  id: 'f$i',
  payload: {'title': 'List $i'},
  items: [
    for (var j = 0; j < 4; j++)
      fakeItemJson(id: 'f$i-$j', text: 'Thing $i.$j', sortKey: 'm$j'),
  ],
);

FakePlanningGateway _gateway(List<Map<String, dynamic>> Function() blocks) =>
    FakePlanningGateway({
      'get_planning_entry':
          (_) => fakeEntryDetailJson(seedKey: 'next_visit', blocks: blocks()),
      'lock_planning_poll':
          (p) => fakeBlockJson(
            id: 'pl',
            type: 'date',
            payload: {'title': 'When works?'},
            dateStart: '2027-03-14',
            dateEnd: '2027-03-18',
          ),
    });

Future<void> _pump(
  WidgetTester tester,
  FakePlanningGateway g, {
  bool r7 = true,
  String? coupleName = 'Kofi & Ama',
}) async {
  await tester.pumpWidget(
    planningTestApp(
      g,
      _screen,
      workspaceR7: r7,
      coupleName: coupleName,
      overrides: [planningClockProvider.overrideWithValue(() => _clock)],
    ),
  );
  await tester.pumpAndSettle();
}

Finder _inCountdown(Finder f) =>
    find.descendant(of: find.byType(CountdownBlockView), matching: f);

Iterable<String> _countdownTexts(WidgetTester tester) => tester
    .widgetList<Text>(_inCountdown(find.byType(Text)))
    .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');

final _both = ['u-a', 'u-b'];

void main() {
  testWidgets('empty poll: Pick your dates, and Go to scrolls to the poll', (
    tester,
  ) async {
    final g = _gateway(
      () => [
        _countdown(),
        for (var i = 0; i < 8; i++) _filler(i),
        _poll(const []),
      ],
    );
    await _pump(tester, g);
    expect(_inCountdown(find.text('Pick your dates')), findsOneWidget);
    expect(
      _inCountdown(
        find.text(
          'Suggest a few dates in When works? and the countdown starts.',
        ),
      ),
      findsOneWidget,
    );
    expect(find.text('When works?').hitTestable(), findsNothing);
    await tester.tap(find.text('Go to When works?'));
    await tester.pumpAndSettle();
    expect(find.text('When works?').hitTestable(), findsOneWidget);
  });

  testWidgets('one vote: the voting line, and no vote counts', (tester) async {
    final g = _gateway(
      () => [
        _countdown(),
        _poll([
          _option('o1', '2027-03-14', '2027-03-18', votes: ['u-a']),
        ]),
      ],
    );
    await _pump(tester, g);
    expect(_inCountdown(find.text('Pick your dates')), findsOneWidget);
    expect(
      _inCountdown(
        find.text('Mark the dates that work for you in When works?.'),
      ),
      findsOneWidget,
    );
    for (final t in _countdownTexts(tester)) {
      expect(RegExp(r'\d').hasMatch(t), isFalse, reason: t);
    }
    // One label for the state (the block card adds its title before it).
    expect(
      tester.getSemantics(find.text('Pick your dates')).label,
      contains(
        'Countdown. Pick your dates. Mark the dates that work for you in When works?.',
      ),
    );
  });

  testWidgets(
    'both chose: "works for" the couple; Lock it in locks and counts',
    (tester) async {
      var locked = false;
      final g = FakePlanningGateway({
        'get_planning_entry':
            (_) => fakeEntryDetailJson(
              seedKey: 'next_visit',
              blocks:
                  locked
                      ? [
                        _countdown(target: '2027-03-14', linked: 'pl'),
                        fakeBlockJson(
                          id: 'pl',
                          type: 'date',
                          payload: {'title': 'When works?'},
                          dateStart: '2027-03-14',
                          dateEnd: '2027-03-18',
                        ),
                      ]
                      : [
                        _countdown(),
                        _poll([
                          _option(
                            'o0',
                            '2027-04-01',
                            '2027-04-03',
                            votes: ['u-a'],
                          ),
                          _option(
                            'o1',
                            '2027-03-14',
                            '2027-03-18',
                            votes: _both,
                          ),
                        ]),
                      ],
            ),
        'lock_planning_poll': (p) {
          locked = true;
          return fakeBlockJson(
            id: 'pl',
            type: 'date',
            payload: {'title': 'When works?'},
            dateStart: '2027-03-14',
            dateEnd: '2027-03-18',
          );
        },
      });
      await _pump(tester, g);
      final range = formatPlanningRange(
        DateTime(2027, 3, 14),
        DateTime(2027, 3, 18),
      );
      expect(
        _inCountdown(find.text('$range works for Kofi & Ama')),
        findsOneWidget,
      );
      expect(
        _inCountdown(find.text('Lock it in and the countdown starts.')),
        findsOneWidget,
      );
      final lock = find.byKey(const ValueKey('planning-countdown-lock'));
      await tester.ensureVisible(lock);
      await tester.pumpAndSettle();
      await tester.tap(lock);
      await tester.pumpAndSettle();
      final call = g.callsTo('lock_planning_poll').single;
      expect(call['p_block_id'], 'pl');
      expect(call['p_item_id'], 'o1');
      final count = tester.widget<AppDaysCount>(
        _inCountdown(find.byType(AppDaysCount)),
      );
      expect((count.count, count.top, count.bottom), (4, 'days', 'to go'));
    },
  );

  testWidgets('no couple name: the Couples placeholder', (tester) async {
    final g = _gateway(
      () => [
        _countdown(),
        _poll([_option('o1', '2027-03-14', '2027-03-18', votes: _both)]),
      ],
    );
    await _pump(tester, g, coupleName: null);
    expect(
      _inCountdown(find.textContaining('works for Couples')),
      findsOneWidget,
    );
  });

  testWidgets('inside the dates: Together now, Day 3 of 5', (tester) async {
    final g = _gateway(
      () => [
        _countdown(target: '2027-03-08', linked: 'd1'),
        fakeBlockJson(
          id: 'd1',
          type: 'date',
          payload: {'title': 'Visit'},
          dateStart: '2027-03-08',
          dateEnd: '2027-03-12',
        ),
      ],
    );
    await _pump(tester, g);
    expect(_inCountdown(find.text('Together now')), findsOneWidget);
    expect(_inCountdown(find.text('Day 3 of 5')), findsOneWidget);
    expect(_inCountdown(find.byType(AppDaysCount)), findsNothing);
  });

  testWidgets('a past single day: 1 day ago with its date, nothing else', (
    tester,
  ) async {
    final g = _gateway(
      () => [
        _countdown(target: '2027-03-09', linked: 'd1'),
        fakeBlockJson(
          id: 'd1',
          type: 'date',
          payload: {'title': 'Dinner'},
          dateStart: '2027-03-09',
        ),
      ],
    );
    await _pump(tester, g);
    final count = tester.widget<AppDaysCount>(
      _inCountdown(find.byType(AppDaysCount)),
    );
    expect((count.count, count.top, count.bottom), (1, 'day', 'ago'));
    expect(_inCountdown(find.text('Tuesday, March 9, 2027')), findsOneWidget);
    expect(_inCountdown(find.text('Together now')), findsNothing);
    expect(_inCountdown(find.textContaining('Pick')), findsNothing);
    expect(_inCountdown(find.byType(TextButton)), findsNothing);
  });

  testWidgets('R7 off: the Round 6 wording', (tester) async {
    final g = _gateway(() => [_countdown(), _poll(const [])]);
    await _pump(tester, g, r7: false);
    expect(_inCountdown(find.text('Pick a date')), findsOneWidget);
    expect(
      _inCountdown(
        find.text('Lock a date in the poll and the countdown starts.'),
      ),
      findsOneWidget,
    );
    expect(find.text('Pick your dates'), findsNothing);
  });

  testWidgets('200% text, RTL: Lock it in visible, no overflow', (
    tester,
  ) async {
    final g = _gateway(
      () => [
        _countdown(),
        _poll([_option('o1', '2027-03-14', '2027-03-18', votes: _both)]),
      ],
    );
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData.fromView(
          tester.view,
        ).copyWith(textScaler: const TextScaler.linear(2)),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: planningTestApp(
            g,
            _screen,
            coupleName: 'Kofi & Ama',
            overrides: [planningClockProvider.overrideWithValue(() => _clock)],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final lock = find.byKey(const ValueKey('planning-countdown-lock'));
    await tester.ensureVisible(lock);
    await tester.pumpAndSettle();
    expect(lock.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
