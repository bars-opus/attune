import 'dart:async';

import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:flutter/widgets.dart';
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

/// The swap's direct update of the round row to a truth.
final truthOrDareSwapRoundProvider = Provider<
  Future<void> Function({
    required String roundId,
    required Map<String, dynamic> values,
  })
>((ref) {
  return ({
    required String roundId,
    required Map<String, dynamic> values,
  }) async {
    await ref
        .read(supabaseClientProvider)
        .from('game_session_rounds')
        .update(values)
        .eq('id', roundId);
  };
});

/// Emits the round row as it changes, for the watcher.
///
/// Subscribes with a single callback, as the watching screen did: a
/// realtime stream of the one row, an empty event skipped. Its errors are
/// handed on into this stream rather than left uncaught; the watcher lets
/// them be, and the router's own live update still covers the round.
final truthOrDareRoundStreamProvider = StreamProvider.autoDispose
    .family<Map<String, dynamic>, String>((ref, roundId) {
      final rows = StreamController<Map<String, dynamic>>();
      final subscription = ref
          .read(supabaseClientProvider)
          .from('game_session_rounds')
          .stream(primaryKey: ['id'])
          .eq('id', roundId)
          .listen((event) {
            if (event.isNotEmpty) rows.add(event.first);
          });
      // Set on the subscription, not passed to listen: the one-callback
      // listen is what the realtime client is asked, and stays so.
      subscription.onError(rows.addError);
      ref.onDispose(() {
        subscription.cancel();
        rows.close();
      });
      return rows.stream;
    });

/// How many swaps the player has used in the game: the session's
/// `skips_used_a` or `skips_used_b`.
final truthOrDareSkipsUsedProvider = Provider<
  Future<int> Function({required String sessionId, required bool isPartnerA})
>((ref) {
  return ({required String sessionId, required bool isPartnerA}) async {
    final session =
        await ref
            .read(supabaseClientProvider)
            .from('game_sessions')
            .select('skips_used_a, skips_used_b')
            .eq('id', sessionId)
            .single();
    return isPartnerA
        ? (session['skips_used_a'] as int? ?? 0)
        : (session['skips_used_b'] as int? ?? 0);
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
  markTruthOrDareWriteLanded(container, sessionId);
  container.invalidate(truthOrDareSessionRoundsProvider(sessionId));
  container.invalidate(truthOrDareSessionProvider(sessionId));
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

/// Marks a preset prompt seen once its round is answered, best-effort.
///
/// The answer is already saved by the time this runs, so a failure here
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

/// Whether [context]'s screen was opened as its own route, by name, rather
/// than drawn by the session router: only then does a round's screen hand
/// back to the router itself once the round has moved on.
bool openedAsOwnTruthOrDareRoute(BuildContext context) {
  final name = ModalRoute.of(context)?.settings.name;
  return name == 'truthReveal' || name == 'dareReveal';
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
