import 'package:attune/core/ui/motion/step_motion.dart';
import 'package:attune/core/widgets/animated_rolling_counter.dart';
import 'package:attune/features/auth/sign_up/data/sign_up_coordinator.dart'
    show SignUpStepId;
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// A new account's screens: Welcome, name, birth date, notifications (when
/// the phone can still be asked, owner 2026-11-28), phone, code, terms.
int flowProgressTotal({required bool asksNotifications}) =>
    asksNotifications ? 7 : 6;

/// Welcome is 1.
const int kFlowProgressWelcome = 1;

/// A step's place among [flowProgressTotal]; null for the screens outside
/// the straight way through (account checks, holds, welcome back).
int? flowProgressStep(SignUpStepId step, {required bool asksNotifications}) {
  final after = asksNotifications ? 1 : 0;
  return switch (step) {
    SignUpStepId.name => 2,
    SignUpStepId.birthDate => 3,
    SignUpStepId.notifications => 4,
    SignUpStepId.phone => 4 + after,
    SignUpStepId.code => 5 + after,
    SignUpStepId.consent || SignUpStepId.guestConsent => 6 + after,
    _ => null,
  };
}

/// Where the person is in the sign-up flow (owner 2026-11-28): set above a
/// step by the flow, read by [FlowFrame], which shows a [FlowProgressBar]
/// beside its back button. Steps outside the flow (Settings, the catch-up
/// gate) have none, so they show none.
class FlowProgress extends InheritedWidget {
  const FlowProgress({
    super.key,
    required this.step,
    required this.total,
    required super.child,
  }) : assert(step >= 1 && step <= total);

  /// 1-based.
  final int step;
  final int total;

  static FlowProgress? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FlowProgress>();

  @override
  bool updateShouldNotify(FlowProgress oldWidget) =>
      step != oldWidget.step || total != oldWidget.total;
}

/// "2/6": the step rolling to its number as the screen changes, with the
/// app's [AnimatedRollingCounter] (owner 2026-11-28).
///
/// Each step builds its own, so the arriving one starts on the number the
/// person just left (one less going forward, one more going back) and rolls
/// on from there. It stays out of the step's chrome cross-fade: the
/// leaving step's number is gone at once and the arriving one shows fully,
/// so only one number is ever on screen. With reduce motion, or at rest, it
/// simply shows the step.
class FlowProgressCount extends StatefulWidget {
  const FlowProgressCount({super.key, required this.step, required this.total});

  final int step;
  final int total;

  @override
  State<FlowProgressCount> createState() => _FlowProgressCountState();
}

class _FlowProgressCountState extends State<FlowProgressCount> {
  int? _shown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_shown != null) return;
    final motion = StepMotion.maybeOf(context);
    final arriving =
        motion != null &&
        motion.phase == StepMotionPhase.arriving &&
        !motion.reduce;
    if (!arriving) {
      _shown = widget.step;
      return;
    }
    _shown = (widget.step - motion.sign.round()).clamp(1, widget.total);
    if (_shown == widget.step) return;
    // Shown on the old number for a frame, then rolled to its own.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = widget.step);
    });
  }

  @override
  void didUpdateWidget(FlowProgressCount old) {
    super.didUpdateWidget(old);
    if (old.step != widget.step) _shown = widget.step;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final leaving =
        StepMotion.maybeOf(context)?.phase == StepMotionPhase.leaving;
    return Visibility(
      // The arriving step's number takes over at once.
      visible: !leaving,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: Semantics(
        label: loc.flow_progressSemantics(widget.step, widget.total),
        excludeSemantics: true,
        child: AnimatedRollingCounter(
          count: _shown ?? widget.step,
          suffix: '/${widget.total}',
          // One line of text, the digit rolling in its own place, so it
          // sits on the same baseline as "/6" (owner 2026-11-28).
          settleAsText: true,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
