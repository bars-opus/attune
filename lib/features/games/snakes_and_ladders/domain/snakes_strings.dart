import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Every sentence Snakes and Ladders shows, read from the language files.
/// Each takes the screen's `AppLocalizations` first.
///
/// A partner with no name is "your partner" ("Your partner" at the start of
/// a sentence) through [GameText.partnerLabel]: never "Partner", never
/// "both". No server sentence (SnakesApiError.message) is ever shown. No
/// sentence says won, lost, beat, win, winner, loser, first or both.
abstract final class SnakesStrings {
  static String _name(AppLocalizations l, String? name) =>
      GameText.partnerLabel(l, name);
  static String _startName(AppLocalizations l, String? name) =>
      GameText.partnerLabel(l, name, sentenceStart: true);

  static String title(AppLocalizations l) => l.games_platform_name_snakes;
  static String tagline(AppLocalizations l) =>
      l.games_platform_tagline_snakes;
  static String inviteWaitingForYou(AppLocalizations l) =>
      l.games_snakes_inviteWaitingForYou;

  // The game
  static List<String> howToPlay(AppLocalizations l) => [
    l.games_snakes_howToPlay1,
    l.games_snakes_howToPlay2,
    l.games_snakes_howToPlay3,
    l.games_snakes_howToPlay4,
    l.games_snakes_howToPlay5,
    l.games_snakes_howToPlay6,
  ];
  static List<String> coach(AppLocalizations l) => [
    l.games_snakes_coach1,
    l.games_snakes_coach2,
    l.games_snakes_coach3,
  ];
  static String sampleLabel(AppLocalizations l) => l.games_snakes_sampleLabel;

  // The landing page
  static String captionInvited(AppLocalizations l, String? name) =>
      l.games_snakes_captionInvited(_startName(l, name));
  static String captionInvitationSent(AppLocalizations l) =>
      l.games_snakes_captionInvitationSent;
  static String captionNoRolls(AppLocalizations l) =>
      l.games_snakes_captionNoRolls;
  static String captionPositions(
    AppLocalizations l,
    int mine,
    int theirs,
    String? name,
  ) => l.games_snakes_captionPositions(mine, _startName(l, name), theirs);
  static String seeLastGame(AppLocalizations l) => l.games_snakes_seeLastGame;
  static String pastGames(AppLocalizations l) => l.games_snakes_pastGames;
  static String tooManyGames(AppLocalizations l) =>
      l.games_snakes_tooManyGames;
  static String pastGamesEmpty(AppLocalizations l) =>
      l.games_snakes_pastGamesEmpty;
  static String pastGamesFailed(AppLocalizations l) =>
      l.games_snakes_pastGamesFailed;

  /// A Past games row, for a screen reader; [date] is what the row shows
  /// (`MyDateFormat.join([toDate, toTime])` of the local time).
  static String pastGameLabel(AppLocalizations l, String date) =>
      l.games_snakes_pastGameLabel(date);

  // The invitation
  static String invitationTitle(AppLocalizations l, String? name) =>
      l.games_snakes_invitationTitle(_startName(l, name));
  static String invitationBody(AppLocalizations l) =>
      l.games_snakes_invitationBody;
  static String join(AppLocalizations l) => l.games_snakes_join;
  static String notNow(AppLocalizations l) => l.games_snakes_notNow;
  static String joinFailed(AppLocalizations l) => l.games_snakes_joinFailed;
  static String sentTitle(AppLocalizations l, String? name) =>
      l.games_snakes_sentTitle(_name(l, name));
  static String sentBody(AppLocalizations l, String? name) =>
      l.games_snakes_sentBody(_startName(l, name));
  static String cancelInvitation(AppLocalizations l) =>
      l.games_snakes_cancelInvitation;

  // The board
  /// Square 0 is the word `start`, in both readouts.
  static String _square(AppLocalizations l, int square) =>
      square == 0 ? l.games_snakes_squareStart : '$square';
  static String readoutYou(AppLocalizations l, int square) =>
      l.games_snakes_readoutYou(_square(l, square));
  static String readoutPartner(AppLocalizations l, String? name, int square) =>
      l.games_snakes_readoutPartner(_startName(l, name), _square(l, square));

