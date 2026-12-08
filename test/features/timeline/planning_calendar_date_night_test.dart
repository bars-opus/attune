// Memories Round 2 (owner 2026-12-07): a date night opens from the calendar
// as the date itself; its row leads with the Date nights heart, a trip's
// with the Trips plane; other plans keep the plain calendar icon.
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/timeline/presentation/widgets/planning_day_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

PlanningCalendarEntry _row(
  String title,
  String? key, {
  PlanningCalendarKind kind = PlanningCalendarKind.date,
}) => PlanningCalendarEntry.fromJson({
  'entry_kind': kind == PlanningCalendarKind.date ? 'date' : 'item',
  'entry_id': 'e-$title',
  'item_id': kind == PlanningCalendarKind.date ? null : 'i-$title',
  'entry_date': '2026-12-20',
  'title': title,
  'is_complete': false,
  'category_key': key,
});

void main() {
  test('a calendar row knows its category', () {
    expect(_row('Sushi', 'date_nights').categoryKey, 'date_nights');
    expect(_row('Bali', null).categoryKey, isNull);
  });

  testWidgets(
    'a date night leads with the heart; other plans with the calendar',
    (t) async {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlanningDaySection(
              relationshipId: 'r1',
              entries: [
                _row('Sushi', 'date_nights'),
                _row('Bali', 'trips'),
                _row('Wedding', 'weddings'),
                _row(
                  'Book table',
                  'date_nights',
                  kind: PlanningCalendarKind.item,
                ),
              ],
            ),
          ),
        ),
      );
      Icon leading(String title) => t.widget<Icon>(
        find
            .descendant(
              of: find.widgetWithText(ListTile, title),
              matching: find.byType(Icon),
            )
            .first,
      );
      expect(leading('Sushi').icon, Icons.favorite_rounded);
      expect(leading('Bali').icon, Icons.flight_rounded, reason: 'a trip shows as a trip');
      expect(leading('Wedding').icon, Icons.event_outlined);
      expect(
        leading('Book table').icon,
        Icons.check_box_outlined,
        reason: 'a to-do stays a to-do',
      );
    },
  );
}
