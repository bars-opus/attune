// Owner 2026-12-04: "Pinning an item should move it to the top of the list
// and keep it there until it's unpinned, and animate it from its current
// position to the top." Recent (the Planning home's card and See all) now
// does what a category's plans do: pinned plans first, gliding there in
// real time, back to their activity place when unpinned.
import 'dart:async';

import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_home_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_recent_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _now = DateTime.now();

/// A plan as Recent lists it; plan `i` was last worked on `i` hours ago.
Map<String, dynamic> _recent(String id, {bool pinned = false}) => {
  'id': id,
  'title': 'Plan $id',
  'status': 'active',
  'last_activity_at':
      _now.subtract(Duration(hours: int.parse(id))).toUtc().toIso8601String(),
  'pinned': pinned,
  'date_start': null,
  'date_end': null,
  'checklist_done': 0,
  'checklist_total': 0,
  'category': {'id': 'c1', 'name': 'Trips', 'icon': 'plane', 'color': 'teal'},
};

/// Recent as the server answers it now: pinned plans in `pinned` (newest
/// pin first) and never in `entries`. [legacy]: as an older server did,
/// every plan in `entries` by activity, no `pinned` key.
FakePlanningGateway _gateway(
  int count, {
  List<String> pinned = const [],
  bool legacy = false,
}) {
  final ids = [for (var i = 0; i < count; i++) '$i'];
  final pins = [...pinned]; // newest pin first
  final deleted = <String>{};
  return FakePlanningGateway({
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
          ],
        },
    'list_planning_recent': (p) {
      final limit = (p['p_limit'] as int?) ?? 30;
      final live = [for (final id in ids) if (!deleted.contains(id)) id];
      if (legacy) {
        return {
          'entries': [
            for (final id in live.take(limit))
              _recent(id, pinned: pins.contains(id)),
          ],
          'next_cursor': null,
        };
      }
      return {
        'entries': [
          for (final id in live.where((id) => !pins.contains(id)).take(limit))
            _recent(id),
        ],
        'pinned': [
          for (final id in pins)
            if (!deleted.contains(id)) _recent(id, pinned: true),
        ],
        'next_cursor': null,
      };
    },
    'pin_planning_entry': (p) {
      final id = p['p_id'] as String;
      pins.remove(id);
      if (p['p_pinned'] as bool) pins.insert(0, id);
      return {'entry': fakeEntryDetailJson(id: id)['entry']};
    },
    'delete_planning_entry': (p) {
      deleted.add(p['p_id'] as String);
      return {'deleted': true};
    },
    'restore_planning_entry': (p) {
      deleted.remove(p['p_id'] as String);
      return {'entry': fakeEntryDetailJson(id: p['p_id'] as String)['entry']};
    },
  });
}

const _seeAll = PlanningRecentScreen(relationshipId: 'r1');
const _home = PlanningHomeScreen(relationshipId: 'r1');

/// The copy of a row flying between sections.
final _traveller = find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == '_Traveller',
);

double _y(WidgetTester t, String text) =>
    t.getTopLeft(find.text(text).first).dy;

/// The titles on screen, top to bottom.
List<String> _order(WidgetTester t) {
  final rows =
      find
          .textContaining(RegExp(r'^Plan \d+$'))
          .evaluate()
          .map((e) => (e.widget as Text).data!)
          .toSet()
          .toList();
  rows.sort((a, b) => _y(t, a).compareTo(_y(t, b)));
  return rows;
}

Future<void> _menu(WidgetTester t, String row, String action) async {
  await t.longPress(find.text(row));
  await t.pumpAndSettle();
  await t.tap(find.text(action));
  await t.pump(); // the change
  await t.pump(); // its first frame
}

