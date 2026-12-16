import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/pool/domain/pool_aim.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_cue_strip.dart';

/// Which way a step control moves the cue ball in hand (Spec §10).
enum PoolNudge { left, right, up, down }

/// Every sentence Pool shows (Spec §8, §10). Full, connected sentences that
/// name the thing; the partner's first name when known, "your partner"
/// otherwise. A screen adds no sentence of its own: a missing one is added
/// here.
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

  /// A refusal with no sentence of its own.
  static const String somethingWentWrong =
      'Something went wrong. Please try again.';

  // ------------------------------------------------------------------
  // Words.
  // ------------------------------------------------------------------

  static String _name(String? name) => GameStrings.partnerLabel(name);
  static String _startName(String? name) =>
      GameStrings.partnerLabel(name, sentenceStart: true);
  static String _whose(String? name) => "${_name(name)}'s";

  static const List<String> _counts = [
    'none',
    'one',
    'two',
    'three',
    'four',
    'five',
    'six',
    'seven',
    'eight',
    'nine',
    'ten',
    'eleven',
    'twelve',
    'thirteen',
    'fourteen',
    'fifteen',
  ];
  static const List<String> _ordinals = [
    'zeroth',
    'first',
    'second',
    'third',
    'fourth',
    'fifth',
    'sixth',
    'seventh',
    'eighth',
    'ninth',
    'tenth',
    'eleventh',
    'twelfth',
  ];

  static String _count(int n) =>
      n >= 0 && n < _counts.length ? _counts[n] : '$n';
  static String _ordinal(int n) =>
      n >= 0 && n < _ordinals.length ? _ordinals[n] : '${n}th';
  static String _capital(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  /// "a", "a and b", "a, b and c".
  static String _list(List<String> items) {
    if (items.length <= 1) return items.join();
    return '${items.sublist(0, items.length - 1).join(', ')} and '
        '${items.last}';
  }

  /// 'solids' or 'stripes'.
  static String groupName(PoolGroup group) => switch (group) {
    PoolGroup.solids => 'solids',
    PoolGroup.stripes => 'stripes',
  };

  /// 'Solids' or 'Stripes', for the status row's mark.
  static String groupTitle(PoolGroup group) => _capital(groupName(group));

  static PoolGroup _other(PoolGroup group) =>
      group == PoolGroup.solids ? PoolGroup.stripes : PoolGroup.solids;

  /// 'the cue ball', 'the 8 ball'.
  static String ballName(int id) =>
      id == poolCue ? 'the cue ball' : 'the $id ball';

  /// Spec §4.2's pockets, 0–5.
  static String pocketName(int pocket) => switch (pocket) {
    0 => 'the bottom left pocket',
    1 => 'the bottom right pocket',
    2 => 'the middle left pocket',
    3 => 'the middle right pocket',
    4 => 'the top left pocket',
    5 => 'the top right pocket',
    _ => 'a pocket',
  };

  // ------------------------------------------------------------------
  // The game.
  // ------------------------------------------------------------------

  static const String title = 'Pool';

  /// The hub's shelf Pool sits on.
  static const String collection = 'Arcade';
  static const String tagline = '8-ball, one shot at a time';

  // Whose shot (Spec §8.1).
  static const String yourShot = "It's your shot.";
  static String theirShot(String? name) => "It's ${_whose(name)} shot.";

  /// The status sentence: whose shot it is.
  static String status({required bool mine, String? name}) =>
      mine ? yourShot : theirShot(name);

  // ------------------------------------------------------------------
  // Before the shot (Spec §8.2).
  // ------------------------------------------------------------------

  static const String placeCueBall =
      'You have the cue ball in hand, so place it anywhere on the table.';
  static const String placeForBreak =
      'Place the cue ball behind the line, then take the break.';

  /// Why the cue ball in hand will not go down where it is held
  /// (`PoolTable.placementProblem`).
  static String placementSaid(String problem) => switch (problem) {
    'off' => 'The cue ball has to go on the table, inside the cushions.',
    'pocket' => 'The cue ball cannot go down in a pocket.',
    'ball' => 'The cue ball cannot go down on top of another ball.',
    'head' => 'On the break, the cue ball has to go behind the line.',
    _ => 'The cue ball cannot go down there.',
  };

  static const String callThePocket =
      'You are on the 8 ball, so tap the pocket you will put it in before '
      'you shoot.';
  static String calledPocket(int pocket) =>
      'You called ${pocketName(pocket)} for the 8 ball.';

  /// Why the first ball on the aim line may not be hit (the crossed ghost
  /// ball), the same words as the foul it would be.
  static String refusal(PoolRefusal refusal) => switch (refusal) {
    PoolRefusal.eightOnOpenTable =>
      'While the table is open, the cue ball may not touch the 8 ball first.',
    PoolRefusal.notMyGroup =>
      'The cue ball has to touch one of your own balls first.',
    PoolRefusal.notTheEight =>
      'You are on the 8 ball, so the cue ball has to touch it first.',
  };

  /// [refusal] by the name `poolFirstBallProblem` returns.
  static String refusalNamed(String name) =>
      refusal(PoolRefusal.values.byName(name));

  /// Aim at…: a ball lies between the cue ball and the one chosen.
  static String inTheWay(int ball) =>
      '${_capital(ballName(ball))} is in the way.';
  static const String cutTooThin =
      'That cut is too thin to make from where the cue ball is.';

  // ------------------------------------------------------------------
  // After a shot (Spec §8.3, §8.4).
  // ------------------------------------------------------------------

  /// What a shot did, in one sentence (two when it pocketed the other
  /// player's balls). [mine]: the viewer took it. [group]: the shooter's
  /// group before the shot, null on an open table. [isBreak]: shot 1.
  static String shotSaid(
    PoolVerdict v, {
    required bool mine,
    String? name,
    PoolGroup? group,
    bool isBreak = false,
  }) {
    final who = mine ? 'You' : _startName(name);
    final balls = v.pocketedBalls;
    final names = [for (final b in balls) ballName(b)];
    final String said;
    if (balls.isEmpty) {
      said =
          isBreak
              ? '$who broke, and no ball went into a pocket.'
              : '$who missed.';
    } else if (isBreak) {
      said = '$who broke and pocketed ${_list(names)}.';
    } else {
      said = '$who pocketed ${_list(names)}.';
    }
    if (group == null) return said;
    final others = [
      for (final b in balls)
        if (poolGroupOf(b) == _other(group)) ballName(b),
    ];
    if (others.isEmpty) return said;
    final owner = mine ? _whose(name) : 'yours';
    final verb = others.length == 1 ? 'is' : 'are';
    return '$said ${_capital(_list(others))} $verb $owner.';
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
    String code, {
    required bool mine,
    String? name,
    PoolRefusal? wrongBall,
  }) => switch (code) {
    'no_contact' => 'The cue ball did not touch any ball.',
    'wrong_ball_first' => switch (wrongBall) {
      PoolRefusal.eightOnOpenTable => refusal(PoolRefusal.eightOnOpenTable),
      PoolRefusal.notTheEight =>
        mine
            ? refusal(PoolRefusal.notTheEight)
            : '${_startName(name)} is on the 8 ball, so the cue ball has to '
                'touch it first.',
      PoolRefusal.notMyGroup || null =>
        mine
            ? refusal(PoolRefusal.notMyGroup)
            : 'The cue ball has to touch one of ${_whose(name)} own balls '
                'first.',
    },
    'no_rail' =>
      'After the cue ball touched a ball, no ball went into a pocket or '
          'reached a cushion.',
    'scratch' => 'The cue ball went into a pocket.',
    'soft_break' =>
      'On the break, a ball has to go into a pocket or four balls have to '
          'reach a cushion.',
    _ => 'That shot was a foul.',
  };

  /// What follows from a shot, after its sentence and its foul: the 8 put
  /// back, the groups, ball in hand, a run, the next player on the 8. ''
  /// when nothing follows, and for a shot that ended the game (the result
  /// says it).
  static String consequence(
    PoolVerdict v, {
    required bool mine,
    String? name,
    bool nextOnEight = false,
  }) {
    if (v.result != null) return '';
    final parts = <String>[];
    if (v.eightSpotted) {
      parts.add('The 8 ball went in on the break, so it is back on its spot.');
    }
    final assigned = v.assigned;
    if (assigned != null) {
      final mineGroup = mine ? assigned : _other(assigned);
      final theirs = _other(mineGroup);
      parts.add(
        mine
            ? 'You are ${groupName(mineGroup)}, and ${_name(name)} is '
                '${groupName(theirs)}.'
            : '${_startName(name)} is ${groupName(theirs)}, and you are '
                '${groupName(mineGroup)}.',
      );
    }
    if (v.isFoul) {
      parts.add(
        mine
            ? '${_startName(name)} has the cue ball in hand, so they can '
                'place it anywhere.'
            : 'You have the cue ball in hand, so you can place it anywhere.',
      );
    } else if (!v.turnPasses) {
      parts.add(mine ? 'You go again.' : '${_startName(name)} goes again.');
    }
    if (nextOnEight) {
      final nextIsMe = mine != v.turnPasses;
      parts.add(
        nextIsMe
            ? 'You are on the 8 ball now.'
            : '${_startName(name)} is on the 8 ball now.',
      );
    }
    return parts.join(' ');
  }

  /// Over a replay: "This is Ama's second shot of three." ([index] counts
  /// from 1.)
  static String replayCount({
    required bool mine,
    String? name,
    required int index,
    required int total,
  }) {
    final whose = mine ? 'your' : _whose(name);
    if (total <= 1) return 'This is $whose shot.';
    return 'This is $whose ${_ordinal(index)} shot of ${_count(total)}.';
  }

  static const String skip = 'Skip';
  static const String skipLabel = 'Skip to the table as it is now';
  static const String why = 'Why?';
  static const String whyLabel = 'Why was that a foul?';

  // ------------------------------------------------------------------
  // The table, for a screen reader (Spec §10).
  // ------------------------------------------------------------------

  /// The table's one node: whose shot, the groups in words, the balls
  /// left. [me] is the viewer; [name] the partner's.
  static String tableSaid(PoolSession s, String me, {String? name}) {
    final parts = <String>[];
    final mineToShoot = s.isActive && s.isMyTurn(me);
    if (s.isInvited) {
      parts.add('The game has not started yet.');
    } else if (!s.isActive) {
      parts.add('The game is over.');
    } else if (mineToShoot) {
      parts.add(
        s.ballInHand
            ? "It's your shot, and you have the cue ball in hand."
            : yourShot,
      );
    } else {
      parts.add(theirShot(name));
    }

    final mine = s.groupOf(me);
    final objectBalls = s.balls.where((b) => b.id != poolCue).length;
    if (s.phase == 'break') {
      parts.add(
        'The balls are racked for the break, and ${_count(objectBalls)} '
        '${objectBalls == 1 ? 'ball is' : 'balls are'} on the table.',
      );
    } else if (mine == null) {
      parts.add(
        'The table is open, so nobody has solids or stripes yet. '
        '${_capital(_count(objectBalls))} '
        '${objectBalls == 1 ? 'ball is' : 'balls are'} on the table besides '
        'the cue ball.',
      );
    } else {
      final theirs = _other(mine);
      parts.add(
        'You are ${groupName(mine)}, and ${_name(name)} is '
        '${groupName(theirs)}.',
      );
      final myLeft = s.ballsLeft(mine);
      if (myLeft.isEmpty) {
        parts.add('None of your balls are left, so you are on the 8 ball.');
      } else {
        final n = myLeft.length;
        parts.add(
          '${_capital(_count(n))} of your ${n == 1 ? 'ball is' : 'balls are'} '
          'left: ${_list([for (final b in myLeft) '$b'])}.',
        );
      }
      final theirLeft = s.ballsLeft(theirs).length;
      parts.add(
        theirLeft == 0
            ? '${_startName(name)} has none left, so they are on the 8 ball.'
            : '${_startName(name)} has ${_count(theirLeft)} left.',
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
  static String resultSaid(String? reason, {required bool won, String? name}) {
    final them = _startName(name);
    return switch (reason) {
      'eight_ball' =>
        won
            ? 'You pocketed the 8 ball in the pocket you called.'
            : '$them pocketed the 8 ball in the pocket they called, so '
                '${_name(name)} wins.',
      'eight_early' =>
        won
            ? '$them pocketed the 8 ball before clearing their own balls, so '
                'you win.'
            : 'You pocketed the 8 ball before clearing your own balls, so '
                '${_name(name)} wins.',
      'eight_wrong_pocket' =>
        won
            ? '$them pocketed the 8 ball in a pocket they had not called, so '
                'you win.'
            : 'You pocketed the 8 ball in a pocket you had not called, so '
                '${_name(name)} wins.',
      'eight_foul' =>
        won
            ? '$them pocketed the 8 ball on a foul, so you win.'
            : 'You pocketed the 8 ball on a foul, so ${_name(name)} wins.',
      'resignation' =>
        won
            ? '$them resigned, so you win.'
            : 'You resigned, so ${_name(name)} wins.',
      'shot_limit' => 'After 200 shots with no winner, the game is a draw.',
      _ => won ? 'You won this game of pool.' : '$them won this game of pool.',
    };
  }

  /// The word spelled in tiles on the result.
  static String resultWord(String? reason) => switch (reason) {
    'eight_ball' => 'EIGHT BALL',
    'eight_early' => 'TOO EARLY',
    'eight_wrong_pocket' => 'WRONG POCKET',
    'eight_foul' => 'FOUL',
    'resignation' => 'RESIGNED',
    'shot_limit' => 'DRAW',
    _ => 'OVER',
  };

  /// Under the final table.
  static String shotsPlayed(int shots) =>
      'The game took $shots ${shots == 1 ? 'shot' : 'shots'}.';

  // A game that ended without a result.
  static const String notFoundTitle = 'This game of pool could not be found.';
  static const String endedUnplayedTitle =
      'This game of pool ended before anyone shot.';
  static const String endedUnplayedBody =
      'Start a new one from Pool whenever you like.';
  static const String endedTitle =
      'This game of pool ended before it was finished.';

  /// [lapsed]: nobody shot for 14 days (abandon reason inactivity).
  static String endedBody(int shots, String? name, {bool lapsed = false}) =>
      '${lapsed ? 'Nobody shot for 14 days, so this' : 'This'} game ended '
      'after $shots ${shots == 1 ? 'shot' : 'shots'}, with no winner.';

  // ------------------------------------------------------------------
  // The landing page, the chat card, Past games.
  // ------------------------------------------------------------------

  static String captionInvited(String? name) =>
      '${_startName(name)} started a game';
  static const String captionInvitationSent = 'Invitation sent';
  static const String seeLastGame = 'See the last game';
  static const String pastGames = 'Past games';
  static const String tooManyGames =
      'That is enough new games for now. Try again in a little while.';
  static const String cardDraw = 'Draw';
  static const String pastGamesEmpty = 'No finished games yet.';
  static const String pastGamesFailed = 'Past games could not be loaded.';

  /// How a finished game ended, for the viewer: a row's label. [youWon]
  /// null: a draw.
  static String pastGameLine({
    required bool? youWon,
    String? reason,
    String? name,
  }) {
    final them = _startName(name);
    if (youWon == null) return 'A draw after 200 shots';
    return switch (reason) {
      'eight_ball' =>
        youWon
            ? 'You pocketed the 8 ball and won'
            : '$them pocketed the 8 ball and won',
      'eight_early' =>
        youWon
            ? '$them pocketed the 8 ball too early, so you won'
            : 'You pocketed the 8 ball too early, so ${_name(name)} won',
      'eight_wrong_pocket' =>
        youWon
            ? '$them pocketed the 8 ball in the wrong pocket, so you won'
            : 'You pocketed the 8 ball in the wrong pocket, so ${_name(name)} '
                'won',
      'eight_foul' =>
        youWon
            ? '$them pocketed the 8 ball on a foul, so you won'
            : 'You pocketed the 8 ball on a foul, so ${_name(name)} won',
      'resignation' => youWon ? '$them resigned' : 'You resigned',
      _ => youWon ? 'You won' : '$them won',
    };
  }

  /// A Past games row, for a screen reader.
  static String pastGameLabel(String date, String line) =>
      'Game of $date. $line.';

  // ------------------------------------------------------------------
  // Sending.
  // ------------------------------------------------------------------

  static const String shotNotSent =
      'Your shot did not send. Check your connection, then send it again.';
  static const String sendAgain = 'Send again';
  static const String shotNotChecked =
      "That shot didn't count, because the game could not check it, so you "
      'can take it again.';

  // ------------------------------------------------------------------
  // The invitation (Spec §8.5).
  // ------------------------------------------------------------------

  static String inviteHeading(String? name) =>
      '${_startName(name)} wants to play pool with you';
  static String inviteSentHeading(String? name) =>
      'Waiting for ${_name(name)} to join';
  static const String inviteYouBreak = 'You take the first shot, the break.';
  static String inviteTheyBreak(String? name) =>
      '${_startName(name)} takes the first shot, the break.';
  static const String inviteNoClock =
      'There is no clock, so shoot whenever you have a minute.';
  static const String inviteNote =
      'New to pool? The aim line shows where the balls will go before you '
      'shoot.';
  static const String inviteWaitingForYou = 'Waiting for you';
  static const String join = 'Join';
  static const String notNow = 'Not now';
  static const String cancelInvitation = 'Cancel invitation';
  static const String joinFailed = 'You could not join. Try again.';

  // ------------------------------------------------------------------
  // Leaving (Spec §6): End game before two shots, Resign after.
  // ------------------------------------------------------------------

  static const String endGame = 'End game';
  static const String endGameTitle = 'End this game?';
  static const String endGameBody =
      'Fewer than two shots have been taken, so this game will end with no '
      'result.';
  static const String resign = 'Resign';
  static const String resignTitle = 'Resign this game?';
  static String resignBody(String? name) =>
      'If you resign, ${_name(name)} wins the game.';
  static const String keepPlaying = 'Keep playing';
  static const String leaveFailed =
      'That did not send. Check your connection and try again.';

  // ------------------------------------------------------------------
  // How to play, and the rules sheet (Spec §8.5).
  // ------------------------------------------------------------------

  /// The rules sheet's title.
  static const String rulesTitle = 'The rules of pool';

  static const List<String> howToPlay = [
    'Drag anywhere on the table to aim, and use the ruler under the table to '
        'turn the aim a little at a time.',
    'Pull the cue to the right to choose how hard to hit, and let go to '
        'shoot. Slide it back to the start to cancel.',
    'Tap the cue ball button to choose where the cue strikes the cue ball, '
        'which gives it spin.',
    'You and your partner take turns. Pocket all of your balls, solids or '
        'stripes, then call a pocket and put the 8 ball in it to win.',
    'There is no clock. Shoot whenever you have a minute, and your partner '
        'is told when it is their shot.',
  ];

  /// The rules in eight entries; [ruleFor] finds the one a foul opens at.
  static const List<({String id, String title, String body})> rules = [
    (
      id: 'break',
      title: 'The break',
      body:
          'The game starts with the break. Place the cue ball anywhere behind '
          'the line and shoot into the rack. A ball has to go into a pocket, '
          'or four balls have to reach a cushion, or the break is a foul. If '
          'the 8 ball goes in on the break, it is put back on its spot.',
    ),
    (
      id: 'open',
      title: 'The open table',
      body:
          'After the break the table is open, so nobody has solids or stripes '
          'yet. You may aim at any ball except the 8 ball.',
    ),
    (
      id: 'groups',
      title: 'Solids and stripes',
      body:
          'The first ball pocketed on a shot with no foul decides the groups. '
          'If it is a solid, numbered 1 to 7, whoever shot it has the solids, '
          'and the other player has the stripes, numbered 9 to 15.',
    ),
    (
      id: 'legal',
      title: 'A good shot',
      body:
          'The cue ball has to touch one of your own balls first. Then a ball '
          'has to go into a pocket, or a ball has to reach a cushion. If one '
          'of your own balls goes in, you shoot again.',
    ),
    (
      id: 'fouls',
      title: 'Fouls',
      body:
          'It is a foul when the cue ball touches no ball, when it touches the '
          'wrong ball first, when it goes into a pocket, or when no ball goes '
          'into a pocket or reaches a cushion after the first touch.',
    ),
    (
      id: 'in_hand',
      title: 'Ball in hand',
      body:
          'After every foul, the other player has the cue ball in hand and '
          'can place it anywhere on the table, except on another ball or in a '
          'pocket.',
    ),
    (
      id: 'eight',
      title: 'The 8 ball and its pocket',
      body:
          'When all your balls are gone, you are on the 8 ball. Tap the '
          'pocket you will put it in, then shoot. The cue ball has to touch '
          'the 8 ball first.',
    ),
    (
      id: 'end',
      title: 'How a game ends',
      body:
          'You win by pocketing the 8 ball in the pocket you called. You lose '
          'if you pocket it before your own balls are gone, in a pocket you '
          'did not call, or on a foul. If nobody has won after 200 shots, the '
          'game is a draw, and after the first two shots either of you can '
          'resign.',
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

  static String coachTable({required bool mine, String? name}) =>
      mine
          ? 'This is the table, and it is your shot.'
          : "This is the table, and it is ${_whose(name)} shot.";
  static const String coachAim =
      'Drag anywhere on the table to aim. The ring shows where the cue ball '
      'will be when it touches the first ball.';
  static const String coachPull =
      'Pull the cue to the right to choose how hard to hit, then let go to '
      'shoot.';
  static const String coachSpin =
      'This button puts spin on the cue ball, so it can stop, follow or come '
      'back after it hits.';
  static const String coachBalls =
      'These are your balls. Pocket all of them, then put the 8 ball in the '
      'pocket you call.';
  static const String firstOnEight =
      'All your balls are gone, so you are on the 8 ball. Tap a pocket to '
      'call it, and the 8 ball has to go in there for you to win.';

  // ------------------------------------------------------------------
  // Settings (Spec §8.5, §10).
  // ------------------------------------------------------------------

  static const String aimLine = 'Show the aim line';
  static const String aimLineBody =
      'The table draws where the cue ball and the first ball it touches will '
      'go.';
  static const String stepControls = 'Step controls';
  static const String stepControlsBody =
      'Buttons take the place of dragging, so you can aim, choose how hard to '
      'hit and shoot with taps alone.';

  // ------------------------------------------------------------------
  // The controls, and the step controls (Spec §8.2, §10).
  // ------------------------------------------------------------------

  static const String cueLabel =
      'This is the cue. Drag it to the right to pull it back, and let go to '
      'shoot.';
  static const String rulerLabel =
      'This is the fine aim. Drag it to turn the aim a little at a time.';
  static const String spinButton = 'Spin';
  static const String spinTitle = 'Choose where the cue strikes the cue ball.';
  static const String spinCentre = 'Centre';

  /// The control band's spoken names (Task 11's PoolControlWords).
  static const PoolControlWords controls = PoolControlWords(
    cue: cueLabel,
    ruler: rulerLabel,
    spin: 'Spin on the cue ball',
    spinTitle: spinTitle,
    spinPad: 'The cue ball. Drag the dot to where the cue will strike it.',
    centre: spinCentre,
    cueBallInHand: 'The cue ball in hand. Drag it to place it.',
  );

  /// Where the cue will strike, for the spin button's label. [a] right and
  /// [b] up, in thousandths of the radius; under 100 counts as the middle.
  static String spinSaid(int a, int b) {
    final up = b >= 100 ? 'high' : (b <= -100 ? 'low' : null);
    final side = a >= 100 ? 'to the right' : (a <= -100 ? 'to the left' : null);
    if (up == null && side == null) {
      return 'The cue will strike the middle of the cue ball.';
    }
    final where = [if (up != null) up, if (side != null) side].join(' and ');
    return 'The cue will strike the cue ball $where.';
  }

  static const String aimAt = 'Aim at…';
  static const String aimAtTitle = 'Choose a ball to aim at.';
  static String aimAtBall(int ball) => 'Aim at ${ballName(ball)}';
  static String aimAtPocketTitle(int ball) =>
      'Choose the pocket for ${ballName(ball)}.';
  static String aimAtPocket(int pocket) => 'Send it to ${pocketName(pocket)}';

  /// Turns the aim by [degrees] (1 or 0.1).
  static String nudge(double degrees, {required bool left}) {
    final amount =
        degrees == degrees.roundToDouble()
            ? '${degrees.round()} ${degrees == 1 ? 'degree' : 'degrees'}'
            : '$degrees of a degree';
    return 'Turn the aim $amount to the ${left ? 'left' : 'right'}';
  }

  /// Power 150, 300, 475, 700 and 1000 (Task 29).
  static const List<String> powerNames = [
    'Soft touch',
    'Gentle',
    'Medium',
    'Firm',
    'Break',
  ];

  /// Spin's nine positions, top row first.
  static const List<String> spinPositions = [
    'High and to the left',
    'High',
    'High and to the right',
    'To the left',
    'Centre',
    'To the right',
    'Low and to the left',
    'Low',
    'Low and to the right',
  ];

  static const String shoot = 'Shoot';
  static String callPocketLabel(int pocket) => 'Call ${pocketName(pocket)}';
  static const String placeHeadSpot = 'Put the cue ball on the head spot';
  static const String placeCentre = 'Put the cue ball in the centre';
  static const String placeFootSpot = 'Put the cue ball on the foot spot';
  static String moveCueBall(PoolNudge direction) =>
      'Move the cue ball ${direction.name}';

  /// The step controls' spoken names, with [powerName] one of [powerNames].
  static String stepPower(String powerName) =>
      'Choose how hard to hit. It is ${powerName.toLowerCase()} now.';
  static const String stepCall = 'Call the pocket for the 8 ball';
  static const String stepPlace = 'Place the cue ball';
  static const String stepPowerTitle = 'Choose how hard to hit.';
  static const String stepCallTitle = 'Choose the pocket for the 8 ball.';
  static const String stepPlaceTitle = 'Choose where to put the cue ball.';
  static const String stepCallShort = 'Call';
  static const String stepPlaceShort = 'Place';
}
