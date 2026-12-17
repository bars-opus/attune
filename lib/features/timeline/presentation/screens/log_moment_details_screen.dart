// lib/features/timeline/presentation/screens/log_moment_details_screen.dart
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:attune/core/ui/selection_haptic.dart';
import 'package:attune/core/widgets/animated_rolling_counter.dart';
import 'package:attune/core/ui/readable_color.dart';
import 'package:attune/core/widgets/form_section_card.dart';
import 'package:attune/core/widgets/rise_in_list.dart';
import 'package:attune/core/widgets/stepped_sheet.dart';
import 'package:attune/core/providers/run_write.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/reminders/data/models/reminder_model.dart';
import 'package:attune/features/reminders/presentation/providers/reminders_providers.dart';
import 'package:attune/features/timeline/data/models/timeline_event_model.dart';
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart';
import 'package:attune/features/timeline/presentation/widgets/calendar_day_indicators.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Log a moment in a stepped sheet (owner 2026-12-08): what kind, what
/// happened, when, how it felt; the sheet's height moves with each step.
/// With [day], it starts on that date. True once saved.
///
/// To edit, pass the moment's [eventType], [editEventId] and [initialData]
/// (the kind is known, so that step is left out).
Future<bool?> showMomentSheet(
  BuildContext context, {
  DateTime? day,
  String? eventType,
  String? editEventId,
  Map<String, dynamic>? initialData,
}) => showSteppedSheet<bool>(
  context,
  builder:
      (_) => LogMomentDetailsScreen(
        eventType: eventType,
        editEventId: editEventId,
        initialData:
            initialData ?? (day == null ? null : {'occurred_at': day}),
        inSheet: true,
      ),
);

class LogMomentDetailsScreen extends ConsumerStatefulWidget {
  /// Null: the kind is chosen on this screen.
  final String? eventType;
  final String? editEventId;
  final Map<String, dynamic>? initialData;

  const LogMomentDetailsScreen({
    super.key,
    required this.eventType,
    this.editEventId,
    this.initialData,
    this.inSheet = false,
  });

  /// Shown as a sheet ([showMomentSheet]) rather than on its own route.
  final bool inSheet;

  /// Only anniversary and milestone moments read as something worth
  /// re-celebrating on a fixed yearly date — conflict/highlight/first
  /// don't fit a recurring nudge the same way.
  bool get isEligibleForReminderOffer => _offersReminder(eventType);

  static bool _offersReminder(String? type) =>
      type == 'anniversary' || type == 'milestone';

  @override
  ConsumerState<LogMomentDetailsScreen> createState() =>
      _LogMomentDetailsScreenState();
}

