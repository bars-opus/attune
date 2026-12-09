// Events (owner 2026-12-08): each plan in Events is a kind of day. The
// kind picks the plan's "To book" list on the server
// (planning_v2_apply_starter_answers, 20261214103000) and the cover's icon
// and colour here. Keys must equal planning_v2_event_types().
library;

import 'package:flutter/material.dart';

enum PlanningEventType {
  wedding('wedding', 'Wedding', Icons.diamond_rounded, 'violet'),
  birthday('birthday', 'Birthday', Icons.cake_rounded, 'amber'),
  anniversary('anniversary', 'Anniversary', Icons.favorite_rounded, 'rose'),
  engagement('engagement', 'Engagement', Icons.diamond_outlined, 'indigo'),
  babyShower(
    'baby_shower',
    'Baby shower',
    Icons.child_friendly_rounded,
    'teal',
  ),
  graduation('graduation', 'Graduation', Icons.school_rounded, 'green'),
  party('party', 'Party', Icons.celebration_rounded, 'orange'),
  other('other', 'Something else', Icons.star_rounded, 'slate');

  const PlanningEventType(this.key, this.label, this.icon, this.color);

  /// The server's key (planning_entries.event_type).
  final String key;
  final String label;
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
  String get whenPrompt =>
      this == other ? "When's the day?" : "When's the ${label.toLowerCase()}?";
}

/// An event's cover look: its kind's icon and colour; an event with no
/// kind yet celebrates in violet.
({IconData icon, String color}) planningEventLook(String? eventType) {
  final t = PlanningEventType.of(eventType);
  return t == null
      ? (icon: Icons.celebration_rounded, color: 'violet')
      : (icon: t.icon, color: t.color);
}
