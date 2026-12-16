import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';

/// How long a live share lasts: one of three, never open-ended (the server
/// refuses anything else).
enum LiveShareDuration {
  fifteenMinutes(15),
  oneHour(60),
  eightHours(480);

  const LiveShareDuration(this.minutes);

  final int minutes;
}

extension LiveShareDurationLabel on LiveShareDuration {
  /// "For 15 minutes", as the duration sheet reads it.
  String label(AppLocalizations l) => switch (this) {
    LiveShareDuration.fifteenMinutes => l.location_for15Minutes,
    LiveShareDuration.oneHour => l.location_for1Hour,
    LiveShareDuration.eightHours => l.location_for8Hours,
  };
}

/// One live share as the server holds it: its times and, only while it is
/// live, its one latest point (there is never a trail).
@immutable
class LiveLocationShare {
  const LiveLocationShare({
    required this.shareId,
    required this.messageId,
    required this.relationshipId,
    required this.senderId,
    required this.startedAt,
    required this.endsAt,
    this.endedAt,
    this.latitude,
    this.longitude,
    this.accuracyM,
    this.pointAt,
    this.stopToken,
  });

  final String shareId;
  final String messageId;
  final String relationshipId;
  final String senderId;
  final DateTime startedAt;
  final DateTime endsAt;
  final DateTime? endedAt;
  final double? latitude;
  final double? longitude;
  final double? accuracyM;
  final DateTime? pointAt;

  /// Only in start_live_location's answer, to the sender's own phone: the
  /// one-time token that ends this share through
  /// stop_live_location_with_token (a stop retried later, signed out too).
  final String? stopToken;

  /// Live at [now]: not ended and not past its end time (the server ends it
  /// within a minute of that; the phone never waits for it).
  bool isLiveAt(DateTime now) => endedAt == null && endsAt.isAfter(now);

  bool get hasPoint => latitude != null && longitude != null;

  /// From get_live_location / my_live_location / start_live_location. Null
  /// when [json] is not a share.
  static LiveLocationShare? tryParse(Object? json) {
    if (json is! Map) return null;
    final shareId = json['share_id'];
    final messageId = json['message_id'];
    final startedAt = _time(json['started_at']);
    final endsAt = _time(json['ends_at']);
    if (shareId is! String || messageId is! String) return null;
    if (startedAt == null || endsAt == null) return null;
    return LiveLocationShare(
      shareId: shareId,
      messageId: messageId,
      relationshipId: (json['relationship_id'] as String?) ?? '',
      senderId: (json['sender_id'] as String?) ?? '',
      startedAt: startedAt,
      endsAt: endsAt,
      endedAt: _time(json['ended_at']),
      latitude: _number(json['latitude']),
      longitude: _number(json['longitude']),
      accuracyM: _number(json['accuracy_m']),
      pointAt: _time(json['point_at']),
      stopToken: json['stop_token'] as String?,
    );
  }

  static DateTime? _time(Object? v) =>
      v is String ? DateTime.tryParse(v) : null;

  static double? _number(Object? v) => switch (v) {
    final num n => n.toDouble(),
    final String s => double.tryParse(s),
    _ => null,
  };

  /// Redacted: a coordinate must never reach a log.
  @override
  String toString() =>
      'LiveLocationShare($shareId, ${endedAt == null ? 'open' : 'ended'})';
}

/// What the server said to a new point.
enum LiveUpdateResult { ok, tooSoon, ended }

/// How a start went, for the picker's wording.
/// [cancelled]: the picker closed while the fix was found, so nothing
/// started.
enum LiveStartOutcome { started, noAccess, noFix, failed, cancelled }

/// The clock time a share ends, as the app shows times ("09:40 AM").
String liveUntilTime(DateTime endsAt) => MyDateFormat.toTime(endsAt.toLocal());

/// At most one point every 15 seconds leaves the phone (the server refuses
/// faster than 5 s); the phone itself reports a move of about 25 metres.
const liveMinSendGap = Duration(seconds: 15);
const liveDistanceFilterMetres = 25;

/// While sharing, the phone re-sends its latest point at least this often
/// even when it isn't moving (final review I-2): a still phone keeps its
/// card fresh, so a card that stops updating means the phone stopped.
const liveKeepAliveGap = Duration(minutes: 2);

/// Past this without a new point, the partner's card says the location may
/// be out of date (several keep-alives missed).
const liveStaleAfter = Duration(minutes: 10);

/// "Updated just now" / "Updated 4 minutes ago" / "Updated 2 hours ago",
/// from the share's latest point (final review I-2).
String liveUpdatedSentence(AppLocalizations l, DateTime pointAt, DateTime now) {
  final age = now.difference(pointAt);
  if (age.inMinutes < 1) return l.location_updatedJustNow;
  if (age.inMinutes < 60) return l.location_updatedMinutesAgo(age.inMinutes);
  return l.location_updatedHoursAgo(age.inHours);
}

/// True when the latest point is older than [liveStaleAfter]: the phone
/// has stopped sending (dead battery, no signal, the app closed).
bool liveIsStale(DateTime pointAt, DateTime now) =>
    now.difference(pointAt) > liveStaleAfter;

/// Said when Stop could not reach the server (final review I-3).
String liveStopFailedSentence(AppLocalizations l, DateTime endsAt) =>
    l.location_stopFailed(liveUntilTime(endsAt));
