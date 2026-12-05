/// Groceries (Planning workspace Round 3, plan
/// docs/superpowers/plans/2026-12-05-planning-workspace-round3.md): the
/// fixed aisle word list (English first; no AI), the item key the server's
/// planning_v2_aisle_key also uses, aisle grouping, the Estimated total and
/// "Bought before". Pure functions over [PlanningItem]s.
library;

import '../data/planning_models.dart';

/// The aisles, in the order a shop is walked. Other is always last.
const kPlanningAisles = [
  'Produce',
  'Bakery',
  'Dairy',
  'Meat & fish',
  'Frozen',
  'Pantry',
  'Snacks',
  'Drinks',
  'Household',
  'Personal care',
  'Baby',
  'Pets',
  'Other',
];

const kPlanningOtherAisle = 'Other';

/// Several words that mean one thing (checked before single words).
const _phrases = <String, String>{
  'ice cream': 'Frozen',
  'frozen peas': 'Frozen',
  'fish fingers': 'Frozen',
  'frozen vegetables': 'Frozen',
  'peanut butter': 'Pantry',
  'palm oil': 'Pantry',
  'olive oil': 'Pantry',
  'tomato paste': 'Pantry',
  'tomato puree': 'Pantry',
  'baking powder': 'Pantry',
  'soy sauce': 'Pantry',
  'garden eggs': 'Produce',
  'spring onion': 'Produce',
  'sweet potato': 'Produce',
  'toilet paper': 'Household',
  'toilet roll': 'Household',
  'kitchen roll': 'Household',
  'paper towel': 'Household',
  'washing up liquid': 'Household',
  'dish soap': 'Household',
  'bin bags': 'Household',
  'trash bags': 'Household',
  'aluminium foil': 'Household',
  'cling film': 'Household',
  'body lotion': 'Personal care',
  'shower gel': 'Personal care',
  'sanitary pads': 'Personal care',
  'cotton buds': 'Personal care',
  'baby food': 'Baby',
  'baby wipes': 'Baby',
  'dog food': 'Pets',
  'cat food': 'Pets',
  'cat litter': 'Pets',
  'orange juice': 'Drinks',
  'soft drink': 'Drinks',
  'sparkling water': 'Drinks',
  'corned beef': 'Pantry',
  'sardines': 'Pantry',
};

