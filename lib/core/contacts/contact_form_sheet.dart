import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/contacts/contact_card.dart';
import 'package:attune/core/contacts/contact_picker.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/form_section_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/localization/l10n_of.dart';

/// Opens the contact form (Contacts design 2026-12-11): a name, a role,
/// up to three phone numbers and two email addresses. Empty for a contact
/// typed in, or filled from [initial] (a picked or saved contact) so the
/// person can fix it before saving. With [offerPicker] the form starts with
/// "Choose from my contacts", which fills it from the phone's own picker
/// (no Contacts permission).
///
/// Returns the saved card, trimmed and valid by [ContactCard.isValid], or
/// null when put away. Shared by chat and Planning.
Future<ContactCard?> showContactFormSheet(
  BuildContext context, {
  ContactCard? initial,
  String? title,
  String? saveLabel,
  bool offerPicker = true,
}) {
  return BottomSheetUtils.showDocumentationBottomSheet<ContactCard>(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.neutral,
    padding: Spacing.md,
    widget: ContactFormSheet(
      initial: initial,
      title: title,
      saveLabel: saveLabel,
      offerPicker: offerPicker,
    ),
  );
}

/// The form inside [showContactFormSheet]. Pops with the saved card.
class ContactFormSheet extends ConsumerStatefulWidget {
  const ContactFormSheet({
    super.key,
    this.initial,
    this.title,
    this.saveLabel,
    this.offerPicker = true,
  });

  final ContactCard? initial;
  final String? title;
  final String? saveLabel;
  final bool offerPicker;

  @override
  ConsumerState<ContactFormSheet> createState() => _ContactFormSheetState();
}

class _ContactFormSheetState extends ConsumerState<ContactFormSheet> {
  final _name = TextEditingController();
  final _role = TextEditingController();
  final List<TextEditingController> _phones = [];
  final List<TextEditingController> _emails = [];
  bool _nameTouched = false;
  bool _picking = false;

  static final _phoneFormatter = FilteringTextInputFormatter.allow(
    RegExp(r'[0-9+(). \-]'),
  );

  @override
  void initState() {
    super.initState();
    _name.addListener(_changed);
    _role.addListener(_changed);
    _fill(widget.initial);
  }

  /// Puts [card] into the fields (an empty form for null), always with at
  /// least one phone row and one email row to type into.
  void _fill(ContactCard? card) {
    _name.text = card?.name ?? '';
    _role.text = card?.role ?? '';
    _setRows(
      _phones,
      (card?.phones ?? const <String>[]).take(ContactCard.maxPhones).toList(),
    );
    _setRows(
      _emails,
      (card?.emails ?? const <String>[]).take(ContactCard.maxEmails).toList(),
    );
    _nameTouched = card != null && card.name.isNotEmpty;
  }

  /// Gives [rows] one field per value (one empty field for none), reusing
  /// the fields already there.
  void _setRows(List<TextEditingController> rows, List<String> values) {
    final wanted = values.isEmpty ? const [''] : values;
    while (rows.length > wanted.length) {
      _disposeLater(rows.removeLast());
    }
    for (var i = 0; i < wanted.length; i++) {
      if (i < rows.length) {
        rows[i].text = wanted[i];
      } else {
        rows.add(_controller(wanted[i]));
      }
    }
  }

  /// A removed row's field lets go of its controller on the next build;
  /// disposing it before then would trip the field.
  void _disposeLater(TextEditingController controller) {
    controller.removeListener(_changed);
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
  }

  TextEditingController _controller(String text) =>
      TextEditingController(text: text)..addListener(_changed);

