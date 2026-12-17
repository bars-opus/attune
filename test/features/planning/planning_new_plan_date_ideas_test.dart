import 'package:attune/i10n/generated/app_localizations.dart';
// New plan in Date nights (owner 2026-12-07): the + stays fast for couples
// who know what they're doing, and helps the ones who don't. The title
// suggests library ideas (a picked one fills "The plan" with what it is and
// things to try), and "Need an idea? Browse ideas" opens the ideas.
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/domain/date_idea_library.dart';
import 'package:attune/features/planning/presentation/screens/planning_category_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _l = lookupAppLocalizations(const Locale('en'));

PlanningCategory _cat(String seedKey) => PlanningCategory.fromJson(
  fakeCategoryJson(
    id: 'c1',
    seedKey: seedKey,
    name: seedKey == 'date_nights' ? 'Date nights' : 'Trips',
  ),
);

final _planText = {
  ...fakeBlockJson(
    id: 'tx',
    type: 'text',
    payload: {
      'delta': [
        {'insert': 'The plan'},
        {
          'insert': '\n',
          'attributes': {'header': 2},
        },
        {'insert': '\n'},
      ],
    },
  ),
  'plain_text': 'The plan\n',
};

FakePlanningGateway _gateway() => FakePlanningGateway({
  'mark_planning_category_seen': (_) => {'seen_at': '2026-10-12T09:00:00Z'},
  'list_planning_entries': (_) => {'entries': [], 'next_cursor': null},
  'get_planning_date_nights':
      (_) => {
        'ideas_entry_id': 'bank',
        'ideas_block_id': 'pk',
        'has_matches': false,
      },
  'list_planning_date_log': (_) => {'rows': [], 'next_cursor': null},
  'create_planning_entry':
      (p) => fakeEntryDetailJson(
        id: p['p_id'] as String,
        title: p['p_title'] as String,
        seedKey: 'date_nights',
        blocks: [_planText],
      ),
  'update_planning_block':
      (p) => {..._planText, 'payload': p['p_payload'], 'version': 2},
  'get_planning_entry':
      (p) =>
          fakeEntryDetailJson(id: p['p_id'] as String, seedKey: 'date_nights'),
});

Future<FakePlanningGateway> _open(
  WidgetTester t, {
  String seedKey = 'date_nights',
}) async {
  final g = _gateway();
  await t.pumpWidget(
    planningTestApp(
      g,
      PlanningCategoryScreen(relationshipId: 'r1', category: _cat(seedKey)),
    ),
  );
  await t.pumpAndSettle();
  await t.tap(find.byTooltip('New plan'));
  await t.pumpAndSettle();
  return g;
}

Future<void> _type(WidgetTester t, String text) async {
  await t.enterText(find.byType(TextField).first, text);
  await t.pumpAndSettle();
}

/// Next, then Skip on "When's the date?".
Future<void> _create(WidgetTester t) async {
  await t.tap(find.text('Next'));
  await t.pumpAndSettle();
  await t.tap(find.text('Skip'));
  await t.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('dateIdeaSuggestions', () {
    test('a word starting with what was typed; title starts first', () {
      final s = dateIdeaSuggestions(_l, 'bowl');
      expect(s.first.title(_l), 'Bowling');
    });

    test('one letter, or a title that already is an idea: none', () {
      expect(dateIdeaSuggestions(_l, 'b'), isEmpty);
      expect(dateIdeaSuggestions(_l, 'Bowling'), isEmpty);
    });

    test('at most three', () {
      expect(dateIdeaSuggestions(_l, 'st').length, lessThanOrEqualTo(3));
    });
  });

  group('dateIdeaPlanDelta', () {
    test(
      'the heading stays; the idea follows, its things to do as bullets',
      () {
        final idea = dateIdeaNamed('Bowling')!;
        final d = dateIdeaPlanDelta(
          _l,
          (_planText['payload'] as Map)['delta'] as List,
          idea,
        );
        expect(d.take(2).toList(), [
          {'insert': 'The plan'},
          {
            'insert': '\n',
            'attributes': {'header': 2},
          },
        ]);
        expect(d[2], {'insert': '${idea.about(_l)}\n'});
        expect(
          d.where((o) => (o['attributes'] as Map?)?['list'] == 'bullet').length,
          idea.activities(_l).length,
        );
        expect(
          d.last['insert'],
          '\n',
          reason: 'a Quill document ends with a newline',
        );
      },
    );
  });

  testWidgets('typing suggests ideas; picking one fills The plan', (t) async {
    final g = await _open(t);
    await _type(t, 'bowl');
    final row = find.byKey(const ValueKey('new-plan-idea-bowling'));
    expect(row, findsOneWidget);
    await t.tap(row);
    await t.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('new-plan-idea-suggestions')),
      findsNothing,
      reason: 'picked: no more suggestions',
    );
    expect(find.byKey(const ValueKey('new-plan-idea-picked')), findsOneWidget);
    await _create(t);
    expect(g.callsTo('create_planning_entry').single['p_title'], 'Bowling');
    final update = g.callsTo('update_planning_block').single;
    expect(update['p_id'], 'tx');
    final delta = (update['p_payload'] as Map)['delta'] as List;
    expect(
      delta.any(
        (o) => (o as Map)['insert'] == '${dateIdeaNamed('Bowling')!.about(_l)}\n',
      ),
      isTrue,
    );
    expect(find.byType(PlanningEntryScreen), findsOneWidget);
  });

  testWidgets('changing the title after picking: a plain plan, nothing added', (
    t,
  ) async {
    final g = await _open(t);
    await _type(t, 'bowl');
    await t.tap(find.byKey(const ValueKey('new-plan-idea-bowling')));
    await t.pumpAndSettle();
    await _type(t, 'Bowling with Sam and Ama');
    expect(find.byKey(const ValueKey('new-plan-idea-picked')), findsNothing);
    await _create(t);
    expect(g.callsTo('create_planning_entry'), hasLength(1));
    expect(g.callsTo('update_planning_block'), isEmpty);
  });

  testWidgets('a title of their own: no suggestions, nothing added', (t) async {
    final g = await _open(t);
    await _type(t, 'Dinner at Nobu');
    expect(
      find.byKey(const ValueKey('new-plan-idea-suggestions')),
      findsNothing,
    );
    await _create(t);
    expect(g.callsTo('update_planning_block'), isEmpty);
  });

  testWidgets(
    'Need an idea? Browse ideas closes the sheet and opens the ideas',
    (t) async {
      final g = await _open(t);
      final browse = find.byKey(const ValueKey('new-plan-browse-ideas'));
      expect(find.text('Need an idea? Browse ideas'), findsOneWidget);
      await t.tap(browse);
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('new-plan-browse-ideas')), findsNothing, reason: 'the sheet closed');
      expect(g.callsTo('create_planning_entry'), isEmpty);
      expect(find.byType(PlanningEntryScreen), findsOneWidget);
      expect(g.callsTo('get_planning_entry').last['p_id'], 'bank');
    },
  );

  testWidgets('another category: no suggestions, no Browse ideas', (t) async {
    await _open(t, seedKey: 'trips');
    await _type(t, 'bowl');
    expect(
      find.byKey(const ValueKey('new-plan-idea-suggestions')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('new-plan-browse-ideas')), findsNothing);
  });
}
