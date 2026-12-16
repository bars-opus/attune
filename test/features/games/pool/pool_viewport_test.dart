import 'dart:math' as math;
import 'dart:typed_data';

import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_ball_painter.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_painter.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_viewport.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart' show contrast;

Float64List _identity() => Float64List.fromList([1, 0, 0, 0, 1, 0, 0, 0, 1]);

void main() {
  const small = Size(320, 344);
  const medium = Size(390, 523);

  test('the head is at the bottom, and a point goes there and back', () {
    final v = PoolViewport(medium, PoolTable.sevenFoot);
    expect(v.toScreen(0, -0.99).dy, greaterThan(v.toScreen(0, 0.99).dy));
    expect(v.toScreen(0.4, 0).dx, greaterThan(v.toScreen(-0.4, 0).dx));
    for (final (x, y) in [(0.0, 0.0), (0.31, -0.77), (-0.49, 0.98)]) {
      final (bx, by) = v.toTable(v.toScreen(x, y));
      expect(bx, closeTo(x, 1e-9));
      expect(by, closeTo(y, 1e-9));
    }
  });

  test('the cloth is 2:1 and centred, and the table fits the box', () {
    for (final size in [small, medium, const Size(1024, 900)]) {
      final v = PoolViewport(size, PoolTable.sevenFoot);
      expect(v.cloth.height / v.cloth.width, closeTo(2, 1e-9));
      expect(v.cloth.center.dx, closeTo(size.width / 2, 1e-9));
      expect(v.cloth.center.dy, closeTo(size.height / 2, 1e-9));
      expect(v.outer.left, greaterThanOrEqualTo(-1e-9));
      expect(v.outer.top, greaterThanOrEqualTo(-1e-9));
      expect(v.outer.right, lessThanOrEqualTo(size.width + 1e-9));
      expect(v.outer.bottom, lessThanOrEqualTo(size.height + 1e-9));
    }
  });

  test('at 320×344 the ball is at least 8.5 px across, at 390×523 at '
      'least 13', () {
    expect(
      PoolViewport(small, PoolTable.sevenFoot).ballRadius * 2,
      greaterThanOrEqualTo(8.5),
    );
    expect(
      PoolViewport(medium, PoolTable.sevenFoot).ballRadius * 2,
      greaterThanOrEqualTo(13),
    );
  });

  test('pocket targets are at least 48×48 and inside the box', () {
    for (final size in [small, medium]) {
      final v = PoolViewport(size, PoolTable.sevenFoot);
      for (var p = 0; p < 6; p++) {
        final t = v.pocketTarget(p);
        expect(t.width, greaterThanOrEqualTo(48 - 1e-9), reason: 'pocket $p');
        expect(t.height, greaterThanOrEqualTo(48 - 1e-9), reason: 'pocket $p');
        expect(t.left, greaterThanOrEqualTo(0), reason: 'pocket $p at $size');
        expect(t.top, greaterThanOrEqualTo(0), reason: 'pocket $p at $size');
        expect(t.right, lessThanOrEqualTo(size.width + 1e-9));
        expect(t.bottom, lessThanOrEqualTo(size.height + 1e-9));
        // The target is over its own pocket.
        final c = PoolTable.sevenFoot.pockets[p].capture;
        final at = v.toScreen(
          c.$1 / poolUnitsPerMetre,
          c.$2 / poolUnitsPerMetre,
        );
        expect(t.contains(at), isTrue, reason: 'pocket $p');
      }
    }
  });

  test('every pocket\'s drawn hole lies inside the box and the table', () {
    for (final size in [small, medium]) {
      final v = PoolViewport(size, PoolTable.sevenFoot);
      final box = Offset.zero & size;
      for (var p = 0; p < 6; p++) {
        final hole = Rect.fromCircle(
          center: v.pocketCentre(p),
          radius: v.pocketRadius(p) + PoolTablePainter.lipWidth(v) / 2,
        );
        for (final outer in [box, v.outer]) {
          expect(hole.left, greaterThanOrEqualTo(outer.left - 1e-9),
              reason: 'pocket $p at $size');
          expect(hole.top, greaterThanOrEqualTo(outer.top - 1e-9),
              reason: 'pocket $p at $size');
          expect(hole.right, lessThanOrEqualTo(outer.right + 1e-9),
              reason: 'pocket $p at $size');
          expect(hole.bottom, lessThanOrEqualTo(outer.bottom + 1e-9),
              reason: 'pocket $p at $size');
        }
      }
    }
  });

  test('the brass sights can be seen: 2.5 to 3 px', () {
    for (final size in [small, medium]) {
      final s = PoolTablePainter.sightSize(PoolViewport(size, PoolTable.sevenFoot));
      expect(s, inInclusiveRange(2.5, 3.0), reason: '$size');
    }
  });

  test('rolling a ball one circumference brings its face back', () {
    const c = 2 * math.pi * poolBallRadius;
    for (final (dx, dy) in [(c, 0.0), (0.0, -c), (c * 0.6, c * 0.8)]) {
      var turn = _identity();
      // In small steps, as the table view rolls it frame by frame.
      for (var i = 0; i < 50; i++) {
        turn = poolRolled(turn, dx / 50, dy / 50);
      }
      for (var i = 0; i < 9; i++) {
        expect(turn[i], closeTo(_identity()[i], 1e-9), reason: 'entry $i');
      }
    }
  });

  test('half a turn turns the number away from the viewer', () {
    const half = math.pi * poolBallRadius;
    final turn = poolRolled(_identity(), half, 0);
    // The body's z axis (the number) now points down into the cloth.
    expect(turn[8], closeTo(-1, 1e-9));
  });

  test('every ball has a rim that is 3:1 on the cloth', () {
    for (var id = 0; id <= 15; id++) {
      expect(
        contrast(PoolLook.rim, PoolLook.cloth),
        greaterThanOrEqualTo(3),
        reason: 'ball $id',
      );
      expect(PoolLook.ball(id).a, 1);
    }
  });

  test('stripes share their colour with their solid, and Pool has its '
      'colour', () {
    for (var id = 9; id <= 15; id++) {
      expect(PoolLook.ball(id), PoolLook.ball(id - 8));
    }
    expect(PoolLook.theme.primary, GameColors.pool);
    expect(
      contrast(GameTheme.onGround, GameColors.pool),
      greaterThanOrEqualTo(3),
    );
  });

  test('the table painter repaints only when what it draws changes', () {
    final v = PoolViewport(medium, PoolTable.sevenFoot);
    final a = PoolTablePainter(v);
    expect(a.shouldRepaint(PoolTablePainter(v)), isFalse);
    expect(
      a.shouldRepaint(
        PoolTablePainter(PoolViewport(medium, PoolTable.sevenFoot)),
      ),
      isFalse,
    );
    expect(a.shouldRepaint(PoolTablePainter(v, headLit: true)), isTrue);
    expect(a.shouldRepaint(PoolTablePainter(v, calledPocket: 2)), isTrue);
    expect(a.shouldRepaint(PoolTablePainter(v, pulse: 0.5)), isTrue);
    expect(
      a.shouldRepaint(
        PoolTablePainter(PoolViewport(small, PoolTable.sevenFoot)),
      ),
      isTrue,
    );
  });
}
