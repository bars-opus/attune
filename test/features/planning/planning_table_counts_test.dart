// Planning workspace Round 6, Task 7: table answer counts and filters.
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/planning_table_counts.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';

final _en = AppLocalizationsEn();

const _cols = [
  PlanningTableColumn(key: 'c0', label: 'Name', type: PlanningColumnType.text),
  PlanningTableColumn(key: 'c3', label: 'Plus one', type: PlanningColumnType.check),
  PlanningTableColumn(
      key: 'c4',
      label: 'RSVP',
      type: PlanningColumnType.choice,
      options: ['Invited', 'Coming', 'Not coming', 'No reply']),
];

PlanningItem row(String id, Map<String, dynamic> cells) =>
    PlanningItem.fromJson({...fakeItemJson(id: id, text: ''), 'cells': cells});

final _rows = [
  row('r1', {'c0': 'Ama Owusu', 'c4': 'Coming', 'c3': true}),
  row('r2', {'c0': 'Kojo', 'c4': 'Coming'}),
  row('r3', {'c0': 'Esi', 'c4': 'Invited'}),
  row('r4', {'c0': 'Yaw', 'c4': 'Not coming'}),
  row('r5', {'c0': 'Abena'}),
];

void main() {
  test('counts per option in order, No answer when non-zero, ticks per check column', () {
    final counts = planningTableCounts(_en, _cols, _rows);
    expect([for (final c in counts) '${c.label} ${c.count}'],
        ['Plus one 1', 'Invited 1', 'Coming 2', 'Not coming 1', 'No reply 0', 'No answer 1']);
    expect(counts.last.isNoAnswer, isTrue);
    expect(counts.first.isCheck, isTrue);
  });

  test('a removed option counts as No answer; none at all → no No answer chip', () {
    final counts = planningTableCounts(_en, _cols, [row('a', {'c4': 'Maybe'}), row('b', {'c4': 'Coming'})]);
    expect(counts.where((c) => c.isNoAnswer).single.count, 1);
    final full = planningTableCounts(_en, _cols, [row('b', {'c4': 'Coming'})]);
    expect(full.where((c) => c.isNoAnswer), isEmpty);
  });

  test('filter by choice, No answer, check and query (case and accents ignored)', () {
    List<String> ids(List<PlanningItem> l) => [for (final r in l) r.id];
    expect(ids(planningTableFilter(_rows, choice: (columnKey: 'c4', value: 'Coming'))), ['r1', 'r2']);
    expect(ids(planningTableFilter(_rows, choice: (columnKey: 'c4', value: null), choiceOptions: _cols[2].options)),
        ['r5']);
    expect(ids(planningTableFilter(_rows, checkKey: 'c3')), ['r1']);
    expect(ids(planningTableFilter(_rows, query: 'ama')), ['r1']);
    expect(ids(planningTableFilter(_rows, query: 'Āma')), ['r1']);
    expect(ids(planningTableFilter(_rows, query: 'o', choice: (columnKey: 'c4', value: 'Coming'))), ['r1', 'r2']);
    expect(ids(planningTableFilter(_rows, query: 'zzz')), isEmpty);
    expect(planningFoldText('Ɔkɔɔ Ɛsi'), 'okoo esi');
  });
}
