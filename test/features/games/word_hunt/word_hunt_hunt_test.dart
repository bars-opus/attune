import 'dart:async';
import 'dart:io';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:clock/clock.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_hunt_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_clock.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_tile_board.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:attune/features/games/word_hunt/word_hunt_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/fit.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/ink_where_it_sits.dart';
import 'support/word_hunt_fakes.dart';
import 'support/word_hunt_host.dart';
import '../support/en.dart';

/// Word Hunt's hunt: the word, the clock (from the server's start, ticking
/// on its own), the board staying live through every guess (one in flight,
/// one held), the guess's replies under the write gate, the deadline, Stop
/// looking, and how it fits.
///
/// The display clock runs on the test's own clock (the binding's fake
/// time), handed to the stamp, so a pump of a second moves it a second.
void main() {
  setUpAll(loadGameTestFonts);

  /// Started 30 s before the server answered.
  const hunting = WordHuntFacts(started: true);
  const waitingStep = 'step:waiting';
  const resultStep = 'step:result';
  const gone = 'the hunt has gone';

  List<WordHuntCell> line(int row, int col, int dRow, int dCol, int n) => [
    for (var i = 0; i < n; i++) WordHuntCell(row + dRow * i, col + dCol * i),
  ];

  // Straight lines of the word's length that are not the word.
  final missA = line(5, 0, 0, 1, 5);
  final missB = line(7, 0, 0, 1, 5);
  final missC = line(9, 0, 0, 1, 5);

  late FakeWordHuntGateway gateway;
  late ControlledLive live;
  late int stops;

  /// What the router hands the hunt: whether it is drawn at all, a stop
  /// under way, a stop that failed.
  late ValueNotifier<({bool shown, bool stopping, bool stopFailed})> router;

  setUp(() {
    gateway = FakeWordHuntGateway(hunt: hunting);
    live = ControlledLive();
    stops = 0;
    router = ValueNotifier((shown: true, stopping: false, stopFailed: false));
  });
  tearDown(() => gateway.verifyAllUsed());

  /// The hunt as the router will draw it; any other step, its name.
  Widget step(WordHuntReading reading) {
    if (wordHuntStepFor(reading.session) != WordHuntStepKind.hunt) {
      return wordHuntStepsSoFar(reading);
    }
    return ValueListenableBuilder(
      valueListenable: router,
      builder:
          (context, value, _) =>
              value.shown
                  ? WordHuntHuntScreen(
                    reading: reading,
                    onStopLooking: () => stops++,
                    stopping: value.stopping,
                    stopFailed: value.stopFailed,
                  )
                  : const Scaffold(body: Center(child: Text(gone))),
    );
  }

  Future<void> pump(
    WidgetTester tester, {
    WordHuntFacts hunt = hunting,
    Size size = phone,
    double textScale = 1,
    ThemeData? theme,
    bool reduceMotion = true,
    bool fromAPage = false,
    FakeSoundService? sound,
  }) async {
    gateway.hunt = hunt;
    final epoch = tester.binding.clock.now();
    await pumpWordHuntStep(
      tester,
      overrides: wordHuntOverrides(
        gateway: gateway,
        clock: () => tester.binding.clock.now().difference(epoch),
      ),
      live: live,
      step: step,
      size: size,
      textScale: textScale,
      theme: theme,
      reduceMotion: reduceMotion,
      fromAPage: fromAPage,
      sound: sound,
    );
  }

  Finder boardFinder() => find.byType(WordHuntTileBoard);
  WordHuntTileBoard board(WidgetTester tester) =>
      tester.widget<WordHuntTileBoard>(boardFinder());
  void guess(WidgetTester tester, List<WordHuntCell> cells) =>
      board(tester).onGuess!(List<WordHuntCell>.unmodifiable(cells));
  Finder stopButton() =>
      find.widgetWithText(GameSecondaryButton, WordHuntStrings.stopLooking(en));
  GameSecondaryButton stop(WidgetTester tester) =>
      tester.widget<GameSecondaryButton>(stopButton());
  int reads() => gateway.count('getState');
  int submits() => gateway.count('submit');
  List<List<WordHuntCell>?> submitted() => [
    for (final call in gateway.log)
      if (call.name == 'submit') call.cells,
  ];
  int marks(WidgetTester tester) =>
      wordHuntHostContainer(tester).read(gameWriteLandedProvider('s1'));
  void setRouter({bool? shown, bool? stopping, bool? stopFailed}) {
    final now = router.value;
    router.value = (
      shown: shown ?? now.shown,
      stopping: stopping ?? now.stopping,
      stopFailed: stopFailed ?? now.stopFailed,
    );
  }

  Offset centre(WidgetTester tester, WordHuntCell cell) {
    final rect = tester.getRect(boardFinder());
    final p = rect.width / 10;
    return rect.topLeft + Offset((cell.col + 0.5) * p, (cell.row + 0.5) * p);
  }

  /// A finger down on the first cell, through each centre; left down unless
  /// [release].
  Future<TestGesture> drag(
    WidgetTester tester,
    List<WordHuntCell> path, {
    bool release = true,
  }) async {
    expect(path, isNotEmpty);
    var at = centre(tester, path.first);
    final gesture = await tester.startGesture(at);
    await tester.pump();
    for (final cell in path.skip(1)) {
      final to = centre(tester, cell);
      for (var s = 1; s <= 4; s++) {
        await gesture.moveTo(Offset.lerp(at, to, s / 4)!);
        await tester.pump();
      }
      at = to;
    }
    if (release) {
      await gesture.up();
      await tester.pump();
    }
    return gesture;
  }

  /// A reply or a live event that lands with no frame scheduled is drawn
  /// only by a later pump (`pump` draws only a frame already scheduled):
  /// enough pumps, with no time passing, for it to land and be drawn.
  Future<void> turn(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump();
    }
  }

  /// Arms the gateway to refuse the next [n] guesses with [code].
  void refuseGuesses(int n, String code) {
    var left = n;
    gateway.onCall = (name) {
      if (name != 'submit' || left == 0) return;
      left--;
      gateway.failNext('submit', wordHuntRefusal(code));
    };
  }

  List<String> listenToAnnouncements(WidgetTester tester) {
    final said = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        final event = message as Map<Object?, Object?>;
        if (event['type'] == 'announce') {
          said.add(
            (event['data'] as Map<Object?, Object?>)['message'] as String,
          );
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(
            SystemChannels.accessibility,
            null,
          ),
    );
    return said;
  }

  group('what it shows', () {
    testWidgets('the word in the header, the clock, the board and Stop '
        'looking', (tester) async {
      await pump(tester);

      expect(find.text(WordHuntStrings.find(en)), findsOneWidget);
      expect(find.text(wordHuntWord), findsOneWidget);
      expect(find.text(WordHuntStrings.time(en)), findsOneWidget);
      expect(find.text('0:30'), findsOneWidget);
      expect(boardFinder(), findsOneWidget);
      expect(board(tester).grid, wordHuntGrid);
      expect(board(tester).wordLength, wordHuntWord.length);
      expect(board(tester).onGuess, isNotNull);
      expect(stopButton(), findsOneWidget);
      expect(stop(tester).onTap, isNotNull);
      // Nothing under the board yet. The control: a failed guess's line
      // shows there (the failure test).
      expect(find.text(WordHuntStrings.guessFailed(en)), findsNothing);
      expect(find.text(WordHuntStrings.timeUp(en)), findsNothing);
      expect(gateway.calls, ['getState']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the clock starts where the server says it is, and ticks '
        'without rebuilding the board', (tester) async {
      final handle = tester.ensureSemantics();
      // Under reduced motion (the host's default): the clock still ticks.
      await pump(tester);
      expect(find.text(WordHuntStrings.time(en)), findsOneWidget);
      expect(find.text('0:30'), findsOneWidget);
      final before = board(tester);

      await tester.pump(const Duration(seconds: 1));
      expect(find.text('0:31'), findsOneWidget);
      expect(find.text('0:30'), findsNothing);
      // Nothing above the clock was built again: the board is the same
      // widget, and so is the screen.
      expect(identical(board(tester), before), isTrue);

      await tester.pump(const Duration(seconds: 1));
      expect(find.text('0:32'), findsOneWidget);
      expect(identical(board(tester), before), isTrue);

      // Not a live region: a screen reader is not told every second.
      final clock = tester.getSemantics(find.text('0:32'));
      expect(clock.hasFlag(SemanticsFlag.isLiveRegion), isFalse);
      handle.dispose();
    });

    testWidgets('in the last minute it says Time left and counts down', (
      tester,
    ) async {
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 538));
      expect(find.text(WordHuntStrings.time(en)), findsOneWidget);
      expect(find.text('8:58'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      expect(find.text(WordHuntStrings.timeLeft(en)), findsOneWidget);
      expect(find.text(WordHuntStrings.time(en)), findsNothing);
      expect(find.text('1:00'), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      expect(find.text('0:59'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('0:54'), findsOneWidget);
    });
  });

  group('the deadline', () {
    testWidgets('at zero: Time is up, the board takes no drag, and the hunt '
        'is read again', (tester) async {
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 597));
      expect(find.text(WordHuntStrings.timeLeft(en)), findsOneWidget);
      // The control: before zero a drag is handed over (a short one, a
      // miss on the phone).
      await drag(tester, line(0, 0, 0, 1, 2));
      expect(board(tester).misses, 1);
      final stopRect = tester.getRect(stopButton());
      expect(stopButton().hitTestable(), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));

      // The server's ten minutes are up too; the read at zero is held.
      gateway.hunt = hunting.copyWith(secondsSinceStart: 600);
      final reread = Completer<void>();
      gateway.holdNext('getState', reread);
      final before = reads();
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('0:00'), findsOneWidget);
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);
      expect(reads(), before + 1);
      expect(board(tester).onGuess, isNull);
      // Stop looking takes no tap here, and is not drawn as if it did; its
      // room is kept, so nothing moves.
      expect(stop(tester).onTap, isNull);
      expect(stopButton().hitTestable(), findsNothing);
      expect(tester.getRect(stopButton()), stopRect);
      await drag(tester, line(0, 0, 0, 1, 2));
      expect(board(tester).misses, 1);
      expect(submits(), 0);

      // The read answers timed_out: the next step.
      reread.complete();
      await tester.pumpAndSettle();
      expect(find.text(waitingStep), findsOneWidget);
    });

    testWidgets('at zero with no connection it keeps asking, every five '
        'seconds, one read at a time', (tester) async {
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 598));
      final before = reads();
      gateway.failNext('getState', Exception('offline'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);
      expect(reads(), before + 1);

      // Failed, and asked again five seconds later; the screen stays.
      gateway.failNext('getState', Exception('offline'));
      await tester.pump(const Duration(seconds: 4));
      expect(reads(), before + 1);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(reads(), before + 2);
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);

      // A read that hangs: no second ask while it is in flight.
      final hanging = Completer<void>();
      gateway.holdNext('getState', hanging);
      gateway.failNext('getState', Exception('offline'));
      await tester.pump(const Duration(seconds: 5));
      expect(reads(), before + 3);
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 5));
      expect(reads(), before + 3);

      // Once it settles, it is followed by one read, and the asking goes on.
      gateway.failNext('getState', Exception('offline'));
      hanging.complete();
      await turn(tester);
      expect(reads(), before + 4);
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);
      gateway.hunt = hunting.copyWith(secondsSinceStart: 600);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(reads(), before + 5);
      expect(find.text(waitingStep), findsOneWidget);
    });

    testWidgets('a new reading that is not over gives the board back', (
      tester,
    ) async {
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 598));
      // The server's clock is behind the phone's: ten seconds left there.
      gateway.hunt = hunting.copyWith(secondsSinceStart: 590);
      final reread = Completer<void>();
      gateway.holdNext('getState', reread);
      final before = reads();
      await tester.pump(const Duration(seconds: 2));
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);
      expect(board(tester).onGuess, isNull);

      reread.complete();
      await turn(tester);
      expect(reads(), before + 1);
      expect(find.text(WordHuntStrings.timeUp(en)), findsNothing);
      expect(find.text('0:10'), findsOneWidget);
      expect(board(tester).onGuess, isNotNull);
      expect(stop(tester).onTap, isNotNull);

      // No more asking while the clock runs.
      await tester.pump(const Duration(seconds: 6));
      expect(reads(), before + 1);
      // And at the new zero, asked again.
      await tester.pump(const Duration(seconds: 4));
      await tester.pump();
      expect(reads(), before + 2);
    });

    testWidgets('a guess held at zero is dropped: not drawn, never sent', (
      tester,
    ) async {
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 598));
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);
      guess(tester, missA);
      guess(tester, missB);
      await tester.pump();
      expect(board(tester).sent, containsAll(missB));

      gateway.holdNext('getState', Completer<void>());
      await tester.pump(const Duration(seconds: 2));
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);
      expect(board(tester).sent!.any(missB.contains), isFalse);
      expect(board(tester).sent, missA);

      replying.complete();
      await turn(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(submitted(), [missA]);
    });

    testWidgets('a miss whose reply lands after zero is not marked, and '
        'nothing is said over Time is up', (tester) async {
      final said = listenToAnnouncements(tester);
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 598));
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);
      guess(tester, missA);
      await tester.pump();
      gateway.holdNext('getState', Completer<void>());
      await tester.pump(const Duration(seconds: 2));
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);

      replying.complete();
      await turn(tester);
      expect(board(tester).misses, 0);
      expect(board(tester).sent, isNull);
      expect(said, isNot(contains(WordHuntStrings.missAnnounced(en))));
      // The control: before zero a miss is marked (the miss test).
    });

    testWidgets('a find whose reply lands after zero: through the beat the '
        'tiles are green and Time is up is not said', (tester) async {
      await pump(
        tester,
        hunt: hunting.copyWith(secondsSinceStart: 598),
        reduceMotion: false,
      );
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);
      guess(tester, wordHuntPlacement);
      await tester.pump();
      gateway.holdNext('getState', Completer<void>());
      await tester.pump(const Duration(seconds: 2));
      // The control: at zero, before the reply, Time is up shows.
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);

      replying.complete();
      await turn(tester);
      await tester.pump(const Duration(milliseconds: 100));
      expect(board(tester).word, wordHuntPlacement);
      expect(find.text(waitingStep), findsNothing);
      expect(find.text(WordHuntStrings.timeUp(en)), findsNothing);

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text(waitingStep), findsOneWidget);
    });

    testWidgets('a reading already over when it is handed in: Time is up and '
        'a locked board from the first frame, read again after it, and the '
        'board back on a reading that is not over', (tester) async {
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 598));
      setRouter(shown: false);
      await tester.pump();
      final before = reads();
      // Past zero with the hunt not drawn; the server is a little behind.
      gateway.hunt = hunting.copyWith(secondsSinceStart: 599);
      await tester.pump(const Duration(seconds: 3));
      expect(reads(), before);

      final reread = Completer<void>();
      gateway.holdNext('getState', reread);
      setRouter(shown: true);
      await tester.pump();
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);
      expect(find.text('0:00'), findsOneWidget);
      expect(board(tester).onGuess, isNull);
      await tester.pump();
      expect(reads(), before + 1);

      reread.complete();
      await turn(tester);
      expect(find.text(WordHuntStrings.timeUp(en)), findsNothing);
      expect(find.text('0:01'), findsOneWidget);
      expect(board(tester).onGuess, isNotNull);
    });

    testWidgets('the clock and the board agree on zero, even when the reading '
        'crosses it between the two looking', (tester) async {
      gateway.hunt = hunting;
      var asked = 0;
      await pumpWordHuntStep(
        tester,
        overrides: [
          ...wordHuntOverrides(gateway: gateway),
          wordHuntStampProvider.overrideWithValue(
            (session) => WordHuntReading(
              session: session,
              // The deadline of a hunt read 30 s in is 570 s on: the first
              // look (the screen's) is a hair before it, every later one
              // (the clock's) past it.
              sinceArrival: () {
                asked++;
                return asked == 1
                    ? const Duration(seconds: 570) -
                        const Duration(microseconds: 50)
                    : const Duration(seconds: 570) +
                        Duration(microseconds: asked);
              },
            ),
          ),
        ],
        live: live,
        step: step,
      );
      expect(find.text('0:00'), findsOneWidget);
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);
      expect(board(tester).onGuess, isNull);
      expect(reads(), 2);
    });

    testWidgets('a guess sent just after the deadline moves on, with no '
        'failure line', (tester) async {
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 599));
      expect(board(tester).onGuess, isNotNull);
      // The server's clock has passed ten minutes: the guess times it out.
      gateway.hunt = hunting.copyWith(secondsSinceStart: 600);
      final before = reads();

      guess(tester, missA);
      await tester.pump();
      expect(submits(), 1);
      expect(find.text(WordHuntStrings.guessFailed(en)), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text(waitingStep), findsOneWidget);
      // The reply was the read: no second read for it.
      expect(reads(), before);
      expect(marks(tester), 1);
    });
  });

  group('a guess', () {
    testWidgets('a guess as long as the word is sent with its cells, in '
        'order', (tester) async {
      await pump(tester);
      await drag(tester, missA);
      expect(submitted(), [missA]);
      // Backwards too: first cell first.
      await tester.pump(const Duration(milliseconds: 400));
      final back = missB.reversed.toList();
      await drag(tester, back);
      await tester.pump(const Duration(milliseconds: 400));
      expect(submitted(), [missA, back]);
    });

    testWidgets('a drag shorter than the word is a miss and is never sent', (
      tester,
    ) async {
      await pump(tester);
      final short = line(4, 2, 0, 1, 3);
      await drag(tester, short);
      expect(gateway.calls, ['getState']);
      expect(board(tester).misses, 1);
      expect(board(tester).missed, short);
      expect(board(tester).sent, isNull);
      expect(find.text(WordHuntStrings.guessFailed(en)), findsNothing);
      // The control: one of the word's length is sent.
      await drag(tester, missA);
      expect(submits(), 1);
    });

    testWidgets('a miss marks the cells, says nothing, and gives the board '
        'back at once', (tester) async {
      final sound = FakeSoundService();
      await pump(tester, sound: sound);
      final before = reads();
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);
      guess(tester, missA);
      await tester.pump();
      expect(board(tester).sent, missA);
      replying.complete();
      await turn(tester);

      expect(submits(), 1);
      expect(board(tester).misses, 1);
      expect(board(tester).missed, missA);
      expect(board(tester).sent, isNull);
      expect(board(tester).onGuess, isNotNull);
      expect(find.text(WordHuntStrings.guessFailed(en)), findsNothing);
      expect(find.text(GameStrings.notThrough), findsNothing);
      expect(sound.played, isNot(contains(AppSound.gameWordFound)));
      // A miss is heard as one (owner 2026-12-14).
      expect(sound.played, contains(AppSound.gameWordWrong));
      expect(reads(), before);
      expect(marks(tester), 0);

      // The gate is open: the next is sent, not held.
      guess(tester, missB);
      await tester.pump(const Duration(milliseconds: 350));
      expect(submitted(), [missA, missB]);
      await tester.pumpAndSettle();
    });

    testWidgets('the same guess released twice in one frame is sent once', (
      tester,
    ) async {
      await pump(tester);
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);

      final onGuess = board(tester).onGuess!;
      onGuess(List.unmodifiable(missA));
      onGuess(List.unmodifiable(missA));
      await tester.pump();
      expect(submits(), 1);

      replying.complete();
      await turn(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(submits(), 1);
      expect(board(tester).misses, 1);
    });

    testWidgets('a guess released while another is in flight is drawn, '
        'held, and sent once, after it', (tester) async {
      await pump(tester);
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);
      guess(tester, missA);
      await tester.pump();
      expect(submits(), 1);

      // The board takes a drag while the first is in flight.
      expect(board(tester).onGuess, isNotNull);
      await drag(tester, missB);
      expect(submits(), 1);
      final sent = board(tester).sent!;
      expect(sent, containsAll([...missA, ...missB]));

      replying.complete();
      await turn(tester);
      // The first was a miss: the held one is drawn and on its way.
      expect(board(tester).missed, missA);
      expect(board(tester).sent, missB);
      await tester.pump(const Duration(milliseconds: 350));
      expect(submitted(), [missA, missB]);
      await tester.pump(const Duration(seconds: 2));
      expect(submitted(), [missA, missB]);
    });

    testWidgets('a newer held guess replaces an older one', (tester) async {
      await pump(tester);
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);
      guess(tester, missA);
      guess(tester, missB);
      guess(tester, missC);
      await tester.pump();
      expect(board(tester).sent, containsAll([...missA, ...missC]));
      expect(board(tester).sent!.any(missB.contains), isFalse);

      replying.complete();
      await turn(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(submitted(), [missA, missC]);
    });

    testWidgets('guesses are spaced: the second leaves 350 ms after the '
        'first reply', (tester) async {
      await pump(tester);
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);
      guess(tester, missA);
      guess(tester, missB);
      await tester.pump(const Duration(seconds: 1));

      replying.complete();
      await turn(tester);
      expect(submits(), 1);
      await tester.pump(const Duration(milliseconds: 349));
      expect(submits(), 1);
      await tester.pump(const Duration(milliseconds: 1));
      expect(submits(), 2);

      // Long after the last reply, a guess leaves at once.
      await tester.pump(const Duration(seconds: 1));
      guess(tester, missC);
      expect(submits(), 3);
      await tester.pump();
    });

    testWidgets('guess spacing is not stretched by the phone\'s clock stepping '
        'back', (tester) async {
      // What package:clock reads (in the app, the wall clock) steps back two
      // minutes after the first reply; the stamp's clock does not.
      var step = Duration.zero;
      final wall = Clock(() => tester.binding.clock.now().add(step));
      await withClock(wall, () => pump(tester));
      guess(tester, missA);
      await turn(tester);
      expect(board(tester).misses, 1);

      step = const Duration(minutes: -2);
      await tester.pump(const Duration(milliseconds: 100));
      guess(tester, missB);
      await tester.pump(WordHuntTiming.guessSpacing);
      expect(submitted(), [missA, missB]);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('a news refusal lands with no reply and no failure line: the '
        'screen shows where the hunt now is', (tester) async {
      await pump(tester);
      gateway.failNext('submit', wordHuntRefusal('NOT_FOUND'));
      gateway.hunt = null;
      guess(tester, missA);
      await tester.pumpAndSettle();
      expect(find.text('step:notFound'), findsOneWidget);
      expect(find.text(WordHuntStrings.guessFailed(en)), findsNothing);
      expect(marks(tester), 1);
    });

    testWidgets('a news refusal whose re-read fails is the gate\'s error', (
      tester,
    ) async {
      await pump(tester);
      final before = reads();
      gateway.failNext('submit', wordHuntRefusal('FORBIDDEN'));
      gateway.failNext('getState', Exception('offline'));
      guess(tester, missA);
      await tester.pumpAndSettle();
      expect(reads(), before + 1);
      expect(find.text(wordHuntHostError), findsOneWidget);
      expect(find.text(wordHuntHostTryAgain), findsOneWidget);
      expect(find.text(WordHuntStrings.guessFailed(en)), findsNothing);
    });

    testWidgets('a news refusal whose re-read is still the hunt leaves no '
        'guess drawn, and the next is sent', (tester) async {
      await pump(tester);
      gateway.failNext('submit', wordHuntRefusal('NOT_FOUND'));
      guess(tester, missA);
      await turn(tester);
      await turn(tester);
      expect(boardFinder(), findsOneWidget);
      expect(board(tester).sent, isNull);
      expect(board(tester).misses, 0);
      expect(find.text(WordHuntStrings.guessFailed(en)), findsNothing);
      await tester.pump(const Duration(milliseconds: 400));
      guess(tester, missB);
      await tester.pump(const Duration(milliseconds: 350));
      expect(submitted(), [missA, missB]);
      await turn(tester);
    });

    testWidgets('the limiter\'s refusal is not a miss: the guess is sent '
        'again and can be the find', (tester) async {
      await pump(tester);
      refuseGuesses(1, 'RATE_LIMITED');
      guess(tester, wordHuntPlacement);
      await tester.pump();
      expect(submits(), 1);
      expect(board(tester).misses, 0);
      expect(board(tester).sent, wordHuntPlacement);
      expect(find.text(WordHuntStrings.guessFailed(en)), findsNothing);

      await tester.pump(const Duration(milliseconds: 350));
      expect(submits(), 2);
      await tester.pumpAndSettle();
      expect(find.text(waitingStep), findsOneWidget);
    });

    testWidgets('refused three times it fails in place, and is not marked as '
        'a miss', (tester) async {
      await pump(tester);
      refuseGuesses(3, 'RATE_LIMITED');
      guess(tester, wordHuntPlacement);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();
      expect(submits(), 3);
      expect(find.text(WordHuntStrings.guessFailed(en)), findsOneWidget);
      expect(board(tester).misses, 0);
      expect(board(tester).sent, isNull);
      expect(board(tester).word, isNull);
      expect(board(tester).onGuess, isNotNull);
      expect(marks(tester), 0);
    });

    testWidgets('a guess that fails says so under the board, re-reads '
        'nothing the gate watches, and the next drag is sent', (tester) async {
      await pump(tester);
      final before = reads();
      gateway.failNext('submit', wordHuntRefusal('INTERNAL'));
      guess(tester, missA);
      await tester.pump();

      expect(find.text(WordHuntStrings.guessFailed(en)), findsOneWidget);
      expect(find.textContaining('server sentence'), findsNothing);
      expect(reads(), before);
      expect(marks(tester), 0);
      expect(board(tester).sent, isNull);
      expect(board(tester).misses, 0);
      expect(board(tester).onGuess, isNotNull);

      // The next drag is sent, and the line clears as it goes.
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);
      await tester.pump(const Duration(milliseconds: 350));
      await drag(tester, missB);
      expect(submitted(), [missA, missB]);
      expect(find.text(WordHuntStrings.guessFailed(en)), findsNothing);
      replying.complete();
      await turn(tester);
      expect(board(tester).misses, 1);
    });

    testWidgets('a guess that fails sends the held guess', (tester) async {
      await pump(tester);
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);
      gateway.failNext('submit', wordHuntRefusal('INTERNAL'));
      guess(tester, missA);
      guess(tester, missB);
      await tester.pump();

      replying.complete();
      await turn(tester);
      expect(board(tester).sent, missB);
      await tester.pump(const Duration(milliseconds: 350));
      expect(submitted(), [missA, missB]);
      await tester.pump();
      expect(find.text(WordHuntStrings.guessFailed(en)), findsNothing);
      expect(board(tester).misses, 1);
    });

    testWidgets('a guess whose reply was lost is looked up: found on the '
        'server, it is the find', (tester) async {
      final sound = FakeSoundService();
      await pump(tester, sound: sound);
      // The server took the find; its reply never arrived.
      gateway.failNext('submit', Exception('lost'), applied: true);
      guess(tester, wordHuntPlacement);
      await tester.pumpAndSettle();

      expect(gateway.calls, ['getState', 'submit', 'getState']);
      expect(sound.played, contains(AppSound.gameWordFound));
      expect(find.text(waitingStep), findsOneWidget);
      expect(find.text(WordHuntStrings.guessFailed(en)), findsNothing);
      expect(marks(tester), 1);
    });

    testWidgets('looked up and still running, it failed in place', (
      tester,
    ) async {
      await pump(tester);
      gateway.failNext('submit', Exception('lost'), applied: true);
      guess(tester, missA);
      await tester.pump();
      await tester.pump();

      expect(gateway.calls, ['getState', 'submit', 'getState']);
      expect(find.text(WordHuntStrings.guessFailed(en)), findsOneWidget);
      expect(board(tester).misses, 0);
      expect(board(tester).sent, isNull);
      expect(marks(tester), 0);
      expect(boardFinder(), findsOneWidget);
    });
  });

  group('a find', () {
    testWidgets('a find: the tiles turn green, the burst and the match sound '
        'play, and the board is quiet through the beat', (tester) async {
      final sound = FakeSoundService();
      final said = listenToAnnouncements(tester);
      await pump(tester, reduceMotion: false, sound: sound);
      final before = reads();
      guess(tester, wordHuntPlacement);
      await tester.pump();

      expect(board(tester).word, wordHuntPlacement);
      expect(board(tester).wordText, wordHuntWord);
      expect(board(tester).celebrate, 1);
      expect(board(tester).sent, isNull);
      expect(board(tester).onGuess, isNull);
      expect(stop(tester).onTap, isNull);
      expect(sound.played, contains(AppSound.gameWordFound));
      expect(said, contains(WordHuntStrings.foundAnnounced(en)));

      await tester.pump(const Duration(milliseconds: 450));
      await drag(tester, missA);
      expect(submits(), 1);
      expect(reads(), before);
      expect(find.text(waitingStep), findsNothing);

      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();
      expect(find.text(waitingStep), findsOneWidget);
      expect(reads(), before);
    });

    testWidgets('a find hands its own reply on: the next step is drawn with '
        'no second read', (tester) async {
      await pump(tester);
      guess(tester, wordHuntPlacement);
      await tester.pumpAndSettle();
      expect(find.text(waitingStep), findsOneWidget);
      expect(gateway.calls, ['getState', 'submit']);
      expect(marks(tester), 1);
    });

    testWidgets('under reduce motion a find shows and moves on with no beat', (
      tester,
    ) async {
      final sound = FakeSoundService();
      await pump(tester, sound: sound);
      guess(tester, wordHuntPlacement);
      await tester.pump();
      expect(sound.played, contains(AppSound.gameWordFound));
      expect(find.text(waitingStep), findsOneWidget);
    });

    testWidgets('a find drops the held guess', (tester) async {
      await pump(tester);
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);
      guess(tester, wordHuntPlacement);
      guess(tester, missA);
      await tester.pump();
      expect(board(tester).sent, containsAll(missA));

      replying.complete();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(waitingStep), findsOneWidget);
      expect(submitted(), [wordHuntPlacement]);
    });

    testWidgets('a find whose reply is behind what is on screen is read '
        'again; that read failing is the error with Try again', (tester) async {
      await pump(tester);
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);
      guess(tester, wordHuntPlacement);
      await tester.pump();
      expect(submits(), 1);

      // Meanwhile the partner's time ran out and the hunt completed; a live
      // event brings it in before the find's reply.
      gateway.hunt = const WordHuntFacts(
        status: 'completed',
        started: true,
        mine: WordHuntStatus.found,
        partnerStarted: true,
        partner: WordHuntStatus.timedOut,
      );
      final before = reads();
      live.fire();
      await tester.pumpAndSettle();
      expect(reads(), before + 1);
      expect(find.text(resultStep), findsOneWidget);

      // The find's reply shows the hunt still open: behind. Read again.
      gateway.failNext('getState', Exception('offline'));
      replying.complete();
      await tester.pumpAndSettle();
      expect(reads(), before + 2);
      expect(find.text(wordHuntHostError), findsOneWidget);
      expect(find.text(wordHuntHostTryAgain), findsOneWidget);

      await tester.tap(find.text(wordHuntHostTryAgain));
      await tester.pumpAndSettle();
      expect(find.text(resultStep), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('coming back', () {
    testWidgets('a live refresh keeps the selection, the held guess and the '
        'failure line, and reseeds the clock', (tester) async {
      await pump(tester);

      // The failure line.
      gateway.failNext('submit', wordHuntRefusal('INTERNAL'));
      guess(tester, missA);
      await tester.pump();
      expect(find.text(WordHuntStrings.guessFailed(en)), findsOneWidget);
      gateway.hunt = hunting.copyWith(secondsSinceStart: 100);
      var before = reads();
      live.fire();
      await turn(tester);
      expect(reads(), before + 1);
      expect(find.text('1:40'), findsOneWidget);
      expect(find.text(WordHuntStrings.guessFailed(en)), findsOneWidget);

      // The selection under the finger.
      await tester.pump(const Duration(milliseconds: 400));
      final finger = await drag(tester, missB, release: false);
      before = reads();
      live.fire();
      await turn(tester);
      expect(reads(), before + 1);
      await finger.up();
      await tester.pump();
      expect(submitted().last, missB);
      await tester.pump();

      // The held guess.
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);
      await tester.pump(const Duration(milliseconds: 400));
      guess(tester, missA);
      guess(tester, missC);
      before = reads();
      live.fire();
      await turn(tester);
      expect(reads(), before + 1);
      expect(board(tester).sent, containsAll(missC));
      replying.complete();
      await turn(tester);
      await tester.pump(const Duration(milliseconds: 350));
      expect(submitted().last, missC);
      await tester.pump();
    });

    testWidgets('a miss never waits on a live refresh in flight: the next '
        'guess is sent at once', (tester) async {
      await pump(tester);
      final refresh = Completer<void>();
      gateway.holdNext('getState', refresh);
      live.fire();
      await turn(tester);
      expect(reads(), 2);

      guess(tester, missA);
      await turn(tester);
      expect(board(tester).misses, 1);
      guess(tester, missB);
      await tester.pump(WordHuntTiming.guessSpacing);
      expect(submitted(), [missA, missB]);

      refresh.complete();
      await turn(tester);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('a refresh in flight at a miss that then fails: the held '
        'guess is sent without waiting, and nothing more is read', (
      tester,
    ) async {
      await pump(tester);
      final refresh = Completer<void>();
      gateway.holdNext('getState', refresh);
      gateway.failNext('getState', Exception('offline'));
      live.fire();
      await turn(tester);
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);
      guess(tester, missA);
      guess(tester, missB);
      await tester.pump();

      replying.complete();
      await turn(tester);
      refresh.complete();
      await turn(tester);
      await tester.pump(WordHuntTiming.guessSpacing);
      expect(submitted(), [missA, missB]);
      await turn(tester);
      await tester.pump(const Duration(milliseconds: 400));
      guess(tester, missC);
      expect(submitted(), [missA, missB, missC]);
      await turn(tester);
      expect(reads(), 2);
    });

    testWidgets('the read failed, a miss, and the next read fails too: the '
        'next guess is still sent', (tester) async {
      await pump(tester);
      gateway.failNext('getState', Exception('offline'));
      live.fire();
      await turn(tester);
      await tester.pump(const Duration(seconds: 20));
      expect(boardFinder(), findsOneWidget);

      // Whatever reads follow fail too.
      gateway.failNext('getState', Exception('offline'));
      guess(tester, missA);
      await turn(tester);
      expect(board(tester).misses, 1);
      await tester.pump(const Duration(milliseconds: 400));
      guess(tester, missB);
      expect(submitted(), [missA, missB]);
      await turn(tester);
      expect(board(tester).misses, 2);
      // The failure set for a read nobody asks for is spent here.
      live.fire();
      await turn(tester);
      await tester.pump(const Duration(milliseconds: 400));
      guess(tester, missC);
      expect(submitted(), [missA, missB, missC]);
      await turn(tester);
    });
  });

  group('Stop looking', () {
    testWidgets('while a stop is under way nothing takes a touch; a stop '
        'that failed is said under the board', (tester) async {
      await pump(tester);
      setRouter(stopping: true);
      await tester.pump();
      expect(board(tester).onGuess, isNull);
      expect(stop(tester).onTap, isNull);
      await drag(tester, missA);
      expect(submits(), 0);
      await tester.tap(find.bySemanticsLabel(GameStrings.back));
      await tester.pump();
      expect(stops, 0);

      setRouter(stopping: false, stopFailed: true);
      await tester.pump();
      expect(find.text(GameStrings.notThrough), findsOneWidget);
      expect(board(tester).onGuess, isNotNull);
      expect(stop(tester).onTap, isNotNull);
      await drag(tester, missA);
      expect(submits(), 1);
      await tester.pump();
    });

    testWidgets('while a stop is under way the line under the board is the '
        'working ring, said as Working, over every sentence; it goes when '
        'the stop ends', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester);
      Finder ring() => find.byType(CircularProgressIndicator);
      // The control: at rest there is no ring.
      expect(ring(), findsNothing);

      setRouter(stopping: true);
      await tester.pump();
      expect(ring(), findsOneWidget);
      expect(find.bySemanticsLabel(GameStrings.working), findsOneWidget);
      // In the slot under the board.
      expect(
        tester.getRect(ring()).top,
        greaterThan(tester.getRect(boardFinder()).bottom),
      );
      // The board and the button still take no touch.
      expect(board(tester).onGuess, isNull);
      expect(stop(tester).onTap, isNull);
      await drag(tester, missA);
      expect(submits(), 0);

      // A failed stop's line is not drawn while another stop runs.
      setRouter(stopFailed: true);
      await tester.pump();
      expect(ring(), findsOneWidget);
      expect(find.text(GameStrings.notThrough), findsNothing);

      setRouter(stopping: false, stopFailed: false);
      await tester.pump();
      expect(ring(), findsNothing);
      expect(board(tester).onGuess, isNotNull);
      expect(stop(tester).onTap, isNotNull);
      handle.dispose();
    });

    testWidgets('at zero a stop under way shows the ring, not Time is up', (
      tester,
    ) async {
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 599));
      gateway.holdNext('getState', Completer<void>());
      await tester.pump(const Duration(seconds: 2));
      // The control: at zero, Time is up.
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);
      setRouter(stopping: true);
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(WordHuntStrings.timeUp(en)), findsNothing);
      setRouter(stopping: false);
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);
    });

    testWidgets('Stop looking calls the router, once per tap', (tester) async {
      await pump(tester);
      await tester.tap(stopButton());
      await tester.pump();
      expect(stops, 1);
      await tester.tap(stopButton());
      await tester.pump();
      expect(stops, 2);
      expect(gateway.calls, ['getState']);
    });

    testWidgets('while the clock runs, back asks what Stop looking asks; at '
        'zero it goes back', (tester) async {
      await pump(tester, fromAPage: true);
      await tester.tap(find.bySemanticsLabel(GameStrings.back));
      await tester.pumpAndSettle();
      expect(stops, 1);
      expect(boardFinder(), findsOneWidget);
      // The system's back too.
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'flutter/navigation',
        const JSONMethodCodec().encodeMethodCall(const MethodCall('popRoute')),
        (_) {},
      );
      await tester.pumpAndSettle();
      expect(stops, 2);
      expect(boardFinder(), findsOneWidget);
      expect(find.text(wordHuntHostOpener), findsNothing);

      // At zero (and the read held), back leaves.
      gateway.holdNext('getState', Completer<void>());
      gateway.hunt = hunting.copyWith(secondsSinceStart: 600);
      await tester.pump(const Duration(minutes: 10));
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);
      // While a stop is under way nothing takes a touch, back included.
      setRouter(stopping: true);
      await tester.pump();
      await tester.tap(find.bySemanticsLabel(GameStrings.back));
      await tester.pumpAndSettle();
      expect(stops, 2);
      expect(find.text(wordHuntHostOpener), findsNothing);
      expect(boardFinder(), findsOneWidget);
      setRouter(stopping: false);
      await tester.pump();
      await tester.tap(find.bySemanticsLabel(GameStrings.back));
      await tester.pumpAndSettle();
      expect(stops, 2);
      expect(find.text(wordHuntHostOpener), findsOneWidget);
    });
  });

  group('gone mid-way', () {
    testWidgets('removed mid-drag, nothing throws', (tester) async {
      await pump(tester);
      final finger = await drag(tester, missA, release: false);
      setRouter(shown: false);
      await tester.pump();
      expect(find.text(gone), findsOneWidget);
      await finger.up();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      expect(submits(), 0);
    });

    testWidgets('removed mid-guess, nothing throws', (tester) async {
      await pump(tester);
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);
      guess(tester, missA);
      guess(tester, missB);
      await tester.pump();
      setRouter(shown: false);
      await tester.pump();
      replying.complete();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      // The held guess went with the screen.
      expect(submitted(), [missA]);
    });

    testWidgets('removed mid-beat, the find still lands, and nothing throws', (
      tester,
    ) async {
      await pump(tester, reduceMotion: false);
      guess(tester, wordHuntPlacement);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      setRouter(shown: false);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(waitingStep), findsOneWidget);
    });

    testWidgets('removed at zero, nothing throws and nothing more is asked', (
      tester,
    ) async {
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 598));
      gateway.failNext('getState', Exception('offline'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);
      final asked = reads();
      setRouter(shown: false);
      await tester.pump();
      await tester.pump(const Duration(seconds: 20));
      expect(tester.takeException(), isNull);
      expect(reads(), asked);
    });
  });

  group('how it reads and fits', () {
    testWidgets('the hunt is readable in a light app', (tester) async {
      await pump(tester, theme: AppTheme.lightTheme);
      gateway.failNext('submit', wordHuntRefusal('INTERNAL'));
      guess(tester, missA);
      await tester.pump();
      expect(find.text(WordHuntStrings.guessFailed(en)), findsOneWidget);
      final ink = inkWhereItSits(tester, theme: wordHuntTheme);
      expect(ink, isNotEmpty);
      expect(inkBelowItsBar(ink), isEmpty);
      expect(tester.takeException(), isNull);
    });

    test('there is something to fit', () => expect(fitThemes, isNotEmpty));
    for (final themed in fitThemes.entries) {
      for (final size in const [Size(320, 568), Size(360, 640)]) {
        for (final scale in const [1.0, 1.3]) {
          final where =
              '${size.width.toInt()} by ${size.height.toInt()} at text $scale'
              '${fitThemeSuffix(themed.key, themed.value)}';
          testWidgets('at $where the board is whole and Stop looking is on '
              'screen, with a failure line too', (tester) async {
            await pump(
              tester,
              size: size,
              textScale: scale,
              theme: themed.value,
            );
            final atRest = tester.getRect(boardFinder());
            gateway.failNext('submit', wordHuntRefusal('INTERNAL'));
            guess(tester, missA);
            await tester.pump();
            final failure = find.text(WordHuntStrings.guessFailed(en));
            expect(failure, findsOneWidget);

            expectFits(
              tester,
              surface: size,
              pinned: [stopButton()],
              lead: find.byType(WordHuntClock),
            );
            final screen = Offset.zero & size;
            final clock = tester.getRect(find.byType(WordHuntClock));
            final tiles = tester.getRect(boardFinder());
            final said = tester.getRect(failure);
            final button = tester.getRect(stopButton());
            for (final (name, rect) in [
              ('the clock', clock),
              ('the board', tiles),
              ('the failure line', said),
              ('Stop looking', button),
            ]) {
              expect(
                screen.contains(rect.topLeft) &&
                    screen.contains(rect.bottomRight - const Offset(0.1, 0.1)),
                isTrue,
                reason: '$name is off screen ($rect)',
              );
            }
            expect(clock.bottom, lessThanOrEqualTo(tiles.top));
            expect(tiles.bottom, lessThanOrEqualTo(said.top));
            expect(said.bottom, lessThanOrEqualTo(button.top));
            // A square, 12 px clear of each side at most, and it did not
            // move when the line appeared.
            expect(tiles.width, closeTo(tiles.height, 0.01));
            expect(tiles.width, lessThanOrEqualTo(size.width - 24));
            expect(tiles, atRest);
            if (scale == 1.0) {
              expect(tiles.width, closeTo(size.width - 24, 0.01));
            }
          });
        }
      }
    }
  });

  group('pictures', () {
    testWidgets('the hunt at rest on a phone', (tester) async {
      await pump(tester);
      await expectLater(
        find.byType(WordHuntHuntScreen),
        matchesGoldenFile('goldens/hunt.phone.png'),
      );
    }, skip: !Platform.isMacOS);

    testWidgets('the hunt at rest at 320 by 568', (tester) async {
      await pump(tester, size: const Size(320, 568));
      await expectLater(
        find.byType(WordHuntHuntScreen),
        matchesGoldenFile('goldens/hunt.small.png'),
      );
    }, skip: !Platform.isMacOS);

    testWidgets('a guess in flight and one held on a phone', (tester) async {
      await pump(tester);
      final replying = Completer<void>();
      gateway.holdNext('submit', replying);
      guess(tester, missA);
      guess(tester, line(3, 9, 1, 0, 5));
      await tester.pump();
      await expectLater(
        find.byType(WordHuntHuntScreen),
        matchesGoldenFile('goldens/hunt_sent.phone.png'),
      );
      replying.complete();
      await tester.pump(const Duration(seconds: 1));
    }, skip: !Platform.isMacOS);

    testWidgets('the last minute on a phone', (tester) async {
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 553));
      expect(find.text('0:47'), findsOneWidget);
      await expectLater(
        find.byType(WordHuntHuntScreen),
        matchesGoldenFile('goldens/hunt_last_minute.phone.png'),
      );
    }, skip: !Platform.isMacOS);

    testWidgets('time up on a phone', (tester) async {
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 599));
      gateway.holdNext('getState', Completer<void>());
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);
      await expectLater(
        find.byType(WordHuntHuntScreen),
        matchesGoldenFile('goldens/hunt_time_up.phone.png'),
      );
    }, skip: !Platform.isMacOS);

    testWidgets('a failed guess on a phone', (tester) async {
      await pump(tester);
      gateway.failNext('submit', wordHuntRefusal('INTERNAL'));
      guess(tester, missA);
      await tester.pump();
      await expectLater(
        find.byType(WordHuntHuntScreen),
        matchesGoldenFile('goldens/hunt_failed.phone.png'),
      );
    }, skip: !Platform.isMacOS);
  });
}
