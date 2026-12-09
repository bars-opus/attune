// "Start a plan" from the calendar's + (owner 2026-12-08): pick which kind
// of plan, then that category opens straight into its New plan sheet.
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/screens/planning_category_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_category_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

FakePlanningGateway _gateway() => FakePlanningGateway({
  'get_planning_home':
      (_) => {
        'categories': [
          fakeCategoryJson(
            id: 'c1',
            seedKey: 'trips',
            name: 'Trips',
            icon: 'plane',
            color: 'teal',
          ),
          fakeCategoryJson(
            id: 'c2',
            seedKey: 'goals',
            name: 'Goals',
            icon: 'flag',
          ),
          fakeCategoryJson(id: 'c3', name: 'Old stuff', hidden: true),
        ],
      },
  'mark_planning_category_seen': (_) => {'seen_at': '2026-10-12T09:00:00Z'},
  'list_planning_entries': (_) => {'entries': [], 'next_cursor': null},
  'get_planning_entry': (p) => fakeEntryDetailJson(id: p['p_id'] as String),
});

Widget _host() => Builder(
  builder:
      (context) => Scaffold(
        body: TextButton(
          onPressed: () => startPlanningPlan(context, relationshipId: 'r1'),
          child: const Text('start'),
        ),
      ),
);

void main() {
  testWidgets('lists the categories Planning shows, hidden ones left out', (
    t,
  ) async {
    await t.pumpWidget(planningTestApp(_gateway(), _host()));
    await t.tap(find.text('start'));
    await t.pumpAndSettle();
    expect(find.text('Start a plan'), findsOneWidget);
    expect(find.text('Trips'), findsOneWidget);
    expect(find.text('Goals'), findsOneWidget);
    expect(find.text('Old stuff'), findsNothing);
    expect(find.byIcon(Icons.flight_rounded), findsOneWidget);
  });

  testWidgets('picking one opens that category with its New plan sheet', (
    t,
  ) async {
    await t.pumpWidget(planningTestApp(_gateway(), _host()));
    await t.tap(find.text('start'));
    await t.pumpAndSettle();
    await t.tap(find.text('Trips'));
    await t.pumpAndSettle();
    // The short beat after the slide (a timer, not a frame).
    await t.pump(const Duration(milliseconds: 200));
    await t.pumpAndSettle();
    final screen = t.widget<PlanningCategoryScreen>(
      find.byType(PlanningCategoryScreen),
    );
    expect(screen.category.id, 'c1');
    expect(screen.startNew, isTrue);
    // The New plan sheet's title page is up, ready for a name.
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('the New plan sheet waits until the screen has slid in', (
    t,
  ) async {
    await t.pumpWidget(planningTestApp(_gateway(), _host()));
    await t.tap(find.text('start'));
    await t.pumpAndSettle();
    await t.tap(find.text('Trips'));
    // Mid-slide: the screen is coming in, the sheet isn't (owner
    // 2026-12-08: the two together glitched).
    await t.pump();
    await t.pump(const Duration(milliseconds: 150));
    expect(find.byType(PlanningCategoryScreen), findsOneWidget);
    expect(find.text('Next'), findsNothing);
    await t.pumpAndSettle();
    // Slid in; then the beat, then the sheet.
    expect(find.text('Next'), findsNothing);
    await t.pump(const Duration(milliseconds: 200));
    await t.pumpAndSettle();
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('dismissed: nothing opens', (t) async {
    await t.pumpWidget(planningTestApp(_gateway(), _host()));
    await t.tap(find.text('start'));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(20, 20));
    await t.pumpAndSettle();
    expect(find.byType(PlanningCategoryScreen), findsNothing);
  });

  testWidgets('opened normally, the category does not start a plan by itself', (
    t,
  ) async {
    final cat = PlanningCategory.fromJson(
      fakeCategoryJson(id: 'c1', seedKey: 'trips', name: 'Trips'),
    );
    await t.pumpWidget(
      planningTestApp(
        _gateway(),
        PlanningCategoryScreen(relationshipId: 'r1', category: cat),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Next'), findsNothing);
  });
}
