import '../support/en.dart';
import 'dart:async';
import 'dart:io';

import 'package:attune/features/games/platform/game_play_stats.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/platform/shell/games_hub_screen.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:attune/features/games/this_or_that/data/models/game_round.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_session.dart';
import 'package:attune/features/games/this_or_that/domain/this_or_that_tones.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_play_state.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../thirty_six_questions/support/thirty_six_fakes.dart';
import '../this_or_that/support/shell_screens.dart';
import '../this_or_that/support/this_or_that_fakes.dart';
import '../truth_or_dare/support/truth_or_dare_fakes.dart';
import '../word_hunt/support/word_hunt_fakes.dart';
import 'support/controlled_live.dart';
import 'support/game_test_support.dart';
import 'support/route_recorder.dart';

/// Pictures of the games hub and the landing pages, on a phone, a large
/// phone and a tablet: the screens the owner opens first.
///
/// These are for looking at. Open the PNGs when they are regenerated: a
/// golden only ever compared to itself proves the screen did not change,
/// not that it was ever right.
void main() {
  // Once for the file: loading the fonts inside each test has hung a file.
  setUpAll(loadGameTestFonts);

  // Text is drawn slightly differently on each operating system, so these
  // are compared where they are made. What a machine can check -- ink,
  // layout, overflow -- has its own test that runs everywhere.
  final comparedHere = Platform.isMacOS;

  GameCardState card({
    required String gameType,
    String? turn,
    bool? viewerAnswered,
    bool? partnerAnswered,
  }) => GameCardState(
    gameType: gameType,
    status: 'active',
    currentTurnUserId: turn,
    winnerUserId: null,
    currentRound: 3,
    totalRounds: 10,
    viewerAnswered: viewerAnswered,
    partnerAnswered: partnerAnswered,
  );

  /// Everything the hub and the landing pages read, answered: [rows] are
  /// the games in progress, [cards] where each stands, [session] This or
  /// That's game (a never-finishing read when [loading]).
  List<Override> overrides({
    List<Map<String, dynamic>> rows = const [],
    Map<String, GameCardState?> cards = const {},
    ThisOrThatSession? session,
    bool loading = false,
    List<GameRound> rounds = const [],
    ThisOrThatPlayState? play,
  }) => [
    hub.currentUserIdProvider.overrideWithValue('user-a'),
    currentUserIdProvider.overrideWithValue('user-a'),
    hub.activeGamesProvider.overrideWith((ref) async => rows),
    hub.recentGamesProvider.overrideWith((ref) async => const []),
    hub.gameSessionEventsProvider.overrideWith(
      (ref) => const Stream<void>.empty(),
    ),
    gameCardProvider.overrideWith((ref, id) => Stream.value(cards[id])),
    gamePartnerNameProvider.overrideWith((ref) async => 'Ama'),
    activeThisOrThatSessionProvider.overrideWith(
      (ref) => loading ? Completer<ThisOrThatSession?>().future : session,
    ),
    relationshipMembersProvider.overrideWith(
      (ref, id) async => (userA: 'user-a', userB: 'user-b'),
    ),
    sessionRoundsProvider.overrideWith((ref, id) async => rounds),
    if (play != null)
      thisOrThatPlayStateProvider.overrideWith((ref, id) async => play),
    // The landing pages' stats row, as a couple who has played.
    gamePlayStatsProvider.overrideWith(
      (ref, gameType) async =>
          GamePlayStats(played: 12, lastPlayed: DateTime(2026, 12, 5)),
    ),
  ];

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    required Size size,
    required List<Override> overrides,
    ThemeData? theme,
  }) async {
    useSurface(tester, size);
    await tester.pumpWidget(
      gameRouterHost(
        // The scenes stand still (their first frame), so pumpAndSettle
        // settles and every picture is the same each run.
        reduceMotion: true,
        home: home,
        prefs: await testPrefs(),
        overrides: overrides,
        theme: theme,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Future<void> expectPicture(WidgetTester tester, String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );

  /// The hub with Truth or Dare on your turn and This or That waiting on
  /// Ama.
  List<Override> twoInPlay() => overrides(
    rows: [
      {'id': 's1', 'game_type': 'truth_or_dare', 'initiator_id': 'user-a'},
      {'id': 's2', 'game_type': 'this_or_that', 'initiator_id': 'user-a'},
    ],
    cards: {
      's1': card(gameType: 'truth_or_dare', turn: 'user-a'),
      's2': card(
        gameType: 'this_or_that',
        viewerAnswered: true,
        partnerAnswered: false,
      ),
    },
  );

  /// This or That, all at once: you locked in your ten answers three hours
  /// ago and Ama has answered four, so a reminder can go.
  List<Override> waitingWithReminder() => overrides(
    session: thisOrThatSession(),
    play: ThisOrThatPlayState(
      myAnsweredCount: 10,
      partnerAnsweredCount: 4,
      myLockedAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    cards: {
      's1': card(
        gameType: 'this_or_that',
        viewerAnswered: true,
        partnerAnswered: false,
      ),
    },
    rounds: [
      GameRound(
        id: 'r3',
        sessionId: 's1',
        roundNumber: 3,
        hasAnswerA: true,
        hasAnswerB: false,
        answerASubmittedAt: DateTime.now().subtract(const Duration(hours: 3)),
        bothAnswered: false,
      ),
    ],
  );

  /// 36 Questions with Chapter 1 completed and Chapter 2 in play: the
  /// first [mine] answered by the player, the first [revealed] by each.
  List<Override> thirtySixInChapter2({required int mine, int revealed = 4}) {
    final repository = MockThirtySixQuestionRepository();
    when(
      () => repository.getActiveJourney(any()),
    ).thenAnswer((_) async => thirtySixJourney(completed: 1));
    when(() => repository.getJourneyChapters(any())).thenAnswer(
      (_) async => [
        thirtySixChapter(
          sessionId: 'done-1',
          chapterNumber: 1,
          status: 'completed',
        ),
        thirtySixChapter(chapterNumber: 2),
      ],
    );
    final calls =
        FakeThirtySixSessionCalls()
          ..snapshots['s1'] = thirtySixSnapshot(
            chapter: 2,
            mine: mine,
            revealed: revealed,
          );
    final live = ControlledLive();
    addTearDown(live.close);
    return [
      ...thirtySixOverrides(
        repository: repository,
        calls: calls,
        hubToo: false,
      ),
      live.override,
    ];
  }

  /// 36 Questions with Chapter 1 completed and Chapter 2 in play, four
  /// questions answered by each: the player's turn on Question 5.
  List<Override> thirtySixOnQuestion5() => thirtySixInChapter2(mine: 4);

  final shots = <
    String,
    ({
      Widget Function() home,
      List<Override> Function() overrides,
      void Function(WidgetTester tester) check,
    })
  >{
    'hub_empty': (
      home: () => const GamesHubScreen(),
      overrides: overrides,
      check: (tester) {
        expect(find.text('Play with Ama'), findsOneWidget);
        // The control for Continue playing is hub_in_play.
        expect(find.text(GameStrings.continuePlaying), findsNothing);
      },
    ),
    'hub_in_play': (
      home: () => const GamesHubScreen(),
      overrides: twoInPlay,
      check: (tester) {
        expect(find.text(GameStrings.continuePlaying), findsOneWidget);
        expect(find.text('Your turn'), findsOneWidget);
        expect(find.text('Waiting for Ama'), findsOneWidget);
      },
    ),
    'landing_this_or_that_fresh': (
      home: () => const GameLandingPage(gameType: 'this_or_that'),
      overrides: overrides,
      check: (tester) {
        expect(thisOrThatTones, hasLength(5));
        expect(find.text('Play'), findsOneWidget);
        // The first tone's row is in view; the rest are below it.
        expect(
          find.textContaining(thisOrThatTones.first.label(en)),
          findsOneWidget,
        );
      },
    ),
    'landing_this_or_that_your_turn': (
      home: () => const GameLandingPage(gameType: 'this_or_that'),
      overrides:
          () => overrides(
            session: thisOrThatSession(),
            cards: {
              's1': card(
                gameType: 'this_or_that',
                viewerAnswered: false,
                partnerAnswered: true,
              ),
            },
          ),
      check: (tester) {
        expect(find.text('Your turn'), findsOneWidget);
        // GameStrings.roundOf, drawn in capitals under the button.
        expect(find.text('ROUND 3 OF 10'), findsOneWidget);
        // A game under way: no tone starts a second one.
        expect(find.textContaining(thisOrThatTones.first.label(en)), findsNothing);
      },
    ),
    'landing_this_or_that_waiting': (
      home: () => const GameLandingPage(gameType: 'this_or_that'),
      overrides: waitingWithReminder,
      check: (tester) {
        expect(find.text('Waiting for Ama'), findsOneWidget);
        // All at once: the caption says the answers are in, in capitals.
        expect(find.text('YOUR ANSWERS ARE LOCKED IN'), findsOneWidget);
        expect(
          find.widgetWithText(GameSecondaryButton, 'Send a reminder'),
          findsOneWidget,
        );
        // The way back into the game, first under the button.
        expect(find.text('1. Open game'), findsOneWidget);
      },
    ),
  };

  for (final MapEntry(key: name, value: shot) in shots.entries) {
    for (final MapEntry(key: surface, value: size) in goldenSurfaces.entries) {
      testWidgets('$name on a $surface', (tester) async {
        await pump(
          tester,
          shot.home(),
          size: size,
          overrides: shot.overrides(),
        );
        shot.check(tester);

        await expectPicture(tester, '$name.$surface');
      }, skip: !comparedHere);
    }
  }

  final phoneShots = <
    String,
    ({
      Widget Function() home,
      List<Override> Function() overrides,
      void Function(WidgetTester tester) check,
    })
  >{
    'landing_truth_or_dare': (
      home: () => const GameLandingPage(gameType: 'truth_or_dare'),
      // No game in progress: Play, and the tones under it.
      overrides:
          () => [
            ...overrides(),
            ...truthOrDareOverrides(
              repository: MockTruthOrDareRepository(),
              activeSession: () => null,
              hubToo: false,
            ),
          ],
      check: (tester) {
        expect(find.text('Truth or Dare'), findsOneWidget);
        expect(find.text('Play'), findsOneWidget);
        // The envelopes scene (owner 2026-12-11) stands in for the old
        // TRUTH and DARE cards.
        expect(
          tester.widget<GameArtwork>(find.byType(GameArtwork).first).definition,
          same(truthOrDareGame),
        );
        // The first tone's row is in view; the rest are below it.
        expect(find.text('1. Connecting'), findsOneWidget);
      },
    ),
    'landing_thirty_six_questions': (
      home: () => const GameLandingPage(gameType: '36_questions'),
      // Chapter 2 in play, Question 5 the player's to answer.
      overrides: () => [...overrides(), ...thirtySixOnQuestion5()],
      check: (tester) {
        expect(find.text('36 Questions'), findsOneWidget);
        expect(find.text('Your turn'), findsOneWidget);
        expect(find.text('CHAPTER 2 · QUESTION 5 OF 12'), findsOneWidget);
        // Unnumbered: the chapter's own number is the only one.
        expect(find.text('Chapter 1: Warm Up'), findsOneWidget);
        expect(find.text('Completed'), findsOneWidget);
      },
    ),
    'landing_thirty_six_questions_waiting': (
      home: () => const GameLandingPage(gameType: '36_questions'),
      // Chapter 2 in play, every question answered by the player and five
      // revealed: waiting on Ama, Open game first among the rows.
      overrides:
          () => [
            ...overrides(),
            ...thirtySixInChapter2(mine: 12, revealed: 5),
          ],
      check: (tester) {
        final waiting = tester.widget<GamePrimaryButton>(
          find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
        );
        expect(waiting.onTap, isNull);
        expect(find.text('CHAPTER 2 · ALL 12 ANSWERED'), findsOneWidget);
        expect(find.text('Open game'), findsOneWidget);
        expect(find.text('Chapter 1: Warm Up'), findsOneWidget);
        expect(find.textContaining(RegExp(r'^\d+\. ')), findsNothing);
      },
    ),
    'landing_word_hunt': (
      home: () => const GameLandingPage(gameType: 'word_hunt'),
      // The couple's last hunt finished, found by each: Play again, and the
      // two rows under it, unnumbered.
      overrides:
          () => [
            ...overrides(),
            ...wordHuntOverrides(
              gateway: FakeWordHuntGateway(
                hunt: const WordHuntFacts(
                  status: 'completed',
                  started: true,
                  mine: WordHuntStatus.found,
                  partnerStarted: true,
                  partner: WordHuntStatus.found,
                ),
              ),
            ),
          ],
      check: (tester) {
        expect(find.text('Word Hunt'), findsOneWidget);
        expect(
          find.text('One hidden word. Find it your own way.'),
          findsOneWidget,
        );
        expect(find.text('Play again'), findsOneWidget);
        expect(find.text('See the last hunt'), findsOneWidget);
        expect(find.text('Past games'), findsOneWidget);
        expect(find.textContaining(RegExp(r'^\d+\. ')), findsNothing);
      },
    ),
    'landing_coming_soon': (
      home: () => const GameLandingPage(gameType: 'mirror'),
      overrides: overrides,
      check: (tester) {
        final play = tester.widget<GamePrimaryButton>(
          find.byType(GamePrimaryButton),
        );
        expect(play.label, 'Coming soon');
        expect(play.onTap, isNull);
      },
    ),
    'landing_unknown': (
      home: () => const GameLandingPage(gameType: 'brand_new_game'),
      overrides: overrides,
      check: (tester) {
        expect(find.textContaining('not available'), findsOneWidget);
      },
    ),
    'landing_this_or_that_loading': (
      home: () => const GameLandingPage(gameType: 'this_or_that'),
      overrides: () => overrides(loading: true),
      check: (tester) {
        final play = tester.widget<GamePrimaryButton>(
          find.byType(GamePrimaryButton),
        );
        // Says what it will most likely say, with its icon, and cannot
        // be pressed until the state arrives.
        expect(play.label, 'Play');
        expect(play.icon, Icons.sports_esports_rounded);
        expect(play.onTap, isNull);
        expect(
          find.descendant(
            of: find.byType(GamePrimaryButton),
            matching: find.byIcon(Icons.sports_esports_rounded),
          ),
          findsOneWidget,
        );
      },
    ),
  };

  for (final MapEntry(key: name, value: shot) in phoneShots.entries) {
    testWidgets('$name on a phone', (tester) async {
      await pump(tester, shot.home(), size: phone, overrides: shot.overrides());
      shot.check(tester);

      await expectPicture(tester, '$name.phone');
    }, skip: !comparedHere);
  }

  testWidgets('the settings sheet, sound off, on a phone', (tester) async {
    // This or That's own gear, on a device where sound was switched off.
    final question = thisOrThatQuestionScreens()['question']!;
    await pumpShellScreen(
      tester,
      question.screen,
      stored: {...question.stored, GamePrefsNotifier.soundKey: false},
    );
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();

    final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
    // Sound effects, Music (owner 2026-12-13) and Vibration.
    expect(switches, hasLength(3));
    // Sound off, the rest on: both looks are in the frame.
    expect(
      switches.map((s) => s.value),
      unorderedEquals([false, true, true]),
    );

    await expectPicture(tester, 'settings_sound_off.phone');
  }, skip: !comparedHere);

  // Under the app's own light theme, as it ships: the dark games hold
  // inside a light app.
  final appLight = fitThemes['app light theme'];
  for (final name in ['hub_in_play', 'landing_this_or_that_fresh']) {
    testWidgets('$name on a phone, under the app light theme', (tester) async {
      expect(appLight, isNotNull);
      final shot = shots[name]!;
      await pump(
        tester,
        shot.home(),
        size: phone,
        overrides: shot.overrides(),
        theme: appLight,
      );
      shot.check(tester);

      await expectPicture(tester, '$name.app_light.phone');
    }, skip: !comparedHere);
  }
}
