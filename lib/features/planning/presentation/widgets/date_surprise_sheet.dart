/// Round 7 (plan docs/superpowers/plans/2026-12-05-planning-workspace-round7.md):
/// Surprise us — one of the couple's matched date ideas at random — and
/// "Plan this date", which turns an idea into a plan from the Date nights
/// template. The pick stays on this phone: nothing is sent to the partner
/// until a plan is made.
library;

import 'package:attune/features/planning/presentation/widgets/planning_skeletons.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:uuid/uuid.dart';

import '../../data/planning_error.dart';
import '../../data/planning_models.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';
import '../screens/planning_entry_screen.dart';

/// A plan's longest title.
const _titleChars = 120;

/// Makes a plan titled [title] from the category's template, then opens it.
/// Errors show as Planning's own.
Future<void> planDateFromIdea(
  BuildContext context,
  WidgetRef ref, {
  required String relationshipId,
  required String categoryId,
  required String title,
  String? categoryName,
}) async {
  final name = String.fromCharCodes(title.trim().runes.take(_titleChars));
  try {
    final detail = await ref
        .read(planningRepositoryProvider)
        .createEntry(
          id: const Uuid().v4(),
          categoryId: categoryId,
          title: name,
          useTemplate: true,
          currency: planningDeviceCurrency(),
        );
    ref.invalidate(
      planningEntriesProvider((
        relationshipId: relationshipId,
        categoryId: categoryId,
        group: 'open',
      )),
    );
    if (!context.mounted) return;
    await Navigator.of(context).push(
      planningRoute(
        PlanningEntryScreen(
          relationshipId: relationshipId,
          entryId: detail.entry.id,
          categoryId: categoryId,
          categoryName: categoryName,
        ),
      ),
    );
  } catch (e) {
    if (context.mounted) showPlanningError(context, e);
  }
}

/// Opens Surprise us. "Plan this date" closes the sheet and makes the plan.
Future<void> showDateSurpriseSheet(
  BuildContext context,
  WidgetRef ref, {
  required String relationshipId,
  required String categoryId,
  String? categoryName,
}) async {
  final idea =
      await BottomSheetUtils.showDocumentationBottomSheet<PlanningItem>(
        context: context,
        showButtons: false,
        widget: _DateSurpriseSheet(categoryId: categoryId),
      );
  if (idea == null || !context.mounted) return;
  await planDateFromIdea(
    context,
    ref,
    relationshipId: relationshipId,
    categoryId: categoryId,
    title: idea.text,
    categoryName: categoryName,
  );
}

class _DateSurpriseSheet extends ConsumerStatefulWidget {
  const _DateSurpriseSheet({required this.categoryId});
  final String categoryId;

  @override
  ConsumerState<_DateSurpriseSheet> createState() => _DateSurpriseSheetState();
}

class _DateSurpriseSheetState extends ConsumerState<_DateSurpriseSheet> {
  PlanningItem? _idea;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _pick();
  }

  Future<void> _pick({String? skip}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final idea = await ref
          .read(planningRepositoryProvider)
          .surpriseDate(widget.categoryId, skip: skip);
      if (mounted) {
        setState(() {
          _idea = idea;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  Widget _body(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (_loading && _idea == null) {
      return const Padding(
        key: ValueKey('surprise-loading'),
        padding: Spacing.allMd,
        // An idea's card on its way: its name and its note.
        child: PlanningRowsCardSkeleton(rows: [0.6], label: 'Finding a date idea'),
      );
    }
    if (_error != null) {
      return Column(
        key: const ValueKey('surprise-error'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            planningErrorMessage(mapPlanningError(_error!)),
            style: TextStyle(color: scheme.outline),
          ),
          TextButton(
            onPressed: () => _pick(skip: _idea?.id),
            child: const Text('Try again'),
          ),
        ],
      );
    }
    final idea = _idea;
    if (idea == null) {
      return Padding(
        key: const ValueKey('surprise-none'),
        padding: const EdgeInsets.symmetric(vertical: Spacing.md),
        child: Text(
          'No matches right now.',
          style: theme.textTheme.bodyLarge?.copyWith(color: scheme.outline),
        ),
      );
    }
    final note = idea.details.notes;
    return Column(
      key: ValueKey('surprise-${idea.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(idea.text, style: theme.textTheme.headlineSmall),
        if (note != null && note.trim().isNotEmpty) ...[
          const Gap(Spacing.xs),
          Text(
            note,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final idea = _idea;
    final showActions = _error == null && idea != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BottomSheetHeader(
          title: 'Surprise us',
          actionLabel: 'Close',
          onPressed: () => popPlanningSheet<PlanningItem>(context),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Spacing.md,
              0,
              Spacing.md,
              Spacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The idea swaps in place: it rises in, or only fades with
                // reduce motion.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  switchInCurve: Curves.easeOutCubic,
                  layoutBuilder:
                      (current, previous) => Stack(
                        alignment: AlignmentDirectional.topStart,
                        children: [...previous, if (current != null) current],
                      ),
                  transitionBuilder: (child, animation) {
                    final fade = FadeTransition(
                      opacity: animation,
                      child: child,
                    );
                    if (reduceMotion) return fade;
                    return SlideTransition(
                      position: Tween(
                        begin: const Offset(0, 0.15),
                        end: Offset.zero,
                      ).animate(animation),
                      child: fade,
                    );
                  },
                  child: _body(context),
                ),
                if (showActions) ...[
                  const Gap(Spacing.lg),
                  Wrap(
                    spacing: Spacing.sm,
                    runSpacing: Spacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AppButton(
                        label: 'Plan this date',
                        iconData: Icons.event_available_rounded,
                        onPressed:
                            _loading
                                ? null
                                : () => popPlanningSheet<PlanningItem>(
                                  context,
                                  idea,
                                ),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.casino_outlined),
                        label: const Text('Another'),
                        onPressed: _loading ? null : () => _pick(skip: idea.id),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
