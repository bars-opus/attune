import 'package:attune/core/contacts/contact_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens the phone's own contact picker and hands back the one person
/// chosen, as a draft [ContactCard] for the contact form to check and
/// complete (Contacts design 2026-12-11).
///
/// No Contacts permission, ever: Android's ACTION_PICK grants read access
/// to the one picked row only (no READ_CONTACTS), and iOS's
/// CNContactPickerViewController runs outside the app (no contacts
/// authorization, no NSContactsUsageDescription needed for it). The
/// picker returns a name and phone numbers only; emails and a role are
/// typed in the form.
abstract interface class ContactPicker {
  /// The picked person as a draft (it may have no number, or more than
  /// the card keeps), or null when the person backed out or the phone has
  /// no picker.
  Future<ContactCard?> pick();
}

/// The real picker, through flutter_native_contact_picker.
class NativeContactPicker implements ContactPicker {
  NativeContactPicker([FlutterNativeContactPicker? plugin])
    : _plugin = plugin ?? FlutterNativeContactPicker();

  final FlutterNativeContactPicker _plugin;

  @override
  Future<ContactCard?> pick() async {
    try {
      final contact = await _plugin.selectContact();
      if (contact == null) return null;
      return draftFrom(
        name: contact.fullName,
        phones: [
          if (contact.selectedPhoneNumber != null) contact.selectedPhoneNumber!,
          ...?contact.phoneNumbers,
        ],
      );
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// A draft from what a picker returned: the name trimmed, numbers
  /// trimmed, without repeats and blanks, at most [ContactCard.maxPhones]
  /// (the form shows the rest of the rules).
  static ContactCard draftFrom({String? name, List<String> phones = const []}) {
    final seen = <String>{};
    final kept = <String>[];
    for (final raw in phones) {
      final phone = cleanPhone(raw);
      if (phone.isEmpty) continue;
      if (!seen.add(ContactCard.digitsOf(phone))) continue;
      kept.add(phone);
      if (kept.length == ContactCard.maxPhones) break;
    }
    return ContactCard(name: (name ?? '').trim(), phones: kept);
  }

  /// A number as phones store it ("+233\u00A024 123 4567", with direction
  /// marks) kept to what a card allows: other spaces become plain spaces,
  /// anything else that is not a digit or + ( ) . - is dropped.
  static String cleanPhone(String raw) =>
      raw
          .replaceAll(RegExp(r'[\s\u00A0\u2007\u202F]+'), ' ')
          .replaceAll(RegExp(r'[^0-9+(). \-]'), '')
          .replaceAll(RegExp(r' {2,}'), ' ')
          .trim();
}

/// The contact picker; tests override it with a fake.
final contactPickerProvider = Provider<ContactPicker>(
  (ref) => NativeContactPicker(),
);
