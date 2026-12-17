import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_rules.dart';
import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/models/chess_models.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:flutter/foundation.dart';

/// A game of chess as the app shows it, decided from the server's payload
/// and the account it was read for.
///
/// Pure: nothing here reads a provider, an account or a clock. The payload
/// is the same for both partners, so every "mine / theirs" is decided
/// against [ChessReading.viewerId]. As snakes_state.dart.

/// Every number chess waits or counts by.
abstract final class ChessTiming {
  /// A piece crossing the board. A movement: through GameMotion.of.
  static const Duration move = Duration(milliseconds: 320);

  /// Before the partner's move is replayed. A movement.
  static const Duration replayLead = Duration(milliseconds: 450);

  /// The check sound, after the move's.
  static const Duration checkAfter = Duration(milliseconds: 140);

  /// How many finished games Past games lists.
  static const int pastGames = 20;
}

/// One reply of the server about a game, and who it was for.
@immutable
class ChessReading {
  const ChessReading({required this.session, required this.viewerId});

  /// Null: no such game for this player (NOT_FOUND or FORBIDDEN).
  final ChessSession? session;

  /// Who was signed in when the call was made. '': nobody.
  final String viewerId;
}

/// Where the couple stands, for the landing page: one read for one account.
@immutable
class ChessStanding {
  const ChessStanding({
    this.relationshipId,
    this.partnerId,
    this.open,
    this.lastFinishedId,
  });

  /// Null: no couple (nobody signed in, no active relationship).
  final String? relationshipId;
  final String? partnerId;

  /// The couple's invited or active game, as get_active_chess_session read
  /// it. One that reads over counts as none.
  final ChessReading? open;

  /// The newest completed game's session.
  final String? lastFinishedId;
}

/// One finished game, for Past games.
@immutable
class ChessPastGame {
  const ChessPastGame({
    required this.sessionId,
    required this.completedAt,
    required this.whiteId,
    this.winnerId,
    this.reason,
  });

  final String sessionId;

  /// UTC.
  final DateTime completedAt;

  /// '' when that account is gone.
  final String whiteId;

  /// Null for a draw.
  final String? winnerId;
  final ChessEndReason? reason;
}

/// Which screen a game is, for whoever it was read for.
///
/// `play` is one step for both sides' moves: its screen's State must
/// outlive a change of turn, or no move could be animated.
enum ChessStepKind {
  notFound,
  invitationSent,
  invitation,
  endedUnplayed,
  ended,
  play,
  result,
}

/// [viewerId] is the relationship's `user_a` or `user_b`.
bool chessIsMember(ChessSession session, String viewerId) =>
    viewerId.isNotEmpty &&
    (viewerId == session.userA || viewerId == session.userB);

/// The other of user_a and user_b. Only for a member (asserted).
String chessPartnerId(ChessSession session, String viewerId) {
  assert(
    chessIsMember(session, viewerId),
    'Only a member of the game has a partner in it.',
  );
  return viewerId == session.userA ? session.userB : session.userA;
}

/// White when [viewerId] is the game's White; else Black.
ChessSide chessSideOf(ChessSession session, String viewerId) =>
    viewerId.isNotEmpty && viewerId == session.whiteId
        ? ChessSide.white
        : ChessSide.black;

/// The step: the first row that matches, top to bottom.
///
/// [expired] (chessExpiredProvider): the server answered SESSION_EXPIRED
/// while the read still says active. Such a game is drawn as ended, never
/// as a board that silently puts every move back (review Phase 3 I1).
ChessStepKind chessStepFor(ChessReading reading, {bool expired = false}) {
  final session = reading.session;
  final viewer = reading.viewerId;
  if (session == null || !chessIsMember(session, viewer)) {
    return ChessStepKind.notFound;
  }
  switch (session.status) {
    case 'invited':
      return session.initiatorId == viewer
          ? ChessStepKind.invitationSent
          : ChessStepKind.invitation;
    case 'abandoned':
      // Declined, cancelled, lapsed or ended before anyone moved.
      return session.ply == 0
          ? ChessStepKind.endedUnplayed
          : ChessStepKind.ended;
    case 'completed':
      return ChessStepKind.result;
    case 'active':
      if (expired) {
        return session.ply == 0
            ? ChessStepKind.endedUnplayed
            : ChessStepKind.ended;
      }
      return ChessStepKind.play;
  }
  return ChessStepKind.notFound;
}

/// What is drawn: the board, not the result, while a board that was open
/// has not yet shown the last move.
ChessStepKind chessStepToDraw(
  ChessStepKind step, {
  required bool boardOpen,
  required bool endingShown,
}) {
  if (step == ChessStepKind.result && boardOpen && !endingShown) {
    return ChessStepKind.play;
  }
  return step;
}

/// The position now.
ChessPosition chessPositionOf(ChessSession session) =>
    ChessPosition.fromFen(session.fen);

/// The position [ply] was played from: the start for ply 1, else the
/// position after move ply - 1.
ChessPosition chessPositionBefore(ChessSession session, int ply) {
  if (ply <= 1) return ChessPosition.start;
  for (final record in session.moves) {
    if (record.ply == ply - 1) return ChessPosition.fromFen(record.fenAfter);
  }
  return ChessPosition.fromFen(session.moves[ply - 2].fenAfter);
}

