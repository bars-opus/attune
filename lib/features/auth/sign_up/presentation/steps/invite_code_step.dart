import 'dart:async';

import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_text_field.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// RI-2 · Enter your invite code: the one page for it (the invite landing,
/// A6's "My partner already invited me", RI-3's "Enter it again"). What a
/// code does next is the caller's ([onSubmit]).
class InviteCodeStep extends StatefulWidget {
  const InviteCodeStep({
    super.key,
    required this.onSubmit,
    required this.onBack,
    required this.errorCount,
    this.errorText,
    this.controller,
  });

  /// The caller's own, when it fills or clears the field.
  final TextEditingController? controller;

  final FutureOr<void> Function(String code) onSubmit;
  final VoidCallback onBack;
  final String? errorText;
  final int errorCount;

  @override
  State<InviteCodeStep> createState() => _InviteCodeStepState();
}

class _InviteCodeStepState extends State<InviteCodeStep> {
  late final _own = TextEditingController();

  TextEditingController get _code => widget.controller ?? _own;
  bool _busy = false;

  @override
  void dispose() {
    if (widget.controller == null) _own.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onSubmit(_code.text);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return FlowFrame(
      title: loc.flow_inviteCodeTitle,
      onBack: widget.onBack,
      body: FlowTextField(
        controller: _code,
        label: loc.flow_inviteCodeLabel,
        errorText: widget.errorText,
        errorCount: widget.errorCount,
        textCapitalization: TextCapitalization.characters,
        textInputAction: TextInputAction.done,
        inputFormatters: [LengthLimitingTextInputFormatter(12)],
        // Left to right in a right-to-left screen too (W10b, B7 review
        // M-2): letter and digit groups split by a space would otherwise
        // show in reverse order.
        textDirection: TextDirection.ltr,
        autofocus: true,
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        FlowPrimaryButton(
          label: loc.flow_continue,
          busy: _busy,
          onPressed: _submit,
        ),
      ],
    );
  }
}
