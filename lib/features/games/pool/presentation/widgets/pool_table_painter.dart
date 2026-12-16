import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:flutter/material.dart';

import 'pool_viewport.dart';

/// Pool's look: the table at night (Spec §2). Starting values; the owner may
/// retune them.
abstract final class PoolLook {
  /// Pool's colour on every screen.
  static const GameTheme theme = GameTheme(primary: GameColors.pool);

  /// Pine-green cloth, lighter where the lamp is.
  static const Color cloth = Color(0xFF1F6B52);
  static const Color clothLight = Color(0xFF2A7A5E);

  /// The cushion: the cloth over the rubber, a shade darker.
  static const Color cushion = Color(0xFF175843);

  /// Walnut rails with one bevel.
  static const Color rail = Color(0xFF7A4A24);
  static const Color railBevel = Color(0xFF9A6233);

  static const Color pocket = Color(0xFF0A0A0A);

  /// Brass: the sights and the pockets' lips.
  static const Color sight = Color(0xFFC9A24A);

  /// The light rim round every ball. Several ball colours are under 3:1 on
  /// the cloth, so no ball is found by its hue alone (a test holds this
  /// colour at 3:1 or better against [cloth]).
  static const Color rim = Color(0xFFF2EEE4);

  /// The generic numbered set; 9–15 are 1–7's colours on a white ball.
  static Color ball(int id) => _balls[id > 8 ? id - 8 : id];

  static const List<Color> _balls = [
    Color(0xFFF4F1E8), // cue
    Color(0xFFF2C230), // 1 yellow
    Color(0xFF2C5BD8), // 2 blue
    Color(0xFFE0402E), // 3 red
    Color(0xFF7B47C2), // 4 purple
    Color(0xFFF08A24), // 5 orange
    Color(0xFF2E9E57), // 6 green
    Color(0xFF8E2A35), // 7 maroon
    Color(0xFF151515), // 8 black
  ];
}

/// The still table: rails, cushions, cloth, pockets, sights and the head
/// string (Spec §9). Meant to sit in its own `RepaintBoundary`: it repaints
/// only when one of its fields changes, never while balls move.
class PoolTablePainter extends CustomPainter {
  PoolTablePainter(
    this.viewport, {
    this.headLit = false,
    this.calledPocket,
    this.pulse = 0,
  });

  final PoolViewport viewport;

  /// Ball in hand on the break: the area behind the head string is lit.
  final bool headLit;

  /// The pocket called for the 8, which keeps a double ring.
  final int? calledPocket;

  /// 0 draws no pocket rings; above 0 every other pocket has a ring this
  /// strong (the play screen pulses it; under Reduce Motion it holds 1).
  final double pulse;

  /// The brass lip round each pocket.
  static double lipWidth(PoolViewport v) => (0.006 * v.scale).clamp(1.0, 4.0);

  /// Half the height of a brass sight.
  static double sightSize(PoolViewport v) => (0.012 * v.scale).clamp(2.5, 3.0);

  @override
  void paint(Canvas canvas, Size size) {
    final v = viewport;
    final s = v.scale;
    final cloth = v.cloth;
    final outer = v.outer;
    final corner = Radius.circular(0.035 * s);

    // Rails, the bevel, the cushion, the cloth.
    canvas.drawRRect(
      RRect.fromRectAndRadius(outer, corner),
      Paint()..color = PoolLook.rail,
    );
    final bevel = cloth.inflate((PoolViewport.cushionMetres + 0.012) * s);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bevel, Radius.circular(0.012 * s)),
      Paint()..color = PoolLook.railBevel,
    );
    canvas.drawRect(
      cloth.inflate(PoolViewport.cushionMetres * s),
      Paint()..color = PoolLook.cushion,
    );
    canvas.drawRect(
      cloth,
      Paint()
        ..shader = RadialGradient(
          colors: const [PoolLook.clothLight, PoolLook.cloth],
          radius: 0.62,
        ).createShader(cloth),
    );

    // The head area, lit for ball in hand on the break.
    final headY = v.toScreenU(0, v.table.headString).dy;
    if (headLit) {
      canvas.drawRect(
        Rect.fromLTRB(cloth.left, headY, cloth.right, cloth.bottom),
        Paint()..color = const Color(0x24FFFFFF),
      );
    }
    canvas.drawLine(
      Offset(cloth.left, headY),
      Offset(cloth.right, headY),
      Paint()
        ..color = headLit ? const Color(0x99FFFFFF) : const Color(0x24FFFFFF)
        ..strokeWidth = headLit ? 1.5 : 1,
    );
    final foot = v.table.footSpot;
    canvas.drawCircle(
      v.toScreenU(foot.$1, foot.$2),
      (0.004 * s).clamp(1.0, 3.0),
      Paint()..color = const Color(0x33FFFFFF),
    );

    _sights(canvas);

    // Pockets, clipped to the table's outline.
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(outer, corner));
    final lip =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = lipWidth(v)
          ..color = PoolLook.sight;
    for (var p = 0; p < v.table.pockets.length; p++) {
      final c = v.pocketCentre(p);
      final r = v.pocketRadius(p);
      canvas.drawCircle(c, r, Paint()..color = PoolLook.pocket);
      canvas.drawCircle(c, r, lip);
    }
    canvas.restore();

    // Rings: every pocket while one is to be called, the called one double.
    for (var p = 0; p < v.table.pockets.length; p++) {
      final c = v.pocketCentre(p);
      final r = v.pocketRadius(p) + 0.014 * s;
      if (p == calledPocket) {
        final ring =
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5
              ..color = GameTheme.onGround;
        canvas.drawCircle(c, r, ring);
        canvas.drawCircle(c, r + 5, ring..strokeWidth = 1.5);
      } else if (pulse > 0) {
        canvas.drawCircle(
          c,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = GameTheme.onGround.withValues(
              alpha: 0.3 + 0.7 * pulse.clamp(0.0, 1.0),
            ),
        );
      }
    }
  }

  /// Brass diamonds on the wood: three between each pair of pockets.
  void _sights(Canvas canvas) {
    final v = viewport;
    final w = v.table.halfWidth;
    final l = v.table.halfLength;
    // The middle of the wood, beyond the cushion.
    final out =
        ((PoolViewport.cushionMetres + PoolViewport.railMetres) / 2) *
        poolUnitsPerMetre; // in u
    final size = sightSize(v);
    final paint = Paint()..color = PoolLook.sight;
    void diamond(Offset c) {
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy - size)
          ..lineTo(c.dx + size * 0.6, c.dy)
          ..lineTo(c.dx, c.dy + size)
          ..lineTo(c.dx - size * 0.6, c.dy)
          ..close(),
        paint,
      );
    }

    for (final k in [1, 2, 3]) {
      for (final side in [-1, 1]) {
        // The long rails, each half.
        final y1 = (l * k) ~/ 4;
        diamond(v.toScreenU((side * (w + out)).round(), y1));
        diamond(v.toScreenU((side * (w + out)).round(), -y1));
        // The end rails.
        final x = ((k - 2) * w) ~/ 2;
        diamond(v.toScreenU(x, (side * (l + out)).round()));
      }
    }
  }

  @override
  bool shouldRepaint(PoolTablePainter old) =>
      old.viewport != viewport ||
      old.headLit != headLit ||
      old.calledPocket != calledPocket ||
      old.pulse != pulse;
}
