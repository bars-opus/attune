import 'dart:convert';

import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';

/// A person's contact card, the one shape used everywhere (Contacts design
/// 2026-12-11): a chat card, a Planning Contacts block item, a table cell,
/// a to-do's contact.
///
/// ```json
/// {"name": "Kofi Mensah", "role": "Caterer",
///  "phones": ["+233 24 123 4567"], "emails": ["kofi@example.com"]}
/// ```
///
/// [isValid] mirrors the server's single check, `public.contact_card_ok`
/// (supabase/migrations/20270110100800_contacts_chat.sql), rule for rule;
/// change both together.
@immutable
class ContactCard {
  const ContactCard({
    required this.name,
    this.role,
    this.phones = const [],
    this.emails = const [],
  });

  static const int maxNameLength = 80;
  static const int maxRoleLength = 40;
  static const int maxPhones = 3;
  static const int minPhoneLength = 3;
  static const int maxPhoneLength = 32;
  static const int minPhoneDigits = 3;
  static const int maxEmails = 2;
  static const int minEmailLength = 3;
  static const int maxEmailLength = 254;

  final String name;
  final String? role;
  final List<String> phones;
  final List<String> emails;

  static final RegExp _control = RegExp(r'[\u0000-\u001F\u007F-\u009F]');
  static final RegExp _phoneChars = RegExp(r'^[0-9+(). \-]+$');
  static final RegExp _nonDigit = RegExp(r'[^0-9]');
  static final RegExp _emailShape = RegExp(r'^[^@]+@[^@]+$');
  static final RegExp _space = RegExp(r'\s');

  /// A card from stored JSON, or null when [value] is not a card at all
  /// (not a map, or no name). The result may still be invalid; check
  /// [isValid] before sending it anywhere.
  static ContactCard? tryParse(Object? value) {
    if (value is! Map) return null;
    final name = value['name'];
    if (name is! String) return null;
    final role = value['role'];
    return ContactCard(
      name: name,
      role: role is String ? role : null,
      phones: _strings(value['phones']),
      emails: _strings(value['emails']),
    );
  }

  /// Like [tryParse] for a value known to be a card map.
  factory ContactCard.fromJson(Map<String, dynamic> json) =>
      tryParse(json) ?? const ContactCard(name: '');

  static List<String> _strings(Object? value) =>
      value is List ? List.unmodifiable(value.whereType<String>()) : const [];

  /// The stored shape: no role key when there is no role, empty lists
  /// left out.
  Map<String, dynamic> toJson() => {
    'name': name,
    if (role != null && role!.trim().isNotEmpty) 'role': role,
    if (phones.isNotEmpty) 'phones': List<String>.of(phones),
    if (emails.isNotEmpty) 'emails': List<String>.of(emails),
  };

  /// Trimmed, with blank phone and email rows dropped: what a form saves.
  ContactCard normalized() {
    final trimmedRole = role?.trim();
    return ContactCard(
      name: name.trim(),
      role: (trimmedRole == null || trimmedRole.isEmpty) ? null : trimmedRole,
      phones: List.unmodifiable(
        phones.map((p) => p.trim()).where((p) => p.isNotEmpty),
      ),
      emails: List.unmodifiable(
        emails.map((e) => e.trim()).where((e) => e.isNotEmpty),
      ),
    );
  }

  ContactCard copyWith({
    String? name,
    String? role,
    bool clearRole = false,
    List<String>? phones,
    List<String>? emails,
  }) => ContactCard(
    name: name ?? this.name,
    role: clearRole ? null : (role ?? this.role),
    phones: phones ?? this.phones,
    emails: emails ?? this.emails,
  );

  // ---- validation (mirrors public.contact_card_ok) ----

  /// Why the name cannot be saved, in words, or null when it is fine.
  static String? nameProblem(String value, AppLocalizations l) =>
      nameCheck(value)?.message(l);

  /// Why the name cannot be saved, or null when it is fine.
  static ContactProblem? nameCheck(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return ContactProblem.nameMissing;
    if (trimmed.runes.length > maxNameLength) {
      return ContactProblem.nameTooLong;
    }
    // The raw value: the server trims spaces only, so a stray tab or new
    // line at either end is still refused (send [normalized] cards).
    if (_control.hasMatch(value)) {
      return ContactProblem.nameBadChar;
    }
    return null;
  }

  /// Why the role cannot be saved, or null when it is fine (an empty role
  /// is fine: it is left out).
  static String? roleProblem(String? value, AppLocalizations l) =>
      roleCheck(value)?.message(l);

