import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/core/utils/exports/export_screens.dart';

/// "Analysing your answers..." while a quiz's result is saved: the one view
/// for every quiz (owner 2026-11-30). Still with reduce motion.
class QuizProcessingView extends StatefulWidget {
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
  State<QuizProcessingView> createState() => _QuizProcessingViewState();
}

class _QuizProcessingViewState extends State<QuizProcessingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    duration: const Duration(milliseconds: 1500),
    vsync: this,
    value: 0.5,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _pulse
        ..stop()
        ..value = 0.5;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    Widget circle(double size, Color color, [Widget? child]) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: child,
    );
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _pulse,
              builder:
                  (context, child) => Transform.scale(
                    scale: 0.8 + _pulse.value * 0.4,
                    child: child,
                  ),
              child: circle(
                80,
                colorScheme.primary.withValues(alpha: 0.2),
                circle(40, colorScheme.primary),
              ),
            ),
            Gap(Spacing.xl.h),
            Semantics(
              label: widget.semanticsLabel,
              child: Text(
                AppLocalizations.of(context)!.quiz_analysing,
                style: textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            Gap(Spacing.sm.h),
            Text(
              widget.caption,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
