import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/chat/presentation/widgets/chat_blur_scrim.dart';
import 'package:attune/features/chat/presentation/widgets/chat_liquid_grow.dart';
import 'package:attune/features/chat/presentation/widgets/chat_moments_row.dart';
import 'package:flutter/material.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Quick actions (owner 2026-12-10): the couple's moments as large glass
/// pills over the chat's blurred backdrop, in the style of a phone's focus
/// menu. Light pills in light mode, dark glass in dark mode. A tap on the
/// backdrop or the round close button dismisses it.
///
/// With an [originKey] (the heart that opens it), the first pill grows
/// out of that button as the glass menus do (a circle stretching into the
/// pill with a spring, its words fading in late) and shrinks back into it
/// on close; the rest cascade in under it (owner 2026-12-10).
class ChatQuickActionsOverlay extends StatelessWidget {
  const ChatQuickActionsOverlay({
    super.key,
    required this.moments,
    required this.closing,
    required this.onDismiss,
    this.originKey,
    this.holdBackdrop = false,
  });

  final List<ChatMoment> moments;
  final bool closing;

  /// The pills go back into the heart but the blurred backdrop stays, full,
  /// under a menu opened from one of them (owner 2026-12-16: Quick actions'
  /// glass + menu sits on the same backdrop).
  final bool holdBackdrop;
  final VoidCallback onDismiss;
  final GlobalKey? originKey;

  /// As the glass menus.
  static const openDuration = chatLiquidOpenDuration;

  /// The screen keeps the overlay mounted this long after closing.
  static const closeDuration = chatLiquidCloseDuration;

  @override
  Widget build(BuildContext context) {
    final reduce = reduceMotionOf(context);
    final pillsAway = closing || holdBackdrop;
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: closing ? 0 : 1),
              duration:
                  reduce
                      ? Duration.zero
                      : closing
                      ? closeDuration
                      : openDuration,
              builder:
                  (context, value, _) => ChatBlurScrim(
                    progress: Curves.easeOutCubic.transform(value),
                    onTap: onDismiss,
                  ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              ignoring: holdBackdrop,
              child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: pillsAway ? 0 : 1),
        duration:
            reduce
                ? Duration.zero
                : pillsAway
                ? closeDuration
                : openDuration,
        builder: (context, value, _) {
          final closing = pillsAway;
          // Back in the heart: nothing left to draw or reach.
          if (closing && value == 0) return const SizedBox.shrink();
          return SafeArea(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onDismiss,
                    child: CustomScrollView(
                      // The first pill grows from the heart, above it.
                      clipBehavior: Clip.none,
                      slivers: [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Spacing.xl,
                            ),
                            child: Column(
                              children: [
                                const Spacer(),
                                for (var i = 0; i < moments.length; i++) ...[
                                  if (i == 0 && originKey != null)
                                    LiquidGrow(
                                      originKey: originKey!,
                                      value: value,
                                      closing: closing,
                                      fill: _glass(context).fill,
                                      child: ChatMomentPill(moment: moments[i]),
                                    )
                                  else
                                    // Still cascading in, now with the
                                    // same liquid grow (owner 2026-12-10).
                                    LiquidCascade(
                                      progress: liquidStagger(value, i),
                                      closing: closing,
                                      fill: _glass(context).fill,
                                      child: ChatMomentPill(moment: moments[i]),
                                    ),
                                  if (i < moments.length - 1)
                                    const SizedBox(height: Spacing.md),
                                ],
                                const Spacer(),
                                const SizedBox(height: Spacing.xl),
                                _Staggered(
                                  progress: liquidStagger(
                                    value,
                                    moments.length,
                                  ),
                                  child: _CloseCircle(onTap: onDismiss),
                                ),
                                const SizedBox(height: Spacing.lg),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
        },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Staggered extends StatelessWidget {
  const _Staggered({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grow = Curves.easeOutBack.transform(progress);
    return Opacity(
      opacity: Curves.easeOut.transform(progress),
      child: Transform.translate(
        offset: Offset(0, 24 * (1 - grow)),
        child: Transform.scale(scale: 0.9 + 0.1 * grow, child: child),
      ),
    );
  }
}

/// The pill's glass: light in light mode, dark in dark mode.
({Color fill, Color foreground, Color secondary}) _glass(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  final foreground = dark ? Colors.white : const Color(0xFF1C1C1E);
  return (
    fill:
        dark
            ? const Color(0xFF2C2C2E).withValues(alpha: 0.88)
            : Colors.white.withValues(alpha: 0.82),
    foreground: foreground,
    secondary: foreground.withValues(alpha: dark ? 0.75 : 0.62),
  );
}

/// One moment: its icon at the start, its name and line centred.
class ChatMomentPill extends StatelessWidget {
  const ChatMomentPill({super.key, required this.moment});

  final ChatMoment moment;

  static const double minHeight = 74;

  @override
  Widget build(BuildContext context) {
    final glass = _glass(context);
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      key: ValueKey('chat-moment-${moment.id}'),
      button: true,
      label: moment.title,
      hint: moment.subtitle,
      child: Material(
        color: glass.fill,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: moment.onTap,
          // The label above names it once; the icon and text are visuals.
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: minHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.lg,
                  vertical: Spacing.sm,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 32,
                      child: Icon(
                        moment.icon,
                        size: 26,
                        color: glass.foreground,
                      ),
                    ),
                    const SizedBox(width: Spacing.sm),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            moment.title,
                            textAlign: TextAlign.center,
                            style: textTheme.titleMedium?.copyWith(
                              color: glass.foreground,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (moment.subtitle case final subtitle?)
                            Text(
                              subtitle,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                color: glass.secondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Balances the icon so the text sits in the middle.
                    const SizedBox(width: 32 + Spacing.sm),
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

class _CloseCircle extends StatelessWidget {
  const _CloseCircle({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final glass = _glass(context);
    return Material(
      key: const ValueKey('chat-quick-actions-close'),
      color: glass.fill,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        onPressed: onTap,
        tooltip: AppLocalizations.of(context)!.chat_quickActionsClose,
        iconSize: 28,
        constraints: const BoxConstraints.tightFor(width: 56, height: 56),
        icon: Icon(Icons.close_rounded, color: glass.foreground),
      ),
    );
  }
}
