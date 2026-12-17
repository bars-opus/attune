// lib/app/documentations/user_manual/data/community_questions_docs.dart
//
// Documents Community Questions. Sourced from
// lib/architecture/COMMUNITY_QUESTIONS.md.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class CommunityQuestionsDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_communityQuestionsTitle;

  @override
  String get id => 'communityQuestions';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_communityQuestionsSubtitle;

  @override
  IconData get icon => Icons.public_outlined;

  @override
  int get order => 18;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'community_what_it_is',
      title: AppLocalizations.of(context)!.manual_communityWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_communityWhatItIsSubtitle,
      icon: Icons.public_outlined,
      category: 'Community Questions',
      order: 1,
      contents: [
        ManualContent(
          id: 'community_intro',
          title: AppLocalizations.of(context)!.manual_communityIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_communityIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'community_optional',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_communityOptionalContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'community_browsing',
      title: AppLocalizations.of(context)!.manual_communityBrowsingTitle,
      subtitle: AppLocalizations.of(context)!.manual_communityBrowsingSubtitle,
      icon: Icons.search,
      category: 'Community Questions',
      order: 2,
      contents: [
        ManualContent(
          id: 'community_filters',
          title: AppLocalizations.of(context)!.manual_communityFiltersTitle,
          content:
              AppLocalizations.of(context)!.manual_communityFiltersContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'community_save',
          title: AppLocalizations.of(context)!.manual_communitySaveTitle,
          content:
              AppLocalizations.of(context)!.manual_communitySaveContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_community_who_wrote',
        question: AppLocalizations.of(context)!.manual_faqCommunityWhoWroteQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqCommunityWhoWroteAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryCommunityQuestions,
        order: 1,
      ),
      FAQModel(
        id: 'faq_community_share_default',
        question:
            AppLocalizations.of(context)!.manual_faqCommunityShareDefaultQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqCommunityShareDefaultAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryCommunityQuestions,
        order: 2,
      ),
      FAQModel(
        id: 'faq_community_save_effect',
        question: AppLocalizations.of(context)!.manual_faqCommunitySaveEffectQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqCommunitySaveEffectAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryCommunityQuestions,
        order: 3,
      ),
      FAQModel(
        id: 'faq_community_report',
        question: AppLocalizations.of(context)!.manual_faqCommunityReportQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqCommunityReportAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryCommunityQuestions,
        order: 4,
      ),
    ];
  }
}
