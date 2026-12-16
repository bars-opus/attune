import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_die_cube.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// How the die is drawn.
enum SnakesDieLook {
  /// The player's to roll: a white die that is pulled down and let go.
  ready,

  /// In the air: the same die, tumbling; it takes no pull.
  rolling,

  /// While a move plays: a flat dark face, showing the roll.
  resting,
}

/// Where the pips of [face] sit on a 3x3 grid, each coordinate -1, 0 or 1
/// (x to the right, y down), in the usual patterns. A face outside 1 to 6
/// is drawn as the nearest one.
List<Offset> snakesDiePips(int face) => switch (face.clamp(1, 6)) {
  1 => const [Offset(0, 0)],
  2 => const [Offset(-1, -1), Offset(1, 1)],
  3 => const [Offset(-1, -1), Offset(0, 0), Offset(1, 1)],
  4 => const [Offset(-1, -1), Offset(1, -1), Offset(-1, 1), Offset(1, 1)],
  5 => const [
    Offset(-1, -1),
    Offset(1, -1),
    Offset(0, 0),
    Offset(-1, 1),
    Offset(1, 1),
  ],
  _ => const [
    Offset(-1, -1),
    Offset(-1, 0),
    Offset(-1, 1),
    Offset(1, -1),
    Offset(1, 0),
    Offset(1, 1),
  ],
};

/// Where the die is and how it is turned, this frame.
@immutable
class SnakesDiePose {
  const SnakesDiePose({
    required this.turn,
    this.place = Offset.zero,
    this.pull = 0,
  });

  final SnakesDieTurn turn;

  /// From home; y down, so a die in the air is above zero's other side.
  final Offset place;

  /// How far it is pulled, 0 to 1: the band is drawn while this is above 0.
  final double pull;
}

/// The die: the player's own, and the one control of a roll (pulled down
/// and let go, like a cue drawn back: owner 2026-12-14).
///
/// [SnakesDieLook.ready]: a white 3D die showing [face], one button for a
/// screen reader, "Roll the die". A finger pulls it down against a band
/// that resists more the further it goes ([pullFor] is a full pull); the
/// die winds back as it is pulled and [onNotch] is called at each eighth
/// of the way. Letting go throws it: [onRoll] is called with how hard (0 to
/// 1), and the die flies up, tumbling about an axis drawn at random, more
/// the harder it was pulled. Let go under [least], or tapped, it only
/// springs back: a tap shows the pull, it does not roll. A screen reader's
/// activation rolls at a half pull; so does a tap under reduce motion.
///
/// [SnakesDieLook.rolling]: tumbling; once [landing] is given it turns
/// down, over [landIn], to show that face. Under reduce motion no die and
/// a still ring; it takes no pull and says "Rolling" once, as a live
/// region. [SnakesDieLook.resting]: a flat face in the raised grey with no
/// shadow, its pips muted; not a button; "The die shows {n}". A die still
/// turning when it is told to rest finishes its turn first.
///
/// It writes nothing: the play screen's gate decides what a roll does. On
/// the partner's turn the play screen shows the shell's waiting mark in its
/// place (decision 26), not this.
class SnakesDieTile extends StatefulWidget {
  const SnakesDieTile({
    super.key,
    required this.face,
    required this.look,
    this.onRoll,
    this.landing,
    this.landIn = Duration.zero,
    this.pull,
    this.onNotch,
    this.random,
    this.size = 64,
  }) : assert(
         look != SnakesDieLook.ready || onRoll != null,
         'a ready die always has an action: a live-looking die that does '
         'nothing is never drawn',
       );

  /// 1 to 6.
  final int face;
  final SnakesDieLook look;

  /// Taken only when [look] is [SnakesDieLook.ready], and never null then
  /// (asserted). Given how hard the die was thrown, 0 to 1.
  final ValueChanged<double>? onRoll;

  /// While rolling: the face rolled, once it is known.
  final int? landing;

