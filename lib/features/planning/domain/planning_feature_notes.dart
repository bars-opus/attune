// "How this plan works" (owner 2026-12-06): after the last block of a plan
// in a template category, a short note per feature the plan has. Written
// once per feature, never per template; static, never saved anywhere.
import 'package:attune/i10n/generated/app_localizations.dart';

import '../data/planning_models.dart';

/// What a note explains: a block kind, with the shopping list and a habit
/// goal told apart from a plain checklist and other goals.
enum PlanningFeature {
  shoppingList,
  checklist,
  goal,
  steps,
  habit,
  budget,
  expenses,
  datePoll,
  countdown,
  dualClock,
  wishlist,
  pickList,
  contacts,
  table,
  place,
  date,
  link,
  photo,
  text,
}

typedef PlanningFeatureNote =
    ({PlanningFeature feature, String title, String body});

/// Which note [b] gets; null for a block the app can't show.
PlanningFeature? planningFeatureOf(PlanningBlock b) => switch (b.type) {
  PlanningBlockType.checklist =>
    b.isGroceries ? PlanningFeature.shoppingList : PlanningFeature.checklist,
  PlanningBlockType.progress =>
    (b.progress?.isHabit ?? false)
        ? PlanningFeature.habit
        // A steps goal has no Add (final review I1).
        : (b.progress?.isChecklist ?? false)
        ? PlanningFeature.steps
        : PlanningFeature.goal,
  PlanningBlockType.budget => PlanningFeature.budget,
  PlanningBlockType.expenses => PlanningFeature.expenses,
  PlanningBlockType.datePoll => PlanningFeature.datePoll,
  PlanningBlockType.countdown => PlanningFeature.countdown,
  PlanningBlockType.dualClock => PlanningFeature.dualClock,
  PlanningBlockType.wishlist => PlanningFeature.wishlist,
  PlanningBlockType.pickList => PlanningFeature.pickList,
  PlanningBlockType.contacts => PlanningFeature.contacts,
  PlanningBlockType.table => PlanningFeature.table,
  PlanningBlockType.place => PlanningFeature.place,
  PlanningBlockType.date => PlanningFeature.date,
  PlanningBlockType.link => PlanningFeature.link,
  PlanningBlockType.photo => PlanningFeature.photo,
  PlanningBlockType.text => PlanningFeature.text,
  PlanningBlockType.unsupported => null,
};

/// Highest first: the actions couples are least likely to find alone.
const _priority = [
  PlanningFeature.shoppingList,
  PlanningFeature.datePoll,
  PlanningFeature.wishlist,
  PlanningFeature.budget,
  PlanningFeature.habit,
  PlanningFeature.goal,
  PlanningFeature.steps,
  PlanningFeature.expenses,
  PlanningFeature.dualClock,
  PlanningFeature.pickList,
  PlanningFeature.contacts,
  PlanningFeature.countdown,
  PlanningFeature.checklist,
  PlanningFeature.table,
  PlanningFeature.place,
  PlanningFeature.link,
  PlanningFeature.photo,
  PlanningFeature.date,
  PlanningFeature.text,
];

/// The notes for [blocks]: one per feature (at its first block), at most
/// [max] — the highest-priority ones — in the order of their blocks.
/// [unavailable]: features switched off, so their note would describe what
/// isn't there. A shopping list then reads as a plain checklist; the rest
/// get no note.
List<PlanningFeatureNote> planningFeatureNotes(
  AppLocalizations l,
  List<PlanningBlock> blocks, {
  int max = 4,
  Set<PlanningFeature> unavailable = const {},
}) {
  final order = <PlanningFeature>[];
  for (final b in blocks) {
    var f = planningFeatureOf(b);
    if (f == PlanningFeature.shoppingList && unavailable.contains(f)) {
      f = PlanningFeature.checklist;
    }
    if (f == null || unavailable.contains(f)) continue;
    if (!order.contains(f)) order.add(f);
  }
  final kept =
      ([...order]..sort(
        (a, b) => _priority.indexOf(a).compareTo(_priority.indexOf(b)),
      )).take(max).toSet();
  return [
    for (final f in order)
      if (kept.contains(f)) planningFeatureNote(l, f),
  ];
}

/// One feature's note. Every sentence is true of the app as it is.
PlanningFeatureNote planningFeatureNote(AppLocalizations l, PlanningFeature f) {
  final (title, body) = switch (f) {
    PlanningFeature.shoppingList => (l.planning_featureNote_shoppingTitle, l.planning_featureNote_shoppingBody),
    PlanningFeature.checklist => (l.planning_featureNote_checklistTitle, l.planning_featureNote_checklistBody),
    PlanningFeature.goal => (l.planning_featureNote_goalTitle, l.planning_featureNote_goalBody),
    PlanningFeature.steps => (l.planning_featureNote_stepsTitle, l.planning_featureNote_stepsBody),
    PlanningFeature.habit => (l.planning_featureNote_habitTitle, l.planning_featureNote_habitBody),
    PlanningFeature.budget => (l.planning_featureNote_budgetTitle, l.planning_featureNote_budgetBody),
    PlanningFeature.expenses => (l.planning_featureNote_expensesTitle, l.planning_featureNote_expensesBody),
    PlanningFeature.datePoll => (l.planning_featureNote_datePollTitle, l.planning_featureNote_datePollBody),
    PlanningFeature.countdown => (l.planning_featureNote_countdownTitle, l.planning_featureNote_countdownBody),
    PlanningFeature.dualClock => (l.planning_featureNote_dualClockTitle, l.planning_featureNote_dualClockBody),
    PlanningFeature.wishlist => (l.planning_featureNote_wishlistTitle, l.planning_featureNote_wishlistBody),
    PlanningFeature.pickList => (l.planning_featureNote_pickListTitle, l.planning_featureNote_pickListBody),
    PlanningFeature.contacts => (l.planning_featureNote_contactsTitle, l.planning_featureNote_contactsBody),
    PlanningFeature.table => (l.planning_featureNote_tableTitle, l.planning_featureNote_tableBody),
    PlanningFeature.place => (l.planning_featureNote_placeTitle, l.planning_featureNote_placeBody),
    PlanningFeature.date => (l.planning_featureNote_dateTitle, l.planning_featureNote_dateBody),
    PlanningFeature.link => (l.planning_featureNote_linkTitle, l.planning_featureNote_linkBody),
    PlanningFeature.photo => (l.planning_featureNote_photoTitle, l.planning_featureNote_photoBody),
    PlanningFeature.text => (l.planning_featureNote_textTitle, l.planning_featureNote_textBody),
  };
  return (feature: f, title: title, body: body);
}
