// Planning workspace Round 7, Task 7: a table grouped by day (a trip's
// itinerary), the "Group by day" switch, and table payload writes that keep
// every key.
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

const _cols = [
  {'key': 'c4', 'label': 'Day', 'type': 'date'},
  {'key': 'c1', 'label': 'Plan', 'type': 'text'},
  {'key': 'c3', 'label': 'Cost', 'type': 'money'},
];

Map<String, dynamic> _row(String id, String plan, {String? day}) => {
  ...fakeItemJson(id: id, text: '', sortKey: 'm$id'),
  'cells': {'c1': plan, if (day != null) 'c4': day},
};

List<Map<String, dynamic>> _trip() => [
  _row('r1', 'Beach', day: '2026-03-14'),
  _row('r2', 'Market', day: '2026-03-16'),
  _row('r3', 'Museum'),
];

FakePlanningGateway _gateway({
  List<Map<String, dynamic>>? rows,
  String? groupBy = 'c4',
  List<Map<String, dynamic>> columns = _cols,
}) => FakePlanningGateway({
  'get_planning_entry':
      (_) => fakeEntryDetailJson(
        seedKey: 'trips',
        blocks: [
          fakeBlockJson(
            id: 'd1',
            type: 'date',
            payload: {'title': 'Trip dates'},
            dateStart: '2026-03-14',
            dateEnd: '2026-03-16',
          ),
          fakeBlockJson(
            id: 't',
            type: 'table',
            payload: {
              'title': 'Itinerary',
              if (groupBy != null) 'group_by': groupBy,
              'columns': columns,
            },
            items: rows ?? _trip(),
          ),
        ],
      ),
  'update_planning_block':
      (p) => fakeBlockJson(
        id: 't',
        type: 'table',
        payload: p['p_payload'] as Map<String, dynamic>,
        version: 2,
      ),
  'save_planning_rich_item':
      (p) => {
        ...fakeItemJson(id: p['p_id'] as String),
        'cells': p['p_fields']['cells'],
      },
});

Future<void> _pump(
  WidgetTester tester,
  FakePlanningGateway g, {
  bool r7 = true,
}) async {
  await tester.pumpWidget(planningTestApp(g, _screen, workspaceR7: r7));
  await tester.pumpAndSettle();
}

Future<void> _tapShown(WidgetTester tester, Finder f) async {
  // Centred: a Trips plan's bar floats over the top of the list.
  await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

double _y(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text, skipOffstage: false)).dy;

Map _payload(FakePlanningGateway g) =>
    g.callsTo('update_planning_block').single['p_payload'] as Map;

