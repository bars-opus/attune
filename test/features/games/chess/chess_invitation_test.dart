import 'dart:async';

import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/presentation/chess_calls.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_invitation_screen.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_invite_screen.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/chess_fakes.dart';
import 'support/chess_router_host.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

/// Chess's invitation, both faces, as snakes_invitation_test.dart: what
/// they say (who plays White, no clock, the board's help), Join through
/// chess's own accept, Not now and Cancel invitation each through a write
/// gate, a decline sent only for a game still waiting, and one write at a
/// time.
void main() {
  setUpAll(loadGameTestFonts);

  /// Ama's invitation: I accept, so I am White (Decision 6).
  const theirs = ChessFacts.invited();

  /// My invitation: Ama accepts, so Ama is White.
  const mine = ChessFacts.invited(from: chessMe);

  final theirTitle = ChessStrings.inviteHeading(en, 'Ama');
  final myTitle = ChessStrings.inviteSentHeading(en, 'Ama');
  final joinFailed = ChessStrings.joinFailed(en);
  const notThrough = GameStrings.notThrough;
  const playStep = 'step:play';
  const endedStep = 'step:endedUnplayed';

  late FakeChessGateway gateway;
  late ChessPassThrough via;
  late ControlledLive live;

  setUp(() {
    gateway = FakeChessGateway(game: theirs);
    via = ChessPassThrough(gateway);
    live = ControlledLive();
  });
  tearDown(() => gateway.verifyAllUsed());

  /// The invitation as the router draws it; any other step as its name.
  Widget Function(ChessReading) steps(String? partnerName) => (reading) {
    final kind = chessStepFor(reading);
    if (kind == ChessStepKind.invitation ||
        kind == ChessStepKind.invitationSent) {
      return ChessInvitationScreen(
        key: ValueKey('chess-$kind'),
        reading: reading,
        sent: kind == ChessStepKind.invitationSent,
        partnerName: partnerName,
      );
    }
    return Scaffold(body: Center(child: Text('step:${kind.name}')));
  };

  Future<void> pump(
    WidgetTester tester, {
    ChessFacts game = theirs,
    String? partnerName = 'Ama',
    bool fromAPage = false,
    Size size = phone,
    List<Override> also = const [],
  }) async {
    gateway.game = game;
    await pumpChessStep(
      tester,
      overrides: [
        ...chessOverrides(gateway: gateway, partnerName: partnerName, via: via),
        ...also,
      ],
      live: live,
      step: steps(partnerName),
      fromAPage: fromAPage,
      size: size,
    );
  }

  Future<void> repump(
    WidgetTester tester, {
    ChessFacts game = theirs,
    String? partnerName = 'Ama',
    List<Override> also = const [],
  }) async {
    await tester.pumpWidget(const SizedBox());
    live = ControlledLive();
    await pump(tester, game: game, partnerName: partnerName, also: also);
  }

  Finder joinButton() =>
      find.widgetWithText(GamePrimaryButton, ChessStrings.join(en));
  GamePrimaryButton join(WidgetTester tester) =>
      tester.widget<GamePrimaryButton>(joinButton());
  GameSecondaryButton secondary(WidgetTester tester, String label) =>
      tester.widget<GameSecondaryButton>(
        find.widgetWithText(GameSecondaryButton, label),
      );
  int reads() => gateway.count('getState');
  int marks(WidgetTester tester) =>
      chessHostContainer(tester).read(gameWriteLandedProvider('s1'));

  group('what they say', () {
    testWidgets('both faces stand on the shared invite screen, with the '
        'game\'s art', (tester) async {
      await pump(tester);
      expect(find.byType(GameInviteScreen), findsOneWidget);
      expect(find.byType(GameArtwork), findsOneWidget);
      expect(find.text('Waiting for you'), findsOneWidget);

      await repump(tester, game: mine);
      expect(find.byType(GameInviteScreen), findsOneWidget);
      expect(find.text('Invitation sent'), findsOneWidget);
    });

    testWidgets('their invitation: who started it, who is White, no clock, '
        'the board\'s help, Join and Not now', (tester) async {
      await pump(tester);

      expect(theirTitle, 'Ama wants to play chess with you');
      expect(find.text(theirTitle), findsOneWidget);
      // Whoever accepts moves first, as in the other games.
      expect(find.text('You play White and move first'), findsOneWidget);
      expect(find.text('No clock'), findsOneWidget);
      expect(find.text('Shows where each piece can go'), findsOneWidget);
      expect(
        find.text(
          'New to chess? Touch any piece and the board shows where it can go.',
        ),
        findsOneWidget,
      );
      expect(joinButton(), findsOneWidget);
      expect(
        find.widgetWithText(GameSecondaryButton, ChessStrings.notNow(en)),
        findsOneWidget,
      );
      expect(find.text(ChessStrings.cancelInvitation(en)), findsNothing);
      // Opened, it reads once and writes nothing.
      expect(gateway.calls, ['getState']);
    });

    testWidgets('my invitation: waiting for them, they play White, and '
        'Cancel invitation alone', (tester) async {
      await pump(tester, game: mine);

      expect(myTitle, 'Waiting for Ama to join');
      expect(find.text(myTitle), findsOneWidget);
      expect(find.text('Ama plays White and moves first'), findsOneWidget);
      expect(find.text('No clock'), findsOneWidget);
      expect(find.byType(GameWaitingMark), findsOneWidget);
      expect(
        find.widgetWithText(GameSecondaryButton, ChessStrings.cancelInvitation(en)),
        findsOneWidget,
      );
      expect(joinButton(), findsNothing);
      expect(find.text(ChessStrings.notNow(en)), findsNothing);
      expect(gateway.calls, ['getState']);
    });

    testWidgets('the colour fact follows whiteId, for the sender and the '
        'receiver', (tester) async {
      // Their invitation with them as White (a game made before 830).
      await pump(tester, game: const ChessFacts.invited(white: chessPartner));
      expect(find.text('Ama plays White and moves first'), findsOneWidget);
      expect(find.text('You play White and move first'), findsNothing);

      // Mine, with me as White (the same): the inviter is told so.
      await repump(
        tester,
        game: const ChessFacts.invited(from: chessMe, white: chessMe),
      );
      expect(find.text(myTitle), findsOneWidget);
      expect(find.text('You play White and move first'), findsOneWidget);
      expect(find.text('Ama plays White and moves first'), findsNothing);
    });

    testWidgets('an unknown partner is your partner in each', (tester) async {
      await pump(tester, partnerName: null);
      expect(
        find.text('Your partner wants to play chess with you'),
        findsOneWidget,
      );
      await repump(tester, game: mine, partnerName: null);
      expect(find.text('Waiting for your partner to join'), findsOneWidget);
      expect(
        find.text('Your partner plays White and moves first'),
        findsOneWidget,
      );
      // Never "Partner" on its own, never "opponent".
      expect(find.textContaining('Partner'), findsNothing);
      expect(find.textContaining('opponent'), findsNothing);
    });
  });

  group('Join', () {
    testWidgets('goes through chess accept, and the board is next', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(joinButton());
      await tester.pumpAndSettle();
      expect(gateway.calls, ['getState', 'acceptSession', 'getState']);
      expect(gateway.game!.status, 'active');
      // White (me, who accepted) to move, as chess accept starts it.
      expect(gateway.game!.currentTurn, chessMe);
      expect(find.text(playStep), findsOneWidget);
    });

    testWidgets('Join that fails says so in place, re-reads nothing, and '
        'works again', (tester) async {
      await pump(tester);
      gateway.failNext(Exception('offline'));
      final before = reads();

      await tester.tap(joinButton());
      await tester.pumpAndSettle();
      expect(gateway.count('acceptSession'), 1);
      expect(find.text(joinFailed), findsOneWidget);
      expect(find.text(theirTitle), findsOneWidget);
      expect(find.textContaining('offline'), findsNothing);
      expect(reads(), before);
      expect(marks(tester), 0);
      expect(join(tester).onTap, isNotNull);

      await tester.tap(joinButton());
      await tester.pumpAndSettle();
      expect(gateway.count('acceptSession'), 2);
      expect(reads(), before + 1);
      expect(find.text(playStep), findsOneWidget);
    });

    testWidgets('Join that worked keeps the buttons quiet until the game is '
        'back with data', (tester) async {
      await pump(tester);
      final reread = Completer<void>();
      via.state = reread;

      await tester.tap(joinButton());
      await tester.pump();
      await tester.pump();
      expect(gateway.count('acceptSession'), 1);
      expect(reads(), 2);
      expect(find.text(theirTitle), findsOneWidget);
      expect(join(tester).busy, isTrue);
      expect(join(tester).onTap, isNull);
      expect(secondary(tester, ChessStrings.notNow(en)).onTap, isNull);

      reread.complete();
      await tester.pumpAndSettle();
      expect(find.text(playStep), findsOneWidget);
    });

    testWidgets('Join that worked, and the re-read fails: the error with Try '
        'again', (tester) async {
      await pump(tester);
      via.stateFails = Exception('offline');

      await tester.tap(joinButton());
      await tester.pumpAndSettle();
      expect(find.text(chessHostError), findsOneWidget);
      expect(joinButton(), findsNothing);

      await tester.tap(find.text(chessHostTryAgain));
      await tester.pumpAndSettle();
      expect(find.text(playStep), findsOneWidget);
      expect(gateway.count('acceptSession'), 1);
    });

    testWidgets('two taps on Join join once', (tester) async {
      await pump(tester);
      final accepting = Completer<void>();
      gateway.hold(accepting);
      final tap = join(tester).onTap!;
      tap();
      tap();
      await tester.pump();
      expect(gateway.count('acceptSession'), 1);
      accepting.complete();
      await tester.pumpAndSettle();
      expect(gateway.count('acceptSession'), 1);
      expect(find.text(playStep), findsOneWidget);
    });

    testWidgets('Join when the game has moved reads it again and says '
        'nothing', (tester) async {
      await pump(tester);
      // The inviter cancelled it; no event reached this phone.
      gateway.game = theirs.copyWith(status: 'abandoned');
      await tester.tap(joinButton());
      await tester.pumpAndSettle();
      expect(gateway.count('acceptSession'), 1);
      expect(find.text(endedStep), findsOneWidget);
      expect(find.text(joinFailed), findsNothing);
      expect(find.text(notThrough), findsNothing);
    });

    testWidgets('opened after a Join that failed on the landing page, the '
        'failure shows on the received face only', (tester) async {
      final flag = [
        chessJoinFailedProvider.overrideWith((ref, id) => id == 's1'),
      ];
      await pump(tester, also: flag);
      expect(find.text(joinFailed), findsOneWidget);

      await repump(tester, game: mine, also: flag);
      expect(find.text(myTitle), findsOneWidget);
      expect(find.text(joinFailed), findsNothing);
    });
  });

  for (final (label, game) in [
    (ChessStrings.notNow(en), theirs),
    (ChessStrings.cancelInvitation(en), mine),
  ]) {
    final sent = game.initiatorId == chessMe;
    final title = sent ? myTitle : theirTitle;
    group(label, () {
      testWidgets('$label that fails says so, stays, and works again', (
        tester,
      ) async {
        await pump(tester, game: game, fromAPage: true);
        gateway.failNext(Exception('offline'));
        final before = reads();

        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(gateway.count('endSession'), 1);
        expect(find.text(notThrough), findsOneWidget);
        expect(find.textContaining('offline'), findsNothing);
        expect(find.text(title), findsOneWidget);
        expect(find.text(chessHostOpener), findsNothing);
        expect(reads(), before);
        expect(marks(tester), 0);

        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(gateway.count('endSession'), 2);
        expect(gateway.game!.status, 'abandoned');
        expect(find.text(chessHostOpener), findsOneWidget);
        expect(find.byType(ChessInvitationScreen), findsNothing);
      });

      testWidgets('$label with nowhere to go back to shows that it ended', (
        tester,
      ) async {
        await pump(tester, game: game);
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(gateway.count('endSession'), 1);
        expect(
          gateway.log.firstWhere((c) => c.name == 'endSession').args,
          containsPair('whileStatus', 'invited'),
        );
        expect(find.text(endedStep), findsOneWidget);
      });

      testWidgets('two taps on $label decline once and pop once', (
        tester,
      ) async {
        await pump(tester, game: game, fromAPage: true);
        final declining = Completer<void>();
        gateway.hold(declining);
        final tap = secondary(tester, label).onTap!;
        tap();
        tap();
        await tester.pump();
        expect(gateway.count('endSession'), 1);
        declining.complete();
        await tester.pumpAndSettle();
        expect(gateway.count('endSession'), 1);
        expect(find.text(chessHostOpener), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  }

  group('a decline sent only for a game still waiting', () {
    testWidgets('Cancel invitation after the partner joined ends nothing: the '
        'board, and nothing is said', (tester) async {
      await pump(tester, game: mine, fromAPage: true);
      // The partner joined and moved; no live event was heard.
      gateway.partnerAccepts();
      gateway.game = gateway.game!.copyWith(startedAt: Duration.zero);
      expect(find.text(myTitle), findsOneWidget);

      await tester.tap(find.text(ChessStrings.cancelInvitation(en)));
      await tester.pumpAndSettle();
      expect(gateway.count('endSession'), 1);
      expect(gateway.game!.status, 'active');
      expect(find.text(playStep), findsOneWidget);
      expect(find.text(notThrough), findsNothing);
      expect(find.text(chessHostOpener), findsNothing);
    });

    testWidgets('Not now sent as the inviter cancels: it ended before it was '
        'played, and nothing failed', (tester) async {
      // The server takes an end of an ended game as done (idempotent).
      await pump(tester);
      gateway.game = theirs.copyWith(status: 'abandoned');
      await tester.tap(find.text(ChessStrings.notNow(en)));
      await tester.pumpAndSettle();
      expect(find.text(endedStep), findsOneWidget);
      expect(find.text(notThrough), findsNothing);
    });
  });

  group('one write at a time', () {
    testWidgets('Join and Not now in one frame write once', (tester) async {
      await pump(tester);
      final accepting = Completer<void>();
      gateway.hold(accepting);
      final joinTap = join(tester).onTap!;
      final notNowTap = secondary(tester, ChessStrings.notNow(en)).onTap!;
      joinTap();
      notNowTap();
      await tester.pump();
      expect(gateway.count('acceptSession'), 1);
      expect(gateway.count('endSession'), 0);
      accepting.complete();
      await tester.pumpAndSettle();
      expect(gateway.count('endSession'), 0);
      expect(find.text(playStep), findsOneWidget);
    });
  });
}
