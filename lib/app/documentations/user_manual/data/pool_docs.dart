// lib/app/documentations/user_manual/data/pool_docs.dart
//
// Documents Pool (8-ball) as built. Sourced from the game's strings
// (lib/features/games/pool/domain/pool_strings.dart: How to play, the rules
// sheet, the foul sentences, the settings and the step controls) and the
// referee's migrations (supabase/migrations/2027011310090*_pool_*.sql). The
// How to play lines and the foul sentences are compared with PoolStrings,
// and the 14 days, the 200 shots and the 48 hours with the migrations, by
// test/app/documentations/pool_docs_test.dart.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';

class PoolDocs implements DocumentationModule {
  @override
  int get order => 22;

  @override
  String getTitle(BuildContext context) => 'Pool';

  @override
  String get id => 'pool';

  @override
  String getSubtitle(BuildContext context) => '8-ball, one shot at a time';

  @override
  IconData get icon => Icons.circle_outlined;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'pool_playing',
      title: 'Playing',
      subtitle: 'One shot at a time, whenever you have a minute',
      icon: Icons.circle_outlined,
      category: 'Pool',
      order: 1,
      contents: [
        ManualContent(
          id: 'pool_turns',
          title: 'Taking turns',
          numberPrefix: '1',
          content:
              'Pool is a game of 8-ball for the two of you. Tap Play on Pool\'s page to invite your partner, and a card for the game appears in your chat. Until your partner joins you can cancel the invitation, and when your partner invites you, you can join the game or tap Not now.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_breaker',
          title: 'Who breaks',
          numberPrefix: '2',
          content:
              'Whoever accepts the invitation takes the first shot, the break, as in the other games. So if you take turns inviting, you take turns breaking. The invitation says who breaks.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_no_clock',
          title: 'There is no clock',
          numberPrefix: '3',
          content:
              'There is no clock. Shoot whenever you have a minute, and your partner is told when it is their shot.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_notifications',
          title: '',
          content:
              'When the turn passes to you, a notification says "Your move" about a minute later. A run of shots by your partner sends one notification, not one for each shot, and it never names the game, your partner or a ball. The end of a game sends "Game finished".',
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'pool_shot',
      title: 'Taking a shot',
      subtitle: 'Aim, pull the cue and let go',
      icon: Icons.ads_click_outlined,
      category: 'Pool',
      order: 2,
      contents: [
        ManualContent(
          id: 'pool_aim',
          title: 'Aiming',
          numberPrefix: '1',
          content:
              'Drag anywhere on the table to aim, and use the ruler under the table to turn the aim a little at a time. The aim line shows a ring where the cue ball will be when it touches the first ball, where that ball will go, and where the cue ball goes after it. If the first ball in line is one you may not hit first, its ring is crossed out in red. On a small phone a magnifier shows the ring close up while you aim.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_pull',
          title: 'Pulling the cue',
          numberPrefix: '2',
          content:
              'Pull the cue to the right to choose how hard to hit, and let go to shoot. Slide it back to the start to cancel. The shot plays on your phone at once, and it is sent while the balls roll.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_spin',
          title: 'Spin',
          numberPrefix: '3',
          content:
              'Tap the cue ball button to choose where the cue strikes the cue ball, which gives it spin. Striking it low brings the cue ball back after it hits, striking it high makes it follow, and striking it to one side makes it come off a cushion wider or shorter. The spin goes back to the middle after every shot.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_in_hand',
          title: 'The cue ball in hand',
          numberPrefix: '4',
          content:
              'When you have the cue ball in hand, it starts where it may go down, and you can drag it anywhere on the table, except on another ball or in a pocket. On the break it has to go behind the line. You can shoot without moving it.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_how_to_play',
          title: 'How to play, in five lines',
          numberPrefix: '5',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            'Drag anywhere on the table to aim, and use the ruler under the table to turn the aim a little at a time.',
            'Pull the cue to the right to choose how hard to hit, and let go to shoot. Slide it back to the start to cancel.',
            'Tap the cue ball button to choose where the cue strikes the cue ball, which gives it spin.',
            'You and your partner take turns. Pocket all of your balls, solids or stripes, then call a pocket and put the 8 ball in it to win.',
            'There is no clock. Shoot whenever you have a minute, and your partner is told when it is their shot.',
          ],
        ),
        ManualContent(
          id: 'pool_settings',
          title: 'The game\'s settings',
          numberPrefix: '6',
          content:
              'The gear holds two switches that are kept on your phone only. Show the aim line is on to begin with, and switched off it hides the lines the table draws before a shot. Step controls is off to begin with, and switched on it puts buttons in place of dragging, so you can aim with Aim at…, choose how hard to hit from five steps, set the spin and shoot with taps alone, which also suits a screen reader. How to play in the gear shows the first game\'s tour again.',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'pool_rules',
      title: 'The rules',
      subtitle: 'The break, solids and stripes, and the 8 ball',
      icon: Icons.menu_book_outlined,
      category: 'Pool',
      order: 3,
      contents: [
        ManualContent(
          id: 'pool_break',
          title: 'The break',
          numberPrefix: '1',
          content:
              'The game starts with the break. Place the cue ball anywhere behind the line and shoot into the rack. A ball has to go into a pocket, or four balls have to reach a cushion, or the break is a foul. If the 8 ball goes in on the break, it is put back on its spot.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_groups',
          title: 'Solids and stripes',
          numberPrefix: '2',
          content:
              'After the break the table is open, so nobody has solids or stripes yet, and you may aim at any ball except the 8 ball. The first ball pocketed on a shot with no foul decides the groups. If it is a solid, numbered 1 to 7, whoever shot it has the solids, and the other player has the stripes, numbered 9 to 15. Both phones say who has which.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_good_shot',
          title: 'A good shot',
          numberPrefix: '3',
          content:
              'The cue ball has to touch one of your own balls first. Then a ball has to go into a pocket, or a ball has to reach a cushion. If one of your own balls goes in, you shoot again, and otherwise the turn passes to your partner.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_eight',
          title: 'The 8 ball and its pocket',
          numberPrefix: '4',
          content:
              'When all your balls are gone, you are on the 8 ball. Tap the pocket you will put it in, then shoot. The cue ball has to touch the 8 ball first. You call a pocket only for the 8 ball, so any other ball that goes in counts, wherever it falls.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_rules_sheet',
          title: '',
          content:
              'The rules are in the game too. Why? under a foul opens them at the rule that foul broke.',
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'pool_fouls',
      title: 'Fouls',
      subtitle: 'What a foul is, and what follows',
      icon: Icons.error_outline,
      category: 'Pool',
      order: 4,
      contents: [
        ManualContent(
          id: 'pool_foul_list',
          title: 'The fouls, as the game says them',
          numberPrefix: '1',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            'The cue ball did not touch any ball.',
            'While the table is open, the cue ball may not touch the 8 ball first.',
            'The cue ball has to touch one of your own balls first.',
            'You are on the 8 ball, so the cue ball has to touch it first.',
            'After the cue ball touched a ball, no ball went into a pocket or reached a cushion.',
            'The cue ball went into a pocket.',
            'On the break, a ball has to go into a pocket or four balls have to reach a cushion.',
          ],
        ),
        ManualContent(
          id: 'pool_foul_after',
          title: 'Ball in hand',
          numberPrefix: '2',
          content:
              'After every foul, the break included, the turn passes and the other player has the cue ball in hand, so they can place it anywhere on the table. A ball that went into a pocket on a foul stays down, whoever\'s it was, but it does not decide solids and stripes.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_foul_why',
          title: 'Why a shot was a foul',
          numberPrefix: '3',
          content:
              'The line under the table says what happened in one sentence, then what follows from it. Tap Why? beside it to open the rules at the one that shot broke.',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'pool_ending',
      title: 'How a game ends',
      subtitle: 'The 8 ball, resigning, 200 shots, or a game left too long',
      icon: Icons.flag_outlined,
      category: 'Pool',
      order: 5,
      contents: [
        ManualContent(
          id: 'pool_win_lose',
          title: 'Winning and losing',
          numberPrefix: '1',
          content:
              'You win by pocketing the 8 ball in the pocket you called. You lose if you pocket it before your own balls are gone, in a pocket you did not call, or on a foul. The result says who won and how, and shows the table as it was left.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_draw',
          title: 'A draw after 200 shots',
          numberPrefix: '2',
          content:
              'If nobody has won after 200 shots between you, the game is a draw.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_resign',
          title: 'Resigning',
          numberPrefix: '3',
          content:
              'Once two shots have been taken, Resign in the game\'s settings asks first, then ends the game and your partner wins. It is the only way to leave a game in play.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_left',
          title: 'A game left for 14 days',
          numberPrefix: '4',
          content:
              'If nobody shoots for 14 days, the game ends with no winner. It then says that nobody shot for 14 days and how many shots were taken, and you can start a new one from Pool\'s page whenever you like.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_before_begun',
          title: 'Ending a game before it has begun',
          numberPrefix: '5',
          content:
              'An invitation that nobody answers ends after 48 hours. After your partner joins, and until two shots have been taken, End game in the game\'s settings asks first, then ends the game with no result, so it does not count.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_pause',
          title: '',
          content:
              'If your shared space is paused or ended, a game of pool in play ends with no winner.',
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'pool_history',
      title: 'Your partner\'s shots and past games',
      subtitle: 'Every shot replayed, and every finished game',
      icon: Icons.history,
      category: 'Pool',
      order: 6,
      contents: [
        ManualContent(
          id: 'pool_replay',
          title: 'Your partner\'s shots',
          numberPrefix: '1',
          content:
              'When you open the game after your partner has shot, each of their shots plays on your table in order, with a short pause between them, and the line under the table says what each one did. The top of the screen counts them. Skip takes you straight to the table as it is now. Each shot plays only once on your phone, so opening the game again replays nothing.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'pool_past',
          title: 'Past games',
          numberPrefix: '2',
          content:
              'On Pool\'s page, See the last game opens the latest result, and Past games lists your finished games, newest first, each with how it ended. Tap one to see its result and the table as it was left. Play again on a result invites your partner to the next game, and they break.',
          type: ManualContentType.text,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_pool_take_back',
        question: 'Can I take a shot back?',
        answer:
            'No. A shot counts as soon as it is sent. Before you let go, you can slide the cue back to the start to cancel it.',
        category: 'Pool',
        order: 1,
      ),
      FAQModel(
        id: 'faq_pool_not_sent',
        question: 'What if my shot does not send?',
        answer:
            'The shot plays to its end, then the balls go back to where they stood and the game says your shot did not send. Check your connection and tap Send again, which sends that same shot, so the balls do not get a second try. If the game could not check a shot, it says that the shot did not count, and you can take it again.',
        category: 'Pool',
        order: 2,
      ),
      FAQModel(
        id: 'faq_pool_call',
        question: 'Why do I have to call a pocket?',
        answer:
            'Only the 8 ball needs a called pocket, so a game is never won by accident. Every other ball counts wherever it goes in. When you are on the 8 ball, tap the pocket you will put it in before you shoot.',
        category: 'Pool',
        order: 3,
      ),
    ];
  }
}
