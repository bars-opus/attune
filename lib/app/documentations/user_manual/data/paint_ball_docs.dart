// lib/app/documentations/user_manual/data/paint_ball_docs.dart
//
// Documents the Paint Ball game. Sourced from
// lib/architecture/PAINT_BALL_GAME_SPEC.md.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class PaintBallDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_paintBallTitle;

  @override
  String get id => 'paintBall';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_paintBallSubtitle;

  @override
  IconData get icon => Icons.sports_esports_outlined;

  @override
  int get order => 17;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'paintball_what_it_is',
      title: AppLocalizations.of(context)!.manual_paintballWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_paintballWhatItIsSubtitle,
      icon: Icons.sports_esports_outlined,
      category: 'Paint Ball',
      order: 1,
      contents: [
        ManualContent(
          id: 'paintball_intro',
          title: AppLocalizations.of(context)!.manual_paintballIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_paintballIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'paintball_tone',
          title: AppLocalizations.of(context)!.manual_paintballToneTitle,
          content:
              AppLocalizations.of(context)!.manual_paintballToneContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'paintball_playing',
      title: AppLocalizations.of(context)!.manual_paintballPlayingTitle,
      subtitle: AppLocalizations.of(context)!.manual_paintballPlayingSubtitle,
      icon: Icons.shield_outlined,
      category: 'Paint Ball',
      order: 2,
      contents: [
        ManualContent(
          id: 'paintball_firing',
          title: AppLocalizations.of(context)!.manual_paintballFiringTitle,
          content:
              AppLocalizations.of(context)!.manual_paintballFiringContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'paintball_lives',
          title: AppLocalizations.of(context)!.manual_paintballLivesTitle,
          content:
              AppLocalizations.of(context)!.manual_paintballLivesContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'paintball_penalty',
      title: AppLocalizations.of(context)!.manual_paintballPenaltyTitle,
      subtitle: AppLocalizations.of(context)!.manual_paintballPenaltySubtitle,
      icon: Icons.card_giftcard_outlined,
      category: 'Paint Ball',
      order: 3,
      contents: [
        ManualContent(
          id: 'paintball_penalty_what',
          title: AppLocalizations.of(context)!.manual_paintballPenaltyWhatTitle,
          content:
              AppLocalizations.of(context)!.manual_paintballPenaltyWhatContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'paintball_declinable',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_paintballDeclinableContent,
          type: ManualContentType.important,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_paintball_online',
        question: AppLocalizations.of(context)!.manual_faqPaintballOnlineQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqPaintballOnlineAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryPaintBall,
        order: 1,
      ),
      FAQModel(
        id: 'faq_paintball_decline_penalty',
        question: AppLocalizations.of(context)!.manual_faqPaintballDeclinePenaltyQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqPaintballDeclinePenaltyAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryPaintBall,
        order: 2,
      ),
      FAQModel(
        id: 'faq_paintball_intimate_tone',
        question: AppLocalizations.of(context)!.manual_faqPaintballIntimateToneQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqPaintballIntimateToneAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryPaintBall,
        order: 3,
      ),
      FAQModel(
        id: 'faq_paintball_lose_progress',
        question: AppLocalizations.of(context)!.manual_faqPaintballLoseProgressQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqPaintballLoseProgressAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryPaintBall,
        order: 4,
      ),
    ];
  }
}
