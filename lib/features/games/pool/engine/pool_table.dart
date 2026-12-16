// The physics constants and the table's geometry (Spec §3.1, §3.6, §3.9).
//
// Both exist once. After any change to `PoolPhysics.v1` or
// `PoolTable.sevenFoot`: regenerate the fixture, re-run the server's
// recording tests, and look at the film strips again.
import 'package:flutter/foundation.dart' show immutable;

import 'pool_types.dart';

/// Every tunable constant of Spec §3.9, plus the cushion's fixed nose
/// geometry (nose height 0.7 × 2R, so the contact is 0.4 R above the centre).
@immutable
class PoolPhysics {
  const PoolPhysics({
    this.g = 9.81,
    this.muSlide = 0.20,
    this.muRoll = 0.012,
    this.spinDecel = 10.9,
    this.eBall = 0.94,
    this.muBall = 0.06,
    this.eCushion = 0.85,
    this.eCushionPerSpeed = 0.03,
    this.eCushionFloor = 0.55,
    this.muCushion = 0.20,
    this.jawScale = 0.75,
    this.squirt = 0.04,
    this.vMin = 0.25,
    this.vMax = 8.0,
    this.noseSin = 0.4,
    this.noseCos = 0.916515138991168,
  });

  final double g;
  final double muSlide, muRoll, spinDecel;
  final double eBall, muBall;
  final double eCushion, eCushionPerSpeed, eCushionFloor, muCushion;
  final double jawScale, squirt;
  final double vMin, vMax;

  /// sin θ and cos θ of the cushion's contact (literals: the engine uses no
  /// trigonometry). `noseCos = √0.84`.
  final double noseSin, noseCos;

  static const PoolPhysics v1 = PoolPhysics();

  PoolPhysics copyWith({
    double? g,
    double? muSlide,
    double? muRoll,
    double? spinDecel,
    double? eBall,
    double? muBall,
    double? eCushion,
    double? eCushionPerSpeed,
    double? eCushionFloor,
    double? muCushion,
    double? jawScale,
    double? squirt,
    double? vMin,
    double? vMax,
  }) => PoolPhysics(
    g: g ?? this.g,
    muSlide: muSlide ?? this.muSlide,
    muRoll: muRoll ?? this.muRoll,
    spinDecel: spinDecel ?? this.spinDecel,
    eBall: eBall ?? this.eBall,
    muBall: muBall ?? this.muBall,
    eCushion: eCushion ?? this.eCushion,
    eCushionPerSpeed: eCushionPerSpeed ?? this.eCushionPerSpeed,
    eCushionFloor: eCushionFloor ?? this.eCushionFloor,
    muCushion: muCushion ?? this.muCushion,
    jawScale: jawScale ?? this.jawScale,
    squirt: squirt ?? this.squirt,
    vMin: vMin ?? this.vMin,
    vMax: vMax ?? this.vMax,
    noseSin: noseSin,
    noseCos: noseCos,
  );
}

/// One pocket, in u. The cushion either side ends at a mouth point; a jaw
/// runs from each mouth point back to its throat point; a ball whose centre
/// is inside the capture circle is pocketed.
@immutable
class PoolPocket {
  const PoolPocket({
    required this.id,
    required this.mouthA,
    required this.mouthB,
    required this.throatA,
    required this.throatB,
    required this.capture,
    required this.captureRadius,
  });

  /// 0 bottom left, 1 bottom right, 2 middle left, 3 middle right, 4 top
  /// left, 5 top right.
  final int id;
  final (int, int) mouthA, mouthB, throatA, throatB, capture;

  /// In u.
  final double captureRadius;

  Map<String, Object> toJson() => {
    'id': id,
    'mouthA': [mouthA.$1, mouthA.$2],
    'mouthB': [mouthB.$1, mouthB.$2],
    'throatA': [throatA.$1, throatA.$2],
    'throatB': [throatB.$1, throatB.$2],
    'capture': [capture.$1, capture.$2],
    // A whole number of u is written as an integer.
    'captureRadius':
        captureRadius == captureRadius.roundToDouble()
            ? captureRadius.toInt()
            : captureRadius,
  };
}

/// The table, in u. Origin at the centre, `x` across (right positive), `y`
/// along (the foot, the far end, positive).
@immutable
class PoolTable {
  const PoolTable._({
    required this.halfWidth,
    required this.halfLength,
    required this.headString,
    required this.footSpot,
    required this.pockets,
    required this.hasCushions,
  });

  /// Cushion nose to cushion nose: `|x| ≤ halfWidth`, `|y| ≤ halfLength`.
  final int halfWidth, halfLength;

  /// The break is taken with the cue ball at `y ≤ headString`.
  final int headString;
  final (int, int) footSpot;
  final List<PoolPocket> pockets;

  /// False only for [open], the unbounded table the tests measure on.
  final bool hasCushions;

