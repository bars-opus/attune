import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Each chapter's completed session in a journey: chapter number to the
/// session's id, the newest made of each (as the chapter list orders them).
///
/// journeyChaptersProvider keeps only the newest session of each chapter,
/// and a completed chapter can sit behind a newer one of the same number
/// (one that was abandoned, or an invitation made again): its answers are
/// still the couple's, and are opened from here.
final thirtySixCompletedChaptersProvider =
    FutureProvider.family<Map<int, String>, String>((ref, journeyId) async {
      final rows = await ref
          .read(supabaseClientProvider)
          .from('game_sessions')
          .select('id, chapter')
          .eq('journey_id', journeyId)
          .eq('game_type', '36_questions')
          .eq('status', 'completed')
          .order('created_at', ascending: false);
      final byChapter = <int, String>{};
      for (final row in rows) {
        final chapter = row['chapter'];
        final id = row['id'];
        if (chapter is int && id is String) {
          byChapter.putIfAbsent(chapter, () => id);
        }
      }
      return byChapter;
    });
