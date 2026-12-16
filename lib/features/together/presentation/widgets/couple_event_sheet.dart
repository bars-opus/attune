import 'package:attune/core/widgets/form_section_card.dart';
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    as quiz_providers;
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/together_repository.dart';
import '../../domain/calendar_export.dart';
import '../../domain/couple_event_draft.dart';
import '../../domain/shared_capture.dart';
import '../../domain/together_ai.dart';
import '../../domain/together_item.dart';
import '../../domain/together_need.dart';
import '../together_providers.dart';
import 'memory_sheets.dart' show canAddMemory, showAddMemorySheet;
import 'ritual_sheets.dart' show confirmRitualSkip;
import 'package:attune/features/subscriptions/presentation/premium_access.dart';
import 'package:attune/features/subscriptions/presentation/widgets/plus_mark.dart';

/// Opens the event editor: empty to plan something, or with [item] to edit
/// it. The sheet closes with its confirmation, shown on the screen behind.
Future<void> showCoupleEventSheet(
  BuildContext context, {
  required String relationshipId,
  TogetherItem? item,
  ({DateTime start, DateTime end})? proposeWindow,
  String? proposeTitle,
  String? proposeNote,
  String? initialText,
  DateTime? day,
}) async {
  final message = await BottomSheetUtils.showDocumentationBottomSheet<String>(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.neutral,
    // A narrow frame so the cards run wide, as the reminder sheet.
    padding: Spacing.md,
    widget: _CoupleEventSheet(
      relationshipId: relationshipId,
      item: item,
      proposeWindow: proposeWindow,
      proposeTitle: proposeTitle,
      proposeNote: proposeNote,
      initialText: initialText,
      day: day,
    ),
  );
  if (message != null && context.mounted) context.showSuccessSnackbar(message);
}

enum _Who { both, me, partner }

/// Which repeats an edit or delete of one occurrence is for.
enum _Scope { one, all }

const _remindChoices = <int?, String>{
  null: 'No reminder',
  0: 'At the time',
  60: '1 hour before',
  1440: '1 day before',
};

const _repeatLabels = {
  TogetherRepeat.none: 'Does not repeat',
  TogetherRepeat.daily: 'Every day',
  TogetherRepeat.weekly: 'Every week',
  TogetherRepeat.monthly: 'Every month',
  TogetherRepeat.yearly: 'Every year',
};

const _weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String _errorCopy(String code) => switch (code) {
  'not_found' => 'This is no longer on your calendar.',
  'owner_handoff' => 'Ask your partner to take it on instead.',
  'forbidden' => 'Only the person who made it can change who sees it.',
  _ => 'Could not save that. Please try again.',
};

class _CoupleEventSheet extends ConsumerStatefulWidget {
  const _CoupleEventSheet({
    required this.relationshipId,
    this.item,
    this.proposeWindow,
    this.proposeTitle,
    this.proposeNote,
    this.initialText,
    this.day,
  });
  final String relationshipId;
  final TogetherItem? item;

  /// A free window to suggest (Phase 6): opens in propose mode at its start.
  final ({DateTime start, DateTime end})? proposeWindow;

  /// An idea picked for that window (Phase 7 R5): prefills the suggestion.
  final String? proposeTitle;
  final String? proposeNote;

  /// Text shared from another app (Phase 8b): waits in "Describe it", or
  /// becomes the title and note when AI help isn't available.
  final String? initialText;

  /// The calendar day it's being added to, if any.
  final DateTime? day;

  @override
  ConsumerState<_CoupleEventSheet> createState() => _CoupleEventSheetState();
}

class _CoupleEventSheetState extends ConsumerState<_CoupleEventSheet> {
  final _title = TextEditingController();
  final _note = TextEditingController();
  final _location = TextEditingController();

  /// A typed note the AI turns into this form (Phase 7 R4); never saved itself.
  final _describe = TextEditingController();
  bool _reading = false;

  /// The shared text has been put into the title/note (no-AI path), once.
  bool _sharedApplied = false;
  late bool _allDay;
  late DateTime _start;
  DateTime? _end;

  /// The end All day set aside, given back if it's switched off again.
  DateTime? _endBeforeAllDay;

  /// Editing one occurrence of a repeating event: the form shows this one
  /// (not the series start), and Save/Delete ask "this one or all?".
  bool _occurrence = false;

  /// The series' start as saved, and this occurrence's as opened, so
  /// "All repeats" can move the series the way this one was moved.
  DateTime? _seriesStart;
  DateTime? _openedStart;
  TogetherRepeat _repeat = TogetherRepeat.none;
  Set<int> _weekdays = {};
  _Who _who = _Who.both;
  TogetherVisibility _visibility = TogetherVisibility.shared;
  int? _remind;
  String? _ownerId;
  String _kind = 'event';
  int _interval = 1;
  DateTime? _repeatUntil;
  bool _busy = false;

  /// Propose mode: ask the partner to pick one of these times (2a).
  bool _propose = false;
  List<({DateTime start, DateTime? end})> _times = [];

  /// Who's holding it: 'nobody', 'me' or 'partner' (a hand-off proposal).
  String _holder = 'nobody';

