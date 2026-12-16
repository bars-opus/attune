import 'dart:math' as math;
import 'dart:typed_data';

import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_die_cube.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_die_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import '../support/en.dart';

/// The die: what it draws in each look, what a finger and a screen reader
/// can do with it, and that it can be read without colour. Since owner
/// 2026-12-14 it is a 3D die, pulled down and let go.

/// What a painter draws: the pips, the faces (one per transform), the band.
class _Drawn implements Canvas {
  final pips = <({Offset c, double radius, Color color})>[];
  final faces = <({RRect rrect, Color color})>[];
  final shadows = <({RRect rrect, Color color})>[];
  final strokes = <({Path path, Paint paint})>[];
  final fills = <Path>[];
  var _inFace = 0;
  final other = <String>[];

  @override
  void save() => _inFace++;

  @override
  void restore() => _inFace--;

  @override
  void transform(Float64List matrix4) {}

  @override
  void drawCircle(Offset c, double radius, Paint paint) =>
      pips.add((c: c, radius: radius, color: paint.color));

  @override
  void drawRRect(RRect rrect, Paint paint) => (_inFace > 0 ? faces : shadows)
      .add((rrect: rrect, color: paint.color));

  @override
  void drawPath(Path path, Paint paint) {
    if (paint.style == PaintingStyle.stroke) {
      strokes.add((path: path, paint: paint));
    } else {
      fills.add(path);
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    other.add(invocation.memberName.toString());
    return null;
  }
}

bool _same(Color a, Color b) => a.toARGB32() == b.toARGB32();

Element? _paintOf<T extends CustomPainter>(WidgetTester tester) {
  final paints =
      find
          .descendant(
            of: find.byType(SnakesDieTile),
            matching: find.byWidgetPredicate(
              (w) => w is CustomPaint && w.painter is T,
            ),
          )
          .evaluate()
          .toList();
  if (paints.isEmpty) return null;
  expect(paints, hasLength(1));
  return paints.single;
}

/// The die's painter (the cube's, or the flat face's), painted on a
/// recorder.
_Drawn _painted(WidgetTester tester) {
  final drawn = _Drawn();
  final paint = _paintOf<SnakesDieCubePainter>(tester) ??
      _paintOf<SnakesDieFacePainter>(tester);
  if (paint == null) return drawn;
  (paint.widget as CustomPaint).painter!.paint(drawn, paint.size!);
  expect(drawn.other, isEmpty);
  return drawn;
}

/// Where the cube is and how it is turned; null when no cube is drawn.
SnakesDiePose? _pose(WidgetTester tester) {
  final paint = _paintOf<SnakesDieCubePainter>(tester);
  if (paint == null) return null;
  return ((paint.widget as CustomPaint).painter! as SnakesDieCubePainter)
      .pose
      .value;
}

double _from(SnakesDieTurn turn, int face) =>
    (turn * SnakesDieTurn.facing(face).inverse).angle;

/// A finger put down on the die and drawn [by] down, in steps; still down.
Future<TestGesture> _pull(WidgetTester tester, double by) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.byType(SnakesDieTile)),
  );
  const steps = 12;
  for (var i = 0; i < steps; i++) {
    await gesture.moveBy(Offset(0, by / steps));
    await tester.pump(const Duration(milliseconds: 8));
  }
  return gesture;
}

class _Host extends StatefulWidget {
  const _Host({required this.die});

  final ValueNotifier<SnakesDieTile> die;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<SnakesDieTile>(
    valueListenable: widget.die,
    builder: (context, die, _) => die,
  );
}

Future<ValueNotifier<SnakesDieTile>> _pump(
  WidgetTester tester,
  SnakesDieTile die, {
  bool reduceMotion = false,
}) async {
  useSurface(tester, phone);
  final host = ValueNotifier<SnakesDieTile>(die);
  addTearDown(host.dispose);
  await tester.pumpWidget(
    gameHost(
      Scaffold(
        backgroundColor: GameTheme.ground,
        body: Center(child: _Host(die: host)),
      ),
      prefs: await testPrefs(),
      reduceMotion: reduceMotion,
    ),
  );
  return host;
}

