// Send location, phase 3: request location (spec 2026-12-11). A soft ask,
// one per hour, with no answered, declined or seen state.
import 'package:attune/core/utils/date_formatter.dart';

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
String locationRequestTooSoonSentence(DateTime nextAt) =>
    'You asked a little while ago. You can ask again after '
    '${MyDateFormat.toTime(nextAt.toLocal())}.';

/// A paused or ended couple, or a chat that is not a couple's.
const locationRequestNotOpenSentence =
    "You can't ask where your partner is in this chat right now.";

const locationRequestFailedSentence =
    "Your request wasn't sent. Check your connection and try again.";

/// The partner's name to use in a sentence, or null when there is none to
/// use (empty, or a generic stand-in like "Your partner").
String? locationPartnerName(String? raw) {
  final name = raw?.trim();
  if (name == null || name.isEmpty) return null;
  final lower = name.toLowerCase();
  if (lower == 'your partner' || lower == 'partner') return null;
  return name;
}

/// The request card's words. The one asked: "Kofi would like to know where
/// you are". The one asking: "You asked Ama where they are". No status.
String locationRequestCardText({
  required bool isMine,
  required String? partnerName,
}) {
  final name = locationPartnerName(partnerName);
  if (isMine) {
    return 'You asked ${name ?? 'your partner'} where they are';
  }
  return '${name ?? 'Your partner'} would like to know where you are';
}

/// Shown once before the first live share and the first request.
const locationFirstUseNoteText =
    'Share your location only because you want to. No one, including your '
    'partner, should pressure you into it. If you feel pressured or unsafe, '
    'help is here.';

const locationEmergencyText =
    'In an emergency, call your local emergency number. Attune is not an '
    'emergency service.';

/// The private note for someone asked 3 or more times in a day.
const frequentRequestNoteText =
    'Being asked often where you are? You never have to share.';

/// How long "put away" keeps the frequent-request note hidden.
const frequentRequestNoteHiddenFor = Duration(hours: 24);
