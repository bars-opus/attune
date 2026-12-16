// "How this plan works" (owner 2026-12-06): after a plan's last block. One
// note and Read more (owner 2026-12-10): the template's full guide opens in
// the manual's sheet, with what each of this plan's blocks does. Static:
// nothing is saved, nothing dismisses it.
import 'package:attune/app/documentations/user_manual/widgets/documentation_tab_view.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/planning_models.dart';
import '../../domain/planning_feature_notes.dart';
import '../../domain/planning_template_guides.dart';
import '../planning_workspace_flag.dart';
import 'planning_template_guide_module.dart';

class PlanningFeatureNotesSection extends ConsumerWidget {
  const PlanningFeatureNotesSection({
    super.key,
    required this.blocks,
    this.templateKey,
  });

  final List<PlanningBlock> blocks;

  /// The plan's category template; null for a category the couple made.
  final String? templateKey;

  /// The block kinds switched off here: their part of the guide would
  /// describe what isn't there.
  static Set<PlanningFeature> unavailable(WidgetRef ref) => {
    if (!ref.watch(planningWorkspaceR3OnProvider)) PlanningFeature.shoppingList,
    if (!ref.watch(planningWorkspaceR2OnProvider)) PlanningFeature.wishlist,
    if (!ref.watch(planningWorkspaceR5OnProvider)) PlanningFeature.habit,
    if (!ref.watch(planningWorkspaceR6OnProvider)) PlanningFeature.pickList,
    // Without R7 the countdown has nothing to tap; without R1 a list
    // item has no reminder, repeat or price (final review I3, I4).
    if (!ref.watch(planningWorkspaceR7OnProvider)) PlanningFeature.countdown,
    if (!ref.watch(planningWorkspaceOnProvider)) ...[
      PlanningFeature.checklist,
      PlanningFeature.shoppingList,
    ],
  };

  /// The guide switches that are off.
  static Set<PlanningGuideFlag> guideFlagsOff(WidgetRef ref) => {
    if (!ref.watch(planningWorkspaceOnProvider)) PlanningGuideFlag.r1,
    if (!ref.watch(planningWorkspaceR2OnProvider)) PlanningGuideFlag.r2,
    if (!ref.watch(planningWorkspaceR3OnProvider)) PlanningGuideFlag.r3,
    if (!ref.watch(planningWorkspaceR4OnProvider)) PlanningGuideFlag.r4,
    if (!ref.watch(planningWorkspaceR5OnProvider)) PlanningGuideFlag.r5,
    if (!ref.watch(planningWorkspaceR6OnProvider)) PlanningGuideFlag.r6,
    if (!ref.watch(planningWorkspaceR7OnProvider)) PlanningGuideFlag.r7,
    if (!ref.watch(planningBillsV2OnProvider)) PlanningGuideFlag.billsV2,
    if (!ref
        .watch(premiumAccessProvider)
        .shouldMark(PremiumNeed.couples))
      PlanningGuideFlag.templateNeedsPlus,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // One note and Read more, not a note per block (owner 2026-12-10).
    final guide = planningTemplateGuide(templateKey);
    final guideText = AppLocalizations.of(context)!;
    final blockNotes = planningFeatureNotes(
      guideText,
      blocks,
      max: PlanningFeature.values.length,
      unavailable: unavailable(ref),
    );
    final off = guideFlagsOff(ref);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final grey = scheme.onSurfaceVariant;
    void open() => BottomSheetUtils.showDocumentationBottomSheet<void>(
      context: context,
      showButtons: false,
      widget: DocumentationTabView(
        module: PlanningTemplateGuideModule(
          guide: guide,
          blockNotes: blockNotes,
          off: off,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Well clear of the plan's blocks, then a divider (owner 2026-12-06).
        const Padding(
          padding: EdgeInsets.only(top: 150, bottom: 30),
          child: AppDivider(),
        ),
        SemanticContainerWidget(
          key: const ValueKey('planning-guide-note'),
          title: guide.heading(guideText),
          content: guide.note(guideText),
          icon: Icons.lightbulb_outline_rounded,
          // Grey, as the poll composer's note (owner 2026-12-06).
          iconColor: grey,
          backgroundColor: Colors.grey.withValues(alpha: 0.1),
          borderColor: Colors.grey,
          textTheme: theme.textTheme,
          child: Padding(
            padding: const EdgeInsets.only(top: Spacing.xs),
            child: Semantics(
              button: true,
              label: guideText.planning_notesReadMoreSemantics(guide.title(guideText)),
              onTap: open,
              excludeSemantics: true,
              child: GestureDetector(
                key: const ValueKey('planning-guide-read-more'),
                behavior: HitTestBehavior.opaque,
                onTap: open,
                child: ConstrainedBox(
                  // A finger-sized target around a short word.
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      guideText.planning_notesReadMore,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                        decorationColor: scheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

