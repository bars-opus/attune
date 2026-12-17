import 'dart:async';

import 'package:attune/features/games/data/models/game_session.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_play_stats.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import '../platform/support/route_recorder.dart';
import 'support/truth_or_dare_fakes.dart';
import '../support/en.dart';

GameCardState _card(
  String status, {
  bool? viewerAnswered,
  bool? partnerAnswered,
}) {
  return GameCardState(
    gameType: 'truth_or_dare',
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
    final state = truthOrDareController.watchLanding(ref);
    onState(state, context, ref);
    return Scaffold(body: Center(child: Text('status:${state.status.name}')));
  }
}

const truthOrDareController = TruthOrDareController();

const List<String> _toneTitles = [
  'Connecting',
  'Romantic',
  'Playful',
  'Spicy',
  'Intimate',
];

const List<String> _otherTitles = [
  'Your prompts',
  'Past games',
  'From the community',
];

void main() {
  late MockTruthOrDareRepository repository;
  late int reads;

  /// What the session provider answers on each read, oldest first. The
  /// last answer repeats.
  late List<GameSession?> sessions;
  late List<Map<String, dynamic>> recent;
  late Map<String, GameCardState?> cards;

  /// When set, the session read waits on it instead of answering.
  Completer<GameSession?>? holdSession;

  /// How many relationship reads fail before one answers.
  late int relationshipFailures;
  late int relationshipReads;

  late StreamController<void> events;
  late GameLandingState seen;
  late BuildContext probeContext;
  late WidgetRef probeRef;

  setUp(() {
    repository = MockTruthOrDareRepository();
    createSessionAnswers(repository);
    reads = 0;
    sessions = [null];
    recent = [];
    cards = {};
    holdSession = null;
    relationshipFailures = 0;
    relationshipReads = 0;
  });

  List<Override> overrides() => [
    ...truthOrDareOverrides(
      repository: repository,
      relationshipId: () {
        relationshipReads++;
        if (relationshipReads <= relationshipFailures) {
          throw Exception('offline');
        }
        return 'rel-1';
      },
      activeSession: () {
        final hold = holdSession;
        if (hold != null) {
          reads++;
          return hold.future;
        }
        final answer =
            sessions[reads < sessions.length ? reads : sessions.length - 1];
        reads++;
        return answer;
      },
    ),
    hub.recentGamesProvider.overrideWith((ref) async => recent),
    hub.gameSessionEventsProvider.overrideWith((ref) => events.stream),
    gameCardProvider.overrideWith((ref, id) => Stream.value(cards[id])),
    gamePartnerNameProvider.overrideWith((ref) async => 'Ama'),
    // The landing page's stats row reads the relationship too; answered
    // here, so the reads counted above are the controller's own.
    gamePlayStatsProvider.overrideWith(
      (ref, gameType) async => const GamePlayStats(played: 0),
    ),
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
        prefs: await testPrefs(),
        overrides: overrides(),
        routes: truthOrDareStandIns(),
      ),
    );
    // The control for every test here: the session still on its way is
    // loading.
    expect(seen.status, GameLandingStatus.loading);
    await tester.pumpAndSettle();
  }

  Future<void> pumpPage(WidgetTester tester) async {
    useSurface(tester, phone);
    listenToEvents();
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const GameLandingPage(gameType: 'truth_or_dare'),
        prefs: await testPrefs(),
        overrides: overrides(),
        routes: truthOrDareStandIns(),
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
    final entries = truthOrDareController.entries(probeContext, probeRef, seen);
    return [for (final entry in entries) entry.title];
  }

  Future<void> tapEntry(WidgetTester tester, String title) async {
    final entries = truthOrDareController.entries(probeContext, probeRef, seen);
    expect(entries, isNotEmpty);
    await entries.firstWhere((entry) => entry.title == title).onTap!(
      probeContext,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('no game: Play, with the five tones first', (tester) async {
    await pumpProbe(tester);

    expect(seen.status, GameLandingStatus.fresh);
    expect(titles(), [..._toneTitles, ..._otherTitles]);
    final entries = truthOrDareController.entries(probeContext, probeRef, seen);
    expect(entries.first.subtitle, 'Warm questions and gentle dares');
    expect(
      entries[4].subtitle,
      'Adult prompts, and each of you is asked first',
    );
  });

  testWidgets('a game in progress hides the tones and keeps the rest', (
    tester,
  ) async {
    sessions = [truthOrDareSession()];
    cards = {'s1': _card('active')};
    await pumpProbe(tester);

    expect(seen.status, GameLandingStatus.yourTurn);
    expect(seen.sessionId, 's1');
    expect(seen.captionFor(en), 'Round 3 of 10');
    expect(titles(), _otherTitles);
  });

  testWidgets('Play starts a Connecting game and opens it', (tester) async {
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.fresh);

    await truthOrDareController.onPrimary(probeContext, probeRef, seen);
    await tester.pumpAndSettle();

    expect(createdTones(repository), ['connecting']);
    expect(
      find.text('opened:truthOrDareSessionRouter:new-session'),
      findsOneWidget,
    );
  });

  testWidgets('a tone row starts a game in that tone', (tester) async {
    await pumpProbe(tester);

    await tapEntry(tester, 'Playful');

    expect(createdTones(repository), ['playful']);
    expect(
      find.text('opened:truthOrDareSessionRouter:new-session'),
      findsOneWidget,
    );
  });

  testWidgets('two taps on a tone row in one frame start one game', (
    tester,
  ) async {
    // Review Focus 2, through the real page: the page takes no other tap
    // until a row's start has completed.
    await pumpPage(tester);
    await scrollTo(tester, '3. Playful');

    await tester.tap(find.text('3. Playful'));
    await tester.tap(find.text('3. Playful'));
    await tester.pumpAndSettle();

    expect(createdTones(repository), ['playful']);
    // One game screen, not one per tap.
    expect(
      find.text(
        'opened:truthOrDareSessionRouter:new-session',
        skipOffstage: false,
      ),
      findsOneWidget,
    );

    // The control: once the first start has run, back on the page, the same
    // row starts a game again.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await scrollTo(tester, '3. Playful');
    await tester.tap(find.text('3. Playful'));
    await tester.pumpAndSettle();

    expect(createdTones(repository), ['playful']);
    expect(
      find.text('opened:truthOrDareSessionRouter:new-session'),
      findsOneWidget,
    );
  });

  testWidgets('two taps on Play in one frame start one game', (tester) async {
    // Through the real page and Truth or Dare's own Play: no frame between
    // the taps, so the button has not been drawn busy for the second.
    await pumpPage(tester);
    final play = find.widgetWithText(GamePrimaryButton, GameStrings.play);
    expect(play, findsOneWidget);

    await tester.tap(play);
    await tester.tap(play);
    await tester.pumpAndSettle();

    expect(createdTones(repository), ['connecting']);
    // One game screen, not one per tap.
    expect(
      find.text(
        'opened:truthOrDareSessionRouter:new-session',
        skipOffstage: false,
      ),
      findsOneWidget,
    );

    // The control: once the first start has run, back on the page, Play
    // starts a game again.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(play);
    await tester.pumpAndSettle();

    expect(createdTones(repository), ['connecting']);
    expect(
      find.text('opened:truthOrDareSessionRouter:new-session'),
      findsOneWidget,
    );
  });

  testWidgets('a game started from a row opens even when the rows change '
      'meanwhile', (tester) async {
    // The partner starts a game while ours is being created: the page
    // re-reads, the tone rows go, and the row that was tapped with them.
    // The start opens the game from the page's context, which stays.
    final creating = Completer<GameSession>();
    when(
      () => repository.createSession(
        relationshipId: any(named: 'relationshipId'),
        initiatorId: any(named: 'initiatorId'),
        tone: any(named: 'tone'),
        idempotencyKey: any(named: 'idempotencyKey'),
      ),
    ).thenAnswer((_) => creating.future);
    sessions = [null, truthOrDareSession(id: 's1')];
    cards = {
      's1': _card('active', viewerAnswered: false, partnerAnswered: true),
    };
    await pumpPage(tester);
    // Romantic: where its row stood, the new list has no row, so the row
    // itself is taken out of the page rather than reused for another.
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
    expect(find.text('1. Your prompts', skipOffstage: false), findsOneWidget);

    creating.complete(
      truthOrDareSession(
        id: 'new-session',
        tone: 'romantic',
        status: 'invited',
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('opened:truthOrDareSessionRouter:new-session'),
      findsOneWidget,
    );
  });

  group('Play decides by the status, never by the id', () {
    // A fresh or finished state can carry the id of a session that is over:
    // Play and Play again start a new game rather than reopen it.
    for (final status in [
      GameLandingStatus.finished,
      GameLandingStatus.fresh,
    ]) {
      testWidgets('${status.name} with an old id starts a new game', (
        tester,
      ) async {
        await pumpProbe(tester);

        await truthOrDareController.onPrimary(
          probeContext,
          probeRef,
          GameLandingState(status: status, sessionId: 'old'),
        );
        await tester.pumpAndSettle();

        expect(createdTones(repository), ['connecting']);
        expect(
          find.text('opened:truthOrDareSessionRouter:new-session'),
          findsOneWidget,
        );
        // The control is the test below, where the same id is opened.
        expect(
          find.text('opened:truthOrDareSessionRouter:old', skipOffstage: false),
          findsNothing,
        );
      });
    }

    testWidgets('your turn with the same id opens it and starts nothing', (
      tester,
    ) async {
      await pumpProbe(tester);

      await truthOrDareController.onPrimary(
        probeContext,
        probeRef,
        const GameLandingState(
          status: GameLandingStatus.yourTurn,
          sessionId: 'old',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('opened:truthOrDareSessionRouter:old'), findsOneWidget);
      // The control is the two tests above, where Play starts a game.
      verifyNoSessionCreated(repository);
    });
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
      expect(
        find.text('Could not start Truth or Dare right now.'),
        findsOneWidget,
      );
      // The controls are the next test, where the same tap starts and opens
      // the game.
      verifyNoSessionCreated(repository);
      expect(find.textContaining('opened:'), findsNothing);
      // Meanwhile the page is as it was: Play, ready for another tap, with
      // the tones under it.
      expect(
        tester.widget<GamePrimaryButton>(find.byType(GamePrimaryButton)).onTap,
        isNotNull,
      );
      expect(find.text('Play'), findsOneWidget);
      expect(find.text('1. Connecting'), findsOneWidget);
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
      expect(
        find.text('Could not start Truth or Dare right now.'),
        findsOneWidget,
      );

      await tester.tap(find.byType(GamePrimaryButton));
      await tester.pumpAndSettle();

      expect(relationshipReads, 2);
      expect(createdTones(repository), ['connecting']);
      expect(
        find.text('opened:truthOrDareSessionRouter:new-session'),
        findsOneWidget,
      );
    });
  });

  testWidgets('Your turn opens the game in progress and starts nothing', (
    tester,
  ) async {
    sessions = [truthOrDareSession()];
    cards = {'s1': _card('active')};
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.yourTurn);

    await truthOrDareController.onPrimary(probeContext, probeRef, seen);
    await tester.pumpAndSettle();

    // The control is 'Play starts a Connecting game and opens it', where
    // the same call starts one.
    verifyNoSessionCreated(repository);
    expect(find.text('opened:truthOrDareSessionRouter:s1'), findsOneWidget);
  });

  testWidgets('a re-read keeps a game in progress on screen', (tester) async {
    sessions = [truthOrDareSession()];
    cards = {'s1': _card('active')};
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.yourTurn);

    holdSession = Completer<GameSession?>();
    truthOrDareController.onResume(probeRef);
    // The re-read starts, then the frame that draws it.
    await tester.pump();
    await tester.pump();

    expect(reads, 2, reason: 'the re-read is out');
    expect(seen.status, GameLandingStatus.yourTurn);
    expect(seen.sessionId, 's1');
    expect(seen.captionFor(en), 'Round 3 of 10');
    expect(titles(), _otherTitles);

    // The read finds no game: the tones come, and they are live.
    holdSession!.complete(null);
    holdSession = null;
    await tester.pumpAndSettle();
    expect(seen.status, GameLandingStatus.fresh);
    final live = truthOrDareController.entries(probeContext, probeRef, seen);
    expect(live, isNotEmpty);
    expect(live.first.title, 'Connecting');
    expect(live.first.onTap, isNotNull);

    // The control: a re-read that knows of no game is loading, and its
    // tone rows are drawn inert.
    holdSession = Completer<GameSession?>();
    truthOrDareController.onResume(probeRef);
    await tester.pump();
    await tester.pump();
    expect(reads, 3);
    expect(seen.status, GameLandingStatus.loading);
    expect(seen.sessionId, isNull);
    final during = truthOrDareController.entries(probeContext, probeRef, seen);
    final tones = during.where((entry) => entry.subtitle != null).toList();
    expect(tones, hasLength(5));
    for (final tone in tones) {
      expect(tone.onTap, isNull, reason: tone.title);
    }
    // A row drawn from the last read, tapped while this one is out, starts
    // nothing either: the read is asked again at the tap. The control is
    // 'a tone row starts a game in that tone', where the same tap on a row
    // with no read out starts and opens a game.
    await live.first.onTap!(probeContext);
    await tester.pump();
    verifyNoSessionCreated(repository);

    holdSession!.complete(null);
    holdSession = null;
    await tester.pumpAndSettle();
    expect(find.textContaining('opened:'), findsNothing);
  });

  testWidgets('the round caption never passes the last round', (tester) async {
    // The card says round 3 of 10, so a caption from the card would read
    // differently.
    sessions = [truthOrDareSession(currentRound: 11, totalRounds: 10)];
    cards = {'s1': _card('active')};
    await pumpProbe(tester);

    expect(seen.status, GameLandingStatus.yourTurn);
    expect(seen.captionFor(en), 'Round 10 of 10');
  });

  testWidgets('after a finished game the button offers another', (
    tester,
  ) async {
    recent = [
      {'id': 'old', 'game_type': 'truth_or_dare', 'status': 'completed'},
      {'id': 'older', 'game_type': 'this_or_that', 'status': 'completed'},
    ];
    await pumpProbe(tester);

    expect(seen.status, GameLandingStatus.finished);
    // Play again starts a new game; it does not reopen the old one.
    await truthOrDareController.onPrimary(probeContext, probeRef, seen);
    await tester.pumpAndSettle();
    expect(createdTones(repository), ['connecting']);
    expect(
      find.text('opened:truthOrDareSessionRouter:new-session'),
      findsOneWidget,
    );
  });

  testWidgets('another game finishing last is not this one finishing', (
    tester,
  ) async {
    // The control for the test above.
    recent = [
      {'id': 'older', 'game_type': 'this_or_that', 'status': 'completed'},
      {'id': 'old', 'game_type': 'truth_or_dare', 'status': 'completed'},
    ];
    await pumpProbe(tester);

    expect(seen.status, GameLandingStatus.fresh);
  });

  testWidgets('a game in progress whose card names nobody says Open game, '
      'and one that names the viewer says Your turn', (tester) async {
    // The card carries no flags: no row, or a failed read.
    sessions = [truthOrDareSession()];
    cards = {'s1': _card('active')};
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.yourTurn);
    expect(seen.moveKnown, isFalse);
    expect(landingAction(seen, en).label, 'Open game');
    expect(seen.captionFor(en), 'Round 3 of 10');

    // The control: the server named the viewer.
    await tester.pumpWidget(const SizedBox());
    sessions = [truthOrDareSession()];
    cards = {
      's1': _card('active', viewerAnswered: false, partnerAnswered: true),
    };
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.yourTurn);
    expect(seen.moveKnown, isTrue);
    expect(landingAction(seen, en).label, 'Your turn');
  });

  testWidgets('coming back re-reads where the game stands', (tester) async {
    // Through the real page. The session provider answers 'none' the first
    // time and an active session the second.
    sessions = [null, truthOrDareSession()];
    cards = {
      's1': _card('active', viewerAnswered: false, partnerAnswered: true),
    };
    await pumpPage(tester);
    expect(reads, 1);
    expect(find.text('Play'), findsOneWidget);

    await tester.tap(find.byType(GamePrimaryButton));
    await tester.pumpAndSettle();
    expect(
      find.text('opened:truthOrDareSessionRouter:new-session'),
      findsOneWidget,
    );
    expect(reads, 1, reason: 'covered, not back yet');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(reads, 2);
    expect(find.text('Your turn'), findsOneWidget);
    expect(find.text('ROUND 3 OF 10'), findsOneWidget);
  });

  testWidgets('a partner\'s move refreshes it', (tester) async {
    sessions = [
      null,
      truthOrDareSession(initiatorId: 'user-b', status: 'invited'),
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

  testWidgets('the rows open the prompts, past games and the community feed', (
    tester,
  ) async {
    await pumpProbe(tester);

    const expected = {
      'Your prompts': 'opened:customTruthOrDareList:',
      'Past games': 'opened:truthOrDareHistory:',
      // What CommunityQuestionsEntry(typeFilter: 'Truth') pushes.
      'From the community': 'opened:communityFeed:Truth',
    };
    expect(expected, isNotEmpty);
    for (final row in expected.entries) {
      await tapEntry(tester, row.key);
      expect(find.text(row.value), findsOneWidget, reason: row.key);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('status:fresh'), findsOneWidget);
    }
    // None of them starts a game. The control is 'a tone row starts a game
    // in that tone', where a tone row does.
    verifyNoSessionCreated(repository);
  });

  test('an unknown partner is "your partner", never "Partner"', () {
    expect(GameStrings.partnerLabel(null), 'your partner');
    expect(GameStrings.partnerLabel(''), 'your partner');
    expect(GameStrings.partnerLabel('  '), 'your partner');
    expect(GameStrings.partnerLabel('Partner'), 'your partner');
    expect(
      GameStrings.partnerLabel('Partner', sentenceStart: true),
      'Your partner',
    );
    // The control: a real name comes back as given, at either place.
    expect(GameStrings.partnerLabel('Ama'), 'Ama');
    expect(GameStrings.partnerLabel('Ama', sentenceStart: true), 'Ama');
    expect(GameStrings.partnerKnown('Ama'), isTrue);
    expect(GameStrings.partnerKnown('Partner'), isFalse);
    expect(GameStrings.partnerKnown(null), isFalse);
  });
}
