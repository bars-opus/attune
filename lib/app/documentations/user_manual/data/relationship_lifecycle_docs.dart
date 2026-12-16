// lib/app/documentations/user_manual/data/relationship_lifecycle_docs.dart
//
// Pausing, ending, the 30-day window, sealing and archiving (Specs 3a, 3b,
// 3c). Facts from supabase/migrations/20261018100000..., the lifecycle
// card and sheet, and the pause/end confirmations. There is no manual
// "delete a chapter" control: deletion is automatic at 12 months.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class RelationshipLifecycleDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_relationshipLifecycleTitle;

  @override
  String get id => 'relationshipLifecycle';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_relationshipLifecycleSubtitle;

  @override
  IconData get icon => Icons.hourglass_empty_outlined;

  @override
  int get order => 3;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'lifecycle_pause',
      title: AppLocalizations.of(context)!.manual_lifecyclePauseTitle,
      subtitle: AppLocalizations.of(context)!.manual_lifecyclePauseSubtitle,
      icon: Icons.pause_circle_outline,
      category: 'Your space',
      order: 1,
      contents: [
        ManualContent(
          id: 'lifecycle_pause_how',
          title: AppLocalizations.of(context)!.manual_lifecyclePauseHowTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_lifecyclePauseHowContent,
        ),
        ManualContent(
          id: 'lifecycle_pause_what',
          title: AppLocalizations.of(context)!.manual_lifecyclePauseWhatTitle,
          numberPrefix: '2',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_lifecyclePauseWhatBullet1,
            AppLocalizations.of(context)!.manual_lifecyclePauseWhatBullet2,
            AppLocalizations.of(context)!.manual_lifecyclePauseWhatBullet3,
            AppLocalizations.of(context)!.manual_lifecyclePauseWhatBullet4,
            AppLocalizations.of(context)!.manual_lifecyclePauseWhatBullet5,
            AppLocalizations.of(context)!.manual_lifecyclePauseWhatBullet6,
          ],
        ),
        ManualContent(
          id: 'lifecycle_pause_decide',
          title: AppLocalizations.of(context)!.manual_lifecyclePauseDecideTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_lifecyclePauseDecideContent,
        ),
      ],
    ),
    ManualSection(
      id: 'lifecycle_end',
      title: AppLocalizations.of(context)!.manual_lifecycleEndTitle,
      subtitle: AppLocalizations.of(context)!.manual_lifecycleEndSubtitle,
      icon: Icons.door_front_door_outlined,
      category: 'Your space',
      order: 2,
      contents: [
        ManualContent(
          id: 'lifecycle_end_how',
          title: AppLocalizations.of(context)!.manual_lifecycleEndHowTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_lifecycleEndHowContent,
        ),
        ManualContent(
          id: 'lifecycle_end_window',
          title: AppLocalizations.of(context)!.manual_lifecycleEndWindowTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_lifecycleEndWindowContent,
        ),
        ManualContent(
          id: 'lifecycle_end_stories',
          title: AppLocalizations.of(context)!.manual_lifecycleEndStoriesTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_lifecycleEndStoriesContent,
        ),
        ManualContent(
          id: 'lifecycle_end_seal',
          title: AppLocalizations.of(context)!.manual_lifecycleEndSealTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_lifecycleEndSealContent,
        ),
        ManualContent(
          id: 'lifecycle_end_healing',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_lifecycleEndHealingContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'lifecycle_after',
      title: AppLocalizations.of(context)!.manual_lifecycleAfterTitle,
      subtitle: AppLocalizations.of(context)!.manual_lifecycleAfterSubtitle,
      icon: Icons.archive_outlined,
      category: 'Your space',
      order: 3,
      contents: [
        ManualContent(
          id: 'lifecycle_after_list',
          title: AppLocalizations.of(context)!.manual_lifecycleAfterListTitle,
          numberPrefix: '1',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_lifecycleAfterListBullet1,
            AppLocalizations.of(context)!.manual_lifecycleAfterListBullet2,
          ],
        ),
        ManualContent(
          id: 'lifecycle_after_delete',
          title: AppLocalizations.of(context)!.manual_lifecycleAfterDeleteTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_lifecycleAfterDeleteContent,
        ),
        ManualContent(
          id: 'lifecycle_after_new',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_lifecycleAfterNewContent,
          type: ManualContentType.important,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    FAQModel(
      id: 'faq_lifecycle_notify',
      question: AppLocalizations.of(context)!.manual_faqLifecycleNotifyQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqLifecycleNotifyAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryYourSpace,
      order: 1,
    ),
    FAQModel(
      id: 'faq_lifecycle_sealed',
      question: AppLocalizations.of(context)!.manual_faqLifecycleSealedQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqLifecycleSealedAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryYourSpace,
      order: 2,
    ),
    FAQModel(
      id: 'faq_lifecycle_resume',
      question: AppLocalizations.of(context)!.manual_faqLifecycleResumeQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqLifecycleResumeAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryYourSpace,
      order: 3,
    ),
    FAQModel(
      id: 'faq_lifecycle_previous',
      question: AppLocalizations.of(context)!.manual_faqLifecyclePreviousQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqLifecyclePreviousAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryYourSpace,
      order: 4,
    ),
  ];
}
