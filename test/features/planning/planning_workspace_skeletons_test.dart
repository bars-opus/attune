// Loading looks (owner 2026-12-06): a plan opening, the shop view and
// Surprise us show skeletons shaped like what is coming, never a spinner.
import 'dart:async';

import 'package:attune/core/notes/note_entry_skeleton.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_shop_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

void main() {
  testWidgets(
    'a plan opening (flights, goals, any block): the note page skeleton, then the plan',
    (t) async {
      final semantics = t.ensureSemantics();
      final open = Completer<Map<String, dynamic>>();
      final g = FakePlanningGateway({'get_planning_entry': (_) => open.future});
      await t.pumpWidget(
        planningTestApp(
          g,
          const PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1'),
        ),
      );
      await t.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(NoteEntrySkeleton), findsOneWidget);
      expect(find.bySemanticsLabel('Loading plan'), findsOneWidget);
      open.complete(fakeEntryDetailJson(title: 'Lisbon trip'));
      await t.pumpAndSettle();
      expect(find.byType(NoteEntrySkeleton), findsNothing);
      expect(find.text('Lisbon trip'), findsWidgets);
      semantics.dispose();
    },
  );

  testWidgets("the shop view opening: a skeleton list, not a spinner", (
    t,
  ) async {
    final open = Completer<Map<String, dynamic>>();
    final g = FakePlanningGateway({'get_planning_entry': (_) => open.future});
    await t.pumpWidget(
      planningTestApp(
        g,
        const PlanningShopScreen(
          args: (relationshipId: 'r1', entryId: 'e1'),
          blockId: 'gl',
        ),
      ),
    );
    await t.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(SchimmerSkeleton), findsWidgets);
  });
}
