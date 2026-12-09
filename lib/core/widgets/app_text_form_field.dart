// lib/core/widgets/app_text_form_field.dart
import 'dart:async';
import 'package:debounce_throttle/debounce_throttle.dart';
import 'package:flutter/services.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/dictation/dictation_machine.dart'
    show DictationStopReason;
import 'package:attune/core/dictation/dictation_providers.dart'
    show dictationMicPendingProvider;
import 'package:attune/core/dictation/dictation_session.dart'
    show dictationMicShownProvider;
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/dictation/widgets/dictation_field_mic.dart'
    show DictationFieldMic, followDictatedWords;
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show Consumer, UncontrolledProviderScope;

/// A comprehensive, production-ready text input field component with extensive customization.
///
/// This widget provides a fully-featured text form field that integrates with Flutter's
/// Form validation system, supports Material Design guidelines, and includes advanced
/// features like autofill, input formatting, and responsive sizing.
///
/// ## Key Features
/// - **Complete Flutter Form integration**: Full validator support with error states
/// - **Material Design compliance**: Proper focus states, borders, and visual feedback
/// - **Advanced input handling**: Input formatters, autofill hints, and keyboard controls
/// - **Responsive design**: Uses `ScreenUtil` for consistent sizing across devices
/// - **Accessibility**: Proper labels, hints, and focus management
/// - **Theme integration**: Adapts to light/dark themes with appropriate colors
///
/// ## Visual States
/// | State | Border Color | Border Width | Background |
/// |-------|-------------|--------------|------------|
/// | **Normal** | Outline with 30% opacity | 1.0 | Surface color |
/// | **Focused** | Primary color | 2.0 | Surface color |
/// | **Error** | Red | 2.0 | Surface color |
/// | **Disabled** | Outline with 10% opacity | 1.0 | Surface color |
///
/// ## Usage Examples
/// ```dart
/// // Basic email input
/// AppTextFormField(
///   label: 'Email',
///   hintText: 'Enter your email',
///   prefixIcon: Icons.email,
///   keyboardType: TextInputType.emailAddress,
///   validator: (value) {
///     if (value == null || value.isEmpty) return 'Email is required';
///     if (!EmailValidator.validate(value)) return 'Invalid email';
///     return null;
///   },
/// )
///
/// // Password field with visibility toggle
/// AppTextFormField(
///   label: 'Password',
///   obscureText: !_passwordVisible,
///   suffixIcon: IconButton(
///     icon: Icon(_passwordVisible ? Icons.visibility : Icons.visibility_off),
///     onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
///   ),
///   validator: ValidationUtils.validatePassword,
/// )
///
/// // Search field with custom styling
/// AppTextFormField(
///   label: 'Search',
///   prefixIcon: Icons.search,
///   isSmall: true,
///   showBorder: false,
///   fillColor: Colors.grey[100],
///   borderRadius: BorderRadius.circular(30),
/// )
/// ```
class AppTextFormField extends StatefulWidget {
  /// Controls the text being edited in the field.
  ///
  /// If not provided, the field creates its own internal controller.
  /// For form integration, provide a controller to manage state externally.
  final TextEditingController? controller;

  /// Descriptive label displayed above the input field.
  ///
  /// Required for accessibility and user understanding. Should clearly describe
  /// what information should be entered (e.g., "Email", "Password", "Search").
  final String label;

  /// Overrides the label's font size, which otherwise defaults to
  /// `isSmall ? 12.safeSp : 14.safeSp`. Null (the default) keeps that
  /// default. Lets a caller using [label] to carry real content — e.g. a
  /// full prompt/question rather than a short field name like "Email" —
  /// size it up to read as a heading instead of a compact form label.
  final double? labelFontSize;

  /// Example text displayed inside the field when it's empty.
  ///
  /// Provides additional guidance or formatting examples (e.g., "name@example.com").
  /// Displayed in a lighter color to distinguish from user-entered text.
  final String? hintText;

  /// Icon displayed at the start of the input field.
  ///
  /// Typically used to indicate the type of input expected (e.g., mail icon for email).
  /// Size adapts based on `isSmall` parameter for consistent visual hierarchy.
  final IconData? prefixIcon;

