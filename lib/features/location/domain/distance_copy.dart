import 'package:attune/features/location/domain/partner_distance.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// The line the conversation screen shows, and the quieter line under it.
class DistanceCopy {
  const DistanceCopy({required this.headline, this.detail});

  final String headline;
  final String? detail;
}

/// "412 km", "5.1k km", "12k km".
String formatKm(AppLocalizations l, double km) {
  if (km >= 1000) {
    final thousands = (km / 1000).toStringAsFixed(km >= 10000 ? 0 : 1);
    return l.location_distanceThousandKm(thousands);
  }
  return l.location_distanceKm(km.round());
}

String _duration(AppLocalizations l, Duration d) {
  if (d.inMinutes < 60) return l.location_durationMinutes(d.inMinutes);
  return l.location_durationHours(d.inHours);
}

/// "3:15pm" from a wall-clock DateTime's own fields.
String formatClock(AppLocalizations l, DateTime local) {
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  return local.hour < 12
      ? l.location_clockAm('$hour:$minute')
      : l.location_clockPm('$hour:$minute');
}

/// Turns a distance into something worth reading.
///
/// Every branch here is a decision about what a couple should feel, not a
/// formatting choice. The long-distance branches deliberately lead with
/// something OTHER than the number, because the number is the part that
/// does not change.
DistanceCopy distanceCopy(
  AppLocalizations l,
  PartnerDistance d, {
  String? partnerName,
  DateTime? now,
}) {
  final name = partnerName;

  switch (d.tone) {
    case DistanceTone.together:
      // A number here would be absurd -- and GPS drift alone spans it.
      return DistanceCopy(headline: l.location_practicallyTogether);

    case DistanceTone.nearby:
      final mode = travelModeFor(d.km);
      final time = travelTimeFor(d.km, mode);
      return DistanceCopy(
        headline:
            mode == TravelMode.walk
                ? l.location_awayOnFoot(_duration(l, time))
                : l.location_away(_duration(l, time)),
        detail: d.partnerCity,
      );

    case DistanceTone.sameCountry:
      final time = travelTimeFor(d.km, TravelMode.drive);
      return DistanceCopy(
        headline: l.location_byRoad(_duration(l, time)),
        detail:
            d.partnerCity == null
                ? null
                : name == null
                ? l.location_theyInCity(d.partnerCity!)
                : l.location_nameInCity(name, d.partnerCity!),
      );

    case DistanceTone.countdown:
      // The strongest thing this feature can say to a long-distance
      // couple: the distance is temporary, and here is when it ends.
      final days = d.daysUntilTogether!;
      return DistanceCopy(
        headline: switch (days) {
          <= 0 => l.location_togetherToday,
          1 => l.location_togetherTomorrow,
          _ => l.location_daysUntilTogether(days),
        },
        detail: l.location_apartForNow(formatKm(l, d.km)),
      );

    case DistanceTone.distant:
      // The hardest case: far apart, nothing booked. Leading with the
      // distance would just restate the ache, so it leads with the one
      // thing that changes and is useful -- whether they are awake.
      final offset = d.partnerUtcOffsetMinutes;
      final local =
          offset == null
              ? null
              : (now ?? DateTime.now()).toUtc().add(Duration(minutes: offset));
      if (local != null) {
        return DistanceCopy(
          headline: l.location_clockWhereTheyAre(formatClock(l, local)),
          detail: l.location_apart(formatKm(l, d.km)),
        );
      }
      return DistanceCopy(
        headline: l.location_apart(formatKm(l, d.km)),
        detail: d.partnerCity,
      );
  }
}
