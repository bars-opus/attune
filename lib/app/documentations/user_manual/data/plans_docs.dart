// lib/app/documentations/user_manual/data/plans_docs.dart
//
// Plans (Subscriptions, phase 3). Listed only while subscriptions_enabled
// is on (DocumentationRegistry). Sourced from
// docs/superpowers/specs/2026-12-09-subscriptions-design.md §4.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';

class PlansDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => 'Plans';

  @override
  String get id => 'plans';

  @override
  String getSubtitle(BuildContext context) =>
      "What's free, what Plus adds, and how a plan works";

  @override
  IconData get icon => Icons.workspace_premium_outlined;

  @override
  int get order => 6;

  @override
  List<ManualSection> getSections(BuildContext context) => const [
    ManualSection(
      id: 'plans_what',
      title: "What's free and what Plus adds",
      subtitle: 'The everyday app is free',
      icon: Icons.workspace_premium_outlined,
      category: 'Plans',
      order: 1,
      contents: [
        ManualContent(
          id: 'plans_free',
          title: 'Free, always',
          numberPrefix: '1',
          content:
              "Chat and everything in it, the weekly check-in and this week's Pulse score, Planning and the calendar, writing in your journal and searching it, and games in the Connecting, Romantic and Playful tones, plus Word Hunt and Snakes and Ladders.",
        ),
        ManualContent(
          id: 'plans_couples',
          title: 'Couples',
          numberPrefix: '2',
          content:
              'Adds new 36 Questions journeys, the Spicy and Intimate game tones, AI insights and sessions (Ask Attune, ideas for a free evening, Fill in on an event), Pulse history, plan templates and the plan gallery, and the Home & bills extras. A Plus mark shows next to each of these.',
        ),
        ManualContent(
          id: 'plans_solo',
          title: 'Solo',
          numberPrefix: '3',
          content:
              'Adds things just for you: journal reflections and Patterns, and Your weeks, your own Pulse week by week. Nothing in Solo is shared or about your partner.',
        ),
        ManualContent(
          id: 'plans_safety',
          title: '',
          content:
              'Help when things are hard is never part of a plan: quick exit, your Safety PIN, support resources, the safety check and the conflict translator stay free for everyone.',
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'plans_how',
      title: 'How a plan works',
      subtitle: 'One plan for the two of you',
      icon: Icons.favorite_outline,
      category: 'Plans',
      order: 2,
      contents: [
        ManualContent(
          id: 'plans_cover',
          title: 'One Couples plan covers you and your partner',
          numberPrefix: '1',
          content:
              'One Couples plan covers you and your partner. If your partner already has one, you are covered too, and Settings > Plan says so.',
        ),
        ManualContent(
          id: 'plans_trial',
          title: 'A free month',
          numberPrefix: '2',
          content:
              'When you link with your partner you get a free month of Couples. No card is needed and nothing renews by itself. Subscribing during it starts your plan that day.',
        ),
        ManualContent(
          id: 'plans_made_stays',
          title: 'What you made stays yours',
          numberPrefix: '3',
          content:
              'If a plan ends, everything you already made stays yours: journeys and chapters under way, plans made from templates, bills, reflections and insights. Only starting something new needs a plan. Accepting your partner\'s invitation is always free.',
        ),
        ManualContent(
          id: 'plans_manage',
          title: 'Restore and manage',
          numberPrefix: '4',
          content:
              'On a new phone, open Settings > Plan and tap Restore purchases. To change or cancel, open Settings > Plan; changes are made in the App Store or Google Play account you paid with.',
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => const [
    FAQModel(
      id: 'faq_plans_partner_pays',
      question: 'My partner pays. Do I need a plan too?',
      answer:
          'No. One Couples plan covers you and your partner. Solo is only for the extras that are just for you.',
      category: 'Plans',
      order: 1,
    ),
    FAQModel(
      id: 'faq_plans_ended',
      question: 'What happens when a plan ends?',
      answer:
          'Nothing you made goes away. You can finish what you started and read everything you have; only new Plus things need a plan again.',
      category: 'Plans',
      order: 2,
    ),
  ];
}
