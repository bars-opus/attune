import 'dart:math' as math;

import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter_test/flutter_test.dart';

double _dist((int, int) a, (int, int) b) {
  final dx = (a.$1 - b.$1).toDouble();
  final dy = (a.$2 - b.$2).toDouble();
  return math.sqrt(dx * dx + dy * dy);
}

void main() {
  const table = PoolTable.sevenFoot;

  test('the rack is fifteen balls with the 8 in the middle', () {
    final rack = table.rack();
    expect(rack, hasLength(15));
    expect(rack.map((b) => b.id).toSet(), {for (var i = 1; i <= 15; i++) i});
    final eight = rack.firstWhere((b) => b.id == 8);
    expect((eight.x, eight.y), (0, 9906 + 2 * 990));
    final one = rack.firstWhere((b) => b.id == 1);
    expect((one.x, one.y), table.footSpot);
    final lastRowY = 9906 + 4 * 990;
    final lastRow =
        rack.where((b) => b.y == lastRowY).toList()
          ..sort((a, b) => a.x.compareTo(b.x));
    expect(lastRow, hasLength(5));
    expect(lastRow.first.id, 6);
    expect(lastRow.last.id, 9);
  });

  test('no two racked balls overlap', () {
    final rack = table.rack();
    for (var i = 0; i < rack.length; i++) {
      for (var j = i + 1; j < rack.length; j++) {
        final d = _dist((rack[i].x, rack[i].y), (rack[j].x, rack[j].y));
        expect(
          d,
          greaterThanOrEqualTo(1143),
          reason: '${rack[i].id}-${rack[j].id}',
        );
      }
    }
  });

  test('six pockets, mirrored', () {
    expect(table.pockets, hasLength(6));
    final p0 = table.pockets[0];
    expect(p0.id, 0);
    (int, int) at((int, int) o, (int, int) d) => (o.$1 + d.$1, o.$2 + d.$2);
    const c = (-9906, -19812);
    expect(p0.mouthA, at(c, (1778, 0)));
    expect(p0.mouthB, at(c, (0, 1778)));
    expect(p0.throatA, at(c, (1068, -554)));
    expect(p0.throatB, at(c, (-554, 1068)));
    expect(p0.capture, at(c, (-160, -160)));
    expect(p0.captureRadius, 1300);

    final p1 = table.pockets[1];
    (int, int) mx((int, int) p) => (-p.$1, p.$2);
    expect(p1.mouthA, mx(p0.mouthA));
    expect(p1.mouthB, mx(p0.mouthB));
    expect(p1.throatA, mx(p0.throatA));
    expect(p1.throatB, mx(p0.throatB));
    expect(p1.capture, mx(p0.capture));

    final p3 = table.pockets[3];
    const s = (9906, 0);
    expect(p3.mouthA, at(s, (0, -1370)));
    expect(p3.mouthB, at(s, (0, 1370)));
    expect(p3.throatA, at(s, (679, -1201)));
    expect(p3.throatB, at(s, (679, 1201)));
    expect(p3.capture, at(s, (1000, 0)));
    expect(p3.captureRadius, 1260);
    expect(table.pockets[2].capture, mx(p3.capture));
    (int, int) my((int, int) p) => (p.$1, -p.$2);
    expect(table.pockets[4].capture, my(p0.capture));
    expect(table.pockets[5].capture, my(p1.capture));
  });

  test('each throat lies inside its capture circle', () {
    for (final p in table.pockets) {
      expect(_dist(p.throatA, p.capture), lessThan(p.captureRadius));
      expect(_dist(p.throatB, p.capture), lessThan(p.captureRadius));
    }
  });

  test('placement', () {
    final rack = table.rack();
    expect(
      table.placementProblem((0, -9906), const [], headOnly: true),
      isNull,
    );
    expect(table.placementProblem((0, 9906), rack, headOnly: false), 'ball');
    expect(
      table.placementProblem((-9200, -19100), const [], headOnly: false),
      'pocket',
    );
    expect(table.placementProblem((0, 0), const [], headOnly: true), 'head');
    expect(table.placementProblem((9906, 0), const [], headOnly: false), 'off');
  });

  test('the input says what is wrong with it', () {
    PoolShotInput make({
      int ax = 0,
      int ay = 1,
      int power = 500,
      int a = 0,
      int b = 0,
    }) => PoolShotInput(
      place: null,
      aimX: ax,
      aimY: ay,
      power: power,
      spinA: a,
      spinB: b,
    );
    expect(make(power: 0).problem, isNotNull);
    expect(make(power: 1001).problem, isNotNull);
    expect(make(ax: 0, ay: 0).problem, isNotNull);
    expect(make(a: 400, b: 400).problem, isNotNull);
    expect(make(ax: 1000001).problem, isNotNull);

    const legal = PoolShotInput(
      place: (120, -10000),
      aimX: -3,
      aimY: 7,
      power: 640,
      spinA: -300,
      spinB: 400,
      call: 4,
    );
    expect(legal.problem, isNull);
    final back = PoolShotInput.fromJson(legal.toJson());
    expect(back, legal);
    expect(back.toJson(), legal.toJson());
    expect(legal.toJson(), {
      'place': [120, -10000],
      'aim': [-3, 7],
      'power': 640,
      'spin': [-300, 400],
      'call': 4,
    });
    expect(
      () => PoolShotInput.fromJson(const {'aim': 'x'}),
      throwsFormatException,
    );
  });

  test('groups', () {
    expect(poolGroupOf(3), PoolGroup.solids);
    expect(poolGroupOf(12), PoolGroup.stripes);
    expect(poolGroupOf(8), isNull);
    expect(poolGroupOf(0), isNull);
  });

  test('the table writes itself in u', () {
    final json = table.toJson();
    expect(json['halfWidth'], 9906);
    expect(json['halfLength'], 19812);
    expect((json['pockets']! as List).length, 6);
  });
}
