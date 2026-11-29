import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_die_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';

/// The die: what it draws in each look, what a finger and a screen reader
/// can do with it, and that it can be read without colour.

/// The pips a painter draws: the discs in one colour.
class _Pips implements Canvas {
  final pips = <({Offset c, double radius, Color color})>[];
  final other = <String>[];

  @override
  void drawCircle(Offset c, double radius, Paint paint) =>
      pips.add((c: c, radius: radius, color: paint.color));

  @override
  dynamic noSuchMethod(Invocation invocation) {
    other.add(invocation.memberName.toString());
    return null;
  }
}

bool _same(Color a, Color b) => a.toARGB32() == b.toARGB32();

/// The die's own face painter, painted on a recorder.
_Pips _painted(WidgetTester tester) {
  final paints =
      find
          .descendant(
            of: find.byType(SnakesDieTile),
            matching: find.byWidgetPredicate(
              (w) => w is CustomPaint && w.painter is SnakesDieFacePainter,
            ),
          )
          .evaluate()
          .toList();
  final pips = _Pips();
  if (paints.isEmpty) return pips;
  expect(paints, hasLength(1));
  final paint = paints.single.widget as CustomPaint;
  paint.painter!.paint(pips, paints.single.size!);
  expect(pips.other, isEmpty);
  return pips;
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
  testWidgets('ready: a white tile with the face\'s pips, and one control a '
      'screen reader can activate', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await _pump(
      tester,
      SnakesDieTile(face: 4, look: SnakesDieLook.ready, onTap: () => taps++),
    );

    final tile = tester.widget<GameTile>(find.byType(GameTile));
    expect(_same(tile.color, GameTheme.tile), isTrue);
    final pips = _painted(tester).pips;
    expect(pips, hasLength(4));
    for (final pip in pips) {
      expect(_same(pip.color, GameTheme.tileInk), isTrue);
      expect(pip.radius, closeTo(64 * 0.085, 1e-9));
    }

    final node = _node(tester);
    expect(
      node,
      matchesSemantics(
        label: SnakesStrings.rollTheDie,
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(find.bySemanticsLabel(SnakesStrings.rollTheDie), findsOneWidget);

    _activate(tester, node);
    await tester.pump();
    expect(taps, 1);

    // A finger is the same one tap.
    await tester.tap(find.byType(SnakesDieTile));
    await tester.pump();
    expect(taps, 2);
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
      SnakesDieTile(face: 6, look: SnakesDieLook.ready, onTap: () {}),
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

  testWidgets('rolling: the face changes and it takes no tap', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    final host = await _pump(
      tester,
      SnakesDieTile(face: 4, look: SnakesDieLook.rolling, onTap: () => taps++),
    );

    await tester.pump(); // the tumble's first frame
    final faces = <int>[];
    for (var i = 0; i < 7; i++) {
      faces.add(_painted(tester).pips.length);
      await tester.pump(GameMotion.press);
    }
    expect(faces, [2, 5, 3, 6, 1, 4, 2]);
    // The tile is the white one, still.
    final tile = tester.widget<GameTile>(find.byType(GameTile));
    expect(tile.onTap, isNull);

    final node = _node(tester);
    expect(
      node,
      matchesSemantics(
        label: SnakesStrings.rolling,
        isLiveRegion: true,
        isButton: false,
        hasTapAction: false,
      ),
    );
    await tester.tap(find.byType(SnakesDieTile), warnIfMissed: false);
    await tester.pump();
    expect(taps, 0);

    // Said once: the label does not change while the faces do.
    final labels = <String>{};
    for (var i = 0; i < 10; i++) {
      await tester.pump(GameMotion.press);
      labels.add(_node(tester).label);
    }
    expect(labels, {SnakesStrings.rolling});

    // The control: ready, the same tap is taken.
    host.value = SnakesDieTile(
      face: 4,
      look: SnakesDieLook.ready,
      onTap: () => taps++,
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    await tester.tap(find.byType(SnakesDieTile));
    await tester.pump();
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('under reduce motion a rolling die is still, shows a ring, and '
      'says Rolling', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const SnakesDieTile(face: 4, look: SnakesDieLook.rolling),
      reduceMotion: true,
    );
    expect(tester.hasRunningAnimations, isFalse);
    expect(_painted(tester).pips, isEmpty);
    final ring = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(ring.value, 0.75);
    expect(_same(ring.color!, GameTheme.tileInk), isTrue);
    expect(
      _node(tester),
      matchesSemantics(
        label: SnakesStrings.rolling,
        isLiveRegion: true,
        isButton: false,
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isFalse);

    // The control: with motion the same die turns, and shows no ring.
    await _pump(
      tester,
      const SnakesDieTile(face: 4, look: SnakesDieLook.rolling),
    );
    expect(tester.hasRunningAnimations, isTrue);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(_painted(tester).pips, isNotEmpty);
    handle.dispose();
  });

  testWidgets('resting: dark, says what it shows, is not a button and takes no '
      'tap', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await _pump(
      tester,
      SnakesDieTile(face: 5, look: SnakesDieLook.resting, onTap: () => taps++),
    );

    // No white tile: a flat face in the raised grey, with no shadow.
    expect(find.byType(GameTile), findsNothing);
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
    }

    expect(
      _node(tester),
      matchesSemantics(
        label: SnakesStrings.dieShows(5),
        isButton: false,
        hasTapAction: false,
      ),
    );
    await tester.tap(find.byType(SnakesDieTile), warnIfMissed: false);
    await tester.pump();
    expect(taps, 0);
    handle.dispose();
  });

  test('a ready die always has an action', () {
    // A white, live-looking "Roll the die" key that does nothing is never
    // drawn.
    expect(
      () => SnakesDieTile(face: 3, look: SnakesDieLook.ready),
      throwsAssertionError,
    );
    // The control: with an action it is made; the other looks need none.
    expect(
      SnakesDieTile(face: 3, look: SnakesDieLook.ready, onTap: () {}).onTap,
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
          SnakesDieTile(face: 3, look: look, size: size, onTap: () {}),
        );
        expect(tester.getSize(find.byType(SnakesDieTile)), Size.square(size));
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('taken away while it tumbles, it throws nothing', (tester) async {
    final host = await _pump(
      tester,
      const SnakesDieTile(face: 4, look: SnakesDieLook.rolling),
    );
    await tester.pump(GameMotion.press * 2);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(tester.hasRunningAnimations, isFalse);
    expect(host.value.look, SnakesDieLook.rolling);
  });

  test('the die can be read in each look', () {
    expect(
      contrast(GameTheme.tileInk, GameTheme.tile),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(GameTheme.mutedOnGround, GameTheme.raised),
      greaterThanOrEqualTo(3.0),
    );
  });
}
