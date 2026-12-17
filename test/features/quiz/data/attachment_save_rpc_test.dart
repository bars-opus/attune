// Attachment quiz save (owner 2026-12-16): the tables have no client write
// policy, so the result is saved by the save_attachment_quiz_result server
// function, never by direct table writes.
import 'dart:async';

import 'package:attune/features/quiz/data/repositories/quiz_repository.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _result = AttachmentResult(
  anxietyScore: 20,
  avoidanceScore: 30,
  resultType: 'secure',
  displayName: 'Secure',
  poeticDescription: 'Steady.',
  practiceBullets: const [],
  securePercentage: 70,
  anxiousPercentage: 10,
  avoidantPercentage: 10,
  fearfulPercentage: 10,
);

void main() {
  test('saves through save_attachment_quiz_result only', () async {
    final client = _Client();
    await QuizRepository(client).saveAttachmentResult(
      userId: 'user-ama',
      answers: const {0: 4, 1: null, 24: 7},
      result: _result,
      quizType: 'attachment',
    );
    expect(client.rpcs.single.fn, 'save_attachment_quiz_result');
    expect(client.rpcs.single.params, {
      'p_answers': {'Q1': 4, 'Q2': null, 'Q25': 7},
      'p_type': 'secure',
      'p_display_name': 'Secure',
      'p_anxiety': 20,
      'p_avoidance': 30,
    });
  });

  test('a refused save reaches the caller', () async {
    final client = _Client()
      ..rpcError = const PostgrestException(message: 'attachment_quiz:invalid');
    await expectLater(
      QuizRepository(client).saveAttachmentResult(
        userId: 'user-ama',
        answers: const {0: 4},
        result: _result,
        quizType: 'attachment',
      ),
      throwsA(isA<PostgrestException>()),
    );
  });
}

/// Records every rpc; [from] is not faked, so a direct table write fails.
class _Client extends Fake implements SupabaseClient {
  final List<({String fn, Map<String, dynamic>? params})> rpcs = [];
  Object? rpcError;

  @override
  PostgrestFilterBuilder<T> rpc<T>(
    String fn, {
    Map<String, dynamic>? params,
    get = false,
  }) {
    rpcs.add((fn: fn, params: params));
    final error = rpcError;
    return _Rpc<T>(
      error == null ? Future.value(null as T) : Future<T>.error(error),
    );
  }
}

class _Rpc<T> extends Fake implements PostgrestFilterBuilder<T> {
  _Rpc(this._reply);

  final Future<T> _reply;

  @override
  Future<U> then<U>(
    FutureOr<U> Function(T value) onValue, {
    Function? onError,
  }) => _reply.then(onValue, onError: onError);
}
