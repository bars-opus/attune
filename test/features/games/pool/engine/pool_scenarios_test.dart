import 'dart:math' as math;

import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_recording.dart';
import 'package:attune/features/games/pool/engine/pool_scenarios.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pool_measure.dart';

/// Spec §12's golden scenarios, each held to its row's band. A scenario
/// outside its band is first a question about the model, then about a
/// constant inside Spec §3.9's range; a band is never widened without a
/// written reason.
void main() {
  final measured = <String, Map<String, double>>{};
  Map<String, double> m(String name) =>
      measured[name] ??= measure(runScenario(poolScenario(name)));

  tearDownAll(() {
    for (final e in measured.entries) {
      // ignore: avoid_print
      print('${e.key}: ${describe(e.value)}');
    }
  });

  test('the scenarios have their names and run', () {
    expect(
      poolScenarios.map((s) => s.name).toSet(),
      hasLength(poolScenarios.length),
    );
    expect(() => poolScenario('nope'), throwsArgumentError);
    for (final s in poolScenarios) {
      expect(s.input.problem, isNull, reason: s.name);
    }
  });

  test('slide_to_roll: rolls from 0.29 s ± 0.01 at 1.43 m/s ± 0.01', () {
    expect(m('slide_to_roll')['rolls at s'], closeTo(0.29, 0.01));
    expect(m('slide_to_roll')['at m/s'], closeTo(1.43, 0.01));
  });

  test('straight_in: pocketed at soft, medium and full power', () {
    for (final p in ['soft', 'medium', 'full']) {
      expect(m('straight_in_$p')['object pocketed in'], 5, reason: p);
    }
  });

  test('stop_shot: the cue ball ends within 5 cm of the contact point', () {
    expect(m('stop_shot')['ends from contact m'], lessThanOrEqualTo(0.05));
  });

  test('follow: the cue ball ends at least 30 cm past the contact point', () {
    expect(m('follow')['past contact m'], greaterThanOrEqualTo(0.30));
  });

  test('draw: the cue ball ends at least 10 cm behind the contact point', () {
    expect(m('draw')['behind contact m'], greaterThanOrEqualTo(0.10));
  });

  test('half_ball_roll: cue 30–38°, object 26–30° the other way', () {
    expect(m('half_ball_roll')['cue leaves deg'], inInclusiveRange(30, 38));
    expect(m('half_ball_roll')['object leaves deg'], inInclusiveRange(26, 30));
  });

  test('half_ball_stun: the cue ball leaves at 52–62°', () {
    expect(m('half_ball_stun')['cue leaves deg'], inInclusiveRange(52, 62));
  });

  test('rail_square: a rolling ball square on returns at 0.55–0.72', () {
    expect(m('rail_square')['back ratio'], inInclusiveRange(0.55, 0.72));
  });

  test(
    'bank_45: 38–46° with no side; running ≥ 8° wider; reverse ≥ 12° narrower',
    () {
      final none = m('bank_45'),
          run = m('bank_45_running'),
          rev = m('bank_45_reverse');
      for (final x in [none, run, rev]) {
        expect(x['rail'], 2);
        expect(x['in deg'], closeTo(45, 1.5));
      }
      expect(none['out deg'], inInclusiveRange(38, 46));
      expect(run['out deg'], greaterThanOrEqualTo(none['out deg']! + 8));
      expect(rev['out deg'], lessThanOrEqualTo(none['out deg']! - 12));
    },
  );

  test(
    'side_pocket_thin: a ball along the rail past the middle pocket is not pocketed',
    () {
      expect(m('side_pocket_thin')['pocketed'], 0);
      expect(m('side_pocket_thin')['max y m'], greaterThan(0.3));
    },
  );

  test(
    'jaw_rattle: a firm ball into the far point comes back out; soft drops',
    () {
      expect(m('jaw_rattle_firm')['jaw hits'], greaterThanOrEqualTo(1));
      expect(m('jaw_rattle_firm')['pocketed in'], -1);
      expect(m('jaw_rattle_soft')['jaw hits'], greaterThanOrEqualTo(1));
      expect(m('jaw_rattle_soft')['pocketed in'], 0);
    },
  );

  test("squirt: full right side leaves the aim by 0.5–2° to the left", () {
    expect(m('squirt')['path deg'], inInclusiveRange(-2, -0.5));
  });

  test('break: 4+ balls to a cushion, 4–12 s, under 4 KB', () {
    final run = runScenario(poolScenario('break'));
    final x = measured['break'] = measure(run);
    x['bytes'] = poolEncode(run.shot.recording).length.toDouble();
    expect(x['balls to a cushion'], greaterThanOrEqualTo(4));
    expect(x['seconds'], inInclusiveRange(4, 12));
    expect(x['bytes'], lessThan(4096));
  });

  // A break spreads the rack: near-simultaneous contacts are resolved
  // together, so the rack does not act as a Newton's cradle down its edges.
  test('break: the rack spreads from the centre and from off-centre spots', () {
    final rack = PoolTable.sevenFoot.rack();
    int moved((int, int) place) {
      final shot = poolSimulate(
        balls: rack,
        input: PoolShotInput(
          place: place,
          aimX: -place.$1,
          aimY: 9906 - place.$2,
          power: 1000,
          spinA: 0,
          spinB: 0,
        ),
      );
      final after = {for (final b in shot.ballsAfter) b.id: b};
      var n = 0;
      for (final b in rack) {
        final a = after[b.id];
        if (a == null) {
          n++;
          continue;
        }
        final dx = (a.x - b.x) * poolUnit, dy = (a.y - b.y) * poolUnit;
        if (math.sqrt(dx * dx + dy * dy) > 0.10) n++;
      }
      expect(poolEncode(shot.recording).length, lessThanOrEqualTo(4096));
      // ignore: avoid_print
      print('break from $place: $n of 15 moved more than 10 cm');
      return n;
    }

    expect(moved((0, -9906)), greaterThanOrEqualTo(10));
    for (final spot in [(-3000, -9906), (2500, -12000), (6000, -15000)]) {
      expect(moved(spot), greaterThanOrEqualTo(9), reason: '$spot');
    }
  });
}
