import 'dart:async';

import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:attune/features/games/this_or_that/data/models/game_round.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_play_state.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_session.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/this_or_that_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import '../platform/support/route_recorder.dart';
import 'support/this_or_that_fakes.dart';
import '../support/en.dart';

GameCardState _card(
  String status, {
  bool? viewerAnswered,
  bool? partnerAnswered,
}) {
  return GameCardState(
    gameType: 'this_or_that',
    status: status,
    currentTurnUserId: null,
    winnerUserId: null,
    currentRound: 3,
    totalRounds: 10,
    viewerAnswered: viewerAnswered,
    partnerAnswered: partnerAnswered,
  );
}

/// Calls watchLanding from build, as the shell does, and says what it read.
class _Probe extends ConsumerWidget {
  const _Probe(this.onState);

  final void Function(
    GameLandingState state,
    BuildContext context,
    WidgetRef ref,
  )
  onState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = thisOrThatController.watchLanding(ref);
    onState(state, context, ref);
    return Scaffold(body: Center(child: Text('status:${state.status.name}')));
  }
}

const thisOrThatController = ThisOrThatController();

void main() {
  late MockThisOrThatRepository repository;
  late int reads;

  /// What the session provider answers on each read, oldest first. The
  /// last answer repeats.
  late List<ThisOrThatSession?> sessions;
  late List<Map<String, dynamic>> recent;
  late Map<String, GameCardState?> cards;
  late List<GameRound> rounds;
  ThisOrThatPlayState? play;

  /// When true, the session read fails.
  late bool sessionFails;

  /// When set, the session read waits on it instead of answering.
  Completer<ThisOrThatSession?>? holdSession;

  /// What the device remembers: the games' settings.
  late Map<String, Object> stored;

  /// How many relationship reads fail before one answers.
  late int relationshipFailures;
  late int relationshipReads;
  late StreamController<void> events;
  late GameLandingState seen;
  late BuildContext probeContext;
  late WidgetRef probeRef;

  setUp(() {
    repository = MockThisOrThatRepository();
    createSessionAnswers(repository);
    when(
      () => repository.sendReminder(any(), any()),
    ).thenAnswer((_) async => true);
    reads = 0;
    sessions = [null];
    recent = [];
    cards = {};
    rounds = [];
    play = null;
    sessionFails = false;
    holdSession = null;
    stored = {};
    relationshipFailures = 0;
    relationshipReads = 0;
  });

  List<Override> overrides() => [
    thisOrThatRepositoryProvider.overrideWithValue(repository),
    currentUserIdProvider.overrideWithValue('user-a'),
    currentRelationshipIdProvider.overrideWith((ref) async {
      relationshipReads++;
      if (relationshipReads <= relationshipFailures) {
        throw Exception('offline');
      }
      return 'rel-1';
    }),
    hub.currentUserIdProvider.overrideWithValue('user-a'),
    activeThisOrThatSessionProvider.overrideWith((ref) async {
      if (sessionFails) throw Exception('offline');
      final hold = holdSession;
      if (hold != null) {
        reads++;
        return hold.future;
      }
      final answer =
          sessions[reads < sessions.length ? reads : sessions.length - 1];
      reads++;
      return answer;
    }),
    hub.recentGamesProvider.overrideWith((ref) async => recent),
    hub.gameSessionEventsProvider.overrideWith((ref) => events.stream),
    gameCardProvider.overrideWith((ref, id) => Stream.value(cards[id])),
    gamePartnerNameProvider.overrideWith((ref) async => 'Ama'),
    relationshipMembersProvider.overrideWith(
      (ref, id) async => (userA: 'user-a', userB: 'user-b'),
    ),
    sessionRoundsProvider.overrideWith((ref, id) async => rounds),
    thisOrThatPlayStateProvider.overrideWith((ref, id) async => play),
  ];

  void listenToEvents() {
    events = StreamController<void>();
    addTearDown(events.close);
  }

  Future<void> pumpProbe(WidgetTester tester) async {
    useSurface(tester, phone);
    listenToEvents();
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: _Probe((state, context, ref) {
          seen = state;
          probeContext = context;
          probeRef = ref;
        }),
        prefs: await testPrefs(stored),
        overrides: overrides(),
      ),
    );
    // The control for every test here: the session still on its way is
    // loading.
    expect(seen.status, GameLandingStatus.loading);
    await tester.pumpAndSettle();
  }

  Future<void> pumpPage(WidgetTester tester, {Size surface = phone}) async {
    useSurface(tester, surface);
    listenToEvents();
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const GameLandingPage(gameType: 'this_or_that'),
        prefs: await testPrefs(stored),
        overrides: overrides(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Scrolls the landing page until the row reading [text] is on screen.
  Future<void> scrollTo(WidgetTester tester, String text) async {
    await tester.scrollUntilVisible(
      find.text(text),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  List<String> titles() {
    final entries = thisOrThatController.entries(probeContext, probeRef, seen);
    return [for (final entry in entries) entry.title];
  }

  Future<void> tapEntry(WidgetTester tester, String title) async {
    final entries = thisOrThatController.entries(probeContext, probeRef, seen);
    expect(entries, isNotEmpty);
    await entries.firstWhere((entry) => entry.title == title).onTap!(
      probeContext,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('no game: Play, with the five tones first', (tester) async {
    await pumpProbe(tester);

    expect(seen.status, GameLandingStatus.fresh);
    expect(titles(), [
      'Connecting',
      'Romantic',
      'Playful',
      'Spicy',
      'Intimate',
      'Your questions',
      'Past games',
      'From the community',
    ]);
    final entries = thisOrThatController.entries(probeContext, probeRef, seen);
    expect(entries.first.subtitle, 'Easy questions that bring you closer');
  });

  testWidgets('a game in progress hides the tones and keeps the rest', (
    tester,
  ) async {
    sessions = [thisOrThatSession()];
    cards = {'s1': _card('active')};
    await pumpProbe(tester);

    expect(seen.status, GameLandingStatus.yourTurn);
    expect(seen.sessionId, 's1');
    expect(seen.captionFor(en), 'Round 3 of 10');
    expect(titles(), ['Your questions', 'Past games', 'From the community']);
  });

  testWidgets('Play starts a Connecting game and opens it', (tester) async {
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.fresh);

    await thisOrThatController.onPrimary(probeContext, probeRef, seen);
    await tester.pumpAndSettle();

    expect(createdTones(repository), ['connecting']);
    expect(
      find.text('opened:thisOrThatSessionRouter:new-session'),
      findsOneWidget,
    );
  });

  testWidgets('a tone row starts a game in that tone', (tester) async {
    await pumpProbe(tester);

    await tapEntry(tester, 'Playful');

    expect(createdTones(repository), ['playful']);
    expect(
      find.text('opened:thisOrThatSessionRouter:new-session'),
      findsOneWidget,
    );
  });

  testWidgets('Your turn opens the game in progress and starts nothing', (
    tester,
  ) async {
    sessions = [thisOrThatSession()];
    cards = {'s1': _card('active')};
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.yourTurn);

    await thisOrThatController.onPrimary(probeContext, probeRef, seen);
    await tester.pumpAndSettle();

    verifyNoSessionCreated(repository);
    expect(find.text('opened:thisOrThatSessionRouter:s1'), findsOneWidget);
  });

  testWidgets('after a finished game the button offers another', (
    tester,
  ) async {
    recent = [
      {'id': 'old', 'game_type': 'this_or_that', 'status': 'completed'},
      {'id': 'older', 'game_type': 'truth_or_dare', 'status': 'completed'},
    ];
    await pumpProbe(tester);

    expect(seen.status, GameLandingStatus.finished);
    // Play again starts a new game; it does not reopen the old one.
    await thisOrThatController.onPrimary(probeContext, probeRef, seen);
    await tester.pumpAndSettle();
    expect(createdTones(repository), ['connecting']);
    expect(
      find.text('opened:thisOrThatSessionRouter:new-session'),
      findsOneWidget,
    );
  });

  testWidgets('another game finishing last is not this one finishing', (
    tester,
  ) async {
    // The control for the test above: only This or That's own last game
    // makes it Play again.
    recent = [
      {'id': 'older', 'game_type': 'truth_or_dare', 'status': 'completed'},
      {'id': 'old', 'game_type': 'this_or_that', 'status': 'completed'},
    ];
    await pumpProbe(tester);

    expect(seen.status, GameLandingStatus.fresh);
  });

  testWidgets('a game in progress whose card names nobody says Open game, '
      'and one that names the viewer says Your turn', (tester) async {
    // The card carries no flags: no row, or a failed read.
    sessions = [thisOrThatSession()];
    cards = {'s1': _card('active')};
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.yourTurn);
    expect(seen.moveKnown, isFalse);
    expect(landingAction(seen, en).label, 'Open game');
    expect(seen.captionFor(en), 'Round 3 of 10');

    // The control: the server named the viewer.
    await tester.pumpWidget(const SizedBox());
    sessions = [thisOrThatSession()];
    cards = {
      's1': _card('active', viewerAnswered: false, partnerAnswered: true),
    };
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.yourTurn);
    expect(seen.moveKnown, isTrue);
    expect(landingAction(seen, en).label, 'Your turn');
  });

  testWidgets('coming back from the game re-reads where it stands', (
    tester,
  ) async {
    // Review Focus 3, through the real page. The session provider answers
    // 'none' the first time and an active session the second.
    sessions = [null, thisOrThatSession()];
    cards = {
      's1': _card('active', viewerAnswered: false, partnerAnswered: true),
    };
    await pumpPage(tester);
    expect(reads, 1);
    expect(find.text('Play'), findsOneWidget);

    await tester.tap(find.byType(GamePrimaryButton));
    await tester.pumpAndSettle();
    expect(
      find.text('opened:thisOrThatSessionRouter:new-session'),
      findsOneWidget,
    );
    expect(reads, 1, reason: 'covered, not back yet');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(reads, 2);
    expect(find.text('Your turn'), findsOneWidget);
    expect(find.text('ROUND 3 OF 10'), findsOneWidget);
  });

  testWidgets('onResume re-reads the session and the finished games', (
    tester,
  ) async {
    sessions = [null, thisOrThatSession()];
    cards = {'s1': _card('active')};
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.fresh);
    expect(reads, 1);

    thisOrThatController.onResume(probeRef);
    await tester.pumpAndSettle();

    expect(reads, 2);
    expect(seen.status, GameLandingStatus.yourTurn);
    expect(find.text('status:yourTurn'), findsOneWidget);
  });

  testWidgets('a partner\'s move refreshes it', (tester) async {
    // Review Focus 2.
    sessions = [
      null,
      thisOrThatSession(initiatorId: 'user-b', status: 'invited'),
    ];
    cards = {'s1': _card('invited')};
    await pumpProbe(tester);
    expect(reads, 1);
    expect(seen.status, GameLandingStatus.fresh);

    events.add(null);
    await tester.pumpAndSettle();

    expect(reads, 2);
    expect(seen.status, GameLandingStatus.invited);
    expect(seen.sessionId, 's1');
  });

  testWidgets('the rows open the question decks, past games and the '
      'community feed', (tester) async {
    await pumpProbe(tester);

    const expected = {
      'Your questions': 'opened:thisOrThatCustomList:',
      'Past games': 'opened:thisOrThatSessionHistory:',
      'From the community': 'opened:communityFeed:This or That',
    };
    for (final row in expected.entries) {
      await tapEntry(tester, row.key);
      expect(find.text(row.value), findsOneWidget, reason: row.key);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('status:fresh'), findsOneWidget);
    }
    verifyNoSessionCreated(repository);
  });

  group('the nudge', () {
    /// The viewer locked in three hours ago; Ama has not locked in.
    ThisOrThatPlayState waitingPlay() => ThisOrThatPlayState(
      myAnsweredCount: 10,
      partnerAnsweredCount: 6,
      myLockedAt: DateTime.now().subtract(const Duration(hours: 3)),
    );

    testWidgets('a nudge is sent, and says so', (tester) async {
      sessions = [thisOrThatSession()];
      cards = {
        's1': _card('active', viewerAnswered: true, partnerAnswered: false),
      };
      play = waitingPlay();
      await pumpProbe(tester);
      expect(seen.status, GameLandingStatus.waiting);
      expect(seen.canRemind, isTrue);

      await thisOrThatController.onRemind(probeContext, probeRef, seen);
      await tester.pump();

      verify(() => repository.sendReminder('s1', 'user-a')).called(1);
      expect(find.text('A gentle nudge was sent to Ama.'), findsOneWidget);
    });

    testWidgets('a nudge that was sent is not offered again', (tester) async {
      // The server refuses a second within four hours: offered again, it
      // would only say it could not be sent.
      sessions = [thisOrThatSession()];
      cards = {
        's1': _card('active', viewerAnswered: true, partnerAnswered: false),
      };
      play = waitingPlay();
      await pumpProbe(tester);
      // The control: before any send, it is offered.
      expect(seen.canRemind, isTrue);

      await thisOrThatController.onRemind(probeContext, probeRef, seen);
      await tester.pump();

      expect(find.text('A gentle nudge was sent to Ama.'), findsOneWidget);
      expect(seen.status, GameLandingStatus.waiting);
      expect(seen.canRemind, isFalse);
    });

    testWidgets('on the page, a sent nudge takes its button away', (
      tester,
    ) async {
      sessions = [thisOrThatSession()];
      cards = {
        's1': _card('active', viewerAnswered: true, partnerAnswered: false),
      };
      play = waitingPlay();
      await pumpPage(tester);
      expect(find.text('Waiting for Ama'), findsOneWidget);

      await tester.tap(find.text('Send a reminder'));
      await tester.pumpAndSettle();

      verify(() => repository.sendReminder('s1', 'user-a')).called(1);
      expect(find.text('A gentle nudge was sent to Ama.'), findsOneWidget);
      // The control is the tap above, on the button this looks for.
      expect(find.text('Send a reminder'), findsNothing);
    });

    testWidgets('a nudge that failed is still offered', (tester) async {
      when(
        () => repository.sendReminder(any(), any()),
      ).thenThrow(Exception('offline'));
      sessions = [thisOrThatSession()];
      cards = {
        's1': _card('active', viewerAnswered: true, partnerAnswered: false),
      };
      play = waitingPlay();
      await pumpProbe(tester);
      expect(seen.canRemind, isTrue);

      await thisOrThatController.onRemind(probeContext, probeRef, seen);
      await tester.pump();

      expect(find.text('The reminder could not be sent yet.'), findsOneWidget);
      expect(seen.canRemind, isTrue);
    });

    testWidgets('a nudge sent as the page closes is not reported as failed', (
      tester,
    ) async {
      final sending = Completer<bool>();
      when(
        () => repository.sendReminder(any(), any()),
      ).thenAnswer((_) => sending.future);
      sessions = [thisOrThatSession()];
      cards = {
        's1': _card('active', viewerAnswered: true, partnerAnswered: false),
      };
      play = waitingPlay();
      await pumpProbe(tester);
      expect(seen.canRemind, isTrue);

      final reminding = thisOrThatController.onRemind(
        probeContext,
        probeRef,
        seen,
      );
      await tester.pump();
      // The page goes while the nudge is on its way; the app stays.
      GoRouter.of(probeContext).go('/games');
      await tester.pumpAndSettle();
      expect(find.text('opened:gamesHub:'), findsOneWidget);
      sending.complete(true);
      await reminding;
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('The reminder could not be sent yet.'), findsNothing);
    });

    group('the nudge\'s buzz follows the game\'s Vibration switch', () {
      Future<FakeHaptics> nudge(WidgetTester tester) async {
        sessions = [thisOrThatSession()];
        cards = {
          's1': _card('active', viewerAnswered: true, partnerAnswered: false),
        };
        play = waitingPlay();
        await pumpProbe(tester);
        final haptics =
            ProviderScope.containerOf(probeContext).read(hapticsProvider)
                as FakeHaptics;
        final sound =
            ProviderScope.containerOf(probeContext).read(soundServiceProvider)
                as FakeSoundService;
        await thisOrThatController.onRemind(probeContext, probeRef, seen);
        await tester.pump();
        expect(find.text('A gentle nudge was sent to Ama.'), findsOneWidget);
        // It never made a sound.
        expect(sound.played, isEmpty);
        return haptics;
      }

      testWidgets('both on: one light tap', (tester) async {
        // The control: what it did before.
        final haptics = await nudge(tester);
        expect(haptics.lightCount, 1);
        expect(haptics.selectionCount + haptics.mediumCount, 0);
      });

      testWidgets('Vibration off: nothing felt', (tester) async {
        stored = {GamePrefsNotifier.hapticsKey: false};
        final haptics = await nudge(tester);
        expect(haptics.lightCount, 0);
        expect(haptics.selectionCount + haptics.mediumCount, 0);
      });

      testWidgets('Sound effects off: still one light tap', (tester) async {
        stored = {GamePrefsNotifier.soundKey: false};
        final haptics = await nudge(tester);
        expect(haptics.lightCount, 1);
      });
    });

    testWidgets('a nudge that fails says so', (tester) async {
      when(
        () => repository.sendReminder(any(), any()),
      ).thenThrow(Exception('too soon'));
      sessions = [thisOrThatSession()];
      cards = {
        's1': _card('active', viewerAnswered: true, partnerAnswered: false),
      };
      play = waitingPlay();
      await pumpProbe(tester);
      expect(seen.canRemind, isTrue);

      await thisOrThatController.onRemind(probeContext, probeRef, seen);
      await tester.pump();

      expect(find.text('The reminder could not be sent yet.'), findsOneWidget);
      expect(find.text('A gentle nudge was sent to Ama.'), findsNothing);
    });

    testWidgets('an invitation waiting to be accepted offers no nudge', (
      tester,
    ) async {
      // The viewer invited Ama, who has not said yes: waiting, but there is
      // no round to nudge about. The rounds would say otherwise, so only
      // the session's status keeps the nudge away. Its control is the
      // active session in 'a nudge is sent, and says so'.
      sessions = [thisOrThatSession(status: 'invited')];
      cards = {'s1': _card('invited')};
      play = waitingPlay();
      await pumpProbe(tester);

      expect(seen.status, GameLandingStatus.waiting);
      expect(seen.canRemind, isFalse);
    });
  });

  group('the caption is the session\'s own round', () {
    // The card says round 3 of 10 in each of these, so a caption that
    // came from the card instead would read differently.
    Future<String?> captionFor(
      WidgetTester tester, {
      required int currentRound,
      required int totalRounds,
    }) async {
      sessions = [
        thisOrThatSession(currentRound: currentRound, totalRounds: totalRounds),
      ];
      cards = {'s1': _card('active')};
      await pumpProbe(tester);
      expect(seen.status, GameLandingStatus.yourTurn);
      return seen.captionFor(en);
    }

    testWidgets('a round past the last reads as the last', (tester) async {
      expect(
        await captionFor(tester, currentRound: 11, totalRounds: 10),
        'Round 10 of 10',
      );
    });

    testWidgets('a game not yet on its first round reads as round 1', (
      tester,
    ) async {
      expect(
        await captionFor(tester, currentRound: 0, totalRounds: 10),
        'Round 1 of 10',
      );
    });

    testWidgets('a session with no round count keeps the card\'s caption', (
      tester,
    ) async {
      // Nothing to clamp to: the session's own count is unusable, so the
      // card's count stands, rather than the clamp throwing.
      expect(
        await captionFor(tester, currentRound: 3, totalRounds: 0),
        'Round 3 of 10',
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('a session that cannot be read is a fresh start', (tester) async {
    // Not a dead button: the game's own screens resume an open session.
    sessionFails = true;
    await pumpProbe(tester);

    expect(seen.status, GameLandingStatus.fresh);
    expect(seen.sessionId, isNull);
    expect(titles(), contains('Connecting'));
  });

  group('a relationship that cannot be read', () {
    testWidgets('Play says the game could not start, and starts nothing', (
      tester,
    ) async {
      relationshipFailures = 1;
      await pumpPage(tester);
      expect(find.text('Play'), findsOneWidget);

      await tester.tap(find.byType(GamePrimaryButton));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('The game could not start. Try again.'), findsOneWidget);
      verifyNoSessionCreated(repository);
      expect(find.textContaining('opened:'), findsNothing);
    });

    testWidgets('the next tap reads it again, and starts the game', (
      tester,
    ) async {
      // The control that the failed read is not kept: a provider that
      // remembered its error would fail every tap from here on.
      relationshipFailures = 1;
      await pumpPage(tester);
      await tester.tap(find.byType(GamePrimaryButton));
      await tester.pumpAndSettle();
      expect(find.text('The game could not start. Try again.'), findsOneWidget);

      await tester.tap(find.byType(GamePrimaryButton));
      await tester.pumpAndSettle();

      expect(relationshipReads, 2);
      expect(createdTones(repository), ['connecting']);
      expect(
        find.text('opened:thisOrThatSessionRouter:new-session'),
        findsOneWidget,
      );
    });
  });

  group('while the session is being read', () {
    testWidgets('on first open the tone rows are there but start nothing', (
      tester,
    ) async {
      holdSession = Completer<ThisOrThatSession?>();
      await pumpPage(tester);
      expect(reads, 1);
      await scrollTo(tester, '3. Playful');

      await tester.tap(find.text('3. Playful'));
      await tester.pumpAndSettle();
      verifyNoSessionCreated(repository);
      expect(find.textContaining('opened:'), findsNothing);

      // The control: once the read says there is no game, the same tap
      // starts one.
      holdSession!.complete(null);
      holdSession = null;
      await tester.pumpAndSettle();
      expect(find.text('Play'), findsOneWidget);
      await tester.tap(find.text('3. Playful'));
      await tester.pumpAndSettle();
      expect(createdTones(repository), ['playful']);
    });

    testWidgets('an inert tone row looks it and says so', (tester) async {
      final handle = tester.ensureSemantics();
      holdSession = Completer<ThisOrThatSession?>();
      await pumpPage(tester);
      await scrollTo(tester, '3. Playful');

      // Read now: the node is the same object once the row comes alive.
      final inert =
          tester.getSemantics(find.text('3. Playful')).getSemanticsData();
      final inertInk = tester.widget<Text>(find.text('3. Playful')).style;

      holdSession!.complete(null);
      holdSession = null;
      await tester.pumpAndSettle();
      final live =
          tester.getSemantics(find.text('3. Playful')).getSemanticsData();
      final liveInk = tester.widget<Text>(find.text('3. Playful')).style;

      // The control is the same row once the read has answered.
      expect(live.hasFlag(SemanticsFlag.hasEnabledState), isTrue);
      expect(live.hasFlag(SemanticsFlag.isEnabled), isTrue);
      expect(live.hasAction(SemanticsAction.tap), isTrue);
      expect(inert.hasFlag(SemanticsFlag.hasEnabledState), isTrue);
      expect(inert.hasFlag(SemanticsFlag.isEnabled), isFalse);
      expect(inert.hasAction(SemanticsAction.tap), isFalse);
      expect(inertInk?.color, isNotNull);
      expect(inertInk?.color, isNot(liveInk?.color));
      handle.dispose();
    });

    testWidgets('coming back with the re-read still out, no tone row is live '
        'at any frame', (tester) async {
      sessions = [null];
      cards = {'new-session': _card('invited')};
      await pumpPage(tester);
      final tone = tester.getCenter(find.text('1. Connecting'));

      await tester.tap(find.byType(GamePrimaryButton));
      await tester.pumpAndSettle();
      expect(createdTones(repository), ['connecting']);
      expect(
        find.text('opened:thisOrThatSessionRouter:new-session'),
        findsOneWidget,
      );

      // The re-read on coming back stays out while the player taps where a
      // tone row is, frame after frame.
      holdSession = Completer<ThisOrThatSession?>();
      await tester.tap(find.byType(BackButton));
      for (var frame = 0; frame < 60; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        await tester.tapAt(tone);
      }
      await tester.pump();
      expect(reads, 2);
      // One game: Play's, counted above. No tap since started a second.
      verifyNoSessionCreated(repository);
      expect(find.text('1. Connecting'), findsOneWidget);

      holdSession!.complete(
        thisOrThatSession(id: 'new-session', status: 'invited'),
      );
      holdSession = null;
      await tester.pumpAndSettle();

      verifyNoSessionCreated(repository);
      expect(find.text('Waiting for Ama'), findsOneWidget);
    });

    testWidgets('a re-read of a game in progress keeps its state', (
      tester,
    ) async {
      sessions = [thisOrThatSession()];
      cards = {'s1': _card('active')};
      await pumpProbe(tester);
      expect(seen.status, GameLandingStatus.yourTurn);

      holdSession = Completer<ThisOrThatSession?>();
      thisOrThatController.onResume(probeRef);
      // The re-read starts, then the frame that draws it.
      await tester.pump();
      await tester.pump();

      expect(reads, 2, reason: 'the re-read is out');
      expect(seen.status, GameLandingStatus.yourTurn);
      expect(seen.sessionId, 's1');
      expect(seen.captionFor(en), 'Round 3 of 10');
      expect(titles(), ['Your questions', 'Past games', 'From the community']);

      // The control: once the read says there is no game, the tones come.
      holdSession!.complete(null);
      holdSession = null;
      await tester.pumpAndSettle();
      expect(seen.status, GameLandingStatus.fresh);
      expect(titles(), contains('Connecting'));
    });

    testWidgets('a re-read with no game known is loading, its tones inert', (
      tester,
    ) async {
      await pumpProbe(tester);
      expect(seen.status, GameLandingStatus.fresh);
      // The control: the tone rows are live before the re-read.
      final before = thisOrThatController.entries(probeContext, probeRef, seen);
      expect(before, isNotEmpty);
      expect(before.first.title, 'Connecting');
      expect(before.first.onTap, isNotNull);

      holdSession = Completer<ThisOrThatSession?>();
      thisOrThatController.onResume(probeRef);
      await tester.pump();
      await tester.pump();

      expect(seen.status, GameLandingStatus.loading);
      expect(seen.sessionId, isNull);
      final during = thisOrThatController.entries(probeContext, probeRef, seen);
      final tones = during.where((entry) => entry.subtitle != null).toList();
      expect(tones, hasLength(5));
      for (final tone in tones) {
        expect(tone.onTap, isNull, reason: tone.title);
      }
      holdSession!.complete(null);
      holdSession = null;
      await tester.pumpAndSettle();
    });

    testWidgets('on the page, your turn and its round stay drawn while it '
        're-reads', (tester) async {
      sessions = [thisOrThatSession()];
      cards = {
        's1': _card('active', viewerAnswered: false, partnerAnswered: true),
      };
      await pumpPage(tester);
      expect(find.text('Your turn'), findsOneWidget);
      expect(find.text('ROUND 3 OF 10'), findsOneWidget);

      // A partner's move: the session is read again, and the read stalls.
      holdSession = Completer<ThisOrThatSession?>();
      events.add(null);
      for (var frame = 0; frame < 4; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('Your turn'), findsOneWidget, reason: 'frame $frame');
        expect(find.text('ROUND 3 OF 10'), findsOneWidget);
        expect(find.text('Play'), findsNothing);
        expect(find.textContaining('Connecting'), findsNothing);
      }
      expect(reads, 2, reason: 'the re-read is out');
      expect(
        tester.widget<GamePrimaryButton>(find.byType(GamePrimaryButton)).onTap,
        isNotNull,
      );

      // The control: a read that finds no game brings Play and the tones.
      holdSession!.complete(null);
      holdSession = null;
      await tester.pumpAndSettle();
      expect(find.text('Play'), findsOneWidget);
      expect(find.text('ROUND 3 OF 10'), findsNothing);
    });

    testWidgets('on the page, a game waiting on Ama keeps its rows while it '
        're-reads', (tester) async {
      sessions = [thisOrThatSession()];
      cards = {
        's1': _card('active', viewerAnswered: true, partnerAnswered: false),
      };
      play = ThisOrThatPlayState(
        myAnsweredCount: 10,
        partnerAnsweredCount: 6,
        myLockedAt: DateTime.now().subtract(const Duration(hours: 3)),
      );
      await pumpPage(tester);
      // Before the re-read: what must still be there during it.
      expect(find.text('Waiting for Ama'), findsOneWidget);
      expect(find.text('Send a reminder'), findsOneWidget);
      expect(find.text('1. Open game'), findsOneWidget);

      holdSession = Completer<ThisOrThatSession?>();
      events.add(null);
      for (var frame = 0; frame < 4; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('Waiting for Ama'), findsOneWidget);
        expect(find.text('Send a reminder'), findsOneWidget);
        expect(find.text('1. Open game'), findsOneWidget);
      }
      expect(reads, 2, reason: 'the re-read is out');

      await tester.tap(find.text('1. Open game'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('opened:thisOrThatSessionRouter:s1'), findsOneWidget);

      holdSession!.complete(thisOrThatSession());
      holdSession = null;
      await tester.pumpAndSettle();
    });
  });

  group('one start at a time, on the page', () {
    testWidgets('a tone row starts a game in that tone', (tester) async {
      // The control for the test below.
      await pumpPage(tester);
      await scrollTo(tester, '3. Playful');

      await tester.tap(find.text('3. Playful'));
      await tester.pumpAndSettle();

      expect(createdTones(repository), ['playful']);
      expect(
        find.text('opened:thisOrThatSessionRouter:new-session'),
        findsOneWidget,
      );
    });

    testWidgets('a game started from a row opens even when the rows change '
        'meanwhile', (tester) async {
      // The partner starts a game while ours is being created: the page
      // re-reads, the tone rows go, and the row that was tapped with them.
      final creating = Completer<ThisOrThatSession>();
      when(
        () => repository.createSession(
          relationshipId: any(named: 'relationshipId'),
          initiatorId: any(named: 'initiatorId'),
          tone: any(named: 'tone'),
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      ).thenAnswer((_) => creating.future);
      sessions = [null, thisOrThatSession(id: 's1')];
      cards = {
        's1': _card('active', viewerAnswered: false, partnerAnswered: true),
      };
      await pumpPage(tester);
      // Romantic: where its row stood, the new list has a divider, so the
      // row itself is taken out of the page rather than reused for another.
      await scrollTo(tester, '2. Romantic');

      await tester.tap(find.text('2. Romantic'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(createdTones(repository), ['romantic']);

      events.add(null);
      // The event, the re-read session, then its card.
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(reads, 2);
      expect(find.text('Your turn'), findsOneWidget);
      expect(find.text('2. Romantic'), findsNothing);
      // The control: the page did re-read, and still lists the rest.
      expect(
        find.text('1. Your questions', skipOffstage: false),
        findsOneWidget,
      );

      creating.complete(
        thisOrThatSession(
          id: 'new-session',
          tone: 'romantic',
          status: 'invited',
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('opened:thisOrThatSessionRouter:new-session'),
        findsOneWidget,
      );
    });

    testWidgets('taps while an Intimate game is being created start nothing '
        'else', (tester) async {
      final creating = Completer<ThisOrThatSession>();
      when(
        () => repository.createSession(
          relationshipId: any(named: 'relationshipId'),
          initiatorId: any(named: 'initiatorId'),
          tone: any(named: 'tone'),
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      ).thenAnswer((_) => creating.future);
      // A tall phone, nudged up a little: the landing page's artwork
      // pushes the last tone just below the fold, and this test needs the
      // button and the rows on screen together. (Scrolling to the row
      // would now bring it to the top, More games having made the page
      // long enough, and take the button off screen.)
      await pumpPage(tester, surface: widePhone);
      await tester.drag(find.text('3. Playful'), const Offset(0, -150));
      await tester.pumpAndSettle();
      expect(find.text('5. Intimate').hitTestable(), findsOneWidget);
      // The other row and the button this test taps are still on screen,
      // so a tap below that does nothing has landed.
      expect(find.text('3. Playful').hitTestable(), findsOneWidget);
      expect(find.byType(GamePrimaryButton).hitTestable(), findsOneWidget);

      await tester.tap(find.text('5. Intimate'));
      // Not settled: the button spins from the tap on.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Choose Intimate together'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      // Not settled: the button spins while the game is being created.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Choose Intimate together'), findsNothing);

      await tester.tap(find.text('3. Playful'), warnIfMissed: false);
      await tester.tap(find.byType(GamePrimaryButton), warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(createdTones(repository), ['intimate']);
      expect(find.text('Choose Intimate together'), findsNothing);

      creating.complete(
        thisOrThatSession(
          id: 'new-session',
          tone: 'intimate',
          status: 'invited',
        ),
      );
      await tester.pumpAndSettle();

      // One game screen, not one per tap.
      expect(
        find.text(
          'opened:thisOrThatSessionRouter:new-session',
          skipOffstage: false,
        ),
        findsOneWidget,
      );
    });
  });
}