  /// Widget displayed at the end of the input field.
  ///
  /// Commonly used for action buttons like password visibility toggles, clear buttons,
  /// or validation indicators. Provides full customization for trailing controls.
  final Widget? suffixIcon;

  /// The suffix icon's size limits. Null keeps Flutter's 48dp minimum; a
  /// select's chevron (GlassSelect) sets a smaller one so its box is as
  /// tall as a plain field's.
  final BoxConstraints? suffixIconConstraints;

  /// Type of keyboard to display for this field.
  ///
  /// Defaults to `TextInputType.text`. Use specialized types like `emailAddress`,
  /// `phone`, `number`, or `multiline` for appropriate keyboard layouts.
  final TextInputType keyboardType;

  /// Action button on the software keyboard.
  ///
  /// Defaults to `TextInputAction.next` for form navigation. Use `done` or `go`
  /// for final actions, or `search` for search fields.
  final TextInputAction textInputAction;

  /// Whether the text should be obscured (for passwords, sensitive data).
  ///
  /// When `true`, replaces characters with dots (•). Typically used with a
  /// `suffixIcon` toggle to allow users to show/hide the text.
  final bool obscureText;

  /// Whether to enable automatic text correction.
  ///
  /// Defaults to `true`. Set to `false` for fields where autocorrect is undesirable
  /// (e.g., email addresses, usernames, codes).
  final bool autocorrect;

  /// Whether to show text input suggestions.
  ///
  /// Defaults to `true`. Set to `false` for sensitive fields where suggestions
  /// might reveal private information.
  final bool enableSuggestions;

  /// Maximum number of lines for the text to span.
  ///
  /// Defaults to `1` for single-line fields. Set to `null` or higher values
  /// for multi-line text areas. When `maxLines` is 1, height is controlled
  /// responsively; otherwise height expands to content.
  final int? maxLines;

  /// Minimum number of lines for the text to span.
  ///
  /// Only relevant when `maxLines > 1`. Controls the initial height of multi-line
  /// fields before text is entered.
  final int? minLines;

  /// Maximum number of characters allowed in the field.
  ///
  /// When set, displays a character counter below the field. Use for fields
  /// with specific length requirements (e.g., passwords, codes, tweets).
  final int? maxLength;

  /// Validation function called when the form is submitted or field loses focus.
  ///
  /// Returns an error message string if the input is invalid, or `null` if valid.
  /// Integrates with Flutter's `Form` widget for comprehensive form validation.
  final String? Function(String?)? validator;

  /// Called when the text changes in the field.
  ///
  /// Useful for real-time validation, search-as-you-type, or state updates.
  /// Receives the current text value after each change.
  final void Function(String)? onChanged;

  /// Called when the user submits the field (presses "done", "next", etc.).
  ///
  /// Typically used to move focus to the next field or trigger form submission.
  /// Receives the final text value.
  final void Function(String)? onFieldSubmitted;

  /// Called when the field is tapped.
  ///
  /// Use for custom tap behavior beyond focusing the field (e.g., showing a date picker).
  final void Function()? onTap;

  /// Whether the field is read-only (can be focused but not edited).
  ///
  /// When `true`, text cannot be modified but can be selected/copied.
  /// Useful for displaying pre-filled information that shouldn't be changed.
  final bool readOnly;

  /// Whether the field is interactive.
  ///
  /// When `false`, the field appears visually disabled and ignores all interactions.
  /// Use for conditional field availability in forms.
  final bool enabled;

  /// List of input formatters to validate or format input as it's typed.
  ///
  /// Use for enforcing patterns like phone numbers, currency, or custom masks.
  /// Example: `[FilteringTextInputFormatter.digitsOnly]` for numeric-only fields.
  final List<TextInputFormatter>? inputFormatters;

  /// Hints for the autofill system about what type of information is expected.
  ///
  /// Helps browsers and password managers autofill the field correctly.
  /// Example: `[AutofillHints.email]` for email fields.
  final Iterable<String>? autofillHints;

  /// Optional focus node to control focus behavior programmatically.
  ///
  /// Use for advanced focus management, like moving focus between fields
  /// or listening to focus changes.
  final FocusNode? focusNode;

