// Round 1 Task 9: the row says it (planning_item_meta.dart and the
// checklist row): decorations only when set, Important first, who ticked
// it, Ask answers, hearts without numbers, flag off = today's row.
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_item_meta.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> _it(String id, String text, {String sortKey = 'V', Map<String, dynamic> extra = const {}}) =>
    {...fakeItemJson(id: id, text: text, sortKey: sortKey), ...extra};

FakePlanningGateway _gateway(List<Map<String, dynamic>> items) => FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [
            fakeBlockJson(id: 'c', payload: {'title': 'Packing'}, items: items),
          ]),
      'answer_planning_item_ask': (p) => _it(p['p_id'] as String, 'x', extra: {'version': 9}),
      'set_planning_item_cheer': (p) => _it(p['p_id'] as String, 'x', extra: {
            'checked_at': '2026-12-01T10:00:00Z',
            'checked_by': 'u-b',
            'cheered_by': [if (p['p_on'] == true) 'u-a'],
          }),
    });

Future<FakePlanningGateway> _open(WidgetTester tester, List<Map<String, dynamic>> items,
    {bool flag = true, double textScale = 1, bool showDone = false}) async {
  final g = _gateway(items);
  await tester.pumpWidget(MediaQuery(
    data: MediaQueryData(size: const Size(400, 800), textScaler: TextScaler.linear(textScale)),
    child: planningTestApp(g, _screen, workspaceR1: flag),
  ));
  await tester.pumpAndSettle();
  if (showDone) {
    final done = find.textContaining(RegExp(r'^\d+ done$'));
    await tester.ensureVisible(done);
    await tester.tap(done);
    await tester.pumpAndSettle();
  }
  return g;
}

String _ago(Duration d) => DateTime.now().toUtc().subtract(d).toIso8601String();

