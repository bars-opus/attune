import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What closing a chapter came to: its journey, its number, and whether
/// the journey is now complete.
typedef ThirtySixChapterClosed =
    ({String journeyId, int chapter, bool journeyCompleted});

/// The close of chapter session [sessionId] (the repository's
/// completeChapter).
///
/// Kept so the chapter's end made new by the router on the same visit --
/// after its error screen and Try again -- knows the chapter is closed,
/// and what came of it, without closing it a second time; and so a close
/// still out is waited for rather than asked twice. The screen keeps a
/// data result for one visit of its route only: on a new visit, and after
/// a failure, it drops what is kept and asks the server again.
final thirtySixChapterCloseProvider =
    FutureProvider.family<ThirtySixChapterClosed, String>((ref, sessionId) {
      return ref
          .read(thirtySixQuestionRepositoryProvider)
          .completeChapter(sessionId);
    });
