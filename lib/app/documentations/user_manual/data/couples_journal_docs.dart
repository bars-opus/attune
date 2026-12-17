// lib/app/documentations/user_manual/data/couples_journal_docs.dart
//
// The couples journal as a whole — why it exists and how couples use it —
// opened by the help button on Planning's home. The parts each keep their
// own topic (Planning, Together calendar, Your map), listed under Related
// and linked from "Read more", so someone who never opens the Related tab
// still finds them. Always listed; the map link shows only while the map is.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class CouplesJournalDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_couplesJournalTitle;

  @override
  String get id => 'couplesJournal';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_couplesJournalSubtitle;

  @override
  IconData get icon => Icons.menu_book_outlined;

  @override
  int get order => 4;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'couples_journal_why',
      title: AppLocalizations.of(context)!.manual_couplesJournalWhyTitle,
      subtitle: AppLocalizations.of(context)!.manual_couplesJournalWhySubtitle,
      icon: Icons.menu_book_outlined,
      category: 'Couples journal',
      order: 1,
      contents: [
        ManualContent(
          id: 'couples_journal_shared',
          title: AppLocalizations.of(context)!.manual_couplesJournalSharedTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalSharedContent,
        ),
        ManualContent(
          id: 'couples_journal_load',
          title: AppLocalizations.of(context)!.manual_couplesJournalLoadTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalLoadContent,
        ),
        ManualContent(
          id: 'couples_journal_name',
          title: AppLocalizations.of(context)!.manual_couplesJournalNameTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalNameContent,
        ),
        ManualContent(
          id: 'couples_journal_private',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalPrivateContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'couples_journal_inside',
      title: AppLocalizations.of(context)!.manual_couplesJournalInsideTitle,
      subtitle: AppLocalizations.of(context)!.manual_couplesJournalInsideSubtitle,
      icon: Icons.view_week_outlined,
      category: 'Couples journal',
      order: 2,
      contents: [
        ManualContent(
          id: 'couples_journal_tabs',
          title: AppLocalizations.of(context)!.manual_couplesJournalTabsTitle,
          numberPrefix: '1',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_couplesJournalTabsBullet1,
            AppLocalizations.of(context)!.manual_couplesJournalTabsBullet2,
            AppLocalizations.of(context)!.manual_couplesJournalTabsBullet3,
          ],
        ),
        ManualContent(
          id: 'couples_journal_dot',
          title: AppLocalizations.of(context)!.manual_couplesJournalDotTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalDotContent,
        ),
        ManualContent(
          id: 'couples_journal_search',
          title: AppLocalizations.of(context)!.manual_couplesJournalSearchTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalSearchContent,
        ),
      ],
    ),
    ManualSection(
      id: 'couples_journal_ways',
      title: AppLocalizations.of(context)!.manual_couplesJournalWaysTitle,
      subtitle: AppLocalizations.of(context)!.manual_couplesJournalWaysSubtitle,
      icon: Icons.diversity_1_outlined,
      category: 'Couples journal',
      order: 3,
      contents: [
        ManualContent(
          id: 'couples_journal_living',
          title: AppLocalizations.of(context)!.manual_couplesJournalLivingTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalLivingContent,
        ),
        ManualContent(
          id: 'couples_journal_distance',
          title: AppLocalizations.of(context)!.manual_couplesJournalDistanceTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalDistanceContent,
        ),
        ManualContent(
          id: 'couples_journal_trip',
          title: AppLocalizations.of(context)!.manual_couplesJournalTripTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalTripContent,
        ),
        ManualContent(
          id: 'couples_journal_dating',
          title: AppLocalizations.of(context)!.manual_couplesJournalDatingTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalDatingContent,
        ),
        ManualContent(
          id: 'couples_journal_goals',
          title: AppLocalizations.of(context)!.manual_couplesJournalGoalsTitle,
          numberPrefix: '5',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalGoalsContent,
        ),
        ManualContent(
          id: 'couples_journal_tense',
          title: AppLocalizations.of(context)!.manual_couplesJournalTenseTitle,
          numberPrefix: '6',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalTenseContent,
        ),
        ManualContent(
          id: 'couples_journal_not_for_arguments',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalNotForArgumentsContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'couples_journal_habits',
      title: AppLocalizations.of(context)!.manual_couplesJournalHabitsTitle,
      subtitle: AppLocalizations.of(context)!.manual_couplesJournalHabitsSubtitle,
      icon: Icons.auto_awesome_outlined,
      category: 'Couples journal',
      order: 4,
      contents: [
        ManualContent(
          id: 'couples_journal_owner',
          title: AppLocalizations.of(context)!.manual_couplesJournalOwnerTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalOwnerContent,
        ),
        ManualContent(
          id: 'couples_journal_suggest',
          title: AppLocalizations.of(context)!.manual_couplesJournalSuggestTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalSuggestContent,
        ),
        ManualContent(
          id: 'couples_journal_templates',
          title: AppLocalizations.of(context)!.manual_couplesJournalTemplatesTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_couplesJournalTemplatesContent,
        ),
      ],
    ),
    ManualSection(
      id: 'couples_journal_more',
      title: AppLocalizations.of(context)!.manual_couplesJournalMoreTitle,
      subtitle: AppLocalizations.of(context)!.manual_couplesJournalMoreSubtitle,
      icon: Icons.apps_outlined,
      category: 'Couples journal',
      order: 5,
      contents: [
        ManualContent(
          id: 'couples_journal_link_planning',
          title: '',
          content: AppLocalizations.of(context)!.manual_couplesJournalLinkPlanningContent,
          type: ManualContentType.link,
          linkedModuleId: 'planning',
        ),
        ManualContent(
          id: 'couples_journal_link_together',
          title: '',
          content: AppLocalizations.of(context)!.manual_couplesJournalLinkTogetherContent,
          type: ManualContentType.link,
          linkedModuleId: 'together',
        ),
        ManualContent(
          id: 'couples_journal_link_map',
          title: '',
          content: AppLocalizations.of(context)!.manual_couplesJournalLinkMapContent,
          type: ManualContentType.link,
          linkedModuleId: 'coupleMap',
        ),
        ManualContent(
          id: 'couples_journal_link_reflection',
          title: '',
          content: AppLocalizations.of(context)!.manual_couplesJournalLinkReflectionContent,
          type: ManualContentType.link,
          linkedModuleId: 'reflectionJournal',
        ),
        ManualContent(
          id: 'couples_journal_link_lifecycle',
          title: '',
          content: AppLocalizations.of(context)!.manual_couplesJournalLinkLifecycleContent,
          type: ManualContentType.link,
          linkedModuleId: 'relationshipLifecycle',
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    FAQModel(
      id: 'faq_couples_journal_see',
      question: AppLocalizations.of(context)!.manual_faqCouplesJournalSeeQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqCouplesJournalSeeAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryCouplesJournal,
      order: 1,
    ),
    FAQModel(
      id: 'faq_couples_journal_reflection',
      question: AppLocalizations.of(context)!.manual_faqCouplesJournalReflectionQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqCouplesJournalReflectionAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryCouplesJournal,
      order: 2,
    ),
    FAQModel(
      id: 'faq_couples_journal_dot',
      question: AppLocalizations.of(context)!.manual_faqCouplesJournalDotQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqCouplesJournalDotAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryCouplesJournal,
      order: 3,
    ),
    FAQModel(
      id: 'faq_couples_journal_either',
      question: AppLocalizations.of(context)!.manual_faqCouplesJournalEitherQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqCouplesJournalEitherAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryCouplesJournal,
      order: 4,
    ),
    FAQModel(
      id: 'faq_couples_journal_set_aside',
      question: AppLocalizations.of(context)!.manual_faqCouplesJournalSetAsideQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqCouplesJournalSetAsideAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryCouplesJournal,
      order: 5,
    ),
  ];
}
