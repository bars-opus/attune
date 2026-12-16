import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Every sentence Word Hunt shows, read from the language files. Each takes
/// the screen's `AppLocalizations` first.
///
/// A partner with no name is "your partner" ("Your partner" at the start of
/// a sentence) through [GameText.partnerLabel]: never "Partner", never
/// "both". No server sentence (WordHuntApiError.message) is ever shown.
abstract final class WordHuntStrings {
  static String _name(AppLocalizations l, String? name) =>
      GameText.partnerLabel(l, name);
  static String _startName(AppLocalizations l, String? name) =>
      GameText.partnerLabel(l, name, sentenceStart: true);

  static String title(AppLocalizations l) => l.games_platform_name_wordHunt;
  static String tagline(AppLocalizations l) =>
      l.games_platform_tagline_wordHunt;
  static String inviteWaitingForYou(AppLocalizations l) =>
      l.games_wordHunt_inviteWaitingForYou;

  // The game
  static List<String> howToPlay(AppLocalizations l) => [
    l.games_wordHunt_howToPlay1,
    l.games_wordHunt_howToPlay2,
    l.games_wordHunt_howToPlay3,
    l.games_wordHunt_howToPlay4,
    l.games_wordHunt_howToPlay5,
    l.games_wordHunt_howToPlay6,
  ];
  static List<String> coach(AppLocalizations l) => [
    l.games_wordHunt_coach1,
    l.games_wordHunt_coach2,
    l.games_wordHunt_coach3,
  ];

