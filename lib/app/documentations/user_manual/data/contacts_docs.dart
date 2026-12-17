// lib/app/documentations/user_manual/data/contacts_docs.dart
//
// Contacts (docs/superpowers/specs/2026-12-11-contacts-design.md): a contact
// shared in the chat, the Contacts block in a plan, a Contact column in a
// table and a contact on a to-do. Always listed (the Contacts block has no
// flag); sharing in the chat shows only while chat_contact_sharing is on, and
// a contact on a to-do only while planning_workspace_r1 is on (Edit details).

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/data/documentation_flags.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class ContactsDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_contactsTitle;

  @override
  String get id => 'contacts';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_contactsSubtitle;

  @override
  IconData get icon => Icons.contact_phone_outlined;

  @override
  int get order => 4;

  /// Sharing a contact in the chat exists only under chat_contact_sharing.
  static bool _chat(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'contactSharing',
        documentationFlagsOf(context),
      );

  /// A contact on a to-do lives in Edit details (planning_workspace_r1).
  static bool _todo(BuildContext context) =>
      DocumentationRegistry.passageVisible(
        'planningWorkspace',
        documentationFlagsOf(context),
      );

  @override
  List<ManualSection> getSections(BuildContext context) => [
    if (_chat(context))
      ManualSection(
        id: 'contacts_chat',
        title: AppLocalizations.of(context)!.manual_contactsChatTitle,
        subtitle: AppLocalizations.of(context)!.manual_contactsChatSubtitle,
        icon: Icons.person_outline,
        category: 'Contacts',
        order: 1,
        contents: [
          ManualContent(
            id: 'contacts_chat_send',
            title: AppLocalizations.of(context)!.manual_contactsChatSendTitle,
            numberPrefix: '1',
            content:
                AppLocalizations.of(context)!.manual_contactsChatSendContent,
          ),
          ManualContent(
            id: 'contacts_chat_card',
            title: AppLocalizations.of(context)!.manual_contactsChatCardTitle,
            numberPrefix: '2',
            content:
                AppLocalizations.of(context)!.manual_contactsChatCardContent,
          ),
          ManualContent(
            id: 'contacts_chat_edit',
            title: '',
            content:
                AppLocalizations.of(context)!.manual_contactsChatEditContent,
            type: ManualContentType.tip,
          ),
        ],
      ),
    ManualSection(
      id: 'contacts_block',
      title: AppLocalizations.of(context)!.manual_contactsBlockTitle,
      subtitle: AppLocalizations.of(context)!.manual_contactsBlockSubtitle,
      icon: Icons.contact_phone_outlined,
      category: 'Contacts',
      order: 2,
      contents: [
        ManualContent(
          id: 'contacts_block_add',
          title: AppLocalizations.of(context)!.manual_contactsBlockAddTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_contactsBlockAddContent,
        ),
        ManualContent(
          id: 'contacts_block_people',
          title: AppLocalizations.of(context)!.manual_contactsBlockPeopleTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_contactsBlockPeopleContent,
        ),
        ManualContent(
          id: 'contacts_block_use',
          title: AppLocalizations.of(context)!.manual_contactsBlockUseTitle,
          numberPrefix: '3',
          content:
              _chat(context)
                  ? AppLocalizations.of(context)!.manual_contactsBlockUseContentOn
                  : AppLocalizations.of(context)!.manual_contactsBlockUseContentOff,
        ),
        ManualContent(
          id: 'contacts_block_remove',
          title: AppLocalizations.of(context)!.manual_contactsBlockRemoveTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_contactsBlockRemoveContent,
        ),
      ],
    ),
    ManualSection(
      id: 'contacts_tables_todos',
      title: AppLocalizations.of(context)!.manual_contactsTablesTodosTitle,
      subtitle: AppLocalizations.of(context)!.manual_contactsTablesTodosSubtitle,
      icon: Icons.table_chart_outlined,
      category: 'Contacts',
      order: 3,
      contents: [
        ManualContent(
          id: 'contacts_table_column',
          title: AppLocalizations.of(context)!.manual_contactsTableColumnTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_contactsTableColumnContent,
        ),
        if (_todo(context))
          ManualContent(
            id: 'contacts_todo',
            title: AppLocalizations.of(context)!.manual_contactsTodoTitle,
            numberPrefix: '2',
            content:
                AppLocalizations.of(context)!.manual_contactsTodoContent,
          ),
      ],
    ),
    ManualSection(
      id: 'contacts_privacy',
      title: AppLocalizations.of(context)!.manual_contactsPrivacyTitle,
      subtitle: AppLocalizations.of(context)!.manual_contactsPrivacySubtitle,
      icon: Icons.lock_outline,
      category: 'Contacts',
      order: 4,
      contents: [
        ManualContent(
          id: 'contacts_privacy_points',
          title: AppLocalizations.of(context)!.manual_contactsPrivacyPointsTitle,
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_contactsPrivacyPointsBullet1,
            AppLocalizations.of(context)!.manual_contactsPrivacyPointsBullet2,
            AppLocalizations.of(context)!.manual_contactsPrivacyPointsBullet3,
            AppLocalizations.of(context)!.manual_contactsPrivacyPointsBullet4,
            AppLocalizations.of(context)!.manual_contactsPrivacyPointsBullet5,
          ],
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    FAQModel(
      id: 'faq_contacts_permission',
      question: AppLocalizations.of(context)!.manual_faqContactsPermissionQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqContactsPermissionAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryContacts,
      order: 1,
    ),
    FAQModel(
      id: 'faq_contacts_existing_plan',
      question: AppLocalizations.of(context)!.manual_faqContactsExistingPlanQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqContactsExistingPlanAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryContacts,
      order: 2,
    ),
    FAQModel(
      id: 'faq_contacts_partner',
      question: AppLocalizations.of(context)!.manual_faqContactsPartnerQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqContactsPartnerAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryContacts,
      order: 3,
    ),
  ];
}