  /// The 7-foot table: 0.9906 × 1.9812 m.
  static const PoolTable sevenFoot = PoolTable._(
    halfWidth: 9906,
    halfLength: 19812,
    headString: -9906,
    footSpot: (0, 9906),
    hasCushions: true,
    pockets: [
      // Bottom left: Spec §3.6's corner column at (−9906, −19812).
      PoolPocket(
        id: 0,
        mouthA: (-9906 + 1778, -19812),
        mouthB: (-9906, -19812 + 1778),
        throatA: (-9906 + 1068, -19812 - 554),
        throatB: (-9906 - 554, -19812 + 1068),
        capture: (-9906 - 160, -19812 - 160),
        captureRadius: 1300,
      ),
      PoolPocket(
        id: 1,
        mouthA: (9906 - 1778, -19812),
        mouthB: (9906, -19812 + 1778),
        throatA: (9906 - 1068, -19812 - 554),
        throatB: (9906 + 554, -19812 + 1068),
        capture: (9906 + 160, -19812 - 160),
        captureRadius: 1300,
      ),
      // Middle left: the side column mirrored.
      PoolPocket(
        id: 2,
        mouthA: (-9906, -1370),
        mouthB: (-9906, 1370),
        throatA: (-9906 - 679, -1201),
        throatB: (-9906 - 679, 1201),
        capture: (-9906 - 1000, 0),
        captureRadius: 1260,
      ),
      // Middle right: Spec §3.6's side column at (9906, 0).
      PoolPocket(
        id: 3,
        mouthA: (9906, -1370),
        mouthB: (9906, 1370),
        throatA: (9906 + 679, -1201),
        throatB: (9906 + 679, 1201),
        capture: (9906 + 1000, 0),
        captureRadius: 1260,
      ),
      PoolPocket(
        id: 4,
        mouthA: (-9906 + 1778, 19812),
        mouthB: (-9906, 19812 - 1778),
        throatA: (-9906 + 1068, 19812 + 554),
        throatB: (-9906 - 554, 19812 - 1068),
        capture: (-9906 - 160, 19812 + 160),
        captureRadius: 1300,
      ),
      PoolPocket(
        id: 5,
        mouthA: (9906 - 1778, 19812),
        mouthB: (9906, 19812 - 1778),
        throatA: (9906 - 1068, 19812 + 554),
        throatB: (9906 + 554, 19812 - 1068),
        capture: (9906 + 160, 19812 + 160),
        captureRadius: 1300,
      ),
    ],
  );

  /// No cushions and no pockets: for measuring a ball on its own.
  static const PoolTable open = PoolTable._(
    halfWidth: 9906,
    halfLength: 19812,
    headString: -9906,
    footSpot: (0, 9906),
    hasCushions: false,
    pockets: [],
  );

  /// 2R in u.
  static const double ballDiameterU = 1143;

  /// Row pitch and ball pitch of the rack (a 0.05 mm gap between balls).
  static const int rackRowPitch = 990, rackBallPitch = 1144;

  /// The fifteen object balls, apex on the foot spot, rows towards the foot
  /// rail (Spec §3.1). No randomness.
  List<PoolBallAt> rack() {
    const rows = [
      [1],
      [10, 2],
      [3, 8, 11],
      [12, 4, 13, 5],
      [6, 14, 7, 15, 9],
    ];
    final out = <PoolBallAt>[];
    for (var k = 0; k < rows.length; k++) {
      final y = footSpot.$2 + k * rackRowPitch;
      for (var i = 0; i < rows[k].length; i++) {
        // Ball i of row k sits at (i − k/2) pitches from the centre line.
        final x = footSpot.$1 + ((2 * i - k) * rackBallPitch) ~/ 2;
        out.add(PoolBallAt(rows[k][i], x, y));
      }
    }
    out.sort((a, b) => a.id.compareTo(b.id));
    return out;
  }

  /// Null when the cue ball may be put down at [at]; otherwise `'off'`
  /// (not inside the cushions), `'pocket'` (inside a capture circle),
  /// `'ball'` (closer than 2R to a ball) or `'head'` (in front of the head
  /// string when [headOnly]).
  String? placementProblem(
    (int, int) at,
    List<PoolBallAt> balls, {
    required bool headOnly,
  }) {
    final (x, y) = at;
    const r = 571.5;
    if (x.abs() > halfWidth - r || y.abs() > halfLength - r) return 'off';
    for (final p in pockets) {
      final dx = (x - p.capture.$1).toDouble();
      final dy = (y - p.capture.$2).toDouble();
      if (dx * dx + dy * dy < p.captureRadius * p.captureRadius) {
        return 'pocket';
      }
    }
    for (final b in balls) {
      if (b.id == poolCue) continue;
      final dx = (x - b.x).toDouble();
      final dy = (y - b.y).toDouble();
      if (dx * dx + dy * dy < ballDiameterU * ballDiameterU) return 'ball';
    }
    if (headOnly && y > headString) return 'head';
    return null;
  }

  Map<String, Object> toJson() => {
    'unitMetres': poolUnit,
    'ballRadius': 571.5,
    'halfWidth': halfWidth,
    'halfLength': halfLength,
    'headString': headString,
    'footSpot': [footSpot.$1, footSpot.$2],
    'pockets': [for (final p in pockets) p.toJson()],
    // The wire's rail numbers (a cushion event's b): 0–3 in this order;
    // 4 is a jaw or a mouth point.
    'rails': ['bottom', 'right', 'top', 'left'],
  };
}
