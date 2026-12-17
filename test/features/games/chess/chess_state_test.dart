import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/chess_fakes.dart';
import '../support/en.dart';

ChessReading _reading(ChessFacts facts, {String viewer = chessMe}) =>
    ChessReading(session: chessSession(facts), viewerId: viewer);

ChessMoveReply _replyOf(ChessFacts facts, int ply) =>
    ChessMoveReply.fromJson(facts.moveReply(ply, existing: false));

void main() {
  group('the step', () {
    test('one row per kind, from the payload and the account', () {
      final cases = <(String, ChessReading, ChessStepKind)>[
        (
          'no session',
          const ChessReading(session: null, viewerId: chessMe),
          ChessStepKind.notFound,
        ),
        (
          'not a member',
          _reading(const ChessFacts(), viewer: 'someone-else'),
          ChessStepKind.notFound,
        ),
        (
          'nobody signed in',
          _reading(const ChessFacts(), viewer: ''),
          ChessStepKind.notFound,
        ),
        (
          'my invitation',
          _reading(const ChessFacts.invited(from: chessMe)),
          ChessStepKind.invitationSent,
        ),
        (
          'their invitation',
          _reading(const ChessFacts.invited()),
          ChessStepKind.invitation,
        ),
        (
          'abandoned at ply 0 is endedUnplayed',
          _reading(
            const ChessFacts(
              status: 'abandoned',
              abandonReason: 'user_initiated',
              currentTurn: null,
            ),
          ),
          ChessStepKind.endedUnplayed,
        ),
        (
          'abandoned at ply 7 is ended',
          _reading(
            const ChessFacts()
                .after(['e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1c4', 'g8f6', 'd2d3'])
                .copyWith(
                  status: 'abandoned',
                  abandonReason: 'inactivity',
                  currentTurn: null,
                ),
          ),
          ChessStepKind.ended,
        ),
        (
          'completed',
          _reading(const ChessFacts().after(['f2f3', 'e7e5', 'g2g4', 'd8h4'])),
          ChessStepKind.result,
        ),
        ('active', _reading(const ChessFacts()), ChessStepKind.play),
        (
          'active, their move',
          _reading(const ChessFacts().after(['e2e4'])),
          ChessStepKind.play,
        ),
      ];
      for (final (name, reading, step) in cases) {
        expect(chessStepFor(reading), step, reason: name);
      }
    });

    // Review Phase 3 I1: the server said this game cannot be moved, and the
    // read still says active.
    test('an active game marked stuck is drawn as ended', () {
      expect(
        chessStepFor(_reading(const ChessFacts()), expired: true),
        ChessStepKind.endedUnplayed,
      );
      expect(
        chessStepFor(
          _reading(const ChessFacts().after(['e2e4', 'e7e5'])),
          expired: true,
        ),
        ChessStepKind.ended,
      );
      // Only an active game: the rest are what they are.
      expect(
        chessStepFor(
          _reading(const ChessFacts().after(['f2f3', 'e7e5', 'g2g4', 'd8h4'])),
          expired: true,
        ),
        ChessStepKind.result,
      );
    });

    test('the board stays up until the ending has been shown', () {
      expect(
        chessStepToDraw(
          ChessStepKind.result,
          boardOpen: true,
          endingShown: false,
        ),
        ChessStepKind.play,
      );
      expect(
        chessStepToDraw(
          ChessStepKind.result,
          boardOpen: true,
          endingShown: true,
        ),
        ChessStepKind.result,
      );
      expect(
        chessStepToDraw(
          ChessStepKind.result,
          boardOpen: false,
          endingShown: false,
        ),
        ChessStepKind.result,
      );
      expect(
        chessStepToDraw(
          ChessStepKind.ended,
          boardOpen: true,
          endingShown: false,
        ),
        ChessStepKind.ended,
      );
    });
  });

  group('the side', () {
    test('whoever accepts is White', () {
      final session = chessSession(const ChessFacts.invited(from: chessMe));
      expect(chessSideOf(session, chessMe), ChessSide.black);
      expect(chessSideOf(session, chessPartner), ChessSide.white);
      expect(chessIsMember(session, chessMe), isTrue);
      expect(chessIsMember(session, 'someone-else'), isFalse);
      expect(chessIsMember(session, ''), isFalse);
      expect(chessPartnerId(session, chessMe), chessPartner);
      expect(chessPartnerId(session, chessPartner), chessMe);
    });

    test('and White when whiteId is me', () {
      final session = chessSession(
        const ChessFacts.invited(from: chessMe, white: chessMe),
      );
      expect(chessSideOf(session, chessMe), ChessSide.white);
      expect(chessSideOf(session, chessPartner), ChessSide.black);
    });
  });

  group('the position', () {
    test('the position now is the session\'s FEN', () {
      final facts = const ChessFacts().after(['e2e4', 'e7e5']);
      expect(chessPositionOf(chessSession(facts)).toFen(), facts.fen);
    });

    test('the position before a move', () {
      final facts = const ChessFacts().after(['e2e4', 'e7e5', 'g1f3']);
      final session = chessSession(facts);
      expect(chessPositionBefore(session, 1).toFen(), chessStartFen);
      expect(
        chessPositionBefore(session, 3).toFen(),
        session.moves[1].fenAfter,
      );
      expect(
        chessPositionBefore(session, 2).toFen(),
        session.moves[0].fenAfter,
      );
    });
  });

  group('who can move', () {
    test('a member, active, and the turn is the viewer\'s', () {
      expect(chessCanMove(_reading(const ChessFacts())), isTrue);
      expect(
        chessCanMove(_reading(const ChessFacts(), viewer: chessPartner)),
        isFalse,
      );
      expect(
        chessCanMove(_reading(const ChessFacts().after(['e2e4']))),
        isFalse,
      );
      expect(chessCanMove(_reading(const ChessFacts.invited())), isFalse);
      expect(
        chessCanMove(
          _reading(
            const ChessFacts(status: 'abandoned', abandonReason: 'inactivity'),
          ),
        ),
        isFalse,
      );
      expect(
        chessCanMove(_reading(const ChessFacts(), viewer: 'someone-else')),
        isFalse,
      );
      expect(
        chessCanMove(const ChessReading(session: null, viewerId: chessMe)),
        isFalse,
      );
    });
  });

  group('captured pieces', () {
    test('captured pieces are counted from the moves', () {
      final session = chessSession(
        const ChessFacts().after(['e2e4', 'd7d5', 'e4d5']),
      );
      final taken = chessCaptured(session);
      expect(taken.byWhite, [ChessKind.pawn]);
      expect(taken.byBlack, isEmpty);

      final back = chessSession(
        const ChessFacts().after(['e2e4', 'd7d5', 'e4d5', 'd8d5']),
      );
      expect(chessCaptured(back).byWhite, [ChessKind.pawn]);
      expect(chessCaptured(back).byBlack, [ChessKind.pawn]);
    });

    test('a promotion does not add a capture', () {
      final played = chessSession(
        const ChessFacts().after([
          'h2h4',
          'g7g5',
          'h4g5',
          'g8f6',
          'g5g6',
          'a7a6',
          'g6g7',
          'a6a5',
          'g7g8q',
        ]),
      );
      expect(played.moves.last.uci, 'g7g8q');
      final taken = chessCaptured(played);
      // h4xg5 took one pawn; the promotion on g8 took nothing.
      expect(taken.byWhite, [ChessKind.pawn]);
      expect(taken.byBlack, isEmpty);
    });
  });

  group('folding a reply', () {
    test('a move: ply + 1, the record appended, the partner to move', () {
      const before = ChessFacts();
      final after = before.after(['e2e4']);
      final folded = chessFold(
        chessSession(before),
        _replyOf(after, 1),
        playerId: chessMe,
      );
      expect(folded.ply, 1);
      expect(folded.fen, after.fen);
      expect(folded.turnId, chessPartner);
      expect(folded.status, 'active');
      expect(folded.winnerId, isNull);
      final record = folded.moves.single;
      expect(
        (record.ply, record.playerId, record.uci, record.san, record.fenAfter),
        (1, chessMe, 'e2e4', 'e4', after.fen),
      );
      // The rest is the read's.
      expect(folded.sessionId, 's1');
      expect(folded.whiteId, chessMe);
      expect(folded.userA, chessPartner);
    });

    test('a mating reply ends the game', () {
      final before = const ChessFacts().after(['f2f3', 'e7e5', 'g2g4']);
      final after = before.after(['d8h4']);
      final folded = chessFold(
        chessSession(before),
        _replyOf(after, 4),
        playerId: chessPartner,
      );
      expect(folded.ply, 4);
      expect(folded.status, 'completed');
      expect(folded.winnerId, chessPartner);
      expect(folded.reason, ChessEndReason.checkmate);
      expect(folded.turnId, isNull);
      expect(folded.moves.last.playerId, chessPartner);
      expect(folded.moves, hasLength(4));
    });

    test('a move by the partner of the offerer closes the offer', () {
      final before = const ChessFacts().copyWith(
        drawOfferedBy: chessPartner,
        drawOfferPly: 0,
      );
      final after = before.after(['e2e4']);
      final folded = chessFold(
        chessSession(before),
        _replyOf(after, 1),
        playerId: chessMe,
      );
      expect(folded.drawOfferedBy, isNull);
      expect(folded.drawOfferPly, 0);
      // A move by the offerer leaves it open.
      final mine = const ChessFacts().copyWith(
        drawOfferedBy: chessMe,
        drawOfferPly: 0,
      );
      expect(
        chessFold(
          chessSession(mine),
          _replyOf(mine.after(['e2e4']), 1),
          playerId: chessMe,
        ).drawOfferedBy,
        chessMe,
      );
    });

    test('a reply the game already has is known', () {
      final after = const ChessFacts().after(['e2e4']);
      final reply = _replyOf(after, 1);
      expect(chessReplyIsKnown(chessSession(after), reply), isTrue);
      expect(
        chessReplyIsKnown(chessSession(after.after(['e7e5'])), reply),
        isTrue,
      );
      expect(
        chessReplyIsKnown(chessSession(const ChessFacts()), reply),
        isFalse,
      );
    });

    test('an older state is behind', () {
      final one = chessSession(const ChessFacts().after(['e2e4']));
      final two = chessSession(const ChessFacts().after(['e2e4', 'e7e5']));
      expect(chessReplyIsBehind(two, one), isTrue);
      expect(chessReplyIsBehind(one, two), isFalse);
      expect(chessReplyIsBehind(one, one), isFalse);
      final over = chessSession(
        const ChessFacts()
            .after(['e2e4'])
            .copyWith(
              status: 'abandoned',
              abandonReason: 'user_initiated',
              currentTurn: null,
            ),
      );
      // Open while the read is over: behind, even at the same ply.
      expect(chessReplyIsBehind(over, one), isTrue);
      expect(chessReplyIsBehind(one, over), isFalse);
    });
  });

  group('the landing state', () {
    const finished = 's0';
    test('each state, with its session', () {
      GameLandingState of(ChessReading? open, {String? last}) =>
          chessLandingState(
            ChessStanding(
              relationshipId: chessRelationship,
              partnerId: chessPartner,
              open: open,
              lastFinishedId: last,
            ),
            partnerName: 'Ama',
          );

      final fresh = of(null);
      expect(fresh.status, GameLandingStatus.fresh);
      expect(fresh.sessionId, isNull);

      final done = of(null, last: finished);
      expect(done.status, GameLandingStatus.finished);
      expect(done.sessionId, finished);

      final invited = of(_reading(const ChessFacts.invited()));
      expect(invited.status, GameLandingStatus.invited);
      expect(invited.sessionId, 's1');

      final sent = of(_reading(const ChessFacts.invited(from: chessMe)));
      expect(sent.status, GameLandingStatus.waiting);
      expect(sent.sessionId, 's1');

      final mine = of(_reading(const ChessFacts()), last: finished);
      expect(mine.status, GameLandingStatus.yourTurn);
      expect(mine.sessionId, 's1');
      expect(mine.captionFor(en), ChessStrings.yourMove(en));

      final theirs = of(_reading(const ChessFacts().after(['e2e4'])));
      expect(theirs.status, GameLandingStatus.waiting);
      expect(theirs.sessionId, 's1');
      expect(theirs.captionFor(en), ChessStrings.theirMove(en, 'Ama'));
      expect(theirs.partnerName, 'Ama');
    });

    test('no couple is fresh; an open game that reads over is none', () {
      expect(
        chessLandingState(const ChessStanding()).status,
        GameLandingStatus.fresh,
      );
      final over = chessLandingState(
        ChessStanding(
          relationshipId: chessRelationship,
          partnerId: chessPartner,
          open: _reading(
            const ChessFacts(
              status: 'abandoned',
              abandonReason: 'inactivity',
              currentTurn: null,
            ),
          ),
          lastFinishedId: finished,
        ),
      );
      expect(over.status, GameLandingStatus.finished);
      expect(over.sessionId, finished);
    });
  });

  group('news', () {
    test('each code in the list is news; the rest are not', () {
      for (final code in const [
        'STALE_MOVE',
        'NOT_YOUR_TURN',
        'GAME_OVER',
        'SESSION_EXPIRED',
        'STATE_CHANGED',
        'RESIGN_INSTEAD',
        'NO_DRAW_OFFER',
        'DRAW_OFFER_OPEN',
      ]) {
        expect(chessRefusalIsNews(code), isTrue, reason: code);
      }
      for (final code in const [
        'ILLEGAL_MOVE',
        'RATE_LIMITED',
        'INTERNAL_ERROR',
        'UNKNOWN',
        'INVALID_INPUT',
      ]) {
        expect(chessRefusalIsNews(code), isFalse, reason: code);
      }
    });
  });

  group('the words', () {
    test('every sentence, word for word', () {
      expect(ChessStrings.title(en), 'Chess');
      expect(
        ChessStrings.tagline(en),
        'The old game of kings, a move whenever you have a minute',
      );
      expect(ChessStrings.yourMove(en), 'It is your move.');
      expect(
        ChessStrings.drawOfferStale(en),
        'The board changed, so your draw offer was not sent.',
      );
      expect(ChessStrings.theirMove(en, 'Ama'), 'It is Ama\'s move.');
      expect(ChessStrings.theirMove(en, null), 'It is your partner\'s move.');
      expect(ChessStrings.youPlay(en, ChessSide.white), 'You play White.');
      expect(ChessStrings.youPlay(en, ChessSide.black), 'You play Black.');
      expect(
        ChessStrings.notFoundTitle(en),
        'This game of chess could not be\u00A0found.',
      );
      expect(
        ChessStrings.endedUnplayedTitle(en),
        'This game of chess ended before it was\u00A0played.',
      );
      expect(
        ChessStrings.endedUnplayedBody(en),
        'Start a new one from Chess whenever you\u00A0like.',
      );
      expect(
        ChessStrings.endedTitle(en),
        'This game of chess ended before it was\u00A0finished.',
      );
      expect(
        ChessStrings.endedBody(en, 12, 'Ama'),
        'This game ended after 12 moves, with no\u00A0winner.',
      );
      expect(
        ChessStrings.endedBody(en, 12, 'Ama', lapsed: true),
        'Nobody moved for 14 days, so this game ended after 12 moves, with '
        'no\u00A0winner.',
      );
      expect(ChessStrings.seeLastGame(en), 'See the last game');
      expect(ChessStrings.pastGames(en), 'Past games');
    });
  });
}
