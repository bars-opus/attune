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
import 'package:attune/i10n/generated/app_localizations.dart';

class HardMomentDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_hardMomentTitle;

  @override
  String get id => 'hardMoment';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_hardMomentSubtitle;

  @override
  IconData get icon => Icons.self_improvement_outlined;

  @override
  int get order => 7;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'hard_moment_what',
      title: AppLocalizations.of(context)!.manual_hardMomentWhatTitle,
      subtitle: AppLocalizations.of(context)!.manual_hardMomentWhatSubtitle,
      icon: Icons.self_improvement_outlined,
      category: 'Hard moments',
      order: 1,
      contents: [
        ManualContent(
          id: 'hard_moment_where',
          title: AppLocalizations.of(context)!.manual_hardMomentWhereTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_hardMomentWhereContent,
        ),
        ManualContent(
          id: 'hard_moment_never_sends',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_hardMomentNeverSendsContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'hard_moment_pause',
      title: AppLocalizations.of(context)!.manual_hardMomentPauseTitle,
      subtitle: AppLocalizations.of(context)!.manual_hardMomentPauseSubtitle,
      icon: Icons.timer_outlined,
      category: 'Hard moments',
      order: 2,
      contents: [
        ManualContent(
          id: 'hard_moment_pause_how',
          title: AppLocalizations.of(context)!.manual_hardMomentPauseHowTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_hardMomentPauseHowContent,
        ),
        ManualContent(
          id: 'hard_moment_pause_timer',
          title: AppLocalizations.of(context)!.manual_hardMomentPauseTimerTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_hardMomentPauseTimerContent,
        ),
        ManualContent(
          id: 'hard_moment_pause_reply',
          title: AppLocalizations.of(context)!.manual_hardMomentPauseReplyTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_hardMomentPauseReplyContent,
        ),
        ManualContent(
          id: 'hard_moment_pause_research',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_hardMomentPauseResearchContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'hard_moment_repair',
      title: AppLocalizations.of(context)!.manual_hardMomentRepairTitle,
      subtitle: AppLocalizations.of(context)!.manual_hardMomentRepairSubtitle,
      icon: Icons.healing_outlined,
      category: 'Hard moments',
      order: 3,
      contents: [
        ManualContent(
          id: 'hard_moment_repair_list',
          title: AppLocalizations.of(context)!.manual_hardMomentRepairListTitle,
          numberPrefix: '1',
          content: AppLocalizations.of(context)!.manual_hardMomentRepairListContent,
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_hardMomentRepairListBullet1,
            AppLocalizations.of(context)!.manual_hardMomentRepairListBullet2,
            AppLocalizations.of(context)!.manual_hardMomentRepairListBullet3,
            AppLocalizations.of(context)!.manual_hardMomentRepairListBullet4,
            AppLocalizations.of(context)!.manual_hardMomentRepairListBullet5,
            AppLocalizations.of(context)!.manual_hardMomentRepairListBullet6,
          ],
        ),
      ],
    ),
    ManualSection(
      id: 'hard_moment_apology',
      title: AppLocalizations.of(context)!.manual_hardMomentApologyTitle,
      subtitle: AppLocalizations.of(context)!.manual_hardMomentApologySubtitle,
      icon: Icons.edit_note_outlined,
      category: 'Hard moments',
      order: 4,
      contents: [
        ManualContent(
          id: 'hard_moment_apology_fields',
          title: AppLocalizations.of(context)!.manual_hardMomentApologyFieldsTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_hardMomentApologyFieldsContent,
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_hardMomentApologyFieldsBullet1,
            AppLocalizations.of(context)!.manual_hardMomentApologyFieldsBullet2,
            AppLocalizations.of(context)!.manual_hardMomentApologyFieldsBullet3,
            AppLocalizations.of(context)!.manual_hardMomentApologyFieldsBullet4,
          ],
        ),
        ManualContent(
          id: 'hard_moment_apology_action',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_hardMomentApologyActionContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'hard_moment_start',
      title: AppLocalizations.of(context)!.manual_hardMomentStartTitle,
      subtitle: AppLocalizations.of(context)!.manual_hardMomentStartSubtitle,
      icon: Icons.forum_outlined,
      category: 'Hard moments',
      order: 5,
      contents: [
        ManualContent(
          id: 'hard_moment_start_how',
          title: AppLocalizations.of(context)!.manual_hardMomentStartHowTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_hardMomentStartHowContent,
        ),
        ManualContent(
          id: 'hard_moment_start_tip',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_hardMomentStartTipContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'hard_moment_never',
      title: AppLocalizations.of(context)!.manual_hardMomentNeverTitle,
      subtitle: AppLocalizations.of(context)!.manual_hardMomentNeverSubtitle,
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
            AppLocalizations.of(context)!.manual_hardMomentNeverListBullet1,
            AppLocalizations.of(context)!.manual_hardMomentNeverListBullet2,
            AppLocalizations.of(context)!.manual_hardMomentNeverListBullet3,
            AppLocalizations.of(context)!.manual_hardMomentNeverListBullet4,
          ],
        ),
        ManualContent(
          id: 'hard_moment_outside',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_hardMomentOutsideContent,
          type: ManualContentType.important,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    // Owner 2026-12-16: "Read more" on the sheet opens this page, so these
    // come first: what a hard moment is, then each tool in a real
    // situation, with its own reviewed words. Examples of what a person
    // writes are theirs, put together exactly as the tools join them.
    FAQModel(
      id: 'faq_hard_moment_what',
      question: AppLocalizations.of(context)!.manual_faqHardMomentWhatQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqHardMomentWhatAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryHardMoments,
      order: 1,
    ),
    FAQModel(
      id: 'faq_hard_moment_pause_when',
      question: AppLocalizations.of(context)!.manual_faqHardMomentPauseWhenQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqHardMomentPauseWhenAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryHardMoments,
      order: 2,
    ),
    FAQModel(
      id: 'faq_hard_moment_repair_use',
      question: AppLocalizations.of(context)!.manual_faqHardMomentRepairUseQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqHardMomentRepairUseAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryHardMoments,
      order: 3,
    ),
    FAQModel(
      id: 'faq_hard_moment_apology_example',
      question: AppLocalizations.of(context)!.manual_faqHardMomentApologyExampleQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqHardMomentApologyExampleAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryHardMoments,
      order: 4,
    ),
    FAQModel(
      id: 'faq_hard_moment_start_example',
      question: AppLocalizations.of(context)!.manual_faqHardMomentStartExampleQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqHardMomentStartExampleAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryHardMoments,
      order: 5,
    ),
    FAQModel(
      id: 'faq_hard_moment_not_landing',
      question: AppLocalizations.of(context)!.manual_faqHardMomentNotLandingQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqHardMomentNotLandingAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryHardMoments,
      order: 6,
    ),
    FAQModel(
      id: 'faq_hard_moment_unsafe',
      question: AppLocalizations.of(context)!.manual_faqHardMomentUnsafeQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqHardMomentUnsafeAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryHardMoments,
      order: 7,
    ),
    FAQModel(
      id: 'faq_hard_moment_partner',
      question: AppLocalizations.of(context)!.manual_faqHardMomentPartnerQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqHardMomentPartnerAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryHardMoments,
      order: 8,
    ),
    FAQModel(
      id: 'faq_hard_moment_reply_missing',
      question:
          AppLocalizations.of(context)!.manual_faqHardMomentReplyMissingQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqHardMomentReplyMissingAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryHardMoments,
      order: 9,
    ),
    FAQModel(
      id: 'faq_hard_moment_timer',
      question: AppLocalizations.of(context)!.manual_faqHardMomentTimerQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqHardMomentTimerAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryHardMoments,
      order: 10,
    ),
    FAQModel(
      id: 'faq_hard_moment_edit',
      question: AppLocalizations.of(context)!.manual_faqHardMomentEditQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqHardMomentEditAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryHardMoments,
      order: 11,
    ),
  ];
}
