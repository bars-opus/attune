import 'dart:io';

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

  test('an abandoned game card is inert and labelled', () {
    // Cancelling leaves a card in the chat. It must stop being tappable:
    // routing into a game the initiator just withdrew would resume the
    // thing they cancelled.
    final bubble =
        File(
          'lib/features/games/presentation/widgets/game_message_bubble.dart',
        ).readAsStringSync();

    expect(bubble.contains("case 'abandoned':"), isTrue);
    // An ended card opens for Word Hunt and Snakes and Ladders alone (each
    // router says the game ended before it was played); every other
    // game's, a cancelled 36 Questions invitation included, stays shut.
    expect(
      bubble.contains(
        "if (status == 'abandoned') return _cardsOpenWhenOver.contains(gameType);",
      ),
      isTrue,
      reason: 'a cancelled invite must not remain openable from the chat',
    );
    final setLine = bubble
        .split('\n')
        .singleWhere((line) => line.contains('_cardsOpenWhenOver = {'));
    expect(setLine, isNot(contains('36_questions')));
    expect(setLine, isNot(contains('this_or_that')));
  });
}
