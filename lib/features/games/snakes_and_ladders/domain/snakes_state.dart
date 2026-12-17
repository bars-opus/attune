import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:math' as math;

import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/models/snakes_models.dart';
import 'package:flutter/foundation.dart';

/// A game as the app shows it, decided from the server's payload and the
/// account it was read for.
///
/// Pure: nothing here reads a provider, an account or a clock. The payload
/// carries the relationship's own `user_a` and `user_b` and nothing that
/// says who asked, so every "mine / theirs" is decided from that pair
/// against [SnakesReading.viewerId].

/// Every number Snakes and Ladders waits or counts by.
abstract final class SnakesTiming {
  /// The die tumbles at least this long after it is let go. A movement: through
  /// GameMotion.of.
  static const Duration tumbleMin = Duration(milliseconds: 600);

  /// The die tumbles this long after the hardest throw. A movement.
  static const Duration tumbleMost = Duration(milliseconds: 1300);

  /// How long a die thrown with [power] (0 to 1: how far it was pulled)
  /// tumbles before it lands (owner 2026-12-14): [tumbleMin] for the
  /// shortest pull, [tumbleMost] for a full one.
  static Duration tumbleFor(double power) =>
      tumbleMin + (tumbleMost - tumbleMin) * power.clamp(0.0, 1.0);

  /// One square of the walk: a beat on the square, then a hop to the next
  /// (owner 2026-12-14). A movement.
  static const Duration step = Duration(milliseconds: 220);

  /// Along a ladder or a snake from [from] to [to]: longer the longer it
  /// is, 520 ms at least and 1600 ms at most. A movement.
  static Duration featureFor(int from, int to) {
    // Each square's column and row; rows run left to right, then back.
    (int, int) at(int square) {
      final index = square.clamp(1, 100) - 1;
      final row = index ~/ 10;
      final along = index % 10;
      return (row.isEven ? along : 9 - along, row);
    }

    final (fromColumn, fromRow) = at(from);
    final (toColumn, toRow) = at(to);
    final apart = math.sqrt(
      math.pow(toColumn - fromColumn, 2) + math.pow(toRow - fromRow, 2),
    );
    return Duration(milliseconds: (300 + 130 * apart).round().clamp(520, 1600));
  }

  /// Before a climb or a slide. A movement.
  static const Duration featurePause = Duration(milliseconds: 200);

  /// Between the last move and the result under an open board. A movement.
  static const Duration endBeat = Duration(milliseconds: 900);

  /// The server allows one roll a second per player: a refused roll is sent
  /// again after this. A wait, never through GameMotion.of.
  static const Duration limiterWait = Duration(milliseconds: 1100);

  /// A roll the limiter refused is sent again at most this often.
  static const int limiterResends = 2;

  /// From this square the exact roll needed is said.
  static const int exactFrom = 94;

  /// How many finished games Past games lists.
  static const int pastGames = 20;
}

/// One reply of the server about a game, and who it was for.
@immutable
class SnakesReading {
  const SnakesReading({required this.session, required this.viewerId});

  /// Null: no such game for this player (NOT_FOUND or FORBIDDEN).
  final SnakesSession? session;

  /// Who was signed in when the call was made. '' : nobody.
  final String viewerId;
}

/// Where the couple stands, for the landing page: one read for one account.
@immutable
class SnakesStanding {
  const SnakesStanding({
    this.relationshipId,
    this.partnerId,
    this.open,
    this.lastFinishedId,
  });

  /// Null: no couple (nobody signed in, no active relationship).
  final String? relationshipId;
  final String? partnerId;

  /// The couple's invited or active game, as get_active_snakes_session
  /// read it. One that reads over counts as none.
  final SnakesReading? open;

  /// The newest completed game's session.
  final String? lastFinishedId;
}

/// One finished game, for Past games.
@immutable
class SnakesPastGame {
  const SnakesPastGame({required this.sessionId, required this.completedAt});

  final String sessionId;

  /// UTC.
  final DateTime completedAt;
}

/// Which screen a game is, for whoever it was read for.
///
/// `play` is one step for both turns: its screen's State must outlive a
/// change of turn, or no move could be animated.
enum SnakesStepKind {
  notFound,
  invitationSent,
  invitation,
  endedUnplayed,
  ended,
  play,
  result,
}

