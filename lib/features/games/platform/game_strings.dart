import 'package:attune/i10n/generated/app_localizations.dart';

/// Every word the games shell shows.
///
/// In one file, and never inline, because game text is not translated yet:
/// none of the games use the app's localisation today. Keeping the shell's
/// words together makes moving them into it a mechanical pass later.
abstract final class GameStrings {
  // Landing page
  static const String play = 'Play';
  static const String join = 'Join';
  static const String yourTurn = 'Your turn';
  static const String playAgain = 'Play again';
  static const String comingSoon = 'Coming soon';
  static const String waitingForPartner = 'Waiting for your partner';
  static String waitingFor(String name) => 'Waiting for $name';
  static const String remind = 'Send a reminder';
  static const String openGame = 'Open game';
  static String entryNumber(int number, String title) => '$number. $title';
  static String roundOf(int round, int total) => 'Round $round of $total';
  static const String games = 'Games';
  static const String notAvailable = 'This game is not available.';
  static const String couldNotStart = 'The game could not start. Try again.';
  static const String needsRelationship =
      'This game unlocks when a relationship is active.';

  // Landing page: how often the two of you have played
  static String playedTimes(int n) =>
      n == 1 ? 'Played once' : 'Played $n times';
  static const String notPlayedYet = 'Not played yet';
  static String lastPlayedOn(String date) => 'Last played $date';
  static const String moreGames = 'More games';

  // The partner
  /// False for null, empty and the repositories' 'Partner' placeholder:
  /// "Partner" is the stand-in the routers and providers pass when they
  /// found no name.
  static bool partnerKnown(String? name) {
    final trimmed = name?.trim();
    return trimmed != null && trimmed.isNotEmpty && trimmed != 'Partner';
  }

  /// The name, or 'your partner' ('Your partner' at the start of a
  /// sentence). Never "Partner", and never "both of you". A known name
  /// comes back as given.
  static String partnerLabel(String? name, {bool sentenceStart = false}) {
    if (partnerKnown(name)) return name!;
    return sentenceStart ? 'Your partner' : 'your partner';
  }

  // Hub
  /// The games in progress, over their cards.
  static const String continueTitle = 'Continue';
  static const String continuePlaying = 'Continue playing';
  static const String previouslyPlayed = 'Previously played';
  static const String playTogether = 'Play together';
  static String playWith(String name) => 'Play with $name';
  static String comingSoonNamed(String title) => '$title, coming soon';

  // Header
  static const String back = 'Back';
  static const String settings = 'Settings';
  static const String howToPlay = 'How to play';
  static const String close = 'Close';

  // Settings sheet
  static const String general = 'General';
  static const String support = 'Support';
  static const String soundEffects = 'Sound effects';
  static const String soundEffectsHint = 'Taps, reveals and wins';
  static const String music = 'Music';
  static const String musicHint = 'A soft tune while you play';
  static const String haptics = 'Vibration';
  static const String hapticsHint = 'A small tap you can feel';
  static const String reportProblem = 'Report a problem';
  static const String leaveGame = 'Leave game';
  static const String stay = 'Stay';

  // Tutorial
  static const String next = 'Next';
  static const String skip = 'Skip';
  static const String gotIt = 'Got it';

  // Completion
  static const String backToGames = 'Back to games';

  // A game's own screens: a read or a write that did not work
  static const String somethingWentWrong = 'Something went wrong.';
  static const String tryAgain = 'Try again';
  static const String signInToContinue = 'Please sign in to continue.';
  static const String notThrough = 'That did not go through. Try again.';
  static const String working = 'Working';
}

