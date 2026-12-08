// The New plan sheet (owner 2026-12-06): pages that slide across, the
// sheet's height following each page as it slides.
//
//   1. The title, and Use template / Start blank.
//   2. The template's question (docs/superpowers/specs/
//      2026-12-06-plan-starter-questions-design.md), when it has one.
//   3. Goals only: the detail for the kind chosen (an amount, a number,
//      times a week). Trips: where. Events: when's the day (owner
//      2026-12-08), after "What are you celebrating?".
//
// The header's button says Next until the last page, then Create. Back and
// Skip sit under the question; Skip makes the plan from the template as it
// is. The server fills the plan from the answer in the same create call.
import 'dart:ui' show lerpDouble;

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/dictation/dictation_machine.dart'
    show DictationStopReason;
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/widgets/app_date_range_picker.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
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
}) {
  // Not disposed here: the sheet may still be animating away, attached to
  // it, when the result arrives. It holds no resources of its own.
  final sheet = DraggableScrollableController();
  return BottomSheetUtils.showDocumentationBottomSheet<PlanningNewPlanDraft>(
    context: context,
    // Neutral, so the title field stands out against it.
    backgroundColor: Theme.of(context).colorScheme.neutral,
    sheetController: sheet,
    // About the title page; it settles to its exact height on the first
    // frame.
    initialChildSize: 0.45,
    widget: PlanningNewPlanSheet(
      templateKey: templateKey,
      currency: currency,
      sheetController: sheet,
      dateIdeas: dateIdeas,
      onBrowseIdeas: onBrowseIdeas,
    ),
  );
}

class PlanningNewPlanSheet extends StatefulWidget {
  const PlanningNewPlanSheet({
    super.key,
    required this.templateKey,
    required this.currency,
    required this.sheetController,
    this.dateIdeas = false,
    this.onBrowseIdeas,
  });

  /// Date nights (owner 2026-12-07): the title suggests library ideas.
  final bool dateIdeas;

  /// "Need an idea? Browse ideas": the sheet closes, then this runs.
  final VoidCallback? onBrowseIdeas;

  /// Picks the question (none for a category without one).
  final String? templateKey;

  /// The plan's currency: amounts are in it.
  final String currency;

  /// The sheet's height, as a share of its full height.
  final DraggableScrollableController sheetController;

  @override
  State<PlanningNewPlanSheet> createState() => _PlanningNewPlanSheetState();
}

