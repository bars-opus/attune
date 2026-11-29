import 'dart:async';

import 'package:attune/features/auth/sign_up/domain/display_name_validator.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_flight.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/features/onboarding/domain/home_state.dart' show AppPath;
import 'package:attune/features/auth/sign_up/presentation/widgets/submit_once.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// A1 · Your name (Spec 1 §3.3). Owner 2026-11-28: the neutral page, the
/// question typing itself in, Welcome's Continue flying in as this one's,
/// the app's own text field, and Continue off until a name is there.
class NameStep extends StatefulWidget {
  const NameStep({
    super.key,
    required this.onSubmit,
    this.onBack,
    this.initialName,
    this.errorText,
    this.errorCount = 0,
    this.path,
  });

  final String? initialName;

  /// The path chosen on Welcome: it sets the title, and the name question
  /// moves into the hint (owner 2026-11-28). Null: the plain question.
  final AppPath? path;

  /// The normalised name. The step stays busy until it has finished.
  final FutureOr<void> Function(String name) onSubmit;

  /// Null: no back button (Spec 1 W3a's catch-up step, §3.15).
  final VoidCallback? onBack;

  /// A failed save, shown under the field with its icon (§2.3); raise
  /// [errorCount] on each failure so it is read out again.
  final String? errorText;
  final int errorCount;

  @override
  State<NameStep> createState() => _NameStepState();
}

class _NameStepState extends State<NameStep> with SubmitOnce {
  late final _name = TextEditingController(text: widget.initialName ?? '');
  DisplayNameError? _error;

  /// Continue is on once there is a name to send: a letter, 40 characters
  /// or fewer.
  bool get _ready => validateDisplayName(_name.text) == null;

  @override
  void initState() {
    super.initState();
    _name.addListener(_onTyped);
  }

  @override
  void dispose() {
    FlowFlights.disarm(flowNameFlightTag, this);
    _name.removeListener(_onTyped);
    _name.dispose();
    super.dispose();
  }

  /// Continue follows the text; too long is said as it happens, as Continue
  /// goes off; an earlier "needs a letter" clears once there is one.
  void _onTyped() {
    final error = validateDisplayName(_name.text);
    setState(() {
      if (error == DisplayNameError.tooLong) {
        if (_error != DisplayNameError.tooLong) _say(error!);
        _error = error;
      } else if (error == null) {
        _error = null;
      }
    });
  }

  void _say(DisplayNameError error) {
    final loc = AppLocalizations.of(context)!;
    SemanticsService.announce(
      _message(loc, error),
      Directionality.of(context),
    );
  }

  String _message(AppLocalizations loc, DisplayNameError error) =>
      switch (error) {
        DisplayNameError.needsLetter => loc.flow_nameNeedsLetter,
        DisplayNameError.tooLong => loc.flow_nameTooLong,
      };

  void _continue() {
    // Done on the keyboard and Continue together run this once.
    if (submitting) return;
    final error = validateDisplayName(_name.text);
    setState(() => _error = error);
    // Each failed try is read out again (§2.3).
    if (error != null) {
      _say(error);
      return;
    }
    final name = normalizeDisplayName(_name.text);
    // The name lifts out of the field and lands in A2's title (owner
    // 2026-11-28): A2 launches it when it appears.
    FlowFlights.arm(
      context,
      tag: flowNameFlightTag,
      owner: this,
      text: name,
      measure: () => editableTextOrigin(context, _name),
    );
    submitOnce(() => widget.onSubmit(name));
  }

  @override
  void didUpdateWidget(NameStep old) {
    super.didUpdateWidget(old);
    final error = widget.errorText;
    if (error != null &&
        (error != old.errorText || widget.errorCount != old.errorCount)) {
      SemanticsService.announce(error, Directionality.of(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return FlowFrame(
      // Welcome's back button, holding still as the screen changes.
      backHeroTag: flowBackHeroTag,
      title: switch (widget.path) {
        AppPath.relationship => loc.flow_nameTitleRelationship,
        AppPath.dating => loc.flow_nameTitleDating,
        AppPath.justMe => loc.flow_nameTitleJustMe,
        null => loc.flow_nameTitle,
      },
      // Who will see the name, said for each path (owner 2026-11-28).
      hint: switch (widget.path) {
        AppPath.relationship => loc.flow_nameHintRelationship,
        AppPath.dating => loc.flow_nameHintDating,
        AppPath.justMe => loc.flow_nameHintJustMe,
        null => loc.flow_nameHint,
      },
      onBack: widget.onBack,
      typeTitle: true,
      // The app's own text field (owner 2026-11-28).
      body: AppTextFormField(
        controller: _name,
        label: loc.flow_nameLabel,
        hintText: loc.flow_nameLabel,
        errorText: switch (_error) {
          final e? => _message(loc, e),
          null => widget.errorText,
        },
        // §2.3: an error is never told by colour alone.
        showErrorIcon: true,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.givenName],
        onFieldSubmitted: (_) => _continue(),
      ),
      actions: [
        FlowPrimaryButton(
          label: loc.flow_continue,
          busy: submitting,
          // Welcome's Continue flies in as this one (owner 2026-11-28).
          heroTag: flowStartHeroTag,
          onPressed: _ready ? _continue : null,
        ),
      ],
    );
  }
}
