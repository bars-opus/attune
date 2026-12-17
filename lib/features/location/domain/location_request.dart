// Send location, phase 3: request location (spec 2026-12-11). A soft ask,
// one per hour, with no answered, declined or seen state.
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

enum LocationRequestStatus { sent, tooSoon, notOpen, failed }

/// What the server said to "Request location".
class LocationRequestOutcome {
  const LocationRequestOutcome(this.status, {this.nextAt});

  final LocationRequestStatus status;

  /// When the next request is allowed ([LocationRequestStatus.tooSoon]).
  final DateTime? nextAt;
}

/// The hour's refusal, as a plain sentence (MyDateFormat.toTime, the
/// app's time format).
String locationRequestTooSoonSentence(AppLocalizations l, DateTime nextAt) =>
    l.location_requestTooSoon(MyDateFormat.toTime(nextAt.toLocal()));

/// A paused or ended couple, or a chat that is not a couple's.
String locationRequestNotOpenSentence(AppLocalizations l) =>
    l.location_requestNotOpen;

String locationRequestFailedSentence(AppLocalizations l) =>
    l.location_requestFailed;

/// The partner's name to use in a sentence, or null when there is none to
/// use (empty, or a generic stand-in like "Your partner").
String? locationPartnerName(String? raw) {
  final name = raw?.trim();
  if (name == null || name.isEmpty) return null;
  final lower = name.toLowerCase();
  if (lower == 'your partner' || lower == 'partner') return null; // i18n-ignore: matches a stand-in name, never shown
  return name;
}

/// The request card's words. The one asked: "Kofi would like to know where
/// you are". The one asking: "You asked Ama where they are". No status.
String locationRequestCardText(
  AppLocalizations l, {
  required bool isMine,
  required String? partnerName,
}) {
  final name = locationPartnerName(partnerName);
  if (isMine) {
    return name == null
        ? l.location_youAskedPartner
        : l.location_youAskedName(name);
  }
  return name == null
      ? l.location_partnerWouldLikePartner
      : l.location_partnerWouldLikeName(name);
}

/// Shown once before the first live share and the first request.
String locationFirstUseNoteText(AppLocalizations l) =>
    l.location_firstUseNote;

String locationEmergencyText(AppLocalizations l) => l.location_emergency;

/// The private note for someone asked 3 or more times in a day.
String frequentRequestNoteText(AppLocalizations l) =>
    l.location_frequentRequestNote;

/// How long "put away" keeps the frequent-request note hidden.
const frequentRequestNoteHiddenFor = Duration(hours: 24);
