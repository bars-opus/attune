import 'package:attune/core/notes/note_section.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/notes/note_date_sections.dart';
import 'package:attune/core/notes/note_sections.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../planning_providers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import '../planning_ui.dart';
import '../widgets/planning_recent.dart';
import '../widgets/planning_skeletons.dart';

/// Every recent plan across the couple's categories: Pinned first, then
/// the rest most recently worked on first, grouped like a category's plans
/// (Today, Yesterday, Previous 7 Days…), each row naming its category.
/// A plan pinned here glides up into Pinned at once (unpinned, back down
/// to its place). Loads more as it scrolls.
class PlanningRecentScreen extends ConsumerWidget {
  const PlanningRecentScreen({super.key, required this.relationshipId});
  final String relationshipId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = planningRecentListProvider(relationshipId);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colorScheme.neutral,
      appBar: CircleAppBar(
        backgroundColor: Colors.transparent,
        centerTitle: false,
        title: Text(
          AppLocalizations.of(context)!.planning_recentTitle,
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface.withValues(alpha: 0.8),
          ),
        ),
      ),
      body: ref
          .watch(provider)
          .when(
            skipLoadingOnReload: true,
            loading: () => const PlanningEntriesSkeleton(),
            error:
                (e, _) => PlanningErrorState(
                  error: e,
                  onRetry: () => ref.invalidate(provider),
                ),
            data: (s) {
              final now = DateTime.now();
              // Without plans deleted here; pins made here show at once
              // (pinned on top, unpinned back among their dates).
              final shown = ref
                  .watch(planningRecentEditsProvider(relationshipId))
                  .arrange(s.pinned, s.entries);
              final groups = [
                if (shown.pinned.isNotEmpty)
                  (title: AppLocalizations.of(context)!.planning_recentPinned, items: shown.pinned),
                for (final g in noteDateSections(
                  shown.rest,
                  (e) => e.entry.lastActivityAt,
                  now,
                ))
                  (title: g.title, items: g.items),
              ];
              // A pinned plan glides up into Pinned, an unpinned one back
              // down among its dates (as in a category).
              return AnimatedKeyedTravel(
                decorate: NoteSection.rowInFlight,
                child: RefreshIndicator(
                onRefresh: () => ref.refresh(provider.future),
                child: NotificationListener<ScrollNotification>(
                  // Near the end, the next page.
                  onNotification: (n) {
                    if (n.metrics.extentAfter < 400) {
                      ref.read(provider.notifier).loadMore();
                    }
                    return false;
                  },
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: AppContentWidth.padded(
                          context,
                          const EdgeInsets.only(bottom: Spacing.xl),
                        ),
                        sliver: SliverMainAxisGroup(
                          slivers: [
                            // Lazily, per section: a deleted plan closes up
                            // (its section too, when it was the last), one
                            // put back opens in place.
                            NoteSectionsSliver(
                              sections: [
                                for (final g in groups)
                                  (
                                    title: g.title,
                                    rows: [
                                      for (var i = 0; i < g.items.length; i++)
                                        PlanningRecentRow(
                                          key: ValueKey('recent-${g.items[i].entry.id}'),
                                          relationshipId: relationshipId,
                                          recent: g.items[i],
                                          now: now,
                                          last: i == g.items.length - 1,
                                          onTap:
                                              () => openPlanningRecent(
                                                context,
                                                relationshipId,
                                                g.items[i],
                                              ),
                                        ),
                                    ],
                                  ),
                              ],
                            ),
                            if (s.loadingMore)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.all(Spacing.md),
                                  child: PlanningRowsCardSkeleton(rows: [0.55, 0.4], label: AppLocalizations.of(context)!.planning_recentLoadingMore),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                ),
              );
            },
          ),
    );
  }
}
