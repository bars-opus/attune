import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/motion/step_motion.dart';
import 'package:attune/core/ui/text/allow_large_text.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_progress.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart'
    show flowButtonShuttle;
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_flight.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_typed_text.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

/// The shared layout of every Spec 1 sign-in screen: an optional back
/// button, a title read out as a heading, an optional hint, the screen's
/// own body (scrolls at large text), then its actions pinned at the bottom.
/// Large text is let through (AllowLargeText, §2.3); on an iPad the column
/// is form-width.
class FlowFrame extends StatelessWidget {
  const FlowFrame({
    super.key,
    required this.title,
    required this.body,
    this.hint,
    this.actions = const [],
    this.onBack,
    this.backgroundColor,
    this.centered = false,
    this.textCentered = false,
    this.hintCentered = true,
    this.typeTitle = false,
    this.titleLead,
    this.titleLeadFlightTag,
    this.hintHighlight,
    this.hintHighlightFlightTag,
    this.backHeroTag,
  });

  /// The back button as a hero of this tag, holding still across a route
  /// change (Welcome to A1, [flowBackHeroTag]). Null: no hero.
  final Object? backHeroTag;

  /// Part of [hint] shown in the text colour and bolder (A4's number, owner
  /// 2026-11-28). It must appear in [hint]; otherwise the hint is plain.
  final String? hintHighlight;

  /// [hintHighlight] arrives by flight from the step before (A3's number).
  final Object? hintHighlightFlightTag;

  /// [titleLead] arrives by flight from the step before (FlowTypedText's
  /// leadFlightTag): A2's name from A1's field (owner 2026-11-28).
  final Object? titleLeadFlightTag;

  /// Words the title starts with that arrive first, in the app's green,
  /// rising into place before the rest types in (A2: the name just given,
  /// owner 2026-11-28). Part of [title]: [title] must start with it.
  final String? titleLead;

  final String title;
  final String? hint;
  final Widget body;

  /// Bottom of the screen, top to bottom, spaced by [Spacing.sm].
  final List<Widget> actions;

  /// Shows a back button when set.
  final VoidCallback? onBack;

  /// The screen's colour; null is the app's neutral background.
  final Color? backgroundColor;

  /// Title, hint and body in the middle of the screen, both ways (Welcome,
  /// owner 2026-11-27). Off, every step keeps its top-start layout.
  final bool centered;

  /// Title, hint and body centred side to side only; they stay at the top
  /// (the terms, owner 2026-11-28). [centered] does both ways.
  final bool textCentered;

  /// With [textCentered]: false keeps the hint at the start, only the
  /// title centred ("Welcome, Harold.", owner 2026-11-28).
  final bool hintCentered;

  /// The title types itself in once (Welcome, owner 2026-11-27).
  final bool typeTitle;


