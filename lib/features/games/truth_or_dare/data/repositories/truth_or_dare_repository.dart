// lib/features/games/truth_or_dare/data/repositories/truth_or_dare_repository.dart

import 'dart:convert';
import 'dart:math';

import 'package:attune/features/games/data/models/game_session.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The columns of a round row that say which prompt it plays, from a prompt
/// as [TruthOrDareRepository.selectQuestionForRound] hands one back: what a
/// new round is saved with, and what the dare's swap writes.
///
/// A partner's own prompt names no question: `question_id` is a foreign key
/// to game_questions, where its id is not, and the row would be refused
/// (23503). Its text and author travel in `custom_question_data`.
///
/// A swap passes the dare it replaces as [swappedFromQuestionId]: kept in
/// `custom_question_data` beside the prompt, so the game's later draws
/// keep it out ([truthOrDareQuestionIdsUsed]).
Map<String, dynamic> truthOrDarePromptColumns(
  Map<String, dynamic> questionData, {
  String? swappedFromQuestionId,
}) {
  final isCustom = questionData['is_custom'] == true;
  final custom = questionData['custom_question_data'];
  final data = <String, dynamic>{
    if (custom is Map) ...Map<String, dynamic>.from(custom),
    if (swappedFromQuestionId != null)
      _swappedFromQuestionId: swappedFromQuestionId,
  };
  return {
    'question_id': isCustom ? null : questionData['question_id'],
    'is_custom': isCustom,
    'custom_question_data':
        custom != null && custom is! Map
            ? jsonEncode(custom)
            : data.isEmpty
            ? null
            : jsonEncode(data),
  };
}

/// Chooses a round's catalogue prompt from [candidates] (the active prompts
/// of the kind and tone), at random: among those the couple has not seen
/// ([seenIds]) and that have not been played in this game
/// ([usedInSession]); when none is unseen, among those not played in this
/// game; and only when every one has been played in this game, among all.
///
/// A prompt played in this game counts as seen here even before it is
/// marked so: a dare swapped away is never marked seen, and was the next
/// dare drawn. Null when there is nothing to choose from.
Map<String, dynamic>? chooseTruthOrDarePrompt({
  required List<Map<String, dynamic>> candidates,
  required Set<String> seenIds,
  required Set<String> usedInSession,
  required Random random,
}) {
  if (candidates.isEmpty) return null;
  final unused =
      candidates.where((q) => !usedInSession.contains(q['id'])).toList();
  final unseen = unused.where((q) => !seenIds.contains(q['id'])).toList();
  final pool =
      unseen.isNotEmpty
          ? unseen
          : unused.isNotEmpty
          ? unused
          : candidates;
  return pool[random.nextInt(pool.length)];
}

/// The catalogue prompts played in a game, from its rounds' rows: each
/// round's own, and the dare a swap replaced (kept in the swapped round's
/// `custom_question_data`, as written or as read back).
Set<String> truthOrDareQuestionIdsUsed(List<Map<String, dynamic>> rounds) {
  final used = <String>{};
  for (final row in rounds) {
    final id = row['question_id'];
    if (id is String) used.add(id);
    final swappedFrom = _roundCustomData(row)?[_swappedFromQuestionId];
    if (swappedFrom is String) used.add(swappedFrom);
  }
  return used;
}

/// Chooses the partner's shared prompt for a round from [shared] (their
/// shared prompts of the kind and tone, least used first): the first not
/// played in this game ([playedInSession]). Each is played once a game;
/// null once all have been, or when there are none, and the round goes to
/// the catalogue ([chooseTruthOrDarePrompt]).
Map<String, dynamic>? chooseTruthOrDarePartnerPrompt({
  required List<Map<String, dynamic>> shared,
  required Set<String> playedInSession,
}) {
  for (final prompt in shared) {
    if (!playedInSession.contains(prompt['id'])) return prompt;
  }
  return null;
}

/// The partner's shared prompts played in a game, from its rounds' rows:
/// the prompt's own id, kept in a custom round's `custom_question_data` (as
/// written or as read back).
Set<String> truthOrDareCustomPromptIdsPlayed(
  List<Map<String, dynamic>> rounds,
) {
  final played = <String>{};
  for (final row in rounds) {
    if (row['is_custom'] != true) continue;
    final id = _roundCustomData(row)?['id'];
    if (id is String) played.add(id);
  }
  return played;
}

