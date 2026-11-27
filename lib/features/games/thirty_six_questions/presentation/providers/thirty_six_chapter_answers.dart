import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One chapter session, read for its answers screen: the same read as
/// thirtySixChapterSnapshotProvider, kept apart from it.
///
/// The answers open over the game (See answers so far, View answers),
/// where the session router is still watching the chapter. Their session
/// gate drops what it stands on as it opens, during a build: had that been
/// the router's read, the router under it would be marked to build again
/// in the middle of another's build, and the end of a chapter read again
/// for nothing.
final thirtySixChapterAnswersProvider =
    FutureProvider.family<ThirtySixChapterSnapshot?, String>((ref, sessionId) {
      return ref.read(thirtySixChapterReaderProvider)(sessionId);
    });
