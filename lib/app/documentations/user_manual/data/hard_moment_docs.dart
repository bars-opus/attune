// lib/app/documentations/user_manual/data/hard_moment_docs.dart
//
// "In a hard moment" — the conflict toolkit in Chat (Spec 8, research 06
// B3; 05 Part C). Listed only while conflict_toolkit and
// private_safety_check are on (DocumentationRegistry). Describes what each
// tool does and never does; quotes only reviewed wording (the first pause
// message, the reply, the repair phrases), never a [DRAFT] text.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';

class HardMomentDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => 'In a hard moment';

  @override
  String get id => 'hardMoment';

  @override
  String getSubtitle(BuildContext context) =>
      'A pause, a repair, an apology or a gentler start — in your own words';

  @override
  IconData get icon => Icons.self_improvement_outlined;

  @override
  int get order => 7;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'hard_moment_what',
      title: 'What this is',
      subtitle: 'Four small tools for when things get heated',
      icon: Icons.self_improvement_outlined,
      category: 'Hard moments',
      order: 1,
      contents: [
        ManualContent(
          id: 'hard_moment_where',
          title: 'Where to find it',
          numberPrefix: '1',
          content:
              'In Chat, tap the heart at the top and choose "In a hard moment". You get four tools: Take a pause, Repair, Help me apologise and Start a conversation. You can also long-press the send button to open Repair straight away.',
        ),
        ManualContent(
          id: 'hard_moment_never_sends',
          title: '',
          content:
              'Nothing here sends on its own. Repair, apology and conversation tools only fill in your message box — you can change every word, or not send it at all. Take a pause sends one fixed message, and only when you tap Send.',
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'hard_moment_pause',
      title: 'Take a pause',
      subtitle: 'Step back, with a time to come back',
      icon: Icons.timer_outlined,
      category: 'Hard moments',
      order: 2,
      contents: [
        ManualContent(
          id: 'hard_moment_pause_how',
          title: 'A message that names your return',
          numberPrefix: '1',
          content:
              'Choose one of three short messages and tap Send. Each one says you are stepping back for a set time and that you will come back — for example: "I\'m getting flooded. I\'m stepping back for 30 minutes, not away from you. I\'ll come back." It arrives as an ordinary message.',
        ),
        ManualContent(
          id: 'hard_moment_pause_timer',
          title: 'A timer only you can see',
          numberPrefix: '2',
          content:
              'A small card above your message box counts down your break, with a reminder to do something calming. When the time is up it says "Time to check back in" and offers Start a conversation. Your partner never sees a timer.',
        ),
        ManualContent(
          id: 'hard_moment_pause_reply',
          title: 'One optional reply',
          numberPrefix: '3',
          content:
              'Your partner may see a one-tap reply under your pause: "Okay. I\'ll be here." It is offered once, for up to an hour, and only until they write anything else. They never have to use it.',
        ),
        ManualContent(
          id: 'hard_moment_pause_research',
          title: '',
          content:
              'A break of twenty minutes or more, with a stated return, lets the body settle after a heated moment. Saying when you\'ll be back is what keeps a pause from feeling like walking away.',
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'hard_moment_repair',
      title: 'Repair',
      subtitle: 'A short line to soften things',
      icon: Icons.healing_outlined,
      category: 'Hard moments',
      order: 3,
      contents: [
        ManualContent(
          id: 'hard_moment_repair_list',
          title: 'Six phrases to start from',
          numberPrefix: '1',
          content: 'Tap one and it is added to your message:',
          type: ManualContentType.bulletList,
          bulletPoints: [
            'Can we start over?',
            'I see my part in this.',
            'That came out wrong.',
            'I\'m on your side, even now.',
            'Can we slow down?',
            'I need a minute, then I\'m back.',
          ],
        ),
      ],
    ),
    ManualSection(
      id: 'hard_moment_apology',
      title: 'Help me apologise',
      subtitle: 'In your own words',
      icon: Icons.edit_note_outlined,
      category: 'Hard moments',
      order: 4,
      contents: [
        ManualContent(
          id: 'hard_moment_apology_fields',
          title: 'Four short prompts',
          numberPrefix: '1',
          content:
              'Fill in as many as you like; the first is the only one you need:',
          type: ManualContentType.bulletList,
          bulletPoints: [
            '**What I did**',
            '**What it cost you**',
            '**What I\'ll do to repair it**',
            '**One thing I\'ll do differently**',
          ],
        ),
        ManualContent(
          id: 'hard_moment_apology_action',
          title: '',
          content:
              'A promise isn\'t a repair; an action is. The apology never asks for forgiveness, and your partner is never asked to accept it — there is no "forgiven" button and no record that you apologised.',
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'hard_moment_start',
      title: 'Start a conversation',
      subtitle: 'What happened, how it felt, what you need',
      icon: Icons.forum_outlined,
      category: 'Hard moments',
      order: 5,
      contents: [
        ManualContent(
          id: 'hard_moment_start_how',
          title: 'A gentler first sentence',
          numberPrefix: '1',
          content:
              'Write what happened ("When…") and how it felt ("I feel…"). Then, if you like, pick a need and say what you\'re asking for. The app joins them into one sentence for your message box.',
        ),
        ManualContent(
          id: 'hard_moment_start_tip',
          title: '',
          content:
              'Describe what happened, not who they are. "When plans change at the last minute, I feel unsettled" opens a conversation; "You always ruin plans" closes one.',
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'hard_moment_never',
      title: 'What never happens',
      subtitle: 'No counts, no records, no scoreboard',
      icon: Icons.block_flipped,
      category: 'Hard moments',
      order: 6,
      contents: [
        ManualContent(
          id: 'hard_moment_never_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            'Nothing counts how often either of you paused, repaired or apologised.',
            'Your partner is never told which tool you used.',
            'A pause and its reply are never read by Attune\'s AI and never affect Pulse.',
            'No tool appears on its own or nudges you to use it.',
          ],
        ),
        ManualContent(
          id: 'hard_moment_outside',
          title: '',
          content:
              'If a disagreement keeps coming back, or you feel unsafe, the menu (⋮) in each tool opens "A trained outside perspective", and from there "Find support" lists helplines near you. Safety resources is also in Settings, any time.',
          type: ManualContentType.important,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => const [
    // Owner 2026-12-16: "Read more" on the sheet opens this page, so these
    // come first: what a hard moment is, then each tool in a real
    // situation, with its own reviewed words. Examples of what a person
    // writes are theirs, put together exactly as the tools join them.
    FAQModel(
      id: 'faq_hard_moment_what',
      question: 'What counts as a hard moment?',
      answer:
          'Any time a conversation between you starts to hurt more than it helps. You might notice you are typing faster, reading their message for what is wrong with it, wanting to win rather than understand, or going quiet because anything you say will come out sharp. It can be a big disagreement or a small one that landed badly on a long day.\n\nEvery couple has these moments. They are not a sign that something is wrong with you or your relationship. What matters most is what you do next, and these tools are there to help with that next step.\n\nThey are made for ordinary disagreements between two people who both feel safe. If you are ever afraid of your partner, see "What if I feel unsafe?" below.',
      category: 'Hard moments',
      order: 1,
    ),
    FAQModel(
      id: 'faq_hard_moment_pause_when',
      question: 'When is it time to take a pause?',
      answer:
          'When you can feel that you are too upset to listen. Your heart is racing, your thoughts are running ahead, or you are about to send something you would not say if you were calm. That is often called being flooded, and nobody can listen well while it lasts.\n\nFor example: a conversation about money is turning into a quick back-and-forth, and you notice you are rereading their last message to find the next thing to answer. You could send:\n\n"I\'m getting flooded. I\'m stepping back for 30 minutes, not away from you. I\'ll come back."\n\nThen do something that calms you, rather than going over the argument in your head. When your timer ends, come back, even if it is only to say you are ready to talk again. Coming back when you said you would is what makes a pause feel safe for your partner rather than like being left.',
      category: 'Hard moments',
      order: 2,
    ),
    FAQModel(
      id: 'faq_hard_moment_repair_use',
      question: 'How might I use the repair phrases?',
      answer:
          'A repair is a small move that turns a conversation back toward each other. It works best early and kept short, and you can add your own words after it. Some examples:\n\n• You snapped about the dishes and it sounded harsher than you meant: "That came out wrong." Then say what you did mean.\n• You are both repeating the same points and getting nowhere: "Can we start over?"\n• You realise they have a point: "I see my part in this." Then name the part, in a sentence.\n• They seem hurt or have gone quiet after you disagreed: "I\'m on your side, even now."\n• Messages are flying faster than either of you can think: "Can we slow down?"\n• You need a moment, but not a full break: "I need a minute, then I\'m back."\n\nA repair does not always land the first time, and that is all right. Trying again a little later still counts.',
      category: 'Hard moments',
      order: 3,
    ),
    FAQModel(
      id: 'faq_hard_moment_apology_example',
      question: 'What does a good apology sound like?',
      answer:
          'It names what you did, shows you understand what it cost them, and says what you will actually do. It does not explain the hurt away or ask for anything back.\n\nFor example, you forgot to pick your partner up from the station. In Help me apologise you might write that you forgot to pick them up, that they waited in the cold and felt like an afterthought, what you will do to put it right, and what you will do differently. Your message box would then read:\n\n"I\'m sorry I forgot to pick you up from the station. I know that you waited in the cold for forty minutes and felt like an afterthought. To make it right, I\'ll set a reminder for every Thursday. Next time, I\'ll check the calendar before I say yes to anything else."\n\nTry to leave out "but" and "if you felt", which tend to undo an apology. And give your partner time: they may need a while before they are ready to answer.',
      category: 'Hard moments',
      order: 4,
    ),
    FAQModel(
      id: 'faq_hard_moment_start_example',
      question: 'How do I bring something up without starting a fight?',
      answer:
          'Start with what happened and how it felt, rather than with what is wrong with them. The first sentence often sets the tone for the whole conversation.\n\nFor example, weekend plans keep getting made before the two of you have talked. In Start a conversation you might write what happens, how you feel, choose a need, and say what you are asking for. Your message box would then read:\n\n"When weekend plans get made before we\'ve talked, I feel left out. I need things to feel fair. Would you check with me before saying yes?"\n\nCompare that with "You never ask me about anything." Both are about the same thing, but the first invites your partner in, while the second asks them to defend themselves. It also helps to choose a time when you are both calm, rather than in the middle of the moment itself.',
      category: 'Hard moments',
      order: 5,
    ),
    FAQModel(
      id: 'faq_hard_moment_not_landing',
      question: "What if my partner doesn't respond the way I hoped?",
      answer:
          'These tools can help you say things more kindly, but they cannot decide how your partner feels or replies. They may need time, they may still be upset, or they may see things differently, and none of that means you used the tools wrongly.\n\nYou can give them space, take a pause yourself, or come back to it later. If the same disagreement keeps coming back however you approach it, talking with someone trained to help couples can make a real difference. You will find "A trained outside perspective" in the menu (⋮) of each tool.',
      category: 'Hard moments',
      order: 6,
    ),
    FAQModel(
      id: 'faq_hard_moment_unsafe',
      question: 'What if I feel unsafe?',
      answer:
          'These tools are for disagreements where you both feel safe. If you are afraid of your partner, or if a conversation involves threats, control, or anyone being hurt, please do not use them to smooth things over. It is never your job to repair harm that someone else is doing to you.\n\nYour safety comes first. Open the menu (⋮) in any tool, choose "A trained outside perspective", then "Find support" for helplines near you. Safety resources is also in Settings, any time. If you are in danger right now, call your local emergency number.',
      category: 'Hard moments',
      order: 7,
    ),
    FAQModel(
      id: 'faq_hard_moment_partner',
      question: 'Does my partner see that I used one of these tools?',
      answer:
          'Only what you choose to send. A pause arrives as an ordinary message; anything from Repair, Help me apologise or Start a conversation is just text in your message, which you can edit or delete before sending. No label, count or notification says a tool was used.',
      category: 'Hard moments',
      order: 8,
    ),
    FAQModel(
      id: 'faq_hard_moment_reply_missing',
      question:
          'Why don\'t I see "Okay. I\'ll be here." under my partner\'s pause?',
      answer:
          'The reply is offered for an hour after the pause, and only until you write something else. After that it disappears — you can always reply in your own words.',
      category: 'Hard moments',
      order: 9,
    ),
    FAQModel(
      id: 'faq_hard_moment_timer',
      question: 'Can I end my pause early?',
      answer:
          'Yes. Tap "End now" on the card above your message box. The timer lives only on your phone, so nobody else sees it start or stop.',
      category: 'Hard moments',
      order: 10,
    ),
    FAQModel(
      id: 'faq_hard_moment_edit',
      question: 'Can I edit a pause after sending it?',
      answer:
          'No — pause messages and their reply can\'t be edited, so they always say exactly what was chosen. You can delete one, like any message.',
      category: 'Hard moments',
      order: 11,
    ),
  ];
}