  /// [readoutPartner] in two parts, so a long name can give way on screen
  /// and the square never does: the name, then the rest. Joined, they are
  /// [readoutPartner] exactly.
  static String readoutPartnerName(AppLocalizations l, String? name) =>
      _startName(l, name);
  static String readoutPartnerSquare(AppLocalizations l, int square) =>
      l.games_snakes_readoutSquareAfterName(_square(l, square));
  static String noRollsYet(AppLocalizations l) => l.games_snakes_noRollsYet;
  static String yourRoll(AppLocalizations l) => l.games_snakes_yourRoll;
  static String yourRollExact(AppLocalizations l, int n) =>
      l.games_snakes_yourRollExact(n);
  static String partnersRoll(AppLocalizations l, String? name) =>
      l.games_snakes_partnersRoll(_startName(l, name));
  static String rollFailed(AppLocalizations l) => l.games_snakes_rollFailed;
  static String notSetUp(AppLocalizations l) => l.games_snakes_notSetUp;
  static String endThisGame(AppLocalizations l) => l.games_snakes_endThisGame;
  static String leaveTitle(AppLocalizations l) => l.games_snakes_leaveTitle;
  static String leaveBody(AppLocalizations l, String? name) =>
      l.games_snakes_leaveBody(_name(l, name));
  static String keepPlaying(AppLocalizations l) => l.games_snakes_keepPlaying;
  static String endGame(AppLocalizations l) => l.games_snakes_endGame;

  // A move: snakesMoveSentence. [who] is "You" or the partner's name at
  // the start of a sentence; [n] the die; [m] the square it ended on.
  static String movedReached(AppLocalizations l, String who, int n) =>
      l.games_snakes_movedReached(who, n);
  static String movedBouncedSlid(AppLocalizations l, String who, int n, int m) =>
      l.games_snakes_movedBouncedSlid(who, n, m);
  static String movedBouncedClimbed(
    AppLocalizations l,
    String who,
    int n,
    int m,
  ) => l.games_snakes_movedBouncedClimbed(who, n, m);
  static String movedBounced(AppLocalizations l, String who, int n, int m) =>
      l.games_snakes_movedBounced(who, n, m);
  static String movedClimbed(AppLocalizations l, String who, int n, int m) =>
      l.games_snakes_movedClimbed(who, n, m);
  static String movedSlid(AppLocalizations l, String who, int n, int m) =>
      l.games_snakes_movedSlid(who, n, m);
  static String movedTo(AppLocalizations l, String who, int n, int m) =>
      l.games_snakes_movedTo(who, n, m);
  static String you(AppLocalizations l) => l.games_snakes_you;
  static String who(AppLocalizations l, String? name) => _startName(l, name);

  // The ending
  static String headlineMine(AppLocalizations l) => l.games_snakes_headlineMine;
  static String headlineTheirs(AppLocalizations l, String? name) =>
      l.games_snakes_headlineTheirs(_startName(l, name));

  /// A completed game whose winner is neither partner: defensive.
  static String headlineOver(AppLocalizations l) => l.games_snakes_headlineOver;
  static String resultWord(AppLocalizations l) => l.games_snakes_resultWord;
  static String rollsLine(AppLocalizations l, int n) =>
      l.games_snakes_rollsLine(n);
  static String endedTitle(AppLocalizations l) => l.games_snakes_endedTitle;
  static String endedBody(
    AppLocalizations l,
    int mine,
    int theirs,
    String? name,
  ) {
    final own =
        mine == 0
            ? l.games_snakes_endedYouStart
            : l.games_snakes_endedYouOn(mine);
    final other =
        theirs == 0
            ? l.games_snakes_endedPartnerStart(_startName(l, name))
            : l.games_snakes_endedPartnerOn(_startName(l, name), theirs);
    return '$own $other';
  }

  static String endedUnplayedTitle(AppLocalizations l) =>
      l.games_snakes_endedUnplayedTitle;
  static String endedUnplayedBody(AppLocalizations l) =>
      l.games_snakes_endedUnplayedBody;
  static String notFoundTitle(AppLocalizations l) =>
      l.games_snakes_notFoundTitle;

  // For a screen reader
  static String boardLabel(
    AppLocalizations l,
    int mine,
    int theirs,
    String? name,
  ) {
    final own =
        mine == 0
            ? l.games_snakes_boardLabelYouStart
            : l.games_snakes_boardLabelYouOn(mine);
    final other =
        theirs == 0
            ? l.games_snakes_boardLabelPartnerStart(_startName(l, name))
            : l.games_snakes_boardLabelPartnerOn(_startName(l, name), theirs);
    return l.games_snakes_boardLabel(own, other);
  }

  static String rollTheDie(AppLocalizations l) => l.games_snakes_rollTheDie;
  static String rolling(AppLocalizations l) => l.games_snakes_rolling;
  static String dieShows(AppLocalizations l, int n) =>
      l.games_snakes_dieShows(n);
  static String tokenYou(AppLocalizations l) => l.games_snakes_tokenYou;
  static String tokenPartner(AppLocalizations l, String? name) =>
      l.games_snakes_tokenPartner(_startName(l, name));
}
