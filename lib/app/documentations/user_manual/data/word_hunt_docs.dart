// lib/app/documentations/user_manual/data/word_hunt_docs.dart
//
// Documents Word Hunt as built. Sourced from the game's strings
// (lib/features/games/word_hunt/domain/word_hunt_strings.dart), the phase 4a
// plan's "What changed for a player" and the phase 5 plan.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';

class WordHuntDocs implements DocumentationModule {
  @override
  int get order => 17;

  @override
  String getTitle(BuildContext context) => 'Word Hunt';

  @override
  String get id => 'wordHunt';

  @override
  String getSubtitle(BuildContext context) =>
      'One hidden word. Find it your own way.';

  @override
  IconData get icon => Icons.grid_on_outlined;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'wh_what_it_is',
      title: 'What a hunt is',
      subtitle: 'One word, one grid, two hunters',
      icon: Icons.grid_on_outlined,
      category: 'Word Hunt',
      order: 1,
      contents: [
        ManualContent(
          id: 'wh_intro',
          title: 'One hidden word',
          numberPrefix: '1',
          content:
              'One word is hidden in a grid of letters. It can run in any direction, backwards and diagonally too. To mark it, drag across its letters.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_alone',
          title: 'Each of you hunts alone',
          numberPrefix: '2',
          content:
              'You and your partner hunt for the same word in the same grid, each on your own and whenever you like. Your clock starts when you tap Start, and you each have 10 minutes. You see nothing of your partner\'s hunt until you have both finished.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_no_score',
          title: '',
          content:
              'Nothing is scored either way, and a wrong guess costs nothing.',
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'wh_playing',
      title: 'Playing a hunt',
      subtitle: 'From the invitation to the result',
      icon: Icons.play_circle_outline,
      category: 'Word Hunt',
      order: 2,
      contents: [
        ManualContent(
          id: 'wh_invite',
          title: 'Starting a hunt',
          numberPrefix: '1',
          content:
              'Tap Play on Word Hunt\'s page to invite your partner; a card for the hunt appears in your chat. Your partner can join the hunt or tap Not now, and until they join you can cancel the invitation.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_start',
          title: 'Start',
          numberPrefix: '2',
          content:
              'Once the hunt is joined, the Start step tells you how long the word is. Nothing is timed until you tap Start, so you can begin whenever you are ready.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_clock',
          title: 'The clock',
          numberPrefix: '3',
          content:
              'In the last minute the clock counts down. At zero the board locks and "Time is up." shows.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_wait',
          title: 'Waiting for your partner',
          numberPrefix: '4',
          content:
              'When you find the word, or your time runs out, you wait for your partner. The wait shows nothing of theirs, and becomes the result by itself once they have finished.',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'wh_result',
      title: 'The result',
      subtitle: 'Shared, never ranked',
      icon: Icons.flag_outlined,
      category: 'Word Hunt',
      order: 3,
      contents: [
        ManualContent(
          id: 'wh_result_what',
          title: 'What the result shows',
          numberPrefix: '1',
          content:
              'When each of you has finished, the result opens: the word, your two times side by side, and where the word was on the board, also for whoever did not find it.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_result_again',
          title: 'Play again and Past games',
          numberPrefix: '2',
          content:
              'Play again starts a new hunt. On Word Hunt\'s page, See the last hunt opens the latest result, and Past games lists your finished hunts.',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'wh_leaving',
      title: 'Leaving a hunt',
      subtitle: 'What each way out ends',
      icon: Icons.logout,
      category: 'Word Hunt',
      order: 4,
      contents: [
        ManualContent(
          id: 'wh_stop_looking',
          title: 'Stop looking',
          numberPrefix: '1',
          content:
              'During your hunt, Stop looking in the settings (the gear) asks first, then ends only your own looking. Back, while your clock runs, asks the same question. You see where the word was when your partner has finished too.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_end_hunt',
          title: 'End this hunt',
          numberPrefix: '2',
          content:
              'On the Start step, while nobody has started looking, End this hunt in the settings asks first, then ends the hunt for you and your partner.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'wh_end_refused',
          title: '',
          content:
              'If your partner has already started, the hunt can no longer be ended, and you see "This hunt could not be ended. It may already have begun."',
          type: ManualContentType.important,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_wh_together',
        question: 'Do we have to play at the same time?',
        answer:
            'No. You each hunt on your own, whenever you like. Your clock starts only when you tap Start.',
        category: 'Word Hunt',
        order: 1,
      ),
      FAQModel(
        id: 'faq_wh_partner_progress',
        question: 'Can I see how my partner is doing?',
        answer:
            'No. The wait shows nothing of your partner\'s hunt. You see both times, and where the word was, once each of you has finished.',
        category: 'Word Hunt',
        order: 2,
      ),
      FAQModel(
        id: 'faq_wh_stop',
        question: 'Does Stop looking end the hunt for my partner?',
        answer:
            'No. Stop looking ends only your own looking. Your partner can still finish theirs, and the result opens when they have.',
        category: 'Word Hunt',
        order: 3,
      ),
      FAQModel(
        id: 'faq_wh_ended_unplayed',
        question: 'What does "This hunt ended before it was played." mean?',
        answer:
            'The invitation was cancelled, declined, or ran out before the hunt was played. You can start a new one from Word Hunt whenever you like.',
        category: 'Word Hunt',
        order: 4,
      ),
    ];
  }
}