/// A round row's `custom_question_data` as a map, whether it was written as
/// a JSON string or read back as an object; null when there is none.
Map<dynamic, dynamic>? _roundCustomData(Map<String, dynamic> row) {
  var data = row['custom_question_data'];
  if (data is String && data.isNotEmpty) {
    try {
      data = jsonDecode(data);
    } on FormatException {
      return null;
    }
  }
  return data is Map ? data : null;
}

/// Where a swapped round keeps the dare it replaced: there is no column for
/// it, and the next draws of the game keep it out.
const String _swappedFromQuestionId = 'swapped_from_question_id';

/// The row [TruthOrDareRepository.createRoundForTurn] inserts.
Map<String, dynamic> truthOrDareRoundInsertValues({
  required String sessionId,
  required int roundNumber,
  required String activePartnerId,
  required Map<String, dynamic> questionData,
}) {
  final prompt = truthOrDarePromptColumns(questionData);
  return {
    'session_id': sessionId,
    'round_number': roundNumber,
    'question_id': prompt['question_id'],
    'active_partner_id': activePartnerId,
    'chosen_type': questionData['question_type'],
    'is_custom': prompt['is_custom'],
    'custom_question_data': prompt['custom_question_data'],
  };
}

class TruthOrDareRepository {
  final SupabaseClient _supabase;

  TruthOrDareRepository(this._supabase);

  // ============================================================
  // Session Management (reuses Games Module)
  // ============================================================

  Future<GameSession> createSession({
    required String relationshipId,
    required String initiatorId,
    required String tone,
    required String idempotencyKey,
  }) async {
    final existingSession = await getActiveSession(relationshipId);
    if (existingSession != null) return existingSession;

    final existingKey =
        await _supabase
            .from('session_idempotency_keys')
            .select('session_id')
            .eq('key', idempotencyKey)
            .maybeSingle();

    if (existingKey != null) {
      final sessionData =
          await _supabase
              .from('game_sessions')
              .select('*')
              .eq('id', existingKey['session_id'])
              .single();
      return GameSession.fromJson(sessionData);
    }

    final Map<String, dynamic> response;
    try {
      response =
          await _supabase
              .from('game_sessions')
              .insert({
                'relationship_id': relationshipId,
                'initiator_id': initiatorId,
                'game_type': 'truth_or_dare',
                'tone': tone,
                'status': 'invited',
                'total_rounds': 10,
                'current_round': 1,
                'intimate_consent_a': tone == 'intimate',
              })
              .select()
              .single();
    } on PostgrestException catch (error) {
      // One open session per couple and game (20261214100200): the
      // partner's Start won the same second. Theirs is the game.
      if (error.code != '23505') rethrow;
      final winner = await getActiveSession(relationshipId);
      if (winner == null) rethrow;
      return winner;
    }

    await _supabase.from('session_idempotency_keys').insert({
      'key': idempotencyKey,
      'session_id': response['id'],
    });

    return GameSession.fromJson(response);
  }

  Future<GameSession> acceptSession({
    required String sessionId,
    required String userId,
    required bool intimateConsent,
    String? fallbackTone,
  }) async {
    final session =
        await _supabase
            .from('game_sessions')
            .select('*')
            .eq('id', sessionId)
            .single();

    final tone = fallbackTone ?? session['tone'];
    final intimateConsentB =
        session['tone'] == 'intimate' ? intimateConsent : false;

    final response =
        await _supabase
            .from('game_sessions')
            .update({
              'status': 'active',
              'tone': tone,
              'current_round': 1,
              'intimate_consent_b': intimateConsentB,
              'started_at': DateTime.now().toIso8601String(),
            })
            .eq('id', sessionId)
            .select()
            .single();

    return GameSession.fromJson(response);
  }

  Future<GameSession?> getSession(String sessionId) async {
    final response =
        await _supabase
            .from('game_sessions')
            .select('*')
            .eq('id', sessionId)
            .maybeSingle();
    return response == null ? null : GameSession.fromJson(response);
  }

