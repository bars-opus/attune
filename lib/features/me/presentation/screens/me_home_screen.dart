import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:attune/core/ui/text/allow_large_text.dart';
import 'package:attune/features/me/presentation/me_providers.dart';
import 'package:attune/features/me/presentation/widgets/dating_slot.dart';
import 'package:attune/features/me/presentation/widgets/first_action_card.dart';
import 'package:attune/features/me/presentation/widgets/journal_reminder_row.dart';
import 'package:attune/features/me/presentation/widgets/me_home_skeleton.dart';
import 'package:attune/features/me/presentation/widgets/more_ways_sheet.dart';
import 'package:attune/features/me/presentation/widgets/your_space_section.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/features/onboarding/presentation/providers/home_state_providers.dart';
import 'package:attune/features/relationships/presentation/widgets/relationship_lifecycle_card.dart';
import 'package:attune/features/subscriptions/presentation/widgets/plan_note_card.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The Me home (Spec 1 §3.10): Tab 2 on Dating and Just for me. "Your
/// space": the lifecycle card while an ending's window is open (§3.12), the
/// Dating slot on the Dating path (from the live answer only, D20), J1,
/// Journal, Quizzes, Healing, and J4.
class MeHomeScreen extends StatelessWidget {
  const MeHomeScreen({super.key, required this.home});

  final HomeSnapshot home;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    // Couples' home look (owner 2026-12-15): its grey, its app bar with the
    // menu circle, and curved white cards.
    return AllowLargeText(
      child: Scaffold(
        backgroundColor: colorScheme.neutral,
        appBar: CircleAppBar(
          backgroundColor: colorScheme.neutral,
          automaticallyImplyLeading: false,
          centerTitle: false,
          // No title (owner 2026-12-15): the cards say what this is.
          actions: [
            CircleIconButton(
              icon: Icons.menu,
              tooltip: loc.flow_settingsTooltip,
              onPressed: () => context.pushNamed('settings'),
            ),
          ],
        ),
        body: SafeArea(
          // The screen's own shape until Dating's first read lands (owner
          // 2026-12-16), so the page arrives at once, not card by card.
          child: Consumer(
            builder: (context, ref, list) =>
                home.path == AppPath.dating && datingSlotLoading(ref)
                    ? const MeHomeSkeleton()
                    : list!,
            child: ListView(
            padding: AppContentWidth.padded(
              context,
              const EdgeInsets.all(Spacing.md),
            ),
            children: [
              if (home.link == LinkState.endedWindow)
                const RelationshipLifecycleCard(),
              // Subscriptions phase 4 (§6): a Couples cover that ended.
              const PlanNotesSlot(),
              if (home.path == AppPath.dating) DatingSlot(home: home),
              const FirstActionCard(),
              // Journal is in the Personal journal card while that shows
              // (owner 2026-12-15); once it goes, back in the grid, so the
              // journal is always a tap away.
              Consumer(
                builder: (context, ref, _) {
                  final first = ref.watch(firstActionInputsProvider);
                  final cardShown =
                      first.hasNote == false && first.hasQuiz == false;
                  return YourSpaceSection(
                    showJournal: !cardShown,
                    extraRows: [
                      // W3c: J3, then J4.
                      const JournalReminderRow(),
                      MoreWaysRow(home: home),
                    ],
                  );
                },
              ),
              const SizedBox(height: Spacing.xxl * 2),
            ],
          ),
          ),
        ),
      ),
    );
  }
}
