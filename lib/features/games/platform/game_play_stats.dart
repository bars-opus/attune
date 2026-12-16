import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How often this couple has played one game, and when they last did: the
/// stats row on the game's landing page.
@immutable
class GamePlayStats {
  const GamePlayStats({required this.played, this.lastPlayed});

  /// Games of this type the two of you started, however they ended.
  final int played;

  /// The latest end or start among them, in local time. Null when [played]
  /// is 0, or when no row carried a date the client could read.
  final DateTime? lastPlayed;

  @override
  bool operator ==(Object other) =>
      other is GamePlayStats &&
      other.played == played &&
      other.lastPlayed == lastPlayed;

  @override
  int get hashCode => Object.hash(played, lastPlayed);

  @override
  String toString() =>
      'GamePlayStats(played: $played, lastPlayed: $lastPlayed)';
}

/// Folds one game's `game_sessions` rows into its stats.
///
/// "Played" means a game the two of you actually started, not one that
/// finished: Truth or Dare never marks a session completed on the server,
/// and other games end by leaving, so counting only completed rows would
/// tell a couple who has played that they have not. A row counts when it
/// was started (`started_at` set, or status active or completed), whatever
/// its end, and this user has not hidden it.
///
/// Checked 2026-12-10 against supabase/migrations: every launch game writes
/// `started_at` when play begins, so no `created_at` fallback is needed.
///   - this_or_that: accept_this_or_that_session sets started_at = now()
///     (20260934100000_this_or_that_game_hardening.sql).
///   - truth_or_dare, 36_questions: game_invite_accept sets started_at =
///     COALESCE(started_at, now()) (20261214100400_game_caller_checks.sql);
///     the apps' own accepts write it too (truth_or_dare_repository
///     acceptSession, thirty_six_question_repository
///     acceptChapterInvitation).
///   - word_hunt: word_hunt_accept_session sets started_at =
///     COALESCE(started_at, now())
///     (20260936200000_word_hunt_review_fixes_2.sql).
///   - snakes_and_ladders: snakes_accept_session sets started_at =
///     COALESCE(started_at, now()) (20260935160000_snakes_final_hardening.sql).
///   - chess: the trigger chess_session_starts sets started_at when
///     chess_accept_session makes the game active
///     (20270113100800_chess_schema_and_sessions.sql).
///   - pool: the trigger pool_session_starts sets started_at when
///     pool_accept_session makes the game active
///     (20270113100900_pool_schema_and_sessions.sql).

/// An invitation withdrawn or expired before it was accepted has no
/// started_at and is not a game played.
GamePlayStats reduceGamePlayStats(
  List<Map<String, dynamic>> rows, {
  required String? userId,
}) {
  var played = 0;
  DateTime? last;
  for (final row in rows) {
    final hidden = row['hidden_by_user_ids'];
    if (userId != null && hidden is List && hidden.contains(userId)) continue;
    final status = row['status'];
    final started =
        row['started_at'] != null ||
        status == 'active' ||
        status == 'completed';
    if (!started) continue;
    played++;
    for (final column in const ['completed_at', 'abandoned_at', 'started_at']) {
      final value = row[column];
      final at = value is String ? DateTime.tryParse(value)?.toLocal() : null;
      if (at != null && (last == null || at.isAfter(last))) last = at;
    }
  }
  return GamePlayStats(played: played, lastPlayed: last);
}

/// One game's stats for this couple, read from `game_sessions`.
///
/// Invalidated by [gameSessionEventsProvider] when a session of the couple's
/// changes, and by the landing page when it is in front again. Auto-disposed,
/// so a landing page opened later reads afresh.
final gamePlayStatsProvider = FutureProvider.autoDispose
    .family<GamePlayStats, String>((ref, gameType) async {
      final userId = ref.watch(currentUserIdProvider);
      final relationshipId = await ref.watch(
        currentRelationshipIdProvider.future,
      );
      if (relationshipId == null) return const GamePlayStats(played: 0);

      final rows = await ref
          .read(supabaseClientProvider)
          .from('game_sessions')
          .select(
            'status, started_at, completed_at, abandoned_at, '
            'hidden_by_user_ids',
          )
          .eq('relationship_id', relationshipId)
          .eq('game_type', gameType)
          .not('status', 'in', '(invited,declined)');
      return reduceGamePlayStats(rows, userId: userId);
    });
