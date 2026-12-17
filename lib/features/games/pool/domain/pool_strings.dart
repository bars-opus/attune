import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_cue_strip.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Which way a step control moves the cue ball in hand (Spec §10).
enum PoolNudge { left, right, up, down }

/// Every sentence Pool shows (Spec §8, §10), read from the language files.
/// Each takes the screen's `AppLocalizations` first. Full, connected
/// sentences that name the thing; the partner's first name when known,
/// "your partner" otherwise. A screen adds no sentence of its own: a
/// missing one is added here.
abstract final class PoolStrings {
  // ------------------------------------------------------------------
  // The server's refusals.
  // ------------------------------------------------------------------

  /// Every code `pool_error`, `pool-shot` and the RPCs send.
  static const List<String> serverCodes = [
    'UNAUTHORIZED',
    'NOT_FOUND',
    'FORBIDDEN',
    'RATE_LIMITED',
    'SESSION_EXPIRED',
    'GAME_OVER',
    'NOT_YOUR_TURN',
    'STALE_SHOT',
    'BAD_RECORDING',
    'STATE_CHANGED',
    'RESIGN_INSTEAD',
    'INVALID_INPUT',
    'INTERNAL_ERROR',
  ];

  /// The sentence for a refusal the server sent with [code]: always the
  /// app's own, never the server's text. Null for a code the app does not
  /// know.
  ///
  /// English on purpose: it is the message inside a [PoolApiError], which
  /// no screen shows (screens branch on the code and say their own words).
  static String? serverRefusal(String code) => switch (code) {
    'UNAUTHORIZED' => 'Please sign in to play games.',
    'NOT_FOUND' => 'This game could not be found.',
    'FORBIDDEN' => "You don't have access to this game.",
    'RATE_LIMITED' => 'Slow down a moment.',
    'SESSION_EXPIRED' => 'This game has ended. Start a new one.',
    'GAME_OVER' => 'This game has already finished.',
    'NOT_YOUR_TURN' => 'It is not your shot yet.',
    'STALE_SHOT' =>
      'The table has changed, so look at it again before you shoot.',
    'BAD_RECORDING' => 'That shot could not be checked, so it did not count.',
    'STATE_CHANGED' => 'This game has changed, so look at it again.',
    'RESIGN_INSTEAD' => 'This game has begun, so you can resign instead.',
    'INVALID_INPUT' || 'INTERNAL_ERROR' => somethingWentWrong,
    _ => null,
  };

  /// A refusal with no sentence of its own (the message inside a
  /// [PoolApiError]; English, never shown).
  static const String somethingWentWrong =
      'Something went wrong. Please try again.';

  // ------------------------------------------------------------------
  // Words.
  // ------------------------------------------------------------------

  static String _name(AppLocalizations l, String? name) =>
      GameText.partnerLabel(l, name);
  static String _startName(AppLocalizations l, String? name) =>
      GameText.partnerLabel(l, name, sentenceStart: true);

