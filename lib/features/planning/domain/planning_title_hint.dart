import 'package:attune/i10n/generated/app_localizations.dart';

/// The example in New plan's title field, by the kind of plan (the
/// category's template; owner 2026-12-12): a title a couple might really
/// give this kind of plan. A category of their own gets a plain one.
String planningTitleHint(AppLocalizations l, String? templateKey) =>
    switch (templateKey) {
      'trips' => l.planning_titleHint_trips,
      'events' => l.planning_titleHint_events,
      'date_nights' => l.planning_titleHint_dateNights,
      'goals' => l.planning_titleHint_goals,
      'groceries' => l.planning_titleHint_groceries,
      'home_bills' => l.planning_titleHint_homeBills,
      'baby' => l.planning_titleHint_baby,
      'family' => l.planning_titleHint_family,
      'wedding' => l.planning_titleHint_wedding,
      'wishlist' => l.planning_titleHint_wishlist,
      'diet' => l.planning_titleHint_diet,
      'everyday' => l.planning_titleHint_everyday,
      'next_visit' => l.planning_titleHint_nextVisit,
      'notes' => l.planning_titleHint_notes,
      'todos' => l.planning_titleHint_todos,
      _ => l.planning_titleHint_default,
    };
