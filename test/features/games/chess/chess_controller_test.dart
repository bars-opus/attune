import 'dart:async';
import 'dart:io';

import 'package:attune/features/games/chess/chess_game.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/presentation/chess_calls.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_artwork.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_registry.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/games_catalogue.dart';
import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/platform/shell/game_landing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import '../platform/support/quietly.dart';
import '../platform/support/route_recorder.dart';
import 'support/chess_fakes.dart';
import 'support/chess_landing_support.dart';
import '../support/en.dart';

const chessController = ChessController();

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
    final state = chessController.watchLanding(ref);
    onState(state, context, ref);
    return Scaffold(body: Center(child: Text('status:${state.status.name}')));
  }
}

/// A page with one button that opens the landing page, so it can be opened
/// a second time in the same app run.
class _Opener extends StatelessWidget {
  const _Opener();

  static const String label = 'open Chess';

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

/// The partner's invitation (the partner plays White).
const ChessFacts _theirInvitation = ChessFacts.invited();

/// The viewer's invitation.
const ChessFacts _myInvitation = ChessFacts.invited(from: chessMe);

/// Two moves in: the viewer (White) to move.
final ChessFacts _myMove = const ChessFacts().after(['e2e4', 'e7e5']);

/// One move in: Ama (Black) to move.
final ChessFacts _theirMove = const ChessFacts().after(['e2e4']);

/// Fool's mate: Ama mates the viewer.
final ChessFacts _completed = const ChessFacts().after([
  'f2f3',
  'e7e5',
  'g2g4',
  'd8h4',
]);

/// The landing page of Chess: its button, its caption, its rows, where the
/// couple stands and how it is read again.
void main() {
  setUpAll(loadGameTestFonts);

  late FakeChessGateway gateway;
  late ControlledLive live;
  late StreamController<void> events;

  late GameLandingState seen;
  late BuildContext probeContext;
  late WidgetRef probeRef;

  setUp(() {
    gateway = FakeChessGateway(game: null);
    live = ControlledLive();
    events = StreamController<void>.broadcast();
  });
  tearDown(() async {
    gateway.verifyAllUsed();
    await live.close();
    await events.close();
  });

  List<Override> overrides({String? partnerName = 'Ama'}) =>
      chessLandingOverrides(
        gateway: gateway,
        live: live,
        events: events,
        partnerName: partnerName,
      );

  /// How many times where the couple stands was read (each read asks
  /// get_active_chess_session once).
  int standingReads() => gateway.count('getActiveSession');

  Future<void> pumpPage(
    WidgetTester tester, {
    String? partnerName = 'Ama',
    List<Override> extra = const [],
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const GameLandingPage(gameType: 'chess'),
        prefs: await testPrefs(),
        overrides: [...overrides(partnerName: partnerName), ...extra],
        routes: chessStandIns(),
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
        routes: chessStandIns(),
      ),
    );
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
    expect(find.text(ChessStrings.seeLastGame(en)), findsNothing);
    expect(find.text(ChessStrings.pastGames(en)), findsNothing);
    expect(find.text(ChessStrings.tagline(en)), findsOneWidget);
    expect(standingReads(), 1);
  });

  testWidgets('their invitation: Join, and the caption names them', (
    tester,
  ) async {
    gateway.game = _theirInvitation;
    await pumpPage(tester);

    expect(find.widgetWithText(GamePrimaryButton, 'Join'), findsOneWidget);
    expect(primary(tester).onTap, isNotNull);
    expect(screen(tester).state.captionFor(en), 'Ama started a game');
    expect(screen(tester).entries, isEmpty);
  });

  testWidgets('an unknown partner: Your partner started a game', (
    tester,
  ) async {
    gateway.game = _theirInvitation;
    await pumpPage(tester, partnerName: null);

    expect(screen(tester).state.captionFor(en), 'Your partner started a game');
    expect(find.textContaining('Ama'), findsNothing);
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
    expect(screen(tester).state.captionFor(en), ChessStrings.captionInvitationSent(en));
    expect(rowTitles(tester), [GameStrings.openGame]);

    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    expect(find.text(chessOpened('s1')), findsOneWidget);
    expect(gateway.count('acceptSession'), 0);
    expect(gateway.count('createSession'), 0);
  });

  testWidgets('my move: Your turn opens the game', (tester) async {
    gateway.game = _myMove;
    await pumpPage(tester);

    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);
    expect(screen(tester).state.captionFor(en), ChessStrings.yourMove(en));
    expect(screen(tester).entries, isEmpty);

    await tapPrimary(tester);
    expect(find.text(chessOpened('s1')), findsOneWidget);
    expect(gateway.count('acceptSession'), 0);
    expect(gateway.count('createSession'), 0);
  });

  testWidgets('their move: Waiting for Ama, whose move it is, and Open game', (
    tester,
  ) async {
    gateway.game = _theirMove;
    await pumpPage(tester);

    expect(
      find.widgetWithText(GamePrimaryButton, 'Waiting for Ama'),
      findsOneWidget,
    );
    expect(screen(tester).state.captionFor(en), ChessStrings.theirMove(en, 'Ama'));
    expect(rowTitles(tester), [GameStrings.openGame]);

    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    expect(find.text(chessOpened('s1')), findsOneWidget);
  });

  testWidgets('the last game finished: Play again, with See the last game '
      'first and Past games after', (tester) async {
    gateway.game = _completed;
    expect(gateway.game?.status, 'completed', reason: 'the control');
    await pumpPage(tester);

    expect(
      find.widgetWithText(GamePrimaryButton, 'Play again'),
      findsOneWidget,
    );
    expect(screen(tester).state.captionFor(en), isNull);
    expect(rowTitles(tester), [
      ChessStrings.seeLastGame(en),
      ChessStrings.pastGames(en),
    ]);
    expect(find.text('1. ${ChessStrings.seeLastGame(en)}'), findsNothing);

    await tester.tap(find.text(ChessStrings.seeLastGame(en)));
    await tester.pumpAndSettle();
    expect(find.text(chessOpened('s1')), findsOneWidget);
    expect(gateway.count('createSession'), 0);
  });

  testWidgets('See the last game is offered while a new game is open too', (
    tester,
  ) async {
    gateway.game = _completed;
    gateway.game = const ChessFacts.invited(from: chessMe, sessionId: 's2');
    gateway.nextSessionId = 's3';
    await pumpPage(tester);

    expect(rowTitles(tester), [
      GameStrings.openGame,
      ChessStrings.seeLastGame(en),
      ChessStrings.pastGames(en),
    ]);

    await tester.tap(find.text(ChessStrings.seeLastGame(en)));
    await tester.pumpAndSettle();
    expect(find.text(chessOpened('s1')), findsOneWidget);
    await back(tester);

    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    expect(find.text(chessOpened('s2')), findsOneWidget);
  });

  testWidgets('Play creates a game and pushes chessGame with the session in '
      'the query', (tester) async {
    await pumpPage(tester);

    await tapPrimary(tester);

    expect(find.byType(Dialog), findsNothing);
    expect(gateway.count('createSession'), 1);
    expect(gateway.game?.sessionId, 's2');
    expect(gateway.game?.status, 'invited');
    expect(gateway.game?.initiatorId, chessMe);
    // chessOpened reads the relationship from the path and the session
    // from the query.
    expect(find.text(chessOpened('s2')), findsOneWidget);
  });

  testWidgets('two taps on Play create one game', (tester) async {
    await pumpPage(tester);
    final onPrimary = screen(tester).onPrimary!;

    onPrimary();
    onPrimary();
    await tester.pumpAndSettle();

    expect(gateway.count('createSession'), 1);
    expect(find.text(chessOpened('s2'), skipOffstage: false), findsOneWidget);
  });

  testWidgets('Play at the hourly limit says so in the game\'s words, and the '
      'next tap asks again', (tester) async {
    await pumpPage(tester);
    gateway.failNext(chessRefusal('RATE_LIMITED'));

    final said = await quietly(() => tapPrimary(tester));

    expect(said, isNotEmpty);
    expect(find.text(ChessStrings.tooManyGames(en)), findsOneWidget);
    expect(find.textContaining('opened:'), findsNothing);
    expect(gateway.game, isNull);
    expect(standingReads(), 1);

    await tapPrimary(tester);
    expect(gateway.count('createSession'), 2);
    expect(find.text(chessOpened('s2')), findsOneWidget);
  });

  testWidgets('a failed Play keeps its key: the next Play is the same '
      'request', (tester) async {
    await pumpPage(tester);
    gateway.failNext(Exception('offline'));

    await quietly(() => tapPrimary(tester));
    expect(find.text(GameStrings.couldNotStart), findsOneWidget);
    expect(find.textContaining('offline'), findsNothing);
    expect(standingReads(), 1);

    await tapPrimary(tester);
    final keys = [
      for (final call in gateway.log)
        if (call.name == 'createSession') call.args['idempotencyKey'],
    ];
    expect(keys, hasLength(2));
    expect(keys[1], keys[0]);
    expect(find.text(chessOpened('s2')), findsOneWidget);
  });

  testWidgets('with no relationship, Play says so and creates nothing', (
    tester,
  ) async {
    gateway.relationships.clear();
    await pumpPage(tester);

    await quietly(() => tapPrimary(tester));

    expect(find.text(GameStrings.needsRelationship), findsOneWidget);
    expect(gateway.count('createSession'), 0);
    expect(find.textContaining('opened:'), findsNothing);
  });

  testWidgets('Join accepts through chess_accept_session, then opens', (
    tester,
  ) async {
    gateway.game = _theirInvitation;
    await pumpPage(tester);

    await tapPrimary(tester);

    expect(gateway.count('acceptSession'), 1);
    expect(gateway.game?.status, 'active');
    expect(find.text(chessOpened('s1')), findsOneWidget);
    expect(container(tester).read(chessJoinFailedProvider('s1')), isFalse);
  });

  testWidgets('two taps on Join accept once', (tester) async {
    gateway.game = _theirInvitation;
    await pumpPage(tester);
    final onPrimary = screen(tester).onPrimary!;

    onPrimary();
    onPrimary();
    await tester.pumpAndSettle();

    expect(gateway.count('acceptSession'), 1);
    expect(find.text(chessOpened('s1'), skipOffstage: false), findsOneWidget);
  });

  testWidgets('a Join that fails opens the invitation with chessJoinFailed '
      'true; one that then works clears it', (tester) async {
    gateway.game = _theirInvitation;
    await pumpPage(tester);
    gateway.failNext(Exception('offline'));

    await quietly(() => tapPrimary(tester));

    expect(gateway.count('acceptSession'), 1);
    expect(gateway.game?.status, 'invited');
    expect(find.text(chessOpened('s1')), findsOneWidget);
    expect(container(tester).read(chessJoinFailedProvider('s1')), isTrue);
    expect(find.byType(SnackBar), findsNothing);

    await back(tester);
    expect(find.widgetWithText(GamePrimaryButton, 'Join'), findsOneWidget);
    await tapPrimary(tester);

    expect(gateway.count('acceptSession'), 2);
    expect(gateway.game?.status, 'active');
    expect(container(tester).read(chessJoinFailedProvider('s1')), isFalse);
  });

  for (final (code, flagged) in [
    ('SESSION_EXPIRED', false),
    ('UNAUTHORIZED', true),
  ]) {
    testWidgets('a Join refused with $code opens it, flagged: $flagged', (
      tester,
    ) async {
      gateway.game = _theirInvitation;
      await pumpPage(tester);
      gateway.failNext(chessRefusal(code));

      await quietly(() => tapPrimary(tester));

      expect(gateway.count('acceptSession'), 1);
      expect(find.text(chessOpened('s1')), findsOneWidget);
      expect(container(tester).read(chessJoinFailedProvider('s1')), flagged);
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('a start and an open complete once navigation has begun', (
    tester,
  ) async {
    await pumpProbe(tester);
    expect(seen.status, GameLandingStatus.fresh);

    var started = false;
    unawaited(
      chessController
          .onPrimary(probeContext, probeRef, seen)
          .then((_) => started = true),
    );
    await tester.pumpAndSettle();
    expect(find.text(chessOpened('s2')), findsOneWidget);
    expect(started, isTrue);

    var opened = false;
    unawaited(
      chessController
          .openSession(probeContext, probeRef, sessionId: 's2')
          .then((_) => opened = true),
    );
    await tester.pumpAndSettle();
    expect(find.text(chessOpened('s2'), skipOffstage: false), findsNWidgets(2));
    expect(opened, isTrue);
  });

  testWidgets('opened a second time in the same app run, the page reads where '
      'the couple stands again', (tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const _Opener(),
        prefs: await testPrefs(),
        overrides: overrides(),
        routes: [
          ...chessStandIns(),
          GoRoute(
            path: '/landing',
            builder:
                (context, state) => const GameLandingPage(gameType: 'chess'),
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
  });

  testWidgets('a second landing page opened over a first builds cleanly and '
      'reads again after its frame', (tester) async {
    gateway.game = _myInvitation;
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameRouterHost(
        // The landing page's scene stands still, so pumpAndSettle settles.
        reduceMotion: true,
        home: const GameLandingPage(gameType: 'chess'),
        prefs: await testPrefs(),
        overrides: overrides(),
        routes: [
          ...chessStandIns(),
          GoRoute(
            path: '/landing',
            builder:
                (context, state) => const GameLandingPage(gameType: 'chess'),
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
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.byType(GameLandingPage, skipOffstage: false), findsNWidgets(2));
    expect(standingReads(), 2);
  });

  testWidgets('onResume reads where the couple stands again', (tester) async {
    gateway.game = _myInvitation;
    await pumpPage(tester);
    expect(standingReads(), 1);

    // Ama joins while the player looks at the invitation.
    gateway.game = _myInvitation.copyWith(
      status: 'active',
      currentTurn: chessPartner,
      startedAt: Duration.zero,
    );
    await tester.tap(find.text(GameStrings.openGame));
    await tester.pumpAndSettle();
    expect(standingReads(), 1, reason: 'covered, not back yet');

    await back(tester);

    expect(standingReads(), 2);
    expect(screen(tester).state.captionFor(en), ChessStrings.theirMove(en, 'Ama'));
  });

  testWidgets('a session event reads where the couple stands again', (
    tester,
  ) async {
    gateway.game = _theirMove;
    await pumpPage(tester);
    expect(standingReads(), 1);

    gateway.game = _theirMove.after(['e7e5']);
    events.add(null);
    await tester.pumpAndSettle();

    expect(standingReads(), 2);
    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);
  });

  testWidgets('a live event of the open game reads again', (tester) async {
    gateway.game = _myInvitation;
    await pumpPage(tester);
    expect(standingReads(), 1);

    gateway.game = _myInvitation.copyWith(
      status: 'active',
      currentTurn: chessMe,
      startedAt: Duration.zero,
    );
    live.fire();
    await tester.pumpAndSettle();

    expect(standingReads(), 2);
    expect(find.widgetWithText(GamePrimaryButton, 'Your turn'), findsOneWidget);
  });

  testWidgets('Play again creates a new game, never opens the finished one', (
    tester,
  ) async {
    gateway.game = _completed;
    await pumpPage(tester);
    expect(screen(tester).state.status, GameLandingStatus.finished);

    await tapPrimary(tester);

    expect(gateway.count('createSession'), 1);
    expect(find.text(chessOpened('s2')), findsOneWidget);
    expect(find.text(chessOpened('s1'), skipOffstage: false), findsNothing);
  });

  testWidgets('a failed read is Play, and Play then opens the open game', (
    tester,
  ) async {
    gateway.game = _myMove;
    gateway.failNext(Exception('offline'));
    await quietly(() => pumpPage(tester));

    expect(find.widgetWithText(GamePrimaryButton, 'Play'), findsOneWidget);

    await tapPrimary(tester);

    expect(gateway.count('createSession'), 1);
    expect(gateway.games.keys, ['s1']);
    expect(find.text(chessOpened('s1')), findsOneWidget);
  });

  test('the definition: the tagline, five rules, no row numbers, and a '
      'hero', () {
    expect(chessGame.gameType, 'chess');
    expect(chessGame.title, 'Chess');
    expect(chessGame.collectionLabel, 'Arcade');
    expect(chessGame.tagline, ChessStrings.tagline(en));
    expect(chessGame.howToPlayIn(en), ChessStrings.howToPlay(en));
    expect(ChessStrings.howToPlay(en), [
      'You and your partner take turns to move one piece. White moves '
          'first.',
      'Touch one of your pieces to see every square it can go to.',
      'You win by checkmate: your partner\'s king is attacked and cannot '
          'get away.',
      'There is no clock. Move whenever you have a minute, and your '
          'partner is told it is their move.',
      'Tap the round button with the cap beside your name to see how each '
          'piece moves.',
    ]);
    expect(chessGame.numberedRows, isFalse);
    expect(chessGame.controller, isA<ChessController>());
    expect(chessGame.availability, GameAvailability.launch);
    expect(chessTheme.primary, GameColors.chess);
    expect(chessGame.theme.primary, GameColors.chess);
    expect(GameRegistry(gameCatalogue).byType('chess'), same(chessGame));
  });

  // Task 20: the drawn scene took the sample board's place at the top of
  // the page (the sample is now only the fallback, as other games' are).
  testWidgets('the top of the page is the drawn scene, still and silent', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpPage(tester);
    // The top of the page, and More games' tiles: every one a drawn scene.
    expect(find.byType(GameArtScene), findsWidgets);
    expect(find.byType(ChessSample), findsNothing);
    // Under Reduce Motion each is a still frame.
    expect(
      tester
          .widgetList<GameArtScene>(find.byType(GameArtScene))
          .map((scene) => scene.animate),
      everyElement(isFalse),
    );
    expect(
      find.ancestor(
        of: find.byType(GameArtScene),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
    expect(
      find.bySemanticsLabel(RegExp('knight', caseSensitive: false)),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  // Review Phase 3 M6: a log line names the kind of failure, never its text
  // (a PostgrestException or socket error can carry details).
  test('no chess log line carries an error\'s text', () {
    final interpolated = RegExp(r'debugPrint\([^;]*\$\{?error(?![.\w])');
    final offenders = <String>[];
    for (final file
        in Directory('lib/features/games/chess')
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart'))) {
      for (final match in interpolated.allMatches(file.readAsStringSync())) {
        offenders.add('${file.path}: ${match.group(0)}');
      }
    }
    expect(offenders, isEmpty);
  });
}
