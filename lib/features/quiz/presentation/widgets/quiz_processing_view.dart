import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/animated_circle.dart';
import 'package:attune/core/widgets/glow_sheet_scroll.dart';

/// "Analysing your answers..." while a quiz's result is saved: the one view
/// for every quiz (owner 2026-11-30). Owner 2026-12-17: on the result
/// page's dark green glow (in both modes), with the shape that morphs
/// between a circle and a box
/// ([AnimatedCircle], still with reduce motion), so the result fades in on
/// the same backdrop.
class QuizProcessingView extends StatelessWidget {
  const QuizProcessingView({
    super.key,
    required this.caption,
    required this.semanticsLabel,
  });

  /// "Understanding how you communicate".
  final String caption;

  /// What a screen reader hears ("Saving your conflict style result").
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    const palette = GlowPalette.darkPalette;
    final textTheme = Theme.of(context).textTheme;
    return AnnotatedRegion(
      value: palette.overlay,
      child: Scaffold(
        backgroundColor: palette.ink,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [palette.ink, palette.inkLow, palette.glow],
              stops: const [0, 0.6, 1],
            ),
          ),
          child: SizedBox.expand(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: Spacing.xl.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 64.r,
                      child: Center(
                        child: AnimatedCircle(
                          size: 64,
                          stroke: 3,
                          animateSize: true,
                          animateShape: true,
                          firstColor: palette.text.withValues(alpha: 0.9),
                          secondColor: palette.text.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    Gap(Spacing.xl.h),
                    Semantics(
                      label: semanticsLabel,
                      child: Text(
                        AppLocalizations.of(context)!.quiz_analysing,
                        textAlign: TextAlign.center,
                        style: textTheme.titleMedium?.copyWith(
                          color: palette.text,
                        ),
                      ),
                    ),
                    Gap(Spacing.sm.h),
                    Text(
                      caption,
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
