// lib/features/quiz/data/repositories/quiz_repository.dart

import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class QuizRepository {
  final SupabaseClient _supabase;

  QuizRepository(this._supabase);

  /// Saves through the save_attachment_quiz_result server function: the
  /// quiz tables have no client write policy (owner 2026-12-16: the direct
  /// writes were refused, so no result was ever saved). The server keeps the
  /// earlier result in history on a retake.
  Future<void> saveAttachmentResult({
    required String userId,
    required Map<int, int?> answers,
    required AttachmentResult result,
    required String quizType,
  }) async {
    await _supabase.rpc<void>(
      'save_attachment_quiz_result',
      params: {
        'p_answers': {
          for (final entry in answers.entries) 'Q${entry.key + 1}': entry.value,
        },
        'p_type': result.resultType,
        'p_display_name': result.displayName,
        'p_anxiety': result.anxietyScore,
        'p_avoidance': result.avoidanceScore,
      },
    );
  }
}