  /// The platform's back arrow, centred for a circle (iOS's chevron, the
  /// arrow elsewhere); both turn round right to left.
  static IconData _backIcon(BuildContext context) =>
      switch (Theme.of(context).platform) {
        TargetPlatform.iOS || TargetPlatform.macOS => Icons.arrow_back_ios_new,
        _ => Icons.arrow_back,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final loc = AppLocalizations.of(context)!;
    final titleStyle = theme.textTheme.headlineSmall?.copyWith(
      color: colorScheme.onSurface,
      fontWeight: FontWeight.w600,
    );

    // A tap anywhere outside a field puts the keyboard away, so the person
    // can see the whole screen when they want to (owner 2026-11-28).
    // Translucent: the fields and buttons still get their own taps.
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      // Not a control for screen readers (they close the keyboard their
      // own way), so it never shows up as an unlabelled screen-wide button.
      excludeFromSemantics: true,
      onTap: () => FocusScope.of(context).unfocus(),
      child: AllowLargeText(
      child: Scaffold(
        // The app's neutral background on every step (owner 2026-11-27).
        // In a choreographed flow the host paints it once, behind both
        // steps, so the leaving one shows while the arriving one comes in.
        backgroundColor:
            backgroundColor ??
            (StepMotion.maybeOf(context) != null
                ? Colors.transparent
                : theme.scaffoldBackgroundColor),
        body: SafeArea(
          child: AppContentWidth(
            maxWidth: ContentWidth.form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Holds still between steps (owner 2026-11-28).
                // The back button holds still between steps (owner
                // 2026-11-28); the step count beside it rolls on its own.
                SizedBox(
                  height: 56,
                  child: Builder(
                    builder: (context) {
                      // Beside the back button: how far along the flow
                      // this is (owner 2026-11-28).
                      final progress = FlowProgress.maybeOf(context);
                      if (onBack == null && progress == null) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: (onBack == null ? Spacing.lg : Spacing.md).w,
                          end: Spacing.lg.w,
                        ),
                        child: Row(
                          children: [
                            if (onBack != null)
                              // A white circle with a soft shadow, as iOS
                              // sheets and WhatsApp have (owner 2026-11-28).
                              StepMotionChrome(
                                child: _backHero(
                                  CircleIconButton(
                                    icon: _backIcon(context),
                                    onPressed: onBack,
                                    tooltip: loc.flow_back,
                                  ),
                                ),
                              ),
                            if (progress != null) ...[
                              if (onBack != null) SizedBox(width: Spacing.md.w),
                              FlowProgressCount(
                                step: progress.step,
                                total: progress.total,
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
                // Room between the back button and the words (owner
                // 2026-11-28).
                if (onBack != null) Gap(Spacing.md.h),
                Expanded(
                  child: LayoutBuilder(
                    builder:
                        (context, box) => SingleChildScrollView(
                          padding: EdgeInsets.symmetric(
                            horizontal: Spacing.lg.w,
                            vertical: Spacing.sm.h,
                          ),
                          child: ConstrainedBox(
                            // Centred: at least the visible height, so a short
                            // body sits in the middle; a tall one still scrolls.
                            constraints: BoxConstraints(
                              minHeight:
                                  centered
                                      ? (box.maxHeight - 2 * Spacing.sm.h)
                                          .clamp(0, double.infinity)
                                      : 0,
                            ),
                            child: Column(
                              mainAxisAlignment:
                                  centered
                                      ? MainAxisAlignment.center
                                      : MainAxisAlignment.start,
                              crossAxisAlignment:
                                  centered || textCentered
                                      ? CrossAxisAlignment.stretch
                                      : CrossAxisAlignment.start,
                              children: [
                                StepMotionContent(
                                  slot: 0,
                                  child: Semantics(
                                  header: true,
                                  child:
                                      typeTitle
                                          ? FlowTypedText(
                                            title,
                                            lead: titleLead,
                                            leadFlightTag: titleLeadFlightTag,
                                            textAlign:
                                                centered || textCentered
                                                    ? TextAlign.center
                                                    : null,
                                            style: titleStyle,
                                          )
                                          : Text(
                                            title,
                                            textAlign:
                                                centered || textCentered
                                                    ? TextAlign.center
                                                    : null,
                                            style: titleStyle,
                                          ),
                                ),
                                ),
                                if (hint != null) ...[
                                  Gap(Spacing.sm.h),
                                  StepMotionContent(
                                    slot: 1,
                                    child: _hint(
                                      theme,
                                      centered || (textCentered && hintCentered),
                                    ),
                                  ),
                                ],
                                Gap(Spacing.lg.h),
                                StepMotionContent(slot: 2, child: body),
                              ],
                            ),
                          ),
                        ),
                  ),
                ),
                if (actions.isNotEmpty)
                  StepMotionChrome(
                    child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      Spacing.lg.w,
                      Spacing.sm.h,
                      Spacing.lg.w,
                      Spacing.md.h,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < actions.length; i++) ...[
                          if (i > 0) Gap(Spacing.sm.h),
                          actions[i],
                        ],
                      ],
                    ),
                  ),
                  ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _hint(ThemeData theme, bool centered) {
    final text = hint!;
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final align = centered ? TextAlign.center : null;
    final highlight = hintHighlight;
    final at = highlight == null || highlight.isEmpty ? -1 : text.indexOf(highlight);
    if (at < 0) return Text(text, textAlign: align, style: style);
    final strong = (style ?? const TextStyle()).copyWith(
      color: theme.colorScheme.onSurface,
      fontWeight: FontWeight.w600,
    );
    final tag = hintHighlightFlightTag;
    // Read out as the one sentence it is.
    return Semantics(
      label: text,
      child: ExcludeSemantics(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: text.substring(0, at)),
              if (tag == null)
                TextSpan(text: highlight, style: strong)
              else
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: FlowFlightTarget(
                    tag: tag,
                    style: strong,
                    child: Text(highlight!, style: strong),
                  ),
                ),
              TextSpan(text: text.substring(at + highlight!.length)),
            ],
          ),
          textAlign: align,
          style: style,
        ),
      ),
    );
  }

  Widget _backHero(Widget button) {
    final tag = backHeroTag;
    if (tag == null) return button;
    return Hero(tag: tag, flightShuttleBuilder: flowButtonShuttle, child: button);
  }
}
