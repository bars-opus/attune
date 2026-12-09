// The couple's time together, from About us's "Together since" (owner
// 2026-12-08): the days in it and the anniversary coming up (the span in
// words is About us's own, timeTogetherText). Pure: civil dates only,
// so a clock change or a time zone never moves a day.

/// [d] as a civil date (no time of day).
DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// [month]'s [day] in [year], a 29 February falling on the 28th in a year
/// without one (as the anniversary reminders do).
DateTime _clamped(int year, int month, int day) {
  final last = DateTime(year, month + 1, 0).day;
  return DateTime(year, month, day > last ? last : day);
}

/// Whole days from [from] to [to] (civil dates, counted in UTC).
int _daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(
      to.year,
      to.month,
      to.day,
    ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// Whole days from [since] to [now]'s calendar day; never below 0 (a
/// future date is 0). The days-together count, on the Conversations card
/// and the time-together page alike.
int daysTogetherCount(DateTime since, DateTime now) {
  final days = _daysBetween(since, now);
  return days < 0 ? 0 : days;
}

/// The next anniversary of [since] on or after [now] (today counts), which
/// one it is (1st, 2nd…), and the last one before it (or [since] itself
/// before the first): the countdown's span.
({DateTime next, int number, DateTime previous}) nextAnniversary(
  DateTime since,
  DateTime now,
) {
  final from = _day(since);
  final today = _day(now);
  var year = today.year;
  var next = _clamped(year, from.month, from.day);
  if (next.isBefore(today)) next = _clamped(++year, from.month, from.day);
  // Never the start day itself: the first anniversary is a year on.
  if (!next.isAfter(from)) next = _clamped(++year, from.month, from.day);
  final number = year - from.year;
  final previous =
      number <= 1 ? from : _clamped(year - 1, from.month, from.day);
  return (next: next, number: number, previous: previous);
}

/// "1st", "2nd", "3rd", "4th", "11th", "21st"…
String ordinal(int n) {
  final tens = n % 100;
  if (tens >= 11 && tens <= 13) return '${n}th';
  return switch (n % 10) {
    1 => '${n}st',
    2 => '${n}nd',
    3 => '${n}rd',
    _ => '${n}th',
  };
}
