// lib/app/documentations/user_manual/data/opinions_docs.dart
//
// Documents Opinions. Sourced from lib/architecture/FORUM.md
// (Sections 3 and 4 — the anonymity system and Opinions feature).

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class OpinionsDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_opinionsTitle;

  @override
  String get id => 'opinions';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_opinionsSubtitle;

  @override
  IconData get icon => Icons.forum_outlined;

  @override
  int get order => 19;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'opinions_what_it_is',
      title: AppLocalizations.of(context)!.manual_opinionsWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_opinionsWhatItIsSubtitle,
      icon: Icons.chat_bubble_outline,
      category: 'Opinions',
      order: 1,
      contents: [
        ManualContent(
          id: 'opinions_intro',
          title: AppLocalizations.of(context)!.manual_opinionsIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_opinionsIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'opinions_status_only',
          title: AppLocalizations.of(context)!.manual_opinionsStatusOnlyTitle,
          content:
              AppLocalizations.of(context)!.manual_opinionsStatusOnlyContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'opinions_internal_only',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_opinionsInternalOnlyContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'opinions_feed',
      title: AppLocalizations.of(context)!.manual_opinionsFeedTitle,
      subtitle: AppLocalizations.of(context)!.manual_opinionsFeedSubtitle,
      icon: Icons.dynamic_feed_outlined,
      category: 'Opinions',
      order: 2,
      contents: [
        ManualContent(
          id: 'opinions_following_tab',
          title: AppLocalizations.of(context)!.manual_opinionsFollowingTabTitle,
          content:
              AppLocalizations.of(context)!.manual_opinionsFollowingTabContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'opinions_discover_tab',
          title: AppLocalizations.of(context)!.manual_opinionsDiscoverTabTitle,
          content:
              AppLocalizations.of(context)!.manual_opinionsDiscoverTabContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'opinions_posting',
      title: AppLocalizations.of(context)!.manual_opinionsPostingTitle,
      subtitle: AppLocalizations.of(context)!.manual_opinionsPostingSubtitle,
      icon: Icons.edit_note,
      category: 'Opinions',
      order: 3,
      contents: [
        ManualContent(
          id: 'opinions_post_rules',
          title: AppLocalizations.of(context)!.manual_opinionsPostRulesTitle,
          content:
              AppLocalizations.of(context)!.manual_opinionsPostRulesContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'opinions_edit_delete',
          title: AppLocalizations.of(context)!.manual_opinionsEditDeleteTitle,
          content:
              AppLocalizations.of(context)!.manual_opinionsEditDeleteContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'opinions_reactions',
          title: AppLocalizations.of(context)!.manual_opinionsReactionsTitle,
          content:
              AppLocalizations.of(context)!.manual_opinionsReactionsContent,
          numberPrefix: '3',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'opinions_no_own_like',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_opinionsNoOwnLikeContent,
          type: ManualContentType.tip,
        ),
        // Spec 1 W9b: only while Opinions safety is on.
        if (DocumentationRegistry.passageVisible(
          'opinionsSafety',
          documentationFlagsOf(context),
        ))
          ManualContent(
            id: 'opinions_safety',
            title: AppLocalizations.of(context)!.manual_opinionsSafetyTitle,
            content:
                AppLocalizations.of(context)!.manual_opinionsSafetyContent,
            numberPrefix: '4',
            type: ManualContentType.text,
          ),
      ],
    ),
    ManualSection(
      id: 'opinions_following_profiles',
      title: AppLocalizations.of(context)!.manual_opinionsFollowingProfilesTitle,
      subtitle: AppLocalizations.of(context)!.manual_opinionsFollowingProfilesSubtitle,
      icon: Icons.person_outline,
      category: 'Opinions',
      order: 4,
      contents: [
        ManualContent(
          id: 'opinions_follow',
          title: AppLocalizations.of(context)!.manual_opinionsFollowTitle,
          content:
              AppLocalizations.of(context)!.manual_opinionsFollowContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_opinions_who_sees_name',
        question: AppLocalizations.of(context)!.manual_faqOpinionsWhoSeesNameQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqOpinionsWhoSeesNameAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryOpinions,
        order: 1,
      ),
      FAQModel(
        id: 'faq_opinions_identifiable',
        question:
            AppLocalizations.of(context)!.manual_faqOpinionsIdentifiableQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqOpinionsIdentifiableAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryOpinions,
        order: 2,
      ),
      FAQModel(
        id: 'faq_opinions_edit_window',
        question: AppLocalizations.of(context)!.manual_faqOpinionsEditWindowQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqOpinionsEditWindowAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryOpinions,
        order: 3,
      ),
      FAQModel(
        id: 'faq_opinions_status_change',
        question:
            AppLocalizations.of(context)!.manual_faqOpinionsStatusChangeQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqOpinionsStatusChangeAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryOpinions,
        order: 4,
      ),
      FAQModel(
        id: 'faq_opinions_algorithm',
        question: AppLocalizations.of(context)!.manual_faqOpinionsAlgorithmQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqOpinionsAlgorithmAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryOpinions,
        order: 5,
      ),
    ];
  }
}
