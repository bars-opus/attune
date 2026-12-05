// Planning workspace Round 7, Task 6: the models, the repository calls and
// the flag (plan docs/superpowers/plans/2026-12-05-planning-workspace-round7.md).
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/planning_workspace_flag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

void main() {
  test('the entry and its summary carry purpose; the bank is marked', () {
    final d = PlanningEntryDetail.fromJson(
      fakeEntryDetailJson(purpose: 'date_ideas', seedKey: 'date_nights'),
    );
    expect(d.entry.purpose, 'date_ideas');
    expect(d.entry.isDateBank, isTrue);
    final plain = PlanningEntryDetail.fromJson(fakeEntryDetailJson());
    expect(plain.entry.purpose, isNull);
    expect(plain.entry.isDateBank, isFalse);
    final s = PlanningEntrySummary.fromJson({
      'id': 'e1',
      'title': 'Date ideas',
      'status': 'active',
      'last_activity_at': '2026-12-05T10:00:00Z',
      'date_start': null,
      'date_end': null,
      'checklist_done': 0,
      'checklist_total': 0,
      'purpose': 'date_ideas',
    });
    expect(s.isDateBank, isTrue);
    expect(s.copyWith(pinned: true).isDateBank, isTrue);
  });

  test('a table block reads group_by; absent is null', () {
    final b = PlanningBlock.fromJson(
      fakeBlockJson(
        id: 'b',
        type: 'table',
        payload: {
          'title': 'Itinerary',
          'group_by': 'c4',
          'columns': [
            {'key': 'c4', 'label': 'Day', 'type': 'date'},
          ],
        },
      ),
    );
    expect(b.groupBy, 'c4');
    expect(
      PlanningBlock.fromJson(
        fakeBlockJson(id: 'c', type: 'table', payload: {'columns': []}),
      ).groupBy,
      isNull,
    );
  });

  test('date nights and the log parse', () {
    final n = PlanningDateNights.fromJson({
      'ideas_entry_id': 'e9',
      'ideas_block_id': 'b9',
      'has_matches': true,
    });
    expect((n.ideasEntryId, n.ideasBlockId, n.hasMatches), ('e9', 'b9', true));
    final none = PlanningDateNights.fromJson({
      'ideas_entry_id': 'e9',
      'ideas_block_id': null,
      'has_matches': false,
    });
    expect(none.ideasBlockId, isNull);
    final page = PlanningDateLogPage.fromJson({
      'rows': [
        {
          'entry_id': 'e1',
          'title': 'Osu',
          'status': 'active',
          'date_start': '2026-11-14',
          'date_end': null,
          'place_name': 'Osu Night Market',
          'loved': 'The jollof',
        },
        {
          'entry_id': 'e2',
          'title': 'Beach',
          'status': 'done',
          'date_start': '2026-10-01',
          'date_end': '2026-10-03',
          'place_name': null,
          'loved': null,
        },
      ],
      'next_cursor': {'date': '2026-10-01', 'id': 'e2'},
    });
    expect(page.rows.first.placeName, 'Osu Night Market');
    expect(page.rows.first.loved, 'The jollof');
    expect(page.rows.first.dateStart, DateTime(2026, 11, 14));
    expect(page.rows.last.dateEnd, DateTime(2026, 10, 3));
    expect(page.rows.last.placeName, isNull);
    expect(
      (page.nextDate, page.nextId, page.hasMore),
      (DateTime(2026, 10, 1), 'e2', true),
    );
    final end = PlanningDateLogPage.fromJson({'rows': [], 'next_cursor': null});
    expect(end.hasMore, isFalse);
  });

  test('the repository sends the date night RPCs', () async {
    final g = FakePlanningGateway({
      'get_planning_date_nights':
          (p) => {
            'ideas_entry_id': 'e9',
            'ideas_block_id': 'b9',
            'has_matches': false,
          },
      'surprise_planning_date':
          (p) =>
              p['p_skip'] == null
                  ? {'idea': fakeItemJson(id: 'i1', text: 'Sunset walk')}
                  : {'idea': null},
      'list_planning_date_log': (p) => {'rows': [], 'next_cursor': null},
    });
    final repo = PlanningRepository(g);
    expect((await repo.getDateNights('c1')).ideasEntryId, 'e9');
    expect(g.callsTo('get_planning_date_nights').single, {
      'p_category_id': 'c1',
    });
    expect((await repo.surpriseDate('c1'))!.text, 'Sunset walk');
    expect(await repo.surpriseDate('c1', skip: 'i1'), isNull);
    expect(g.callsTo('surprise_planning_date'), [
      {'p_category_id': 'c1', 'p_skip': null},
      {'p_category_id': 'c1', 'p_skip': 'i1'},
    ]);
    await repo.listDateLog('c1');
    await repo.listDateLog(
      'c1',
      beforeDate: DateTime(2026, 10, 1),
      beforeId: 'e2',
      limit: 10,
    );
    expect(g.callsTo('list_planning_date_log'), [
      {
        'p_category_id': 'c1',
        'p_before_date': null,
        'p_before_id': null,
        'p_limit': 30,
      },
      {
        'p_category_id': 'c1',
        'p_before_date': '2026-10-01',
        'p_before_id': 'e2',
        'p_limit': 10,
      },
    ]);
  });

  test('the R7 providers read the flag', () async {
    for (final on in [true, false]) {
      final c = ProviderContainer(
        overrides: planningOverrides(FakePlanningGateway(), workspaceR7: on),
      );
      addTearDown(c.dispose);
      expect(kPlanningWorkspaceR7Flag, 'planning_workspace_r7');
      expect(await c.read(planningWorkspaceR7Provider.future), on);
      expect(c.read(planningWorkspaceR7OnProvider), on);
    }
  });

  test('the log provider pages with the cursor', () async {
    final g = FakePlanningGateway({
      'list_planning_date_log':
          (p) =>
              p['p_before_id'] == null
                  ? {
                    'rows': [
                      {
                        'entry_id': 'e1',
                        'title': 'Osu',
                        'status': 'active',
                        'date_start': '2026-11-14',
                      },
                    ],
                    'next_cursor': {'date': '2026-11-14', 'id': 'e1'},
                  }
                  : {
                    'rows': [
                      {
                        'entry_id': 'e1',
                        'title': 'Osu',
                        'status': 'active',
                        'date_start': '2026-11-14',
                      },
                      {
                        'entry_id': 'e2',
                        'title': 'Beach',
                        'status': 'done',
                        'date_start': '2026-10-01',
                      },
                    ],
                    'next_cursor': null,
                  },
      'get_planning_date_nights':
          (p) => {
            'ideas_entry_id': 'e9',
            'ideas_block_id': 'b9',
            'has_matches': true,
          },
    });
    final c = ProviderContainer(overrides: planningOverrides(g));
    addTearDown(c.dispose);
    const args = (relationshipId: 'r1', categoryId: 'c1');
    final sub = c.listen(planningDateLogProvider(args), (_, __) {});
    addTearDown(sub.close);
    final first = await c.read(planningDateLogProvider(args).future);
    expect([for (final r in first.rows) r.entryId], ['e1']);
    expect(first.hasMore, isTrue);
    await c.read(planningDateLogProvider(args).notifier).loadMore();
    final next = c.read(planningDateLogProvider(args)).value!;
    expect([for (final r in next.rows) r.entryId], ['e1', 'e2']);
    expect(next.hasMore, isFalse);
    expect(g.callsTo('list_planning_date_log').last['p_before_id'], 'e1');
    expect(
      (await c.read(planningDateNightsProvider(args).future)).hasMatches,
      isTrue,
    );
  });
}