  Future<GameSession?> getActiveSession(String relationshipId) async {
    final response =
        await _supabase
            .from('game_sessions')
            .select('*')
            .eq('relationship_id', relationshipId)
            .eq('game_type', 'truth_or_dare')
            .inFilter('status', ['invited', 'active'])
            // One row at most: the database keeps one open session per
            // couple (20261214100200), and a read must never throw on two.
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle();
    return response == null ? null : GameSession.fromJson(response);
  }

  Future<void> abandonSession(String sessionId) async {
    await _supabase
        .from('game_sessions')
        .update({
          'status': 'abandoned',
          'abandoned_at': DateTime.now().toIso8601String(),
        })
        .eq('id', sessionId);
  }

  Future<void> advanceSession({
    required String sessionId,
    required int nextRound,
    required bool isCompleted,
  }) async {
    await _supabase
        .from('game_sessions')
        .update({
          'current_round': nextRound,
          if (isCompleted) 'status': 'completed',
          if (isCompleted) 'completed_at': DateTime.now().toIso8601String(),
        })
        .eq('id', sessionId);
  }

  Future<String?> getRelationshipId(String userId) async {
    final response =
        await _supabase
            .from('relationships')
            .select('id')
            .or('user_a.eq.$userId,user_b.eq.$userId')
            .eq('status', 'active')
            .maybeSingle();
    return response?['id'] as String?;
  }

  Future<String> getPartnerId(String relationshipId, String userId) async {
    final response =
        await _supabase
            .from('relationships')
            .select('user_a, user_b')
            .eq('id', relationshipId)
            .single();
    final userA = response['user_a'] as String;
    final userB = response['user_b'] as String;
    return userA == userId ? userB : userA;
  }

  Future<String> getPartnerName(String relationshipId, String userId) async {
    final partnerId = await getPartnerId(relationshipId, userId);
    final response =
        await _supabase
            .from('profiles')
            .select('display_name')
            .eq('id', partnerId)
            .single();
    return response['display_name'] as String? ?? 'Partner';
  }

  Future<({String userA, String userB})> getRelationshipMembers(
    String relationshipId,
  ) async {
    final response =
        await _supabase
            .from('relationships')
            .select('user_a, user_b')
            .eq('id', relationshipId)
            .single();

    return (
      userA: response['user_a'] as String,
      userB: response['user_b'] as String,
    );
  }

  // ============================================================
  // Custom Questions CRUD
  // ============================================================

  Future<CustomTruthOrDareQuestion> createCustomQuestion({
    required String userId,
    required String questionType,
    required String content,
    required String tone,
    bool isPrivate = true,
  }) async {
    final response =
        await _supabase
            .from('custom_truth_or_dare_questions')
            .insert({
              'user_id': userId,
              'question_type': questionType,
              'content': content,
              'tone': tone,
              'is_private': isPrivate,
            })
            .select()
            .single();

    return CustomTruthOrDareQuestion.fromJson(response);
  }

  Future<List<CustomTruthOrDareQuestion>> getMyCustomQuestions(
    String userId,
  ) async {
    final response = await _supabase
        .from('custom_truth_or_dare_questions')
        .select('*')
        .eq('user_id', userId)
        .eq('hidden_for_review', false)
        .order('created_at', ascending: false);

    return response
        .map((json) => CustomTruthOrDareQuestion.fromJson(json))
        .toList();
  }

  Future<List<CustomTruthOrDareQuestion>> getPartnerCustomQuestions(
    String relationshipId,
    String userId,
  ) async {
    final partnerId = await getPartnerId(relationshipId, userId);

    final response = await _supabase
        .from('custom_truth_or_dare_questions')
        .select('*')
        .eq('user_id', partnerId)
        .eq('is_private', false)
        .eq('hidden_for_review', false)
        .order('times_used', ascending: true)
        .order('last_used_at', ascending: true, nullsFirst: true);

    return response
        .map((json) => CustomTruthOrDareQuestion.fromJson(json))
        .toList();
  }

