// A guide per Planning template (owner 2026-12-10): a plan shows one short
// note with Read more, and Read more opens its template's full guide (what
// it's for, how to use it, its blocks, tips, FAQs) instead of a stack of
// notes. The blocks part comes from the plan's own blocks
// (planningFeatureNotes), so it stays true as the plan changes.
// The words come from AppLocalizations (planning_guide* keys): each field
// holds a function of the localisations, so the guide follows the language.
// Wording: the plain-language rules in
// docs/superpowers/specs/2026-12-10-planning-template-guides-design.md.

import 'package:attune/i10n/generated/app_localizations.dart';

/// A guide's words, in the language of [l].
typedef PlanningGuideText = String Function(AppLocalizations l);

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
typedef PlanningGuideLine = ({
  PlanningGuideText text,
  Set<PlanningGuideFlag> needs,
});

/// One question and its answer, and the switches it needs, all on.
typedef PlanningGuideFaq =
    ({
      PlanningGuideText question,
      PlanningGuideText answer,
      Set<PlanningGuideFlag> needs,
    });

/// What a template's guide says beyond its blocks.
class PlanningTemplateGuide {
  const PlanningTemplateGuide({
    required this.key,
    required this.title,
    required this.heading,
    required this.blocksTitle,
    required this.note,
    required this.about,
    required this.steps,
    this.tips = const [],
    this.faqs = const [],
  });

  /// The category's seed key; [ownPlansGuideKey] for a couple's own one.
  final String key;

  /// The guide's title ("Trips").
  final PlanningGuideText title;

  /// The note's heading on the plan, naming the category (owner
  /// 2026-12-10): "How planning a trip works", never "How this plan works".
  final PlanningGuideText heading;

  /// The title of the blocks part, naming what a plan here is called
  /// ("The blocks in your trip plan", "The blocks in your wishlist").
  final PlanningGuideText blocksTitle;

  /// The one line on the plan, above Read more.
  final PlanningGuideText note;

  /// What it's for: one or two sentences.
  final PlanningGuideText about;

  /// How to use it well, in order.
  final List<PlanningGuideLine> steps;

  final List<PlanningGuideLine> tips;
  final List<PlanningGuideFaq> faqs;
}

