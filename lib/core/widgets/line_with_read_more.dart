import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart';

/// A line with "Read more" at its end, in the app's green, on the same line
/// (owner 2026-11-27). Shared by the Welcome path cards and the Dating card.
/// A screen reader hears the line, then "Read more" as a link, unless
/// [lineInLabel] says the card's own label already carries the line.
class LineWithReadMore extends StatefulWidget {
  const LineWithReadMore({
    super.key,
    required this.line,
    required this.onReadMore,
    this.color,
    this.textAlign,
    this.lineInLabel = false,
    this.ownLine = false,
    this.style,
    this.linkLabel,
    this.linkColor,
  });

  /// The link's words; "Read more" when null (owner 2026-12-16: the
  /// attachment note's "How your attachment result is used").
  final String? linkLabel;

  /// The link's colour; the app's green (primary) when null (owner
  /// 2026-12-17: inside an info note, the note's info blue).
  final Color? linkColor;

  /// The line's text style; bodyMedium when null (owner 2026-12-16: a
  /// sheet's smaller subtitle).
  final TextStyle? style;

  /// "Read more" on a line of its own under the line (owner 2026-12-15:
  /// the Dating card), not at the end of it.
  final bool ownLine;

  final String line;
  final VoidCallback onReadMore;

  /// The line's colour; onSurfaceVariant when null.
  final Color? color;
  final TextAlign? textAlign;

  /// True when the line is already in an outer label, so a screen reader
  /// hears only "Read more" here.
  final bool lineInLabel;

  @override
  State<LineWithReadMore> createState() => _LineWithReadMoreState();
}

class _LineWithReadMoreState extends State<LineWithReadMore> {
  late final TapGestureRecognizer _tap =
      TapGestureRecognizer()..onTap = () => widget.onReadMore();

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // English when no translations are loaded (a sheet in a test host).
    final readMore = widget.linkLabel ??
        AppLocalizations.of(context)?.flow_readMore ??
        'Read more';
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final text = Text.rich(
      TextSpan(
        text: '${widget.line}${widget.ownLine ? '\n' : ' '}',
        style: (widget.style ?? theme.textTheme.bodyMedium)?.copyWith(
          color: widget.color ?? colorScheme.onSurfaceVariant,
        ),
        children: [
          TextSpan(
            text: readMore,
            recognizer: _tap,
            style: TextStyle(
              color: widget.linkColor ?? colorScheme.primary,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: widget.linkColor ?? colorScheme.primary,
            ),
          ),
        ],
      ),
      textAlign: widget.textAlign,
    );
    if (widget.lineInLabel) {
      return Semantics(
        button: true,
        label: readMore,
        onTap: widget.onReadMore,
        excludeSemantics: true,
        child: text,
      );
    }
    // Alone, the tappable span is its own "Read more" link for a screen
    // reader, after the line.
    return text;
  }
}
