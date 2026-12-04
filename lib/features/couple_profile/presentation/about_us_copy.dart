import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/couple_profile/data/couple_profile_service.dart';
import 'package:attune/features/couple_profile/domain/couple_profile.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// About us's words for every answer (Spec 1 §3.8), one place for the
/// question flow and the About us screen. Dates only through MyDateFormat.

String stageText(AppLocalizations loc, CoupleStage stage, {String? words}) =>
    switch (stage) {
      CoupleStage.dating => loc.aboutUs_stageDating,
      CoupleStage.engaged => loc.aboutUs_stageEngaged,
      CoupleStage.married => loc.aboutUs_stageMarried,
      CoupleStage.other =>
        (words == null || words.trim().isEmpty)
            ? loc.aboutUs_stageOther
            : words.trim(),
    };

String livingText(AppLocalizations loc, Living living) => switch (living) {
  Living.together => loc.aboutUs_livingTogether,
  Living.apartNearby => loc.aboutUs_livingApartNearby,
  Living.longDistance => loc.aboutUs_livingLongDistance,
};

String childrenChoiceText(AppLocalizations loc, Children children) =>
    switch (children) {
      Children.none => loc.aboutUs_childrenNo,
      Children.yes => loc.aboutUs_childrenYes,
      Children.expecting => loc.aboutUs_childrenExpecting,
      Children.preferNotToSay => loc.aboutUs_childrenPreferNot,
    };

String ceremonyLabelText(AppLocalizations loc, CeremonyLabel label) =>
    switch (label) {
      CeremonyLabel.customary => loc.aboutUs_labelCustomary,
      CeremonyLabel.church => loc.aboutUs_labelChurch,
      CeremonyLabel.mosque => loc.aboutUs_labelMosque,
      CeremonyLabel.civil => loc.aboutUs_labelCivil,
      CeremonyLabel.other => loc.aboutUs_labelOther,
    };

/// One ceremony on the About us screen: "Customary, 1999", or the year.
String ceremonyText(AppLocalizations loc, Ceremony ceremony) {
  final year = MyDateFormat.toYear(DateTime(ceremony.year));
  final label = ceremony.label;
  return label == null
      ? year
      : loc.aboutUs_ceremonyLine(ceremonyLabelText(loc, label), year);
}

/// AU6's option for a ceremony: "Customary ceremony, 1999".
String ceremonyAnniversaryText(AppLocalizations loc, Ceremony ceremony) {
  final year = MyDateFormat.toYear(DateTime(ceremony.year));
  final label = ceremony.label;
  return label == null
      ? loc.aboutUs_anniversaryCeremonyPlain(year)
      : loc.aboutUs_anniversaryCeremony(ceremonyLabelText(loc, label), year);
}

/// "Together since": the date as precisely as it was given ("October
/// 2024"), never as time elapsed (§3.8: never an elapsed counter).
String sinceText(TogetherSince since) => switch (since.precision) {
  DatePrecision.day => MyDateFormat.toDate(since.date),
  DatePrecision.month => MyDateFormat.toMonthYear(since.date),
  DatePrecision.year => MyDateFormat.toYear(since.date),
};

String anniversaryText(AppLocalizations loc, CoupleProfile profile) =>
    switch (profile.anniversarySource) {
      AnniversarySource.off => loc.aboutUs_anniversaryOff,
      AnniversarySource.togetherSince => loc.aboutUs_anniversaryTogether,
      AnniversarySource.ceremony1 =>
        profile.ceremonies.isEmpty
            ? loc.aboutUs_anniversaryOff
            : ceremonyAnniversaryText(loc, profile.ceremonies[0]),
      AnniversarySource.ceremony2 =>
        profile.ceremonies.length < 2
            ? loc.aboutUs_anniversaryOff
            : ceremonyAnniversaryText(loc, profile.ceremonies[1]),
    };

/// "Changed by Yaw - Tue, 12 Nov" (D2: MyDateFormat.join, never a middle dot): the
/// short date this year, the full one otherwise.
String changedByText(AppLocalizations loc, FieldChange change, DateTime now) {
  final who =
      change.byMe
          ? loc.aboutUs_changedByYou
          : change.byFirstName == null
          ? loc.aboutUs_changedByPartner
          : loc.aboutUs_changedBy(change.byFirstName!);
  final when =
      change.at.year == now.year
          ? MyDateFormat.toDateShort(change.at)
          : MyDateFormat.toDate(change.at);
  return MyDateFormat.join([who, when]);
}

