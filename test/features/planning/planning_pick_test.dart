// Planning workspace Round 6, Task 7: the pick list's sections.
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_pick.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';

final _en = AppLocalizationsEn();

PlanningItem pick(String id, String label, {bool mine = false, String? matchedAt, String? note}) =>
    PlanningItem.fromJson({
      ...fakeItemJson(id: id, text: label),
      'notes': note,
      'liked_by_me': mine || matchedAt != null,
      'matched': matchedAt != null,
      'matched_at': matchedAt,
    });

final _items = [
  pick('a', 'Esi', matchedAt: '2026-12-01T10:00:00Z'),
  pick('b', 'Kwame', mine: true),
  pick('c', 'Ama', note: 'Born on Saturday'),
  pick('d', 'Yaa', matchedAt: '2026-12-04T10:00:00Z'),
  pick('e', 'Kojo'),
];

void main() {
  List<String> ids(List<PlanningItem> l) => [for (final i in l) i.id];

  test('matches first, newest match first; the rest keep list order', () {
    final g = planningPickGroups(_items);
    expect(ids(g.matches), ['d', 'a']);
    expect(ids(g.rest), ['b', 'c', 'e']);
  });

  test('mineOnly keeps only rows I hearted', () {
    final g = planningPickGroups(_items, mineOnly: true);
    expect(ids(g.matches), ['d', 'a']);
    expect(ids(g.rest), ['b']);
  });

  test('query matches the label or the note, accents ignored', () {
    expect(ids(planningPickGroups(_items, query: 'kw').rest), ['b']);
    expect(ids(planningPickGroups(_items, query: 'saturday').rest), ['c']);
    expect(ids(planningPickGroups(_items, query: 'ÉSI').matches), ['a']);
  });

  test('match labels', () {
    expect(planningPickMatchLabel(_en, PlanningPickKind.names), 'You both love this');
    expect(planningPickMatchLabel(_en, PlanningPickKind.ideas), 'You both liked this');
  });
}