  /// [s] with its first letter in capitals, for a localized name that
  /// begins a sentence.
  static String _capital(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  /// "a", "a and b", "a, b and c", in the language's own words.
  static String _list(AppLocalizations l, List<String> items) =>
      GameText.joinList(l, items);

  /// 'solids' or 'stripes'.
  static String groupName(AppLocalizations l, PoolGroup group) =>
      switch (group) {
        PoolGroup.solids => l.games_pool_group_solids,
        PoolGroup.stripes => l.games_pool_group_stripes,
      };

  /// 'Solids' or 'Stripes', for the status row's mark.
  static String groupTitle(AppLocalizations l, PoolGroup group) =>
      switch (group) {
        PoolGroup.solids => l.games_pool_groupTitle_solids,
        PoolGroup.stripes => l.games_pool_groupTitle_stripes,
      };

  static PoolGroup _other(PoolGroup group) =>
      group == PoolGroup.solids ? PoolGroup.stripes : PoolGroup.solids;

  /// 'the cue ball', 'the 8 ball'.
  static String ballName(AppLocalizations l, int id) =>
      id == poolCue ? l.games_pool_ballCue : l.games_pool_ballNumbered(id);

  /// Spec §4.2's pockets, 0–5.
  static String pocketName(AppLocalizations l, int pocket) => switch (pocket) {
    0 => l.games_pool_pocket_bottomLeft,
    1 => l.games_pool_pocket_bottomRight,
    2 => l.games_pool_pocket_middleLeft,
    3 => l.games_pool_pocket_middleRight,
    4 => l.games_pool_pocket_topLeft,
    5 => l.games_pool_pocket_topRight,
    _ => l.games_pool_pocket_other,
  };

  // ------------------------------------------------------------------
  // The game.
  // ------------------------------------------------------------------

  static String title(AppLocalizations l) => l.games_platform_name_pool;

  /// The hub's shelf Pool sits on.
  static String collection(AppLocalizations l) =>
      l.games_platform_collection_arcade;
  static String tagline(AppLocalizations l) => l.games_platform_tagline_pool;

  // Whose shot (Spec §8.1).
  static String yourShot(AppLocalizations l) => l.games_pool_yourShot;
  static String theirShot(AppLocalizations l, String? name) =>
      l.games_pool_theirShot(_name(l, name));

  /// The status sentence: whose shot it is.
  static String status(AppLocalizations l, {required bool mine, String? name}) =>
      mine ? yourShot(l) : theirShot(l, name);

  // ------------------------------------------------------------------
  // Before the shot (Spec §8.2).
  // ------------------------------------------------------------------

  static String placeCueBall(AppLocalizations l) => l.games_pool_placeCueBall;
  static String placeForBreak(AppLocalizations l) =>
      l.games_pool_placeForBreak;

  /// Why the cue ball in hand will not go down where it is held
  /// (`PoolTable.placementProblem`).
  static String placementSaid(AppLocalizations l, String problem) =>
      switch (problem) {
        'off' => l.games_pool_placementOff,
        'pocket' => l.games_pool_placementPocket,
        'ball' => l.games_pool_placementBall,
        'head' => l.games_pool_placementHead,
        _ => l.games_pool_placementOther,
      };

  static String callThePocket(AppLocalizations l) =>
      l.games_pool_callThePocket;
  static String calledPocket(AppLocalizations l, int pocket) =>
      l.games_pool_calledPocket(pocketName(l, pocket));

  /// Why the first ball on the aim line may not be hit (the crossed ghost
  /// ball), the same words as the foul it would be.
  static String refusal(AppLocalizations l, PoolRefusal refusal) =>
      switch (refusal) {
        PoolRefusal.eightOnOpenTable => l.games_pool_refusalEightOnOpenTable,
        PoolRefusal.notMyGroup => l.games_pool_refusalNotMyGroup,
        PoolRefusal.notTheEight => l.games_pool_refusalNotTheEight,
      };

  /// [refusal] by the name `poolFirstBallProblem` returns.
  static String refusalNamed(AppLocalizations l, String name) =>
      refusal(l, PoolRefusal.values.byName(name));

  /// Aim at…: a ball lies between the cue ball and the one chosen.
  static String inTheWay(AppLocalizations l, int ball) =>
      ball == poolCue
          ? l.games_pool_inTheWayCue
          : l.games_pool_inTheWayNumbered(ball);
  static String cutTooThin(AppLocalizations l) => l.games_pool_cutTooThin;

  // ------------------------------------------------------------------
  // After a shot (Spec §8.3, §8.4).
  // ------------------------------------------------------------------

  /// What a shot did, in one sentence (two when it pocketed the other
  /// player's balls). [mine]: the viewer took it. [group]: the shooter's
  /// group before the shot, null on an open table. [isBreak]: shot 1.
  static String shotSaid(
    AppLocalizations l,
    PoolVerdict v, {
    required bool mine,
    String? name,
    PoolGroup? group,
    bool isBreak = false,
  }) {
    final who = mine ? l.games_pool_you : _startName(l, name);
    final balls = v.pocketedBalls;
    final names = [for (final b in balls) ballName(l, b)];
    final String said;
    if (balls.isEmpty) {
      said =
          isBreak
              ? l.games_pool_shotBreakNone(who)
              : l.games_pool_shotMissed(who);
    } else if (isBreak) {
      said = l.games_pool_shotBrokePocketed(who, _list(l, names));
    } else {
      said = l.games_pool_shotPocketed(who, _list(l, names));
    }
    if (group == null) return said;
    final others = [
      for (final b in balls)
        if (poolGroupOf(b) == _other(group)) ballName(l, b),
    ];
    if (others.isEmpty) return said;
    final listed = _capital(_list(l, others));
    final one = others.length == 1;
    final String owned;
    if (mine) {
      final whose = _name(l, name);
      owned =
          one
              ? l.games_pool_shotOtherOneMine(listed, whose)
              : l.games_pool_shotOtherManyMine(listed, whose);
    } else {
      owned =
          one
              ? l.games_pool_shotOtherOneYours(listed)
              : l.games_pool_shotOtherManyYours(listed);
    }
    return '$said $owned';
  }

  /// The referee's foul codes (Spec §5), in the order rules.ts lists them.
  static const List<String> foulCodes = [
    'no_contact',
    'wrong_ball_first',
    'no_rail',
    'scratch',
    'soft_break',
  ];

  /// The foul's sentence (Spec §8.4). [mine]: the viewer's own foul; the
  /// partner's is said with their name. [wrongBall] is the context of
  /// `wrong_ball_first`: the table open, the shooter on the 8, or (null)
  /// their own group.
  static String foulSaid(
    AppLocalizations l,
    String code, {
    required bool mine,
    String? name,
    PoolRefusal? wrongBall,
  }) => switch (code) {
    'no_contact' => l.games_pool_foulNoContact,
    'wrong_ball_first' => switch (wrongBall) {
      PoolRefusal.eightOnOpenTable => refusal(l, PoolRefusal.eightOnOpenTable),
      PoolRefusal.notTheEight =>
        mine
            ? refusal(l, PoolRefusal.notTheEight)
            : l.games_pool_foulWrongEightTheirs(_startName(l, name)),
      PoolRefusal.notMyGroup || null =>
        mine
            ? refusal(l, PoolRefusal.notMyGroup)
            : l.games_pool_foulWrongGroupTheirs(_name(l, name)),
    },
    'no_rail' => l.games_pool_foulNoRail,
    'scratch' => l.games_pool_foulScratch,
    'soft_break' => l.games_pool_foulSoftBreak,
    _ => l.games_pool_foulOther,
  };

  /// What follows from a shot, after its sentence and its foul: the 8 put
  /// back, the groups, ball in hand, a run, the next player on the 8. ''
  /// when nothing follows, and for a shot that ended the game (the result
  /// says it).
  static String consequence(
    AppLocalizations l,
    PoolVerdict v, {
    required bool mine,
    String? name,
    bool nextOnEight = false,
  }) {
    if (v.result != null) return '';
    final parts = <String>[];
    if (v.eightSpotted) {
      parts.add(l.games_pool_eightSpotted);
    }
    final assigned = v.assigned;
    if (assigned != null) {
      final mineGroup = mine ? assigned : _other(assigned);
      final theirs = _other(mineGroup);
      parts.add(
        mine
            ? l.games_pool_assignedMine(
              groupName(l, mineGroup),
              _name(l, name),
              groupName(l, theirs),
            )
            : l.games_pool_assignedTheirs(
              _startName(l, name),
              groupName(l, theirs),
              groupName(l, mineGroup),
            ),
      );
    }
    if (v.isFoul) {
      parts.add(
        mine
            ? l.games_pool_ballInHandTheirs(_startName(l, name))
            : l.games_pool_ballInHandYours,
      );
    } else if (!v.turnPasses) {
      parts.add(
        mine
            ? l.games_pool_goAgainMine
            : l.games_pool_goAgainTheirs(_startName(l, name)),
      );
    }
    if (nextOnEight) {
      final nextIsMe = mine != v.turnPasses;
      parts.add(
        nextIsMe
            ? l.games_pool_onEightMine
            : l.games_pool_onEightTheirs(_startName(l, name)),
      );
    }
    return parts.join(' ');
  }

  /// Over a replay: "This is Ama's second shot of three." ([index] counts
  /// from 1. The numbers go to the ARB as digits; its select cases say
  /// them in words.)
  static String replayCount(
    AppLocalizations l, {
    required bool mine,
    String? name,
    required int index,
    required int total,
  }) {
    if (total <= 1) {
      return mine
          ? l.games_pool_replaySingleMine
          : l.games_pool_replaySingleTheirs(_name(l, name));
    }
    return mine
        ? l.games_pool_replayOrdinalMine('$index', '$total')
        : l.games_pool_replayOrdinalTheirs(
          _name(l, name),
          '$index',
          '$total',
        );
  }

  static String skip(AppLocalizations l) => GameText.skip(l);
  static String skipLabel(AppLocalizations l) => l.games_pool_skipLabel;
  static String why(AppLocalizations l) => l.games_pool_why;
  static String whyLabel(AppLocalizations l) => l.games_pool_whyLabel;

  // ------------------------------------------------------------------
  // The table, for a screen reader (Spec §10).
  // ------------------------------------------------------------------

  /// The table's one node: whose shot, the groups in words, the balls
  /// left. [me] is the viewer; [name] the partner's.
  static String tableSaid(
    AppLocalizations l,
    PoolSession s,
    String me, {
    String? name,
  }) {
    final parts = <String>[];
    final mineToShoot = s.isActive && s.isMyTurn(me);
    if (s.isInvited) {
      parts.add(l.games_pool_tableNotStarted);
    } else if (!s.isActive) {
      parts.add(l.games_pool_tableOver);
    } else if (mineToShoot) {
      parts.add(
        s.ballInHand ? l.games_pool_tableYourShotInHand : yourShot(l),
      );
    } else {
      parts.add(theirShot(l, name));
    }

    final mine = s.groupOf(me);
    final objectBalls = s.balls.where((b) => b.id != poolCue).length;
    if (s.phase == 'break') {
      parts.add(l.games_pool_tableBreak('$objectBalls'));
    } else if (mine == null) {
      parts.add(l.games_pool_tableOpen('$objectBalls'));
    } else {
      final theirs = _other(mine);
      parts.add(
        l.games_pool_assignedMine(
          groupName(l, mine),
          _name(l, name),
          groupName(l, theirs),
        ),
      );
      final myLeft = s.ballsLeft(mine);
      if (myLeft.isEmpty) {
        parts.add(l.games_pool_tableNoneLeft);
      } else {
        parts.add(
          l.games_pool_tableMyLeft(
            '${myLeft.length}',
            _list(l, [for (final b in myLeft) '$b']),
          ),
        );
      }
      final theirLeft = s.ballsLeft(theirs).length;
      parts.add(
        theirLeft == 0
            ? l.games_pool_tableTheirNone(_startName(l, name))
            : l.games_pool_tableTheirLeft(_startName(l, name), '$theirLeft'),
      );
    }
    return parts.join(' ');
  }

  // ------------------------------------------------------------------
  // The result (Spec §8.5).
  // ------------------------------------------------------------------

  /// Every `pool_result_reason` (20270113100900).
  static const List<String> resultReasons = [
    'eight_ball',
    'eight_early',
    'eight_wrong_pocket',
    'eight_foul',
    'resignation',
    'shot_limit',
  ];

  /// Who won and how, for the viewer. [won] is ignored for a draw.
  static String resultSaid(
    AppLocalizations l,
    String? reason, {
    required bool won,
    String? name,
  }) {
    final them = _startName(l, name);
    final mid = _name(l, name);
    return switch (reason) {
      'eight_ball' =>
        won
            ? l.games_pool_resultEightBallWon
            : l.games_pool_resultEightBallLost(them, mid),
      'eight_early' =>
        won
            ? l.games_pool_resultEightEarlyWon(them)
            : l.games_pool_resultEightEarlyLost(mid),
      'eight_wrong_pocket' =>
        won
            ? l.games_pool_resultWrongPocketWon(them)
            : l.games_pool_resultWrongPocketLost(mid),
      'eight_foul' =>
        won
            ? l.games_pool_resultEightFoulWon(them)
            : l.games_pool_resultEightFoulLost(mid),
      'resignation' =>
        won
            ? l.games_pool_resultResignedWon(them)
            : l.games_pool_resultResignedLost(mid),
      'shot_limit' => l.games_pool_resultShotLimit,
      _ => won ? l.games_pool_resultWonOther : l.games_pool_resultLostOther(them),
    };
  }

  /// The word spelled in tiles on the result.
  static String resultWord(AppLocalizations l, String? reason) =>
      switch (reason) {
        'eight_ball' => l.games_pool_resultWordEightBall,
        'eight_early' => l.games_pool_resultWordTooEarly,
        'eight_wrong_pocket' => l.games_pool_resultWordWrongPocket,
        'eight_foul' => l.games_pool_resultWordFoul,
        'resignation' => l.games_pool_resultWordResigned,
        'shot_limit' => l.games_pool_resultWordDraw,
        _ => l.games_pool_resultWordOver,
      };

  /// Under the final table.
  static String shotsPlayed(AppLocalizations l, int shots) =>
      l.games_pool_shotsPlayed(shots);

  // A game that ended without a result.
  static String notFoundTitle(AppLocalizations l) =>
      l.games_pool_notFoundTitle;
  static String endedUnplayedTitle(AppLocalizations l) =>
      l.games_pool_endedUnplayedTitle;
  static String endedUnplayedBody(AppLocalizations l) =>
      l.games_pool_endedUnplayedBody;
  static String endedTitle(AppLocalizations l) => l.games_pool_endedTitle;

  /// [lapsed]: nobody shot for 14 days (abandon reason inactivity).
  static String endedBody(
    AppLocalizations l,
    int shots,
    String? name, {
    bool lapsed = false,
  }) =>
      lapsed
          ? l.games_pool_endedBodyLapsed(shots)
          : l.games_pool_endedBody(shots);

  // ------------------------------------------------------------------
  // The landing page, the chat card, Past games.
  // ------------------------------------------------------------------

  static String captionInvited(AppLocalizations l, String? name) =>
      l.games_pool_captionInvited(_startName(l, name));
  static String captionInvitationSent(AppLocalizations l) =>
      l.games_pool_captionInvitationSent;
  static String seeLastGame(AppLocalizations l) => l.games_pool_seeLastGame;
  static String pastGames(AppLocalizations l) => l.games_pool_pastGames;
  static String tooManyGames(AppLocalizations l) => l.games_pool_tooManyGames;
  static String cardDraw(AppLocalizations l) => l.games_pool_cardDraw;
  static String pastGamesEmpty(AppLocalizations l) =>
      l.games_pool_pastGamesEmpty;
  static String pastGamesFailed(AppLocalizations l) =>
      l.games_pool_pastGamesFailed;

  /// How a finished game ended, for the viewer: a row's label. [youWon]
  /// null: a draw.
  static String pastGameLine(
    AppLocalizations l, {
    required bool? youWon,
    String? reason,
    String? name,
  }) {
    final them = _startName(l, name);
    final mid = _name(l, name);
    if (youWon == null) return l.games_pool_pastDraw;
    return switch (reason) {
      'eight_ball' =>
        youWon
            ? l.games_pool_pastEightBallWon
            : l.games_pool_pastEightBallLost(them),
      'eight_early' =>
        youWon
            ? l.games_pool_pastEightEarlyWon(them)
            : l.games_pool_pastEightEarlyLost(mid),
      'eight_wrong_pocket' =>
        youWon
            ? l.games_pool_pastWrongPocketWon(them)
            : l.games_pool_pastWrongPocketLost(mid),
      'eight_foul' =>
        youWon
            ? l.games_pool_pastEightFoulWon(them)
            : l.games_pool_pastEightFoulLost(mid),
      'resignation' =>
        youWon
            ? l.games_pool_pastResignedThem(them)
            : l.games_pool_pastResignedYou,
      _ => youWon ? l.games_pool_pastWonYou : l.games_pool_pastWonThem(them),
    };
  }

  /// A Past games row, for a screen reader.
  static String pastGameLabel(AppLocalizations l, String date, String line) =>
      l.games_pool_pastGameLabel(date, line);

  // ------------------------------------------------------------------
  // Sending.
  // ------------------------------------------------------------------

  static String shotNotSent(AppLocalizations l) => l.games_pool_shotNotSent;
  static String sendAgain(AppLocalizations l) => l.games_pool_sendAgain;
  static String shotNotChecked(AppLocalizations l) =>
      l.games_pool_shotNotChecked;

  // ------------------------------------------------------------------
  // The invitation (Spec §8.5).
  // ------------------------------------------------------------------

  static String inviteHeading(AppLocalizations l, String? name) =>
      l.games_pool_inviteHeading(_startName(l, name));
  static String inviteSentHeading(AppLocalizations l, String? name) =>
      l.games_pool_inviteSentHeading(_name(l, name));
  static String inviteYouBreak(AppLocalizations l) =>
      l.games_pool_inviteYouBreak;
  static String inviteTheyBreak(AppLocalizations l, String? name) =>
      l.games_pool_inviteTheyBreak(_startName(l, name));
  static String inviteNoClock(AppLocalizations l) => l.games_pool_inviteNoClock;
  static String inviteNote(AppLocalizations l) => l.games_pool_inviteNote;
  static String inviteWaitingForYou(AppLocalizations l) =>
      l.games_pool_inviteWaitingForYou;
  static String join(AppLocalizations l) => GameText.join(l);
  static String notNow(AppLocalizations l) => l.games_pool_notNow;
  static String cancelInvitation(AppLocalizations l) =>
      l.games_pool_cancelInvitation;
  static String joinFailed(AppLocalizations l) => l.games_pool_joinFailed;

  // ------------------------------------------------------------------
  // Leaving (Spec §6): End game before two shots, Resign after.
  // ------------------------------------------------------------------

  static String endGame(AppLocalizations l) => l.games_pool_endGame;
  static String endGameTitle(AppLocalizations l) => l.games_pool_endGameTitle;
  static String endGameBody(AppLocalizations l) => l.games_pool_endGameBody;
  static String resign(AppLocalizations l) => l.games_pool_resign;
  static String resignTitle(AppLocalizations l) => l.games_pool_resignTitle;
  static String resignBody(AppLocalizations l, String? name) =>
      l.games_pool_resignBody(_name(l, name));
  static String keepPlaying(AppLocalizations l) => l.games_pool_keepPlaying;
  static String leaveFailed(AppLocalizations l) => l.games_pool_leaveFailed;

  // ------------------------------------------------------------------
  // How to play, and the rules sheet (Spec §8.5).
  // ------------------------------------------------------------------

  /// The rules sheet's title.
  static String rulesTitle(AppLocalizations l) => l.games_pool_rulesTitle;

  static List<String> howToPlay(AppLocalizations l) => [
    l.games_pool_howToPlay1,
    l.games_pool_howToPlay2,
    l.games_pool_howToPlay3,
    l.games_pool_howToPlay4,
    l.games_pool_howToPlay5,
  ];

  /// The ids of [rules], in order.
  static const List<String> ruleIds = [
    'break',
    'open',
    'groups',
    'legal',
    'fouls',
    'in_hand',
    'eight',
    'end',
  ];

  /// The rules in eight entries; [ruleFor] finds the one a foul opens at.
  static List<({String id, String title, String body})> rules(
    AppLocalizations l,
  ) => [
    (
      id: 'break',
      title: l.games_pool_ruleBreakTitle,
      body: l.games_pool_ruleBreakBody,
    ),
    (
      id: 'open',
      title: l.games_pool_ruleOpenTitle,
      body: l.games_pool_ruleOpenBody,
    ),
    (
      id: 'groups',
      title: l.games_pool_ruleGroupsTitle,
      body: l.games_pool_ruleGroupsBody,
    ),
    (
      id: 'legal',
      title: l.games_pool_ruleLegalTitle,
      body: l.games_pool_ruleLegalBody,
    ),
    (
      id: 'fouls',
      title: l.games_pool_ruleFoulsTitle,
      body: l.games_pool_ruleFoulsBody,
    ),
    (
      id: 'in_hand',
      title: l.games_pool_ruleInHandTitle,
      body: l.games_pool_ruleInHandBody,
    ),
    (
      id: 'eight',
      title: l.games_pool_ruleEightTitle,
      body: l.games_pool_ruleEightBody,
    ),
    (
      id: 'end',
      title: l.games_pool_ruleEndTitle,
      body: l.games_pool_ruleEndBody,
    ),
  ];

  /// The rule Why? opens at for a foul code, or for 'eight'.
  static String ruleFor(String code) => switch (code) {
    'soft_break' => 'break',
    'wrong_ball_first' || 'no_rail' => 'legal',
    'eight' => 'eight',
    'scratch' => 'in_hand',
    _ => 'fouls',
  };

  // ------------------------------------------------------------------
  // The coach (Spec §8.5).
  // ------------------------------------------------------------------

  static String coachTable(
    AppLocalizations l, {
    required bool mine,
    String? name,
  }) =>
      mine
          ? l.games_pool_coachTableMine
          : l.games_pool_coachTableTheirs(_name(l, name));
  static String coachAim(AppLocalizations l) => l.games_pool_coachAim;
  static String coachPull(AppLocalizations l) => l.games_pool_coachPull;
  static String coachSpin(AppLocalizations l) => l.games_pool_coachSpin;
  static String coachBalls(AppLocalizations l) => l.games_pool_coachBalls;
  static String firstOnEight(AppLocalizations l) => l.games_pool_firstOnEight;

  // ------------------------------------------------------------------
  // Settings (Spec §8.5, §10).
  // ------------------------------------------------------------------

  static String aimLine(AppLocalizations l) => l.games_pool_aimLine;
  static String aimLineBody(AppLocalizations l) => l.games_pool_aimLineBody;
  static String stepControls(AppLocalizations l) => l.games_pool_stepControls;
  static String stepControlsBody(AppLocalizations l) =>
      l.games_pool_stepControlsBody;

  // ------------------------------------------------------------------
  // The controls, and the step controls (Spec §8.2, §10).
  // ------------------------------------------------------------------

  static String cueLabel(AppLocalizations l) => l.games_pool_cueLabel;
  static String rulerLabel(AppLocalizations l) => l.games_pool_rulerLabel;
  static String spinButton(AppLocalizations l) => l.games_pool_spinButton;
  static String spinTitle(AppLocalizations l) => l.games_pool_spinTitle;
  static String spinCentre(AppLocalizations l) => l.games_pool_spinCentre;

  /// The control band's spoken names (Task 11's PoolControlWords).
  static PoolControlWords controls(AppLocalizations l) => PoolControlWords(
    cue: cueLabel(l),
    ruler: rulerLabel(l),
    spin: l.games_pool_spinOnCueBall,
    spinTitle: spinTitle(l),
    spinPad: l.games_pool_spinPad,
    centre: spinCentre(l),
    cueBallInHand: l.games_pool_cueBallInHand,
  );

  /// Where the cue will strike, for the spin button's label. [a] right and
  /// [b] up, in thousandths of the radius; under 100 counts as the middle.
  static String spinSaid(AppLocalizations l, int a, int b) {
    final high = b >= 100;
    final low = b <= -100;
    final right = a >= 100;
    final left = a <= -100;
    if (high) {
      if (right) return l.games_pool_spinSaidHighRight;
      if (left) return l.games_pool_spinSaidHighLeft;
      return l.games_pool_spinSaidHigh;
    }
    if (low) {
      if (right) return l.games_pool_spinSaidLowRight;
      if (left) return l.games_pool_spinSaidLowLeft;
      return l.games_pool_spinSaidLow;
    }
    if (right) return l.games_pool_spinSaidRight;
    if (left) return l.games_pool_spinSaidLeft;
    return l.games_pool_spinSaidMiddle;
  }

  static String aimAt(AppLocalizations l) => l.games_pool_aimAt;
  static String aimAtTitle(AppLocalizations l) => l.games_pool_aimAtTitle;
  static String aimAtBall(AppLocalizations l, int ball) =>
      l.games_pool_aimAtBall(ballName(l, ball));
  static String aimAtPocketTitle(AppLocalizations l, int ball) =>
      l.games_pool_aimAtPocketTitle(ballName(l, ball));
  static String aimAtPocket(AppLocalizations l, int pocket) =>
      l.games_pool_aimAtPocket(pocketName(l, pocket));

  /// Turns the aim by [degrees] (1 or 0.1).
  static String nudge(
    AppLocalizations l,
    double degrees, {
    required bool left,
  }) {
    final whole = degrees == degrees.roundToDouble();
    if (whole) {
      return left
          ? l.games_pool_nudgeLeftDegree
          : l.games_pool_nudgeRightDegree;
    }
    return left ? l.games_pool_nudgeLeftTenth : l.games_pool_nudgeRightTenth;
  }

  /// Power 150, 300, 475, 700 and 1000 (Task 29).
  static List<String> powerNames(AppLocalizations l) => [
    l.games_pool_power_softTouch,
    l.games_pool_power_gentle,
    l.games_pool_power_medium,
    l.games_pool_power_firm,
    l.games_pool_power_break,
  ];

  /// Spin's nine positions, top row first.
  static List<String> spinPositions(AppLocalizations l) => [
    l.games_pool_spinPos_highLeft,
    l.games_pool_spinPos_high,
    l.games_pool_spinPos_highRight,
    l.games_pool_spinPos_left,
    l.games_pool_spinPos_centre,
    l.games_pool_spinPos_right,
    l.games_pool_spinPos_lowLeft,
    l.games_pool_spinPos_low,
    l.games_pool_spinPos_lowRight,
  ];

  static String shoot(AppLocalizations l) => l.games_pool_shoot;
  static String callPocketLabel(AppLocalizations l, int pocket) =>
      l.games_pool_callPocketLabel(pocketName(l, pocket));
  static String placeHeadSpot(AppLocalizations l) =>
      l.games_pool_placeHeadSpot;
  static String placeCentre(AppLocalizations l) => l.games_pool_placeCentre;
  static String placeFootSpot(AppLocalizations l) =>
      l.games_pool_placeFootSpot;
  static String moveCueBall(AppLocalizations l, PoolNudge direction) =>
      switch (direction) {
        PoolNudge.left => l.games_pool_moveCueLeft,
        PoolNudge.right => l.games_pool_moveCueRight,
        PoolNudge.up => l.games_pool_moveCueUp,
        PoolNudge.down => l.games_pool_moveCueDown,
      };

  /// The step controls' spoken name for the power at [index] of
  /// [powerNames].
  static String stepPower(AppLocalizations l, int index) => switch (index) {
    0 => l.games_pool_stepPowerSoftTouch,
    1 => l.games_pool_stepPowerGentle,
    2 => l.games_pool_stepPowerMedium,
    3 => l.games_pool_stepPowerFirm,
    _ => l.games_pool_stepPowerBreak,
  };
  static String stepCall(AppLocalizations l) => l.games_pool_stepCall;
  static String stepPlace(AppLocalizations l) => l.games_pool_stepPlace;
  static String stepPowerTitle(AppLocalizations l) =>
      l.games_pool_stepPowerTitle;
  static String stepCallTitle(AppLocalizations l) => l.games_pool_stepCallTitle;
  static String stepPlaceTitle(AppLocalizations l) =>
      l.games_pool_stepPlaceTitle;
  static String stepCallShort(AppLocalizations l) => l.games_pool_stepCallShort;
  static String stepPlaceShort(AppLocalizations l) =>
      l.games_pool_stepPlaceShort;
}
