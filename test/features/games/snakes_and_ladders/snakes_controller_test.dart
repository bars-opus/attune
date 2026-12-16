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
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/snakes_calls.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_tile_board.dart';
import 'package:attune/features/games/snakes_and_ladders/snakes_game.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/quietly.dart';
import '../platform/support/route_recorder.dart';
import 'support/snakes_fakes.dart';
import 'support/snakes_landing_support.dart';
import '../support/en.dart';

const snakesController = SnakesController();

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
    final state = snakesController.watchLanding(ref);
    onState(state, context, ref);
    return Scaffold(body: Center(child: Text('status:${state.status.name}')));
  }
}

/// A page with one button that opens the landing page, so it can be opened
/// a second time in the same app run.
class _Opener extends StatelessWidget {
  const _Opener();

  static const String label = 'open Snakes and Ladders';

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

/// The partner's invitation.
const SnakesFacts _theirInvitation = SnakesFacts.invited();

/// The viewer's invitation.
const SnakesFacts _myInvitation = SnakesFacts.invited(from: snakesMe);

/// Two rolls in: the viewer (user_b) on 34, Ama (user_a) on 50, the die
/// the viewer's.
const SnakesFacts _myRoll = SnakesFacts(
  positionA: 50,
  positionB: 34,
  currentRound: 3,
  currentTurn: snakesMe,
  rolls: [
    SnakesFactRoll(
      round: 1,
      player: snakesMe,
      die: 4,
      from: 30,
      rolledTo: 34,
      movedTo: 34,
      kind: 'normal',
    ),
    SnakesFactRoll(
      round: 2,
      player: snakesPartner,
      die: 6,
      from: 44,
      rolledTo: 50,
      movedTo: 50,
      kind: 'normal',
      at: Duration(minutes: -9),
    ),
  ],
);

/// The game Ama reached 100 in.
const SnakesFacts _completed = SnakesFacts(
  status: 'completed',
  positionA: 100,
  positionB: 34,
  currentRound: 2,
  currentTurn: null,
  winner: snakesPartner,
  rolls: [
    SnakesFactRoll(
      round: 1,
      player: snakesPartner,
      die: 3,
      from: 97,
      rolledTo: 100,
      movedTo: 100,
      kind: 'normal',
    ),
  ],
  completedAt: Duration(minutes: -10),
);

/// The landing page of Snakes and Ladders: its button, its caption, its
/// rows, where the couple stands and how it is read again.
void main() {
  setUpAll(loadGameTestFonts);

  late FakeSnakesGateway gateway;
  late ControlledLive live;
  late StreamController<void> events;

  late GameLandingState seen;
  late BuildContext probeContext;
  late WidgetRef probeRef;

  setUp(() {
    gateway = FakeSnakesGateway(game: null);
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
  }) => snakesLandingOverrides(
    gateway: gateway,
    live: live,
    events: events,
    partnerName: partnerName,
    partnerNames: partnerNames,
  );

  /// How many times where the couple stands was read (each read asks
  /// get_active_snakes_session once).
  int standingReads() => gateway.count('getActiveSession');

  Future<void> pumpPage(
    WidgetTester tester, {
    String? partnerName = 'Ama',
    Map<String, String?>? partnerNames,
    List<Override> extra = const [],
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const GameLandingPage(gameType: 'snakes_and_ladders'),
        prefs: await testPrefs(),
        overrides: [
          ...overrides(partnerName: partnerName, partnerNames: partnerNames),
          ...extra,
        ],
        routes: snakesStandIns(),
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
        routes: snakesStandIns(),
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
    expect(find.text(SnakesStrings.seeLastGame(en)), findsNothing);
    expect(find.text(SnakesStrings.pastGames(en)), findsNothing);
    // The control: the page is Snakes and Ladders', read once.
    expect(find.text(SnakesStrings.tagline(en)), findsOneWidget);
    expect(standingReads(), 1);
  });

  testWidgets('their invitation: Join, and the caption names them', (
    tester,
  ) async {
    gateway.game = _theirInvitation;
    await pumpPage(tester);

    expect(find.widgetWithText(GamePrimaryButton, 'Join'), findsOneWidget);
    expect(primary(tester).onTap, isNotNull);
    expect(find.text('AMA STARTED A GAME'), findsOneWidget);
    expect(screen(tester).entries, isEmpty);
  });

  testWidgets('an unknown partner: Your partner started a game', (
    tester,
  ) async {
    // Review Focus 11. The control is the test above, where the name is
    // known.
    gateway.game = _theirInvitation;
    await pumpPage(tester, partnerName: null);

    expect(find.text('YOUR PARTNER STARTED A GAME'), findsOneWidget);
    expect(screen(tester).state.captionFor(en), 'Your partner started a game');
    expect(find.textContaining('Partner'), findsNothing);
    expect(find.textContaining('Ama'), findsNothing);
    expect(gateway.nameReads, [snakesPartner]);
  });

  testWidgets('my invitation: Waiting for Ama, Invitation sent, and Open '
      'game', (tester) async {
    gateway.game = _myInvitation;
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
    expect(find.text(snakesOpened('s1')), findsOneWidget);
    expect(gateway.count('acceptSession'), 0);
    expect(gateway.count('createSession'), 0);
  });

  testWidgets('my roll: Your turn, with where each token is', (tester) async {
    gateway.game = _myRoll;
    await pumpPage(tester);

    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);
    // Mine is user_b's square, never user_a's.
    expect(find.text('YOU 34 · AMA 50'), findsOneWidget);
    expect(screen(tester).entries, isEmpty);

    await tapPrimary(tester);
    expect(find.text(snakesOpened('s1')), findsOneWidget);
    expect(gateway.count('acceptSession'), 0);
    expect(gateway.count('createSession'), 0);
  });