  /// Padding inside the input field, around the text content.
  ///
  /// Defaults to medium horizontal spacing with small vertical spacing.
  /// Adjust for different visual densities or to accommodate custom icons.
  final EdgeInsetsGeometry? contentPadding;

  /// Background color of the input field.
  ///
  /// Defaults to theme's surface color with opacity adjustments for dark mode.
  /// Use to match surrounding UI or create visual emphasis.
  final Color? fillColor;

  /// Whether to display a border around the field.
  ///
  /// Defaults to `true`. Set to `false` for minimal, borderless designs.
  /// Even when false, the field still shows focus/error states appropriately.
  final bool showBorder;

  /// Whether to use compact styling for tighter layouts.
  ///
  /// When `true`:
  /// - Smaller label font
  /// - Uses [FormTokens.compactFieldHeight] for single-line fields
  /// - Smaller prefix icons
  /// Useful for dense interfaces like tables or search bars.
  final bool isSmall;

  /// Border radius for the input field.
  ///
  /// Defaults to `20.r` (20 responsive pixels) for pill-shaped fields.
  /// Use `BorderRadius.circular()` for custom rounding, or set to 0 for square fields.
  final BorderRadius? borderRadius;

  /// Overrides the focused-state border color, which otherwise defaults to
  /// colorScheme.primary. Null (the default) keeps that default. Lets a
  /// caller with its own notion of "which color represents this field right
  /// now" (e.g. DebateRoomScreen's composer, tinted by FOR/AGAINST) carry
  /// that into the border too, instead of it staying primary regardless.
  /// Ignored when [showBorder] is false or the field isn't focused.
  final Color? focusedBorderColor;

  /// Explicit height override for the field container.
  ///
  /// When not provided, height is calculated responsively:
  /// - [FormTokens.compactFieldHeight] for small single-line fields
  /// - [FormTokens.defaultFieldHeight] for regular single-line fields
  /// - `null` (auto) for multi-line fields
  final double? height;
  final String? errorText;

  /// Debounce duration for onChanged events
  /// Default is 500ms - set to null to disable debouncing
  final Duration? debounceDuration;

  /// Callback that receives debounced value
  final ValueChanged<String>? onDebouncedChanged;

  /// Whether this field should request focus (and open the keyboard) as soon
  /// as it is built. Use for the single input on a screen where typing is the
  /// obvious next action (e.g. "what should we call you?").
  final bool autofocus;

  /// How the keyboard capitalizes typed text. Defaults to none.
  final TextCapitalization textCapitalization;

  /// Text shown after the input, such as a currency code.
  final String? suffixText;

  /// A hint shown under the field while there is no error.
  final String? helperText;

  /// Builds a custom counter under the field, for limits [maxLength] can't
  /// express (such as counting code points rather than UTF-16 units).
  final InputCounterWidgetBuilder? buildCounter;

  /// Space around the label above the field, such as an indent to line it
  /// up with the text inside the box. None by default.
  final EdgeInsetsGeometry? labelPadding;

  /// Shows [errorText] with an error icon before it, so an error is never
  /// told by colour alone (Spec 1 §2.3; the sign-up steps). Off: text only.
  final bool showErrorIcon;

  /// The label's colour. Defaults to the theme's onSurface.
  final Color? labelColor;

  /// The border's width when not focused; null keeps
  /// [FormTokens.defaultFieldBorderWidth]. Focused is unchanged.
  final double? restingBorderWidth;

  /// Whether the keyboard may learn from what is typed. Off for private
  /// answers (Dating, reports).
  final bool enableIMEPersonalizedLearning;

  /// The direction of what is typed (and of the hint), for content that
  /// reads left to right in every language, such as a phone number. Null:
  /// the screen's direction.
  final TextDirection? textDirection;

  /// Fixed words before the input, such as "I noticed you ".
  final String? prefixText;

  /// A count under the field, drawn as the field's own counter and not read
  /// out on every key press (unlike [buildCounter]).
  final String? counterText;

  /// How many lines [helperText] may take.
  final int? helperMaxLines;

  /// The field's name to a screen reader; [label], when shown, is then only
  /// seen, and tapping it focuses the field. Null: as before.
  final String? semanticsLabel;

