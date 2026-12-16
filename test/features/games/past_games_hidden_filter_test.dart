import 'package:attune/features/games/this_or_that/data/repositories/this_or_that_repository.dart';
import 'package:attune/features/games/truth_or_dare/data/repositories/truth_or_dare_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Past games (owner 2026-12-14 bug): game_sessions.hidden_by_user_ids is a
/// Postgres uuid[], so "not hidden by me" must send an array literal
/// (`{id}`). A JSON array (`["id"]`) is refused by the server as a
/// malformed array literal, and Past games showed only an error.
void main() {
  const me = '11111111-1111-1111-1111-111111111111';

  /// Every read the client sends; each answers an empty list.
  ({SupabaseClient client, List<Uri> reads}) server() {
    final reads = <Uri>[];
    final client = SupabaseClient(
      'http://localhost:54321',
      'test-anon-key',
      httpClient: MockClient((request) async {
        reads.add(request.url);
        return http.Response(
          '[]',
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }),
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    return (client: client, reads: reads);
  }

  String hiddenFilter(List<Uri> reads) {
    final read = reads.firstWhere(
      (url) =>
          url.path.endsWith('/game_sessions') &&
          url.queryParameters.containsKey('hidden_by_user_ids'),
    );
    return read.queryParameters['hidden_by_user_ids']!;
  }

  test('This or That asks for the games not hidden by me, as a uuid[] '
      'literal', () async {
    final s = server();
    await ThisOrThatRepository(s.client).getCompletedSessions('rel-1', me);
    expect(hiddenFilter(s.reads), 'not.cs.{$me}');
  });

  test('Truth or Dare asks for the games not hidden by me, as a uuid[] '
      'literal', () async {
    final s = server();
    await TruthOrDareRepository(
      s.client,
    ).getSessionHistory(relationshipId: 'rel-1', userId: me);
    expect(hiddenFilter(s.reads), 'not.cs.{$me}');
  });
}