const _words = <String, String>{
  // Produce
  'tomato': 'Produce',
  'onion': 'Produce',
  'plantain': 'Produce',
  'yam': 'Produce',
  'cassava': 'Produce',
  'okra': 'Produce',
  'kontomire': 'Produce',
  'pepper': 'Produce',
  'banana': 'Produce',
  'apple': 'Produce',
  'orange': 'Produce',
  'lemon': 'Produce',
  'lime': 'Produce',
  'mango': 'Produce',
  'pineapple': 'Produce',
  'pawpaw': 'Produce',
  'papaya': 'Produce',
  'avocado': 'Produce',
  'carrot': 'Produce',
  'cabbage': 'Produce',
  'lettuce': 'Produce',
  'spinach': 'Produce',
  'cucumber': 'Produce',
  'garlic': 'Produce',
  'ginger': 'Produce',
  'potato': 'Produce',
  'potatoe': 'Produce',
  'cocoyam': 'Produce',
  'eggplant': 'Produce',
  'aubergine': 'Produce',
  'grape': 'Produce',
  'watermelon': 'Produce',
  'berry': 'Produce',
  'strawberry': 'Produce',
  'broccoli': 'Produce',
  'mushroom': 'Produce',
  'celery': 'Produce',
  'herb': 'Produce',
  'coriander': 'Produce',
  'parsley': 'Produce',
  'chilli': 'Produce', 'chili': 'Produce', 'corn': 'Produce', 'kale': 'Produce',
  'courgette': 'Produce',
  'zucchini': 'Produce',
  'fruit': 'Produce',
  'vegetable': 'Produce',
  'veg': 'Produce', 'salad': 'Produce',
  // Bakery
  'bread': 'Bakery', 'roll': 'Bakery', 'baguette': 'Bakery', 'bagel': 'Bakery',
  'croissant': 'Bakery', 'bun': 'Bakery', 'cake': 'Bakery', 'muffin': 'Bakery',
  'pastry': 'Bakery', 'pita': 'Bakery', 'tortilla': 'Bakery', 'wrap': 'Bakery',
  'loaf': 'Bakery', 'doughnut': 'Bakery', 'donut': 'Bakery',
  // Dairy
  'milk': 'Dairy', 'cheese': 'Dairy', 'yoghurt': 'Dairy', 'yogurt': 'Dairy',
  'butter': 'Dairy', 'egg': 'Dairy', 'cream': 'Dairy', 'margarine': 'Dairy',
  'custard': 'Dairy',
  'feta': 'Dairy',
  'mozzarella': 'Dairy',
  'cheddar': 'Dairy',
  'wagashi': 'Dairy',
  // Meat & fish
  'chicken': 'Meat & fish', 'beef': 'Meat & fish', 'tilapia': 'Meat & fish',
  'fish': 'Meat & fish', 'goat': 'Meat & fish', 'lamb': 'Meat & fish',
  'mutton': 'Meat & fish', 'pork': 'Meat & fish', 'turkey': 'Meat & fish',
  'sausage': 'Meat & fish', 'bacon': 'Meat & fish', 'ham': 'Meat & fish',
  'mince': 'Meat & fish', 'steak': 'Meat & fish', 'salmon': 'Meat & fish',
  'tuna': 'Meat & fish', 'prawn': 'Meat & fish', 'shrimp': 'Meat & fish',
  'crab': 'Meat & fish', 'mackerel': 'Meat & fish', 'herring': 'Meat & fish',
  'meat': 'Meat & fish', 'wings': 'Meat & fish', 'gizzard': 'Meat & fish',
  'snail': 'Meat & fish', 'momoni': 'Meat & fish', 'koobi': 'Meat & fish',
  // Frozen
  'frozen': 'Frozen', 'popsicle': 'Frozen', 'ice': 'Frozen', 'pizza': 'Frozen',
  'nugget': 'Frozen', 'sorbet': 'Frozen', 'gelato': 'Frozen',
  'peas': 'Frozen', 'chips': 'Frozen', 'fries': 'Frozen',
  // Pantry
  'rice': 'Pantry', 'gari': 'Pantry', 'flour': 'Pantry', 'bean': 'Pantry',
  'sugar': 'Pantry', 'salt': 'Pantry', 'oil': 'Pantry', 'shito': 'Pantry',
  'pasta': 'Pantry',
  'spaghetti': 'Pantry',
  'noodle': 'Pantry',
  'indomie': 'Pantry',
  'oats': 'Pantry',
  'cereal': 'Pantry',
  'semolina': 'Pantry',
  'couscous': 'Pantry',
  'lentil': 'Pantry', 'kenkey': 'Pantry', 'banku': 'Pantry', 'fufu': 'Pantry',
  'tombrown': 'Pantry',
  'groundnut': 'Pantry',
  'honey': 'Pantry',
  'jam': 'Pantry',
  'spice': 'Pantry', 'curry': 'Pantry', 'stock': 'Pantry', 'maggi': 'Pantry',
  'vinegar': 'Pantry',
  'ketchup': 'Pantry',
  'mayonnaise': 'Pantry',
  'mayo': 'Pantry',
  'mustard': 'Pantry', 'sauce': 'Pantry', 'tin': 'Pantry', 'can': 'Pantry',
  'cornmeal': 'Pantry', 'yeast': 'Pantry', 'tea': 'Pantry', 'coffee': 'Pantry',
  'cocoa': 'Pantry', 'milo': 'Pantry',
  // Snacks
  'biscuit': 'Snacks',
  'cookie': 'Snacks',
  'crisp': 'Snacks',
  'chocolate': 'Snacks',
  'sweet': 'Snacks', 'candy': 'Snacks', 'popcorn': 'Snacks', 'nut': 'Snacks',
  'cracker': 'Snacks',
  'chinchin': 'Snacks',
  'kelewele': 'Snacks',
  'pretzel': 'Snacks',
  'gum': 'Snacks', 'snack': 'Snacks',
  // Drinks
  'water': 'Drinks', 'juice': 'Drinks', 'soda': 'Drinks', 'beer': 'Drinks',
  'wine': 'Drinks', 'coke': 'Drinks', 'sprite': 'Drinks', 'fanta': 'Drinks',
  'malt': 'Drinks',
  'sobolo': 'Drinks',
  'lemonade': 'Drinks',
  'squash': 'Drinks',
  'cordial': 'Drinks', 'whisky': 'Drinks', 'vodka': 'Drinks', 'gin': 'Drinks',
  'drink': 'Drinks',
  // Household
  'soap': 'Household', 'detergent': 'Household', 'bleach': 'Household',
  'sponge': 'Household', 'tissue': 'Household', 'napkin': 'Household',
  'foil': 'Household', 'bulb': 'Household', 'battery': 'Household',
  'candle': 'Household', 'matches': 'Household', 'insecticide': 'Household',
  'dettol': 'Household', 'omo': 'Household', 'cleaner': 'Household',
  'polish': 'Household', 'broom': 'Household', 'mop': 'Household',
  'softener': 'Household', 'charcoal': 'Household', 'gas': 'Household',
  // Personal care
  'toothpaste': 'Personal care', 'toothbrush': 'Personal care',
  'shampoo': 'Personal care', 'conditioner': 'Personal care',
  'deodorant': 'Personal care',
  'lotion': 'Personal care',
  'razor': 'Personal care',
  'pad': 'Personal care', 'tampon': 'Personal care', 'perfume': 'Personal care',
  'sunscreen': 'Personal care',
  'vaseline': 'Personal care',
  'floss': 'Personal care',
  'paracetamol': 'Personal care', 'plaster': 'Personal care',
  // Baby
  'nappy': 'Baby', 'nappies': 'Baby', 'diaper': 'Baby', 'formula': 'Baby',
  'wipes': 'Baby', 'cerelac': 'Baby', 'pacifier': 'Baby', 'dummy': 'Baby',
  'teether': 'Baby', 'bottle': 'Baby', 'babies': 'Baby', 'baby': 'Baby',
  // Pets
  'kibble': 'Pets', 'litter': 'Pets', 'dog': 'Pets', 'cat': 'Pets',
  'pet': 'Pets', 'birdseed': 'Pets', 'leash': 'Pets', 'chew': 'Pets',
  'treats': 'Pets', 'flea': 'Pets',
};

