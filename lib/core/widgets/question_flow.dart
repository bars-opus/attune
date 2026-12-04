import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/core/ui/text/allow_large_text.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:attune/core/widgets/dismiss_keyboard_on_tap.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_progress.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_text_field.dart'
    show FlowErrorLine;
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_typed_text.dart';
import 'package:flutter/material.dart';

/// One question to a page, as onboarding goes (owner 2026-12-01): a bar and
/// a count that fill as the person goes, back and close at the top, the
/// pages turned only by the button at the bottom. The survey's, shared
/// (owner 2026-12-02: the private check-in asks the same way). The screen
/// keeps its own answers and decides which page comes next; this draws it.
class QuestionFlowFrame extends StatelessWidget {
  const QuestionFlowFrame({
    super.key,
    required this.step,
    required this.total,
    required this.onBack,
    required this.onClose,
    required this.closeTooltip,
    required this.controller,
    required this.pageCount,
    required this.pageBuilder,
    required this.buttonLabel,
    required this.onButton,
    this.busy = false,
    this.error,
  });

  /// 1-based: the page on screen.
  final int step;
  final int total;
  final VoidCallback onBack;
  final VoidCallback onClose;
  final String closeTooltip;
  final PageController controller;
  final int pageCount;
  final IndexedWidgetBuilder pageBuilder;
  final String buttonLabel;
  final VoidCallback? onButton;
  final bool busy;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = this.error;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack();
      },
      child: AllowLargeText(
        child: Scaffold(
          body: SafeArea(
            child: AppContentWidth(
              maxWidth: ContentWidth.form,
              child: DismissKeyboardOnTap(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Holds still while the questions turn under it.
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Spacing.md,
                        Spacing.xs,
                        Spacing.md,
                        Spacing.sm,
                      ),
                      child: Row(
                        children: [
                          CircleIconButton(
                            icon: circleBackIcon(context),
                            tooltip:
                                MaterialLocalizations.of(
                                  context,
                                ).backButtonTooltip,
                            onPressed: onBack,
                          ),
                          const SizedBox(width: Spacing.md),
                          // Shorter than the row, centred (owner 2026-12-02).
                          Expanded(
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 160,
                                ),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: QuestionFlowBar(value: step / total),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: Spacing.md),
                          FlowProgressCount(step: step, total: total),
                          const SizedBox(width: Spacing.sm),
                          CircleIconButton(
                            icon: Icons.close_rounded,
                            tooltip: closeTooltip,
                            onPressed: onClose,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: PageView.builder(
                        controller: controller,
                        // The button turns the pages, so an answer is never
                        // lost to a swipe.
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: pageCount,
                        itemBuilder: pageBuilder,
                      ),
                    ),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          Spacing.lg,
                          0,
                          Spacing.lg,
                          Spacing.sm,
                        ),
                        child: FlowErrorLine(
                          text: error,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Spacing.lg,
                        Spacing.sm,
                        Spacing.lg,
                        Spacing.md,
                      ),
                      child: FlowPrimaryButton(
                        label: buttonLabel,
                        busy: busy,
                        onPressed: onButton,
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

/// Turns [controller] to page [index], once that page is laid out (there is
/// nowhere to turn to before). Reduce motion: at once.
Future<void> turnQuestionPage(
  BuildContext context,
  PageController controller,
  int index,
) async {
  await WidgetsBinding.instance.endOfFrame;
  if (!context.mounted) return;
  if (reduceMotionOf(context)) {
    controller.jumpToPage(index);
  } else {
    await controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeInOutCubic,
    );
  }
}

/// How far along: fills smoothly as each question is passed.
class QuestionFlowBar extends StatelessWidget {
  const QuestionFlowBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // The count beside it says the same in words.
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration:
            reduceMotionOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
        builder:
            (context, v, _) => ClipRRect(
              borderRadius: BorderRadius.circular(BorderRadiusTokens.full),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 4,
                color: scheme.primary,
                backgroundColor: scheme.onSurface.withValues(alpha: 0.08),
              ),
            ),
      ),
    );
  }
}

/// One question: the title types in, then its answers rise in one after
/// another, as Welcome's cards do. Reduce motion: all there at once.
class QuestionFlowPage extends StatefulWidget {
  const QuestionFlowPage({
    super.key,
    required this.title,
    required this.hint,
    required this.children,
  });

  final String title;
  final String? hint;
  final List<Widget> children;

  @override
  State<QuestionFlowPage> createState() => _QuestionFlowPageState();
}

class _QuestionFlowPageState extends State<QuestionFlowPage>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  bool _started = false;

  // Going back shows the question as it was, not arriving again.
  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotionOf(context) || MediaQuery.accessibleNavigationOf(context)) {
      _enter.value = 1;
    } else {
      _enter.forward();
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  /// Answer [i]'s share: from 250 ms, 55 ms apart (the last ones together),
  /// 400 ms each.
  Animation<double> _rise(int i) {
    final start = (250 + (i < 8 ? i : 8) * 55) / 1100;
    return CurvedAnimation(
      parent: _enter,
      curve: Interval(
        start,
        (start + 400 / 1100).clamp(0.0, 1.0),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final hint = widget.hint;
    return SingleChildScrollView(
      // Room under the bar before the question (owner 2026-12-02).
      padding: const EdgeInsets.fromLTRB(
        Spacing.lg,
        Spacing.xl,
        Spacing.lg,
        Spacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: FlowTypedText(
              widget.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (hint != null && hint.isNotEmpty) ...[
            const SizedBox(height: Spacing.sm),
            Text(
              hint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          // Room between the question and its answers (owner 2026-12-02).
          const SizedBox(height: Spacing.xl),
          for (final (i, child) in widget.children.indexed)
            FadeTransition(
              opacity: _rise(i),
              alwaysIncludeSemantics: true,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.25),
                  end: Offset.zero,
                ).animate(_rise(i)),
                // On top of the card's own 8: 12 between answers here.
                child: Padding(
                  padding: const EdgeInsets.only(bottom: Spacing.xs),
                  child: child,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
