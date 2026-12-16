import 'package:attune/features/games/platform/game_strings.dart';

/// Every sentence Snakes and Ladders shows, word for word as the phase 4b
/// plan's "The words" gives it.
///
/// `\u00A0` is the tables' `~`: a non-breaking space that keeps a last
/// short word from standing alone on a line. A partner with no name is
/// "your partner" ("Your partner" at the start of a sentence) through
/// [GameStrings.partnerLabel]: never "Partner", never "both". No server
/// sentence (SnakesApiError.message) is ever shown. No sentence says won,
/// lost, beat, win, winner, loser, first or both.
abstract final class SnakesStrings {
  static String _name(String? name) => GameStrings.partnerLabel(name);
  static String _startName(String? name) =>
      GameStrings.partnerLabel(name, sentenceStart: true);

  // The game
  static const String tagline = 'No questions, just a die';
  static const List<String> howToPlay = [
    'Take turns rolling one die. Your token moves that many squares.',
    'Land at the foot of a ladder and you climb to its top.',
    'Land on a snake\'s head and you slide down to its tail.',
    'You need the exact number to land on 100. Roll more and your token '
        'turns back from 100.',
    'The game ends when one of you reaches 100.',
    'There is no clock. Roll whenever you like.',
  ];
  static const List<String> coach = [
    'Pull the die down and let go to roll. The further you pull, the more it tumbles.',
    'A ladder carries you up. A snake carries you down.',
    'Land exactly on 100 to finish.',
  ];
  static const String sampleLabel =
      'A small board with a ladder, a snake and two tokens.';

  // The landing page
  static String captionInvited(String? name) =>
      '${_startName(name)} started a game';
  static const String captionInvitationSent = 'Invitation sent';
  static const String captionNoRolls = 'No rolls yet';
  static String captionPositions(int mine, int theirs, String? name) =>
      'You $mine · ${_startName(name)} $theirs';
  static const String seeLastGame = 'See the last game';
  static const String pastGames = 'Past games';
  static const String tooManyGames =
      'That is enough new games for now. Try again in a little\u00A0while.';
  static const String pastGamesEmpty = 'No finished games yet.';
  static const String pastGamesFailed = 'Past games could not be loaded.';

  /// A Past games row, for a screen reader; [date] is what the row shows
  /// (`MyDateFormat.join([toDate, toTime])` of the local time).
  static String pastGameLabel(String date) => 'Game of $date';

  // The invitation
  static String invitationTitle(String? name) =>
      '${_startName(name)} started a\u00A0game';
  static const String invitationBody =
      'Take turns rolling one die up a board of ladders and snakes. You '
      'have the opening roll. There is no\u00A0clock.';
  static const String join = 'Join the game';
  static const String notNow = 'Not now';
  static const String joinFailed = 'You could not join. Try\u00A0again.';
  static String sentTitle(String? name) =>
      'Waiting for ${_name(name)} to\u00A0join';
  static String sentBody(String? name) =>
      'The invitation is in your chat. ${_startName(name)} has the opening '
      'roll after\u00A0joining.';
  static const String cancelInvitation = 'Cancel invitation';

  // The board
  /// Square 0 is the word `start`, in both readouts.
  static String _square(int square) => square == 0 ? 'start' : '$square';
  static String readoutYou(int square) => 'You: ${_square(square)}';
  static String readoutPartner(String? name, int square) =>
      '${_startName(name)}: ${_square(square)}';

  /// [readoutPartner] in two parts, so a long name can give way on screen
  /// and the square never does: the name, then the rest. Joined, they are
  /// [readoutPartner] exactly.
  static String readoutPartnerName(String? name) => _startName(name);
  static String readoutPartnerSquare(int square) => ': ${_square(square)}';
  static const String noRollsYet = 'Nobody has rolled\u00A0yet.';
  static const String yourRoll = 'Your\u00A0roll';
  static String yourRollExact(int n) =>
      'Your roll. Exactly $n reaches\u00A0100.';
  static String partnersRoll(String? name) =>
      '${_startName(name)}\'s\u00A0roll';
  static const String rollFailed =
      'The roll did not go through. Pull the die\u00A0again.';
  static const String notSetUp =
      'This game could not be set up. End it, then start a new\u00A0one.';
  static const String endThisGame = 'End this game';
  static const String leaveTitle = 'End this game?';
  static String leaveBody(String? name) =>
      'It ends for you and ${_name(name)}. Nobody reaches\u00A0100.';
  static const String keepPlaying = 'Keep playing';
  static const String endGame = 'End game';

  // A move: snakesMoveSentence. [who] is "You" or the partner's name at
  // the start of a sentence; [n] the die; [m] the square it ended on.
  static String movedReached(String who, int n) =>
      '$who rolled $n and reached\u00A0100.';
  static String movedBouncedSlid(String who, int n, int m) =>
      '$who rolled $n, turned back from 100 and slid down to\u00A0$m.';
  static String movedBouncedClimbed(String who, int n, int m) =>
      '$who rolled $n, turned back from 100 and climbed to\u00A0$m.';
  static String movedBounced(String who, int n, int m) =>
      '$who rolled $n, turned back from 100 and stopped on\u00A0$m.';
  static String movedClimbed(String who, int n, int m) =>
      '$who rolled $n and climbed to\u00A0$m.';
  static String movedSlid(String who, int n, int m) =>
      '$who rolled $n and slid down to\u00A0$m.';
  static String movedTo(String who, int n, int m) =>
      '$who rolled $n and moved to\u00A0$m.';
  static const String you = 'You';
  static String who(String? name) => _startName(name);

  // The ending
  static const String headlineMine = 'You reached\u00A0100';
  static String headlineTheirs(String? name) =>
      '${_startName(name)} reached\u00A0100';

  /// A completed game whose winner is neither partner: defensive.
  static const String headlineOver = 'The game is\u00A0over';
  static const String resultWord = 'HOME';
  static String rollsLine(int n) => 'The game took $n\u00A0rolls.';
  static const String endedTitle =
      'This game ended before anyone reached\u00A0100.';
  static String endedBody(int mine, int theirs, String? name) {
    final own = mine == 0 ? 'You were at the start.' : 'You were on $mine.';
    final other =
        theirs == 0
            ? '${_startName(name)} was at the\u00A0start.'
            : '${_startName(name)} was on\u00A0$theirs.';
    return '$own $other';
  }

  static const String endedUnplayedTitle =
      'This game ended before it was\u00A0played.';
  static const String endedUnplayedBody =
      'Start a new one from Snakes and Ladders whenever you\u00A0like.';
  static const String notFoundTitle = 'This game could not be\u00A0found.';

  // For a screen reader
  static String boardLabel(int mine, int theirs, String? name) {
    final own =
        mine == 0 ? 'You are at the start.' : 'You are on square $mine.';
    final other =
        theirs == 0
            ? '${_startName(name)} is at the start.'
            : '${_startName(name)} is on square $theirs.';
    return 'Board of 100 squares. $own $other';
  }

  static const String rollTheDie = 'Roll the die';
  static const String rolling = 'Rolling';
  static String dieShows(int n) => 'The die shows $n';
  static const String tokenYou = 'Your token';
  static String tokenPartner(String? name) => '${_startName(name)}\'s token';
}
