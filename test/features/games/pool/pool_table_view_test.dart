import 'dart:async';

import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_recording.dart';
import 'package:attune/features/games/pool/engine/pool_scenarios.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';

/// A shot that pockets the 3: its table before, and its recording.
(List<PoolBallAt>, PoolRecording) _straightIn() {
  final s = poolScenarios.firstWhere((s) => s.name == 'straight_in_medium');
  final place = s.input.place!;
  final before = [PoolBallAt(poolCue, place.$1, place.$2), ...s.balls];
  final shot = poolSimulate(balls: s.balls, input: s.input, table: s.table);
  return (before, shot.recording);
}

const _size = Size(390, 523);

Future<void> _pump(
  WidgetTester tester,
  PoolTableController controller, {
  bool reduce = false,
  bool entrance = false,
  ValueChanged<int>? onPocketTap,
}) async {
  useSurface(tester, _size);
  await tester.pumpWidget(
    gameHost(
      PoolTableView(
        controller: controller,
        entrance: entrance,
        onPocketTap: onPocketTap,
      ),
      prefs: await testPrefs(),
      reduceMotion: reduce,
    ),
  );
}

List<(int, int, int)> _rounded(List<PoolBallView> views) => [
  for (final v in views)
    (
      v.id,
      (v.x * poolUnitsPerMetre).round(),
      (v.y * poolUnitsPerMetre).round(),
    ),
];

List<(int, int, int)> _table(List<PoolBallAt> balls) => [
  for (final b in [...balls]..sort((a, b) => a.id.compareTo(b.id)))
    (b.id, b.x, b.y),
];

