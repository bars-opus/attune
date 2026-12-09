// Owner 2026-12-07: each idea carries an icon that fits it; names one icon.
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/planning/domain/planning_idea_icon.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

Map<String, dynamic> _pick(String id, String label, {bool matched = false}) => {
  ...fakeItemJson(id: id, text: label, sortKey: 'm$id'),
  'liked_by_me': matched,
  'matched': matched,
  'matched_at': matched ? '2026-12-01T10:00:00Z' : null,
};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('an icon from the idea\'s words', () {
    expect(planningIdeaIcon('Movie night at home'), Icons.movie_outlined);
    expect(planningIdeaIcon('Cook something new together'), Icons.soup_kitchen_outlined);
    expect(planningIdeaIcon('Picnic in the park'), Icons.park_outlined);
    expect(planningIdeaIcon('Sunset walk'), Icons.directions_walk_rounded);
    expect(planningIdeaIcon('Try a new restaurant'), Icons.restaurant_rounded);
    expect(planningIdeaIcon('Dance class'), Icons.music_note_rounded);
    expect(planningIdeaIcon('COFFEE date'), Icons.local_cafe_outlined, reason: 'any case');
    expect(planningIdeaIcon('Recook'), Icons.lightbulb_outline_rounded, reason: 'whole words only');
    expect(planningIdeaIcon('Something else'), Icons.lightbulb_outline_rounded);
  });

  test('each kind of idea has its own colour', () {
    expect(planningIdeaColor('Movie night at home'), 'violet');
    expect(planningIdeaColor('Cook something new together'), 'orange');
    expect(planningIdeaColor('Picnic in the park'), 'green');
    expect(planningIdeaColor('Sunset walk'), 'amber');
    expect(planningIdeaColor('Try a new restaurant'), 'rose');
    expect(planningIdeaColor('Dance class'), 'indigo');
    expect(planningIdeaColor('Something else'), 'slate');
  });

  testWidgets('idea rows are the app\'s row, with their icon, and divided', (t) async {
    final g = FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [
            fakeBlockJson(id: 'pk', type: 'pick_list', payload: {'title': 'Ideas', 'kind': 'ideas'}, items: [
              _pick('a', 'Movie night at home', matched: true),
              _pick('b', 'Cook something new together', matched: true),
              _pick('c', 'Sunset walk'),
              _pick('d', 'Dance class'),
              _pick('e', 'Something else'),
            ]),
          ]),
    });
    await t.pumpWidget(planningTestApp(g, const PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1')));
    await t.pumpAndSettle();
    expect(find.widgetWithText(InfoRowWidget, 'Sunset walk'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const ValueKey('pick-icon-c')), matching: find.byIcon(Icons.directions_walk_rounded)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byKey(const ValueKey('pick-icon-a')), matching: find.byIcon(Icons.movie_outlined)),
      findsOneWidget,
    );
    // Bigger, in the idea's own colour (owner 2026-12-07).
    final walk = t.widget<CircleAvatar>(find.descendant(of: find.byKey(const ValueKey('pick-icon-c')), matching: find.byType(CircleAvatar)));
    final movie = t.widget<CircleAvatar>(find.descendant(of: find.byKey(const ValueKey('pick-icon-a')), matching: find.byType(CircleAvatar)));
    expect(walk.radius, 20);
    expect(t.widget<Icon>(find.byIcon(Icons.directions_walk_rounded)).size, 22);
    final ctx = t.element(find.byKey(const ValueKey('pick-icon-c')));
    expect(walk.backgroundColor, planningTone(ctx, 'amber').container);
    expect(movie.backgroundColor, planningTone(ctx, 'violet').container);
    expect(t.widget<Icon>(find.byIcon(Icons.directions_walk_rounded)).color, planningTone(ctx, 'amber').onContainer);
    // A divider between rows, none under the last of each group: 1 + 2.
    expect(find.byType(AppDivider), findsNWidgets(3));
    expect(find.byKey(const ValueKey('pick-divider-a')), findsOneWidget);
    expect(find.byKey(const ValueKey('pick-divider-b')), findsNothing, reason: 'last match');
    expect(find.byKey(const ValueKey('pick-divider-e')), findsNothing, reason: 'last row');
  });
}
