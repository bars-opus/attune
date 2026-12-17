// The New plan sheet (owner 2026-12-06), on the app's stepped sheet
// (owner 2026-12-08: the same look as Log a moment): steps that slide
// across, the sheet's height moving with each slide.
//
//   1. The title, and Use template / Start blank.
//   2. The template's question (docs/superpowers/specs/
//      2026-12-06-plan-starter-questions-design.md), when it has one.
//   3. Goals only: the detail for the kind chosen (an amount, a number,
//      times a week). Trips: where. Events: when's the day (owner
//      2026-12-08), after "What are you celebrating?".
//
// The header's button says Next until the last step, then Create; its
// back arrow goes a step back. Skip sits under the question and makes the
// plan from the template as it is. The server fills the plan from the
// answer in the same create call.
import 'package:attune/features/planning/domain/planning_title_hint.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/dictation/dictation_machine.dart'
    show DictationStopReason;
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/app_date_range_picker.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/core/widgets/stepped_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

import '../../data/planning_models.dart';
import '../../domain/code_point_limit.dart';
import '../../domain/date_idea_library.dart';
import '../../domain/planning_event_type.dart';
import '../../domain/planning_money.dart';
import '../../domain/planning_starter_questions.dart';
import '../planning_ui.dart';
import 'planning_block_picker.dart';
import 'planning_event_type_grid.dart';
import 'place_block_view.dart' show showPlanningPlacePicker;
import 'progress_block_view.dart' show planningGoalKinds;
import 'package:attune/features/subscriptions/presentation/widgets/plus_mark.dart';

/// What the sheet resolves to; null when dismissed.
/// [idea]: a library date idea picked from the title's suggestions (Date
/// nights); its description and things to do go into the plan.
typedef PlanningNewPlanDraft =
    ({
      String title,
      bool useTemplate,
      Map<String, dynamic>? answers,
      DateIdea? idea,
    });

Future<PlanningNewPlanDraft?> showPlanningNewPlanSheet(
  BuildContext context, {
  required String? templateKey,
  required String currency,
  bool dateIdeas = false,
  VoidCallback? onBrowseIdeas,
  bool templateLocked = false,
  Future<bool> Function(BuildContext context)? unlockTemplate,
}) => showSteppedSheet<PlanningNewPlanDraft>(
  context,
  builder:
      (_) => PlanningNewPlanSheet(
        templateKey: templateKey,
        currency: currency,
        dateIdeas: dateIdeas,
        onBrowseIdeas: onBrowseIdeas,
        templateLocked: templateLocked,
        unlockTemplate: unlockTemplate,
      ),
);

class PlanningNewPlanSheet extends StatefulWidget {
  const PlanningNewPlanSheet({
    super.key,
    required this.templateKey,
    required this.currency,
    this.dateIdeas = false,
    this.onBrowseIdeas,
    this.templateLocked = false,
    this.unlockTemplate,
  });

  /// Subscriptions phase 3: a plan from the template needs Couples. Locked,
  /// the sheet starts on "Start blank" and "Use template" carries the Plus
  /// mark; choosing it runs [unlockTemplate] (the paywall) first.
  final bool templateLocked;
  final Future<bool> Function(BuildContext context)? unlockTemplate;

  /// Date nights (owner 2026-12-07): the title suggests library ideas.
  final bool dateIdeas;

  /// "Need an idea? Browse ideas": the sheet closes, then this runs.
  final VoidCallback? onBrowseIdeas;

  /// Picks the question (none for a category without one).
  final String? templateKey;

  /// The plan's currency: amounts are in it.
  final String currency;

  @override
  State<PlanningNewPlanSheet> createState() => _PlanningNewPlanSheetState();
}

class _PlanningNewPlanSheetState extends State<PlanningNewPlanSheet> {
  // A mic in the title (dictation, plan 2026-12-03).
  final _title = DictationTextEditingController(maxCodePoints: 120);
  final _amount = TextEditingController();
  // A goal's "so far" (2026-12-06).
  final _current = TextEditingController();
  final _amountFocus = FocusNode();
  final _steps = SteppedSheetController();
  late final PlanningStarterQuestion? _question = planningStarterQuestion(
    widget.templateKey,
  );