void main() {
  late PoolTableController controller;
  setUp(() => controller = PoolTableController());
  tearDown(() => controller.dispose());

  testWidgets('show draws every ball at rest', (tester) async {
    await _pump(tester, controller);
    final (before, _) = _straightIn();
    controller.show(before);
    await tester.pump();
    expect(controller.playing, isFalse);
    expect(_rounded(controller.views), _table(before));
    expect(controller.views.every((v) => v.sunk == 0), isTrue);
  });

  testWidgets('play ends with the table after', (tester) async {
    await _pump(tester, controller);
    final (before, rec) = _straightIn();
    var done = false;
    unawaited(controller.play(before, rec).then((_) => done = true));
    await tester.pump();
    expect(controller.playing, isTrue);
    final replay = PoolReplay(before, rec);
    for (var t = 0; t < replay.durationMs + 100; t += 16) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(done, isTrue);
    expect(controller.playing, isFalse);
    expect(_rounded(controller.views), _table(replay.after));
    // The 3 went in.
    expect(controller.views.any((v) => v.id == 3), isFalse);
  });

  testWidgets('events arrive once each, in order', (tester) async {
    await _pump(tester, controller);
    final (before, rec) = _straightIn();
    final seen = <PoolEvent>[];
    final sub = controller.events.listen(seen.add);
    unawaited(controller.play(before, rec));
    final replay = PoolReplay(before, rec);
    for (var t = 0; t < replay.durationMs + 100; t += 16) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    unawaited(sub.cancel());
    expect(rec.events, isNotEmpty);
    expect(seen, rec.events);
  });

  testWidgets('skip ends at once with the table after and no more events', (
    tester,
  ) async {
    await _pump(tester, controller);
    final (before, rec) = _straightIn();
    final seen = <PoolEvent>[];
    final sub = controller.events.listen(seen.add);
    var done = false;
    unawaited(controller.play(before, rec).then((_) => done = true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final atSkip = seen.length;
    controller.skip();
    await tester.pump();
    expect(done, isTrue);
    expect(controller.playing, isFalse);
    expect(_rounded(controller.views), _table(PoolReplay(before, rec).after));
    for (var i = 0; i < 200; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    unawaited(sub.cancel());
    expect(seen.length, atSkip);
    expect(seen.length, lessThan(rec.events.length));
  });

  testWidgets('a second play while one runs skips the first', (tester) async {
    await _pump(tester, controller);
    final (before, rec) = _straightIn();
    var first = false, second = false;
    unawaited(controller.play(before, rec).then((_) => first = true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 48));
    final after = PoolReplay(before, rec).after;
    unawaited(controller.play(after, rec).then((_) => second = true));
    await tester.pump();
    expect(first, isTrue);
    expect(second, isFalse);
    expect(controller.playing, isTrue);
    controller.skip();
    await tester.pump();
    expect(second, isTrue);
  });

  testWidgets('under Reduce Motion no ball is ever drawn between its start '
      'and its end', (tester) async {
    await _pump(tester, controller, reduce: true);
    final (before, rec) = _straightIn();
    final replay = PoolReplay(before, rec);
    final seen = <PoolEvent>[];
    final sub = controller.events.listen(seen.add);
    var done = false;
    unawaited(controller.play(before, rec).then((_) => done = true));
    final start = _table(before);
    final end = _table(replay.after);
    var frames = 0;
    while (!done && frames < 100) {
      await tester.pump(const Duration(milliseconds: 16));
      frames++;
      final now = _rounded(controller.views);
      expect(
        listEquals(now, start) || listEquals(now, end),
        isTrue,
        reason: 'frame $frames',
      );
    }
    unawaited(sub.cancel());
    expect(done, isTrue);
    // The cross-fade is 200 ms.
    expect(frames, inInclusiveRange(12, 15));
    expect(_rounded(controller.views), end);
    // Only the first event and the pocketed ones.
    final pocketed = rec.events.where((e) => e.kind == PoolEventKind.pocketed);
    expect(seen, {rec.events.first, ...pocketed}.toList());
  });

  testWidgets('the table layer does not repaint while balls move', (
    tester,
  ) async {
    await _pump(tester, controller);
    final (before, rec) = _straightIn();
    controller.show(before);
    await tester.pump();
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(PoolTableView.tableLayerKey),
    );
    int paints() =>
        boundary.debugSymmetricPaintCount + boundary.debugAsymmetricPaintCount;
    final ballsBoundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(PoolTableView.ballLayerKey),
    );
    int ballPaints() =>
        ballsBoundary.debugSymmetricPaintCount +
        ballsBoundary.debugAsymmetricPaintCount;
    final tableBefore = paints();
    final ballsBefore = ballPaints();
    unawaited(controller.play(before, rec));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    controller.skip();
    await tester.pump();
    expect(paints(), tableBefore);
    expect(ballPaints() - ballsBefore, greaterThan(20));
  });

  testWidgets('a pocket tap reports its id only when onPocketTap is given', (
    tester,
  ) async {
    await _pump(tester, controller);
    expect(find.byKey(const ValueKey('pool-pocket-4')), findsNothing);

    final tapped = <int>[];
    await _pump(tester, controller, onPocketTap: tapped.add);
    for (final p in [4, 2, 1]) {
      final target = find.byKey(ValueKey('pool-pocket-$p'));
      expect(target, findsOneWidget);
      final box = tester.getSize(target);
      expect(box.width, greaterThanOrEqualTo(48 - 1e-9));
      expect(box.height, greaterThanOrEqualTo(48 - 1e-9));
      await tester.tap(target);
      await tester.pump();
    }
    expect(tapped, [4, 2, 1]);
  });

  testWidgets('the entrance runs once and not under Reduce Motion', (
    tester,
  ) async {
    const triangle = PoolTableView.entranceKey;
    await _pump(tester, controller, entrance: true);
    await tester.pump();
    expect(find.byKey(triangle), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pump();
    expect(find.byKey(triangle), findsNothing);
    // A rebuild with the same widget does not run it again.
    await _pump(tester, controller, entrance: true);
    await tester.pump();
    expect(find.byKey(triangle), findsNothing);

    // A new opening under Reduce Motion: never.
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, controller, entrance: true, reduce: true);
    await tester.pump();
    expect(find.byKey(triangle), findsNothing);
  });

  testWidgets('a shot rolls the balls it moves, and only those', (
    tester,
  ) async {
    await _pump(tester, controller);
    final (before, rec) = _straightIn();
    controller.show(before);
    await tester.pump();
    final state = tester.state<PoolTableViewState>(find.byType(PoolTableView));
    final cueTurn = List<double>.of(state.turnOf(poolCue));
    unawaited(controller.play(before, rec));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(state.turnOf(poolCue), isNot(cueTurn));
    controller.skip();
    await tester.pump();
  });
}
