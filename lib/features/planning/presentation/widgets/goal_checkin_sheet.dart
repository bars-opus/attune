// "How's it going?" (Planning workspace Round 5, plan
// docs/superpowers/plans/2026-12-05-planning-workspace-round5.md, Task 12):
// one line about this week and a feeling, kept as the goal's story for both
// of you. Mine for this week can be edited or taken back.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/dictation/dictation_machine.dart'
    show DictationStopReason;
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/widgets/app_filer_chip.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../data/planning_models.dart';
import '../../domain/code_point_limit.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';

/// How a feeling reads, with its face.
String planningFeelingLabel(AppLocalizations l, PlanningFeeling f) => switch (f) {
  PlanningFeeling.great => l.planning_goalFeelingGreat,
  PlanningFeeling.good => l.planning_goalFeelingGood,
  PlanningFeeling.okay => l.planning_goalFeelingOkay,
  PlanningFeeling.hard => l.planning_goalFeelingHard,
};

/// The face alone, for the story.
String planningFeelingEmoji(PlanningFeeling f) => switch (f) {
  PlanningFeeling.great => '😄',
  PlanningFeeling.good => '🙂',
  PlanningFeeling.okay => '😐',
  PlanningFeeling.hard => '😕',
};

/// Opens the sheet; [mine] fills it in to edit (and offers Delete).
Future<void> showGoalCheckinSheet(
  BuildContext context, {
  required PlanningEntryArgs args,
  required PlanningBlock block,
  PlanningGoalCheckin? mine,
}) => BottomSheetUtils.showDocumentationBottomSheet<void>(
  context: context,
  backgroundColor: Theme.of(context).colorScheme.neutral,
  widget: GoalCheckinSheet(args: args, block: block, mine: mine),
);

class GoalCheckinSheet extends ConsumerStatefulWidget {
  const GoalCheckinSheet({
    super.key,
    required this.args,
    required this.block,
    this.mine,
  });
  final PlanningEntryArgs args;
  final PlanningBlock block;
  final PlanningGoalCheckin? mine;

  @override
  ConsumerState<GoalCheckinSheet> createState() => _GoalCheckinSheetState();
}

class _GoalCheckinSheetState extends ConsumerState<GoalCheckinSheet> {
  late final _line = DictationTextEditingController(
    text: widget.mine?.line,
    maxCodePoints: 140,
  );
  late PlanningFeeling? _feeling = widget.mine?.feeling;
  bool _busy = false;

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  String get _text => _line.text.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
  bool get _valid => _text.isNotEmpty && _feeling != null;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) popPlanningSheet<void>(context, null);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showPlanningError(context, e);
      }
    }
  }

  void _save() {
    _line.keepDictatedWords(DictationStopReason.submitted);
    if (!_valid) return;
    final ctl = ref.read(planningEntryProvider(widget.args).notifier);
    _run(
      () =>
          ctl.saveGoalCheckin(widget.block.id, line: _text, feeling: _feeling!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final mine = widget.mine;
    // A tap on any blank part of the sheet puts the keyboard away.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BottomSheetHeader(title: l.planning_goalCheckinTitle),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextFormField(
                    controller: _line,
                    dictation: true,
                    label: l.planning_goalCheckinLabel,
                    hintText: l.planning_goalCheckinHint,
                    maxLines: 1,
                    maxLength: 140,
                    textInputAction: TextInputAction.done,
                    // One line: a pasted newline becomes a space.
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(
                        RegExp(r'[\r\n]'),
                        replacementString: ' ',
                      ),
                      CodePointLengthFormatter(140),
                    ],
                    labelColor: theme.colorScheme.onSurface.withValues(
                      alpha: 0.6,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const Gap(Spacing.md),
                  Wrap(
                    spacing: Spacing.sm,
                    runSpacing: Spacing.sm,
                    children: [
                      for (final f in PlanningFeeling.values)
                        Semantics(
                          selected: _feeling == f,
                          button: true,
                          child: AppFilterChip(
                            label: planningFeelingLabel(l, f),
                            selected: _feeling == f,
                            onSelected: (_) => setState(() => _feeling = f),
                          ),
                        ),
                    ],
                  ),
                  const Gap(Spacing.lg),
                  AppButton(
                    label: l.commonSave,
                    isLoading: _busy,
                    isDisabled: !_valid,
                    onPressed: _save,
                  ),
                  if (mine != null)
                    TextButton(
                      onPressed:
                          _busy
                              ? null
                              : () => _run(
                                () => ref
                                    .read(
                                      planningEntryProvider(
                                        widget.args,
                                      ).notifier,
                                    )
                                    .deleteGoalCheckin(mine.id),
                              ),
                      child: Text(
                        l.planning_goalCheckinDelete,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  const Gap(Spacing.md),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
