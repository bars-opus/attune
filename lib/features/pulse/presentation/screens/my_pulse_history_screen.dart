// Subscriptions phase 3, Task 6: Your weeks. The reader's own private Pulse
// (Emotional safety) for about six months, newest first. Solo or Couples
// opens it; it never shows the partner's rows.
import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/feedback/empty_state.dart';
import 'package:attune/core/widgets/feedback/error_state.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/pulse/data/my_pulse_history_repository.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';
import 'package:attune/features/subscriptions/presentation/widgets/plus_mark.dart';
import 'package:attune/features/subscriptions/presentation/widgets/premium_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// One week's line: "Sunday, November 29, 2026 - 70".
String yourWeekLine(MyPulseWeek w) => MyDateFormat.join([
  MyDateFormat.toDate(w.weekEnding),
  '${w.emotionalSafety}',
]);

class MyPulseHistoryScreen extends ConsumerWidget {
  const MyPulseHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context)!;
    final allowed = ref.watch(premiumAccessProvider).allows(PremiumNeed.solo);
    final Widget body;
    if (!allowed) {
      body = Padding(
        padding: const EdgeInsets.all(Spacing.md),
        child: PremiumNotice(
          message: loc.pulse_yourWeeksLocked,
          need: PremiumNeed.solo,
        ),
      );
    } else {
      body = ref
          .watch(myPulseHistoryProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error:
                (_, __) => ErrorStateWidget(
                  onPrimaryAction: () => ref.invalidate(myPulseHistoryProvider),
                ),
            data:
                (weeks) =>
                    weeks.isEmpty
                        ? EmptyStateWidget(
                          type: EmptyStateType.custom,
                          icon: Icons.show_chart_rounded,
                          title: loc.pulse_yourWeeksTitle,
                          subtitle: loc.pulse_yourWeeksEmpty,
                        )
                        : _Weeks(weeks),
          );
    }
    return Scaffold(
      appBar: CircleAppBar(title: Text(loc.pulse_yourWeeksTitle)),
      body: SafeArea(
        child: AppContentWidth(maxWidth: ContentWidth.form, child: body),
      ),
    );
  }
}

class _Weeks extends StatelessWidget {
  const _Weeks(this.weeks);

  final List<MyPulseWeek> weeks;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(Spacing.md),
      children: [
        Text(
          AppLocalizations.of(context)!.pulse_yourWeeksIntro,
          style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: Spacing.md),
        for (final w in weeks)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
            child: Text(yourWeekLine(w), style: text.bodyLarge),
          ),
      ],
    );
  }
}

/// The entry under Your week on Pulse, shown only while subscriptions are
/// on: marked while locked; a tap asks for
/// Solo first (the paywall), then opens Your weeks.
class YourWeeksEntry extends ConsumerWidget {
  const YourWeeksEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(premiumAccessProvider);
    // Only while subscriptions are on: a feature shown free while they are
    // off would be locked later (spec §4.4, no retroactive locks).
    if (!access.showMarks) return const SizedBox.shrink();
    final marked = access.shouldMark(PremiumNeed.solo);
    final loc = AppLocalizations.of(context)!;
    return InfoRowWidget(
      title: loc.pulse_yourWeeksTitle,
      subtitle: loc.pulse_yourWeeksSubtitle,
      icon: Icons.show_chart_rounded,
      showAvatar: false,
      showDivider: false,
      disableTrailing: !marked,
      trailing:
          marked
              ? PlusMark(
                feature: loc.pulse_yourWeeksTitle,
                need: PremiumNeed.solo,
              )
              : null,
      onTap: () async {
        if (!await ensurePremium(context, ref, PremiumNeed.solo)) return;
        if (!context.mounted) return;
        await context.push(RouteNames.myPulse);
      },
    );
  }
}