  /// Grows with large text, a counter or a helper instead of keeping the
  /// fixed single-line height.
  final bool fitContent;

  /// Adds a trailing mic that turns speech into text in place (dictation,
  /// plan 2026-12-03). Pass a [DictationTextEditingController] (or no
  /// controller: the field then owns one). Shown only under a ProviderScope
  /// while the `dictation` flag is on, on a phone; otherwise nothing
  /// changes. Off (the default): the field is exactly as before.
  final bool dictation;

  /// Creates a comprehensive text form field with extensive customization.
  ///
  /// [label] is required. All other parameters have sensible defaults following
  /// Material Design guidelines and accessibility best practices.
  const AppTextFormField({
    super.key,
    this.controller,
    required this.label,
    this.labelFontSize,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.suffixIconConstraints,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.obscureText = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.readOnly = false,
    this.enabled = true,
    this.inputFormatters,
    this.autofillHints,
    this.focusNode,
    this.restingBorderWidth,
    this.contentPadding,
    this.fillColor,
    this.showBorder = true,
    this.borderRadius,
    this.focusedBorderColor,
    this.height,
    this.isSmall = false,
    this.errorText,
    this.onDebouncedChanged,
    this.debounceDuration = const Duration(milliseconds: 500),
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
    this.suffixText,
    this.helperText,
    this.buildCounter,
    this.labelPadding,
    this.labelColor,
    this.showErrorIcon = false,
    this.enableIMEPersonalizedLearning = true,
    this.textDirection,
    this.prefixText,
    this.counterText,
    this.helperMaxLines,
    this.semanticsLabel,
    this.fitContent = false,
    this.dictation = false,
  }) : assert(
         !dictation ||
             controller == null ||
             controller is DictationTextEditingController,
         'dictation needs a DictationTextEditingController',
       ),
       assert(!dictation || !obscureText, 'never dictate into a secret');

  @override
  State<AppTextFormField> createState() => _AppTextFormFieldState();
}

/// ScreenUtil's `.sp`/`.h`/`.w` extensions throw a LateInitializationError
/// when ScreenUtil hasn't been initialised. That's fine for screens built
/// under ScreenUtilInit, but this widget is shared — it gets rendered by
/// widget tests and by callers that never set ScreenUtil up (chat's
/// composer is one). Falling back to the unscaled value keeps the field
/// rendering instead of taking the whole subtree down.
extension _SafeScale on num {
  double get safeSp {
    try {
      return sp;
    } catch (_) {
      return toDouble();
    }
  }

  double get safeH {
    try {
      return h;
    } catch (_) {
      return toDouble();
    }
  }

  double get safeW {
    try {
      return w;
    } catch (_) {
      return toDouble();
    }
  }

  double get safeR {
    try {
      return r;
    } catch (_) {
      return toDouble();
    }
  }
}

class _AppTextFormFieldState extends State<AppTextFormField> {
  late TextEditingController _controller;
  bool _ownsController = false;

  // Internal node created only when no external focusNode is provided.
  FocusNode? _ownedFocusNode;
  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  Debouncer<String>? _debouncer;
  StreamSubscription<String>? _debouncerSub;
  bool _hasChanged = false;

  // Dictation (only with `dictation: true`): the controller it is wired to,
  // and the field's own scroll, so words past the edge stay in view.
  DictationTextEditingController? _wired;
  ScrollController? _dictationScroll;

  DictationTextEditingController? get _dictationController {
    final c = _controller;
    return widget.dictation && c is DictationTextEditingController ? c : null;
  }

  void _wireDictation() {
    final c = _dictationController;
    if (identical(c, _wired)) {
      c?.dictationFocusNode = _effectiveFocusNode;
      _passLimits(c);
      return;
    }
    _unwireDictation();
    if (c == null) return;
    _wired = c;
    c.dictationFocusNode = _effectiveFocusNode;
    c.onDictationCommitted = _handleChanged;
    c.addListener(_keepWordsInView);
    _passLimits(c);
  }

  // Dictated words keep to the field's maxLength and formatters.
  void _passLimits(DictationTextEditingController? c) {
    if (c == null) return;
    c.fieldMaxLength = widget.maxLength;
    c.inputFormatters = widget.inputFormatters;
  }

