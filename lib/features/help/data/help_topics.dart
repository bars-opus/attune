// The Help centre's topics (owner 2026-12-01): what people get stuck on,
// with the answers already written. Where the guides answer something
// ([HelpTopic.guides]) their own FAQs are used, so an answer lives in one
// place; the answers here are only for what no guide covers (signing in,
// the account, linking, notifications).
//
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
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

/// The Help centre topics, in the person's language.
List<HelpTopic> helpTopicsOf(AppLocalizations l) => [
  HelpTopic(
    id: 'signing_in',
    title: l.help_signing_in_title,
    subtitle: l.help_signing_in_subtitle,
    icon: Icons.login_rounded,
    answers: [
      (
        l.help_signing_in_q1,
        l.help_signing_in_a1,
      ),
      (
        l.help_signing_in_q2,
        l.help_signing_in_a2,
      ),
      (
        l.help_signing_in_q3,
        l.help_signing_in_a3,
      ),
      (
        l.help_signing_in_q4,
        l.help_signing_in_a4,
      ),
      (
        l.help_signing_in_q5,
        l.help_signing_in_a5,
      ),
      (
        l.help_signing_in_q6,
        l.help_signing_in_a6,
      ),
    ],
  ),
  HelpTopic(
    id: 'account',
    title: l.help_account_title,
    subtitle: l.help_account_subtitle,
    icon: Icons.manage_accounts_outlined,
    answers: [
      (
        l.help_account_q1,
        l.help_account_a1,
      ),
      (
        l.help_account_q2,
        l.help_account_a2,
      ),
      (
        l.help_account_q3,
        l.help_account_a3,
      ),
      (
        l.help_account_q4,
        l.help_account_a4,
      ),
    ],
    guides: ['howYouUseAttune'],
  ),
  HelpTopic(
    id: 'partner',
    title: l.help_partner_title,
    subtitle: l.help_partner_subtitle,
    icon: Icons.link_rounded,
    answers: [
      (
        l.help_partner_q1,
        l.help_partner_a1,
      ),
      (
        l.help_partner_q2,
        l.help_partner_a2,
      ),
      (
        l.help_partner_q3,
        l.help_partner_a3,
      ),
    ],
    guides: ['aboutUs', 'relationshipLifecycle'],
  ),
  HelpTopic(
    id: 'chat',
    title: l.help_chat_title,
    subtitle: l.help_chat_subtitle,
    icon: Icons.chat_bubble_outline_rounded,
    guides: ['chat', 'conflictTranslator', 'streaks'],
  ),
  HelpTopic(
    id: 'notifications',
    title: l.help_notifications_title,
    subtitle: l.help_notifications_subtitle,
    icon: Icons.notifications_none_rounded,
    answers: [
      (
        l.help_notifications_q1,
        l.help_notifications_a1,
      ),
      (
        l.help_notifications_q2,
        l.help_notifications_a2,
      ),
    ],
  ),
  HelpTopic(
    id: 'privacy',
    title: l.help_privacy_title,
    subtitle: l.help_privacy_subtitle,
    icon: Icons.shield_outlined,
    guides: ['privacyData', 'safety', 'safetyCheck'],
  ),
  HelpTopic(
    id: 'dating',
    title: l.help_dating_title,
    subtitle: l.help_dating_subtitle,
    icon: Icons.waving_hand_outlined,
    guides: ['datingMode'],
  ),
  HelpTopic(
    id: 'together',
    title: l.help_together_title,
    subtitle: l.help_together_subtitle,
    icon: Icons.event_note_outlined,
    guides: ['couplesJournal', 'planning', 'together', 'coupleMap', 'games'],
  ),
  HelpTopic(
    id: 'yourself',
    title: l.help_yourself_title,
    subtitle: l.help_yourself_subtitle,
    icon: Icons.spa_outlined,
    guides: ['reflectionJournal', 'healing', 'attachmentStyleQuiz', 'loveLanguageQuiz'],
  ),
  HelpTopic(
    id: 'not_working',
    title: l.help_not_working_title,
    subtitle: l.help_not_working_subtitle,
    icon: Icons.build_outlined,
    answers: [
      (
        l.help_not_working_q1,
        l.help_not_working_a1,
      ),
      (
        l.help_not_working_q2,
        l.help_not_working_a2,
      ),
      (
        l.help_not_working_q3,
        l.help_not_working_a3,
      ),
    ],
  ),
];
