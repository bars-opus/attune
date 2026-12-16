// Owner 2026-12-04: pinning or deleting a plan never makes its list jump.
// A deleted plan closes up (and its section, when it was the last), Undo
// opens it again in place, and a pinned plan glides up into Pinned in real
// time (unpinned, back down). Each test looks mid-animation: before this
// work the row was already gone, or already at its new place.
import 'dart:async';

import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/screens/planning_category_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_home_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_recent_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

final _now = DateTime.now();

Map<String, dynamic> _summary(String id, DateTime at, {bool pinned = false}) =>
    {
      'id': id,
      'title': 'Trip $id',
      'status': 'active',
      'last_activity_at': at.toUtc().toIso8601String(),
      'pinned': pinned,
      'date_start': null,
      'date_end': null,
      'checklist_done': 0,
      'checklist_total': 0,
    };

/// A category whose plans pin, delete and restore as the server would.
/// [at] gives each plan's last activity (by default all today, one section).
FakePlanningGateway _category(
  List<String> ids, {
  DateTime Function(String id)? at,
}) {
  final pinned = <String>{};
  final deleted = <String>{};
  DateTime when(String id) =>
      at?.call(id) ?? _now.subtract(Duration(minutes: int.parse(id)));
  return FakePlanningGateway({
    'list_planning_entries':
        (p) =>
            p['p_group'] == 'open'
                ? {
                  'entries': [
                    for (final id in ids)
                      if (!pinned.contains(id) && !deleted.contains(id))
                        _summary(id, when(id)),
                  ],
                  'pinned': [
                    for (final id in ids)
                      if (pinned.contains(id) && !deleted.contains(id))
                        _summary(id, when(id), pinned: true),
                  ],
                  'next_cursor': null,
                }
                : {'entries': [], 'pinned': [], 'next_cursor': null},
    'pin_planning_entry': (p) {
      final id = p['p_id'] as String;
      p['p_pinned'] as bool ? pinned.add(id) : pinned.remove(id);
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

Widget _categoryScreen(FakePlanningGateway g) => planningTestApp(
  g,
  PlanningCategoryScreen(
    relationshipId: 'r1',
    category: PlanningCategory.fromJson(
      fakeCategoryJson(id: 'c1', seedKey: 'trips', name: 'Trips'),
    ),
  ),
);

/// The copy of a row flying between sections.
final _traveller = find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == '_Traveller',
);

double _y(WidgetTester t, String text) =>
    t.getTopLeft(find.text(text).first).dy;

double _opacity(WidgetTester t, String text) =>
    t
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.text(text).first,
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;

Future<void> _menu(WidgetTester t, String row, String action) async {
  await t.longPress(find.text(row));
  await t.pumpAndSettle();
  await t.tap(find.text(action));
  await t.pump(); // the change
  await t.pump(); // its first frame
}

void main() {
  group('a category', () {
    testWidgets('Pin glides the plan up into Pinned, in real time', (t) async {
      await t.pumpWidget(_categoryScreen(_category(['1', '2', '3'])));
      await t.pumpAndSettle();
      final from = _y(t, 'Trip 3');
      await _menu(t, 'Trip 3', 'Pin');
      await t.pump(const Duration(milliseconds: 120));
      final flying = find.descendant(
        of: _traveller,
        matching: find.text('Trip 3'),
      );
      expect(
        flying,
        findsOneWidget,
        reason: 'it travels, not closes here and pops up there',
      );
      final mid = t.getTopLeft(flying).dy;
      await t.pumpAndSettle();
      expect(find.text('Pinned'), findsOneWidget);
      final to = _y(t, 'Trip 3');
      expect(to, lessThan(from));
      expect(
        mid,
        inExclusiveRange(to, from),
        reason: 'between where it was and where it lands',
      );
      expect(_traveller, findsNothing);
      expect(find.text('Trip 3'), findsOneWidget);
    });

    testWidgets('a pin the server refuses comes back, shown and tappable', (
      t,
    ) async {
      final g = _category(['1', '2', '3']);
      g.handlers['pin_planning_entry'] = (_) => throw StateError('refused');
      await t.pumpWidget(_categoryScreen(g));
      await t.pumpAndSettle();
      await _menu(t, 'Trip 3', 'Pin');
      await t.pumpAndSettle();
      expect(_traveller, findsNothing);
      expect(find.text('Pinned'), findsNothing);
      expect(find.text('Trip 3'), findsOneWidget);
      expect(find.text('Trip 3').hitTestable(), findsOneWidget);
    });

    testWidgets('Unpin glides it back down among its dates', (t) async {
      await t.pumpWidget(
        _categoryScreen(
          _category(
            ['1', '2', '3'],
            // Older: unpinned, it goes back below Today.
            at:
                (id) =>
                    id == '3' ? _now.subtract(const Duration(days: 40)) : _now,
          ),
        ),
      );
      await t.pumpAndSettle();
      await _menu(t, 'Trip 3', 'Pin');
      await t.pumpAndSettle();
      final from = _y(t, 'Trip 3');
      await _menu(t, 'Trip 3', 'Unpin');
      await t.pump(const Duration(milliseconds: 120));
      final flying = find.descendant(
        of: _traveller,
        matching: find.text('Trip 3'),
      );
      expect(flying, findsOneWidget);
      final mid = t.getTopLeft(flying).dy;
      await t.pumpAndSettle();
      expect(
        find.text('Pinned'),
        findsNothing,
        reason: 'the empty Pinned section has closed',
      );
      final to = _y(t, 'Trip 3');
      // Down on its way (its new place rises meanwhile, as Pinned closes
      // above it, and it follows that place there).
      expect(to, greaterThan(from));
      expect(mid, greaterThan(from + 20));
    });

    testWidgets('Delete closes the row up; the plans below rise smoothly', (
      t,
    ) async {
      await t.pumpWidget(_categoryScreen(_category(['1', '2', '3'])));
      await t.pumpAndSettle();
      final below = _y(t, 'Trip 3');
      final row = below - _y(t, 'Trip 2');
      await _menu(t, 'Trip 2', 'Delete');
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text('Trip 2'), findsOneWidget, reason: 'still closing');
      expect(_y(t, 'Trip 3'), inExclusiveRange(below - row, below));
      await t.pumpAndSettle();
      expect(find.text('Trip 2'), findsNothing);
      expect(_y(t, 'Trip 3'), moreOrLessEquals(below - row));
    });

    testWidgets('swipe-delete: the rest of the list closes up, no jump', (
      t,
    ) async {
      await t.pumpWidget(_categoryScreen(_category(['1', '2', '3'])));
      await t.pumpAndSettle();
      final below = _y(t, 'Trip 3');
      final row = below - _y(t, 'Trip 2');
      await t.drag(find.byKey(const ValueKey('entry-2')), const Offset(600, 0));
      // The swipe completes (then the plan is deleted); a moment later the
      // rows below are on their way up.
      for (var i = 0; i < 40 && _y(t, 'Trip 3') == below; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      await t.pump(const Duration(milliseconds: 50));
      expect(find.text('Trip 2'), findsOneWidget, reason: 'still closing');
      expect(_y(t, 'Trip 3'), inExclusiveRange(below - row, below));
      await t.pumpAndSettle();
      expect(find.text('Trip 2'), findsNothing);
    });

    testWidgets('deleting the only plan of a section closes the section too', (
      t,
    ) async {
      final g = _category(
        ['1', '2'],
        at: (id) => id == '1' ? _now : _now.subtract(const Duration(days: 40)),
      );
      await t.pumpWidget(_categoryScreen(g));
      await t.pumpAndSettle();
      expect(find.text('Today'), findsOneWidget);
      final below = _y(t, 'Trip 2');
      await _menu(t, 'Trip 1', 'Delete');
      await t.pump(const Duration(milliseconds: 100));
      expect(
        find.text('Today'),
        findsOneWidget,
        reason: 'the section closes, it does not vanish',
      );
      final mid = _y(t, 'Trip 2');
      await t.pumpAndSettle();
      expect(find.text('Today'), findsNothing);
      expect(
        mid,
        inExclusiveRange(_y(t, 'Trip 2'), below),
        reason: 'on its way up, not there yet',
      );
    });

    testWidgets('Undo opens the plan again in place', (t) async {
      await t.pumpWidget(_categoryScreen(_category(['1', '2', '3'])));
      await t.pumpAndSettle();
      final at = _y(t, 'Trip 2');
      await _menu(t, 'Trip 2', 'Delete');
      await t.pumpAndSettle();
      await t.tap(find.text('Undo'));
      for (var i = 0; i < 10 && find.text('Trip 2').evaluate().isEmpty; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      await t.pump(const Duration(milliseconds: 60));
      expect(
        _opacity(t, 'Trip 2'),
        inExclusiveRange(0, 1),
        reason: 'opening, not popped in',
      );
      await t.pumpAndSettle();
      expect(_y(t, 'Trip 2'), moreOrLessEquals(at));
    });

    testWidgets('with reduce motion, pin and delete land at once', (t) async {
      await t.pumpWidget(
        MediaQuery(
          data: MediaQueryData.fromView(t.view).copyWith(disableAnimations: true),
          child: _categoryScreen(_category(['1', '2', '3'])),
        ),
      );
      await t.pumpAndSettle();
      await _menu(t, 'Trip 3', 'Pin');
      expect(_traveller, findsNothing);
      await t.pumpAndSettle();
      await _menu(t, 'Trip 2', 'Delete');
      expect(find.text('Trip 2'), findsNothing);
    });
  });

  group('Recent', () {
    Map<String, dynamic> recent(String id, int hoursAgo) => {
      ..._summary(id, _now.subtract(Duration(hours: hoursAgo))),
      'title': 'Plan $id',
      'category': {
        'id': 'c1',
        'name': 'Trips',
        'icon': 'plane',
        'color': 'teal',
      },
    };
    FakePlanningGateway gateway() {
      final deleted = <String>{};
      final all = [recent('0', 0), recent('1', 1), recent('2', 2)];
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
        'list_planning_recent':
            (_) => {
              'entries': [
                for (final e in all)
                  if (!deleted.contains(e['id'])) e,
              ],
              'next_cursor': null,
            },
        'delete_planning_entry': (p) {
          deleted.add(p['p_id'] as String);
          return {'deleted': true};
        },
      });
    }

    for (final (name, screen) in [
      (
        'on Planning home',
        const PlanningHomeScreen(relationshipId: 'r1') as Widget,
      ),
      ('See all', const PlanningRecentScreen(relationshipId: 'r1')),
    ]) {
      testWidgets('$name: Delete closes the row up, no jump', (t) async {
        await t.pumpWidget(planningTestApp(gateway(), screen));
        await t.pumpAndSettle();
        final below = _y(t, 'Plan 2');
        final row = below - _y(t, 'Plan 1');
        await _menu(t, 'Plan 1', 'Delete');
        await t.pump(const Duration(milliseconds: 100));
        expect(find.text('Plan 1'), findsOneWidget, reason: 'still closing');
        expect(_y(t, 'Plan 2'), inExclusiveRange(below - row, below));
        await t.pumpAndSettle();
        expect(find.text('Plan 1'), findsNothing);
        expect(_y(t, 'Plan 2'), moreOrLessEquals(below - row));
      });
    }
  });

  group('Planning home categories', () {
    FakePlanningGateway gateway(Completer<void> move) {
      var order = ['a', 'b'];
      var hidden = <String>{'h'};
      return FakePlanningGateway({
        'get_planning_home':
            (_) => {
              'categories': [
                for (final id in [...order, 'h'])
                  {
                    ...fakeCategoryJson(id: id, name: 'Cat $id'),
                    'hidden': hidden.contains(id),
                  },
              ],
            },
        'list_planning_recent': (_) => {'entries': [], 'next_cursor': null},
        'move_planning_category': (p) async {
          await move.future;
          order = ['b', 'a'];
          return {'moved': true};
        },
        'set_planning_category_hidden': (p) {
          p['p_hidden'] as bool
              ? hidden.add(p['p_id'] as String)
              : hidden.remove(p['p_id'] as String);
          return fakeCategoryJson(id: p['p_id'] as String);
        },
      });
    }

    testWidgets(
      'Move down shows the new order at once, never back and then forward',
      (t) async {
        final move = Completer<void>();
        await t.pumpWidget(
          planningTestApp(
            gateway(move),
            const PlanningHomeScreen(relationshipId: 'r1'),
          ),
        );
        await t.pumpAndSettle();
        expect(_y(t, 'Cat a'), lessThan(_y(t, 'Cat b')));
        await t.tap(find.byTooltip('More for Cat a'));
        await t.pumpAndSettle();
        await t.tap(find.text('Move down'));
        await t.pump();
        expect(
          _y(t, 'Cat a'),
          greaterThan(_y(t, 'Cat b')),
          reason: 'while the server is still answering',
        );
        move.complete();
        await t.pumpAndSettle();
        expect(_y(t, 'Cat a'), greaterThan(_y(t, 'Cat b')));
      },
    );

    testWidgets('opening Hidden grows its categories open', (t) async {
      await t.pumpWidget(
        planningTestApp(
          gateway(Completer()),
          const PlanningHomeScreen(relationshipId: 'r1'),
        ),
      );
      await t.pumpAndSettle();
      final newCategory = _y(t, 'New category');
      await t.tap(find.text('Hidden (1)'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(_opacity(t, 'Cat h'), inExclusiveRange(0, 1));
      final mid = _y(t, 'New category');
      await t.pumpAndSettle();
      expect(mid, inExclusiveRange(newCategory, _y(t, 'New category')));
    });
  });

  testWidgets('a date poll: a removed date closes up, no jump', (t) async {
    Map<String, dynamic> option(String id, String from, String to) => {
      ...fakeItemJson(id: id, sortKey: id),
      'date_start': from,
      'date_end': to,
      'votes': <String>[],
    };
    final g = FakePlanningGateway({
      'get_planning_entry':
          (_) => fakeEntryDetailJson(
            blocks: [
              fakeBlockJson(
                id: 'poll',
                type: 'date_poll',
                payload: {'title': 'Pick dates'},
                items: [
                  option('a', '2026-11-20', '2026-11-25'),
                  option('b', '2026-12-20', '2026-12-25'),
                ],
              ),
            ],
          ),
      'delete_planning_block_item': (_) => {'deleted': true},
    });
    await t.pumpWidget(
      planningTestApp(
        g,
        const PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1'),
      ),
    );
    await t.pumpAndSettle();
    const first = 'Nov 20 – Nov 25, 2026';
    const second = 'Dec 20 – Dec 25, 2026';
    final below = _y(t, second);
    await t.drag(find.byKey(const ValueKey('option-a')), const Offset(600, 0));
    for (var i = 0; i < 40 && _y(t, second) == below; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.pump(const Duration(milliseconds: 50));
    expect(find.text(first), findsOneWidget, reason: 'still closing');
    final mid = _y(t, second);
    await t.pumpAndSettle();
    expect(find.text(first), findsNothing);
    expect(mid, inExclusiveRange(_y(t, second), below));
  });

  testWidgets('a progress block: a contribution taken back closes up', (
    t,
  ) async {
    final g = FakePlanningGateway({
      'get_planning_entry':
          (_) => fakeEntryDetailJson(
            blocks: [
              {
                ...fakeBlockJson(
                  id: 'pr',
                  type: 'progress',
                  payload: {'title': 'Deposit', 'mode': 'numeric'},
                  items: [
                    {
                      ...fakeItemJson(id: 'c1', text: 'Gift', sortKey: 'a'),
                      'amount_minor': 100,
                    },
                    {
                      ...fakeItemJson(id: 'c2', text: 'Bonus', sortKey: 'b'),
                      'amount_minor': 200,
                    },
                  ],
                ),
                'computed': {'mode': 'numeric', 'current': 300},
              },
            ],
          ),
      'delete_planning_block_item': (_) => {'deleted': true},
    });
    await t.pumpWidget(
      planningTestApp(
        g,
        const PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1'),
      ),
    );
    await t.pumpAndSettle();
    final below = _y(t, 'Bonus');
    await t.drag(
      find.byKey(const ValueKey('contribution-c1')),
      const Offset(600, 0),
    );
    for (var i = 0; i < 40 && _y(t, 'Bonus') == below; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.pump(const Duration(milliseconds: 50));
    expect(find.text('Gift'), findsOneWidget, reason: 'still closing');
    final mid = _y(t, 'Bonus');
    await t.pumpAndSettle();
    expect(find.text('Gift'), findsNothing);
    expect(mid, inExclusiveRange(_y(t, 'Bonus'), below));
  });
}