  Future<void> updateCustomQuestionPrivacy(
    String questionId,
    bool isPrivate,
  ) async {
    await _supabase
        .from('custom_truth_or_dare_questions')
        .update({'is_private': isPrivate})
        .eq('id', questionId);
  }

  Future<void> deleteCustomQuestion(String questionId) async {
    await _supabase
        .from('custom_truth_or_dare_questions')
        .delete()
        .eq('id', questionId);
  }

  Future<void> reportCustomQuestion(String questionId, String reason) async {
    await _supabase.rpc(
      'report_custom_question',
      params: {'p_question_id': questionId, 'p_reason': reason},
    );

    // If content matches safety triggers, handle via safety system
    // This is handled by the safety check service
  }

  // ============================================================
  // Question Selection
  // ============================================================

  Future<Map<String, dynamic>> selectQuestionForRound({
    required String relationshipId,
    required String userId,
    required String tone,
    required String questionType, // 'truth' or 'dare'
    required String sessionId,
  }) async {
    // What this game has played already: its rounds, read once for both
    // steps below.
    final sessionRounds = await _getSessionRounds(sessionId);

    // Step 1: the partner's shared prompts, least used first, each once a
    // game (see chooseTruthOrDarePartnerPrompt).
    final partnerId = await getPartnerId(relationshipId, userId);
    final customResponse = await _supabase
        .from('custom_truth_or_dare_questions')
        .select('*')
        .eq('user_id', partnerId)
        .eq('question_type', questionType)
        .eq('tone', tone)
        .eq('is_private', false)
        .eq('hidden_for_review', false)
        .order('times_used', ascending: true)
        .order('last_used_at', ascending: true, nullsFirst: true);

    final custom = chooseTruthOrDarePartnerPrompt(
      shared: customResponse,
      playedInSession: truthOrDareCustomPromptIdsPlayed(sessionRounds),
    );
    if (custom != null) {
      // Increment usage count
      await _supabase.rpc(
        'increment_custom_question_usage',
        params: {'p_question_id': custom['id']},
      );
      return {
        'is_custom': true,
        'question_id': custom['id'],
        'question_text': custom['content'],
        'question_type': questionType,
        'custom_question_data': custom,
      };
    }

    // Step 2: a catalogue prompt, at random: one the couple has not seen,
    // else one not yet played in this game, else any (see
    // chooseTruthOrDarePrompt).
    final seenIds = await _getSeenQuestionIds(relationshipId);
    final usedInSession = truthOrDareQuestionIdsUsed(sessionRounds);
    final presetResponse = await _supabase
        .from('game_questions')
        .select('*')
        .eq('game_type', 'truth_or_dare')
        .eq('question_subtype', questionType)
        .eq('tone', tone)
        .eq('active', true);

    final selected = chooseTruthOrDarePrompt(
      candidates: presetResponse,
      seenIds: seenIds,
      usedInSession: usedInSession,
      random: Random.secure(),
    );
    if (selected != null) {
      return {
        'is_custom': false,
        'question_id': selected['id'],
        'question_text': selected['question_text'],
        'question_type': questionType,
        'custom_question_data': null,
      };
    }

    throw Exception(
      'No questions available for tone: $tone, type: $questionType',
    );
  }

  Future<TruthOrDareRound> createRoundForTurn({
    required String sessionId,
    required int roundNumber,
    required String activePartnerId,
    required Map<String, dynamic> questionData,
  }) async {
    final response =
        await _supabase
            .from('game_session_rounds')
            .insert(
              truthOrDareRoundInsertValues(
                sessionId: sessionId,
                roundNumber: roundNumber,
                activePartnerId: activePartnerId,
                questionData: questionData,
              ),
            )
            .select()
            .single();

    return TruthOrDareRound.fromJson(
      response,
      questionText: questionData['question_text'] as String?,
    );
  }

  Future<List<TruthOrDareRound>> getSessionRounds(String sessionId) async {
    final response = await _supabase
        .from('game_session_rounds')
        .select('''
              *,
              game_questions(question_text)
            ''')
        .eq('session_id', sessionId)
        .order('round_number', ascending: true);

    return response.map((json) {
      final nestedQuestion = json['game_questions'];
      String? questionText;
      if (nestedQuestion is Map<String, dynamic>) {
        questionText = nestedQuestion['question_text'] as String?;
      }
      return TruthOrDareRound.fromJson(json, questionText: questionText);
    }).toList();
  }

