// lib/features/quiz/data/attachment_questions.dart
import 'package:attune/features/quiz/domain/models/question_data.dart';


class AttachmentQuestions {
  static List<QuestionData> getAllQuestions() {
    return [
      // Screen 1 — Questions 1 to 5
      QuestionData(
        globalIndex: 0,
        text: 'I worry about whether my partner really cares about me.',
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'They\'ve been busy and a bit distant this week. Nothing is wrong that you know of, but part of you is already wondering if they\'re losing interest. How often does that worry show up?',
      ),
      QuestionData(
        globalIndex: 1,
        text: 'I prefer not to rely on my partner too much.',
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You\'re sick, or having a rough week, and you need help. How comfortable is it to lean on your partner — not whether you could cope alone, but whether relying on them feels safe?',
      ),
      QuestionData(
        globalIndex: 2,
        text: 'I often wonder if my partner truly wants to be with me.',
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You\'re arguing about something small. For some people it\'s just an argument. For others, a voice in the back of their mind is asking "is this it — are we breaking up?"',
      ),
      QuestionData(
        globalIndex: 3,
        text: 'I find it hard to let myself depend on my partner.',
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Something upset you today. Do you want to sit with it alone until you\'ve figured it out — or do you want to call your partner and talk it through right away?',
      ),
      QuestionData(
        globalIndex: 4,
        text: 'I feel comfortable sharing my feelings with my partner.',
        dimension: 'A',
        isReverseScored: true, // R
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Something small hurt you today, or something made you really happy. When your partner asks how your day was, do you tell them what you actually felt — or give the short version and keep the rest to yourself?',
      ),

      // Screen 2 — Questions 6 to 10
      QuestionData(
        globalIndex: 5,
        text: 'I get uncomfortable when a partner wants to be very close.',
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'They want to text all day, talk through everything, spend most free time together. Does that feel good — or does something in you tighten up and want room?',
      ),
      QuestionData(
        globalIndex: 6,
        text: 'I need a lot of reassurance that my partner loves me.',
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'They said they love you last week. Does that carry you through today — or do you need a reply, a text, something today before you feel settled again?',
      ),
      QuestionData(
        globalIndex: 7,
        text: 'I find it easy to be emotionally open with my partner.',
        dimension: 'V',
        isReverseScored: true, // R
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'A quiet evening together, and the talk turns personal: a fear, an old memory, something you\'re unsure about. Does it come out easily — or do you change the subject, make a joke, or keep it light?',
      ),
      QuestionData(
        globalIndex: 8,
        text: 'I worry a lot that my partner will leave me.',
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Nothing has gone wrong. Still, you find yourself picturing the day they decide to leave, or reading small things as signs it\'s coming. How much of your mind does that worry take up?',
      ),
      QuestionData(
        globalIndex: 9,
        text: 'I keep my guard up even in relationships I really care about.',
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You care about this person and things are going well. Even so, is there a part of you that holds back — keeping some things unsaid, ready in case it goes wrong? Or do you let them all the way in?',
      ),

      // Screen 3 — Questions 11 to 15
      QuestionData(
        globalIndex: 10,
        text: 'When my partner is away I find myself worrying about them.',
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'They\'ve got a weekend away with friends, a trip for work, an evening you\'re not part of. While they\'re gone, does it sit fine with you — or do you keep wondering where they are and whether they\'re alright?',
      ),
      QuestionData(
        globalIndex: 11,
        text: 'I feel smothered when a relationship gets close too fast.',
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'It\'s early, and they\'re keen: messages every hour, plans for next month, "I miss you" after two days. Does that feel lovely — or does it feel like the walls are closing in and you need to step back?',
      ),
      QuestionData(
        globalIndex: 12,
        text: 'I feel secure knowing my partner is there for me.',
        dimension: 'A',
        isReverseScored: true, // R
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You\'ve just had a bad fight. Do you assume you\'ll find your way back to each other, and that they\'re still on your side — or does it feel like something might not recover?',
      ),
      QuestionData(
        globalIndex: 13,
        text: 'I find it difficult to trust a partner completely.',
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'They say they\'ll be home by eight, or that the message was from a work friend. Do you take their word for it and move on — or does part of you keep checking, keeping a little doubt in reserve?',
      ),
      QuestionData(
        globalIndex: 14,
        text: 'Small things my partner does can make me feel unloved.',
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'They said "fine" — but something in how they said it was different. Or they forgot to ask about your day. Do small moments like that pass by — or do they land as a sign that you matter less to them?',
      ),

      // Screen 4 — Questions 16 to 20
      QuestionData(
        globalIndex: 15,
        text: 'Being emotionally intimate with someone feels natural to me.',
        dimension: 'V',
        isReverseScored: true, // R
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Being really known by someone: they see you tired, unsure, upset, not at your best. Does that kind of closeness feel easy and natural to you — or does it feel like hard work, or something to manage?',
      ),
      QuestionData(
        globalIndex: 16,
        text: 'I often feel I want more closeness than my partner does.',
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You\'d like to talk every evening; they\'re happy with every few days. You want to share everything; they share less. How often do you feel you\'re the one reaching for more closeness than they are?',
      ),
      QuestionData(
        globalIndex: 17,
        text: 'I tend to keep my romantic partner at a certain distance.',
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Think of how much of your life your partner really sees: your friends, your worries, your plans, your bad days. Do you let them into all of it — or keep some rooms closed, even when nothing is wrong?',
      ),
      QuestionData(
        globalIndex: 18,
        text: 'I rarely worry that my partner will leave me.',
        dimension: 'A',
        isReverseScored: true, // R
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Things are good between you. Do you simply enjoy it — or does a quiet fear of being left sit in the background, even when there\'s no sign of it at all?',
      ),
      QuestionData(
        globalIndex: 19,
        text: 'Opening up fully to a partner makes me feel exposed.',
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You\'re about to tell them something real — something you\'re ashamed of, or a need you\'ve never said out loud. In that moment, does it feel like relief — or like standing there with no armour on?',
      ),

      // Screen 5 — Questions 21 to 25
      QuestionData(
        globalIndex: 20,
        text: 'I sometimes feel I value my partner more than they value me.',
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You remembered the small thing they mentioned, planned the evening, sent the first message. Do you sometimes feel you put in more than you get back — that they matter more to you than you do to them?',
      ),
      QuestionData(
        globalIndex: 21,
        text: 'I am comfortable with my partner knowing most things about me.',
        dimension: 'V',
        isReverseScored: true, // R
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Your partner knows your past, your money worries, the embarrassing story, what you\'re really like when you\'re stressed. How comfortable are you with them knowing most things about you, not only the parts you choose to show?',
      ),
      QuestionData(
        globalIndex: 22,
        text: 'I get anxious when my partner is slow to reply.',
        dimension: 'A',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'Message left on read. A quiet evening after a tense moment. A day with no contact when there usually is. Is that just quiet — or is it loud and hard to sit through?',
      ),
      QuestionData(
        globalIndex: 23,
        text: 'I value my independence more than closeness in a relationship.',
        dimension: 'V',
        isReverseScored: false,
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'You\'re getting closer to someone, and it\'s going well. Do you still want a part of yourself that stays just yours — your own thoughts, your own decisions — or does the closeness itself feel like what makes you feel safe?',
      ),
      QuestionData(
        globalIndex: 24,
        text: 'Most of the time, I feel at ease in my relationship.',
        dimension: 'A',
        isReverseScored: true, // R
        // Situation only (QuestionData.description); owner 2026-12-16.
        description:
            'An ordinary week with no big problems. Do you feel settled and at ease in the relationship — or still a little on alert, rereading the chat at midnight and checking for signs that something is off?',
      ),
    ];
  }
}
