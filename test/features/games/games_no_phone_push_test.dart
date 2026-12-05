import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Platform phase 5, task 9: the phone sends no push of its own. This or
// That's reminder is queued by request_this_or_that_reminder itself
// (supabase/migrations/20261201100030_game_turn_push_answers.sql), and a new
// 36 Questions chapter reaches the partner through notify_game_invite, the
// AFTER INSERT trigger on game_sessions
// (supabase/migrations/20260935160000_snakes_final_hardening.sql).

const _thisOrThatRepository =
    'lib/features/games/this_or_that/data/repositories/this_or_that_repository.dart';
const _thirtySixRepository =
    'lib/features/games/thirty_six_questions/data/repositories/thirty_six_question_repository.dart';

String _slice(String source, String from, String to) {
  final start = source.indexOf(from);
  expect(start, isNonNegative, reason: '"$from" not found');
  final end = source.indexOf(to, start);
  expect(end, greaterThan(start), reason: '"$to" not found after "$from"');
  return source.substring(start, end);
}

void main() {
  test('no Games file sends a push from the phone', () {
    final files =
        Directory('lib/features/games')
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart'))
            .toList();
    expect(files, isNotEmpty);

    final senders = <String>[];
    var invokesFound = false;
    for (final file in files) {
      final source = file.readAsStringSync();
      if (source.contains('send-notification')) senders.add(file.path);
      if (file.path.endsWith('thirty_six_question_repository.dart') &&
          source.contains('functions.invoke(')) {
        invokesFound = true;
      }
    }

    // Positive control: the scan reads the files it should; 36 Questions'
    // reflection calls still go through functions.invoke.
    expect(invokesFound, isTrue);
    expect(senders, isEmpty);
  });

  test('This or That\'s reminder is one call to the server', () {
    final body = _slice(
      File(_thisOrThatRepository).readAsStringSync(),
      'Future<bool> sendReminder(',
      'ThisOrThatSession _sessionFromRpc(',
    );
    expect(body, contains("'request_this_or_that_reminder'"));
    expect(body, contains('return true;'));
    expect(body, isNot(contains('functions')));
    expect(body, isNot(contains('player_id')));
  });

  test('a chapter invitation is made with no call after it', () {
    final body = _slice(
      File(_thirtySixRepository).readAsStringSync(),
      'Future<ThirtySixQuestionChapter> sendContinuationInvite(',
      'Future<void> expireInvitations(',
    );
    expect(body.trimRight(), endsWith('return chapterSession;\n  }'));
    expect(body, isNot(contains('_sendChapterInvitation')));
  });
}
