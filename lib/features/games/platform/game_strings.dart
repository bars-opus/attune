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
