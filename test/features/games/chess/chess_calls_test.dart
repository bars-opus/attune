import 'dart:async';

import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/chess/presentation/chess_calls.dart';
import 'package:attune/features/games/chess/services/chess_service.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_write_gate.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/chess_fakes.dart';
import '../support/en.dart';

/// Lets every pending microtask and timer-free future run.
Future<void> settle() async {
  for (var i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// Passes every call through to the fake, and changes what [sendMove]
/// answers as a test says.
class _Tampering implements ChessGateway {
  _Tampering(this.inner);

  final FakeChessGateway inner;

  /// The next this-many sendMove calls reach the server, which acts, and
  /// then answer INTERNAL_ERROR (the edge function's 5 s abort fired after
  /// the writer committed).
  int internalAfterCommit = 0;

  /// Rewrites each sendMove reply.
  ChessMoveReply Function(ChessMoveReply reply)? rewrite;

  @override
  Future<ChessMoveReply> sendMove({
    required String sessionId,
    required int ply,
    required String uci,
  }) async {
    final reply = await inner.sendMove(
      sessionId: sessionId,
      ply: ply,
      uci: uci,
    );
    if (internalAfterCommit > 0) {
      internalAfterCommit--;
      throw chessRefusal('INTERNAL_ERROR');
    }
    return rewrite?.call(reply) ?? reply;
  }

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
  Future<ChessSession> getState(String sessionId) => inner.getState(sessionId);

  @override
  Future<void> offerDraw(String sessionId, {required int ply}) =>
      inner.offerDraw(sessionId, ply: ply);

  @override
  Future<void> resign(String sessionId) => inner.resign(sessionId);
}

void main() {
  late FakeChessGateway gateway;

  setUp(() => gateway = FakeChessGateway());
  tearDown(() => gateway.verifyAllUsed());

  ProviderContainer container({String? signedIn = chessMe, ChessGateway? via}) {
    final made = ProviderContainer(
      overrides: chessOverrides(gateway: gateway, signedIn: signedIn, via: via),
    );
    addTearDown(made.dispose);
    return made;
  }

  final read = chessReadingProvider('s1');
  final landed = gameWriteLandedProvider('s1');

  /// The game is read once, listened to as the gate does, and has landed.
  Future<ProviderContainer> readOnce({ChessGateway? via}) async {
    final c = container(via: via);
    c.listen(read, (_, __) {});
    await c.read(read.future);
    expect(gateway.count('getState'), 1);
    return c;
  }

  List<(int, String)> sent() => [
    for (final call in gateway.log)
      if (call.name == 'sendMove')
        (call.args['ply']! as int, call.args['uci']! as String),
  ];

  group('the read', () {
    test('the read carries the account it was made for', () async {
      final c = container();
      final value = await c.read(read.future);
      expect(value.viewerId, chessMe);
      expect(value.session?.sessionId, 's1');
      expect(chessCanMove(value), isTrue);
    });

    test('no such game, or no access, is an answer, not a failure', () async {
      gateway.game = null;
      final missing = await container().read(read.future);
      expect(missing.session, isNull);
      gateway.game = const ChessFacts();
      final stranger = await container(
        signedIn: 'someone-else',
      ).read(read.future);
      expect(stranger.session, isNull);
      expect(stranger.viewerId, 'someone-else');
    });
  });

  group('the move', () {
    test('a move the read does not offer sends nothing', () async {
      // Not my turn.
      gateway.game = const ChessFacts().after(['e2e4']);
      final theirs = await readOnce();
      await expectLater(
        sendChessMove(theirs, 's1', ply: 1, uci: 'e7e5'),
        throwsA(isA<GameWriteDeclined>()),
      );

      gateway.game = const ChessFacts();
      final c = container();
      c.listen(read, (_, __) {});
      await c.read(read.future);
      // A wrong ply.
      await expectLater(
        sendChessMove(c, 's1', ply: 1, uci: 'e2e4'),
        throwsA(isA<GameWriteDeclined>()),
      );
      // A move that is not legal.
      await expectLater(
        sendChessMove(c, 's1', ply: 0, uci: 'e2e5'),
        throwsA(isA<GameWriteDeclined>()),
      );
      // No read held.
      final empty = container();
      await expectLater(
        sendChessMove(empty, 's1', ply: 0, uci: 'e2e4'),
        throwsA(isA<GameWriteDeclined>()),
      );
      expect(gateway.count('sendMove'), 0);
    });

    test('a move the server takes is folded with no read', () async {
      final c = await readOnce();
      final outcome = await sendChessMove(c, 's1', ply: 0, uci: 'e2e4');
      expect(outcome, ChessSendOutcome.folded);
      final value = c.read(read);
      expect(value.isLoading, isFalse);
      final session = value.value!.session!;
      expect(session.ply, 1);
      expect(session.turnId, chessPartner);
      expect(session.moves.single.playerId, chessMe);
      expect(session.fen, gateway.game!.fen);
      expect(chessCanMove(value.value!), isFalse);
      expect(c.read(landed), 1);
      await settle();
      expect(gateway.count('getState'), 1);
      expect(chessRereading(c, 's1'), isFalse);
    });

    test('a reply lost once is found by sending the same move again', () async {
      final c = await readOnce();
      gateway.loseNextReplies(1);
      final outcome = await sendChessMove(c, 's1', ply: 0, uci: 'e2e4');
      expect(outcome, ChessSendOutcome.rereading);
      expect(sent(), [(0, 'e2e4'), (0, 'e2e4')]);
      expect(gateway.moveReplies.first['existing'], isFalse);
      expect(gateway.moveReplies.last['existing'], isTrue);
      expect(gateway.game!.moves, hasLength(1));
      expect(c.read(landed), 1);
      expect(chessRereading(c, 's1'), isTrue);
      final value = await c.read(read.future);
      expect(gateway.count('getState'), 2);
      expect(value.session!.ply, 1);
      expect(chessRereading(c, 's1'), isFalse);
    });

    test('a reply lost twice fails in place', () async {
      final c = await readOnce();
      final before = c.read(read).value;
      gateway.loseNextReplies(2);
      await expectLater(
        sendChessMove(c, 's1', ply: 0, uci: 'e2e4'),
        throwsA(isA<TimeoutException>()),
      );
      expect(sent(), [(0, 'e2e4'), (0, 'e2e4')]);
      expect(c.read(read).value, same(before));
      expect(c.read(landed), 0);
      await settle();
      expect(gateway.count('getState'), 1);
    });

    test(
      'INTERNAL_ERROR after the server took the move is a lost reply',
      () async {
        final via = _Tampering(gateway)..internalAfterCommit = 1;
        final c = await readOnce(via: via);
        final outcome = await sendChessMove(c, 's1', ply: 0, uci: 'e2e4');
        expect(outcome, ChessSendOutcome.rereading);
        expect(sent(), [(0, 'e2e4'), (0, 'e2e4')]);
        expect(gateway.moveReplies.last['existing'], isTrue);
        expect(gateway.game!.moves, hasLength(1));
        final value = await c.read(read.future);
        expect(value.session!.ply, 1);
      },
    );

    test(
      'INTERNAL_ERROR before the server took the move: the resend makes it',
      () async {
        final c = await readOnce();
        gateway.failNext(chessRefusal('INTERNAL_ERROR'));
        final outcome = await sendChessMove(c, 's1', ply: 0, uci: 'e2e4');
        expect(outcome, ChessSendOutcome.folded);
        expect(sent(), [(0, 'e2e4'), (0, 'e2e4')]);
        expect(c.read(read).value!.session!.ply, 1);
      },
    );

    test('INTERNAL_ERROR twice reads the game again', () async {
      final via = _Tampering(gateway)..internalAfterCommit = 2;
      final c = await readOnce(via: via);
      final outcome = await sendChessMove(c, 's1', ply: 0, uci: 'e2e4');
      // Review Phase 3 M2: the screen is told it may not have been made.
      expect(outcome, ChessSendOutcome.unsure);
      expect(sent(), hasLength(2));
      final value = await c.read(read.future);
      expect(value.session!.ply, 1);
      expect(gateway.count('getState'), 2);
    });

    test('the partner moved first: STALE_MOVE is news', () async {
      final c = await readOnce();
      // The same account moved on another phone, and the partner answered.
      gateway.game = gateway.game!.after(['e2e4', 'e7e5']);
      final outcome = await sendChessMove(c, 's1', ply: 0, uci: 'd2d4');
      expect(outcome, ChessSendOutcome.rereading);
      expect(c.read(landed), 1);
      final value = await c.read(read.future);
      expect(gateway.count('getState'), 2);
      expect(value.session!.ply, 2);
      expect(value.session!.moves.last.uci, 'e7e5');
      expect(value.session!.moves.last.playerId, chessPartner);
      expect(c.read(chessExpiredProvider('s1')), isFalse);
    });

    test('the partner resigned first: GAME_OVER is news', () async {
      gateway.game = const ChessFacts().after(['e2e4', 'e7e5']);
      final c = await readOnce();
      gateway.partnerResigns();
      final outcome = await sendChessMove(c, 's1', ply: 2, uci: 'g1f3');
      expect(outcome, ChessSendOutcome.rereading);
      final value = await c.read(read.future);
      expect(value.session!.status, 'completed');
      expect(value.session!.winnerId, chessMe);
      expect(chessStepFor(value), ChessStepKind.result);
    });

    test('a lapsed game: SESSION_EXPIRED is news', () async {
      final c = await readOnce();
      gateway.lapse();
      gateway.sweep();
      expect(
        await sendChessMove(c, 's1', ply: 0, uci: 'e2e4'),
        ChessSendOutcome.rereading,
      );
      final value = await c.read(read.future);
      expect(chessStepFor(value), ChessStepKind.endedUnplayed);
    });

    // Review Phase 3 I1: lapsed, and no sweep has run.
    test('a lapsed game, unswept: the move ends it and the read shows '
        'it ended', () async {
      final c = await readOnce();
      gateway.lapse();
      expect(
        await sendChessMove(c, 's1', ply: 0, uci: 'e2e4'),
        ChessSendOutcome.rereading,
      );
      final value = await c.read(read.future);
      expect(value.session!.status, 'abandoned');
      expect(chessStepFor(value), ChessStepKind.endedUnplayed);
      expect(gateway.count('sendMove'), 1);
    });

    test('a lapsed game the server could not end: the read still says '
        'active, and the game is drawn as ended', () async {
      final c = await readOnce();
      gateway
        ..lapseWriterDown = true
        ..lapse();
      expect(
        await sendChessMove(c, 's1', ply: 0, uci: 'e2e4'),
        ChessSendOutcome.rereading,
      );
      final value = await c.read(read.future);
      expect(value.session!.status, 'active');
      expect(
        chessStepFor(value, expired: c.read(chessExpiredProvider('s1'))),
        ChessStepKind.endedUnplayed,
      );
    });

    test('news twice for one ply, with a read between, is read again and '
        'never drawn as ended', () async {
      final c = await readOnce();
      gateway.failNext(chessRefusal('NOT_YOUR_TURN'));
      expect(
        await sendChessMove(c, 's1', ply: 0, uci: 'e2e4'),
        ChessSendOutcome.rereading,
      );
      await c.read(read.future);
      expect(c.read(chessExpiredProvider('s1')), isFalse);
      gateway.failNext(chessRefusal('NOT_YOUR_TURN'));
      expect(
        await sendChessMove(c, 's1', ply: 0, uci: 'e2e4'),
        ChessSendOutcome.rereading,
      );
      // Never drawn as ended: only SESSION_EXPIRED does that.
      expect(c.read(chessExpiredProvider('s1')), isFalse);
    });

    test('ILLEGAL_MOVE fails in place', () async {
      final c = await readOnce();
      final before = c.read(read).value;
      gateway.failNext(chessRefusal('ILLEGAL_MOVE'));
      final logged = <String?>[];
      final saved = debugPrint;
      debugPrint = (message, {wrapWidth}) => logged.add(message);
      addTearDown(() => debugPrint = saved);
      await expectLater(
        sendChessMove(c, 's1', ply: 0, uci: 'e2e4'),
        throwsA(
          isA<ChessApiError>().having((e) => e.code, 'code', 'ILLEGAL_MOVE'),
        ),
      );
      debugPrint = saved;
      expect(logged, hasLength(1));
      // Logged without the position or the move.
      expect(logged.single, isNot(contains('/')));
      expect(logged.single, isNot(contains('e2e4')));
      expect(c.read(read).value, same(before));
      expect(c.read(landed), 0);
      await settle();
      expect(gateway.count('getState'), 1);
      expect(gateway.count('sendMove'), 1);
    });

    test('a refusal that is not news fails in place', () async {
      final c = await readOnce();
      gateway.failNext(chessRefusal('RATE_LIMITED'));
      await expectLater(
        sendChessMove(c, 's1', ply: 0, uci: 'e2e4'),
        throwsA(isA<ChessApiError>()),
      );
      expect(c.read(landed), 0);
      await settle();
      expect(gateway.count('getState'), 1);
    });

    test(
      'a reply whose position is not the one the app worked out is not folded',
      () async {
        final via = _Tampering(gateway)
          ..rewrite =
              (reply) => ChessMoveReply(
                existing: reply.existing,
                ply: reply.ply,
                uci: reply.uci,
                san: reply.san,
                fen: chessFakeStartFen,
                turnId: reply.turnId,
                status: reply.status,
                winnerId: reply.winnerId,
                reason: reply.reason,
                isDraw: reply.isDraw,
              );
        final c = await readOnce(via: via);
        final outcome = await sendChessMove(c, 's1', ply: 0, uci: 'e2e4');
        expect(outcome, ChessSendOutcome.rereading);
        final value = await c.read(read.future);
        expect(value.session!.ply, 1);
        expect(value.session!.fen, gateway.game!.fen);
        expect(gateway.count('getState'), 2);
      },
    );

    test(
      'a double pawn step folds whichever way the server writes en passant',
      () async {
        // The board: a black pawn on d4 can take en passant after e2e4.
        gateway.game = const ChessFacts().after([
          'a2a3',
          'd7d5',
          'a3a4',
          'd5d4',
        ]);
        final c = await readOnce();
        expect(
          await sendChessMove(c, 's1', ply: 4, uci: 'e2e4'),
          ChessSendOutcome.folded,
        );
        expect(gateway.game!.fen.split(' ')[3], 'e3');
        expect(c.read(read).value!.session!.fen, gateway.game!.fen);
        // From the start, e2e4 leaves no capture: the server writes '-', and
        // 'a move the server takes is folded with no read' folds it.
      },
    );

    test('a reply the read already has is known', () async {
      final c = await readOnce();
      final held = Completer<void>();
      gateway.hold(held);
      final sending = sendChessMove(c, 's1', ply: 0, uci: 'e2e4');
      await settle();
      // The move's live event is read before its reply lands.
      c.invalidate(read);
      final event = await c.read(read.future);
      expect(event.session!.ply, 1);
      held.complete();
      expect(await sending, ChessSendOutcome.known);
      expect(c.read(landed), 0);
      expect(c.read(read).value, same(event));
    });

    // Review Phase 3 M5: never sent under another account's token.
    test('another account signed in since the read: nothing is sent', () async {
      final c = await readOnce();
      gateway.actAs(chessPartner);
      await expectLater(
        sendChessMove(c, 's1', ply: 0, uci: 'e2e4'),
        throwsA(isA<GameWriteDeclined>()),
      );
      expect(gateway.count('sendMove'), 0);
      expect(c.read(landed), 0);
    });

    test('a reply after another account signed in is not folded', () async {
      final c = await readOnce();
      final held = Completer<void>();
      gateway.hold(held);
      final sending = sendChessMove(c, 's1', ply: 0, uci: 'e2e4');
      await settle();
      gateway.actAs(chessPartner);
      held.complete();
      expect(await sending, ChessSendOutcome.rereading);
      final value = await c.read(read.future);
      expect(value.viewerId, chessPartner);
    });
  });

  group('resign, end, offer and answer', () {
    test(
      'resign, end, offer and answer each read again after they land',
      () async {
        // Resign.
        gateway.game = const ChessFacts().after(['e2e4', 'e7e5']);
        var c = await readOnce();
        expect(await chessResign(c, 's1'), isNull);
        expect(c.read(landed), 1);
        expect(chessRereading(c, 's1'), isTrue);
        var value = await c.read(read.future);
        expect(value.session!.status, 'completed');
        expect(value.session!.winnerId, chessPartner);
        expect(value.session!.reason, ChessEndReason.resignation);

        // End, before two half-moves.
        gateway = FakeChessGateway();
        c = await readOnce();
        expect(await chessEndWhile(c, 's1', status: 'active'), isNull);
        expect(c.read(landed), 1);
        value = await c.read(read.future);
        expect(chessStepFor(value), ChessStepKind.endedUnplayed);

        // Offer.
        gateway = FakeChessGateway();
        c = await readOnce();
        expect(await chessOfferDraw(c, 's1', ply: 0), isNull);
        value = await c.read(read.future);
        expect(value.session!.drawOfferedBy, chessMe);

        // Answer.
        gateway = FakeChessGateway(game: const ChessFacts().after(['e2e4']));
        gateway.partnerOffersDraw();
        c = await readOnce();
        expect(await chessAnswerDraw(c, 's1', accept: true), isNull);
        value = await c.read(read.future);
        expect(value.session!.status, 'completed');
        expect(value.session!.reason, ChessEndReason.agreement);
        expect(value.session!.isDraw, isTrue);
      },
    );

    test('a news refusal from any of them is not a failure', () async {
      // Resign before two half-moves: STATE_CHANGED.
      var c = await readOnce();
      var reading = await chessResign(c, 's1');
      expect(reading, isNotNull);
      expect(reading!.session!.status, 'active');
      expect(c.read(read).value, same(reading));
      expect(c.read(landed), 1);

      // End two half-moves in: RESIGN_INSTEAD.
      gateway = FakeChessGateway(
        game: const ChessFacts().after(['e2e4', 'e7e5']),
      );
      c = await readOnce();
      reading = await chessEndWhile(c, 's1', status: 'active');
      expect(reading!.session!.ply, 2);

      // An offer on a position the partner has moved from: STALE_MOVE.
      gateway = FakeChessGateway(game: const ChessFacts().after(['e2e4']));
      c = await readOnce();
      gateway.game = gateway.game!.after(['e7e5']);
      reading = await chessOfferDraw(c, 's1', ply: 1);
      expect(reading!.session!.ply, 2);

      // The partner's offer is open: DRAW_OFFER_OPEN.
      gateway = FakeChessGateway(game: const ChessFacts().after(['e2e4']));
      gateway.partnerOffersDraw();
      c = await readOnce();
      reading = await chessOfferDraw(c, 's1', ply: 1);
      expect(reading!.session!.drawOfferedBy, chessPartner);

      // No offer to answer: NO_DRAW_OFFER.
      gateway = FakeChessGateway();
      c = await readOnce();
      reading = await chessAnswerDraw(c, 's1', accept: true);
      expect(reading!.session!.status, 'active');

      // The game is over: GAME_OVER.
      gateway = FakeChessGateway(
        game: const ChessFacts().after(['e2e4', 'e7e5']),
      );
      c = await readOnce();
      gateway.partnerResigns();
      reading = await chessResign(c, 's1');
      expect(reading!.session!.status, 'completed');
      expect(gateway.count('getState'), 2);
    });

    // Review Phase 3 I1: SESSION_EXPIRED from a draw write marks the game
    // expired too, so a re-read that still says active is drawn as ended.
    test('SESSION_EXPIRED from a draw write marks the game expired', () async {
      final c = await readOnce();
      gateway.failNext(chessRefusal('SESSION_EXPIRED'));
      final reading = await chessOfferDraw(c, 's1', ply: 0);
      expect(reading!.session!.status, 'active');
      expect(c.read(chessExpiredProvider('s1')), isTrue);
    });

    test('anything else is thrown with nothing invalidated', () async {
      final c = await readOnce();
      final before = c.read(read).value;
      gateway.failNext(const ChessApiError.unknown());
      await expectLater(
        chessOfferDraw(c, 's1', ply: 0),
        throwsA(isA<ChessApiError>()),
      );
      gateway.failNext(TimeoutException('lost'));
      await expectLater(chessResign(c, 's1'), throwsA(isA<TimeoutException>()));
      expect(c.read(landed), 0);
      expect(c.read(read).value, same(before));
      await settle();
      expect(gateway.count('getState'), 1);
    });
  });

  group('the standing', () {
    test('a couple, its open game, its newest finished game', () async {
      gateway.game = const ChessFacts()
          .after(['f2f3', 'e7e5', 'g2g4', 'd8h4'])
          .copyWith(sessionId: 's0', completedAt: const Duration(minutes: -5));
      gateway.game = const ChessFacts().copyWith(sessionId: 's1');
      final c = container();
      final standing = await c.read(chessStandingProvider(chessMe).future);
      expect(standing.relationshipId, chessRelationship);
      expect(standing.partnerId, chessPartner);
      expect(standing.open?.session?.sessionId, 's1');
      expect(standing.open?.viewerId, chessMe);
      expect(standing.lastFinishedId, 's0');
      expect(gateway.pastReads.single.limit, 1);
      expect(chessLandingState(standing).status, GameLandingStatus.yourTurn);
    });

    test('nobody signed in, or no couple, stands nowhere', () async {
      final c = container();
      expect(
        (await c.read(chessStandingProvider(null).future)).relationshipId,
        isNull,
      );
      expect(
        (await c.read(
          chessStandingProvider('someone-else').future,
        )).relationshipId,
        isNull,
      );
    });

    test('a past-games read that fails leaves no finished game', () async {
      gateway.pastReadsFail = true;
      final c = container();
      final standing = await c.read(chessStandingProvider(chessMe).future);
      expect(standing.open?.session?.sessionId, 's1');
      expect(standing.lastFinishedId, isNull);
    });

    test('FORBIDDEN reads the couple again once', () async {
      final c = container();
      await c.read(chessStandingProvider(chessMe).future);
      expect(gateway.coupleReads, [chessMe]);
      // The relationship ends; the couple kept is stale.
      gateway.endedRelationships.add(chessRelationship);
      c.invalidate(chessStandingProvider);
      final standing = await c.read(chessStandingProvider(chessMe).future);
      expect(standing.relationshipId, isNull);
      expect(gateway.coupleReads, [chessMe, chessMe]);
      expect(gateway.count('getActiveSession'), 2);
    });
  });

  group('past games, create, and what was shown', () {
    test(
      'Past games lists the couple\'s finished games, newest first',
      () async {
        gateway.game = const ChessFacts()
            .after(['f2f3', 'e7e5', 'g2g4', 'd8h4'])
            .copyWith(
              sessionId: 's0',
              completedAt: const Duration(minutes: -5),
            );
        final c = container();
        final past = await c.read(chessPastGamesProvider.future);
        expect(past.single.sessionId, 's0');
        expect(past.single.winnerId, chessPartner);
        expect(past.single.whiteId, chessMe);
        expect(past.single.reason, ChessEndReason.checkmate);
        expect(gateway.pastReads.single.limit, ChessTiming.pastGames);
      },
    );

    test('create is handed the couple\'s open game', () async {
      final c = container();
      final made = await createChessGame(c);
      expect(made.sessionId, 's1');
      expect(made.relationshipId, chessRelationship);
      final key = gateway.log.single.args['idempotencyKey']! as String;
      expect(key, startsWith('chess:$chessRelationship:'));
    });

    test('a new game when none is open', () async {
      gateway.game = null;
      final c = container();
      final made = await createChessGame(c);
      expect(made.sessionId, 's2');
      expect(gateway.game!.status, 'invited');
    });

    test('RATE_LIMITED is ChessTooManyGames', () async {
      gateway.game = null;
      gateway.otherGamesThisHour = 5;
      final c = container();
      await expectLater(createChessGame(c), throwsA(isA<ChessTooManyGames>()));
      expect(
        chessStartFailureText(en, const ChessTooManyGames()),
        ChessStrings.tooManyGames(en),
      );
      expect(
        chessStartFailureText(en, const ChessNeedsRelationship()),
        GameStrings.needsRelationship,
      );
      expect(chessStartFailureText(en, Exception('x')), GameStrings.couldNotStart);
    });

    test('with no relationship nothing is created', () async {
      gateway.endedRelationships.add(chessRelationship);
      final c = container();
      await expectLater(
        createChessGame(c),
        throwsA(isA<ChessNeedsRelationship>()),
      );
      expect(gateway.count('createSession'), 0);
    });

    test('what has been shown is remembered per account and per game', () {
      final watched = ChessWatched();
      expect(watched.through(chessMe, 's1'), 0);
      watched.note(chessMe, 's1', 3);
      watched.note(chessMe, 's1', 2);
      expect(watched.through(chessMe, 's1'), 3);
      expect(watched.through(chessPartner, 's1'), 0);
      expect(watched.through(chessMe, 's2'), 0);
    });
  });
}