/// A member, the game active, and the move the viewer's.
bool chessCanMove(ChessReading reading) {
  final session = reading.session;
  if (session == null || session.status != 'active') return false;
  if (!chessIsMember(session, reading.viewerId)) return false;
  return session.turnId == reading.viewerId;
}

/// The pieces each side has taken, replayed from the moves, in the order
/// they were taken. A move that does not read stops the count.
({List<ChessKind> byWhite, List<ChessKind> byBlack}) chessCaptured(
  ChessSession session,
) {
  final byWhite = <ChessKind>[];
  final byBlack = <ChessKind>[];
  for (final record in session.moves) {
    final ChessPosition before;
    try {
      before = chessPositionBefore(session, record.ply);
    } on Object {
      break;
    }
    final move = chessMoveFromUci(before, record.uci);
    if (move == null) break;
    final taken = move.captured;
    if (taken == null) continue;
    (before.turn == ChessSide.white ? byWhite : byBlack).add(taken);
  }
  return (
    byWhite: List.unmodifiable(byWhite),
    byBlack: List.unmodifiable(byBlack),
  );
}

/// The read already holds this move, or a later one.
bool chessReplyIsKnown(ChessSession current, ChessMoveReply reply) =>
    current.ply >= reply.ply;

/// [current] with a new move's reply laid over it, the move made by
/// [playerId]. Only for a reply with existing false, one ply on (asserted).
///
/// The position, ply, turn, status and result are the reply's; the move
/// joins the list; an open offer closes when the game ends or the partner
/// of its maker moves (Decision 9); the rest is [current]'s.
ChessSession chessFold(
  ChessSession current,
  ChessMoveReply reply, {
  required String playerId,
}) {
  assert(
    !reply.existing,
    'A repeated move carries the session as it is now: read it again.',
  );
  assert(
    reply.ply == current.ply + 1,
    'A reply folds onto the ply it was played from.',
  );
  final open = reply.status == 'active';
  final offer = current.drawOfferedBy;
  return current.copyWith(
    status: reply.status,
    fen: reply.fen,
    ply: reply.ply,
    turnId: reply.turnId,
    winnerId: reply.winnerId,
    reason: reply.reason,
    isDraw: reply.isDraw,
    drawOfferedBy: open && offer == playerId ? offer : null,
    moves: [
      ...current.moves,
      ChessMoveRecord(
        ply: reply.ply,
        playerId: playerId,
        uci: reply.uci,
        san: reply.san,
        fenAfter: reply.fen,
      ),
    ],
  );
}

/// [reply] would walk the game backwards from [current]: an older ply, a
/// game over that it shows open, or a game in play that it shows as an
/// invitation.
bool chessReplyIsBehind(ChessSession current, ChessSession reply) {
  bool over(ChessSession session) =>
      session.status == 'completed' || session.status == 'abandoned';
  if (reply.ply < current.ply) return true;
  if (over(current) && !over(reply)) return true;
  return current.status == 'active' && reply.status == 'invited';
}

const Set<String> _news = {
  'STALE_MOVE',
  'NOT_YOUR_TURN',
  'GAME_OVER',
  'SESSION_EXPIRED',
  'STATE_CHANGED',
  'RESIGN_INSTEAD',
  'NO_DRAW_OFFER',
  'DRAW_OFFER_OPEN',
};

/// The server says the game is not where the screen thinks it is: the
/// write counts as landed with no reply, and the game is read again.
bool chessRefusalIsNews(String code) => _news.contains(code);

/// The landing page's state for [standing]; [partnerName] names the
/// partner ("your partner" when null).
///
/// `loading` is not decided here: the controller knows whether a read is
/// in flight. A failed read is the controller's `fresh`.
GameLandingState chessLandingState(
  ChessStanding standing, {
  String? partnerName,
}) {
  if (standing.relationshipId == null) {
    return GameLandingState(
      status: GameLandingStatus.fresh,
      partnerName: partnerName,
    );
  }
  final open = standing.open;
  final session = open?.session;
  if (open != null && session != null) {
    GameLandingState opened(
      GameLandingStatus status,
      String Function(AppLocalizations l) caption,
    ) =>
        GameLandingState(
          status: status,
          sessionId: session.sessionId,
          partnerName: partnerName,
          captionOf: caption,
        );
    switch (chessStepFor(open)) {
      case ChessStepKind.invitation:
        return opened(
          GameLandingStatus.invited,
          (l) => ChessStrings.captionInvited(l, partnerName),
        );
      case ChessStepKind.invitationSent:
        return opened(
          GameLandingStatus.waiting,
          ChessStrings.captionInvitationSent,
        );
      case ChessStepKind.play:
        return chessCanMove(open)
            ? opened(GameLandingStatus.yourTurn, ChessStrings.yourMove)
            : opened(
              GameLandingStatus.waiting,
              (l) => ChessStrings.theirMove(l, partnerName),
            );
      // An open game that reads over (or is not this account's) is none.
      case ChessStepKind.notFound:
      case ChessStepKind.endedUnplayed:
      case ChessStepKind.ended:
      case ChessStepKind.result:
        break;
    }
  }
  final finished = standing.lastFinishedId;
  if (finished != null) {
    return GameLandingState(
      status: GameLandingStatus.finished,
      sessionId: finished,
      partnerName: partnerName,
    );
  }
  return GameLandingState(
    status: GameLandingStatus.fresh,
    partnerName: partnerName,
  );
}
