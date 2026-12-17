import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/widgets/form_section_card.dart';
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    as quiz_providers;
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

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

Map<int?, String> _remindChoices(AppLocalizations l) => {
  null: l.together_remindNone,
  0: l.together_remindAtTime,
  60: l.together_remind1Hour,
  1440: l.together_remind1Day,
};

Map<TogetherRepeat, String> _repeatLabels(AppLocalizations l) => {
  TogetherRepeat.none: l.together_repeatNone,
  TogetherRepeat.daily: l.together_repeatDaily,
  TogetherRepeat.weekly: l.together_everyWeek,
  TogetherRepeat.monthly: l.together_repeatMonthly,
  TogetherRepeat.yearly: l.together_repeatYearly,
};

/// Short weekday name; 2024-01-01 was a Monday.
String _weekdayShort(int weekday) =>
    DateFormat.E().format(DateTime(2024, 1, weekday));

String _errorCopy(AppLocalizations l, String code) => switch (code) {
  'not_found' => l.together_errNotFound,
  'owner_handoff' => l.together_errOwnerHandoff,
  'forbidden' => l.together_errForbidden,
  _ => l.together_saveFailed,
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
    final l = AppLocalizations.of(context)!;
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
        context.showErrorSnackbar(l.together_saveFailed);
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
            .validate(l);
    if (problem != null) {
      context.showErrorSnackbar(problem);
      return;
    }
    // One occurrence of a repeating event: this one, or the whole series?
    _Scope? scope;
    if (occurrence) {
      scope = await _askScope(
        l.together_scopeChangeTitle,
        l.together_scopeThisOne(MyDateFormat.toDate(widget.item!.date)),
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
      final seriesProblem = allDraft.validate(l);
      if (seriesProblem != null) {
        context.showErrorSnackbar(seriesProblem);
        return;
      }
    }
    final repo = ref.read(togetherRepositoryProvider);
    try {
      final partnerName =
          ref.read(quiz_providers.partnerNameProvider).valueOrNull ??
          l.together_yourPartnerLower;
      if (_proposing) {
        await repo.proposeEvent(widget.relationshipId, draft, [
          for (final t in _times) ProposalTime(start: t.start, end: t.end),
        ]);
        ref.invalidate(togetherNeedsProvider);
        if (!mounted) return;
        Navigator.of(context).pop(l.together_sentTo(partnerName));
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
      Navigator.of(context).pop(
        asked
            ? (_editing ? l.together_saved : l.together_added)
            : (_editing
                ? l.together_savedCouldntAsk(partnerName)
                : l.together_addedCouldntAsk(partnerName)),
      );
    } on TogetherException catch (e) {
      if (!mounted) return;
      context.showErrorSnackbar(_errorCopy(l, e.code));
    } catch (_) {
      if (!mounted) return;
      context.showErrorSnackbar(l.together_saveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// "This one or all repeats?" for an edit or delete; null when they
  /// changed their mind.
  Future<_Scope?> _askScope(String title, String body) {
    final l = AppLocalizations.of(context)!;
    return showDialog<_Scope>(
    context: context,
    builder:
        (c) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(c).pop(),
              child: Text(l.together_cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(c).pop(_Scope.all),
              child: Text(l.together_allRepeats),
            ),
            TextButton(
              onPressed: () => Navigator.of(c).pop(_Scope.one),
              child: Text(l.together_thisOneOnly),
            ),
          ],
        ),
  );
  }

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
    final l = AppLocalizations.of(context)!;
    // About the event as saved, not edits still in the form.
    final saved = CoupleEventDraft.fromItem(widget.item!);
    final both = saved.visibility == TogetherVisibility.shared;
    if (_occurrence) {
      final scope = await _askScope(
        l.together_scopeDeleteTitle,
        both
            ? l.together_scopeThisOneBoth(
              MyDateFormat.toDate(widget.item!.date),
            )
            : l.together_scopeThisOne(MyDateFormat.toDate(widget.item!.date)),
      );
      if (scope == null || !mounted) return;
      final repo = ref.read(togetherRepositoryProvider);
      await (scope == _Scope.one
          ? _run(
            () => repo.skipOccurrence(widget.item!.id, widget.item!.date),
            l.together_deletedThisOne,
          )
          : _run(() => repo.deleteEvent(widget.item!.id), l.together_deleted));
      return;
    }
    final ok = await ConfirmationDialog.show(
      context: context,
      type: ConfirmationType.destructive,
      title: l.together_deleteEventTitle,
      message: both ? l.together_deleteBoth : l.together_deleteOnlyYou,
      confirmText: l.together_delete,
      cancelText: l.together_cancel,
    );
    if (ok != true || !mounted) return;
    await _run(
      () => ref.read(togetherRepositoryProvider).deleteEvent(widget.item!.id),
      l.together_deleted,
    );
  }

  Future<void> _skipWeek() async {
    if (!await confirmRitualSkip(context) || !mounted) return;
    await _run(
      () => ref
          .read(togetherRepositoryProvider)
          .skipRitualOccurrence(widget.item!.id),
      AppLocalizations.of(context)!.together_skippedWeek,
    );
  }

  Future<void> _leave() => _run(
    () => ref.read(togetherRepositoryProvider).leaveEvent(widget.item!.id),
    AppLocalizations.of(context)!.together_youLeft,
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
      context.showErrorSnackbar(_errorCopy(AppLocalizations.of(context)!, e.code));
    } catch (_) {
      if (!mounted) return;
      context.showErrorSnackbar(AppLocalizations.of(context)!.together_actionFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _format(DateTime d) =>
      _allDay
          ? MyDateFormat.toDate(d)
          : MyDateFormat.join([MyDateFormat.toDate(d), MyDateFormat.toTime(d)]);

  Future<void> _fillIn() async {
    final l = AppLocalizations.of(context)!;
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
      context.showSuccessSnackbar(l.together_filledIn);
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
        'FEATURE_DISABLED' => l.together_aiOff,
        'RATE_LIMITED' => l.together_aiRateLimitedHours(
          ((e.retryAfterSeconds ?? 3600) / 3600).ceil(),
        ),
        _ => l.together_aiReadFailed,
      });
    } catch (_) {
      if (mounted) {
        context.showErrorSnackbar(l.together_aiReadFailed);
      }
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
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
        ref.watch(quiz_providers.partnerNameProvider).valueOrNull ??
        l.together_partnerFallback;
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
              title: _editing ? l.together_edit : l.together_addToCalendar,
              icon: Icons.event_rounded,
              actionLabel: l.together_save,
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
                        title: l.together_describeIt,
                        hint: l.together_describeHint,
                        children: [
                          AppTextFormField(
                            controller: _describe,
                            label: l.together_describeIt,
                            hintText: l.together_describePlaceholder,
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
                                      label: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(l.together_fillIn),
                                          const SizedBox(width: Spacing.xs),
                                          PlusMark(feature: l.together_fillIn),
                                        ],
                                      ),
                                    ),
                          ),
                        ],
                      ),
                    FormSectionCard(
                      headingBelow: true,
                      title: l.together_what,
                      hint: l.together_whatHint,
                      children: [
                        AppTextFormField(
                          controller: _title,
                          label: l.together_titleLabel,
                          hintText: l.together_titlePlaceholder,
                          autofocus: !_editing,
                          textCapitalization: TextCapitalization.sentences,
                        ),
                        AppTextFormField(
                          controller: _location,
                          label: l.together_whereOptional,
                          maxLength: 120,
                        ),
                      ],
                    ),
                    FormSectionCard(
                      headingBelow: true,
                      title: l.together_whenHeading,
                      hint:
                          _proposing
                              ? l.together_whenProposeHint(partnerName)
                              : l.together_whenHintDefault,
                      children: [
                        InfoRowWidget(
                          title: l.together_allDay,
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
                            subtitle: l.together_starts,
                            icon: Icons.schedule_rounded,
                            iconColor: rowIconColor,
                            padding: rowPadding,
                            showAvatar: false,
                            showDivider: true,
                            disableTrailing: true,
                            onTap: () => _pick(end: false),
                          ),
                          InfoRowWidget(
                            title: _end == null ? l.together_addEnd : _format(_end!),
                            subtitle: l.together_ends,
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
                          title: _repeatLabels(l)[_repeat]!,
                          subtitle: l.together_repeats,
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
                                      l.together_repeats,
                                      _repeatLabels(l),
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
                                    label: Text(_weekdayShort(d)),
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
                      title: l.together_whoFor,
                      hint:
                          widget.item == null && shared && _who != _Who.me
                              ? l.together_whoForHintAsk(partnerName)
                              : l.together_whoForHint,
                      children: [
                        label(l.together_whoFor),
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
                            ButtonSegment(
                              value: _Who.me,
                              label: Text(l.together_me),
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
                            title: l.together_bigDayForMe,
                            subtitle: l.together_bigDayForMeHint(partnerName),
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
                            title: l.together_askToPick(partnerName),
                            subtitle: l.together_askToPickHint,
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
                                subtitle: l.together_option(i + 1),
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
                                title: l.together_addAnotherTime,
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
                      title: l.together_whoCanSee,
                      hint:
                          shared
                              ? l.together_whoCanSeeHintShared(partnerName)
                              : l.together_whoCanSeeHintPrivate(partnerName),
                      children: [
                        label(l.together_whoCanSee),
                        SegmentedButton<TogetherVisibility>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: TogetherVisibility.shared,
                              label: Text(l.together_visBoth),
                            ),
                            ButtonSegment(
                              value: TogetherVisibility.busyOnly,
                              label: Text(l.together_visBusyOnly),
                            ),
                            ButtonSegment(
                              value: TogetherVisibility.private,
                              label: Text(l.together_visJustMe),
                            ),
                          ],
                          selected: {_visibility},
                          onSelectionChanged:
                              mine
                                  ? (s) => setState(() => _visibility = s.first)
                                  : null,
                        ),
                        if (shared) ...[
                          label(l.together_whoHolding),
                          SegmentedButton<String>(
                            key: const Key('owner-picker'),
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: 'nobody',
                                label: Text(l.together_holderNobody),
                              ),
                              ButtonSegment(
                                value: 'me',
                                label: Text(l.together_me),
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
                      title: l.together_remindHeading,
                      hint: l.together_remindHint,
                      children: [
                        InfoRowWidget(
                          title:
                              _remindChoices(l)[_remind] ??
                              l.together_remindNone,
                          subtitle: l.together_remindHeading,
                          icon: Icons.notifications_none_rounded,
                          iconColor: rowIconColor,
                          padding: rowPadding,
                          showAvatar: false,
                          showDivider: true,
                          disableTrailing: true,
                          onTap: () async {
                            final picked = await _choose(l.together_remindHeading, {
                              for (final e in _remindChoices(l).entries)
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
                      title: l.together_noteHeading,
                      hint: l.together_noteHint,
                      children: [
                        AppTextFormField(
                          controller: _note,
                          label: l.together_noteOptional,
                          maxLines: 3,
                          maxLength: 500,
                        ),
                      ],
                    ),
                    if (hasActions)
                      FormSectionCard(
                        headingBelow: true,
                        title: l.together_more,
                        children: [
                          if (canLeave)
                            InfoRowWidget(
                              title: l.together_cantMakeIt,
                              subtitle: l.together_cantMakeItHint,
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
                              title: l.together_saveToPhone,
                              subtitle:
                                  export.onlyThisTime
                                      ? l.together_saveToPhoneOnlyThis
                                      : l.together_saveToPhoneHint,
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
                                      l.together_calendarAppFailed,
                                    );
                                  }
                                }
                              },
                            ),
                          if (memorable)
                            InfoRowWidget(
                              title: l.together_addMemory,
                              subtitle: l.together_addMemoryHint,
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
                              title: l.together_skipWeek,
                              subtitle: l.together_skipSubtitle,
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
                        label: l.together_delete,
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