  testWidgets('their roll: Waiting for Ama, the same caption, and Open game', (
    tester,
  ) async {
    gateway.game = _myRoll.copyWith(currentTurn: snakesPartner);
    await pumpPage(tester);

    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
    expect(find.text('Your turn'), findsNothing);
    expect(find.text('YOU 34 · AMA 50'), findsOneWidget);
    expect(rowTitles(tester), [GameStrings.openGame]);

    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    expect(find.text(snakesOpened('s1')), findsOneWidget);
  });

  testWidgets('joined and nobody has rolled: No rolls yet', (tester) async {
    gateway.game = const SnakesFacts();
    await pumpPage(tester);

    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);
    expect(find.text('NO ROLLS YET'), findsOneWidget);
    expect(find.textContaining('YOU 0'), findsNothing);
  });

  testWidgets('the last game finished: Play again, with See the last game '
      'first and Past games after', (tester) async {
    gateway.game = _completed;
    await pumpPage(tester);

    expect(
      find.widgetWithText(GamePrimaryButton, 'Play again'),
      findsOneWidget,
    );
    expect(screen(tester).state.captionFor(en), isNull);
    expect(rowTitles(tester), [
      SnakesStrings.seeLastGame(en),
      SnakesStrings.pastGames(en),
    ]);
    // No numbers in front of them (decision 30).
    expect(find.text('1. ${SnakesStrings.seeLastGame(en)}'), findsNothing);
    expect(find.text(SnakesStrings.seeLastGame(en)), findsOneWidget);

    await tester.tap(find.text(SnakesStrings.seeLastGame(en)));
    await tester.pumpAndSettle();
    expect(find.text(snakesOpened('s1')), findsOneWidget);
    expect(gateway.count('createSession'), 0);
  });

  testWidgets('See the last game is offered while a new game is open too', (
    tester,
  ) async {
    // Decision 30: a partner who starts the next game at once does not take
    // the last result away.
    gateway.game = _completed;
    gateway.game = const SnakesFacts.invited(from: snakesMe, sessionId: 's2');
    await pumpPage(tester);

    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
    expect(rowTitles(tester), [
      GameStrings.openGame,
      SnakesStrings.seeLastGame(en),
      SnakesStrings.pastGames(en),
    ]);

    await tester.tap(find.text(SnakesStrings.seeLastGame(en)));
    await tester.pumpAndSettle();
    expect(find.text(snakesOpened('s1')), findsOneWidget);
    await back(tester);

    // The control: Open game opens the new game.
    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    expect(find.text(snakesOpened('s2')), findsOneWidget);
  });

  testWidgets('Play creates a game and opens it, with no question asked', (
    tester,
  ) async {
    // Decision 6.
    await pumpPage(tester);

    await tapPrimary(tester);

    expect(find.byType(Dialog), findsNothing);
    expect(gateway.count('createSession'), 1);
    expect(gateway.game?.sessionId, 's2');
    expect(gateway.game?.status, 'invited');
    expect(gateway.game?.initiatorId, snakesMe);
    expect(find.text(snakesOpened('s2')), findsOneWidget);
  });

  testWidgets('two taps on Play create one game', (tester) async {
    // Review Focus 15: the page's onPrimary called twice in one frame.
    // Checked against the page's guard: with `if (_held) return;` taken out
    // of GameTapGuard.runOnce, create is called twice and two routes open.
    await pumpPage(tester);
    final onPrimary = screen(tester).onPrimary!;

    onPrimary();
    onPrimary();
    await tester.pumpAndSettle();

    expect(gateway.count('createSession'), 1);
    expect(find.text(snakesOpened('s2'), skipOffstage: false), findsOneWidget);

    // The control: back on the page, which now waits on Ama, a tap opens
    // the game again.
    await back(tester);
    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    expect(find.text(snakesOpened('s2')), findsOneWidget);
    expect(gateway.count('createSession'), 1);
  });

  testWidgets('Play at the hourly limit says so in the game\'s words, and the '
      'next tap asks again', (tester) async {
    // Review Focus 13.
    await pumpPage(tester);
    gateway.failNext('createSession', snakesRefusal('RATE_LIMITED'));

    final said = await quietly(() => tapPrimary(tester));

    expect(said, isNotEmpty);
    expect(find.text(SnakesStrings.tooManyGames(en)), findsOneWidget);
    expect(find.textContaining('server sentence'), findsNothing);
    expect(find.textContaining('opened:'), findsNothing);
    expect(gateway.game, isNull);
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);
    expect(primary(tester).onTap, isNotNull);
    // A failed start reads nothing again.
    expect(standingReads(), 1);

    // The control: the next tap creates and opens the game.
    await tapPrimary(tester);
    expect(gateway.count('createSession'), 2);
    expect(find.text(snakesOpened('s2')), findsOneWidget);
  });

  testWidgets('a failed Play keeps its key and re-reads nothing: the next '
      'Play is the same request', (tester) async {
    // Write rule 1: said in place, nothing a session router watches is
    // invalidated, the control works again.
    await pumpPage(tester);
    gateway.failNext('createSession', Exception('offline'));

    await quietly(() => tapPrimary(tester));
    expect(find.text(GameStrings.couldNotStart), findsOneWidget);
    expect(find.textContaining('offline'), findsNothing);
    expect(find.textContaining('opened:'), findsNothing);
    // A failed start reads nothing again.
    expect(standingReads(), 1);
    expect(primary(tester).onTap, isNotNull);

    await tapPrimary(tester);
    expect(gateway.createKeys, hasLength(2));
    expect(gateway.createKeys[1], gateway.createKeys[0]);
    expect(find.text(snakesOpened('s2')), findsOneWidget);
  });

  testWidgets('with no relationship, Play says so and creates nothing', (
    tester,
  ) async {
    gateway.relationships.clear();
    await pumpPage(tester);
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);

    await quietly(() => tapPrimary(tester));

    expect(find.text(GameStrings.needsRelationship), findsOneWidget);
    expect(gateway.count('createSession'), 0);
    expect(find.textContaining('opened:'), findsNothing);
    // With no couple the standing never asks for an open game.
    expect(standingReads(), 0);
    expect(gateway.coupleReads, [snakesMe, snakesMe]);
  });

  testWidgets('Join accepts and opens the game', (tester) async {
    // D12.
    gateway.game = _theirInvitation;
    await pumpPage(tester);

    await tapPrimary(tester);

    expect(gateway.count('acceptSession'), 1);
    expect(gateway.game?.status, 'active');
    expect(gateway.game?.currentTurn, snakesMe);
    expect(find.text(snakesOpened('s1')), findsOneWidget);
    expect(container(tester).read(snakesJoinFailedProvider('s1')), isFalse);
  });

  testWidgets('two taps on Join accept once', (tester) async {
    // Review Focus 15. Checked against the page's guard: with
    // `if (_held) return;` taken out of GameTapGuard.runOnce, accept is
    // called twice.
    gateway.game = _theirInvitation;
    await pumpPage(tester);
    final onPrimary = screen(tester).onPrimary!;

    onPrimary();
    onPrimary();
    await tester.pumpAndSettle();

    expect(gateway.count('acceptSession'), 1);
    expect(find.text(snakesOpened('s1'), skipOffstage: false), findsOneWidget);
    expect(gateway.game?.status, 'active');
  });

  testWidgets('a Join that fails opens the invitation with its failure '
      'flagged; one that then works clears it', (tester) async {
    gateway.game = _theirInvitation;
    await pumpPage(tester);
    gateway.failNext('acceptSession', Exception('offline'));

    await quietly(() => tapPrimary(tester));

    expect(gateway.count('acceptSession'), 1);
    expect(gateway.game?.status, 'invited');
    expect(find.text(snakesOpened('s1')), findsOneWidget);
    expect(container(tester).read(snakesJoinFailedProvider('s1')), isTrue);
    // Said on the invitation it opens, not here.
    expect(find.byType(SnackBar), findsNothing);

    await back(tester);
    expect(find.widgetWithText(GamePrimaryButton, 'Join'), findsOneWidget);
    await tapPrimary(tester);

    expect(gateway.count('acceptSession'), 2);
    expect(gateway.game?.status, 'active');
    expect(find.text(snakesOpened('s1')), findsOneWidget);
    expect(container(tester).read(snakesJoinFailedProvider('s1')), isFalse);
  });

  // Decision 18: what accept can send that says the game has moved is news,
  // not a failure; anything else is flagged. The control is UNAUTHORIZED,
  // flagged and still opened.
  for (final (code, flagged) in [
    ('SESSION_EXPIRED', false),
    ('FORBIDDEN', false),
    ('NOT_FOUND', false),
    ('UNAUTHORIZED', true),
  ]) {
    testWidgets(
      flagged
          ? 'a Join refused for a reason that is not news opens it, with '
              'the failure flagged ($code)'
          : 'a Join the server refuses because the game moved opens it, '
              'with nothing flagged ($code)',
      (tester) async {
        gateway.game = _theirInvitation;
        await pumpPage(tester);
        gateway.failNext('acceptSession', snakesRefusal(code));

        await quietly(() => tapPrimary(tester));

        expect(gateway.count('acceptSession'), 1);
        expect(find.text(snakesOpened('s1')), findsOneWidget);
        expect(container(tester).read(snakesJoinFailedProvider('s1')), flagged);
        expect(find.byType(SnackBar), findsNothing);
        expect(find.textContaining('server sentence'), findsNothing);
      },
    );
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
      snakesController
          .onPrimary(probeContext, probeRef, seen)
          .then((_) => started = true),
    );
    await tester.pumpAndSettle();
    expect(find.text(snakesOpened('s2')), findsOneWidget);
    expect(started, isTrue);

    var opened = false;
    unawaited(
      snakesController
          .openSession(probeContext, probeRef, sessionId: 's2')
          .then((_) => opened = true),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(snakesOpened('s2'), skipOffstage: false),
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
          ...snakesStandIns(),
          GoRoute(
            path: '/landing',
            builder:
                (context, state) =>
                    const GameLandingPage(gameType: 'snakes_and_ladders'),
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
    gateway.game = _theirInvitation;

    await tester.tap(find.text(_Opener.label));
    await tester.pumpAndSettle();
    expect(standingReads(), 2);
    expect(find.widgetWithText(GamePrimaryButton, 'Join'), findsOneWidget);
    expect(find.text('AMA STARTED A GAME'), findsOneWidget);
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsNothing);
  });

  testWidgets('a second landing page opened over a first builds cleanly and '
      'reads again after its frame', (tester) async {
    // Two pages watch where the couple stands: the one opening over the
    // other drops it after its first frame, never while either is being
    // built. Checked against invalidating inside watchLanding: it then
    // throws on the second page's first frame.
    gateway.game = _myInvitation;
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const GameLandingPage(gameType: 'snakes_and_ladders'),
        prefs: await testPrefs(),
        overrides: overrides(),
        routes: [
          ...snakesStandIns(),
          GoRoute(
            path: '/landing',
            builder:
                (context, state) =>
                    const GameLandingPage(gameType: 'snakes_and_ladders'),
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

  testWidgets('coming back to the page reads again, and a name that failed '
      'to read is asked again', (tester) async {
    // Checked against taking the name's drop out of onResume: the name
    // stays "your partner".
    gateway.game = _myInvitation;
    var nameFails = true;
    var nameReads = 0;
    await quietly(
      () => pumpPage(
        tester,
        extra: [
          snakesPartnerNameProvider.overrideWith((ref, partnerId) async {
            nameReads++;
            if (nameFails) throw Exception('offline');
            return 'Ama';
          }),
        ],
      ),
    );
    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for your partner'),
      findsOneWidget,
    );
    expect(nameReads, 1);
    expect(standingReads(), 1);

    nameFails = false;
    // Ama joins while the player looks at the invitation.
    gateway.game = _myInvitation.copyWith(
      status: 'active',
      currentTurn: snakesPartner,
      startedAt: Duration.zero,
    );
    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    expect(find.text(snakesOpened('s1')), findsOneWidget);
    expect(standingReads(), 1, reason: 'covered, not back yet');

    await back(tester);

    expect(standingReads(), 2);
    expect(nameReads, 2);
    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
    expect(find.text('NO ROLLS YET'), findsOneWidget);
  });

  testWidgets('coming back reads a couple read that failed again', (
    tester,
  ) async {
    gateway.game = const SnakesFacts();
    gateway.coupleReadsFail = true;
    await quietly(() => pumpPage(tester));
    // Nothing known: Play stands in.
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);
    expect(standingReads(), 0);

    gateway.coupleReadsFail = false;
    // The failed couple read was dropped as it failed (snakesCoupleOf):
    // the standing read again on coming back asks for it anew.
    await tester.tap(find.byIcon(Icons.question_mark_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text(GameStrings.gotIt));
    await tester.pumpAndSettle();

    expect(standingReads(), 1);
    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);
  });

  testWidgets('Play again creates a new game, never opens the finished one', (
    tester,
  ) async {
    // The status decides, never the id: `finished` carries the last
    // finished game's id, and Play again must not open it.
    gateway.game = _completed;
    await pumpPage(tester);
    expect(screen(tester).state.status, GameLandingStatus.finished);
    expect(screen(tester).state.sessionId, 's1');

    await tapPrimary(tester);

    expect(gateway.count('createSession'), 1);
    expect(find.text(snakesOpened('s2')), findsOneWidget);
    expect(find.text(snakesOpened('s1'), skipOffstage: false), findsNothing);
  });

  testWidgets('a Play that fails after the page has gone throws nothing, and '
      'is still said', (tester) async {
    // The messenger is taken before the first await. The control for the
    // line itself is the failed-Play test above, with the page still there.
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const _Opener(),
        prefs: await testPrefs(),
        overrides: overrides(),
        routes: [
          ...snakesStandIns(),
          GoRoute(
            path: '/landing',
            builder:
                (context, state) =>
                    const GameLandingPage(gameType: 'snakes_and_ladders'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(_Opener.label));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);

    final hold = Completer<void>();
    gateway.holdNext('createSession', hold);
    gateway.failNext('createSession', Exception('offline'));
    await tester.tap(find.byType(GamePrimaryButton));
    await tester.pump();
    expect(gateway.count('createSession'), 1, reason: 'the create is out');

    // The page goes while the create is held.
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(find.byType(GameLandingPage), findsNothing);

    await quietly(() async {
      hold.complete();
      await tester.pumpAndSettle();
    });

    expect(tester.takeException(), isNull);
    expect(find.text(GameStrings.couldNotStart), findsOneWidget);
    expect(find.textContaining('opened:'), findsNothing);
  });

  testWidgets('a roll\'s session event reads where the couple stands again', (
    tester,
  ) async {
    gateway.game = _myRoll.copyWith(currentTurn: snakesPartner);
    await pumpPage(tester);
    expect(standingReads(), 1);
    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );

    // Ama rolls 4: 50 to 54.
    gateway.game = gateway.game!.rolled(snakesPartner, 4, Duration.zero);
    events.add(null);
    await tester.pumpAndSettle();
    // The event landed: where the couple stands was asked again.
    expect(standingReads(), 2);

    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);
    expect(find.text('YOU 34 · AMA 54'), findsOneWidget);
  });

  testWidgets('a live event of the open game reads again', (tester) async {
    gateway.game = _myInvitation;
    await pumpPage(tester);
    expect(standingReads(), 1);
    expect(find.text('INVITATION SENT'), findsOneWidget);

    // Ama joins.
    gateway.game = _myInvitation.copyWith(
      status: 'active',
      currentTurn: snakesPartner,
      startedAt: Duration.zero,
    );
    live.fire();
    await tester.pumpAndSettle();
    // The event landed: where the couple stands was asked again.
    expect(standingReads(), 2);

    expect(find.text('NO ROLLS YET'), findsOneWidget);
  });

  testWidgets('a second account on the same phone meets its own standing', (
    tester,
  ) async {
    // Review Focus 9: no restart between the two.
    gateway.game = _myInvitation;
    await pumpPage(
      tester,
      partnerNames: {snakesPartner: 'Ama', snakesMe: 'Kofi'},
    );
    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );

    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    // Ama signs in on this phone meanwhile.
    gateway.signedIn = snakesPartner;
    await back(tester);

    expect(find.widgetWithText(GamePrimaryButton, 'Join'), findsOneWidget);
    expect(find.text('KOFI STARTED A GAME'), findsOneWidget);
    expect(find.textContaining('Ama'), findsNothing);
    expect(gateway.coupleReads, containsAllInOrder([snakesMe, snakesPartner]));

    // The control: Join is Ama's to make, and it is made.
    await tapPrimary(tester);
    expect(gateway.count('acceptSession'), 1);
    expect(gateway.game?.status, 'active');
    expect(gateway.game?.currentTurn, snakesPartner);
    expect(find.text(snakesOpened('s1')), findsOneWidget);
  });

  testWidgets('a failed read is Play, not a dead button, and Play then opens '
      'the open game', (tester) async {
    gateway.game = _myRoll;
    gateway.failNext('getActiveSession', Exception('offline'));
    await quietly(() => pumpPage(tester));

    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);
    expect(primary(tester).onTap, isNotNull);

    await tapPrimary(tester);

    // The server answers create with the couple's open game.
    expect(gateway.count('createSession'), 1);
    expect(gateway.games.keys, ['s1']);
    expect(find.text(snakesOpened('s1')), findsOneWidget);
  });

  testWidgets('rows open nothing while the standing is being read with '
      'nothing known', (tester) async {
    gateway.game = _completed;
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.finished);
    final rows = snakesController.entries(probeContext, probeRef, seen);
    expect(rows.map((row) => row.title), [
      SnakesStrings.seeLastGame(en),
      SnakesStrings.pastGames(en),
    ]);

    // Ama signs in; where she stands is read, and held.
    final hold = Completer<void>();
    final before = gateway.log.length;
    // The standing kept for the first account is dropped too and asks
    // first (its couple is already read); hers asks after reading her
    // couple. The fake's onCall sets the NEXT call's hold: armed on the
    // first, it holds hers.
    var armed = false;
    gateway.onCall = (name) {
      if (name != 'getActiveSession' || armed) return;
      armed = true;
      gateway.holdNext(name, hold);
    };
    gateway.signedIn = snakesPartner;
    snakesController.onResume(probeRef);
    await tester.pump();
    await tester.pump();
    gateway.onCall = null;
    expect(seen.status, GameLandingStatus.loading);
    // Her read is out, made as her, and held: still loading after the wait
    // below.
    final since = [
      for (final call in gateway.log.skip(before))
        if (call.name == 'getActiveSession') call.caller,
    ];
    expect(since, [snakesPartner, snakesPartner], reason: 'her read is out');

    for (final row in rows) {
      await row.onTap!(probeContext);
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('opened:'), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
    // Her read is the one held: nothing known yet.
    expect(seen.status, GameLandingStatus.loading);

    hold.complete();
    await tester.pumpAndSettle();
    // The control: with her read back, the same row opens the game.
    expect(seen.status, GameLandingStatus.finished);
    await rows.first.onTap!(probeContext);
    await tester.pumpAndSettle();
    expect(find.text(snakesOpened('s1')), findsOneWidget);
  });

  test(
    'the definition: the tagline, six rules, no row numbers, and a hero',
    () {
      expect(snakesGame.gameType, 'snakes_and_ladders');
      expect(snakesGame.title, 'Snakes and Ladders');
      expect(snakesGame.collectionLabel, 'Arcade');
      expect(snakesGame.tagline, 'No questions, just a die');
      expect(snakesGame.howToPlayIn(en), SnakesStrings.howToPlay(en));
      expect(snakesGame.howToPlayIn(en), hasLength(6));
      expect(snakesGame.numberedRows, isFalse);
      expect(snakesGame.controller, isA<SnakesController>());
      expect(snakesGame.availability, GameAvailability.launch);
      expect(snakesTheme.primary, GameColors.snakesAndLadders);
      expect(snakesGame.theme.primary, GameColors.snakesAndLadders);
      expect(
        GameRegistry(gameCatalogue).byType('snakes_and_ladders'),
        same(snakesGame),
      );
    },
  );

  testWidgets('the top of the page is the game\'s drawn scene', (tester) async {
    // The approved scene (owner 2026-12-11) stands in for the old sample
    // board: the landing page draws the game's artwork, not its hero.
    await pumpPage(tester);
    // The first artwork is the page's own; More games' thumbnails follow.
    final top = find.byType(GameArtwork).first;
    final art = tester.widget<GameArtwork>(top);
    expect(art.definition, same(snakesGame));
    expect(
      find.descendant(of: top, matching: find.byType(GameArtScene)),
      findsOneWidget,
    );
    expect(find.byType(SnakesSample), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
