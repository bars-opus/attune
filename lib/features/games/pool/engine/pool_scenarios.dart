// The golden scenarios (Spec §12), by name. The lab sets them up, the film
// strips draw them, the fixture pins the ones on the real table.
//
// A row of Spec §12 that holds for several shots (straight_in at three
// powers, bank_45 with and without side, jaw_rattle firm and soft, follow
// and draw) is one scenario per shot, named after the row. The scenarios
// that measure a ball on its own run on `PoolTable.open`, which has no
// cushions to get in the way; the fixture leaves those out.
import 'package:flutter/foundation.dart' show immutable;

import 'pool_table.dart';
import 'pool_types.dart';

@immutable
class PoolScenario {
  const PoolScenario({
    required this.name,
    required this.balls,
    required this.input,
    this.table = PoolTable.sevenFoot,
  });

  final String name;

  /// The table before the shot; the cue ball is put down by `input.place`.
  final List<PoolBallAt> balls;
  final PoolShotInput input;
  final PoolTable table;
}

// The straight-in line: pocket 5's diagonal (top right), the object ball
// 0.5 m from the corner of the nose lines, the cue ball 0.4 m behind it.
const _objectIn = PoolBallAt(3, 2835, 12741);
const (int, int) _cueIn = (-2822, 7084);

PoolShotInput _straightIn(int power) => PoolShotInput(
  place: _cueIn,
  aimX: 1000,
  aimY: 1000,
  power: power,
  spinA: 0,
  spinB: 0,
);

// The jaw: a ball rolling down-left at 30° into pocket 0's far mouth point
// (the one on the left rail), 400 u to the table's side of it.
PoolShotInput _jaw(int power) => PoolShotInput(
  place: (686, -12380),
  aimX: -86603,
  aimY: -50000,
  power: power,
  spinA: 0,
  spinB: 400,
);

// The bank: rolling at 45° up and right into the top rail. For a ball moving
// right into the top rail, running side is wz > 0, which is a tip on the
// LEFT (a < 0).
PoolShotInput _bank(int side) => PoolShotInput(
  place: (-7000, 9000),
  aimX: 1,
  aimY: 1,
  power: 480,
  spinA: side,
  spinB: 0,
);

final List<PoolScenario> poolScenarios = List.unmodifiable(<PoolScenario>[
  const PoolScenario(
    name: 'slide_to_roll',
    table: PoolTable.open,
    balls: [],
    input: PoolShotInput(
      place: (0, 0),
      aimX: 0,
      aimY: 1,
      power: 475,
      spinA: 0,
      spinB: 0,
    ),
  ),
  PoolScenario(
    name: 'straight_in_soft',
    balls: const [_objectIn],
    input: _straightIn(300),
  ),
  PoolScenario(
    name: 'straight_in_medium',
    balls: const [_objectIn],
    input: _straightIn(550),
  ),
  PoolScenario(
    name: 'straight_in_full',
    balls: const [_objectIn],
    input: _straightIn(1000),
  ),
  // A 6 cm gap (1,200 u) between the balls, centre hit.
  const PoolScenario(
    name: 'stop_shot',
    table: PoolTable.open,
    balls: [PoolBallAt(3, 0, 1143 + 1200)],
    input: PoolShotInput(
      place: (0, 0),
      aimX: 0,
      aimY: 1,
      power: 500,
      spinA: 0,
      spinB: 0,
    ),
  ),
  // A 30 cm gap (6,000 u), b = ±0.4.
  const PoolScenario(
    name: 'follow',
    table: PoolTable.open,
    balls: [PoolBallAt(3, 0, 1143 + 6000)],
    input: PoolShotInput(
      place: (0, 0),
      aimX: 0,
      aimY: 1,
      power: 500,
      spinA: 0,
      spinB: 400,
    ),
  ),
  const PoolScenario(
    name: 'draw',
    table: PoolTable.open,
    balls: [PoolBallAt(3, 0, 1143 + 6000)],
    input: PoolShotInput(
      place: (0, 0),
      aimX: 0,
      aimY: 1,
      power: 500,
      spinA: 0,
      spinB: -400,
    ),
  ),
  // Half-ball: the object ball's centre one radius (572 u) off the line.
  const PoolScenario(
    name: 'half_ball_roll',
    table: PoolTable.open,
    balls: [PoolBallAt(3, 572, 12000)],
    input: PoolShotInput(
      place: (0, 0),
      aimX: 0,
      aimY: 1,
      power: 450,
      spinA: 0,
      spinB: 400,
    ),
  ),
  // Stunned: the gap is 2.5 cm at 3 m/s, so the ball has no time to roll.
  const PoolScenario(
    name: 'half_ball_stun',
    table: PoolTable.open,
    balls: [PoolBallAt(3, 572, 1500)],
    input: PoolShotInput(
      place: (0, 0),
      aimX: 0,
      aimY: 1,
      power: 600,
      spinA: 0,
      spinB: 0,
    ),
  ),
  const PoolScenario(
    name: 'rail_square',
    balls: [],
    input: PoolShotInput(
      place: (0, 10000),
      aimX: 1,
      aimY: 0,
      power: 400,
      spinA: 0,
      spinB: 400,
    ),
  ),
  PoolScenario(name: 'bank_45', balls: const [], input: _bank(0)),
  PoolScenario(name: 'bank_45_running', balls: const [], input: _bank(-500)),
  PoolScenario(name: 'bank_45_reverse', balls: const [], input: _bank(500)),
  // Frozen along the right rail (572 u from it) past the middle pocket.
  const PoolScenario(
    name: 'side_pocket_thin',
    balls: [],
    input: PoolShotInput(
      place: (9906 - 572, -6000),
      aimX: 0,
      aimY: 1,
      // Soft enough to stop before the corner pocket at the end of the rail.
      power: 180,
      spinA: 0,
      spinB: 400,
    ),
  ),
  PoolScenario(name: 'jaw_rattle_firm', balls: const [], input: _jaw(600)),
  PoolScenario(name: 'jaw_rattle_soft', balls: const [], input: _jaw(260)),
  const PoolScenario(
    name: 'squirt',
    table: PoolTable.open,
    balls: [],
    input: PoolShotInput(
      place: (0, 0),
      aimX: 0,
      aimY: 1,
      power: 600,
      spinA: 500,
      spinB: 0,
    ),
  ),
  PoolScenario(
    name: 'break',
    balls: PoolTable.sevenFoot.rack(),
    input: const PoolShotInput(
      place: (0, -9906),
      aimX: 0,
      aimY: 1,
      power: 1000,
      spinA: 0,
      spinB: 0,
    ),
  ),
]);

/// The scenario called [name]; throws [ArgumentError] when there is none.
PoolScenario poolScenario(String name) {
  for (final s in poolScenarios) {
    if (s.name == name) return s;
  }
  throw ArgumentError.value(name, 'name', 'no such pool scenario');
}
