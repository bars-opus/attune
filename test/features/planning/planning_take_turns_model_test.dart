// Round 4 Task 3 (docs/superpowers/plans/2026-12-05-planning-workspace-round4.md):
// "Take turns" is repeat_rule.turns; the client reads it into
// PlanningItemDetails.takeTurns and sends it inside `repeat`.
import 'package:attune/features/planning/domain/planning_item_details.dart';
import 'package:attune/features/planning/presentation/planning_workspace_flag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

void main() {
  group('reading', () {
    test('turns:true is takeTurns', () {
      final d = PlanningItemDetails.fromJson({
        'repeat_rule': {'freq': 'weekly', 'turns': true},
      });
      expect(d.repeat, PlanningRepeat.weekly);
      expect(d.takeTurns, isTrue);
    });

    test('no turns key, or an unknown freq: false', () {
      expect(
        PlanningItemDetails.fromJson({
          'repeat_rule': {'freq': 'weekly'},
        }).takeTurns,
        isFalse,
      );
      final odd = PlanningItemDetails.fromJson({
        'repeat_rule': {'freq': 'fortnightly', 'turns': true},
      });
      expect(odd.repeat, isNull);
      expect(odd.takeTurns, isFalse);
    });
  });

  group('diff', () {
    const weekly = PlanningItemDetails(repeat: PlanningRepeat.weekly);
    const weeklyTurns = PlanningItemDetails(
      repeat: PlanningRepeat.weekly,
      takeTurns: true,
    );

    test('turning it on sends the rule with turns', () {
      expect(weeklyTurns.diffJson(weekly), {
        'repeat': {'freq': 'weekly', 'turns': true},
      });
    });

    test('turning it off sends the rule without turns', () {
      expect(weekly.diffJson(weeklyTurns), {
        'repeat': {'freq': 'weekly'},
      });
    });

    test('a new frequency keeps turns', () {
      const daily = PlanningItemDetails(
        repeat: PlanningRepeat.daily,
        takeTurns: true,
      );
      expect(daily.diffJson(weeklyTurns), {
        'repeat': {'freq': 'daily', 'turns': true},
      });
    });

    test('clearing the repeat sends null, and clearRepeat clears turns', () {
      final cleared = weeklyTurns.copyWith(clearRepeat: true);
      expect(cleared.takeTurns, isFalse);
      expect(cleared.diffJson(weeklyTurns), {'repeat': null});
    });

    test('unchanged sends nothing', () {
      expect(weeklyTurns.diffJson(weeklyTurns), isEmpty);
    });

    test('copyWith(takeTurns:)', () {
      expect(weekly.copyWith(takeTurns: true).takeTurns, isTrue);
    });
  });

  test('withPatch carries turns inside repeat', () {
    final d = const PlanningItemDetails().withPatch({
      'repeat': {'freq': 'daily', 'turns': true},
    });
    expect(d.repeat, PlanningRepeat.daily);
    expect(d.takeTurns, isTrue);
  });

  test('the R4 flag reads through planningOverrides', () async {
    for (final on in [true, false]) {
      final c = ProviderContainer(
        overrides: planningOverrides(FakePlanningGateway(), workspaceR4: on),
      );
      addTearDown(c.dispose);
      await c.read(planningWorkspaceR4Provider.future);
      expect(c.read(planningWorkspaceR4OnProvider), on);
      expect(kPlanningWorkspaceR4Flag, 'planning_workspace_r4');
    }
  });
}
