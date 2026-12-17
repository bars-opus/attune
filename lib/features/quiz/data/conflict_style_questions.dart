// lib/features/quiz/data/conflict_style_questions.dart

import 'package:attune/features/quiz/domain/models/question_data.dart';

class ConflictStyleQuestions {
  static const String quizType = 'conflict';
  // 2: plain wording, same items and scoring (owner 2026-12-16).
  static const int instrumentVersion = 2;

  static List<QuestionData> getAllQuestions() {
    return [
      // Screen 1 — Questions 1 to 5
      QuestionData(
        globalIndex: 0,
        text:
            'When we disagree, I try to understand what each of us is really worried about.',
        dimension: 'collaborating',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You\'re in the middle of an argument about money or plans. Can you still listen and think clearly enough to ask what\'s really worrying them — or does your mind stay on winning your own side of it?',
      ),
      QuestionData(
        globalIndex: 1,
        text:
            'When the result really matters to me, I push hard for what I want.',
        dimension: 'competing',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Where you\'ll spend the holidays, a big purchase, a move — and you care a lot how it turns out. Do you push hard for what you want, or hold it more loosely?',
      ),
      QuestionData(
        globalIndex: 2,
        text:
            'Sometimes I step back from a disagreement instead of dealing with it right away.',
        dimension: 'avoiding',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Right after a fight they ask "what\'s wrong?" Can you answer then — or do you need an hour, or a night, before the words are even there and you\'re ready to talk it through?',
      ),
      QuestionData(
        globalIndex: 3,
        text: 'Sometimes I let go of what I want to keep the peace.',
        dimension: 'accommodating',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You\'d rather go to the beach; they want the mountains. Things are calm and you don\'t want to spoil that. How often do you let go of what you wanted just to keep the peace?',
      ),
      QuestionData(
        globalIndex: 4,
        text: 'I look for a middle ground we can both accept.',
        dimension: 'compromising',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You want to spend more; they want to save. You want to see family every weekend; they want fewer visits. Do you look for something in the middle you can both live with?',
      ),

      // Screen 2 — Questions 6 to 10
      QuestionData(
        globalIndex: 5,
        text:
            'I take time to find an answer that gives each of us what matters most.',
        dimension: 'collaborating',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'A disagreement about chores or plans could be settled fast, but it would leave one of you unhappy. Do you take the time to keep talking until there\'s an answer that works for both of you?',
      ),
      QuestionData(
        globalIndex: 6,
        text:
            'When we disagree, I argue hard for what I believe is right.',
        dimension: 'competing',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You\'re sure you\'re right about the decision in front of you. In the discussion, do you argue your case strongly and keep making it — or say your piece once and let it be?',
      ),
      QuestionData(
        globalIndex: 7,
        text:
            'When a hard talk feels pointless or like too much, I put it off.',
        dimension: 'avoiding',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'A conversation about something hard is coming up, and you\'re tired or it already feels like too much. Do you put it off until another time — or have it now, even when it\'s heavy?',
      ),
      QuestionData(
        globalIndex: 8,
        text:
            'I may go along with what the other person wants, even when I want something else.',
        dimension: 'accommodating',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Where to eat, which film, whose friends to see this weekend. When they prefer something different, how often do you just go along with their choice?',
      ),
      QuestionData(
        globalIndex: 9,
        text:
            'I\'m willing to give up part of what I want so we can agree.',
        dimension: 'compromising',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You wanted two weeks away; they wanted one. To agree, would you settle for ten days — giving up part of what you hoped for so you can both move on?',
      ),

      // Screen 3 — Questions 11 to 15
      QuestionData(
        globalIndex: 10,
        text: 'I invite an open talk so we can solve the problem together.',
        dimension: 'collaborating',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Something isn\'t working between you — the evenings, the money, the housework. Do you invite them to talk it through together, openly, rather than deciding it on your own?',
      ),
      QuestionData(
        globalIndex: 11,
        text:
            'When time is short, I\'m happy to push for a clear decision.',
        dimension: 'competing',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'The flight needs booking tonight, or the landlord needs an answer today. When there\'s no time for long talks, are you comfortable pushing for a clear decision now?',
      ),
      QuestionData(
        globalIndex: 12,
        text:
            'When I\'m not ready to keep going, I pull back from the disagreement.',
        dimension: 'avoiding',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Things get heated and you go blank. No words, maybe you want to leave the room, or you feel far away while they\'re still talking. Do you step out of the disagreement until you\'re ready to come back to it?',
      ),
      QuestionData(
        globalIndex: 13,
        text:
            'I may give in because the relationship matters more to me than the issue.',
        dimension: 'accommodating',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'It\'s a small issue, but you see it differently. Thinking of the two of you, does keeping things good between you matter more to you than getting your way on this one?',
      ),
      QuestionData(
        globalIndex: 14,
        text:
            'I suggest we both shift a little so we can move on.',
        dimension: 'compromising',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You\'re both stuck on your own answer. Do you suggest you each give a little — "I\'ll do this if you do that" — so you can move on together?',
      ),

      // Screen 4 — Questions 16 to 18
      QuestionData(
        globalIndex: 15,
        text:
            'I work with the other person to find a new answer neither of us thought of at first.',
        dimension: 'collaborating',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Neither of your first ideas works for both of you. Do you work on it together until something new comes up — an option neither of you had thought of at the start?',
      ),
      QuestionData(
        globalIndex: 16,
        text:
            'I hold my ground when something I believe in is at stake.',
        dimension: 'competing',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Something touches a value that matters deeply to you: honesty, how you treat family, how money is used. In a disagreement about it, do you hold firm — or does it feel open to give way?',
      ),
      QuestionData(
        globalIndex: 17,
        text:
            'I\'d rather leave some disagreements alone than sort out every one.',
        dimension: 'avoiding',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Some things you\'ll never fully agree on: politics, a relative, how tidy the kitchen needs to be. Do you let some of those differences rest — or does each one need sorting out?',
      ),
    ];
  }
}
