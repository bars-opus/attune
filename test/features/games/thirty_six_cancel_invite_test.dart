import 'dart:io';

import 'package:attune/features/games/presentation/widgets/game_message_bubble.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cancelling an invitation actually cancels it', () {
    // The button used to pop the screen and nothing else -- its body was
    // a `// Cancel invitation logic` comment. The session stayed
    // 'invited', so the next invite attempt was refused because one was
    // already outstanding: the user was locked out of the game with no
    // way back, which is exactly how this was found.
    final source =
        File(
          'lib/features/games/thirty_six_questions/presentation/screens/'
          'thirty_six_chapter_invitation_screen.dart',
        ).readAsStringSync();

    // The cancel then wrote a reason the database's CHECK refuses (it
    // allows 'inactivity', 'invite_expired' and 'user_initiated'), so every
    // cancel failed. The cancel is driven end to end by
    // thirty_six_questions/thirty_six_invitation_test.dart; here, the reason
    // it writes is one the database takes, and the refused one is gone.
    expect(
      source.contains("abandonReason: 'user_initiated'"),
      isTrue,
      reason: 'the cancel must give a reason the database accepts',
    );
    expect(
      source.contains("'cancelled_by_initiator'"),
      isFalse,
      reason: 'the database refuses this reason: the cancel would fail',
    );

    // Asserted on the whole call, not just the method name: popping the
    // screen after calling updateChapterStatus with the WRONG status
    // would look identical from the outside.
    expect(
      source.contains("status: 'abandoned'"),
      isTrue,
      reason: 'cancelling must move the session out of invited',
    );
    expect(
      source.contains('updateChapterStatus'),
      isTrue,
      reason: 'cancelling must reach the repository',
    );
  });

  test('an abandoned game card is labelled and never resumes the game', () {
    // Cancelling leaves a card in the chat. Routing into a game the
    // initiator just withdrew would resume the thing they cancelled. Since
    // the owner's 2026-12-13 rule an ended card takes a tap, but only Word
    // Hunt's, Snakes and Ladders', Chess's and Pool's open the session (to
    // say how it ended); every other game's, a cancelled 36 Questions
    // invitation included, opens the game's landing page, where a new game
    // starts.
    final bubble =
        File(
          'lib/features/games/presentation/widgets/game_message_bubble.dart',
        ).readAsStringSync();
    expect(bubble.contains("case 'abandoned':"), isTrue);

    for (final gameType in ['36_questions', 'this_or_that']) {
      expect(
        gameCardOpensResult(gameType: gameType, status: 'abandoned'),
        isFalse,
        reason: 'a cancelled $gameType invite must not resume from the chat',
      );
      expect(
        gameCardOpens(gameType: gameType, status: 'abandoned'),
        isTrue,
        reason: 'an ended $gameType card opens its landing page',
      );
    }
    // The control: an ended Word Hunt opens its own result.
    expect(
      gameCardOpensResult(gameType: 'word_hunt', status: 'abandoned'),
      isTrue,
    );
  });

  test('the repository filters a status change by the state it was asked '
      'for', () {
    final source =
        File(
          'lib/features/games/thirty_six_questions/data/repositories/'
          'thirty_six_question_repository.dart',
        ).readAsStringSync();
    final start = source.indexOf('Future<bool> updateChapterStatus({');
    expect(start, greaterThanOrEqualTo(0));
    final end = source.indexOf('\n  }\n', start);
    expect(end, greaterThan(start));
    final body = source.substring(start, end);
    expect(body, contains('String? whileStatus'));
    expect(body, contains('if (whileStatus != null)'));
    expect(body, contains(".eq('status', whileStatus)"));
    // Still filtered by the id first, and still returns nothing.
    expect(body, contains(".eq('id', sessionId)"));
  });

  test('the two sweeps and the Cancel each say the state they act on; the '
      'two abandons none', () {
    final repository =
        File(
          'lib/features/games/thirty_six_questions/data/repositories/'
          'thirty_six_question_repository.dart',
        ).readAsStringSync();
    String method(String name) {
      final start = repository.indexOf('Future<void> $name(');
      expect(start, greaterThanOrEqualTo(0), reason: name);
      final end = repository.indexOf('\n  }\n', start);
      expect(end, greaterThan(start), reason: name);
      return repository.substring(start, end);
    }

    final sweeps = {
      'expireInvitations': 'invited',
      'expireInactiveChapters': 'active',
    };
    expect(sweeps, isNotEmpty);
    for (final MapEntry(key: name, value: status) in sweeps.entries) {
      final body = method(name);
      // It selected its rows by that status, and writes only while it holds.
      expect(body, contains(".eq('status', '$status')"), reason: name);
      expect(body, contains("whileStatus: '$status'"), reason: name);
    }
    // An end of the player's: a chapter in either state.
    for (final name in ['abandonChapter', 'abandonJourney']) {
      final body = method(name);
      expect(body, contains('updateChapterStatus('), reason: name);
      expect(body, isNot(contains('whileStatus')), reason: name);
    }

    final screen =
        File(
          'lib/features/games/thirty_six_questions/presentation/screens/'
          'thirty_six_chapter_invitation_screen.dart',
        ).readAsStringSync();
    final cancel = screen.substring(
      screen.indexOf('Future<void> _cancel()'),
      screen.indexOf('control: _Write.cancel'),
    );
    expect(cancel, contains('updateChapterStatus('));
    expect(cancel, contains("whileStatus: 'invited'"));
  });
}
