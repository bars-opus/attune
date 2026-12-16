import 'package:attune/features/games/this_or_that/data/models/game_round.dart';
import 'package:flutter_test/flutter_test.dart';

/// Some seeded questions carry an icon's name ('golf', 'game') where the
/// emoji goes. Drawn as text it read "golf Mini golf" (owner 2026-12-13):
/// a plain word there is no emoji at all.
void main() {
  GameRound round({String? emojiA, String? emojiB}) => GameRound.fromJson({
    'id': 'r1',
    'session_id': 's1',
    'round_number': 1,
    'game_questions': {
      'question_text': 'Mini golf or arcade?',
      'option_a': 'Mini golf',
      'option_b': 'Arcade',
      'emoji_a': emojiA,
      'emoji_b': emojiB,
    },
  });

  test('a word in the emoji column is no emoji', () {
    final r = round(emojiA: 'golf', emojiB: 'game');
    expect(r.emojiA, isNull);
    expect(r.emojiB, isNull);
  });

  test('a real emoji is kept', () {
    final r = round(emojiA: '⛳', emojiB: '🕹️');
    expect(r.emojiA, '⛳');
    expect(r.emojiB, '🕹️');
  });

  test('none stays none', () {
    final r = round();
    expect(r.emojiA, isNull);
    expect(r.emojiB, isNull);
  });
}
