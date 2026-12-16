import 'dart:async';

import 'package:attune/core/providers/locale_provider.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_chapter.dart';
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_journey.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_completed_chapters.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart'
    show supabaseClientProvider;
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_entry_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:attune/features/games/thirty_six_questions/thirty_six_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/route_recorder.dart';
import 'support/quietly.dart';
import 'support/thirty_six_account.dart';
import 'support/thirty_six_completion_support.dart';
import 'support/thirty_six_fakes.dart';
import 'support/shell_screens.dart';
import 'support/thirty_six_landing_support.dart';
import '../support/en.dart';

const thirtySixController = ThirtySixController();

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
    final state = thirtySixController.watchLanding(ref);
    onState(state, context, ref);
    return Scaffold(body: Center(child: Text('status:${state.status.name}')));
  }
}

/// A page with one button that opens the landing page, so it can be opened
/// a second time in the same app run.
class _Opener extends StatelessWidget {
  const _Opener();

  static const String label = 'open 36 Questions';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => context.push('/landing'),
          child: const Text(label),
        ),
      ),
    );
  }
}

const List<String> _chapterTitles = [
  'Chapter 1: Warm Up',
  'Chapter 2: Deeper',
  'Chapter 3: Vulnerable',
];

/// The landing page of 36 Questions: its button, its rows, where the couple
/// stands and how it is read again; the old entry route.
void main() {
  setUpAll(loadGameTestFonts);

  const failed = GameStrings.notThrough;
  const inviteAma = 'Invite Ama to Chapter 2?';
  const newJourney = 'Start a new journey?';

  late MockThirtySixQuestionRepository repository;
  late FakeThirtySixSessionCalls calls;
  late ControlledLive live;
  late StreamController<void> events;

  /// What getActiveJourney answers: the journey in progress, or none.
  late ThirtySixQuestionJourney? journey;

  /// What getJourneyChapters answers: the newest session per chapter.
  late List<ThirtySixQuestionChapter> chapters;

  /// The couple's journeys, newest first, when none is in progress.
  late List<ThirtySixQuestionJourney> journeys;

  /// How many times where the couple stands was read (each read asks
  /// getActiveJourney once).
  late int standingReads;

  /// While set, a read of where the couple stands waits on it.
  Completer<void>? holdStanding;

  /// How many reads of where the couple stands fail before one answers.
  late int standingFailures;

  late String? partnerName;
  late FutureOr<String?> Function() relationship;

  late int journeysMade;
  late int journeyFailures;
  late List<int> invited;
  late int acceptCalls;
  /// The journeys whose completed chapters were read, in order.
  late List<String> completedAsked;

  late GameLandingState seen;
  late BuildContext probeContext;
  late WidgetRef probeRef;

  setUp(() {
    repository = MockThirtySixQuestionRepository();
    calls = FakeThirtySixSessionCalls();
    live = ControlledLive();
    events = StreamController<void>.broadcast();
    journey = null;
    chapters = [];
    journeys = [];
    standingReads = 0;
    holdStanding = null;
    standingFailures = 0;
    partnerName = 'Ama';
    relationship = () => 'rel-1';
    journeysMade = 0;
    journeyFailures = 0;
    acceptCalls = 0;
    completedAsked = [];

    when(() => repository.getActiveJourney(any())).thenAnswer((_) async {
      standingReads++;
      final hold = holdStanding;
      if (hold != null) await hold.future;
      if (standingFailures > 0) {
        standingFailures--;
        throw Exception('offline');
      }
      return journey;
    });
    when(
      () => repository.getJourneyChapters(any()),
    ).thenAnswer((_) async => List.of(chapters));
    when(
      () => repository.createJourney(
        relationshipId: any(named: 'relationshipId'),
      ),
    ).thenAnswer((_) async {
      journeysMade++;
      if (journeyFailures > 0) {
        journeyFailures--;
        throw Exception('offline');
      }
      return thirtySixJourney(id: 'j-new');
    });
    invited = stubThirtySixInvite(repository, sessionId: 'new-session');
  });
  tearDown(() async {
    await live.close();
    await events.close();
  });

  /// With [account], the game's ids and the partner's name are read
  /// through it, at their production bodies.
  List<Override> overrides({ThirtySixSwitchingAccount? account}) => [
    ...thirtySixOverrides(
      repository: repository,
      calls: calls,
      partnerName: partnerName,
      relationshipId: () => relationship(),
      journeys: () => List.of(journeys),
      account: account,
    ),
    live.override,
    FakeThirtySixRoundPoll().override,
    hub.gameSessionEventsProvider.overrideWith((ref) => events.stream),
    currentLocaleProvider.overrideWithValue(const Locale('en')),
    thirtySixCompletedChaptersProvider.overrideWith((ref, journeyId) async {
      completedAsked.add(journeyId);
      return const {1: 'done-1', 2: 'done-2', 3: 'done-3'};
    }),
    // Last: the poll's client above would otherwise stand in for it.
    if (account != null)
      supabaseClientProvider.overrideWithValue(account.client),
  ];

  /// [snapshot] is the chapter in play, s1 unless it says otherwise; the
  /// chapters before it are completed (done-1, done-2).
  void standAt(ThirtySixChapterSnapshot snapshot) {
    journey = thirtySixJourney(completed: snapshot.chapter - 1);
    chapters = [
      for (var number = 1; number < snapshot.chapter; number++)
        thirtySixChapter(
          sessionId: 'done-$number',
          chapterNumber: number,
          status: 'completed',
        ),
      thirtySixChapter(
        sessionId: snapshot.sessionId,
        chapterNumber: snapshot.chapter,
        status: snapshot.status == 'invited' ? 'invited' : 'active',
      ),
    ];
    calls.snapshots[snapshot.sessionId] = snapshot;
  }

  /// A journey with its first [done] chapters completed and none in play.
  void between(int done) {
    journey = thirtySixJourney(completed: done);
    chapters = [
      for (var number = 1; number <= done; number++)
        thirtySixChapter(
          sessionId: 'done-$number',
          chapterNumber: number,
          status: 'completed',
        ),
    ];
  }

  /// Chapter 2, four answered by each: the question for round 5.
  ThirtySixChapterSnapshot onQuestion5() =>
      thirtySixSnapshot(chapter: 2, mine: 4, revealed: 4);

  /// Chapter 2, all twelve answered by the viewer, five revealed.
  ThirtySixChapterSnapshot partnerBehind() =>
      thirtySixSnapshot(chapter: 2, mine: 12, revealed: 5);

  void acceptAnswers([FutureOr<void> Function()? answer]) {
    when(
      () => repository.acceptChapterInvitation(
        sessionId: any(named: 'sessionId'),
      ),
    ).thenAnswer((_) async {
      acceptCalls++;
      await answer?.call();
      return thirtySixChapter(chapterNumber: 2, status: 'active');
    });
  }

  void verifyNothingWritten() {
    verifyNever(
      () => repository.createJourney(
        relationshipId: any(named: 'relationshipId'),
      ),
    );
    verifyNever(
      () => repository.sendContinuationInvite(
        journeyId: any(named: 'journeyId'),
        relationshipId: any(named: 'relationshipId'),
        initiatorId: any(named: 'initiatorId'),
        chapter: any(named: 'chapter'),
        locale: any(named: 'locale'),
      ),
    );
    verifyNever(
      () => repository.acceptChapterInvitation(
        sessionId: any(named: 'sessionId'),
      ),
    );
  }

  Future<void> pumpProbe(WidgetTester tester) async {
    useSurface(tester, phone);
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
        routes: thirtySixStandIns(),
      ),
    );
    // The control for every test here: where the couple stands, still on
    // its way, is loading.
    expect(seen.status, GameLandingStatus.loading);
    await tester.pumpAndSettle();
  }

  Future<void> pumpPage(
    WidgetTester tester, {
    bool realRouter = false,
    bool fireAtOnce = false,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const GameLandingPage(gameType: '36_questions'),
        prefs: await testPrefs(),
        overrides: overrides(),
        routes: thirtySixStandIns(realRouter: realRouter),
      ),
    );
    if (fireAtOnce) {
      // As on a phone: a live event lands just after the opening read. The
      // page listens to the chapter once where the couple stands is known,
      // a frame after the first.
      await tester.pump();
      live.fire();
    }
    await tester.pumpAndSettle();
  }

  /// Opens the real router from the page's button, and lets its live
  /// channel speak as it subscribes.
  Future<void> tapPrimaryIntoRouter(WidgetTester tester) async {
    await tester.tap(find.byType(GamePrimaryButton));
    await tester.pump();
    await tester.pump();
    live.fire();
    await tester.pumpAndSettle();
  }

  /// A dialog opening or closing over the page. Not settled: the page's
  /// button is drawn busy, and turning, while the start that asked waits.
  Future<void> dialogMoves(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  GamePrimaryButton primary(WidgetTester tester) =>
      tester.widget<GamePrimaryButton>(find.byType(GamePrimaryButton));

  List<GameEntry> rows() =>
      thirtySixController.entries(probeContext, probeRef, seen);

  List<String> titles() => [for (final entry in rows()) entry.title];

  GameEntry row(String title) {
    final entries = rows();
    expect(entries, isNotEmpty);
    return entries.firstWhere((entry) => entry.title == title);
  }

  Future<void> tapRow(WidgetTester tester, String title) async {
    await row(title).onTap!(probeContext);
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  testWidgets('no journey: Play, with Chapter 1 to start and the others '
      'waiting', (tester) async {
    await pumpProbe(tester);

    expect(seen.status, GameLandingStatus.fresh);
    expect(seen.captionFor(en), isNull);
    // No journey, none before it: no Your journey row.
    expect(titles(), [..._chapterTitles, 'From the community']);
    final entries = rows();
    expect(entries[0].subtitle, 'Start here');
    expect(entries[0].onTap, isNotNull);
    expect(entries[1].subtitle, 'After Chapter 1');
    expect(entries[1].onTap, isNull);
    expect(entries[2].subtitle, 'After Chapter 2');
    expect(entries[2].onTap, isNull);
    // The control: the community row is live.
    expect(entries[3].onTap, isNotNull);
  });

  testWidgets('Play starts a journey and opens its first chapter', (
    tester,
  ) async {
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.fresh);

    await thirtySixController.onPrimary(probeContext, probeRef, seen);
    await tester.pumpAndSettle();

    // The first Play asks nothing (decision 6).
    expect(find.byType(Dialog), findsNothing);
    expect(journeysMade, 1);
    expect(invited, [1]);
    expect(find.text('opened:thirtySixSession:new-session'), findsOneWidget);
  });

  testWidgets('Chapter 1\'s row starts a journey as Play does', (tester) async {
    await pumpProbe(tester);

    await tapRow(tester, 'Chapter 1: Warm Up');

    expect(journeysMade, 1);
    expect(invited, [1]);
    expect(find.text('opened:thirtySixSession:new-session'), findsOneWidget);
  });

  testWidgets('two taps on Play start one journey', (tester) async {
    // Review Focus 6, through the real page: no frame between the taps.
    await pumpPage(tester);
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);

    await tester.tap(find.byType(GamePrimaryButton));
    await tester.tap(find.byType(GamePrimaryButton));
    await tester.pumpAndSettle();

    expect(journeysMade, 1);
    expect(invited, [1]);
    expect(
      find.text('opened:thirtySixSession:new-session', skipOffstage: false),
      findsOneWidget,
    );

    // The control: back on the page, Play starts again.
    await back(tester);
    await tester.tap(find.byType(GamePrimaryButton));
    await tester.pumpAndSettle();
    expect(journeysMade, 2);
    expect(find.text('opened:thirtySixSession:new-session'), findsOneWidget);
  });

  testWidgets('a question to answer is Your turn, with where it stands', (
    tester,
  ) async {
    standAt(onQuestion5());
    await pumpPage(tester);

    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);
    expect(find.text('CHAPTER 2 · QUESTION 5 OF 12'), findsOneWidget);
    expect(primary(tester).onTap, isNotNull);
  });

  testWidgets('the inviter can answer before the partner joins', (
    tester,
  ) async {
    standAt(thirtySixSentSnapshot());
    await pumpProbe(tester);

    expect(seen.status, GameLandingStatus.yourTurn);
    expect(seen.sessionId, 's1');
    expect(seen.captionFor(en), 'Chapter 2 · Question 1 of 12');

    await thirtySixController.onPrimary(probeContext, probeRef, seen);
    await tester.pumpAndSettle();

    expect(find.text('opened:thirtySixSession:s1'), findsOneWidget);
    // The control is 'Join accepts, then opens the chapter', where the
    // partner's invitation is accepted.
    verifyNothingWritten();
  });

  testWidgets('all answered and the partner behind: Waiting for Ama, and '
      'Open game opens it', (tester) async {
    standAt(partnerBehind());
    await pumpPage(tester);

    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
    expect(primary(tester).onTap, isNull);
    expect(find.text('CHAPTER 2 · ALL 12 ANSWERED'), findsOneWidget);

    await tester.tap(find.text('Open game'));
    await tester.pumpAndSettle();

    expect(find.text('opened:thirtySixSession:s1'), findsOneWidget);
    verifyNothingWritten();
  });

  testWidgets('an unknown partner is "Waiting for your partner"', (
    tester,
  ) async {
    // Review Focus 10. The control is the test above, where the name is
    // known.
    partnerName = null;
    standAt(partnerBehind());
    await pumpPage(tester);

    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for your partner'),
      findsOneWidget,
    );
    expect(find.textContaining('Partner'), findsNothing);
  });

  testWidgets('Join accepts, then opens the chapter', (tester) async {
    // Decision 9: a chapter becomes active only when it is accepted.
    standAt(thirtySixInvitedSnapshot());
    acceptAnswers();
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.invited);
    expect(seen.captionFor(en), 'Chapter 2 · 12 questions');

    await thirtySixController.onPrimary(probeContext, probeRef, seen);
    await tester.pumpAndSettle();

    verify(() => repository.acceptChapterInvitation(sessionId: 's1')).called(1);
    expect(find.text('opened:thirtySixSession:s1'), findsOneWidget);
    final container = ProviderScope.containerOf(probeContext);
    expect(container.read(thirtySixJoinFailedProvider('s1')), isFalse);
  });

  testWidgets('a Join that fails opens the chapter on its invitation, with '
      'the failure line showing, and Join there tries again', (tester) async {
    standAt(thirtySixInvitedSnapshot());
    var fail = true;
    acceptAnswers(() {
      if (fail) throw Exception('offline');
      calls.snapshots['s1'] = thirtySixJoinedSnapshot();
    });
    await pumpPage(tester, realRouter: true);
    expect(find.widgetWithText(GamePrimaryButton, 'Join'), findsOneWidget);
    // The control: nothing has failed yet.
    expect(find.text(failed), findsNothing);

    final said = await quietly(() => tapPrimaryIntoRouter(tester));

    expect(said.where((line) => line.contains('Join failed')), hasLength(1));
    expect(acceptCalls, 1);
    expect(find.text('Ama invited you to Chapter 2: Deeper'), findsOneWidget);
    expect(find.text(failed), findsOneWidget);
    expect(find.textContaining('offline'), findsNothing);
    final join = find.widgetWithText(GamePrimaryButton, 'Join');
    expect(join, findsOneWidget);
    expect(
      tester.getRect(find.text(failed)).bottom,
      lessThanOrEqualTo(tester.getRect(join).top),
      reason: 'the failure line is above Join',
    );

    fail = false;
    await tester.tap(join);
    await tester.pumpAndSettle();
    expect(acceptCalls, 2);
    expect(find.text('Begin'), findsOneWidget);
    expect(find.text(failed), findsNothing);
  });

  testWidgets('a start that fails says so on the page, opens nothing, '
      're-reads nothing, and Play works again', (tester) async {
    // Rule 1, Review Focus 3.
    journeyFailures = 1;
    await pumpPage(tester);
    expect(standingReads, 1);

    final said = await quietly(() async {
      await tester.tap(find.byType(GamePrimaryButton));
      await tester.pumpAndSettle();
    });

    expect(
      said.where((line) => line.contains('the start failed')),
      hasLength(1),
    );
    expect(tester.takeException(), isNull);
    // The journey was not made: no invitation was ever sent (F7).
    expect(find.text(failed), findsOneWidget);
    expect(
      find.text('The invitation could not be sent. Try again.'),
      findsNothing,
    );
    expect(find.textContaining('offline'), findsNothing);
    expect(find.textContaining('opened:'), findsNothing);
    // Read once by the start itself, before it wrote; nothing after the
    // failure, and no chapter at all.
    expect(standingReads, 2);
    expect(calls.reads, isEmpty);
    expect(primary(tester).onTap, isNotNull);
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);

    // The control: the next tap starts and opens the journey.
    await tester.tap(find.byType(GamePrimaryButton));
    await tester.pumpAndSettle();
    expect(journeysMade, 2);
    expect(find.text('opened:thirtySixSession:new-session'), findsOneWidget);
  });

  testWidgets('a start that worked, and the new chapter cannot be read: the '
      'router\'s error with Try again', (tester) async {
    // Rule 2, through the real router.
    calls.failReads = 1000;
    await pumpPage(tester, realRouter: true);

    await tapPrimaryIntoRouter(tester);

    expect(journeysMade, 1);
    expect(invited, [1]);
    expect(calls.reads, contains('new-session'));
    expect(find.text('Something went wrong.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    // Not the page with a live Play under it.
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsNothing);
  });

  testWidgets('with no relationship, Play says so and starts nothing', (
    tester,
  ) async {
    relationship = () => null;
    await pumpPage(tester);
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);

    final said = await quietly(() async {
      await tester.tap(find.byType(GamePrimaryButton));
      await tester.pumpAndSettle();
    });

    expect(
      said.where((line) => line.contains('the start failed')),
      hasLength(1),
    );
    expect(
      find.text('Games unlock only for an active relationship.'),
      findsOneWidget,
    );
    expect(find.textContaining('opened:'), findsNothing);
    verifyNothingWritten();
  });

  for (final (name, title) in [
    ('Ama', inviteAma),
    (null, 'Invite your partner to Chapter 2?'),
  ]) {
    testWidgets('between chapters, Play asks before it invites '
        '(partner ${name ?? 'unknown'})', (tester) async {
      // Decision 6. The partner's name is the page's: it is watched, so
      // the dialog names them; unknown, it is "your partner".
      partnerName = name;
      between(1);
      await pumpPage(tester);
      expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);
      expect(find.text('CHAPTER 2 IS NEXT'), findsOneWidget);

      await tester.tap(find.byType(GamePrimaryButton));
      await dialogMoves(tester);
      expect(find.text(title), findsOneWidget);
      expect(
        find.text('Chapter 2: Deeper. 12 questions, about 20 minutes.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(invited, isEmpty);
      expect(find.textContaining('opened:'), findsNothing);
      // Said no: nothing to say about it.
      expect(find.byType(SnackBar), findsNothing);

      // The control: asked again and said yes, the invitation goes.
      await tester.tap(find.byType(GamePrimaryButton));
      await dialogMoves(tester);
      await tester.tap(find.text('Send invitation'));
      await tester.pumpAndSettle();
      expect(invited, [2]);
      expect(journeysMade, 0);
      expect(find.text('opened:thirtySixSession:new-session'), findsOneWidget);
    });
  }

  testWidgets('after a finished journey, Play again asks before it starts '
      'another', (tester) async {
    // Decision 6.
    journeys = [thirtySixJourney(id: 'j-old', status: 'completed')];
    await pumpPage(tester);
    expect(
      find.widgetWithText(GamePrimaryButton, 'Play again'),
      findsOneWidget,
    );

    await tester.tap(find.byType(GamePrimaryButton));
    await dialogMoves(tester);
    expect(find.text(newJourney), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(journeysMade, 0);
    expect(find.textContaining('opened:'), findsNothing);

    await tester.tap(find.byType(GamePrimaryButton));
    await dialogMoves(tester);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(journeysMade, 1);
    expect(invited, [1]);
    expect(find.text('opened:thirtySixSession:new-session'), findsOneWidget);
  });

  testWidgets('a read that failed and then works still asks before a second '
      'journey', (tester) async {
    // The page knows nothing, so it says Play; the start's own read finds
    // the last journey completed, and a second one is asked for.
    journeys = [thirtySixJourney(id: 'j-old', status: 'completed')];
    standingFailures = 1;
    await pumpPage(tester);
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);

    await tester.tap(find.byType(GamePrimaryButton));
    await dialogMoves(tester);
    expect(find.text(newJourney), findsOneWidget);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(journeysMade, 0);
    expect(invited, isEmpty);
    expect(find.textContaining('opened:', skipOffstage: false), findsNothing);
    // The control is 'Play starts a journey and opens its first chapter',
    // where no journey was ever finished and nothing is asked.
  });

  testWidgets('after a finished journey, Chapter 1\'s row asks before it starts '
      'another', (tester) async {
    journeys = [thirtySixJourney(id: 'j-old', status: 'completed')];
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.finished);
    expect(row('Chapter 1: Warm Up').subtitle, 'Start here');

    final tapping = Future.sync(
      () => row('Chapter 1: Warm Up').onTap!(probeContext),
    );
    await dialogMoves(tester);
    expect(find.text(newJourney), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    await tapping;

    expect(journeysMade, 0);
    expect(find.textContaining('opened:'), findsNothing);
    // The control is 'Chapter 1\'s row starts a journey as Play does', where
    // no journey was finished and nothing is asked.
  });

  testWidgets('waiting opens the chapter and writes nothing', (tester) async {
    // The page's button is inert while waiting; a direct call still opens
    // the session by its status.
    await pumpProbe(tester);

    await thirtySixController.onPrimary(
      probeContext,
      probeRef,
      const GameLandingState(status: GameLandingStatus.waiting, sessionId: 'w1'),
    );
    await tester.pumpAndSettle();

    expect(find.text('opened:thirtySixSession:w1'), findsOneWidget);
    verifyNothingWritten();
  });

  testWidgets('a journey with every chapter stamped says the start failed and '
      'writes nothing', (tester) async {
    between(3);
    await pumpPage(tester);
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);

    final said = await quietly(() async {
      await tester.tap(find.byType(GamePrimaryButton));
      await tester.pumpAndSettle();
    });

    expect(
      said.where((line) => line.contains('the start failed')),
      hasLength(1),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(Dialog), findsNothing);
    // Nothing to try again: said as it is (final review, F7).
    expect(
      find.text('This journey has no chapter left to start.'),
      findsOneWidget,
    );
    expect(
      find.text('The invitation could not be sent. Try again.'),
      findsNothing,
    );
    expect(find.textContaining('opened:'), findsNothing);
    verifyNothingWritten();
    // Play is live again.
    expect(primary(tester).onTap, isNotNull);
  });

  testWidgets('a completed chapter\'s row opens its answers; the one in play '
      'opens the game', (tester) async {
    standAt(onQuestion5());
    await pumpProbe(tester);

    expect(titles(), [..._chapterTitles, 'Your journey', 'From the community']);
    final entries = rows();
    expect(entries[0].subtitle, 'Completed');
    expect(entries[1].subtitle, 'In progress');
    expect(entries[2].subtitle, 'After Chapter 2');
    expect(entries[2].onTap, isNull);

    await tapRow(tester, 'Chapter 1: Warm Up');
    expect(
      find.text('opened:thirtySixChapterHistory:done-1:1'),
      findsOneWidget,
    );
    // Its own session was in the list: nothing else was read for it.
    expect(completedAsked, isEmpty);
    await back(tester);

    await tapRow(tester, 'Chapter 2: Deeper');
    expect(find.text('opened:thirtySixSession:s1'), findsOneWidget);
    verifyNothingWritten();
  });

  testWidgets('a completed chapter hidden behind a newer try of it still '
      'opens its own answers', (tester) async {
    // The chapter list keeps the newest session per chapter: an abandoned
    // second try of Chapter 1 stands where the completed one was.
    journey = thirtySixJourney(completed: 1);
    chapters = [
      thirtySixChapter(
        sessionId: 'retry-1',
        chapterNumber: 1,
        status: 'abandoned',
      ),
    ];
    await pumpProbe(tester);

    expect(row('Chapter 1: Warm Up').subtitle, 'Completed');
    await tapRow(tester, 'Chapter 1: Warm Up');

    expect(completedAsked, ['j1']);
    expect(
      find.text('opened:thirtySixChapterHistory:done-1:1'),
      findsOneWidget,
    );

    // Asked again at the next tap, not the answer kept for the app run: a
    // chapter completed since would be missing from it.
    await back(tester);
    await tapRow(tester, 'Chapter 1: Warm Up');
    expect(completedAsked, ['j1', 'j1']);
  });

  testWidgets('between chapters, the next one\'s row asks, invites and opens '
      'it', (tester) async {
    between(1);
    await pumpProbe(tester);

    final entries = rows();
    expect(entries[0].subtitle, 'Completed');
    expect(entries[1].subtitle, 'Next');
    expect(entries[2].subtitle, 'After Chapter 2');
    expect(entries[2].onTap, isNull);

    final tapping = Future.sync(
      () => row('Chapter 2: Deeper').onTap!(probeContext),
    );
    await tester.pumpAndSettle();
    expect(find.text(inviteAma), findsOneWidget);
    await tester.tap(find.text('Send invitation'));
    await tester.pumpAndSettle();

    await tapping;

    expect(invited, [2]);
    expect(find.text('opened:thirtySixSession:new-session'), findsOneWidget);
  });

  testWidgets('a chapter read as completed is not next, and gives no "is '
      'next" caption', (tester) async {
    // The journey and the chapter list were read before Chapter 2 closed;
    // the chapter's own read says it has.
    standAt(thirtySixEndSnapshot(sessionId: 's1', status: 'completed'));
    await pumpProbe(tester);

    expect(seen.status, GameLandingStatus.fresh);
    // The journey would name Chapter 2, the one just finished.
    expect(seen.captionFor(en), isNull);
    final entries = rows();
    expect(entries[0].subtitle, 'Completed');
    expect(entries[1].subtitle, 'Completed');
    expect(entries[2].subtitle, 'Next');

    await tapRow(tester, 'Chapter 2: Deeper');
    expect(find.text('opened:thirtySixChapterHistory:s1:2'), findsOneWidget);
  });

  testWidgets('Your journey opens the journey; From the community opens the '
      'feed', (tester) async {
    standAt(onQuestion5());
    await pumpProbe(tester);

    await tapRow(tester, 'Your journey');
    expect(find.text('opened:thirtySixJourneyOverview:j1'), findsOneWidget);
    await back(tester);

    await tapRow(tester, 'From the community');
    // As CommunityQuestionsEntry() opens it: no filter.
    expect(find.text('opened:communityFeed:'), findsOneWidget);
    verifyNothingWritten();
  });

  for (final (status, shown) in [('completed', true), ('abandoned', false)]) {
    testWidgets('with no journey in progress, Your journey is the last one '
        'only when it was completed ($status)', (tester) async {
      journeys = [thirtySixJourney(id: 'j-old', status: status)];
      await pumpProbe(tester);

      expect(titles().contains('Your journey'), shown);
      if (shown) {
        await tapRow(tester, 'Your journey');
        expect(
          find.text('opened:thirtySixJourneyOverview:j-old'),
          findsOneWidget,
        );
      }
    });
  }

  testWidgets('a re-read keeps the game on screen; with none known, the rows '
      'are inert', (tester) async {
    standAt(onQuestion5());
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.yourTurn);
    final drawn = row('Chapter 2: Deeper');
    expect(drawn.onTap, isNotNull);

    holdStanding = Completer<void>();
    thirtySixController.onResume(probeRef);
    await tester.pump();
    await tester.pump();

    expect(standingReads, 2, reason: 'the re-read is out');
    expect(seen.status, GameLandingStatus.yourTurn);
    expect(seen.sessionId, 's1');
    expect(seen.captionFor(en), 'Chapter 2 · Question 5 of 12');
    expect(row('Chapter 2: Deeper').subtitle, 'In progress');
    // A row drawn from the last read, tapped while this one is out, opens
    // nothing: the read is asked about at the tap.
    await drawn.onTap!(probeContext);
    // Long enough for a push to have landed, had one been asked for.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('opened:'), findsNothing);

    holdStanding!.complete();
    holdStanding = null;
    await tester.pumpAndSettle();
    // The control: with the read back, the same tap opens the game.
    await tapRow(tester, 'Chapter 2: Deeper');
    expect(find.text('opened:thirtySixSession:s1'), findsOneWidget);
  });

  testWidgets('while nothing is known yet, every chapter row is inert', (
    tester,
  ) async {
    holdStanding = Completer<void>();
    useSurface(tester, phone);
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
        routes: thirtySixStandIns(),
      ),
    );
    await tester.pump();

    expect(seen.status, GameLandingStatus.loading);
    final chapterRows = [
      for (final entry in rows())
        if (_chapterTitles.contains(entry.title)) entry,
    ];
    expect(chapterRows, hasLength(3));
    for (final entry in chapterRows) {
      expect(entry.onTap, isNull, reason: entry.title);
    }

    holdStanding!.complete();
    holdStanding = null;
    await tester.pumpAndSettle();
    // The control: read, Chapter 1 can be started.
    expect(seen.status, GameLandingStatus.fresh);
    expect(row('Chapter 1: Warm Up').onTap, isNotNull);
  });

  testWidgets('coming back re-reads where the journey stands', (tester) async {
    standAt(onQuestion5());
    await pumpPage(tester);
    expect(standingReads, 1);
    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);

    await tester.tap(find.byType(GamePrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('opened:thirtySixSession:s1'), findsOneWidget);
    expect(standingReads, 1, reason: 'covered, not back yet');

    calls.snapshots['s1'] = partnerBehind();
    await back(tester);

    expect(standingReads, 2);
    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
  });

  testWidgets('after an account switch, coming back names the partner of the '
      'account signed in now; with none, nothing more is read', (tester) async {
    // The game's id providers and the partner's name at their production
    // bodies: read while user-a was signed in.
    final account = ThirtySixSwitchingAccount();
    final namesAsked = <String>[];
    when(() => repository.getPartnerName(any(), any())).thenAnswer((call) async {
      final userId = call.positionalArguments[1] as String;
      namesAsked.add(userId);
      return userId == 'user-a' ? 'Ama' : 'Kofi';
    });
    standAt(partnerBehind());
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const GameLandingPage(gameType: '36_questions'),
        prefs: await testPrefs(),
        overrides: overrides(account: account),
        routes: thirtySixStandIns(),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );

    // The control: the same account coming back asks nothing more of it.
    await tester.tap(find.text('Open game'));
    await tester.pumpAndSettle();
    await back(tester);
    expect(namesAsked, ['user-a']);
    expect(standingReads, 2);

    await tester.tap(find.text('Open game'));
    await tester.pumpAndSettle();
    account.userId = 'user-b';
    await back(tester);
    expect(namesAsked, ['user-a', 'user-b']);
    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Kofi'),
      findsOneWidget,
    );
    expect(find.textContaining('Ama'), findsNothing);
  });

  testWidgets('a landing page opened again in the same app run reads again', (
    tester,
  ) async {
    // Where the couple stands is kept for the app run: each page that
    // opens asks again.
    standAt(onQuestion5());
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const _Opener(),
        prefs: await testPrefs(),
        overrides: overrides(),
        routes: [
          ...thirtySixStandIns(),
          GoRoute(
            path: '/landing',
            builder:
                (context, state) =>
                    const GameLandingPage(gameType: '36_questions'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(standingReads, 0);

    await tester.tap(find.text(_Opener.label));
    await tester.pumpAndSettle();
    expect(standingReads, 1);
    expect(find.text('CHAPTER 2 · QUESTION 5 OF 12'), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    calls.snapshots['s1'] = partnerBehind();

    await tester.tap(find.text(_Opener.label));
    await tester.pumpAndSettle();
    expect(standingReads, 2);
    expect(find.text('CHAPTER 2 · ALL 12 ANSWERED'), findsOneWidget);
  });

  testWidgets('a second landing page opened over a first builds cleanly and '
      'reads again', (tester) async {
    // Two pages watch where the couple stands: the one opening over the
    // other asks for it again after its first frame, not while either is
    // being built.
    standAt(onQuestion5());
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const _Opener(),
        prefs: await testPrefs(),
        overrides: overrides(),
        routes: [
          ...thirtySixStandIns(),
          GoRoute(
            path: '/landing',
            builder:
                (context, state) =>
                    const GameLandingPage(gameType: '36_questions'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(_Opener.label));
    await tester.pumpAndSettle();
    expect(standingReads, 1);

    final first = tester.element(find.byType(GameLandingPage));
    unawaited(GoRouter.of(first).push('/landing'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(
      find.byType(GameLandingPage, skipOffstage: false),
      findsNWidgets(2),
    );
    expect(standingReads, 2);
    expect(find.text('CHAPTER 2 · QUESTION 5 OF 12'), findsOneWidget);
  });

  testWidgets('a relationship read that failed is read again on coming back, '
      'and the chapter in play shows', (tester) async {
    standAt(onQuestion5());
    var asked = 0;
    relationship = () {
      asked++;
      if (asked == 1) throw Exception('offline');
      return 'rel-1';
    };
    await pumpPage(tester);
    // The read failed: nothing is known, and Play stands in.
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);
    expect(standingReads, 0);

    await tester.scrollUntilVisible(
      find.text('From the community'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('From the community'));
    await tester.pumpAndSettle();
    expect(find.text('opened:communityFeed:'), findsOneWidget);
    await back(tester);

    expect(standingReads, 1);
    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);
    expect(find.text('CHAPTER 2 · QUESTION 5 OF 12'), findsOneWidget);
    verifyNothingWritten();
  });

  testWidgets('a partner\'s answer that completes a round refreshes the page', (
    tester,
  ) async {
    standAt(thirtySixSnapshot(chapter: 2, mine: 12, revealed: 11));
    await pumpPage(tester);
    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
    expect(standingReads, 1);

    calls.snapshots['s1'] = thirtySixSnapshot(
      chapter: 2,
      mine: 12,
      revealed: 12,
    );
    live.fire();
    await tester.pumpAndSettle();

    expect(standingReads, 2);
    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);
    expect(find.text('CHAPTER 2 · READY TO FINISH'), findsOneWidget);
  });

  testWidgets('a partner\'s invitation refreshes the page', (tester) async {
    between(1);
    await pumpPage(tester);
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);

    standAt(thirtySixInvitedSnapshot());
    events.add(null);
    await tester.pumpAndSettle();

    expect(standingReads, 2);
    expect(find.widgetWithText(GamePrimaryButton, 'Join'), findsOneWidget);
    expect(find.text('CHAPTER 2 · 12 QUESTIONS'), findsOneWidget);
  });

  testWidgets('a live event just after the opening read starts nothing, '
      'keeps Play guarded and the page drawn', (tester) async {
    standAt(onQuestion5());
    await pumpPage(tester, fireAtOnce: true);

    // The event was heard: where the couple stands was read again.
    expect(standingReads, 2);
    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);
    expect(primary(tester).onTap, isNotNull);
    verifyNothingWritten();

    // Two taps in one frame open the game once.
    await tester.tap(find.byType(GamePrimaryButton));
    await tester.tap(find.byType(GamePrimaryButton));
    await tester.pumpAndSettle();
    expect(
      find.text('opened:thirtySixSession:s1', skipOffstage: false),
      findsOneWidget,
    );
    verifyNothingWritten();
  });

  testWidgets('a cancel that lands after the player has backed out shows on '
      'the page through its own re-read', (tester) async {
    // The invitation's Cancel, landing once the router has gone, re-reads
    // only the chapter: the page learns of it from the session event.
    standAt(thirtySixSentSnapshot());
    final cancelling = Completer<bool>();
    when(
      () => repository.updateChapterStatus(
        sessionId: any(named: 'sessionId'),
        status: any(named: 'status'),
        abandonReason: any(named: 'abandonReason'),
        whileStatus: any(named: 'whileStatus'),
      ),
    ).thenAnswer((_) => cancelling.future);
    await pumpPage(tester, realRouter: true);
    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);

    await tapPrimaryIntoRouter(tester);
    await tester.tap(find.text('Cancel invitation'));
    await tester.pump();
    // The page under the router heard the chapter's live event too.
    final covered = standingReads;
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    // Back on the page: read again, and the cancel has not landed.
    expect(standingReads, covered + 1);
    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);

    chapters = [
      thirtySixChapter(
        sessionId: 'done-1',
        chapterNumber: 1,
        status: 'completed',
      ),
      thirtySixChapter(sessionId: 's1', chapterNumber: 2, status: 'abandoned'),
    ];
    calls.snapshots['s1'] = thirtySixSnapshot(
      chapter: 2,
      status: 'abandoned',
      abandonReason: 'user_initiated',
    );
    cancelling.complete(true);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Only the chapter was read again.
    expect(standingReads, covered + 1);
    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);

    events.add(null);
    await tester.pumpAndSettle();
    expect(standingReads, covered + 2);
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);
    expect(find.text('CHAPTER 2 IS NEXT'), findsOneWidget);
  });

  testWidgets('opening the old entry route lands on the landing page and '
      'creates nothing', (tester) async {
    // Decision 4.
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const ThirtySixEntryScreen(),
        prefs: await testPrefs(),
        overrides: overrides(),
      ),
    );
    expect(find.byType(ThirtySixLoadingScreen), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text('opened:gameLanding:36_questions'), findsOneWidget);
    // Replaced, not pushed over: there is nothing to go back to.
    expect(find.byType(BackButton), findsNothing);
    expect(find.byType(ThirtySixEntryScreen), findsNothing);
    verifyNothingWritten();
    expect(standingReads, 0);
  });
}