  void _changed() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _name.dispose();
    _role.dispose();
    for (final c in [..._phones, ..._emails]) {
      c.dispose();
    }
    super.dispose();
  }

  ContactCard get _card =>
      ContactCard(
        name: _name.text,
        role: _role.text,
        phones: _phones.map((c) => c.text).toList(),
        emails: _emails.map((c) => c.text).toList(),
      ).normalized();

  Future<void> _pickFromPhone() async {
    if (_picking) return;
    setState(() => _picking = true);
    final picked = await ref.read(contactPickerProvider).pick();
    if (!mounted) return;
    if (picked != null) {
      // Keep what was already typed where the picker has nothing.
      final current = _card;
      _fill(
        ContactCard(
          name: picked.name.isEmpty ? current.name : picked.name,
          role: current.role,
          phones: picked.phones.isEmpty ? current.phones : picked.phones,
          emails: current.emails,
        ),
      );
    }
    setState(() => _picking = false);
  }

  void _save() {
    final card = _card;
    if (!card.isValid) return;
    Navigator.of(context).pop(card);
  }

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final card = _card;
    final valid = card.isValid;
    final nameError =
        _nameTouched || _name.text.isNotEmpty
            ? ContactCard.nameProblem(_name.text, l)
            : null;
    final roleError = ContactCard.roleProblem(_role.text, l);
    final hasReach = card.phones.isNotEmpty || card.emails.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BottomSheetHeader(
          title: widget.title ?? l.core_contactFormAddTitle,
          actionLabel: widget.saveLabel ?? l.commonSave,
          actionEnabled: valid,
          onPressed: _save,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: Spacing.sm, bottom: Spacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.offerPicker)
                  CardInkWell(
                    key: const ValueKey('contact-form-pick'),
                    onTap: _picking ? null : _pickFromPhone,
                    padding: const EdgeInsets.all(Spacing.md),
                    child: Row(
                      children: [
                        Icon(Icons.contacts_outlined, color: scheme.primary),
                        const SizedBox(width: Spacing.smMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.core_contactFormPick,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l.core_contactFormPickNote,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_picking)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          Icon(
                            Icons.chevron_right_rounded,
                            color: scheme.onSurfaceVariant,
                          ),
                      ],
                    ),
                  ),
                FormSectionCard(
                  headingBelow: true,
                  title: l.core_contactFormWhoTitle,
                  hint: l.core_contactFormWhoHint,
                  children: [
                    Focus(
                      onFocusChange: (has) {
                        if (!has && !_nameTouched) {
                          setState(() => _nameTouched = true);
                        }
                      },
                      child: AppTextFormField(
                        key: const ValueKey('contact-form-name'),
                        controller: _name,
                        label: l.core_contactFormNameLabel,
                        hintText: l.core_contactFormNameExample,
                        maxLength: ContactCard.maxNameLength,
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.name],
                        errorText: nameError,
                      ),
                    ),
                    AppTextFormField(
                      key: const ValueKey('contact-form-role'),
                      controller: _role,
                      label: l.core_contactFormRoleLabel,
                      hintText: l.core_contactFormRoleExample,
                      maxLength: ContactCard.maxRoleLength,
                      textCapitalization: TextCapitalization.sentences,
                      errorText: roleError,
                    ),
                  ],
                ),
                FormSectionCard(
                  headingBelow: true,
                  title: l.core_contactFormPhonesTitle,
                  hint:
                      hasReach
                          ? l.core_contactFormPhonesHint(ContactCard.maxPhones)
                          : l.core_contactFormReachHint,
                  children: [
                    for (var i = 0; i < _phones.length; i++)
                      _row(
                        field: AppTextFormField(
                          key: ValueKey('contact-form-phone-$i'),
                          controller: _phones[i],
                          label:
                              _phones.length == 1
                                  ? l.core_contactFormPhoneLabel
                                  : l.core_contactFormPhoneLabelN(i + 1),
                          hintText: '+233 24 123 4567', // i18n-ignore
                          keyboardType: TextInputType.phone,
                          inputFormatters: [_phoneFormatter],
                          maxLength: ContactCard.maxPhoneLength,
                          autofillHints: const [AutofillHints.telephoneNumber],
                          errorText:
                              _phones[i].text.trim().isEmpty
                                  ? null
                                  : ContactCard.phoneProblem(
                                    _phones[i].text.trim(),
                                    l,
                                  ),
                        ),
                        rowKey: ObjectKey(_phones[i]),
                        removeLabel: l.core_contactFormRemovePhone,
                        removeKey: ValueKey('contact-form-remove-phone-$i'),
                        onRemove:
                            _phones.length > 1 ||
                                    _phones[i].text.trim().isNotEmpty
                                ? () => _remove(_phones, i)
                                : null,
                      ),
                    if (_phones.length < ContactCard.maxPhones)
                      _addButton(
                        key: const ValueKey('contact-form-add-phone'),
                        label: l.core_contactFormAddPhone,
                        onPressed: () => _add(_phones),
                      ),
                  ],
                ),
                FormSectionCard(
                  headingBelow: true,
                  title: l.core_contactFormEmailsTitle,
                  hint: l.core_contactFormEmailsHint(ContactCard.maxEmails),
                  children: [
                    for (var i = 0; i < _emails.length; i++)
                      _row(
                        field: AppTextFormField(
                          key: ValueKey('contact-form-email-$i'),
                          controller: _emails[i],
                          label:
                              _emails.length == 1
                                  ? l.core_contactFormEmailLabel
                                  : l.core_contactFormEmailLabelN(i + 1),
                          hintText: 'kofi@example.com', // i18n-ignore
                          keyboardType: TextInputType.emailAddress,
                          maxLength: ContactCard.maxEmailLength,
                          autocorrect: false,
                          enableSuggestions: false,
                          autofillHints: const [AutofillHints.email],
                          errorText:
                              _emails[i].text.trim().isEmpty
                                  ? null
                                  : ContactCard.emailProblem(
                                    _emails[i].text.trim(),
                                    l,
                                  ),
                        ),
                        rowKey: ObjectKey(_emails[i]),
                        removeLabel: l.core_contactFormRemoveEmail,
                        removeKey: ValueKey('contact-form-remove-email-$i'),
                        onRemove:
                            _emails.length > 1 ||
                                    _emails[i].text.trim().isNotEmpty
                                ? () => _remove(_emails, i)
                                : null,
                      ),
                    if (_emails.length < ContactCard.maxEmails)
                      _addButton(
                        key: const ValueKey('contact-form-add-email'),
                        label: l.core_contactFormAddEmail,
                        onPressed: () => _add(_emails),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _add(List<TextEditingController> rows) {
    setState(() => rows.add(_controller('')));
  }

  /// Removes row [i]; the last row is emptied instead, so there is always
  /// one to type into.
  void _remove(List<TextEditingController> rows, int i) {
    setState(() {
      if (rows.length == 1) {
        rows.first.clear();
        return;
      }
      _disposeLater(rows.removeAt(i));
    });
  }

  Widget _row({
    required Widget field,
    required String removeLabel,
    required Key removeKey,
    required VoidCallback? onRemove,
    required Key rowKey,
  }) {
    return Row(
      key: rowKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: field),
        if (onRemove != null)
          Padding(
            padding: const EdgeInsets.only(top: Spacing.lg),
            child: IconButton(
              key: removeKey,
              tooltip: removeLabel,
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: onRemove,
            ),
          ),
      ],
    );
  }

  Widget _addButton({
    required Key key,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        key: key,
        onPressed: onPressed,
        icon: const Icon(Icons.add_rounded, size: 18),
        label: Text(label),
      ),
    );
  }
}
