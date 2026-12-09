import 'package:attune/features/reminders/data/models/reminder_model.dart';
import 'package:attune/features/timeline/presentation/widgets/upcoming_reminders_section.dart';
import 'package:flutter_test/flutter_test.dart';

ReminderModel _reminder({
  required String id,
  required String title,
  required DateTime remindAt,
  String recurrence = 'none',
  String? linkedTimelineEventId,
  String type = 'anniversary',
}) {
  return ReminderModel(
    id: id,
    relationshipId: 'rel-1',
    createdBy: 'user-1',
    reminderType: type,
    title: title,
    remindAt: remindAt,
    recurrence: recurrence,
    sent: false,
    linkedTimelineEventId: linkedTimelineEventId,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );
}

void main() {
  group('nextOccurrence', () {
    test('one-off reminder returns remindAt unchanged', () {
      final reminder = _reminder(
        id: 'r1',
        title: 'Trip',
        remindAt: DateTime(2026, 9, 15),
      );
      final result = nextOccurrence(reminder, now: DateTime(2026, 8, 28));
      expect(result, DateTime(2026, 9, 15));
    });

    test(
      'yearly reminder not yet passed this year returns this year\'s date',
      () {
        final reminder = _reminder(
          id: 'r2',
          title: 'Anniversary',
          remindAt: DateTime(2020, 12, 25),
          recurrence: 'yearly',
        );
        final result = nextOccurrence(reminder, now: DateTime(2026, 8, 28));
        expect(result, DateTime(2026, 12, 25));
      },
    );

    test('yearly reminder already passed this year rolls to next year', () {
      final reminder = _reminder(
        id: 'r3',
        title: 'Birthday',
        remindAt: DateTime(2020, 3, 1),
        recurrence: 'yearly',
      );
      final result = nextOccurrence(reminder, now: DateTime(2026, 8, 28));
      expect(result, DateTime(2027, 3, 1));
    });

    test(
      'a Feb 29 yearly reminder clamps to Feb 28 in a non-leap year, not March 1',
      () {
        // Algorithm Quality Review Checklist v3.1, item 6.1 (boundary
        // values): DateTime(2026, 2, 29) silently rolls to March 1st since
        // 2026 isn't a leap year — this reminder must fire on Feb 28, not
        // skip to March, matching REMINDERS.md's server-side generator
        // behavior for the same edge case.
        final reminder = _reminder(
          id: 'r4',
          title: 'Leap day anniversary',
          remindAt: DateTime(2024, 2, 29), // 2024 is a leap year
          recurrence: 'yearly',
        );
        final result = nextOccurrence(reminder, now: DateTime(2026, 1, 1));
        expect(result, DateTime(2026, 2, 28));
      },
    );

    test('a Feb 29 yearly reminder fires on Feb 29 in a leap year', () {
      final reminder = _reminder(
        id: 'r5',
        title: 'Leap day anniversary',
        remindAt: DateTime(2024, 2, 29),
        recurrence: 'yearly',
      );
      final result = nextOccurrence(reminder, now: DateTime(2028, 1, 1));
      expect(result, DateTime(2028, 2, 29)); // 2028 is a leap year
    });
  });

  group('upcomingReminders', () {
    test('excludes a one-off reminder whose date has already passed', () {
      final reminders = [
        _reminder(id: 'r1', title: 'Past trip', remindAt: DateTime(2026, 7, 1)),
        _reminder(
          id: 'r2',
          title: 'Future trip',
          remindAt: DateTime(2026, 9, 15),
        ),
      ];
      final result = upcomingReminders(reminders, now: DateTime(2026, 8, 28));
      expect(result.map((r) => r.id), ['r2']);
    });

    test('includes a reminder occurring today', () {
      final reminders = [
        _reminder(id: 'r1', title: 'Today', remindAt: DateTime(2026, 8, 28)),
      ];
      final result = upcomingReminders(reminders, now: DateTime(2026, 8, 28));
      expect(result.map((r) => r.id), ['r1']);
    });

    test(
      'keeps a yearly reminder whose remindAt year is in the past, using rolled-forward date',
      () {
        final reminders = [
          _reminder(
            id: 'r1',
            title: 'Anniversary',
            remindAt: DateTime(2020, 10, 25),
            recurrence: 'yearly',
          ),
        ];
        final result = upcomingReminders(reminders, now: DateTime(2026, 8, 28));
        expect(result.map((r) => r.id), ['r1']);
      },
    );

    test('empty input yields empty output', () {
      expect(upcomingReminders(const [], now: DateTime(2026, 8, 28)), isEmpty);
    });

    test('excludes a reminder more than 3 months out', () {
      final reminders = [
        _reminder(
          id: 'r1',
          title: 'Within window',
          remindAt: DateTime(2026, 11, 20),
        ),
        _reminder(
          id: 'r2',
          title: 'Beyond window',
          remindAt: DateTime(2026, 12, 1),
        ),
      ];
      final result = upcomingReminders(reminders, now: DateTime(2026, 8, 28));
      expect(result.map((r) => r.id), ['r1']);
    });
  });

  group('linkedTimelineEventIds', () {
    test('collects ids from reminders that have a linked timeline event', () {
      final reminders = [
        _reminder(
          id: 'r1',
          title: 'A',
          remindAt: DateTime(2026, 9, 1),
          linkedTimelineEventId: 'evt-1',
        ),
        _reminder(id: 'r2', title: 'B', remindAt: DateTime(2026, 9, 2)),
        _reminder(
          id: 'r3',
          title: 'C',
          remindAt: DateTime(2026, 9, 3),
          linkedTimelineEventId: 'evt-2',
        ),
      ];
      final result = linkedTimelineEventIds(reminders);
      expect(result, {'evt-1', 'evt-2'});
    });

    test('empty when no reminders have a linked timeline event', () {
      final reminders = [
        _reminder(id: 'r1', title: 'A', remindAt: DateTime(2026, 9, 1)),
      ];
      expect(linkedTimelineEventIds(reminders), isEmpty);
    });
  });
}
