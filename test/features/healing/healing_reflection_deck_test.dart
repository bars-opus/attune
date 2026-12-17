// Healing's reflection, one prompt per card like Know yourself's quizzes
// (owner 2026-12-17): the deck header with a 1/3 count, Next and Back, the
// last card completes. Answers stay free text; nothing is scored. The
// example bullets sit on their line's first row.
import 'package:attune/features/healing/presentation/providers/healing_providers.dart';
import 'package:attune/features/healing/presentation/screens/healing_reflection_screen.dart';
import 'package:attune/features/healing/presentation/widgets/healing_stage_notes.dart';
import 'package:attune/features/onboarding/presentation/widgets/answer_prompt_card.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_count.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/flow_harness.dart';
import 'w9e/support/healing_fakes.dart';

const _q1 = 'What do you want to understand about what happened?';
const _q2 = 'What did you learn about yourself?';
const _q3 = 'What would you like to carry forward?';

class _Repo extends FakeHealingRepository {
  final updates = <Map<String, dynamic>>[];
  final completed = <String>[];

  @override
  Future<void> updateReflection({
    required String journeyId,
    required Map<String, dynamic> answers,
  }) async => updates.add(answers);

  @override
  Future<void> completeReflection(String journeyId) async =>
      completed.add(journeyId);
}

Finder _label(String q) => find.textContaining(q);

Future<_Repo> _pump(WidgetTester t, {bool pushed = false}) async {
  final repo = _Repo();
  await pumpFlowScreen(
    t,
    pushed
        // A page under it, so finishing has somewhere to go back to.
        ? () => Builder(
          builder:
              (context) => TextButton(
                onPressed:
                    () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder:
                            (_) => HealingReflectionScreen(
                              journey: testJourney(stage: 1),
                            ),
                      ),
                    ),
                child: const Text('open'),
              ),
        )
        : () => HealingReflectionScreen(journey: testJourney(stage: 1)),
    overrides: [
      healingRepositoryProvider.overrideWithValue(repo),
      healingGenerationServiceProvider.overrideWithValue(
        FakeHealingGeneration([]),
      ),
    ],
  );
  await t.pumpAndSettle();
  if (pushed) {
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
  }
  return repo;
}

Future<void> _tap(WidgetTester t, String label) async {
  await t.ensureVisible(find.text(label));
  await t.pumpAndSettle();
  await t.tap(find.text(label));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('one prompt at a time, with the 1/3 count', (t) async {
    await _pump(t);
    expect(_label(_q1), findsOneWidget);
    expect(_label(_q2), findsNothing);
    expect(_label(_q3), findsNothing);
    final count = t.widget<QuizCount>(find.byType(QuizCount));
    expect((count.current, count.total), (1, 3));
    expect(find.text('Reflection'), findsOneWidget);
    expect(find.text('Skip for now'), findsOneWidget);
    expect(find.text('Back'), findsNothing);
    // The deck card is the card: no second card inside it.
    expect(
      find.descendant(
        of: find.byType(AnswerPromptCard),
        matching: find.byType(CardInkWell),
      ),
      findsNothing,
    );
  });

  testWidgets('Next and Back keep what was written', (t) async {
    await _pump(t);
    await t.enterText(find.byType(TextFormField), 'fixable');
    await _tap(t, 'Next');
    expect(_label(_q2), findsOneWidget);
    expect(t.widget<QuizCount>(find.byType(QuizCount)).current, 2);
    await _tap(t, 'Back');
    expect(_label(_q1), findsOneWidget);
    expect(find.text('fixable'), findsOneWidget);
  });

  testWidgets('the last card completes with every answer', (t) async {
    final repo = await _pump(t, pushed: true);
    await t.enterText(find.byType(TextFormField), 'a');
    await _tap(t, 'Next');
    await t.enterText(find.byType(TextFormField), 'b');
    await _tap(t, 'Next');
    expect(_label(_q3), findsOneWidget);
    expect(find.text('Next'), findsNothing);
    await t.enterText(find.byType(TextFormField), 'c');
    await _tap(t, 'Complete reflection');
    expect(repo.updates.last, {'answer1': 'a', 'answer2': 'b', 'answer3': 'c'});
    expect(repo.completed, ['j1']);
    expect(find.byType(HealingReflectionScreen), findsNothing);
  });

  testWidgets('the example bullet sits on the first line of its example', (
    t,
  ) async {
    await _pump(t);
    final example = find.text('My part in how things went, not just theirs');
    final bullet = find.descendant(
      of: find.ancestor(of: example, matching: find.byType(Row)).first,
      matching: find.text('•'),
    );
    final textBox = t.getRect(example);
    final dot = t.getRect(bullet);
    // Same line box: the dot's centre is inside the first line of the text.
    final lineHeight = textBox.height; // one line
    expect(dot.center.dy, greaterThan(textBox.top));
    expect(dot.center.dy, lessThan(textBox.top + lineHeight));
    expect(find.byType(AnswerPromptCard), findsOneWidget);
  });

  testWidgets('the header icon flies in from the journey screen', (t) async {
    await _pump(t);
    expect(
      find.byWidgetPredicate(
        (w) => w is Hero && w.tag == healingStageIconHeroTag(1),
      ),
      findsOneWidget,
    );
  });
}
