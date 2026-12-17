import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/app_days_count.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/planning_ui.dart'
    show PlanningNewDot, planningRowDate;
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    as quiz;
import 'package:attune/features/reflection_journal/data/models/journal_entry.dart';
import 'package:attune/features/reflection_journal/presentation/providers/reflection_journal_providers.dart';
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart'
    as timeline;
import 'package:attune/features/together/domain/together_agenda.dart';
import 'package:attune/features/together/domain/together_item.dart';
import 'package:attune/features/together/presentation/open_together_item.dart';
import 'package:attune/features/together/presentation/together_providers.dart';
import 'package:attune/features/together/presentation/widgets/together_item_row.dart';
import 'package:attune/features/appreciation/data/appreciation_service.dart'
    show appreciationEnabledProvider;
import 'package:attune/features/appreciation/presentation/appreciation_jar_screen.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/features/couple_profile/data/couple_profile_service.dart'
    show AboutUsTarget;
import 'package:attune/features/couple_profile/presentation/screens/about_us_question_flow.dart'
    show AboutUsQuestion;
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart'
    show coupleProfileEnabledProvider;
import 'package:attune/features/couple_profile/presentation/about_us_entry.dart'
    show openAboutUsQuestion;
import 'package:attune/features/couple_profile/presentation/couple_profile_providers.dart'
    show aboutUsTogetherSinceProvider;
import 'package:attune/features/couple_profile/domain/together_time.dart'
    show daysTogetherCount;
import 'package:attune/features/couple_profile/presentation/screens/together_since_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How many things the Upcoming card lists.
const conversationsUpcomingShown = 3;

/// The appreciation jar: the "I noticed…" notes kept from the partner.
class _JarRow extends StatelessWidget {
  const _JarRow();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InfoRowWidget(
      title: AppLocalizations.of(context)!.chat_jarTitle,
      subtitle: AppLocalizations.of(context)!.chat_jarSubtitle,
      icon: Icons.inventory_2_outlined,
      iconColor: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
      subTitleMaxLines: 1,
      titleMaxLines: 1,
      showDivider: false,
      showAvatar: false,
      showTrailingArrow: true,
      onTap: () => context.push(AppreciationJarScreen.routeName),
    );
  }
}

/// The two journals, each with its latest: the reflection journal on top,
/// then (for a couple) the couples journal with the plan last worked on —
/// the top of Planning's Recent. Each row opens its journal.
class JournalsCard extends ConsumerWidget {
  const JournalsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final relationshipId =
        ref.watch(timeline.currentRelationshipIdProvider).valueOrNull;
    // Spec 7 (B1): the notes kept from the partner, read again here (owner
    // 2026-12-08: moved from the Agenda's Good things).
    final jar =
        relationshipId != null &&
        (ref.watch(appreciationEnabledProvider).valueOrNull ?? false);
    return CardInkWell(
      borderRadius: BorderRadiusTokens.floatingNavAll,
      child: Column(
        children: [
          Gap(Spacing.sm.h),
          _ReflectionRow(divider: relationshipId != null),
          if (relationshipId != null)
            _CouplesJournalRow(relationshipId: relationshipId, divider: jar),
          if (jar) const _JarRow(),
          Gap(Spacing.sm.h),
        ],
      ),
    );
  }
}

class _ReflectionRow extends ConsumerWidget {
  const _ReflectionRow({required this.divider});
  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    // Spec 1 W9c (D8): the signed-in account's entries only.
    final latest = ref.watch(journalOwnEntriesProvider)?.firstOrNull;
    return InfoRowWidget(
      title: journalRowTitle(AppLocalizations.of(context)!, latest),
      subtitle: MyDateFormat.join([
        AppLocalizations.of(context)!.chat_journalSubtitle,
        if (latest != null) MyDateFormat.toDate(latest.updatedAt),
      ]),
      icon: Icons.edit,
      iconColor: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
      subTitleMaxLines: 1,
      titleMaxLines: 1,
      showDivider: divider,
      showAvatar: false,
      showTrailingArrow: true,
      onTap: () => context.pushNamed('reflectionJournal'),
    );
  }
}

class _CouplesJournalRow extends ConsumerWidget {
  const _CouplesJournalRow({required this.relationshipId, this.divider = false});
  final String relationshipId;
  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final journal = coupleJournalTitle(
      ref.watch(coupleNameProvider(relationshipId)).valueOrNull,
    );
    // Keeps its last value while it refreshes, like the rows around it.
    final latest =
        ref
            .watch(planningRecentProvider(relationshipId))
            .valueOrNull
            ?.entries
            .firstOrNull;
    // Planning's own dot: a plan the partner changed since this person last
    // opened it. Hidden categories stay quiet, as they are on Planning.
    // Asked for only once there is a plan: the home RPC seeds the starter
    // categories, and with no plan nothing can be new.
    final hasNew =
        latest != null &&
        (ref
                .watch(planningHomeProvider(relationshipId))
                .valueOrNull
                ?.any((c) => c.hasNew && !c.hidden) ??
            false);
    return InfoRowWidget(
      title: latest?.entry.title ?? AppLocalizations.of(context)!.chat_planningStart,
      subtitle: MyDateFormat.join([
        journal,
        if (latest != null) latest.categoryName,
        if (latest != null)
          planningRowDate(latest.entry.lastActivityAt, DateTime.now()),
      ]),
      icon: Icons.people_alt_rounded,
      iconColor: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
      subTitleMaxLines: 1,
      titleMaxLines: 1,
      showDivider: divider,
      showAvatar: false,
      showTrailingArrow: true,
      trailing:
          hasNew
              ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PlanningNewDot(),
                  Gap(Spacing.sm.w),
                  Icon(
                    Icons.chevron_right,
                    size: IconSizes.md.h,
                    color: colorScheme.onSurface.withValues(alpha: 0.3),
                  ),
                ],
              )
              : null,
      // Back from Planning, the dot reflects the categories just opened. The
      // container, not ref: the row may be gone by the time Planning closes.
      onTap: () {
        final container = ProviderScope.containerOf(context, listen: false);
        context
            .pushNamed('planning', extra: relationshipId)
            .whenComplete(
              () => container.invalidate(planningHomeProvider(relationshipId)),
            );
      },
    );
  }
}

