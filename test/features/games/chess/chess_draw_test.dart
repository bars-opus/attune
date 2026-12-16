import 'dart:async';

import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/chess/presentation/chess_calls.dart';
import 'package:attune/features/games/chess/presentation/screens/chess_play_screen.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_board.dart';
import 'package:attune/features/games/chess/services/chess_service.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_test_support.dart';
import 'support/chess_fakes.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

/// Passes every call through to the fake, holding getState while [state]
/// is set (as chess_play_test's).
class _HeldReads implements ChessGateway {
  _HeldReads(this.inner);

  final FakeChessGateway inner;

  /// The next getState is acted on, and answered when this completes.
  Completer<void>? state;

  @override
  Future<ChessSession> getState(String sessionId) async {
    final held = state;
    state = null;
    final reply = inner.getState(sessionId);
    if (held != null) await held.future;
    return reply;
  }

  @override
  Future<ChessMoveReply> sendMove({
    required String sessionId,
    required int ply,
    required String uci,
  }) => inner.sendMove(sessionId: sessionId, ply: ply, uci: uci);

  @override
  Future<void> acceptSession(String sessionId) =>
      inner.acceptSession(sessionId);

  @override
  Future<void> answerDraw(String sessionId, {required bool accept}) =>
      inner.answerDraw(sessionId, accept: accept);

  @override
  Future<String> createSession({
    required String relationshipId,
    required String idempotencyKey,
  }) => inner.createSession(
    relationshipId: relationshipId,
    idempotencyKey: idempotencyKey,
  );

  @override
  Future<void> endSession(String sessionId, {required String whileStatus}) =>
      inner.endSession(sessionId, whileStatus: whileStatus);

  @override
  Future<ChessSession?> getActiveSession(String relationshipId) =>
      inner.getActiveSession(relationshipId);

  @override
  Future<void> offerDraw(String sessionId, {required int ply}) =>
      inner.offerDraw(sessionId, ply: ply);

  @override
  Future<void> resign(String sessionId) => inner.resign(sessionId);
}

