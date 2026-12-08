// "How this plan works" (owner 2026-12-06): after the last block of a plan
// in a template category, a short note per feature the plan has. Written
// once per feature, never per template; static, never saved anywhere.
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
      if (kept.contains(f)) planningFeatureNote(f),
  ];
}

/// One feature's note. Every sentence is true of the app as it is.
PlanningFeatureNote planningFeatureNote(PlanningFeature f) {
  final (title, body) = switch (f) {
    PlanningFeature.shoppingList => (
      'At the shop',
      'Tap "I\'m at the shop" to let your partner know and shop aisle by aisle. '
          'Add prices to see an Estimated total before you go.',
    ),
    PlanningFeature.checklist => (
      'More than a tick',
      "Tap an item to give it a due date, a reminder, a repeat or someone who's on it. "
          'Swipe right to remove one.',
    ),
    PlanningFeature.goal => (
      'Track your goal',
      "Tap Add each time you put something toward it; once there's a target and a date, the line above says how you're pacing. "
          'Swipe a contribution right to take it back.',
    ),
    PlanningFeature.steps => (
      'Steps add up',
      'Each item ticked on the checklist it follows moves the goal along. '
          "Once there's a date, the line above says how you're pacing.",
    ),
    PlanningFeature.habit => (
      'A fresh week, every week',
      'Tap Did it today each time, or Another day for one you missed. '
          'The week starts again every Monday.',
    ),
    PlanningFeature.budget => (
      'Budget and Breakdown',
      'Tap Counts to choose what it adds up, from every expense in the plan to a single list. '
          'Breakdown shows where the money goes.',
    ),
    PlanningFeature.expenses => (
      'Paid or still to pay',
      'Swipe left to mark an expense paid, right to delete it. '
          "The totals show what's paid and what's left to pay.",
    ),
    PlanningFeature.datePoll => (
      'Pick dates together',
      'Suggest a few dates and tap Works for me on the ones you can do. '
          "Once everyone's in on one, Lock it in makes it the plan's date.",
    ),
    PlanningFeature.countdown => (
      'Counting down',
      "Tap the countdown to count to one of the plan's dates or a date of its own. "
          'It shows how many days are left.',
    ),
    PlanningFeature.dualClock => (
      'Your time and theirs',
      "Shows your time and your partner's, with their city. "
          'It fills in when your partner shares their location.',
    ),
    PlanningFeature.wishlist => (
      'Gifts stay a surprise',
      // I got it and what Ideas are for (owner 2026-12-08).
      "Tap I'll get this on your partner's wish (a surprise until it's marked given), "
          "or I got it on your own wish once you've bought it yourself. "
          "Ideas for your partner are gifts you're thinking of getting them, and only you can see them.",
    ),
    PlanningFeature.pickList => (
      'Hearts stay private',
      'What you heart or like stays private until you both pick the same one. '
          'Then it shows as a match for you both.',
    ),
    PlanningFeature.table => (
      'Make the table yours',
      'Tap the columns button to add money, dates, yes or no, and more. '
          'Tap a row to edit it, or swipe it right to delete it.',
    ),
    PlanningFeature.place => (
      'Find your way there',
      'Tap Open in Maps to get there. '
          'The pencil changes the place.',
    ),
    PlanningFeature.link => (
      'Links open in place',
      'A link shows a preview, and YouTube links play right here. '
          "Change it with Edit link in the block's menu.",
    ),
    PlanningFeature.photo => (
      'Your photos',
      'Add up to 10 photos; location details are taken out before they are saved. '
          'Swipe the pile to browse, tap one to open it.',
    ),
    PlanningFeature.date => (
      'On your calendar',
      'A date set here shows on your shared calendar, with a countdown under it. '
          'Pick a single day or a start and an end.',
    ),
    PlanningFeature.text => (
      'Write it your way',
      'Tap into text and use Home for headings, colours and lists. '
          'Insert adds a checklist, a date or more where your cursor is.',
    ),
  };
  return (feature: f, title: title, body: body);
}
