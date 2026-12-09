import 'package:attune/features/games/session_games/data/models/session_game_question.dart';
import 'package:attune/features/games/session_games/data/models/session_game_round.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A round's answers, readable only once both partners have submitted.
class RevealedRound {
  const RevealedRound({
    required this.answerA,
    required this.answerB,
    required this.bothAnswered,
  });

  /// Null until [bothAnswered] — the server withholds them, the client
  /// does not merely hide them.
  final String? answerA;
  final String? answerB;
  final bool bothAnswered;
}

/// Data access shared by Mirror, Sliding Scale and Scenario.
class SessionGameRepository {
  SessionGameRepository({SupabaseClient? client}) : _client = client;

  final SupabaseClient? _client;
  SupabaseClient get _safeClient => _client ?? Supabase.instance.client;

  Future<List<SessionGameQuestion>> fetchQuestions({
    required String gameType,
    required int limit,
  }) async {
    final rows = await _safeClient
        .from('game_questions')
        .select()
        .eq('game_type', gameType)
        .eq('active', true)
        // created_at alone is a total tie: every seeded row of a given
        // game_type is inserted by a single statement, so they all share
        // one now() value. `id` breaks the tie so the LIMIT is genuinely
        // deterministic. This does NOT provide variety — the ordering is
        // fixed per row, so every couple gets the same top-N questions
        // in the same order, every session, forever. Real variety needs
        // a separate mechanism: randomised selection, or extending
        // game_questions_seen (today: this_or_that, truth_or_dare only)
        // to cover mirror, sliding_scale and scenario. Deliberately out
        // of scope here.
        .order('created_at')
        .order('id')
        .limit(limit);

    return rows
        .map(
          (row) => SessionGameQuestion.fromRow(Map<String, dynamic>.from(row)),
        )
        .toList();
  }

  /// Reads a round's answers through the reveal gate.
  ///
  /// Deliberately an RPC, not a table select. game_session_rounds' RLS
  /// grants relationship members access to the whole row and checks
  /// both_answered only inside RPCs, so a direct select would let a
  /// partner read the other's answer before reveal — the mechanic §8.4
  /// calls non-negotiable. get_revealed_round returns nulls until both
  /// have submitted.
  Future<RevealedRound> fetchRevealedRound(String roundId) async {
    final rows = await _safeClient.rpc(
      'get_revealed_round',
      params: {'p_round_id': roundId},
    );

    final list = rows as List<dynamic>;
    if (list.isEmpty) {
      return const RevealedRound(
        answerA: null,
        answerB: null,
        bothAnswered: false,
      );
    }
    final row = Map<String, dynamic>.from(list.first as Map);
    return RevealedRound(
      answerA: row['answer_a'] as String?,
      answerB: row['answer_b'] as String?,
      bothAnswered: row['both_answered'] as bool? ?? false,
    );
  }

  /// Creates a session and its rounds, or joins one already in progress.
  ///
  /// Looks up an existing non-completed session for this
  /// (relationship_id, game_type) pair first — same shape as
  /// ThisOrThatRepository.createSession. Without this, two partners each
  /// opening the game independently create two separate sessions: each
  /// has exactly one writer, both_answered can never flip on either one,
  /// and both partners wait forever. Only when no such session exists is
  /// a new one inserted.
  ///
  /// Questions are fetched BEFORE the session row is inserted. The old
  /// order committed a session, then fetched, then threw if nothing came
  /// back — stranding a zero-round session the user could neither play
  /// nor clear.
  ///
  /// total_rounds is derived from the questions actually returned, never
  /// from a caller's argument. Sliding Scale has only 6 seeded
  /// questions, so a caller asking for 8 would have written
  /// total_rounds = 8 against 6 real rounds and stranded the controller
  /// on round 7.
  Future<String> createSession({
    required String relationshipId,
    required String initiatorId,
    required String gameType,
    required String partnerId,
  }) async {
    // The couple's open session of this game, opened; null when none.
    Future<String?> openExisting() async {
      final existingSession =
          await _safeClient
              .from('game_sessions')
              .select('id, status, total_rounds')
              .eq('relationship_id', relationshipId)
              .eq('game_type', gameType)
              .inFilter('status', ['invited', 'active'])
              // One row at most: the database keeps one open session per
              // couple and game (20261214100200); a read never throws on
              // two.
              .order('created_at', ascending: false)
              .limit(1)
              .maybeSingle();
      if (existingSession == null) return null;
      final sessionId = existingSession['id'] as String;

      // An invitation sent from the composer is a session row and
      // nothing else: game_invite_create deliberately does not know what
      // a round is. Opening it is what accepts it and builds the rounds,
      // which is why this cannot just hand the id back.
      if (existingSession['status'] == 'invited') {
        await _activateInvitedSession(
          sessionId: sessionId,
          gameType: gameType,
          initiatorId: initiatorId,
          partnerId: partnerId,
        );
      }
      return sessionId;
    }

    final existingId = await openExisting();
    if (existingId != null) return existingId;

    const requestedRounds = 8;

    final questions = await fetchQuestions(
      gameType: gameType,
      limit: requestedRounds,
    );

    if (questions.isEmpty) {
      throw StateError('No questions available for $gameType');
    }

    final Map<String, dynamic> session;
    try {
      session =
          await _safeClient
              .from('game_sessions')
              .insert({
                'relationship_id': relationshipId,
                'initiator_id': initiatorId,
                'game_type': gameType,
                'tone': 'connecting',
                'status': 'active',
                'total_rounds': questions.length,
              })
              .select('id')
              .single();
    } on PostgrestException catch (error) {
      // One open session per couple and game (20261214100200): the
      // partner's Start won the same second. Theirs is the game; it is
      // opened the way an existing session is opened above.
      if (error.code != '23505') rethrow;
      final winnerId = await openExisting();
      if (winnerId == null) rethrow;
      return winnerId;
    }

    final sessionId = session['id'] as String;

    await _safeClient.from('game_session_rounds').insert([
      for (var i = 0; i < questions.length; i++)
        {
          'session_id': sessionId,
          'round_number': i + 1,
          'question_id': questions[i].id,
          // Mirror alternates the subject so each partner is guessed
          // about half the time. Null for the other games, which have
          // no subject.
          if (gameType == 'mirror')
            'active_partner_id': i.isEven ? initiatorId : partnerId,
        },
    ]);

    return sessionId;
  }