class _LogMomentDetailsScreenState
    extends ConsumerState<LogMomentDetailsScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final FocusNode _titleFocus = FocusNode();
  final SteppedSheetController _steps = SteppedSheetController();

  // What's missing, said on the step itself (a snackbar would sit behind
  // the sheet).
  String? _titleError;
  bool _kindMissing = false;
  int _kindArrivals = 0;
  DateTime _selectedDate = DateTime.now();
  int? _moodScore;
  bool _isSubmitting = false;

  /// A conflict kept off the partner's timeline (Together Phase 4 R7).
  bool _private = false;

  /// The kind of moment: given, or picked here.
  late String? _type = widget.eventType;

  static const _types = [
    'milestone',
    'highlight',
    'conflict',
    'first',
    'anniversary',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _titleController.text = widget.initialData!['title'] ?? '';
      _noteController.text = widget.initialData!['note'] ?? '';
      _selectedDate = widget.initialData!['occurred_at'] ?? DateTime.now();
      _moodScore = widget.initialData!['mood_score'];
      _private = widget.initialData!['visibility'] == 'private';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  String _getEventTypeDisplay() {
    final l = AppLocalizations.of(context)!;
    final type = _type;
    return type == null ? l.timeline_logAMoment : calendarEventTypeLabel(l, type);
  }

  /// The kind's colour, as the calendar shows it (owner 2026-12-08: one
  /// colour a kind, everywhere).
  Color _getEventTypeColor() {
    final scheme = Theme.of(context).colorScheme;
    final type = _type;
    return type == null ? scheme.primary : calendarEventTypeColor(type, scheme);
  }


  /// Only conflicts carry a visibility choice; others stay as they are.
  String? get _visibility =>
      _type == 'conflict' ? (_private ? 'private' : 'shared') : null;

  Future<void> _saveMoment() async {
    if (_isSubmitting) return;
    if (_type == null) {
      context.showErrorSnackbar(AppLocalizations.of(context)!.timeline_chooseType);
      return;
    }
    if (_titleController.text.trim().isEmpty) {
      context.showErrorSnackbar(AppLocalizations.of(context)!.timeline_giveTitle);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      if (widget.editEventId != null) {
        // Update existing event
        await runWrite(
          ref,
          updateTimelineEventProvider((
            eventId: widget.editEventId!,
            eventType: _type,
            title: _titleController.text.trim(),
            note:
                _noteController.text.trim().isEmpty
                    ? null
                    : _noteController.text.trim(),
            clearNote: _noteController.text.trim().isEmpty,
            moodScore: _moodScore,
            occurredAt: _selectedDate,
            visibility: _visibility,
          )),
        );
      } else {
        // Create new event
        final createdEvent = await runWrite(
          ref,
          createTimelineEventProvider((
            eventType: _type!,
            title: _titleController.text.trim(),
            occurredAt: _selectedDate,
            note:
                _noteController.text.trim().isEmpty
                    ? null
                    : _noteController.text.trim(),
            moodScore: _moodScore,
            visibility: _visibility ?? 'shared',
          )),
        );

        if (LogMomentDetailsScreen._offersReminder(_type) && mounted) {
          await _offerYearlyReminder(createdEvent);
        }
      }

      if (mounted) {
        Navigator.pop(context, true); // Return true to signal refresh needed
      }
    } catch (_) {
      if (mounted) {
        context.showErrorSnackbar(
          AppLocalizations.of(context)!.timeline_saveFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _offerYearlyReminder(TimelineEventModel createdEvent) async {
    final shouldAdd = await ConfirmationDialog.show(
      context: context,
      type: ConfirmationType.info,
      title: AppLocalizations.of(context)!.timeline_revisitTitle,
      message: AppLocalizations.of(context)!.timeline_revisitBody,
      confirmText: AppLocalizations.of(context)!.timeline_revisitYes,
      cancelText: AppLocalizations.of(context)!.timeline_revisitNo,
    );
    if (shouldAdd != true || !mounted) return;

    ReminderModel reminder;
    try {
      reminder = await runWrite(
        ref,
        createReminderProvider((
          reminderType: 'anniversary',
          title: createdEvent.title,
          note: null,
          remindAt: createdEvent.occurredAt,
          recurrence: 'yearly',
          remindDaysBefore: const [0, 3],
        )),
      );
    } catch (_) {
      if (!mounted) return;
      context.showErrorSnackbar(AppLocalizations.of(context)!.timeline_reminderFailed);
      return;
    }

    try {
      await ref
          .read(remindersRepositoryProvider)
          .linkReminderToTimelineEvent(
            reminderId: reminder.id,
            timelineEventId: createdEvent.id,
          );
    } catch (_) {
      if (!mounted) return;
      context.showErrorSnackbar(AppLocalizations.of(context)!.timeline_reminderFailed);
    }
  }

  /// The app's date wheel, as the other sheets use: from 1950 (couples
  /// log moments from long before the app) to today, or the moment's own
  /// date if it sits ahead (a memory that follows its reminder can).
  Future<void> _pickDate() {
    final now = DateTime.now();
    return showCupertinoDateTimeSheet(
      context: context,
      mode: CupertinoDatePickerMode.date,
      initialDateTime: _selectedDate,
      minimumDate: DateTime(1950),
      maximumDate: _selectedDate.isAfter(now) ? _selectedDate : now,
      sheetHeight: 350.h,
      onChanged: (d) => setState(() => _selectedDate = DateUtils.dateOnly(d)),
    );
  }

  /// The kind, picked: shown chosen for a beat, then on to what happened.
  void _pickType(String type) {
    setState(() {
      _type = type;
      _kindMissing = false;
    });
    Future.delayed(const Duration(milliseconds: 220), () {
      if (mounted && _steps.index == 0) _steps.next();
    });
  }

  bool _hasTitle() {
    if (_titleController.text.trim().isNotEmpty) return true;
    setState(() => _titleError = AppLocalizations.of(context)!.timeline_giveTitle);
    _titleFocus.requestFocus();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.editEventId != null;
    final sheet = SteppedSheet(
      controller: _steps,
      accent: _getEventTypeColor(),
      expand: !widget.inSheet,
      steps: [
        if (widget.eventType == null)
          SheetStep(
            id: 'kind',
            title: AppLocalizations.of(context)!.timeline_whatKind,
            // Choosing one moves on by itself: Next only shows once one is
            // chosen (coming back to change it).
            showAction: _type != null,
            onNext: () {
              if (_type != null) return true;
              setState(() => _kindMissing = true);
              return false;
            },
            // The kinds rise in again each time the step comes back.
            onArrive: () => setState(() => _kindArrivals++),
            child: _kindStep(),
          ),
        SheetStep(
          id: 'what',
          title:
              editing
                  ? AppLocalizations.of(context)!.timeline_editType(_getEventTypeDisplay())
                  : AppLocalizations.of(context)!.timeline_whatHappenedTitle,
          tall: true,
          onNext: _hasTitle,
          child: _whatStep(),
        ),
        SheetStep(id: 'when', title: AppLocalizations.of(context)!.timeline_whenWasIt, child: _whenStep()),
        SheetStep(
          id: 'felt',
          title: AppLocalizations.of(context)!.timeline_howDidItFeel,
          actionLabel: AppLocalizations.of(context)!.timeline_save,
          onNext: () async {
            if (!_hasTitle()) return false;
            await _saveMoment();
            // Saved, the sheet has closed; not saved, stay here.
            return false;
          },
          child: _feltStep(),
        ),
      ],
    );
    if (widget.inSheet) return sheet;
    // On its own route (Pulse's way in): the same steps, filling the page.
    return Scaffold(body: SafeArea(child: sheet));
  }

  /// The kinds as a plain radio list (no card), rising in one after
  /// another as the survey's answers do.
  Widget _kindStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RiseInList(
        key: ValueKey(_kindArrivals),
        gap: 0,
        children: [
          for (final type in _types)
            AppChoiceCard(
              label: calendarEventTypeLabel(AppLocalizations.of(context)!, type),
              labelStyle: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
              selected: _type == type,
              // The calendar's icon for it, in its colour (owner
              // 2026-12-08).
              leading: _kindIcon(type),
              // Roomier cards (owner 2026-12-08): the card's own taller size.
              large: true,
              pill: true,
              onTap: () => _pickType(type),
            ),
        ],
      ),
      if (_kindMissing)
        Padding(
          padding: const EdgeInsets.only(top: Spacing.xs),
          child: Text(
            AppLocalizations.of(context)!.timeline_chooseType,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ),
    ],
  );

  Widget _kindIcon(String type) {
    final scheme = Theme.of(context).colorScheme;
    final color = calendarEventTypeColor(type, scheme);
    return Container(
      key: ValueKey('moment-kind-icon-$type'),
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      child: Icon(
        calendarEventTypeIcon(type),
        size: 20,
        // Darkened just enough to show on its tint (a highlight's yellow).
        color: readableOn(color, scheme.surface, minimum: 3),
      ),
    );
  }

  Widget _whatStep() {
    final theme = Theme.of(context);
    final labelColor = theme.colorScheme.onSurface.withValues(alpha: 0.6);
    // The fields take the kind's colour when focused (owner 2026-12-08):
    // the border, the cursor and the selection, darkened to show (3:1).
    final kind = readableOn(
      _getEventTypeColor(),
      theme.colorScheme.neutral,
      minimum: 3,
    );
    return Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(primary: kind),
        textSelectionTheme: theme.textSelectionTheme.copyWith(
          cursorColor: kind,
          selectionColor: kind.withValues(alpha: 0.3),
          selectionHandleColor: kind,
        ),
      ),
      child: _whatFields(labelColor),
    );
  }

  Widget _whatFields(Color labelColor) {
    return FormSectionCard(
      headingBelow: true,
      title: AppLocalizations.of(context)!.timeline_whatHappened,
      hint: AppLocalizations.of(context)!.timeline_whatHappenedSub,
      children: [
        AppTextFormField(
          controller: _titleController,
          focusNode: _titleFocus,
          label: AppLocalizations.of(context)!.timeline_titleLabel,
          labelColor: labelColor,
          hintText: _getTitleHint(),
          errorText: _titleError,
          onChanged: (_) {
            if (_titleError != null) setState(() => _titleError = null);
          },
          maxLength: 80,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.sentences,
        ),
        AppTextFormField(
          controller: _noteController,
          label: AppLocalizations.of(context)!.timeline_noteLabel,
          labelColor: labelColor,
          hintText: AppLocalizations.of(context)!.timeline_noteHint,
          maxLines: 4,
          maxLength: 300,
          textCapitalization: TextCapitalization.sentences,
        ),
      ],
    );
  }

  Widget _whenStep() {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormSectionCard(
          headingBelow: true,
          title: AppLocalizations.of(context)!.timeline_when,
          hint: AppLocalizations.of(context)!.timeline_whenSub,
          children: [
            InfoRowWidget(
              key: const Key('momentDateRow'),
              subtitle: AppLocalizations.of(context)!.timeline_dateLabel,
              title: MyDateFormat.toDate(_selectedDate),
              icon: Icons.calendar_month,
              iconSize: 20.h,
              iconColor: colorScheme.primary,
              padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
              showDivider: true,
              showAvatar: false,
              showTrailingArrow: false,
              disableTrailing: true,
              onTap: _pickDate,
            ),
          ],
        ),
        if (_type == 'conflict')
          FormSectionCard(
            headingBelow: true,
            title: AppLocalizations.of(context)!.timeline_whoSees,
            hint:
                AppLocalizations.of(context)!.timeline_whoSeesSub,
            children: [
              InfoRowWidget(
                title: AppLocalizations.of(context)!.timeline_justForMe,
                subtitle: '',
                icon: Icons.lock_outline_rounded,
                iconSize: 20.h,
                iconColor: colorScheme.primary,
                padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
                showAvatar: false,
                showDivider: true,
                isToggleItem: true,
                toggleValue: _private,
                onToggleChanged: (v) => setState(() => _private = v),
              ),
            ],
          ),
      ],
    );
  }

  Widget _feltStep() {
    final textTheme = Theme.of(context).textTheme;
    final neutral = Theme.of(context).colorScheme.neutral;
    // A highlight's yellow, darkened so the slider shows (3:1) and the
    // score reads (4.5:1) on the sheet.
    final eventColor = readableOn(_getEventTypeColor(), neutral, minimum: 3);
    final scoreColor = readableOn(_getEventTypeColor(), neutral);
    final score = _moodScore;
    return FormSectionCard(
      headingBelow: true,
      title: AppLocalizations.of(context)!.timeline_howItFelt,
      hint: AppLocalizations.of(context)!.timeline_howItFeltSub,
      children: [
        // The score, large, rolling as the slider moves.
        SizedBox(
          height: 56,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder:
                  (child, a) => FadeTransition(
                    opacity: a,
                    child: ScaleTransition(
                      scale: Tween(begin: 0.8, end: 1.0).animate(a),
                      child: child,
                    ),
                  ),
              // Not set, then the number: its digits roll as the slider
              // moves (the app's rolling counter, owner 2026-12-08).
              child:
                  score == null
                      ? Text(
                        AppLocalizations.of(context)!.timeline_notSet,
                        key: const ValueKey('felt-not-set'),
                        style: textTheme.titleMedium?.copyWith(
                          color: textTheme.bodySmall?.color,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                      : AnimatedRollingCounter(
                        key: const ValueKey('felt-score'),
                        count: score,
                        suffix: '/10',
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        style: textTheme.headlineMedium?.copyWith(
                          color: scoreColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
            ),
          ),
        ),
        SliderTheme(
          // A larger thumb (owner 2026-12-08): 12 across the radius, from 10.
          data: SliderTheme.of(context).copyWith(
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
          ),
          child: Slider(
          value: (score ?? 5).toDouble(),
          min: 1,
          max: 10,
          divisions: 9,
          activeColor: eventColor,
          label: score?.toString(),
          onChanged: (value) {
            // A tap at every notch, the app's touch for choosing.
            if (value.round() != _moodScore) selectionHaptic();
            setState(() => _moodScore = value.round());
          },
        ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
          child: Row(
            children: [
              Expanded(child: Text(AppLocalizations.of(context)!.timeline_moodDifficult, style: textTheme.bodySmall)),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.timeline_moodAmazing,
                  style: textTheme.bodySmall,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getTitleHint() {
    final l = AppLocalizations.of(context)!;
    switch (_type) {
      case 'milestone':
        return l.timeline_hintMilestone;
      case 'conflict':
        return l.timeline_hintConflict;
      case 'highlight':
        return l.timeline_hintHighlight;
      case 'first':
        return l.timeline_hintFirst;
      case 'anniversary':
        return l.timeline_hintAnniversary;
      default:
        return l.timeline_hintDefault;
    }
  }
}
