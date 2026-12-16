import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/planning_contact_share.dart';
import 'package:attune/features/planning/presentation/screens/planning_category_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_home_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_recent_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_recent.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

/// A plan as Recent lists it.
Map<String, dynamic> _recent(
  String id,
  String title,
  DateTime at, {
  bool pinned = false,
}) => {
  'id': id,
  'title': title,
  'status': 'active',
  'last_activity_at': at.toUtc().toIso8601String(),
  'pinned': pinned,
  'date_start': null,
  'date_end': null,
  'checklist_done': 0,
  'checklist_total': 0,
  'category': {'id': 'c1', 'name': 'Trips', 'icon': 'plane', 'color': 'teal'},
};

/// Recent with live pin, delete and restore, as the server would answer.
FakePlanningGateway _gateway() {
  final now = DateTime.now();
  final all = [
    for (var i = 0; i < 3; i++)
      _recent('e$i', 'Plan $i', now.subtract(Duration(hours: i))),
  ];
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
    'list_planning_recent':
        (_) => {
          'entries': [
            for (final e in all)
              if (!deleted.contains(e['id'])) e,
          ],
          'next_cursor': null,
        },
    'pin_planning_entry': (p) {
      final e = all.firstWhere((e) => e['id'] == p['p_id']);
      e['pinned'] = p['p_pinned'];
      return {'entry': fakeEntryDetailJson(id: p['p_id'] as String)['entry']};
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

Finder _row(String title) => find.ancestor(
  of: find.text(title),
  matching: find.byType(PlanningRecentRow),
);

/// The pin at the end of the row itself (not the swipe background's).
Finder _pin(String title) => find.descendant(
  of: find.descendant(of: _row(title), matching: find.byType(InfoRowWidget)),
  matching: find.byIcon(Icons.push_pin_rounded),
);

void main() {
  testWidgets(
    'home Recent: long-press offers Pin and Delete, and Pin pins it',
    (t) async {
      final g = _gateway();
      await t.pumpWidget(
        planningTestApp(g, const PlanningHomeScreen(relationshipId: 'r1')),
      );
      await t.pumpAndSettle();
      await t.longPress(find.text('Plan 0'));
      await t.pumpAndSettle();
      expect(find.text('Pin'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      await t.tap(find.text('Pin'));
      await t.pumpAndSettle();
      expect(
        g.callsTo('pin_planning_entry').single,
        {'p_id': 'e0', 'p_pinned': true},
        reason: 'the same RPC as a plan row in a category',
      );
      expect(
        _pin('Plan 0'),
        findsOneWidget,
        reason: 'the row shows it is pinned',
      );
      await t.longPress(find.text('Plan 0'));
      await t.pumpAndSettle();
      expect(find.text('Unpin'), findsOneWidget);
    },
  );

  testWidgets(
    'long-press opens the glass menu: Send in chat, Pin and Delete, each with an icon',
    (t) async {
      final sent = <(String, PlanningPlanShare)>[];
      await t.pumpWidget(
        planningTestApp(
          _gateway(),
          const PlanningHomeScreen(relationshipId: 'r1'),
          overrides: [
            planningPlanSendEnabledProvider.overrideWith((ref) async => true),
            planningPlanSenderProvider.overrideWithValue((ref, rel, plan) async {
              sent.add((rel, plan));
              return true;
            }),
          ],
        ),
      );
      await t.pumpAndSettle();
      await t.longPress(find.text('Plan 0'));
      await t.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing, reason: 'no sheet now');
      expect(find.byIcon(Icons.send_rounded), findsOneWidget);
      expect(find.byIcon(Icons.push_pin_rounded), findsWidgets);
      expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
      expect(find.text('Send in chat'), findsOneWidget);
      expect(find.text('Pin'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      await t.tap(find.text('Send in chat'));
      await t.pumpAndSettle();
      expect(sent, hasLength(1));
      expect(sent.single.$1, 'r1');
      expect(sent.single.$2.entryId, 'e0');
      expect(sent.single.$2.title, 'Plan 0');
      expect(sent.single.$2.categoryName, 'Trips');
      expect(sent.single.$2.categoryIcon, 'plane');
      expect(sent.single.$2.categoryColor, 'teal');
      expect(find.textContaining('was sent to'), findsOneWidget);
    },
  );

  testWidgets('plan sharing off: the long-press menu has no Send in chat', (
    t,
  ) async {
    await t.pumpWidget(
      planningTestApp(
        _gateway(),
        const PlanningHomeScreen(relationshipId: 'r1'),
        overrides: [
          planningPlanSendEnabledProvider.overrideWith((ref) async => false),
        ],
      ),
    );
    await t.pumpAndSettle();
    await t.longPress(find.text('Plan 0'));
    await t.pumpAndSettle();
    expect(find.text('Pin'), findsOneWidget);
    expect(find.text('Send in chat'), findsNothing);
  });

  testWidgets('a category\'s plan sends with its category', (t) async {
    final sent = <PlanningPlanShare>[];
    final g = _gateway();
    g.handlers['list_planning_entries'] = (_) => {
      'entries': [
        {
          ..._recent('e9', 'Accra', DateTime.now()),
        }..remove('category'),
      ],
      'next_cursor': null,
    };
    await t.pumpWidget(
      planningTestApp(
        g,
        PlanningCategoryScreen(
          relationshipId: 'r1',
          category: PlanningCategory.fromJson(
            fakeCategoryJson(
              id: 'c1',
              seedKey: 'trips',
              name: 'Trips',
              icon: 'plane',
              color: 'teal',
            ),
          ),
        ),
        overrides: [
          planningPlanSendEnabledProvider.overrideWith((ref) async => true),
          planningPlanSenderProvider.overrideWithValue((ref, rel, plan) async {
            sent.add(plan);
            return true;
          }),
        ],
      ),
    );
    await t.pumpAndSettle();
    await t.longPress(find.text('Accra'));
    await t.pumpAndSettle();
    await t.tap(find.text('Send in chat'));
    await t.pumpAndSettle();
    expect(sent.single.entryId, 'e9');
    expect(sent.single.categoryName, 'Trips');
    expect(sent.single.categoryIcon, 'plane');
  });

  testWidgets('home Recent: Delete takes it off at once, Undo brings it back', (
    t,
  ) async {
    final g = _gateway();
    await t.pumpWidget(
      planningTestApp(g, const PlanningHomeScreen(relationshipId: 'r1')),
    );
    await t.pumpAndSettle();
    await t.longPress(find.text('Plan 1'));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(g.callsTo('delete_planning_entry').single, {'p_id': 'e1'});
    expect(find.text('Plan 1'), findsNothing);
    expect(find.text('Deleted Plan 1'), findsOneWidget);
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(g.callsTo('restore_planning_entry').single, {'p_id': 'e1'});
    expect(find.text('Plan 1'), findsOneWidget);
  });

  testWidgets(
    'home Recent: a horizontal swipe changes tab, never pins or deletes',
    (t) async {
      final g = _gateway();
      await t.pumpWidget(
        planningTestApp(g, const PlanningHomeScreen(relationshipId: 'r1')),
      );
      await t.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('entry-e0')),
        findsNothing,
        reason: 'no Dismissible on the home Recent rows',
      );
      await t.fling(find.text('Plan 0'), const Offset(-400, 0), 1500);
      await t.pumpAndSettle();
      expect(g.callsTo('pin_planning_entry'), isEmpty);
      expect(g.callsTo('delete_planning_entry'), isEmpty);
      expect(
        t.widget<TabBar>(find.byType(TabBar)).controller!.index,
        1,
        reason: 'the swipe reached the tab view: Calendar',
      );
    },
  );

  testWidgets(
    'Recent screen: swipe RIGHT deletes, swipe LEFT pins and keeps the row',
    (t) async {
      final g = _gateway();
      await t.pumpWidget(
        planningTestApp(g, const PlanningRecentScreen(relationshipId: 'r1')),
      );
      await t.pumpAndSettle();
      await t.drag(
        find.byKey(const ValueKey('entry-e0')),
        const Offset(-600, 0),
      );
      await t.pumpAndSettle();
      expect(g.callsTo('pin_planning_entry').single, {
        'p_id': 'e0',
        'p_pinned': true,
      });
      expect(
        find.text('Plan 0'),
        findsOneWidget,
        reason: 'pinning keeps the plan on screen',
      );
      expect(_pin('Plan 0'), findsOneWidget);
      await t.drag(
        find.byKey(const ValueKey('entry-e2')),
        const Offset(600, 0),
      );
      await t.pumpAndSettle();
      expect(g.callsTo('delete_planning_entry').single, {'p_id': 'e2'});
      expect(find.text('Plan 2'), findsNothing);
    },
  );

  testWidgets('a failed pin puts the row back and says so calmly', (t) async {
    final g = _gateway();
    g.handlers['pin_planning_entry'] = (_) => throw Exception('offline');
    await t.pumpWidget(
      planningTestApp(g, const PlanningRecentScreen(relationshipId: 'r1')),
    );
    await t.pumpAndSettle();
    await t.drag(find.byKey(const ValueKey('entry-e0')), const Offset(-600, 0));
    await t.pumpAndSettle();
    expect(_pin('Plan 0'), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('screen readers get Pin and Delete on a recent row', (t) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(
      planningTestApp(
        _gateway(),
        const PlanningHomeScreen(relationshipId: 'r1'),
      ),
    );
    await t.pumpAndSettle();
    final node = t.getSemantics(find.text('Plan 0'));
    final labels = [
      for (final id
          in node.getSemanticsData().customSemanticsActionIds ?? const <int>[])
        CustomSemanticsAction.getAction(id)?.label,
    ];
    expect(labels, containsAll(['Pin', 'Delete']));
    semantics.dispose();
  });
}
