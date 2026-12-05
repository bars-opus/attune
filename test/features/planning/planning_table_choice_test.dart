// Planning workspace Round 6, Task 9: choice columns, the counts row and
// search on a table.
import 'package:attune/core/ui/glass/glass_select.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

const _rsvp = ['Invited', 'Coming', 'Not coming', 'No reply'];

Map<String, dynamic> _guest(String id, String name, {String? rsvp, bool plus = false, int? gift}) => {
      ...fakeItemJson(id: id, text: '', sortKey: 'm$id'),
      'cells': {'c0': name, if (rsvp != null) 'c4': rsvp, if (plus) 'c3': true, if (gift != null) 'c6': gift},
    };

List<Map<String, dynamic>> _wedding() => [
      _guest('g1', 'Ama Owusu', rsvp: 'Coming', plus: true, gift: 1000),
      _guest('g2', 'Kojo', rsvp: 'Coming', gift: 2000),
      _guest('g3', 'Esi', rsvp: 'Invited'),
      _guest('g4', 'Yaw', rsvp: 'Not coming'),
      _guest('g5', 'Abena'),
    ];

FakePlanningGateway _gateway({List<Map<String, dynamic>>? rows, bool money = false}) => FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(seedKey: 'wedding', blocks: [
            fakeBlockJson(id: 't', type: 'table', payload: {
              'title': 'Guests',
              'columns': [
                {'key': 'c0', 'label': 'Name', 'type': 'text'},
                {'key': 'c4', 'label': 'RSVP', 'type': 'choice', 'options': _rsvp},
                {'key': 'c3', 'label': 'Plus one', 'type': 'check'},
                if (money) {'key': 'c6', 'label': 'Gift', 'type': 'money'},
              ],
            }, items: rows ?? _wedding()),
          ]),
      'update_planning_block': (p) =>
          fakeBlockJson(id: 't', type: 'table', payload: p['p_payload'] as Map<String, dynamic>, version: 2),
      'save_planning_rich_item': (p) => {...fakeItemJson(id: p['p_id'] as String), 'cells': p['p_fields']['cells']},
    });

Future<void> _pump(WidgetTester tester, FakePlanningGateway g, {bool r6 = true}) async {
  await tester.pumpWidget(planningTestApp(g, _screen, workspaceR6: r6));
  await tester.pumpAndSettle();
}

int _rowCount(WidgetTester tester) => find.byKey(const ValueKey('planning-table-row')).evaluate().length;

