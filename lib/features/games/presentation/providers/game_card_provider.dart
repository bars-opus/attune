import 'dart:async';

import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_play_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The live state a chat game card renders.
///
/// The card's label is NOT stored on the message row. One message exists
/// per game for the life of that game, and it must read "Let's play" on
/// Monday and "You won" on Friday without a second bubble appearing. So
/// the row carries only game_session_id, and this watches the session.
class GameCardState {
  const GameCardState({
    required this.gameType,
    required this.status,
    required this.currentTurnUserId,
    required this.winnerUserId,
    required this.currentRound,
    required this.totalRounds,
    this.viewerAnswered,
    this.partnerAnswered,
    this.answeredCount,
    this.partnerAnsweredCount,
    this.viewerLockedIn,
    this.revealUnseen,
    this.unseenReveals,
  });

  GameCardState withRoundState({
    required bool? viewerAnswered,
    required bool? partnerAnswered,
  }) {
    return GameCardState(
      gameType: gameType,
      status: status,
      currentTurnUserId: currentTurnUserId,
      winnerUserId: winnerUserId,
      currentRound: currentRound,
      totalRounds: totalRounds,
      viewerAnswered: viewerAnswered,
      partnerAnswered: partnerAnswered,
      answeredCount: answeredCount,
      partnerAnsweredCount: partnerAnsweredCount,
      viewerLockedIn: viewerLockedIn,
      revealUnseen: revealUnseen,
      unseenReveals: unseenReveals,
    );
  }

  /// This or That's own state (`this_or_that_play_state`, 20270113100500):
  /// how far each partner is through the ten, whether the viewer has
  /// locked in, and whether the viewer has watched the reveal yet.
  GameCardState withThisOrThatPlayState(Map<String, dynamic> json) {
    final play = ThisOrThatPlayState.fromJson(json);
    return GameCardState(
      gameType: gameType,
      status: status,
      currentTurnUserId: currentTurnUserId,
      winnerUserId: winnerUserId,
      currentRound: currentRound,
      totalRounds: totalRounds,
      viewerAnswered: viewerAnswered,
      partnerAnswered: partnerAnswered,
      answeredCount: play.myAnsweredCount,
      partnerAnsweredCount: play.partnerAnsweredCount,
      viewerLockedIn: play.iLockedIn,
      revealUnseen: !play.revealSeen,
      unseenReveals: unseenReveals,
    );
  }

  /// 36 Questions' answer ahead (`thirty_six_play_state`, 20270113100600):
  /// how many revealed answers the viewer has not read yet.
  GameCardState withThirtySixPlayState(Map<String, dynamic> json) {
    return GameCardState(
      gameType: gameType,
      status: status,
      currentTurnUserId: currentTurnUserId,
      winnerUserId: winnerUserId,
      currentRound: currentRound,
      totalRounds: totalRounds,
      viewerAnswered: viewerAnswered,
      partnerAnswered: partnerAnswered,
      answeredCount: answeredCount,
      partnerAnsweredCount: partnerAnsweredCount,
      viewerLockedIn: viewerLockedIn,
      revealUnseen: revealUnseen,
      unseenReveals: (json['unseen_reveals'] as num?)?.toInt(),
    );
  }

  final String gameType;
  final String status;
  final String? currentTurnUserId;
  final String? winnerUserId;
  final int? currentRound;
  final int? totalRounds;

  /// For session games only (Mirror, Sliding Scale, Scenario), which have
  /// no turn order: both partners answer the same round independently.
  /// Null for every other game, and while still loading.
  final bool? viewerAnswered;
  final bool? partnerAnswered;

  /// This or That only (all at once); null for every other game, and when
  /// the play state could not be read.
  final int? answeredCount;
  final int? partnerAnsweredCount;
  final bool? viewerLockedIn;
  final bool? revealUnseen;

  /// 36 Questions only: revealed answers the viewer has not read yet; null
  /// for other games and when it could not be read.
  final int? unseenReveals;

  static GameCardState fromRow(Map<String, dynamic> row) {
    return GameCardState(
      gameType: (row['game_type'] as String?) ?? '',
      status: (row['status'] as String?) ?? '',
      currentTurnUserId: row['current_turn_user_id'] as String?,
      winnerUserId: row['winner_user_id'] as String?,
      currentRound: (row['current_round'] as num?)?.toInt(),
      totalRounds: (row['total_rounds'] as num?)?.toInt(),
    );
  }
}