  /// Turns an accepted invitation into a playable session.
  ///
  /// The invite path creates the session row alone, so the rounds and
  /// the questions behind them are built here, on first open. Idempotent
  /// on the rounds: two partners opening at once must not each insert a
  /// set, so an existing round means the work is already done.
  Future<void> _activateInvitedSession({
    required String sessionId,
    required String gameType,
    required String initiatorId,
    required String partnerId,
  }) async {
    final existingRounds = await _safeClient
        .from('game_session_rounds')
        .select('id')
        .eq('session_id', sessionId)
        .limit(1);

    if ((existingRounds as List).isEmpty) {
      final questions = await fetchQuestions(gameType: gameType, limit: 8);
      if (questions.isEmpty) {
        throw StateError('No questions available for $gameType');
      }

      await _safeClient.from('game_session_rounds').insert([
        for (var i = 0; i < questions.length; i++)
          {
            'session_id': sessionId,
            'round_number': i + 1,
            'question_id': questions[i].id,
            if (gameType == 'mirror')
              'active_partner_id': i.isEven ? initiatorId : partnerId,
          },
      ]);

      await _safeClient
          .from('game_sessions')
          .update({'total_rounds': questions.length})
          .eq('id', sessionId);
    }

    // Accepting goes through the RPC rather than a direct update: it is
    // the one path that checks the caller is in the relationship, and it
    // is idempotent, so both partners opening at once is safe.
    await _safeClient.rpc(
      'game_invite_accept',
      params: {'p_session_id': sessionId},
    );
  }

  /// Submits this user's answer for a round.
  ///
  /// Goes through the submit_session_game_answer RPC, never a direct
  /// update. The RPC validates the answer for its game type, refuses a
  /// resubmission, and is the only thing that may set both_answered —
  /// a client that wrote the row directly could force an early reveal.
  ///
  /// Returns true when this submission completed the round.
  Future<bool> submitAnswer({
    required String roundId,
    required String answer,
  }) async {
    final result = await _safeClient.rpc(
      'submit_session_game_answer',
      params: {'p_round_id': roundId, 'p_answer': answer},
    );
    return result == true;
  }

  /// Rounds for a session, without answers.
  ///
  /// Selects only the non-answer columns. A `select()` with no argument
  /// would return answer_a/answer_b too — RLS permits it — bypassing the
  /// reveal gate. The column list is answer-free by design, not merely
  /// short: active_partner_id IS included because it is a subject
  /// identifier, not answer data — it names whose inner state a Mirror
  /// round is about, never a partner's response. Do not add answer_a or
  /// answer_b here.
  Future<List<SessionGameRound>> fetchRounds(String sessionId) async {
    final rows = await _safeClient
        .from('game_session_rounds')
        .select(
          'id, round_number, question_id, both_answered, active_partner_id',
        )
        .eq('session_id', sessionId)
        .order('round_number');

    return rows
        .map((row) => SessionGameRound.fromRow(Map<String, dynamic>.from(row)))
        .toList();
  }

  /// Records the subject's judgement of their partner's guess.
  ///
  /// Goes through judge_mirror_round, which enforces that only the
  /// round's subject may judge, only after the reveal, and only once.
  Future<void> judgeRound({
    required String roundId,
    required bool wasCorrect,
  }) async {
    await _safeClient.rpc(
      'judge_mirror_round',
      params: {'p_round_id': roundId, 'p_was_correct': wasCorrect},
    );
  }

