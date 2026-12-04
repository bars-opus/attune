// The Help centre's topics (owner 2026-12-01): what people get stuck on,
// with the answers already written. Where the guides answer something
// ([HelpTopic.guides]) their own FAQs are used, so an answer lives in one
// place; the answers here are only for what no guide covers (signing in,
// the account, linking, notifications).
//
// English only for now, like the guides.
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:flutter/material.dart';

@immutable
class HelpTopic {
  const HelpTopic({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.answers = const [],
    this.guides = const [],
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;

  /// (question, answer) pairs no guide has.
  final List<(String, String)> answers;

  /// Guides whose FAQs belong here, shown only while the guide is.
  final List<String> guides;

  /// Everything this topic answers, its own answers first.
  List<FAQModel> faqs(BuildContext context, Set<String> enabledFlags) => [
    for (final (i, (question, answer)) in answers.indexed)
      FAQModel(
        id: 'help-$id-$i',
        question: question,
        answer: answer,
        category: title,
        order: i,
      ),
    for (final module in DocumentationRegistry.visibleModules(enabledFlags))
      if (guides.contains(module.id))
        for (final faq in module.getFAQs(context))
          // Two guides may use one id; here each answer is its own.
          faq.copyWith(id: '${module.id}-${faq.id}', isExpanded: false),
  ];
}

const List<HelpTopic> helpTopics = [
  HelpTopic(
    id: 'signing_in',
    title: 'Signing in',
    subtitle: 'Codes, numbers and being signed out',
    icon: Icons.login_rounded,
    answers: [
      (
        "My code hasn't arrived",
        'Check that the country and number are right, and that your phone has signal. When the countdown ends, tap "Send a new code". If WhatsApp is offered for your number, you can have the code sent there instead.',
      ),
      (
        "It says my code is wrong",
        'Use the newest code: asking for a new one replaces the one before. Check the number above the boxes too; "Wrong number? Change it" is under them.',
      ),
      (
        "I've changed my phone number",
        "You sign in with the number your account has, so contact support before you lose the old one if you can. We'll need to be sure the account is yours, and a date of birth on its own is never enough.",
      ),
      (
        'Why was I signed out?',
        'Your session may have ended, or the phone may have been signed out from another one ("Where you\'re signed in"). Sign in with the same number and your account is as you left it.',
      ),
      (
        "It says my account is on hold",
        "Sometimes we need to check an account before it can be used. If you think it's a mistake, contact support. A held account can still download its data or be deleted.",
      ),
      (
        'It says Attune is for adults, but I am one',
        'Attune is for people of 18 and over. If you entered the wrong date of birth, contact support.',
      ),
    ],
  ),
  HelpTopic(
    id: 'account',
    title: 'Your account',
    subtitle: 'Your details, a break, or leaving',
    icon: Icons.manage_accounts_outlined,
    answers: [
      (
        'How do I change my name or photo?',
        'Settings, then your profile.',
      ),
      (
        'My date of birth is wrong',
        'Settings, then Date of birth. You can fix it once, in the first days after you join; after that, contact support. Other people only ever see your age.',
      ),
      (
        'Can I take a break without deleting my account?',
        'Yes. You can pause a shared space, log out, or turn off chat notifications. None of these delete anything.',
      ),
      (
        'How do I delete my account?',
        "Settings, at the bottom: Delete account. It's permanent, so download your data first if you'd like a copy.",
      ),
    ],
    guides: ['howYouUseAttune'],
  ),
  HelpTopic(
    id: 'partner',
    title: 'Linking with your partner',
    subtitle: 'Invites and codes',
    icon: Icons.link_rounded,
    answers: [
      (
        'How do I invite my partner?',
        'Open the Chat tab and share your invite link or code. When they join with it, your private space opens.',
      ),
      (
        "My partner's code doesn't work",
        'Codes have 6 letters and numbers. Check it with the person who sent it. A code stops working once it has been used or has run out, so ask them for a new one.',
      ),
      (
        'My partner joined but I still see the invite',
        'Close Attune fully and open it again with an internet connection. If it still shows the invite, check that they used your newest code.',
      ),
    ],
    guides: ['aboutUs', 'relationshipLifecycle'],
  ),
  HelpTopic(
    id: 'chat',
    title: 'Chat and messages',
    subtitle: 'Sending, reading and privacy in your chat',
    icon: Icons.chat_bubble_outline_rounded,
    guides: ['chat', 'conflictTranslator', 'streaks'],
  ),
  HelpTopic(
    id: 'notifications',
    title: 'Notifications',
    subtitle: 'Getting them, and what they say',
    icon: Icons.notifications_none_rounded,
    answers: [
      (
        "I'm not getting notifications",
        'Open Settings, then Notifications. Check that they are on for this phone and that chat notifications are on. A focus mode or battery saver on your phone can also hold them back.',
      ),
      (
        'Can a notification show what my partner wrote?',
        'Only if you turn on "Show message previews" in Settings, then Notifications. Otherwise it says only that there is a new message.',
      ),
    ],
  ),
  HelpTopic(
    id: 'privacy',
    title: 'Privacy and safety',
    subtitle: 'Who sees what, and staying safe',
    icon: Icons.shield_outlined,
    guides: ['privacyData', 'safety', 'safetyCheck'],
  ),
  HelpTopic(
    id: 'dating',
    title: 'Dating',
    subtitle: 'Introductions, matches and your profile',
    icon: Icons.waving_hand_outlined,
    guides: ['datingMode'],
  ),
  HelpTopic(
    id: 'together',
    title: 'Plans, journal and games',
    subtitle: 'The things you do together',
    icon: Icons.event_note_outlined,
    guides: ['couplesJournal', 'planning', 'together', 'coupleMap', 'games'],
  ),
  HelpTopic(
    id: 'yourself',
    title: 'Just for you',
    subtitle: 'Your journal, quizzes and Healing',
    icon: Icons.spa_outlined,
    guides: ['reflectionJournal', 'healing', 'attachmentQuiz', 'loveLanguageQuiz'],
  ),
  HelpTopic(
    id: 'not_working',
    title: "Something isn't working",
    subtitle: 'Slow, stuck or not loading',
    icon: Icons.build_outlined,
    answers: [
      (
        'A screen is stuck or will not load',
        'Check your internet, then close Attune fully and open it again. Make sure you have the newest version.',
      ),
      (
        'Will I lose anything if I reinstall?',
        'What is already sent or saved is kept with your account. Drafts and anything still waiting to send on that phone can be lost, so let them finish first.',
      ),
      (
        'How do I report a problem?',
        'Settings, then Send feedback, and choose "Write to us". Tell us what you did and what happened.',
      ),
    ],
  ),
];