/// The shared games-shell words, read from the language files. Replaces the
/// English-only [GameStrings] constants (which are removed at the end of
/// Wave 7). Pass the `AppLocalizations` of the screen.
abstract final class GameText {
  static String play(AppLocalizations l) => l.games_platform_play;
  static String join(AppLocalizations l) => l.games_platform_join;
  static String yourTurn(AppLocalizations l) => l.games_platform_yourTurn;
  static String playAgain(AppLocalizations l) => l.games_platform_playAgain;
  static String comingSoon(AppLocalizations l) => l.games_platform_comingSoon;
  static String waitingForPartner(AppLocalizations l) => l.games_platform_waitingForPartner;
  static String remind(AppLocalizations l) => l.games_platform_remind;
  static String openGame(AppLocalizations l) => l.games_platform_openGame;
  static String games(AppLocalizations l) => l.games_platform_games;
  static String notAvailable(AppLocalizations l) => l.games_platform_notAvailable;
  static String couldNotStart(AppLocalizations l) => l.games_platform_couldNotStart;
  static String needsRelationship(AppLocalizations l) => l.games_platform_needsRelationship;
  static String notPlayedYet(AppLocalizations l) => l.games_platform_notPlayedYet;
  static String moreGames(AppLocalizations l) => l.games_platform_moreGames;
  static String continueTitle(AppLocalizations l) => l.games_platform_continueTitle;
  static String continuePlaying(AppLocalizations l) => l.games_platform_continuePlaying;
  static String previouslyPlayed(AppLocalizations l) => l.games_platform_previouslyPlayed;
  static String playTogether(AppLocalizations l) => l.games_platform_playTogether;
  static String back(AppLocalizations l) => l.games_platform_back;
  static String settings(AppLocalizations l) => l.games_platform_settings;
  static String howToPlay(AppLocalizations l) => l.games_platform_howToPlay;
  static String close(AppLocalizations l) => l.games_platform_close;
  static String general(AppLocalizations l) => l.games_platform_general;
  static String support(AppLocalizations l) => l.games_platform_support;
  static String soundEffects(AppLocalizations l) => l.games_platform_soundEffects;
  static String soundEffectsHint(AppLocalizations l) => l.games_platform_soundEffectsHint;
  static String music(AppLocalizations l) => l.games_platform_music;
  static String musicHint(AppLocalizations l) => l.games_platform_musicHint;
  static String haptics(AppLocalizations l) => l.games_platform_haptics;
  static String hapticsHint(AppLocalizations l) => l.games_platform_hapticsHint;
  static String reportProblem(AppLocalizations l) => l.games_platform_reportProblem;
  static String leaveGame(AppLocalizations l) => l.games_platform_leaveGame;
  static String stay(AppLocalizations l) => l.games_platform_stay;
  static String next(AppLocalizations l) => l.games_platform_next;
  static String skip(AppLocalizations l) => l.games_platform_skip;
  static String gotIt(AppLocalizations l) => l.games_platform_gotIt;
  static String backToGames(AppLocalizations l) => l.games_platform_backToGames;
  static String somethingWentWrong(AppLocalizations l) => l.games_platform_somethingWentWrong;
  static String tryAgain(AppLocalizations l) => l.games_platform_tryAgain;
  static String signInToContinue(AppLocalizations l) => l.games_platform_signInToContinue;
  static String notThrough(AppLocalizations l) => l.games_platform_notThrough;
  static String working(AppLocalizations l) => l.games_platform_working;
  static String waitingFor(AppLocalizations l, String name) => l.games_platform_waitingFor(name);
  static String entryNumber(AppLocalizations l, int number, String title) => l.games_platform_entryNumber(number, title);
  static String roundOf(AppLocalizations l, int round, int total) => l.games_platform_roundOf(round, total);
  static String lastPlayedOn(AppLocalizations l, String date) => l.games_platform_lastPlayedOn(date);
  static String playWith(AppLocalizations l, String name) => l.games_platform_playWith(name);
  static String comingSoonNamed(AppLocalizations l, String title) => l.games_platform_comingSoonNamed(title);
  static String playedTimes(AppLocalizations l, int n) => l.games_platform_playedTimes(n);
  static String titleAndStatus(AppLocalizations l, String title, String status) => l.games_platform_titleAndStatus(title, status);
  static String titleAndTagline(AppLocalizations l, String title, String tagline) => l.games_platform_titleAndTagline(title, tagline);
  static String plusFeature(AppLocalizations l, String label) => l.games_platform_plusFeature(label);

