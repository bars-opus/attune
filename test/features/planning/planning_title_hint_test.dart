import 'package:attune/features/planning/domain/planning_title_hint.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const templates = [
    'trips',
    'events',
    'date_nights',
    'goals',
    'groceries',
    'home_bills',
    'baby',
    'family',
    'wedding',
    'wishlist',
    'diet',
    'everyday',
    'next_visit',
    'notes',
    'todos',
  ];

  test('each kind of plan has its own example title (owner 2026-12-12)', () {
    final hints = {for (final t in templates) t: planningTitleHint(t)};
    expect(hints.values.toSet(), hasLength(templates.length));
    expect(hints['trips'], 'Lisbon in May');
    expect(hints['events'], "Harold's 30th birthday");
  });

  test(
    'a category of their own, or one not known yet, gets a plain example',
    () {
      expect(planningTitleHint(null), isNotEmpty);
      expect(planningTitleHint('something_new'), planningTitleHint(null));
      expect(planningTitleHint(null), isNot('Lisbon in May'));
    },
  );
}