  late bool _useTemplate = !widget.templateLocked;
  late bool _templateLocked = widget.templateLocked;

  /// Next was tapped with no title (page 1) or nothing chosen (page 2).
  bool _triedTitle = false;
  bool _triedChoice = false;

  // The answer as it is built.
  String? _kind;
  int _perWeek = 3;
  FixedExtentScrollController _wheel = FixedExtentScrollController(
    initialItem: 2,
  );
  DateTime? _date;

  /// A goal's target date: three months out until they pick one.
  DateTime _goalDate = planningGoalDefaultDate(DateTime.now());
  DateTimeRange? _range;
  bool _notYet = false;

  /// Events: the kind of day (its day is [_date]).
  PlanningEventType? _eventType;

  /// Where a trip goes (Trips' third page), when they've picked it.
  PlanningPlace? _place;

  /// The library idea picked from the title's suggestions; cleared when
  /// the title no longer is its name.
  DateIdea? _idea;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _current.dispose();
    _amountFocus.dispose();
    _wheel.dispose();
    super.dispose();
  }

  // ---- pages ----

  bool get _asks => _useTemplate && _question != null;

  /// Goals' third page: a detail to give for the kind.
  /// Every kind has one (owner 2026-12-06): the amount or number with how
  /// far along, and the target date; steps, the date; a habit, times a week.
  bool get _hasDetail => _question is GoalQuestion && _kind != null;

  /// Trips' third page: where they're going, after the dates (owner
  /// 2026-12-06), whether or not they know the dates.
  bool get _asksWhere =>
      _question is DatesQuestion && planningAsksWhere(widget.templateKey);

  /// Events' third page: when's the day.
  bool get _asksWhen => _question is EventQuestion;

  /// The dates when known, and (Trips' last page) where it goes.
  Map<String, dynamic>? _tripAnswer({required bool withPlace}) =>
      planningTripAnswer(
        start: _range?.start,
        end: _range?.end,
        place: withPlace ? _place : null,
      );

  void _pop(Map<String, dynamic>? answers) =>
      popPlanningSheet<PlanningNewPlanDraft>(context, (
        title: _title.text.trim(),
        useTemplate: _useTemplate,
        answers: _asks ? answers : null,
        idea: _useTemplate ? _idea : null,
      ));

  // ---- each step's Next / Create (false: stay on the step) ----

  bool _titleNext() {
    // Any Next (a screen reader's too): the words heard land first.
    _title.keepDictatedWords(DictationStopReason.submitted);
    if (_title.text.trim().isEmpty) {
      setState(() => _triedTitle = true);
      return false;
    }
    if (_asks) return true;
    _pop(null);
    return false;
  }

  bool _questionNext() {
    bool choose() {
      setState(() => _triedChoice = true);
      return false;
    }

    switch (_question!) {
      case GoalQuestion():
        return _kind == null ? choose() : true;
      case DatesQuestion():
        if (_range == null && !_notYet) return choose();
        if (_asksWhere) return true;
        _pop(_tripAnswer(withPlace: false));
      case DateQuestion():
        if (_date == null) return choose();
        _pop(planningDateAnswer(_date!));
      case EventQuestion():
        return _eventType == null ? choose() : true;
      case TimesAWeekQuestion():
        _pop(planningTimesAWeekAnswer(_perWeek));
      case BudgetQuestion():
        // An empty budget: made as it is.
        final v = _amountValue();
        _pop(v == null ? null : planningBudgetAnswer(v));
    }
    return false;
  }

  /// The third step's Create.
  bool _lastNext() {
    if (_asksWhere) {
      _pop(_tripAnswer(withPlace: true));
    } else if (_asksWhen) {
      // Not sure of the day yet: made without it.
      _pop(planningEventAnswer(_eventType!.key, _date));
    } else {
      _pop(
        planningGoalAnswer(
          _kind!,
          _kind == 'habit' ? _perWeek : _amountValue(),
          current: _amountValue(_current),
          date: _goalDate,
        ),
      );
    }
    return false;
  }

  // ---- the answer's pieces ----

  bool get _isMoney => _question is BudgetQuestion || _kind == 'money';

  int? _amountValue([TextEditingController? field]) {
    final text = (field ?? _amount).text.trim();
    if (text.isEmpty) return null;
    final v =
        _isMoney
            ? parsePlanningMoney(text, widget.currency)
            : int.tryParse(text);
    return v == null || v <= 0 ? null : v;
  }

  void _chooseKind(String id) => setState(() {
    if (_kind != id) {
      // A new kind starts fresh: no amount, the wheel back on 3.
      _amount.clear();
      _current.clear();
      _perWeek = 3;
      _wheel.dispose();
      _wheel = FixedExtentScrollController(initialItem: 2);
    }
    _kind = id;
    _triedChoice = false;
  });

  Future<void> _pickRange() async {
    final now = DateUtils.dateOnly(DateTime.now());
    final r = await showAppDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10, 12, 31),
      initialDateRange: _range,
      helpText: AppLocalizations.of(context)!.planning_newPlanDatesHelp,
    );
    if (r != null && mounted) {
      setState(() {
        _range = r;
        _notYet = false;
        _triedChoice = false;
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
        _triedChoice = false;
      });
    }
  }

  // ---- build ----

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final q = _question;
    // Arriving on a step: no "choose one" left from before.
    void fresh() {
      if (_triedChoice) setState(() => _triedChoice = false);
    }

    final steps = <SheetStep>[
      SheetStep(
        id: 'title',
        // No title on the first step (owner 2026-12-12): the sheet opens
        // from New plan, so it says itself.
        title: '',
        // As tall as the title and the template choice, with the keyboard's
        // room under them from the start, like the chat's plan caption
        // (owner 2026-12-12): the keyboard never changes its height.
        keyboardRoom: true,
        onNext: _titleNext,
        child: _titlePage(context),
      ),
      if (_asks)
        SheetStep(
          id: 'question',
          title: q!.prompt(l),
          tall: q is BudgetQuestion,
          onNext: _questionNext,
          onArrive: fresh,
          child: _questionPage(context),
        ),
      if (_asks && _hasDetail)
        SheetStep(
          id: 'detail',
          title: _detailPrompt,
          tall: _kind == 'money' || _kind == 'count',
          onNext: _lastNext,
          onArrive: fresh,
          child: _detailPage(context),
        ),
      if (_asks && _asksWhere)
        SheetStep(
          id: 'where',
          title: l.planning_newPlanWhereTitle,
          onNext: _lastNext,
          onArrive: fresh,
          child: _wherePage(context),
        ),
      if (_asks && _asksWhen)
        SheetStep(
          id: 'when',
          title: _eventType?.whenPrompt(l) ?? l.planning_newPlanWhenTitle,
          onNext: _lastNext,
          onArrive: fresh,
          child: _whenPage(context),
        ),
    ];
    // Goals' detail step comes once a kind is chosen: until then the
    // question still says Next.
    final waitsForKind = _asks && q is GoalQuestion && _kind == null;
    final last = steps.length - 1;
    return SteppedSheet(
      controller: _steps,
      steps: [
        for (final (i, st) in steps.indexed)
          SheetStep(
            id: st.id,
            title: st.title,
            tall: st.tall,
            keyboardRoom: st.keyboardRoom,
            onNext: st.onNext,
            onArrive: st.onArrive,
            actionLabel:
                i == last && !waitsForKind
                    ? l.planning_newPlanCreate
                    : l.planning_newPlanNext,
            child: st.child,
          ),
      ],
    );
  }

  Widget _titlePage(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppTextFormField(
        controller: _title,
        dictation: true,
        autofocus: true,
        label: l.planning_newPlanTitleLabel,
        // An example that fits this kind of plan (owner 2026-12-12).
        hintText: planningTitleHint(l, widget.templateKey),
        labelColor: Theme.of(
          context,
        ).colorScheme.onSurface.withValues(alpha: 0.6),
        errorText:
            _triedTitle && _title.text.trim().isEmpty
                ? l.planning_newPlanTitleError
                : null,
        textInputAction: TextInputAction.done,
        inputFormatters: [CodePointLengthFormatter(120)],
        buildCounter: codePointCounter(_title, 120),
        textCapitalization: TextCapitalization.sentences,
        onChanged:
            (_) => setState(() {
              final idea = _idea;
              if (idea != null &&
                  dateIdeaNameKey(_title.text) != dateIdeaNameKey(idea.title(AppLocalizations.of(context)!))) {
                _idea = null;
              }
            }),
        onFieldSubmitted: (_) => _steps.next(),
      ),
      if (widget.dateIdeas) ..._ideaHelp(context),
      const Gap(Spacing.sm),
      SegmentedButton<bool>(
        segments: [
          ButtonSegment(
            value: true,
            label:
                _templateLocked
                    ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(l.planning_newPlanUseTemplate),
                        ),
                        const SizedBox(width: Spacing.xs),
                        PlusChip(
                          semanticsLabel: l.planning_newPlanUseTemplatePlus,
                        ),
                      ],
                    )
                    : Text(l.planning_newPlanUseTemplate),
            icon: const Icon(Icons.auto_awesome_rounded),
          ),
          ButtonSegment(
            value: false,
            label: Text(l.planning_newPlanStartBlank),
            icon: Icon(Icons.note_add_outlined),
          ),
        ],
        selected: {_useTemplate},
        onSelectionChanged: (s) async {
          final template = s.first;
          if (template && _templateLocked) {
            final unlocked = await widget.unlockTemplate?.call(context) ?? false;
            if (!mounted || !unlocked) return;
            setState(() {
              _templateLocked = false;
              _useTemplate = true;
            });
            return;
          }
          setState(() => _useTemplate = template);
        },
      ),
      const Gap(Spacing.md),
    ],
  );
  }

  /// Date nights: library ideas matching the title, and a way to browse
  /// them all (owner 2026-12-07).
  List<Widget> _ideaHelp(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final picked = _idea;
    final ideas = picked == null ? dateIdeaSuggestions(l, _title.text) : const <DateIdea>[];
    return [
      if (picked != null) ...[
        const Gap(Spacing.xs),
        Semantics(
          liveRegion: true,
          child: Text(
            l.planning_newPlanIdeaPicked(picked.title(l).toLowerCase()),
            key: const ValueKey('new-plan-idea-picked'),
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ] else if (ideas.isNotEmpty) ...[
        const Gap(Spacing.sm),
        CardInkWell(
          key: const ValueKey('new-plan-idea-suggestions'),
          elevation: 0,
          semanticContainer: false,
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, idea) in ideas.indexed)
                InfoRowWidget(
                  key: ValueKey('new-plan-idea-${idea.key}'),
                  icon: idea.section.icon,
                  showAvatar: false,
                  iconSize: 20,
                  iconColor: planningTextTone(idea.section.color, theme.brightness),
                  title: idea.title(l),
                  subtitle: idea.section.label(AppLocalizations.of(context)!),
                  showDivider: i < ideas.length - 1,
                  disableTrailing: true,
                  onTap: () => _pickIdea(idea),
                ),
            ],
          ),
        ),
      ],
      if (widget.onBrowseIdeas != null)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const ValueKey('new-plan-browse-ideas'),
            icon: const Icon(Icons.lightbulb_outline_rounded),
            label: Text(l.planning_newPlanBrowseIdeas),
            onPressed: _browseIdeas,
          ),
        ),
    ];
  }

  void _pickIdea(DateIdea idea) {
    final name = idea.title(AppLocalizations.of(context)!);
    _title.text = name;
    _title.selection = TextSelection.collapsed(offset: name.length);
    setState(() {
      _idea = idea;
      _triedTitle = false;
    });
  }

  void _browseIdeas() {
    final browse = widget.onBrowseIdeas!;
    popPlanningSheet<PlanningNewPlanDraft>(context);
    browse();
  }

  Widget _questionPage(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final q = _question!;
    return _questionFrame(
      context,
      children: switch (q) {
        GoalQuestion() => [
          _choices(scheme, [
            for (final k in planningGoalKinds(AppLocalizations.of(context)!))
              (
                option: k,
                selected: _kind == k.id,
                onTap: () => _chooseKind(k.id),
              ),
          ]),
        ],
        DatesQuestion() => [
          _choices(scheme, [
            (
              option: PlanningLinkOption(
                id: 'known',
                title: l.planning_newPlanDatesKnown,
                subtitle:
                    _range == null
                        ? l.planning_newPlanPickDates
                        : _rangeText(_range!),
                icon: Icons.date_range_rounded,
              ),
              selected: _range != null,
              onTap: _pickRange,
            ),
            (
              option: PlanningLinkOption(
                id: 'later',
                title: l.planning_newPlanDatesLater,
                subtitle: l.planning_newPlanDatesLaterSubtitle,
                icon: Icons.schedule_rounded,
              ),
              selected: _notYet,
              onTap:
                  () => setState(() {
                    _notYet = true;
                    _range = null;
                    _triedChoice = false;
                  }),
            ),
          ]),
        ],
        final DateQuestion dateQ => [
          _choices(scheme, [
            (
              option: PlanningLinkOption(
                id: 'date',
                title: dateQ.label(l),
                subtitle:
                    _date == null
                        ? l.planning_newPlanPickDate
                        : MyDateFormat.toDate(_date!),
                icon: Icons.event_rounded,
              ),
              selected: _date != null,
              onTap: _pickDate,
            ),
          ]),
        ],
        EventQuestion() => [
          PlanningEventTypeGrid(
            selected: _eventType,
            onSelected:
                (t) => setState(() {
                  _eventType = t;
                  _triedChoice = false;
                }),
          ),
        ],
        TimesAWeekQuestion() => [_timesAWeek(scheme)],
        BudgetQuestion() => [
          _amountField(
            label: l.planning_newPlanBudget,
            hint: planningMoneyHint(widget.currency, 100),
          ),
        ],
      },
    );
  }

  /// Goals' detail step, asked in the header.
  String get _detailPrompt {
    final l = AppLocalizations.of(context)!;
    return switch (_kind) {
      'money' => l.planning_newPlanDetailMoney,
      'count' => l.planning_newPlanDetailCount,
      'checklist' => l.planning_newPlanDetailChecklist,
      _ => l.planning_newPlanDetailHabit,
    };
  }

  Widget _detailPage(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final money = _kind == 'money';
    return _questionFrame(
      context,
      children: [
        if (_kind == 'habit')
          _timesAWeek(scheme)
        else ...[
          // The fields and the date on one card, no gap between (owner
          // 2026-12-06).
          CardInkWell(
            key: const ValueKey('starter-goal-card'),
            elevation: 0,
            semanticContainer: false,
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.md,
              vertical: Spacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_kind == 'money' || _kind == 'count')
                  // Target and so far side by side; stacked with large text.
                  _pair(
                    _amountField(
                      label:
                          money
                              ? l.planning_newPlanTarget
                              : l.planning_newPlanTargetNumber,
                      hint:
                          money
                              ? planningMoneyHint(widget.currency, 1000)
                              : '24',
                    ),
                    _amountField(
                      key: const ValueKey('starter-current'),
                      controller: _current,
                      focusNode: null,
                      label:
                          money
                              ? l.planning_newPlanSavedSoFar
                              : l.planning_newPlanDoneSoFar,
                      hint: money ? planningMoneyHint(widget.currency, 0) : '0',
                    ),
                  ),
                _goalDateRow(scheme),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _pair(Widget a, Widget b) =>
      MediaQuery.textScalerOf(context).scale(10) / 10 > 1.3
          ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [a, const Gap(Spacing.sm), b],
          )
          : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: a),
              const Gap(Spacing.sm),
              Expanded(child: b),
            ],
          );

  /// Trips' third page: where they're going, from the app's place search.
  /// Optional: Create without it makes the plan as the template has it.
  Widget _wherePage(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return _questionFrame(
      context,
      children: [
        _choices(scheme, [
          (
            option: PlanningLinkOption(
              id: 'place',
              title: l.planning_newPlanDestination,
              subtitle: _place?.name ?? l.planning_newPlanSearchPlace,
              icon: Icons.place_outlined,
            ),
            selected: _place != null,
            onTap: _pickPlace,
          ),
        ]),
      ],
    );
  }

  /// Events' third page: the day, when they know it. Optional: Create
  /// without it makes the event with no date yet.
  Widget _whenPage(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final type = _eventType;
    return _questionFrame(
      context,
      children: [
        _choices(scheme, [
          (
            option: PlanningLinkOption(
              id: 'day',
              title: l.planning_newPlanTheDay,
              subtitle:
                  _date == null
                      ? l.planning_newPlanPickDate
                      : MyDateFormat.toDate(_date!),
              icon: type?.icon ?? Icons.event_rounded,
            ),
            selected: _date != null,
            onTap: _pickDate,
          ),
        ]),
        const Gap(Spacing.sm),
        Text(
          l.planning_newPlanWhenLater,
          key: const ValueKey('new-plan-when-later'),
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Future<void> _pickPlace() async {
    FocusScope.of(context).unfocus();
    final p = await showPlanningPlacePicker(
      context,
      initial: _place?.name ?? '',
    );
    if (p != null && mounted) setState(() => _place = p);
  }

  /// The goal's target date: a row that opens the date wheel.
  Widget _goalDateRow(ColorScheme scheme) => KeyedSubtree(
    key: const ValueKey('starter-date'),
    // On the goal's card (no card of its own).
    child: InfoRowWidget(
      icon: Icons.event_rounded,
      showAvatar: false,
      iconSize: 20,
      iconColor: scheme.primary,
      title: AppLocalizations.of(context)!.planning_newPlanTargetDate,
      subtitle: MyDateFormat.toDate(_goalDate),
      showDivider: false,
      trailing: Icon(Icons.chevron_right_rounded, color: scheme.outline),
      onTap: _pickGoalDate,
    ),
  );

  Future<void> _pickGoalDate() async {
    FocusScope.of(context).unfocus();
    final d = await pickPlanningDate(
      context,
      initial: _goalDate,
      onChanged: (d) => setState(() => _goalDate = d),
    );
    if (mounted) setState(() => _goalDate = d);
  }

  /// A question step (the question itself is the sheet's title): the
  /// choices, then Skip.
  Widget _questionFrame(
    BuildContext context, {
    required List<Widget> children,
  }) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...children,
        if (_triedChoice) ...[
          const Gap(Spacing.sm),
          // Heard when it appears.
          Semantics(
            liveRegion: true,
            child: Text(
              l.planning_newPlanChooseOne,
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
            ),
          ),
        ],
        const Gap(Spacing.lg),
        AppButton(
          label: l.planning_newPlanSkip,
          variant: ButtonVariant.outline,
          // On where they're going, Skip keeps the dates given.
          // On when's the day, Skip keeps the kind chosen.
          onPressed: () {
            final third = _steps.index == 2;
            _pop(
              _asksWhere && third
                  ? _tripAnswer(withPlace: false)
                  : _asksWhen && third
                  ? planningEventAnswer(_eventType!.key, null)
                  : null,
            );
          },
        ),
      ],
    );
  }

  String _rangeText(DateTimeRange r) =>
      DateUtils.isSameDay(r.start, r.end)
          ? MyDateFormat.toDateShort(r.start)
          : AppLocalizations.of(context)!.planning_newPlanRange(
            MyDateFormat.toDateShort(r.start),
            MyDateFormat.toDateShort(r.end),
          );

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
                      semanticLabel:
                          AppLocalizations.of(context)!.planning_newPlanSelected,
                    )
                    : const SizedBox.shrink(),
            onTap: r.onTap,
          ),
      ],
    ),
  );

  Widget _amountField({
    required String label,
    required String hint,
    Key key = const ValueKey('starter-amount'),
    TextEditingController? controller,
    FocusNode? focusNode,
  }) => AppTextFormField(
    key: key,
    controller: controller ?? _amount,
    focusNode: controller == null ? _amountFocus : focusNode,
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
    onFieldSubmitted: (_) => _steps.next(),
  );

  /// 1 to 7, on a wheel.
  Widget _timesAWeek(ColorScheme scheme) => CardInkWell(
    elevation: 0,
    semanticContainer: false,
    margin: EdgeInsets.zero,
    padding: const EdgeInsets.symmetric(
      horizontal: Spacing.md,
      vertical: Spacing.sm,
    ),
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
                AppLocalizations.of(context)!.planning_newPlanTimesAWeek(n),
                style: TextStyle(color: scheme.onSurface),
              ),
            ),
        ],
      ),
    ),
  );
}