/// A draw offered, accepted and declined on the play screen, over the fake
/// referee (Decision 9): one offer open; two half-moves before the next;
/// the partner's move declines it; the offerer's move leaves it open. An
/// offer that crossed the partner's move is news (Review Focus 9); a move
/// sent after the draw was agreed shows the result (Review Focus 3).
void main() {
  setUpAll(loadGameTestFonts);

  late FakeChessGateway gateway;
  late ControlledLive live;
  var endings = 0;

  setUp(() {
    gateway = FakeChessGateway();
    live = ControlledLive();
    endings = 0;
  });
  tearDown(() => gateway.verifyAllUsed());

  Future<void> pumpGame(
    WidgetTester tester, {
    ChessFacts? game,
    ChessGateway? via,
  }) async {
    if (game != null) gateway.game = game;
    await pumpChessStep(
      tester,
      overrides: chessOverrides(gateway: gateway, via: via),
      live: live,
      step:
          (reading) => ChessPlayScreen(
            reading: reading,
            partnerName: 'Ama',
            onEndingShown: () => endings++,
          ),
    );
  }

  Finder offerButton() => find.byWidgetPredicate(
    (widget) =>
        widget is GameSecondaryButton && widget.label == ChessStrings.offerDraw(en),
  );
  Finder acceptButton() => find.byWidgetPredicate(
    (widget) =>
        widget is GamePrimaryButton && widget.label == ChessStrings.acceptDraw(en),
  );
  Finder keepButton() => find.byWidgetPredicate(
    (widget) =>
        widget is GameSecondaryButton &&
        widget.label == ChessStrings.declineDraw(en),
  );
  Finder askOffer() => find.widgetWithText(TextButton, ChessStrings.offerDraw(en));
  Finder askKeep() => find.widgetWithText(TextButton, ChessStrings.declineDraw(en));
  final theirOffer = find.text(ChessStrings.drawOfferFrom(en, 'Ama'));
  final myOffer = find.text(ChessStrings.drawOffered(en, 'Ama'));

  List<int> offers() => [
    for (final call in gateway.log)
      if (call.name == 'offerDraw') call.args['ply']! as int,
  ];

  List<bool> answers() => [
    for (final call in gateway.log)
      if (call.name == 'answerDraw') call.args['accept']! as bool,
  ];

  ChessBoard boardOf(WidgetTester tester) =>
      tester.widget<ChessBoard>(find.byType(ChessBoard));

  Future<void> tapLabel(WidgetTester tester, String label) async {
    expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    await tester.tap(find.bySemanticsLabel(label));
    await tester.pump();
  }

  Future<void> moveKnight(WidgetTester tester) async {
    await tapLabel(tester, 'White knight on g1');
    await tapLabel(tester, 'Move knight to f3');
    await tester.pumpAndSettle();
  }

  Future<void> offer(WidgetTester tester) async {
    await tester.tap(offerButton());
    await tester.pumpAndSettle();
    await tester.tap(askOffer());
    await tester.pumpAndSettle();
  }

  Future<void> partnerOffers(WidgetTester tester) async {
    gateway.partnerOffersDraw();
    live.fire();
    await tester.pumpAndSettle();
  }

  ChessSession held(WidgetTester tester) =>
      chessHostContainer(
        tester,
      ).read(chessReadingProvider('s1')).value!.session!;

  testWidgets('offering asks first, then sends the offer for this position', (
    tester,
  ) async {
    await pumpGame(tester, game: const ChessFacts().after(['e2e4', 'e7e5']));
    expect(offerButton(), findsOneWidget);
    await tester.tap(offerButton());
    await tester.pumpAndSettle();
    expect(find.text(ChessStrings.offerDrawBody(en)), findsOneWidget);
    expect(askKeep(), findsOneWidget);
    expect(gateway.count('offerDraw'), 0);

    await tester.tap(askOffer());
    await tester.pumpAndSettle();
    expect(offers(), [2]);
    expect(gateway.game!.drawOfferedBy, chessMe);
    expect(gateway.game!.drawOfferPly, 2);
  });

  testWidgets('Keep playing in the question sends nothing', (tester) async {
    await pumpGame(tester);
    await tester.tap(offerButton());
    await tester.pumpAndSettle();
    await tester.tap(askKeep());
    await tester.pumpAndSettle();
    expect(gateway.count('offerDraw'), 0);
    expect(find.text(ChessStrings.offerDrawBody(en)), findsNothing);
    expect(tester.widget<GameSecondaryButton>(offerButton()).onTap, isNotNull);
    expect(boardOf(tester).onSquare, isNotNull);
  });

  testWidgets('my open offer is said and the button is gone', (tester) async {
    await pumpGame(tester);
    await offer(tester);
    expect(myOffer, findsOneWidget);
    expect(offerButton(), findsNothing);
    expect(theirOffer, findsNothing);
    expect(acceptButton(), findsNothing);
  });

  testWidgets('a game opened with my offer open says it', (tester) async {
    await pumpGame(
      tester,
      game: const ChessFacts(drawOfferedBy: chessMe, drawOfferPly: 0),
    );
    expect(myOffer, findsOneWidget);
    expect(offerButton(), findsNothing);
  });

  testWidgets('my own move leaves my offer open', (tester) async {
    await pumpGame(tester);
    await offer(tester);
    await moveKnight(tester);
    expect(gateway.game!.drawOfferedBy, chessMe);
    expect(myOffer, findsOneWidget);
    live.fire();
    await tester.pumpAndSettle();
    expect(myOffer, findsOneWidget);
    expect(offerButton(), findsNothing);
  });

  group("the partner's offer", () {
    testWidgets('shows Accept the draw and Keep playing, on my move and on '
        'theirs', (tester) async {
      // My move.
      await pumpGame(tester);
      await partnerOffers(tester);
      expect(theirOffer, findsOneWidget);
      expect(acceptButton(), findsOneWidget);
      expect(keepButton(), findsOneWidget);
      expect(offerButton(), findsNothing);
      expect(myOffer, findsNothing);
      expect(boardOf(tester).onSquare, isNotNull);
      // Under the board's rows and under the status sentence (final review
      // I1): the board stays whole at the top of a small phone, and the
      // status and the reason line stay in view while the offer is open.
      expect(
        tester.getTopLeft(theirOffer).dy,
        greaterThan(
          tester.getBottomLeft(find.byKey(ChessPlayScreen.myRowKey)).dy,
        ),
      );
      expect(
        tester.getTopLeft(theirOffer).dy,
        greaterThan(
          tester.getBottomLeft(find.byKey(ChessPlayScreen.statusKey)).dy,
        ),
      );
    });

    testWidgets('shows on their move too', (tester) async {
      await pumpGame(tester, game: const ChessFacts().after(['e2e4']));
      await partnerOffers(tester);
      expect(theirOffer, findsOneWidget);
      expect(acceptButton(), findsOneWidget);
      expect(keepButton(), findsOneWidget);
      expect(tester.widget<GamePrimaryButton>(acceptButton()).onTap, isNotNull);
    });

    testWidgets('accepting ends the game: onEndingShown is called and the '
        'reading is a draw by agreement', (tester) async {
      await pumpGame(tester);
      await partnerOffers(tester);
      await tester.tap(acceptButton());
      await tester.pumpAndSettle();
      expect(gateway.count('answerDraw'), 1);
      expect(answers().single, isTrue);
      expect(endings, 1);
      final session = held(tester);
      expect(session.status, 'completed');
      expect(session.isDraw, isTrue);
      expect(session.reason, ChessEndReason.agreement);
      expect(session.winnerId, isNull);
      expect(theirOffer, findsNothing);
      expect(acceptButton(), findsNothing);
    });

    testWidgets('declining clears it and the button is not offered until two '
        'more half-moves', (tester) async {
      await pumpGame(tester, game: const ChessFacts().after(['e2e4', 'e7e5']));
      await partnerOffers(tester);
      await tester.tap(keepButton());
      await tester.pumpAndSettle();
      expect(answers().single, isFalse);
      expect(gateway.game!.drawOfferedBy, isNull);
      expect(gateway.game!.drawOfferPly, 2);
      expect(theirOffer, findsNothing);
      expect(offerButton(), findsNothing);
      expect(endings, 0);

      // One half-move: still too soon.
      await moveKnight(tester);
      expect(offerButton(), findsNothing);
      // Two: offered again.
      gateway.partnerMoves('b8c6');
      live.fire();
      await tester.pumpAndSettle();
      expect(offerButton(), findsOneWidget);
    });

    testWidgets('my move while their offer is open declines it', (
      tester,
    ) async {
      await pumpGame(tester);
      await partnerOffers(tester);
      await moveKnight(tester);
      expect(gateway.count('answerDraw'), 0);
      expect(gateway.game!.drawOfferedBy, isNull);
      expect(theirOffer, findsNothing);
      expect(acceptButton(), findsNothing);
      live.fire();
      await tester.pumpAndSettle();
      expect(theirOffer, findsNothing);
    });
  });

  testWidgets('an offer that crossed the partner\'s move is news, not a '
      'failure (Review Focus 9)', (tester) async {
    // Ama's move; she plays e5 before the offer reaches the server.
    await pumpGame(tester, game: const ChessFacts().after(['e2e4']));
    gateway.partnerMoves('e7e5');
    await offer(tester);

    expect(offers(), [1]);
    expect(gateway.game!.drawOfferedBy, isNull);
    expect(find.text(ChessStrings.drawNotSent(en)), findsNothing);
    expect(find.text(ChessStrings.drawTooSoon(en)), findsNothing);
    // Review Phase 3 M4: the player is told the offer did not go.
    expect(find.text(ChessStrings.drawOfferStale(en)), findsOneWidget);
    expect(find.bySemanticsLabel('Black pawn on e5'), findsOneWidget);
    expect(myOffer, findsNothing);
    expect(offerButton(), findsOneWidget);
    expect(boardOf(tester).onSquare, isNotNull);

    // The line goes once the board moves on.
    await tester.tap(find.bySemanticsLabel('White knight on g1'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Move knight to f3'));
    await tester.pumpAndSettle();
    expect(find.text(ChessStrings.drawOfferStale(en)), findsNothing);
  });

  testWidgets('the partner accepting while my board is open ends the game', (
    tester,
  ) async {
    await pumpGame(tester);
    await offer(tester);
    gateway.partnerAnswersDraw(accept: true);
    live.fire();
    await tester.pumpAndSettle();
    expect(endings, 1);
    expect(held(tester).reason, ChessEndReason.agreement);
    expect(myOffer, findsNothing);
  });

  testWidgets('the partner keeping playing closes my offer, and the button '
      'waits for two half-moves', (tester) async {
    await pumpGame(tester);
    await offer(tester);
    gateway.partnerAnswersDraw(accept: false);
    live.fire();
    await tester.pumpAndSettle();
    expect(myOffer, findsNothing);
    expect(offerButton(), findsNothing);
    expect(endings, 0);
    // The offerer is told what became of the offer (review M1).
    expect(find.text(ChessStrings.drawDeclined(en, 'Ama')), findsOneWidget);
  });

  testWidgets("the partner's move closes my open offer", (tester) async {
    await pumpGame(tester, game: const ChessFacts().after(['e2e4']));
    await offer(tester);
    expect(myOffer, findsOneWidget);
    gateway.partnerMoves('e7e5');
    live.fire();
    await tester.pumpAndSettle();
    expect(myOffer, findsNothing);
    expect(find.text(ChessStrings.drawDeclined(en, 'Ama')), findsOneWidget);
    // Offered on ply 1; ply 2 now: one more half-move first.
    expect(offerButton(), findsNothing);
    await moveKnight(tester);
    // Said only while the position it was true of stands.
    expect(find.text(ChessStrings.drawDeclined(en, 'Ama')), findsNothing);
    expect(offerButton(), findsOneWidget);
  });

  testWidgets('a move sent after the draw was agreed shows the result '
      '(Review Focus 3)', (tester) async {
    await pumpGame(
      tester,
      game: const ChessFacts(drawOfferedBy: chessMe, drawOfferPly: 0),
    );
    // Ama accepts; this phone has not heard.
    gateway.partnerAnswersDraw(accept: true);
    await moveKnight(tester);
    expect(find.text(ChessStrings.moveNotSent(en)), findsNothing);
    expect(endings, 1);
    expect(held(tester).isDraw, isTrue);
    expect(gateway.game!.moves, isEmpty);
  });

  group('a draw write that does not go through', () {
    testWidgets('a failure in place says so and changes nothing', (
      tester,
    ) async {
      await pumpGame(tester);
      gateway.failNext(TimeoutException('offline'));
      await offer(tester);
      expect(find.text(ChessStrings.drawNotSent(en)), findsOneWidget);
      expect(gateway.game!.drawOfferedBy, isNull);
      expect(myOffer, findsNothing);
      expect(
        tester.widget<GameSecondaryButton>(offerButton()).onTap,
        isNotNull,
      );
      expect(boardOf(tester).onSquare, isNotNull);

      // Tried again, it goes, and the line goes with it.
      await offer(tester);
      expect(find.text(ChessStrings.drawNotSent(en)), findsNothing);
      expect(myOffer, findsOneWidget);
    });

    testWidgets('an answer that failed keeps the offer and says so', (
      tester,
    ) async {
      await pumpGame(tester);
      await partnerOffers(tester);
      gateway.failNext(TimeoutException('offline'));
      await tester.tap(acceptButton());
      await tester.pumpAndSettle();
      expect(find.text(ChessStrings.drawNotSent(en)), findsOneWidget);
      expect(gateway.game!.status, 'active');
      expect(theirOffer, findsOneWidget);
      expect(tester.widget<GamePrimaryButton>(acceptButton()).onTap, isNotNull);
      expect(endings, 0);
    });

    testWidgets('too soon says when it can be offered, and the button waits', (
      tester,
    ) async {
      await pumpGame(tester);
      // The server holds an earlier offer this phone has not heard of.
      gateway.game = gateway.game!.copyWith(drawOfferPly: 0);
      await offer(tester);
      expect(find.text(ChessStrings.drawTooSoon(en)), findsOneWidget);
      expect(find.text(ChessStrings.drawNotSent(en)), findsNothing);
      expect(offerButton(), findsNothing);
      expect(boardOf(tester).onSquare, isNotNull);
    });
  });

  testWidgets('every control is quiet while a draw write is in flight', (
    tester,
  ) async {
    await pumpGame(tester);
    await partnerOffers(tester);
    final hold = Completer<void>();
    gateway.hold(hold);
    await tester.tap(keepButton());
    await tester.pump();
    expect(boardOf(tester).onSquare, isNull);
    expect(tester.widget<GamePrimaryButton>(acceptButton()).onTap, isNull);
    expect(tester.widget<GameSecondaryButton>(keepButton()).onTap, isNull);
    await tester.tap(acceptButton());
    await tester.tap(keepButton());
    await tester.pump();
    expect(gateway.count('answerDraw'), 1);

    hold.complete();
    await tester.pumpAndSettle();
    expect(theirOffer, findsNothing);
    expect(boardOf(tester).onSquare, isNotNull);
  });

  testWidgets('every control is quiet while an offer is in flight', (
    tester,
  ) async {
    await pumpGame(tester);
    final hold = Completer<void>();
    gateway.hold(hold);
    await tester.tap(offerButton());
    await tester.pumpAndSettle();
    await tester.tap(askOffer());
    // The question closes; the offer is still out.
    await tester.pump(const Duration(seconds: 1));
    expect(boardOf(tester).onSquare, isNull);
    expect(tester.widget<GameSecondaryButton>(offerButton()).onTap, isNull);
    await tester.tap(offerButton(), warnIfMissed: false);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(ChessStrings.offerDrawBody(en)), findsNothing);
    expect(gateway.count('offerDraw'), 1);

    hold.complete();
    await tester.pumpAndSettle();
    expect(myOffer, findsOneWidget);
    expect(boardOf(tester).onSquare, isNotNull);
  });

  testWidgets('a draw write that landed keeps every control quiet until the '
      'game is read again with data', (tester) async {
    final via = _HeldReads(gateway);
    await pumpGame(tester, via: via);
    await partnerOffers(tester);
    final reread = Completer<void>();
    via.state = reread;
    await tester.tap(keepButton());
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
    expect(answers(), [false]);
    expect(find.text(chessHostLoading), findsNothing);
    expect(boardOf(tester).onSquare, isNull);
    expect(tester.widget<GamePrimaryButton>(acceptButton()).onTap, isNull);

    reread.complete();
    await tester.pumpAndSettle();
    expect(theirOffer, findsNothing);
    expect(boardOf(tester).onSquare, isNotNull);
  });
}
