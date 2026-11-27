import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What closing a chapter came to: its journey, its number, and whether
/// the journey is now complete.
typedef ThirtySixChapterClosed =
    ({String journeyId, int chapter, bool journeyCompleted});

/// The close of chapter session [sessionId] (the repository's
/// completeChapter), asked once per session for the app run.
///
/// Kept so the chapter's end drawn again for the same chapter -- its
/// screen made new by the router, after its error screen and Try again,
/// or opened again -- knows the chapter is closed, and what came of it,
/// without closing it a second time. A close that failed is dropped by the
/// screen before it asks again.
final thirtySixChapterCloseProvider =
    FutureProvider.family<ThirtySixChapterClosed, String>((ref, sessionId) {
      return ref
          .read(thirtySixQuestionRepositoryProvider)
          .completeChapter(sessionId);
    });