  /// How long from [landing] being given until the die has landed.
  final Duration landIn;

  /// Told how far the die is pulled, 0 to 1, while a finger holds it: what
  /// lies under the pull can make way.
  final ValueNotifier<double>? pull;

  /// One for each eighth of the pull, as it is first reached.
  final VoidCallback? onNotch;

  /// What a throw draws its axis, speed and drift from.
  final math.Random? random;

  /// The die's side, its shadow included.
  final double size;

  /// How far a finger travels for a full pull.
  static double pullFor(double size) => size * 1.5;

  /// How far the die itself moves when pulled by [power]: with the finger
  /// at first, less and less as the band tightens.
  static double travelFor(double size, double power) =>
      pullFor(size) * power * (1 - 0.42 * power);

  /// Let go below this, the die is not thrown.
  static const double least = 0.08;

  /// How hard a roll made without a pull is: a screen reader's, or a tap
  /// under reduce motion.
  static const double unpulled = 0.5;

  static const int notches = 8;

  /// A die that lands the moment its roll is known still takes this long to
  /// turn down to its face.
  static const Duration settleLeast = Duration(milliseconds: 280);

  @override
  State<SnakesDieTile> createState() => _SnakesDieTileState();
}

class _SnakesDieTileState extends State<SnakesDieTile>
    with SingleTickerProviderStateMixin {
  AppLocalizations get l => AppLocalizations.of(context)!;

  /// Only the die's painter listens: a frame of a pull or a throw rebuilds
  /// nothing.
  late final ValueNotifier<SnakesDiePose> _pose = ValueNotifier<SnakesDiePose>(
    SnakesDiePose(turn: SnakesDieTurn.facing(widget.face)),
  );
  late final Ticker _ticker = createTicker(_onTick);

  /// The ticker's time carried across its stops, in seconds.
  double _clock = 0;
  double _startedAt = 0;

  bool _still = false;

  // A pull.
  int? _pointer;
  double? _downAt;

  /// The furthest the finger has been from where it came down: under
  /// [_tapSlop], letting go is a tap.
  double _strayed = 0;
  static const double _tapSlop = 6;
  double _power = 0;
  int _notched = 0;

  // Springing back, or a tap's nudge: from [_easeFrom] at [_easeAt].
  double? _easeAt;
  double _easeFrom = 0;
  bool _nudging = false;

  // A throw.
  SnakesDieThrow? _throw;
  double _thrownAt = 0;

  bool get _pulling => _downAt != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = GameMotion.of(context, GameMotion.press) == Duration.zero;
    _sync(null);
  }

  @override
  void didUpdateWidget(SnakesDieTile old) {
    super.didUpdateWidget(old);
    _sync(old);
  }

  /// Follows the look it is given.
  void _sync(SnakesDieTile? old) {
    if (_still) {
      // No tumble under reduce motion: whatever was turning is where it
      // ends.
      _throw = null;
      _easeAt = null;
      if (!_pulling) _rest();
      return;
    }
    final look = widget.look;
    var thrown = _throw;
    if (look != SnakesDieLook.ready && _pulling) {
      // No longer the player's to roll: the finger holds nothing.
      final power = _power;
      _endPull();
      if (look != SnakesDieLook.rolling) _springBack(power);
    }
    if (look == SnakesDieLook.rolling && thrown == null) {
      // Rolling without having been pulled (a screen reader's roll, or a
      // screen opened mid-roll): thrown from where it sits.
      thrown = _begin(SnakesDieTile.unpulled);
    }
    if (thrown != null && thrown.landing == null) {
      final landing = widget.landing;
      if (look == SnakesDieLook.rolling && landing != null) {
        _land(landing, widget.landIn);
      } else if (look != SnakesDieLook.rolling && old != null) {
        // Told to rest (the roll came back after its tumble was over), or
        // ready again (the roll did not go through): it turns down to the
        // face it is given.
        if (old.look == SnakesDieLook.rolling) _land(widget.face, Duration.zero);
      }
    }
    if (thrown == null && !_pulling && _easeAt == null) _rest();
  }

  /// At home, showing the face.
  void _rest() {
    _pose.value = SnakesDiePose(turn: SnakesDieTurn.facing(widget.face));
    if (_ticker.isActive && _throw == null && _easeAt == null && !_pulling) {
      _stop();
    }
  }

  double get _now =>
      _ticker.isActive ? _startedAt + _elapsed : _clock;
  double _elapsed = 0;

  void _run() {
    if (_ticker.isActive) return;
    _startedAt = _clock;
    _elapsed = 0;
    _ticker.start();
  }

  void _stop() {
    if (!_ticker.isActive) return;
    _clock = _startedAt + _elapsed;
    _ticker.stop();
  }

  SnakesDieThrow _begin(double power) {
    final from = _pose.value;
    final thrown = SnakesDieThrow(
      power: power,
      random: widget.random ?? math.Random(),
      from: from.turn,
      pulled: from.place.dy,
      size: widget.size,
    );
    _run();
    _throw = thrown;
    _thrownAt = _now;
    _easeAt = null;
    return thrown;
  }

  void _land(int face, Duration over) {
    final least = SnakesDieTile.settleLeast;
    _throw?.land(
      face,
      at: _now - _thrownAt,
      over: (over < least ? least : over).inMicroseconds / 1e6,
    );
  }

  SnakesDiePose _pulled(double power, {double sway = 0}) => SnakesDiePose(
    // Wound back as it is drawn: its top edge tips away.
    turn:
        SnakesDieTurn.about((1, 0, 0), 0.85 * power) *
        SnakesDieTurn.facing(widget.face),
    place: Offset(sway, SnakesDieTile.travelFor(widget.size, power)),
    pull: power,
  );

  void _onTick(Duration elapsed) {
    _elapsed = elapsed.inMicroseconds / 1e6;
    final now = _now;
    final thrown = _throw;
    if (thrown != null) {
      final t = now - _thrownAt;
      if (thrown.settledAt(t) && t >= thrown.flightEnd) {
        // Landed and home: the look it was given is drawn from here.
        setState(() => _throw = null);
        _stop();
        _rest();
        return;
      }
      _pose.value = SnakesDiePose(
        turn: thrown.turnAt(t),
        place: thrown.placeAt(t),
      );
      return;
    }
    final easeAt = _easeAt;
    if (easeAt != null) {
      final length = _nudging ? 0.42 : 0.16;
      final s = ((now - easeAt) / length).clamp(0.0, 1.0);
      if (s >= 1) {
        _easeAt = null;
        _nudging = false;
        _stop();
        _rest();
        return;
      }
      _pose.value = _pulled(
        _nudging
            ? 0.3 * math.sin(math.pi * s)
            : _easeFrom * (1 - Curves.easeOutCubic.transform(s)),
      );
      return;
    }
    if (_pulling) {
      // Drawn right back, it strains: a small quick sway.
      final strain = ((_power - 0.9) / 0.1).clamp(0.0, 1.0);
      _pose.value = _pulled(
        _power,
        sway: strain * widget.size * 0.015 * math.sin(now * 60),
      );
      return;
    }
    _stop();
  }

  // ---- The pull.
  //
  // Read from the finger itself, not through a drag recogniser: the die
  // comes with the finger from its first movement, with no slop to cross.

  void _onDown(PointerDownEvent event) {
    if (_pulling) return;
    _easeAt = null;
    _nudging = false;
    _pointer = event.pointer;
    _downAt = event.localPosition.dy;
    _strayed = 0;
    _power = 0;
    _notched = 0;
    if (!_still) _run();
  }

  void _onMove(PointerMoveEvent event) {
    final down = _downAt;
    // A finger still down on a die that has gone keeps reporting here.
    if (!mounted || down == null || event.pointer != _pointer) return;
    final by = event.localPosition.dy - down;
    _strayed = math.max(_strayed, by.abs());
    final power = (by / SnakesDieTile.pullFor(widget.size)).clamp(0.0, 1.0);
    _power = power;
    widget.pull?.value = power;
    // One notch for each eighth first reached on this pull.
    final notch = (power * SnakesDieTile.notches + 1e-9).floor();
    while (_notched < notch) {
      _notched++;
      widget.onNotch?.call();
    }
    _pose.value = _pulled(power);
  }

  void _endPull() {
    _downAt = null;
    _pointer = null;
    _power = 0;
    widget.pull?.value = 0;
  }

  void _onUp(PointerEvent event) {
    if (!mounted || !_pulling || event.pointer != _pointer) return;
    final power = _power;
    final tapped = _strayed < _tapSlop;
    _endPull();
    final roll = widget.onRoll;
    if (event is PointerCancelEvent || roll == null) {
      _springBack(power);
      return;
    }
    if (tapped) {
      _onTap();
      return;
    }
    if (power < SnakesDieTile.least) {
      _springBack(power);
      return;
    }
    if (_still) {
      _rest();
    } else {
      _begin(power);
    }
    roll(power);
    // A roll that was not taken leaves the look as it was: the die comes
    // down on the face it had.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.look != SnakesDieLook.ready) return;
      if (_throw != null && _throw!.landing == null) {
        _land(widget.face, Duration.zero);
      }
    });
  }

  void _springBack(double from) {
    if (_still || from <= 0) {
      _rest();
      return;
    }
    _easeFrom = from;
    _easeAt = _now;
    _nudging = false;
    _run();
  }

  /// A tap does not roll: the die dips and comes back, to show the pull.
  /// Under reduce motion, where nothing can show it, a tap rolls.
  void _onTap() {
    if (_still) {
      widget.onRoll?.call(SnakesDieTile.unpulled);
      return;
    }
    _run();
    _easeAt = _now;
    _nudging = true;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _pose.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final look = widget.look;
    final roll = look == SnakesDieLook.ready ? widget.onRoll : null;
    // The shadow takes its depth below the face and 0.6 of it to the right;
    // the face is square, and the whole sits in [size].
    final depth = size * 0.08;
    final face = size - depth;

    final Widget drawn;
    if (look == SnakesDieLook.rolling && _still) {
      drawn = GameTile(
        depth: depth,
        child: SizedBox.square(
          dimension: face,
          child: Center(
            child: SizedBox.square(
              dimension: face * 0.5,
              child: const CircularProgressIndicator(
                value: 0.75,
                color: GameTheme.tileInk,
                strokeWidth: 4,
              ),
            ),
          ),
        ),
      );
    } else if (look == SnakesDieLook.resting && _throw == null) {
      drawn = Padding(
        padding: EdgeInsets.only(right: depth * GameTile.lean, bottom: depth),
        child: DecoratedBox(
          key: const ValueKey('snakes-die-resting'),
          decoration: BoxDecoration(
            color: GameTheme.raised,
            borderRadius: BorderRadius.circular(12),
          ),
          child: SizedBox.square(
            dimension: face,
            child: CustomPaint(
              painter: SnakesDieFacePainter(
                face: widget.face,
                size: size,
                color: GameTheme.mutedOnGround,
              ),
            ),
          ),
        ),
      );
    } else {
      final cube = SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: SnakesDieCubePainter(pose: _pose, size: size),
        ),
      );
      drawn =
          roll == null || _throw != null
              ? cube
              : Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: _onDown,
                onPointerMove: _onMove,
                onPointerUp: _onUp,
                onPointerCancel: _onUp,
                child: cube,
              );
    }

    return Semantics(
      container: true,
      excludeSemantics: true,
      button: roll != null,
      liveRegion: look == SnakesDieLook.rolling,
      label: switch (look) {
        SnakesDieLook.ready => SnakesStrings.rollTheDie(l),
        SnakesDieLook.rolling => SnakesStrings.rolling(l),
        SnakesDieLook.resting => SnakesStrings.dieShows(l, widget.face),
      },
      onTap: roll == null ? null : () => roll(SnakesDieTile.unpulled),
      child: SizedBox.square(
        dimension: size,
        child: Align(alignment: Alignment.topLeft, child: drawn),
      ),
    );
  }
}

