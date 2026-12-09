import 'dart:async';

import 'package:attune/core/notes/note_search.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:attune/features/planning/data/planning_repository.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

/// A plan as search_planning_entries returns it: the entry summary, its
/// category, and the words around the match.
Map<String, dynamic> _hit(String id, String title, DateTime at, {String excerpt = '', String category = 'Trips'}) => {
  'id': id,
  'title': title,
  'status': 'active',
  'last_activity_at': at.toUtc().toIso8601String(),
  'pinned': false,
  'date_start': null,
  'date_end': null,
  'checklist_done': 0,
  'checklist_total': 0,
  'category': {'id': 'cat-$category', 'name': category, 'icon': 'plane', 'color': 'teal'},
  'excerpt': excerpt,
};

final _now = DateTime.now();

FakePlanningGateway _gateway({RpcHandler? search}) => FakePlanningGateway({
  'get_planning_home': (_) => {
    'categories': [fakeCategoryJson(id: 'c1', seedKey: 'trips', name: 'Trips', icon: 'plane', color: 'teal')],
  },
  'list_planning_recent': (_) => {'entries': <Object>[], 'next_cursor': null},
  'search_planning_entries': search ??
      (p) {
        final q = (p['p_query'] as String).toLowerCase();
        final all = [
          _hit('e1', 'Lisbon', _now.subtract(const Duration(hours: 1)), excerpt: 'Pack the blue jacket.'),
          _hit('e2', 'Accra weekend', _now.subtract(const Duration(days: 2)), excerpt: 'Sunscreen', category: 'Home'),
        ];
        final hits = [
          for (final h in all)
            if ('${h['title']} ${h['excerpt']}'.toLowerCase().contains(q)) h,
        ];
        return {'results': hits, 'has_more': false, 'next_cursor': null};
      },
});

Finder get _field => find.descendant(of: find.byType(AppBar), matching: find.byType(SearchFormField));
Finder get _circle => find.byTooltip('Search plans');

Future<void> _open(WidgetTester t, FakePlanningGateway g) async {
  await t.pumpWidget(planningTestApp(g, const PlanningHomeScreen(relationshipId: 'r1')));
  await t.pumpAndSettle();
  await t.tap(_circle);
  await t.pumpAndSettle();
}

Future<void> _search(WidgetTester t, String q) async {
  await t.enterText(_field, q);
  await t.pump();
  await t.pump(NoteSearchResults.debounce);
  await t.pumpAndSettle();
}

