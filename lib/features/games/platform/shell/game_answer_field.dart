import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';

/// A field for a written answer: white words on the games' dark panel,
/// whatever the app's theme is doing.
///
/// The panel is a box of its own around the field rather than the field's
/// fill, so what the words are read against is one thing a test can find.
/// Its edge is the focus ring. [focusNode], when given, is the caller's
/// and the caller disposes it; otherwise the field keeps its own and
/// disposes that. [maxLength] has no default: each game sets its own limit,
/// and the counter under the field counts to it.
class GameAnswerField extends StatefulWidget {
  const GameAnswerField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.maxLength,
    this.readOnly = false,
    this.focusNode,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final bool readOnly;
  final int maxLength;
  final FocusNode? focusNode;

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
      // The cursor, selection and handles in the game's white: left alone
      // they follow the app's theme, green in a light app.
      child: DefaultSelectionStyle(
        cursorColor: GameTheme.onGround,
        selectionColor: GameTheme.onGround.withValues(alpha: 0.32),
        child: TextSelectionTheme(
          data: TextSelectionThemeData(
            cursorColor: GameTheme.onGround,
            selectionColor: GameTheme.onGround.withValues(alpha: 0.32),
            selectionHandleColor: GameTheme.onGround,
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            readOnly: widget.readOnly,
            maxLines: 5,
            minLines: 3,
            maxLength: widget.maxLength,
            textCapitalization: TextCapitalization.sentences,
            cursorColor: GameTheme.onGround,
            style: textTheme.bodyLarge?.copyWith(
              color: GameTheme.onGround,
              height: 1.35,
            ),
            onChanged: widget.onChanged,
            decoration: InputDecoration(
              hintText: widget.hint,
              hintMaxLines: 3,
              hintStyle: textTheme.bodyLarge?.copyWith(
                color: GameTheme.mutedOnGround,
                height: 1.35,
              ),
              counterStyle: textTheme.bodySmall?.copyWith(
                color: GameTheme.mutedOnGround,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ),
    );
  }
}
