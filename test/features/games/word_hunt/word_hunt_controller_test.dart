import 'dart:async';

import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_registry.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/games_catalogue.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/platform/shell/game_landing_screen.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_sample.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:attune/features/games/word_hunt/word_hunt_game.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/route_recorder.dart';
import '../platform/support/quietly.dart';
import 'support/word_hunt_fakes.dart';
import 'support/word_hunt_landing_support.dart';
import '../support/en.dart';

const wordHuntController = WordHuntController();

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
    final state = wordHuntController.watchLanding(ref);
    onState(state, context, ref);
    return Scaffold(body: Center(child: Text('status:${state.status.name}')));
  }
}

/// A page with one button that opens the landing page, so it can be opened
/// a second time in the same app run.
class _Opener extends StatelessWidget {
  const _Opener();

  static const String label = 'open Word Hunt';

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

/// The couple's hunt, finished by both: found by each.
const WordHuntFacts _completed = WordHuntFacts(
  status: 'completed',
  started: true,
  mine: WordHuntStatus.found,
  partnerStarted: true,
  partner: WordHuntStatus.found,
);

/// The partner's invitation.
const WordHuntFacts _theirInvitation = WordHuntFacts(status: 'invited');

/// The viewer's invitation.
const WordHuntFacts _myInvitation = WordHuntFacts(
  status: 'invited',
  viewerSent: true,
);

/// The landing page of Word Hunt: its button, its caption, its rows, where
/// the couple stands and how it is read again.
void main() {
  setUpAll(loadGameTestFonts);

  late FakeWordHuntGateway gateway;
  late ControlledLive live;
  late StreamController<void> events;

  late GameLandingState seen;
  late BuildContext probeContext;
  late WidgetRef probeRef;

  setUp(() {
    gateway = FakeWordHuntGateway(hunt: null);
    live = ControlledLive();
    events = StreamController<void>.broadcast();
  });
  tearDown(() async {
    gateway.verifyAllUsed();
    await live.close();
    await events.close();
  });

  List<Override> overrides({
    String? partnerName = 'Ama',
    Map<String, String?>? partnerNames,
  }) => wordHuntLandingOverrides(
    gateway: gateway,
    live: live,
    events: events,
    partnerName: partnerName,
    partnerNames: partnerNames,
  );

  /// How many times where the couple stands was read (each read asks
  /// get_active_word_hunt_session once).
  int standingReads() => gateway.count('getActiveSession');

  Future<void> pumpPage(
    WidgetTester tester, {
    String? partnerName = 'Ama',
    Map<String, String?>? partnerNames,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const GameLandingPage(gameType: 'word_hunt'),
        prefs: await testPrefs(),
        overrides: overrides(
          partnerName: partnerName,
          partnerNames: partnerNames,
        ),
        routes: wordHuntStandIns(),
      ),
    );
    await tester.pumpAndSettle();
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
        routes: wordHuntStandIns(),
      ),
    );
    // The control for the probe's tests: still on its way, it is loading.
    expect(seen.status, GameLandingStatus.loading);
    await tester.pumpAndSettle();
  }

  GamePrimaryButton primary(WidgetTester tester) =>
      tester.widget<GamePrimaryButton>(find.byType(GamePrimaryButton));

  GameLandingScreen screen(WidgetTester tester) =>
      tester.widget<GameLandingScreen>(find.byType(GameLandingScreen));

  List<String> rowTitles(WidgetTester tester) => [
    for (final entry in screen(tester).entries) entry.title,
  ];

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  Future<void> tapPrimary(WidgetTester tester) async {
    await tester.tap(find.byType(GamePrimaryButton));
    await tester.pumpAndSettle();
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

  testWidgets('nothing open and nothing finished: Play, and no rows', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);
    expect(primary(tester).onTap, isNotNull);
    expect(screen(tester).state.captionFor(en), isNull);
    expect(screen(tester).entries, isEmpty);
    expect(find.text(WordHuntStrings.seeLastHunt(en)), findsNothing);
    expect(find.text(WordHuntStrings.pastGames(en)), findsNothing);
    // The control: the page is Word Hunt's, read once.
    expect(find.text(WordHuntStrings.tagline(en)), findsOneWidget);
    expect(standingReads(), 1);
  });

  testWidgets('their invitation: Join, and the caption names them', (
    tester,
  ) async {
    gateway.hunt = _theirInvitation;
    await pumpPage(tester);

    expect(find.widgetWithText(GamePrimaryButton, 'Join'), findsOneWidget);
    expect(primary(tester).onTap, isNotNull);
    expect(find.text('AMA STARTED A HUNT'), findsOneWidget);
    expect(screen(tester).entries, isEmpty);
  });

  testWidgets('an unknown partner: Your partner started a hunt', (
    tester,
  ) async {
    // Review Focus 8. The control is the test above, where the name is
    // known.
    gateway.hunt = _theirInvitation;
    await pumpPage(tester, partnerName: null);

    expect(find.text('YOUR PARTNER STARTED A HUNT'), findsOneWidget);
    expect(screen(tester).state.captionFor(en), 'Your partner started a hunt');
    expect(find.textContaining('Partner'), findsNothing);
    expect(find.textContaining('Ama'), findsNothing);
    expect(gateway.nameReads, [wordHuntPartner]);
  });

  testWidgets('my invitation: Waiting for Ama, Invitation sent, and Open '
      'game', (tester) async {
    gateway.hunt = _myInvitation;
    await pumpPage(tester);

    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
    expect(primary(tester).onTap, isNull);
    expect(find.text('INVITATION SENT'), findsOneWidget);
    expect(rowTitles(tester), [GameStrings.openGame]);

    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    expect(find.text(wordHuntOpened('s1')), findsOneWidget);
    expect(gateway.count('acceptSession'), 0);
    expect(gateway.count('createSession'), 0);
  });

  for (final (name, facts, caption) in [
    (
      'accepted and not started',
      const WordHuntFacts(),
      'START WHEN YOU ARE READY',
    ),
    ('hunting', const WordHuntFacts(started: true), 'YOUR CLOCK IS RUNNING'),
  ]) {
    testWidgets('accepted and not started, or hunting: Your turn, with its '
        'caption ($name)', (tester) async {
      gateway.hunt = facts;
      await pumpPage(tester);

      expect(
        find.widgetWithText(GamePrimaryButton, 'Your turn'),
        findsOneWidget,
      );
      expect(find.text(caption), findsOneWidget);
      expect(screen(tester).entries, isEmpty);

      await tapPrimary(tester);
      expect(find.text(wordHuntOpened('s1')), findsOneWidget);
      expect(gateway.count('acceptSession'), 0);
      expect(gateway.count('createSession'), 0);
    });
  }

  testWidgets('finished first: Waiting for Ama, You found it, and Open game', (
    tester,
  ) async {
    gateway.hunt = const WordHuntFacts(
      started: true,
      mine: WordHuntStatus.found,
    );
    await pumpPage(tester);

    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
    // D12: not "Your turn" for a player who has finished.
    expect(find.text('Your turn'), findsNothing);
    expect(find.text('YOU FOUND IT'), findsOneWidget);
    expect(rowTitles(tester), [GameStrings.openGame]);

    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    expect(find.text(wordHuntOpened('s1')), findsOneWidget);
  });

  testWidgets('the last hunt finished: Play again, with See the last hunt '
      'first and Past games after', (tester) async {
    gateway.hunt = _completed;
    await pumpPage(tester);

    expect(
      find.widgetWithText(GamePrimaryButton, 'Play again'),
      findsOneWidget,
    );
    expect(screen(tester).state.captionFor(en), isNull);
    expect(rowTitles(tester), [
      WordHuntStrings.seeLastHunt(en),
      WordHuntStrings.pastGames(en),
    ]);
    // No numbers in front of them (decision 29).
    expect(find.text('1. ${WordHuntStrings.seeLastHunt(en)}'), findsNothing);
    expect(find.text(WordHuntStrings.seeLastHunt(en)), findsOneWidget);

    await tester.tap(find.text(WordHuntStrings.seeLastHunt(en)));
    await tester.pumpAndSettle();
    expect(find.text(wordHuntOpened('s1')), findsOneWidget);
    expect(gateway.count('createSession'), 0);
  });

  testWidgets('See the last hunt is offered while a new hunt is open too', (
    tester,
  ) async {
    // Decision 28: a partner who starts the next hunt at once does not take
    // the last result away.
    gateway.hunt = _completed;
    gateway.hunt = const WordHuntFacts(
      sessionId: 's2',
      status: 'invited',
      viewerSent: true,
    );
    await pumpPage(tester);

    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
    expect(rowTitles(tester), [
      GameStrings.openGame,
      WordHuntStrings.seeLastHunt(en),
      WordHuntStrings.pastGames(en),
    ]);

    await tester.tap(find.text(WordHuntStrings.seeLastHunt(en)));
    await tester.pumpAndSettle();
    expect(find.text(wordHuntOpened('s1')), findsOneWidget);
    await back(tester);

    // The control: Open game opens the new hunt.
    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    expect(find.text(wordHuntOpened('s2')), findsOneWidget);
  });

  testWidgets('Play creates a hunt and opens it, with no question asked', (
    tester,
  ) async {
    // Decision 4.
    await pumpPage(tester);

    await tapPrimary(tester);

    expect(find.byType(Dialog), findsNothing);
    expect(gateway.count('createSession'), 1);
    expect(gateway.hunt?.sessionId, 's2');
    expect(gateway.hunt?.status, 'invited');
    expect(find.text(wordHuntOpened('s2')), findsOneWidget);
  });

  testWidgets('two taps on Play create one hunt', (tester) async {
    // Review Focus 12: the page's onPrimary called twice in one frame.
    // Checked against the page's guard: with `if (_held) return;` taken out
    // of GameTapGuard.runOnce, create is called twice and two routes open.
    await pumpPage(tester);
    final onPrimary = screen(tester).onPrimary!;

    onPrimary();
    onPrimary();
    await tester.pumpAndSettle();

    expect(gateway.count('createSession'), 1);
    expect(
      find.text(wordHuntOpened('s2'), skipOffstage: false),
      findsOneWidget,
    );

    // The control: back on the page, which now waits on Ama, a tap opens
    // the hunt again.
    await back(tester);
    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    expect(find.text(wordHuntOpened('s2')), findsOneWidget);
    expect(gateway.count('createSession'), 1);
  });

  testWidgets('Play at the hourly limit says so in the game\'s words, and the '
      'next tap asks again', (tester) async {
    // Review Focus 10.
    await pumpPage(tester);
    gateway.failNext('createSession', wordHuntRefusal('RATE_LIMITED'));

    final said = await quietly(() => tapPrimary(tester));

    expect(said, isNotEmpty);
    expect(find.text(WordHuntStrings.tooManyGames(en)), findsOneWidget);
    expect(find.textContaining('server sentence'), findsNothing);
    expect(find.textContaining('opened:'), findsNothing);
    expect(gateway.hunt, isNull);
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);
    expect(primary(tester).onTap, isNotNull);
    // A failed start reads nothing again.
    expect(standingReads(), 1);

    // The control: the next tap creates and opens the hunt.
    await tapPrimary(tester);
    expect(gateway.count('createSession'), 2);
    expect(find.text(wordHuntOpened('s2')), findsOneWidget);
  });

  testWidgets('a failed Play keeps its key: the next Play is the same '
      'request', (tester) async {
    await pumpPage(tester);
    gateway.failNext('createSession', Exception('offline'));

    await quietly(() => tapPrimary(tester));
    expect(find.text(GameStrings.couldNotStart), findsOneWidget);
    expect(find.textContaining('offline'), findsNothing);
    expect(find.textContaining('opened:'), findsNothing);
    // A failed start reads nothing again.
    expect(standingReads(), 1);

    await tapPrimary(tester);
    expect(gateway.createKeys, hasLength(2));
    expect(gateway.createKeys[1], gateway.createKeys[0]);
    expect(find.text(wordHuntOpened('s2')), findsOneWidget);
  });

  testWidgets('with no relationship, Play says so and creates nothing', (
    tester,
  ) async {
    gateway.couples.remove(wordHuntMe);
    await pumpPage(tester);
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);

    await quietly(() => tapPrimary(tester));

    expect(find.text(GameStrings.needsRelationship), findsOneWidget);
    expect(gateway.count('createSession'), 0);
    expect(find.textContaining('opened:'), findsNothing);
    // With no couple the standing never asks for an open hunt, and the
    // failed start reads nothing again: the page read its couple once, the
    // start once.
    expect(standingReads(), 0);
    expect(gateway.coupleReads, [wordHuntMe, wordHuntMe]);
  });

  testWidgets('Join accepts and opens the hunt', (tester) async {
    gateway.hunt = _theirInvitation;
    await pumpPage(tester);

    await tapPrimary(tester);

    expect(gateway.count('acceptSession'), 1);
    expect(gateway.hunt?.status, 'active');
    expect(find.text(wordHuntOpened('s1')), findsOneWidget);
    expect(container(tester).read(wordHuntJoinFailedProvider('s1')), isFalse);
  });

  testWidgets('a Join that fails opens the invitation with its failure '
      'flagged', (tester) async {
    gateway.hunt = _theirInvitation;
    await pumpPage(tester);
    gateway.failNext('acceptSession', Exception('offline'));

    await quietly(() => tapPrimary(tester));

    expect(gateway.count('acceptSession'), 1);
    expect(gateway.hunt?.status, 'invited');
    expect(find.text(wordHuntOpened('s1')), findsOneWidget);
    expect(container(tester).read(wordHuntJoinFailedProvider('s1')), isTrue);
    // Said on the invitation it opens, not here.
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a Join that works after one that failed clears the flag', (
    tester,
  ) async {
    gateway.hunt = _theirInvitation;
    await pumpPage(tester);
    gateway.failNext('acceptSession', Exception('offline'));
    await quietly(() => tapPrimary(tester));
    // The control: the failure was flagged.
    expect(container(tester).read(wordHuntJoinFailedProvider('s1')), isTrue);

    await back(tester);
    expect(find.widgetWithText(GamePrimaryButton, 'Join'), findsOneWidget);
    await tapPrimary(tester);

    expect(gateway.count('acceptSession'), 2);
    expect(gateway.hunt?.status, 'active');
    expect(find.text(wordHuntOpened('s1')), findsOneWidget);
    expect(container(tester).read(wordHuntJoinFailedProvider('s1')), isFalse);
  });

  // Decision 16: what accept can send that says the hunt has moved is
  // news, not a failure; anything else is flagged. The control is
  // UNAUTHORIZED, flagged and still opened.
  for (final (code, flagged) in [
    ('SESSION_EXPIRED', false),
    ('FORBIDDEN', false),
    ('NOT_FOUND', false),
    ('UNAUTHORIZED', true),
  ]) {
    testWidgets('a Join the server refuses because the hunt moved opens it, '
        'with nothing flagged ($code)', (tester) async {
      gateway.hunt = _theirInvitation;
      await pumpPage(tester);
      gateway.failNext('acceptSession', wordHuntRefusal(code));

      await quietly(() => tapPrimary(tester));

      expect(gateway.count('acceptSession'), 1);
      expect(find.text(wordHuntOpened('s1')), findsOneWidget);
      expect(container(tester).read(wordHuntJoinFailedProvider('s1')), flagged);
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('a start and an open complete once navigation has begun', (
    tester,
  ) async {
    // The pushed route is never popped: a start or an open that awaited it
    // would never complete.
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.fresh);

    var started = false;
    unawaited(
      wordHuntController
          .onPrimary(probeContext, probeRef, seen)
          .then((_) => started = true),
    );
    await tester.pumpAndSettle();
    expect(find.text(wordHuntOpened('s2')), findsOneWidget);
    expect(started, isTrue);

    var opened = false;
    unawaited(
      wordHuntController
          .openSession(probeContext, probeRef, sessionId: 's2')
          .then((_) => opened = true),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(wordHuntOpened('s2'), skipOffstage: false),
      findsNWidgets(2),
    );
    expect(opened, isTrue);
  });

  testWidgets('opened a second time in the same app run, the page reads where '
      'the couple stands again', (tester) async {
    // Review Focus 1: one container, the standing kept for the app run.
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const _Opener(),
        prefs: await testPrefs(),
        overrides: overrides(),
        routes: [
          ...wordHuntStandIns(),
          GoRoute(
            path: '/landing',
            builder:
                (context, state) =>
                    const GameLandingPage(gameType: 'word_hunt'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(standingReads(), 0);

    await tester.tap(find.text(_Opener.label));
    await tester.pumpAndSettle();
    expect(standingReads(), 1);
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    gateway.hunt = _theirInvitation;

    await tester.tap(find.text(_Opener.label));
    await tester.pumpAndSettle();
    expect(standingReads(), 2);
    expect(find.widgetWithText(GamePrimaryButton, 'Join'), findsOneWidget);
    expect(find.text('AMA STARTED A HUNT'), findsOneWidget);
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsNothing);
  });

  testWidgets('a second landing page opened over a first builds cleanly and '
      'reads again', (tester) async {
    // Two pages watch where the couple stands: the one opening over the
    // other drops it after its first frame, never while either is being
    // built. Checked against invalidating inside watchLanding: it then
    // throws on the second page's first frame.
    gateway.hunt = _myInvitation;
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const GameLandingPage(gameType: 'word_hunt'),
        prefs: await testPrefs(),
        overrides: overrides(),
        routes: [
          ...wordHuntStandIns(),
          GoRoute(
            path: '/landing',
            builder:
                (context, state) =>
                    const GameLandingPage(gameType: 'word_hunt'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(standingReads(), 1);

    final first = tester.element(find.byType(GameLandingPage));
    unawaited(GoRouter.of(first).push('/landing'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.byType(GameLandingPage, skipOffstage: false), findsNWidgets(2));
    expect(standingReads(), 2);
    expect(find.text('INVITATION SENT'), findsOneWidget);
  });

  testWidgets('coming back to the page reads again', (tester) async {
    // Start and the first finish fire no live event: only coming back shows
    // the wait.
    gateway.hunt = const WordHuntFacts(started: true);
    await pumpPage(tester);
    expect(standingReads(), 1);
    expect(find.text('YOUR CLOCK IS RUNNING'), findsOneWidget);

    await tapPrimary(tester);
    expect(find.text(wordHuntOpened('s1')), findsOneWidget);
    expect(standingReads(), 1, reason: 'covered, not back yet');

    gateway.hunt = const WordHuntFacts(
      started: true,
      mine: WordHuntStatus.found,
    );
    await back(tester);

    expect(standingReads(), 2);
    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
    expect(find.text('YOU FOUND IT'), findsOneWidget);
  });

  testWidgets('coming back reads a couple read that failed again', (
    tester,
  ) async {
    gateway.hunt = const WordHuntFacts(started: true);
    gateway.coupleReadsFail = true;
    await quietly(() => pumpPage(tester));
    // Nothing known: Play stands in.
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);
    expect(standingReads(), 0);

    gateway.coupleReadsFail = false;
    await tester.tap(find.byIcon(Icons.question_mark_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text(GameStrings.gotIt));
    await tester.pumpAndSettle();

    expect(standingReads(), 1);
    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);
  });

  testWidgets('coming back reads a partner\'s name that failed again', (
    tester,
  ) async {
    // The couple read is the test above; this is the name's. Checked
    // against taking the name's drop out of onResume: the name stays
    // "your partner".
    gateway.hunt = _myInvitation;
    var nameFails = true;
    var nameReads = 0;
    useSurface(tester, phone);
    await quietly(() async {
      await tester.pumpWidget(
        gameRouterHost(
          // The landing page's scene stands still, so pumpAndSettle settles.
          reduceMotion: true,
          home: const GameLandingPage(gameType: 'word_hunt'),
          prefs: await testPrefs(),
          overrides: [
            ...overrides(),
            wordHuntPartnerNameProvider.overrideWith((ref, partnerId) async {
              nameReads++;
              if (nameFails) throw Exception('offline');
              return 'Ama';
            }),
          ],
          routes: wordHuntStandIns(),
        ),
      );
      await tester.pumpAndSettle();
    });
    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for your partner'),
      findsOneWidget,
    );
    expect(nameReads, 1);

    nameFails = false;
    await tester.tap(find.byIcon(Icons.question_mark_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text(GameStrings.gotIt));
    await tester.pumpAndSettle();

    expect(nameReads, 2);
    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
  });

  testWidgets('a session event that landed reads again', (tester) async {
    await pumpPage(tester);
    expect(standingReads(), 1);
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);

    gateway.hunt = _theirInvitation;
    events.add(null);
    await tester.pumpAndSettle();
    // The event landed: where the couple stands was asked again.
    expect(standingReads(), 2);

    expect(find.widgetWithText(GamePrimaryButton, 'Join'), findsOneWidget);
    expect(find.text('AMA STARTED A HUNT'), findsOneWidget);
  });

  testWidgets('a live event of the open hunt that landed reads again', (
    tester,
  ) async {
    gateway.hunt = _myInvitation;
    await pumpPage(tester);
    expect(standingReads(), 1);
    expect(find.text('INVITATION SENT'), findsOneWidget);

    // Ama joins.
    gateway.hunt = const WordHuntFacts();
    live.fire();
    await tester.pumpAndSettle();
    // The event landed: where the couple stands was asked again.
    expect(standingReads(), 2);

    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);
    expect(find.text('START WHEN YOU ARE READY'), findsOneWidget);
  });

  testWidgets('a second account on the same phone meets its own standing', (
    tester,
  ) async {
    // Review Focus 6: no restart between the two.
    gateway.hunt = _myInvitation;
    await pumpPage(
      tester,
      partnerNames: {wordHuntPartner: 'Ama', wordHuntMe: 'Kofi'},
    );
    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );

    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    // Ama signs in on this phone meanwhile.
    gateway.signedIn = wordHuntPartner;
    await back(tester);

    expect(find.widgetWithText(GamePrimaryButton, 'Join'), findsOneWidget);
    expect(find.text('KOFI STARTED A HUNT'), findsOneWidget);
    expect(find.textContaining('Ama'), findsNothing);
    expect(
      gateway.coupleReads,
      containsAllInOrder([wordHuntMe, wordHuntPartner]),
    );

    // The control: Join is Ama's to make, and it is made.
    await tapPrimary(tester);
    expect(gateway.count('acceptSession'), 1);
    expect(gateway.hunt?.status, 'active');
    expect(find.text(wordHuntOpened('s1')), findsOneWidget);
  });

  testWidgets('a failed read is Play, not a dead button, and Play then opens '
      'the open hunt', (tester) async {
    gateway.hunt = const WordHuntFacts(started: true);
    gateway.failNext('getActiveSession', Exception('offline'));
    await quietly(() => pumpPage(tester));

    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);
    expect(primary(tester).onTap, isNotNull);

    await tapPrimary(tester);

    // The server answers create with the couple's open hunt.
    expect(gateway.count('createSession'), 1);
    expect(gateway.hunts.keys, ['s1']);
    expect(find.text(wordHuntOpened('s1')), findsOneWidget);
  });

  testWidgets('rows open nothing while the standing is being read with '
      'nothing known', (tester) async {
    gateway.hunt = _completed;
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.finished);
    final rows = wordHuntController.entries(probeContext, probeRef, seen);
    expect(rows.map((row) => row.title), [
      WordHuntStrings.seeLastHunt(en),
      WordHuntStrings.pastGames(en),
    ]);

    // Ama signs in; where she stands is read, and held.
    final hold = Completer<void>();
    final before = standingReads();
    gateway.onCall = (name) {
      if (name == 'getActiveSession') gateway.holdNext(name, hold);
    };
    gateway.signedIn = wordHuntPartner;
    wordHuntController.onResume(probeRef);
    await tester.pump();
    await tester.pump();
    expect(seen.status, GameLandingStatus.loading);
    expect(standingReads(), greaterThan(before), reason: 'her read is out');
    gateway.onCall = null;

    for (final row in rows) {
      await row.onTap!(probeContext);
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('opened:'), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);

    hold.complete();
    await tester.pumpAndSettle();
    // The control: with her read back, the same row opens the hunt.
    expect(seen.status, GameLandingStatus.finished);
    await rows.first.onTap!(probeContext);
    await tester.pumpAndSettle();
    expect(find.text(wordHuntOpened('s1')), findsOneWidget);
  });

  test(
    'the definition: the tagline, six rules, no row numbers, and a hero',
    () {
      expect(wordHuntGame.gameType, 'word_hunt');
      expect(wordHuntGame.title, 'Word Hunt');
      expect(wordHuntGame.collectionLabel, 'Arcade');
      expect(wordHuntGame.tagline, 'One hidden word. Find it your own way.');
      expect(wordHuntGame.howToPlayIn(en), WordHuntStrings.howToPlay(en));
      expect(wordHuntGame.howToPlayIn(en), hasLength(6));
      expect(wordHuntGame.numberedRows, isFalse);
      expect(wordHuntGame.controller, isA<WordHuntController>());
      expect(wordHuntGame.availability, GameAvailability.launch);
      // The board takes the found word's green from GameColors.wordHunt.
      expect(wordHuntTheme.primary, GameColors.wordHunt);
      expect(wordHuntGame.theme.primary, GameColors.wordHunt);
      expect(
        GameRegistry(gameCatalogue).byType('word_hunt'),
        same(wordHuntGame),
      );
    },
  );

  testWidgets('the top of the page is the game\'s drawn scene', (tester) async {
    // The approved scene (owner 2026-12-11) stands in for the old sample
    // grid: the landing page draws the game's artwork, not its hero.
    await pumpPage(tester);
    // The first artwork is the page's own; More games' thumbnails follow.
    final top = find.byType(GameArtwork).first;
    final art = tester.widget<GameArtwork>(top);
    expect(art.definition, same(wordHuntGame));
    expect(
      find.descendant(of: top, matching: find.byType(GameArtScene)),
      findsOneWidget,
    );
    expect(find.byType(WordHuntSample), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
