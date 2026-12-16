import 'dart:math' as math;

import 'package:attune/features/couple_map/domain/map_geometry.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';

/// Where this phone is, read on purpose for the location picker.
@immutable
class LocationFix {
  const LocationFix({
    required this.lat,
    required this.lng,
    required this.accuracyM,
  });

  final double lat;
  final double lng;

  /// The fix's horizontal accuracy in metres (the platform's own figure).
  final double accuracyM;

  MapPoint get point => MapPoint(lat, lng);

  /// Redacted: a coordinate must never reach a log (checklist 4.4).
  @override
  String toString() => 'LocationFix(±${accuracyM.round()} m)';
}

/// A place around a point (cafés, shops…), from the nearby search.
@immutable
class NearbyPlace {
  const NearbyPlace({
    required this.name,
    required this.lat,
    required this.lng,
    this.address,
    this.city,
    this.country,
    this.category,
  });

  final String name;
  final double lat;
  final double lng;
  final String? address;
  final String? city;
  final String? country;

  /// The first category the search gave (e.g. "cafe"), for the row icon.
  final String? category;

  @override
  String toString() => 'NearbyPlace(<redacted>)';
}

/// What the picker sends: the row the person chose.
enum PickedPlaceKind {
  /// "Send your current location": the phone's own fix.
  myLocation,

  /// "Send this location": the point under the map's pin.
  pin,

  /// A named place, nearby or from search.
  place,
}

/// One place chosen in the picker, ready for the note step and the send.
@immutable
class PickedPlace {
  const PickedPlace({
    required this.kind,
    required this.label,
    required this.lat,
    required this.lng,
    this.city,
    this.country,
  });

  final PickedPlaceKind kind;

  /// The name the partner reads ("My location", the place's name, or the
  /// street under the pin). At most [maxLabelLength] characters.
  final String label;
  final double lat;
  final double lng;
  final String? city;
  final String? country;

  /// place_updates_label_length (1..120).
  static const int maxLabelLength = 120;

  /// place_updates_note_length (<= 500).
  static const int maxNoteLength = 500;

  @override
  String toString() => 'PickedPlace($kind, <redacted>)';
}

/// The great-circle distance between two points, in metres.
double distanceMetres(MapPoint a, MapPoint b) {
  const r = 6371000.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(b.lat - a.lat);
  final dLng = rad(b.lng - a.lng);
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(a.lat)) *
          math.cos(rad(b.lat)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * r * math.asin(math.min(1, math.sqrt(h)));
}

/// The oldest last-known position the picker (and a live share's first
/// point) accepts when no fresh fix arrives in time.
const Duration lastKnownMaxAge = Duration(minutes: 2);

/// How far the pin may sit from my fix and still count as "my location":
/// a settle after recentring lands within a metre or two; a deliberate drag
/// moves much further.
const double pinOffPositionMetres = 15;

/// "Accurate to about 12 metres", the subtitle under "Send your current
/// location" (from the fix's own accuracy).
String accuracySentence(AppLocalizations l, double accuracyM) {
  final m = accuracyM.isFinite && accuracyM > 0 ? accuracyM.round() : 0;
  if (m <= 1) return l.location_accuracyOneMetre;
  if (m >= 1000) {
    final km = (m / 1000).toStringAsFixed(m >= 10000 ? 0 : 1);
    return l.location_accuracyKm(km);
  }
  return l.location_accuracyMetres(m);
}

/// Cuts [value] to at most [max] characters (code points), trimmed.
String clampPlaceText(String value, int max) {
  final trimmed = value.trim();
  final runes = trimmed.runes;
  if (runes.length <= max) return trimmed;
  return String.fromCharCodes(runes.take(max)).trim();
}
