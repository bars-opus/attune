import 'dart:ui' show Locale;
// Owner 2026-12-16: the three Know yourself quizzes in plain wording
// (docs/superpowers/specs/2026-12-16-quiz-wording-rewrite.md). Only the
// words change: every item keeps its dimension and scoring direction.
// Communication and Conflict move to instrument version 2.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:io';

import 'package:attune/features/quiz/data/attachment_questions.dart';
import 'package:attune/features/quiz/data/communication_style_questions.dart';
import 'package:attune/features/quiz/data/conflict_style_questions.dart';
import 'package:attune/features/quiz/domain/models/question_data.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

const _conflict = <int, String>{
  0: 'When we disagree, I try to understand what each of us is really worried about.',
  1: 'When the result really matters to me, I push hard for what I want.',
  2: 'Sometimes I step back from a disagreement instead of dealing with it right away.',
  3: 'Sometimes I let go of what I want to keep the peace.',
  4: 'I look for a middle ground we can both accept.',
  5: 'I take time to find an answer that gives each of us what matters most.',
  6: 'When we disagree, I argue hard for what I believe is right.',
  7: 'When a hard talk feels pointless or like too much, I put it off.',
  8: 'I may go along with what the other person wants, even when I want something else.',
  9: 'I\'m willing to give up part of what I want so we can agree.',
  10: 'I invite an open talk so we can solve the problem together.',
  11: 'When time is short, I\'m happy to push for a clear decision.',
  12: 'When I\'m not ready to keep going, I pull back from the disagreement.',
  13: 'I may give in because the relationship matters more to me than the issue.',
  14: 'I suggest we both shift a little so we can move on.',
  15:
      'I work with the other person to find a new answer neither of us thought of at first.',
  16: 'I hold my ground when something I believe in is at stake.',
  17: 'I\'d rather leave some disagreements alone than sort out every one.',
};
const _communication = <int, String>{
  0: 'I say what I need clearly and directly.',
  1: 'I keep my real feelings to myself to avoid a disagreement.',
  2: 'When I strongly disagree, I cut the other person off before they finish.',
  3: 'When I\'m frustrated, I sometimes use sarcasm instead of saying what\'s wrong.',
  4: 'I can set a boundary in a respectful way.',
  5: 'I find it hard to say no, even when I don\'t want to agree.',
  6: 'When something goes wrong, I\'m quick to point at what the other person did wrong.',
  7: 'Sometimes I say yes to something, then hold it against the other person later.',
  8: 'I make room for the other person\'s view while I explain mine.',
  9: 'I keep quiet about a problem, even when it matters to me.',
  10: 'When I\'m frustrated, my words can get harsh or cold.',
  11:
      'Sometimes I go quiet on purpose to show I\'m unhappy, instead of saying why.',
  12: 'I can disagree without attacking who the other person is.',
  13: 'I put my own needs aside, even when I\'d rather speak up.',
  14: 'When I feel strongly about something, I take over the conversation.',
  15: 'When I feel hurt, I sometimes make a sideways dig.',
  17: 'I find it hard to speak up when others might disagree.',
  18: 'When we argue, I blame the other person for how they act.',
  19:
      'Instead of raising a problem directly, I let my frustration show in other ways.',
};
const _attachment = <int, String>{
  3: 'I find it hard to let myself depend on my partner.',
  8: 'I worry a lot that my partner will leave me.',
  11: 'I feel smothered when a relationship gets close too fast.',
  16: 'I often feel I want more closeness than my partner does.',
  18: 'I rarely worry that my partner will leave me.',
  20: 'I sometimes feel I value my partner more than they value me.',
  22: 'I get anxious when my partner is slow to reply.',
  24: 'Most of the time, I feel at ease in my relationship.',
};

// Dimension and reverse flag per item, as before the rewrite.
const _conflictKey = <(String, bool)>[
  ('collaborating', false),
  ('competing', false),
  ('avoiding', false),
  ('accommodating', false),
  ('compromising', false),
  ('collaborating', false),
  ('competing', false),
  ('avoiding', false),
  ('accommodating', false),
  ('compromising', false),
  ('collaborating', false),
  ('competing', false),
  ('avoiding', false),
  ('accommodating', false),
  ('compromising', false),
  ('collaborating', false),
  ('competing', false),
  ('avoiding', false),
];
const _communicationKey = <(String, bool)>[
  ('assertive', false),
  ('passive', false),
  ('aggressive', false),
  ('passive_aggressive', false),
  ('assertive', false),
  ('passive', false),
  ('aggressive', false),
  ('passive_aggressive', false),
  ('assertive', false),
  ('passive', false),
  ('aggressive', false),
  ('passive_aggressive', false),
  ('assertive', false),
  ('passive', false),
  ('aggressive', false),
  ('passive_aggressive', false),
  ('assertive', false),
  ('passive', false),
  ('aggressive', false),
  ('passive_aggressive', false),
];
const _attachmentKey = <(String, bool)>[
  ('A', false),
  ('V', false),
  ('A', false),
  ('V', false),
  ('A', true),
  ('V', false),
  ('A', false),
  ('V', true),
  ('A', false),
  ('V', false),
  ('A', false),
  ('V', false),
  ('A', true),
  ('V', false),
  ('A', false),
  ('V', true),
  ('A', false),
  ('V', false),
  ('A', true),
  ('V', false),
  ('A', false),
  ('V', true),
  ('A', false),
  ('V', false),
  ('A', true),
];

void _check(
  List<QuestionData> qs,
  Map<int, String> wording,
  List<(String, bool)> key,
) {
  expect(qs.length, key.length);
  for (final q in qs) {
    if (wording.containsKey(q.globalIndex)) {
      expect(
        q.textFor(_en),
        wording[q.globalIndex],
        reason: 'item ${q.globalIndex + 1}',
      );
    }
    expect(
      (q.dimension, q.isReverseScored),
      key[q.globalIndex],
      reason: 'item ${q.globalIndex + 1} keeps its scoring',
    );
  }
}

void main() {
  test(
    'Conflict: plain wording, same scoring',
    () => _check(
      ConflictStyleQuestions.getAllQuestions(),
      _conflict,
      _conflictKey,
    ),
  );
  test(
    'Communication: plain wording, same scoring',
    () => _check(
      CommunicationStyleQuestions.getAllQuestions(),
      _communication,
      _communicationKey,
    ),
  );
  test(
    'Attachment: the fixed items, same scoring',
    () => _check(
      AttachmentQuestions.getAllQuestions(),
      _attachment,
      _attachmentKey,
    ),
  );

  test('Communication and Conflict are instrument version 2', () {
    expect(CommunicationStyleQuestions.instrumentVersion, 2);
    expect(ConflictStyleQuestions.instrumentVersion, 2);
  });

  test('the server saves Conflict results as instrument version 2', () {
    final migrations =
        Directory('supabase/migrations')
            .listSync()
            .whereType<File>()
            .where(
              (f) => f.readAsStringSync().contains(
                'FUNCTION public.save_conflict_quiz_result',
              ),
            )
            .map((f) => f.path)
            .toList()
          ..sort();
    final latest = File(migrations.last).readAsStringSync();
    expect(latest, contains("'instrument_version', 2"));
    expect(latest, isNot(contains("'instrument_version', 1")));
  });
}