/// A refused write in the app's words (§3.8 Errors): the specific rule when
/// the screen can fix it, else "We couldn't save that. Try again."
String refusalText(
  AppLocalizations loc,
  AboutUsRefusal reason,
) => switch (reason) {
  AboutUsRefusal.futureDate => loc.aboutUs_errorFuture,
  AboutUsRefusal.anniversaryNeedsDay => loc.aboutUs_errorAnniversaryNeedsDay,
  AboutUsRefusal.readOnly => loc.aboutUs_errorReadOnly,
  _ => loc.flow_saveFailed,
};

/// How long since [from] (a calendar date) on [today], in whole years,
/// months and days: 2 March 2021 to 6 June 2024 is 3 years, 3 months and
/// 4 days. Whole months are stepped from [from] (a 31st steps to a short
/// month's last day), then the days left are counted.
({int years, int months, int days}) timeTogether(DateTime from, DateTime today) {
  // UTC dates, so a clock change never makes a day 23 or 25 hours.
  final start = DateTime.utc(from.year, from.month, from.day);
  final end = DateTime.utc(today.year, today.month, today.day);
  if (!end.isAfter(start)) return (years: 0, months: 0, days: 0);
  DateTime plusMonths(int n) {
    final y = start.year + (start.month - 1 + n) ~/ 12;
    final m = (start.month - 1 + n) % 12 + 1;
    final last = DateTime.utc(y, m + 1, 0).day;
    return DateTime.utc(y, m, start.day > last ? last : start.day);
  }

  var total = (end.year - start.year) * 12 + end.month - start.month;
  var stepped = plusMonths(total);
  if (stepped.isAfter(end)) {
    total -= 1;
    stepped = plusMonths(total);
  }
  return (
    years: total ~/ 12,
    months: total % 12,
    days: end.difference(stepped).inDays,
  );
}

/// "3 years, 3 months, 4 days" (owner 2026-12-02); the parts that are 0
/// left out; "Starting today" on the day itself.
String timeTogetherText(AppLocalizations loc, DateTime from, DateTime today) {
  final t = timeTogether(from, today);
  final parts = [
    if (t.years > 0) loc.aboutUs_togetherYears(t.years),
    if (t.months > 0) loc.aboutUs_togetherMonths(t.months),
    if (t.days > 0) loc.aboutUs_togetherDays(t.days),
  ];
  return parts.isEmpty ? loc.aboutUs_togetherToday : parts.join(', ');
}

/// A warm line for how long, never a judgement (owner 2026-12-02): under a
/// year, 1 to 4 years, 5 to 9, and 10 or more.
String timeTogetherCheer(AppLocalizations loc, DateTime from, DateTime today) {
  final years = timeTogether(from, today).years;
  if (years >= 10) return loc.aboutUs_cheerDecade;
  if (years >= 5) return loc.aboutUs_cheerFive;
  if (years >= 1) return loc.aboutUs_cheerYears;
  return loc.aboutUs_cheerNew;
}

/// The next anniversary of [from] on or after [today]: this year's, else
/// next year's. A 29 February is kept on 28 February in other years.
DateTime nextAnniversary(DateTime from, DateTime today) {
  DateTime on(int year) {
    final last = DateTime(year, from.month + 1, 0).day;
    return DateTime(year, from.month, from.day > last ? last : from.day);
  }

  final day = DateTime(today.year, today.month, today.day);
  final thisYear = on(today.year);
  return thisYear.isBefore(day) ? on(today.year + 1) : thisYear;
}

/// "Your next anniversary is in 4 months, 12 days", or "Your anniversary is
/// today" (owner 2026-12-02).
String anniversaryCountdownText(
  AppLocalizations loc,
  DateTime from,
  DateTime today,
) {
  final day = DateTime(today.year, today.month, today.day);
  final next = nextAnniversary(from, day);
  if (next == day) return loc.aboutUs_anniversaryIsToday;
  final t = timeTogether(day, next);
  final parts = [
    if (t.years > 0) loc.aboutUs_togetherYears(t.years),
    if (t.months > 0) loc.aboutUs_togetherMonths(t.months),
    if (t.days > 0) loc.aboutUs_togetherDays(t.days),
  ];
  return loc.aboutUs_anniversaryIn(parts.join(', '));
}