void _activate(WidgetTester tester, SemanticsNode node) {
  tester.binding.performSemanticsAction(
    SemanticsActionEvent(
      type: SemanticsAction.tap,
      viewId: tester.view.viewId,
      nodeId: node.id,
    ),
  );
}

/// The one node the die is to a screen reader.
SemanticsNode _node(WidgetTester tester) {
  final node = tester.getSemantics(find.byType(SnakesDieTile));
  // Nothing under it: the pips and the tile say nothing of their own.
  expect(node.childrenCount, 0);
  return node;
}

void main() {
  testWidgets('ready: a white die face-on with the face\'s pips, and one '
      'control a screen reader can activate', (tester) async {
    final handle = tester.ensureSemantics();
    final rolls = <double>[];
    await _pump(
      tester,
      SnakesDieTile(face: 4, look: SnakesDieLook.ready, onRoll: rolls.add),
    );

    final drawn = _painted(tester);
    // One face is seen, square on: white, on its dark shadow.
    expect(drawn.faces, hasLength(1));
    expect(_same(drawn.faces.single.color, GameTheme.tile), isTrue);
    expect(drawn.shadows, hasLength(1));
    expect(_same(drawn.shadows.single.color, GameTheme.tileShadow), isTrue);
    expect(drawn.strokes, isEmpty, reason: 'no band until it is pulled');
    expect(drawn.pips, hasLength(4));
    for (final pip in drawn.pips) {
      expect(_same(pip.color, GameTheme.tileInk), isTrue);
    }
    expect(snakesDieFaceToward(_pose(tester)!.turn), 4);
    expect(_from(_pose(tester)!.turn, 4), 0);
    expect(tester.hasRunningAnimations, isFalse);

    final node = _node(tester);
    expect(
      node,
      matchesSemantics(
        label: SnakesStrings.rollTheDie(en),
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(find.bySemanticsLabel(SnakesStrings.rollTheDie(en)), findsOneWidget);

    // A screen reader cannot pull: its activation rolls, at a half pull.
    _activate(tester, node);
    await tester.pump();
    expect(rolls, [SnakesDieTile.unpulled]);
    handle.dispose();
  });

  test('the pips of each face', () {
    // The 3x3 grid, each pip where a die has it.
    const usual = <int, Set<(int, int)>>{
      1: {(0, 0)},
      2: {(-1, -1), (1, 1)},
      3: {(-1, -1), (0, 0), (1, 1)},
      4: {(-1, -1), (1, -1), (-1, 1), (1, 1)},
      5: {(-1, -1), (1, -1), (0, 0), (-1, 1), (1, 1)},
      6: {(-1, -1), (-1, 0), (-1, 1), (1, -1), (1, 0), (1, 1)},
    };
    for (var face = 1; face <= 6; face++) {
      final pips = snakesDiePips(face);
      expect(pips, hasLength(face), reason: '$face');
      expect({for (final p in pips) (p.dx.round(), p.dy.round())}, usual[face]);
    }
    // A face out of range is never drawn as nothing.
    expect(snakesDiePips(0), hasLength(1));
    expect(snakesDiePips(9), hasLength(6));
  });

  testWidgets('the pips sit on the grid the plan gives', (tester) async {
    await _pump(
      tester,
      SnakesDieTile(face: 6, look: SnakesDieLook.resting),
    );
    final paint = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is SnakesDieFacePainter,
    );
    final size = tester.getSize(paint);
    final centre = size.center(Offset.zero);
    final pips = _painted(tester).pips;
    expect(pips, hasLength(6));
    for (final pip in pips) {
      final from = pip.c - centre;
      expect(from.dx.abs(), closeTo(64 * 0.27, 1e-9));
      expect(from.dy.abs(), anyOf(closeTo(0, 1e-9), closeTo(64 * 0.27, 1e-9)));
    }
  });

  group('the pull (owner 2026-12-14)', () {
    testWidgets('pulled a little and let go it is thrown a little; pulled '
        'right down, with all its force; never more', (tester) async {
      for (final (by, power) in [(24.0, 0.25), (48.0, 0.5), (96.0, 1.0), (
        170.0,
        1.0,
      )]) {
        final rolls = <double>[];
        await _pump(
          tester,
          SnakesDieTile(face: 2, look: SnakesDieLook.ready, onRoll: rolls.add),
        );
        final finger = await _pull(tester, by);
        expect(rolls, isEmpty, reason: 'not until it is let go');
        await finger.up();
        await tester.pump();
        expect(rolls, hasLength(1), reason: '$by');
        expect(rolls.single, closeTo(power, 1e-6));
        await tester.pumpWidget(const SizedBox());
      }
      expect(SnakesDieTile.pullFor(64), 96);
    });

    testWidgets('the die comes with the finger against a band: with it at '
        'first, less and less as it tightens, winding back as it goes', (
      tester,
    ) async {
      final pull = ValueNotifier<double>(0);
      addTearDown(pull.dispose);
      await _pump(
        tester,
        SnakesDieTile(
          face: 2,
          look: SnakesDieLook.ready,
          onRoll: (_) {},
          pull: pull,
        ),
      );
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(SnakesDieTile)),
      );
      var travelled = 0.0;
      var wound = 0.0;
      var gained = double.infinity;
      for (var i = 1; i <= 8; i++) {
        await finger.moveBy(const Offset(0, 12));
        await tester.pump(const Duration(milliseconds: 8));
        final pose = _pose(tester)!;
        expect(pose.pull, closeTo(i / 8, 1e-6));
        expect(pull.value, closeTo(i / 8, 1e-6));
        final gain = pose.place.dy - travelled;
        expect(gain, greaterThan(0));
        expect(gain, lessThan(gained), reason: 'it resists more: $i');
        expect(gain, lessThanOrEqualTo(12));
        gained = gain;
        travelled = pose.place.dy;
        final turn = _from(pose.turn, 2);
        expect(turn, greaterThan(wound));
        wound = turn;
      }
      // Right down: the die has come a little over half the finger's way.
      expect(travelled, closeTo(96 * 0.58, 1e-6));
      // The band is drawn, and nothing but the die's own painter repaints.
      final drawn = _painted(tester);
      expect(drawn.strokes, hasLength(1));
      expect(
        _same(drawn.strokes.single.paint.color, GameTheme.mutedOnGround),
        isTrue,
      );
      // Past a full pull nothing more comes.
      await finger.moveBy(const Offset(0, 60));
      await tester.pump(const Duration(milliseconds: 8));
      expect(_pose(tester)!.place.dy, closeTo(travelled, 1.5));
      await finger.up();
      await tester.pump();
      expect(pull.value, 0);
    });

    testWidgets('each eighth of the pull is felt once, as it is first '
        'reached', (tester) async {
      var notches = 0;
      await _pump(
        tester,
        SnakesDieTile(
          face: 2,
          look: SnakesDieLook.ready,
          onRoll: (_) {},
          onNotch: () => notches++,
        ),
      );
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(SnakesDieTile)),
      );
      await finger.moveBy(const Offset(0, 30)); // 2.5 eighths
      await tester.pump();
      expect(notches, 2);
      await finger.moveBy(const Offset(0, -20)); // back up: nothing
      await tester.pump();
      expect(notches, 2);
      await finger.moveBy(const Offset(0, 20)); // the same ground: nothing
      await tester.pump();
      expect(notches, 2);
      await finger.moveBy(const Offset(0, 100)); // right down
      await tester.pump();
      expect(notches, SnakesDieTile.notches);
      await tester.pump(const Duration(milliseconds: 500)); // held
      expect(notches, SnakesDieTile.notches);
      await finger.up();
      await tester.pump();
    });

    testWidgets('pulled and eased back up, it is not thrown: it springs '
        'home', (tester) async {
      final rolls = <double>[];
      await _pump(
        tester,
        SnakesDieTile(face: 2, look: SnakesDieLook.ready, onRoll: rolls.add),
      );
      final finger = await _pull(tester, 60);
      await finger.moveBy(const Offset(0, -55));
      await tester.pump(const Duration(milliseconds: 8));
      expect(_pose(tester)!.pull, lessThan(SnakesDieTile.least));
      await finger.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(rolls, isEmpty);
      expect(_pose(tester)!.place, Offset.zero);
      expect(_from(_pose(tester)!.turn, 2), 0);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a tap does not roll: the die dips against its band and '
        'comes back, to show the pull', (tester) async {
      final rolls = <double>[];
      await _pump(
        tester,
        SnakesDieTile(face: 2, look: SnakesDieLook.ready, onRoll: rolls.add),
      );
      await tester.tap(find.byType(SnakesDieTile));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(rolls, isEmpty);
      expect(_pose(tester)!.place.dy, greaterThan(4));
      expect(_painted(tester).strokes, hasLength(1));
      await tester.pump(const Duration(milliseconds: 300));
      expect(_pose(tester)!.place, Offset.zero);
      expect(_painted(tester).strokes, isEmpty);
      expect(tester.hasRunningAnimations, isFalse);
      expect(rolls, isEmpty);
    });
  });

  group('the throw (owner 2026-12-14)', () {
    /// A die that does what the play screen does: rolling once thrown.
    Future<ValueNotifier<SnakesDieTile>> thrownHost(
      WidgetTester tester, {
      int face = 2,
      int seed = 7,
      List<double>? rolls,
    }) async {
      late final ValueNotifier<SnakesDieTile> host;
      host = await _pump(
        tester,
        SnakesDieTile(
          face: face,
          look: SnakesDieLook.ready,
          random: math.Random(seed),
          onRoll: (power) {
            rolls?.add(power);
            host.value = SnakesDieTile(
              face: face,
              look: SnakesDieLook.rolling,
              random: math.Random(seed),
            );
          },
        ),
      );
      return host;
    }

    testWidgets('let go, it flies up from where it was pulled to, tumbling '
        'in 3D, and takes no second pull', (tester) async {
      final rolls = <double>[];
      await thrownHost(tester, rolls: rolls);
      final finger = await _pull(tester, 96);
      final pulledTo = _pose(tester)!.place.dy;
      await finger.up();
      await tester.pump();
      expect(rolls, [1.0]);
      expect(_pose(tester)!.pull, 0, reason: 'the band is gone');
      expect(_pose(tester)!.place.dy, closeTo(pulledTo, 6));

      var highest = 0.0;
      final shown = <int>{};
      var mostFaces = 0;
      var before = _pose(tester)!.turn;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final pose = _pose(tester)!;
        highest = math.max(highest, -pose.place.dy);
        shown.add(snakesDieFaceToward(pose.turn));
        expect((pose.turn * before.inverse).angle, greaterThan(0));
        before = pose.turn;
        mostFaces = math.max(mostFaces, _painted(tester).faces.length);
      }
      expect(highest, greaterThan(64), reason: 'a full throw goes high');
      expect(shown.length, greaterThanOrEqualTo(3), reason: 'it turns over');
      expect(mostFaces, 3, reason: 'a cube: up to three faces seen at once');
      expect(tester.hasRunningAnimations, isTrue);

      // In the air it is no button and takes no pull.
      final again = await _pull(tester, 96);
      await again.up();
      await tester.pump();
      expect(rolls, hasLength(1));
    });

    testWidgets('a short pull turns the die less than a full one', (
      tester,
    ) async {
      Future<double> turnedIn(double by) async {
        await thrownHost(tester);
        final finger = await _pull(tester, by);
        await finger.up();
        await tester.pump();
        var sum = 0.0;
        var before = _pose(tester)!.turn;
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          final now = _pose(tester)!.turn;
          sum += (now * before.inverse).angle;
          before = now;
        }
        await tester.pumpWidget(const SizedBox());
        return sum;
      }

      final short = await turnedIn(14);
      final full = await turnedIn(96);
      expect(full, greaterThan(short * 2.5));
    });

    testWidgets('once the roll is known it turns down to that face, and is '
        'home on it when it lands', (tester) async {
      for (var rolled = 1; rolled <= 6; rolled++) {
        final host = await thrownHost(tester, seed: rolled);
        final finger = await _pull(tester, 70);
        await finger.up();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        host.value = SnakesDieTile(
          face: 2,
          look: SnakesDieLook.rolling,
          landing: rolled,
          landIn: const Duration(milliseconds: 800),
        );
        await tester.pump();
        var before = _pose(tester)!.turn;
        for (var i = 0; i < 49; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          final now = _pose(tester)!.turn;
          expect((now * before.inverse).angle, lessThan(0.6));
          before = now;
        }
        expect(_from(before, rolled), lessThan(0.05), reason: 'nearly down');
        // Landed: the play screen rests it on the roll.
        await tester.pump(const Duration(milliseconds: 20));
        host.value = SnakesDieTile(face: rolled, look: SnakesDieLook.resting);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        expect(_pose(tester), isNull, reason: 'the flat face now');
        expect(_painted(tester).pips, hasLength(snakesDiePips(rolled).length));
        expect(tester.hasRunningAnimations, isFalse);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a roll that comes back after the tumble is over: told to '
        'rest, the die still turns down to its face first', (tester) async {
      final host = await thrownHost(tester);
      final finger = await _pull(tester, 96);
      await finger.up();
      await tester.pump();
      await tester.pump(const Duration(seconds: 3)); // a slow reply
      expect(_pose(tester)!.place, Offset.zero, reason: 'spinning at home');
      host.value = const SnakesDieTile(face: 6, look: SnakesDieLook.resting);
      await tester.pump();
      expect(_pose(tester), isNotNull, reason: 'not snapped flat');
      await tester.pump(const Duration(milliseconds: 140));
      expect(_from(_pose(tester)!.turn, 6), greaterThan(0));
      await tester.pump(SnakesDieTile.settleLeast);
      await tester.pump(const Duration(milliseconds: 16));
      expect(_pose(tester), isNull);
      expect(_painted(tester).pips, hasLength(6));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a roll that was not taken: the die comes down on the face '
        'it had, and can be pulled again', (tester) async {
      final rolls = <double>[];
      await _pump(
        tester,
        SnakesDieTile(face: 3, look: SnakesDieLook.ready, onRoll: rolls.add),
      );
      final finger = await _pull(tester, 96);
      await finger.up();
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.hasRunningAnimations, isFalse);
      expect(_pose(tester)!.place, Offset.zero);
      expect(_from(_pose(tester)!.turn, 3), closeTo(0, 1e-6));
      final again = await _pull(tester, 96);
      await again.up();
      await tester.pump();
      expect(rolls, hasLength(2));
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('rolling without having been pulled (a screen reader\'s '
        'roll, a screen opened mid-roll): it tumbles all the same', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SnakesDieTile(face: 4, look: SnakesDieLook.rolling),
      );
      await tester.pump();
      final first = _pose(tester)!.turn;
      await tester.pump(const Duration(milliseconds: 120));
      expect((_pose(tester)!.turn * first.inverse).angle, greaterThan(0.2));
      expect(_pose(tester)!.place.dy, lessThan(0), reason: 'in the air');
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        _node(tester),
        matchesSemantics(
          label: SnakesStrings.rolling(en),
          isLiveRegion: true,
          isButton: false,
          hasTapAction: false,
        ),
      );
      handle.dispose();
    });
  });

  testWidgets('under reduce motion a tap rolls (nothing can show the pull), '
      'a pull rolls too, and a rolling die is still, shows a ring, and says '
      'Rolling', (tester) async {
    final handle = tester.ensureSemantics();
    final rolls = <double>[];
    await _pump(
      tester,
      SnakesDieTile(face: 4, look: SnakesDieLook.ready, onRoll: rolls.add),
      reduceMotion: true,
    );
    await tester.tap(find.byType(SnakesDieTile));
    await tester.pump();
    expect(rolls, [SnakesDieTile.unpulled]);
    final finger = await _pull(tester, 96);
    expect(_pose(tester)!.place.dy, greaterThan(0), reason: 'it follows');
    await finger.up();
    await tester.pump();
    expect(rolls, [SnakesDieTile.unpulled, 1.0]);
    expect(_pose(tester)!.place, Offset.zero);
    expect(tester.hasRunningAnimations, isFalse);

    await _pump(
      tester,
      const SnakesDieTile(face: 4, look: SnakesDieLook.rolling),
      reduceMotion: true,
    );
    expect(tester.hasRunningAnimations, isFalse);
    expect(_pose(tester), isNull);
    expect(find.byType(GameTile), findsOneWidget);
    final ring = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(ring.value, 0.75);
    expect(_same(ring.color!, GameTheme.tileInk), isTrue);
    expect(
      _node(tester),
      matchesSemantics(
        label: SnakesStrings.rolling(en),
        isLiveRegion: true,
        isButton: false,
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
    handle.dispose();
  });

  testWidgets('resting: dark, says what it shows, is not a button and takes '
      'no pull', (tester) async {
    final handle = tester.ensureSemantics();
    final rolls = <double>[];
    await _pump(
      tester,
      SnakesDieTile(face: 5, look: SnakesDieLook.resting, onRoll: rolls.add),
    );

    // No white die: a flat face in the raised grey, with no shadow.
    expect(_pose(tester), isNull);
    final face = tester.widget<DecoratedBox>(
      find.byKey(const ValueKey('snakes-die-resting')),
    );
    final decoration = face.decoration as BoxDecoration;
    expect(_same(decoration.color!, GameTheme.raised), isTrue);
    expect(decoration.borderRadius, BorderRadius.circular(12));
    expect(decoration.boxShadow, isNull);
    final pips = _painted(tester).pips;
    expect(pips, hasLength(5));
    for (final pip in pips) {
      expect(_same(pip.color, GameTheme.mutedOnGround), isTrue);
      expect(pip.radius, closeTo(64 * 0.085, 1e-9));
    }

    expect(
      _node(tester),
      matchesSemantics(
        label: SnakesStrings.dieShows(en, 5),
        isButton: false,
        hasTapAction: false,
      ),
    );
    await tester.tap(find.byType(SnakesDieTile), warnIfMissed: false);
    final finger = await _pull(tester, 96);
    await finger.up();
    await tester.pump();
    expect(rolls, isEmpty);
    handle.dispose();
  });

  test('a ready die always has an action', () {
    // A white, live-looking die that does nothing is never drawn.
    expect(
      () => SnakesDieTile(face: 3, look: SnakesDieLook.ready),
      throwsAssertionError,
    );
    // The control: with an action it is made; the other looks need none.
    expect(
      SnakesDieTile(
        face: 3,
        look: SnakesDieLook.ready,
        onRoll: (_) {},
      ).onRoll,
      isNotNull,
    );
    expect(
      SnakesDieTile(face: 3, look: SnakesDieLook.rolling).look,
      SnakesDieLook.rolling,
    );
    expect(
      SnakesDieTile(face: 3, look: SnakesDieLook.resting).look,
      SnakesDieLook.resting,
    );
  });

  testWidgets('it is the size it is given, in every look', (tester) async {
    for (final size in [64.0, 48.0]) {
      for (final look in SnakesDieLook.values) {
        await _pump(
          tester,
          SnakesDieTile(face: 3, look: look, size: size, onRoll: (_) {}),
        );
        expect(tester.getSize(find.byType(SnakesDieTile)), Size.square(size));
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('taken away while it tumbles, or while it is held, it throws '
      'nothing', (tester) async {
    final host = await _pump(
      tester,
      const SnakesDieTile(face: 4, look: SnakesDieLook.rolling),
    );
    await tester.pump(const Duration(milliseconds: 180));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(tester.hasRunningAnimations, isFalse);
    expect(host.value.look, SnakesDieLook.rolling);

    final pull = ValueNotifier<double>(0);
    addTearDown(pull.dispose);
    await _pump(
      tester,
      SnakesDieTile(
        face: 4,
        look: SnakesDieLook.ready,
        onRoll: (_) {},
        pull: pull,
      ),
    );
    final finger = await _pull(tester, 60);
    await tester.pumpWidget(const SizedBox());
    await finger.up();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(tester.hasRunningAnimations, isFalse);
  });

  test('the die can be read in each look', () {
    expect(
      contrast(GameTheme.tileInk, GameTheme.tile),
      greaterThanOrEqualTo(4.5),
    );
    // A face turned away is shaded: its pips still read.
    expect(
      contrast(GameTheme.tileInk, SnakesDieCubePainter.shade),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(GameTheme.mutedOnGround, GameTheme.raised),
      greaterThanOrEqualTo(3.0),
    );
  });
}
