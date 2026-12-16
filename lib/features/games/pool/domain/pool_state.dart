import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:flutter/foundation.dart';

/// A game of pool as the app shows it, decided from the server's payload
/// and the account it was read for.
///
/// Pure: nothing here reads a provider, an account or a clock. The payload
/// is the same for both partners, so every "mine / theirs" is decided
/// against [PoolReading.viewerId]. As chess_state.dart.

/// Every number Pool counts by outside the engine.
abstract final class PoolTiming {
  /// How many finished games Past games lists.
  static const int pastGames = 20;
}

/// One reply of the server about a game, and who it was for.
@immutable
class PoolReading {
  const PoolReading({required this.session, required this.viewerId});

  /// Null: no such game for this player (NOT_FOUND or FORBIDDEN).
  final PoolSession? session;

  /// Who was signed in when the call was made. '': nobody.
  final String viewerId;
}

/// Where the couple stands, for the landing page: one read for one account.
@immutable
class PoolStanding {
  const PoolStanding({
    this.relationshipId,
    this.partnerId,
    this.open,
    this.lastFinishedId,
  });

  /// Null: no couple (nobody signed in, no active relationship).
  final String? relationshipId;
  final String? partnerId;

  /// The couple's invited or active game, as get_active_pool_session read
  /// it. One that reads over counts as none.
  final PoolReading? open;

  /// The newest completed game's session.
  final String? lastFinishedId;
}

/// One finished game, for Past games.
@immutable
class PoolPastGame {
  const PoolPastGame({
    required this.sessionId,
    required this.completedAt,
    this.winnerId,
    this.reason,
  });

  final String sessionId;

  /// UTC.
  final DateTime completedAt;

  /// Null for a draw.
  final String? winnerId;
  final String? reason;
}

/// Which screen a game is, for whoever it was read for.
///
/// `play` is one step for both players' shots: its screen's State must
/// outlive a change of turn, or no shot could be replayed.
enum PoolStepKind {
  notFound,
  invitationSent,
  invitation,
  endedUnplayed,
  ended,
  play,
  result,
}

/// [viewerId] is the relationship's `user_a` or `user_b`.
bool poolIsMember(PoolSession session, String viewerId) =>
    viewerId.isNotEmpty &&
    (viewerId == session.userA || viewerId == session.userB);

/// The other of user_a and user_b. Only for a member (asserted).
String poolPartnerId(PoolSession session, String viewerId) {
  assert(
    poolIsMember(session, viewerId),
    'Only a member of the game has a partner in it.',
  );
  return viewerId == session.userA ? session.userB : session.userA;
}

/// The step: the first row that matches, top to bottom.
///
/// [expired] (poolExpiredProvider): the server answered SESSION_EXPIRED
/// while the read still says active. Such a game is drawn as ended, never
/// as a table that silently takes no shot.
PoolStepKind poolStepFor(PoolReading reading, {bool expired = false}) {
  final session = reading.session;
  final viewer = reading.viewerId;
  if (session == null || !poolIsMember(session, viewer)) {
    return PoolStepKind.notFound;
  }
  PoolStepKind ended() =>
      session.shotNo == 0 ? PoolStepKind.endedUnplayed : PoolStepKind.ended;
  switch (session.status) {
    case 'invited':
      return session.initiatorId == viewer
          ? PoolStepKind.invitationSent
          : PoolStepKind.invitation;
    case 'abandoned':
      // Declined, cancelled, lapsed or ended before a shot.
      return ended();
    case 'completed':
      return PoolStepKind.result;
    case 'active':
      return expired ? ended() : PoolStepKind.play;
  }
  return PoolStepKind.notFound;
}

/// What is drawn: the table, not the result, while a table that was open
/// has not yet shown the shot that ended the game.
PoolStepKind poolStepToDraw(
  PoolStepKind step, {
  required bool tableOpen,
  required bool endingShown,
}) {
  if (step == PoolStepKind.result && tableOpen && !endingShown) {
    return PoolStepKind.play;
  }
  return step;
}

/// A member, the game active, and the shot the viewer's.
bool poolCanShoot(PoolReading reading) {
  final session = reading.session;
  if (session == null || !session.isActive) return false;
  if (!poolIsMember(session, reading.viewerId)) return false;
  return session.turnId == reading.viewerId;
}

/// The shots to replay: those above [seenShotNo], oldest first.
List<PoolShotRecord> poolUnseen(PoolSession session, int seenShotNo) => [
  for (final shot in session.shots)
    if (shot.shotNo > seenShotNo) shot,
];

/// Each player's group and balls, from the head, for [viewerId].
@immutable
class PoolSides {
  const PoolSides({
    required this.mine,
    required this.theirs,
    required this.myLeft,
    required this.theirLeft,
    required this.iAmOnEight,
    required this.theyAreOnEight,
  });

  /// Null on an open table (and before the break).
  final PoolGroup? mine;
  final PoolGroup? theirs;
  final List<int> myLeft;
  final List<int> theirLeft;
  final bool iAmOnEight;
  final bool theyAreOnEight;
}