  void _unwireDictation() {
    final c = _wired;
    _wired = null;
    if (c == null) return;
    c.removeListener(_keepWordsInView);
    if (c.onDictationCommitted == _handleChanged) c.onDictationCommitted = null;
    if (c.dictationFocusNode == _effectiveFocusNode) c.dictationFocusNode = null;
    c.fieldMaxLength = null;
    c.inputFormatters = null;
  }

  // The caret sits before the words being heard, so the field wouldn't
  // scroll to them by itself: follow them while they grow at the end.
  void _keepWordsInView() {
    final c = _wired;
    final s = _dictationScroll;
    if (c == null || s == null) return;
    followDictatedWords(context, c, s);
  }

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ??
        (widget.dictation
            ? DictationTextEditingController()
            : TextEditingController());
    if (widget.dictation) {
      _dictationScroll = ScrollController();
      _wireDictation();
    }

    if (widget.debounceDuration != null && widget.onDebouncedChanged != null) {
      _debouncer = Debouncer<String>(
        widget.debounceDuration!,
        initialValue: _controller.text,
      );
      _debouncerSub = _debouncer!.values.listen((value) {
        if (mounted) widget.onDebouncedChanged?.call(value);
        _hasChanged = false;
      });
    }

    _effectiveFocusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(AppTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      if (widget.dictation || oldWidget.dictation) _unwireDictation();
      if (_ownsController) _controller.dispose();
      _ownsController = widget.controller == null;
      _controller =
          widget.controller ??
          (widget.dictation
              ? DictationTextEditingController()
              : TextEditingController());
      _hasChanged = false;
    }

    // Re-wire the focus listener if the effective node changed.
    final oldNode = oldWidget.focusNode ?? _ownedFocusNode;
    final newNode = _effectiveFocusNode;
    if (oldNode != newNode) {
      oldNode?.removeListener(_onFocusChange);
      newNode.addListener(_onFocusChange);
    }