void main() {
  testWidgets(
    'grouped: every trip day in order, the empty one too, undated last',
    (tester) async {
      await _pump(tester, _gateway());
      const headers = [
        'Day 1 - Sat, 14 Mar',
        'Day 2 - Sun, 15 Mar',
        'Day 3 - Mon, 16 Mar',
        'No day yet',
      ];
      for (final h in headers) {
        expect(find.text(h, skipOffstage: false), findsOneWidget, reason: h);
      }
      for (var i = 1; i < headers.length; i++) {
        expect(_y(tester, headers[i]), greaterThan(_y(tester, headers[i - 1])));
      }
      expect(_y(tester, 'Beach'), greaterThan(_y(tester, headers[0])));
      expect(_y(tester, 'Beach'), lessThan(_y(tester, headers[1])));
      expect(_y(tester, 'Market'), greaterThan(_y(tester, headers[2])));
      expect(_y(tester, 'Museum'), greaterThan(_y(tester, headers[3])));
      // "Add to this day" under each dated day, not under "No day yet".
      expect(
        find.text('Add to this day', skipOffstage: false),
        findsNWidgets(3),
      );
      expect(
        tester.getSemantics(
          find.text('Day 2 - Sun, 15 Mar', skipOffstage: false),
        ),
        containsSemantics(isHeader: true),
      );
    },
  );

  testWidgets(
    'Add to this day prefills the day and inserts after the previous day',
    (tester) async {
      final g = _gateway();
      await _pump(tester, g);
      await _tapShown(
        tester,
        find.byKey(const ValueKey('planning-day-add-2026-03-15')),
      );
      expect(
        find.text(MyDateFormat.toDate(DateTime(2026, 3, 15))),
        findsOneWidget,
      );
      await tester.enterText(
        find.widgetWithText(AppTextFormField, 'Plan'),
        'Hike',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final call = g.callsTo('save_planning_rich_item').single;
      expect((call['p_fields'] as Map)['cells']['c4'], '2026-03-15');
      expect((call['p_fields'] as Map)['cells']['c1'], 'Hike');
      expect(call['p_after_id'], 'r1');
      // It shows under Day 2.
      expect(
        _y(tester, 'Hike'),
        greaterThan(_y(tester, 'Day 2 - Sun, 15 Mar')),
      );
      expect(_y(tester, 'Hike'), lessThan(_y(tester, 'Day 3 - Mon, 16 Mar')));
    },
  );

  testWidgets('Add to this day on a day with rows inserts after its last row', (
    tester,
  ) async {
    final g = _gateway(
      rows: [
        _row('r1', 'Beach', day: '2026-03-14'),
        _row('r4', 'Dinner', day: '2026-03-14'),
        _row('r2', 'Market', day: '2026-03-16'),
      ],
    );
    await _pump(tester, g);
    await _tapShown(
      tester,
      find.byKey(const ValueKey('planning-day-add-2026-03-14')),
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(g.callsTo('save_planning_rich_item').single['p_after_id'], 'r4');
  });

  for (final r7 in [true, false]) {
    testWidgets('column save keeps group_by (R7 ${r7 ? 'on' : 'off'})', (
      tester,
    ) async {
      final g = _gateway();
      await _pump(tester, g, r7: r7);
      await _tapShown(tester, find.byTooltip('Edit columns'));
      await tester.enterText(
        find.widgetWithText(AppTextFormField, 'Column 2'),
        'Activity',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final p = _payload(g);
      expect(p['group_by'], 'c4');
      expect(p['title'], 'Itinerary');
      expect(((p['columns'] as List)[1] as Map)['label'], 'Activity');
    });
  }

  testWidgets('removing the day column ungroups', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await _tapShown(tester, find.byTooltip('Edit columns'));
    await tester.tap(find.byTooltip('Remove column').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final p = _payload(g);
    expect(p.containsKey('group_by'), isTrue);
    expect(p['group_by'], isNull);
  });

  testWidgets(
    'Group by day on a plain table with a date column sends group_by',
    (tester) async {
      final g = _gateway(groupBy: null);
      await _pump(tester, g);
      expect(find.text('No day yet', skipOffstage: false), findsNothing);
      await _tapShown(tester, find.byTooltip('Edit columns'));
      await _tapShown(tester, find.text('Group by day'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(_payload(g)['group_by'], 'c4');
    },
  );

  testWidgets('switching Group by day off sends group_by null', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await _tapShown(tester, find.byTooltip('Edit columns'));
    await _tapShown(tester, find.text('Group by day'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final p = _payload(g);
    expect(p.containsKey('group_by'), isTrue);
    expect(p['group_by'], isNull);
  });

  testWidgets('no date column: no Group by day', (tester) async {
    final g = _gateway(
      groupBy: null,
      columns: const [
        {'key': 'c1', 'label': 'Plan', 'type': 'text'},
      ],
      rows: [_row('r1', 'Beach')],
    );
    await _pump(tester, g);
    await _tapShown(tester, find.byTooltip('Edit columns'));
    expect(find.text('Group by day'), findsNothing);
  });

  testWidgets('search shows matching rows under their days, no empty days', (
    tester,
  ) async {
    final rows = [
      _row('r1', 'Beach day', day: '2026-03-14'),
      for (var i = 0; i < 20; i++) _row('x$i', 'Walk $i', day: '2026-03-14'),
      _row('r2', 'Beach bar', day: '2026-03-16'),
    ];
    await _pump(tester, _gateway(rows: rows));
    final search = find.descendant(
      of: find.byType(SearchFormField),
      matching: find.byType(TextField),
    );
    await Scrollable.ensureVisible(tester.element(search), alignment: 0.5);
    await tester.enterText(search, 'beach');
    await tester.pumpAndSettle();
    expect(
      find.text('Day 1 - Sat, 14 Mar', skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text('Day 3 - Mon, 16 Mar', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Day 2 - Sun, 15 Mar', skipOffstage: false), findsNothing);
    expect(find.text('Walk 3', skipOffstage: false), findsNothing);
    expect(find.text('Beach bar', skipOffstage: false), findsOneWidget);
  });

  testWidgets('R7 off: a flat grid, no headers, no switch', (tester) async {
    final g = _gateway();
    await _pump(tester, g, r7: false);
    expect(find.text('No day yet', skipOffstage: false), findsNothing);
    expect(find.text('Add to this day', skipOffstage: false), findsNothing);
    expect(
      find.byKey(const ValueKey('planning-table-row'), skipOffstage: false),
      findsNWidgets(3),
    );
    await _tapShown(tester, find.byTooltip('Edit columns'));
    expect(find.text('Group by day'), findsNothing);
  });

  testWidgets('200% text, RTL: headers wrap, Add visible, no overflow', (
    tester,
  ) async {
    final g = _gateway();
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData.fromView(
          tester.view,
        ).copyWith(textScaler: const TextScaler.linear(2)),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: planningTestApp(g, _screen),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final add = find.byKey(const ValueKey('planning-day-add-2026-03-15'));
    // Below the Trips cover at 200%: scrolled to, then centred.
    await tester.scrollUntilVisible(add, 200, scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(add), alignment: 0.5);
    await tester.pumpAndSettle();
    expect(add.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // Owner 2026-12-07: a table with rows sits in a flat card, and each day's
  // rows are closed by a line above its "Add to this day".
  testWidgets('a table with rows sits in a flat card', (tester) async {
    await _pump(tester, _gateway());
    final card = find.ancestor(
      of: find.byKey(const ValueKey('planning-table-grid')),
      matching: find.byType(CardInkWell),
    );
    expect(card, findsOneWidget);
    expect(tester.widget<CardInkWell>(card).elevation, 0);
    expect(
      find.ancestor(of: card, matching: find.byType(Dismissible)),
      findsNothing,
      reason: 'its rows own the swipe, not the card',
    );
  });

  testWidgets("a line closes each day's rows above Add to this day", (tester) async {
    await _pump(tester, _gateway());
    final add = tester.widget<Container>(find.byKey(const ValueKey('day-add-2026-03-14')));
    final border = (add.decoration! as BoxDecoration).border! as Border;
    expect(border.top.style, BorderStyle.solid);
    expect(border.top.width, greaterThan(0));
  });
}
