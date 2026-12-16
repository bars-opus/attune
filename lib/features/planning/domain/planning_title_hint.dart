/// The example in New plan's title field, by the kind of plan (the
/// category's template; owner 2026-12-12): a title a couple might really
/// give this kind of plan. A category of their own gets a plain one.
String planningTitleHint(String? templateKey) => switch (templateKey) {
  'trips' => 'Lisbon in May',
  'events' => "Harold's 30th birthday",
  'date_nights' => 'Picnic by the lake',
  'goals' => 'Run a 10k by June',
  'groceries' => 'Shopping for the week',
  'home_bills' => 'Bills for September',
  'baby' => 'Getting ready for baby',
  'family' => 'This school term',
  'wedding' => 'Our wedding day',
  'wishlist' => "Things we'd love for Christmas",
  'diet' => 'Eating well this month',
  'everyday' => 'Saturday errands',
  'next_visit' => 'Your visit in March',
  'notes' => 'Ideas for the living room',
  'todos' => 'This weekend',
  _ => 'Our next plan',
};
