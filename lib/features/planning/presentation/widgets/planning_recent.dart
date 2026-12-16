import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/planning_models.dart';
import '../planning_contact_share.dart'
    show planningPlanSendEnabledProvider, sendPlanningPlanInChat;
import '../planning_providers.dart';
import '../planning_workspace_flag.dart';
import '../planning_ui.dart';
import '../screens/planning_entry_screen.dart';
import 'planning_entry_actions.dart';

/// Opens a recent plan, its category's name ready to fly in.
void openPlanningRecent(
  BuildContext context,
  String relationshipId,
  PlanningRecentEntry recent,
) => Navigator.of(context).push(
  planningRoute(
    PlanningEntryScreen(
      relationshipId: relationshipId,
      entryId: recent.entry.id,
      categoryId: recent.categoryId,
      categoryName: recent.categoryName,
    ),
  ),
);

/// One recent plan: the title, then the category and when it was last
/// worked on; a pin at the end when it is pinned. Long-press, swipe (not
/// on the home) and screen-reader actions pin or delete it, exactly as a
/// plan row in its category (PlanningEntryActions).
class PlanningRecentRow extends ConsumerWidget {
  const PlanningRecentRow({
    super.key,
    required this.relationshipId,
    required this.recent,
    required this.now,
    required this.last,
    required this.onTap,
    this.swipe = true,
  });

  final String relationshipId;

  /// Swipe to delete or pin: off on the Planning home, whose tabs swipe.
  final bool swipe;

  /// As Recent fetched it; pins made here show over it.
  final PlanningRecentEntry recent;
  final DateTime now;

  /// The last row in its card: no divider under it.
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = planningRecentEditsProvider(relationshipId);
    final pinned = ref.watch(provider).pinned(recent);
    final entry = recent.entry.copyWith(pinned: pinned);
    // Held here, not read at Undo: the row has left Recent by then.
    final edits = ref.read(provider.notifier);
    final hasNew = entry.hasNew;
    return PlanningEntryActions(
      swipe: swipe,
      // Round 7: the Date nights ideas bank can't be deleted.
      canDelete:
          !(entry.isDateBank && ref.watch(planningWorkspaceR7OnProvider)),
      entry: entry,
      onTogglePin: () => edits.togglePin(recent),
      onDelete: () => edits.delete(recent),
      onRestore: () => edits.restore(recent.entry.id),
      // Owner 2026-12-12: Send in chat sits in the long-press menu too.
      onSendInChat:
          (ref.watch(planningPlanSendEnabledProvider).valueOrNull ?? false)
              ? () => sendPlanningPlanInChat(context, ref, relationshipId, (
                entryId: entry.id,
                title: entry.title,
                categoryName: recent.categoryName,
                categoryIcon: recent.categoryIcon,
                categoryColor: recent.categoryColor,
              ))
              : null,
      child: InfoRowWidget(
        // No leading icon: like a category's plans, the title and the line
        // under it carry the row.
        leadingWidget: const SizedBox.shrink(),
        avatarRadius: 0,
        iconSize: 0,
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.xs,
        ),
        title: entry.title,
        subtitle: MyDateFormat.join([
          recent.categoryName,
          planningRowDate(entry.lastActivityAt, now),
        ]),
        titleMaxLines: 1,
        subTitleMaxLines: 1,
        showDivider: !last,
        // The pin when pinned and the "new from your partner" dot, never
        // an arrow.
        disableTrailing: !pinned && !hasNew,
        trailing:
            pinned || hasNew
                ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (pinned)
                      Semantics(
                        label: AppLocalizations.of(context)!.planning_recentPinned,
                        child: Icon(
                          Icons.push_pin_rounded,
                          size: 18,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                    if (pinned && hasNew) const Gap(Spacing.xs),
                    if (hasNew) const PlanningNewDot(),
                  ],
                )
                : null,
        onTap: onTap,
      ),
    );
  }
}

/// The Planning home's Recent: five plans across every category in one
/// card — pinned ones first, then those worked on last; See all when there
/// are more. A plan pinned or unpinned here glides to its new place at
/// once. No Pinned heading in the card: the row's pin says it. Nothing at all
/// while it loads, if it fails, or before there's anything to show — the
/// categories below never wait on it.
class PlanningRecentSection extends ConsumerWidget {
  const PlanningRecentSection({
    super.key,
    required this.relationshipId,
    required this.onSeeAll,
  });

  final String relationshipId;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(planningRecentProvider(relationshipId)).valueOrNull;
    // Watched before any early return: it holds Undo for a plan deleted
    // here, even when that was the last one.
    final edits = ref.watch(planningRecentEditsProvider(relationshipId));
    if (page == null) return const SizedBox.shrink();
    final arranged = edits.arrange(page.pinned, page.entries);
    final entries = [...arranged.pinned, ...arranged.rest];
    // Once loaded, the section itself opens when the first plan comes and
    // closes when the last one is deleted (no jump of everything below).
    return AnimatedKeyedColumn(
      children: [
        if (entries.isNotEmpty)
          KeyedSubtree(
            key: const ValueKey('planning-recent'),
            child: _card(context, entries, page.hasMore),
          ),
      ],
    );
  }

  Widget _card(
    BuildContext context,
    List<PlanningRecentEntry> entries,
    bool hasMore,
  ) {
    final shown = entries.take(planningRecentShown).toList();
    final more = entries.length > planningRecentShown || hasMore;
    final theme = Theme.of(context);
    final now = DateTime.now();
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
                  child: Text(
                    AppLocalizations.of(context)!.planning_recentTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ),
              if (more)
                TextButton(onPressed: onSeeAll, child: Text(AppLocalizations.of(context)!.planning_recentSeeAll)),
            ],
          ),
          if (!more) const Gap(Spacing.sm),
          CardInkWell(
            margin: EdgeInsets.zero,
            // A deleted plan closes up, one put back (Undo), pinned to the
            // top, unpinned or moved up by new activity opens or glides
            // into place, never a jump.
            child: AnimatedKeyedColumn(
              children: [
                for (var i = 0; i < shown.length; i++)
                  PlanningRecentRow(
                    key: ValueKey('recent-${shown[i].entry.id}'),
                    relationshipId: relationshipId,
                    // The home's tabs swipe; long-press and screen-reader
                    // actions only here (See all keeps the swipe).
                    swipe: false,
                    recent: shown[i],
                    now: now,
                    last: i == shown.length - 1,
                    onTap:
                        () => openPlanningRecent(
                          context,
                          relationshipId,
                          shown[i],
                        ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