    if (widget.dictation || oldWidget.dictation) {
      if (widget.dictation) _dictationScroll ??= ScrollController();
      _wireDictation();
    }
  }

  @override
  void dispose() {
    _unwireDictation();
    _dictationScroll?.dispose();
    _effectiveFocusNode.removeListener(_onFocusChange);
    _ownedFocusNode?.dispose();
    _debouncerSub?.cancel();
    _debouncer?.cancel();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    // Leaving the field keeps the words heard so far, before any save on
    // focus loss reads the text.
    if (!_effectiveFocusNode.hasFocus) _dictationController?.keepDictatedWords();
    if (!_effectiveFocusNode.hasFocus &&
        _hasChanged &&
        widget.onDebouncedChanged != null) {
      widget.onDebouncedChanged!(_controller.text);
      _hasChanged = false;
    }
  }

  void _handleChanged(String value) {
    _hasChanged = true;
    widget.onChanged?.call(value);
    _debouncer?.value = value;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final errorText =
        widget.errorText?.isNotEmpty == true ? widget.errorText : null;

    return Padding(
      // Same rule as the label row below: nothing to space away from when
      // there's no label, so no top padding either.
      padding: EdgeInsets.only(
        top: widget.label.isNotEmpty ? Spacing.sm.safeH : 0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // An empty label is a real call pattern (borderless/minimal
          // fields like ChatTextField) — skip reserving a blank Text row
          // and its Gap for those, rather than showing invisible spacing.
          if (widget.label.isNotEmpty) ...[
            Padding(
              padding: widget.labelPadding ?? EdgeInsets.zero,
              child: _buildLabel(
                Text(
                  widget.label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: widget.labelColor ?? colorScheme.onSurface,
                    fontSize:
                        widget.labelFontSize ??
                        (widget.isSmall ? 12.safeSp : 14.safeSp),
                  ),
                ),
              ),
            ),
            Gap(Spacing.xs.safeH),
          ],

          _buildDictationAware(theme, colorScheme, isDark, errorText),
        ],
      ),
    );
  }

  // With a semanticsLabel the name is the field's own; the line above it is
  // only seen, and a tap on it focuses the field.
  Widget _buildLabel(Widget label) =>
      widget.semanticsLabel == null
          ? label
          : ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.enabled ? _effectiveFocusNode.requestFocus : null,
              child: label,
            ),
          );

  // Always wrapped in a SizedBox, even when _calculateHeight() returns null
  // (multi-line). A bare multi-line TextFormField exposes its own internal
  // Scrollable to the widget tree, which breaks any test or caller relying
  // on there being a single scrollable on the screen — the SizedBox keeps
  // that contained. Multi-line height is still content-driven, because a
  // null height imposes no constraint.
  // Dictation off, or no ProviderScope above: exactly the plain field. On:
  // the field follows the flag and its controller (words painted, the hint
  // stepping aside, the mic's state).
  Widget _buildDictationAware(
    ThemeData theme,
    ColorScheme colorScheme,
    bool isDark,
    String? errorText,
  ) {
    final mic = _dictationController;
    if (mic == null ||
        context
                .getElementForInheritedWidgetOfExactType<
                  UncontrolledProviderScope
                >() ==
            null) {
      return _buildField(theme, colorScheme, isDark, errorText);
    }
    return Consumer(
      builder: (context, ref, _) {
        final shown = ref.watch(dictationMicShownProvider);
        // The flag's first read: keep the mic's place, so it fades in
        // without moving the text.
        final pending = !shown && ref.watch(dictationMicPendingProvider);
        return ListenableBuilder(
          listenable: mic,
          builder:
              (context, _) => _buildField(
                theme,
                colorScheme,
                isDark,
                errorText,
                mic: shown ? mic : null,
                reserveMic: pending,
              ),
        );
      },
    );
  }

  /// The mic (or, while the flag is first read, its empty place); it fades
  /// in within the same 48dp.
  Widget _micSuffix(DictationTextEditingController? mic) {
    final button = DictationFieldMic(
      target: mic,
      enabled: widget.enabled && !widget.readOnly,
    );
    final other = widget.suffixIcon;
    if (other == null) return button;
    return Row(mainAxisSize: MainAxisSize.min, children: [button, other]);
  }

  // The mic is 48dp: a compact single-line field grows to hold it.
  double? _dictationHeight() {
    final h = _calculateHeight();
    if (h == null || h >= kMinInteractiveDimension) return h;
    return kMinInteractiveDimension;
  }

  Widget _buildField(
    ThemeData theme,
    ColorScheme colorScheme,
    bool isDark,
    String? errorText, {
    DictationTextEditingController? mic,
    bool reserveMic = false,
  }) {
    final field = TextFormField(
      controller: _controller,
      focusNode: _effectiveFocusNode,
      autofocus: widget.autofocus,
      textCapitalization: widget.textCapitalization,
      buildCounter: widget.buildCounter,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      obscureText: widget.obscureText,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      enableIMEPersonalizedLearning: widget.enableIMEPersonalizedLearning,
      textDirection: widget.textDirection,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      validator: widget.validator,
      onChanged: _handleChanged,
      onFieldSubmitted:
          mic == null
              ? widget.onFieldSubmitted
              : (_) {
                mic.keepDictatedWords(DictationStopReason.submitted);
                widget.onFieldSubmitted?.call(mic.text);
              },
      onTap:
          mic == null
              ? widget.onTap
              : () {
                mic.onTapInsideWhileDictating();
                widget.onTap?.call();
              },
      // Any touch elsewhere keeps the words, before a button reads the text.
      onTapOutside:
          mic != null && mic.isDictating
              ? mic.onTapOutsideWhileDictating
              : null,
      // The caret sits before words still being heard: hidden until they land.
      showCursor: mic != null && mic.dictationPreview.isNotEmpty ? false : null,
      // The same controller whether or not the mic shows (no scroll reset
      // when it appears).
      scrollController: widget.dictation ? _dictationScroll : null,
      readOnly: widget.readOnly,
      enabled: widget.enabled,
      inputFormatters: widget.inputFormatters,
      autofillHints: widget.autofillHints,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurface,
        fontSize: 14.safeSp,
      ),
      decoration: InputDecoration(
        hintText:
            mic == null
                ? widget.hintText
                : mic.hintWhileDictating(widget.hintText),
        hintTextDirection: widget.textDirection,
        prefixText: widget.prefixText,
        counterText: widget.counterText,
        helperMaxLines: widget.helperMaxLines,
        alignLabelWithHint: true,
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface.withValues(alpha: 0.4),
          fontSize: 12.safeSp,
        ),
        prefixIcon:
            widget.prefixIcon != null
                ? Icon(
                  widget.prefixIcon,
                  size: IconSizes.sm.safeH + 5,
                  color: colorScheme.onSurface.withValues(alpha: 0.5),
                )
                : null,
        suffixIcon:
            mic != null || reserveMic ? _micSuffix(mic) : widget.suffixIcon,
        suffixIconConstraints: widget.suffixIconConstraints,
        suffixText: widget.suffixText,
        helperText: widget.helperText,
        helperStyle: theme.textTheme.bodySmall?.copyWith(fontSize: 12.safeSp),
        filled: true,
        fillColor:
            widget.fillColor ??
            (isDark
                ? colorScheme.surface.withValues(
                  alpha: FormTokens.darkFieldFillOpacity,
                )
                : colorScheme.surface),
        contentPadding:
            widget.contentPadding ??
            EdgeInsets.symmetric(
              horizontal: Spacing.md.safeW,
              vertical: Spacing.sm.safeH,
            ),
        border: _buildBorder(colorScheme),
        // With the icon the message is drawn here instead of as errorText
        // (InputDecoration takes one or the other).
        errorText: widget.showErrorIcon ? null : errorText,
        error:
            widget.showErrorIcon && errorText != null
                ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: IconSizes.sm,
                      color: colorScheme.error,
                    ),
                    Gap(Spacing.xs.safeW),
                    Flexible(
                      child: Text(
                        errorText,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.error,
                          fontSize: 12.safeSp,
                        ),
                      ),
                    ),
                  ],
                )
                : null,
        enabledBorder: _buildBorder(colorScheme),
        focusedBorder: _buildBorder(colorScheme, isFocused: true),
        errorBorder: _buildBorder(colorScheme, isError: errorText != null),
        focusedErrorBorder: _buildBorder(
          colorScheme,
          isError: errorText != null,
          isFocused: true,
        ),
        disabledBorder: _buildBorder(colorScheme, isDisabled: true),
        errorStyle:
            errorText == null
                ? null
                : theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.error,
                  fontSize: 12.safeSp,
                ),
        errorMaxLines: 2,
        isDense: true,
        counterStyle: theme.textTheme.bodySmall?.copyWith(fontSize: 12.safeSp),
      ),
    );

    final named =
        widget.semanticsLabel == null
            ? field
            : Semantics(label: widget.semanticsLabel, child: field);
    if (widget.fitContent) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: named,
      );
    }
    return SizedBox(
      height:
          mic != null || reserveMic ? _dictationHeight() : _calculateHeight(),
      child: named,
    );
  }

  double? _calculateHeight() {
    if (widget.height != null) return widget.height;
    if (widget.errorText?.isNotEmpty == true) return null;
    if (widget.maxLines == 1) {
      return widget.isSmall
          ? FormTokens.compactFieldHeight.safeH
          : FormTokens.defaultFieldHeight.safeH;
    }
    return null;
  }

  InputBorder _buildBorder(
    ColorScheme colorScheme, {
    bool isFocused = false,
    bool isError = false,
    bool isDisabled = false,
  }) {
    if (!widget.showBorder) return InputBorder.none;

    final borderColor =
        isError
            ? colorScheme.error
            : isFocused
            ? (widget.focusedBorderColor ?? colorScheme.primary)
            : colorScheme.outline.withValues(
              alpha: FormTokens.fieldBorderOpacity,
            );

    final borderWidth =
        isFocused
            ? FormTokens.focusedFieldBorderWidth
            : widget.restingBorderWidth ?? FormTokens.defaultFieldBorderWidth;

    return OutlineInputBorder(
      borderRadius: widget.borderRadius ?? BorderRadius.circular(20.safeR),
      borderSide: BorderSide(
        color:
            isDisabled
                ? colorScheme.outline.withValues(
                  alpha: FormTokens.disabledFieldBorderOpacity,
                )
                : borderColor,
        width: borderWidth,
      ),
    );
  }
}
