// A guide per Planning template (owner 2026-12-10): a plan shows one short
// note with Read more, and Read more opens its template's full guide (what
// it's for, how to use it, its blocks, tips, FAQs) instead of a stack of
// notes. The blocks part comes from the plan's own blocks
// (planningFeatureNotes), so it stays true as the plan changes.
// Wording: the plain-language rules in
// docs/superpowers/specs/2026-12-10-planning-template-guides-design.md.

/// A Planning switch a line of a guide depends on: the line is left out
/// while it's off, so no guide describes what isn't there.
enum PlanningGuideFlag {
  /// planning_workspace_r1: item details, reminders, repeats, prices.
  r1,

  /// planning_workspace_r2: Wishlist and gifts.
  r2,

  /// planning_workspace_r3: Groceries and the shop view.
  r3,

  /// planning_workspace_r4: To-dos (take turns, Today / Upcoming).
  r4,

  /// planning_workspace_r5: Goals (habits, kinds, the chart).
  r5,

  /// planning_workspace_r6: money and big days, pick lists.
  r6,

  /// planning_workspace_r7: countdown, date ideas, trip days.
  r7,

  /// planning_bills_v2 (with r6): due order, longer repeats, Spent.
  billsV2,

  /// Starting from the template needs Plus here: subscriptions are on and
  /// this couple doesn't have Couples ("Use template" wears the Plus mark).
  templateNeedsPlus,
}

/// One line of a guide, and the switches it needs, all on (empty: always
/// shown).
typedef PlanningGuideLine = ({String text, Set<PlanningGuideFlag> needs});

/// One question and its answer, and the switches it needs, all on.
typedef PlanningGuideFaq =
    ({String question, String answer, Set<PlanningGuideFlag> needs});

/// What a template's guide says beyond its blocks.
class PlanningTemplateGuide {
  const PlanningTemplateGuide({
    required this.key,
    required this.title,
    required this.heading,
    required this.thing,
    required this.note,
    required this.about,
    required this.steps,
    this.tips = const [],
    this.faqs = const [],
  });

  /// The category's seed key; [ownPlansGuideKey] for a couple's own one.
  final String key;

  /// The guide's title ("Trips").
  final String title;

  /// The note's heading on the plan, naming the category (owner
  /// 2026-12-10): "How planning a trip works", never "How this plan works".
  final String heading;

  /// What a plan here is called in a sentence, after "your" ("trip plan",
  /// "wishlist"): the guide says "The blocks in your trip plan".
  final String thing;

  /// The one line on the plan, above Read more.
  final String note;

  /// What it's for: one or two sentences.
  final String about;

  /// How to use it well, in order.
  final List<PlanningGuideLine> steps;

  final List<PlanningGuideLine> tips;
  final List<PlanningGuideFaq> faqs;
}

/// Why a new plan started blank (owner 2026-12-10): shown only to a couple
/// for whom "Use template" wears the Plus mark (planning_new_plan_sheet).
/// Notes always start from their template, free; a couple's own category
/// has no template.
const PlanningGuideFaq planningTemplatePlusFaq = (
  question: 'Why did my new plan start blank?',
  answer:
      'Starting a plan from this template is part of Plus, so without Plus a '
      'new plan starts blank, and you can tap Use template to see Plus.',
  needs: {PlanningGuideFlag.templateNeedsPlus},
);

/// The key of the guide for a plan in a category the couple made.
const ownPlansGuideKey = 'own_plans';

/// The guide for a plan in the category with [templateKey]; a category the
/// couple made (null), or one the app doesn't know, gets [ownPlansGuideKey]'s.
PlanningTemplateGuide planningTemplateGuide(String? templateKey) =>
    planningTemplateGuides[templateKey] ??
    planningTemplateGuides[ownPlansGuideKey]!;

