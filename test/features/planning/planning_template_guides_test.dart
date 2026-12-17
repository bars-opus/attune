// The Planning template guides (owner 2026-12-10): one per template, held to
// the plain-language rules, and a line about a switched-off feature never
// shows.
import 'package:attune/features/planning/domain/planning_template_guides.dart';
import 'package:attune/features/planning/presentation/widgets/planning_template_guide_module.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every starter category's seed key (planning_categories.seed_key), plus
/// the gallery ideas that have a guide (Baby, Family: owner 2026-12-11).
const _templates = [
  'baby',
  'family',
  'date_nights',
  'diet',
  'events',
  'everyday',
  'goals',
  'groceries',
  'home_bills',
  'notes',
  'todos',
  'trips',
  'wishlist',
];

final AppLocalizations _l = AppLocalizationsEn();

int _words(String s) => s.trim().split(RegExp(r'\s+')).length;

Iterable<String> _allText(PlanningTemplateGuide g) => [
  g.title(_l),
  g.heading(_l),
  g.blocksTitle(_l),
  g.note(_l),
  g.about(_l),
  for (final l in g.steps) l.text(_l),
  for (final l in g.tips) l.text(_l),
  for (final f in g.faqs) ...[f.question(_l), f.answer(_l)],
];

void main() {
  test('every template has its own guide; others get the general one', () {
    for (final key in _templates) {
      expect(planningTemplateGuides[key]?.key, key, reason: key);
    }
    expect(planningTemplateGuide(null).key, ownPlansGuideKey);
    expect(planningTemplateGuide('not_a_template').key, ownPlansGuideKey);
  });

  test(
    'the plain-language shape: a short note, 3 to 6 FAQs, up to 5 steps',
    () {
      for (final g in planningTemplateGuides.values) {
        // Fluid, but still a short line on the plan (owner 2026-12-10).
        expect(_words(g.note(_l)), lessThanOrEqualTo(25), reason: '${g.key} note');
        expect(g.heading(_l), startsWith('How '), reason: '${g.key} heading');
        expect(g.heading(_l), isNot(contains('this plan')), reason: g.key);
      }
      for (final key in _templates) {
        final g = planningTemplateGuides[key]!;
        expect(g.steps.length, inInclusiveRange(3, 5), reason: '$key steps');
        // The Plus question shows only to a couple without Plus.
        final faqs = g.faqs.where((f) => f != planningTemplatePlusFaq);
        expect(faqs.length, inInclusiveRange(3, 6), reason: '$key faqs');
        expect(
          g.faqs.contains(planningTemplatePlusFaq),
          key != 'notes',
          reason: '$key: the Plus question, all but Notes',
        );
        expect(g.tips.length, lessThanOrEqualTo(3), reason: '$key tips');
      }
    },
  );

  test('to the couple as "you" and "your partner", never "both of you"', () {
    for (final g in planningTemplateGuides.values) {
      for (final s in _allText(g)) {
        expect(s.toLowerCase(), isNot(contains('both of you')), reason: s);
        expect(s.trim(), isNotEmpty, reason: g.key);
      }
    }
  });

  // Contacts phase 4: the templates that start with a Contacts block say
  // so, by the block's name, in a line that needs no switch.
  test('every template with a Contacts block names it', () {
    const blocks = {
      'baby': 'Midwife & hospital',
      'family': 'Who to call',
      'events': 'Suppliers',
      'trips': 'Trip contacts',
      'home_bills': 'Useful numbers',
    };
    for (final MapEntry(key: key, value: title) in blocks.entries) {
      final g = planningTemplateGuides[key]!;
      final lines = [
        for (final l in [...g.steps, ...g.tips])
          if (l.needs.isEmpty) l.text(_l),
        for (final f in g.faqs)
          if (f.needs.isEmpty) f.answer(_l),
      ];
      expect(lines.where((l) => l.contains(title)), hasLength(1), reason: key);
    }
  });

  testWidgets('a line needing a switch that is off is left out', (t) async {
    final g = PlanningTemplateGuide(
      key: 'k',
      title: (l) => 'Guide',
      heading: (l) => 'How a guide works',
      blocksTitle: (l) => 'The blocks in your guide',
      note: (l) => 'A note.',
      about: (l) => 'About.',
      steps: [
        (text: (l) => 'Always.', needs: <PlanningGuideFlag>{}),
        (text: (l) => 'Needs R7.', needs: {PlanningGuideFlag.r7}),
      ],
      tips: [
        (text: (l) => 'Tip with R2.', needs: {PlanningGuideFlag.r2}),
      ],
      faqs: [
        (
          question: (l) => 'Q1?',
          answer: (l) => 'A1.',
          needs: <PlanningGuideFlag>{},
        ),
        (
          question: (l) => 'Q2?',
          answer: (l) => 'A2.',
          needs: {PlanningGuideFlag.r7},
        ),
      ],
    );
    late BuildContext context;
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    List<String> contents(PlanningTemplateGuideModule m) => [
      for (final s in m.getSections(context))
        for (final c in s.contents) c.content,
    ];

    final on = PlanningTemplateGuideModule(guide: g, blockNotes: []);
    expect(contents(on), containsAll(['Always.', 'Needs R7.', 'Tip with R2.']));
    expect(on.getFAQs(context).map((f) => f.question), ['Q1?', 'Q2?']);

    final off = PlanningTemplateGuideModule(
      guide: g,
      blockNotes: [],
      off: {PlanningGuideFlag.r7, PlanningGuideFlag.r2},
    );
    expect(contents(off), contains('Always.'));
    expect(contents(off), isNot(contains('Needs R7.')));
    expect(
      off.getSections(context).map((s) => s.title),
      isNot(contains('Tips')),
    );
    expect(off.getFAQs(context).map((f) => f.question), ['Q1?']);
  });
}
