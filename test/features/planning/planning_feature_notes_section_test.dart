// "How this plan works" (owner 2026-12-06): after the last block of a plan
// in a template category, a note per feature it has. Never on the category's
// template page, never in a couple's own category; nothing is saved.
import 'dart:async';

import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');
const _heading = 'How this plan works';

final _list = fakeBlockJson(
  id: 'gl',
  payload: {'title': 'Shopping list', 'mode': 'groceries'},
  sortKey: 'A',
  items: [fakeItemJson(id: 'i1', text: 'Milk')],
);

final _budget = {
  ...fakeBlockJson(
    id: 'b1',
    type: 'budget',
    payload: {'title': 'Estimated total'},
    sortKey: 'B',
  ),
  'target_minor': null,
  'target_currency': 'GHS',
  'computed': {
    'spent_minor': 0,
    'other_currencies': [],
    'source': 'all',
    'source_block_id': null,
  },
};

Map<String, dynamic> _detail({
  bool isTemplate = false,
  String? seedKey = 'groceries',
}) {
  final d = fakeEntryDetailJson(
    isTemplate: isTemplate,
    blocks: [_list, _budget],
  );
  (d['entry'] as Map)['category_seed_key'] = seedKey;
  return d;
}

FakePlanningGateway _gateway(Map<String, dynamic> detail, {Object? home}) =>
    FakePlanningGateway({
      'get_planning_entry': (_) => detail,
      if (home != null) 'get_planning_home': (_) => home,
    });

Future<void> _toEnd(WidgetTester t) async {
  await t.drag(find.byType(Scrollable).first, const Offset(0, -3000));
  await t.pumpAndSettle();
}

void main() {
  testWidgets(
    'groceries plan: heading and the shop note after the last block',
    (t) async {
      // Tall enough for the last block and the heading at once (150 above it).
    t.view.physicalSize = const Size(800, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(planningTestApp(_gateway(_detail()), _screen));
      await t.pumpAndSettle();
      await _toEnd(t);
      expect(find.text(_heading), findsOneWidget);
      expect(find.textContaining("I'm at the shop"), findsWidgets);
      expect(
        t.getTopLeft(find.text(_heading)).dy,
        greaterThan(t.getBottomLeft(find.text('Estimated total').first).dy),
        reason: 'after the last block',
      );
    },
  );

  testWidgets('template entry: no notes', (t) async {
    await t.pumpWidget(
      planningTestApp(_gateway(_detail(isTemplate: true)), _screen),
    );
    await t.pumpAndSettle();
    await _toEnd(t);
    expect(find.text(_heading), findsNothing);
  });

  testWidgets('custom category: no notes', (t) async {
    final home = {
      'categories': [fakeCategoryJson(id: 'c1', name: 'Our stuff')],
    };
    await t.pumpWidget(
      planningTestApp(_gateway(_detail(seedKey: null), home: home), _screen),
    );
    await t.pumpAndSettle();
    await _toEnd(t);
    expect(find.text(_heading), findsNothing);
  });

  testWidgets('gallery category: notes shown', (t) async {
    final home = {
      'categories': [
        {
          ...fakeCategoryJson(id: 'c1', name: 'Wedding'),
          'gallery_key': 'wedding',
        },
      ],
    };
    await t.pumpWidget(
      planningTestApp(_gateway(_detail(seedKey: null), home: home), _screen),
    );
    await t.pumpAndSettle();
    await _toEnd(t);
    expect(find.text(_heading), findsOneWidget);
  });

  testWidgets('home not loaded: starter notes from the seed key', (t) async {
    final never = Completer<Map<String, dynamic>>();
    await t.pumpWidget(
      planningTestApp(_gateway(_detail(), home: never.future), _screen),
    );
    await t.pumpAndSettle();
    await _toEnd(t);
    expect(find.text(_heading), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('large text: no overflow', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(planningTestApp(_gateway(_detail()), _screen));
    await t.pumpAndSettle();
    await _toEnd(t);
    await _toEnd(t);
    expect(find.text(_heading), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('a note reads as one sentence: title. body', (t) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(planningTestApp(_gateway(_detail()), _screen));
    await t.pumpAndSettle();
    await _toEnd(t);
    expect(
      find.bySemanticsLabel(RegExp(r"^.+\. .*I'm at the shop")),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('shop view switched off: the list reads as a plain checklist', (
    t,
  ) async {
    await t.pumpWidget(
      planningTestApp(_gateway(_detail()), _screen, workspaceR3: false),
    );
    await t.pumpAndSettle();
    await _toEnd(t);
    expect(find.text(_heading), findsOneWidget);
    expect(find.text('At the shop'), findsNothing);
    expect(find.text('More than a tick'), findsOneWidget);
  });
}