Future<void> _tapShown(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _openColumns(WidgetTester tester) => _tapShown(tester, find.byTooltip('Edit columns'));

void main() {
  testWidgets('column editor: Choice with Yes/No saves its options', (tester) async {
    final g = _gateway(rows: const []);
    await _pump(tester, g);
    await _openColumns(tester);
    await _tapShown(tester, find.text('Add column'));
    await tester.enterText(find.widgetWithText(AppTextFormField, 'Column 4'), 'Vegan');
    await tester.tap(find.byType(GlassSelect<PlanningColumnType>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choice').last);
    await tester.pumpAndSettle();
    await _tapShown(tester, find.text('Add option').last);
    await tester.enterText(find.widgetWithText(AppTextFormField, 'Option 1').last, 'Yes');
    await _tapShown(tester, find.text('Add option').last);
    await tester.enterText(find.widgetWithText(AppTextFormField, 'Option 2').last, 'No');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final cols = (g.callsTo('update_planning_block').single['p_payload'] as Map)['columns'] as List;
    expect(cols.last, {'key': 'c5', 'label': 'Vegan', 'type': 'choice', 'options': ['Yes', 'No']});
    expect((cols[1] as Map)['options'], _rsvp, reason: 'an existing choice column keeps its options');
  });

  testWidgets('column editor: duplicate options and no options are refused; an option in use cannot go',
      (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await _openColumns(tester);
    // "Coming" is used by rows: its remove is disabled.
    final remove = find.byKey(const ValueKey('planning-option-remove-c4-1'));
    expect(tester.widget<IconButton>(remove).onPressed, isNull);
    expect(find.byTooltip('In use'), findsWidgets);
    await tester.enterText(find.byKey(const ValueKey('planning-option-c4-3')), 'Coming');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Options must differ'), findsOneWidget);
    expect(g.callsTo('update_planning_block'), isEmpty);
  });

  testWidgets('column editor: renaming an option in use carries the rows\' answers (final review M3)', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await _openColumns(tester);
    // "Coming" (used by two rows) becomes "Attending"; it stays protected while typed over.
    await tester.enterText(find.byKey(const ValueKey('planning-option-c4-1')), 'Attending');
    await tester.pump();
    expect(tester.widget<IconButton>(find.byKey(const ValueKey('planning-option-remove-c4-1'))).onPressed, isNull);
    // "Invited" and "No reply" swap names.
    await tester.enterText(find.byKey(const ValueKey('planning-option-c4-0')), 'No reply');
    await tester.enterText(find.byKey(const ValueKey('planning-option-c4-3')), 'Invited');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final payload = g.callsTo('update_planning_block').single['p_payload'] as Map;
    expect(((payload['columns'] as List)[1] as Map)['options'], ['No reply', 'Attending', 'Not coming', 'Invited']);
    expect(payload['renames'], {
      'c4': {'Invited': 'No reply', 'Coming': 'Attending', 'No reply': 'Invited'},
    });
  });

  testWidgets('column editor: no rename, no renames sent; an option in use can\'t be left blank', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await _openColumns(tester);
    await tester.enterText(find.byKey(const ValueKey('planning-option-c4-1')), ' ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Name every option in use'), findsOneWidget);
    expect(g.callsTo('update_planning_block'), isEmpty);
    await tester.enterText(find.byKey(const ValueKey('planning-option-c4-1')), 'Coming ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((g.callsTo('update_planning_block').single['p_payload'] as Map).containsKey('renames'), isFalse);
  });

  testWidgets('row editor: a choice offers its options plus No answer; picking sends the cell', (tester) async {
    final g = _gateway();
    await _pump(tester, g);
    await _tapShown(tester, find.text('Abena'));
    await tester.tap(find.byKey(const ValueKey('planning-table-choice-c4')));
    await tester.pumpAndSettle();
    for (final o in [..._rsvp, 'No answer']) {
      expect(find.text(o), findsWidgets, reason: o);
    }
    await tester.tap(find.text('Coming').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((g.callsTo('save_planning_rich_item').single['p_fields'] as Map)['cells']['c4'], 'Coming');
  });

  testWidgets('counts row: chips per answer, tapping filters, counts stay for all rows', (tester) async {
    await _pump(tester, _gateway());
    for (final c in ['Coming 2', 'Invited 1', 'Not coming 1', 'No reply 0', 'No answer 1', 'Plus one 1']) {
      expect(find.text(c), findsOneWidget, reason: c);
    }
    expect(_rowCount(tester), 5);
    await tester.tap(find.text('Coming 2'));
    await tester.pumpAndSettle();
    expect(_rowCount(tester), 2);
    expect(find.text('Coming 2'), findsOneWidget, reason: 'counts cover all rows');
    expect(find.text('Invited 1'), findsOneWidget);
    await tester.tap(find.text('Coming 2'));
    await tester.pumpAndSettle();
    expect(_rowCount(tester), 5);
  });

  testWidgets('search appears past 20 rows, combines with a chip, and says when nothing matches', (tester) async {
    final rows = [
      for (var n = 0; n < 25; n++) _guest('g$n', n == 3 ? 'Ama Owusu' : 'Guest $n', rsvp: n.isEven ? 'Coming' : null),
    ];
    await _pump(tester, _gateway(rows: rows));
    expect(find.byType(SearchFormField), findsOneWidget);
    await tester.enterText(find.descendant(of: find.byType(SearchFormField), matching: find.byType(EditableText)), 'ama');
    await tester.pumpAndSettle();
    expect(_rowCount(tester), 1);
    await tester.tap(find.text('Coming 13'));
    await tester.pumpAndSettle();
    expect(find.text('No rows match'), findsOneWidget, reason: 'Ama (row 3) has no answer');
  });

  testWidgets('money totals stay the all-rows sum while filtered, with a footnote', (tester) async {
    await _pump(tester, _gateway(money: true));
    expect(find.text('Totals are for all rows'), findsNothing);
    await tester.tap(find.text('Invited 1'));
    await tester.pumpAndSettle();
    expect(_rowCount(tester), 1);
    expect(find.text('Totals are for all rows'), findsOneWidget);
    expect(find.byKey(const ValueKey('planning-table-total')), findsOneWidget);
  });

  testWidgets('R6 off: no Choice type, no counts or search; the row editor still offers the options',
      (tester) async {
    final g = _gateway();
    await _pump(tester, g, r6: false);
    expect(find.text('Coming 2'), findsNothing);
    expect(find.byType(SearchFormField), findsNothing);
    await _tapShown(tester, find.text('Abena'));
    expect(find.byKey(const ValueKey('planning-table-choice-c4')), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await _openColumns(tester);
    await tester.tap(find.byType(GlassSelect<PlanningColumnType>).first);
    await tester.pumpAndSettle();
    // Only the RSVP column's own picker says Choice; the menu offers none.
    expect(find.text('Choice'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final cols = (g.callsTo('update_planning_block').single['p_payload'] as Map)['columns'] as List;
    expect(cols[1], {'key': 'c4', 'label': 'RSVP', 'type': 'choice', 'options': _rsvp},
        reason: 'an existing choice column is never lost');
  });

  testWidgets('200% text, RTL: counts wrap, editor Save visible, no overflow', (tester) async {
    final g = _gateway();
    await tester.pumpWidget(MediaQuery(
      data: MediaQueryData.fromView(tester.view).copyWith(textScaler: const TextScaler.linear(2)),
      child: Directionality(textDirection: TextDirection.rtl, child: planningTestApp(g, _screen)),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _tapShown(tester, find.text('Esi', skipOffstage: false));
    await tester.ensureVisible(find.text('Save'));
    expect(find.text('Save'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