/// [viewerId] is the relationship's `user_a` or `user_b`.
bool snakesIsMember(SnakesSession session, String viewerId) =>
    viewerId.isNotEmpty &&
    (viewerId == session.userA || viewerId == session.userB);

/// The other of user_a and user_b. Only for a member (asserted).
String snakesPartnerId(SnakesSession session, String viewerId) {
  assert(
    snakesIsMember(session, viewerId),
    'Only a member of the game has a partner in it.',
  );
  return viewerId == session.userA ? session.userB : session.userA;
}

/// The viewer's square and the partner's. Only for a member (asserted).
({int mine, int theirs}) snakesPositions(
  SnakesSession session,
  String viewerId,
) {
  assert(
    snakesIsMember(session, viewerId),
    'Only a member of the game has a token on it.',
  );
  return viewerId == session.userA
      ? (mine: session.positionA, theirs: session.positionB)
      : (mine: session.positionB, theirs: session.positionA);
}

/// The step: the first row of the plan's table that matches, top to bottom.
SnakesStepKind snakesStepFor(SnakesReading reading) {
  final session = reading.session;
  final viewer = reading.viewerId;
  if (session == null || !snakesIsMember(session, viewer)) {
    return SnakesStepKind.notFound;
  }
  switch (session.status) {
    case 'invited':
      return session.initiatorId == viewer
          ? SnakesStepKind.invitationSent
          : SnakesStepKind.invitation;
    case 'abandoned':
      // Declined, cancelled, lapsed or left before anyone rolled.
      final unplayed =
          session.turns.isEmpty &&
          session.positionA == 0 &&
          session.positionB == 0;
      return unplayed ? SnakesStepKind.endedUnplayed : SnakesStepKind.ended;
    case 'completed':
      return SnakesStepKind.result;
    case 'active':
      return SnakesStepKind.play;
  }
  return SnakesStepKind.notFound;
}

/// What is drawn: the board, not the result, while a board that was open
/// has not yet shown the last move.
SnakesStepKind snakesStepToDraw(
  SnakesStepKind step, {
  required bool boardOpen,
  required bool endingShown,
}) {
  if (step == SnakesStepKind.result && boardOpen && !endingShown) {
    return SnakesStepKind.play;
  }
  return step;
}

/// Active, a member, and the turn is the viewer's or nobody's (a wrong
/// "waiting" would lock a game shut).
bool snakesCanRoll(SnakesReading reading) {
  final session = reading.session;
  if (session == null || session.status != 'active') return false;
  if (!snakesIsMember(session, reading.viewerId)) return false;
  final turn = session.currentTurnUserId;
  return turn == null || turn == reading.viewerId;
}

/// 100 - position from SnakesTiming.exactFrom to 99; else null.
int? snakesExactNeeded(int position) {
  if (position < SnakesTiming.exactFrom || position > 99) return null;
  return 100 - position;
}

/// turns.last: the server sends the last twenty, oldest first.
SnakesTurn? snakesNewestRoll(SnakesSession session) =>
    session.turns.isEmpty ? null : session.turns.last;

/// What to do about the newest roll.
enum SnakesShow {
  /// Nothing new to show.
  nothing,

  /// Walk it.
  play,

  /// The token is at its end, the sentence stands; nothing moves or sounds.
  jump,
}

/// The show table, top to bottom. [seenThrough]: the newest round this
/// screen has begun to show; [opening]: the first reading a screen meets;
/// [watchedThrough]: the newest round of this game this account has been
/// shown in this app run.
SnakesShow snakesShowFor(
  SnakesReading reading, {
  required int seenThrough,
  required bool opening,
  required int watchedThrough,
}) {
  final session = reading.session;
  if (session == null || !snakesIsMember(session, reading.viewerId)) {
    return SnakesShow.nothing;
  }
  final newest = snakesNewestRoll(session);
  if (newest == null || newest.roundNumber <= seenThrough) {
    return SnakesShow.nothing;
  }
  if (!opening) return SnakesShow.play;
  if (newest.playerId == reading.viewerId) return SnakesShow.jump;
  if (newest.roundNumber <= watchedThrough) return SnakesShow.jump;
  return SnakesShow.play;
}

