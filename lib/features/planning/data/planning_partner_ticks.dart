// Planning partner ticks (plan
// docs/superpowers/plans/2026-12-04-planning-partner-ticks.md): the to-dos
// the partner ticked off since this account last saw them, as
// list_planning_partner_ticks answers (supabase/migrations/
// 20261204100000_planning_partner_ticks.sql).
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show StringCharacters;

/// One to-do the partner ticked off.
@immutable
class PlanningPartnerTick {
  const PlanningPartnerTick({
    required this.id,
    required this.text,
    required this.entryId,
    required this.entryTitle,
    required this.checkedAt,
  });

  factory PlanningPartnerTick.fromJson(Map<String, dynamic> json) =>
      PlanningPartnerTick(
        id: '${json['id']}',
        text: (json['text'] as String?) ?? '',
        entryId: '${json['entry_id']}',
        entryTitle: (json['entry_title'] as String?) ?? '',
        checkedAt: DateTime.parse(json['checked_at'] as String),
      );

  /// The checklist item's id.
  final String id;
  final String text;

  /// The plan it is in.
  final String entryId;
  final String entryTitle;
  final DateTime checkedAt;
}

/// What is new since this account last saw the partner's ticks.
@immutable
class PlanningPartnerTicks {
  const PlanningPartnerTicks({
    this.ticks = const [],
    this.count = 0,
    this.partnerName,
    this.until,
  });

  /// Nothing new (also: a server without the RPC).
  static const none = PlanningPartnerTicks();

  factory PlanningPartnerTicks.fromJson(Map<String, dynamic> json) {
    final name = (json['partner_name'] as String?)?.trim();
    final until = json['until'] as String?;
    return PlanningPartnerTicks(
      ticks: [
        for (final t in (json['ticks'] as List? ?? const []))
          PlanningPartnerTick.fromJson(Map<String, dynamic>.from(t as Map)),
      ],
      count: (json['count'] as num?)?.toInt() ?? 0,
      partnerName: name == null || name.isEmpty ? null : name,
      until: until == null ? null : DateTime.parse(until),
    );
  }

  /// The newest first, at most 20.
  final List<PlanningPartnerTick> ticks;

  /// Every matching tick (may be more than [ticks]).
  final int count;

  /// The partner's display name, trimmed (null when unknown).
  final String? partnerName;

  /// The newest tick's time: what mark-seen is sent.
  final DateTime? until;

  /// The first word of [partnerName], shortened past
  /// [partnerFirstNameMax] (null when unknown).
  String? get partnerFirstName {
    final name = partnerName;
    if (name == null) return null;
    final first = name.split(RegExp(r'\s+')).first;
    return first.isEmpty
        ? null
        : shortenPartnerTickTask(first, max: partnerFirstNameMax);
  }

  /// The plan every unseen tick is in, or null when they span several (or
  /// some were not sent: the count is past the 20 listed).
  String? get onlyEntryId {
    if (ticks.isEmpty || count > ticks.length) return null;
    final first = ticks.first.entryId;
    return ticks.every((t) => t.entryId == first) ? first : null;
  }
}

/// The longest task name the snackbar quotes, ellipsis included.
const partnerTickTaskMax = 40;

/// The longest partner first name the snackbar says, ellipsis included.
const partnerFirstNameMax = 20;

/// [text] trimmed; past [max] characters (graphemes), cut and ended with an
/// ellipsis so the whole stays within it.
String shortenPartnerTickTask(String text, {int max = partnerTickTaskMax}) {
  final chars = text.trim().characters;
  if (chars.length <= max) return chars.string;
  return '${chars.take(max - 1).string.trimRight()}…';
}
