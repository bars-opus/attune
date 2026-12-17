// lib/features/quiz/data/communication_style_questions.dart
import 'package:attune/features/quiz/domain/models/question_data.dart';


class CommunicationStyleQuestions {
  static const String quizType = 'communication';
  // 2: plain wording, same items and scoring (owner 2026-12-16).
  static const int instrumentVersion = 2;

  static List<QuestionData> getAllQuestions() {
    return [
      // Screen 1 — Questions 1 to 5
      QuestionData(
        globalIndex: 0,
        text: 'I say what I need clearly and directly.',
        dimension: 'assertive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Plans for the weekend are being made and you\'d really like a quiet night in. Do you say that plainly — "I\'d like us to stay in on Saturday" — or hint, wait, and hope someone picks up on it?',
      ),
      QuestionData(
        globalIndex: 1,
        text: 'I keep my real feelings to myself to avoid a disagreement.',
        dimension: 'passive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You say "I don\'t mind" when you do mind. You skip mentioning the thing that hurt because the evening is going well. How often do you keep what you really feel to yourself so things stay smooth?',
      ),
      QuestionData(
        globalIndex: 2,
        text: 'When I strongly disagree, I cut the other person off before they finish.',
        dimension: 'aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You\'re in the middle of a disagreement and they\'re explaining their side, but you can already see where it\'s going. Do you wait until they\'ve finished — or does your answer come out before they get there?',
      ),
      QuestionData(
        globalIndex: 3,
        text: 'When I\'m frustrated, I sometimes use sarcasm instead of saying what\'s wrong.',
        dimension: 'passive_aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'They\'re late again, and you\'re annoyed. Instead of saying so, does something like "oh, glad you could make it" come out — a joke with an edge, rather than the plain words?',
      ),
      QuestionData(
        globalIndex: 4,
        text: 'I can set a boundary in a respectful way.',
        dimension: 'assertive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Someone close keeps calling late at night, or borrowing things without asking. Can you tell them what isn\'t okay for you, kindly and clearly — or does it feel too hard to say, or come out sharper than you meant?',
      ),

      // Screen 2 — Questions 6 to 10
      QuestionData(
        globalIndex: 5,
        text: 'I find it hard to say no, even when I don\'t want to agree.',
        dimension: 'passive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'A friend asks for a favour you don\'t have time for, or your partner wants to go somewhere you\'d rather not. When you don\'t want to agree, how easy is it to actually say no?',
      ),
      QuestionData(
        globalIndex: 6,
        text: 'When something goes wrong, I\'m quick to point at what the other person did wrong.',
        dimension: 'aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'The booking fell through, the bill was missed, the plan went wrong. In the first moments, where does your mind go — to fixing it, or to what the other person did that caused it?',
      ),
      QuestionData(
        globalIndex: 7,
        text: 'Sometimes I say yes to something, then hold it against the other person later.',
        dimension: 'passive_aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You said yes to their family visiting, or to the plan you didn\'t love. Later, does it come out sideways — a sigh, a comment, a cooler evening — rather than at the time you agreed?',
      ),
      QuestionData(
        globalIndex: 8,
        text: 'I make room for the other person\'s view while I explain mine.',
        dimension: 'assertive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'They say "when you did that, it bothered me." Can you stay curious about how it felt for them while still explaining what you meant — or does your mind jump straight to defending yourself?',
      ),
      QuestionData(
        globalIndex: 9,
        text: 'I keep quiet about a problem, even when it matters to me.',
        dimension: 'passive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'There\'s something that keeps bothering you: the chores, the money, how often you see their friends. It matters to you. Do you bring it up — or keep waiting for the right moment that never quite comes?',
      ),

      // Screen 3 — Questions 11 to 15
      QuestionData(
        globalIndex: 10,
        text: 'When I\'m frustrated, my words can get harsh or cold.',
        dimension: 'aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You\'re tired, frustrated, and the conversation isn\'t going well. Do your words stay the way you\'d normally talk — or do they get cutting, short, or dismissive of what they\'re saying?',
      ),
      QuestionData(
        globalIndex: 11,
        text: 'Sometimes I go quiet on purpose to show I\'m unhappy, instead of saying why.',
        dimension: 'passive_aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Something they did upset you. Instead of telling them, do you go quiet on purpose — shorter replies, less warmth, not answering — so they feel it without you saying what\'s wrong?',
      ),
      QuestionData(
        globalIndex: 12,
        text: 'I can disagree without attacking who the other person is.',
        dimension: 'assertive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            '"I need a heads-up when plans change" versus "you always do this to me." Same frustration, different sentence. When you disagree, do you stay on the issue — or does it become about the kind of person they are?',
      ),
      QuestionData(
        globalIndex: 13,
        text: 'I put my own needs aside, even when I\'d rather speak up.',
        dimension: 'passive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You\'d like to see your own friends this weekend, or you need a night to rest, but their plan is already set. Do you say what you\'d prefer — or quietly put your own needs aside again?',
      ),
      QuestionData(
        globalIndex: 14,
        text: 'When I feel strongly about something, I take over the conversation.',
        dimension: 'aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'A topic comes up that you care a lot about. Do you leave room for them to speak and finish their thoughts — or do you end up doing most of the talking and steering where it goes?',
      ),

      // Screen 4 — Questions 16 to 20
      QuestionData(
        globalIndex: 15,
        text: 'When I feel hurt, I sometimes make a sideways dig.',
        dimension: 'passive_aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'They forgot something that mattered to you. Instead of saying "that hurt," does it come out as a side comment later — "well, some of us remember these things" — in front of them or others?',
      ),
      QuestionData(
        globalIndex: 16,
        text: 'I can ask for what I need without demanding it.',
        dimension: 'assertive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You ask them to call you when they land. They forget. Do you just tell them you\'d like it next time — or do they get the cold shoulder, a lecture, or a guilt trip about it later?',
      ),
      QuestionData(
        globalIndex: 17,
        text: 'I find it hard to speak up when others might disagree.',
        dimension: 'passive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'At a family meal or with friends, the conversation turns and you see it differently. If you think people might disagree with you, how hard is it to say what you actually think?',
      ),
      QuestionData(
        globalIndex: 18,
        text: 'When we argue, I blame the other person for how they act.',
        dimension: 'aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'In the middle of an argument, do you find yourself listing what they did — "you never help," "you always forget" — or do you stick to what happened and how it felt for you?',
      ),
      QuestionData(
        globalIndex: 19,
        text: 'Instead of raising a problem directly, I let my frustration show in other ways.',
        dimension: 'passive_aggressive',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Something\'s bothering you, but you don\'t bring it up. Still, it shows: doors close a little harder, you sigh, you\'re slower to reply. Do you let the frustration leak out instead of saying what it is?',
      ),
    ];
  }
}