/// Where the tokens rest: the session's positions, with each roll above
/// [shownThrough] undone newest first (its roller put back on movedFrom).
/// Only for a member (asserted).
({int mine, int theirs}) snakesShownPositions(
  SnakesReading reading, {
  required int shownThrough,
}) {
  final session = reading.session;
  assert(
    session != null && snakesIsMember(session, reading.viewerId),
    'Only a member of the game has a token on it.',
  );
  if (session == null) return (mine: 0, theirs: 0);
  var a = session.positionA;
  var b = session.positionB;
  for (final turn in session.turns.reversed) {
    if (turn.roundNumber <= shownThrough) continue;
    if (turn.playerId == session.userA) {
      a = turn.movedFrom;
    } else if (turn.playerId == session.userB) {
      b = turn.movedFrom;
    }
  }
  return reading.viewerId == session.userA
      ? (mine: a, theirs: b)
      : (mine: b, theirs: a);
}

/// The read already holds this roll, or a later one, or a game that is no
/// longer active: the reply has nothing to add.
bool snakesReplyIsKnown(SnakesSession current, SnakesRollReply reply) {
  if (current.status != 'active') return true;
  final round = reply.turn.roundNumber;
  return current.turns.any((turn) => turn.roundNumber >= round);
}

/// [current] with a new roll's reply laid over it. Only for a reply with
/// existing false that is not snakesReplyIsKnown (asserted).
///
/// Both positions, the turn and the winner are the reply's; the status is
/// completed with a winner, else active; the round is the roll's with a
/// winner, else the next; the roll joins the turns last, kept to twenty;
/// the board and the ids are [current]'s.
SnakesSession snakesFold(SnakesSession current, SnakesRollReply reply) {
  assert(
    !reply.existing,
    'A repeated roll carries the session as it is now: read it again.',
  );
  assert(
    !snakesReplyIsKnown(current, reply),
    'The read already knows this roll.',
  );
  final won = reply.winnerUserId != null;
  final turns = [...current.turns, reply.turn];
  final kept = turns.length > 20 ? turns.sublist(turns.length - 20) : turns;
  final round = reply.turn.roundNumber;
  return SnakesSession(
    sessionId: current.sessionId,
    initiatorId: current.initiatorId,
    status: won ? 'completed' : 'active',
    userA: current.userA,
    userB: current.userB,
    positionA: reply.positionA,
    positionB: reply.positionB,
    currentRound: won ? round : round + 1,
    currentTurnUserId: reply.currentTurnUserId,
    winnerUserId: reply.winnerUserId,
    board: current.board,
    turns: List.unmodifiable(kept),
  );
}

/// [reply] would walk the game backwards from [current]: a game over that
/// it shows open, a game in play that it shows as an invitation, or an
/// older newest roll than the read holds.
bool snakesReplyIsBehind(SnakesSession current, SnakesSession reply) {
  bool over(SnakesSession session) =>
      session.status == 'completed' || session.status == 'abandoned';
  if (over(current) && !over(reply)) return true;
  if (current.status == 'active' && reply.status == 'invited') return true;
  final held = snakesNewestRoll(current)?.roundNumber ?? 0;
  final handed = snakesNewestRoll(reply)?.roundNumber ?? 0;
  return handed < held;
}

const Set<String> _news = {
  'NOT_YOUR_TURN',
  'GAME_OVER',
  'SESSION_EXPIRED',
  'INVALID_INPUT',
  'NOT_FOUND',
  'FORBIDDEN',
};

/// The server says the game is not where the screen thinks it is: the
/// write counts as landed with no reply, and the game is read again.
bool snakesRefusalIsNews(String code) => _news.contains(code);

