import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/thirty_six_questions/data/models/thirty_six_question_chapter.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_answer_draft.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The reads a 36 Questions chapter's screens stand on, each behind a seam
/// a test can stand in for. The repository is left as it is: these are
/// the reads it has no single call for.

/// Reads one chapter session whole, as the account signed in now sees it.
/// Null when there is none, it is not a 36 Questions session, or nobody is
/// signed in.
///
/// Three reads: the game_sessions row by id, its game_session_rounds rows
/// by round_number, and the thirty_six_question_answers rows of those
/// rounds the viewer may read -- their own, and their partner's once a
/// round is revealed (policy answers_partner_read).
final thirtySixChapterReaderProvider =
    Provider<Future<ThirtySixChapterSnapshot?> Function(String sessionId)>((
      ref,
    ) {
      return (sessionId) async {
        // Who is signed in now, never the game's cached id: after a
        // sign-out and a sign-in on the same phone that still names the
        // first account, and the second would read the chapter as them.
        final viewerId = ref.read(thirtySixSignedInNowProvider)();
        if (viewerId == null) return null;
        final supabase = ref.read(supabaseClientProvider);
        final session =
            await supabase
                .from('game_sessions')
                .select('*')
                .eq('id', sessionId)
                .maybeSingle();
        if (session == null || session['game_type'] != '36_questions') {
          return null;
        }
        final rounds = await supabase
            .from('game_session_rounds')
            .select('*')
            .eq('session_id', sessionId)
            .order('round_number', ascending: true);
        final roundIds = [for (final round in rounds) round['id'] as String];
        final answers =
            roundIds.isEmpty
                ? const <Map<String, dynamic>>[]
                : await supabase
                    .from('thirty_six_question_answers')
                    .select('*')
                    .inFilter('round_id', roundIds);
        // Answer ahead: which reveals the viewer has seen. Unknown (a failed
        // read) replays nothing.
        Set<String>? seen;
        try {
          final play = await supabase.rpc(
            'thirty_six_play_state',
            params: {'p_session_id': sessionId},
          );
          if (play is Map && play['seen_round_ids'] is List) {
            seen = {
              for (final id in play['seen_round_ids'] as List) id.toString(),
            };
          }
        } catch (_) {
          seen = null;
        }
        return ThirtySixChapterSnapshot.fromRows(
          session: session,
          rounds: rounds,
          answers: answers,
          viewerId: viewerId,
          seenRoundIds: seen,
        );
      };
    });

/// One chapter session, read through [thirtySixChapterReaderProvider].
final thirtySixChapterSnapshotProvider =
    FutureProvider.family<ThirtySixChapterSnapshot?, String>((ref, sessionId) {
      return ref.read(thirtySixChapterReaderProvider)(sessionId);
    });

/// Where the couple stands, for the landing page.
///
/// The journey in progress and its chapters; the chapter in play is the
/// invited or active one, the journey's next chapter first (a replayed
/// chapter is taken when it is the only one in play). Its read failing
/// leaves [ThirtySixStanding.open] null and its session still named. With
/// no journey in progress, the newest journey, read again.
final thirtySixStandingProvider = FutureProvider<ThirtySixStanding>((
  ref,
) async {
  final relationshipId = await ref.read(currentRelationshipIdProvider.future);
  if (relationshipId == null) return const ThirtySixStanding();
  final repository = ref.read(thirtySixQuestionRepositoryProvider);

  final journey = await repository.getActiveJourney(relationshipId);
  if (journey == null) {
    final journeys = await ref.refresh(thirtySixJourneysProvider.future);
    return ThirtySixStanding(
      lastJourney: journeys.isEmpty ? null : journeys.first,
    );
  }

  final chapters = await repository.getJourneyChapters(journey.id);
  final inPlay = chapters.where(
    (chapter) => chapter.isInvited || chapter.isActive,
  );
  ThirtySixQuestionChapter? playing;
  for (final chapter in inPlay) {
    if (chapter.chapterNumber == journey.nextChapter) playing = chapter;
  }
  playing ??= inPlay.isEmpty ? null : inPlay.first;
  if (playing == null) {
    return ThirtySixStanding(journey: journey, chapters: chapters);
  }

  ThirtySixChapterSnapshot? open;
  try {
    open = await ref.read(thirtySixChapterReaderProvider)(playing.sessionId);
  } catch (error) {
    // Left null: the landing page still opens the chapter, and its own
    // screen reads it.
    debugPrint('36 Questions: the chapter in play did not read: $error');
  }
  return ThirtySixStanding(
    journey: journey,
    chapters: chapters,
    openSessionId: playing.sessionId,
    open: open,
  );
});

/// What this visit of a chapter knows: begun, and the round being looked
/// at. Forgotten once no screen of the chapter is listening.
final thirtySixVisitProvider = StateProvider.autoDispose
    .family<ThirtySixVisit, String>((ref, sessionId) => const ThirtySixVisit());

/// session_game_round_state: true only when the partner has answered the
/// first round not answered by each, and the player has not. Null when it
/// cannot be told.
///
/// The partner's answer row cannot be read before the round is revealed,
/// so this is the one way to know. The function answers for the couple's
/// first round not revealed, not for the player's: when the player has not
/// answered that round, it is their [ThirtySixChapterSnapshot.openRound],
/// so `true` is always about the question the player is on. `false` does
/// NOT mean the partner has not answered the player's current question:
/// a player ahead of their partner gets `false` about a round they have
/// already answered. Null when the read fails, or no round is left
/// unrevealed.
final thirtySixPartnerAnsweredProvider =
    Provider<Future<bool?> Function(String sessionId)>((ref) {
      return (sessionId) async {
        try {
          final result = await ref
              .read(supabaseClientProvider)
              .rpc(
                'session_game_round_state',
                params: {'p_session_id': sessionId},
              );
          return thirtySixPartnerAnsweredFrom(result);
        } catch (error) {
          debugPrint('36 Questions: session_game_round_state failed: $error');
          return null;
        }
      };
    });

/// What [thirtySixPartnerAnsweredProvider] makes of the function's result:
/// its one row `(viewer_answered, partner_answered)`, or none.
bool? thirtySixPartnerAnsweredFrom(Object? result) {
  if (result is! List || result.isEmpty) return null;
  final first = result.first;
  if (first is! Map) return null;
  final viewer = first['viewer_answered'];
  final partner = first['partner_answered'];
  if (viewer is! bool || partner is! bool) return null;
  return partner && !viewer;
}

/// The landing page's Join failed for this session: the invitation opens
/// with its failure line already showing, and clears this.
final thirtySixJoinFailedProvider = StateProvider.family<bool, String>(
  (ref, sessionId) => false,
);

/// A write of the player's worked: the router is told, then the chapter is
/// read again. Through the container: by the time the write comes back the
/// screen that made it may be gone.
void refreshThirtySixChapter(ProviderContainer container, String sessionId) {
  markGameWriteLanded(container, sessionId);
  container.invalidate(thirtySixChapterSnapshotProvider(sessionId));
}

/// Still being read again after a write: a screen keeps its controls quiet
/// until it is not. Only data settles it.
bool thirtySixChapterRereading(ProviderContainer container, String sessionId) {
  return gameRereading(
    container.read(thirtySixChapterSnapshotProvider(sessionId)),
  );
}
