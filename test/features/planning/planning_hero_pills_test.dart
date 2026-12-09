// The facts under a plan's title as pills (owner 2026-12-06): the date, the
// checklists with a progress ring, sync state; no countdown pill (the
// countdown block sits first, just under it).
import 'package:attune/core/widgets/info_pill.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/date_block_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

// Dateless Date blocks between the pills and the blocks they point to, so
// those start below the screen.
final _fillers = [
  for (var i = 0; i < 12; i++) fakeBlockJson(id: 'f$i', type: 'date', payload: {'title': 'Filler $i'}),
];

FakePlanningGateway _gateway({bool far = false}) => FakePlanningGateway({
  'get_planning_entry':
      (_) => fakeEntryDetailJson(
        blocks: [
          {
            ...fakeBlockJson(
              id: 'cd',
              type: 'countdown',
              payload: {'title': 'Until'},
            ),
            'computed': {'target_date': '2099-03-20', 'date_block_id': 'd1'},
          },
          if (far) ..._fillers,
          fakeBlockJson(
            id: 'd1',
            type: 'date',
            payload: {'title': 'When'},
            dateStart: '2099-03-20',
          ),
          if (far) ..._fillers.map((f) => {...f, 'id': 'g${f['id']}'}),
          fakeBlockJson(
            id: 'b1',
            items: [
              fakeItemJson(id: 'i1', text: 'Passport'),
              fakeItemJson(
                id: 'i2',
                text: 'Charger',
                checkedAt: '2026-10-12T09:00:00Z',
              ),
            ],
          ),
        ],
      ),
});

void main() {
  testWidgets('the date and the checklists as pills, not Material chips', (
    t,
  ) async {
    await t.pumpWidget(planningTestApp(_gateway(), _screen));
    await t.pumpAndSettle();
    expect(find.byType(Chip), findsNothing);
    expect(find.widgetWithText(InfoPill, '1 of 2 done'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(InfoPill),
        matching: find.byIcon(Icons.event_rounded),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the checklist pill carries a progress ring at the share done', (
    t,
  ) async {
    await t.pumpWidget(planningTestApp(_gateway(), _screen));
    await t.pumpAndSettle();
    final ring = t.widget<CircularProgressIndicator>(
      find.descendant(
        of: find.widgetWithText(InfoPill, '1 of 2 done'),
        matching: find.byType(CircularProgressIndicator),
      ),
    );
    expect(ring.value, 0.5);
  });

  testWidgets('no countdown pill: the countdown block is just under it', (
    t,
  ) async {
    await t.pumpWidget(planningTestApp(_gateway(), _screen));
    await t.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(InfoPill),
        matching: find.byIcon(Icons.hourglass_bottom_rounded),
      ),
      findsNothing,
    );
  });

  group('a pill takes you to its block (owner 2026-12-06)', () {
    Future<void> open(WidgetTester t) async {
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(planningTestApp(_gateway(far: true), _screen));
      await t.pumpAndSettle();
    }

    bool onScreen(WidgetTester t, Finder f) {
      if (f.evaluate().isEmpty) return false;
      final r = t.getRect(f.first);
      return r.top >= 0 && r.bottom <= t.view.physicalSize.height / t.view.devicePixelRatio;
    }

    testWidgets('the date pill: the Date block', (t) async {
      await open(t);
      // A set date reads as a line of the note: the date itself.
      final dated = find.descendant(of: find.byType(DateBlockView), matching: find.textContaining('2099'));
      expect(onScreen(t, dated), isFalse, reason: 'below the screen first');
      await t.tap(find.byType(InfoPill).first);
      await t.pumpAndSettle();
      expect(onScreen(t, dated), isTrue);
    });

    testWidgets('the checklist pill: the first checklist with an open item', (t) async {
      await open(t);
      expect(onScreen(t, find.text('Passport')), isFalse, reason: 'below the screen first');
      await t.tap(find.widgetWithText(InfoPill, '1 of 2 done'));
      await t.pumpAndSettle();
      expect(onScreen(t, find.text('Passport')), isTrue);
    });

    testWidgets('screen readers hear where a pill goes', (t) async {
      await open(t);
      expect(find.bySemanticsLabel('1 of 2 done'), findsOneWidget);
      final node = t.getSemantics(find.widgetWithText(InfoPill, '1 of 2 done'));
      expect(node.hint, 'Show the checklist');
    });
  });

  group('the pills come in (owner 2026-12-06)', () {
    double opacity(WidgetTester t, Finder pill) =>
        t.widget<FadeTransition>(find.ancestor(of: pill, matching: find.byType(FadeTransition)).first).opacity.value;

    testWidgets('one after another, fading and rising into place', (t) async {
      await t.pumpWidget(planningTestApp(_gateway(), _screen));
      await t.pump();
      await t.pump();
      await t.pump(const Duration(milliseconds: 60));
      final date = find.byType(InfoPill).first;
      final list = find.widgetWithText(InfoPill, '1 of 2 done');
      expect(opacity(t, date), lessThan(1));
      expect(opacity(t, date), greaterThanOrEqualTo(opacity(t, list)), reason: 'the date first');
      await t.pumpAndSettle();
      expect(opacity(t, date), 1);
      expect(opacity(t, list), 1);
    });

    testWidgets('the ring sweeps up to its share', (t) async {
      await t.pumpWidget(planningTestApp(_gateway(), _screen));
      await t.pump();
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      double ring() => t
          .widget<CircularProgressIndicator>(find.descendant(
              of: find.widgetWithText(InfoPill, '1 of 2 done'), matching: find.byType(CircularProgressIndicator)))
          .value!;
      expect(ring(), lessThan(0.5));
      await t.pumpAndSettle();
      expect(ring(), 0.5);
    });

    testWidgets('reduce motion: in place at once', (t) async {
      await t.pumpWidget(MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: planningTestApp(_gateway(), _screen),
      ));
      await t.pump();
      await t.pump();
      final list = find.widgetWithText(InfoPill, '1 of 2 done');
      expect(
        t.widget<CircularProgressIndicator>(find.descendant(of: list, matching: find.byType(CircularProgressIndicator))).value,
        0.5,
      );
      final fades = find.ancestor(of: list, matching: find.byType(FadeTransition));
      if (fades.evaluate().isNotEmpty) expect(opacity(t, list), 1);
    });
  });
}