/// The landing page's state for [standing]; [partnerName] names the
/// partner in the button and the caption ("your partner" when null).
///
/// `loading` is not decided here: the controller knows whether a read is
/// in flight. A failed read is the controller's `fresh`.
GameLandingState snakesLandingState(
  SnakesStanding standing, {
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
      String Function(AppLocalizations) caption,
    ) => GameLandingState(
      status: status,
      sessionId: session.sessionId,
      partnerName: partnerName,
      captionOf: caption,
    );
    switch (snakesStepFor(open)) {
      case SnakesStepKind.invitation:
        return opened(
          GameLandingStatus.invited,
          (l) => SnakesStrings.captionInvited(l, partnerName),
        );
      case SnakesStepKind.invitationSent:
        return opened(
          GameLandingStatus.waiting,
          SnakesStrings.captionInvitationSent,
        );
      case SnakesStepKind.play:
        final at = snakesPositions(session, open.viewerId);
        return opened(
          snakesCanRoll(open)
              ? GameLandingStatus.yourTurn
              : GameLandingStatus.waiting,
          session.turns.isEmpty
              ? SnakesStrings.captionNoRolls
              : (l) => SnakesStrings.captionPositions(
                l,
                at.mine,
                at.theirs,
                partnerName,
              ),
        );
      // An open game that reads over (or is not this account's) is none.
      case SnakesStepKind.notFound:
      case SnakesStepKind.endedUnplayed:
      case SnakesStepKind.ended:
      case SnakesStepKind.result:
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

/// Who reached 100: headlineMine when the winner is the viewer,
/// headlineTheirs when it is the partner, else headlineOver.
///
/// Only for a game that is the viewer's result (a member, completed):
/// asserted, so no screen can print a result for a game still in play or
/// one that ended with nobody reaching 100.
String snakesHeadline(
  AppLocalizations l,
  SnakesReading reading, {
  String? partnerName,
}) {
  assert(
    snakesStepFor(reading) == SnakesStepKind.result,
    'Only a completed game of the viewer\'s has a headline.',
  );
  final session = reading.session;
  final winner = session?.winnerUserId;
  if (session == null || winner == null) return SnakesStrings.headlineOver(l);
  if (winner == reading.viewerId) return SnakesStrings.headlineMine(l);
  if (snakesIsMember(session, reading.viewerId) &&
      winner == snakesPartnerId(session, reading.viewerId)) {
    return SnakesStrings.headlineTheirs(l, partnerName);
  }
  return SnakesStrings.headlineOver(l);
}

/// What a move did, built from the server's fields alone: the first row of
/// the plan's table that holds. [mine]: the viewer made it.
///
/// Screens call [snakesTurnSentence], which decides [mine] from the reading
/// (`turn.playerId == reading.viewerId`), rather than each deciding it.
String snakesMoveSentence(
  AppLocalizations l,
  SnakesTurn turn, {
  required bool mine,
  String? partnerName,
}) {
  assert(
    turn.dieRoll >= 1 && turn.dieRoll <= 6,
    'A move\'s die is 1 to 6: ${turn.dieRoll}.',
  );
  final who = mine ? SnakesStrings.you(l) : SnakesStrings.who(l, partnerName);
  final n = turn.dieRoll;
  final m = turn.movedTo;
  if (m == 100) return SnakesStrings.movedReached(l, who, n);
  if (turn.didBounce) {
    return switch (turn.movement) {
      SnakesMovement.snake => SnakesStrings.movedBouncedSlid(l, who, n, m),
      SnakesMovement.ladder => SnakesStrings.movedBouncedClimbed(l, who, n, m),
      _ => SnakesStrings.movedBounced(l, who, n, m),
    };
  }
  return switch (turn.movement) {
    SnakesMovement.ladder => SnakesStrings.movedClimbed(l, who, n, m),
    SnakesMovement.snake => SnakesStrings.movedSlid(l, who, n, m),
    _ => SnakesStrings.movedTo(l, who, n, m),
  };
}

/// [snakesMoveSentence] for [turn] as [reading]'s viewer sees it: mine when
/// the viewer made it. Only for a member of the game (asserted).
String snakesTurnSentence(
  AppLocalizations l,
  SnakesReading reading,
  SnakesTurn turn, {
  String? partnerName,
}) {
  final session = reading.session;
  assert(
    session != null && snakesIsMember(session, reading.viewerId),
    'Only a member of the game is told what a move did.',
  );
  return snakesMoveSentence(
    l,
    turn,
    mine: turn.playerId == reading.viewerId,
    partnerName: partnerName,
  );
}
