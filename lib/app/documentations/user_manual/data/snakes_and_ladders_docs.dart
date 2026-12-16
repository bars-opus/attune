// lib/app/documentations/user_manual/data/snakes_and_ladders_docs.dart
//
// Documents Snakes and Ladders as built. Sourced from the game's strings
// (lib/features/games/snakes_and_ladders/domain/snakes_strings.dart), the
// phase 4b plan's "What changed for a player" and the phase 5 plan.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';

class SnakesAndLaddersDocs implements DocumentationModule {
  @override
  int get order => 18;

  @override
  String getTitle(BuildContext context) => 'Snakes and Ladders';

  @override
  String get id => 'snakesAndLadders';

  @override
  String getSubtitle(BuildContext context) => 'No questions, just a die';

  @override
  IconData get icon => Icons.casino_outlined;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'snl_board',
      title: 'The board',
      subtitle: 'A hundred squares, ladders and snakes',
      icon: Icons.casino_outlined,
      category: 'Snakes and Ladders',
      order: 1,
      contents: [
        ManualContent(
          id: 'snl_intro',
          title: 'Take turns rolling one die',
          numberPrefix: '1',
          content:
              'You and your partner take turns rolling one die, and your token moves that many squares up a board of 100. Land at the foot of a ladder and you climb to its top; land on a snake\'s head and you slide down to its tail.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'snl_tokens',
          title: 'Your token and your partner\'s',
          numberPrefix: '2',
          content:
              'You are a yellow disc and your partner a blue diamond. Under where each token is, one line says what the last roll did and one says whose roll it is.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'snl_no_clock',
          title: '',
          content: 'There is no clock. Roll whenever you like.',
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'snl_playing',
      title: 'Playing a game',
      subtitle: 'From the invitation to 100',
      icon: Icons.play_circle_outline,
      category: 'Snakes and Ladders',
      order: 2,
      contents: [
        ManualContent(
          id: 'snl_invite',
          title: 'Starting a game',
          numberPrefix: '1',
          content:
              'Tap Play on Snakes and Ladders\' page to invite your partner; a card for the game appears in your chat. Whoever joins has the opening roll. Until your partner joins you can cancel the invitation. When your partner invites you, you can join the game or tap Not now.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'snl_roll',
          title: 'A roll',
          numberPrefix: '2',
          content:
              'On your turn, pull the die down and let go. The further you pull, the more it tumbles before it lands. The number it lands on is still pure chance. Then your token walks square by square, and climbs a ladder or slides down a snake.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'snl_replay',
          title: 'Your partner\'s move',
          numberPrefix: '3',
          content:
              'Your partner\'s move plays on your phone when it arrives, and once more when you open the game after they rolled. A tap ends the replay. Your own last roll is never replayed.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'snl_exact',
          title: 'The exact number for 100',
          numberPrefix: '4',
          content:
              'You need the exact number to land on 100. Roll more and your token turns back from 100. From square 94 on, the line that says whose roll it is gives you the exact number you need.',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'snl_result',
      title: 'Reaching 100',
      subtitle: 'Said the same way to each of you',
      icon: Icons.flag_outlined,
      category: 'Snakes and Ladders',
      order: 3,
      contents: [
        ManualContent(
          id: 'snl_result_what',
          title: 'The result',
          numberPrefix: '1',
          content:
              'The game ends when one of you reaches 100. The result says "You reached 100" or names your partner, the same for each of you but for the name. It also shows what the last roll did, how many rolls the game took, and the final board.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'snl_result_again',
          title: 'Play again and Past games',
          numberPrefix: '2',
          content:
              'Play again starts a new game; if your partner has already started the next one, it opens that. On Snakes and Ladders\' page, See the last game opens the latest result, and Past games lists your finished games.',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'snl_leaving',
      title: 'Ending a game',
      subtitle: 'It ends for you and your partner',
      icon: Icons.logout,
      category: 'Snakes and Ladders',
      order: 4,
      contents: [
        ManualContent(
          id: 'snl_end_game',
          title: 'End this game',
          numberPrefix: '1',
          content:
              'While a game is in play, End this game in the settings (the gear) asks first, then ends the game for you and your partner. Nobody reaches 100, and the game shows how far each of you got.',
          type: ManualContentType.text,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_snl_score',
        question: 'Does the game keep score?',
        answer:
            'No. The result says who reached 100, and it reads the same for each of you but for the name.',
        category: 'Snakes and Ladders',
        order: 1,
      ),
      FAQModel(
        id: 'faq_snl_first_roll',
        question: 'Who rolls first?',
        answer: 'Whoever joins the game has the opening roll.',
        category: 'Snakes and Ladders',
        order: 2,
      ),
      FAQModel(
        id: 'faq_snl_missed_move',
        question: 'I wasn\'t watching when my partner rolled. Can I see it?',
        answer:
            'Yes. Their move plays once more when you open the game after they rolled. A tap ends the replay.',
        category: 'Snakes and Ladders',
        order: 3,
      ),
    ];
  }
}
