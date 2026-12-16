// lib/app/documentations/user_manual/data/chat_docs.dart
//
// Documents Chat — Attune's private messaging space for a couple. Content is
// sourced from lib/architecture/CHAT_SYSTEM_SPEC.md and limited to what a
// user actually sees; the spec's internal safety/analysis machinery is
// intentionally omitted per that spec's own rule that Chat must never expose
// hidden AI judgments to the people using it.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class ChatDocs implements DocumentationModule {
  @override
  int get order => 3;

  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_chatTitle;

  @override
  String get id => 'chat';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_chatSubtitle;

  @override
  IconData get icon => Icons.chat_bubble_outline;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'chat_what_it_is',
      title: AppLocalizations.of(context)!.manual_chatWhatItIsTitle,
      subtitle: AppLocalizations.of(context)!.manual_chatWhatItIsSubtitle,
      icon: Icons.chat_bubble_outline,
      category: 'Chat',
      order: 1,
      contents: [
        ManualContent(
          id: 'chat_purpose',
          title: AppLocalizations.of(context)!.manual_chatPurposeTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_chatPurposeContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chat_not_public',
          title: AppLocalizations.of(context)!.manual_chatNotPublicTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_chatNotPublicContent,
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chat_encryption_note',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_chatEncryptionNoteContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'chat_sending',
      title: AppLocalizations.of(context)!.manual_chatSendingTitle,
      subtitle: AppLocalizations.of(context)!.manual_chatSendingSubtitle,
      icon: Icons.send_outlined,
      category: 'Chat',
      order: 2,
      contents: [
        ManualContent(
          id: 'chat_statuses',
          title: AppLocalizations.of(context)!.manual_chatStatusesTitle,
          content: AppLocalizations.of(context)!.manual_chatStatusesContent,
          numberPrefix: '1',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_chatStatusesBullet1,
            AppLocalizations.of(context)!.manual_chatStatusesBullet2,
            AppLocalizations.of(context)!.manual_chatStatusesBullet3,
            AppLocalizations.of(context)!.manual_chatStatusesBullet4,
          ],
        ),
        ManualContent(
          id: 'chat_offline',
          title: AppLocalizations.of(context)!.manual_chatOfflineTitle,
          content:
              AppLocalizations.of(context)!.manual_chatOfflineContent,
          numberPrefix: '2',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chat_failed',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_chatFailedContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'chat_photos',
      title: AppLocalizations.of(context)!.manual_chatPhotosTitle,
      subtitle: AppLocalizations.of(context)!.manual_chatPhotosSubtitle,
      icon: Icons.image_outlined,
      category: 'Chat',
      order: 3,
      contents: [
        ManualContent(
          id: 'chat_photos_intro',
          title: AppLocalizations.of(context)!.manual_chatPhotosIntroTitle,
          content:
              AppLocalizations.of(context)!.manual_chatPhotosIntroContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
      ],
    ),
    ManualSection(
      id: 'chat_translator',
      title: AppLocalizations.of(context)!.manual_chatTranslatorTitle,
      subtitle: AppLocalizations.of(context)!.manual_chatTranslatorSubtitle,
      icon: Icons.auto_fix_high,
      category: 'Chat',
      order: 4,
      contents: [
        ManualContent(
          id: 'chat_translator_what',
          title: AppLocalizations.of(context)!.manual_chatTranslatorWhatTitle,
          content:
              AppLocalizations.of(context)!.manual_chatTranslatorWhatContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chat_translator_control',
          title: AppLocalizations.of(context)!.manual_chatTranslatorControlTitle,
          content: AppLocalizations.of(context)!.manual_chatTranslatorControlContent,
          numberPrefix: '2',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_chatTranslatorControlBullet1,
            AppLocalizations.of(context)!.manual_chatTranslatorControlBullet2,
            AppLocalizations.of(context)!.manual_chatTranslatorControlBullet3,
          ],
        ),
        ManualContent(
          id: 'chat_translator_invisible',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_chatTranslatorInvisibleContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'chat_import',
      title: AppLocalizations.of(context)!.manual_chatImportTitle,
      subtitle: AppLocalizations.of(context)!.manual_chatImportSubtitle,
      icon: Icons.history,
      category: 'Chat',
      order: 5,
      contents: [
        ManualContent(
          id: 'chat_import_what',
          title: AppLocalizations.of(context)!.manual_chatImportWhatTitle,
          content:
              AppLocalizations.of(context)!.manual_chatImportWhatContent,
          numberPrefix: '1',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chat_import_consent',
          title: AppLocalizations.of(context)!.manual_chatImportConsentTitle,
          content:
              AppLocalizations.of(context)!.manual_chatImportConsentContent,
          numberPrefix: '2',
          type: ManualContentType.important,
        ),
        ManualContent(
          id: 'chat_import_analyzed',
          title: AppLocalizations.of(context)!.manual_chatImportAnalyzedTitle,
          content:
              AppLocalizations.of(context)!.manual_chatImportAnalyzedContent,
          numberPrefix: '3',
          type: ManualContentType.text,
        ),
        ManualContent(
          id: 'chat_import_delete',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_chatImportDeleteContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'chat_relationship_states',
      title: AppLocalizations.of(context)!.manual_chatRelationshipStatesTitle,
      subtitle: AppLocalizations.of(context)!.manual_chatRelationshipStatesSubtitle,
      icon: Icons.info_outline,
      category: 'Chat',
      order: 6,
      contents: [
        ManualContent(
          id: 'chat_states_list',
          title: AppLocalizations.of(context)!.manual_chatStatesListTitle,
          content: '',
          numberPrefix: '1',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_chatStatesListBullet1,
            AppLocalizations.of(context)!.manual_chatStatesListBullet2,
            AppLocalizations.of(context)!.manual_chatStatesListBullet3,
          ],
        ),
        ManualContent(
          id: 'chat_reflections_separate',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_chatReflectionsSeparateContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    return [
      FAQModel(
        id: 'faq_chat_encrypted',
        question: AppLocalizations.of(context)!.manual_faqChatEncryptedQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChatEncryptedAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChat,
        order: 1,
      ),
      FAQModel(
        id: 'faq_chat_who_sees',
        question: AppLocalizations.of(context)!.manual_faqChatWhoSeesQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChatWhoSeesAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChat,
        order: 2,
      ),
      FAQModel(
        id: 'faq_chat_group',
        question: AppLocalizations.of(context)!.manual_faqChatGroupQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChatGroupAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChat,
        order: 3,
      ),
      FAQModel(
        id: 'faq_chat_lost_internet',
        question: AppLocalizations.of(context)!.manual_faqChatLostInternetQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChatLostInternetAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChat,
        order: 4,
      ),
      FAQModel(
        id: 'faq_chat_translator_visible',
        question: AppLocalizations.of(context)!.manual_faqChatTranslatorVisibleQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChatTranslatorVisibleAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChat,
        order: 5,
      ),
      FAQModel(
        id: 'faq_chat_import_force',
        question: AppLocalizations.of(context)!.manual_faqChatImportForceQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChatImportForceAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChat,
        order: 6,
      ),
      FAQModel(
        id: 'faq_chat_ended_relationship',
        question:
            AppLocalizations.of(context)!.manual_faqChatEndedRelationshipQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChatEndedRelationshipAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChat,
        order: 7,
      ),
      FAQModel(
        id: 'faq_chat_ending_notice',
        question: AppLocalizations.of(context)!.manual_faqChatEndingNoticeQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChatEndingNoticeAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChat,
        order: 10,
      ),
      FAQModel(
        id: 'faq_chat_seal',
        question: AppLocalizations.of(context)!.manual_faqChatSealQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChatSealAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChat,
        order: 11,
      ),
      FAQModel(
        id: 'faq_chat_pause',
        question: AppLocalizations.of(context)!.manual_faqChatPauseQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChatPauseAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChat,
        order: 12,
      ),
      FAQModel(
        id: 'faq_chat_reflections',
        question:
            AppLocalizations.of(context)!.manual_faqChatReflectionsQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChatReflectionsAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChat,
        order: 8,
      ),
      FAQModel(
        id: 'faq_chat_quiet_hours',
        question: AppLocalizations.of(context)!.manual_faqChatQuietHoursQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChatQuietHoursAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChat,
        order: 9,
      ),
      FAQModel(
        id: 'faq_chat_pattern',
        question: AppLocalizations.of(context)!.manual_faqChatPatternQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChatPatternAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChat,
        order: 10,
      ),
      FAQModel(
        id: 'faq_chat_seasons',
        question: AppLocalizations.of(context)!.manual_faqChatSeasonsQuestion,
        answer:
            AppLocalizations.of(context)!.manual_faqChatSeasonsAnswer,
        category: AppLocalizations.of(context)!.manual_faqCategoryChat,
        order: 11,
      ),
    ];
  }
}
