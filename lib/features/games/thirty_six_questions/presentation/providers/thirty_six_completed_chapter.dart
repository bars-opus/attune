import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The id of the newest completed session of [chapter] in [journeyId], or
/// null when there is none.
///
/// For a chapter the journey says is completed when the chapter list
/// (getJourneyChapters, the newest session per chapter) shows another
/// session of it: a replay, or a try that was abandoned, hides the one
/// that was completed there. A seam a test can stand in for.
final thirtySixCompletedChapterReaderProvider = Provider<
  Future<String?> Function({required String journeyId, required int chapter})
>((ref) {
  return ({required journeyId, required chapter}) async {
    final row =
        await ref
            .read(supabaseClientProvider)
            .from('game_sessions')
            .select('id')
            .eq('journey_id', journeyId)
            .eq('game_type', '36_questions')
            .eq('chapter', chapter)
            .eq('status', 'completed')
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle();
    return row?['id'] as String?;
  };
});
