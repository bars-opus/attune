import 'dart:async';

import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The requests a round's screens make -- the truth, the dare and the
/// partner watching -- moved here so a test can stand in for them.
///
/// Each is the request those screens made themselves before: the same
/// table, columns, filters and parameters. Nothing about what is sent
/// changed in the move.

/// Calls submit_truth_or_dare_answer; returns its result map.
///
/// The one place the answer RPC is named. It writes only the caller's own
/// answer column (derived from auth.uid() on the server) and closes the
/// round when the turn player's answer is in. On success the map is
/// `{ok: true, existing: bool, both_answered: bool}`; on a refusal it is
/// `{error: true, code: ...}`.
final truthOrDareSubmitAnswerProvider = Provider<
  Future<Map<String, dynamic>> Function({
    required String roundId,
    required String answer,
  })
>((ref) {
  return ({required String roundId, required String answer}) async {
    final result = await ref
        .read(supabaseClientProvider)
        .rpc(
          'submit_truth_or_dare_answer',
          params: {'p_round_id': roundId, 'p_answer': answer},
        );
    return Map<String, dynamic>.from(result as Map);
  };
});

/// Calls mark_truth_or_dare_dare_done: the doer says the dare is done
/// (20270113100100). Returns the RPC's map: `{ok: true, existing: bool}`
/// or `{error: true, code: ...}`.
final truthOrDareMarkDareDoneProvider = Provider<
  Future<Map<String, dynamic>> Function({required String roundId})
>((ref) {
  return ({required String roundId}) async {
    final result = await ref
        .read(supabaseClientProvider)
        .rpc('mark_truth_or_dare_dare_done', params: {'p_round_id': roundId});
    return Map<String, dynamic>.from(result as Map);
  };
});

/// Calls confirm_truth_or_dare_dare: the partner's "Yes, they did it"
/// ([didIt] true: the round ends and the game moves on) or "Not yet" (the
/// dare is open again). Returns the RPC's map.
final truthOrDareConfirmDareProvider = Provider<
  Future<Map<String, dynamic>> Function({
    required String roundId,
    required bool didIt,
  })
>((ref) {
  return ({required String roundId, required bool didIt}) async {
    final result = await ref
        .read(supabaseClientProvider)
        .rpc(
          'confirm_truth_or_dare_dare',
          params: {'p_round_id': roundId, 'p_did_it': didIt},
        );
    return Map<String, dynamic>.from(result as Map);
  };
});

/// Reads the round and the session again, so the session router above a
/// round's screen shows what comes next. Through the container rather than
/// a widget's ref: by the time a request comes back the router may already
/// have put the next screen in this one's place.
///
/// The re-read is the player's own (a write of theirs worked, or the round
/// they were watching closed), so the router is told first: a re-read of
/// this kind that fails shows its error with Try again, not this screen
/// with its controls given back.
void refreshTruthOrDareRound(ProviderContainer container, String sessionId) {
  gameWriteLanded(container, sessionId, [
    truthOrDareSessionRoundsProvider(sessionId),
    truthOrDareSessionProvider(sessionId),
  ]);
}

/// Counts the writes in a game that worked, each followed by a re-read the
/// player caused: the platform's count, which the session router's gate
/// listens to. Until such a re-read has landed, a failure of it is its
/// error screen, not the last screen kept. (A refresh the player did not
/// cause -- a live event -- that fails still keeps the last screen and what
/// was typed into it.)
final truthOrDareWriteLandedProvider = gameWriteLandedProvider;

/// Tells the router a write in [sessionId] worked: call it before the
/// re-read is asked for.
void markTruthOrDareWriteLanded(ProviderContainer container, String sessionId) {
  markGameWriteLanded(container, sessionId);
}

/// Marks a preset prompt seen once its round is saved (the envelope has
/// opened to it), best-effort.
///
/// The round is already saved by the time this runs, so a failure here
/// changes nothing the player sees: the prompt may come up again in a
/// later game, which is all "seen" guards against.
Future<void> markTruthOrDarePromptSeen(
  ProviderContainer container, {
  required String roundId,
  required bool isCustom,
}) async {
  if (isCustom) return;
  try {
    final relationshipId = await container.read(
      currentRelationshipIdProvider.future,
    );
    if (relationshipId == null) return;
    final questionId = await container.read(
      truthOrDareRoundQuestionIdProvider,
    )(roundId);
    // No catalogue prompt on the round (a partner's own): nothing to mark.
    if (questionId == null) return;
    await container
        .read(truthOrDareRepositoryProvider)
        .markQuestionSeen(
          relationshipId: relationshipId,
          questionId: questionId,
          isCustom: isCustom,
        );
  } catch (_) {
    // Best-effort, as above.
  }
}

/// Whether the round is still being read again after a write: a round's
/// screen keeps its controls quiet until it is not. A re-read that failed
/// has not settled: only one that brought the round back opens them.
bool truthOrDareRoundRereading(ProviderContainer container, String sessionId) {
  return gameRereading(
    container.read(truthOrDareSessionRoundsProvider(sessionId)),
  );
}

/// The round's question id, read back for marking a preset prompt seen:
/// null when the round plays a partner's own prompt.
final truthOrDareRoundQuestionIdProvider =
    Provider<Future<String?> Function(String roundId)>((ref) {
      return (roundId) async {
        final row =
            await ref
                .read(supabaseClientProvider)
                .from('game_session_rounds')
                .select('question_id')
                .eq('id', roundId)
                .single();
        return row['question_id'] as String?;
      };
    });
