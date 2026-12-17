import 'dart:async';

import 'package:attune/features/games/platform/feel/game_burst.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_play_screen.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/snakes_calls.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_die_tile.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_tile_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/snakes_fakes.dart';
import 'support/snakes_host.dart';
import '../support/en.dart';

/// Every event the screen fires, by name, in order.
class _RecordingFeedback extends GameFeedback {
  _RecordingFeedback(super.ref, this.said);

  final List<String> said;

  @override
  void fire(GameEvent event) => said.add(event.name);

  @override
  void tick() => said.add('tick');
}

/// The play screen under the gate: a move shown from the read, once on each
/// phone, over re-reads that land mid-walk; the roll through its write gate
/// (the four write rules and two taps); a replay a tap can end; the ending
/// reported once; the tutorial; nothing after the screen has gone; and a
/// failure line on screen on a small phone.
void main() {
  setUpAll(loadGameTestFonts);

  /// My roll, nobody has rolled.
  const fresh = SnakesFacts();

  /// I rolled 3 (round 1), Ama rolled 5 (round 2): my roll, round 3.
  final myTurn = const SnakesFacts().after([3, 5]);

  /// I rolled 3 (round 1): Ama's roll, round 2.
  final theirTurn = const SnakesFacts().after([3]);

  late FakeSnakesGateway gateway;
  late ControlledLive live;
  late List<String> said;

  // What the step hands the screen; changed by a test, then [knobs] raised.
  late ValueNotifier<int> knobs;
  var shown = true;
  var leaving = false;
  var leaveFailed = false;
  String? partnerName = 'Ama';
  var leaves = 0;
  var endings = 0;

  setUp(() {
    gateway = FakeSnakesGateway(game: fresh);
    live = ControlledLive();
    said = [];
    knobs = ValueNotifier(0);
    shown = true;
    leaving = false;
    leaveFailed = false;
    partnerName = 'Ama';
    leaves = 0;
    endings = 0;
  });
  tearDown(() => gateway.verifyAllUsed());

  void turnKnobs() => knobs.value++;

  Widget step(SnakesReading reading) => ValueListenableBuilder<int>(
    valueListenable: knobs,
    builder: (context, _, __) {
      if (!shown) return const SizedBox();
      return SnakesPlayScreen(
        reading: reading,
        // The second account sees the first as its partner.
        partnerName: reading.viewerId == snakesMe ? partnerName : 'Kofi',
        onLeave: () => leaves++,
        leaving: leaving,
        leaveFailed: leaveFailed,
        onEndingShown: () => endings++,
      );
    },
  );

  /// snakesClockProvider on the test's own clock: time passes as the test
  /// pumps it, and only then.
  Override pumpedClock(WidgetTester tester) =>
      snakesClockProvider.overrideWithValue(() {
        final start = tester.binding.clock.now();
        return () => tester.binding.clock.now().difference(start);
      });

  Future<void> pumpGame(
    WidgetTester tester, {
    SnakesFacts? game,
    String? name = 'Ama',
    bool reduceMotion = true,
    bool coachSeen = true,
    Size size = phone,
    double textScale = 1,
    ThemeData? theme,
    bool fromAPage = false,
    Completer<void>? holdOpening,
    List<Override> also = const [],
  }) async {
    if (game != null) gateway.game = game;
    partnerName = name;
    if (holdOpening != null) gateway.holdNext('getState', holdOpening);
    await pumpSnakesStep(
      tester,
      overrides: [
        ...snakesOverrides(gateway: gateway, partnerName: name),
        gameFeedbackProvider.overrideWith(
          (ref) => _RecordingFeedback(ref, said),
        ),
        pumpedClock(tester),
        ...also,
      ],
      live: live,
      step: step,
      fromAPage: fromAPage,
      size: size,
      textScale: textScale,
      theme: theme,
      reduceMotion: reduceMotion,
      stored:
          coachSeen
              ? {GameCoachStore.key('snakes_and_ladders'): true}
              : const {},
    );
  }

  /// The opening read, held by [pumpGame]'s `holdOpening`, let through: the
  /// screen's first frame.
  /// Opens the held game. With motion the board lands first (owner
  /// 2026-12-14) and an opening replay waits for it: unless [landing] is
  /// asked for, the landing is played through here, so the test begins
  /// where it always did -- the replay on its first frame.
  Future<void> openHeld(
    WidgetTester tester,
    Completer<void> hold, {
    bool landing = false,
  }) async {
    expect(find.text(snakesHostLoading), findsOneWidget);
    hold.complete();
    // The read lands, then the frame that first draws the screen.
    for (
      var i = 0;
      i < 3 && find.byType(SnakesPlayScreen).evaluate().isEmpty;
      i++
    ) {
      await tester.pump();
    }
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    if (landing) return;
    final board = find.byType(SnakesTileBoard);
    if (board.evaluate().isEmpty) return;
    final intro = tester.widget<SnakesTileBoard>(board).intro;
    if (intro == null || intro.value >= 1) return;
    // The landing's ticker starts on the next frame, then runs its length.
    // A hair past its length: a run is over on the first frame after its
    // end, not on the one that reaches it.
    await tester.pump();
    await tester.pump(SnakesBoardIntro.length + const Duration(milliseconds: 1));
  }

  Finder die() => find.byType(SnakesDieTile);

  /// The partner's readout: its words are two texts (the name may give way,
  /// the square never), found by the one node's whole label.
  Finder partnerAt(String? name, int square) => find.byWidgetPredicate(
    (widget) =>
        widget is Semantics &&
        widget.properties.label == SnakesStrings.readoutPartner(en, name, square),
  );
  SnakesDieTile dieTile(WidgetTester tester) =>
      tester.widget<SnakesDieTile>(die());
  SnakesTileBoard boardOf(WidgetTester tester) =>
      tester.widget<SnakesTileBoard>(find.byType(SnakesTileBoard));
  SnakesMovingToken? moving(WidgetTester tester) =>
      boardOf(tester).moving?.value;
  int count(String event) => said.where((e) => e == event).length;

  /// Pumps [total] in frames shorter than a square's 90 ms: a frame fires
  /// one step at most (decision 31), so a walk whose steps are counted is
  /// pumped square by square.
  Future<void> squareBySquare(WidgetTester tester, Duration total) async {
    const frame = Duration(milliseconds: 45);
    var left = total;
    while (left > Duration.zero) {
      final next = left < frame ? left : frame;
      await tester.pump(next);
      left -= next;
    }
  }
  int marks(WidgetTester tester) =>
      snakesHostContainer(tester).read(gameWriteLandedProvider('s1'));

  Future<void> tapDie(WidgetTester tester) async {
    expect(dieTile(tester).look, SnakesDieLook.ready);
    // The shortest throw (the die is pulled and let go: owner 2026-12-14):
    // it tumbles the least, 600 ms. The pull itself is tried in
    // snakes_die_test.dart and in 'the pull' below.
    dieTile(tester).onRoll!(0);
    await tester.pump();
  }

  /// A live event, fired, and proven to have landed: the game was asked for.
  Future<void> fireLanded(WidgetTester tester) async {
    final before = gateway.count('getState');
    live.fire();
    await tester.pump();
    await tester.pump();
    expect(
      gateway.count('getState'),
      before + 1,
      reason: 'the live event landed: the game was read again',
    );
  }

  /// Ama rolls [die] on the server.
  void partnerRolls(int die) {
    gateway.game = gateway.game!.rolled(snakesPartner, die, gateway.now);
  }

  /// Back to the page under the game, and the game opened again.
  Future<void> reopen(WidgetTester tester) async {
    // The header's back: the app's own back glyph (circleBackIcon).
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is GameRoundButton &&
            widget.semanticLabel == GameStrings.back,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SnakesPlayScreen), findsNothing);
    await tester.tap(find.text(snakesHostOpener));
    // The gate draws loading, asks, and the screen's first frame.
    for (
      var i = 0;
      i < 5 && find.byType(SnakesPlayScreen).evaluate().isEmpty;
      i++
    ) {
      await tester.pump();
    }
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
  }

  /// Pumps [frames] frames of [every], calling [each] after each.
  Future<void> frames(
    WidgetTester tester,
    int frames,
    void Function() each, {
    Duration every = const Duration(milliseconds: 16),
  }) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(every);
      each();
    }
  }

  /// The labels of every live region on screen.
  List<String> liveLabels(WidgetTester tester) {
    final out = <String>[];
    void walk(SemanticsNode node) {
      final data = node.getSemanticsData();
      if (data.hasFlag(SemanticsFlag.isLiveRegion) && data.label.isNotEmpty) {
        out.add(data.label);
      }
      node.visitChildren((child) {
        walk(child);
        return true;
      });
    }

    walk(tester.getSemantics(find.byType(SnakesPlayScreen)));
    return out;
  }

  String sentence(int die, int to, {String? who}) =>
      '${who ?? 'You'} rolled $die and moved to $to.';

  group('what it shows', () {
    testWidgets('my roll: the board, where each token is, Your roll, and a '
        'live die', (tester) async {
      await pumpGame(tester, game: myTurn);

      final board = boardOf(tester);
      expect(board.mine, 3);
      expect(board.theirs, 5);
      expect(
        board.label,
        'Board of 100 squares. You are on square 3. Ama is on square 5.',
      );
      // In its thick frame (owner 2026-12-14).
      expect(
        find.ancestor(
          of: find.byType(SnakesTileBoard),
          matching: find.byType(SnakesBoardFrame),
        ),
        findsOneWidget,
      );
      expect(find.text('You: 3'), findsOneWidget);
      expect(partnerAt('Ama', 5), findsOneWidget);
      expect(find.text(sentence(5, 5, who: 'Ama')), findsOneWidget);
      expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);
      expect(dieTile(tester).look, SnakesDieLook.ready);
      expect(dieTile(tester).onRoll, isNotNull);
      // My own last roll is the die's face.
      expect(dieTile(tester).face, 3);
      expect(find.byType(GameWaitingMark), findsNothing);
      // Each mark and its words are one node, the mark's name read first.
      expect(
        tester.getSemantics(find.text('You: 3')).label,
        '${SnakesStrings.tokenYou(en)}\nYou: 3',
      );
    });

    testWidgets('their roll: named, no die to tap, the waiting mark', (
      tester,
    ) async {
      await pumpGame(tester, game: theirTurn);

      expect(find.text(SnakesStrings.partnersRoll(en, 'Ama')), findsOneWidget);
      expect(SnakesStrings.partnersRoll(en, 'Ama'), 'Ama\'s roll');
      expect(die(), findsNothing);
      expect(find.byType(GameWaitingMark), findsOneWidget);
      expect(find.text(SnakesStrings.yourRoll(en)), findsNothing);

      // The control: on my roll the die is found.
      partnerRolls(1);
      await fireLanded(tester);
      await tester.pumpAndSettle();
      expect(die(), findsOneWidget);
      expect(dieTile(tester).look, SnakesDieLook.ready);
      expect(find.byType(GameWaitingMark), findsNothing);
    });

    testWidgets('before any roll: Nobody has rolled yet', (tester) async {
      await pumpGame(tester, game: fresh);

      expect(find.text(SnakesStrings.noRollsYet(en)), findsOneWidget);
      expect(find.text('You: start'), findsOneWidget);
      expect(partnerAt('Ama', 0), findsOneWidget);
      expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);
      expect(dieTile(tester).face, 1);
    });

    testWidgets('from 94 the line gives the exact number', (tester) async {
      await pumpGame(
        tester,
        game: const SnakesFacts(positionA: 40, positionB: 97, currentRound: 9),
      );
      expect(find.text('Your roll. Exactly 3 reaches 100.'), findsOneWidget);
      expect(find.text(SnakesStrings.yourRoll(en)), findsNothing);

      await tester.pumpWidget(const SizedBox());
      live = ControlledLive();
      await pumpGame(
        tester,
        game: const SnakesFacts(positionA: 40, positionB: 93, currentRound: 9),
      );
      expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);
      expect(find.textContaining('Exactly'), findsNothing);
    });

    testWidgets('an unknown partner is your partner in every line', (
      tester,
    ) async {
      gateway.dice.add(1);
      await pumpGame(tester, game: myTurn, name: null);

      expect(partnerAt(null, 5), findsOneWidget);
      expect(find.text(sentence(5, 5, who: 'Your partner')), findsOneWidget);
      expect(
        boardOf(tester).label,
        'Board of 100 squares. You are on square 3. Your partner is on '
        'square 5.',
      );
      expect(
        tester.getSemantics(partnerAt(null, 5)).label,
        'Your partner\'s token\nYour partner: 5',
      );

      await tapDie(tester);
      await tester.pumpAndSettle();
      expect(find.text('Your partner\'s roll'), findsOneWidget);
      expect(find.textContaining('Partner'), findsNothing);
    });
  });

  group('the pull (owner 2026-12-14)', () {
    /// A finger put down on the die and drawn [by] down; still down.
    Future<TestGesture> pull(WidgetTester tester, double by) async {
      final finger = await tester.startGesture(tester.getCenter(die()));
      const steps = 8;
      for (var i = 0; i < steps; i++) {
        await finger.moveBy(Offset(0, by / steps));
        await tester.pump(const Duration(milliseconds: 8));
      }
      return finger;
    }

    testWidgets('the die sits right under the board, what is said under '
        'the die, and a full pull has room under it -- on a small phone '
        'too', (tester) async {
      for (final size in [phone, const Size(320, 568)]) {
        await pumpGame(tester, game: myTurn, size: size);
        final dieRect = tester.getRect(die());
        final boardRect = tester.getRect(find.byType(SnakesBoardFrame));
        expect(dieRect.top, greaterThanOrEqualTo(boardRect.bottom));
        expect(dieRect.top - boardRect.bottom, lessThan(24));
        expect(
          tester.getRect(find.text('You: 3')).top,
          greaterThanOrEqualTo(dieRect.bottom),
        );
        expect(
          tester.getRect(find.text(SnakesStrings.yourRoll(en))).top,
          greaterThan(dieRect.bottom),
        );
        // The die pulled right down, and the finger that pulled it, are
        // still on the screen.
        expect(
          dieRect.bottom + SnakesDieTile.travelFor(dieRect.height, 1),
          lessThan(size.height),
        );
        expect(
          dieRect.center.dy + SnakesDieTile.pullFor(dieRect.height),
          lessThan(size.height),
        );
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('pulled right down and let go: each eighth is felt, one '
        'roll is made, and the die tumbles 1.3 s, turning down to the '
        'server\'s number, before the token walks', (tester) async {
      gateway.dice.add(4);
      await pumpGame(tester, game: fresh, reduceMotion: false);

      final finger = await pull(tester, 110);
      expect(said, List.filled(SnakesDieTile.notches, 'tick'));
      expect(gateway.calls, ['getState'], reason: 'not until it is let go');
      await finger.up();
      await tester.pump();
      expect(said.last, 'tap');
      expect(gateway.count('rollDie'), 1);
      expect(dieTile(tester).look, SnakesDieLook.rolling);
      await tester.pump();
      await tester.pump();
      // The reply is in: the die knows its number, and has the rest of its
      // tumble to turn down to it.
      expect(dieTile(tester).landing, 4);
      expect(
        dieTile(tester).landIn,
        greaterThan(const Duration(milliseconds: 1200)),
      );
      await tester.pump(const Duration(milliseconds: 1200));
      expect(dieTile(tester).look, SnakesDieLook.rolling);
      expect(moving(tester), isNull, reason: 'the token waits for the die');
      expect(count('roll'), 0);
      await tester.pump(const Duration(milliseconds: 120));
      expect(count('roll'), 1);
      expect(dieTile(tester).look, SnakesDieLook.resting);
      expect(dieTile(tester).face, 4);
      expect(moving(tester)?.mine, isTrue);
      await squareBySquare(tester, const Duration(seconds: 2));
      // Square 4 is a ladder's foot: the token has walked and climbed.
      expect(boardOf(tester).mine, greaterThanOrEqualTo(4));
    });

    testWidgets('a short pull is a short tumble: 0.7 s', (tester) async {
      gateway.dice.add(2);
      await pumpGame(tester, game: fresh, reduceMotion: false);
      final finger = await pull(tester, 14);
      await finger.up();
      await tester.pump();
      expect(gateway.count('rollDie'), 1);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 640));
      expect(count('roll'), 0);
      await tester.pump(const Duration(milliseconds: 80));
      expect(count('roll'), 1);
      await squareBySquare(tester, const Duration(seconds: 2));
    });

    testWidgets('while the die is pulled what is said under it makes way, '
        'and comes back when it is let go', (tester) async {
      gateway.dice.add(2);
      await pumpGame(tester, game: myTurn, reduceMotion: false);
      double lines() =>
          tester
              .widget<Opacity>(
                find
                    .ancestor(
                      of: find.text('You: 3'),
                      matching: find.byType(Opacity),
                    )
                    .first,
              )
              .opacity;
      expect(lines(), 1);
      final finger = await pull(tester, 48);
      expect(lines(), closeTo(0.6, 1e-6));
      await finger.moveBy(const Offset(0, 80));
      await tester.pump();
      expect(lines(), closeTo(0.2, 1e-6));
      await finger.up();
      await tester.pump();
      expect(lines(), 1);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('a tap on the die does not roll: it is pulled. Under reduce '
        'motion, where no dip can show that, a tap rolls', (tester) async {
      gateway.dice.add(2);
      await pumpGame(tester, game: fresh, reduceMotion: false);
      await tester.tap(die());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(gateway.count('rollDie'), 0);
      expect(dieTile(tester).look, SnakesDieLook.ready);

      await tester.pumpWidget(const SizedBox());
      await pumpGame(tester, game: fresh);
      await tester.tap(die());
      await tester.pumpAndSettle();
      expect(gateway.count('rollDie'), 1);
    });

    testWidgets('the tutorial says to pull', (tester) async {
      expect(SnakesStrings.coach(en).first, contains('Pull the die down'));
      expect(SnakesStrings.rollFailed(en), contains('Pull the die'));
    });
  });

  group('my roll', () {
    testWidgets('a tap rolls: the die tumbles, lands on the server\'s number, '
        'the token walks, and the turn passes from the reply', (tester) async {
      gateway.dice.add(3);
      await pumpGame(tester, game: fresh, reduceMotion: false);
      expect(gateway.calls, ['getState']);

      await tapDie(tester);
      expect(said, ['tap']);
      expect(gateway.calls, ['getState', 'rollDie']);
      await tester.pump();
      expect(dieTile(tester).look, SnakesDieLook.rolling);

      // The reply is folded into the read: the game is not read again.
      await tester.pump(const Duration(milliseconds: 550));
      expect(said, ['tap'], reason: 'the die still tumbles');
      expect(dieTile(tester).look, SnakesDieLook.rolling);
      await tester.pump(const Duration(milliseconds: 100));
      expect(said, ['tap', 'roll']);
      expect(dieTile(tester).look, SnakesDieLook.resting);
      expect(dieTile(tester).face, 3, reason: 'the server\'s number');
      expect(moving(tester), isNotNull, reason: 'the token walks');

      await squareBySquare(tester, const Duration(milliseconds: 700));
      await tester.pump();
      expect(said, ['tap', 'roll', 'step', 'step', 'step']);
      expect(moving(tester), isNull);
      expect(boardOf(tester).mine, 3);
      expect(find.text(sentence(3, 3)), findsOneWidget);
      expect(find.text(SnakesStrings.partnersRoll(en, 'Ama')), findsOneWidget);
      expect(find.byType(GameWaitingMark), findsOneWidget);
      expect(die(), findsNothing);
      expect(gateway.count('getState'), 1, reason: 'unchanged by the reply');
      expect(gateway.calls, ['getState', 'rollDie']);
    });

    testWidgets('line A names my roll only once its die has landed', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      gateway.dice.add(3);
      // Ama's last roll is replayed on opening and its sentence stands.
      await pumpGame(tester, game: myTurn, reduceMotion: false);
      said.clear();
      final before = sentence(5, 5, who: 'Ama');
      expect(find.text(before), findsOneWidget);
      var labels = liveLabels(tester).toSet();
      expect(labels, contains(before));

      await tapDie(tester);
      // The reply is in at once; the die still tumbles.
      await tester.pump(const Duration(milliseconds: 200));
      expect(dieTile(tester).look, SnakesDieLook.rolling, reason: 'control');
      expect(count('roll'), 0);
      expect(find.text(before), findsOneWidget, reason: 'line A as it was');
      expect(find.text(sentence(3, 6)), findsNothing);
      final announced = <String>[];
      void record() {
        final now = liveLabels(tester).toSet();
        announced.addAll(now.difference(labels));
        labels = now;
      }

      record();
      expect(announced, [SnakesStrings.rolling(en)], reason: 'no sentence yet');
      announced.clear();
      // 600 ms from the tap, on the provider's clock: the die lands.
      await tester.pump(const Duration(milliseconds: 450));
      expect(count('roll'), 1);
      expect(find.text(sentence(3, 6)), findsOneWidget);
      record();
      await frames(tester, 60, record);
      expect(announced.where((l) => l == sentence(3, 6)), hasLength(1));
      handle.dispose();
    });

    testWidgets('the die tumbles for 600 ms even when the reply is in at '
        'once', (tester) async {
      final reply = Completer<void>();
      gateway.dice.add(3);
      gateway.holdNext('rollDie', reply);
      await pumpGame(tester, game: fresh, reduceMotion: false);

      await tapDie(tester);
      // 250 ms of the tumble pass before the reply: 350 are left.
      await tester.pump(const Duration(milliseconds: 250));
      reply.complete();
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(count('roll'), 0, reason: 'no roll event before 600 ms');
      expect(dieTile(tester).look, SnakesDieLook.rolling);
      // Measured on the provider's clock from the tap: a lead of 600 ms
      // from the reply would still be tumbling here.
      await tester.pump(const Duration(milliseconds: 100));
      expect(count('roll'), 1);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('two taps on the die roll once', (tester) async {
      gateway.dice.add(3);
      await pumpGame(tester, game: fresh);

      final onRoll = dieTile(tester).onRoll!;
      onRoll(0);
      onRoll(0);
      await tester.pumpAndSettle();

      expect(gateway.count('rollDie'), 1);
      expect(count('tap'), 1);
      expect(find.text(sentence(3, 3)), findsOneWidget);
    });

    testWidgets('a roll that fails says so under the positions, re-reads '
        'nothing, and the die works again', (tester) async {
      gateway.failNext('rollDie', snakesRefusal('SERVER_ERROR'));
      await pumpGame(tester, game: myTurn);

      await tapDie(tester);
      await tester.pumpAndSettle();

      expect(find.text(SnakesStrings.rollFailed(en)), findsOneWidget);
      expect(find.text('server sentence for SERVER_ERROR'), findsNothing);
      final line = tester.getRect(find.text(SnakesStrings.rollFailed(en)));
      expect(line.top, greaterThan(tester.getRect(find.text('You: 3')).bottom));
      // The die is right under the board now; what is said is under it.
      expect(line.top, greaterThan(tester.getRect(die()).bottom));
      expect(gateway.count('getState'), 1, reason: 'nothing read again');
      expect(marks(tester), 0, reason: 'nothing marked');
      expect(dieTile(tester).look, SnakesDieLook.ready);

      gateway.dice.add(3);
      await tapDie(tester);
      // Cleared as the next roll is sent.
      expect(find.text(SnakesStrings.rollFailed(en)), findsNothing);
      await tester.pumpAndSettle();
      expect(gateway.count('rollDie'), 2);
      expect([for (final call in gateway.log) call.round].whereType<int>(), [
        3,
        3,
      ]);
      expect(find.text(sentence(3, 6)), findsOneWidget);
    });

    testWidgets('a roll in flight: the die takes no tap and shows it is '
        'working', (tester) async {
      final reply = Completer<void>();
      gateway.dice.add(3);
      gateway.holdNext('rollDie', reply);
      await pumpGame(tester, game: fresh);
      final handle = tester.ensureSemantics();

      await tapDie(tester);
      await tester.pump();
      expect(dieTile(tester).look, SnakesDieLook.rolling);
      expect(dieTile(tester).onRoll, isNull);
      // Under reduce motion: the ring, said once as Rolling.
      expect(
        find.descendant(
          of: die(),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(die()),
        containsSemantics(label: SnakesStrings.rolling(en), isLiveRegion: true),
      );
      expect(find.text(SnakesStrings.yourRoll(en)), findsNothing);
      await tester.tap(die());
      await tester.pump();
      expect(gateway.count('rollDie'), 1);

      reply.complete();
      await tester.pumpAndSettle();
      expect(gateway.count('rollDie'), 1);
      expect(find.text(sentence(3, 3)), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a roll the server already had: quiet until the game is back '
        'with data, then the token walks', (tester) async {
      final reread = Completer<void>();
      gateway.dice.add(3);
      // The server rolls, and the reply is lost: the same round is sent
      // again and answered as a repeat.
      gateway.failNext('rollDie', Exception('lost'), applied: true);
      await pumpGame(tester, game: fresh, reduceMotion: false);
      gateway.holdNext('getState', reread);

      await tapDie(tester);
      await tester.pump();
      await tester.pump();
      expect(gateway.count('rollDie'), 2);
      expect(gateway.count('getState'), 2, reason: 'being read again');
      expect(
        [for (final r in gateway.rollReplies) r['existing']],
        [false, true],
      );
      // The re-read held: the die rests, nothing walks.
      await tester.pump(const Duration(milliseconds: 700));
      expect(dieTile(tester).look, SnakesDieLook.resting);
      expect(dieTile(tester).onRoll, isNull);
      expect(count('roll'), 0);
      expect(boardOf(tester).mine, 0);
      expect(find.text(SnakesStrings.yourRoll(en)), findsNothing);
      expect(find.text(SnakesStrings.rollFailed(en)), findsNothing);

      reread.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text(sentence(3, 3)), findsOneWidget);
      // The tumble's 600 ms are long gone: the die lands as the walk begins.
      expect(count('roll'), 1);
      expect(moving(tester), isNotNull, reason: 'the token walks');
      await squareBySquare(tester, const Duration(milliseconds: 700));
      await tester.pump();
      expect(count('step'), 3);
      expect(boardOf(tester).mine, 3);
      expect(gateway.count('rollDie'), 2, reason: 'never rolled twice');
    });

    testWidgets('…and that re-read failing is the error with Try again', (
      tester,
    ) async {
      gateway.dice.add(3);
      gateway.failNext('rollDie', Exception('lost'), applied: true);
      await pumpGame(tester, game: fresh);
      expect(find.byType(SnakesPlayScreen), findsOneWidget);
      gateway.failNext('getState', Exception('offline'));

      await tapDie(tester);
      await tester.pumpAndSettle();

      expect(find.text(snakesHostError), findsOneWidget);
      expect(find.text(snakesHostTryAgain), findsOneWidget);
      expect(find.byType(SnakesPlayScreen), findsNothing);

      await tester.tap(find.text(snakesHostTryAgain));
      await tester.pumpAndSettle();
      expect(find.byType(SnakesPlayScreen), findsOneWidget);
      expect(find.text(sentence(3, 3)), findsOneWidget);
      expect(gateway.count('rollDie'), 2);
    });

    testWidgets('a roll refused because the game moved is read again, says '
        'nothing, and the die takes a tap when it is mine again', (
      tester,
    ) async {
      await pumpGame(tester, game: myTurn);
      // The server says it is Ama's roll; this screen has not heard.
      gateway.game = gateway.game!.copyWith(currentTurn: snakesPartner);

      await tapDie(tester);
      await tester.pumpAndSettle();

      expect(gateway.count('getState'), 2, reason: 'read again');
      expect(find.text(SnakesStrings.rollFailed(en)), findsNothing);
      expect(find.text(SnakesStrings.notSetUp(en)), findsNothing);
      expect(find.text(SnakesStrings.partnersRoll(en, 'Ama')), findsOneWidget);
      expect(find.byType(GameWaitingMark), findsOneWidget);

      partnerRolls(1);
      await fireLanded(tester);
      await tester.pumpAndSettle();
      expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);
      gateway.dice.add(1);
      await tapDie(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('rollDie'), 2);
    });

    testWidgets('the limiter\'s wait keeps the die rolling and is not a '
        'failure', (tester) async {
      final second = Completer<void>();
      gateway.dice.add(3);
      gateway.failNext('rollDie', snakesRefusal('RATE_LIMITED'));
      var first = true;
      gateway.onCall = (name) {
        if (name == 'rollDie' && first) {
          first = false;
          gateway.holdNext('rollDie', second);
        }
      };
      await pumpGame(tester, game: fresh);

      await tapDie(tester);
      await tester.pump();
      await tester.pump();
      expect(gateway.waits, [SnakesTiming.limiterWait]);
      expect(gateway.count('rollDie'), 2);
      expect(dieTile(tester).look, SnakesDieLook.rolling);
      expect(find.text(SnakesStrings.rollFailed(en)), findsNothing);

      second.complete();
      await tester.pumpAndSettle();
      expect(find.text(SnakesStrings.rollFailed(en)), findsNothing);
      expect(find.text(sentence(3, 3)), findsOneWidget);
    });

    testWidgets('a folded roll never waits on a read: the die is live as soon '
        'as the partner has rolled', (tester) async {
      gateway.dice.add(3);
      await pumpGame(tester, game: fresh);

      await tapDie(tester);
      await tester.pumpAndSettle();
      expect(find.text(sentence(3, 3)), findsOneWidget);
      expect(gateway.count('getState'), 1, reason: 'folded: no read');

      // The partner rolls: the read that brings it lands, and a second
      // refresh right behind it fails.
      partnerRolls(1);
      await fireLanded(tester);
      gateway.failNext('getState', Exception('offline'));
      await fireLanded(tester);
      await tester.pumpAndSettle();

      expect(find.text(sentence(1, 1, who: 'Ama')), findsOneWidget);
      expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);
      expect(dieTile(tester).look, SnakesDieLook.ready);
      gateway.now += const Duration(seconds: 2);
      gateway.dice.add(1);
      await tapDie(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('rollDie'), 2);
    });

    testWidgets('a known roll never waits on a read either: the die is live as '
        'soon as the partner has rolled', (tester) async {
      final reply = Completer<void>();
      final inFlight = Completer<void>();
      gateway.dice.add(3);
      gateway.holdNext('rollDie', reply);
      await pumpGame(tester, game: fresh);

      await tapDie(tester);
      // My roll's own live event, ahead of its reply: the walk is from the
      // read.
      await fireLanded(tester);
      await tester.pumpAndSettle();
      expect(find.text(sentence(3, 3)), findsOneWidget);
      // The partner rolls, and a refresh is in flight as my reply comes
      // back: the read already knows the roll.
      partnerRolls(1);
      gateway.holdNext('getState', inFlight);
      await fireLanded(tester);
      reply.complete();
      await tester.pump();
      await tester.pump();
      expect(marks(tester), 0, reason: 'known: nothing installed or marked');
      // The read that brings the partner's roll lands, and a second refresh
      // right behind it fails.
      gateway.failNext('getState', Exception('offline'));
      inFlight.complete();
      live.fire();
      await tester.pump();
      await tester.pump();
      expect(gateway.count('getState'), 4, reason: 'the second refresh landed');
      await tester.pumpAndSettle();

      expect(find.text(snakesHostError), findsNothing);
      expect(find.text(sentence(1, 1, who: 'Ama')), findsOneWidget);
      expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);
      expect(dieTile(tester).look, SnakesDieLook.ready);
      gateway.now += const Duration(seconds: 2);
      gateway.dice.add(1);
      await tapDie(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('rollDie'), 2);
    });
  });

  group('a read that changes under a move', () {
    testWidgets('my own roll\'s live event during my walk changes nothing', (
      tester,
    ) async {
      gateway.dice.add(6);
      await pumpGame(tester, game: fresh, reduceMotion: false);

      await tapDie(tester);
      await tester.pump(const Duration(milliseconds: 700));
      expect(moving(tester), isNotNull, reason: 'the walk is in progress');

      // Where the token is, as one number that only grows along a walk.
      final at = <double>[];
      void sample() {
        final token = moving(tester);
        if (token != null) {
          final m = token.motion;
          at.add(m.from + (m.to - m.from) * m.progress);
        }
        if (die().evaluate().isNotEmpty) {
          expect(dieTile(tester).look, isNot(SnakesDieLook.ready));
        }
      }

      sample();
      await fireLanded(tester);
      expect(moving(tester), isNotNull, reason: 'still walking as it landed');
      sample();
      await frames(tester, 150, sample);

      expect(at, isNotEmpty);
      for (var i = 1; i < at.length; i++) {
        expect(at[i], greaterThanOrEqualTo(at[i - 1]), reason: 'never back');
      }
      expect(moving(tester), isNull);
      expect(count('roll'), 1);
      expect(count('step'), 6);
      expect(find.text(sentence(6, 6)), findsOneWidget);
      expect(boardOf(tester).mine, 6);
      expect(die(), findsNothing, reason: 'Ama\'s roll: the waiting mark');
    });

    testWidgets('my own roll\'s live event before my reply: the walk starts '
        'from the read, and the reply installs nothing', (tester) async {
      final reply = Completer<void>();
      gateway.dice.add(3);
      gateway.holdNext('rollDie', reply);
      await pumpGame(tester, game: fresh, reduceMotion: false);

      await tapDie(tester);
      expect(gateway.game!.rolls, isNotEmpty, reason: 'the fake has the roll');
      await fireLanded(tester);
      await tester.pump(const Duration(milliseconds: 650));
      expect(count('roll'), 1, reason: 'the walk begins from the read');
      expect(moving(tester), isNotNull);
      final reads = gateway.count('getState');

      reply.complete();
      await tester.pump();
      await squareBySquare(tester, const Duration(seconds: 1));
      // The walk is over and no further reading has come: the gate is open
      // at once from the known reply -- Ama's roll, the waiting mark.
      expect(moving(tester), isNull);
      expect(gateway.count('getState'), reads, reason: 'no further reading');
      expect(find.text(SnakesStrings.partnersRoll(en, 'Ama')), findsOneWidget);
      expect(find.byType(GameWaitingMark), findsOneWidget);
      expect(die(), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      expect(gateway.count('getState'), reads, reason: 'nothing read');
      expect(marks(tester), 0, reason: 'nothing marked');
      expect(count('roll'), 1, reason: 'no second roll event');
      expect(count('step'), 3, reason: 'no second walk');
      expect(boardOf(tester).mine, 3);
      expect(find.text(sentence(3, 3)), findsOneWidget);
    });

    testWidgets('a re-read that brings no new roll restarts nothing', (
      tester,
    ) async {
      await pumpGame(tester, game: myTurn, reduceMotion: false);
      // The replay of Ama's roll, then the die.
      expect(dieTile(tester).look, SnakesDieLook.ready);
      said.clear();

      await fireLanded(tester);
      await tester.pumpAndSettle();
      expect(said, isEmpty, reason: 'no move, no sound');
      expect(moving(tester), isNull);
      expect(find.text(sentence(5, 5, who: 'Ama')), findsOneWidget);
      expect(boardOf(tester).theirs, 5);
      expect(dieTile(tester).look, SnakesDieLook.ready);
    });

    testWidgets('the partner rolling while I watch: their token walks, the '
        'sentence says what they rolled, then Your roll and a live die', (
      tester,
    ) async {
      final open = Completer<void>();
      await pumpGame(
        tester,
        game: theirTurn,
        reduceMotion: false,
        holdOpening: open,
      );
      await openHeld(tester, open);
      expect(find.text(SnakesStrings.partnersRoll(en, 'Ama')), findsOneWidget);

      partnerRolls(3);
      await fireLanded(tester);
      await tester.pump(const Duration(milliseconds: 100));
      expect(moving(tester)?.mine, isFalse, reason: 'their token walks');
      expect(find.text(sentence(3, 3, who: 'Ama')), findsOneWidget);
      await squareBySquare(tester, const Duration(milliseconds: 700));
      await tester.pump();

      expect(said, ['roll', 'step', 'step', 'step', 'turn']);
      expect(boardOf(tester).theirs, 3);
      expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);
      expect(dieTile(tester).look, SnakesDieLook.ready);
    });

    testWidgets('the partner rolling while my own walk plays: mine finishes, '
        'then theirs plays', (tester) async {
      gateway.dice.add(6);
      await pumpGame(tester, game: fresh, reduceMotion: false);

      await tapDie(tester);
      await tester.pump(const Duration(milliseconds: 700));
      expect(moving(tester)?.mine, isTrue);
      partnerRolls(3);
      await fireLanded(tester);
      expect(moving(tester)?.mine, isTrue, reason: 'mine plays on');

      var theirsSeen = false;
      await frames(tester, 170, () {
        if (moving(tester)?.mine == false) theirsSeen = true;
      });
      expect(theirsSeen, isTrue);
      expect(said, [
        'tap',
        'roll',
        ...List.filled(6, 'step'),
        'roll',
        'step',
        'step',
        'step',
        'turn',
      ]);
      expect(boardOf(tester).mine, 6);
      expect(boardOf(tester).theirs, 3);
      expect(find.text(sentence(3, 3, who: 'Ama')), findsOneWidget);
      expect(dieTile(tester).look, SnakesDieLook.ready);
    });

    testWidgets('a third roll arriving during a replay: only the newest is '
        'played next, from where its token stood', (tester) async {
      final open = Completer<void>();
      await pumpGame(
        tester,
        game: myTurn,
        reduceMotion: false,
        holdOpening: open,
      );
      await openHeld(tester, open);
      await tester.pump(const Duration(milliseconds: 100));
      expect(moving(tester)?.mine, isFalse, reason: 'the replay plays');

      // From another phone I roll 3 (3 to 6); then Ama rolls 1 (5 to 6).
      gateway.game = gateway.game!.rolled(snakesMe, 3, gateway.now);
      partnerRolls(1);
      await fireLanded(tester);
      expect(moving(tester)?.mine, isFalse, reason: 'the replay plays on');

      // The first frame of the next move: Ama's token on its way to 6.
      int? fromOfNext;
      int? mineWhenItSetOff;
      await frames(tester, 150, () {
        final token = moving(tester);
        if (token != null && token.motion.to == 6 && fromOfNext == null) {
          fromOfNext = token.motion.from;
          mineWhenItSetOff = boardOf(tester).mine;
        }
      });

      expect(count('roll'), 2, reason: 'the replay and the newest only');
      expect(fromOfNext, 5, reason: 'from where Ama\'s token stood');
      expect(mineWhenItSetOff, 6, reason: 'my roll jumped to its end');
      expect(boardOf(tester).theirs, 6);
      expect(find.text(sentence(1, 6, who: 'Ama')), findsOneWidget);
    });
  });

  group('the board lands (owner 2026-12-14)', () {
    SnakesBoardFrame frameOf(WidgetTester tester) =>
        tester.widget<SnakesBoardFrame>(find.byType(SnakesBoardFrame));

    testWidgets('opening the game runs the landing once, on the board and '
        'its frame together, and it ends', (tester) async {
      final open = Completer<void>();
      await pumpGame(
        tester,
        game: fresh,
        reduceMotion: false,
        holdOpening: open,
      );
      await openHeld(tester, open, landing: true);
      final intro = boardOf(tester).intro!;
      expect(identical(frameOf(tester).intro, intro), isTrue);
      expect(intro.value, lessThan(1));
      expect(intro.status, AnimationStatus.forward);
      await tester.pump();
      await tester.pump(SnakesBoardIntro.length + const Duration(milliseconds: 1));
      expect(intro.value, 1);
      expect(intro.status, AnimationStatus.completed);
    });

    testWidgets('under reduce motion the board is simply there', (
      tester,
    ) async {
      await pumpGame(tester, game: fresh);
      expect(boardOf(tester).intro!.value, 1);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('the partner\'s last move waits for the board to land, then '
        'is replayed', (tester) async {
      final open = Completer<void>();
      await pumpGame(
        tester,
        game: myTurn,
        reduceMotion: false,
        holdOpening: open,
      );
      await openHeld(tester, open, landing: true);
      // Landing: Ama's token waits where it set off; nothing sounds.
      expect(boardOf(tester).intro!.value, lessThan(1));
      expect(boardOf(tester).theirs, 0);
      expect(moving(tester), isNull);
      await tester.pump();
      await tester.pump(
        SnakesBoardIntro.length - const Duration(milliseconds: 200),
      );
      expect(moving(tester), isNull);
      expect(said, isEmpty);
      expect(dieTile(tester).look, isNot(SnakesDieLook.ready));

      // Landed: the replay begins, from where the token was.
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump();
      expect(boardOf(tester).intro!.value, 1);
      expect(moving(tester)?.motion.from, 0);
      await tester.pumpAndSettle();
      expect(said, ['roll', ...List.filled(5, 'step')]);
      expect(boardOf(tester).theirs, 5);
    });

    testWidgets('a tap on the board skips the landing: the replay starts at '
        'once', (tester) async {
      final open = Completer<void>();
      await pumpGame(
        tester,
        game: myTurn,
        reduceMotion: false,
        holdOpening: open,
      );
      await openHeld(tester, open, landing: true);
      await tester.pump(const Duration(milliseconds: 300));
      expect(boardOf(tester).intro!.value, lessThan(1));

      await tester.tap(find.byType(SnakesTileBoard));
      await tester.pump();
      expect(boardOf(tester).intro!.value, 1);
      expect(moving(tester)?.motion.from, 0, reason: 'the replay, begun');
      await tester.pumpAndSettle();
      expect(boardOf(tester).theirs, 5);
    });

    testWidgets('rolling while the board lands ends the landing: no token '
        'ever walks a board still arriving', (tester) async {
      gateway.dice.add(3);
      final open = Completer<void>();
      await pumpGame(
        tester,
        game: fresh,
        reduceMotion: false,
        holdOpening: open,
      );
      await openHeld(tester, open, landing: true);
      await tester.pump(const Duration(milliseconds: 100));
      expect(boardOf(tester).intro!.value, lessThan(1));
      await tapDie(tester);
      expect(boardOf(tester).intro!.value, 1);
      expect(gateway.calls, ['getState', 'rollDie']);
      // The roll plays as any other: the tumble, then the walk.
      await tester.pump(const Duration(milliseconds: 650));
      await squareBySquare(tester, const Duration(milliseconds: 700));
      await tester.pump();
      expect(boardOf(tester).mine, 3);
    });
  });

  group('opening', () {
    testWidgets('opened on my roll: the partner\'s last move is replayed once, '
        'from where their token was', (tester) async {
      final open = Completer<void>();
      await pumpGame(
        tester,
        game: myTurn,
        reduceMotion: false,
        holdOpening: open,
      );
      await openHeld(tester, open);

      // Frame one (the board has landed): Ama's token where it set off,
      // never at its end.
      expect(boardOf(tester).theirs, 0);
      expect(moving(tester)?.motion.from, 0);
      expect(boardOf(tester).mine, 3);
      await tester.pumpAndSettle();
      // No "your turn" after the replay on opening: the die says it.
      expect(said, ['roll', ...List.filled(5, 'step')]);
      expect(boardOf(tester).theirs, 5);

      said.clear();
      await fireLanded(tester);
      await tester.pumpAndSettle();
      expect(said, isEmpty, reason: 'once');
    });

    testWidgets('opening a game after the partner rolled replays their move '
        'and does not sound your turn', (tester) async {
      // The control, a roll while the board is open, sounding "your turn"
      // once: 'the partner rolling while I watch: ...' above.
      final open = Completer<void>();
      await pumpGame(
        tester,
        game: myTurn,
        reduceMotion: false,
        holdOpening: open,
      );
      await openHeld(tester, open);
      expect(moving(tester)?.mine, isFalse, reason: 'their move replays');
      await tester.pumpAndSettle();

      expect(count('roll'), 1, reason: 'the replay played');
      expect(count('step'), 5);
      expect(count('turn'), 0);
      expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);
      expect(dieTile(tester).look, SnakesDieLook.ready);

      // And under reduce motion, where the replay ends before it returns.
      await tester.pumpWidget(const SizedBox());
      said.clear();
      await pumpGame(tester, game: myTurn);
      expect(count('roll'), 1, reason: 'the replay played');
      expect(count('turn'), 0);
      expect(dieTile(tester).look, SnakesDieLook.ready);
    });

    testWidgets('opened again in the same app run: not replayed; the sentence '
        'still says it', (tester) async {
      await pumpGame(tester, game: myTurn, fromAPage: true);
      expect(count('roll'), 1, reason: 'the replay, at its end at once');
      said.clear();

      await reopen(tester);
      expect(boardOf(tester).theirs, 5, reason: 'from the first frame');
      await tester.pumpAndSettle();
      expect(said, isEmpty);
      expect(find.text(sentence(5, 5, who: 'Ama')), findsOneWidget);
    });

    testWidgets('left mid-replay and opened again: not replayed', (
      tester,
    ) async {
      final open = Completer<void>();
      await pumpGame(
        tester,
        game: myTurn,
        reduceMotion: false,
        fromAPage: true,
        holdOpening: open,
      );
      await openHeld(tester, open);
      await tester.pump(const Duration(milliseconds: 100));
      expect(moving(tester)?.mine, isFalse, reason: 'mid-replay');

      await reopen(tester);
      said.clear();
      expect(boardOf(tester).theirs, 5);
      expect(moving(tester), isNull);
      await tester.pumpAndSettle();
      expect(said, isEmpty);
      expect(find.text(sentence(5, 5, who: 'Ama')), findsOneWidget);
    });

    testWidgets('opened on their roll: my own last roll is not replayed, and '
        'its sentence stands', (tester) async {
      final open = Completer<void>();
      await pumpGame(
        tester,
        game: theirTurn,
        reduceMotion: false,
        holdOpening: open,
      );
      await openHeld(tester, open);

      expect(boardOf(tester).mine, 3);
      expect(moving(tester), isNull);
      await tester.pump(const Duration(seconds: 1));
      expect(said, isEmpty);
      expect(find.text(sentence(3, 3)), findsOneWidget);
    });

    testWidgets('a second account on the same phone watches the first '
        'account\'s last move', (tester) async {
      await pumpGame(tester, game: theirTurn, fromAPage: true);
      expect(said, isEmpty, reason: 'my own roll: not replayed');
      expect(find.text('You: 3'), findsOneWidget);

      gateway.signedIn = snakesPartner;
      await reopen(tester);
      await tester.pumpAndSettle();

      // Played, not jumped: under reduce motion at its end at once. A
      // replay on opening says no "your turn".
      expect(said, ['roll']);
      expect(find.text('You: start'), findsOneWidget);
      expect(partnerAt('Kofi', 3), findsOneWidget);
      expect(find.text(sentence(3, 3, who: 'Kofi')), findsOneWidget);
      expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);
    });
  });

  group('touch', () {
    testWidgets('a tap ends a replay and does not roll; the next tap rolls', (
      tester,
    ) async {
      final open = Completer<void>();
      await pumpGame(
        tester,
        game: myTurn,
        reduceMotion: false,
        holdOpening: open,
      );
      await openHeld(tester, open);
      await tester.pump(const Duration(milliseconds: 100));
      expect(moving(tester)?.mine, isFalse, reason: 'mid-replay');
      expect(dieTile(tester).look, SnakesDieLook.resting);

      // On the die itself.
      await tester.tap(die());
      await tester.pump();
      expect(moving(tester), isNull);
      expect(boardOf(tester).theirs, 5);
      expect(gateway.calls, isNot(contains('rollDie')));
      expect(dieTile(tester).look, SnakesDieLook.ready);

      gateway.dice.add(1);
      await tapDie(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(gateway.count('rollDie'), 1);
    });

    testWidgets('a tap during my own walk does nothing', (tester) async {
      gateway.dice.add(6);
      await pumpGame(tester, game: fresh, reduceMotion: false);

      await tapDie(tester);
      await tester.pump(const Duration(milliseconds: 700));
      final before = moving(tester);
      expect(before?.mine, isTrue);
      await tester.tap(find.byType(SnakesTileBoard));
      await tester.pump();
      await tester.tap(die());
      await tester.pump();
      expect(moving(tester), isNotNull, reason: 'still walking');
      await squareBySquare(tester, const Duration(milliseconds: 1400));
      expect(count('step'), 6);
      expect(gateway.count('rollDie'), 1);
    });

    testWidgets('under reduce motion a move is at its end at once and the '
        'sentence says what happened', (tester) async {
      await pumpGame(tester, game: theirTurn);

      // Ama rolls 2 from the start: the ladder from 2 to 38.
      partnerRolls(2);
      await fireLanded(tester);
      await tester.pumpAndSettle();

      expect(boardOf(tester).theirs, 38);
      expect(moving(tester), isNull);
      expect(find.text('Ama rolled 2 and climbed to 38.'), findsOneWidget);
      expect(said, ['roll', 'climb', 'turn']);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a move is announced once, the turn once, and the steps of a '
        'walk not at all', (tester) async {
      final open = Completer<void>();
      await pumpGame(
        tester,
        game: theirTurn,
        reduceMotion: false,
        holdOpening: open,
      );
      final handle = tester.ensureSemantics();
      await openHeld(tester, open);
      await tester.pump();
      var before = liveLabels(tester).toSet();
      final announced = <String>[];

      partnerRolls(3);
      await fireLanded(tester);
      void record() {
        final now = liveLabels(tester).toSet();
        announced.addAll(now.difference(before));
        before = now;
      }

      record();
      await frames(tester, 60, record);

      expect(announced, [sentence(3, 3, who: 'Ama'), SnakesStrings.yourRoll(en)]);
      handle.dispose();
    });

    testWidgets('the board\'s label changes when a token arrives, not when it '
        'sets off', (tester) async {
      final open = Completer<void>();
      await pumpGame(
        tester,
        game: theirTurn,
        reduceMotion: false,
        holdOpening: open,
      );
      await openHeld(tester, open);
      const atStart =
          'Board of 100 squares. You are on square 3. Ama is at the start.';
      expect(boardOf(tester).label, atStart);

      partnerRolls(3);
      await fireLanded(tester);
      await tester.pump(const Duration(milliseconds: 100));
      expect(moving(tester), isNotNull, reason: 'on its way');
      expect(boardOf(tester).label, atStart);

      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(moving(tester), isNull);
      expect(
        boardOf(tester).label,
        'Board of 100 squares. You are on square 3. Ama is on square 3.',
      );
    });
  });

  group('the ending', () {
    /// I am on 97 and it is my roll: a 3 reaches 100.
    const nearHome = SnakesFacts(positionA: 40, positionB: 97, currentRound: 9);

    testWidgets('the winning roll: the walk reaches 100, the burst plays, and '
        'the ending is reported once after the beat', (tester) async {
      gateway.dice.add(3);
      await pumpGame(tester, game: nearHome, reduceMotion: false);

      await tapDie(tester);
      // The tumble's 600 ms, then three squares of 220 ms.
      await tester.pump(const Duration(milliseconds: 700));
      expect(moving(tester), isNotNull);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(moving(tester), isNull);
      expect(boardOf(tester).mine, 100);
      final burst = tester.widget<GameBurst>(find.byType(GameBurst));
      expect(burst.count, 1);
      expect(burst.color, SnakesColors.partner);
      expect(boardOf(tester).burstAt, 100);
      expect(find.text('You rolled 3 and reached 100.'), findsOneWidget);
      expect(endings, 0);

      // A re-read of the finished game during the beat.
      await fireLanded(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(endings, 0, reason: 'not before the beat');
      await tester.pump(const Duration(milliseconds: 500));
      expect(endings, 1);
      await fireLanded(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(endings, 1, reason: 'once');
    });

    testWidgets('opened on a game already over with nothing to show: the '
        'ending is reported after the first frame', (tester) async {
      final open = Completer<void>();
      await pumpGame(tester, game: nearHome.after([3]), holdOpening: open);
      expect(endings, 0);
      await openHeld(tester, open);
      expect(endings, 1);
      expect(boardOf(tester).mine, 100);
      expect(said, isEmpty, reason: 'my own last roll: not replayed');

      await fireLanded(tester);
      await tester.pumpAndSettle();
      expect(endings, 1);
    });
  });

  group('the board stays', () {
    testWidgets('the board does not close itself after a roll, and a stray '
        'tap closes nothing', (tester) async {
      gateway.dice.add(3);
      await pumpGame(tester, game: fresh, fromAPage: true);

      await tapDie(tester);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 10));
      expect(find.byType(SnakesPlayScreen), findsOneWidget);
      expect(find.text(snakesHostOpener), findsNothing);

      await tester.tap(find.byType(SnakesTileBoard));
      await tester.pumpAndSettle();
      expect(find.byType(SnakesPlayScreen), findsOneWidget);
      expect(find.text(snakesHostOpener), findsNothing);
    });

    testWidgets('while leaving nothing takes a touch and a working sign '
        'shows; a leave that failed is said in the line', (tester) async {
      await pumpGame(tester, game: myTurn);
      expect(dieTile(tester).look, SnakesDieLook.ready, reason: 'control');
      final handle = tester.ensureSemantics();

      leaving = true;
      turnKnobs();
      await tester.pump();
      expect(dieTile(tester).look, SnakesDieLook.resting);
      expect(dieTile(tester).onRoll, isNull);
      expect(find.byType(GameWriteStatus), findsOneWidget);
      expect(find.bySemanticsLabel(GameStrings.working), findsOneWidget);
      expect(find.text(SnakesStrings.yourRoll(en)), findsNothing);
      await tester.tap(die());
      await tester.pump();
      expect(gateway.count('rollDie'), 0);

      leaving = false;
      leaveFailed = true;
      turnKnobs();
      await tester.pump();
      expect(find.text(GameStrings.notThrough), findsOneWidget);
      expect(dieTile(tester).look, SnakesDieLook.ready);
      handle.dispose();

      // A replay in play while leaving: a tap neither ends it nor rolls.
      await tester.pumpWidget(const SizedBox());
      live = ControlledLive();
      leaving = true;
      leaveFailed = false;
      final open = Completer<void>();
      await pumpGame(
        tester,
        game: myTurn,
        reduceMotion: false,
        holdOpening: open,
      );
      await openHeld(tester, open);
      await tester.pump(const Duration(milliseconds: 100));
      expect(moving(tester)?.mine, isFalse, reason: 'mid-replay');
      await tester.tap(find.byType(SnakesTileBoard));
      await tester.pump();
      await tester.tap(die());
      await tester.pump();
      expect(moving(tester), isNotNull, reason: 'the replay plays on');
      await squareBySquare(tester, const Duration(seconds: 1));
      expect(moving(tester), isNull);
      expect(count('step'), 5, reason: 'played to its end, not cut short');
      expect(gateway.count('rollDie'), 0);
    });

    testWidgets('drawn anew over a leave that failed, the line is said until '
        'a move begins', (tester) async {
      leaveFailed = true;
      await pumpGame(tester, game: theirTurn);
      // Control: said from the first frame.
      expect(find.text(GameStrings.notThrough), findsOneWidget);
      expect(find.text(sentence(3, 3)), findsNothing);

      // A rebuild with nothing new keeps it.
      turnKnobs();
      await tester.pump();
      expect(find.text(GameStrings.notThrough), findsOneWidget);

      partnerRolls(4);
      await fireLanded(tester);
      await tester.pumpAndSettle();
      expect(boardOf(tester).theirs, 14);
      expect(find.textContaining('Ama rolled 4'), findsOneWidget);
      expect(find.text(GameStrings.notThrough), findsNothing);
    });

    testWidgets('a game that cannot move: the line says so, and End this game '
        'calls the router', (tester) async {
      // A game with no board: every roll is refused NOT_FOUND.
      await pumpGame(tester, game: const SnakesFacts(boardVersion: null));

      await tapDie(tester);
      await tester.pumpAndSettle();

      expect(find.text(SnakesStrings.notSetUp(en)), findsOneWidget);
      expect(die(), findsNothing);
      final end = find.widgetWithText(
        GameSecondaryButton,
        SnakesStrings.endThisGame(en),
      );
      expect(end, findsOneWidget);
      await tester.tap(end);
      await tester.pump();
      expect(leaves, 1);

      leaving = true;
      turnKnobs();
      await tester.pump();
      expect(tester.widget<GameSecondaryButton>(end).onTap, isNull);
    });
  });

  group('removed', () {
    testWidgets('removed mid-roll: nothing throws, and the reply still reaches '
        'the read', (tester) async {
      final reply = Completer<void>();
      gateway.dice.add(3);
      gateway.holdNext('rollDie', reply);
      await pumpGame(tester, game: fresh);

      await tapDie(tester);
      expect(gateway.count('rollDie'), 1, reason: 'mid-roll');
      shown = false;
      turnKnobs();
      await tester.pump();
      expect(find.byType(SnakesPlayScreen), findsNothing);

      reply.complete();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final read = snakesHostContainer(
        tester,
      ).read(snakesReadingProvider('s1'));
      expect(read.value!.session!.turns.single.dieRoll, 3);
      expect(gateway.count('getState'), 1, reason: 'folded, not re-read');
    });

    testWidgets('removed mid-walk: nothing throws', (tester) async {
      gateway.dice.add(6);
      await pumpGame(tester, game: fresh, reduceMotion: false);

      await tapDie(tester);
      await tester.pump(const Duration(milliseconds: 700));
      expect(moving(tester), isNotNull, reason: 'mid-walk');
      shown = false;
      turnKnobs();
      await tester.pump();
      expect(find.byType(SnakesPlayScreen), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('removed mid-replay, and during the ending\'s beat: nothing '
        'throws, and the ending is not reported', (tester) async {
      final open = Completer<void>();
      await pumpGame(
        tester,
        game: myTurn,
        reduceMotion: false,
        holdOpening: open,
      );
      await openHeld(tester, open);
      await tester.pump(const Duration(milliseconds: 100));
      expect(moving(tester)?.mine, isFalse, reason: 'mid-replay');
      shown = false;
      turnKnobs();
      await tester.pump();
      expect(find.byType(SnakesPlayScreen), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);

      // The beat: Ama's winning roll, replayed on opening.
      await tester.pumpWidget(const SizedBox());
      live = ControlledLive();
      shown = true;
      said.clear();
      final again = Completer<void>();
      await pumpGame(
        tester,
        game: const SnakesFacts(
          positionA: 97,
          positionB: 40,
          currentTurn: snakesPartner,
          currentRound: 9,
        ).after([3]),
        reduceMotion: false,
        holdOpening: again,
      );
      await openHeld(tester, again);
      await squareBySquare(tester, const Duration(milliseconds: 700));
      await tester.pump();
      expect(moving(tester), isNull, reason: 'the move is over');
      expect(said, ['roll', 'step', 'step', 'step']);
      expect(endings, 0, reason: 'the beat');
      shown = false;
      turnKnobs();
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      expect(endings, 0);
    });
  });

  group('the tutorial', () {
    Rect ring(WidgetTester tester) =>
        tester.getRect(find.byKey(const ValueKey('game-coach-ring')));

    testWidgets('the tutorial shows over the board the first time the die is '
        'mine, pointing at the die and the board', (tester) async {
      await pumpGame(tester, game: fresh, coachSeen: false);

      expect(find.text(SnakesStrings.coach(en)[0]), findsOneWidget);
      expect(ring(tester).contains(tester.getCenter(die())), isTrue);
      expect(
        ring(tester).inflate(1).contains(tester.getRect(die()).topLeft),
        isTrue,
      );

      await tester.tap(find.text(GameStrings.next));
      await tester.pumpAndSettle();
      expect(find.text(SnakesStrings.coach(en)[1]), findsOneWidget);
      final board = tester.getRect(find.byType(SnakesTileBoard));
      expect(ring(tester).inflate(1).contains(board.topLeft), isTrue);
      expect(ring(tester).inflate(1).contains(board.bottomRight), isTrue);

      await tester.tap(find.text(GameStrings.next));
      await tester.pumpAndSettle();
      expect(find.text(SnakesStrings.coach(en)[2]), findsOneWidget);
    });

    testWidgets('on the partner\'s roll the tutorial waits', (tester) async {
      await pumpGame(tester, game: theirTurn, coachSeen: false);
      expect(find.text(SnakesStrings.coach(en)[0]), findsNothing);

      // The control: when the die is mine, it shows.
      partnerRolls(1);
      await fireLanded(tester);
      await tester.pumpAndSettle();
      expect(find.text(SnakesStrings.coach(en)[0]), findsOneWidget);
    });

    testWidgets('tapping the die marks the tutorial seen', (tester) async {
      gateway.dice.add(3);
      await pumpGame(tester, game: fresh, coachSeen: false);
      expect(find.text(SnakesStrings.coach(en)[0]), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(GameCoachStore.key('snakes_and_ladders')), isNull);

      await tapDie(tester);
      await tester.pumpAndSettle();
      expect(prefs.getBool(GameCoachStore.key('snakes_and_ladders')), isTrue);
      expect(find.text(SnakesStrings.coach(en)[0]), findsNothing);
      expect(find.text(SnakesStrings.coach(en)[1]), findsNothing);
    });

    testWidgets('the tutorial does not remount the board', (tester) async {
      await pumpGame(tester, game: theirTurn, coachSeen: false);
      final before = tester.state(find.byType(SnakesTileBoard));

      partnerRolls(1);
      await fireLanded(tester);
      await tester.pumpAndSettle();
      expect(find.text(SnakesStrings.coach(en)[0]), findsOneWidget);
      expect(
        identical(tester.state(find.byType(SnakesTileBoard)), before),
        isTrue,
      );
    });
  });

  group('a small phone', () {
    testWidgets('at 320 by 568 and 1.3 times the text, a long name gives way '
        'and the square stays whole', (tester) async {
      const small = Size(320, 568);
      const name = 'Bartholomew-James';
      expect(fitThemes, isNotEmpty);
      for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
        for (final game in [
          fresh,
          const SnakesFacts(positionA: 50, positionB: 34, currentRound: 9),
        ]) {
          await tester.pumpWidget(const SizedBox());
          live = ControlledLive();
          gateway = FakeSnakesGateway(game: game);
          await pumpGame(
            tester,
            name: name,
            size: small,
            theme: theme,
            textScale: 1.3,
          );
          final square = boardOf(tester).theirs;
          final why = 'square $square${fitThemeSuffix(themeName, theme)}';
          expect(tester.takeException(), isNull, reason: why);
          final text = find.text(SnakesStrings.readoutPartnerSquare(en, square));
          expect(text, findsOneWidget, reason: why);
          expect(
            tester.renderObject<RenderParagraph>(text).didExceedMaxLines,
            isFalse,
            reason: why,
          );
          final rect = tester.getRect(text);
          expect(rect.left, greaterThanOrEqualTo(0), reason: why);
          expect(rect.right, lessThanOrEqualTo(small.width), reason: why);
          gateway.verifyAllUsed();
        }
      }
    });

    testWidgets('at 320 by 568 the positions stay on one line and the board '
        'keeps its side, from the start to 100', (tester) async {
      const small = Size(320, 568);
      const name = 'Bartholomew-James';
      // Each state: the game, and whether a roll is tried (and fails) there.
      final states = <String, (SnakesFacts, bool)>{
        'start/start': (fresh, true),
        '34/50': (
          const SnakesFacts(positionA: 50, positionB: 34, currentRound: 9),
          true,
        ),
        '99/97, exactly 1': (
          const SnakesFacts(positionA: 97, positionB: 99, currentRound: 9),
          true,
        ),
        'their roll, 34/50': (
          const SnakesFacts(
            positionA: 50,
            positionB: 34,
            currentRound: 9,
            currentTurn: snakesPartner,
          ),
          false,
        ),
        // 100 cannot rest mid-game: the game I finished, 100/99.
        '100/99, over': (
          const SnakesFacts(
            positionA: 99,
            positionB: 97,
            currentRound: 9,
          ).after([3]),
          false,
        ),
      };
      expect(fitThemes, isNotEmpty);
      for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
        final sides = <String, double>{};
        for (final MapEntry(key: state, value: (game, rolls))
            in states.entries) {
          await tester.pumpWidget(const SizedBox());
          live = ControlledLive();
          gateway = FakeSnakesGateway(game: game);
          if (rolls) gateway.failNext('rollDie', snakesRefusal('SERVER_ERROR'));
          await pumpGame(tester, name: name, size: small, theme: theme);
          if (rolls) {
            await tapDie(tester);
            await tester.pumpAndSettle();
          }
          final why = '$state${fitThemeSuffix(themeName, theme)}';
          expect(tester.takeException(), isNull, reason: why);
          final screen = Offset.zero & small;

          // One line: the two readouts side by side, each one line high.
          final square = boardOf(tester).theirs;
          final you = find.textContaining('You: ');
          final theirName = find.text(SnakesStrings.readoutPartnerName(en, name));
          final theirSquare = find.text(
            SnakesStrings.readoutPartnerSquare(en, square),
          );
          expect(you, findsOneWidget, reason: why);
          expect(theirName, findsOneWidget, reason: why);
          expect(theirSquare, findsOneWidget, reason: why);
          final youRect = tester.getRect(you);
          final nameRect = tester.getRect(theirName);
          final squareRect = tester.getRect(theirSquare);
          for (final rect in [nameRect, squareRect]) {
            expect(rect.top, moreOrLessEquals(youRect.top), reason: why);
            expect(rect.height, moreOrLessEquals(youRect.height), reason: why);
          }
          expect(nameRect.left, greaterThan(youRect.right), reason: why);
          expect(
            squareRect.left,
            greaterThanOrEqualTo(nameRect.right - 0.5),
            reason: why,
          );
          expect(squareRect.right, lessThanOrEqualTo(small.width), reason: why);
          // What is painted: "You" and the square are never cut; the name
          // is the one that gives way (at the start, it must).
          bool cut(Finder text) =>
              tester.renderObject<RenderParagraph>(text).didExceedMaxLines;
          expect(cut(you), isFalse, reason: why);
          expect(cut(theirSquare), isFalse, reason: why);
          if (state == 'start/start') {
            expect(cut(theirName), isTrue, reason: '$why: the name is cut');
          }
          // The node says the whole of it, once.
          final semantics = tester.ensureSemantics();
          expect(
            tester.getSemantics(partnerAt(name, square)).label,
            '${SnakesStrings.tokenPartner(en, name)}\n'
            '${SnakesStrings.readoutPartner(en, name, square)}',
            reason: why,
          );
          semantics.dispose();

          final board = tester.getRect(find.byType(SnakesTileBoard));
          expect(board.width, greaterThanOrEqualTo(280), reason: why);
          expect(board.top, greaterThanOrEqualTo(0), reason: why);
          sides[state] = board.width;
          if (rolls) {
            for (final finder in [find.text(SnakesStrings.rollFailed(en)), die()]) {
              expect(finder, findsOneWidget, reason: why);
              final rect = tester.getRect(finder);
              expect(screen.contains(rect.topLeft), isTrue, reason: why);
              expect(
                screen.inflate(0.5).contains(rect.bottomRight),
                isTrue,
                reason: why,
              );
            }
          }
          gateway.verifyAllUsed();
        }
        expect(sides, hasLength(states.length));
        expect(
          sides.values.toSet(),
          hasLength(1),
          reason: 'the board keeps its side$sides',
        );
      }
    });

    testWidgets('at 320 by 568 the board is whole and at least 280 wide, the '
        'die is on screen, and a failure line is too', (tester) async {
      const small = Size(320, 568);
      expect(fitThemes, isNotEmpty);
      for (final MapEntry(key: name, value: theme) in fitThemes.entries) {
        await tester.pumpWidget(const SizedBox());
        live = ControlledLive();
        gateway = FakeSnakesGateway(game: myTurn);
        gateway.failNext('rollDie', snakesRefusal('SERVER_ERROR'));
        await pumpGame(
          tester,
          name: 'Bartholomew-James',
          size: small,
          theme: theme,
        );
        await tapDie(tester);
        await tester.pumpAndSettle();

        final why = fitThemeSuffix(name, theme);
        expect(tester.takeException(), isNull, reason: why);
        final screen = Offset.zero & small;
        final board = tester.getRect(find.byType(SnakesTileBoard));
        expect(board.width, greaterThanOrEqualTo(280), reason: why);
        expect(board.left, greaterThanOrEqualTo(0), reason: why);
        expect(board.right, lessThanOrEqualTo(small.width), reason: why);
        expect(board.top, greaterThanOrEqualTo(0), reason: why);
        for (final finder in [
          find.text(SnakesStrings.rollFailed(en)),
          die(),
          find.text(SnakesStrings.readoutPartnerSquare(en, 5)),
        ]) {
          expect(finder, findsOneWidget, reason: why);
          final rect = tester.getRect(finder);
          expect(screen.contains(rect.topLeft), isTrue, reason: why);
          expect(
            screen.inflate(0.5).contains(rect.bottomRight),
            isTrue,
            reason: why,
          );
        }
        expect(
          tester.getRect(find.text(SnakesStrings.rollFailed(en))).top,
          greaterThan(board.bottom),
          reason: why,
        );
        gateway.verifyAllUsed();
      }
    });
  });
}