/// Whole days together on [now]'s calendar day, from [since] — About us's
/// "Together since" (owner 2026-12-08: never a made-up date). Not given
/// yet: 0. Counted in UTC dates, so a clock change can't skip or repeat a
/// day; never below 0.
int daysTogether(DateTime now, {DateTime? since}) {
  if (since == null) return 0;
  return daysTogetherCount(since, now);
}

/// Together: how many days they've been together (the card opens the
/// calendar), then what's coming up, at most three: everything in the next
/// 7 days, and birthdays and anniversaries up to 3 months out
/// ([homeUpcomingItems]). Moments stay in Together.
class TogetherCard extends ConsumerWidget {
  const TogetherCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final relationshipId =
        ref.watch(timeline.currentRelationshipIdProvider).valueOrNull;
    if (relationshipId == null) return const SizedBox.shrink();
    final now = DateTime.now();
    final range = togetherUpcomingRange(now);
    final inRange =
        ref
            .watch(
              togetherRangeProvider((
                relationshipId: relationshipId,
                start: range.start,
                end: range.end,
              )),
            )
            .valueOrNull ??
        const <TogetherItem>[];
    // One more than shown: is there more than the card lists?
    final upcoming = homeUpcomingItems(
      inRange,
      now,
      count: conversationsUpcomingShown + 1,
    );
    final more = upcoming.length > conversationsUpcomingShown;
    final items = homeUpcomingItems(
      inRange,
      now,
      count: conversationsUpcomingShown,
    );
    final me = ref.watch(togetherMeProvider);
    final partnerName =
        ref.watch(quiz.partnerNameProvider).valueOrNull ??
        AppLocalizations.of(context)!.chat_partnerFallback;
    final coupleName =
        ref.watch(coupleNameProvider(relationshipId)).valueOrNull;
    // The couple's own "Together since", from About us (shared by both).
    final aboutUsOn = ref.watch(coupleProfileEnabledProvider);
    final profile =
        aboutUsOn
            ? ref.watch(aboutUsTogetherSinceProvider(relationshipId))
            : null;
    final since = profile?.valueOrNull?.since?.date;
    // Held in the skeleton until known, so 0 never flashes before the
    // real count.
    final countLoading =
        profile != null && profile.valueOrNull == null && !profile.hasError;
    final days = daysTogether(now, since: since);
    // Not given yet: the count asks for it (About us → Together since);
    // read-only (paused, an ending) or About us off, it opens the calendar
    // like the rest of the card.
    final askSince =
        aboutUsOn &&
        since == null &&
        profile?.valueOrNull != null &&
        !profile!.valueOrNull!.readOnly;
    return CardInkWell(
      borderRadius: BorderRadiusTokens.floatingNavAll,
      // Anywhere but an event row (which opens that event) opens the
      // calendar.
      onTap: () => context.pushNamed('together'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              Spacing.md.w,
              Spacing.md,
              Spacing.xs.w,
              Spacing.sm,
            ),
            child: Row(
              children: [
                // The couple's count; Planning's countdowns share its look.
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child:
                        countLoading
                            ? const SchimmerSkeleton(
                              width: 96,
                              height: 36,
                              raduis: 8,
                            )
                            : Semantics(
                              button: askSince || since != null,
                              hint:
                                  askSince
                                      ? AppLocalizations.of(context)!.chat_togetherAddHint
                                      : since != null
                                      ? AppLocalizations.of(context)!.chat_togetherOpenHint
                                      : null,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap:
                                    askSince
                                        ? () => openAboutUsQuestion(
                                          context,
                                          AboutUsTarget.shared(relationshipId),
                                          AboutUsQuestion.together,
                                        )
                                        // Given: the count opens your time
                                        // together (owner 2026-12-08).
                                        : since != null
                                        ? () => Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder:
                                                (_) => TogetherSinceScreen(
                                                  relationshipId:
                                                      relationshipId,
                                                ),
                                          ),
                                        )
                                        : null,
                                child: AppDaysCount(
                                  key: const ValueKey('days-together'),
                                  count: days,
                                  top: AppLocalizations.of(context)!.chat_daysTop,
                                  bottom: AppLocalizations.of(context)!.chat_daysBottom,
                                ),
                              ),
                            ),
                  ),
                ),
                // More than the card lists: See all (owner 2026-12-12).
                TextButton(
                  onPressed: () => context.pushNamed('together'),
                  child: Text(more ? AppLocalizations.of(context)!.chat_seeAll : AppLocalizations.of(context)!.chat_calendar),
                ),
              ],
            ),
          ),
          for (var i = 0; i < items.length; i++)
            TogetherItemRow(
              item: items[i],
              me: me,
              partnerName: partnerName,
              coupleName: coupleName,
              lead: togetherCountdown(items[i].day, now),
              today: togetherIsToday(items[i].day, now),
              last: i == items.length - 1,
              onTap: () => openTogetherItem(context, items[i], relationshipId),
            ),
          Gap(Spacing.sm.h),
        ],
      ),
    );
  }
}
