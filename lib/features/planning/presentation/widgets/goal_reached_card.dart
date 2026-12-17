// Reaching a goal (Planning workspace Round 5, plan
// docs/superpowers/plans/2026-12-05-planning-workspace-round5.md, Task 13):
// the petals once for each of you — whoever added the last bit — then a
// card at the top of the plan with "Share a win".
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/motion/petal_bloom.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/features/wins/presentation/share_win_sheet.dart';
import 'package:attune/features/wins/presentation/win_providers.dart';
import 'package:characters/characters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../data/planning_models.dart';
import '../planning_providers.dart';
import '../planning_workspace_flag.dart';
import 'planning_block_motion.dart';

/// "We reached: {title}" (in the app's language), cut at a whole character to Share a win's 80.
String planningWinTitle(AppLocalizations l, String title) {
  final full = l.planning_goalReachedWinTitle(title).characters;
  return full.length <= 80 ? full.toString() : full.take(80).toString();
}

/// Watches the plan for a goal reached that I haven't seen: the petals and a
/// haptic once per screen (none while quiet; none with reduce motion), the
/// server told I've seen it, then [GoalReachedCard] until closed.
class GoalReachedHost extends ConsumerStatefulWidget {
  const GoalReachedHost({super.key, required this.args});
  final PlanningEntryArgs args;

  @override
  ConsumerState<GoalReachedHost> createState() => _GoalReachedHostState();
}

class _GoalReachedHostState extends ConsumerState<GoalReachedHost> {
  bool _celebrated = false;
  bool _show = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(planningEntryProvider(widget.args), (_, next) => _check(next.valueOrNull),
        fireImmediately: true);
  }

  Future<void> _check(PlanningEntryDetail? d) async {
    if (_celebrated || d == null) return;
    final e = d.entry;
    if (e.isTemplate || e.celebratedAt == null || e.celebrationSeen) return;
    final r5 = await ref.read(planningWorkspaceR5Provider.future).catchError((_) => false);
    if (!r5 || !mounted || _celebrated) return;
    _celebrated = true;
    setState(() => _show = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!ref.read(isQuietProvider)) {
        ref.read(hapticsProvider).medium();
        showPetalBloom(context, origin: const Offset(0.5, 0.3));
      }
    });
    // Fire and forget: if it fails, it shows again next time.
    ref.read(planningEntryProvider(widget.args).notifier).markCelebrationSeen();
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox.shrink();
    final d = ref.watch(planningEntryProvider(widget.args)).valueOrNull;
    if (d == null) return const SizedBox.shrink();
    return PlanningBlockMotion(
      enter: true,
      child: GoalReachedCard(
        relationshipId: widget.args.relationshipId,
        title: d.entry.title,
        onClose: () => setState(() => _show = false),
      ),
    );
  }
}

/// "Goal reached": the couple's name and the plan, Share a win (when wins
/// are on) and Close.
class GoalReachedCard extends ConsumerWidget {
  const GoalReachedCard({super.key, required this.relationshipId, required this.title, required this.onClose});
  final String relationshipId;
  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final couple = coupleLabel(ref.watch(coupleNameProvider(relationshipId)).valueOrNull);
    final wins = ref.watch(winsEnabledProvider).valueOrNull ?? false;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: DecoratedBox(
        key: const ValueKey('goal-reached-card'),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(Spacing.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.md),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.planning_goalReachedTitle, style: theme.textTheme.titleMedium?.copyWith(color: scheme.onPrimaryContainer)),
            const Gap(Spacing.xs),
            Text(l.planning_goalReachedBody(couple, title),
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer)),
            const Gap(Spacing.sm),
            Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (wins)
                  AppButton(
                    label: l.planning_goalReachedShare,
                    onPressed: () => showShareWinSheet(
                      context,
                      relationshipId: relationshipId,
                      initialTitle: planningWinTitle(l, title),
                    ),
                  ),
                TextButton(onPressed: onClose, child: Text(l.planning_goalReachedClose)),
              ],
            ),
          ]),
        ),
      ),
    );
  }
}
