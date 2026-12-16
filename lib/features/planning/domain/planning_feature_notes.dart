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
      'Tap "I\'m at the shop" to let your partner know, and then shop aisle by aisle. '
          'If you add prices, you can see an Estimated total before you go.',
    ),
    PlanningFeature.checklist => (
      'More than a tick',
      "Tap an item to give it a due date, a reminder, a repeat or someone who's on it, and swipe right to remove one.",
    ),
    PlanningFeature.goal => (
      'Track your goal',
      "Tap Add each time you put something toward it, and once there's a target and a date, the line above says how you're pacing. "
          'If you need to take a contribution back, swipe it right.',
    ),
    PlanningFeature.steps => (
      'Steps add up',
      'Each item you tick on the checklist it follows moves the goal along, '
          "and once there's a date, the line above says how you're pacing.",
    ),
    PlanningFeature.habit => (
      'A fresh week, every week',
      'Tap Did it today each time, or Another day for one you missed, and the week starts again every Monday.',
    ),
    PlanningFeature.budget => (
      'Budget and Breakdown',
      'Tap Counts to choose what it adds up, which can be every expense in the plan or a single list, and Breakdown shows where the money goes.',
    ),
    PlanningFeature.expenses => (
      'Paid or still to pay',
      'Swipe left to mark an expense paid, or swipe right to delete it, '
          "and the totals show what's paid and what's left to pay.",
    ),
    PlanningFeature.datePoll => (
      'Pick dates together',
      'Suggest a few dates and tap Works for me on the ones you can do, '
          "and once everyone's in on one, Lock it in makes it the plan's date.",
    ),
    PlanningFeature.countdown => (
      'Counting down',
      "Tap the countdown to count to one of the plan's dates or to a date of its own, and it shows how many days are left.",
    ),
    PlanningFeature.dualClock => (
      'Your time and theirs',
      "This shows your time and your partner's time, with their city, and it fills in when your partner shares their location.",
    ),
    PlanningFeature.wishlist => (
      'Gifts stay a surprise',
      // I got it and what Ideas are for (owner 2026-12-08).
      "Tap I'll get this on your partner's wish, which stays a surprise until you mark it given, or tap I got it on your own wish once you've bought it yourself. "
          "Ideas for your partner are gifts you're thinking of getting them, and only you can see them.",
    ),
    PlanningFeature.pickList => (
      'Hearts stay private',
      'What you heart or like stays private until you both pick the same one, and then it shows as a match for you both.',
    ),
    PlanningFeature.contacts => (
      'Who to call',
      'Tap a contact to call, text or email them, or to save them to your phone, '
          'and swipe right to remove one.',
    ),
    PlanningFeature.table => (
      'Make the table yours',
      'Tap the columns button to add money, dates, yes or no, and more. '
          'To edit a row, tap it, and to delete it, swipe it right.',
    ),
    PlanningFeature.place => (
      'Find your way there',
      'Tap Open in Maps to get there, and use the pencil to change the place.',
    ),
    PlanningFeature.link => (
      'Links open in place',
      'A link shows a preview, and YouTube links play right here, '
          "and you can change it with Edit link in the block's menu.",
    ),
    PlanningFeature.photo => (
      'Your photos',
      'You can add up to 10 photos, and location details are taken out before they are saved. '
          'Swipe the pile to browse, and tap one to open it.',
    ),
    PlanningFeature.date => (
      'On your calendar',
      'A date you set here shows on your shared calendar, with a countdown under it, '
          'and you can pick a single day or a start and an end.',
    ),
    PlanningFeature.text => (
      'Write it your way',
      'Tap into the text and use Home for headings, colours and lists, '
          'and Insert adds a checklist, a date or more where your cursor is.',
    ),
  };
  return (feature: f, title: title, body: body);
}
