// Games inside the chat, review I-3 (2026-12-06): one open session per
// couple and game. The database refuses a second open session
// (game_sessions_one_open_per_game, 20261214100200, a 23505). Two phones
// pressing Start in the same second must both land in the one session that
// won, never on an error, and a read of "the open session" must never throw
// because two rows came back.
import 'dart:convert';

import 'package:attune/features/games/session_games/data/repositories/session_game_repository.dart';
import 'package:attune/features/games/thirty_six_questions/data/repositories/thirty_six_question_repository.dart';
import 'package:attune/features/games/truth_or_dare/data/repositories/truth_or_dare_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Map<String, dynamic> _row(
  String id,
  String gameType, {
  String status = 'invited',
}) => {
  'id': id,
  'relationship_id': 'rel-1',
  'initiator_id': 'partner',
  'game_type': gameType,
  'tone': 'playful',
  'status': status,
  'total_rounds': 10,
  'current_round': 1,
  'skips_used_a': 0,
  'skips_used_b': 0,
  'match_count': 0,
  'total_rounds_completed': 0,
  'created_at': '2026-12-06T10:00:00Z',
  'journey_id': 'journey-1',
  'chapter': 2,
  'skips_used': 0,
};

/// A PostgREST stand-in. [openRows] is what a read of the couple's open
/// sessions finds (honouring `limit`); an INSERT into game_sessions is
/// refused as the unique index refuses it, and the partner's session that
/// won then becomes visible.
class _Server {
  _Server(this.winner);

  final Map<String, dynamic> winner;
  final requests = <http.Request>[];
  bool inserted = false;

  List<Map<String, dynamic>> get openRows =>
      inserted ? [winner] : <Map<String, dynamic>>[];

  SupabaseClient client() => SupabaseClient(
    'http://localhost:54321',
    'test-anon-key',
    httpClient: MockClient((request) async {
      requests.add(request);
      final path = request.url.path;
      if (path.endsWith('/game_sessions') && request.method == 'POST') {
        inserted = true;
        return http.Response(
          jsonEncode({
            'code': '23505',
            'message':
                'duplicate key value violates unique constraint '
                '"game_sessions_one_open_per_game"',
            'details': null,
            'hint': null,
          }),
          409,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }
      if (path.endsWith('/game_sessions') && request.method == 'GET') {
        var rows = openRows;
        final limit = int.tryParse(request.url.queryParameters['limit'] ?? '');
        if (limit != null) rows = rows.take(limit).toList();
        return http.Response(
          jsonEncode(rows),
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }
      if (path.endsWith('/game_questions')) {
        return http.Response(
          jsonEncode([
            {'id': 'question-1', 'game_type': 'mirror', 'question_text': 'Q'},
          ]),
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }
      // Everything else (idempotency keys, rounds): nothing.
      return http.Response(
        '[]',
        200,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }),
    authOptions: const AuthClientOptions(autoRefreshToken: false),
  );
}

void main() {
  test('Truth or Dare: a Start that loses the race opens the session that '
      'won', () async {
    final server = _Server(_row('won', 'truth_or_dare'));
    final repository = TruthOrDareRepository(server.client());

    final session = await repository.createSession(
      relationshipId: 'rel-1',
      initiatorId: 'me',
      tone: 'playful',
      idempotencyKey: 'key-1',
    );

    expect(session.id, 'won');
    // No idempotency key is written for a session this phone did not make.
    expect(
      server.requests.where(
        (r) =>
            r.method == 'POST' &&
            r.url.path.endsWith('/session_idempotency_keys'),
      ),
      isEmpty,
    );
  });

  test('Truth or Dare: the open-session reads ask for one row', () async {
    final server = _Server(_row('won', 'truth_or_dare'))..inserted = true;
    final repository = TruthOrDareRepository(server.client());

    await repository.getActiveSession('rel-1');
    await repository.createSession(
      relationshipId: 'rel-1',
      initiatorId: 'me',
      tone: 'playful',
      idempotencyKey: 'key-1',
    );

    final reads = server.requests.where(
      (r) => r.method == 'GET' && r.url.path.endsWith('/game_sessions'),
    );
    expect(reads, isNotEmpty);
    for (final read in reads) {
      expect(read.url.queryParameters['limit'], '1', reason: '${read.url}');
    }
  });

  test('36 Questions: a chapter invitation that loses the race opens the '
      'chapter that won, and builds no rounds', () async {
    final server = _Server(_row('won', '36_questions'));
    final repository = ThirtySixQuestionRepository(server.client());

    final chapter = await repository.createChapterSession(
      journeyId: 'journey-1',
      relationshipId: 'rel-1',
      initiatorId: 'me',
      chapter: 2,
      questions: [
        for (var i = 0; i < 12; i++)
          {'canonical_id': 'q$i', 'question_text': 'Question $i'},
      ],
    );

    expect(chapter.sessionId, 'won');
    expect(
      server.requests.where(
        (r) =>
            r.method == 'POST' && r.url.path.endsWith('/game_session_rounds'),
      ),
      isEmpty,
    );
  });

  test('session games: a Start that loses the race opens the session that '
      'won', () async {
    final server = _Server(_row('won', 'mirror', status: 'active'));
    final repository = SessionGameRepository(client: server.client());

    final sessionId = await repository.createSession(
      relationshipId: 'rel-1',
      initiatorId: 'me',
      gameType: 'mirror',
      partnerId: 'partner',
    );

    expect(sessionId, 'won');
  });
}
