// lib/features/quiz/presentation/widgets/quiz_result_page.dart
//
// Owner 2026-12-16: the quiz results take after Our time together (not the
// same page, a close cousin): your card and the spectrum, as a strip of
// bars, on the dark with the green glow; what it means and the buttons on
// the white sheet that slides up over it.
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/glow_sheet_scroll.dart';

/// The green of the page: the main bar, the result's name.
const Color quizGreen = Color(0xFF6CC94B);

class QuizResultPage extends StatelessWidget {
  const QuizResultPage({
    super.key,
    required this.onClose,
    required this.header,
    required this.sheet,
    this.title,
  });

  final VoidCallback onClose;

  /// On the dark: the card, then the strip.
  final List<Widget> header;

  /// On the white sheet.
  final Widget sheet;

  /// The bar's title, if any.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final light = Theme.of(context);
    final media = MediaQuery.of(context);
    // The dark page and its green glow, in both modes.
    const palette = GlowPalette.darkPalette;
    return Theme(
      data: palette.topTheme(light, primary: palette.accent),
      child: Scaffold(
        backgroundColor: palette.ink,
        extendBodyBehindAppBar: true,
        appBar: CircleAppBar(
          title: title == null ? null : Text(title!),
          centerTitle: true,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          systemOverlayStyle: palette.overlay,
          leading: CircleCloseButton(onPressed: onClose),
        ),
        body: GlowSheetScroll(
          scrollKey: const ValueKey('quiz-result-scroll'),
          bottom: media.padding.bottom,
          header: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: ContentWidth.form),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  Spacing.lg.w,
                  media.padding.top + kToolbarHeight + Spacing.md.h,
                  Spacing.lg.w,
                  Spacing.xl.h + GlowSheet.overlap,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: header,
                ),
              ),
            ),
          ),
          // The sheet and what's on it read in the app's own theme, light
          // or dark (owner 2026-12-17).
          sheetTheme: light,
          sheet: Padding(
            padding: EdgeInsets.fromLTRB(
              Spacing.lg.w,
              Spacing.md.h,
              Spacing.lg.w,
              0,
            ),
            child: sheet,
          ),
        ),
      ),
    );
  }
}

/// One style on the strip.
class QuizSpectrumItem {
  const QuizSpectrumItem({
    required this.label,
    required this.value,
    this.main = false,
    this.valueLabel,
  });

  final String label;

  /// 0–100: how tall the bar stands.
  final int value;

  /// The main result: the green bar.
  final bool main;

  /// What shows over the bar; the share ("80%") when null.
  final String? valueLabel;
}

/// The spectrum as a strip of bars on the dark, after the days strip of
/// Our time together: a bar per style, standing as tall as its share, the
/// main one green and the rest grey, growing as the card lands.
class QuizSpectrumStrip extends StatelessWidget {
  const QuizSpectrumStrip({
    super.key,
    required this.items,
    required this.animation,
  });

  final List<QuizSpectrumItem> items;
  final Animation<double> animation;

  static const double _tall = 160;
  static const double _stub = 6;

  /// Every label takes two lines' room, so a two-line label never lifts its
  /// bar off the shared baseline (owner 2026-12-17). One long word shrinks
  /// to fit rather than breaking mid-word ("Collaborati / ng").
  static Widget _label(String label, TextStyle? style) {
    final line = Text(
      label,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        // The room: two invisible lines in the same style and text scale.
        Opacity(opacity: 0, child: Text('\n', maxLines: 2, style: style)), // i18n-ignore: a blank line, no words
        if (label.contains(' '))
          line
        else
          FittedBox(fit: BoxFit.scaleDown, child: line),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const palette = GlowPalette.darkPalette;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        // One after another, left to right (owner 2026-12-16): each bar
        // has its own stretch of the reveal, the next starting as the one
        // before is well on its way.
        const span = 0.4;
        final step = items.length < 2 ? 0.0 : (1 - span) / (items.length - 1);
        double growOf(int i) => Curves.easeOutCubic.transform(
          ((animation.value - i * step) / span).clamp(0.0, 1.0),
        );
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, item) in items.indexed) ...[
              if (i > 0) SizedBox(width: Spacing.sm.w),
              Expanded(
                child: Semantics(
                  container: true,
                  label: AppLocalizations.of(context)!.quiz_spectrumItemSemantics(
                    item.label,
                    item.valueLabel ?? '${item.value}%',
                  ),
                  excludeSemantics: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // The share counts up with its bar.
                      Text(
                        item.valueLabel ??
                            '${(item.value * growOf(i)).round()}%',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelLarge?.copyWith(
                          color: item.main ? palette.accent : palette.muted,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      SizedBox(height: Spacing.xs.h),
                      DecoratedBox(
                        key: ValueKey('spectrum-bar-${item.label}'),
                        decoration: BoxDecoration(
                          color: item.main ? quizGreen : palette.off,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          height:
                              _stub +
                              (_tall - _stub) *
                                  (item.value.clamp(0, 100) / 100) *
                                  growOf(i),
                        ),
                      ),
                      SizedBox(height: Spacing.sm.h),
                      _label(
                        item.label,
                        text.bodySmall?.copyWith(
                          color: item.main ? palette.text : palette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
