import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/text/allow_large_text.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/features/auth/log_in/domain/phone_country.dart';
import 'package:attune/features/auth/log_in/presentation/widgets/phone_country_picker_sheet.dart';
import 'package:attune/features/auth/sign_up/domain/phone_entry.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_text_field.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/submit_once.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A3 · Phone (Spec 1 §3.3). The country defaults to the SIM's, else the
/// device region's, else none and the picker opens. W2c also offers
/// "Send by WhatsApp instead", after asking whether WhatsApp is on it.
class PhoneStep extends StatefulWidget {
  const PhoneStep({
    super.key,
    required this.initialCountry,
    required this.onSend,
    required this.onBack,
    this.initialNational = '',
    this.busy = false,
    this.sendError,
    this.onSendWhatsApp,
    this.onReadOpinions,
  });

  final PhoneCountry? initialCountry;
  final String initialNational;

  /// A valid number, E.164, and its country. The step stays busy until it
  /// has finished.
  final FutureOr<void> Function(String e164, String countryIso) onSend;
  final VoidCallback onBack;
  final bool busy;

  /// A failed send, in the words to show.
  final String? sendError;

  /// W2c: "Send by WhatsApp instead", after the person confirms WhatsApp is
  /// on this number; the step stays busy until it has finished. Null hides
  /// it.
  final FutureOr<void> Function(String e164, String countryIso)? onSendWhatsApp;

  /// Owner 2026-11-26: "Not ready to share your number? Read Opinions
  /// first." under the send buttons, for a new account past A2's adult
  /// check. Null hides it.
  final VoidCallback? onReadOpinions;

  @override
  State<PhoneStep> createState() => _PhoneStepState();
}

class _PhoneStepState extends State<PhoneStep> with SubmitOnce {
  late final _number = TextEditingController(text: widget.initialNational);
  late PhoneCountry? _country = widget.initialCountry;
  PhoneEntryError? _error;

  /// What the country field shows: its flag and code.
  final _countryShown = TextEditingController();
  Timer? _slow;
  bool _showSending = false;

  /// No country is selected: matches no row in the picker.
  static const _none = PhoneCountry(
    isoCode: '',
    name: '',
    dialCode: '',
    flag: '',
    example: '',
  );

  bool get _busy => widget.busy || submitting;