  /// Marks a session complete and, for Mirror, derives its scores.
  ///
  /// finalise_mirror_scores recomputes from SUM(was_correct) rather than
  /// incrementing, so calling this twice is safe.
  Future<void> completeSession(
    String sessionId, {
    required String gameType,
  }) async {
    await _safeClient
        .from('game_sessions')
        .update({
          'status': 'completed',
          'completed_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', sessionId);

    if (gameType == 'mirror') {
      await _safeClient.rpc(
        'finalise_mirror_scores',
        params: {'p_session_id': sessionId},
      );
    }
  }

  /// Whether the signed-in user is `relationships.user_a` for
  /// [relationshipId].
  ///
  /// answer_a/answer_b are assigned by that column, not by who
  /// initiated or who is the Mirror subject — submit_session_game_answer
  /// derives `v_is_a` the same way (`user_a = auth.uid()`). The reveal
  /// screen needs this to know which slot is "yours" without ever
  /// reading the other user's id off the client.
  Future<bool> isUserA(String relationshipId) async {
    final row =
        await _safeClient
            .from('relationships')
            .select('user_a')
            .eq('id', relationshipId)
            .single();
    return row['user_a'] == _safeClient.auth.currentUser?.id;
  }

  /// The other member of [relationshipId] — same shape as
  /// ThirtySixQuestionRepository.getPartnerId.
  ///
  /// [userId] must be the caller's own id from an authenticated session,
  /// never a client-supplied value: this is the only place `start()`
  /// gets a partnerId from, and start()'s own contract requires it be
  /// the real partner because nothing downstream — not RLS, not the
  /// repository — checks that it actually belongs to this relationship.
  /// The invitation this couple has open for [gameType], if there is one.
  ///
  /// Returns the initiator's id alongside the session, because who sent
  /// it decides what opening it means: the receiver accepts and plays,
  /// the sender is still waiting and must not accept their own invite.
  Future<({String sessionId, String initiatorId})?> pendingInvite({
    required String relationshipId,
    required String gameType,
  }) async {
    final row =
        await _safeClient
            .from('game_sessions')
            .select('id, initiator_id')
            .eq('relationship_id', relationshipId)
            .eq('game_type', gameType)
            .eq('status', 'invited')
            .maybeSingle();

    if (row == null) return null;
    return (
      sessionId: row['id'] as String,
      initiatorId: row['initiator_id'] as String,
    );
  }

  Future<String> getPartnerId(String relationshipId, String userId) async {
    final row =
        await _safeClient
            .from('relationships')
            .select('user_a, user_b')
            .eq('id', relationshipId)
            .single();

    final userA = row['user_a'] as String;
    final userB = row['user_b'] as String;
    return userA == userId ? userB : userA;
  }

  /// Leaves a stuck session so the couple can start that game again.
  ///
  /// createSession returns any session whose status is 'invited' or
  /// 'active', so without this a half-finished round meant the game was
  /// unreachable until the seven-day sweep caught it.
  ///
  /// Goes through an RPC rather than updating game_sessions directly:
  /// that table's RLS is FOR ALL for relationship members, so a client
  /// write could set any status at all.
  Future<void> abandonSession(String sessionId) async {
    await _safeClient.rpc(
      'abandon_session_game',
      params: {'p_session_id': sessionId},
    );
  }

  /// The subject's own answer for a Mirror round, or null if not yet
  /// submitted.
  ///
  /// Safe to read directly: mirror_round_truth's RLS lets both partners
  /// SELECT it, which is deliberate — the truth is what the guess is
  /// revealed against, so both must see it at reveal. The reveal gate
  /// lives on the GUESS (get_revealed_round), and the caller must not
  /// display this before both_answered.
  Future<String?> fetchMirrorTruth(String roundId) async {
    final row =
        await _safeClient
            .from('mirror_round_truth')
            .select('truth_text')
            .eq('round_id', roundId)
            .maybeSingle();
    return row?['truth_text'] as String?;
  }

  /// The CALLER'S OWN Mirror score for a completed session, or null if
  /// finalise_mirror_scores has not produced one (e.g. this user never
  /// guessed in this session).
  ///
  /// No filter is added here beyond session_id: mirror_scores' RLS
  /// (`USING (user_id = auth.uid())`) already scopes every row to the
  /// caller, so this query cannot return the partner's score even if
  /// asked to — a `.eq('user_id', ...)` here would be redundant, and
  /// widening the select (a join, an `.or()`) is exactly what would
  /// break that guarantee. This must never recompute from
  /// mirror_round_truth either: the subject can read every truth row in
  /// a session in full, so a client-side recomputation from that table
  /// would leak the same data mirror_scores' RLS exists to withhold.
  Future<int?> fetchMirrorScore(String sessionId) async {
    final row =
        await _safeClient
            .from('mirror_scores')
            .select('score')
            .eq('session_id', sessionId)
            .maybeSingle();
    return (row?['score'] as num?)?.toInt();
  }
}