PoolSides poolSidesOf(PoolSession session, String viewerId) {
  final mine = session.groupOf(viewerId);
  final theirs =
      mine == null
          ? null
          : (mine == PoolGroup.solids ? PoolGroup.stripes : PoolGroup.solids);
  final myLeft = mine == null ? const <int>[] : session.ballsLeft(mine);
  final theirLeft = theirs == null ? const <int>[] : session.ballsLeft(theirs);
  final groups = session.phase == 'groups';
  return PoolSides(
    mine: mine,
    theirs: theirs,
    myLeft: myLeft,
    theirLeft: theirLeft,
    iAmOnEight: groups && mine != null && myLeft.isEmpty,
    theyAreOnEight: groups && theirs != null && theirLeft.isEmpty,
  );
}

bool _anyOf(List<PoolBallAt> balls, PoolGroup group) =>
    balls.any((b) => poolGroupOf(b.id) == group);

/// The context of a `wrong_ball_first` in [shot], for its sentence: the
/// table was open, or the shooter was on the 8; null: their own group.
/// Groups never change once given, so the shooter's group is the head's.
PoolRefusal? poolWrongBallContext(PoolSession session, PoolShotRecord shot) {
  final group = session.groupOf(shot.userId);
  if (group == null) return PoolRefusal.eightOnOpenTable;
  if (!_anyOf(shot.ballsBefore, group)) return PoolRefusal.notTheEight;
  return null;
}

/// What a replayed (or just judged) shot says, line by line.
@immutable
class PoolShotLines {
  const PoolShotLines({
    required this.said,
    required this.foul,
    required this.foulCode,
    required this.consequence,
  });

  /// "Ama pocketed the 3 ball."
  final String said;

  /// The first foul's sentence, or null.
  final String? foul;

  /// The first foul's code (for Why?), or null.
  final String? foulCode;

  /// What follows; '' for nothing.
  final String consequence;
}

/// The lines for [shot] of [session], for [viewerId].
PoolShotLines poolShotLines(
  AppLocalizations l,
  PoolSession session,
  PoolShotRecord shot, {
  required String viewerId,
  String? partnerName,
}) {
  final v = shot.verdict;
  final mine = shot.userId == viewerId;
  final shooterGroup = session.groupOf(shot.userId);
  // The group before the shot: none when this shot gave it.
  final groupBefore = v.assigned != null ? null : shooterGroup;
  final code = v.fouls.isEmpty ? null : v.fouls.first;
  final next =
      v.turnPasses
          ? (poolIsMember(session, shot.userId)
              ? poolPartnerId(session, shot.userId)
              : '')
          : shot.userId;
  final nextGroup = session.groupOf(next);
  final nextOnEight =
      v.result == null &&
      nextGroup != null &&
      !_anyOf(shot.ballsAfter, nextGroup) &&
      (v.assigned != null || _anyOf(shot.ballsBefore, nextGroup));
  return PoolShotLines(
    said: PoolStrings.shotSaid(l, 
      v,
      mine: mine,
      name: partnerName,
      group: groupBefore,
      isBreak: shot.shotNo == 1,
    ),
    foul:
        code == null
            ? null
            : PoolStrings.foulSaid(l, 
              code,
              mine: mine,
              name: partnerName,
              wrongBall:
                  code == 'wrong_ball_first'
                      ? poolWrongBallContext(session, shot)
                      : null,
            ),
    foulCode: code,
    consequence: PoolStrings.consequence(l, 
      v,
      mine: mine,
      name: partnerName,
      nextOnEight: nextOnEight,
    ),
  );
}

const Set<String> _news = {
  'STALE_SHOT',
  'NOT_YOUR_TURN',
  'GAME_OVER',
  'SESSION_EXPIRED',
  'STATE_CHANGED',
  'RESIGN_INSTEAD',
};

/// The server says the game is not where the screen thinks it is: the
/// write counts as landed with no reply, and the game is read again.
bool poolRefusalIsNews(String code) => _news.contains(code);

/// The landing page's state for [standing]; [partnerName] names the
/// partner ("your partner" when null). As chessLandingState.
GameLandingState poolLandingState(
  PoolStanding standing, {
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
    switch (poolStepFor(open)) {
      case PoolStepKind.invitation:
        return opened(
          GameLandingStatus.invited,
          (l) => PoolStrings.captionInvited(l, partnerName),
        );
      case PoolStepKind.invitationSent:
        return opened(
          GameLandingStatus.waiting,
          PoolStrings.captionInvitationSent,
        );
      case PoolStepKind.play:
        return poolCanShoot(open)
            ? opened(GameLandingStatus.yourTurn, PoolStrings.yourShot)
            : opened(
              GameLandingStatus.waiting,
              (l) => PoolStrings.theirShot(l, partnerName),
            );
      // An open game that reads over (or is not this account's) is none.
      case PoolStepKind.notFound:
      case PoolStepKind.endedUnplayed:
      case PoolStepKind.ended:
      case PoolStepKind.result:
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
