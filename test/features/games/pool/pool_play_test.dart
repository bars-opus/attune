import 'dart:async';
import 'dart:io';

import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/engine/pool_engine.dart';
import 'package:attune/features/games/pool/engine/pool_recording.dart';
import 'package:attune/features/games/pool/engine/pool_table.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:attune/features/games/pool/presentation/pool_calls.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_play_screen.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_aim_overlay.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_cue_strip.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_placement.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_spin_picker.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/pool_fakes.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

/// The cue ball, straight below the ball it aims at (the aim starts up the
/// table, towards the foot).
const PoolBallAt _cue = PoolBallAt(poolCue, 0, -12000);

/// A game in groups at shot 4, solids mine, my shot, no ball in hand:
/// [balls] (by default the 1 straight ahead of the cue ball).
PoolFakeGame _groups({
  List<PoolBallAt>? balls,
  bool ballInHand = false,
  String turn = poolMe,
}) => PoolFakeGame(
  sessionId: 's1',
  phase: 'groups',
  solidsId: poolMe,
  ballInHand: ballInHand,
  balls:
      balls ??
      const [
        _cue,
        PoolBallAt(1, 0, 0),
        PoolBallAt(9, 6000, 5000),
        PoolBallAt(8, -6000, 5000),
      ],
  shotNo: 4,
  turnId: turn,
);

/// A verdict that keeps the shot mine.
const PoolVerdict _keeps = PoolVerdict(firstContact: 1, turnPasses: false);

Future<FakePoolReferee> _open(
  WidgetTester tester,
  PoolFakeGame game, {
  bool reduceMotion = true,
  VoidCallback? onEndingShown,
}) async {
  final referee = FakePoolReferee(game: game);
  await pumpPoolStep(
    tester,
    referee: referee,
    reduceMotion: reduceMotion,
    step: (reading) => poolPlayStep(reading, onEndingShown: onEndingShown),
  );
  return referee;
}

PoolCueStrip _strip(WidgetTester tester) =>
    tester.widget<PoolCueStrip>(find.byType(PoolCueStrip));

bool _awake(WidgetTester tester) => _strip(tester).enabled;

PoolTableController _table(WidgetTester tester) =>
    tester.widget<PoolTableView>(find.byType(PoolTableView)).controller;

/// The balls on the table, in u (rounded), by id.
List<(int, int, int)> _shown(WidgetTester tester) => [
  for (final v in _table(tester).views)
    (
      v.id,
      (v.x * poolUnitsPerMetre).round(),
      (v.y * poolUnitsPerMetre).round(),
    ),
];

List<(int, int, int)> _of(List<PoolBallAt> balls) => [
  for (final b in [...balls]..sort((p, q) => p.id.compareTo(q.id)))
    (b.id, b.x, b.y),
];

/// Draws the cue back the whole strip and lets go. Not settled.
Future<void> _shoot(WidgetTester tester) async {
  await tester.drag(find.byKey(PoolCueStrip.stripKey), const Offset(600, 0));
}

Finder _inStatus(String text) => find.descendant(
  of: find.byKey(PoolPlayScreen.statusKey),
  matching: find.text(text),
);

