import 'dart:async';
import 'dart:io';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/features/games/platform/feel/game_feedback.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/platform/shell/game_write_status.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_game_screen.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_invitation_screen.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_play_screen.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/screens/snakes_result_screen.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/snakes_calls.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_die_tile.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_game_ui.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/widgets/snakes_tile_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_alone_host.dart';
import '../platform/support/game_test_support.dart';
import 'support/snakes_fakes.dart';
import 'support/snakes_router_host.dart';
import '../support/en.dart';

/// Every event the game fires, by name, in order.
class _RecordingFeedback extends GameFeedback {
  _RecordingFeedback(super.ref, this.said);

  final List<String> said;

  @override
  void fire(GameEvent event) => said.add(event.name);

  @override
  void tick() => said.add('tick');
}

/// Snakes and Ladders' session router, the real SnakesGameScreen on the
/// app's route shape: which game, the read again on opening, the step's
/// screen, the live events, the last move under an open board before the
/// result, coming back to the front, Leave game, and the route with no
/// session.
///
/// Reads are counted as getState calls alone.
void main() {
  setUpAll(loadGameTestFonts);

  /// My roll, nobody has rolled.
  const fresh = SnakesFacts();

  /// I rolled 3 (round 1), Ama rolled 5 (round 2): my roll, round 3.
  final myTurn = const SnakesFacts().after([3, 5]);

  /// I rolled 3 (round 1): Ama's roll, round 2.
  final theirTurn = const SnakesFacts().after([3]);

  const myInvitation = SnakesFacts.invited(from: snakesMe);
  const theirInvitation = SnakesFacts.invited();

  /// My roll, me on 97: a 3 reaches 100.
  const nearHome = SnakesFacts(positionA: 40, positionB: 97, currentRound: 9);

  /// Ama's roll, Ama on 97: a 3 reaches 100.
  const theirNearHome = SnakesFacts(
    positionA: 97,
    positionB: 40,
    currentRound: 9,
    currentTurn: snakesPartner,
  );

  late FakeSnakesGateway gateway;
  late ControlledLive live;
  late List<String> said;

  setUp(() {
    gateway = FakeSnakesGateway();
    live = ControlledLive();
    said = [];
  });
  tearDown(() async {
    gateway.onCall = null;
    gateway.verifyAllUsed();
    await live.close();
  });

  int reads() => gateway.count('getState');
  int count(String event) => said.where((e) => e == event).length;

  List<Override> overrides({
    String? signedIn = snakesMe,
    String? partnerName = 'Ama',
    Map<String, String?>? partnerNames,
    Future<String?> Function()? nameRead,
  }) => [
    ...snakesOverrides(
      gateway: gateway,
      signedIn: signedIn,
      partnerName: partnerName,
      partnerNames: partnerNames,
      live: live,
    ),
    gameFeedbackProvider.overrideWith((ref) => _RecordingFeedback(ref, said)),
    // The partner's name, answered when the test says: in place of the
    // fakes' immediate one (the later override of a family is the one used).
    if (nameRead != null)
      snakesPartnerNameProvider.overrideWith((ref, partnerId) {
        gateway.nameReads.add(partnerId);
        return nameRead();
      }),
  ];

  Future<void> pump(
    WidgetTester tester, {
    SnakesFacts? game,
    String? sessionId = 's1',
    bool fromAPage = true,
    String? signedIn = snakesMe,
    String? partnerName = 'Ama',
    Map<String, String?>? partnerNames,
    ThemeData? theme,
    bool reduceMotion = true,
    bool settle = true,
    Future<String?> Function()? nameRead,
  }) async {
    if (game != null) gateway.game = game;
    await pumpSnakesRouter(
      tester,
      overrides: overrides(
        signedIn: signedIn,
        partnerName: partnerName,
        partnerNames: partnerNames,
        nameRead: nameRead,
      ),
      sessionId: sessionId,
      fromAPage: fromAPage,
      theme: theme,
      reduceMotion: reduceMotion,
      settle: settle,
    );
  }

  /// The game's route closed (the app closed), whatever it holds back.
  Future<void> close(WidgetTester tester) async {
    Navigator.of(tester.element(find.byType(SnakesGameScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(SnakesGameScreen), findsNothing);
  }

  SnakesFacts now() => gateway.game!;

  Finder primary(String label) => find.widgetWithText(GamePrimaryButton, label);
  Finder secondary(String label) =>
      find.widgetWithText(GameSecondaryButton, label);
  Finder inDialog(String text) =>
      find.descendant(of: find.byType(AlertDialog), matching: find.text(text));
  Finder die() => find.byType(SnakesDieTile);
  SnakesDieTile dieTile(WidgetTester tester) =>
      tester.widget<SnakesDieTile>(die());
  SnakesTileBoard boardOf(WidgetTester tester) =>
      tester.widget<SnakesTileBoard>(
        find.descendant(
          of: find.byType(SnakesPlayScreen),
          matching: find.byType(SnakesTileBoard),
        ),
      );
  SnakesMovingToken? moving(WidgetTester tester) =>
      boardOf(tester).moving?.value;
  SnakesPlayScreen playScreen(WidgetTester tester) =>
      tester.widget<SnakesPlayScreen>(find.byType(SnakesPlayScreen));
  int marks(WidgetTester tester) =>
      snakesRouterContainer(tester).read(gameWriteLandedProvider('s1'));
  String sentence(int die, int to, {String? who}) =>
      '${who ?? 'You'} rolled $die and moved to\u00A0$to.';

  /// A partner's move, delivered, and proven to have landed: the game was
  /// asked for.
  Future<void> fire(WidgetTester tester) async {
    final before = reads();
    live.fire();
    for (var i = 0; i < 3 && reads() == before; i++) {
      await tester.pump(Duration.zero);
    }
    expect(reads(), before + 1, reason: 'the live event landed');
    await tester.pump(Duration.zero);
  }

  /// Ama rolls [die] on the server.
  void partnerRolls(int die) {
    gateway.now += const Duration(seconds: 5);
    gateway.game = now().rolled(snakesPartner, die, gateway.now);
  }

  Future<void> tapDie(WidgetTester tester) async {
    expect(dieTile(tester).look, SnakesDieLook.ready);
    // The shortest throw: see snakes_play_test.dart.
    dieTile(tester).onRoll!(0);
    await tester.pump();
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

  /// What was announced to a screen reader, in order.
  List<String> listenToAnnouncements(WidgetTester tester) {
    final heard = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        final event = message as Map<Object?, Object?>;
        if (event['type'] == 'announce') {
          heard.add(
            (event['data'] as Map<Object?, Object?>)['message'] as String,
          );
        }
        return null;
      },
    );
    addTearDown(
      () => messenger.setMockDecodedMessageHandler<dynamic>(
        SystemChannels.accessibility,
        null,
      ),
    );
    return heard;
  }

  /// The labels of every live region on the board: what a screen reader
  /// is told as each appears.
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

  /// The gear's settings at Support, where Leave game is.
  Future<void> openSupport(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(GameStrings.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(GameStrings.support));
    await tester.pumpAndSettle();
    expect(find.text(GameStrings.howToPlay), findsOneWidget);
  }

  /// Leave game from the gear, and the question asked.
  Future<void> askToLeave(WidgetTester tester) async {
    await openSupport(tester);
    await tester.tap(find.text(SnakesStrings.endThisGame(en)));
    await tester.pumpAndSettle();
    expect(find.text(SnakesStrings.leaveTitle(en)), findsOneWidget);
  }

  Future<void> confirmEnd(WidgetTester tester) async {
    await tester.tap(inDialog(SnakesStrings.endGame(en)));
    await tester.pump();
  }

  test(
    'every step has a screen, and only a game in play offers Leave game',
    () {
      final readings = <SnakesStepKind, SnakesReading>{
        SnakesStepKind.notFound: const SnakesReading(
          session: null,
          viewerId: snakesMe,
        ),
        SnakesStepKind.invitationSent: snakesReading(myInvitation),
        SnakesStepKind.invitation: snakesReading(theirInvitation),
        SnakesStepKind.endedUnplayed: snakesReading(
          theirInvitation.copyWith(status: 'abandoned'),
        ),
        SnakesStepKind.ended: snakesReading(
          myTurn.copyWith(status: 'abandoned', currentTurn: null),
        ),
        SnakesStepKind.play: snakesReading(myTurn),
        SnakesStepKind.result: snakesReading(theirNearHome.after([3])),
      };
      const screens = <SnakesStepKind, Type>{
        SnakesStepKind.notFound: SnakesStatusScreen,
        SnakesStepKind.invitationSent: SnakesInvitationScreen,
        SnakesStepKind.invitation: SnakesInvitationScreen,
        SnakesStepKind.endedUnplayed: SnakesStatusScreen,
        SnakesStepKind.ended: SnakesStatusScreen,
        SnakesStepKind.play: SnakesPlayScreen,
        SnakesStepKind.result: SnakesResultScreen,
      };
      expect(SnakesStepKind.values, isNotEmpty);
      expect(readings.keys.toSet(), SnakesStepKind.values.toSet());
      final keys = <Key?>{};
      for (final kind in SnakesStepKind.values) {
        final reading = readings[kind]!;
        expect(snakesStepFor(reading), kind, reason: kind.name);
        final screen = snakesStepScreen(l: en, kind,
          reading,
          partnerName: 'Ama',
          onBack: () {},
          onLeave: () {},
          partnerNameSettled: true,
        );
        expect(screen.runtimeType, screens[kind], reason: kind.name);
        expect(
          screen.key,
          ValueKey('snakes-$kind-${reading.session?.sessionId}'),
        );
        keys.add(screen.key);
        expect(snakesOffersLeave(kind), kind == SnakesStepKind.play);
      }
      // Each step a key of its own: the invitation's two faces are never one.
      expect(keys, hasLength(SnakesStepKind.values.length));

      // The router's own screens say what they are.
      String? titleOf(SnakesStepKind kind) =>
          (snakesStepScreen(l: en, kind,
                    readings[kind]!,
                    partnerName: 'Ama',
                    onBack: () {},
                    onLeave: () {},
                    partnerNameSettled: true,
                  )
                  as SnakesStatusScreen)
              .title;
      expect(titleOf(SnakesStepKind.notFound), SnakesStrings.notFoundTitle(en));
      expect(
        titleOf(SnakesStepKind.endedUnplayed),
        SnakesStrings.endedUnplayedTitle(en),
      );
      expect(titleOf(SnakesStepKind.ended), SnakesStrings.endedTitle(en));
      final ended =
          snakesStepScreen(l: en, SnakesStepKind.ended,
                readings[SnakesStepKind.ended]!,
                partnerName: 'Ama',
                onBack: () {},
                onLeave: () {},
                partnerNameSettled: true,
              )
              as SnakesStatusScreen;
      expect(ended.message, SnakesStrings.endedBody(en, 3, 5, 'Ama'));
      expect(ended.actionLabel, GameStrings.backToGames);

      // The ending under an open board: the board, drawn for the result.
      expect(
        snakesStepScreen(l: en, SnakesStepKind.play,
          readings[SnakesStepKind.result]!,
          onBack: () {},
          onLeave: () {},
          partnerNameSettled: true,
        ),
        isA<SnakesPlayScreen>(),
      );

      // Never a screen handed a reading it cannot stand on: no session, or
      // an account that is not a member, is the not-found screen on any step.
      final stranger = snakesReading(myTurn, viewer: 'zed');
      for (final kind in SnakesStepKind.values) {
        for (final reading in [readings[SnakesStepKind.notFound]!, stranger]) {
          expect(
            snakesStepScreen(l: en, kind,
              reading,
              onBack: () {},
              onLeave: () {},
              partnerNameSettled: true,
            ),
            isA<SnakesStatusScreen>().having(
              (screen) => screen.title,
              'title',
              SnakesStrings.notFoundTitle(en),
            ),
            reason: kind.name,
          );
        }
      }
    },
  );

  testWidgets('a game played through: invitation, Join, the invitee\'s die, a '
      'roll each, the walk to 100, the result', (tester) async {
    await pump(tester, game: theirInvitation);
    expect(find.text(SnakesStrings.invitationTitle(en, 'Ama')), findsOneWidget);
    expect(reads(), 1);

    // Join: its re-read held. The buttons are quiet meanwhile.
    final joinRead = Completer<void>();
    gateway.holdNext('getState', joinRead);
    await tester.tap(primary(SnakesStrings.join(en)));
    await tester.pump();
    await tester.pump();
    expect(gateway.count('acceptSession'), 1);
    expect(reads(), 2);
    expect(find.byType(SnakesInvitationScreen), findsOneWidget);
    expect(
      tester.widget<GamePrimaryButton>(primary(SnakesStrings.join(en))).onTap,
      isNull,
    );
    expect(
      tester.widget<GameSecondaryButton>(secondary(SnakesStrings.notNow(en))).onTap,
      isNull,
    );
    joinRead.complete();
    await tester.pumpAndSettle();

    // The invitee's die.
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);
    expect(dieTile(tester).look, SnakesDieLook.ready);

    // My roll: its reply held. The die is quiet meanwhile. A folded roll
    // has no re-read to hold: its reply is the read (decision 19).
    final rolled = Completer<void>();
    gateway
      ..dice.add(2)
      ..holdNext('rollDie', rolled);
    await tapDie(tester);
    await tester.pump();
    expect(gateway.count('rollDie'), 1);
    expect(dieTile(tester).onRoll, isNull);
    expect(dieTile(tester).look, isNot(SnakesDieLook.ready));
    rolled.complete();
    await tester.pumpAndSettle();
    expect(reads(), 2, reason: 'the reply is the read');
    expect(boardOf(tester).mine, 38, reason: 'up the ladder at 2');
    expect(find.text(SnakesStrings.partnersRoll(en, 'Ama')), findsOneWidget);

    // Ama's roll, from a live event.
    partnerRolls(4);
    await fire(tester);
    await tester.pumpAndSettle();
    expect(boardOf(tester).theirs, 14, reason: 'up the ladder at 4');
    expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);

    // The middle of the game, rolled by the server's own rules: me 44, 50,
    // 51 up to 67, 71 up to 91, 97; Ama 15, 18, 20, 22, 25. Its last roll
    // is Ama's, shown here by one live event.
    gateway.game = now().after([
      6,
      1,
      6,
      3,
      1,
      2,
      4,
      2,
      6,
      3,
    ], startAt: gateway.now + const Duration(seconds: 1));
    gateway.now += const Duration(minutes: 1);
    expect(now().positionB, 97);
    expect(now().positionA, 25);
    expect(now().currentTurn, snakesMe);
    await fire(tester);
    await tester.pumpAndSettle();
    expect(boardOf(tester).mine, 97);
    expect(boardOf(tester).theirs, 25);
    expect(find.text(SnakesStrings.yourRollExact(en, 3)), findsOneWidget);

    // The winning roll, whose reply is lost: sent again, the server answers
    // the roll it made (existing), and the game is read again -- that
    // re-read held. The die is quiet and the result not drawn meanwhile.
    gateway
      ..dice.add(3)
      ..failNext('rollDie', Exception('reply lost'), applied: true);
    final winRead = Completer<void>();
    gateway.holdNext('getState', winRead);
    final before = reads();
    final rollsBefore = count('roll');
    await tapDie(tester);
    for (var frame = 0; frame < 6; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(dieTile(tester).onRoll, isNull, reason: 'frame $frame');
      expect(dieTile(tester).look, isNot(SnakesDieLook.ready));
      expect(find.byType(SnakesResultScreen), findsNothing);
    }
    expect(gateway.count('rollDie'), 3, reason: 'the roll, sent again');
    expect(reads(), before + 1, reason: 'the re-read is held');
    winRead.complete();
    await tester.pumpAndSettle();
    expect(count('roll'), rollsBefore + 1, reason: 'shown from the re-read');
    // The beat after the last move: a timer, which a settle that has no
    // frame left to draw does not wait for.
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    await tester.pump(SnakesTiming.endBeat);
    await tester.pumpAndSettle();
    expect(find.byType(SnakesResultScreen), findsOneWidget);
    expect(find.text(SnakesStrings.headlineMine(en)), findsOneWidget);
    expect(find.byType(SnakesPlayScreen), findsNothing);
  });

  testWidgets('opened a second time in the same app run, it shows the game as '
      'it is now', (tester) async {
    await pump(tester, game: myInvitation);
    expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsOneWidget);
    expect(reads(), 1);
    await close(tester);

    // The partner joins and rolls while the game is closed: no event
    // reaches it.
    gateway.game = now().copyWith(
      status: 'active',
      startedAt: gateway.now,
      currentTurn: snakesPartner,
    );
    partnerRolls(4);
    await tester.tap(find.text(snakesRouterOpener));
    // Loading until the read is in, never the last visit's invitation.
    var loading = 0;
    for (var frame = 0; frame < 4; frame++) {
      await tester.pump();
      expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsNothing);
      loading += find.byType(SnakesLoadingScreen).evaluate().length;
    }
    expect(loading, greaterThan(0));
    await tester.pumpAndSettle();
    expect(reads(), 2);
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    expect(boardOf(tester).theirs, 14);
    expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);
    expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsNothing);
  });

  testWidgets('the partner joining while my invitation is open shows the '
      'board, their roll', (tester) async {
    await pump(tester, game: myInvitation);
    expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsOneWidget);
    gateway.game = now().copyWith(
      status: 'active',
      startedAt: gateway.now,
      currentTurn: snakesPartner,
    );
    await fire(tester);
    expect(reads(), 2);
    await tester.pumpAndSettle();
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    expect(find.text(SnakesStrings.partnersRoll(en, 'Ama')), findsOneWidget);
    expect(die(), findsNothing);
    expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsNothing);
  });

  testWidgets('the partner saying Not now while my invitation is open: it '
      'ended before it was played', (tester) async {
    await pump(tester, game: myInvitation);
    expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsOneWidget);
    gateway.game = now().copyWith(status: 'abandoned');
    await fire(tester);
    expect(reads(), 2);
    await tester.pumpAndSettle();
    expect(find.text(SnakesStrings.endedUnplayedTitle(en)), findsOneWidget);
    expect(find.text(SnakesStrings.endedUnplayedBody(en)), findsOneWidget);
    // D1: never drawn as somebody's turn.
    expect(find.text(SnakesStrings.partnersRoll(en, 'Ama')), findsNothing);
    expect(find.textContaining('\'s roll'), findsNothing);
    expect(find.byType(SnakesPlayScreen), findsNothing);
    expect(find.text(SnakesStrings.cancelInvitation(en)), findsNothing);
  });

  testWidgets('the inviter cancelling while their invitation is open: the '
      'same', (tester) async {
    await pump(tester, game: theirInvitation);
    expect(primary(SnakesStrings.join(en)), findsOneWidget);
    gateway.game = now().copyWith(status: 'abandoned');
    await fire(tester);
    expect(reads(), 2);
    await tester.pumpAndSettle();
    expect(find.text(SnakesStrings.endedUnplayedTitle(en)), findsOneWidget);
    expect(find.textContaining('\'s roll'), findsNothing);
    expect(primary(SnakesStrings.join(en)), findsNothing);
    expect(find.byType(SnakesPlayScreen), findsNothing);
  });

  testWidgets('the partner rolling while my board is open moves their token, '
      'then gives me the die', (tester) async {
    await pump(tester, game: theirTurn);
    expect(boardOf(tester).theirs, 0);
    expect(die(), findsNothing);
    final shown = tester.state(find.byType(SnakesPlayScreen));
    partnerRolls(5);
    await fire(tester);
    await tester.pumpAndSettle();
    expect(boardOf(tester).theirs, 5);
    expect(find.text(sentence(5, 5, who: 'Ama')), findsOneWidget);
    expect(count('roll'), 1, reason: 'their move was played');
    expect(count('turn'), 1, reason: 'then the die is mine');
    expect(dieTile(tester).look, SnakesDieLook.ready);
    expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);
    // The same board, kept across the change of turn.
    expect(tester.state(find.byType(SnakesPlayScreen)), same(shown));
  });

  testWidgets('my own roll\'s live event during my walk: one walk, and the die '
      'is not re-armed', (tester) async {
    gateway.dice.add(6);
    await pump(tester, game: fresh, reduceMotion: false);

    await tapDie(tester);
    await tester.pump(const Duration(milliseconds: 700));
    expect(moving(tester), isNotNull, reason: 'the walk is in progress');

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
    await fire(tester);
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

  testWidgets(
    'the winning roll on my phone: the walk to 100, then the result',
    (tester) async {
      gateway.dice.add(3);
      await pump(tester, game: nearHome, reduceMotion: false);

      await tapDie(tester);
      var resultFrames = 0;
      void noResult() =>
          resultFrames += find.byType(SnakesResultScreen).evaluate().length;
      // The tumble's 600 ms, then three squares of 220 ms.
      await frames(
        tester,
        7,
        noResult,
        every: const Duration(milliseconds: 100),
      );
      expect(moving(tester), isNotNull, reason: 'the walk is in progress');
      await frames(
        tester,
        6,
        noResult,
        every: const Duration(milliseconds: 100),
      );
      expect(moving(tester), isNull);
      expect(boardOf(tester).mine, 100);
      expect(find.text('You rolled 3 and reached 100.'), findsOneWidget);
      // The beat: still the board.
      await frames(
        tester,
        6,
        noResult,
        every: const Duration(milliseconds: 100),
      );
      expect(resultFrames, 0, reason: 'the result before the last move ended');
      expect(find.byType(SnakesPlayScreen), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(find.byType(SnakesResultScreen), findsOneWidget);
      expect(find.text(SnakesStrings.headlineMine(en)), findsOneWidget);
      expect(find.byType(SnakesPlayScreen), findsNothing);
    },
  );

  testWidgets('the winning roll on the partner\'s phone, from a live event: '
      'the walk to 100, then the result', (tester) async {
    await pump(tester, game: theirNearHome, reduceMotion: false, settle: false);
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    partnerRolls(3);
    await fire(tester);
    var resultFrames = 0;
    void noResult() =>
        resultFrames += find.byType(SnakesResultScreen).evaluate().length;
    await frames(tester, 1, noResult, every: const Duration(milliseconds: 100));
    expect(moving(tester), isNotNull, reason: 'their walk is in progress');
    expect(moving(tester)!.mine, isFalse);
    await frames(tester, 6, noResult, every: const Duration(milliseconds: 100));
    expect(moving(tester), isNull);
    expect(boardOf(tester).theirs, 100);
    expect(find.text('Ama rolled 3 and reached 100.'), findsOneWidget);
    await frames(tester, 6, noResult, every: const Duration(milliseconds: 100));
    expect(resultFrames, 0, reason: 'the result before the last move ended');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.byType(SnakesResultScreen), findsOneWidget);
    expect(find.text(SnakesStrings.headlineTheirs(en, 'Ama')), findsOneWidget);
    expect(count('step'), 3, reason: 'the whole walk was played');
  });

  testWidgets('a tap ends the last replay; the result still follows', (
    tester,
  ) async {
    await pump(tester, game: theirNearHome, reduceMotion: false, settle: false);
    partnerRolls(3);
    await fire(tester);
    await tester.pump(const Duration(milliseconds: 50));
    expect(moving(tester), isNotNull, reason: 'mid-replay');
    await tester.tap(find.byType(SnakesTileBoard));
    await tester.pump();
    expect(moving(tester), isNull, reason: 'the tap ended it');
    expect(boardOf(tester).theirs, 100);
    expect(gateway.count('rollDie'), 0, reason: 'a tap never rolls');
    expect(find.byType(SnakesResultScreen), findsNothing, reason: 'the beat');
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump();
    expect(find.byType(SnakesResultScreen), findsOneWidget);
    expect(find.text(SnakesStrings.headlineTheirs(en, 'Ama')), findsOneWidget);
  });

  testWidgets('a finished game opened later goes straight to the result', (
    tester,
  ) async {
    gateway.game = theirNearHome.after([3]);
    final opening = Completer<void>();
    gateway.holdNext('getState', opening);
    await pump(tester);
    expect(find.byType(SnakesLoadingScreen), findsOneWidget);
    opening.complete();
    var boards = 0;
    for (var frame = 0; frame < 6; frame++) {
      await tester.pump();
      boards += find.byType(SnakesPlayScreen).evaluate().length;
    }
    await tester.pumpAndSettle();
    expect(boards, 0, reason: 'no board drawn for a game already over');
    expect(find.byType(SnakesResultScreen), findsOneWidget);
    expect(find.text(SnakesStrings.headlineTheirs(en, 'Ama')), findsOneWidget);
    expect(count('roll'), 0, reason: 'no move is played');
    await close(tester);

    // The control: under an open board, the same last move is played.
    gateway.game = theirNearHome;
    await openSnakesAgain(tester);
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    partnerRolls(3);
    await fire(tester);
    await tester.pumpAndSettle();
    expect(count('roll'), 1);
    expect(find.byType(SnakesResultScreen), findsOneWidget);
  });

  testWidgets('a finished game opened later is silent; played to its end with '
      'the route open, it sounds once', (tester) async {
    // An old result: the route only ever read it finished.
    await pump(tester, game: theirNearHome.after([3]));
    expect(find.byType(SnakesResultScreen), findsOneWidget);
    expect(count('complete'), 0, reason: 'an old result is not celebrated');
    // Drawn again (a rebuild of the route): still silent.
    await tester.pumpAndSettle();
    expect(count('complete'), 0);
    await close(tester);

    // Played to its end with the route open: once.
    gateway.game = theirNearHome;
    await openSnakesAgain(tester);
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    partnerRolls(3);
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.byType(SnakesResultScreen), findsOneWidget);
    expect(count('complete'), 1);
    // A live event on the finished game re-reads it: no second sound.
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.byType(SnakesResultScreen), findsOneWidget);
    expect(count('complete'), 1);
  });

  testWidgets('the partner ending the game while my board is open: this game '
      'ended before anyone reached 100', (tester) async {
    await pump(tester, game: myTurn);
    expect(find.byType(GameLeaveScope), findsOneWidget, reason: 'control');
    gateway.game = now().copyWith(status: 'abandoned', currentTurn: null);
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.text(SnakesStrings.endedTitle(en)), findsOneWidget);
    expect(find.text(SnakesStrings.endedBody(en, 3, 5, 'Ama')), findsOneWidget);
    expect(find.textContaining('\'s roll'), findsNothing);
    expect(find.text(SnakesStrings.yourRoll(en)), findsNothing);
    expect(die(), findsNothing);
    expect(find.byType(GameLeaveScope), findsNothing);
    expect(primary(GameStrings.backToGames), findsOneWidget);
  });

  testWidgets('the partner ending the game while my roll is in flight: the '
      'ended screen, and no failure line', (tester) async {
    await pump(tester, game: myTurn);
    final rolled = Completer<void>();
    gateway.holdNext('rollDie', rolled);
    // The partner's end reaches the server first: the roll is refused.
    gateway.onCall = (name) {
      if (name == 'rollDie') {
        gateway.game = now().copyWith(status: 'abandoned', currentTurn: null);
      }
    };
    await tapDie(tester);
    expect(gateway.count('rollDie'), 1);
    // The end's live event, while the roll is in flight.
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.text(SnakesStrings.endedTitle(en)), findsOneWidget);
    rolled.complete();
    await tester.pumpAndSettle();
    expect(reads(), 3, reason: 'the refusal is news: read again');
    expect(find.text(SnakesStrings.endedTitle(en)), findsOneWidget);
    expect(find.text(SnakesStrings.rollFailed(en)), findsNothing);
    expect(find.text(GameStrings.notThrough), findsNothing);
    expect(find.text(GameStrings.somethingWentWrong), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a game that lapsed, opened from a card: it looks live until the '
      'roll, which shows that it ended', (tester) async {
    // A day since the last roll; the read sweeps nothing.
    gateway.now = const Duration(hours: 25);
    await pump(tester, game: myTurn);
    expect(dieTile(tester).look, SnakesDieLook.ready);
    expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);
    await tapDie(tester);
    await tester.pumpAndSettle();
    expect(gateway.count('rollDie'), 1);
    expect(now().status, 'abandoned');
    expect(find.text(SnakesStrings.endedTitle(en)), findsOneWidget);
    expect(find.text(SnakesStrings.endedBody(en, 3, 5, 'Ama')), findsOneWidget);
    expect(find.text(SnakesStrings.rollFailed(en)), findsNothing);
  });

  testWidgets('a live refresh that fails keeps the board', (tester) async {
    await pump(tester, game: myTurn);
    final shown = tester.element(find.byType(SnakesPlayScreen));
    gateway.failNext('getState', Exception('offline'));
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.text(GameStrings.somethingWentWrong), findsNothing);
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    expect(tester.element(find.byType(SnakesPlayScreen)), same(shown));
    expect(dieTile(tester).look, SnakesDieLook.ready);
  });

  testWidgets('a roll that landed whose re-read fails is the error, and Try '
      'again shows the game', (tester) async {
    await pump(tester, game: myTurn);
    // Refused as news: landed, and read again -- and that read fails.
    gateway
      ..failNext('rollDie', snakesRefusal('NOT_YOUR_TURN'))
      ..failNext('getState', Exception('offline'));
    await tapDie(tester);
    await tester.pumpAndSettle();
    expect(gateway.count('rollDie'), 1);
    expect(reads(), 2);
    expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
    expect(find.byType(SnakesPlayScreen), findsNothing);
    expect(die(), findsNothing);
    await tester.tap(primary(GameStrings.tryAgain));
    await tester.pumpAndSettle();
    expect(reads(), 3);
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    expect(dieTile(tester).look, SnakesDieLook.ready);
  });

  testWidgets('a roll whose re-read is still out keeps the die quiet through '
      'the router\'s own rebuilds', (tester) async {
    final name = Completer<String?>();
    await pump(tester, game: myTurn, nameRead: () => name.future);
    expect(dieTile(tester).look, SnakesDieLook.ready, reason: 'control');
    expect(find.text(SnakesStrings.partnersRoll(en, 'Ama')), findsNothing);

    // Refused as news: landed, and read again -- that read held.
    final reread = Completer<void>();
    gateway
      ..failNext('rollDie', snakesRefusal('NOT_YOUR_TURN'))
      ..holdNext('getState', reread);
    dieTile(tester).onRoll!(0);
    void quiet(String when) {
      expect(dieTile(tester).look, isNot(SnakesDieLook.ready), reason: when);
      expect(dieTile(tester).onRoll, isNull, reason: when);
    }

    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
      quiet('frame $frame');
    }
    expect(gateway.count('rollDie'), 1);
    expect(reads(), 2, reason: 'the re-read is out');

    // The router builds again with no new read: the partner's name lands.
    final board = tester.state(find.byType(SnakesPlayScreen));
    name.complete('Ama');
    await tester.pump();
    await tester.pump();
    expect(
      playScreen(tester).partnerName,
      'Ama',
      reason: 'the rebuild reached the board',
    );
    expect(tester.state(find.byType(SnakesPlayScreen)), same(board));
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
      quiet('after the name, frame $frame');
    }
    expect(reads(), 2, reason: 'still the one re-read');

    reread.complete();
    await tester.pumpAndSettle();
    expect(dieTile(tester).look, SnakesDieLook.ready, reason: 'back with data');
  });

  testWidgets('a roll the server made whose reply and resend were both lost: '
      'its failure line gives way once the roll is shown, and the moves after '
      'it are said', (tester) async {
    await pump(tester, game: myTurn, reduceMotion: false, settle: false);
    // The board lands (2.6 s, owner 2026-12-14); then Ama's roll, not yet
    // watched on this phone, is replayed.
    await frames(tester, 90, () {}, every: const Duration(milliseconds: 50));
    expect(moving(tester), isNull);
    final handle = tester.ensureSemantics();
    final amasFive = sentence(5, 5, who: 'Ama');
    expect(find.text(amasFive), findsOneWidget, reason: 'line A before');

    // The server rolls and the reply is lost; the resend is answered
    // existing, and that reply is lost too.
    gateway
      ..dice.add(2)
      ..failNext('rollDie', Exception('reply lost'), applied: true);
    gateway.onCall = (name) {
      if (name == 'rollDie' && gateway.count('rollDie') == 1) {
        gateway.failNext('rollDie', Exception('lost again'), applied: true);
      }
    };
    await tapDie(tester);
    await frames(
      tester,
      10,
      () {},
      every: const Duration(milliseconds: 50),
    );
    gateway.onCall = null;
    expect(gateway.count('rollDie'), 2);
    expect(gateway.game!.rolls, hasLength(3), reason: 'rolled once');
    expect(reads(), 1, reason: 'nothing read again');
    // Control: as far as the app can know, the roll failed.
    expect(find.text(SnakesStrings.rollFailed(en)), findsOneWidget);

    // The roll's own live event: read again, and my token walks.
    var before = liveLabels(tester).toSet();
    final heard = <String>[];
    void record() {
      final now = liveLabels(tester).toSet();
      heard.addAll(now.difference(before));
      before = now;
    }

    await fire(tester);
    await tester.pump();
    record();
    expect(
      dieTile(tester).look,
      SnakesDieLook.rolling,
      reason: 'my roll is being shown: its die still tumbles',
    );
    // The failure is stale: until my die lands, line A says what it said
    // before the failure.
    expect(find.text(SnakesStrings.rollFailed(en)), findsNothing);
    expect(find.text(amasFive), findsOneWidget);
    await frames(tester, 40, record, every: const Duration(milliseconds: 50));
    expect(moving(tester), isNull);
    expect(boardOf(tester).mine, 5);
    expect(find.text(sentence(2, 5)), findsOneWidget);
    expect(find.text(SnakesStrings.rollFailed(en)), findsNothing);
    expect(find.text(SnakesStrings.partnersRoll(en, 'Ama')), findsOneWidget);
    expect(heard.where((label) => label == sentence(2, 5)), hasLength(1));

    // Ama rolls: her move, shown and said once.
    partnerRolls(4);
    await fire(tester);
    record();
    await frames(tester, 40, record, every: const Duration(milliseconds: 50));
    expect(boardOf(tester).theirs, 31, reason: 'up the ladder at 9');
    expect(find.textContaining('Ama rolled 4'), findsOneWidget);
    expect(find.text(SnakesStrings.rollFailed(en)), findsNothing);
    expect(
      heard.where((label) => label.startsWith('Ama rolled 4')),
      hasLength(1),
    );
    expect(gateway.count('rollDie'), 2, reason: 'never rolled twice');
    handle.dispose();
  });

  testWidgets('a roll shown by its live event before its resend fails is '
      'never said to have failed', (tester) async {
    await pump(tester, game: myTurn);
    // The server rolls and the reply is lost; the resend reaches the server
    // (answered existing), is held, and its reply is lost too.
    final resend = Completer<void>();
    gateway
      ..dice.add(2)
      ..failNext('rollDie', Exception('reply lost'), applied: true);
    gateway.onCall = (name) {
      if (name == 'rollDie' && gateway.count('rollDie') == 1) {
        gateway
          ..failNext('rollDie', Exception('lost again'), applied: true)
          ..holdNext('rollDie', resend);
      }
    };
    await tapDie(tester);
    await tester.pump();
    expect(gateway.count('rollDie'), 2, reason: 'the resend is out');

    // The roll's own live event lands while the resend is held: my move.
    await fire(tester);
    await tester.pumpAndSettle();
    expect(boardOf(tester).mine, 5);
    expect(find.text(sentence(2, 5)), findsOneWidget);

    // The resend's reply is lost: the write fails -- over a roll shown.
    resend.complete();
    await tester.pumpAndSettle();
    gateway.onCall = null;
    expect(gateway.game!.rolls, hasLength(3), reason: 'rolled once');
    expect(find.text(SnakesStrings.rollFailed(en)), findsNothing);
    expect(find.text(sentence(2, 5)), findsOneWidget);
    expect(find.text(SnakesStrings.partnersRoll(en, 'Ama')), findsOneWidget);

    // Ama's move: her sentence (the control that line A still moves on).
    partnerRolls(4);
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining('Ama rolled 4'), findsOneWidget);
    expect(find.text(SnakesStrings.rollFailed(en)), findsNothing);
  });

  for (final fails in [false, true]) {
    testWidgets(
      fails
          ? 'the result opened before a partner\'s name read that fails is '
              'announced once, as your partner'
          : 'the result opened before the partner\'s name has loaded is '
              'announced once, with the name',
      (tester) async {
        final heard = listenToAnnouncements(tester);
        final name = Completer<String?>();
        await pump(
          tester,
          game: theirNearHome.after([3]),
          nameRead: () => name.future,
        );
        // Drawn at once, the name not waited for.
        expect(find.byType(SnakesResultScreen), findsOneWidget);
        expect(find.text(SnakesStrings.headlineTheirs(en, null)), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
        expect(heard, isEmpty, reason: 'nothing said before the name is in');

        if (fails) {
          name.completeError(Exception('offline'));
        } else {
          name.complete('Ama');
        }
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        final headline = SnakesStrings.headlineTheirs(en, fails ? null : 'Ama');
        expect(find.text(headline), findsOneWidget);
        expect(heard, [headline]);

        // A later re-read of the same finished game says nothing more.
        await fire(tester);
        await tester.pumpAndSettle();
        expect(heard, [headline]);
      },
    );
  }

  testWidgets('closed mid-walk and reopened: the token at its end, the '
      'sentence, and no second walk', (tester) async {
    gateway.dice.add(6);
    await pump(tester, game: fresh, reduceMotion: false);
    await tapDie(tester);
    await tester.pump(const Duration(milliseconds: 700));
    expect(moving(tester), isNotNull, reason: 'the walk is in progress');
    expect(count('roll'), 1);
    await close(tester);
    expect(tester.takeException(), isNull);

    await openSnakesAgain(tester, settle: false);
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    expect(boardOf(tester).mine, 6);
    expect(find.text(sentence(6, 6)), findsOneWidget);
    await frames(tester, 30, () => expect(moving(tester), isNull));
    expect(count('roll'), 1, reason: 'no second walk');
    expect(gateway.count('rollDie'), 1);
  });

  testWidgets('the app coming back to the front reads the game again', (
    tester,
  ) async {
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    await pump(tester, game: myTurn);
    expect(reads(), 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(reads(), 1);
    partnerRolls(1);
    gateway.game = now().copyWith(currentTurn: snakesMe);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(reads(), 2);
    await tester.pumpAndSettle();
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    expect(boardOf(tester).theirs, 6, reason: 'read as it is now');

    // Once: a read on coming back that fails keeps the board, and is not
    // asked again on a timer (the live channel's reconnect covers it).
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    gateway.failNext('getState', Exception('offline'));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(reads(), 3);
    await tester.pump(const Duration(seconds: 30));
    expect(reads(), 3);
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    expect(find.text(GameStrings.somethingWentWrong), findsNothing);
  });

  testWidgets('a game with no board says so after the first roll; End this '
      'game asks, and ends it', (tester) async {
    await pump(tester, game: const SnakesFacts(boardVersion: null));
    expect(find.text(SnakesStrings.notSetUp(en)), findsNothing, reason: 'not yet');
    await tapDie(tester);
    await tester.pumpAndSettle();
    expect(find.text(SnakesStrings.notSetUp(en)), findsOneWidget);
    final end = secondary(SnakesStrings.endThisGame(en));
    expect(end, findsOneWidget);
    final before = gateway.calls.length;
    await tester.tap(end);
    await tester.pumpAndSettle();
    expect(find.text(SnakesStrings.leaveTitle(en)), findsOneWidget);
    expect(gateway.calls.length, before, reason: 'asked first');
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(gateway.calls.sublist(before), ['getState', 'declineSession']);
    expect(now().status, 'abandoned');
    expect(find.text(snakesRouterOpener), findsOneWidget);
  });

  testWidgets('a game that cannot be found says so', (tester) async {
    gateway.game = null;
    await pump(tester);
    expect(reads(), 1);
    expect(find.text(SnakesStrings.notFoundTitle(en)), findsOneWidget);
    expect(primary(GameStrings.backToGames), findsOneWidget);
    // The sentence above is the control: no id is drawn.
    expect(find.textContaining('s1'), findsNothing);
    expect(find.textContaining(snakesRelationship), findsNothing);
    await tester.tap(primary(GameStrings.backToGames));
    await tester.pumpAndSettle();
    expect(find.text(aloneHub), findsOneWidget);
    // Back from the hub: the page the game was opened from.
    await tester.tap(find.text(aloneHubBack));
    await tester.pumpAndSettle();
    expect(find.text(snakesRouterOpener), findsOneWidget);
  });

  testWidgets('a game that cannot be read says so, and Try again reads', (
    tester,
  ) async {
    gateway.failNext('getState', snakesRefusal('INTERNAL'));
    await pump(tester, game: myTurn);
    expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
    expect(find.textContaining('server sentence'), findsNothing);
    expect(find.textContaining('INTERNAL'), findsNothing);
    expect(find.textContaining('s1'), findsNothing);
    expect(find.textContaining(snakesRelationship), findsNothing);
    await tester.tap(primary(GameStrings.tryAgain));
    await tester.pumpAndSettle();
    expect(reads(), 2);
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
  });

  testWidgets('signed out: the sign-in screen, and nothing is read', (
    tester,
  ) async {
    await pump(tester, game: myTurn, signedIn: null);
    expect(find.text(GameStrings.signInToContinue), findsOneWidget);
    expect(gateway.calls, isEmpty);
    await close(tester);

    // With no session, nothing is looked for either.
    await pump(tester, sessionId: null, signedIn: null);
    expect(find.text(GameStrings.signInToContinue), findsOneWidget);
    expect(gateway.calls, isEmpty);
  });

  testWidgets('the invitee signed in second on the same phone sees Join, then '
      'their own token', (tester) async {
    await pump(
      tester,
      game: myInvitation,
      partnerNames: {snakesPartner: 'Ama', snakesMe: 'Kofi'},
    );
    expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsOneWidget);
    await close(tester);

    // The partner signs in on this phone; the same game is opened.
    gateway.signedIn = snakesPartner;
    await openSnakesAgain(tester);
    expect(find.text(SnakesStrings.invitationTitle(en, 'Kofi')), findsOneWidget);
    expect(primary(SnakesStrings.join(en)), findsOneWidget);
    expect(find.text(SnakesStrings.cancelInvitation(en)), findsNothing);

    await tester.tap(primary(SnakesStrings.join(en)));
    await tester.pumpAndSettle();
    expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);
    gateway.dice.add(4);
    await tapDie(tester);
    await tester.pumpAndSettle();
    // Their own token went up the ladder at 4; mine is still at the start.
    expect(boardOf(tester).mine, 14);
    expect(boardOf(tester).theirs, 0);
    expect(now().positionA, 14, reason: 'the partner is user_a');
    expect(find.text(SnakesStrings.partnersRoll(en, 'Kofi')), findsOneWidget);
  });

  testWidgets('a reading made for another account is never drawn', (
    tester,
  ) async {
    await pump(
      tester,
      game: myInvitation,
      partnerNames: {snakesPartner: 'Ama', snakesMe: 'Kofi'},
    );
    expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsOneWidget);

    // Every step screen drawn stands on a reading for the gate's account.
    var checked = 0;
    void onlyMine() {
      final gate = tester.widget<GameSessionGate>(find.byType(GameSessionGate));
      final account = (gate.key! as ValueKey<String>).value.split(':').last;
      final readings = [
        for (final screen in tester.widgetList<SnakesInvitationScreen>(
          find.byType(SnakesInvitationScreen),
        ))
          screen.reading,
        for (final screen in tester.widgetList<SnakesPlayScreen>(
          find.byType(SnakesPlayScreen),
        ))
          screen.reading,
      ];
      for (final reading in readings) {
        checked++;
        expect(reading.viewerId, account);
        // Nor one made for an account no longer signed in.
        expect(reading.viewerId, gateway.signedIn);
      }
    }

    onlyMine();
    expect(checked, 1, reason: 'control: my invitation was checked');

    // Another account is signed in under the open screen: the next read is
    // made for it -- and held, so for a few frames the gate (still keyed by
    // the first account) holds only the first account's reading.
    gateway.signedIn = snakesPartner;
    final held = Completer<void>();
    gateway.holdNext('getState', held);
    await fire(tester);
    onlyMine();
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump();
      onlyMine();
    }
    await tester.pumpAndSettle();
    onlyMine();
    held.complete();
    await tester.pumpAndSettle();
    onlyMine();
    // Drawn, at last, for the account signed in now.
    expect(find.text(SnakesStrings.invitationTitle(en, 'Kofi')), findsOneWidget);
    expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsNothing);
    expect(
      tester.widget<GameSessionGate>(find.byType(GameSessionGate)).key,
      const ValueKey('s1:$snakesPartner'),
    );
  });

  testWidgets('a leave that failed for one account is not carried to the next '
      'on the same phone: no line, the die takes a touch, Leave game asks '
      'afresh', (tester) async {
    await pump(
      tester,
      game: theirTurn,
      partnerNames: {snakesPartner: 'Ama', snakesMe: 'Kofi'},
    );
    gateway.failNext('declineSession', Exception('offline'));
    await askToLeave(tester);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    // Control: the first account's failure is said.
    expect(find.text(GameStrings.notThrough), findsOneWidget);
    expect(gateway.count('declineSession'), 1);
    final router = tester.state(find.byType(SnakesGameScreen));

    // The first account signs out and the second signs in, on this phone,
    // under the same router and the same game: the next read is the
    // second account's.
    gateway.signedIn = snakesPartner;
    await fire(tester);
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(SnakesGameScreen)), same(router));
    expect(
      tester.widget<GameSessionGate>(find.byType(GameSessionGate)).key,
      const ValueKey('s1:$snakesPartner'),
    );
    expect(playScreen(tester).reading.viewerId, snakesPartner);
    expect(find.text(SnakesStrings.yourRoll(en)), findsOneWidget);
    expect(find.text(GameStrings.notThrough), findsNothing);
    expect(playScreen(tester).leaveFailed, isFalse);
    expect(playScreen(tester).leaving, isFalse);

    // The die takes a touch.
    gateway.dice.add(4);
    await tapDie(tester);
    await tester.pumpAndSettle();
    expect(gateway.count('rollDie'), 1);
    expect(boardOf(tester).mine, 14, reason: 'up the ladder at 4');
    expect(find.text(SnakesStrings.partnersRoll(en, 'Kofi')), findsOneWidget);

    // Leave game asks afresh, naming the first account, and ends the game.
    await askToLeave(tester);
    expect(find.text(SnakesStrings.leaveBody(en, 'Kofi')), findsOneWidget);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(gateway.count('declineSession'), 2);
    expect(now().status, 'abandoned');
    expect(find.text(snakesRouterOpener), findsOneWidget);
  });

  testWidgets('Leave game asks first, in a dialog readable in a light app, and '
      'names the partner', (tester) async {
    for (final name in ['Ama', null]) {
      await tester.pumpWidget(const SizedBox());
      await pump(
        tester,
        game: myTurn,
        partnerName: name,
        theme: AppTheme.lightTheme,
      );
      await askToLeave(tester);
      expect(gateway.count('declineSession'), 0, reason: '$name');
      final message = SnakesStrings.leaveBody(en, name);
      expect(find.text(message), findsOneWidget, reason: '$name');
      expect(message, contains(name ?? 'your partner'), reason: '$name');
      expect(find.textContaining('Partner'), findsNothing, reason: '$name');
      final dialog = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(Material),
      );
      expect(dialog, findsWidgets, reason: '$name');
      final surface = tester.widget<Material>(dialog.first).color!;
      expect(surface.computeLuminance(), lessThan(0.05), reason: '$name');
      final title = find.text(SnakesStrings.leaveTitle(en));
      expect(
        Theme.of(tester.element(title)).brightness,
        Brightness.dark,
        reason: '$name',
      );
      for (final words in [
        SnakesStrings.leaveTitle(en),
        message,
        SnakesStrings.keepPlaying(en),
        SnakesStrings.endGame(en),
      ]) {
        final ink =
            tester
                .widget<RichText>(
                  find.descendant(
                    of: inDialog(words),
                    matching: find.byType(RichText),
                  ),
                )
                .text
                .style!
                .color!;
        expect(
          contrast(ink, surface),
          greaterThanOrEqualTo(4.5),
          reason: '$name: $words',
        );
      }
    }
  });

  testWidgets('Keep playing changes nothing', (tester) async {
    await pump(tester, game: myTurn);
    final shown = tester.element(find.byType(SnakesPlayScreen));
    await askToLeave(tester);
    await tester.tap(inDialog(SnakesStrings.keepPlaying(en)));
    await tester.pumpAndSettle();
    expect(find.text(SnakesStrings.leaveTitle(en)), findsNothing);
    expect(gateway.calls, ['getState']);
    expect(tester.element(find.byType(SnakesPlayScreen)), same(shown));
    expect(playScreen(tester).leaving, isFalse);
    expect(dieTile(tester).look, SnakesDieLook.ready);
    // And it can be asked again.
    await askToLeave(tester);
  });

  testWidgets('End game reads, ends the game and goes back by the game\'s own '
      'route', (tester) async {
    await pump(tester, game: myTurn);
    await askToLeave(tester);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(gateway.calls, ['getState', 'getState', 'declineSession']);
    expect(now().status, 'abandoned');
    expect(find.text(snakesRouterOpener), findsOneWidget);
    expect(find.byType(SnakesGameScreen), findsNothing);
  });

  testWidgets('End game with nowhere to go back to shows that the game ended', (
    tester,
  ) async {
    await pump(tester, game: myTurn, fromAPage: false);
    await askToLeave(tester);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(gateway.count('declineSession'), 1);
    expect(reads(), 3, reason: 'the check read, then the game read again');
    expect(find.text(SnakesStrings.endedTitle(en)), findsOneWidget);
    expect(find.text(SnakesStrings.endedBody(en, 3, 5, 'Ama')), findsOneWidget);
    expect(find.byType(SnakesPlayScreen), findsNothing);
  });

  testWidgets('End game with nowhere to go back to whose re-read fails is the '
      'error, and Try again shows that the game ended', (tester) async {
    await pump(tester, game: myTurn, fromAPage: false);
    // The re-read after the decline fails (set as the decline is made).
    gateway.onCall = (name) {
      if (name == 'declineSession') {
        gateway.failNext('getState', Exception('offline'));
      }
    };
    await askToLeave(tester);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(gateway.count('declineSession'), 1);
    expect(reads(), 3, reason: 'the check read, then the failed re-read');
    expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
    expect(find.byType(SnakesPlayScreen), findsNothing);
    await tester.tap(primary(GameStrings.tryAgain));
    await tester.pumpAndSettle();
    expect(reads(), 4);
    expect(find.text(SnakesStrings.endedTitle(en)), findsOneWidget);
    expect(find.byType(SnakesPlayScreen), findsNothing);
  });

  testWidgets('End game that fails says so on the board, re-reads nothing, and '
      'can be asked again', (tester) async {
    await pump(tester, game: myTurn);
    gateway.failNext('declineSession', Exception('offline'));
    await askToLeave(tester);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(gateway.count('declineSession'), 1);
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    expect(find.text(GameStrings.notThrough), findsOneWidget);
    expect(reads(), 2, reason: 'the check read alone');
    expect(marks(tester), 0);
    expect(playScreen(tester).leaving, isFalse);
    expect(dieTile(tester).look, SnakesDieLook.ready);

    await askToLeave(tester);
    // Asked again: the line of the last attempt goes.
    expect(playScreen(tester).leaveFailed, isFalse);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(gateway.count('declineSession'), 2);
    expect(find.text(snakesRouterOpener), findsOneWidget);
  });

  testWidgets('End game that fails: its line gives way once a move is shown, '
      'and a second failure says so again', (tester) async {
    await pump(tester, game: myTurn);
    gateway.failNext('declineSession', Exception('offline'));
    await askToLeave(tester);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    // Control: the failure is said.
    expect(find.text(GameStrings.notThrough), findsOneWidget);
    expect(playScreen(tester).leaveFailed, isTrue);

    // I keep playing: my roll is shown, and said.
    gateway.dice.add(2);
    await tapDie(tester);
    await tester.pumpAndSettle();
    expect(gateway.count('rollDie'), 1);
    expect(boardOf(tester).mine, 5);
    expect(find.text(sentence(2, 5)), findsOneWidget);
    expect(find.text(GameStrings.notThrough), findsNothing);
    expect(find.text(SnakesStrings.partnersRoll(en, 'Ama')), findsOneWidget);
    expect(
      playScreen(tester).leaveFailed,
      isTrue,
      reason: 'the router is not changed: the board no longer says it',
    );

    // Asked again, and failing again: said again.
    gateway.failNext('declineSession', Exception('offline'));
    await askToLeave(tester);
    expect(playScreen(tester).leaveFailed, isFalse);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(gateway.count('declineSession'), 2);
    expect(find.text(GameStrings.notThrough), findsOneWidget);
    expect(find.text(sentence(2, 5)), findsNothing);

    // And asked a third time, it ends the game.
    await askToLeave(tester);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(gateway.count('declineSession'), 3);
    expect(find.text(snakesRouterOpener), findsOneWidget);
  });

  testWidgets('while it is sent the board takes no touch and a working sign '
      'shows', (tester) async {
    await pump(tester, game: myTurn);
    final held = Completer<void>();
    gateway.holdNext('declineSession', held);
    await askToLeave(tester);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(gateway.count('declineSession'), 1);
    expect(playScreen(tester).leaving, isTrue);
    expect(find.byType(GameWriteStatus), findsOneWidget);
    expect(dieTile(tester).look, SnakesDieLook.resting);
    expect(dieTile(tester).onRoll, isNull);
    await tester.tap(die(), warnIfMissed: false);
    await tester.pump();
    expect(gateway.count('rollDie'), 0);
    held.complete();
    await tester.pumpAndSettle();
    expect(find.text(snakesRouterOpener), findsOneWidget);
  });

  testWidgets('two confirms end once', (tester) async {
    await pump(tester, game: myTurn);
    final board = playScreen(tester);
    // Two taps in one frame: one question.
    board.onLeave();
    board.onLeave();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    final held = Completer<void>();
    gateway.holdNext('declineSession', held);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    // While it runs, asked again twice: nothing is asked, nothing sent.
    board.onLeave();
    board.onLeave();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    held.complete();
    await tester.pumpAndSettle();
    expect(gateway.count('declineSession'), 1);
    expect(find.text(snakesRouterOpener), findsOneWidget);
  });

  testWidgets('a second Leave game while one is being sent does not give the '
      'board back', (tester) async {
    await pump(tester, game: myTurn);
    final held = Completer<void>();
    gateway.holdNext('declineSession', held);
    await askToLeave(tester);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(playScreen(tester).leaving, isTrue);

    await tester.tap(find.bySemanticsLabel(GameStrings.settings));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.bySemanticsLabel(GameStrings.support));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text(SnakesStrings.endThisGame(en)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text(GameStrings.howToPlay), findsNothing, reason: 'closed');
    // Still leaving: the die takes no tap.
    expect(playScreen(tester).leaving, isTrue);
    expect(dieTile(tester).look, isNot(SnakesDieLook.ready));
    expect(dieTile(tester).onRoll, isNull);
    held.complete();
    await tester.pumpAndSettle();
    expect(gateway.count('declineSession'), 1);
    expect(gateway.count('rollDie'), 0);
    expect(find.text(snakesRouterOpener), findsOneWidget);
  });

  testWidgets('End game answered after the game finished under the question '
      'ends nothing: the last move, then the result', (tester) async {
    await pump(tester, game: theirNearHome, settle: false);
    await askToLeave(tester);
    // Ama's winning roll reaches the server under the question; no event
    // has reached this phone.
    partnerRolls(3);
    await confirmEnd(tester);
    // The check read handed the finished game in: the last move first.
    var moveBeforeResult = false;
    var result = false;
    for (var frame = 0; frame < 30 && !result; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byType(SnakesResultScreen).evaluate().isNotEmpty) {
        result = true;
        moveBeforeResult = count('roll') == 1;
      }
    }
    expect(result, isTrue);
    expect(moveBeforeResult, isTrue, reason: 'the last move, then the result');
    await tester.pumpAndSettle();
    expect(gateway.calls, ['getState', 'getState']);
    expect(gateway.count('declineSession'), 0);
    expect(count('roll'), 1, reason: 'the last move was shown');
    expect(find.byType(SnakesResultScreen), findsOneWidget);
    expect(find.text(SnakesStrings.headlineTheirs(en, 'Ama')), findsOneWidget);
    expect(now().status, 'completed');

    // The control: answered on a game still in play, it ends it.
    await tester.pumpWidget(const SizedBox());
    gateway.log.clear();
    await pump(tester, game: myTurn);
    await askToLeave(tester);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(gateway.calls, ['getState', 'getState', 'declineSession']);

    // Answered after a live event showed the game ended: nothing is sent,
    // not even the check read.
    await tester.pumpWidget(const SizedBox());
    gateway.log.clear();
    await pump(tester, game: myTurn);
    await askToLeave(tester);
    gateway.game = now().copyWith(status: 'abandoned', currentTurn: null);
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.text(SnakesStrings.endedTitle(en)), findsOneWidget);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(gateway.calls, ['getState', 'getState']);
    expect(find.text(SnakesStrings.endedTitle(en)), findsOneWidget);
  });

  // Review Focus 16. Control: answered on a game still in play, the game is
  // ended (the test above, and 'End game reads, ends the game …').
  testWidgets('End game sent as the partner\'s winning roll lands: the last '
      'move, then the result; nothing ended', (tester) async {
    await pump(tester, game: theirNearHome, settle: false);
    await askToLeave(tester);
    // The check read finds the game in play; Ama's winning roll reaches the
    // server as the end is made, before the server takes it. No event has
    // reached this phone.
    gateway.onCall = (name) {
      if (name == 'declineSession') partnerRolls(3);
    };
    await confirmEnd(tester);
    var moveBeforeResult = false;
    var result = false;
    for (var frame = 0; frame < 30 && !result; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byType(SnakesResultScreen).evaluate().isNotEmpty) {
        result = true;
        moveBeforeResult = count('roll') == 1;
      }
    }
    expect(result, isTrue);
    expect(moveBeforeResult, isTrue, reason: 'the last move, then the result');
    await tester.pumpAndSettle();
    // The check, the end (refused: STATE_CHANGED), the game read again.
    expect(gateway.calls, ['getState', 'getState', 'declineSession', 'getState']);
    expect(gateway.log[2].whileStatus, 'active');
    expect(count('roll'), 1, reason: 'the last move was shown');
    expect(find.byType(SnakesResultScreen), findsOneWidget);
    expect(find.text(SnakesStrings.headlineTheirs(en, 'Ama')), findsOneWidget);
    expect(find.text(GameStrings.notThrough), findsNothing);
    expect(now().status, 'completed');
    expect(now().winner, snakesPartner);
  });

  testWidgets('End game whose check read fails is said on the board, and '
      'nothing was ended', (tester) async {
    await pump(tester, game: myTurn);
    gateway.failNext('getState', Exception('offline'));
    await askToLeave(tester);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(reads(), 2);
    expect(gateway.count('declineSession'), 0);
    expect(now().status, 'active');
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    expect(find.text(GameStrings.notThrough), findsOneWidget);
    expect(marks(tester), 0);
    expect(dieTile(tester).look, SnakesDieLook.ready);
  });

  testWidgets('the gear\'s Leave row says End this game', (tester) async {
    await pump(tester, game: myTurn);
    await openSupport(tester);
    final row = find.descendant(
      of: find.byType(GameSettingsSheet),
      matching: find.text(SnakesStrings.endThisGame(en)),
    );
    expect(row, findsOneWidget);
    expect(SnakesStrings.endThisGame(en), 'End this game');
    // The row is the game's leave, not a generic Leave game (the control:
    // the row above is found in the same sheet).
    expect(find.text(GameStrings.leaveGame), findsNothing);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text(SnakesStrings.leaveTitle(en)), findsOneWidget);
  });

  testWidgets('Leave game from the gear asks the same question, with the sheet '
      'closed first', (tester) async {
    await pump(tester, game: myTurn);
    await openSupport(tester);
    await tester.tap(find.text(SnakesStrings.endThisGame(en)));
    await tester.pumpAndSettle();
    expect(find.text(SnakesStrings.leaveTitle(en)), findsOneWidget);
    expect(find.text(SnakesStrings.leaveBody(en, 'Ama')), findsOneWidget);
    expect(find.text(GameStrings.howToPlay), findsNothing);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(gateway.count('declineSession'), 1);
    expect(find.text(snakesRouterOpener), findsOneWidget);
  });

  testWidgets('Leave game tapped after the game ended under the sheet closes '
      'the sheet and asks nothing', (tester) async {
    await pump(tester, game: myTurn);
    await openSupport(tester);
    gateway.game = now().copyWith(status: 'abandoned', currentTurn: null);
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.text(SnakesStrings.endThisGame(en)), findsOneWidget);
    expect(find.text(SnakesStrings.endedTitle(en)), findsOneWidget);
    await tester.tap(find.text(SnakesStrings.endThisGame(en)));
    await tester.pumpAndSettle();
    expect(find.text(GameStrings.howToPlay), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    expect(gateway.count('declineSession'), 0);
    expect(find.text(SnakesStrings.endedTitle(en)), findsOneWidget);
  });

  testWidgets(
    'Leave game is offered on the partner\'s roll too, and not on the '
    'result or the ended screens',
    (tester) async {
      final steps = <String, ({SnakesFacts facts, bool offered, bool gear})>{
        'my roll': (facts: myTurn, offered: true, gear: true),
        'their roll': (facts: theirTurn, offered: true, gear: true),
        'result': (
          facts: theirNearHome.after([3]),
          offered: false,
          gear: false,
        ),
        'ended': (
          facts: myTurn.copyWith(status: 'abandoned', currentTurn: null),
          offered: false,
          gear: true,
        ),
        'endedUnplayed': (
          facts: theirInvitation.copyWith(status: 'abandoned'),
          offered: false,
          gear: true,
        ),
        'invitation': (facts: theirInvitation, offered: false, gear: true),
        'invitationSent': (facts: myInvitation, offered: false, gear: true),
      };
      expect(steps, isNotEmpty);
      for (final step in steps.entries) {
        await tester.pumpWidget(const SizedBox());
        await pump(tester, game: step.value.facts);
        expect(
          find.byType(GameLeaveScope),
          step.value.offered ? findsOneWidget : findsNothing,
          reason: step.key,
        );
        if (step.value.gear) {
          await openSupport(tester);
          expect(
            find.text(SnakesStrings.endThisGame(en)),
            step.value.offered ? findsOneWidget : findsNothing,
            reason: step.key,
          );
        }
      }
    },
  );

  testWidgets('the header\'s back leaves the screen and ends nothing', (
    tester,
  ) async {
    await pump(tester, game: myTurn);
    await tester.tap(find.bySemanticsLabel(GameStrings.back));
    await tester.pumpAndSettle();
    expect(find.text(snakesRouterOpener), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(gateway.count('declineSession'), 0);
    expect(now().status, 'active');
  });

  testWidgets('with no session: the open game is resumed, and nothing is '
      'created', (tester) async {
    await pump(tester, game: myTurn, sessionId: null);
    expect(gateway.count('getActiveSession'), 1);
    expect(gateway.count('createSession'), 0);
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    expect(dieTile(tester).look, SnakesDieLook.ready);
    expect(reads(), 1);
  });

  testWidgets('with no session and nothing open: the landing page takes its '
      'place, and nothing is created', (tester) async {
    // Nothing open; then another account, which the server answers
    // FORBIDDEN.
    for (final signedIn in [snakesMe, 'zed']) {
      await tester.pumpWidget(const SizedBox());
      gateway.log.clear();
      gateway.game = null;
      await pump(tester, sessionId: null, signedIn: signedIn);
      expect(gateway.count('getActiveSession'), 1, reason: signedIn);
      expect(gateway.count('createSession'), 0, reason: signedIn);
      expect(find.text(snakesLandingStandIn), findsOneWidget);
      expect(find.byType(SnakesGameScreen), findsNothing);
      // In its place: back is the page under it.
      Navigator.of(tester.element(find.text(snakesLandingStandIn))).pop();
      await tester.pumpAndSettle();
      expect(find.text(snakesRouterOpener), findsOneWidget);
      expect(gateway.count('createSession'), 0);
    }
  });

  testWidgets('with no session and a read that fails: Try again', (
    tester,
  ) async {
    gateway
      ..game = myInvitation
      ..failNext('getActiveSession', snakesRefusal('INTERNAL'));
    await pump(tester, sessionId: null);
    expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
    expect(find.textContaining('server sentence'), findsNothing);
    final held = Completer<void>();
    gateway.holdNext('getActiveSession', held);
    await tester.tap(primary(GameStrings.tryAgain));
    await tester.pump();
    // Busy while it is asked; a second tap asks nothing more.
    expect(
      tester.widget<GamePrimaryButton>(primary(GameStrings.tryAgain)).busy,
      isTrue,
    );
    tester
        .widget<GamePrimaryButton>(primary(GameStrings.tryAgain))
        .onTap
        ?.call();
    held.complete();
    await tester.pumpAndSettle();
    expect(gateway.count('getActiveSession'), 2);
    expect(gateway.count('createSession'), 0);
    expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsOneWidget);
  });

  testWidgets('signed out with no session, then signed in: the open game is '
      'looked for', (tester) async {
    gateway.game = myInvitation;
    final handed = await pumpSnakesRouterHandedOver(
      tester,
      overrides: overrides(signedIn: null),
      first: null,
    );
    expect(find.text(GameStrings.signInToContinue), findsOneWidget);
    expect(gateway.calls, isEmpty);
    gateway.signedIn = snakesMe;
    handed.value = (sessionId: null, build: 1);
    await tester.pump();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(gateway.count('getActiveSession'), 1);
    expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsOneWidget);
  });

  testWidgets('another session under the same element shows that session and '
      'keeps nothing of the last', (tester) async {
    int readsOf(String session) =>
        gateway.log
            .where(
              (call) => call.name == 'getState' && call.sessionId == session,
            )
            .length;
    gateway.games['s1'] = myTurn;
    gateway.games['s2'] = const SnakesFacts.invited(
      from: snakesMe,
      sessionId: 's2',
    );
    final handed = await pumpSnakesRouterHandedOver(
      tester,
      overrides: overrides(),
      first: 's2',
    );
    expect(find.text(SnakesStrings.sentTitle(en, 'Ama')), findsOneWidget);
    final router = tester.state(find.byType(SnakesGameScreen));
    handed.value = (sessionId: 's1', build: 1);
    await tester.pump();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byType(SnakesPlayScreen), findsOneWidget);
    // On s1, a leave that fails: the router's own state; the board open.
    gateway.failNext('declineSession', Exception('offline'));
    await askToLeave(tester);
    await confirmEnd(tester);
    await tester.pumpAndSettle();
    expect(find.text(GameStrings.notThrough), findsOneWidget);

    // s2 finished while s1 was shown (Ama reached 100); handed s2 again.
    gateway.games['s2'] = const SnakesFacts(
      sessionId: 's2',
      positionA: 97,
      positionB: 40,
      currentRound: 9,
      currentTurn: snakesPartner,
    ).after([3]);
    handed.value = (sessionId: 's2', build: 2);
    var stale = 0;
    var boards = 0;
    for (var frame = 0; frame < 6; frame++) {
      await tester.pump();
      stale += find.byType(SnakesInvitationScreen).evaluate().length;
      boards += find.byType(SnakesPlayScreen).evaluate().length;
    }
    await tester.pumpAndSettle();
    expect(
      identical(router, tester.state(find.byType(SnakesGameScreen))),
      isTrue,
      reason: 'the same router State',
    );
    expect(stale, 0, reason: 'a frame of s2 as it was cached');
    expect(boards, 0, reason: 's1\'s open board kept for s2');
    expect(readsOf('s2'), 2);
    expect(find.byType(SnakesResultScreen), findsOneWidget);
    expect(find.text(GameStrings.notThrough), findsNothing);
    expect(tester.takeException(), isNull);

    // Handed none: the open game is looked for.
    handed.value = (sessionId: null, build: 3);
    await tester.pump();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(gateway.count('getActiveSession'), 1);
    expect(find.byType(SnakesPlayScreen), findsOneWidget, reason: 's1 is open');
  });

  test(
    'no account id is kept, and no server sentence, code or id is shown',
    () {
      List<File> dartFiles(String dir) => [
        for (final entity in Directory(dir).listSync(recursive: true))
          if (entity is File && entity.path.endsWith('.dart')) entity,
      ];
      // What the code says, not what its comments say.
      String code(File file) => [
        for (final line in file.readAsLinesSync())
          if (!line.trimLeft().startsWith('//')) line,
      ].join('\n');

      final files = dartFiles('lib/features/games/snakes_and_ladders');
      expect(files, isNotEmpty);
      for (final file in files) {
        final source = code(file);
        for (final banned in [
          // Split, so a search of the code for the old names finds none here.
          'snakesCurrentUser'
              'IdProvider',
          'gamePartnerNameProvider',
          'partnerNameOr',
          'RoundHandoff',
          'Snakes'
              'Palette',
          "'Partner'",
          'Back to chat',
          'soundServiceProvider',
          'hapticsProvider',
          'HapticFeedback',
          'DateTime.now',
        ]) {
          expect(
            source,
            isNot(contains(banned)),
            reason: '${file.path}: $banned',
          );
        }
        final reads =
            file.path.endsWith('presentation/snakes_calls.dart') ||
            file.path.endsWith('services/snakes_service.dart');
        if (!reads) {
          expect(
            source,
            isNot(contains('currentUser')),
            reason: '${file.path} reads who is signed in',
          );
        }
      }
      final shown = [
        ...dartFiles('lib/features/games/snakes_and_ladders/domain'),
        ...dartFiles('lib/features/games/snakes_and_ladders/presentation'),
      ];
      expect(shown, isNotEmpty);
      final message = RegExp(r'(?<!this|widget)\.message\b');
      for (final file in shown) {
        expect(
          message.hasMatch(code(file)),
          isFalse,
          reason: '${file.path} reads a server sentence',
        );
      }
    },
  );

  testWidgets('opened with nothing behind it, the header\'s back opens home '
      'and Back to games opens the hub', (tester) async {
    // Not found: the router's own screen, with the header and Back to games.
    gateway.game = null;
    Future<GoRouter> openAlone() async {
      useSurface(tester, phone);
      final router = await pumpGameAlone(
        tester,
        // As app_router.dart builds it; the only route the game has.
        game: GoRoute(
          path: '/games/snakes/:relationshipId',
          name: 'snakesGame',
          builder: (context, state) {
            final relationshipId = state.pathParameters['relationshipId']!;
            return SnakesGameScreen(
              relationshipId: relationshipId,
              sessionId: state.uri.queryParameters['session'],
            );
          },
        ),
        location: snakesRouteLocation('s1'),
        prefs: await testPrefs(snakesCoachSeen),
        overrides: overrides(),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text(SnakesStrings.notFoundTitle(en)), findsOneWidget);
      expect(routerPages(router), 1);
      return router;
    }

    await openAlone();
    await tester.tap(find.bySemanticsLabel(GameStrings.back));
    await tester.pumpAndSettle();
    expect(find.byType(SnakesGameScreen), findsNothing);
    expect(find.text(aloneHome), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    final router = await openAlone();
    await tester.tap(primary(GameStrings.backToGames));
    await tester.pumpAndSettle();
    expect(find.byType(SnakesGameScreen), findsNothing);
    expect(find.text(aloneHub), findsOneWidget);
    expect(routerPages(router), 1);
  });
}
