// Journal onboarding Spec 2 (plan
// docs/superpowers/plans/2026-12-03-journal-onboarding.md): the rules that
// choose the couples journal setup's screens and payloads. Pure, so each
// rule has its own test (test/features/planning/planning_setup_rules_test.dart).
import 'package:attune/features/couple_profile/presentation/about_us_journal_setup.dart';
import 'package:attune/features/planning/data/planning_setup.dart';

/// Screen 3's picks, ordered by fit: engaged puts the wedding first,
/// expecting the baby, long distance the trip (in that order when several
/// fit), the rest keep their own order. A pick screen 2 already made a
/// plan for is left out ([screen2] weddingDate: the wedding).
List<PlanningSetupPick> orderedSetupPicks(
  AboutUsSetupFacts facts, {
  required AboutUsSetupAsk screen2,
}) {
  final first = [
    if (facts.engaged) PlanningSetupPick.wedding,
    if (facts.expecting) PlanningSetupPick.baby,
    if (facts.longDistance) PlanningSetupPick.trip,
  ];
  final seen = <PlanningSetupPick>{};
  return [
    for (final pick in [...first, ...PlanningSetupPick.values])
      if (!(screen2 == AboutUsSetupAsk.weddingDate &&
              pick == PlanningSetupPick.wedding) &&
          seen.add(pick))
        pick,
  ];
}

/// complete_planning_setup's p_answer for screen 2's question. Dates are
/// civil dates ('YYYY-MM-DD'); null means "Not sure yet" (the plan is still
/// made). A multi-select with nothing chosen sends no answer (no plan).
/// The anniversary is About us's own question (saved there), so it, and
/// no screen 2, send `{}`.
Map<String, Object?> planningSetupAnswer(
  AboutUsSetupAsk screen2, {
  DateTime? date,
  Set<String> chosen = const {},
}) {
  String? civil(DateTime? d) =>
      d == null
          ? null
          : '${d.year.toString().padLeft(4, '0')}-'
              '${d.month.toString().padLeft(2, '0')}-'
              '${d.day.toString().padLeft(2, '0')}';
  List<String> inOrder(List<String> all) => [
    for (final key in all)
      if (chosen.contains(key)) key,
  ];
  return switch (screen2) {
    AboutUsSetupAsk.weddingDate => {'wedding_date': civil(date)},
    AboutUsSetupAsk.nextVisit => {'next_visit': civil(date)},
    AboutUsSetupAsk.bills when chosen.isNotEmpty => {
      'bills': inOrder(planningSetupBills),
    },
    AboutUsSetupAsk.dateIdeas when chosen.isNotEmpty => {
      'date_ideas': inOrder(planningSetupDateIdeas),
    },
    _ => const {},
  };
}
