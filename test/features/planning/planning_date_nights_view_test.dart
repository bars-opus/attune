// Planning workspace Round 7, Task 9: Date nights — the ideas card, Surprise
// us, the past date nights log, and the ideas bank's limits.
import 'dart:async';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart';
import 'package:attune/features/planning/presentation/screens/planning_category_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

PlanningCategory _cat(String seedKey) => PlanningCategory.fromJson(
  fakeCategoryJson(
    id: 'c1',
    seedKey: seedKey,
    name: seedKey == 'date_nights' ? 'Date nights' : 'Trips',
  ),
);

Map<String, dynamic> _summary(String id, String title, {String? purpose}) => {
  'id': id,
  'title': title,
  'status': 'active',
  'last_activity_at': '2026-10-12T09:00:00Z',
  'pinned': false,
  'date_start': null,
  'date_end': null,
  'checklist_done': 0,
  'checklist_total': 0,
  'purpose': purpose,
};

Map<String, dynamic> _idea(String id, String label, {String? note}) => {
  ...fakeItemJson(id: id, text: label),
  'notes': note,
  'liked_by_me': true,
  'matched': true,
  'matched_at': '2026-12-01T10:00:00Z',
};

Map<String, dynamic> _logRow(
  String id,
  String title,
  String start, {
  String? place,
  String? loved,
}) => {
  'entry_id': id,
  'title': title,
  'status': 'done',
  'date_start': start,
  'date_end': null,
  'place_name': place,
  'loved': loved,
};

FakePlanningGateway _gateway({
  bool hasMatches = false,
  List<Map<String, dynamic>?> surprises = const [],
  List<Map<String, dynamic>> log = const [],
  Map<String, dynamic>? nextCursor,
  List<Map<String, dynamic>> moreLog = const [],
}) {
  var s = 0;
  return FakePlanningGateway({
    'mark_planning_category_seen': (_) => {'seen_at': '2026-10-12T09:00:00Z'},
    'list_planning_entries':
        (p) => {
          'entries':
              p['p_group'] == 'open'
                  ? [
                    _summary('bank', 'Date ideas', purpose: 'date_ideas'),
                    _summary('e9', 'Friday dinner'),
                  ]
                  : [
                    _summary('bank2', 'Date ideas', purpose: 'date_ideas'),
                    _summary('e8', 'Last Friday'),
                  ],
          'next_cursor': null,
        },
    'get_planning_date_nights':
        (_) => {
          'ideas_entry_id': 'bank',
          'ideas_block_id': 'pk',
          'has_matches': hasMatches,
        },
    'surprise_planning_date': (_) {
      final idea = surprises[s < surprises.length ? s : surprises.length - 1];
      s++;
      return {'idea': idea};
    },
    'list_planning_date_log':
        (p) =>
            p['p_before_id'] == null
                ? {'rows': log, 'next_cursor': nextCursor}
                : {'rows': moreLog, 'next_cursor': null},
    'create_planning_entry':
        (p) => fakeEntryDetailJson(
          id: p['p_id'] as String,
          title: p['p_title'] as String,
          seedKey: 'date_nights',
        ),
    'get_planning_entry':
        (p) => fakeEntryDetailJson(
          id: p['p_id'] as String,
          seedKey: 'date_nights',
          title: 'Opened plan',
        ),
  });
}