/// Why a new plan started blank (owner 2026-12-10): shown only to a couple
/// for whom "Use template" wears the Plus mark (planning_new_plan_sheet).
/// Notes always start from their template, free; a couple's own category
/// has no template.
final PlanningGuideFaq planningTemplatePlusFaq = (
  question: (l) => l.planning_guidePlusFaqQ,
  answer:
      (l) => l.planning_guidePlusFaqA,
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
final Map<String, PlanningTemplateGuide> planningTemplateGuides = {
  ownPlansGuideKey: PlanningTemplateGuide(
    key: ownPlansGuideKey,
    title: (l) => l.planning_guideOwnPlans_title,
    heading: (l) => l.planning_guideOwnPlans_heading,
    blocksTitle: (l) => l.planning_guideOwnPlans_blocksTitle,
    note:
        (l) => l.planning_guideOwnPlans_note,
    about:
        (l) => l.planning_guideOwnPlans_about,
    steps: [
      (
        text: (l) => l.planning_guideOwnPlans_step1,
        needs: {},
      ),
      (
        text: (l) => l.planning_guideOwnPlans_step2,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideOwnPlans_step3,
        needs: {},
      ),
      (text: (l) => l.planning_guideOwnPlans_step4, needs: {}),
      (
        text:
            (l) => l.planning_guideOwnPlans_step5,
        needs: {},
      ),
    ],
    tips: [
      (
        text: (l) => l.planning_guideOwnPlans_tip1,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideOwnPlans_tip2,
        needs: {},
      ),
    ],
    faqs: [
      (
        question: (l) => l.planning_guideOwnPlans_faq1Q,
        answer:
            (l) => l.planning_guideOwnPlans_faq1A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideOwnPlans_faq2Q,
        answer:
            (l) => l.planning_guideOwnPlans_faq2A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideOwnPlans_faq3Q,
        answer:
            (l) => l.planning_guideOwnPlans_faq3A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideOwnPlans_faq4Q,
        answer:
            (l) => l.planning_guideOwnPlans_faq4A,
        needs: {},
      ),
    ],
  ),
  'date_nights': PlanningTemplateGuide(
    key: 'date_nights',
    title: (l) => l.planning_guideDateNights_title,
    heading: (l) => l.planning_guideDateNights_heading,
    blocksTitle: (l) => l.planning_guideDateNights_blocksTitle,
    note: (l) => l.planning_guideDateNights_note,
    about:
        (l) => l.planning_guideDateNights_about,
    steps: [
      (
        text:
            (l) => l.planning_guideDateNights_step1,
        needs: {},
      ),
      (text: (l) => l.planning_guideDateNights_step2, needs: {}),
      (
        text: (l) => l.planning_guideDateNights_step3,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideDateNights_step4,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideDateNights_step5,
        needs: {},
      ),
    ],
    tips: [
      (
        text:
            (l) => l.planning_guideDateNights_tip1,
        needs: {PlanningGuideFlag.r7},
      ),
      (
        text:
            (l) => l.planning_guideDateNights_tip2,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideDateNights_tip3,
        needs: {},
      ),
    ],
    faqs: [
      (
        question: (l) => l.planning_guideDateNights_faq1Q,
        answer:
            (l) => l.planning_guideDateNights_faq1A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideDateNights_faq2Q,
        answer: (l) => l.planning_guideDateNights_faq2A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideDateNights_faq3Q,
        answer:
            (l) => l.planning_guideDateNights_faq3A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideDateNights_faq4Q,
        answer:
            (l) => l.planning_guideDateNights_faq4A,
        needs: {PlanningGuideFlag.r6, PlanningGuideFlag.r7},
      ),
      (
        question: (l) => l.planning_guideDateNights_faq5Q,
        answer:
            (l) => l.planning_guideDateNights_faq5A,
        needs: {PlanningGuideFlag.r7},
      ),
      (
        question: (l) => l.planning_guideDateNights_faq6Q,
        answer:
            (l) => l.planning_guideDateNights_faq6A,
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'diet': PlanningTemplateGuide(
    key: 'diet',
    title: (l) => l.planning_guideDiet_title,
    heading: (l) => l.planning_guideDiet_heading,
    blocksTitle: (l) => l.planning_guideDiet_blocksTitle,
    note: (l) => l.planning_guideDiet_note,
    about:
        (l) => l.planning_guideDiet_about,
    steps: [
      (
        text:
            (l) => l.planning_guideDiet_step1,
        needs: {},
      ),
      (text: (l) => l.planning_guideDiet_step2, needs: {}),
      (text: (l) => l.planning_guideDiet_step3, needs: {}),
      (
        text: (l) => l.planning_guideDiet_step4,
        needs: {PlanningGuideFlag.r5},
      ),
      (
        text: (l) => l.planning_guideDiet_step5,
        needs: {PlanningGuideFlag.r5},
      ),
    ],
    tips: [
      (
        text:
            (l) => l.planning_guideDiet_tip1,
        needs: {PlanningGuideFlag.r5},
      ),
      (
        text:
            (l) => l.planning_guideDiet_tip2,
        needs: {PlanningGuideFlag.r5},
      ),
    ],
    faqs: [
      (
        question: (l) => l.planning_guideDiet_faq1Q,
        answer: (l) => l.planning_guideDiet_faq1A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideDiet_faq2Q,
        answer:
            (l) => l.planning_guideDiet_faq2A,
        needs: {PlanningGuideFlag.r5},
      ),
      (
        question: (l) => l.planning_guideDiet_faq3Q,
        answer:
            (l) => l.planning_guideDiet_faq3A,
        needs: {PlanningGuideFlag.r5},
      ),
      (
        question: (l) => l.planning_guideDiet_faq4Q,
        answer: (l) => l.planning_guideDiet_faq4A,
        needs: {PlanningGuideFlag.r5},
      ),
      (
        question: (l) => l.planning_guideDiet_faq5Q,
        answer: (l) => l.planning_guideDiet_faq5A,
        needs: {PlanningGuideFlag.r5},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'events': PlanningTemplateGuide(
    key: 'events',
    title: (l) => l.planning_guideEvents_title,
    heading: (l) => l.planning_guideEvents_heading,
    blocksTitle: (l) => l.planning_guideEvents_blocksTitle,
    note:
        (l) => l.planning_guideEvents_note,
    about:
        (l) => l.planning_guideEvents_about,
    steps: [
      (
        text:
            (l) => l.planning_guideEvents_step1,
        needs: {},
      ),
      (text: (l) => l.planning_guideEvents_step2, needs: {}),
      (
        text:
            (l) => l.planning_guideEvents_step3,
        needs: {},
      ),
      (
        text: (l) => l.planning_guideEvents_step4,
        needs: {},
      ),
      (text: (l) => l.planning_guideEvents_step5, needs: {}),
    ],
    tips: [
      (
        text:
            (l) => l.planning_guideEvents_tip1,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideEvents_tip2,
        needs: {PlanningGuideFlag.r6},
      ),
      (
        text:
            (l) => l.planning_guideEvents_tip3,
        needs: {},
      ),
    ],
    faqs: [
      (
        question: (l) => l.planning_guideEvents_faq1Q,
        answer:
            (l) => l.planning_guideEvents_faq1A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideEvents_faq2Q,
        answer:
            (l) => l.planning_guideEvents_faq2A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideEvents_faq3Q,
        answer:
            (l) => l.planning_guideEvents_faq3A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideEvents_faq4Q,
        answer: (l) => l.planning_guideEvents_faq4A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideEvents_faq5Q,
        answer: (l) => l.planning_guideEvents_faq5A,
        needs: {PlanningGuideFlag.r6},
      ),
      (
        question: (l) => l.planning_guideEvents_faq6Q,
        answer:
            (l) => l.planning_guideEvents_faq6A,
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  // Baby and Family (owner 2026-12-11): gallery ideas, so a couple adds them
  // from the category gallery; both start with a Contacts block.
  'baby': PlanningTemplateGuide(
    key: 'baby',
    title: (l) => l.planning_guideBaby_title,
    heading: (l) => l.planning_guideBaby_heading,
    blocksTitle: (l) => l.planning_guideBaby_blocksTitle,
    note:
        (l) => l.planning_guideBaby_note,
    about:
        (l) => l.planning_guideBaby_about,
    steps: [
      (
        text:
            (l) => l.planning_guideBaby_step1,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideBaby_step2,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideBaby_step3,
        needs: {},
      ),
      (
        text: (l) => l.planning_guideBaby_step4,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideBaby_step5,
        needs: {PlanningGuideFlag.r6},
      ),
    ],
    tips: [
      (
        text:
            (l) => l.planning_guideBaby_tip1,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideBaby_tip2,
        needs: {},
      ),
    ],
    faqs: [
      (
        question: (l) => l.planning_guideBaby_faq1Q,
        answer:
            (l) => l.planning_guideBaby_faq1A,
        needs: {PlanningGuideFlag.r6},
      ),
      (
        question: (l) => l.planning_guideBaby_faq2Q,
        answer:
            (l) => l.planning_guideBaby_faq2A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideBaby_faq3Q,
        answer:
            (l) => l.planning_guideBaby_faq3A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideBaby_faq4Q,
        answer: (l) => l.planning_guideBaby_faq4A,
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'family': PlanningTemplateGuide(
    key: 'family',
    title: (l) => l.planning_guideFamily_title,
    heading: (l) => l.planning_guideFamily_heading,
    blocksTitle: (l) => l.planning_guideFamily_blocksTitle,
    note:
        (l) => l.planning_guideFamily_note,
    about:
        (l) => l.planning_guideFamily_about,
    steps: [
      (
        text: (l) => l.planning_guideFamily_step1,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideFamily_step2,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideFamily_step3,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideFamily_step4,
        needs: {},
      ),
    ],
    tips: [
      (
        text:
            (l) => l.planning_guideFamily_tip1,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideFamily_tip2,
        needs: {PlanningGuideFlag.r1},
      ),
    ],
    faqs: [
      (
        question: (l) => l.planning_guideFamily_faq1Q,
        answer:
            (l) => l.planning_guideFamily_faq1A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideFamily_faq2Q,
        answer:
            (l) => l.planning_guideFamily_faq2A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideFamily_faq3Q,
        answer:
            (l) => l.planning_guideFamily_faq3A,
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'everyday': PlanningTemplateGuide(
    key: 'everyday',
    title: (l) => l.planning_guideEveryday_title,
    heading: (l) => l.planning_guideEveryday_heading,
    blocksTitle: (l) => l.planning_guideEveryday_blocksTitle,
    note: (l) => l.planning_guideEveryday_note,
    about:
        (l) => l.planning_guideEveryday_about,
    steps: [
      (text: (l) => l.planning_guideEveryday_step1, needs: {}),
      (text: (l) => l.planning_guideEveryday_step2, needs: {}),
      (text: (l) => l.planning_guideEveryday_step3, needs: {}),
      (
        text:
            (l) => l.planning_guideEveryday_step4,
        needs: {},
      ),
    ],
    tips: [
      (
        text: (l) => l.planning_guideEveryday_tip1,
        needs: {},
      ),
    ],
    faqs: [
      (
        question: (l) => l.planning_guideEveryday_faq1Q,
        answer:
            (l) => l.planning_guideEveryday_faq1A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideEveryday_faq2Q,
        answer:
            (l) => l.planning_guideEveryday_faq2A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideEveryday_faq3Q,
        answer:
            (l) => l.planning_guideEveryday_faq3A,
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'goals': PlanningTemplateGuide(
    key: 'goals',
    title: (l) => l.planning_guideGoals_title,
    heading: (l) => l.planning_guideGoals_heading,
    blocksTitle: (l) => l.planning_guideGoals_blocksTitle,
    note:
        (l) => l.planning_guideGoals_note,
    about:
        (l) => l.planning_guideGoals_about,
    steps: [
      (
        text:
            (l) => l.planning_guideGoals_step1,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideGoals_step2,
        needs: {},
      ),
      (
        text: (l) => l.planning_guideGoals_step3,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideGoals_step4,
        needs: {},
      ),
      (
        text: (l) => l.planning_guideGoals_step5,
        needs: {},
      ),
    ],
    tips: [
      (
        text:
            (l) => l.planning_guideGoals_tip1,
        needs: {PlanningGuideFlag.r5},
      ),
      (
        text: (l) => l.planning_guideGoals_tip2,
        needs: {PlanningGuideFlag.r5},
      ),
      (
        text: (l) => l.planning_guideGoals_tip3,
        needs: {},
      ),
    ],
    faqs: [
      (
        question: (l) => l.planning_guideGoals_faq1Q,
        answer:
            (l) => l.planning_guideGoals_faq1A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideGoals_faq2Q,
        answer:
            (l) => l.planning_guideGoals_faq2A,
        needs: {PlanningGuideFlag.r5},
      ),
      (
        question: (l) => l.planning_guideGoals_faq3Q,
        answer:
            (l) => l.planning_guideGoals_faq3A,
        needs: {PlanningGuideFlag.r5},
      ),
      (
        question: (l) => l.planning_guideGoals_faq4Q,
        answer:
            (l) => l.planning_guideGoals_faq4A,
        needs: {PlanningGuideFlag.r5},
      ),
      (
        question: (l) => l.planning_guideGoals_faq5Q,
        answer:
            (l) => l.planning_guideGoals_faq5A,
        needs: {PlanningGuideFlag.r5},
      ),
      (
        question: (l) => l.planning_guideGoals_faq6Q,
        answer: (l) => l.planning_guideGoals_faq6A,
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'groceries': PlanningTemplateGuide(
    key: 'groceries',
    title: (l) => l.planning_guideGroceries_title,
    heading: (l) => l.planning_guideGroceries_heading,
    blocksTitle: (l) => l.planning_guideGroceries_blocksTitle,
    note: (l) => l.planning_guideGroceries_note,
    about: (l) => l.planning_guideGroceries_about,
    steps: [
      (
        text:
            (l) => l.planning_guideGroceries_step1,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideGroceries_step2,
        needs: {PlanningGuideFlag.r3},
      ),
      (
        text:
            (l) => l.planning_guideGroceries_step3,
        needs: {PlanningGuideFlag.r1, PlanningGuideFlag.r3},
      ),
      (
        text:
            (l) => l.planning_guideGroceries_step4,
        needs: {PlanningGuideFlag.r3},
      ),
      (
        text: (l) => l.planning_guideGroceries_step5,
        needs: {PlanningGuideFlag.r3},
      ),
    ],
    tips: [
      (
        text:
            (l) => l.planning_guideGroceries_tip1,
        needs: {PlanningGuideFlag.r3},
      ),
      (
        text:
            (l) => l.planning_guideGroceries_tip2,
        needs: {PlanningGuideFlag.r3},
      ),
    ],
    faqs: [
      (
        question: (l) => l.planning_guideGroceries_faq1Q,
        answer:
            (l) => l.planning_guideGroceries_faq1A,
        needs: {PlanningGuideFlag.r3},
      ),
      (
        question: (l) => l.planning_guideGroceries_faq2Q,
        answer: (l) => l.planning_guideGroceries_faq2A,
        needs: {PlanningGuideFlag.r3},
      ),
      (
        question: (l) => l.planning_guideGroceries_faq3Q,
        answer:
            (l) => l.planning_guideGroceries_faq3A,
        needs: {PlanningGuideFlag.r3},
      ),
      (
        question: (l) => l.planning_guideGroceries_faq4Q,
        answer:
            (l) => l.planning_guideGroceries_faq4A,
        needs: {PlanningGuideFlag.r3},
      ),
      (
        question: (l) => l.planning_guideGroceries_faq5Q,
        answer:
            (l) => l.planning_guideGroceries_faq5A,
        needs: {PlanningGuideFlag.r1, PlanningGuideFlag.r3},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'home_bills': PlanningTemplateGuide(
    key: 'home_bills',
    title: (l) => l.planning_guideHomeBills_title,
    heading: (l) => l.planning_guideHomeBills_heading,
    blocksTitle: (l) => l.planning_guideHomeBills_blocksTitle,
    note: (l) => l.planning_guideHomeBills_note,
    about:
        (l) => l.planning_guideHomeBills_about,
    steps: [
      (
        text:
            (l) => l.planning_guideHomeBills_step1,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideHomeBills_step2,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideHomeBills_step3,
        needs: {},
      ),
      (text: (l) => l.planning_guideHomeBills_step4, needs: {}),
      (text: (l) => l.planning_guideHomeBills_step5, needs: {}),
    ],
    tips: [
      (
        text:
            (l) => l.planning_guideHomeBills_tip1,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideHomeBills_tip2,
        needs: {},
      ),
      (
        text: (l) => l.planning_guideHomeBills_tip3,
        needs: {PlanningGuideFlag.r6},
      ),
    ],
    faqs: [
      (
        question: (l) => l.planning_guideHomeBills_faq1Q,
        answer:
            (l) => l.planning_guideHomeBills_faq1A,
        needs: {PlanningGuideFlag.r6},
      ),
      (
        question: (l) => l.planning_guideHomeBills_faq2Q,
        answer: (l) => l.planning_guideHomeBills_faq2A,
        needs: {PlanningGuideFlag.r6, PlanningGuideFlag.billsV2},
      ),
      (
        question: (l) => l.planning_guideHomeBills_faq3Q,
        answer: (l) => l.planning_guideHomeBills_faq3A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideHomeBills_faq4Q,
        answer: (l) => l.planning_guideHomeBills_faq4A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideHomeBills_faq5Q,
        answer:
            (l) => l.planning_guideHomeBills_faq5A,
        needs: {PlanningGuideFlag.r6, PlanningGuideFlag.billsV2},
      ),
      (
        question: (l) => l.planning_guideHomeBills_faq6Q,
        answer:
            (l) => l.planning_guideHomeBills_faq6A,
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'notes': PlanningTemplateGuide(
    key: 'notes',
    title: (l) => l.planning_guideNotes_title,
    heading: (l) => l.planning_guideNotes_heading,
    blocksTitle: (l) => l.planning_guideNotes_blocksTitle,
    note: (l) => l.planning_guideNotes_note,
    about:
        (l) => l.planning_guideNotes_about,
    steps: [
      (text: (l) => l.planning_guideNotes_step1, needs: {}),
      (text: (l) => l.planning_guideNotes_step2, needs: {}),
      (text: (l) => l.planning_guideNotes_step3, needs: {}),
      (
        text:
            (l) => l.planning_guideNotes_step4,
        needs: {},
      ),
    ],
    tips: [
      (
        text:
            (l) => l.planning_guideNotes_tip1,
        needs: {},
      ),
      (text: (l) => l.planning_guideNotes_tip2, needs: {}),
    ],
    faqs: [
      (
        question: (l) => l.planning_guideNotes_faq1Q,
        answer:
            (l) => l.planning_guideNotes_faq1A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideNotes_faq2Q,
        answer: (l) => l.planning_guideNotes_faq2A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideNotes_faq3Q,
        answer: (l) => l.planning_guideNotes_faq3A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideNotes_faq4Q,
        answer: (l) => l.planning_guideNotes_faq4A,
        needs: {},
      ),
    ],
  ),
  'todos': PlanningTemplateGuide(
    key: 'todos',
    title: (l) => l.planning_guideTodos_title,
    heading: (l) => l.planning_guideTodos_heading,
    blocksTitle: (l) => l.planning_guideTodos_blocksTitle,
    note: (l) => l.planning_guideTodos_note,
    about:
        (l) => l.planning_guideTodos_about,
    steps: [
      (
        text:
            (l) => l.planning_guideTodos_step1,
        needs: {},
      ),
      (
        text: (l) => l.planning_guideTodos_step2,
        needs: {},
      ),
      (
        text: (l) => l.planning_guideTodos_step3,
        needs: {PlanningGuideFlag.r1},
      ),
      (
        text: (l) => l.planning_guideTodos_step4,
        needs: {},
      ),
      (
        text: (l) => l.planning_guideTodos_step5,
        needs: {},
      ),
    ],
    tips: [
      (
        text:
            (l) => l.planning_guideTodos_tip1,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideTodos_tip2,
        needs: {},
      ),
    ],
    faqs: [
      (
        question: (l) => l.planning_guideTodos_faq1Q,
        answer:
            (l) => l.planning_guideTodos_faq1A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideTodos_faq2Q,
        answer: (l) => l.planning_guideTodos_faq2A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideTodos_faq3Q,
        answer:
            (l) => l.planning_guideTodos_faq3A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideTodos_faq4Q,
        answer:
            (l) => l.planning_guideTodos_faq4A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideTodos_faq5Q,
        answer:
            (l) => l.planning_guideTodos_faq5A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideTodos_faq6Q,
        answer:
            (l) => l.planning_guideTodos_faq6A,
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'trips': PlanningTemplateGuide(
    key: 'trips',
    title: (l) => l.planning_guideTrips_title,
    heading: (l) => l.planning_guideTrips_heading,
    blocksTitle: (l) => l.planning_guideTrips_blocksTitle,
    note: (l) => l.planning_guideTrips_note,
    about:
        (l) => l.planning_guideTrips_about,
    steps: [
      (
        text:
            (l) => l.planning_guideTrips_step1,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideTrips_step2,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideTrips_step3,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideTrips_step4,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideTrips_step5,
        needs: {},
      ),
    ],
    tips: [
      (
        text:
            (l) => l.planning_guideTrips_tip1,
        needs: {PlanningGuideFlag.r7},
      ),
      (
        text: (l) => l.planning_guideTrips_tip2,
        needs: {PlanningGuideFlag.r7},
      ),
      (
        text:
            (l) => l.planning_guideTrips_tip3,
        needs: {},
      ),
    ],
    faqs: [
      (
        question: (l) => l.planning_guideTrips_faq1Q,
        answer:
            (l) => l.planning_guideTrips_faq1A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideTrips_faq2Q,
        answer:
            (l) => l.planning_guideTrips_faq2A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideTrips_faq3Q,
        answer:
            (l) => l.planning_guideTrips_faq3A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideTrips_faq4Q,
        answer:
            (l) => l.planning_guideTrips_faq4A,
        needs: {PlanningGuideFlag.r7},
      ),
      (
        question: (l) => l.planning_guideTrips_faq5Q,
        answer:
            (l) => l.planning_guideTrips_faq5A,
        needs: {},
      ),
      (
        question: (l) => l.planning_guideTrips_faq6Q,
        answer: (l) => l.planning_guideTrips_faq6A,
        needs: {},
      ),
      planningTemplatePlusFaq,
    ],
  ),
  'wishlist': PlanningTemplateGuide(
    key: 'wishlist',
    title: (l) => l.planning_guideWishlist_title,
    heading: (l) => l.planning_guideWishlist_heading,
    blocksTitle: (l) => l.planning_guideWishlist_blocksTitle,
    note: (l) => l.planning_guideWishlist_note,
    about:
        (l) => l.planning_guideWishlist_about,
    steps: [
      (
        text: (l) => l.planning_guideWishlist_step1,
        needs: {},
      ),
      (
        text:
            (l) => l.planning_guideWishlist_step2,
        needs: {PlanningGuideFlag.r2},
      ),
      (
        text:
            (l) => l.planning_guideWishlist_step3,
        needs: {PlanningGuideFlag.r2},
      ),
      (
        text:
            (l) => l.planning_guideWishlist_step4,
        needs: {PlanningGuideFlag.r2},
      ),
      (
        text: (l) => l.planning_guideWishlist_step5,
        needs: {PlanningGuideFlag.r2},
      ),
    ],
    tips: [
      (
        text: (l) => l.planning_guideWishlist_tip1,
        needs: {PlanningGuideFlag.r2},
      ),
      (
        text:
            (l) => l.planning_guideWishlist_tip2,
        needs: {PlanningGuideFlag.r2},
      ),
    ],
    faqs: [
      (
        question: (l) => l.planning_guideWishlist_faq1Q,
        answer: (l) => l.planning_guideWishlist_faq1A,
        needs: {PlanningGuideFlag.r2},
      ),
      (
        question: (l) => l.planning_guideWishlist_faq2Q,
        answer:
            (l) => l.planning_guideWishlist_faq2A,
        needs: {PlanningGuideFlag.r2},
      ),
      (
        question: (l) => l.planning_guideWishlist_faq3Q,
        answer:
            (l) => l.planning_guideWishlist_faq3A,
        needs: {PlanningGuideFlag.r2},
      ),
      (
        question: (l) => l.planning_guideWishlist_faq4Q,
        answer: (l) => l.planning_guideWishlist_faq4A,
        needs: {PlanningGuideFlag.r2},
      ),
      (
        question: (l) => l.planning_guideWishlist_faq5Q,
        answer:
            (l) => l.planning_guideWishlist_faq5A,
        needs: {PlanningGuideFlag.r2},
      ),
      (
        question: (l) => l.planning_guideWishlist_faq6Q,
        answer:
            (l) => l.planning_guideWishlist_faq6A,
        needs: {PlanningGuideFlag.r2},
      ),
      planningTemplatePlusFaq,
    ],
  ),
};