/// Streams one game session.
///
/// A stream rather than a future: the whole point of the card is that the
/// partner's move changes it without the reader doing anything. Supabase's
/// .stream() gives the initial row and every update on one subscription.
///
/// autoDispose, and this matters: a chat page loads 50 messages, so a
/// conversation with a long game history would otherwise hold a websocket
/// subscription per card for the rest of the session -- every one of them
/// still streaming after the card scrolled out of sight. They are released
/// when no card is watching.
///
/// The 30-second keep-alive stops the opposite problem: scrolling a card
/// off and straight back on would tear down and rebuild its subscription
/// each time, which is slower and noisier than holding it briefly.
final gameCardProvider = StreamProvider.autoDispose
    .family<GameCardState?, String>((ref, sessionId) {
      final link = ref.keepAlive();
      Timer? expiry;

      ref.onCancel(() {
        expiry = Timer(const Duration(seconds: 30), link.close);
      });
      ref.onResume(() {
        expiry?.cancel();
        expiry = null;
      });
      ref.onDispose(() => expiry?.cancel());

      final supabase = ref.watch(supabaseClientProvider);
      // Read for the account signed in: viewerAnswered and partnerAnswered
      // are the viewer's, so another account gets its own card.
      ref.watch(currentUserIdProvider);

      // Watches the ROUNDS as well as the session.
      //
      // Answering writes to game_session_rounds; the game_sessions row
      // does not change. Streaming only the session meant the card
      // computed its label once when it first built and never again --
      // so "Round 1/10" stayed on screen no matter who answered, and the
      // partner was never told it was their turn.
      //
      // Merged rather than chained so either table moving refreshes the
      // card.
      final sessionRows = supabase
          .from('game_sessions')
          .stream(primaryKey: ['id'])
          .eq('id', sessionId);

      final roundRows = supabase
          .from('game_session_rounds')
          .stream(primaryKey: ['id'])
          .eq('session_id', sessionId);

      Future<GameCardState?> load(List<Map<String, dynamic>> rows) async {
        if (rows.isEmpty) return null;
        var state = GameCardState.fromRow(rows.first);

        // This or That carries its own progress: each partner answers all
        // ten privately, then locks in. A failed read keeps the plain
        // labels.
        if (state.gameType == 'this_or_that' &&
            (state.status == 'active' || state.status == 'completed')) {
          try {
            final play = await supabase.rpc(
              'this_or_that_play_state',
              params: {'p_session_id': sessionId},
            );
            if (play is Map) {
              state = state.withThisOrThatPlayState(
                Map<String, dynamic>.from(play),
              );
            }
          } catch (_) {
            // The round-count label stands in.
          }
        }

        // 36 Questions: answers that revealed while the viewer was on a
        // later question come first. A chapter is played while invited too.
        if (state.gameType == '36_questions' &&
            (state.status == 'active' || state.status == 'invited')) {
          try {
            final play = await supabase.rpc(
              'thirty_six_play_state',
              params: {'p_session_id': sessionId},
            );
            if (play is Map) {
              state = state.withThirtySixPlayState(
                Map<String, dynamic>.from(play),
              );
            }
          } catch (_) {
            // The usual label stands in.
          }
        }

        // Asked for every game that does NOT carry its own turn. Only
        // Paint Ball sets current_turn_user_id; a list of game types
        // here would silently exclude every game added after it.
        if (state.status != 'active' || state.currentTurnUserId != null) {
          return state;
        }

        try {
          final result = await supabase.rpc(
            'session_game_round_state',
            params: {'p_session_id': sessionId},
          );
          if (result is List && result.isNotEmpty) {
            final row = Map<String, dynamic>.from(result.first as Map);
            return state.withRoundState(
              viewerAnswered: row['viewer_answered'] as bool?,
              partnerAnswered: row['partner_answered'] as bool?,
            );
          }
        } catch (_) {
          // Falls back to the round-count label rather than blanking the
          // card: a failed read must not remove a live game from the
          // conversation.
        }
        return state;
      }

      // The rounds stream carries no session row, so a round change
      // re-reads the session it belongs to rather than trying to build a
      // card from a round.
      List<Map<String, dynamic>>? latestSession;

      final controller = StreamController<GameCardState?>();

      final sessionSub = sessionRows.listen((rows) async {
        latestSession = rows;
        final next = await load(rows);
        if (!controller.isClosed) controller.add(next);
      }, onError: (Object error, StackTrace stack) {
        if (!controller.isClosed) controller.addError(error, stack);
      });

      final roundSub = roundRows.listen((_) async {
        final rows = latestSession;
        if (rows == null) return;
        final next = await load(rows);
        if (!controller.isClosed) controller.add(next);
      }, onError: (Object error, StackTrace stack) {
        if (!controller.isClosed) controller.addError(error, stack);
      });

      ref.onDispose(() {
        unawaited(sessionSub.cancel());
        unawaited(roundSub.cancel());
        unawaited(controller.close());
      });

      return controller.stream;
    });

/// The games where both partners answer the same round independently,
/// so there is no turn to read from the session row.
///
/// Kept for tests and callers that need to name them; the card no longer
/// gates on it, because a list of game types is a thing to forget when a
/// game is added, and forgetting it makes a card silently useless.
bool isSessionGame(String gameType) =>
    gameType == 'mirror' ||
    gameType == 'sliding_scale' ||
    gameType == 'scenario';
