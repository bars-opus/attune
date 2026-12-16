import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../data/planning_models.dart';

/// One tool in Insert: the block it adds, its icon, and its name in the
/// app's language.
typedef PlanningBlockTool = (PlanningBlockType, IconData, String);

/// Every block a plan can hold, in the order Insert offers them.
List<PlanningBlockTool> planningBlockTools(AppLocalizations l) => [
  (PlanningBlockType.text, Icons.notes_rounded, l.planning_toolTrayText),
  (PlanningBlockType.checklist, Icons.checklist_rounded, l.planning_toolTrayChecklist),
  (PlanningBlockType.date, Icons.event_rounded, l.planning_toolTrayDate),
  (PlanningBlockType.table, Icons.table_chart_outlined, l.planning_toolTrayTable),
  (PlanningBlockType.photo, Icons.photo_library_outlined, l.planning_toolTrayPhotos),
  (PlanningBlockType.link, Icons.link_rounded, l.planning_toolTrayLink),
  (PlanningBlockType.place, Icons.place_outlined, l.planning_toolTrayPlace),
  (PlanningBlockType.expenses, Icons.receipt_long_outlined, l.planning_toolTrayExpenses),
  (PlanningBlockType.budget, Icons.savings_outlined, l.planning_toolTrayBudget),
  (PlanningBlockType.datePoll, Icons.how_to_vote_outlined, l.planning_toolTrayDatePoll),
  (PlanningBlockType.countdown, Icons.hourglass_bottom_rounded, l.planning_toolTrayCountdown),
  (PlanningBlockType.progress, Icons.trending_up_rounded, l.planning_toolTrayProgress),
  (PlanningBlockType.dualClock, Icons.schedule_rounded, l.planning_toolTrayDualClock),
  // Contacts phase 2: who to call for this plan.
  (PlanningBlockType.contacts, Icons.contact_phone_outlined, l.planning_toolTrayContacts),
];

/// The Wishlist block (Round 2): offered by Insert only with
/// planning_workspace_r2 on.
PlanningBlockTool planningWishlistTool(AppLocalizations l) =>
    (PlanningBlockType.wishlist, Icons.card_giftcard_rounded, l.planning_toolTrayWishlist);

/// The pick list (Round 6): offered by Insert only with planning_workspace_r6 on.
PlanningBlockTool planningPickTool(AppLocalizations l) =>
    (PlanningBlockType.pickList, Icons.favorite_border_rounded, l.planning_toolTrayPickList);

/// The tools Insert offers: every block, plus Wishlist when [wishlist] and
/// the pick list when [pick].
List<PlanningBlockTool> planningInsertTools(AppLocalizations l, {required bool wishlist, bool pick = false}) => [
  ...planningBlockTools(l),
  if (wishlist) planningWishlistTool(l),
  if (pick) planningPickTool(l),
];

String planningBlockLabel(AppLocalizations l, PlanningBlockType type) => switch (type) {
  PlanningBlockType.unsupported => l.planning_toolTrayBlock,
  PlanningBlockType.wishlist => planningWishlistTool(l).$3,
  PlanningBlockType.pickList => planningPickTool(l).$3,
  _ => planningBlockTools(l).firstWhere((t) => t.$1 == type).$3,
};
