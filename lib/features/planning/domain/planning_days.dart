/// Calendar-day maths for Planning (Round 7 final review I3). Dates are
/// compared as their year, month and day, so a 23- or 25-hour day across a
/// clock change is still one day. Pure.
library;

/// Whole calendar days from [b] to [a] (negative when [a] is earlier);
/// the time of day is ignored.
int planningDayDiff(DateTime a, DateTime b) =>
    DateTime.utc(
      a.year,
      a.month,
      a.day,
    ).difference(DateTime.utc(b.year, b.month, b.day)).inDays;