/// The die as a cube: white faces with ink pips, shaded as they turn away,
/// on a shadow that stays on the ground while the die is in the air, and
/// the band it is pulled against while [SnakesDiePose.pull] is above zero.
///
/// It paints outside its box: a pulled die is below it, a thrown one above.
/// Each frame of [pose] repaints this alone.
@visibleForTesting
class SnakesDieCubePainter extends CustomPainter {
  SnakesDieCubePainter({required this.pose, required this.size})
    : super(repaint: pose);

  final ValueListenable<SnakesDiePose> pose;

  /// The die's side, its shadow included.
  final double size;

  /// A face turned fully away from the light.
  static final Color shade = Color.lerp(GameTheme.tile, GameTheme.tileInk, 0.3)!;

  /// What shows between the faces at the rounded edges.
  static final Color body = Color.lerp(GameTheme.tile, GameTheme.tileInk, 0.2)!;

  @override
  void paint(Canvas canvas, Size box) {
    final now = pose.value;
    final depth = size * 0.08;
    final side = size - depth;
    final home = Offset(side / 2, side / 2);
    final lift = math.max(0.0, -now.place.dy);
    final centre = home + now.place;

    // The band: from a post each side of home, round under the die.
    if (now.pull > 0) {
      final post = side * 0.95;
      final under = centre.dy + side / 2 + 2;
      final band =
          Path()
            ..moveTo(home.dx - post, home.dy)
            ..lineTo(centre.dx - side * 0.42, under)
            ..lineTo(centre.dx + side * 0.42, under)
            ..lineTo(home.dx + post, home.dy);
      canvas.drawPath(
        band,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          // It thins as it stretches.
          ..strokeWidth = size * (0.07 - 0.035 * now.pull)
          ..color = GameTheme.mutedOnGround,
      );
    }

    // The shadow: on the ground under the die, smaller and fainter the
    // higher the die is.
    final high = (lift / (size * 1.4)).clamp(0.0, 1.0);
    final ground = Offset(centre.dx, home.dy + math.max(0.0, now.place.dy));
    final cast = side * (1 - 0.18 * high);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: ground + Offset(depth * GameTile.lean, depth),
          width: cast,
          height: cast,
        ),
        Radius.circular(cast * 0.2),
      ),
      Paint()..color = GameTheme.tileShadow.withValues(alpha: 1 - 0.55 * high),
    );

    // The cube: nearer, so larger, the higher it is. Seen from [eye] in
    // front of its centre; its half-side is such that a face turned to the
    // viewer measures [across].
    final across = side * (1 + 0.22 * lift / size);
    final eye = across * 5;
    final half = across / 2 * eye / (eye + across / 2);
    final corner = half * 0.4;

    Offset seen(SnakesDieAxis point) {
      final (x, y, z) = point;
      final near = eye / (eye - z);
      return centre + Offset(x * near, y * near);
    }

    final frames = [
      for (var face = 1; face <= 6; face++)
        now.turn * SnakesDieTurn.faceFrame(face),
    ];

    // The body: the outline of all six rounded faces, filled, so the
    // rounded edges and corners are closed.
    final rim = <Offset>[];
    const arc = 4;
    for (final frame in frames) {
      for (var quarter = 0; quarter < 4; quarter++) {
        final cx = (quarter == 0 || quarter == 3 ? 1 : -1) * (half - corner);
        final cy = (quarter < 2 ? 1 : -1) * (half - corner);
        for (var k = 0; k <= arc; k++) {
          final a = (quarter + k / arc) * math.pi / 2;
          rim.add(
            seen(
              frame.apply((
                cx + corner * math.cos(a),
                cy + corner * math.sin(a),
                half,
              )),
            ),
          );
        }
      }
    }
    final hull = _hull(rim);
    final outline = Path()..moveTo(hull.first.dx, hull.first.dy);
    for (final point in hull.skip(1)) {
      outline.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(outline..close(), Paint()..color = body);

    final square = RRect.fromRectAndRadius(
      Rect.fromCircle(center: Offset.zero, radius: half),
      Radius.circular(corner),
    );
    final scale = 2 * half / side;
    final ink = Paint()..color = GameTheme.tileInk;
    for (var face = 1; face <= 6; face++) {
      final frame = frames[face - 1];
      final nx = frame.at(0, 2);
      final ny = frame.at(1, 2);
      final nz = frame.at(2, 2);
      // Turned away from the eye: not seen.
      if (nz * eye - half <= 0) continue;
      final tx = nx * half;
      final ty = ny * half;
      final w = 1 - nz * half / eye;
      canvas
        ..save()
        ..transform(
          Float64List.fromList([
            frame.at(0, 0) - centre.dx * frame.at(2, 0) / eye,
            frame.at(1, 0) - centre.dy * frame.at(2, 0) / eye,
            0,
            -frame.at(2, 0) / eye,
            frame.at(0, 1) - centre.dx * frame.at(2, 1) / eye,
            frame.at(1, 1) - centre.dy * frame.at(2, 1) / eye,
            0,
            -frame.at(2, 1) / eye,
            0,
            0,
            1,
            0,
            tx + centre.dx * w,
            ty + centre.dy * w,
            0,
            w,
          ]),
        )
        ..drawRRect(
          square,
          Paint()
            ..color =
                Color.lerp(
                  shade,
                  GameTheme.tile,
                  (nz + 0.3 * math.max(0.0, -ny)).clamp(0.0, 1.0),
                )!,
        );
      for (final pip in snakesDiePips(face)) {
        canvas.drawCircle(pip * (size * 0.27 * scale), size * 0.085 * scale, ink);
      }
      canvas.restore();
    }
  }

  /// The convex outline of [points], in order round it.
  static List<Offset> _hull(List<Offset> points) {
    final sorted = [...points]..sort(
      (a, b) => a.dx != b.dx ? a.dx.compareTo(b.dx) : a.dy.compareTo(b.dy),
    );
    double cross(Offset o, Offset a, Offset b) =>
        (a.dx - o.dx) * (b.dy - o.dy) - (a.dy - o.dy) * (b.dx - o.dx);
    final out = <Offset>[];
    for (final pass in [sorted, sorted.reversed.toList()]) {
      final start = out.length;
      for (final point in pass) {
        while (out.length >= start + 2 &&
            cross(out[out.length - 2], out.last, point) <= 0) {
          out.removeLast();
        }
        out.add(point);
      }
      out.removeLast();
    }
    return out;
  }

  @override
  bool shouldRepaint(SnakesDieCubePainter old) =>
      !identical(old.pose, pose) || old.size != size;
}

/// A die's face: its pips, discs of radius `size * 0.085` on a 3x3 grid
/// whose outer points sit `size * 0.27` from the centre of the box it paints.
@visibleForTesting
class SnakesDieFacePainter extends CustomPainter {
  SnakesDieFacePainter({
    required this.face,
    required this.size,
    required this.color,
  });

  final int face;

  /// The die's side, which sizes the pips.
  final double size;
  final Color color;

  @override
  void paint(Canvas canvas, Size box) {
    final centre = box.center(Offset.zero);
    final apart = size * 0.27;
    final paint = Paint()..color = color;
    for (final pip in snakesDiePips(face)) {
      canvas.drawCircle(centre + pip * apart, size * 0.085, paint);
    }
  }

  @override
  bool shouldRepaint(SnakesDieFacePainter old) =>
      old.face != face || old.size != size || old.color != color;
}
