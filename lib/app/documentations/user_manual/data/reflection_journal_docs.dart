// lib/app/documentations/user_manual/data/reflection_journal_docs.dart
//
// Documents the Reflection Journal. Sourced from
// docs/superpowers/specs/2026-08-02-reflection-journal-design.md.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class ReflectionJournalDocs implements DocumentationModule {
  @override
  int get order => 4;

  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_reflectionJournalTitle;

  @override
  String get id => 'reflectionJournal';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_reflectionJournalSubtitle;

  @override
  IconData get icon => Icons.book_outlined;

  /// Spec 1 W3c (B7 ruling M-3): the reminder exists only under the flags.
  static bool _reminders(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'journalReminder',
        documentationFlagsOf(context),
      );

  /// Dictation (plan 2026-12-03): the mic exists only under its flag.
  static bool _dictation(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'dictation',
        documentationFlagsOf(context),
      );

  /// Subscriptions phase 3: what Solo adds here, only while plans are on.
  static bool _plus(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'journalPlus',
        documentationFlagsOf(context),
      );

  /// Saving offline and search (plan 2026-12-05): only under its flag.
  static bool _offlineSearch(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'journalOfflineSearch',
        documentationFlagsOf(context),
      );

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'journal_why_it_exists',
      title: AppLocalizations.of(context)!.manual_journalWhyItExistsTitle,
      subtitle: AppLocalizations.of(context)!.manual_journalWhyItExistsSubtitle,
      icon: Icons.lightbulb_outline,
      category: 'Reflection Journal',
      order: 1,
      contents: [
        ManualContent(
          id: 'journal_why_gap',
          title: AppLocalizations.of(context)!.manual_journalWhyGapTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_journalWhyGapContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'journal_why_not_download_one',
          title: AppLocalizations.of(context)!.manual_journalWhyNotDownloadOneTitle,
          numberPrefix: '2',
          content:
              _offlineSearch(context)
                  ? AppLocalizations.of(context)!.manual_journalWhyNotDownloadOneContentOn
                  : AppLocalizations.of(context)!.manual_journalWhyNotDownloadOneContentOff,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'journal_why_honesty',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_journalWhyHonestyContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'journal_what_it_is',
      title: AppLocalizations.of(context)!.manual_journalWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_journalWhatItIsSubtitle,
      icon: Icons.book_outlined,
      category: 'Reflection Journal',
      order: 2,
      contents: [
        ManualContent(
          id: 'journal_intro',
          title: AppLocalizations.of(context)!.manual_journalIntroTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_journalIntroContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'journal_never_shared',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_journalNeverSharedContent,
          type: ManualContentType.important,
        ),
        ManualContent(
          id: 'journal_vs_healing',
          title: AppLocalizations.of(context)!.manual_journalVsHealingTitle,
          content:
              AppLocalizations.of(context)!.manual_journalVsHealingContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'journal_writing',
      title: AppLocalizations.of(context)!.manual_journalWritingTitle,
      subtitle: AppLocalizations.of(context)!.manual_journalWritingSubtitle,
      icon: Icons.create_outlined,
      category: 'Reflection Journal',
      order: 3,
      contents: [
        ManualContent(
          id: 'journal_freeform',
          title: AppLocalizations.of(context)!.manual_journalFreeformTitle,
          content:
              AppLocalizations.of(context)!.manual_journalFreeformContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'journal_saved_immediately',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_journalSavedImmediatelyContent,
          type: ManualContentType.tip,
        ),
        ManualContent(
          id: 'journal_how_to_use_well',
          title: AppLocalizations.of(context)!.manual_journalHowToUseWellTitle,
          content:
              AppLocalizations.of(context)!.manual_journalHowToUseWellContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        if (_dictation(context)) ...[
          ManualContent(
            id: 'journal_dictation',
            title: AppLocalizations.of(context)!.manual_journalDictationTitle,
            numberPrefix: '3',
            content:
                AppLocalizations.of(context)!.manual_journalDictationContent,
            type: ManualContentType.text,
          ),
          ManualContent(
            id: 'journal_dictation_privacy',
            title: '',
            type: ManualContentType.tip,
            content:
                AppLocalizations.of(context)!.manual_journalDictationPrivacyContent,
          ),
        ],
        if (_offlineSearch(context))
          ManualContent(
            id: 'journal_saving_search',
            title: AppLocalizations.of(context)!.manual_journalSavingSearchTitle,
            content:
                AppLocalizations.of(context)!.manual_journalSavingSearchContent,
            type: ManualContentType.text,
          ),
      ],
    ),
    ManualSection(
      id: 'journal_reflections',
      title: AppLocalizations.of(context)!.manual_journalReflectionsTitle,
      subtitle: AppLocalizations.of(context)!.manual_journalReflectionsSubtitle,
      icon: Icons.psychology_outlined,
      category: 'Reflection Journal',
      order: 4,
      contents: [
        ManualContent(
          id: 'journal_ai_scope',
          title: AppLocalizations.of(context)!.manual_journalAiScopeTitle,
          content:
              AppLocalizations.of(context)!.manual_journalAiScopeContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'journal_short_entries',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_journalShortEntriesContent,
          type: ManualContentType.tip,
        ),
        ManualContent(
          id: 'journal_patterns',
          title: AppLocalizations.of(context)!.manual_journalPatternsTitle,
          content:
              AppLocalizations.of(context)!.manual_journalPatternsContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        if (_plus(context))
          ManualContent(
            id: 'journal_plus',
            title: AppLocalizations.of(context)!.manual_journalPlusTitle,
            content:
                AppLocalizations.of(context)!.manual_journalPlusContent,
            type: ManualContentType.text,
          ),
        // Spec 1 W9c: for everyone, like the check itself (it runs whatever
        // journal_ai_insights says; batch-8 ruling I-4).
        ManualContent(
          id: 'journal_support_first',
          title: AppLocalizations.of(context)!.manual_journalSupportFirstTitle,
          content:
              AppLocalizations.of(context)!.manual_journalSupportFirstContent,
          numberPrefix: '3',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'journal_control',
      title: AppLocalizations.of(context)!.manual_journalControlTitle,
      subtitle: AppLocalizations.of(context)!.manual_journalControlSubtitle,
      icon: Icons.tune,
      category: 'Reflection Journal',
      order: 5,
      contents: [
        ManualContent(
          id: 'journal_edit',
          title: AppLocalizations.of(context)!.manual_journalEditTitle,
          content:
              AppLocalizations.of(context)!.manual_journalEditContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'journal_delete',
          title: AppLocalizations.of(context)!.manual_journalDeleteTitle,
          content:
              AppLocalizations.of(context)!.manual_journalDeleteContent,
          numberPrefix: '2',
          type: ManualContentType.warning,
        ),
        ManualContent(
          id: 'journal_no_gamification',
          title: '',
          content:
              _reminders(context)
                  ? AppLocalizations.of(context)!.manual_journalNoGamificationContentOn
                  : AppLocalizations.of(context)!.manual_journalNoGamificationContentOff,
          type: ManualContentType.tip,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_journal_who_can_use',
        question: AppLocalizations.of(context)!.manual_faqJournalWhoCanUseQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqJournalWhoCanUseAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryReflectionJournal,
        order: 1,
      ),
      FAQModel(
        id: 'faq_journal_why_needed',
        question: AppLocalizations.of(context)!.manual_faqJournalWhyNeededQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqJournalWhyNeededAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryReflectionJournal,
        order: 2,
      ),
      FAQModel(
        id: 'faq_journal_vs_other_apps',
        question:
            AppLocalizations.of(context)!.manual_faqJournalVsOtherAppsQuestion,
        answer:
            _offlineSearch(context)
                  ? AppLocalizations.of(context)!.manual_faqJournalVsOtherAppsAnswerOn
                  : AppLocalizations.of(context)!.manual_faqJournalVsOtherAppsAnswerOff,
        category: AppLocalizations.of(context)!.manual_faqCategoryReflectionJournal,
        order: 3,
      ),
      FAQModel(
        id: 'faq_journal_partner_sees',
        question: AppLocalizations.of(context)!.manual_faqJournalPartnerSeesQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqJournalPartnerSeesAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryReflectionJournal,
        order: 4,
      ),
      FAQModel(
        id: 'faq_journal_no_reflection',
        question: AppLocalizations.of(context)!.manual_faqJournalNoReflectionQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqJournalNoReflectionAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryReflectionJournal,
        order: 5,
      ),
      FAQModel(
        id: 'faq_journal_edit_reflection',
        question: AppLocalizations.of(context)!.manual_faqJournalEditReflectionQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqJournalEditReflectionAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryReflectionJournal,
        order: 6,
      ),
      FAQModel(
        id: 'faq_journal_delete_undo',
        question: AppLocalizations.of(context)!.manual_faqJournalDeleteUndoQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqJournalDeleteUndoAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryReflectionJournal,
        order: 7,
      ),
      FAQModel(
        id: 'faq_journal_vs_healing',
        question:
            AppLocalizations.of(context)!.manual_faqJournalVsHealingQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqJournalVsHealingAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryReflectionJournal,
        order: 8,
      ),
      FAQModel(
        id: 'faq_journal_streaks',
        question: AppLocalizations.of(context)!.manual_faqJournalStreaksQuestion,
        answer:
            _reminders(context)
                ? AppLocalizations.of(context)!.manual_faqJournalStreaksAnswerOn
                : AppLocalizations.of(context)!.manual_faqJournalStreaksAnswerOff,
        category: AppLocalizations.of(context)!.manual_faqCategoryReflectionJournal,
        order: 9,
      ),
    ];
  }
}