final _spaces = RegExp(r'\s+');

/// The key an item is remembered by: trimmed, lower-case, single spaces, at
/// most 200 characters. Matches the server's planning_v2_aisle_key.
String planningAisleKey(String text) {
  final k = text.trim().toLowerCase().replaceAll(_spaces, ' ');
  return k.length > 200 ? k.substring(0, 200) : k;
}

String? _word(String w) {
  final exact = _words[w];
  if (exact != null) return exact;
  if (w.endsWith('es') && w.length > 3) {
    final hit = _words[w.substring(0, w.length - 2)];
    if (hit != null) return hit;
  }
  if (w.endsWith('s') && w.length > 2) {
    return _words[w.substring(0, w.length - 1)];
  }
  return null;
}

/// The aisle for [text]: what the couple chose before for this plan
/// ([memory], keyed by [planningAisleKey]), else the word list, else Other.
String planningClassifyAisle(
  String text, {
  Map<String, String> memory = const {},
}) {
  final key = planningAisleKey(text);
  final remembered = memory[key];
  if (remembered != null) return remembered;
  for (final p in _phrases.entries) {
    if (' $key '.contains(' ${p.key} ')) return p.value;
  }
  // The last known word wins: in English the thing is named last
  // ("apple juice", "chicken stock", "goat cheese").
  for (final w in key.split(RegExp(r'[^a-z]+')).reversed) {
    if (w.isEmpty) continue;
    final hit = _word(w);
    if (hit != null) return hit;
  }
  return kPlanningOtherAisle;
}

/// [open] items grouped by aisle: the item's section when it has one, else
/// its classified aisle. Known aisles first (walking order), then the
/// couple's own sections (as they first appear), then Other. Items keep
/// their given order within a group; empty groups are left out.
List<({String aisle, List<PlanningItem> items})> planningAisleGroups(
  List<PlanningItem> open,
  Map<String, String> memory,
) {
  final byAisle = <String, List<PlanningItem>>{};
  for (final i in open) {
    final a = i.section ?? planningClassifyAisle(i.text, memory: memory);
    (byAisle[a] ??= []).add(i);
  }
  final known = [
    for (final a in kPlanningAisles)
      if (a != kPlanningOtherAisle && byAisle.containsKey(a)) a,
  ];
  final custom = [
    for (final a in byAisle.keys)
      if (!kPlanningAisles.contains(a)) a,
  ];
  return [
    for (final a in [
      ...known,
      ...custom,
      if (byAisle.containsKey(kPlanningOtherAisle)) kPlanningOtherAisle,
    ])
      (aisle: a, items: byAisle[a]!),
  ];
}

/// One item's share of the Estimated total: price × quantity (1 when
/// unset), rounded half away from zero, as the server's round() does on the
/// exact numeric. Integer maths in hundredths (the server keeps quantity to 2
/// decimals), so a product on .5 never lands just under it (review I3).
int planningItemEstimate(PlanningItem i) {
  final price = i.details.priceMinor;
  if (price == null) return 0;
  final n = price * ((i.details.quantity ?? 1) * 100).round();
  return n >= 0 ? (n + 50) ~/ 100 : -((-n + 50) ~/ 100);
}

/// The Estimated total of the items still to buy.
int planningEstimatedTotal(Iterable<PlanningItem> items) => items
    .where((i) => !i.isChecked)
    .fold(0, (sum, i) => sum + planningItemEstimate(i));

/// Ticked items to add again: newest first, one per item key, leaving out
/// anything already on the list.
List<PlanningItem> planningBoughtBefore(List<PlanningItem> items) {
  final open = {
    for (final i in items)
      if (!i.isChecked) planningAisleKey(i.text),
  };
  final done = [
    for (final i in items)
      if (i.isChecked) i,
  ]..sort(
    (a, b) =>
        (b.checkedAt ?? DateTime(0)).compareTo(a.checkedAt ?? DateTime(0)),
  );
  final seen = <String>{};
  return [
    for (final i in done)
      if (!open.contains(planningAisleKey(i.text)) &&
          seen.add(planningAisleKey(i.text)))
        i,
  ];
}
