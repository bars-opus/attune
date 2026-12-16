// Contacts phase 1: ContactCard.isValid mirrors public.contact_card_ok
// (supabase/migrations/20270110100800_contacts_chat.sql) rule for rule.
import 'dart:convert';

import 'package:attune/core/contacts/contact_actions_sheet.dart';
import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/core/contacts/contact_picker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ok = ContactCard(name: 'Kofi Mensah', phones: ['+233 24 123 4567']);

  group('isValid mirrors contact_card_ok', () {
    test('a name and one phone, or one email, is enough', () {
      expect(ok.isValid, isTrue);
      expect(const ContactCard(name: 'K', emails: ['a@b']).isValid, isTrue);
    });

    test('at least one phone or email', () {
      expect(const ContactCard(name: 'Kofi').isValid, isFalse);
    });

    test('name: 1-80 once trimmed, no control characters', () {
      expect(ok.copyWith(name: '   ').isValid, isFalse);
      expect(ok.copyWith(name: 'a' * 80).isValid, isTrue);
      expect(ok.copyWith(name: 'a' * 81).isValid, isFalse);
      expect(ok.copyWith(name: '  ${'a' * 80}  ').isValid, isTrue);
      expect(ok.copyWith(name: 'Ko\u0007fi').isValid, isFalse);
      // The server trims spaces only: a trailing new line is refused
      // until the card is normalized.
      expect(ok.copyWith(name: 'Kofi\n').isValid, isFalse);
      expect(ok.copyWith(name: 'Kofi\n').normalized().isValid, isTrue);
    });

    test('role: optional, 1-40 once trimmed, no control characters', () {
      expect(ok.copyWith(role: 'Caterer').isValid, isTrue);
      expect(ok.copyWith(role: 'r' * 40).isValid, isTrue);
      expect(ok.copyWith(role: 'r' * 41).isValid, isFalse);
      expect(ok.copyWith(role: 'Cat\u0000erer').isValid, isFalse);
      // A blank role is left out of the JSON, which the server accepts.
      expect(ok.copyWith(role: '  ').isValid, isTrue);
      expect(ok.copyWith(role: '  ').toJson().containsKey('role'), isFalse);
    });

    test('phones: at most 3, each 3-32 of [0-9+() .-] with 3 digits', () {
      expect(ok.copyWith(phones: ['111', '222', '333']).isValid, isTrue);
      expect(
        ok.copyWith(phones: ['111', '222', '333', '444']).isValid,
        isFalse,
      );
      expect(ok.copyWith(phones: ['12']).isValid, isFalse);
      expect(ok.copyWith(phones: ['+()-. 12']).isValid, isFalse);
      expect(ok.copyWith(phones: ['12a3']).isValid, isFalse);
      expect(ok.copyWith(phones: ['1' * 32]).isValid, isTrue);
      expect(ok.copyWith(phones: ['1' * 33]).isValid, isFalse);
      expect(ok.copyWith(phones: ['(024) 123-45.67']).isValid, isTrue);
    });

    test('emails: at most 2, each 3-254, x@y, no spaces', () {
      final e = ok.copyWith(phones: const []);
      expect(e.copyWith(emails: ['a@b', 'c@d']).isValid, isTrue);
      expect(e.copyWith(emails: ['a@b', 'c@d', 'e@f']).isValid, isFalse);
      expect(e.copyWith(emails: ['a b@c']).isValid, isFalse);
      expect(e.copyWith(emails: ['@b']).isValid, isFalse);
      expect(e.copyWith(emails: ['a@b@c']).isValid, isFalse);
      expect(e.copyWith(emails: ['a@${'b' * 253}']).isValid, isFalse);
      expect(e.copyWith(emails: ['a@${'b' * 252}']).isValid, isTrue);
    });
  });

  test('JSON round trip; no other keys; tryParse tolerates junk', () {
    const card = ContactCard(
      name: 'Kofi Mensah',
      role: 'Caterer',
      phones: ['+233 24 123 4567'],
      emails: ['kofi@example.com'],
    );
    expect(card.toJson().keys.toSet(), {'name', 'role', 'phones', 'emails'});
    expect(ContactCard.tryParse(card.toJson()), card);
    expect(ContactCard.tryParse(null), isNull);
    expect(ContactCard.tryParse('Kofi'), isNull);
    expect(
      ContactCard.tryParse({
        'phones': ['123'],
      }),
      isNull,
    );
    expect(
      ContactCard.tryParse({
        'name': 'K',
        'phones': [123, '456'],
      })?.phones,
      ['456'],
    );
  });

  test('initials', () {
    expect(ok.initials, 'KM');
    expect(const ContactCard(name: 'ama').initials, 'A');
    expect(const ContactCard(name: 'Kofi Ama Mensah').initials, 'KM');
    expect(const ContactCard(name: '  ').initials, '?');
  });

  group('vCard', () {
    test('a 3.0 card with name, title, numbers and emails, CRLF', () {
      const card = ContactCard(
        name: 'Kofi Mensah',
        role: 'Caterer',
        phones: ['+233 24 123 4567'],
        emails: ['kofi@example.com'],
      );
      expect(
        card.toVCard(),
        'BEGIN:VCARD\r\n'
        'VERSION:3.0\r\n'
        'N:Mensah;Kofi;;;\r\n'
        'FN:Kofi Mensah\r\n'
        'TITLE:Caterer\r\n'
        'TEL;TYPE=CELL:+233 24 123 4567\r\n'
        'EMAIL;TYPE=INTERNET:kofi@example.com\r\n'
        'END:VCARD\r\n',
      );
    });

    test('escapes backslash, comma, semicolon and new lines', () {
      expect(ContactCard.vCardEscape(r'a\b,c;d'), r'a\\b\,c\;d');
      expect(ContactCard.vCardEscape('a\nb\r\nc'), r'a\nb\nc');
      const card = ContactCard(name: 'Smith, Jones; & Co', phones: ['123']);
      expect(card.toVCard(), contains(r'FN:Smith\, Jones\; & Co'));
    });

    test('folds long lines at 75 octets without splitting a character', () {
      final card = ContactCard(name: 'é' * 80, phones: const ['123']);
      final lines = card.toVCard().split('\r\n');
      for (final line in lines) {
        expect(utf8.encode(line).length, lessThanOrEqualTo(75));
      }
      final fn = card
          .toVCard()
          .replaceAll('\r\n ', '')
          .split('\r\n')
          .firstWhere((l) => l.startsWith('FN:'));
      expect(fn, 'FN:${'é' * 80}');
    });

    test('a safe file name', () {
      expect(ok.vCardFileName, 'Kofi Mensah.vcf');
      expect(
        const ContactCard(name: '../é/', phones: ['123']).vCardFileName,
        'Contact.vcf',
      );
    });
  });

  group('picker drafts', () {
    test('cleans numbers, drops blanks and repeats, keeps three', () {
      final draft = NativeContactPicker.draftFrom(
        name: '  Ama  ',
        phones: [
          '\u202A+233\u00A024 123 4567\u202C',
          '+233 24 123 4567',
          ' ',
          '020 000 0000',
          '027 111 1111',
          '055 222 2222',
        ],
      );
      expect(draft.name, 'Ama');
      expect(draft.phones, [
        '+233 24 123 4567',
        '020 000 0000',
        '027 111 1111',
      ]);
      expect(draft.isValid, isTrue);
    });
  });

  group('action links', () {
    test('tel, sms, WhatsApp and mailto', () {
      expect(
        ContactLinks.call('+233 24 (123) 4567').toString(),
        'tel:+233241234567',
      );
      expect(ContactLinks.text('024 123 4567').toString(), 'sms:0241234567');
      expect(
        ContactLinks.whatsApp('+233 24 123 4567').toString(),
        'https://wa.me/233241234567',
      );
      expect(
        ContactLinks.email(' kofi@example.com ').toString(),
        'mailto:kofi@example.com',
      );
    });
  });
}
