import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';

/// A sheet of paper a [GameAnswerField] is written on: its inks, and the
/// writing whose lines sit on the sheet's rules.
class GameAnswerPaper {
  const GameAnswerPaper({
    required this.ink,
    required this.mutedInk,
    required this.style,
    required this.strutStyle,
  });

  /// The pen: the words and the cursor.
  final Color ink;

  /// The hint.
  final Color mutedInk;

  final TextStyle style;

  /// One rule a line, whatever is written on it.
  final StrutStyle strutStyle;
}

/// A field for a written answer: white words on the games' dark panel,
/// whatever the app's theme is doing.
///
/// The panel is a box of its own around the field rather than the field's
/// fill, so what the words are read against is one thing a test can find.
/// Its edge is the focus ring. [focusNode], when given, is the caller's
/// and the caller disposes it; otherwise the field keeps its own and
/// disposes that. [maxLength] has no default: each game sets its own limit,
/// and the counter under the field counts to it.
///
/// [paper], when given, writes the field on a sheet of paper instead (Truth
/// or Dare's letter): no panel, the sheet's own inks, every line one rule
/// high, and as many lines as are written. The sheet draws the counter.
class GameAnswerField extends StatefulWidget {
  const GameAnswerField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.maxLength,
    this.readOnly = false,
    this.focusNode,
    this.paper,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final bool readOnly;
  final int maxLength;
  final FocusNode? focusNode;

  /// The sheet the field is written on; null for the games' dark panel.
  final GameAnswerPaper? paper;

  @override
  State<GameAnswerField> createState() => _GameAnswerFieldState();
}

class _GameAnswerFieldState extends State<GameAnswerField> {
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(GameAnswerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_onFocus);
      _focus.addListener(_onFocus);
    }
  }

  void _onFocus() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final paper = widget.paper;
    final ink = paper?.ink ?? GameTheme.onGround;
    final mutedInk = paper?.mutedInk ?? GameTheme.mutedOnGround;
    final style =
        paper?.style.copyWith(color: ink) ??
        textTheme.bodyLarge?.copyWith(color: ink, height: 1.35);
    final hintStyle =
        paper?.style.copyWith(color: mutedInk) ??
        textTheme.bodyLarge?.copyWith(color: mutedInk, height: 1.35);

    // The cursor, selection and handles in the field's own ink: left alone
    // they follow the app's theme, green in a light app.
    final field = DefaultSelectionStyle(
      cursorColor: ink,
      selectionColor: ink.withValues(alpha: paper == null ? 0.32 : 0.2),
      child: TextSelectionTheme(
        data: TextSelectionThemeData(
          cursorColor: ink,
          selectionColor: ink.withValues(alpha: paper == null ? 0.32 : 0.2),
          selectionHandleColor: ink,
        ),
        child: TextField(
          controller: widget.controller,
          focusNode: _focus,
          readOnly: widget.readOnly,
          // On paper the sheet grows with the writing.
          maxLines: paper == null ? 5 : null,
          minLines: 3,
          maxLength: widget.maxLength,
          textCapitalization: TextCapitalization.sentences,
          cursorColor: ink,
          style: style,
          strutStyle: paper?.strutStyle,
          onChanged: widget.onChanged,
          // The sheet counts on a rule of its own.
          buildCounter:
              paper == null
                  ? null
                  : (
                    context, {
                    required currentLength,
                    required isFocused,
                    required maxLength,
                  }) => null,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintMaxLines: 3,
            hintStyle: hintStyle,
            counterStyle: textTheme.bodySmall?.copyWith(color: mutedInk),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    );

    // On paper there is no edge at all (owner 2026-12-13): the cursor
    // shows where the writing goes.
    if (paper != null) return field;

    // The focus ring is the panel's own edge: white when the field has the
    // focus, the hairline when not. Two wide either way, so the words do
    // not move when it changes.
    return Container(
      padding: const EdgeInsets.fromLTRB(17, 13, 17, 5),
      decoration: BoxDecoration(
        color: GameTheme.raised,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _focus.hasFocus ? GameTheme.onGround : GameTheme.hairline,
          width: 2,
        ),
      ),
      child: field,
    );
  }
}
