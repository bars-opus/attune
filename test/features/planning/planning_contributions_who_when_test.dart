// Planning workspace Round 5, Task 10: each contribution says who added it
// and when — never a total per person.
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
final _today = DateUtils.dateOnly(DateTime.now());
final _mine = DateTime(_today.year, _today.month, _today.day, 9, 15);
final _theirs = DateTime(_today.year, _today.month, _today.day - 3, 12);

Map<String, dynamic> _goal({bool more = false}) => {
  ...fakeBlockJson(
    id: 'g',
    type: 'progress',
    payload: {'mode': 'numeric', 'unit': 'count'},
    items: [
      {
        ...fakeItemJson(id: 'c1', text: 'Morning run'),
        'amount_minor': 2,
        'created_by': 'u-b',
        'created_at': _theirs.toUtc().toIso8601String(),
      },
      {
        ...fakeItemJson(id: 'c2', text: ''),
        'amount_minor': 3,
        'created_by': 'u-a',
        'created_at': _mine.toUtc().toIso8601String(),
      },
      {
        ...fakeItemJson(id: 'c3', text: ''),
        'amount_minor': 1,
        'created_by': 'u-gone',
        'created_at': _theirs.toUtc().toIso8601String(),
      },
    ],
  ),
  'target_minor': 20,
  'items_more': more,
  'computed': {'mode': 'numeric', 'current': 6},
};

Future<void> _open(
  WidgetTester t,
  Map<String, dynamic> block, {
  bool r5 = true,
}) async {
  final g = FakePlanningGateway({
    'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [block]),
  });
  await t.pumpWidget(planningTestApp(g, _screen, workspaceR5: r5));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('who and when under each contribution', (t) async {
    await _open(t, _goal());
    expect(
      find.text(MyDateFormat.join(['You', MyDateFormat.toTime(_mine)])),
      findsOneWidget,
    );
    expect(
      find.text(MyDateFormat.join(['Kofi', MyDateFormat.toDateShort(_theirs)])),
      findsOneWidget,
    );
    expect(
      find.text(
        MyDateFormat.join(['Someone', MyDateFormat.toDateShort(_theirs)]),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('contribution-c1')), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(r'^\+2, added by Kofi, ')),
      findsOneWidget,
    );
  });

  testWidgets('no per-person total', (t) async {
    await _open(t, _goal());
    final texts = [
      for (final w in t.widgetList<Text>(find.byType(Text)))
        w.data ?? w.textSpan?.toPlainText() ?? '',
    ];
    final bad = RegExp(
      r'\b(you|kofi|ama)\b.*\d+ (added|total)',
      caseSensitive: false,
    );
    expect(texts.where(bad.hasMatch), isEmpty);
  });

  testWidgets('more than 60: says only the latest are shown', (t) async {
    await _open(t, _goal(more: true));
    expect(find.text('Showing the latest 60'), findsOneWidget);
  });

  testWidgets('Round 5 off: no second line', (t) async {
    await _open(t, _goal(), r5: false);
    expect(find.textContaining('You'), findsNothing);
    expect(find.textContaining('Kofi'), findsNothing);
  });
}
