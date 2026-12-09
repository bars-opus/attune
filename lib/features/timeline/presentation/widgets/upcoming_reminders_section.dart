// Reminder date helpers the calendar uses (its dots and its day lists).
// The old Upcoming reminders list is gone (owner 2026-12-08): the Month
// tab lists reminders as the Agenda does.
import 'package:attune/features/reminders/data/models/reminder_model.dart';

/// The last valid day of [month] in [year] — Dart's DateTime constructor
/// silently rolls an out-of-range day into the next month instead of
/// clamping (e.g. DateTime(2026, 2, 29) becomes March 1st, 2026, since 2026
/// isn't a leap year), which would otherwise make a Feb 29th reminder fire
/// a day late and on the wrong month in every non-leap year. Mirrors
/// REMINDERS.md's server-side generator, which explicitly specifies firing
/// on Feb 28 in non-leap years rather than skipping the reminder.
int _lastDayOfMonth(int year, int month) {
  return DateTime(year, month + 1, 0).day;
}

/// The reminder's next real-world occurrence — itself for a one-off, or
/// this year's (or next year's, if this year's has already passed)
/// month/day for a yearly-recurring reminder, with the day clamped to the
/// target month's actual length. Ported from
/// CouplesCalendarScreen._nextOccurrence.
DateTime nextOccurrence(ReminderModel reminder, {DateTime? now}) {
  if (!reminder.isRecurring) return reminder.remindAt;
  final today = now ?? DateTime.now();

  DateTime occurrenceInYear(int year) {
    final month = reminder.remindAt.month;
    final day = reminder.remindAt.day.clamp(1, _lastDayOfMonth(year, month));
    return DateTime(year, month, day);
  }

  var next = occurrenceInYear(today.year);
  if (next.isBefore(DateTime(today.year, today.month, today.day))) {
    next = occurrenceInYear(today.year + 1);
  }
  return next;
}

/// Reminders whose next occurrence falls within the next 3 months, i.e.
/// what belongs in the Upcoming section — a one-off reminder from the past
/// is excluded entirely rather than sorting to the top with a negative
/// countdown, and anything further out than 3 months is left off so the
/// section stays a near-term glance rather than a full future log.
List<ReminderModel> upcomingReminders(
  List<ReminderModel> reminders, {
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final startOfToday = DateTime(today.year, today.month, today.day);
  final horizon = DateTime(today.year, today.month + 3, today.day);
  return reminders.where((reminder) {
    final occurrence = nextOccurrence(reminder, now: now);
    return !occurrence.isBefore(startOfToday) && occurrence.isBefore(horizon);
  }).toList();
}

/// Every reminder that falls in [month], keyed by its calendar date: a
/// yearly one in any year (Feb 29 → Feb 28 in non-leap years), a one-off
/// only in its own month. Unlike [upcomingReminders] there is no 3-month
/// horizon: the calendar shows whatever month the couple is looking at.
Map<DateTime, List<ReminderModel>> remindersByDateInMonth(
  List<ReminderModel> reminders,
  DateTime month,
) {
  final grouped = <DateTime, List<ReminderModel>>{};
  for (final reminder in reminders) {
    final at = reminder.remindAt;
    final DateTime date;
    if (reminder.isRecurring) {
      if (at.month != month.month) continue;
      final day = at.day.clamp(1, _lastDayOfMonth(month.year, month.month));
      date = DateTime(month.year, month.month, day);
    } else {
      if (at.year != month.year || at.month != month.month) continue;
      date = DateTime(at.year, at.month, at.day);
    }
    grouped.putIfAbsent(date, () => []).add(reminder);
  }
  return grouped;
}

/// Timeline event ids that already have a reminder representing them —
/// a reminder created via AddEditReminderScreen's "Add to Timeline too?"
/// flow produces both a ReminderModel and a linked TimelineEventModel for
/// the same real-world date. Callers exclude these ids from the Timeline
/// section's past-moments log so the event isn't shown twice while its
/// reminder is still upcoming/active. Ported from
/// CalendarMonthView's linkedTimelineEventIds computation.
Set<String> linkedTimelineEventIds(List<ReminderModel> reminders) {
  return reminders
      .map((reminder) => reminder.linkedTimelineEventId)
      .whereType<String>()
      .toSet();
}
