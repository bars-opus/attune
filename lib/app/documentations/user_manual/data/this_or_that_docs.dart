// lib/app/documentations/user_manual/data/this_or_that_docs.dart
//
// Documents the This or That game. Sourced from
// lib/architecture/THIS_OR_THAT.md.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';

class ThisOrThatDocs implements DocumentationModule {
  @override
  int get order => 15;

  @override
  String getTitle(BuildContext context) => 'This or That';

  @override
  String get id => 'thisOrThat';

  @override
  String getSubtitle(BuildContext context) =>
      'Fast, fun binary choices — see how you match';

  @override
  IconData get icon => Icons.compare_arrows;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'tot_how_it_works',
      title: 'How it works',
      subtitle: 'Ten quick questions, no wrong answers',
      icon: Icons.swap_horiz,
      category: 'This or That',
      order: 1,
      contents: [
        ManualContent(
          id: 'tot_intro',
          title: 'Answer all ten, then see if you match',
          numberPrefix: '1',
          content:
              'A game is ten simple either-or questions, like "Pizza or Pasta?" You each answer all ten on your own phone, in your own time, then lock your answers in. Neither of you sees the other\'s picks until you have both locked in. Then the reveal turns every answer over, one question at a time, and shows where you matched.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tot_length',
          title: 'Quick by design',
          content:
              'A full game is 10 questions, usually around 5 minutes — short enough to play during a coffee break, with no pressure to get things "right." There are no wrong answers here.',
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tot_change_answer',
          title: '',
          content:
              'Before you lock in, you can change any answer: the review lists all ten, and tapping one takes you back to it. Once you have locked in, your answers stay as they are.',
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'tot_landing',
      title: 'Starting a game',
      subtitle: 'This or That\'s page',
      icon: Icons.tune,
      category: 'This or That',
      order: 2,
      contents: [
        ManualContent(
          id: 'tot_tones',
          title: 'Five tones',
          content:
              'On This or That\'s page, pick a tone to start a game:',
          numberPrefix: '1',
          type: ManualContentType.bulletList,
          bulletPoints: [
            '**Connecting:** Easy questions that bring you closer.',
            '**Romantic:** Soft, affectionate, and a little dreamy.',
            '**Playful:** Silly choices and surprising debates.',
            '**Spicy:** Flirty choices with extra heat.',
            '**Intimate:** Deeper adult questions, with consent.',
          ],
        ),
        ManualContent(
          id: 'tot_intimate',
          title: '',
          content:
              'Intimate first asks you to choose it together: the tone includes adult questions for committed couples, and your partner will also be asked before the game begins.',
          type: ManualContentType.important,
        ),
        ManualContent(
          id: 'tot_landing_rows',
          title: 'Your questions and Past games',
          content:
              'Your questions holds the questions you write yourself. Past games lists your finished games.',
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'tot_choosing_source',
      title: 'Your questions in a game',
      subtitle: 'Shared questions join the ten',
      icon: Icons.shuffle,
      category: 'This or That',
      order: 3,
      contents: [
        ManualContent(
          id: 'tot_source_turn',
          title: 'How the ten are chosen',
          content:
              'When your partner accepts a game, the ten questions are dealt for the tone you picked. Up to three of them can be questions one of you wrote and shared for that tone; the rest come from the preset deck.',
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'tot_custom_questions',
      title: 'Writing your own questions',
      subtitle: 'Make the game personal',
      icon: Icons.edit_note,
      category: 'This or That',
      order: 4,
      contents: [
        ManualContent(
          id: 'tot_custom_what',
          title: 'Two options, your way',
          content:
              'You can create your own binary question with two custom options (and optional emoji for each) to make the game feel personal to your relationship — inside jokes, shared memories, anything you like.',
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tot_custom_sharing',
          title: 'Sharing and privacy',
          content:
              'By default, a custom question you create is shared with your partner so it can come up during play. You can choose to make one private instead, keeping it just for your own reference.',
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'tot_ending',
      title: 'Finishing a session',
      subtitle: 'Your match count, and one moment worth remembering',
      icon: Icons.flag_outlined,
      category: 'This or That',
      order: 5,
      contents: [
        ManualContent(
          id: 'tot_end_screen',
          title: 'The end screen',
          content:
              'After the reveal, you\'ll see how many times you matched, plus one "most interesting pick" — usually the question where your answers differed most, or an especially memorable one. From there you can play again or try another game.',
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tot_one_active',
          title: '',
          content:
              'You can have one This or That game with your partner at a time. While it\'s under way, This or That\'s page hides the tones, and its button opens the game in progress.',
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'tot_reminder',
      title: 'Send a reminder',
      subtitle: 'A gentle nudge, only in This or That',
      icon: Icons.notifications_none_outlined,
      category: 'This or That',
      order: 6,
      contents: [
        ManualContent(
          id: 'tot_reminder_when',
          title: 'When you can send one',
          content:
              'This or That is the only game with a reminder. When you\'ve locked in your answers and your partner hasn\'t, Send a reminder appears on This or That\'s page two hours after you locked in; the waiting screen offers the same nudge. Once one is sent, it isn\'t offered again for four hours.',
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'tot_reminder_words',
          title: '',
          content:
              'The reminder is sent to your partner as a notification that says only "Your move" and "A game is waiting for you." — not the game, not your name, not the question, not your pick.',
          type: ManualContentType.tip,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_tot_see_partner_first',
        question: 'Can I see my partner\'s answer before I pick mine?',
        answer:
            'No — you each answer all ten on your own, and your partner\'s answers stay hidden until you have both locked in. That keeps your picks genuinely your own.',
        category: 'This or That',
        order: 1,
      ),
      FAQModel(
        id: 'faq_tot_change_mind',
        question: 'Can I change my answer after picking?',
        answer:
            'Yes, until you lock in. The review lists all ten answers; tap one to change it. Once you lock in, your answers stay as they are.',
        category: 'This or That',
        order: 2,
      ),
      FAQModel(
        id: 'faq_tot_low_match',
        question: 'What if we don\'t match very often?',
        answer:
            'That\'s completely normal, and there\'s no penalty for it. This or That isn\'t about scoring high — differing answers are often the most interesting conversation starters.',
        category: 'This or That',
        order: 3,
      ),
      FAQModel(
        id: 'faq_tot_custom_default',
        question: 'Are my custom questions shared with my partner automatically?',
        answer:
            'By default, yes — custom questions are shared so they can appear during play. You can mark one as private if you\'d rather keep it to yourself.',
        category: 'This or That',
        order: 4,
      ),
      FAQModel(
        id: 'faq_tot_second_game',
        question: 'Can we play a second game while one is already going?',
        answer:
            'Not for This or That — only one game can be under way with your partner at a time. While it is, This or That\'s page hides the tones, and its button opens the game in progress.',
        category: 'This or That',
        order: 5,
      ),
    ];
  }
}
