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

class ContactsDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => 'Contacts';

  @override
  String get id => 'contacts';

  @override
  String getSubtitle(BuildContext context) =>
      'Keep the people your plans need, like the caterer or the hotel, where you can both reach them';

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
      const ManualSection(
        id: 'contacts_chat',
        title: 'Sharing a contact in the chat',
        subtitle: 'A name and a number your partner can use straight away',
        icon: Icons.person_outline,
        category: 'Contacts',
        order: 1,
        contents: [
          ManualContent(
            id: 'contacts_chat_send',
            title: 'Send a contact',
            numberPrefix: '1',
            content:
                'In your chat, tap the attachments button next to where you type and choose Contact. You can type the name and number yourself, or tap Choose from my contacts to fill them in from your phone, and then tap Send.',
          ),
          ManualContent(
            id: 'contacts_chat_card',
            title: 'What your partner sees',
            numberPrefix: '2',
            content:
                'Your partner sees a card with the name, what the person does if you added it, and the first number. When either of you taps the card, you can call, text, send a WhatsApp message, email, copy a number or save the person to your phone\'s contacts. WhatsApp is offered for a number written with its country code, such as +233 24 123 4567.',
          ),
          ManualContent(
            id: 'contacts_chat_edit',
            title: '',
            content:
                'A contact you sent cannot be edited, so if a number was wrong, delete the message and send the contact again.',
            type: ManualContentType.tip,
          ),
        ],
      ),
    ManualSection(
      id: 'contacts_block',
      title: 'The Contacts block in a plan',
      subtitle: 'Everyone a plan needs, one tap away',
      icon: Icons.contact_phone_outlined,
      category: 'Contacts',
      order: 2,
      contents: [
        const ManualContent(
          id: 'contacts_block_add',
          title: 'Add a Contacts block',
          numberPrefix: '1',
          content:
              'In a plan, tap Insert in the bar at the bottom and choose Contacts. New Events, Trips, Baby, Family and Home & bills plans already have one, called Suppliers, Trip contacts, Midwife & hospital, Who to call and Useful numbers.',
        ),
        const ManualContent(
          id: 'contacts_block_people',
          title: 'Add the people',
          numberPrefix: '2',
          content:
              'Tap Add a contact, then type a name, what they do (such as Caterer) and up to three numbers and two email addresses, or tap Choose from my contacts to fill them in from your phone.',
        ),
        ManualContent(
          id: 'contacts_block_use',
          title: 'Call, text or share',
          numberPrefix: '3',
          content:
              _chat(context)
                  ? 'A contact with a number has Call and Text buttons on its row. Tap the row for everything else, including Send in chat, which sends the contact to your chat, and Edit contact.'
                  : 'A contact with a number has Call and Text buttons on its row. Tap the row for everything else, including Edit contact.',
        ),
        const ManualContent(
          id: 'contacts_block_remove',
          title: 'Remove a contact',
          numberPrefix: '4',
          content:
              'Swipe a contact to the right, or tap it and choose Remove from this plan, and tap Undo straight away if you change your mind.',
        ),
      ],
    ),
    ManualSection(
      id: 'contacts_tables_todos',
      title: 'Contacts in tables and to-dos',
      subtitle: 'The right person next to the right thing',
      icon: Icons.table_chart_outlined,
      category: 'Contacts',
      order: 3,
      contents: [
        const ManualContent(
          id: 'contacts_table_column',
          title: 'A Contact column',
          numberPrefix: '1',
          content:
              'In a table, tap Edit columns, then Add column, and choose Contact. Each row then has a place for one person, such as the supplier for each booking, and you tap the name to call, text or edit them. A table can have up to 3 Contact columns.',
        ),
        if (_todo(context))
          const ManualContent(
            id: 'contacts_todo',
            title: 'A contact on a to-do',
            numberPrefix: '2',
            content:
                'Open a checklist item or a to-do, choose Edit details and add a contact under Contact. If the contact has a number, a call button shows on the to-do until it is ticked off.',
          ),
      ],
    ),
    const ManualSection(
      id: 'contacts_privacy',
      title: 'Your contacts stay private',
      subtitle: 'Only the person you pick, and only for the two of you',
      icon: Icons.lock_outline,
      category: 'Contacts',
      order: 4,
      contents: [
        ManualContent(
          id: 'contacts_privacy_points',
          title: 'What Attune does and does not do',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            'Attune never asks to read your phone\'s contacts. When you tap Choose from my contacts, your phone opens its own list, and Attune only gets the one person you pick.',
            'A contact is shared only with your partner, in your chat or in your plans.',
            'Numbers and email addresses never appear in notifications, which say only that a contact was shared.',
            'Search looks only at a contact\'s name and what they do, never at a number or an email address.',
            'Contacts are part of Download my data, and they are deleted with the plan, the message or your account.',
          ],
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => const [
    FAQModel(
      id: 'faq_contacts_permission',
      question: 'Why doesn\'t Attune ask for access to my contacts?',
      answer:
          'It doesn\'t need it, because your phone shows its own list and hands Attune only the person you choose, so nothing else in your contacts is ever read.',
      category: 'Contacts',
      order: 1,
    ),
    FAQModel(
      id: 'faq_contacts_existing_plan',
      question: 'Why doesn\'t my older plan have a Contacts block?',
      answer:
          'Only new plans start with one, so in a plan you already have, tap Insert and choose Contacts to add it.',
      category: 'Contacts',
      order: 2,
    ),
    FAQModel(
      id: 'faq_contacts_partner',
      question: 'Can my partner change a contact I added to a plan?',
      answer:
          'Yes, plans are shared, so either of you can add, edit or remove a contact.',
      category: 'Contacts',
      order: 3,
    ),
  ];
}