void main() {
  group('See all', () {
    testWidgets('Pin glides the plan up into Pinned and it ends first', (
      t,
    ) async {
      final g = _gateway(4);
      await t.pumpWidget(planningTestApp(g, _seeAll));
      await t.pumpAndSettle();
      expect(find.text('Pinned'), findsNothing);
      final from = _y(t, 'Plan 3');
      await _menu(t, 'Plan 3', 'Pin');
      await t.pump(const Duration(milliseconds: 120));
      final flying = find.descendant(
        of: _traveller,
        matching: find.text('Plan 3'),
      );
      expect(
        flying,
        findsOneWidget,
        reason: 'it travels, not closes here and pops up there',
      );
      final mid = t.getTopLeft(flying).dy;
      await t.pumpAndSettle();
      expect(find.text('Pinned'), findsOneWidget);
      final to = _y(t, 'Plan 3');
      expect(mid, inExclusiveRange(to, from));
      expect(_order(t), ['Plan 3', 'Plan 0', 'Plan 1', 'Plan 2']);
      expect(_y(t, 'Pinned'), lessThan(to));
      expect(_traveller, findsNothing);
      expect(g.callsTo('pin_planning_entry').single, {
        'p_id': '3',
        'p_pinned': true,
      });
    });

    testWidgets('the move shows before the server answers', (t) async {
      final g = _gateway(4);
      final answer = Completer<void>();
      final pin = g.handlers['pin_planning_entry']!;
      g.handlers['pin_planning_entry'] = (p) async {
        await answer.future;
        return pin(p);
      };
      await t.pumpWidget(planningTestApp(g, _seeAll));
      await t.pumpAndSettle();
      await _menu(t, 'Plan 2', 'Pin');
      await t.pumpAndSettle();
      expect(_order(t).first, 'Plan 2', reason: 'still waiting on the server');
      answer.complete();
      await t.pumpAndSettle();
      expect(_order(t).first, 'Plan 2');
    });

    testWidgets('Unpin glides it back to its activity place', (t) async {
      await t.pumpWidget(planningTestApp(_gateway(4, pinned: ['2']), _seeAll));
      await t.pumpAndSettle();
      expect(_order(t), ['Plan 2', 'Plan 0', 'Plan 1', 'Plan 3']);
      final from = _y(t, 'Plan 2');
      await _menu(t, 'Plan 2', 'Unpin');
      await t.pump(const Duration(milliseconds: 120));
      final flying = find.descendant(
        of: _traveller,
        matching: find.text('Plan 2'),
      );
      expect(flying, findsOneWidget);
      expect(t.getTopLeft(flying).dy, greaterThan(from));
      await t.pumpAndSettle();
      expect(find.text('Pinned'), findsNothing);
      expect(_order(t), ['Plan 0', 'Plan 1', 'Plan 2', 'Plan 3']);
    });

    testWidgets('pinned stays first across a refresh until unpinned', (
      t,
    ) async {
      final g = _gateway(4);
      await t.pumpWidget(planningTestApp(g, _seeAll));
      await t.pumpAndSettle();
      await _menu(t, 'Plan 3', 'Pin');
      await t.pumpAndSettle();
      ProviderScope.containerOf(
        t.element(find.byType(PlanningRecentScreen)),
      ).invalidate(planningRecentListProvider('r1'));
      await t.pumpAndSettle();
      expect(g.callsTo('list_planning_recent').length, 2);
      expect(_order(t), ['Plan 3', 'Plan 0', 'Plan 1', 'Plan 2']);
      expect(find.text('Pinned'), findsOneWidget);
    });

    testWidgets('a pin the server refuses glides back and says so calmly', (
      t,
    ) async {
      final g = _gateway(4);
      g.handlers['pin_planning_entry'] = (_) => throw StateError('refused');
      await t.pumpWidget(planningTestApp(g, _seeAll));
      await t.pumpAndSettle();
      final at = _y(t, 'Plan 3');
      await _menu(t, 'Plan 3', 'Pin');
      await t.pumpAndSettle();
      expect(_traveller, findsNothing);
      expect(find.text('Pinned'), findsNothing);
      expect(_order(t), ['Plan 0', 'Plan 1', 'Plan 2', 'Plan 3']);
      expect(_y(t, 'Plan 3'), moreOrLessEquals(at));
      expect(find.text('Plan 3').hitTestable(), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('Delete a pinned plan closes it up; Undo puts it back in Pinned', (
      t,
    ) async {
      await t.pumpWidget(
        planningTestApp(_gateway(4, pinned: ['3', '2']), _seeAll),
      );
      await t.pumpAndSettle();
      expect(_order(t), ['Plan 3', 'Plan 2', 'Plan 0', 'Plan 1']);
      final below = _y(t, 'Plan 2');
      await _menu(t, 'Plan 3', 'Delete');
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text('Plan 3'), findsOneWidget, reason: 'still closing');
      expect(_y(t, 'Plan 2'), lessThan(below));
      await t.pumpAndSettle();
      expect(find.text('Plan 3'), findsNothing);
      await t.tap(find.text('Undo'));
      await t.pumpAndSettle();
      expect(_order(t), ['Plan 3', 'Plan 2', 'Plan 0', 'Plan 1']);
    });

    testWidgets('with reduce motion, the pin lands at once', (t) async {
      await t.pumpWidget(
        MediaQuery(
          data: MediaQueryData.fromView(t.view).copyWith(disableAnimations: true),
          child: planningTestApp(_gateway(4), _seeAll),
        ),
      );
      await t.pumpAndSettle();
      await _menu(t, 'Plan 3', 'Pin');
      expect(_traveller, findsNothing);
      expect(_order(t).first, 'Plan 3');
    });

    testWidgets('at 200% text the Pinned heading fits', (t) async {
      await t.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: planningTestApp(_gateway(4, pinned: ['1']), _seeAll),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Pinned'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });

  group('the home card', () {
    testWidgets('shows pinned plans first, still five rows', (t) async {
      await t.pumpWidget(planningTestApp(_gateway(8, pinned: ['6']), _home));
      await t.pumpAndSettle();
      expect(_order(t), ['Plan 6', 'Plan 0', 'Plan 1', 'Plan 2', 'Plan 3']);
      expect(find.text('See all'), findsOneWidget);
      expect(
        find.text('Pinned'),
        findsNothing,
        reason: 'the card keeps its look: the row pin says it',
      );
    });

    testWidgets('Pin from the card glides the row to the top', (t) async {
      await t.pumpWidget(planningTestApp(_gateway(8), _home));
      await t.pumpAndSettle();
      final from = _y(t, 'Plan 3');
      final top = _y(t, 'Plan 0');
      await _menu(t, 'Plan 3', 'Pin');
      await t.pump(const Duration(milliseconds: 120));
      final mid = _y(t, 'Plan 3');
      expect(mid, inExclusiveRange(top, from), reason: 'on its way up');
      await t.pumpAndSettle();
      expect(_order(t), ['Plan 3', 'Plan 0', 'Plan 1', 'Plan 2', 'Plan 4']);
      expect(_y(t, 'Plan 3'), moreOrLessEquals(top));
    });

    testWidgets('Unpin from the card glides it back to its place', (t) async {
      await t.pumpWidget(planningTestApp(_gateway(8, pinned: ['2']), _home));
      await t.pumpAndSettle();
      expect(_order(t), ['Plan 2', 'Plan 0', 'Plan 1', 'Plan 3', 'Plan 4']);
      final from = _y(t, 'Plan 2');
      await _menu(t, 'Plan 2', 'Unpin');
      await t.pump(const Duration(milliseconds: 120));
      expect(_y(t, 'Plan 2'), greaterThan(from), reason: 'on its way down');
      await t.pumpAndSettle();
      expect(_order(t), ['Plan 0', 'Plan 1', 'Plan 2', 'Plan 3', 'Plan 4']);
    });
  });

  group('a pin made here never outlives a later change elsewhere', () {
    // Review I1: once a fetch has caught up with a pin made here, the pin is
    // the server's to report. Unpinned in its category (or by the partner)
    // afterwards, it must not come back to the top.
    ProviderContainer container(WidgetTester t) =>
        ProviderScope.containerOf(t.element(find.byType(PlanningHomeScreen)));

    testWidgets('pinned here, then unpinned elsewhere: it leaves the top', (
      t,
    ) async {
      final g = _gateway(8);
      await t.pumpWidget(planningTestApp(g, _home));
      await t.pumpAndSettle();
      await _menu(t, 'Plan 3', 'Pin');
      await t.pumpAndSettle();
      // The change signal: Recent refetches and agrees.
      container(t).invalidate(planningRecentProvider('r1'));
      await t.pumpAndSettle();
      expect(_order(t).first, 'Plan 3');

      // Unpinned in its category: the server says so on the next fetch.
      g.handlers['pin_planning_entry']!({'p_id': '3', 'p_pinned': false});
      container(t).invalidate(planningRecentProvider('r1'));
      await t.pumpAndSettle();
      expect(_order(t), ['Plan 0', 'Plan 1', 'Plan 2', 'Plan 3', 'Plan 4']);
    });

    testWidgets('deleted here, then restored elsewhere: it comes back', (
      t,
    ) async {
      final g = _gateway(8);
      await t.pumpWidget(planningTestApp(g, _home));
      await t.pumpAndSettle();
      await _menu(t, 'Plan 1', 'Delete');
      await t.pumpAndSettle();
      container(t).invalidate(planningRecentProvider('r1'));
      await t.pumpAndSettle();
      expect(find.text('Plan 1'), findsNothing);

      // Restored some other way than this snackbar's Undo.
      g.handlers['restore_planning_entry']!({'p_id': '1'});
      container(t).invalidate(planningRecentProvider('r1'));
      await t.pumpAndSettle();
      expect(find.text('Plan 1'), findsOneWidget);
    });
  });

  group('an older server (no pinned key)', () {
    testWidgets('See all still puts pinned plans first', (t) async {
      await t.pumpWidget(
        planningTestApp(_gateway(4, pinned: ['2'], legacy: true), _seeAll),
      );
      await t.pumpAndSettle();
      expect(_order(t), ['Plan 2', 'Plan 0', 'Plan 1', 'Plan 3']);
      expect(find.text('Pinned'), findsOneWidget);
    });

    testWidgets('the home card still puts pinned plans first', (t) async {
      await t.pumpWidget(
        planningTestApp(_gateway(4, pinned: ['3'], legacy: true), _home),
      );
      await t.pumpAndSettle();
      expect(_order(t), ['Plan 3', 'Plan 0', 'Plan 1', 'Plan 2']);
    });

    test('the page splits pinned plans out itself', () {
      final page = PlanningRecentPage.fromJson({
        'entries': [_recent('0'), _recent('1', pinned: true), _recent('2')],
        'next_cursor': null,
      });
      expect([for (final r in page.pinned) r.entry.id], ['1']);
      expect([for (final r in page.entries) r.entry.id], ['0', '2']);
    });

    test('a current page keeps the server\'s split', () {
      final page = PlanningRecentPage.fromJson({
        'entries': [_recent('0')],
        'pinned': [_recent('5', pinned: true), _recent('4', pinned: true)],
        'next_cursor': null,
      });
      expect([for (final r in page.pinned) r.entry.id], ['5', '4']);
      expect([for (final r in page.entries) r.entry.id], ['0']);
    });
  });
}
