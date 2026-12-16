// Events (owner 2026-12-08): each plan in Events is a kind of day. The
// kind picks the plan's "To book" list on the server
// (planning_v2_apply_starter_answers, 20261214103000) and the cover's icon
// and colour here. Keys must equal planning_v2_event_types().
library;

import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

enum PlanningEventType {
  wedding('wedding', Icons.diamond_rounded, 'violet'),
  birthday('birthday', Icons.cake_rounded, 'amber'),
  anniversary('anniversary', Icons.favorite_rounded, 'rose'),
  engagement('engagement', Icons.diamond_outlined, 'indigo'),
  babyShower(
    'baby_shower',
    Icons.child_friendly_rounded,
    'teal',
  ),
  graduation('graduation', Icons.school_rounded, 'green'),
  party('party', Icons.celebration_rounded, 'orange'),
  other('other', Icons.star_rounded, 'slate');

  const PlanningEventType(this.key, this.icon, this.color);

  /// The server's key (planning_entries.event_type).
  final String key;
  final IconData icon;

  /// A planning colour key (planningColorKeys).
  final String color;

  /// The kind for a server key; null for none or an unknown one.
  static PlanningEventType? of(String? key) {
    for (final t in values) {
      if (t.key == key) return t;
    }
    return null;
  }

  /// "When's the wedding?"; something else asks for the day.
  String whenPrompt(AppLocalizations l) => switch (this) {
    wedding => l.planning_eventWhen_wedding,
    birthday => l.planning_eventWhen_birthday,
    anniversary => l.planning_eventWhen_anniversary,
    engagement => l.planning_eventWhen_engagement,
    babyShower => l.planning_eventWhen_babyShower,
    graduation => l.planning_eventWhen_graduation,
    party => l.planning_eventWhen_party,
    other => l.planning_eventWhen_other,
  };

  /// The kind's name in [l]'s language.
  String label(AppLocalizations l) => switch (this) {
    wedding => l.planning_eventType_wedding,
    birthday => l.planning_eventType_birthday,
    anniversary => l.planning_eventType_anniversary,
    engagement => l.planning_eventType_engagement,
    babyShower => l.planning_eventType_babyShower,
    graduation => l.planning_eventType_graduation,
    party => l.planning_eventType_party,
    other => l.planning_eventType_other,
  };
}

/// An event's cover look: its kind's icon and colour; an event with no
/// kind yet celebrates in violet.
({IconData icon, String color}) planningEventLook(String? eventType) {
  final t = PlanningEventType.of(eventType);
  return t == null
      ? (icon: Icons.celebration_rounded, color: 'violet')
      : (icon: t.icon, color: t.color);
}
