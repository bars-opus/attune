// Memories Round 2 (owner 2026-12-07): a date night opens from the calendar
// as the date itself; its row leads with the Date nights heart, a trip's
// with the Trips plane; other plans keep the plain calendar icon.
import 'package:attune/features/planning/data/planning_models.dart';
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
}
