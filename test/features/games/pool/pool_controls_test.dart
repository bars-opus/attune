import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_aim_overlay.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_cue_strip.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_placement.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_spin_picker.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_viewport.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';

const words = PoolControlWords(
  cue: 'Cue. Drag right to draw it back, let go to shoot.',
  ruler: 'Fine aim. Drag to turn the aim a little.',
  spin: 'Spin',
  spinTitle: 'Spin',
  spinPad: 'The cue ball. Drag the dot to where the cue will strike it.',
  centre: 'Centre',
  cueBallInHand: 'The cue ball. Drag it to where you want it.',
);

const _balls = [
  PoolBallAt(poolCue, 2000, -12000),
  PoolBallAt(3, -4000, 8000),
  PoolBallAt(12, 5000, 4000),
];

(double, double) _m(PoolBallAt b) => (
  b.x / poolUnitsPerMetre,
  b.y / poolUnitsPerMetre,
);

Future<void> _host(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(390, 523),
  FakeHaptics? haptics,
  bool reduce = false,
}) async {
  useSurface(tester, size);
  await tester.pumpWidget(
    gameHost(
      Scaffold(body: child),
      prefs: await testPrefs(),
      haptics: haptics,
      reduceMotion: reduce,
    ),
  );
}

PoolPreview _previewAt(PoolAim aim) => poolPreview(
  balls: _balls,
  input: aim.withPull(1, 2).toInput(needsPlace: false, needsCall: false)!,
);