/// Every guide, by key.
const Map<String, PlanningTemplateGuide> planningTemplateGuides = {
  ownPlansGuideKey: PlanningTemplateGuide(
    key: ownPlansGuideKey,
    title: 'Your own plans',
    heading: 'How your own plans work',
    thing: 'plan',
    note:
        'Add the blocks you need with Insert, in the bar at the bottom of your plan.',
    about:
        'A plan in a category you made starts blank, and you choose the blocks it needs.',
    steps: [
      (
        text: 'Tap + on the category page and give your plan a title.',
        needs: {},
      ),
      (
        text: 'Once you are in your plan, tap Insert in the bar at the bottom.',
        needs: {},
      ),
      (
        text:
            'Tap a block, such as Checklist, Date, Place or Budget, and it goes where your cursor is.',
        needs: {},
      ),
      (text: 'You can add more blocks as your plan grows.', needs: {}),
      (
        text:
            'Come back any time, and your partner can add and change things too.',
        needs: {},
      ),
    ],
    tips: [
      (
        text: 'Start with the one or two blocks you need, and add more later.',
        needs: {},
      ),
      (
        text:
            'A countdown counts to one date, so if your plan has more than one date, tap the countdown to pick which one it uses.',
        needs: {},
      ),
    ],
    faqs: [
      (
        question: 'Can I make every new plan start with the same blocks?',
        answer:
            "Yes, tap Edit template in the category's menu, and new plans can then start from it.",
        needs: {},
      ),
      (
        question: 'Where does a new block go?',
        answer:
            'It goes where your cursor is, and if there is no cursor, it goes after the block you last tapped, or at the end.',
        needs: {},
      ),
      (
        question: 'Will a date show on my calendar?',
        answer:
            'Yes, a date you set in a Date block shows in the Calendar tab.',
        needs: {},
      ),
      (
        question: 'Can I move or delete a block?',
        answer:
            "Yes, open the block's menu and tap Move up, Move down or Delete.",
        needs: {},
      ),
    ],
  ),
  'date_nights': PlanningTemplateGuide(
    key: 'date_nights',
    title: 'Date nights',
    heading: 'How planning a date night works',
    thing: 'date night plan',
    note: 'Plan a night out, count down to it, and keep your memories of it.',
    about:
        'Date nights helps you plan a night out, and afterwards it keeps what you loved and your photos.',
    steps: [
      (
        text:
            'When you create a date night plan, you are asked "When\'s the date?", and if you are not sure yet, you can tap Skip.',
        needs: {},
      ),
      (text: 'Fill in Where, and then write your plan in The plan.', needs: {}),
      (
        text: 'If you have a link for the idea, add it in Idea link.',
        needs: {},
      ),
      (
        text:
            'Add what you expect to spend in Expenses, which starts with Food, Drinks and Transport.',
        needs: {},
      ),
      (
        text:
            'After the night, write what you loved and add your photos or videos to Memories.',
        needs: {},
      ),
    ],
    tips: [
      (
        text:
            'If you are not sure what to do, tap Browse ideas or Surprise us on the Date nights page.',
        needs: {PlanningGuideFlag.r7},
      ),
      (
        text:
            'Add the date as soon as you know it, because the countdown starts then.',
        needs: {},
      ),
      (
        text:
            'Write what you loved soon after the night, since small things are easy to forget.',
        needs: {},
      ),
    ],
    faqs: [
      (
        question: 'Can I plan a date night before I know the date?',
        answer:
            'Yes, tap Skip when your date night plan asks for the date, and you can add the date later.',
        needs: {},
      ),
      (
        question: 'Will the date show on my calendar?',
        answer: 'Yes, the date in When shows in the Calendar tab.',
        needs: {},
      ),
      (
        question: 'Does my date night show on the map?',
        answer:
            'Yes, once Where has a place, it shows as a pin on the Map tab, and when you tap the pin, it opens your date night plan.',
        needs: {},
      ),
      (
        question: 'Can my partner see the ideas I like?',
        answer:
            'No, your likes are private, and an idea only shows as liked when your partner likes it too.',
        needs: {PlanningGuideFlag.r6, PlanningGuideFlag.r7},
      ),
      (
        question: 'What does Surprise us do?',
        answer:
            'It picks a date idea at random and skips any idea you planned in the last 30 days, and you can tap Another to pick again.',
        needs: {PlanningGuideFlag.r7},
      ),
      (
        question: 'Can I add a video to Memories?',
        answer:
            'Yes, tap Add a video, and a video can be up to 3 minutes long.',
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'diet': PlanningTemplateGuide(
    key: 'diet',
    title: 'Diet',
    heading: 'How planning your meals works',
    thing: 'meal plan',
    note: 'Plan your meals for the week and cook at home more often.',
    about:
        'Diet helps you plan your meals for the week, and it also counts how often you cook at home.',
    steps: [
      (
        text:
            'When you create a meal plan, you are asked how many times a week you want to cook at home, and you can pick from 1 to 7.',
        needs: {},
      ),
      (text: 'Fill in the Meal plan table for each day.', needs: {}),
      (text: 'Add what you need to buy to Shopping.', needs: {}),
      (
        text: 'Each time you cook at home, tap Did it today on Cook at home.',
        needs: {PlanningGuideFlag.r5},
      ),
      (
        text: 'If you forgot a day, tap Another day and pick it.',
        needs: {PlanningGuideFlag.r5},
      ),
    ],
    tips: [
      (
        text:
            'Pick a number you can keep, and tap Times a week whenever you want to change it.',
        needs: {PlanningGuideFlag.r5},
      ),
      (
        text:
            'A new week starts every Monday, and last week does not carry over.',
        needs: {PlanningGuideFlag.r5},
      ),
    ],
    faqs: [
      (
        question: 'How many times a week can I choose?',
        answer: 'You can choose from once a week up to 7 times a week.',
        needs: {},
      ),
      (
        question: 'Can my partner mark a day too?',
        answer:
            'Yes, you or your partner can tap Did it today, and each day counts once.',
        needs: {PlanningGuideFlag.r5},
      ),
      (
        question: 'I forgot to tap yesterday, can I fix it?',
        answer:
            'Yes, tap Another day, and you can pick any of the last 7 days.',
        needs: {PlanningGuideFlag.r5},
      ),
      (
        question: 'When does the week start again?',
        answer: 'It starts again every Monday.',
        needs: {PlanningGuideFlag.r5},
      ),
      (
        question: 'Can I see how it has been going?',
        answer: 'Yes, Progress over time shows each past week as a bar.',
        needs: {PlanningGuideFlag.r5},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'events': PlanningTemplateGuide(
    key: 'events',
    title: 'Events',
    heading: 'How planning an event works',
    thing: 'event plan',
    note:
        'Plan a big day, such as a wedding or a birthday, with everything in one place.',
    about:
        'Events is for big days you plan with your partner, and it keeps the date, costs, bookings and guests in one plan.',
    steps: [
      (
        text:
            'When you create an event plan, you pick what you are celebrating, and then you add the day if you know it.',
        needs: {},
      ),
      (text: 'On the cover, tap the name to rename your event.', needs: {}),
      (
        text:
            'Add your amounts in Expenses, whose lines start with no amounts.',
        needs: {},
      ),
      (
        text: 'Work through To book, and tick each thing once it is booked.',
        needs: {},
      ),
      (text: 'Add your guests to the Guests table.', needs: {}),
    ],
    tips: [
      (
        text:
            'Pick the kind when you start, because the To book list and the costs are made for that kind.',
        needs: {},
      ),
      (
        text:
            'Tap a count above the guest list, such as Coming, to see just those guests.',
        needs: {PlanningGuideFlag.r6},
      ),
      (
        text:
            'Add your caterer, your venue and your other suppliers to Suppliers, so you or your partner can call or text them from your event plan in one tap.',
        needs: {},
      ),
    ],
    faqs: [
      (
        question: 'What kinds of event can I pick?',
        answer:
            'You can pick Wedding, Birthday, Anniversary, Engagement, Baby shower, Graduation, Party or Something else.',
        needs: {},
      ),
      (
        question: 'Can I change the kind later?',
        answer:
            'Yes, tap the kind under the name on the cover, and your lists stay as they are.',
        needs: {},
      ),
      (
        question: 'Does an anniversary have a guest list?',
        answer:
            'No, if you pick Anniversary when you start, your event plan has no Guests table.',
        needs: {},
      ),
      (
        question: 'How many guests can I add?',
        answer: 'You can add up to 500.',
        needs: {},
      ),
      (
        question: 'How do I see only the guests who are coming?',
        answer: 'Tap Coming above the list, and tap it again to see everyone.',
        needs: {PlanningGuideFlag.r6},
      ),
      (
        question: 'Can I skip the questions?',
        answer:
            'Yes, tap Skip, and your event plan then starts from the template as it is.',
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  // Baby and Family (owner 2026-12-11): gallery ideas, so a couple adds them
  // from the category gallery; both start with a Contacts block.
  'baby': PlanningTemplateGuide(
    key: 'baby',
    title: 'Baby',
    heading: 'How planning for your baby works',
    thing: 'baby plan',
    note:
        'Get ready for your baby together, with the due date, the hospital bag and the nursery in one place.',
    about:
        'Baby is for the months before your baby arrives, and it keeps the due date, what to pack, who to call and the names you like in one plan.',
    steps: [
      (
        text:
            'When you create a baby plan, add the due date if you know it, and the countdown counts to it.',
        needs: {},
      ),
      (
        text:
            'Tick off the hospital bag as you pack it, starting with what you need for mum.',
        needs: {},
      ),
      (
        text:
            'Add your midwife, your hospital and anyone else you may need to call to Midwife & hospital.',
        needs: {},
      ),
      (
        text: 'Work through the Nursery list as you get each thing ready.',
        needs: {},
      ),
      (
        text:
            'Add names to Names we like, and heart the ones you love.',
        needs: {PlanningGuideFlag.r6},
      ),
    ],
    tips: [
      (
        text:
            'Pack the hospital bag a few weeks before the due date, so it is ready if your baby comes early.',
        needs: {},
      ),
      (
        text:
            'Put the hospital and the midwife in first, so you or your partner can call them in one tap when the day comes.',
        needs: {},
      ),
    ],
    faqs: [
      (
        question: 'Can my partner see the names I heart?',
        answer:
            'No, your hearts are private, and a name shows as loved only when you both heart it.',
        needs: {PlanningGuideFlag.r6},
      ),
      (
        question: 'What if the due date changes?',
        answer:
            'Tap the due date and change it, and the countdown changes with it.',
        needs: {},
      ),
      (
        question: 'Can I add things to the hospital bag?',
        answer:
            'Yes, tap Add item at the bottom of the list, and you can delete the things you do not need.',
        needs: {},
      ),
      (
        question: 'Will the due date show on my calendar?',
        answer: 'Yes, the due date shows in the Calendar tab.',
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'family': PlanningTemplateGuide(
    key: 'family',
    title: 'Family',
    heading: 'How planning for your family works',
    thing: 'family plan',
    note:
        "Keep track of the kids' visits, fees and activities, and who to call, in one place.",
    about:
        "Family is for running family life together, such as the kids' appointments, school fees and activities, and the people you call for them.",
    steps: [
      (
        text: 'Tap + and give your family plan a title, such as This term.',
        needs: {},
      ),
      (
        text:
            "Tick off the Kids list as you go, and add each child's own things to it.",
        needs: {},
      ),
      (
        text:
            'Set the next appointment, such as the doctor or the dentist, and it shows in the Calendar tab.',
        needs: {},
      ),
      (
        text:
            'Add the school, the doctor, the babysitter and anyone else you call to Who to call.',
        needs: {},
      ),
    ],
    tips: [
      (
        text:
            'Start a new family plan each term, so each one keeps only what is happening now.',
        needs: {},
      ),
      (
        text:
            'Add a contact to a to-do, such as Pay the school fees, so the school is one tap away when you need it.',
        needs: {PlanningGuideFlag.r1},
      ),
    ],
    faqs: [
      (
        question: 'Can my partner add to it too?',
        answer:
            'Yes, plans are shared, so your partner can add, change or tick things off.',
        needs: {},
      ),
      (
        question: 'How do I call someone in Who to call?',
        answer:
            'Tap the call button next to their name, or tap their name to text, email or save them to your phone.',
        needs: {},
      ),
      (
        question: 'Can I have more than one appointment?',
        answer:
            'Yes, tap Insert and then Date to add another date, and each one shows in the Calendar tab.',
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'everyday': PlanningTemplateGuide(
    key: 'everyday',
    title: 'Everyday',
    heading: 'How your everyday plans work',
    thing: 'everyday plan',
    note: 'A blank page for small notes and things you want to remember.',
    about:
        'Everyday starts as one blank page, and you can use it for anything that does not fit another category.',
    steps: [
      (text: 'Tap + and give your everyday plan a title.', needs: {}),
      (text: 'Write straight into the page.', needs: {}),
      (text: 'Tap Home to add headings, colours and lists.', needs: {}),
      (
        text:
            'Tap Insert to add a block, such as a checklist or a date, and it goes where your cursor is.',
        needs: {},
      ),
    ],
    tips: [
      (
        text: 'Start with words only, and add blocks when you need them.',
        needs: {},
      ),
    ],
    faqs: [
      (
        question: 'Can I add a checklist later?',
        answer:
            'Yes, tap Insert and then Checklist, and it goes where your cursor is.',
        needs: {},
      ),
      (
        question: 'Can my partner write in it too?',
        answer:
            'Yes, plans are shared, so your partner can add, change or delete things in it.',
        needs: {},
      ),
      (
        question: 'Can I put a plan away without deleting it?',
        answer:
            "Yes, tap Put away gently in the plan's menu, and it moves to Done & archived, where you can open it and tap Reopen to bring it back.",
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'goals': PlanningTemplateGuide(
    key: 'goals',
    title: 'Goals',
    heading: 'How your goals work',
    thing: 'goal plan',
    note:
        'Pick something to work toward and track it together with your partner.',
    about:
        'Goals helps you work toward something with your partner, whether it is money, a number, a list of steps or a habit.',
    steps: [
      (
        text:
            'When you create a goal plan, you are asked to pick a kind, which can be Reach an amount, Reach a number, Finish steps or Build a habit.',
        needs: {},
      ),
      (
        text:
            'Next you pick a target date, and money and number goals also ask for a target, while a habit asks how many times a week.',
        needs: {},
      ),
      (
        text: 'Each time you put money or a number toward your goal, tap Add.',
        needs: {},
      ),
      (
        text:
            'Tick off the items in Steps, and a Finish steps goal moves along with each tick.',
        needs: {},
      ),
      (
        text: 'Write why it matters to you under Why this matters to us.',
        needs: {},
      ),
    ],
    tips: [
      (
        text:
            'If you are building a habit, tap Did it today each time you do it.',
        needs: {PlanningGuideFlag.r5},
      ),
      (
        text: 'Look at Progress over time to see how your goal has moved.',
        needs: {PlanningGuideFlag.r5},
      ),
      (
        text: 'Start small, because a small step each week still counts.',
        needs: {},
      ),
    ],
    faqs: [
      (
        question: 'What kinds of goal are there?',
        answer:
            'There are four kinds, which are Reach an amount, Reach a number, Finish steps and Build a habit.',
        needs: {},
      ),
      (
        question: 'Can I change the kind later?',
        answer:
            "Yes, tap Change kind in the goal's menu, but once you have added something, a money goal cannot swap with a number or a habit.",
        needs: {PlanningGuideFlag.r5},
      ),
      (
        question: 'Does it show who added what?',
        answer:
            'Yes, each entry shows who added it and when, and nothing is added up per person.',
        needs: {PlanningGuideFlag.r5},
      ),
      (
        question: 'What happens when the goal is reached?',
        answer:
            'You and your partner each see a small celebration once, and a Goal reached card then shows at the top of your goal plan.',
        needs: {PlanningGuideFlag.r5},
      ),
      (
        question: 'Can I add a weekly check-in?',
        answer:
            "Yes, turn on Weekly check-in in the goal's menu, and then you and your partner can each add one line and a feeling, but it stays off until you turn it on.",
        needs: {PlanningGuideFlag.r5},
      ),
      (
        question: 'Can I take back an amount I added?',
        answer: 'Yes, swipe it right, and tap Undo if you change your mind.',
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'groceries': PlanningTemplateGuide(
    key: 'groceries',
    title: 'Groceries',
    heading: 'How your groceries list works',
    thing: 'groceries list',
    note: 'A shopping list that you share with your partner.',
    about: 'Groceries is a shopping list that you and your partner share.',
    steps: [
      (
        text:
            'When you create a groceries list, you are asked for your budget for the shop.',
        needs: {},
      ),
      (
        text:
            'Add what you need, and each item goes under its aisle, such as Produce or Dairy.',
        needs: {PlanningGuideFlag.r3},
      ),
      (
        text:
            'Tap an item to add how many and a price, and the list then shows an Estimated total.',
        needs: {PlanningGuideFlag.r1, PlanningGuideFlag.r3},
      ),
      (
        text:
            "When you are at the shop, tap I'm at the shop, and your partner gets a message asking what to add.",
        needs: {PlanningGuideFlag.r3},
      ),
      (
        text: 'When you finish, tap Done shopping and type what it came to.',
        needs: {PlanningGuideFlag.r3},
      ),
    ],
    tips: [
      (
        text:
            'If an item is in the wrong aisle, tap it and pick its aisle, and the list remembers it next time.',
        needs: {PlanningGuideFlag.r3},
      ),
      (
        text:
            'If you often buy the same things, open Bought before and tap Add again.',
        needs: {PlanningGuideFlag.r3},
      ),
    ],
    faqs: [
      (
        question: "What does my partner get when I'm at the shop?",
        answer:
            'They get a message asking if there is anything to add, and what they add shows in your shop view, marked New.',
        needs: {PlanningGuideFlag.r3},
      ),
      (
        question: 'Can I untick something I ticked by mistake?',
        answer: 'Yes, in the shop view, tap the item again.',
        needs: {PlanningGuideFlag.r3},
      ),
      (
        question: 'Where do the aisles come from?',
        answer:
            "The app picks one from the item's name, such as Produce or Dairy, and anything it does not know goes under Other.",
        needs: {PlanningGuideFlag.r3},
      ),
      (
        question: 'Can I log what I spent?',
        answer:
            'Yes, turn on Log it as a shared expense in Done shopping, and it goes to Home & bills if you have that plan, and if not, it goes to the expenses in your groceries list.',
        needs: {PlanningGuideFlag.r3},
      ),
      (
        question: 'Can I price an item by the kilo?',
        answer:
            'Yes, pick a unit, such as kg or pack, and the price is then per unit.',
        needs: {PlanningGuideFlag.r1, PlanningGuideFlag.r3},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'home_bills': PlanningTemplateGuide(
    key: 'home_bills',
    title: 'Home & bills',
    heading: 'How planning your home and bills works',
    thing: 'home and bills plan',
    note: 'Keep track of the bills you share each month.',
    about:
        'Home & bills keeps the bills for your home in one place, so you can see what is due, what is paid and what is left.',
    steps: [
      (
        text:
            'When you create a home and bills plan, you are asked for your monthly budget.',
        needs: {},
      ),
      (
        text:
            'Bills starts with Rent, Electricity, Water, Internet and TV, and you tap a bill to add its amount.',
        needs: {},
      ),
      (
        text:
            'Give each bill a due date, and it then shows in the Calendar tab.',
        needs: {},
      ),
      (text: 'When you pay a bill, swipe it left to mark it paid.', needs: {}),
      (text: 'Tap Add expense for any other bill.', needs: {}),
    ],
    tips: [
      (
        text:
            'Give each bill a due date, and you get a reminder the day before it is due.',
        needs: {},
      ),
      (
        text:
            "Tap Split costs in the plan's menu to share costs, and you can split each line equally or by an amount.",
        needs: {},
      ),
      (
        text: 'You can also split a line by a percentage.',
        needs: {PlanningGuideFlag.r6},
      ),
    ],
    faqs: [
      (
        question: 'Does a bill repeat?',
        answer:
            'Yes, a bill with a due date repeats every month here, and once you pay it, it moves to its next due date.',
        needs: {PlanningGuideFlag.r6},
      ),
      (
        question: 'Can a bill repeat every 3 months or every year?',
        answer: 'Yes, open the bill and pick one under Repeats.',
        needs: {PlanningGuideFlag.r6, PlanningGuideFlag.billsV2},
      ),
      (
        question: 'I marked a bill paid by mistake, can I take it back?',
        answer: 'Yes, swipe it left again soon after to mark it unpaid.',
        needs: {},
      ),
      (
        question: 'Will I get a reminder?',
        answer: 'Yes, it comes on the morning of the day before a bill is due.',
        needs: {},
      ),
      (
        question: 'What is a top-up?',
        answer:
            'A top-up is for things you pay ahead, such as electricity or data, so it has no due date, and you swipe it left to top it up and then say how much and who paid.',
        needs: {PlanningGuideFlag.r6, PlanningGuideFlag.billsV2},
      ),
      (
        question: 'Where can I keep the number for our landlord or a plumber?',
        answer:
            'Add them to Useful numbers in your home and bills plan, and you or your partner can then call or text them in one tap.',
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'notes': PlanningTemplateGuide(
    key: 'notes',
    title: 'Notes',
    heading: 'How your notes work',
    thing: 'note',
    note: 'A blank page to write on, with room to add more when you need it.',
    about:
        'Notes is a blank page that you share, where you write what you want and add blocks when you need them.',
    steps: [
      (text: 'Tap + to start a new note.', needs: {}),
      (text: 'Write straight into the page.', needs: {}),
      (text: 'Tap Home to add headings, colours and lists.', needs: {}),
      (
        text:
            'Tap Insert to add a checklist, a table, a date or more, and it goes where your cursor is.',
        needs: {},
      ),
    ],
    tips: [
      (
        text:
            'Add blocks only when you need them, because a blank page is fine.',
        needs: {},
      ),
      (text: 'Your partner can add to your notes too.', needs: {}),
    ],
    faqs: [
      (
        question: 'Can my partner change my note?',
        answer:
            'Yes, notes are shared, so your partner can add, change or delete things in it.',
        needs: {},
      ),
      (
        question: 'Can I add a checklist or a photo?',
        answer: 'Yes, tap Insert and then Checklist or Photos.',
        needs: {},
      ),
      (
        question: 'How many photos can one Photos block hold?',
        answer: 'It can hold up to 10.',
        needs: {},
      ),
      (
        question: 'I deleted a note by mistake, can I get it back?',
        answer: 'Yes, tap Undo right after you swipe it away.',
        needs: {},
      ),
    ],
  ),
  'todos': PlanningTemplateGuide(
    key: 'todos',
    title: 'To-dos',
    heading: 'How your to-dos work',
    thing: 'to-do list',
    note: 'A short list of things to do this week.',
    about:
        'To-dos is a short list of things to do, and its items also show in the To-dos list on the Planning page.',
    steps: [
      (
        text:
            'When you create a to-do list, it starts with 3 to 5 to-dos picked from your About us answers.',
        needs: {},
      ),
      (
        text: 'Tap an item to give it a due date or to say who is on it.',
        needs: {},
      ),
      (
        text: 'You can also give it a reminder or a repeat.',
        needs: {PlanningGuideFlag.r1},
      ),
      (
        text: 'Tick an item when it is done, and swipe it right to remove it.',
        needs: {},
      ),
      (
        text: 'On the Planning page, tap See all on To-dos to see every to-do.',
        needs: {},
      ),
    ],
    tips: [
      (
        text:
            'Say who is on an item, and then only that person gets its reminder.',
        needs: {},
      ),
      (
        text:
            'Remove the starter to-dos that do not fit you by swiping them right.',
        needs: {},
      ),
    ],
    faqs: [
      (
        question: 'Where do I see all my to-dos?',
        answer:
            'On the Planning page, tap See all on To-dos, which lists open items that have a due date or someone on them, and bills with a due date show there too.',
        needs: {},
      ),
      (
        question: 'Does an item in my to-do list need a date to show there?',
        answer: 'No, every open item in a to-do list shows in the list.',
        needs: {},
      ),
      (
        question: 'When do reminders come?',
        answer:
            'They come on the morning a to-do is due, and the person on it gets one, but if nobody is on it, you and your partner each get one.',
        needs: {},
      ),
      (
        question: 'Will I be reminded again if it is overdue?',
        answer:
            'Once, because an overdue to-do gets one more reminder within a week, and after that it is not reminded again.',
        needs: {},
      ),
      (
        question: 'What if nobody has taken an item?',
        answer:
            'If it is due within a week, it shows under Needs you in the Calendar tab.',
        needs: {},
      ),
      (
        question: 'Can I turn reminders off?',
        answer:
            'Yes, go to Settings, then Notifications, and turn off To-do reminders.',
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'trips': PlanningTemplateGuide(
    key: 'trips',
    title: 'Trips',
    heading: 'How planning a trip works',
    thing: 'trip plan',
    note: 'Plan a trip with its dates, places, costs and what to pack.',
    about:
        'Trips keeps everything for a trip in one plan, including the dates, the places, the costs and the packing list.',
    steps: [
      (
        text:
            'When you create a trip plan, you are asked if you know your dates, and you can also say where you are going.',
        needs: {},
      ),
      (
        text:
            'Once you have created your trip plan, add photos to the Cover so they show at the top.',
        needs: {},
      ),
      (
        text:
            'If you do not have dates yet, tap Suggest dates in Pick dates, and then tap Works for me on the ones you can do.',
        needs: {},
      ),
      (
        text:
            'Add what the trip costs to Expenses, which starts with Flights and Stay.',
        needs: {},
      ),
      (
        text:
            'Plan each day in the Itinerary, and tick off the Packing list before you go.',
        needs: {},
      ),
    ],
    tips: [
      (
        text:
            'Once your trip has its dates, the Itinerary shows each day of the trip.',
        needs: {PlanningGuideFlag.r7},
      ),
      (
        text: 'Tap Add to this day to add a plan to that day.',
        needs: {PlanningGuideFlag.r7},
      ),
      (
        text:
            'Add your hotel, your driver or your guide to Trip contacts, so you or your partner can call or text them from your trip plan in one tap.',
        needs: {},
      ),
    ],
    faqs: [
      (
        question: 'What if I do not know the dates yet?',
        answer:
            'Tap Not yet, and your trip plan keeps Pick dates so you can choose dates later.',
        needs: {},
      ),
      (
        question: 'Why is there no Pick dates?',
        answer:
            'You gave your dates when you created your trip plan, so they are in Dates and there is nothing to pick.',
        needs: {},
      ),
      (
        question: 'Can my partner pick dates too?',
        answer:
            'Yes, you each tap Works for me on the dates you can do, and when you both pick the same one, tap Lock it in and it becomes the date of your trip plan.',
        needs: {},
      ),
      (
        question: 'Does the itinerary group things by day?',
        answer:
            'Yes, rows sit under their day and rows with no day sit at the end, and once your trip has its dates, empty days show too, for trips up to 31 days.',
        needs: {PlanningGuideFlag.r7},
      ),
      (
        question: 'Does my trip show on the calendar and map?',
        answer:
            "Yes, the trip's dates show in the Calendar tab, and a trip with a Destination shows as a pin on the Map tab.",
        needs: {},
      ),
      (
        question: 'Do my photos keep their location?',
        answer: 'No, location details are taken out before photos are saved.',
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'wishlist': PlanningTemplateGuide(
    key: 'wishlist',
    title: 'Wishlist',
    heading: 'How your wishlist works',
    thing: 'wishlist',
    note: 'Share what you would love, so gifts are easy to choose.',
    about:
        'Wishlist is a place for things you would love to have, and for gift ideas for your partner.',
    steps: [
      (
        text: 'When you create a wishlist, you are asked for your gift budget.',
        needs: {},
      ),
      (
        text:
            'Tap Add a wish and give it a name, and add a link, a price or notes if you like.',
        needs: {PlanningGuideFlag.r2},
      ),
      (
        text:
            "When you plan to buy one of your partner's wishes, tap I'll get this, and your partner will not see it.",
        needs: {PlanningGuideFlag.r2},
      ),
      (
        text:
            'Keep gift ideas for your partner with Add an idea, which only you can see.',
        needs: {PlanningGuideFlag.r2},
      ),
      (
        text: 'If you bought one of your own wishes, tap I got it.',
        needs: {PlanningGuideFlag.r2},
      ),
    ],
    tips: [
      (
        text: 'Add a link to a wish, and it can show a picture of the item.',
        needs: {PlanningGuideFlag.r2},
      ),
      (
        text:
            'Turn on Most wanted for the wishes you want most, and they show a star.',
        needs: {PlanningGuideFlag.r2},
      ),
    ],
    faqs: [
      (
        question: 'Will my partner know I am getting a gift?',
        answer: 'No, your partner does not see that anyone is getting it.',
        needs: {PlanningGuideFlag.r2},
      ),
      (
        question: 'How does my partner find out I gave it?',
        answer:
            "Open the wish's menu and tap Mark as given, and your partner then sees it as Received.",
        needs: {PlanningGuideFlag.r2},
      ),
      (
        question: 'What if my partner removes a wish I was getting?',
        answer:
            'It moves to your Ideas, and you also see a short note about it.',
        needs: {PlanningGuideFlag.r2},
      ),
      (
        question: 'Can my partner see my Ideas?',
        answer: 'No, only you can see them.',
        needs: {PlanningGuideFlag.r2},
      ),
      (
        question: 'I bought my own wish, what do I do?',
        answer:
            "Tap I got it, and it moves to the bottom, marked Got it, so your partner sees you got it and nobody buys it twice, and if you change your mind, tap Not yet in the wish's menu.",
        needs: {PlanningGuideFlag.r2},
      ),
      (
        question: 'What is Ours — to sort?',
        answer:
            "Wishes that belong to nobody yet sit there, and you can move each one to My wishes or to your partner's wishes.",
        needs: {PlanningGuideFlag.r2},
      ),
      planningTemplatePlusFaq,
    ],
  ),
};
