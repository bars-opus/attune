// lib/app/documentations/user_manual/data/games_docs.dart
//
// Documents Games as built: the seven games, the hub, a page for each game,
// the settings, leaving and the notifications. Sourced from the games
// platform plans (phases 2 to 5) and the games' own strings. The individual
// games (This or That, Truth or Dare, 36 Questions, Word Hunt, Snakes and
// Ladders) have their own docs elsewhere in this registry with the full
// play-by-play.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';

class GamesDocs implements DocumentationModule {
  @override
  int get order => 13;

  @override
  String getTitle(BuildContext context) => 'Games';

  @override
  String get id => 'games';

  @override
  String getSubtitle(BuildContext context) =>
      'Playful ways to connect with your partner';

  @override
  IconData get icon => Icons.sports_esports_outlined;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'games_overview',
      title: 'What Games are for',
      subtitle: 'Connection, not competition',
      icon: Icons.sports_esports_outlined,
      category: 'Games',
      order: 1,
      contents: [
        ManualContent(
          id: 'games_purpose',
          title: 'Play together, learn about each other',
          numberPrefix: '1',
          content:
              'Attune\'s Games are short, structured activities you and your partner play together — answering the same questions, comparing choices, and seeing where you match. They\'re designed to spark real conversation, not to score or rank you.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'games_list',
          title: 'Seven games',
          content: '',
          numberPrefix: '2',
          type: ManualContentType.bulletList,
          bulletPoints: [
            '**This or That:** Quick choices, shared reveals.',
            '**Truth or Dare:** Playful prompts for two.',
            '**36 Questions:** A slow, guided way to feel closer.',
            '**Word Hunt:** One hidden word. Find it your own way.',
            '**Snakes and Ladders:** No questions, just a die.',
            '**Chess:** A real game of chess, at your own pace.',
            '**Pool:** 8-ball, one shot at a time.',
          ],
        ),
        ManualContent(
          id: 'games_coming_soon',
          title: '',
          content:
              'The other games in Games are marked Coming soon. They can\'t be started yet.',
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'games_hub',
      title: 'Finding a game',
      subtitle: 'Games, and a page for each game',
      icon: Icons.grid_view_outlined,
      category: 'Games',
      order: 2,
      contents: [
        ManualContent(
          id: 'games_open_hub',
          title: 'Games and In play',
          numberPrefix: '1',
          content:
              'The games button in your chat opens Games. In play lists the games you and your partner have in progress. Where the app knows whose move it is, a row says Your turn, or Waiting for followed by your partner\'s name (Waiting for your partner when the name isn\'t known); where it can\'t tell, the row just names the game.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'games_page',
          title: 'A page for each game',
          numberPrefix: '2',
          content:
              'Each game has its own page with one button that says what you can do now: Play, Join, Your turn, Waiting for followed by your partner\'s name (Waiting for your partner when the name isn\'t known), or Play again. When the app can\'t tell whose move it is, the button says Open game. Under it are the game\'s rows — such as its tones, your own questions and Past games — and "?" explains how to play.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'games_play_invites',
          title: 'Play sends the invitation',
          numberPrefix: '3',
          content:
              'Play makes the invitation, and a card for the game appears in your chat. Tapping the card opens that game.',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'games_settings',
          title: 'The gear',
          numberPrefix: '4',
          content:
              'The gear on a game\'s screens holds Sound effects and Vibration. They\'re kept on this phone and apply to every game.',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'games_leaving',
      title: 'Leaving a game',
      subtitle: 'What it does differs by game',
      icon: Icons.logout,
      category: 'Games',
      order: 3,
      contents: [
        ManualContent(
          id: 'games_leave_by_game',
          title: 'The way out, game by game',
          content:
              'What leaving does differs by game, and each game\'s own topic says more. In the gear\'s settings:',
          numberPrefix: '1',
          type: ManualContentType.bulletList,
          bulletPoints: [
            '**This or That:** there\'s no Leave row in the settings. The game waits for you, with any pick you\'ve made saved.',
            '**Truth or Dare:** Leave game asks first, then ends the game for you and your partner.',
            '**36 Questions:** End journey asks first, then ends the journey for you and your partner.',
            '**Word Hunt:** during your hunt, Stop looking ends only your own looking. Before anyone has started, End this hunt asks first, then ends the hunt for you and your partner.',
            '**Snakes and Ladders:** End this game asks first, then ends the game for you and your partner.',
            '**Chess:** until you have each made your first move, End game asks first, then ends the game with no result. After that, Resign asks first, then ends the game and your partner wins.',
            '**Pool:** until two shots have been taken, End game asks first, then ends the game with no result. After that, Resign asks first, then ends the game and your partner wins.',
          ],
        ),
      ],
    ),
    ManualSection(
      id: 'games_pausing',
      title: 'Coming back to a game',
      subtitle: 'Life happens — your game waits for you',
      icon: Icons.pause_circle_outline,
      category: 'Games',
      order: 4,
      contents: [
        ManualContent(
          id: 'games_resume',
          title: 'Where it stands now',
          content:
              'If you close the app mid-game, opening the game again reads it afresh and shows where it stands now, including any move your partner made meanwhile.',
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'games_history',
          title: 'Looking back',
          content:
              'Finished games are listed under Past games on the pages of This or That, Truth or Dare, Word Hunt, Snakes and Ladders, Chess and Pool. In 36 Questions, Your journey and each chapter\'s answers hold what you wrote.',
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'games_notifications',
      title: 'Notifications',
      subtitle: 'A short note when a game needs you',
      icon: Icons.notifications_none_outlined,
      category: 'Games',
      order: 5,
      contents: [
        ManualContent(
          id: 'games_push_when',
          title: 'When you hear from a game',
          content: 'Attune sends you a notification:',
          numberPrefix: '1',
          type: ManualContentType.bulletList,
          bulletPoints: [
            'When it becomes your move: "Your move" and "A game is waiting for you."',
            'When your partner invites you: "A game is waiting".',
            'When your partner joins a game you started: "Game started" and "Your partner has joined." In Snakes and Ladders whoever joins rolls first, so you hear "Your move" after their roll instead.',
            'When your partner finishes a game: "Game finished".',
            'In This or That, when your partner sends you a reminder: "Your move" and "A game is waiting for you."',
          ],
        ),
        ManualContent(
          id: 'games_push_timing',
          title: 'About a minute later',
          content:
              'A move\'s notification comes about a minute after the move, and not at all if you\'ve played in the meantime. A finished game\'s is not sent if you\'ve already seen how it ended. None is sent when a game is left, declined or runs out. Between 10 pm and 8 am your time, a game\'s notification waits until 8 am, unless the game is being played right now.',
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'games_push_private',
          title: '',
          content:
              'A game\'s notification never names the game, so anyone who sees your lock screen can\'t tell what you\'re playing. It says one short line: that a game is waiting, that it\'s your move, that your partner has joined, or that the game has finished. It never says what anyone answered, picked or rolled. Inside Attune, the game\'s name shows as usual.',
          type: ManualContentType.important,
        ),
        ManualContent(
          id: 'games_push_tap',
          title: 'Tapping a notification',
          content:
              'Tapping a game\'s notification opens that game, even when Attune was closed. If that game can\'t be opened, Games opens instead.',
          numberPrefix: '3',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'games_push_off',
          title: '',
          content:
              'To stop them, switch off Enable Push Notifications in Settings → Notifications. That stops every push from Attune, not only the games\'.',
          type: ManualContentType.tip,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_games_score',
        question: 'Do Games keep score or rank us?',
        answer:
            'No. Games are about connection, not competition or scoring you against other couples. Matches are just a fun way to notice where you align — there\'s no leaderboard or grade attached.',
        category: 'Games',
        order: 1,
      ),
      FAQModel(
        id: 'faq_games_coming_soon',
        question: 'Why can\'t I start some of the games?',
        answer:
            'Those are marked Coming soon. For now you can play This or That, Truth or Dare, 36 Questions, Word Hunt, Snakes and Ladders, Chess and Pool.',
        category: 'Games',
        order: 2,
      ),
      FAQModel(
        id: 'faq_games_see_partner_first',
        question: 'Can I see my partner\'s answer before I submit mine?',
        answer:
            'No. In This or That and 36 Questions, answers stay hidden from each other until you\'ve both answered. That\'s intentional, so your answer is genuinely yours and not influenced by seeing theirs first.',
        category: 'Games',
        order: 3,
      ),
      FAQModel(
        id: 'faq_games_left_mid_game',
        question: 'What happens if I close the app in the middle of a game?',
        answer:
            'Your game is kept. Opening the game again shows where it stands now, including any move your partner made meanwhile.',
        category: 'Games',
        order: 4,
      ),
      FAQModel(
        id: 'faq_games_push_delay',
        question: 'Why does a "Your move" notification come a minute after the move?',
        answer:
            'Attune waits about a minute, and sends nothing if you\'ve played in the meantime, so you aren\'t notified about a game you\'re already playing.',
        category: 'Games',
        order: 5,
      ),
      FAQModel(
        id: 'faq_games_push_lock_screen',
        question: 'Can someone who sees my lock screen read our game?',
        answer:
            'No. A game\'s notification says only the game\'s name and that it\'s your move, that your partner has joined, or that the game has finished. It never shows what anyone answered, picked or rolled, or the game\'s tone.',
        category: 'Games',
        order: 6,
      ),
    ];
  }
}
