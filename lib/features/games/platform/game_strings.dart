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
