import 'dart:async';

import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_arriving_cards.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_frame.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/submit_once.dart';
import 'package:attune/features/onboarding/domain/home_state.dart' show AppPath;
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A2b · Notifications (owner 2026-11-28, amending Spec 1 §2.4): after the
/// terms, once the account is made (owner 2026-12-16; it was after the date
/// of birth), why Attune would like to send notifications and what
/// kinds, for the path chosen on Welcome. Continue shows the system dialog
/// ([onAsk]); either answer moves on. "Not now" moves on without it, so
/// the one-time dialog waits until the person is ready (the contextual
/// asks still come later).
///
/// The kinds are a list, not switches: per-kind settings don't exist on
/// the server yet (owner 2026-11-28: real switches later).
class NotificationsStep extends StatefulWidget {
  const NotificationsStep({
    super.key,
    required this.onAsk,
    required this.onNotNow,
    this.onBack,
    this.path,
  });

  /// Shows the system dialog; the step stays busy until it has an answer.
  final FutureOr<void> Function() onAsk;
  final VoidCallback onNotNow;
  final VoidCallback? onBack;
  final AppPath? path;

  @override
  State<NotificationsStep> createState() => _NotificationsStepState();
}

/// The notification banner's corner radius, shared by the kind cards.
const double _bannerRadius = kFlowCardRadius;

typedef _Kind = FlowCardItem;

class _NotificationsStepState extends State<NotificationsStep> with SubmitOnce {
  List<_Kind> _kinds(AppLocalizations loc) => switch (widget.path) {
    AppPath.relationship => [
      (
        icon: Icons.chat_bubble_outline_rounded,
        title: loc.flow_notifyPartnerMessages,
        line: loc.flow_notifyPartnerMessagesLine,
      ),
      (
        icon: Icons.event_outlined,
        title: loc.flow_notifyPlans,
        line: loc.flow_notifyPlansLine,
      ),
      (
        icon: Icons.favorite_border_rounded,
        title: loc.flow_notifyMoments,
        line: loc.flow_notifyMomentsLine,
      ),
    ],
    AppPath.dating => [
      (
        icon: Icons.waving_hand_outlined,
        title: loc.flow_notifyIntroductions,
        line: loc.flow_notifyIntroductionsLine,
      ),
      (
        icon: Icons.favorite_border_rounded,
        title: loc.flow_notifyMutual,
        line: loc.flow_notifyMutualLine,
      ),
      (
        icon: Icons.chat_bubble_outline_rounded,
        title: loc.flow_notifyMessages,
        line: loc.flow_notifyMessagesLine,
      ),
    ],
    AppPath.justMe || null => [
      (
        icon: Icons.edit_note_rounded,
        title: loc.flow_notifyReminders,
        line: loc.flow_notifyRemindersLine,
      ),
      (
        icon: Icons.spa_outlined,
        title: loc.flow_notifyCheckIns,
        line: loc.flow_notifyCheckInsLine,
      ),
      (
        icon: Icons.shield_outlined,
        title: loc.flow_notifyNotices,
        line: loc.flow_notifyNoticesLine,
      ),
    ],
  };

  String _title(AppLocalizations loc) => switch (widget.path) {
    AppPath.relationship => loc.flow_notifyTitleRelationship,
    AppPath.dating => loc.flow_notifyTitleDating,
    AppPath.justMe => loc.flow_notifyTitleJustMe,
    null => loc.flow_notifyTitle,
  };

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final kinds = _kinds(loc);
    return FlowFrame(
      title: _title(loc),
      typeTitle: true,
      hint: loc.flow_notifyHint,
      onBack: widget.onBack,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Room above and below the tilted banner, so its corners clear
          // the hint and the cards (owner 2026-11-28).
          SizedBox(height: Spacing.lg.h),
          const ExcludeSemantics(child: _BannerPreview()),
          SizedBox(height: Spacing.xl.h),
          FlowArrivingCards(kinds: kinds),
        ],
      ),
      // Continue shares its tag with A1's and A2's: between the steps it
      // glides from where theirs was to here (owner 2026-11-28).
      actions: [
        FlowPrimaryButton(
          label: loc.flow_continue,
          // No ring under the system dialog (owner 2026-11-28): it would
          // look stuck. A second tap is still ignored (submitOnce).
          heroTag: flowStartHeroTag,
          onPressed: () => submitOnce(widget.onAsk),
        ),
        FlowTextLink(
          label: loc.flow_notNow,
          onPressed: () {
            if (!submitting) widget.onNotNow();
          },
        ),
      ],
    );
  }
}

/// A notification as it would arrive: Attune's icon and two quiet lines,
/// no words of its own (what a push says depends on the person's own
/// settings). It drops in from above once, the way a banner does.
class _BannerPreview extends StatelessWidget {
  const _BannerPreview();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final line = scheme.onSurface.withValues(alpha: 0.12);
    final banner = DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(_bannerRadius),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/attune_launcher_icon.png',
                width: 40,
                height: 40,
                errorBuilder:
                    (_, __, ___) =>
                        Container(width: 40, height: 40, color: scheme.primary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Attune',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      _Bar(width: 24, color: line),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _Bar(width: double.infinity, color: line),
                  const SizedBox(height: 6),
                  _Bar(width: 120, color: line),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    // Tilted, as if it just landed (owner 2026-11-28: more tilt).
    if (reduceMotionOf(context)) {
      return Transform.rotate(angle: -0.07, child: banner);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutBack,
      child: banner,
      builder:
          (context, t, child) => Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, -24 * (1 - t)),
              child: Transform.rotate(angle: -0.07 * t, child: child),
            ),
          ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width, required this.color});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: 8,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(4),
    ),
  );
}