void main() {
  testWidgets('each decoration appears only when its field is set', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(tester, [
      _it('plain', 'Plain one', sortKey: 'a'),
      _it('rich', 'Rice', sortKey: 'b', extra: {
        'quantity': 2,
        'unit': 'kg',
        'notes': 'brown',
        'due_date': '2026-12-10',
        'repeat_rule': {'freq': 'weekly'},
        'subitems': [
          {'id': '00000000-0000-4000-8000-000000000001', 'text': 'a', 'done': true},
          {'id': '00000000-0000-4000-8000-000000000002', 'text': 'b', 'done': false},
          {'id': '00000000-0000-4000-8000-000000000003', 'text': 'c', 'done': false},
        ],
      }),
      _it('count', 'Eggs', sortKey: 'c', extra: {'quantity': 6}),
    ]);
    expect(find.text('2 kg Rice'), findsOneWidget);
    expect(find.text('6 × Eggs'), findsOneWidget);
    expect(find.text('Plain one'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Has notes')), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('1 of 3 steps done')), findsOneWidget);
    expect(find.byIcon(Icons.repeat_rounded), findsOneWidget);
    // The plain row has no meta line at all.
    final plainRow = find.ancestor(of: find.text('Plain one'), matching: find.byType(Column)).first;
    expect(find.descendant(of: plainRow, matching: find.byType(PlanningItemMeta)), findsNothing);
    handle.dispose();
  });

  testWidgets('Important sorts first within its section', (tester) async {
    await _open(tester, [
      _it('a', 'Apples', sortKey: 'a', extra: {'section': 'Fruit'}),
      _it('b', 'Bananas', sortKey: 'b', extra: {'section': 'Fruit', 'important': true}),
      _it('c', 'Cheese', sortKey: 'c', extra: {'section': 'Dairy'}),
      _it('d', 'Yoghurt', sortKey: 'd', extra: {'section': 'Dairy', 'important': true}),
    ]);
    double y(String t) => tester.getTopLeft(find.text(t)).dy;
    expect(y('Bananas'), lessThan(y('Apples')));
    expect(y('Apples'), lessThan(y('Yoghurt')), reason: 'sections keep their order');
    expect(y('Yoghurt'), lessThan(y('Cheese')));
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(2));
  });

  testWidgets('the ticked-by line uses the first name and a relative time', (tester) async {
    await _open(tester, [
      _it('t', 'Tent', extra: {'checked_at': _ago(const Duration(hours: 2)), 'checked_by': 'u-b'}),
    ], showDone: true);
    expect(find.text('Kofi ticked this - 2h ago'), findsOneWidget);
  });

  testWidgets('Accept and Hand back answer with the right version', (tester) async {
    final g = await _open(tester, [
      _it('k', 'Call the plumber', extra: {'assigned_to': 'u-a', 'asked_by': 'u-b', 'ask_state': 'pending', 'version': 4}),
    ]);
    expect(find.text('Kofi asked you'), findsOneWidget);
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    final accept = g.callsTo('answer_planning_item_ask').single;
    expect(accept['p_id'], 'k');
    expect(accept['p_version'], 4);
    expect(accept['p_accept'], isTrue);
  });

  testWidgets('Hand back takes an optional note', (tester) async {
    final g = await _open(tester, [
      _it('k', 'Call the plumber', extra: {'assigned_to': 'u-a', 'asked_by': 'u-b', 'ask_state': 'pending', 'version': 4}),
    ]);
    await tester.tap(find.text('Hand back'));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField)), 'Busy this week');
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Save')));
    await tester.pumpAndSettle();
    final back = g.callsTo('answer_planning_item_ask').single;
    expect(back['p_accept'], isFalse);
    expect(back['p_version'], 4);
    expect(back['p_note'], 'Busy this week');
  });

  testWidgets('the asker sees "Asked Kofi", then the hand-back with its note', (tester) async {
    await _open(tester, [
      _it('p', 'Bins', sortKey: 'a', extra: {'assigned_to': 'u-b', 'asked_by': 'u-a', 'ask_state': 'pending'}),
      _it('r', 'Gutters', sortKey: 'b',
          extra: {'assigned_to': 'u-a', 'asked_by': 'u-a', 'ask_state': 'returned', 'ask_note': 'Busy'}),
    ]);
    expect(find.text('Asked Kofi'), findsOneWidget);
    expect(find.text('Kofi handed this back: Busy'), findsOneWidget);
    expect(find.text('Accept'), findsNothing);
  });

  testWidgets("a heart on the partner's ticks only; it toggles; no numbers", (tester) async {
    final g = await _open(tester, [
      _it('p', 'Tent', sortKey: 'a', extra: {'checked_at': _ago(const Duration(days: 1)), 'checked_by': 'u-b'}),
      _it('m', 'Stove', sortKey: 'b',
          extra: {'checked_at': _ago(const Duration(days: 1)), 'checked_by': 'u-a', 'cheered_by': ['u-b']}),
    ], showDone: true);
    final heart = find.byTooltip('Send a heart');
    expect(heart, findsOneWidget, reason: "only Kofi's tick gets a heart button");
    expect(find.text('Kofi sent a heart'), findsOneWidget, reason: 'my own tick, hearted');
    expect(find.descendant(of: heart, matching: find.textContaining(RegExp(r'\d'))), findsNothing);
    await tester.tap(heart);
    await tester.pumpAndSettle();
    expect(g.callsTo('set_planning_item_cheer').single, {'p_id': 'p', 'p_on': true});
    expect(find.byTooltip('Heart sent'), findsOneWidget);
  });

  testWidgets("flag off: today's row", (tester) async {
    await _open(tester, [
      _it('k', 'Call the plumber', extra: {
        'assigned_to': 'u-a', 'asked_by': 'u-b', 'ask_state': 'pending', 'notes': 'x', 'quantity': 2, 'important': true,
      }),
    ], flag: false);
    expect(find.text('Call the plumber'), findsOneWidget);
    expect(find.text('Kofi asked you'), findsNothing);
    expect(find.byType(PlanningItemMeta), findsNothing);
    expect(find.byIcon(Icons.star_rounded), findsNothing);
  });

  testWidgets('large text: the meta line wraps without overflow', (tester) async {
    await _open(tester, [
      _it('k', 'Call the plumber about the kitchen tap', extra: {
        'assigned_to': 'u-a',
        'asked_by': 'u-b',
        'ask_state': 'pending',
        'notes': 'x',
        'due_date': '2026-12-10',
        'repeat_rule': {'freq': 'weekly'},
        'subitems': [
          {'id': '00000000-0000-4000-8000-000000000001', 'text': 'a', 'done': true},
        ],
      }),
    ], textScale: 2);
    expect(tester.takeException(), isNull);
    expect(find.text('Kofi asked you'), findsOneWidget);
  });
}
