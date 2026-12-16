import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart' show IconData, Icons;
import 'package:intl/intl.dart';

enum RitualCadence { weekly, fortnightly }

enum RitualStatus { proposed, active, paused }

/// Select keys for [AppLocalizations.together_ritualWeekly], Monday first.
const _dayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

String _hm(int h, int m) =>
    '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

/// A ritual of connection the couple agreed on (Phase 3). No counters:
/// only what it is, when, and the next time.
class TogetherRitual {
  const TogetherRitual({
    required this.id,
    required this.template,
    required this.title,
    required this.cadence,
    required this.weekday,
    required this.hour,
    required this.minute,
    required this.durationMin,
    required this.tz,
    required this.status,
    this.createdBy,
    this.proposedTo,
    this.nextEventId,
    this.nextStartsAt,
  });

  factory TogetherRitual.fromRow(Map<String, dynamic> r) {
    final parts = (r['local_time'] as String? ?? '00:00').split(':');
    return TogetherRitual(
      id: r['ritual_id'] as String,
      template: r['template'] as String? ?? 'custom',
      title: r['title'] as String? ?? '',
      cadence:
          r['cadence'] == 'fortnightly'
              ? RitualCadence.fortnightly
              : RitualCadence.weekly,
      weekday: (r['weekday'] as num).toInt(),
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
      durationMin: (r['duration_min'] as num).toInt(),
      tz: r['tz'] as String? ?? 'UTC',
      status: switch (r['status']) {
        'proposed' => RitualStatus.proposed,
        'paused' => RitualStatus.paused,
        _ => RitualStatus.active,
      },
      createdBy: r['created_by'] as String?,
      proposedTo: r['proposed_to'] as String?,
      nextEventId: r['next_event_id'] as String?,
      nextStartsAt:
          r['next_starts_at'] == null
              ? null
              : DateTime.parse(r['next_starts_at'] as String).toLocal(),
    );
  }

  final String id;
  final String template;
  final String title;
  final RitualCadence cadence;
  final int weekday;
  final int hour;
  final int minute;
  final int durationMin;
  final String tz;
  final RitualStatus status;
  final String? createdBy;
  final String? proposedTo;
  final String? nextEventId;
  final DateTime? nextStartsAt;

  /// "Fridays at 19:00" / "Every other Sunday at 18:00" (in its own zone).
  String whenText(AppLocalizations l) =>
      cadence == RitualCadence.weekly
          ? l.together_ritualWeekly(_dayKeys[weekday - 1], _hm(hour, minute))
          : l.together_ritualFortnightly(
            // 2024-01-01 was a Monday.
            DateFormat.EEEE().format(DateTime(2024, 1, weekday)),
            _hm(hour, minute),
          );

  /// [whenText], naming the ritual's zone when it isn't the viewer's own, so
  /// a long-distance partner knows whose 19:00 it is.
  String whenFor(AppLocalizations l, String? deviceTz) {
    if (deviceTz == null || deviceTz == tz) return whenText(l);
    final city = tz.split('/').last.replaceAll('_', ' ');
    return l.together_ritualInZone(whenText(l), city);
  }
}

/// A starting point for a ritual (plan R6): a plain name, why, and defaults.
/// The name and the line under it come from [titleOf] and [blurbOf].
class RitualTemplate {
  const RitualTemplate({
    required this.id,
    required this.weekday,
    required this.hour,
    required this.durationMin,
    required this.icon,
    this.minute = 0,
    this.cadence = RitualCadence.weekly,
  });
  final String id;
  final RitualCadence cadence;
  final int weekday;
  final int hour;
  final int minute;
  final int durationMin;
  final IconData icon;

  String titleOf(AppLocalizations l) => switch (id) {
    'date_night' => l.together_dateNight,
    'state_of_union' => l.together_templateStateOfUnion,
    'weekly_call' => l.together_templateWeeklyCall,
    'bedtime_check_in' => l.together_templateBedtime,
    _ => l.together_templateCustom,
  };

  String blurbOf(AppLocalizations l) => switch (id) {
    'date_night' => l.together_templateDateNightBlurb,
    'state_of_union' => l.together_templateStateOfUnionBlurb,
    'weekly_call' => l.together_templateWeeklyCallBlurb,
    'bedtime_check_in' => l.together_templateBedtimeBlurb,
    _ => l.together_templateCustomBlurb,
  };
}

const ritualTemplates = [
  RitualTemplate(
    id: 'date_night',
    weekday: DateTime.friday,
    hour: 19,
    durationMin: 120,
    icon: Icons.local_bar_outlined,
  ),
  RitualTemplate(
    id: 'state_of_union',
    weekday: DateTime.sunday,
    hour: 18,
    durationMin: 60,
    icon: Icons.forum_outlined,
  ),
  RitualTemplate(
    id: 'weekly_call',
    weekday: DateTime.sunday,
    hour: 19,
    durationMin: 60,
    icon: Icons.call_outlined,
  ),
  RitualTemplate(
    id: 'bedtime_check_in',
    weekday: DateTime.wednesday,
    hour: 21,
    durationMin: 20,
    icon: Icons.nightlight_outlined,
  ),
  RitualTemplate(
    id: 'custom',
    weekday: DateTime.saturday,
    hour: 10,
    durationMin: 60,
    icon: Icons.favorite_border_rounded,
  ),
];

/// What the ritual editor collects.
class RitualDraft {
  const RitualDraft({
    required this.template,
    required this.title,
    required this.cadence,
    required this.weekday,
    required this.hour,
    required this.minute,
    required this.durationMin,
    required this.tz,
  });
  final String template;
  final String title;
  final RitualCadence cadence;
  final int weekday;
  final int hour;
  final int minute;
  final int durationMin;
  final String tz;

  Map<String, dynamic> toPayload() => {
    'template': template,
    'title': title.trim(),
    'cadence': cadence.name,
    'weekday': weekday,
    'local_time': _hm(hour, minute),
    'duration_min': durationMin,
    'tz': tz,
  };
}
