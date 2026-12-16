// Fakes for the request location tests (send location, phase 3): the
// server's two RPCs and the phone's memory of the safety notes.
import 'dart:async';

import 'package:attune/features/location/data/live_location_repository.dart';
import 'package:attune/features/location/data/location_safety_note_store.dart';

class FakeRequestGateway implements LiveLocationGateway {
  final calls = <(String, Map<String, dynamic>)>[];

  /// send_location_request's answer (or an error to throw).
  Object sendAnswer = {'status': 'sent', 'message_id': 'req-1'};

  /// location_requests_note's answer.
  bool noteAnswer = false;

  @override
  Future<dynamic> rpc(String fn, {Map<String, dynamic>? params}) async {
    calls.add((fn, params ?? const {}));
    switch (fn) {
      case 'send_location_request':
        final answer = sendAnswer;
        if (answer is Exception || answer is Error) throw answer;
        return answer;
      case 'location_requests_note':
        return noteAnswer;
    }
    throw StateError('unexpected rpc $fn');
  }

  @override
  Stream<void> changes(String relationshipId) => const Stream.empty();

  List<String> get names => [for (final c in calls) c.$1];
}

class FakeLocationSafetyNoteStore implements LocationSafetyNoteStore {
  final seen = <String>{};
  final dismissed = <String, DateTime>{};

  @override
  Future<bool> firstUseSeen(String userKey) async => seen.contains(userKey);

  @override
  Future<void> markFirstUseSeen(String userKey) async => seen.add(userKey);

  @override
  Future<DateTime?> frequentDismissedAt(
    String userKey,
    String relationshipId,
  ) async => dismissed['$userKey/$relationshipId'];

  @override
  Future<void> dismissFrequent(
    String userKey,
    String relationshipId,
    DateTime at,
  ) async => dismissed['$userKey/$relationshipId'] = at;
}
