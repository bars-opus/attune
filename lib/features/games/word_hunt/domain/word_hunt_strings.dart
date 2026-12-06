import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';

/// Every sentence Word Hunt shows, word for word as the phase 4a plan's
/// "The words" gives it.
///
/// A partner with no name is "your partner" ("Your partner" at the start of
/// a sentence) through [GameStrings.partnerLabel]: never "Partner", never
/// "both". No server sentence (WordHuntApiError.message) is ever shown.
abstract final class WordHuntStrings {
  static String _name(String? name) => GameStrings.partnerLabel(name);
  static String _startName(String? name) =>
      GameStrings.partnerLabel(name, sentenceStart: true);

  // The game
  static const String tagline = 'One hidden word. Find it your own way.';
  static const List<String> howToPlay = [
    'One word is hidden in a grid of letters.',
    'Drag across its letters to mark it. It can run in any direction, '
        'backwards and diagonally too.',
    'Your clock starts when you tap Start, and you have 10 minutes.',
    'You each hunt on your own, whenever you like.',
    'When each of you has finished, the result opens: the two times and '
        'where the word was.',
    'Nobody wins. A wrong guess costs nothing.',
  ];
  static const List<String> coach = [
    'One word is hidden in a grid of letters.',
    'Drag across its letters. Any direction counts, backwards and '
        'diagonally too.',
    'Your clock starts when you tap Start.',
  ];

  // The landing page
  static String captionInvited(String? name) =>
      '${_startName(name)} started a hunt';
  static const String captionInvitationSent = 'Invitation sent';
  static const String captionStart = 'Start when you are ready';
  static const String captionHunting = 'Your clock is running';
  static const String captionFound = 'You found it';
  static const String captionNotFound = 'You did not find it this time';
  static const String seeLastHunt = 'See the last hunt';
  static const String pastGames = 'Past games';
  static const String tooManyGames =
      'That is enough new games for now. Try again in a little while.';
  static const String pastGamesEmpty = 'No finished hunts yet.';
  static const String pastGamesFailed = 'Past games could not be loaded.';

  /// A Past games row, for a screen reader; [date] is what the row shows.
  static String pastHuntLabel(String date) => 'Hunt of $date';

  // The session
  static String invitationTitle(String? name) =>
      '${_startName(name)} started a hunt';
  static const String invitationBody =
      'One word is hidden in a grid of letters. You each look for it on '
      'your own. Your clock starts when you tap Start, not now.';
  static const String join = 'Join the hunt';
  static const String notNow = 'Not now';
  static const String joinFailed = 'You could not join. Try again.';
  static String sentTitle(String? name) => 'Waiting for ${_name(name)} to join';
  static String sentBody(String? name) =>
      'The invitation is in your chat. Nothing starts until ${_name(name)} '
      'joins. Your clock starts only when you tap Start.';
  static const String cancelInvitation = 'Cancel invitation';

  /// A non-breaking space before "grid.": it never stands alone on a line.
  static String startTitle(int n) =>
      'A $n-letter word is hidden in the\u00A0grid.';
  static const String startBody =
      'It can run in any direction, backwards and diagonally too. Drag '
      'across its letters when you see it.';
  static const String startClock =
      'Your clock starts when you tap Start. You have 10 minutes.';
  static const String start = 'Start';
  static const String startFailed = 'The hunt could not start. Try again.';

  // Leaving before Start: it ends for the couple.
  static const String endThisHunt = 'End this hunt';
  static const String endHuntTitle = 'End this hunt?';
  static String endHuntBody(String? name) =>
      'This ends the hunt for you and ${_name(name)}. A hunt can be ended '
      'only while neither of you has started looking.';
  static const String keepHunt = 'Keep it';
  static const String endHunt = 'End hunt';
  static const String endRefused =
      'This hunt could not be ended. It may already have begun.';

  /// The header's small line; the bold line under it is the word.
  static const String find = 'Find';
  static const String time = 'Time';
  static const String timeLeft = 'Time left';
  static const String timeUp = 'Time is up.';
  static const String guessFailed = 'That guess did not go through. Try again.';
  static const String stopLooking = 'Stop looking';
  static const String stopTitle = 'Stop looking?';
  static String stopBody(String? name) =>
      'Your hunt ends here. You will see where the word was when '
      '${_name(name)} has finished too. Nothing is scored either way.';
  static const String keepLooking = 'Keep looking';
  static const String waitFound = 'You found\u00A0it';
  static const String waitNotFound = 'You did not find it this\u00A0time';
  static String waitLine(String? name) =>
      'The result opens when ${_name(name)} has finished.';
  static const String whereItWas = 'Where it was';
  static const String withinASecond = 'Within a second of each other.';
  static const String you = 'You';
  static const String didNotFindIt = 'Did not find\u00A0it';
  static const String didNotPlay = 'Did not play';
  static const String fallbackWord = 'HUNT';
  static const String notFoundTitle = 'This hunt could not be found.';
  static const String endedTitle = 'This hunt ended before it was\u00A0played.';
  static const String endedBody =
      'Start a new one from Word Hunt whenever you like.';
  static const String notSetUpTitle = 'This hunt could not be set up.';
  static const String notSetUpBody =
      'It clears by itself within a day. Then you can start a new one.';

  // The headline (wordHuntHeadline): the four rows of its table. A
  // non-breaking space keeps each one's last words together on a line,
  // as in the wait's two titles and didNotFindIt above.
  static String headlineTogether(String? name) =>
      'You and ${_name(name)} found\u00A0it';
  static const String headlineYou = 'You found\u00A0it';
  static String headlinePartner(String? name) =>
      '${_startName(name)} found\u00A0it';
  static const String headlineNobody = 'Nobody found it this\u00A0time';

  // For a screen reader
  static const String gridLabel = 'Letter grid, 10 by 10';

  /// [row] and [column] as they are spoken: counted from 1.
  static String cellLabel(String letter, int row, int column) =>
      '$letter, row $row, column $column';
  static const String firstLetterHint =
      'Double tap the first letter of the word';
  static const String lastLetterHint = 'Double tap the last letter of the word';
  static const String missAnnounced = 'Not there.';
  static const String foundAnnounced = 'You found it.';
  static const String sampleLabel = 'A sample grid with the word LOVE marked.';

  /// [cells] are the word's, in order, counted from 0; the first and the
  /// last are spoken, counted from 1. With none, [gridLabel].
  static String placementLabel(String word, List<WordHuntCell> cells) {
    if (cells.isEmpty) return gridLabel;
    final first = cells.first;
    final last = cells.last;
    return 'The word was $word, from row ${first.row + 1}, column '
        '${first.col + 1} to row ${last.row + 1}, column ${last.col + 1}.';
  }
}
