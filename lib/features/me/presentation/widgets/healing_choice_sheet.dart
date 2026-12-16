import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/text/allow_large_text.dart';
import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:attune/core/widgets/circular_documentation_container.dart';
import 'package:attune/features/healing/presentation/providers/healing_providers.dart';
import 'package:attune/features/healing/presentation/widgets/healing_self_report_sheet.dart';
import 'package:attune/features/me/presentation/widgets/your_space_section.dart';
import 'package:attune/features/safety/presentation/providers/support_resources_providers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// What the Healing row's "After a breakup or a loss" was (Spec 1 §3.10).
enum HealingChoice { breakup, loss }

/// Where grief support lives: the Support screen's grief view (W7a).
final griefSupportLocation = '${RouteNames.safetyResources}?focus=grief';

/// Spec 1 W7a (§3.10): with support_resources_v2 on, the Healing row asks
/// first. "A breakup" opens Healing as before: the journey if one is under
/// way, else the same sheet turns into the breakup-date step (owner
/// 2026-12-16). "Someone I love died" opens grief support, with "Write
/// about it in your journal". Off: Healing as before, no question.
Future<void> openHealingOrGrief(BuildContext context, WidgetRef ref) async {
  if (!ref.read(supportResourcesV2Provider)) return openHealing(context, ref);
  final outcome = await _showHealingSheet(context);
  if (!context.mounted) return;
  switch (outcome) {
    case HealingChoice.loss:
      await context.push(griefSupportLocation);
    // An active journey, or one just started on the date step (it pops
    // true).
    case HealingChoice.breakup || true:
      await context.push(RouteNames.healingJourney);
    default:
      break;
  }
}

/// The question opens still (§2.2; W7 ruling PF-M1): showModalBottomSheet
/// directly, not the shared BottomSheetUtils (left as it is), with that
/// helper's chrome (the drag handle, the rounded top, the surface, the
/// tablet width) and sized to its content.
Future<Object?> _showHealingSheet(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  final colorScheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    sheetAnimationStyle: AnimationStyle.noAnimation,
    constraints: BoxConstraints(
      maxHeight: size.height * 0.9,
      maxWidth:
          size.shortestSide > Breakpoints.mobile
              ? ContentWidth.sheet
              : double.infinity,
    ),
    builder:
        (_) => CircularDocumentationContainer(
          // The app's neutral, as every sheet (owner 2026-12-16).
          color: colorScheme.neutral,
          padding: 0,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _DragHandle(colorScheme: colorScheme),
                  const _HealingSteps(),
                ],
              ),
            ),
          ),
        ),
  );
}

/// The question, then (a breakup, no journey yet) the breakup date, in one
/// sheet. Owner 2026-12-16 overrides §2.2 here, calm only: the height eases
/// and the steps crossfade; nothing slides, trails or bounces. Reduce
/// Motion: the date step is simply there.
class _HealingSteps extends ConsumerStatefulWidget {
  const _HealingSteps();

  static const duration = Duration(milliseconds: 380);

  @override
  ConsumerState<_HealingSteps> createState() => _HealingStepsState();
}

class _HealingStepsState extends ConsumerState<_HealingSteps> {
  bool _date = false;
  bool _checking = false;

  Future<void> _choose(HealingChoice choice) async {
    if (_checking) return;
    if (choice == HealingChoice.loss) {
      Navigator.of(context).pop(choice);
      return;
    }
    _checking = true;
    final active = await ref.read(hasActiveSoloHealingJourneyProvider.future);
    _checking = false;
    if (!mounted) return;
    if (active) {
      Navigator.of(context).pop(choice);
    } else {
      setState(() => _date = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final step =
        _date
            ? Padding(
              key: const ValueKey('healing_date_step'),
              padding: EdgeInsets.fromLTRB(
                Spacing.xl.h,
                Spacing.xs.h,
                Spacing.xl.h,
                Spacing.xl.h,
              ),
              child: const HealingSelfReportSheet(embedded: true),
            )
            : HealingChoiceSheet(
              key: const ValueKey('healing_choice_step'),
              onChoose: _choose,
            );
    if (reduceMotionOf(context)) return step;
    return AnimatedSize(
      duration: _HealingSteps.duration,
      curve: Curves.easeInOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: _HealingSteps.duration,
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        // A crossfade (the switcher's own), both laid from the top.
        layoutBuilder:
            (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, if (current != null) current],
            ),
        child: step,
      ),
    );
  }
}

/// The pill every app sheet has at its top (BottomSheetUtils' own is
/// private; same size and colour).
class _DragHandle extends StatelessWidget {
  const _DragHandle({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const ValueKey('healing_choice_handle'),
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Center(
        child: Container(
          width: 40.w,
          height: 4.h,
          decoration: BoxDecoration(
            color: colorScheme.onSurface.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
      ),
    );
  }
}

class HealingChoiceSheet extends StatelessWidget {
  const HealingChoiceSheet({super.key, this.onChoose});

  /// Null: the choice closes the sheet with it.
  final ValueChanged<HealingChoice>? onChoose;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    // The app's pill choice card, centred, no radio: a tap moves on
    // (owner 2026-12-16).
    Widget option(String label, HealingChoice choice) => AppChoiceCard(
      label: label,
      selected: false,
      pill: true,
      centered: true,
      large: true,
      indicator: false,
      onTap: () {
        final onChoose = this.onChoose;
        onChoose == null ? Navigator.of(context).pop(choice) : onChoose(choice);
      },
    );
    // The phone's text size, up to 2.0 (§2.3): the root shell clamps
    // every route, this sheet's too, to 1.0.
    return AllowLargeText(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Spacing.lg,
          Spacing.sm,
          Spacing.lg,
          Spacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                loc.flow_healingChoiceTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: Spacing.md),
            option(loc.flow_healingBreakup, HealingChoice.breakup),
            option(loc.flow_healingLoss, HealingChoice.loss),
          ],
        ),
      ),
    );
  }
}