  /// "a", "a and b", "a, b and c", in the language's own words.
  static String joinList(AppLocalizations l, List<String> items) {
    if (items.length <= 1) return items.join();
    return l.games_platform_listAnd(
      items.sublist(0, items.length - 1).join(l.games_platform_listComma),
      items.last,
    );
  }

  /// The name of a game for its `game_sessions.game_type`. An unknown type
  /// reads as title-cased words, as gameTypeDisplayName does.
  static String gameName(AppLocalizations l, String gameType) =>
      knownGameName(l, gameType) ??
      gameType
          .split('_')
          .where((word) => word.isNotEmpty)
          .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
          .join(' ');

  /// [gameName] for a game the app ships; null for any other type.
  static String? knownGameName(AppLocalizations l, String gameType) {
    switch (gameType) {
      case 'this_or_that':
        return l.games_platform_name_thisOrThat;
      case 'truth_or_dare':
        return l.games_platform_name_truthOrDare;
      case '36_questions':
        return l.games_platform_name_thirtySix;
      case 'mirror':
        return l.games_platform_name_mirror;
      case 'sliding_scale':
        return l.games_platform_name_slidingScale;
      case 'scenario':
        return l.games_platform_name_scenario;
      case 'love_map':
        return l.games_platform_name_loveMap;
      case 'paint_ball':
        return l.games_platform_name_paintBall;
      case 'snakes_and_ladders':
        return l.games_platform_name_snakes;
      case 'chess':
        return l.games_platform_name_chess;
      case 'pool':
        return l.games_platform_name_pool;
      case 'word_hunt':
        return l.games_platform_name_wordHunt;
      case 'never_have_i_ever':
        return l.games_platform_name_neverHaveIEver;
    }
    return null;
  }

  /// The one-line description under a game's name; [fallback] for a type
  /// with none.
  static String gameTagline(
    AppLocalizations l,
    String gameType,
    String fallback,
  ) {
    switch (gameType) {
      case 'this_or_that':
        return l.games_platform_tagline_thisOrThat;
      case 'truth_or_dare':
        return l.games_platform_tagline_truthOrDare;
      case '36_questions':
        return l.games_platform_tagline_thirtySix;
      case 'mirror':
        return l.games_platform_tagline_mirror;
      case 'sliding_scale':
        return l.games_platform_tagline_slidingScale;
      case 'scenario':
        return l.games_platform_tagline_scenario;
      case 'love_map':
        return l.games_platform_tagline_loveMap;
      case 'paint_ball':
        return l.games_platform_tagline_paintBall;
      case 'snakes_and_ladders':
        return l.games_platform_tagline_snakes;
      case 'chess':
        return l.games_platform_tagline_chess;
      case 'pool':
        return l.games_platform_tagline_pool;
      case 'word_hunt':
        return l.games_platform_tagline_wordHunt;
      case 'never_have_i_ever':
        return l.games_platform_tagline_neverHaveIEver;
    }
    return fallback;
  }

  /// The shelf name a definition carries (its English label is also the
  /// grouping key); [label] itself when it is not one of the known shelves.
  static String collectionName(AppLocalizations l, String label) {
    switch (label) {
      case 'Arcade':
        return l.games_platform_collection_arcade;
      case 'Quick play':
        return l.games_platform_collection_quickPlay;
      case 'Fun and playful':
        return l.games_platform_collection_funAndPlayful;
      case 'Go deeper':
        return l.games_platform_collection_goDeeper;
      case 'Coming soon':
        return l.games_platform_comingSoon;
    }
    return label;
  }

  /// The name, or the stand-in ('Your partner' at sentence start). A known
  /// name comes back as given.
  static String partnerLabel(
    AppLocalizations l,
    String? name, {
    bool sentenceStart = false,
  }) {
    if (GameStrings.partnerKnown(name)) return name!;
    return sentenceStart
        ? l.games_platform_partnerLabelStart
        : l.games_platform_partnerLabel;
  }
}
