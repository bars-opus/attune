import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the player has typed on a round and not yet sent, and the question
/// it was typed for.
@immutable
class ThirtySixAnswerDraft {
  const ThirtySixAnswerDraft({
    required this.roundId,
    required this.question,
    required this.text,
  });

  final String roundId;

  /// The question on screen when [text] was last edited.
  final String question;
  final String text;

  @override
  bool operator ==(Object other) =>
      other is ThirtySixAnswerDraft &&
      other.roundId == roundId &&
      other.question == question &&
      other.text == text;

  @override
  int get hashCode => Object.hash(roundId, question, text);
}

/// The answer being typed in a chapter session, kept outside the question
/// screen.
///
/// The session router draws a new question screen whenever the round's
/// question changes (its key is the round and the question), so a skip by
/// the partner while this player is typing would otherwise throw the words
/// away with the old screen. The new screen finds them here, still marked
/// with the question they were typed for, and says the question was
/// swapped. Cleared by the player's own skip and by a send that worked.
///
/// Kept for the app run: a player who leaves mid-answer finds the words
/// again on the same round.
final thirtySixAnswerDraftProvider =
    StateProvider.family<ThirtySixAnswerDraft?, String>(
      (ref, sessionId) => null,
    );