  /// Why the role cannot be saved, or null when it is fine.
  static ContactProblem? roleCheck(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.runes.length > maxRoleLength) {
      return ContactProblem.roleTooLong;
    }
    if (_control.hasMatch(value!)) {
      return ContactProblem.roleBadChar;
    }
    return null;
  }

  /// Why one phone number cannot be saved, or null when it is fine.
  static String? phoneProblem(String value, AppLocalizations l) =>
      phoneCheck(value)?.message(l);

  /// Why one phone number cannot be saved, or null when it is fine.
  static ContactProblem? phoneCheck(String value) {
    final length = value.runes.length;
    if (length < minPhoneLength ||
        length > maxPhoneLength ||
        !_phoneChars.hasMatch(value) ||
        value.replaceAll(_nonDigit, '').length < minPhoneDigits) {
      return ContactProblem.phoneInvalid;
    }
    return null;
  }

  /// Why one email address cannot be saved, or null when it is fine.
  static String? emailProblem(String value, AppLocalizations l) =>
      emailCheck(value)?.message(l);

  /// Why one email address cannot be saved, or null when it is fine.
  static ContactProblem? emailCheck(String value) {
    final length = value.runes.length;
    if (length < minEmailLength ||
        length > maxEmailLength ||
        _space.hasMatch(value) ||
        _control.hasMatch(value) ||
        !_emailShape.hasMatch(value)) {
      return ContactProblem.emailInvalid;
    }
    return null;
  }

  /// True when the server's `contact_card_ok` would accept [toJson].
  bool get isValid {
    if (nameCheck(name) != null) return false;
    // A blank role is fine: toJson leaves it out.
    if (roleCheck(role) != null) return false;
    if (phones.length > maxPhones || emails.length > maxEmails) return false;
    if (phones.any((p) => phoneCheck(p) != null)) return false;
    if (emails.any((e) => emailCheck(e) != null)) return false;
    return phones.isNotEmpty || emails.isNotEmpty;
  }

  // ---- display ----

  /// The role to show under the name, or null.
  String? get displayRole {
    final trimmed = role?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  String? get firstPhone => phones.isEmpty ? null : phones.first;
  String? get firstEmail => emails.isEmpty ? null : emails.first;
  bool get hasPhone => phones.isNotEmpty;
  bool get hasEmail => emails.isNotEmpty;

  /// Up to two letters for an avatar: "Kofi Mensah" is "KM".
  String get initials {
    final words =
        name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    String first(String w) => String.fromCharCode(w.runes.first).toUpperCase();
    if (words.length == 1) return first(words.first);
    return '${first(words.first)}${first(words.last)}';
  }

  /// A phone number's digits only: what wa.me and tel: links take.
  static String digitsOf(String phone) => phone.replaceAll(_nonDigit, '');

  // ---- vCard ----

  /// A vCard 3.0 for "Save to my contacts" (shared as a .vcf file, so no
  /// Contacts permission). Text is escaped and long lines folded per
  /// RFC 2426 / RFC 2425; lines end in CRLF.
  String toVCard() {
    final card = normalized();
    final words =
        card.name.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final family = words.length > 1 ? words.last : '';
    final given =
        words.length > 1
            ? words.sublist(0, words.length - 1).join(' ')
            : card.name;
    final lines = <String>[
      'BEGIN:VCARD',
      'VERSION:3.0',
      'N:${vCardEscape(family)};${vCardEscape(given)};;;',
      'FN:${vCardEscape(card.name)}',
      if (card.displayRole != null) 'TITLE:${vCardEscape(card.displayRole!)}',
      for (final phone in card.phones) 'TEL;TYPE=CELL:${vCardEscape(phone)}',
      for (final email in card.emails)
        'EMAIL;TYPE=INTERNET:${vCardEscape(email)}',
      'END:VCARD',
    ];
    return '${lines.map(_fold).join('\r\n')}\r\n';
  }

  /// A file name for the .vcf: the name with anything a file system or a
  /// share sheet might trip on replaced.
  String get vCardFileName {
    final safe = name
        .trim()
        .replaceAll(RegExp(r'[^A-Za-z0-9 _\-]'), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
    return '${safe.isEmpty ? 'Contact' : safe}.vcf';
  }

  /// vCard text escaping: backslash, comma, semicolon, and new lines.
  static String vCardEscape(String value) => value
      .replaceAll(r'\', r'\\')
      .replaceAll(',', r'\,')
      .replaceAll(';', r'\;')
      .replaceAll('\r\n', r'\n')
      .replaceAll('\n', r'\n')
      .replaceAll('\r', r'\n');

  /// Folds a content line at 75 octets (UTF-8), never inside a character;
  /// each continuation starts with one space.
  static String _fold(String line) {
    if (utf8.encode(line).length <= 75) return line;
    final out = StringBuffer();
    var octets = 0;
    var limit = 75;
    for (final rune in line.runes) {
      final char = String.fromCharCode(rune);
      final size = utf8.encode(char).length;
      if (octets + size > limit) {
        out.write('\r\n ');
        octets = 0;
        // The leading space counts towards the next line's 75.
        limit = 74;
      }
      out.write(char);
      octets += size;
    }
    return out.toString();
  }

  @override
  bool operator ==(Object other) =>
      other is ContactCard &&
      other.name == name &&
      other.role == role &&
      listEquals(other.phones, phones) &&
      listEquals(other.emails, emails);

  @override
  int get hashCode =>
      Object.hash(name, role, Object.hashAll(phones), Object.hashAll(emails));

  @override
  String toString() => 'ContactCard($name)';
}

/// Why a contact's field cannot be saved; the words come from the language
/// files.
enum ContactProblem {
  nameMissing,
  nameTooLong,
  nameBadChar,
  roleTooLong,
  roleBadChar,
  phoneInvalid,
  emailInvalid;

  String message(AppLocalizations l) => switch (this) {
    ContactProblem.nameMissing => l.core_contactNameMissing,
    ContactProblem.nameTooLong => l.core_contactNameTooLong(
      ContactCard.maxNameLength,
    ),
    ContactProblem.nameBadChar => l.core_contactNameBadChar,
    ContactProblem.roleTooLong => l.core_contactRoleTooLong(
      ContactCard.maxRoleLength,
    ),
    ContactProblem.roleBadChar => l.core_contactRoleBadChar,
    ContactProblem.phoneInvalid => l.core_contactPhoneInvalid,
    ContactProblem.emailInvalid => l.core_contactEmailInvalid,
  };
}