void main() {
  test('the repository searches the couple\'s plans and maps each hit, with the next page', () async {
    final at = DateTime.utc(2026, 12, 6, 9);
    final g = FakePlanningGateway({
      'search_planning_entries': (_) => {
        'results': [_hit('e1', 'Lisbon', at, excerpt: 'blue jacket')],
        'has_more': true,
        'next_cursor': {'at': at.toIso8601String(), 'id': 'e1'},
      },
    });
    final repo = PlanningRepository(g);
    final page = await repo.searchEntries('r1', 'jacket');
    expect(g.callsTo('search_planning_entries').single, {
      'p_relationship_id': 'r1',
      'p_query': 'jacket',
      'p_before_at': null,
      'p_before_id': null,
      'p_limit': 20,
    });
    expect(page.results.single.recent.entry.title, 'Lisbon');
    expect(page.results.single.recent.categoryName, 'Trips');
    expect(page.results.single.excerpt, 'blue jacket');
    expect(page.hasMore, isTrue);
    await repo.searchEntries('r1', 'jacket', after: page.results.single);
    expect(g.callsTo('search_planning_entries').last['p_before_at'], at.toIso8601String());
    expect(g.callsTo('search_planning_entries').last['p_before_id'], 'e1');
  });

  testWidgets('the search circle sits beside help and turns the app bar into the field', (t) async {
    await t.pumpWidget(planningTestApp(_gateway(), const PlanningHomeScreen(relationshipId: 'r1')));
    await t.pumpAndSettle();
    expect(_circle, findsOneWidget);
    expect(t.getTopLeft(_circle).dx, lessThan(t.getTopLeft(find.byTooltip('About the couples journal')).dx));
    await t.tap(_circle);
    await t.pumpAndSettle();
    expect(_field, findsOneWidget);
    // The page is the search: the prompt, not the tabs; no help or circle.
    expect(find.text('Search your couples journal'), findsOneWidget);
    expect(find.text('Trips'), findsNothing);
    expect(_circle, findsNothing);
    expect(find.byTooltip('About the couples journal'), findsNothing);
  });

  testWidgets('typing finds plans: title, category and day, the matched words', (t) async {
    await _open(t, _gateway());
    await _search(t, 'jacket');
    expect(find.text('Lisbon'), findsOneWidget);
    expect(find.text('Accra weekend'), findsNothing);
    expect(
      find.text(MyDateFormat.join(['Trips', planningRowDate(_now.subtract(const Duration(hours: 1)), DateTime.now())])),
      findsOneWidget,
    );
    expect(find.textContaining('Pack the blue jacket.', findRichText: true), findsOneWidget);
  });

  testWidgets('rows shaped like results while the first search runs, never a spinner', (t) async {
    final gate = Completer<Object>();
    await _open(t, _gateway(search: (_) => gate.future));
    await t.enterText(_field, 'lis');
    await t.pump();
    await t.pump(NoteSearchResults.debounce);
    await t.pump();
    expect(find.byType(NoteSearchSkeleton), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    gate.complete({'results': <Object>[], 'has_more': false, 'next_cursor': null});
    await t.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
  });

  testWidgets('offline: says so, with Try again', (t) async {
    await _open(t, _gateway(search: (_) => throw Exception('offline')));
    await _search(t, 'lis');
    expect(find.text('Search needs a connection.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('a result opens its plan; coming back keeps the search', (t) async {
    final g = _gateway();
    g.handlers['get_planning_entry'] = (_) => fakeEntryDetailJson(id: 'e1');
    await _open(t, g);
    await _search(t, 'jacket');
    await t.tap(find.text('Lisbon'));
    await t.pumpAndSettle();
    expect(find.byType(PlanningEntryScreen), findsOneWidget);
    final before = g.callsTo('search_planning_entries').length;
    await t.pageBack();
    await t.pumpAndSettle();
    expect(_field, findsOneWidget);
    expect(find.text('Lisbon'), findsOneWidget);
    // Searched again at once: the plan may have changed.
    expect(g.callsTo('search_planning_entries').length, greaterThan(before));
  });

  testWidgets('Cancel closes the search and the journal is back', (t) async {
    await _open(t, _gateway());
    await _search(t, 'jacket');
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(_field, findsNothing);
    expect(find.text('Trips'), findsWidgets);
    expect(_circle, findsOneWidget);
  });

  testWidgets('going back closes the search, not the journal', (t) async {
    await _open(t, _gateway());
    final dynamic widgetsAppState = t.state(find.byType(WidgetsApp));
    await widgetsAppState.didPopRoute();
    await t.pumpAndSettle();
    expect(_field, findsNothing);
    expect(find.byType(PlanningHomeScreen), findsOneWidget);
    expect(_circle, findsOneWidget);
  });

  testWidgets('Show more asks for the next page after the last plan shown', (t) async {
    final g = _gateway(search: (p) {
      final page = p['p_before_id'] == null;
      final hits = [
        for (var i = page ? 0 : 20; i < (page ? 20 : 23); i++)
          _hit('e$i', 'Plan $i', _now.subtract(Duration(hours: i)), excerpt: 'plan words'),
      ];
      return {
        'results': hits,
        'has_more': page,
        'next_cursor': page ? {'at': hits.last['last_activity_at'], 'id': hits.last['id']} : null,
      };
    });
    await _open(t, g);
    await _search(t, 'plan');
    final list = find.ancestor(of: find.text('Plan 0'), matching: find.byType(Scrollable)).first;
    await t.scrollUntilVisible(find.text('Show more'), 400, scrollable: list);
    await t.tap(find.text('Show more'));
    await t.pumpAndSettle();
    expect(g.callsTo('search_planning_entries').last['p_before_id'], 'e19');
    expect(find.text('Show more'), findsNothing);
    expect(find.text('Plan 22', skipOffstage: false), findsOneWidget);
  });
}