  /// The partner was already asked to hold it and hasn't answered.
  bool _handoffPending = false;

  /// Propose mode only counts while its toggle is showing: a new event,
  /// shared, that includes the partner.
  bool get _proposing =>
      _propose &&
      !_editing &&
      _visibility == TogetherVisibility.shared &&
      _who != _Who.me;

  bool get _editing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item == null) {
      final now = ref.read(togetherClockProvider)();
      _allDay = false;
      _start = DateTime(now.year, now.month, now.day, now.hour + 1);
      final day = widget.day;
      if (day != null && !DateUtils.isSameDay(day, now)) {
        // Planned on another day: that evening, when most plans are.
        _start = DateTime(day.year, day.month, day.day, 19);
      } else if (!DateUtils.isSameDay(_start, now)) {
        // Past 11pm the next hour is tomorrow's midnight. Added to today,
        // it stays today, at the next quarter hour; from +, tomorrow
        // evening.
        _start =
            day != null
                ? DateTime(
                  now.year,
                  now.month,
                  now.day,
                  now.hour,
                  ((now.minute ~/ 15 + 1) * 15).clamp(0, 45),
                )
                : DateTime(now.year, now.month, now.day + 1, 19);
      }
      _end = _start.add(const Duration(hours: 1));
      final w = widget.proposeWindow;
      if (w != null) {
        // A free window (Phase 6): suggest its start, for up to two hours.
        final length = w.end.difference(w.start);
        _start = w.start;
        _end = w.start.add(
          length > const Duration(hours: 2) ? const Duration(hours: 2) : length,
        );
        _propose = true;
        _times = [(start: _start, end: _end)];
        if (widget.proposeTitle != null) _title.text = widget.proposeTitle!;
        if (widget.proposeNote != null) _note.text = widget.proposeNote!;
      }
      if (widget.initialText != null) _describe.text = widget.initialText!;
      return;
    }
    final d = CoupleEventDraft.fromItem(item);
    _title.text = d.title;
    _note.text = d.note ?? '';
    _location.text = d.locationName ?? '';
    _allDay = d.allDay;
    _start = d.start;
    _end = d.end;
    // A ritual's week is its own row (no rule), so it never comes here.
    _occurrence =
        d.repeat != TogetherRepeat.none &&
        item.sourceRef['kind'] != 'ritual_occurrence';
    if (_occurrence) {
      _seriesStart = d.start;
      // A repeat lasts one day, so this one's end is on its own day too.
      _start = item.allDay ? item.date : (item.startsAt ?? d.start);
      _end =
          item.allDay
              ? (d.end == null ? null : item.date)
              : (item.endsAt ??
                  (d.end == null
                      ? null
                      : _start.add(d.end!.difference(d.start))));
      _openedStart = _start;
    }
    _repeat = d.repeat;
    _weekdays = {...d.weekdays};
    _interval = d.interval;
    _repeatUntil = d.repeatUntil;
    _visibility = d.visibility;
    _remind = d.remindOffsetsMin.isEmpty ? null : d.remindOffsetsMin.first;
    _ownerId = d.ownerId;
    _kind = d.kind;
    final me = ref.read(togetherMeProvider);
    final askedTo = item.sourceRef['owner_proposed_to'] as String?;
    _handoffPending = askedTo != null && askedTo != me;
    _holder =
        d.ownerId == null
            ? (_handoffPending ? 'partner' : 'nobody')
            : (d.ownerId == me ? 'me' : 'partner');
    _who =
        d.participantIds.length > 1
            ? _Who.both
            : (d.participantIds.contains(me) ? _Who.me : _Who.partner);
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    _location.dispose();
    _describe.dispose();
    super.dispose();
  }

  List<String> _participants(String? me, String? partner) {
    if (_visibility != TogetherVisibility.shared) return [if (me != null) me];
    return switch (_who) {
      _Who.both => [if (me != null) me, if (partner != null) partner],
      _Who.me => [if (me != null) me],
      _Who.partner => [if (partner != null) partner],
    };
  }

  /// Edits one of the proposed times, keeping its length.
  Future<void> _pickTime(int i) {
    final t = _times[i];
    return showCupertinoDateTimeSheet(
      context: context,
      mode:
          _allDay
              ? CupertinoDatePickerMode.date
              : CupertinoDatePickerMode.dateAndTime,
      initialDateTime: t.start,
      sheetHeight: 350.h,
      onChanged:
          (v) => setState(() {
            final length = t.end?.difference(t.start);
            _times[i] = (start: v, end: length == null ? null : v.add(length));
          }),
    );
  }

  Future<void> _pick({required bool end}) {
    final initial =
        end ? (_end ?? _start.add(const Duration(hours: 1))) : _start;
    return showCupertinoDateTimeSheet(
      context: context,
      mode:
          _allDay
              ? CupertinoDatePickerMode.date
              : CupertinoDatePickerMode.dateAndTime,
      initialDateTime: initial,
      sheetHeight: 350.h,
      onChanged:
          (v) => setState(() {
            if (end) {
              _end = v;
            } else {
              final length = _end?.difference(_start);
              _start = v;
              if (length != null) _end = v.add(length);
            }
          }),
    );
  }

  Future<T?> _choose<T>(String title, Map<T, String> options) {
    return showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      builder:
          (c) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final e in options.entries)
                  ListTile(
                    title: Text(e.value),
                    onTap: () => Navigator.of(c).pop(e.key),
                  ),
              ],
            ),
          ),
    );
  }

  /// Busy from the first tap, before any lookup, so a quick second tap
  /// can't send the event twice.
  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _saveNow();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveNow() async {
    final me = ref.read(togetherMeProvider);
    final String? partner;
    final String tz;
    try {
      partner = await ref.read(togetherPartnerIdProvider.future);
      tz = await ref.read(togetherDeviceTimezoneProvider.future);
    } catch (_) {
      // Look them up afresh next time instead of replaying this failure.
      ref.invalidate(togetherPartnerIdProvider);
      ref.invalidate(togetherDeviceTimezoneProvider);
      if (mounted) {
        context.showErrorSnackbar('Could not save that. Please try again.');
      }
      return;
    }
    // A big day is a shared event just for its creator (plan 2b R5). My own
    // stops being one if I switch it to both of us or to private; my
    // partner's stays theirs (and the server keeps the creator's kind).
    final mine = widget.item == null || widget.item!.createdBy == me;
    final demote =
        mine &&
        _kind == 'big_day' &&
        !(_visibility == TogetherVisibility.shared && _who == _Who.me);
    CoupleEventDraft draftFor({
      required DateTime start,
      DateTime? end,
      bool oneOff = false,
      Set<int>? weekdays,
    }) => CoupleEventDraft(
      title: _title.text,
      allDay: _allDay,
      start: _allDay ? DateTime(start.year, start.month, start.day) : start,
      end:
          end == null
              ? null
              : (_allDay ? DateTime(end.year, end.month, end.day) : end),
      timezone: widget.item?.tz ?? tz,
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
      locationName:
          _location.text.trim().isEmpty ? null : _location.text.trim(),
      kind: demote ? 'event' : _kind,
      // A suggestion is one-off: the server refuses a repeat on it, even
      // one picked while the suggestion was switched off. So is one
      // occurrence set apart from its series.
      repeat: _proposing || oneOff ? TogetherRepeat.none : _repeat,
      interval: _interval,
      weekdays:
          _repeat == TogetherRepeat.weekly ? (weekdays ?? _weekdays) : const {},
      repeatUntil:
          _repeat == TogetherRepeat.none || oneOff ? null : _repeatUntil,
      participantIds: _participants(me, partner),
      ownerId: switch (_holder) {
        'me' => me,
        // Asking the partner keeps whoever holds it now until they say yes.
        'partner' => _ownerId,
        _ => null,
      },
      visibility: _visibility,
      remindOffsetsMin: [if (_remind != null) _remind!],
    );
    final draft = draftFor(start: _start, end: _end);
    if (!mounted) return;
    // One occurrence is checked as itself (a one-off); the series, if
    // that's the choice, is checked below once it's known.
    final occurrence = _editing && _occurrence && !_proposing;
    final problem =
        (occurrence ? draftFor(start: _start, end: _end, oneOff: true) : draft)
            .validate();
    if (problem != null) {
      context.showErrorSnackbar(problem);
      return;
    }
    // One occurrence of a repeating event: this one, or the whole series?
    _Scope? scope;
    if (occurrence) {
      scope = await _askScope(
        'Change this one or all repeats?',
        'This one is ${MyDateFormat.toDate(widget.item!.date)}.',
      );
      if (scope == null || !mounted) return;
    }
    // "All repeats": the series moves the way this one was moved — its
    // start, its length, and (weekly) its days, so a Friday moved to a
    // Saturday makes them Saturdays; monthly and yearly take the day
    // picked, so moving one to the 29th makes them all the 29th — and is
    // checked as the series. Skipped dates are told to move the same way.
    CoupleEventDraft? allDraft;
    Map<String, int>? excludedShift;
    if (scope == _Scope.all) {
      final moved = _seriesMove(_seriesStart!, from: _openedStart!, to: _start);
      final days =
          DateTime.utc(_start.year, _start.month, _start.day)
              .difference(
                DateTime.utc(
                  _openedStart!.year,
                  _openedStart!.month,
                  _openedStart!.day,
                ),
              )
              .inDays;
      excludedShift = days == 0 ? null : moved.excludedShift;
      allDraft = draftFor(
        start: moved.start,
        end: _end == null ? null : _shift(moved.start, from: _start, to: _end!),
        weekdays: {for (final d in _weekdays) (d - 1 + days) % 7 + 1},
      );
      final seriesProblem = allDraft.validate();
      if (seriesProblem != null) {
        context.showErrorSnackbar(seriesProblem);
        return;
      }
    }
    final repo = ref.read(togetherRepositoryProvider);
    try {
      final partnerName =
          ref.read(quiz_providers.partnerNameProvider).valueOrNull ??
          'your partner';
      if (_proposing) {
        await repo.proposeEvent(widget.relationshipId, draft, [
          for (final t in _times) ProposalTime(start: t.start, end: t.end),
        ]);
        ref.invalidate(togetherNeedsProvider);
        if (!mounted) return;
        Navigator.of(context).pop('Sent to $partnerName.');
        return;
      }
      final String id;
      if (scope == _Scope.one) {
        id = await repo.detachOccurrence(
          widget.item!.id,
          widget.item!.date,
          draftFor(start: _start, end: _end, oneOff: true),
        );
      } else if (scope == _Scope.all) {
        id = widget.item!.id;
        await repo.updateEvent(id, allDraft!, excludedShift: excludedShift);
      } else if (_editing) {
        id = widget.item!.id;
        await repo.updateEvent(id, draft);
      } else {
        id = await repo.createEvent(widget.relationshipId, draft);
      }
      final partnerOwns = _ownerId != null && _ownerId != me;
      var asked = true;
      if (_visibility == TogetherVisibility.shared &&
          _holder == 'partner' &&
          !partnerOwns &&
          !_handoffPending) {
        // The event is saved either way; a failed ask must not invite a
        // second Save (and a second event).
        try {
          await repo.proposeHandoff(id);
        } catch (_) {
          asked = false;
        }
      }
      // Refetch now rather than waiting on the realtime signal.
      ref.invalidate(togetherRangeProvider);
      ref.invalidate(togetherNeedsProvider);
      if (!mounted) return;
      final done = _editing ? 'Saved' : 'Added';
      Navigator.of(
        context,
      ).pop(asked ? '$done.' : "$done, but couldn't ask $partnerName.");
    } on TogetherException catch (e) {
      if (!mounted) return;
      context.showErrorSnackbar(_errorCopy(e.code));
    } catch (_) {
      if (!mounted) return;
      context.showErrorSnackbar('Could not save that. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// "This one or all repeats?" for an edit or delete; null when they
  /// changed their mind.
  Future<_Scope?> _askScope(String title, String body) => showDialog<_Scope>(
    context: context,
    builder:
        (c) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(c).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(c).pop(_Scope.all),
              child: const Text('All repeats'),
            ),
            TextButton(
              onPressed: () => Navigator.of(c).pop(_Scope.one),
              child: const Text('This one only'),
            ),
          ],
        ),
  );

  /// [base] moved the way [from] became [to]: the same number of days and
  /// the same minutes on the clock, not an absolute duration, so moving
  /// an occurrence across a clock change still keeps 19:00 at 19:00.
  /// The series start after "All repeats" moved one occurrence [from] →
  /// [to], and how its skipped dates move. Daily and weekly move by the
  /// same days and minutes; monthly and yearly land on the day picked
  /// (the first month or year that has it), so a series on the 31st
  /// moved to the 29th becomes the 29th, not "the 31st less two days".
  ({DateTime start, Map<String, int> excludedShift}) _seriesMove(
    DateTime series, {
    required DateTime from,
    required DateTime to,
  }) {
    int lastDay(int y, int m) => DateTime(y, m + 1, 0).day;
    switch (_repeat) {
      case TogetherRepeat.monthly:
        final months =
            (to.year * 12 + to.month) - (from.year * 12 + from.month);
        var y = series.year, m = series.month + months;
        // A day this month doesn't have: the next month that has it.
        for (var i = 0; i < 12 && to.day > lastDay(y, m); i++) {
          m++;
        }
        return (
          start: DateTime(y, m, to.day, to.hour, to.minute),
          excludedShift: {'months': months, 'day': to.day},
        );
      case TogetherRepeat.yearly:
        final years = to.year - from.year;
        var y = series.year + years;
        // Feb 29: the next leap year.
        for (var i = 0; i < 8 && to.day > lastDay(y, to.month); i++) {
          y++;
        }
        return (
          start: DateTime(y, to.month, to.day, to.hour, to.minute),
          excludedShift: {'years': years, 'month': to.month, 'day': to.day},
        );
      default:
        final days =
            DateTime.utc(
              to.year,
              to.month,
              to.day,
            ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
        return (
          start: _shift(series, from: from, to: to),
          excludedShift: {'days': days},
        );
    }
  }

  static DateTime _shift(
    DateTime base, {
    required DateTime from,
    required DateTime to,
  }) {
    final days =
        DateTime.utc(
          to.year,
          to.month,
          to.day,
        ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
    final minutes = (to.hour * 60 + to.minute) - (from.hour * 60 + from.minute);
    return DateTime(
      base.year,
      base.month,
      base.day + days,
      base.hour,
      base.minute + minutes,
    );
  }

  Future<void> _delete() async {
    // About the event as saved, not edits still in the form.
    final saved = CoupleEventDraft.fromItem(widget.item!);
    final both = saved.visibility == TogetherVisibility.shared;
    if (_occurrence) {
      final scope = await _askScope(
        'Delete this one or all repeats?',
        'This one is ${MyDateFormat.toDate(widget.item!.date)}.'
            '${both ? ' It will be removed for both of you.' : ''}',
      );
      if (scope == null || !mounted) return;
      final repo = ref.read(togetherRepositoryProvider);
      await (scope == _Scope.one
          ? _run(
            () => repo.skipOccurrence(widget.item!.id, widget.item!.date),
            'Deleted this one.',
          )
          : _run(() => repo.deleteEvent(widget.item!.id), 'Deleted.'));
      return;
    }
    final ok = await ConfirmationDialog.show(
      context: context,
      type: ConfirmationType.destructive,
      title: 'Delete this from your calendar?',
      message: both
                  ? 'It will be removed for both of you.'
                  : 'It will be deleted.',
      confirmText: 'Delete',
      cancelText: 'Cancel',
    );
    if (ok != true || !mounted) return;
    await _run(
      () => ref.read(togetherRepositoryProvider).deleteEvent(widget.item!.id),
      'Deleted.',
    );
  }

  Future<void> _skipWeek() async {
    if (!await confirmRitualSkip(context) || !mounted) return;
    await _run(
      () => ref
          .read(togetherRepositoryProvider)
          .skipRitualOccurrence(widget.item!.id),
      'Skipped this week.',
    );
  }

  Future<void> _leave() => _run(
    () => ref.read(togetherRepositoryProvider).leaveEvent(widget.item!.id),
    'You left it.',
  );

  Future<void> _run(Future<void> Function() action, String done) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(togetherRangeProvider);
      if (!mounted) return;
      Navigator.of(context).pop(done);
    } on TogetherException catch (e) {
      if (!mounted) return;
      context.showErrorSnackbar(_errorCopy(e.code));
    } catch (_) {
      if (!mounted) return;
      context.showErrorSnackbar('Could not do that. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _format(DateTime d) =>
      _allDay
          ? MyDateFormat.toDate(d)
          : MyDateFormat.join([MyDateFormat.toDate(d), MyDateFormat.toTime(d)]);

  Future<void> _fillIn() async {
    final text = _describe.text.trim();
    if (text.isEmpty || _reading) return;
    // Subscriptions phase 3: AI fill-in needs Couples.
    if (!await ensurePremium(context, ref, PremiumNeed.couples)) return;
    if (!mounted) return;
    setState(() => _reading = true);
    try {
      final d = await ref
          .read(togetherAiRepositoryProvider)
          .capture(widget.relationshipId, text, DateTime.now());
      if (!mounted) return;
      setState(() {
        _title.text = d.title;
        _allDay = d.allDay;
        _start = d.start;
        // An all-day draft may span days (a trip); a timed one gets an hour.
        _end =
            d.end ?? (d.allDay ? null : d.start.add(const Duration(hours: 1)));
        // In a suggestion the times on offer are what gets sent: use the one read.
        if (_times.isNotEmpty) _times = [(start: _start, end: _end)];
        _who = d.withPartner ? _Who.both : _Who.me;
        if (d.location != null) _location.text = d.location!;
        if (d.note != null) _note.text = d.note!;
      });
      context.showSuccessSnackbar('Filled in. Check it, then save.');
    } on TogetherAiException catch (e) {
      if (!mounted) return;
      if (e.code == 'PREMIUM_REQUIRED') {
        showPremiumPaywall(context, PremiumNeed.couples);
        return;
      }
      if (e.code == 'CONSENT_REQUIRED' || e.code == 'FEATURE_DISABLED') {
        ref.invalidate(togetherAiAvailableProvider(widget.relationshipId));
      }
      context.showErrorSnackbar(switch (e.code) {
        'CONSENT_REQUIRED' ||
        'FEATURE_DISABLED' => "AI help isn't available for you two right now.",
        'RATE_LIMITED' =>
          "You've used today's AI help. Try again in ${((e.retryAfterSeconds ?? 3600) / 3600).ceil()} hours.",
        _ => "Couldn't read that. Try again, or fill it in yourself.",
      });
    } catch (_) {
      if (mounted) {
        context.showErrorSnackbar(
          "Couldn't read that. Try again, or fill it in yourself.",
        );
      }
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final me = ref.watch(togetherMeProvider);
    final aiAsync = ref.watch(
      togetherAiAvailableProvider(widget.relationshipId),
    );
    final aiOn = widget.item == null && (aiAsync.valueOrNull ?? false);
    // No AI help (known, or failed to check): a shared note fills the title
    // and note instead, once, without overwriting anything typed.
    final sharedText = widget.initialText;
    if (sharedText != null &&
        !_sharedApplied &&
        widget.item == null &&
        (aiAsync.valueOrNull == false || aiAsync.hasError)) {
      _sharedApplied = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final f = sharedCaptureFallback(sharedText);
        setState(() {
          if (_title.text.trim().isEmpty) _title.text = f.title;
          if (_note.text.trim().isEmpty && f.note != null) _note.text = f.note!;
        });
      });
    }
    final partnerName =
        ref.watch(quiz_providers.partnerNameProvider).valueOrNull ?? 'Partner';
    final coupleName = coupleLabel(
      ref.watch(coupleNameProvider(widget.relationshipId)).valueOrNull,
    );
    final item = widget.item;
    final mine = item == null || item.createdBy == me;
    // A ritual's week is skipped rather than deleted or left (Phase 3
    // review #2): a deleted week would be laid out again by the next run.
    final ritualWeek = item?.sourceRef['kind'] == 'ritual_occurrence';
    final export = item == null ? null : calendarExportFor(item, me);
    final memorable =
        item != null &&
        canAddMemory(item, ref.watch(togetherClockProvider)(), me);
    final canDelete =
        item != null &&
        !ritualWeek &&
        (mine || item.visibility == TogetherVisibility.shared);
    final canLeave =
        item != null &&
        !ritualWeek &&
        !mine &&
        item.participantIds.contains(me) &&
        item.participantIds.length > 1;
    final shared = _visibility == TogetherVisibility.shared;

    final rowPadding = const EdgeInsets.symmetric(vertical: Spacing.xs);
    final rowIconColor = colorScheme.primary;
    final labelStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
      color: colorScheme.onSurface.withValues(alpha: 0.6),
    );
    // A small label over a picker inside a card.
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: Spacing.sm, bottom: Spacing.sm),
      child: Text(text, style: labelStyle),
    );
    final hasActions =
        canLeave || export != null || memorable || ritualWeek;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Stays put while the cards scroll. Not "event" (owner
            // 2026-12-08): Planning has an Events category of its own.
            BottomSheetHeader(
              title: _editing ? 'Edit' : 'Add to the calendar',
              icon: Icons.event_rounded,
              actionLabel: 'Save',
              onPressed: _busy ? null : _save,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  top: Spacing.sm,
                  bottom: Spacing.xl,
                ),
                // Related fields together on flat cards, each with a line
                // under it on how it works (owner 2026-12-08, as the
                // reminder sheet).
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (aiOn)
                      FormSectionCard(
                        headingBelow: true,
                        title: 'Describe it',
                        hint:
                            'Type it the way you\'d say it, then tap Fill in and check what it filled.',
                        children: [
                          AppTextFormField(
                            controller: _describe,
                            label: 'Describe it',
                            hintText: 'e.g. dinner with Kofi Sat 7pm',
                            maxLength: 300,
                          ),
                          // Full-width field above, the action under it: at
                          // 320pt a side-by-side button squeezed the field.
                          Align(
                            alignment: Alignment.centerRight,
                            child:
                                _reading
                                    ? const Padding(
                                      padding: EdgeInsets.all(Spacing.sm),
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    )
                                    : TextButton.icon(
                                      onPressed: _fillIn,
                                      icon: const Icon(
                                        Icons.auto_awesome_rounded,
                                        size: 18,
                                      ),
                                      label: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text('Fill in'),
                                          SizedBox(width: Spacing.xs),
                                          PlusMark(feature: 'Fill in'),
                                        ],
                                      ),
                                    ),
                          ),
                        ],
                      ),
                    FormSectionCard(
                      headingBelow: true,
                      title: 'What',
                      hint: 'Give it a name you\'ll both recognise, and a place if it has one.',
                      children: [
                        AppTextFormField(
                          controller: _title,
                          label: 'Title',
                          hintText: 'Dinner, a trip, the dentist…',
                          autofocus: !_editing,
                          textCapitalization: TextCapitalization.sentences,
                        ),
                        AppTextFormField(
                          controller: _location,
                          label: 'Where (optional)',
                          maxLength: 120,
                        ),
                      ],
                    ),
                    FormSectionCard(
                      headingBelow: true,
                      title: 'When',
                      hint:
                          _proposing
                              ? 'You\'ll offer the times below for $partnerName to choose from.'
                              : 'Set when it starts. Turn on All day for a trip or a day off.',
                      children: [
                        InfoRowWidget(
                          title: 'All day',
                          subtitle: '',
                          icon: Icons.wb_sunny_outlined,
                          iconColor: rowIconColor,
                          padding: rowPadding,
                          showAvatar: false,
                          showDivider: true,
                          isToggleItem: true,
                          toggleValue: _allDay,
                          onToggleChanged:
                              (v) => setState(() {
                                _allDay = v;
                                // An evening hour that runs past midnight
                                // isn't a two-day plan: all day, it's just
                                // its start day.
                                final e = _end;
                                if (v &&
                                    e != null &&
                                    e.difference(_start).inHours < 24) {
                                  _endBeforeAllDay = e;
                                  _end = null;
                                } else if (!v &&
                                    _end == null &&
                                    _endBeforeAllDay != null) {
                                  _end = _endBeforeAllDay;
                                  _endBeforeAllDay = null;
                                }
                              }),
                        ),
                        if (!_proposing) ...[
                          InfoRowWidget(
                            title: _format(_start),
                            subtitle: 'Starts',
                            icon: Icons.schedule_rounded,
                            iconColor: rowIconColor,
                            padding: rowPadding,
                            showAvatar: false,
                            showDivider: true,
                            disableTrailing: true,
                            onTap: () => _pick(end: false),
                          ),
                          InfoRowWidget(
                            title: _end == null ? 'Add an end' : _format(_end!),
                            subtitle: 'Ends',
                            icon: Icons.schedule_outlined,
                            iconColor: rowIconColor,
                            padding: rowPadding,
                            showAvatar: false,
                            showDivider: true,
                            disableTrailing: true,
                            onTap: () => _pick(end: true),
                          ),
                        ],
                        InfoRowWidget(
                          title: _repeatLabels[_repeat]!,
                          subtitle: 'Repeats',
                          icon: Icons.repeat_rounded,
                          iconColor: rowIconColor,
                          padding: rowPadding,
                          showAvatar: false,
                          showDivider: true,
                          disableTrailing: true,
                          onTap:
                              _proposing
                                  ? null
                                  : () async {
                                    final r = await _choose(
                                      'Repeats',
                                      _repeatLabels,
                                    );
                                    if (r != null) {
                                      setState(() {
                                        _repeat = r;
                                        if (r == TogetherRepeat.weekly &&
                                            _weekdays.isEmpty) {
                                          _weekdays = {_start.weekday};
                                        }
                                      });
                                    }
                                  },
                        ),
                        if (_repeat == TogetherRepeat.weekly)
                          Padding(
                            padding: const EdgeInsets.only(top: Spacing.sm),
                            child: Wrap(
                              spacing: Spacing.xs,
                              runSpacing: Spacing.xs,
                              children: [
                                for (var d = 1; d <= 7; d++)
                                  FilterChip(
                                    label: Text(_weekdayShort[d - 1]),
                                    selected: _weekdays.contains(d),
                                    // The last day stays: a weekly repeat
                                    // needs one.
                                    onSelected:
                                        (on) => setState(() {
                                          if (on) {
                                            _weekdays.add(d);
                                          } else if (_weekdays.length > 1) {
                                            _weekdays.remove(d);
                                          }
                                        }),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    FormSectionCard(
                      headingBelow: true,
                      title: 'Who it’s for',
                      hint:
                          widget.item == null && shared && _who != _Who.me
                              ? 'Choose who it\'s for. Not sure of the time? Ask $partnerName to pick from up to three.'
                              : 'Choose who it\'s for.',
                      children: [
                        label('Who it’s for'),
                        SegmentedButton<_Who>(
                          showSelectedIcon: false,
                          segments: [
                            // The couple by their chosen name ("Couples"
                            // until then).
                            ButtonSegment(
                              value: _Who.both,
                              label: Text(
                                coupleName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const ButtonSegment(
                              value: _Who.me,
                              label: Text('Me'),
                            ),
                            ButtonSegment(
                              value: _Who.partner,
                              label: Text(partnerName),
                            ),
                          ],
                          selected: {shared ? _who : _Who.me},
                          onSelectionChanged:
                              shared
                                  ? (s) => setState(() => _who = s.first)
                                  : null,
                        ),
                        if (shared && _who == _Who.me && !_proposing) ...[
                          const Gap(Spacing.sm),
                          InfoRowWidget(
                            title: 'A big day for me',
                            subtitle:
                                '$partnerName will be reminded to wish you luck',
                            icon: Icons.star_outline_rounded,
                            iconColor: rowIconColor,
                            padding: rowPadding,
                            showAvatar: false,
                            showDivider: true,
                            isToggleItem: true,
                            toggleValue: _kind == 'big_day',
                            onToggleChanged:
                                (v) => setState(
                                  () => _kind = v ? 'big_day' : 'event',
                                ),
                          ),
                        ],
                        if (widget.item == null &&
                            shared &&
                            _who != _Who.me) ...[
                          const Gap(Spacing.sm),
                          InfoRowWidget(
                            title: 'Ask $partnerName to pick',
                            subtitle: 'Offer up to three times',
                            icon: Icons.how_to_vote_outlined,
                            iconColor: rowIconColor,
                            padding: rowPadding,
                            showAvatar: false,
                            showDivider: true,
                            isToggleItem: true,
                            toggleValue: _propose,
                            onToggleChanged:
                                (v) => setState(() {
                                  _propose = v;
                                  if (v) {
                                    _repeat = TogetherRepeat.none;
                                    if (_times.isEmpty) {
                                      _times = [(start: _start, end: _end)];
                                    }
                                  }
                                }),
                          ),
                          if (_proposing) ...[
                            for (var i = 0; i < _times.length; i++)
                              InfoRowWidget(
                                title: _format(_times[i].start),
                                subtitle: 'Option ${i + 1}',
                                icon: Icons.schedule_rounded,
                                iconColor: rowIconColor,
                                padding: rowPadding,
                                showAvatar: false,
                                showDivider: true,
                                disableTrailing: true,
                                onTap: () => _pickTime(i),
                              ),
                            if (_times.length < 3)
                              InfoRowWidget(
                                title: 'Add another time',
                                subtitle: '',
                                icon: Icons.add_rounded,
                                iconColor: rowIconColor,
                                padding: rowPadding,
                                showAvatar: false,
                                showDivider: true,
                                disableTrailing: true,
                                onTap:
                                    () => setState(() {
                                      final last = _times.last;
                                      _times = [
                                        ..._times,
                                        (
                                          start: last.start.add(
                                            const Duration(days: 1),
                                          ),
                                          end: last.end?.add(
                                            const Duration(days: 1),
                                          ),
                                        ),
                                      ];
                                    }),
                              ),
                          ],
                        ],
                      ],
                    ),
                    FormSectionCard(
                      headingBelow: true,
                      title: 'Who can see it',
                      hint:
                          shared
                              ? 'Busy only shows $partnerName you\'re busy, without the details. Whoever holds it makes sure it happens.'
                              : 'Busy only shows $partnerName you\'re busy, without the details. Just me keeps it to yourself.',
                      children: [
                        label('Who can see it'),
                        SegmentedButton<TogetherVisibility>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: TogetherVisibility.shared,
                              label: Text('Both'),
                            ),
                            ButtonSegment(
                              value: TogetherVisibility.busyOnly,
                              label: Text('Busy only'),
                            ),
                            ButtonSegment(
                              value: TogetherVisibility.private,
                              label: Text('Just me'),
                            ),
                          ],
                          selected: {_visibility},
                          onSelectionChanged:
                              mine
                                  ? (s) => setState(() => _visibility = s.first)
                                  : null,
                        ),
                        if (shared) ...[
                          label("Who's holding it"),
                          SegmentedButton<String>(
                            key: const Key('owner-picker'),
                            showSelectedIcon: false,
                            segments: [
                              const ButtonSegment(
                                value: 'nobody',
                                label: Text('Nobody'),
                              ),
                              const ButtonSegment(
                                value: 'me',
                                label: Text('Me'),
                              ),
                              ButtonSegment(
                                value: 'partner',
                                label: Text(partnerName),
                              ),
                            ],
                            selected: {_holder},
                            onSelectionChanged:
                                (s) => setState(() => _holder = s.first),
                          ),
                        ],
                      ],
                    ),
                    FormSectionCard(
                      headingBelow: true,
                      title: 'Remind',
                      hint: 'Get a notification before it starts.',
                      children: [
                        InfoRowWidget(
                          title: _remindChoices[_remind] ?? 'No reminder',
                          subtitle: 'Remind',
                          icon: Icons.notifications_none_rounded,
                          iconColor: rowIconColor,
                          padding: rowPadding,
                          showAvatar: false,
                          showDivider: true,
                          disableTrailing: true,
                          onTap: () async {
                            final picked = await _choose('Remind', {
                              for (final e in _remindChoices.entries)
                                (e.key ?? -1): e.value,
                            });
                            if (picked != null) {
                              setState(
                                () => _remind = picked == -1 ? null : picked,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                    FormSectionCard(
                      headingBelow: true,
                      title: 'Note',
                      hint: 'Add anything that helps, like what to bring.',
                      children: [
                        AppTextFormField(
                          controller: _note,
                          label: 'Note (optional)',
                          maxLines: 3,
                          maxLength: 500,
                        ),
                      ],
                    ),
                    if (hasActions)
                      FormSectionCard(
                        headingBelow: true,
                        title: 'More',
                        children: [
                          if (canLeave)
                            InfoRowWidget(
                              title: 'I can’t make it',
                              subtitle: 'Takes you off it',
                              icon: Icons.logout_rounded,
                              iconColor: rowIconColor,
                              padding: rowPadding,
                              showAvatar: false,
                              showDivider: true,
                              disableTrailing: true,
                              onTap: _busy ? null : _leave,
                            ),
                          if (export != null)
                            InfoRowWidget(
                              title: 'Save to my phone’s calendar',
                              subtitle:
                                  export.onlyThisTime
                                      ? 'This time only: your calendar can’t repeat it the same way'
                                      : 'Opens your calendar app, ready to save',
                              icon: Icons.event_available_rounded,
                              iconColor: rowIconColor,
                              padding: rowPadding,
                              showAvatar: false,
                              showDivider: true,
                              disableTrailing: true,
                              onTap: () async {
                                try {
                                  await ref
                                      .read(calendarExporterProvider)
                                      .add(export);
                                } catch (_) {
                                  if (context.mounted) {
                                    context.showErrorSnackbar(
                                      'Your calendar app could not be opened.',
                                    );
                                  }
                                }
                              },
                            ),
                          if (memorable)
                            InfoRowWidget(
                              title: 'Add a memory',
                              subtitle: 'A line about how it went',
                              icon: Icons.edit_note_rounded,
                              iconColor: rowIconColor,
                              padding: rowPadding,
                              showAvatar: false,
                              showDivider: true,
                              disableTrailing: true,
                              onTap:
                                  _busy
                                      ? null
                                      : () {
                                        final navigator = Navigator.of(context);
                                        final host = navigator.context;
                                        navigator.pop();
                                        showAddMemorySheet(
                                          host,
                                          eventId: item.id,
                                          title: item.title,
                                        );
                                      },
                            ),
                          if (ritualWeek)
                            InfoRowWidget(
                              title: 'Skip this week',
                              subtitle:
                                  'No problem — it’ll be back the week after',
                              icon: Icons.redo_rounded,
                              iconColor: rowIconColor,
                              padding: rowPadding,
                              showAvatar: false,
                              showDivider: true,
                              disableTrailing: true,
                              onTap: _busy ? null : _skipWeek,
                            ),
                        ],
                      ),
                    if (canDelete) ...[
                      const Gap(Spacing.sm),
                      // The app's outlined button, in the error colour (as
                      // the reminder sheet).
                      AppButton(
                        key: const ValueKey('event-delete'),
                        label: 'Delete',
                        variant: ButtonVariant.outline,
                        prefixIcon: Icons.delete_outline_rounded,
                        prefixIconColor: colorScheme.error,
                        outlineColor: colorScheme.error,
                        textColor: colorScheme.error,
                        onPressed: _busy ? null : _delete,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
