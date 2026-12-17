// A dark page with a green glow at its foot and a white sheet that slides
// up over it (owner 2026-12-08, Our time together; shared 2026-12-16 with
// the quiz results). The dark part stays where it is and draws back
// (fading, a little smaller) as the sheet comes up, until the sheet meets
// the bar. The sheet is at least that tall, so the dark part can always go
// all the way.
import 'package:attune/app/theme/design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

/// The dark palette's colours (kept for callers); see [GlowPalette].
abstract final class GlowSheetColors {
  static const Color ink = Color(0xFF0B0C0B);
  static const Color inkLow = Color(0xFF151715);
  static const Color glow = Color(0xFF2B5A1E);
  static const Color sheet = Colors.white;

  /// The sheet in [theme] (owner 2026-12-17: it follows the app's theme):
  /// white in light mode, the theme's surface in dark mode.
  static Color sheetIn(ThemeData? theme) =>
      theme != null && theme.brightness == Brightness.dark
          ? theme.colorScheme.surface
          : sheet;
}

/// The glow pages' palette (Our time together, the quiz results, the quiz
/// analysing screen): the dark page and its green glow, in light and dark
/// mode alike (owner 2026-12-17: a light page was tried and reverted).
@immutable
class GlowPalette {
  const GlowPalette._({
    required this.dark,
    required this.ink,
    required this.inkLow,
    required this.glow,
    required this.text,
    required this.muted,
    required this.card,
    required this.cardHigh,
    required this.off,
    required this.pill,
    required this.accent,
  });

  final bool dark;

  /// The page, top to foot: the gradient behind everything on it.
  final Color ink;
  final Color inkLow;
  final Color glow;

  /// Text on the page, and the quieter grey.
  final Color text;
  final Color muted;

  /// A card on the page, and a raised part of one.
  final Color card;
  final Color cardHigh;

  /// What's not lit (a bar to come), and a pill's fill.
  final Color off;
  final Color pill;

  /// The green for text and icons.
  final Color accent;

  static const darkPalette = GlowPalette._(
    dark: true,
    ink: GlowSheetColors.ink,
    inkLow: GlowSheetColors.inkLow,
    glow: GlowSheetColors.glow,
    text: Colors.white,
    muted: Color(0xFF9A9A9A),
    card: Color(0xFF1C1F1C),
    cardHigh: Color(0xFF2E332E),
    off: Color(0xFF3A3A3A),
    pill: Color(0xFF262626),
    accent: Color(0xFF6CC94B),
  );

  /// The status bar's icons: light on the dark page.
  SystemUiOverlayStyle get overlay =>
      dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

  /// The app's [base] theme turned into the page's: the close button, the
  /// text and the cards read on the page. [surface] is a card's fill.
  ThemeData topTheme(ThemeData base, {Color? surface, Color? primary}) =>
      base.copyWith(
        brightness: dark ? Brightness.dark : Brightness.light,
        colorScheme: base.colorScheme.copyWith(
          brightness: dark ? Brightness.dark : Brightness.light,
          primary: primary ?? base.colorScheme.primary,
          surface: surface ?? card,
          surfaceContainerHighest: cardHigh,
          onSurface: text,
          onSurfaceVariant: muted,
          outline: text,
        ),
        textTheme: base.textTheme.apply(bodyColor: text, displayColor: text),
      );
}

class GlowSheetScroll extends StatefulWidget {
  const GlowSheetScroll({
    super.key,
    required this.header,
    required this.sheet,
    required this.bottom,
    this.scrollKey,
    this.glowKey,
    this.wrapHeader,
    this.sheetTheme,
  });

  /// Everything on the dark.
  final Widget header;

  /// The white sheet's rows; null: no sheet.
  final Widget? sheet;

  /// The phone's bottom inset.
  final double bottom;

  final Key? scrollKey;
  final Key? glowKey;

  /// Wraps the header with the page's scroll (Together: the heart grows
  /// with a pull at the top).
  final Widget Function(ScrollController scroll, Widget header)? wrapHeader;