  /// The word shown when a hunt has none to show. A puzzle word, not a
  /// sentence: it stays as it is in every language.
  static const String fallbackWord = 'HUNT';
  static String captionInvitationSent(AppLocalizations l) => l.games_wordHunt_captionInvitationSent;
  static String captionStart(AppLocalizations l) => l.games_wordHunt_captionStart;
  static String captionHunting(AppLocalizations l) => l.games_wordHunt_captionHunting;
  static String captionFound(AppLocalizations l) => l.games_wordHunt_captionFound;
  static String captionNotFound(AppLocalizations l) => l.games_wordHunt_captionNotFound;
  static String seeLastHunt(AppLocalizations l) => l.games_wordHunt_seeLastHunt;
  static String pastGames(AppLocalizations l) => l.games_wordHunt_pastGames;
  static String tooManyGames(AppLocalizations l) => l.games_wordHunt_tooManyGames;
  static String pastGamesEmpty(AppLocalizations l) => l.games_wordHunt_pastGamesEmpty;
  static String pastGamesFailed(AppLocalizations l) => l.games_wordHunt_pastGamesFailed;
  static String invitationBody(AppLocalizations l) => l.games_wordHunt_invitationBody;
  static String join(AppLocalizations l) => l.games_wordHunt_join;
  static String notNow(AppLocalizations l) => l.games_wordHunt_notNow;
  static String joinFailed(AppLocalizations l) => l.games_wordHunt_joinFailed;
  static String cancelInvitation(AppLocalizations l) => l.games_wordHunt_cancelInvitation;
  static String startBody(AppLocalizations l) => l.games_wordHunt_startBody;
  static String startClock(AppLocalizations l) => l.games_wordHunt_startClock;
  static String start(AppLocalizations l) => l.games_wordHunt_start;
  static String startFailed(AppLocalizations l) => l.games_wordHunt_startFailed;
  static String endThisHunt(AppLocalizations l) => l.games_wordHunt_endThisHunt;
  static String endHuntTitle(AppLocalizations l) => l.games_wordHunt_endHuntTitle;
  static String keepHunt(AppLocalizations l) => l.games_wordHunt_keepHunt;
  static String endHunt(AppLocalizations l) => l.games_wordHunt_endHunt;
  static String endRefused(AppLocalizations l) => l.games_wordHunt_endRefused;
  static String find(AppLocalizations l) => l.games_wordHunt_find;
  static String time(AppLocalizations l) => l.games_wordHunt_time;
  static String timeLeft(AppLocalizations l) => l.games_wordHunt_timeLeft;
  static String timeUp(AppLocalizations l) => l.games_wordHunt_timeUp;
  static String guessFailed(AppLocalizations l) => l.games_wordHunt_guessFailed;
  static String stopLooking(AppLocalizations l) => l.games_wordHunt_stopLooking;
  static String stopTitle(AppLocalizations l) => l.games_wordHunt_stopTitle;
  static String keepLooking(AppLocalizations l) => l.games_wordHunt_keepLooking;
  static String waitFound(AppLocalizations l) => l.games_wordHunt_waitFound;
  static String waitNotFound(AppLocalizations l) => l.games_wordHunt_waitNotFound;
  static String whereItWas(AppLocalizations l) => l.games_wordHunt_whereItWas;
  static String withinASecond(AppLocalizations l) => l.games_wordHunt_withinASecond;
  static String you(AppLocalizations l) => l.games_wordHunt_you;
  static String didNotFindIt(AppLocalizations l) => l.games_wordHunt_didNotFindIt;
  static String didNotPlay(AppLocalizations l) => l.games_wordHunt_didNotPlay;
  static String notFoundTitle(AppLocalizations l) => l.games_wordHunt_notFoundTitle;
  static String endedTitle(AppLocalizations l) => l.games_wordHunt_endedTitle;
  static String endedBody(AppLocalizations l) => l.games_wordHunt_endedBody;
  static String notSetUpTitle(AppLocalizations l) => l.games_wordHunt_notSetUpTitle;
  static String notSetUpBody(AppLocalizations l) => l.games_wordHunt_notSetUpBody;
  static String headlineYou(AppLocalizations l) => l.games_wordHunt_headlineYou;
  static String headlineNobody(AppLocalizations l) => l.games_wordHunt_headlineNobody;
  static String gridLabel(AppLocalizations l) => l.games_wordHunt_gridLabel;
  static String firstLetterHint(AppLocalizations l) => l.games_wordHunt_firstLetterHint;
  static String lastLetterHint(AppLocalizations l) => l.games_wordHunt_lastLetterHint;
  static String missAnnounced(AppLocalizations l) => l.games_wordHunt_missAnnounced;
  static String foundAnnounced(AppLocalizations l) => l.games_wordHunt_foundAnnounced;
  static String sampleLabel(AppLocalizations l) => l.games_wordHunt_sampleLabel;
  static String captionInvited(AppLocalizations l, String? name) =>
      l.games_wordHunt_captionInvited(_startName(l, name));
  static String invitationTitle(AppLocalizations l, String? name) =>
      l.games_wordHunt_invitationTitle(_startName(l, name));
  static String sentTitle(AppLocalizations l, String? name) =>
      l.games_wordHunt_sentTitle(_name(l, name));
  static String sentBody(AppLocalizations l, String? name) =>
      l.games_wordHunt_sentBody(_name(l, name));
  static String endHuntBody(AppLocalizations l, String? name) =>
      l.games_wordHunt_endHuntBody(_name(l, name));
  static String stopBody(AppLocalizations l, String? name) =>
      l.games_wordHunt_stopBody(_name(l, name));
  static String waitLine(AppLocalizations l, String? name) =>
      l.games_wordHunt_waitLine(_name(l, name));
  static String headlineTogether(AppLocalizations l, String? name) =>
      l.games_wordHunt_headlineTogether(_name(l, name));
  static String headlinePartner(AppLocalizations l, String? name) =>
      l.games_wordHunt_headlinePartner(_startName(l, name));
  static String pastHuntLabel(AppLocalizations l, String date) =>
      l.games_wordHunt_pastHuntLabel(date);
  static String startTitle(AppLocalizations l, int n) =>
      l.games_wordHunt_startTitle(n);

  /// [row] and [column] as they are spoken: counted from 1.
  static String cellLabel(
    AppLocalizations l,
    String letter,
    int row,
    int column,
  ) => l.games_wordHunt_cellLabel(letter, row, column);

  /// [cells] are the word's, in order, counted from 0; the first and the
  /// last are spoken, counted from 1. With none, [gridLabel].
  static String placementLabel(
    AppLocalizations l,
    String word,
    List<WordHuntCell> cells,
  ) {
    if (cells.isEmpty) return gridLabel(l);
    final first = cells.first;
    final last = cells.last;
    return l.games_wordHunt_placementLabel(
      word,
      first.row + 1,
      first.col + 1,
      last.row + 1,
      last.col + 1,
    );
  }
}
