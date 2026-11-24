import 'dart:convert';
import 'dart:math';

import 'package:attune/features/games/truth_or_dare/data/repositories/truth_or_dare_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Which catalogue prompt a round is given: at random among those the
/// couple has not seen, then among those not yet played in this game, and
/// only once every one has been played in this game may one come back.
void main() {
  // Five catalogue prompts of one kind and tone, in table order.
  final candidates = [
    for (var i = 1; i <= 5; i++)
      {'id': 'q$i', 'question_text': 'Prompt $i', 'active': true},
  ];
  final all = {for (final row in candidates) row['id']! as String};

  /// [draws] choices with one seeded Random, by id.
  List<String> draw({
    Set<String> seen = const {},
    Set<String> used = const {},
    int draws = 200,
    int seed = 7,
  }) {
    final random = Random(seed);
    return [
      for (var i = 0; i < draws; i++)
        chooseTruthOrDarePrompt(
              candidates: candidates,
              seenIds: seen,
              usedInSession: used,
              random: random,
            )!['id']
            as String,
    ];
  }

  test('never a seen prompt while an unseen one is left', () {
    final picks = draw(seen: {'q1', 'q2', 'q3'});
    expect(picks, isNotEmpty);
    expect(picks.toSet(), {'q4', 'q5'});
  });

  test('never one already played in this game while another is left, even '
      'once all have been seen', () {
    final picks = draw(seen: all, used: {'q1', 'q2', 'q4'});
    expect(picks, isNotEmpty);
    expect(picks.toSet(), {'q3', 'q5'});
  });

  test('a prompt played in this game is not drawn again though the couple '
      'has not marked it seen (a dare swapped away)', () {
    final picks = draw(used: {'q1'});
    expect(picks, isNotEmpty);
    expect(picks, isNot(contains('q1')));
    expect(picks.toSet(), {'q2', 'q3', 'q4', 'q5'});
  });

  test('when every prompt has been played in this game, one still comes '
      'back, any of them', () {
    final picks = draw(seen: all, used: all);
    expect(picks, isNotEmpty);
    expect(picks.toSet(), all);
  });

  test('over many draws every prompt comes up, not always the first', () {
    for (final seen in [<String>{}, all]) {
      final picks = draw(seen: seen);
      expect(picks.toSet(), all, reason: 'seen: $seen');
      // Not table order: the first is not the usual answer.
      final firsts = picks.where((id) => id == 'q1').length;
      expect(firsts, lessThan(picks.length ~/ 2), reason: 'seen: $seen');
    }
  });

  test('no candidates: nothing to choose', () {
    expect(
      chooseTruthOrDarePrompt(
        candidates: const [],
        seenIds: const {},
        usedInSession: const {},
        random: Random(1),
      ),
      isNull,
    );
  });

  group('what counts as played in this game', () {
    test('each round\'s prompt, and a dare swapped away for a truth', () {
      final used = truthOrDareQuestionIdsUsed([
        {'question_id': 'q1', 'custom_question_data': null},
        // A partner's own prompt names no catalogue prompt.
        {
          'question_id': null,
          'custom_question_data': jsonEncode({'id': 'c1', 'content': 'Mine'}),
        },
        // A swap: the truth on the round, the dare it replaced kept beside
        // it -- as written (a string) and as read back (a map).
        {
          'question_id': 'q2',
          'custom_question_data': jsonEncode({
            'swapped_from_question_id': 'd7',
          }),
        },
        {
          'question_id': 'q3',
          'custom_question_data': {'swapped_from_question_id': 'd8'},
        },
      ]);
      expect(used, {'q1', 'q2', 'd7', 'q3', 'd8'});
    });

    test('the swap keeps the dare it replaced beside the truth it gives', () {
      final columns = truthOrDarePromptColumns({
        'is_custom': false,
        'question_id': 'q2',
        'question_type': 'truth',
        'custom_question_data': null,
      }, swappedFromQuestionId: 'd7');
      expect(columns['question_id'], 'q2');
      expect(jsonDecode(columns['custom_question_data'] as String), {
        'swapped_from_question_id': 'd7',
      });
      // The control: a round that is not a swap keeps nothing there.
      expect(
        truthOrDarePromptColumns({
          'is_custom': false,
          'question_id': 'q2',
          'custom_question_data': null,
        })['custom_question_data'],
        isNull,
      );
    });
  });
}