  @override
  void initState() {
    super.initState();
    if (_country == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pickCountry();
      });
    }
  }

  @override
  void didUpdateWidget(covariant PhoneStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.busy && !oldWidget.busy) {
      // Any wait over 400 ms says what is happening (§2.2).
      _slow = Timer(const Duration(milliseconds: 400), () {
        if (mounted) setState(() => _showSending = true);
      });
    } else if (!widget.busy && oldWidget.busy) {
      _slow?.cancel();
      _showSending = false;
    }
    final error = widget.sendError;
    if (error != null && error != oldWidget.sendError) {
      SemanticsService.announce(error, Directionality.of(context));
    }
  }

  @override
  void dispose() {
    _slow?.cancel();
    _number.dispose();
    _countryShown.dispose();
    super.dispose();
  }

  Future<void> _pickCountry() => BottomSheetUtils.showDocumentationBottomSheet(
    context: context,
    padding: 0,
    widget: PhoneCountryPickerSheet(
      selectedCountry: _country ?? _none,
      onCountrySelected: (country) {
        if (mounted) setState(() => _country = country);
      },
    ),
  );

  /// The valid number and its country, or null (and the error shown).
  (String, String)? _validNumber() {
    final country = _country;
    if (country == null) {
      _pickCountry();
      return null;
    }
    final result = parsePhoneEntry(_number.text, country.isoCode);
    setState(() {
      _error = result.error;
    });
    // Every failed try is read out again (§2.3).
    final error = result.error;
    if (error != null) {
      SemanticsService.announce(
        _errorMessage(AppLocalizations.of(context)!, error, country),
        Directionality.of(context),
      );
    }
    final e164 = result.e164;
    return e164 == null ? null : (e164, country.isoCode);
  }

  void _send() {
    // Done on the keyboard and the button together send one code.
    if (_busy) return;
    final number = _validNumber();
    if (number == null) return;
    submitOnce(() => widget.onSend(number.$1, number.$2));
  }

  /// "Is WhatsApp on {number}?": yes sends by WhatsApp, no by SMS. One
  /// send however fast either is pressed, as [_send].
  Future<void> _sendWhatsApp(BuildContext sheetContext) async {
    final onWhatsApp = widget.onSendWhatsApp;
    if (_busy || onWhatsApp == null) return;
    final number = _validNumber();
    if (number == null) return;
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    // Room for large text (§2.3): 60% of the screen at 1.0; above it
    // BottomSheetUtils grows it with the text size, up to 90% (Spec 1
    // W10a). [sheetContext] is inside FlowFrame's AllowLargeText, so it
    // sees the phone's text size. The question scrolls; the two answers
    // stay in view.
    final yes = await BottomSheetUtils.showDocumentationBottomSheet<bool>(
      context: sheetContext,
      maxHeight: MediaQuery.sizeOf(context).height * 0.6,
      widget: AllowLargeText(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        loc.flow_whatsAppTitle(
                          formatPhoneForDisplay(number.$1),
                        ),
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      loc.flow_whatsAppBody,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Builder(
              builder:
                  (sheet) => FlowPrimaryButton(
                    label: loc.flow_whatsAppYes,
                    onPressed: () => Navigator.of(sheet).pop(true),
                  ),
            ),
            const SizedBox(height: 8),
            Builder(
              builder:
                  (sheet) => FlowSecondaryButton(
                    label: loc.flow_whatsAppNo,
                    onPressed: () => Navigator.of(sheet).pop(false),
                  ),
            ),
          ],
        ),
      ),
    );
    if (!mounted || yes == null || _busy) return;
    submitOnce(
      () =>
          yes
              ? onWhatsApp(number.$1, number.$2)
              : widget.onSend(number.$1, number.$2),
      tag: yes ? #whatsApp : null,
    );
  }

  String _errorMessage(
    AppLocalizations loc,
    PhoneEntryError error,
    PhoneCountry? country,
  ) => switch (error) {
    PhoneEntryError.tooShort => loc.flow_phoneTooShort,
    PhoneEntryError.tooLong => loc.flow_phoneTooLong,
    PhoneEntryError.wrongCountry => loc.flow_phoneWrongCountry(
      country?.name ?? '',
    ),
  };

  /// A label above its field, as the date of birth's (owner 2026-11-28):
  /// the field is read by its own name, so the label is not read twice.
  Widget _labelled(String label, Widget field) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ExcludeSemantics(
        child: Builder(
          builder: (context) {
            final theme = Theme.of(context);
            return FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                label,
                maxLines: 1,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface,
                  fontSize: 14.sp,
                ),
              ),
            );
          },
        ),
      ),
      SizedBox(height: Spacing.xs.h),
      field,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final country = _country;
    final countryText =
        country == null
            ? loc.flow_phoneChooseCountry
            // In a right-to-left layout the "+233" is isolated, so its
            // plus sign stays in front (2026-12-17, Arabic).
            : Directionality.of(context) == TextDirection.rtl
            ? '${country.flag}  \u2066${country.dialCode}\u2069'
            : '${country.flag}  ${country.dialCode}';
    if (_countryShown.text != countryText) _countryShown.text = countryText;
    // The country: the app's text field, read-only, opening the list. A
    // button to a screen reader: "Country, Ghana, +233".
    final countryField = _labelled(
      loc.flow_phoneCountryLabel,
      Semantics(
        button: true,
        enabled: !_busy,
        label:
            country == null
                ? loc.flow_phoneChooseCountry
                : loc.flow_phoneCountrySemantics(
                  country.name,
                  country.dialCode,
                ),
        onTap: _busy ? null : _pickCountry,
        excludeSemantics: true,
        child: AppTextFormField(
          key: const ValueKey('phone-country'),
          controller: _countryShown,
          label: '',
          readOnly: true,
          enabled: !_busy,
          onTap: _busy ? null : _pickCountry,
          restingBorderWidth: 1.5,
          suffixIcon: const Icon(Icons.keyboard_arrow_down),
        ),
      ),
    );
    final numberField = _labelled(
      loc.flow_phoneLabel,
      MergeSemantics(
        child: Semantics(
          label: loc.flow_phoneLabel,
          // Left to right in a right-to-left screen too (W10b, §2.3):
          // digit groups split by spaces would otherwise show in reverse
          // order. The label above still follows the screen.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: AppTextFormField(
            controller: _number,
            label: '',
            hintText: country?.example,
            keyboardType: TextInputType.phone,
            restingBorderWidth: 1.5,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.telephoneNumberNational],
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d\s\-\+\(\)]')),
            ],
            autofocus: country != null,
            errorText: switch (_error) {
              final e? => _errorMessage(loc, e, country),
              null => null,
            },
            // §2.3: an error is never told by colour alone.
            showErrorIcon: true,
            onFieldSubmitted: (_) => _send(),
          ),
          ),
        ),
      ),
    );
    return FlowFrame(
      title: loc.flow_phoneTitle,
      // Types itself in, as A1 and A2 (owner 2026-11-28).
      typeTitle: true,
      hint: loc.flow_phoneHint,
      onBack: widget.onBack,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Country and number side by side on one card, as the typed
          // date of birth (owner 2026-11-28); at very large text they stack.
          CardInkWell(
            margin: EdgeInsets.zero,
            elevation: 0.5,
            borderRadius: BorderRadiusTokens.xlAll,
            borderColor: Colors.transparent,
            color: theme.colorScheme.surface,
            enableFeedback: false,
            padding: EdgeInsets.symmetric(
              horizontal: Spacing.md.w,
              vertical: Spacing.md.h,
            ),
            child: Builder(
              builder:
                  (context) =>
                      MediaQuery.textScalerOf(context).scale(1) > 1.5
                          ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              countryField,
                              const SizedBox(height: 12),
                              numberField,
                            ],
                          )
                          : Row(
                            // Tops level; an error under the number grows
                            // its side only.
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 2, child: countryField),
                              const SizedBox(width: 12),
                              Expanded(flex: 3, child: numberField),
                            ],
                          ),
            ),
          ),
          // No terms line here (owner 2026-11-28): A5 asks for them.
          if (widget.sendError != null) ...[
            const SizedBox(height: 12),
            FlowErrorLine(
              text: widget.sendError!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
          // No bar (owner 2026-12-02): the button shows its own ring; the
          // words stay for a slow send, read out once.
          if (_showSending) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              // Centred under the number card (owner 2026-12-15).
              child: Center(
                child: Text(
                  loc.flow_sending,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ),
          ],
        ],
      ),
      actions: [
        // Progress shows on the button that was pressed (review B4 I-3).
        FlowPrimaryButton(
          label: loc.flow_phoneSend,
          busy: _busy && runningTag != #whatsApp,
          onPressed: runningTag == #whatsApp ? null : _send,
        ),
        if (widget.onSendWhatsApp != null)
          // A context under FlowFrame's AllowLargeText (Spec 1 W10a): the
          // WhatsApp question's sheet grows with the phone's text size.
          Builder(
            builder:
                (inner) => FlowSecondaryButton(
                  label: loc.flow_phoneWhatsApp,
                  busy: runningTag == #whatsApp,
                  onPressed: _busy ? null : () => _sendWhatsApp(inner),
                ),
          ),
        if (widget.onReadOpinions != null)
          // Quiet: a text link, never while a send is out.
          FlowTextLink(
            label: loc.flow_phoneReadOpinions,
            onPressed: () {
              if (!_busy) widget.onReadOpinions!();
            },
          ),
      ],
    );
  }
}