Future<void> _pump(
  WidgetTester tester,
  FakePlanningGateway g, {
  String seedKey = 'date_nights',
  bool r7 = true,
}) async {
  await tester.pumpWidget(
    planningTestApp(
      g,
      PlanningCategoryScreen(relationshipId: 'r1', category: _cat(seedKey)),
      workspaceR7: r7,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapShown(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Finder get _card => find.byKey(const ValueKey('planning-date-ideas-card'));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'no matches: the card, Surprise us off with its hint, no bank row',
    (tester) async {
      await _pump(tester, _gateway());
      expect(_card, findsOneWidget);
      expect(find.text('Date ideas'), findsOneWidget);
      expect(
        find.text(
          'Like ideas privately. Only the ones you both like show as matches.',
        ),
        findsOneWidget,
      );
      final surprise = tester.widget<AppButton>(
        find.widgetWithText(AppButton, 'Surprise us'),
      );
      expect(surprise.onPressed, isNull);
      expect(
        find.text('When you both like an idea, Surprise us can pick one.'),
        findsOneWidget,
      );
      // Only the card says "Date ideas": the bank isn't a row.
    expect(find.text('Date ideas'), findsOneWidget);
      expect(find.text('Friday dinner'), findsOneWidget);
      expect(find.text('Past date nights'), findsOneWidget);
      // No digits on the card.
      for (final t in tester.widgetList<Text>(
        find.descendant(of: _card, matching: find.byType(Text)),
      )) {
        expect(RegExp(r'\d').hasMatch(t.data ?? ''), isFalse, reason: t.data);
      }
    },
  );

  testWidgets('See ideas opens the bank', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await _tapShown(tester, find.text('See ideas'));
    expect(find.byType(PlanningEntryScreen), findsOneWidget);
    expect(g.callsTo('get_planning_entry').last['p_id'], 'bank');
  });

  testWidgets('Surprise us picking: a skeleton of the idea, not a spinner', (tester) async {
    final g = _gateway(hasMatches: true, surprises: [_idea('i1', 'Picnic in the park')]);
    final pick = Completer<Map<String, dynamic>>();
    g.handlers['surprise_planning_date'] = (_) => pick.future;
    await _pump(tester, g);
    final button = find.widgetWithText(AppButton, 'Surprise us');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(SchimmerSkeleton), findsWidgets);
    pick.complete({'idea': _idea('i1', 'Picnic in the park')});
    await tester.pumpAndSettle();
    expect(find.text('Picnic in the park'), findsOneWidget);
  });

  testWidgets('Surprise us shows a match; Another skips it', (tester) async {
    final g = _gateway(
      hasMatches: true,
      surprises: [
        _idea('i1', 'Picnic in the park', note: 'Bring the blue blanket'),
        _idea('i2', 'Cook something new'),
      ],
    );
    await _pump(tester, g);
    await _tapShown(tester, find.widgetWithText(AppButton, 'Surprise us'));
    expect(find.text('Picnic in the park'), findsOneWidget);
    expect(find.text('Bring the blue blanket'), findsOneWidget);
    expect(g.callsTo('surprise_planning_date').single['p_skip'], isNull);
    await _tapShown(tester, find.text('Another'));
    expect(g.callsTo('surprise_planning_date').last['p_skip'], 'i1');
    expect(find.text('Cook something new'), findsOneWidget);
    expect(find.text('Picnic in the park'), findsNothing);
  });

  testWidgets('Plan this date makes a plan from the template and opens it', (
    tester,
  ) async {
    final g = _gateway(
      hasMatches: true,
      surprises: [_idea('i1', 'Picnic in the park')],
    );
    await _pump(tester, g);
    await _tapShown(tester, find.widgetWithText(AppButton, 'Surprise us'));
    await _tapShown(tester, find.text('Plan this date'));
    final call = g.callsTo('create_planning_entry').single;
    expect(call['p_title'], 'Picnic in the park');
    expect(call['p_use_template'], isTrue);
    expect(call['p_category_id'], 'c1');
    expect(find.byType(PlanningEntryScreen), findsOneWidget);
  });

  testWidgets('a null reply: No matches right now, and only Close', (
    tester,
  ) async {
    final g = _gateway(hasMatches: true, surprises: [null]);
    await _pump(tester, g);
    await _tapShown(tester, find.widgetWithText(AppButton, 'Surprise us'));
    expect(find.text('No matches right now.'), findsOneWidget);
    expect(find.text('Another'), findsNothing);
    expect(find.text('Plan this date'), findsNothing);
    expect(find.text('Close'), findsOneWidget);
  });

  testWidgets('the log: rows with date and place, the loved line, paging', (
    tester,
  ) async {
    final g = _gateway(
      log: [
        _logRow(
          'p1',
          'Night market',
          '2026-03-14',
          place: 'Osu Night Market',
          loved: 'The kelewele',
        ),
        _logRow('p2', 'Movie night', '2026-02-20'),
      ],
      nextCursor: {'date': '2026-02-20', 'id': 'p2'},
      moreLog: [_logRow('p3', 'Beach walk', '2026-01-03')],
    );
    await _pump(tester, g);
    await _tapShown(tester, find.text('Past date nights'));
    expect(find.text('Night market'), findsOneWidget);
    expect(
      find.text(
        '${formatPlanningRange(DateTime(2026, 3, 14), null)} - Osu Night Market',
      ),
      findsOneWidget,
    );
    expect(find.text('The kelewele'), findsOneWidget);
    expect(
      find.text(formatPlanningRange(DateTime(2026, 2, 20), null)),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(find.text('Beach walk'), findsOneWidget);
    final more = g.callsTo('list_planning_date_log').last;
    expect(more['p_before_id'], 'p2');
    expect(more['p_before_date'], '2026-02-20');
    // No count of date nights anywhere (the title is the only mention).
    expect(
      find.textContaining(RegExp(r'\d+\s+(date|dates|nights)')),
      findsNothing,
    );
    await _tapShown(tester, find.text('Night market'));
    expect(g.callsTo('get_planning_entry').last['p_id'], 'p1');
  });

  testWidgets('the log empty state', (tester) async {
    await _pump(tester, _gateway());
    await _tapShown(tester, find.text('Past date nights'));
    expect(find.text("Date nights you've had will show here."), findsOneWidget);
  });

  testWidgets('R7 off: no card, no log row, the bank lists as a plan', (
    tester,
  ) async {
    await _pump(tester, _gateway(), r7: false);
    expect(_card, findsNothing);
    expect(find.text('Past date nights'), findsNothing);
    expect(find.text('Date ideas'), findsOneWidget);
  });

  testWidgets('Done & archived never lists the bank (final review M4)', (
    tester,
  ) async {
    await _pump(tester, _gateway());
    await tester.tap(find.byTooltip('Category options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done & archived'));
    await tester.pumpAndSettle();
    expect(find.text('Last Friday'), findsOneWidget);
    expect(find.text('Date ideas'), findsNothing);
  });

  testWidgets('Trips: no card', (tester) async {
    await _pump(tester, _gateway(), seedKey: 'trips');
    expect(_card, findsNothing);
    expect(find.text('Past date nights'), findsNothing);
  });

  group('the bank plan', () {
    FakePlanningGateway bank({String? purpose = 'date_ideas'}) =>
        FakePlanningGateway({
          'get_planning_entry':
              (_) => fakeEntryDetailJson(
                title: 'Date ideas',
                seedKey: 'date_nights',
                categoryName: 'Date nights',
                purpose: purpose,
                blocks: [
                  fakeBlockJson(
                    id: 'pk',
                    type: 'pick_list',
                    payload: {'title': 'Date ideas', 'kind': 'ideas'},
                    items: [
                      {
                        ...fakeItemJson(id: 'i1', text: 'Picnic in the park'),
                        'liked_by_me': false,
                        'matched': false,
                        'matched_at': null,
                      },
                    ],
                  ),
                ],
              ),
          'create_planning_entry':
              (p) => fakeEntryDetailJson(
                id: p['p_id'] as String,
                title: p['p_title'] as String,
              ),
        });

    Future<void> open(
      WidgetTester tester,
      FakePlanningGateway g, {
      bool r7 = true,
    }) async {
      await tester.pumpWidget(
        planningTestApp(
          g,
          const PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1'),
          workspaceR7: r7,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('no Done, Put away or Start next one', (tester) async {
      await open(tester, bank());
      await tester.tap(find.byTooltip('Plan options'));
      await tester.pumpAndSettle();
      expect(find.text('Mark done'), findsNothing);
      expect(find.text('Put away gently'), findsNothing);
      expect(find.text('Start next one'), findsNothing);
    });

    testWidgets('R7 off: the ordinary menu', (tester) async {
      await open(tester, bank(), r7: false);
      await tester.tap(find.byTooltip('Plan options'));
      await tester.pumpAndSettle();
      expect(find.text('Mark done'), findsOneWidget);
      expect(find.text('Start next one'), findsOneWidget);
    });

    testWidgets('an idea row offers Plan this date, and it makes the plan', (
      tester,
    ) async {
      final g = bank();
      await open(tester, g);
      await _tapShown(tester, find.text('Picnic in the park'));
      await _tapShown(tester, find.text('Plan this date'));
      final call = g.callsTo('create_planning_entry').single;
      expect(call['p_title'], 'Picnic in the park');
      expect(call['p_use_template'], isTrue);
    });

    testWidgets('an ordinary ideas list has no Plan this date', (tester) async {
      await open(tester, bank(purpose: null));
      await _tapShown(tester, find.text('Picnic in the park'));
      expect(find.text('Plan this date'), findsNothing);
    });
  });

  testWidgets('200% text, RTL: card buttons wrap, sheet buttons, log rows', (
    tester,
  ) async {
    final g = _gateway(
      hasMatches: true,
      surprises: [_idea('i1', 'Picnic in the park')],
      log: [
        _logRow(
          'p1',
          'Night market',
          '2026-03-14',
          place: 'Osu Night Market',
          loved: 'The kelewele, and the walk home along the water',
        ),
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
            PlanningCategoryScreen(
              relationshipId: 'r1',
              category: _cat('date_nights'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _tapShown(tester, find.widgetWithText(AppButton, 'Surprise us'));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Plan this date'));
    expect(find.text('Plan this date').hitTestable(), findsOneWidget);
    await _tapShown(tester, find.text('Close'));
    await _tapShown(tester, find.text('Past date nights'));
    expect(tester.takeException(), isNull);
    expect(find.text('Night market'), findsOneWidget);
  });
}
