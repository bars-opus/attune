// "Done shopping" (Planning workspace Round 3, plan
// docs/superpowers/plans/2026-12-05-planning-workspace-round3.md, Task 7):
// what the shop came to, and whether to log it as a shared expense.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

import '../../data/planning_models.dart';
import '../../domain/planning_money.dart';
import '../planning_ui.dart';

/// What Done answers: the total ([log] true) or nothing logged.
typedef DoneShopping = ({int? totalMinor, bool log});

/// Asks what the shop came to. [suggestedMinor]: the estimate of what was
/// ticked on this trip (0 leaves the field empty). Put away: null.
Future<DoneShopping?> showDoneShoppingSheet(
  BuildContext context, {
  required int suggestedMinor,
  required String currency,
  required PlanningShopTarget? target,
}) => BottomSheetUtils.showDocumentationBottomSheet<DoneShopping>(
  context: context,
  backgroundColor: Theme.of(context).colorScheme.neutral,
  widget: DoneShoppingSheet(suggestedMinor: suggestedMinor, currency: currency, target: target),
);

class DoneShoppingSheet extends StatefulWidget {
  const DoneShoppingSheet({super.key, required this.suggestedMinor, required this.currency, required this.target});

  final int suggestedMinor;
  final String currency;
  final PlanningShopTarget? target;

  @override
  State<DoneShoppingSheet> createState() => _DoneShoppingSheetState();
}

class _DoneShoppingSheetState extends State<DoneShoppingSheet> {
  late final _total = TextEditingController(
    text:
        widget.suggestedMinor > 0
            ? formatPlanningMoney(widget.suggestedMinor, widget.currency).replaceAll(RegExp(r'[^0-9.,]'), '')
            : '',
  );
  late bool _log = widget.suggestedMinor > 0;
  bool _switchTouched = false;
  bool _tried = false;

  int? get _minor => parsePlanningMoney(_total.text, widget.currency);

  String? _error(AppLocalizations l) =>
      _tried && _log && (_minor == null || _minor! < 1) ? l.planning_doneShoppingTotalError : null;

  @override
  void dispose() {
    _total.dispose();
    super.dispose();
  }

  void _done() {
    if (_log && (_minor == null || _minor! < 1)) {
      setState(() => _tried = true);
      return;
    }
    popPlanningSheet<DoneShopping>(context, (totalMinor: _log ? _minor : null, log: _log));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final target = widget.target;
    // With no trip (started offline) the server picks: no claim either way.
    final where = target == null
        ? l.planning_doneShoppingGoesUnknown
        : target.homeBills
        ? l.planning_doneShoppingGoesBills(target.title)
        : l.planning_doneShoppingGoesPlan;
    // A tap on any blank part of the sheet puts the keyboard away.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BottomSheetHeader(title: l.planning_doneShoppingTitle, actionLabel: l.commonDone, onPressed: _done),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextFormField(
                    controller: _total,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                    label: l.planning_doneShoppingTotalLabel,
                    hintText: planningMoneyHint(widget.currency),
                    suffixText: widget.currency,
                    labelColor: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    errorText: _error(l),
                    onChanged:
                        (_) => setState(() {
                          // Typing a total means logging it, unless you said no.
                          if (!_switchTouched) _log = (_minor ?? 0) > 0;
                        }),
                  ),
                  const Gap(Spacing.sm),
                  MergeSemantics(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
                      child: Row(
                        children: [
                          Expanded(child: Text(l.planning_doneShoppingLog, style: theme.textTheme.bodyLarge)),
                          Switch.adaptive(
                            value: _log,
                            onChanged:
                                (v) => setState(() {
                                  _switchTouched = true;
                                  _log = v;
                                }),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_log)
                    Text(where, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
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
