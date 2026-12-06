import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Asks the server to mark a round answered by each, if it is:
/// `mark_thirty_six_round_complete`, as the repository's submitAnswer calls
/// it after the answer.
///
/// The function checks both answers itself and does nothing otherwise, so
/// it can be asked again at no cost. The wait asks it for its round: an
/// answer whose mark failed after the answer went in leaves a round both
/// have answered that nobody can answer again, and nothing else marks it.
/// A seam a test stands in for; it throws what the call throws.
final thirtySixRoundMarkProvider = Provider<Future<void> Function(String)>((
  ref,
) {
  return (roundId) async {
    await ref
        .read(supabaseClientProvider)
        .rpc('mark_thirty_six_round_complete', params: {'p_round_id': roundId});
  };
});
