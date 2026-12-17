// lib/features/quiz/presentation/widgets/quiz_result_reveal.dart
//
// Owner 2026-12-16: every quiz ends on "your card". Right after finishing,
// the deck the questions came on folds into one card, the card turns over
// to show the result, and a soft petal bloom marks finishing once (petals,
// not confetti: it marks finishing, never the result itself). Opened again
// later, or with reduce motion, the card is simply face up.
import 'dart:math' as math;

import 'package:attune/core/ui/motion/petal_bloom.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/core/utils/exports/export_screens.dart';

/// Finishing a quiz opens its result with these query parameters, so the
/// card is revealed; every other way in opens it face up.
const quizRevealParams = {'reveal': '1'};

/// Whether this result route was opened by finishing the quiz.
bool quizRevealOf(GoRouterState state) =>
    state.uri.queryParameters['reveal'] == '1';

class QuizResultReveal extends StatefulWidget {
  const QuizResultReveal({
    super.key,
    required this.icon,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.reveal = false,
    this.onRevealed,
  });

  /// The quiz's own icon, on the card's back.
  final IconData icon;

  /// What the card is, above the result ("Your attachment style").
  final String eyebrow;

  /// The result itself.
  final String title;

  final String? subtitle;

  /// True only right after finishing the quiz: fold, flip, petals.
  final bool reveal;

  /// Called once the card is face up (at once when there is no reveal).
  final VoidCallback? onRevealed;

  @override
  State<QuizResultReveal> createState() => _QuizResultRevealState();
}

class _QuizResultRevealState extends State<QuizResultReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _started = false;
  bool _faceUp = false;
  bool _bloom = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!widget.reveal || reduceMotionOf(context)) {
      _faceUp = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onRevealed?.call();
      });
      return;
    }
    _c.forward().whenComplete(() {
      if (!mounted) return;
      setState(() {
        _faceUp = true;
        _bloom = true;
      });
      widget.onRevealed?.call();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_faceUp) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          _card(context, face: true),
          if (_bloom)
            const Positioned.fill(
              child: IgnorePointer(child: PetalBloom(origin: Offset(0.5, 0.4))),
            ),
        ],
      );
    }
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final fold = Curves.easeInOutCubic.transform(
          (_c.value / 0.4).clamp(0.0, 1.0),
        );
        final flip = Curves.easeInOutCubic.transform(
          ((_c.value - 0.4) / 0.6).clamp(0.0, 1.0),
        );
        final angle = flip * math.pi;
        final showFace = angle > math.pi / 2;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final slot in const [2, 1])
              if (fold < 1) _peek(context, slot, fold),
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(showFace ? angle - math.pi : angle),
              child: _card(context, face: showFace),
            ),
          ],
        );
      },
    );
  }

  /// A card of the deck behind, sliding in under the front card as [fold]
  /// goes from 0 to 1. Same tones as the question deck's back cards.
  Widget _peek(BuildContext context, int slot, double fold) {
    final scheme = Theme.of(context).colorScheme;
    final rise = 9.0 * slot * (1 - fold);
    final inset = 12.0 * slot * (1 - fold);
    return Positioned(
      top: -rise,
      bottom: rise,
      left: inset,
      right: inset,
      child: Opacity(
        opacity: 1 - fold,
        child: DecoratedBox(
          key: ValueKey('reveal-peek-$slot'),
          decoration: BoxDecoration(
            color: Color.lerp(
              scheme.surface,
              scheme.surfaceContainerHighest,
              0.22 * slot,
            ),
            borderRadius: BorderRadiusTokens.lgAll,
            border: Border.all(
              color: scheme.outline.withValues(alpha: 0.10),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, {required bool face}) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // Centred (owner 2026-12-16).
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(widget.icon, size: 28, color: scheme.primary),
        Gap(Spacing.md.h),
        Text(
          widget.eyebrow,
          textAlign: TextAlign.center,
          style: text.titleSmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        Gap(Spacing.xs.h),
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: text.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.primary,
          ),
        ),
        if (widget.subtitle != null) ...[
          Gap(Spacing.sm.h),
          Text(
            widget.subtitle!,
            textAlign: TextAlign.center,
            style: text.bodyLarge,
          ),
        ],
      ],
    );
    return CardInkWell(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.all(Spacing.lg.w),
      child: SizedBox(
        width: double.infinity,
        child: Stack(
          children: [
            // The face is always laid out, so the card keeps its size
            // through the turn; screen readers hear it only face up.
            Visibility(
              visible: face,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: face
                  ? Semantics(
                      key: const ValueKey('reveal-face'),
                      container: true,
                      label: [
                        widget.eyebrow,
                        widget.title,
                        if (widget.subtitle != null) widget.subtitle!,
                      ].join('. '),
                      excludeSemantics: true,
                      child: content,
                    )
                  : content,
            ),
            if (!face)
              Positioned.fill(
                child: ExcludeSemantics(
                  child: Center(
                    key: const ValueKey('reveal-back'),
                    child: Icon(
                      widget.icon,
                      size: 56,
                      color: scheme.primary.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