  Future<Set<String>> _getSeenQuestionIds(String relationshipId) async {
    final response = await _supabase
        .from('game_questions_seen')
        .select('question_id')
        .eq('relationship_id', relationshipId)
        .eq('game_type', 'truth_or_dare');
    return response.map((r) => r['question_id'] as String).toSet();
  }

  /// The rows of [sessionId]'s rounds, as far as the draw needs them: which
  /// catalogue prompt each played (a swapped-away dare among them) and which
  /// of the partner's own.
  Future<List<Map<String, dynamic>>> _getSessionRounds(
    String sessionId,
  ) async {
    return _supabase
        .from('game_session_rounds')
        .select('question_id, is_custom, custom_question_data')
        .eq('session_id', sessionId);
  }

  // ============================================================
  // Random Type Selection (50/50)
  // ============================================================

  String selectRandomType() {
    return Random.secure().nextBool() ? 'truth' : 'dare';
  }

  // ============================================================
  // Skip Mechanic (private — atomic increment)
  // ============================================================

  /// Spends the player's one swap in the game. True when the server took
  /// it; false when it refused -- the swap already used, or the game not in
  /// play -- which it says by raising 'skip_unavailable'. Any other failure
  /// is thrown.
  Future<bool> useSkip(String sessionId, String userId, bool isPartnerA) async {
    final field = isPartnerA ? 'skips_used_a' : 'skips_used_b';

    try {
      final taken = await _supabase.rpc(
        'increment_skip_count',
        params: {
          'p_session_id': sessionId,
          'p_user_id': userId,
          'p_field': field,
        },
      );
      return taken != false;
    } on PostgrestException catch (error) {
      if (error.message.contains('skip_unavailable')) return false;
      rethrow;
    }
  }

  // ============================================================
  // Mark Question as Seen (preset only)
  // ============================================================

  Future<void> markQuestionSeen({
    required String relationshipId,
    required String questionId,
    required bool isCustom,
  }) async {
    if (!isCustom) {
      await _supabase.from('game_questions_seen').upsert({
        'relationship_id': relationshipId,
        'question_id': questionId,
        'game_type': 'truth_or_dare',
      }, onConflict: 'relationship_id,question_id');
    }
  }

  // ============================================================
  // Session History (metadata only)
  // ============================================================

  Future<List<Map<String, dynamic>>> getSessionHistory({
    required String relationshipId,
    required String userId,
    int limit = 20,
    String? cursor,
  }) async {
    final query = _supabase
        .from('game_sessions')
        .select('id, relationship_id, tone, status, created_at, completed_at')
        .eq('relationship_id', relationshipId)
        .eq('game_type', 'truth_or_dare')
        .eq('status', 'completed')
        .not('hidden_by_user_ids', 'cs', jsonEncode([userId]))
        .order('created_at', ascending: false);

    final response = await query;
    final rows = response.cast<Map<String, dynamic>>();
    final enriched = <Map<String, dynamic>>[];

    for (final row in rows) {
      final rounds = await _supabase
          .from('game_session_rounds')
          .select('chosen_type, is_skip')
          .eq('session_id', row['id']);

      final truthsCount =
          rounds.where((round) => round['chosen_type'] == 'truth').length;
      final daresCount =
          rounds.where((round) => round['chosen_type'] == 'dare').length;
      final skipsUsed =
          rounds.where((round) => round['is_skip'] == true).length;

      enriched.add({
        ...row,
        'truths_count': truthsCount,
        'dares_count': daresCount,
        'skips_used': skipsUsed,
      });
    }

    if (cursor == null) {
      return enriched.take(limit).toList();
    }

    final cursorDate = DateTime.parse(cursor);
    return enriched
        .where((row) {
          final createdAt = DateTime.parse(row['created_at'] as String);
          return createdAt.isBefore(cursorDate);
        })
        .take(limit)
        .toList();
  }
}