  /// The app's own theme, for the sheet and what's on it (the page above
  /// sits in a dark theme of its own). Null: the sheet stays white.
  final ThemeData? sheetTheme;

  @override
  State<GlowSheetScroll> createState() => _GlowSheetScrollState();
}

class _GlowSheetScrollState extends State<GlowSheetScroll> {
  final _scroll = ScrollController();

  /// How far the page scrolls while the dark part draws back.
  static const double _drawBack = 360;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sheet = widget.sheet;
    final top = MediaQuery.paddingOf(context).top;
    final wrap = widget.wrapHeader;
    return LayoutBuilder(
      builder: (context, box) {
        // Fully up, the sheet's (raised) top meets the bar's foot.
        final sheetMin = box.maxHeight - top - GlowSheet.overlap;
        return Stack(
          children: [
            // Under the sheet, white to the foot of the page, so pulling
            // past the end never shows the dark page below it.
            if (sheet != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 400,
                child: ColoredBox(
                  color: GlowSheetColors.sheetIn(widget.sheetTheme),
                ),
              ),
            ListView(
              key: widget.scrollKey,
              controller: _scroll,
              // Elastic at the top on every phone.
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: EdgeInsets.zero,
              children: [
                AnimatedBuilder(
                  animation: _scroll,
                  child:
                      wrap == null
                          ? widget.header
                          : wrap(_scroll, widget.header),
                  builder: (context, header) {
                    final offset =
                        _scroll.hasClients && _scroll.offset > 0
                            ? _scroll.offset
                            : 0.0;
                    final p = (offset / _drawBack).clamp(0.0, 1.0);
                    const palette = GlowPalette.darkPalette;
                    // Held in place while the list moves under it, so the
                    // sheet comes up over it. Only what's on the dark fades
                    // and draws back; the dark and its green glow stay
                    // exactly as they are (owner 2026-12-08).
                    return Transform.translate(
                      offset: Offset(0, offset),
                      child: DecoratedBox(
                        key: widget.glowKey,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [palette.ink, palette.inkLow, palette.glow],
                            stops: const [0, 0.6, 1],
                          ),
                        ),
                        child: Opacity(
                          opacity: 1 - p,
                          child: Transform.scale(
                            scale: 1 - 0.08 * p,
                            alignment: Alignment.topCenter,
                            child: header,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                if (sheet != null)
                  GlowSheet(
                    bottom: widget.bottom,
                    minHeight: sheetMin,
                    theme: widget.sheetTheme,
                    child: sheet,
                  )
                else
                  SizedBox(height: widget.bottom + Spacing.xl),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// The white sheet: rounded top, a handle, then [child].
class GlowSheet extends StatelessWidget {
  const GlowSheet({
    super.key,
    required this.child,
    required this.bottom,
    this.minHeight = 0,
    this.theme,
  });

  /// How far the sheet comes up over the glow's foot.
  static const double overlap = 28;

  final Widget child;
  final double bottom;

  /// At least this tall: up to the bar, so the dark part can draw back
  /// all the way.
  final double minHeight;

  /// The app's own theme: the sheet's colour, and the theme [child] reads
  /// in. Null: white, in the surrounding theme.
  final ThemeData? theme;

  @override
  Widget build(BuildContext context) {
    final dark = theme?.brightness == Brightness.dark;
    final body = theme == null ? child : Theme(data: theme!, child: child);
    return Transform.translate(
      // Over the glow's foot.
      offset: const Offset(0, -overlap),
      child: Container(
        constraints: BoxConstraints(minHeight: minHeight),
        alignment: Alignment.topCenter,
        decoration: BoxDecoration(
          color: GlowSheetColors.sheetIn(theme),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: EdgeInsets.only(top: Spacing.md, bottom: bottom + Spacing.lg),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ContentWidth.form),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color:
                        dark
                            ? theme!.colorScheme.outlineVariant
                            : const Color(0xFFD9D9D9),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: Spacing.sm),
                body,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
