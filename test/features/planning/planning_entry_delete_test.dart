// A plan's own ⋮ glass menu deletes it (owner 2026-12-12): the plan closes,
// and the screen under it says so with Undo, as a long-pressed row does.
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

FakePlanningGateway _gateway({String? purpose}) => FakePlanningGateway({
  'get_planning_entry':
      (_) => fakeEntryDetailJson(blocks: const [], purpose: purpose),
  'delete_planning_entry': (_) => {'deleted': true},
  'restore_planning_entry':
      (p) => {'entry': fakeEntryDetailJson(id: p['p_id'] as String)['entry']},
});

/// A screen that opens the plan, so the plan has somewhere to close to.
Widget _host() => Builder(
  builder:
      (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed:
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder:
                        (_) => const PlanningEntryScreen(
                          relationshipId: 'r1',
                          entryId: 'e1',
                        ),
                  ),
                ),
            child: const Text('Open plan'),
          ),
        ),
      ),
);

Future<void> _openMenu(WidgetTester t, FakePlanningGateway g) async {
  await t.pumpWidget(planningTestApp(g, _host()));
  await t.pumpAndSettle();
  await t.tap(find.text('Open plan'));
  await t.pumpAndSettle();
  await t.tap(find.byTooltip('Plan options'));
  await t.pumpAndSettle();
}

/// Delete is the menu's last row; the test font's wide letters wrap the
/// rows above it, so the menu scrolls to it.
Future<void> _tapDelete(WidgetTester t) async {
  await t.ensureVisible(find.text('Delete'));
  await t.pumpAndSettle();
  await t.tap(find.text('Delete'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets(
    'Delete in the plan menu deletes it, closes it, and offers Undo',
    (t) async {
      final g = _gateway();
      await _openMenu(t, g);
      await _tapDelete(t);

      expect(g.callsTo('delete_planning_entry').single, {'p_id': 'e1'});
      expect(find.byType(PlanningEntryScreen), findsNothing);
      expect(find.text('Open plan'), findsOneWidget);
      expect(find.text('Deleted Saturday shop'), findsOneWidget);

      await t.tap(find.text('Undo'));
      await t.pumpAndSettle();
      expect(g.callsTo('restore_planning_entry').single, {'p_id': 'e1'});
    },
  );

  testWidgets('a failed delete keeps the plan open and says so', (t) async {
    final g = _gateway();
    g.handlers['delete_planning_entry'] = (_) => throw Exception('offline');
    await _openMenu(t, g);
    await _tapDelete(t);

    expect(find.byType(PlanningEntryScreen), findsOneWidget);
    expect(find.textContaining('Deleted'), findsNothing);
  });

  testWidgets('the Date nights ideas bank has no Delete', (t) async {
    final g = _gateway(purpose: 'date_ideas');
    await _openMenu(t, g); // Round 7 is on in the harness
    expect(find.text('Delete'), findsNothing);
  });
}
