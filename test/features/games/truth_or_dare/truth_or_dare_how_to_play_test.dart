import '../../../helpers/manual_text.dart';
import 'dart:io';

import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/en.dart';

/// The words for the envelope game (2026-12-13): how to play, and the
/// manual no longer describing the removed swap, card flip or random type.
void main() {
  test('how to play describes envelopes and the partner\'s confirm', () {
    expect(truthOrDareGame.howToPlayIn(en), const [
      'Take turns. Whoever accepted the invite goes first.',
      'On your turn, choose an envelope: Truth or Dare. It opens to your '
          'question or your dare.',
      'Answer the truth, or do the dare and tap Done. Your partner confirms '
          'it before the next round.',
      'Ten rounds. There is no score.',
    ]);
  });

  test('the manual\'s Truth or Dare topic has no swap, face-down card or '
      '50/50', () {
    final text =
        manualSource('lib/app/documentations/user_manual/data/truth_or_dare_docs.dart').toLowerCase();
    for (final gone in ['swap', 'face-down', '50/50', 'randomly']) {
      expect(text.contains(gone), isFalse, reason: gone);
    }
    // The control: the new rules are there.
    expect(text.contains('envelope'), isTrue);
    expect(text.contains('confirm'), isTrue);
  });
}