void main() {
  group('whose shot', () {
    testWidgets('on my shot the band is awake and the status says so', (
      tester,
    ) async {
      await _open(tester, _groups());
      expect(_awake(tester), isTrue);
      expect(_inStatus(PoolStrings.yourShot(en)), findsOneWidget);
    });

    testWidgets("on my partner's shot the band is asleep and says whose shot "
        'it is', (tester) async {
      await _open(tester, _groups(turn: poolPartner));
      expect(_awake(tester), isFalse);
      expect(_inStatus(PoolStrings.theirShot(en, 'Ama')), findsOneWidget);
      expect(find.byType(PoolAimSurface), findsNothing);
    });
  });

  group('taking the shot', () {
    testWidgets('releasing the cue plays the shot and sends it once', (
      tester,
    ) async {
      final referee = await _open(tester, _groups());
      final before = referee.game.balls;
      await _shoot(tester);
      await tester.pumpAndSettle();
      expect(referee.count('sendShot'), 1);
      final sent = referee.sent.single;
      expect(sent.shotNo, 4);
      expect(sent.input.place, isNull);
      expect(sent.input.call, isNull);
      expect(sent.input.power, 1000);
      final shot = poolSimulate(balls: before, input: sent.input);
      expect(sent.recording, poolEncode(shot.recording));
    });

    testWidgets('nothing waits for the network', (tester) async {
      final referee = await _open(tester, _groups(), reduceMotion: false);
      final held = Completer<void>();
      referee.hold(held);
      final before = _shown(tester);
      await _shoot(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(referee.count('sendShot'), 1);
      expect(held.isCompleted, isFalse);
      expect(_table(tester).playing, isTrue);
      expect(_shown(tester), isNot(before), reason: 'the cue ball moves');
      held.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('the band stays quiet until the shot has stopped and the '
        'reply has come back with data: the reply first', (tester) async {
      final referee = await _open(tester, _groups(), reduceMotion: false);
      referee.verdicts.add(_keeps);
      await _shoot(tester);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(referee.count('getState'), 2, reason: 'the re-read has landed');
      expect(_table(tester).playing, isTrue);
      expect(_awake(tester), isFalse);
      await tester.pumpAndSettle();
      expect(_table(tester).playing, isFalse);
      expect(_awake(tester), isTrue);
    });

    testWidgets('the band stays quiet until the shot has stopped and the '
        'reply has come back with data: the shot first', (tester) async {
      final referee = await _open(tester, _groups());
      referee.verdicts.add(_keeps);
      final held = Completer<void>();
      referee.hold(held);
      await _shoot(tester);
      await tester.pumpAndSettle();
      expect(_table(tester).playing, isFalse);
      expect(_awake(tester), isFalse);
      held.complete();
      await tester.pumpAndSettle();
      expect(_awake(tester), isTrue);
    });

    testWidgets("after the reply the table is the server's", (tester) async {
      final referee = await _open(tester, _groups());
      await _shoot(tester);
      await tester.pumpAndSettle();
      expect(_shown(tester), _of(referee.game.balls));
    });

    testWidgets('a shot that keeps my turn wakes the band again', (
      tester,
    ) async {
      final referee = await _open(tester, _groups());
      referee.verdicts.add(_keeps);
      await _shoot(tester);
      await tester.pumpAndSettle();
      expect(_awake(tester), isTrue);
      expect(_inStatus(PoolStrings.yourShot(en)), findsOneWidget);
    });

    testWidgets('a shot that passes my turn does not', (tester) async {
      await _open(tester, _groups());
      await _shoot(tester);
      await tester.pumpAndSettle();
      expect(_awake(tester), isFalse);
      expect(_inStatus(PoolStrings.theirShot(en, 'Ama')), findsOneWidget);
    });
  });

  group('ball in hand', () {
    PoolPlacement placement(WidgetTester tester) =>
        tester.widget<PoolPlacement>(find.byType(PoolPlacement));

    /// Drags the cue ball in hand so it is set down at [to] (u).
    Future<void> place(WidgetTester tester, (int, int) to) async {
      final p = placement(tester);
      final origin = tester.getTopLeft(find.byType(PoolTableView));
      final from = origin + p.viewport.toScreenU(p.at.$1, p.at.$2);
      final target =
          origin +
          p.viewport.toScreenU(to.$1, to.$2) +
          const Offset(0, PoolPlacement.lift);
      final gesture = await tester.startGesture(from);
      for (var i = 1; i <= 10; i++) {
        await gesture.moveTo(Offset.lerp(from, target, i / 10)!);
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
    }

    testWidgets('the cue ball is placed in hand, and the shot carries its '
        'place', (tester) async {
      final referee = await _open(
        tester,
        _groups(
          ballInHand: true,
          balls: const [
            PoolBallAt(1, 0, 0),
            PoolBallAt(9, 6000, 5000),
            PoolBallAt(8, -6000, 5000),
          ],
        ),
      );
      expect(find.byType(PoolPlacement), findsOneWidget);
      expect(find.text(PoolStrings.placeCueBall(en)), findsOneWidget);
      final start = placement(tester).at;
      await place(tester, (3000, -3000));
      final at = placement(tester).at;
      expect(at, isNot(start));
      expect((at.$1 - 3000).abs(), lessThan(150));
      expect((at.$2 + 3000).abs(), lessThan(150));
      await _shoot(tester);
      await tester.pumpAndSettle();
      expect(referee.sent.single.input.place, at);
    });

    testWidgets('on the break it stays behind the head string', (tester) async {
      final referee = await _open(tester, PoolFakeGame(sessionId: 's1'));
      expect(find.text(PoolStrings.placeForBreak(en)), findsOneWidget);
      final start = placement(tester).at;
      expect(start.$2, lessThanOrEqualTo(PoolTable.sevenFoot.headString));
      await place(tester, (0, -2000));
      expect(placement(tester).at, start, reason: 'it would not go down');
      await _shoot(tester);
      await tester.pumpAndSettle();
      final sent = referee.sent.single.input;
      expect(sent.place, start);
      expect(referee.game.shotNo, 1, reason: 'the referee took the break');
    });
  });

  group('on the 8', () {
    PoolFakeGame onEight() => _groups(
      balls: const [_cue, PoolBallAt(8, 0, 0), PoolBallAt(9, 6000, 5000)],
    );

    testWidgets('the cue will not draw until a pocket is tapped, and the '
        'status says so', (tester) async {
      await _open(tester, onEight());
      expect(_awake(tester), isFalse);
      expect(find.text(PoolStrings.callThePocket(en)), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('pool-pocket-5')));
      await tester.pumpAndSettle();
      expect(_awake(tester), isTrue);
      expect(find.text(PoolStrings.calledPocket(en, 5)), findsOneWidget);
      expect(
        tester.widget<PoolTableView>(find.byType(PoolTableView)).calledPocket,
        5,
      );
    });

    testWidgets('the called pocket is sent', (tester) async {
      final referee = await _open(tester, onEight());
      await tester.tap(find.byKey(const ValueKey('pool-pocket-4')));
      await tester.pumpAndSettle();
      await _shoot(tester);
      await tester.pumpAndSettle();
      expect(referee.sent.single.input.call, 4);
    });
  });

  testWidgets('a first ball I may not hit shows the crossed ghost and its '
      'sentence before I shoot, and the shot can still be taken', (
    tester,
  ) async {
    final referee = await _open(
      tester,
      _groups(
        balls: const [
          _cue,
          PoolBallAt(9, 0, 0),
          PoolBallAt(1, 6000, 5000),
          PoolBallAt(8, -6000, 5000),
        ],
      ),
    );
    final overlay = tester.widget<PoolAimOverlay>(find.byType(PoolAimOverlay));
    expect(overlay.problem, PoolRefusal.notMyGroup.name);
    expect(
      find.text(PoolStrings.refusal(en, PoolRefusal.notMyGroup)),
      findsOneWidget,
    );
    expect(_awake(tester), isTrue);
    await _shoot(tester);
    await tester.pumpAndSettle();
    expect(referee.count('sendShot'), 1);
  });

  group('when the shot does not land', () {
    testWidgets('a failed send says so and offers Send again, which sends '
        'the same bytes; the balls are shown where they were before the '
        'shot', (tester) async {
      final referee = await _open(tester, _groups());
      final before = _of(referee.game.balls);
      referee.failNext(const SocketException('offline'));
      await _shoot(tester);
      await tester.pumpAndSettle();
      expect(find.text(PoolStrings.shotNotSent(en)), findsOneWidget);
      expect(find.text(PoolStrings.sendAgain(en)), findsOneWidget);
      expect(_shown(tester), before);
      expect(_awake(tester), isFalse, reason: 'the kept shot goes first');

      await tester.tap(find.text(PoolStrings.sendAgain(en)));
      await tester.pumpAndSettle();
      expect(referee.count('sendShot'), 2);
      final [first, again] = referee.sent;
      expect(again.shotNo, first.shotNo);
      expect(again.recording, first.recording);
      expect(again.input.toJson(), first.input.toJson());
      expect(find.text(PoolStrings.shotNotSent(en)), findsNothing);
      expect(referee.game.shotNo, 5);
      expect(_shown(tester), _of(referee.game.balls));
    });

    testWidgets('a kept shot survives the app closing: opened again, Send '
        'again is offered over the table as it stood, the band stays asleep, '
        'and it sends the same bytes', (tester) async {
      final referee = await _open(tester, _groups());
      final before = _of(referee.game.balls);
      referee.failNext(const SocketException('offline'));
      await _shoot(tester);
      await tester.pumpAndSettle();
      final key = PoolPendingShots.key('s1');
      final stored = (await SharedPreferences.getInstance()).getString(key);
      expect(stored, isNotNull);
      final first = referee.sent.single;

      // The app is closed, and opened again on the same phone.
      await tester.pumpWidget(const SizedBox());
      final again = FakePoolReferee(game: _groups());
      await pumpPoolStep(
        tester,
        referee: again,
        stored: {key: stored!},
        step: (reading) => poolPlayStep(reading),
      );
      expect(find.text(PoolStrings.sendAgain(en)), findsOneWidget);
      expect(find.text(PoolStrings.shotNotSent(en)), findsOneWidget);
      expect(_awake(tester), isFalse, reason: 'never a second try');
      expect(_shown(tester), before);

      await tester.tap(find.text(PoolStrings.sendAgain(en)));
      await tester.pumpAndSettle();
      final [sent] = again.sent;
      expect(sent.shotNo, first.shotNo);
      expect(sent.recording, first.recording);
      expect(sent.input.toJson(), first.input.toJson());
      expect(again.game.shotNo, 5);
      expect(find.text(PoolStrings.sendAgain(en)), findsNothing);
      expect(
        (await SharedPreferences.getInstance()).containsKey(key),
        isFalse,
      );
    });

    testWidgets('a kept shot the game has moved past is dropped when the game '
        'opens', (tester) async {
      final key = PoolPendingShots.key('s1');
      final shot = poolEngineShot(
        const [PoolBallAt(1, 0, 0), PoolBallAt(9, 6000, 5000)],
        poolBreakInput,
      );
      for (final (shotNo, turn) in [(3, poolMe), (4, poolPartner)]) {
        final stale = PoolPendingShots.encode(
          PoolPendingShot(
            viewerId: poolMe,
            shotNo: shotNo,
            input: shot.input,
            recording: shot.bytes,
          ),
        );
        await tester.pumpWidget(const SizedBox());
        await pumpPoolStep(
          tester,
          referee: FakePoolReferee(game: _groups(turn: turn)),
          stored: {key: stale},
          step: (reading) => poolPlayStep(reading),
        );
        expect(find.text(PoolStrings.sendAgain(en)), findsNothing);
        expect(find.text(PoolStrings.shotNotSent(en)), findsNothing);
        expect(_awake(tester), turn == poolMe);
        expect(
          (await SharedPreferences.getInstance()).containsKey(key),
          isFalse,
          reason: 'shot $shotNo, turn $turn',
        );
      }
    });

    testWidgets("a shot the referee could not check didn't count: the table "
        'goes back, the band wakes and the shot is taken again at the same '
        'number', (tester) async {
      final referee = await _open(tester, _groups());
      final before = _of(referee.game.balls);
      referee.failNext(poolRefusal('BAD_RECORDING'));
      await _shoot(tester);
      await tester.pumpAndSettle();
      expect(find.text(PoolStrings.shotNotChecked(en)), findsOneWidget);
      expect(find.text(PoolStrings.sendAgain(en)), findsNothing);
      expect(_shown(tester), before);
      expect(_awake(tester), isTrue);

      await _shoot(tester);
      await tester.pumpAndSettle();
      expect(referee.count('sendShot'), 2);
      expect(referee.sent.last.shotNo, 4);
      expect(referee.game.shotNo, 5);
      expect(find.text(PoolStrings.shotNotChecked(en)), findsNothing);
    });

    testWidgets('a stale shot shows the game as it is and no failure', (
      tester,
    ) async {
      final referee = await _open(tester, _groups());
      // Another phone of mine took shot 5 meanwhile.
      referee.game.shotNo = 5;
      await _shoot(tester);
      await tester.pumpAndSettle();
      expect(find.text(PoolStrings.shotNotSent(en)), findsNothing);
      expect(find.text(PoolStrings.sendAgain(en)), findsNothing);
      expect(_shown(tester), _of(referee.game.balls));
      expect(_awake(tester), isTrue);
    });

    testWidgets('a game that ended meanwhile goes to the result', (
      tester,
    ) async {
      var ended = 0;
      final referee = await _open(
        tester,
        _groups(),
        onEndingShown: () => ended++,
      );
      referee.partnerResigns();
      await _shoot(tester);
      await tester.pumpAndSettle();
      expect(find.text(PoolStrings.shotNotSent(en)), findsNothing);
      expect(ended, 1);
    });
  });

  testWidgets('the spin button shows the dot\'s place; the spin is sent', (
    tester,
  ) async {
    final referee = await _open(tester, _groups());
    expect((_strip(tester).spinA, _strip(tester).spinB), (0, 0));
    await tester.tap(find.byKey(PoolCueStrip.spinKey));
    await tester.pumpAndSettle();
    final pad = find.byKey(PoolSpinPad.padKey);
    final centre = tester.getCenter(pad);
    await tester.tapAt(centre + const Offset(-30, -30));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(pad)).pop();
    await tester.pumpAndSettle();
    final (a, b) = (_strip(tester).spinA, _strip(tester).spinB);
    expect(a, lessThan(0));
    expect(b, greaterThan(0));
    await _shoot(tester);
    await tester.pumpAndSettle();
    final sent = referee.sent.single.input;
    expect((sent.spinA, sent.spinB), (a, b));
  });
}
