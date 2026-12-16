import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_scenarios.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/lab/pool_lab_screen.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';

/// The lab's shots on this isolate, so a widget test can wait for them.
Future<PoolShot> labSimulate(
  List<PoolBallAt> balls,
  PoolShotInput input,
  PoolTable table,
  PoolPhysics physics,
) async =>
    poolSimulate(balls: balls, input: input, table: table, physics: physics);

const _phone = Size(390, 844);

Future<PoolLabScreenState> pumpLab(WidgetTester tester) async {
  useSurface(tester, _phone);
  await tester.pumpWidget(
    gameHost(
      const PoolLabScreen(simulate: labSimulate),
      prefs: await testPrefs(),
    ),
  );
  await tester.pump();
  return tester.state<PoolLabScreenState>(find.byType(PoolLabScreen));
}

/// Pumps 16 ms frames until the table is still (at most 20 s of them).
Future<void> playOut(WidgetTester tester, PoolLabScreenState lab) async {
  await tester.pump();
  for (var i = 0; i < 1250 && (lab.shooting || lab.table.playing); i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> tapLab(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pump();
  await tester.tap(find.byKey(key));
}

void main() {
  setUpAll(loadGameTestFonts);

  testWidgets('the lab opens with a rack and a cue ball', (tester) async {
    final lab = await pumpLab(tester);
    final ids = lab.balls.map((b) => b.id).toSet();
    expect(ids, {for (var i = 0; i <= 15; i++) i});
    for (final b in PoolTable.sevenFoot.rack()) {
      expect(lab.balls, contains(b));
    }
    expect(find.byType(PoolTableView), findsOneWidget);
    expect(lab.physics, PoolPhysics.v1);
  });

  testWidgets('a slider changes the constant the next shot uses', (
    tester,
  ) async {
    final lab = await pumpLab(tester);
    await tapLab(tester, PoolLabScreen.scenarioKey('straight_in_soft'));
    await tester.pump();
    final start = List<PoolBallAt>.of(lab.balls);
    await tapLab(tester, PoolLabScreen.shootKey);
    await playOut(tester, lab);
    final first = List<PoolBallAt>.of(lab.balls);
    expect(first, isNot(start));

    // Open the drawer and move muRoll's slider to its top.
    await tester.tap(find.byKey(PoolLabScreen.tuneKey));
    await tester.pumpAndSettle();
    final slider = find.byKey(PoolLabScreen.sliderKey('muRoll'));
    await tester.ensureVisible(slider);
    tester.widget<Slider>(slider).onChanged!(0.020);
    await tester.pump();
    expect(lab.physics.muRoll, 0.020);
    Navigator.of(tester.element(slider)).pop();
    await tester.pumpAndSettle();

    await tapLab(tester, PoolLabScreen.scenarioKey('straight_in_soft'));
    await tester.pump();
    expect(lab.balls, start);
    await tapLab(tester, PoolLabScreen.shootKey);
    await playOut(tester, lab);
    expect(lab.balls, isNot(first));
  });

  testWidgets('Shoot plays and ends at rest', (tester) async {
    final lab = await pumpLab(tester);
    lab.aimAt(0, 1, power: 0.6);
    await tester.pump();
    await tapLab(tester, PoolLabScreen.shootKey);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    expect(lab.table.playing, isTrue);
    await playOut(tester, lab);
    expect(lab.table.playing, isFalse);
    expect(lab.shooting, isFalse);
    // The table drawn is the table the lab holds, the cue ball back on it.
    final drawn = {
      for (final v in lab.table.views)
        (
          v.id,
          (v.x * poolUnitsPerMetre).round(),
          (v.y * poolUnitsPerMetre).round(),
        ),
    };
    expect(drawn, {for (final b in lab.balls) (b.id, b.x, b.y)});
    expect(lab.balls.any((b) => b.id == poolCue), isTrue);
    expect(lab.balls, isNot(containsAll(PoolTable.sevenFoot.rack())));
  });

  testWidgets('after a shot the cue is let go, and Shoot still shoots', (
    tester,
  ) async {
    final lab = await pumpLab(tester);
    lab.aimAt(0, 1, power: 0.6);
    await tester.pump();
    await tapLab(tester, PoolLabScreen.shootKey);
    await playOut(tester, lab);
    // The pull is reset, so the cue is no longer drawn back.
    expect(lab.aim.power, 0);
    expect(lab.aim.drawn, isFalse);
    // Shoot, with nothing pulled, takes a shot at the lab's own power.
    await tapLab(tester, PoolLabScreen.shootKey);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(lab.shooting || lab.table.playing, isTrue);
    await playOut(tester, lab);
    expect(lab.aim.power, 0);
    // Shoot does not look greyed after a shot: its words are drawn in the
    // game's own colour, not the disabled one.
    await tester.pump();
    final words = tester.widget<RichText>(
      find.descendant(
        of: find.byKey(PoolLabScreen.shootKey),
        matching: find.byType(RichText),
      ),
    );
    expect(words.text.style?.color, GameTheme.onGround);
  });

  testWidgets("the lab's buttons use the game's colours, not greyed defaults", (
    tester,
  ) async {
    await pumpLab(tester);
    final button = tester.widget<OutlinedButton>(
      find.byKey(PoolLabScreen.shootKey),
    );
    final style = button.style!;
    expect(style.foregroundColor!.resolve({}), GameTheme.onGround);
    expect(style.side!.resolve({})!.color, GameTheme.mutedOnGround);
  });

  testWidgets('a scenario button sets its table', (tester) async {
    final lab = await pumpLab(tester);
    for (final name in ['break', 'bank_45', 'jaw_rattle_soft']) {
      await tapLab(tester, PoolLabScreen.scenarioKey(name));
      await tester.pump();
      final s = poolScenarios.firstWhere((s) => s.name == name);
      final place = s.input.place!;
      expect(lab.balls.toSet(), {
        PoolBallAt(poolCue, place.$1, place.$2),
        ...s.balls,
      }, reason: name);
      expect(lab.pendingInput, s.input, reason: name);
    }
    // Rack and Clear.
    await tapLab(tester, PoolLabScreen.clearKey);
    await tester.pump();
    expect(lab.balls.map((b) => b.id), [poolCue]);
    await tapLab(tester, PoolLabScreen.rackKey);
    await tester.pump();
    expect(lab.balls, hasLength(16));
  });

  testWidgets('the determinism check passes on this machine', (tester) async {
    final lab = await pumpLab(tester);
    await tapLab(tester, PoolLabScreen.determinismKey);
    for (var i = 0; i < 20 && lab.determinism == null; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(lab.determinism, isNotNull);
    expect(lab.determinism!.passed, isTrue, reason: lab.determinism!.text);
    expect(find.textContaining(lab.determinism!.text), findsOneWidget);
  });

  testWidgets('Copy values holds every constant', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final lab = await pumpLab(tester);
    await tester.tap(find.byKey(PoolLabScreen.tuneKey));
    await tester.pumpAndSettle();
    tester
        .widget<Slider>(find.byKey(PoolLabScreen.sliderKey('eBall')))
        .onChanged!(0.91);
    await tester.pump();
    final copy = find.byKey(PoolLabScreen.copyKey);
    await tester.ensureVisible(copy);
    await tester.tap(copy);
    await tester.pump();
    expect(copied, poolPhysicsLiteral(lab.physics));
    for (final name in [
      'g',
      'muSlide',
      'muRoll',
      'spinDecel',
      'eBall',
      'muBall',
      'eCushion',
      'eCushionPerSpeed',
      'eCushionFloor',
      'muCushion',
      'jawScale',
      'squirt',
      'vMin',
      'vMax',
      'noseSin',
      'noseCos',
    ]) {
      expect(copied, contains('$name: '), reason: name);
    }
    expect(copied, startsWith('PoolPhysics('));
    expect(copied, contains('eBall: 0.91,'));
    // Every slider stays inside Spec §3.9's range.
    for (final t in poolLabTunables) {
      final s = tester.widget<Slider>(
        find.byKey(PoolLabScreen.sliderKey(t.name)),
      );
      expect(s.min, t.min, reason: t.name);
      expect(s.max, t.max, reason: t.name);
      expect(
        t.get(PoolPhysics.v1),
        inInclusiveRange(t.min, t.max),
        reason: t.name,
      );
    }
  });
}
