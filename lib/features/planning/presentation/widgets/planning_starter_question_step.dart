// One question when a plan starts from a template (owner 2026-12-06,
// docs/superpowers/specs/2026-12-06-plan-starter-questions-design.md).
//
// The New plan sheet's second step: the category's question. Create sends the
// answer (the server fills the new plan in the same call), Skip sends none
// (today's template), Back returns to the title.
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/app_date_range_picker.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

import '../../domain/planning_money.dart';
import '../../domain/planning_starter_questions.dart';
import '../planning_ui.dart';
import 'planning_block_picker.dart';
import 'progress_block_view.dart' show planningGoalKinds;

class PlanningStarterQuestionStep extends StatefulWidget {
  const PlanningStarterQuestionStep({
    super.key,
    required this.question,
    required this.currency,
    required this.onDone,
    required this.onBack,
  });

  final PlanningStarterQuestion question;

  /// The plan's currency: amounts are in it.
  final String currency;

  /// The answer to send, or null for none (Skip, "Not yet", an empty budget).
  final ValueChanged<Map<String, dynamic>?> onDone;
  final VoidCallback onBack;

  @override
  State<PlanningStarterQuestionStep> createState() =>
      _PlanningStarterQuestionStepState();
}

class _PlanningStarterQuestionStepState
    extends State<PlanningStarterQuestionStep> {
  final _amount = TextEditingController();
  String? _kind;
  int _perWeek = 3;
  late final _wheel = FixedExtentScrollController(initialItem: _perWeek - 1);
  DateTime? _date;
  DateTimeRange? _range;

  /// Create was tapped with nothing chosen.
  bool _tried = false;

  @override
  void dispose() {
    _amount.dispose();
    _wheel.dispose();
    super.dispose();
  }

  bool get _isMoney => widget.question is BudgetQuestion || _kind == 'money';

  int? _amountValue() {
    final text = _amount.text.trim();
    if (text.isEmpty) return null;
    final v =
        _isMoney
            ? parsePlanningMoney(text, widget.currency)
            : int.tryParse(text);
    return v == null || v <= 0 ? null : v;
  }

  void _create() {
    final Map<String, dynamic>? answer = switch (widget.question) {
      GoalQuestion() when _kind == null => null,
      GoalQuestion() => planningGoalAnswer(_kind!, switch (_kind) {
        'habit' => _perWeek,
        'money' || 'count' => _amountValue(),
        _ => null,
      }),
      DatesQuestion() =>
        _range == null ? null : planningDatesAnswer(_range!.start, _range!.end),
      DateQuestion() => _date == null ? null : planningDateAnswer(_date!),
      TimesAWeekQuestion() => planningTimesAWeekAnswer(_perWeek),
      // An empty budget: made as it is.
      BudgetQuestion() => switch (_amountValue()) {
        null => null,
        final v => planningBudgetAnswer(v),
      },
    };
    // A goal's kind, a date: Create needs it (Skip doesn't).
    final needsChoice = switch (widget.question) {
      GoalQuestion() || DatesQuestion() || DateQuestion() => true,
      _ => false,
    };
    if (answer == null && needsChoice) {
      setState(() => _tried = true);
      return;
    }
    widget.onDone(answer);
  }

  Future<void> _pickRange() async {
    final now = DateUtils.dateOnly(DateTime.now());
    final r = await showAppDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10, 12, 31),
      initialDateRange: _range,
      helpText: 'Your dates',
    );
    if (r != null && mounted) {
      setState(() {
        _range = r;
        _tried = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final d = await pickPlanningDate(
      context,
      initial: _date,
      onChanged: (d) => setState(() => _date = d),
    );
    if (mounted) {
      setState(() {
        _date = d;
        _tried = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Tap outside a field: the keyboard goes.
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BottomSheetHeader(
            title: 'New plan',
            actionLabel: 'Create',
            onPressed: _create,
          ),
          Expanded(
            child: SingleChildScrollView(
              // The sheet doesn't resize for the keyboard: room to scroll the
              // field clear of it (final review I2).
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Gap(Spacing.sm),
                  Semantics(
                    header: true,
                    child: Text(
                      widget.question.prompt,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Gap(Spacing.md),
                  ..._body(scheme),
                  if (_tried) ...[
                    const Gap(Spacing.sm),
                    // Heard when it appears (final review M5).
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        'Choose one, or tap Skip',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.error,
                        ),
                      ),
                    ),
                  ],
                  const Gap(Spacing.md),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: widget.onBack,
                        icon: const Icon(Icons.arrow_back_rounded),
                        label: const Text('Back'),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => widget.onDone(null),
                        child: const Text('Skip'),
                      ),
                    ],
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

  List<Widget> _body(ColorScheme scheme) => switch (widget.question) {
    GoalQuestion() => [
      _choices(scheme, [
        for (final k in planningGoalKinds)
          (option: k, selected: _kind == k.id, onTap: () => _chooseKind(k.id)),
      ]),
      if (_kind == 'money' || _kind == 'count') ...[
        const Gap(Spacing.md),
        _amountField(
          label: _kind == 'money' ? 'How much?' : 'How many?',
          hint:
              _kind == 'money'
                  ? planningMoneyHint(widget.currency, 1000)
                  : '12',
        ),
      ],
      if (_kind == 'habit') ...[const Gap(Spacing.md), _timesAWeek(scheme)],
    ],
    DatesQuestion() => [
      _choices(scheme, [
        (
          option: PlanningLinkOption(
            id: 'known',
            title: 'I know them',
            subtitle: _range == null ? 'Pick the dates' : _rangeText(_range!),
            icon: Icons.date_range_rounded,
          ),
          selected: _range != null,
          onTap: _pickRange,
        ),
        (
          option: const PlanningLinkOption(
            id: 'later',
            title: 'Not yet',
            subtitle: 'Choose them together in the plan',
            icon: Icons.schedule_rounded,
          ),
          selected: false,
          onTap: () => widget.onDone(null),
        ),
      ]),
    ],
    DateQuestion(:final label) => [
      _choices(scheme, [
        (
          option: PlanningLinkOption(
            id: 'date',
            title: label,
            subtitle:
                _date == null ? 'Pick the date' : MyDateFormat.toDate(_date!),
            icon: Icons.event_rounded,
          ),
          selected: _date != null,
          onTap: _pickDate,
        ),
      ]),
    ],
    TimesAWeekQuestion() => [_timesAWeek(scheme)],
    BudgetQuestion() => [
      _amountField(
        label: 'Budget',
        hint: planningMoneyHint(widget.currency, 100),
      ),
    ],
  };

  void _chooseKind(String id) => setState(() {
    // A new kind starts fresh; the habit wheel reappears on 3, so the
    // value sent is the one shown (final review I1).
    if (_kind != id) {
      _amount.clear();
      _perWeek = 3;
    }
    _kind = id;
    _tried = false;
  });

  String _rangeText(DateTimeRange r) =>
      DateUtils.isSameDay(r.start, r.end)
          ? MyDateFormat.toDateShort(r.start)
          : '${MyDateFormat.toDateShort(r.start)} to ${MyDateFormat.toDateShort(r.end)}';

  /// The choices on one flat card, as the app's link picker shows them.
  Widget _choices(
    ColorScheme scheme,
    List<({PlanningLinkOption option, bool selected, VoidCallback onTap})> rows,
  ) => CardInkWell(
    elevation: 0,
    semanticContainer: false,
    margin: EdgeInsets.zero,
    padding: const EdgeInsets.symmetric(
      horizontal: Spacing.md,
      vertical: Spacing.lg,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, r) in rows.indexed)
          InfoRowWidget(
            icon: r.option.icon,
            showAvatar: false,
            iconSize: 20,
            iconColor: scheme.primary,
            title: r.option.title,
            subtitle: r.option.subtitle,
            showDivider: i < rows.length - 1,
            trailing:
                r.selected
                    ? Icon(
                      Icons.check_rounded,
                      color: scheme.primary,
                      semanticLabel: 'Selected',
                    )
                    : const SizedBox.shrink(),
            onTap: r.onTap,
          ),
      ],
    ),
  );

  Widget _amountField({required String label, required String hint}) =>
      AppTextFormField(
        key: const ValueKey('starter-amount'),
        controller: _amount,
        label: label,
        hintText: hint,
        suffixText: _isMoney ? widget.currency : null,
        keyboardType: TextInputType.numberWithOptions(decimal: _isMoney),
        inputFormatters: [
          FilteringTextInputFormatter.allow(
            RegExp(_isMoney ? r'[0-9.,]' : r'[0-9]'),
          ),
        ],
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => _create(),
      );

  /// 1 to 7, on the app's wheel.
  Widget _timesAWeek(ColorScheme scheme) => CardInkWell(
    elevation: 0,
    semanticContainer: false,
    margin: EdgeInsets.zero,
    padding: const EdgeInsets.symmetric(
      horizontal: Spacing.md,
      vertical: Spacing.sm,
    ),
    child: Semantics(
      label: 'Times a week',
      value: '$_perWeek',
      child: SizedBox(
        key: const ValueKey('starter-per-week'),
        height: 150,
        child: CupertinoPicker(
          itemExtent: 40,
          scrollController: _wheel,
          onSelectedItemChanged: (i) => setState(() => _perWeek = i + 1),
          children: [
            for (var n = 1; n <= 7; n++)
              Center(
                child: Text(
                  n == 1 ? 'Once a week' : '$n times a week',
                  style: TextStyle(color: scheme.onSurface),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
