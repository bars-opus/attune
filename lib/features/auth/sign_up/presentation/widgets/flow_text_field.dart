import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

/// The app's text field ([AppTextFormField]) on the sign-in screens
/// (Spec 1 §2.3): a screen reader reads [semanticsLabel] (or the label) as
/// the field's name, it grows with large text instead of clipping, and
/// [errorText] is announced each time it appears or [errorCount] goes up
/// (one failed submit each), never shown by colour alone.
class FlowTextField extends StatefulWidget {
  const FlowTextField({
    super.key,
    required this.controller,
    required this.label,
    this.semanticsLabel,
    this.errorText,
    this.errorCount = 0,
    this.hintText,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.inputFormatters,
    this.autofillHints,
    this.autofocus = false,
    this.focusNode,
    this.onSubmitted,
    this.onChanged,
    this.textCapitalization = TextCapitalization.none,
    this.textDirection,
  });

  final TextEditingController controller;
  final String label;
  final String? semanticsLabel;
  final String? errorText;

  /// Raised by the screen on each failed submit, so the same message is
  /// read out again.
  final int errorCount;
  final String? hintText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final bool autofocus;
  final FocusNode? focusNode;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final TextCapitalization textCapitalization;

  /// Spec 1 W10b (§2.3): the direction of what is typed (and of the
  /// hint), for content that reads left to right in every language, such
  /// as a phone number; the label and the field itself still follow the
  /// screen. Null: the screen's direction.
  final TextDirection? textDirection;

  @override
  State<FlowTextField> createState() => _FlowTextFieldState();
}

class _FlowTextFieldState extends State<FlowTextField> {
  @override
  void didUpdateWidget(covariant FlowTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final error = widget.errorText;
    if (error != null &&
        (error != oldWidget.errorText ||
            widget.errorCount != oldWidget.errorCount)) {
      SemanticsService.announce(error, Directionality.of(context));
    }
  }

  @override
  Widget build(BuildContext context) => AppTextFormField(
    controller: widget.controller,
    label: widget.label,
    semanticsLabel: widget.semanticsLabel ?? widget.label,
    hintText: widget.hintText,
    errorText: widget.errorText,
    // §2.3: an error is never told by colour alone.
    showErrorIcon: true,
    fitContent: true,
    focusNode: widget.focusNode,
    autofocus: widget.autofocus,
    keyboardType: widget.keyboardType,
    textInputAction: widget.textInputAction,
    inputFormatters: widget.inputFormatters,
    autofillHints: widget.autofillHints,
    textCapitalization: widget.textCapitalization,
    textDirection: widget.textDirection,
    onFieldSubmitted: widget.onSubmitted,
    onChanged: widget.onChanged,
  );
}

/// An error message on a sign-in screen (Spec 1 §2.3): an error icon, then
/// the message in body text at full contrast, so it never relies on colour
/// alone. [style] defaults to body small in `onSurface`, as under a
/// [FlowTextField]. With [liveRegion], a screen reader reads the message out
/// when it appears.
class FlowErrorLine extends StatelessWidget {
  const FlowErrorLine({
    super.key,
    required this.text,
    this.style,
    this.liveRegion = false,
  });

  final String text;
  final TextStyle? style;
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = Text(
      text,
      style:
          style ??
          theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.error_outline, size: 18, color: theme.colorScheme.error),
        const SizedBox(width: 4),
        Flexible(
          child:
              liveRegion
                  ? Semantics(liveRegion: true, child: message)
                  : message,
        ),
      ],
    );
  }
}