class _PlanningNewPlanSheetState extends State<PlanningNewPlanSheet>
    with SingleTickerProviderStateMixin {
  // A mic in the title (dictation, plan 2026-12-03).
  final _title = DictationTextEditingController(maxCodePoints: 120);
  final _amount = TextEditingController();
  // A goal's "so far" (2026-12-06).
  final _current = TextEditingController();
  final _amountFocus = FocusNode();
  // One animation moves the page and the sheet's height together, in the
  // same frame (no lag, no dip as the keyboard goes).
  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  )..addListener(_onSlide);
  static const _curve = Curves.easeOutCubic;
  final _viewport = GlobalKey();
  final _measures = [GlobalKey(), GlobalKey(), GlobalKey()];
  late final PlanningStarterQuestion? _question = planningStarterQuestion(
    widget.templateKey,
  );

  int _page = 0;

  /// The page being left while [_slide] runs.
  int _from = 0;

  /// The sheet's height (px) when a move starts, and where it ends.
  double _startHeight = 0;
  double _endHeight = 0;
  bool _useTemplate = true;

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
    _slide.dispose();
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

  int get _lastPage =>
      !_asks
          ? 0
          : (_question is GoalQuestion || _asksWhere || _asksWhen ? 2 : 1);

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  /// Where the pages are: 0, 1 or 2, fractional while one slides in.
  double get _position =>
      _from + (_page - _from) * _curve.transform(_slide.value);

  Future<void> _go(int page) async {
    FocusScope.of(context).unfocus();
    final sheet = widget.sheetController;
    final view = _viewportHeight();
    final to = _contentHeight(page);
    // From the sheet's height now (the keyboard's share included) straight
    // to the next page's, which has no keyboard up as it arrives.
    final canSize = sheet.isAttached && view != null && to != null;
    if (canSize) {
      _startHeight = sheet.pixels;
      _endHeight = sheet.pixels - view + to;
    }
    setState(() {
      _from = canSize ? _page : page;
      _page = page;
      _triedChoice = false;
    });
    if (_reduceMotion || !canSize) {
      _slide.value = 1;
      if (!canSize) _fitSoon();
    } else {
      await _slide.forward(from: 0);
      // Settled: from here the height follows the page (and the keyboard).
      _fitSoon();
    }
    if (mounted && page == 2 && (_kind == 'money' || _kind == 'count')) {
      _amountFocus.requestFocus();
    }
  }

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

  /// The header's Next / Create.
  void _next() {
    switch (_page) {
      case 0:
        // Any Next (a screen reader's too): the words heard land first.
        _title.keepDictatedWords(DictationStopReason.submitted);
        if (_title.text.trim().isEmpty) {
          setState(() => _triedTitle = true);
          return;
        }
        _asks ? _go(1) : _pop(null);
      case 1:
        final q = _question!;
        switch (q) {
          case GoalQuestion():
            if (_kind == null) return setState(() => _triedChoice = true);
            _go(2);
          case DatesQuestion():
            if (_range == null && !_notYet) {
              return setState(() => _triedChoice = true);
            }
            _asksWhere ? _go(2) : _pop(_tripAnswer(withPlace: false));
          case DateQuestion():
            if (_date == null) return setState(() => _triedChoice = true);
            _pop(planningDateAnswer(_date!));
          case EventQuestion():
            if (_eventType == null) {
              return setState(() => _triedChoice = true);
            }
            _go(2);
          case TimesAWeekQuestion():
            _pop(planningTimesAWeekAnswer(_perWeek));
          case BudgetQuestion():
            // An empty budget: made as it is.
            final v = _amountValue();
            _pop(v == null ? null : planningBudgetAnswer(v));
        }
      default:
        if (_asksWhere) return _pop(_tripAnswer(withPlace: true));
        // Not sure of the day yet: made without it.
        if (_asksWhen) return _pop(planningEventAnswer(_eventType!.key, _date));
        _pop(
          planningGoalAnswer(
            _kind!,
            _kind == 'habit' ? _perWeek : _amountValue(),
            current: _amountValue(_current),
            date: _goalDate,
          ),
        );
    }
  }

  // ---- the sheet's height follows the page ----

  double? _viewportHeight() {
    final box = _viewport.currentContext?.findRenderObject() as RenderBox?;
    return box != null && box.hasSize ? box.size.height : null;
  }

  /// A page's natural height. Every page is laid out (off screen ones
  /// hidden), so the next page's is known before it moves in.
  double? _contentHeight(int i) {
    final box = _measures[i].currentContext?.findRenderObject() as RenderBox?;
    return box != null && box.hasSize ? box.size.height : null;
  }

  void _setSheet(double pixels) {
    final sheet = widget.sheetController;
    if (!sheet.isAttached || sheet.size <= 0) return;
    final full = sheet.pixels / sheet.size;
    // Over the sheet's smallest size, so it never reads as a drag away.
    final target = (pixels / full).clamp(0.32, 1.0);
    if ((target - sheet.size).abs() > 0.001) sheet.jumpTo(target);
  }

  /// Each frame of a move: the height eased with the page.
  void _onSlide() {
    if (_from == _page) return;
    _setSheet(
      lerpDouble(_startHeight, _endHeight, _curve.transform(_slide.value))!,
    );
  }

  void _fitSoon() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _fit());

  /// At rest: the sheet as tall as the page shown, plus the keyboard, so the
  /// page sits above it.
  void _fit() {
    final sheet = widget.sheetController;
    if (!mounted || _slide.isAnimating || !sheet.isAttached) return;
    final view = _viewportHeight();
    final content = _contentHeight(_page);
    if (view == null || content == null) return;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    _setSheet(sheet.pixels - view + content + keyboard);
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
      helpText: 'Your dates',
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
    _fitSoon();
    final pages = [
      _titlePage(context),
      if (_asks) _questionPage(context),
      if (_asks && _hasDetail) _detailPage(context),
      if (_asks && _asksWhere) _wherePage(context),
      if (_asks && _asksWhen) _whenPage(context),
    ];
    // The sheet's height is set through its scroll controller, which needs
    // exactly one scroll view of its own: this one, exactly as tall as the
    // sheet (the pages scroll on their own).
    return LayoutBuilder(
      builder:
          (context, box) => SingleChildScrollView(
            child: SizedBox(
              height: box.maxHeight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BottomSheetHeader(
                    // No title (owner 2026-12-07): the field says it.
                    title: '',
                    actionLabel: _page < _lastPage ? 'Next' : 'Create',
                    onPressed: _next,
                  ),
                  Expanded(
                    child: KeyedSubtree(key: _viewport, child: _pager(pages)),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  /// The pages side by side, moved by [_slide]. Every page is laid out so
  /// its height is known; only the one shown (and the one leaving, during a
  /// move) is on stage, and only the one shown takes taps, focus and the
  /// screen reader.
  Widget _pager(List<Widget> pages) => ClipRect(
    child: LayoutBuilder(
      builder:
          (context, box) => AnimatedBuilder(
            animation: _slide,
            builder: (context, _) {
              final at = _position;
              return Stack(
                fit: StackFit.expand,
                children: [
                  for (final (i, p) in pages.indexed)
                    Offstage(
                      key: ValueKey('new-plan-page-$i'),
                      offstage: (i - at).abs() >= 1,
                      child: Transform.translate(
                        offset: Offset((i - at) * box.maxWidth, 0),
                        child: IgnorePointer(
                          ignoring: i != _page,
                          child: ExcludeFocus(
                            excluding: i != _page,
                            child: ExcludeSemantics(
                              excluding: i != _page,
                              child: _pageBox(i, p),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
    ),
  );

  /// One page: its own scroll, its natural height measured for the sheet,
  /// clear of the keyboard.
  Widget _pageBox(int i, Widget content) => SingleChildScrollView(
    // Not the sheet's own scroll controller (see build).
    primary: false,
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: KeyedSubtree(key: _measures[i], child: content),
  );

  Widget _titlePage(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppTextFormField(
        controller: _title,
        dictation: true,
        autofocus: true,
        label: 'Title',
        hintText:
            widget.templateKey == 'events' ? "Ama's 30th" : 'Lisbon in May',
        labelColor: Theme.of(
          context,
        ).colorScheme.onSurface.withValues(alpha: 0.6),
        errorText:
            _triedTitle && _title.text.trim().isEmpty
                ? 'Give it a title'
                : null,
        textInputAction: TextInputAction.done,
        inputFormatters: [CodePointLengthFormatter(120)],
        buildCounter: codePointCounter(_title, 120),
        textCapitalization: TextCapitalization.sentences,
        onChanged:
            (_) => setState(() {
              final idea = _idea;
              if (idea != null &&
                  dateIdeaNameKey(_title.text) != dateIdeaNameKey(idea.title)) {
                _idea = null;
              }
            }),
        onFieldSubmitted: (_) => _next(),
      ),
      if (widget.dateIdeas) ..._ideaHelp(context),
      const Gap(Spacing.sm),
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(
            value: true,
            label: Text('Use template'),
            icon: Icon(Icons.auto_awesome_rounded),
          ),
          ButtonSegment(
            value: false,
            label: Text('Start blank'),
            icon: Icon(Icons.note_add_outlined),
          ),
        ],
        selected: {_useTemplate},
        onSelectionChanged: (s) => setState(() => _useTemplate = s.first),
      ),
      const Gap(Spacing.md),
    ],
  );

  /// Date nights: library ideas matching the title, and a way to browse
  /// them all (owner 2026-12-07).
  List<Widget> _ideaHelp(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final picked = _idea;
    final ideas = picked == null ? dateIdeaSuggestions(_title.text) : const <DateIdea>[];
    return [
      if (picked != null) ...[
        const Gap(Spacing.xs),
        Semantics(
          liveRegion: true,
          child: Text(
            "We'll add what ${picked.title.toLowerCase()} is about and things to try to the plan.",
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
                  title: idea.title,
                  subtitle: idea.section.label,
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
            label: const Text('Need an idea? Browse ideas'),
            onPressed: _browseIdeas,
          ),
        ),
    ];
  }

  void _pickIdea(DateIdea idea) {
    _title.text = idea.title;
    _title.selection = TextSelection.collapsed(offset: idea.title.length);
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
    final scheme = Theme.of(context).colorScheme;
    final q = _question!;
    return _questionFrame(
      context,
      prompt: q.prompt,
      children: switch (q) {
        GoalQuestion() => [
          _choices(scheme, [
            for (final k in planningGoalKinds)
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
                title: 'I know them',
                subtitle:
                    _range == null ? 'Pick the dates' : _rangeText(_range!),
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
        DateQuestion(:final label) => [
          _choices(scheme, [
            (
              option: PlanningLinkOption(
                id: 'date',
                title: label,
                subtitle:
                    _date == null
                        ? 'Pick the date'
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
            label: 'Budget',
            hint: planningMoneyHint(widget.currency, 100),
          ),
        ],
      },
    );
  }

  Widget _detailPage(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final money = _kind == 'money';
    return _questionFrame(
      context,
      prompt: switch (_kind) {
        'money' => 'How much are you saving toward?',
        'count' => 'What number are you aiming for?',
        'checklist' => 'When do you want it done?',
        _ => 'How many times a week?',
      },
      // More room under the question (owner 2026-12-06).
      promptGap: Spacing.lg,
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
                      label: money ? 'Target' : 'Target number',
                      hint:
                          money
                              ? planningMoneyHint(widget.currency, 1000)
                              : '24',
                    ),
                    _amountField(
                      key: const ValueKey('starter-current'),
                      controller: _current,
                      focusNode: null,
                      label: money ? 'Saved so far' : 'Done so far',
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
    final scheme = Theme.of(context).colorScheme;
    return _questionFrame(
      context,
      prompt: 'Where are you going?',
      children: [
        _choices(scheme, [
          (
            option: PlanningLinkOption(
              id: 'place',
              title: 'Destination',
              subtitle: _place?.name ?? 'Search for a place',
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final type = _eventType;
    return _questionFrame(
      context,
      prompt: type?.whenPrompt ?? "When's the day?",
      children: [
        _choices(scheme, [
          (
            option: PlanningLinkOption(
              id: 'day',
              title: 'The day',
              subtitle:
                  _date == null ? 'Pick the date' : MyDateFormat.toDate(_date!),
              icon: type?.icon ?? Icons.event_rounded,
            ),
            selected: _date != null,
            onTap: _pickDate,
          ),
        ]),
        const Gap(Spacing.sm),
        Text(
          'Not sure yet? Create it now and add the day later.',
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
      title: 'Target date',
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

  /// A question page: the prompt as a heading, the choices, Back and Skip.
  Widget _questionFrame(
    BuildContext context, {
    required String prompt,
    required List<Widget> children,
    double promptGap = Spacing.md,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Room between Create and the question (owner 2026-12-06).
        const Gap(Spacing.lg),
        Semantics(
          header: true,
          child: Text(
            prompt,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Gap(promptGap),
        ...children,
        if (_triedChoice) ...[
          const Gap(Spacing.sm),
          // Heard when it appears.
          Semantics(
            liveRegion: true,
            child: Text(
              'Choose one, or tap Skip',
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
            ),
          ),
        ],
        const Gap(Spacing.lg),
        // Two outlined buttons, side by side (owner 2026-12-06).
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Back',
                variant: ButtonVariant.outline,
                onPressed: () => _go(_page - 1),
              ),
            ),
            const Gap(Spacing.sm),
            Expanded(
              child: AppButton(
                label: 'Skip',
                variant: ButtonVariant.outline,
                // On where they're going, Skip keeps the dates given.
                // On when's the day, Skip keeps the kind chosen.
                onPressed:
                    () => _pop(
                      _asksWhere && _page == 2
                          ? _tripAnswer(withPlace: false)
                          : _asksWhen && _page == 2
                          ? planningEventAnswer(_eventType!.key, null)
                          : null,
                    ),
              ),
            ),
          ],
        ),
        const Gap(Spacing.md),
      ],
    );
  }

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
    onFieldSubmitted: (_) => _next(),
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
                n == 1 ? 'Once a week' : '$n times a week',
                style: TextStyle(color: scheme.onSurface),
              ),
            ),
        ],
      ),
    ),
  );
}