void main() {
  const table = PoolTable.sevenFoot;

  group('the aim', () {
    testWidgets('dragging on the table turns the aim', (tester) async {
      final v = PoolViewport(const Size(390, 523), table);
      final cue = _m(_balls.first);
      final seen = <PoolAim>[];
      await _host(
        tester,
        SizedBox.fromSize(
          size: v.size,
          child: PoolAimSurface(
            viewport: v,
            cue: cue,
            aim: const PoolAim(),
            onAim: seen.add,
          ),
        ),
      );
      final target = v.toScreen(-0.3, 0.6);
      await tester.dragFrom(target, const Offset(0, 1));
      await tester.pump();
      expect(seen, isNotEmpty);
      final dx = -0.3 - cue.$1, dy = 0.6 - cue.$2;
      final at = v.toTable(target + const Offset(0, 1));
      final ex = at.$1 - cue.$1, ey = at.$2 - cue.$2;
      expect(seen.last.dirX * ey - seen.last.dirY * ex, closeTo(0, 1e-9));
      expect(seen.last.dirX * dx + seen.last.dirY * dy, greaterThan(0));
    });

    Future<PoolAimPainter> overlay(
      WidgetTester tester, {
      required bool lines,
      String? problem,
      Offset? finger,
      Size size = const Size(390, 523),
      bool reduce = false,
    }) async {
      final v = PoolViewport(size, table);
      final aim = poolAimAt(_balls, 12, 5, table, from: const PoolAim())!;
      await _host(
        tester,
        SizedBox.fromSize(
          size: v.size,
          child: PoolAimOverlay(
            viewport: v,
            cue: _m(_balls.first),
            aim: aim,
            preview: _previewAt(aim),
            lines: lines,
            problem: problem,
            finger: finger,
          ),
        ),
        size: size,
        reduce: reduce,
      );
      return tester
              .widget<CustomPaint>(
                find.descendant(
                  of: find.byType(PoolAimOverlay),
                  matching: find.byType(CustomPaint),
                ),
              )
              .painter!
          as PoolAimPainter;
    }

    testWidgets('the ghost ball is at the preview\'s ghost', (tester) async {
      final p = await overlay(tester, lines: true);
      final g = p.preview!.ghost!;
      expect(p.preview!.firstBall, 12);
      final at = p.viewport.toScreen(g.$1, g.$2);
      expect(
        find.descendant(
          of: find.byType(PoolAimOverlay),
          matching: find.byType(CustomPaint),
        ),
        paints..circle(x: at.dx, y: at.dy, radius: p.viewport.ballRadius),
      );
    });

    testWidgets('a first ball I may not hit draws the ghost crossed, with '
        'lines on or off', (tester) async {
      for (final lines in [true, false]) {
        final p = await overlay(
          tester,
          lines: lines,
          problem: PoolRefusal.notMyGroup.name,
        );
        expect(p.crossed, isTrue);
        expect(
          find.descendant(
            of: find.byType(PoolAimOverlay),
            matching: find.byType(CustomPaint),
          ),
          paintsExactlyCountTimes(#drawLine, 2),
        );
      }
      final fine = await overlay(tester, lines: true);
      expect(fine.crossed, isFalse);
      expect(
        find.descendant(
          of: find.byType(PoolAimOverlay),
          matching: find.byType(CustomPaint),
        ),
        paintsExactlyCountTimes(#drawLine, 0),
      );
    });

    testWidgets('the aim never draws outside the table\'s box', (tester) async {
      final p = await overlay(tester, lines: true);
      expect(
        find.descendant(
          of: find.byType(PoolAimOverlay),
          matching: find.byType(CustomPaint),
        ),
        paints..clipRect(rect: Offset.zero & p.viewport.size),
      );
    });

    testWidgets('with lines off there are no paths', (tester) async {
      await overlay(tester, lines: false);
      final paint = find.descendant(
        of: find.byType(PoolAimOverlay),
        matching: find.byType(CustomPaint),
      );
      expect(paint, paintsExactlyCountTimes(#drawPath, 0));
      await overlay(tester, lines: true);
      expect(
        paint,
        paints
          ..path()
          ..path(),
      );
    });

    testWidgets('the loupe shows while a finger is down and the ball is under '
        '14 px, in the corner farthest from the finger', (tester) async {
      const small = Size(320, 344);
      // No finger: no loupe.
      await overlay(tester, lines: true, size: small);
      expect(find.byKey(PoolAimOverlay.loupeKey), findsNothing);
      // A finger at the bottom left: the loupe at the top right.
      await overlay(
        tester,
        lines: true,
        size: small,
        finger: const Offset(20, 330),
      );
      final loupe = tester.getRect(find.byKey(PoolAimOverlay.loupeKey));
      expect(loupe.size, const Size(96, 96));
      expect(loupe.center.dx, greaterThan(small.width / 2));
      expect(loupe.center.dy, lessThan(small.height / 2));
      // At once under Reduce Motion: nothing to animate in.
      await overlay(
        tester,
        lines: true,
        size: small,
        finger: const Offset(300, 20),
        reduce: true,
      );
      final again = tester.getRect(find.byKey(PoolAimOverlay.loupeKey));
      expect(again.center.dx, lessThan(small.width / 2));
      expect(again.center.dy, greaterThan(small.height / 2));
      // A large table needs none.
      await overlay(
        tester,
        lines: true,
        size: const Size(1024, 1100),
        finger: const Offset(20, 20),
      );
      expect(find.byKey(PoolAimOverlay.loupeKey), findsNothing);
    });
  });

  group('the cue strip', () {
    Future<
      ({
        List<double> pulls,
        List<String> calls,
        List<double> ruler,
        FakeHaptics haptics,
      })
    >
    strip(WidgetTester tester, {bool enabled = true, String? reason}) async {
      final pulls = <double>[];
      final calls = <String>[];
      final ruler = <double>[];
      final haptics = FakeHaptics();
      await _host(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: 390,
            child: PoolCueStrip(
              words: words,
              enabled: enabled,
              reason: reason,
              onPull: pulls.add,
              onRelease: () => calls.add('release'),
              onCancel: () => calls.add('cancel'),
              onRuler: ruler.add,
              onSpinTap: () => calls.add('spin'),
            ),
          ),
        ),
        haptics: haptics,
      );
      return (pulls: pulls, calls: calls, ruler: ruler, haptics: haptics);
    }

    testWidgets('pulling the cue reports power and ticks each tenth', (
      tester,
    ) async {
      final s = await strip(tester);
      final rect = tester.getRect(find.byKey(PoolCueStrip.stripKey));
      final g = await tester.startGesture(rect.centerLeft + const Offset(4, 0));
      // Past the touch slop first, then the whole strip in small steps.
      for (var i = 0; i < 100; i++) {
        await g.moveBy(Offset(rect.width / 100, 0));
        await tester.pump();
      }
      expect(s.pulls.last, greaterThan(0.95));
      expect(s.pulls.first, lessThan(0.1));
      expect(s.haptics.selectionCount, inInclusiveRange(9, 10));
      await g.up();
      await tester.pump();
      expect(s.calls, ['release']);
    });

    testWidgets('letting go above 3% releases; sliding back cancels', (
      tester,
    ) async {
      final s = await strip(tester);
      final rect = tester.getRect(find.byKey(PoolCueStrip.stripKey));
      final g = await tester.startGesture(rect.center);
      await g.moveBy(const Offset(40, 0));
      await tester.pump();
      await g.moveBy(const Offset(-80, 0));
      await tester.pump();
      await g.up();
      await tester.pump();
      expect(s.calls, ['cancel']);
      expect(s.pulls.last, 0);
    });

    testWidgets('a disabled strip does not pull and says its reason', (
      tester,
    ) async {
      final s = await strip(
        tester,
        enabled: false,
        reason: 'Choose the pocket for the 8 ball first.',
      );
      expect(
        find.text('Choose the pocket for the 8 ball first.'),
        findsOneWidget,
      );
      final rect = tester.getRect(find.byKey(PoolCueStrip.stripKey));
      await tester.dragFrom(
        rect.centerLeft + const Offset(4, 0),
        Offset(rect.width, 0),
      );
      await tester.pump();
      expect(s.pulls, isEmpty);
      expect(s.calls, isEmpty);
      expect(s.haptics.selectionCount, 0);
    });

    testWidgets('the ruler reports 0.05° per dp', (tester) async {
      final s = await strip(tester);
      final rect = tester.getRect(find.byKey(PoolCueStrip.rulerKey));
      final g = await tester.startGesture(rect.center);
      await g.moveBy(const Offset(40, 0));
      await g.moveBy(const Offset(60, 0));
      await g.moveBy(const Offset(-30, 0));
      await g.up();
      await tester.pump();
      final total = s.ruler.fold(0.0, (a, b) => a + b);
      // 70 dp to the right, less what the drag recogniser takes as its
      // start; each dp turns 0.05° clockwise.
      expect(total, lessThan(0));
      expect(total.abs(), lessThanOrEqualTo(70 * 0.05 + 1e-9));
      expect(total.abs(), greaterThan(40 * 0.05));
      for (final d in s.ruler) {
        expect((d / 0.05).roundToDouble(), closeTo(d / 0.05, 1e-9));
      }
    });

    testWidgets('the spin button opens the picker', (tester) async {
      final s = await strip(tester);
      await tester.tap(find.byKey(PoolCueStrip.spinKey));
      expect(s.calls, ['spin']);
    });
  });

  group('the spin picker', () {
    testWidgets('the spin dot cannot leave the half-radius circle; Centre '
        'puts it back; the picker fits 320×568', (tester) async {
      (int, int)? answer;
      useSurface(tester, const Size(320, 568));
      await tester.pumpWidget(
        gameHost(
          Scaffold(
            body: Builder(
              builder:
                  (context) => TextButton(
                    onPressed: () async {
                      answer = await showPoolSpinPicker(
                        context,
                        a: 100,
                        b: 0,
                        words: words,
                      );
                    },
                    child: const Text('open'),
                  ),
            ),
          ),
          prefs: await testPrefs(),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final pad = tester.getRect(find.byKey(PoolSpinPad.padKey));
      expect(pad.bottom, lessThanOrEqualTo(568));
      // Drag to the ball's edge, right: held at half the radius.
      final g = await tester.startGesture(pad.center);
      for (var i = 0; i < 10; i++) {
        await g.moveBy(Offset((pad.width / 2 - 2) / 10, 0));
        await tester.pump();
      }
      await g.up();
      await tester.pumpAndSettle();
      final painter =
          tester
                  .widget<CustomPaint>(
                    find.descendant(
                      of: find.byKey(PoolSpinPad.padKey),
                      matching: find.byType(CustomPaint),
                    ),
                  )
                  .painter!
              as PoolSpinMarkPainter;
      expect(painter.a, 500);
      expect(painter.b, 0);
      // Everything on screen.
      for (final f in [find.text('Centre'), find.text('Got it')]) {
        expect(tester.getRect(f).bottom, lessThanOrEqualTo(568));
      }
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(answer, (500, 0));

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Centre'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(answer, (0, 0));
    });
  });

  group('ball in hand', () {
    testWidgets('the placed ball follows the finger from above it, turns red '
        'over a ball, and is not dropped there', (tester) async {
      final v = PoolViewport(const Size(390, 523), table);
      final moved = <(int, int)>[];
      final problems = <String?>[];
      const others = [PoolBallAt(3, -4000, 8000)];
      await _host(
        tester,
        SizedBox.fromSize(
          size: v.size,
          child: PoolPlacement(
            viewport: v,
            at: (0, -14000),
            balls: others,
            headOnly: false,
            words: words,
            onMoved: moved.add,
            onProblem: problems.add,
          ),
        ),
      );
      final state = tester.state<PoolPlacementState>(
        find.byType(PoolPlacement),
      );
      PoolPlacementPainter painter() =>
          tester
                  .widget<CustomPaint>(
                    find.descendant(
                      of: find.byType(PoolPlacement),
                      matching: find.byType(CustomPaint),
                    ),
                  )
                  .painter!
              as PoolPlacementPainter;

      final start = v.toScreenU(0, -14000);
      final g = await tester.startGesture(start);
      // To a free spot: the ball is drawn above the finger.
      final free = v.toScreenU(3000, -5000);
      await g.moveTo(start + const Offset(0, -30));
      await g.moveTo(free);
      await tester.pump();
      expect(painter().centre.dx, closeTo(free.dx, 1));
      expect(painter().centre.dy, closeTo(free.dy - PoolPlacement.lift, 1));
      expect(painter().illegal, isFalse);
      // Over the 3: red and crossed.
      final over3 =
          v.toScreenU(-4000, 8000) + const Offset(0, PoolPlacement.lift);
      await g.moveTo(over3);
      await tester.pump();
      expect(painter().illegal, isTrue);
      expect(state.problem, 'ball');
      expect(problems, contains('ball'));
      // Let go there: not dropped.
      await g.up();
      await tester.pump();
      expect(moved, isEmpty);
      expect(painter().illegal, isFalse);
      expect(painter().centre, v.toScreenU(0, -14000));

      // And a legal drop is reported.
      final g2 = await tester.startGesture(start);
      await g2.moveTo(start + const Offset(0, -30));
      await g2.moveTo(free);
      await g2.up();
      await tester.pump();
      expect(moved, hasLength(1));
      final (x, y) = moved.single;
      final (ex, ey) = v.toTable(free - const Offset(0, PoolPlacement.lift));
      expect(x, closeTo(ex * poolUnitsPerMetre, 1));
      expect(y, closeTo(ey * poolUnitsPerMetre, 1));
    });

    testWidgets('on the break the ball stays behind the head string', (
      tester,
    ) async {
      final v = PoolViewport(const Size(390, 523), table);
      final moved = <(int, int)>[];
      await _host(
        tester,
        SizedBox.fromSize(
          size: v.size,
          child: PoolPlacement(
            viewport: v,
            at: (0, -14000),
            balls: const [],
            headOnly: true,
            words: words,
            onMoved: moved.add,
          ),
        ),
      );
      final start = v.toScreenU(0, -14000);
      final g = await tester.startGesture(start);
      await g.moveTo(start + const Offset(0, -30));
      await g.moveTo(v.toScreenU(0, 0) + const Offset(0, PoolPlacement.lift));
      await g.up();
      await tester.pump();
      expect(moved, isEmpty);

      // A move inside the head area is dropped where the finger left it.
      final inside = v.toScreenU(3000, -16000);
      final g2 = await tester.startGesture(start);
      await g2.moveTo(start + const Offset(0, -30));
      await g2.moveTo(inside + const Offset(0, PoolPlacement.lift));
      await g2.up();
      await tester.pump();
      expect(moved, hasLength(1));
      final (x, y) = moved.single;
      final (ex, ey) = v.toTable(inside);
      expect(x, closeTo(ex * poolUnitsPerMetre, 1));
      expect(y, closeTo(ey * poolUnitsPerMetre, 1));
      expect(y, lessThan(table.headString));
    });
  });

  testWidgets('every control is at least 48 dp high and has a spoken name', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final v = PoolViewport(const Size(390, 400), table);
    await _host(
      tester,
      Column(
        children: [
          SizedBox.fromSize(
            size: v.size,
            child: PoolPlacement(
              viewport: v,
              at: (0, -14000),
              balls: const [],
              headOnly: false,
              words: words,
              onMoved: (_) {},
            ),
          ),
          PoolCueStrip(
            words: words,
            onPull: (_) {},
            onRelease: () {},
            onCancel: () {},
            onRuler: (_) {},
            onSpinTap: () {},
          ),
        ],
      ),
      size: const Size(390, 600),
    );
    for (final (key, name) in [
      (PoolCueStrip.rulerKey, words.ruler),
      (PoolCueStrip.stripKey, words.cue),
      (PoolCueStrip.spinKey, words.spin),
      (PoolPlacement.ballKey, words.cueBallInHand),
    ]) {
      final f = find.byKey(key);
      expect(tester.getSize(f).height, greaterThanOrEqualTo(48), reason: name);
      expect(tester.getSize(f).width, greaterThanOrEqualTo(48), reason: name);
      expect(tester.getSemantics(f).label, name);
    }
    handle.dispose();
  });
}
