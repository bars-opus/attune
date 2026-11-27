import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the player has typed on a round and not yet sent, who typed it,
/// and the question it was typed for.
@immutable
class ThirtySixAnswerDraft {
  const ThirtySixAnswerDraft({
    required this.userId,
    required this.roundId,
    required this.question,
    required this.text,
  });

  /// The account signed in when it was typed: it is given back to that
  /// account alone. Both partners play the same session and rounds, and
  /// the app has one scope for every account signed in during a run.
  final String userId;

  final String roundId;

  /// The question on screen when [text] was last edited.
  final String question;
  final String text;

  @override
  bool operator ==(Object other) =>
      other is ThirtySixAnswerDraft &&
      other.userId == userId &&
      other.roundId == roundId &&
      other.question == question &&
      other.text == text;

  @override
  int get hashCode => Object.hash(userId, roundId, question, text);
}

/// The answers being typed in a chapter session, by round id, kept outside
/// the question screen. Null when nothing is kept.
///
/// The session router draws a new question screen whenever the round's
/// question changes (its key is the round and the question), so a skip by
/// the partner while this player is typing would otherwise throw the words
/// away with the old screen. The new screen finds them here, still marked
/// with the question they were typed for, and says the question was
/// swapped. Cleared by the player's own skip, by a send that worked, and
/// when the chapter is read as ended while the question is on screen.
///
/// Kept for the app run: a player who leaves mid-answer finds the words
/// again on the same round -- that player only, never another account
/// signed in on the same phone (each draft carries its account).
///
/// One per round: words typed on one question are not lost by typing on
/// another of the same chapter (an answer removed reopens an earlier
/// question). Set to null, everything kept for the session goes at once
/// (End journey, the chapter read as ended).
final thirtySixAnswerDraftProvider =
    StateProvider.family<Map<String, ThirtySixAnswerDraft>?, String>(
      (ref, sessionId) => null,
    );

/// [drafts] with [roundId]'s words replaced by [draft], or dropped when it
/// is null. Null when nothing is left.
Map<String, ThirtySixAnswerDraft>? thirtySixDraftsWith(
  Map<String, ThirtySixAnswerDraft>? drafts,
  String roundId,
  ThirtySixAnswerDraft? draft,
) {
  final next = {...?drafts};
  if (draft == null) {
    next.remove(roundId);
  } else {
    next[roundId] = draft;
  }
  return next.isEmpty ? null : next;
}

/// Who is signed in at the moment it is called: the client's account,
/// asked each time.
///
/// Not the game's currentUserIdProvider: that reads the account once and
/// keeps it for the app run, so after a sign-out and a sign-in it still
/// names the first account (the bug opinion_providers.dart documents for
/// its own copy). A draft stamped or checked with it would reach the
/// partner who signs in next on the same phone.
final thirtySixSignedInNowProvider = Provider<String? Function()>((ref) {
  return () => ref.read(supabaseClientProvider).auth.currentUser?.id;
});
