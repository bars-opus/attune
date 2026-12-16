import 'dart:io';

import 'package:attune/features/games/truth_or_dare/data/repositories/truth_or_dare_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/truth_or_dare_fakes.dart';

class _MockRpc extends Mock implements PostgrestFilterBuilder<dynamic> {}

/// The session moves go through the server's Truth or Dare RPCs
/// (20270113100100): the phone no longer writes game_sessions itself.
void main() {
  late MockSupabaseClient client;
  late _MockRpc rpc;

  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  setUp(() {
    client = MockSupabaseClient();
    rpc = _MockRpc();
    when(
      () => client.rpc<dynamic>(any(), params: any(named: 'params')),
    ).thenAnswer((_) => rpc);
  });

  void answers(Object? value) {
    when(
      () => rpc.then<dynamic>(any(), onError: any(named: 'onError')),
    ).thenAnswer((invocation) {
      final onValue =
          invocation.positionalArguments.first as dynamic Function(dynamic);
      return Future<dynamic>.value(value).then(onValue);
    });
  }

  ({String name, Map<String, dynamic> params}) called() {
    final captured =
        verify(
          () => client.rpc<dynamic>(
            captureAny(),
            params: captureAny(named: 'params'),
          ),
        ).captured;
    return (
      name: captured[0] as String,
      params: captured[1] as Map<String, dynamic>,
    );
  }

  final sessionRow = {
    'id': 's1',
    'relationship_id': 'rel',
    'initiator_id': 'a',
    'game_type': 'truth_or_dare',
    'status': 'active',
    'tone': 'intimate',
    'current_round': 1,
    'total_rounds': 10,
    'created_at': '2026-12-13T10:00:00Z',
  };

  test(
    'acceptSession calls accept_truth_or_dare_session with consent',
    () async {
      answers({'ok': true, 'existing': false, 'session': sessionRow});
      final session = await TruthOrDareRepository(client).acceptSession(
        sessionId: 's1',
        userId: 'b',
        intimateConsent: true,
        fallbackTone: 'spicy',
      );
      final call = called();
      expect(call.name, 'accept_truth_or_dare_session');
      expect(call.params, {
        'p_session_id': 's1',
        'p_intimate_consent': true,
        'p_fallback_tone': 'spicy',
      });
      expect(session.id, 's1');
      expect(session.status, 'active');
    },
  );

  test('a refusal throws TruthOrDareRefused with the code', () async {
    answers({'error': true, 'code': 'CONSENT_REQUIRED'});
    await expectLater(
      TruthOrDareRepository(
        client,
      ).acceptSession(sessionId: 's1', userId: 'b', intimateConsent: false),
      throwsA(
        isA<TruthOrDareRefused>().having(
          (e) => e.code,
          'code',
          'CONSENT_REQUIRED',
        ),
      ),
    );
  });

  test('abandonSession calls leave_truth_or_dare_session', () async {
    answers({'ok': true});
    await TruthOrDareRepository(client).abandonSession('s1');
    final call = called();
    expect(call.name, 'leave_truth_or_dare_session');
    expect(call.params, {'p_session_id': 's1'});
  });

  test('advanceRound calls advance_truth_or_dare_round', () async {
    answers({'ok': true});
    await TruthOrDareRepository(client).advanceRound('r1');
    final call = called();
    expect(call.name, 'advance_truth_or_dare_round');
    expect(call.params, {'p_round_id': 'r1'});
  });

  test('a refused advance throws', () async {
    answers({'error': true, 'code': 'NOT_READER'});
    await expectLater(
      TruthOrDareRepository(client).advanceRound('r1'),
      throwsA(isA<TruthOrDareRefused>()),
    );
  });

  test('the draw does not count a partner prompt: the server counts it '
      'with the round that lands', () {
    final source =
        File(
          'lib/features/games/truth_or_dare/data/repositories/'
          'truth_or_dare_repository.dart',
        ).readAsStringSync();
    expect(source.contains('increment_custom_question_usage'), isFalse);
  });
}
