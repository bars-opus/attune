// A template's guide as a manual topic (owner 2026-12-10), so Read more
// opens it in the manual's own sheet: a Guide tab and a FAQs tab, no second
// kind of guide screen. Not registered in the manual's list: it belongs to
// the plan it was opened from, whose blocks it describes.
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart';
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../domain/planning_feature_notes.dart';
import '../../domain/planning_template_guides.dart';

class PlanningTemplateGuideModule implements DocumentationModule {
  const PlanningTemplateGuideModule({
    required this.guide,
    required this.blockNotes,
    this.off = const {},
  });

  final PlanningTemplateGuide guide;

  /// What each kind of block in the plan does, switched-off ones left out.
  final List<PlanningFeatureNote> blockNotes;

  /// The switches that are off: lines needing them are left out.
  final Set<PlanningGuideFlag> off;

  bool _shown(Set<PlanningGuideFlag> needs) => !needs.any(off.contains);

  List<PlanningGuideLine> get _steps => [
    for (final l in guide.steps)
      if (_shown(l.needs)) l,
  ];

  List<PlanningGuideLine> get _tips => [
    for (final l in guide.tips)
      if (_shown(l.needs)) l,
  ];

  @override
  String get id => 'planningGuide.${guide.key}';

  @override
  IconData get icon => Icons.event_note_outlined;

  @override
  int get order => 0;

  @override
  String getTitle(BuildContext context) =>
      guide.title(AppLocalizations.of(context)!);

  @override
  String getSubtitle(BuildContext context) =>
      guide.note(AppLocalizations.of(context)!);

  @override
  List<ManualSection> getSections(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return [
    ManualSection(
      id: '$id.about',
      // The guide's name heads it: the sheet shows no title of its own.
      title: guide.title(l),
      subtitle: l.planning_guideSectionAbout,
      icon: Icons.lightbulb_outline_rounded,
      contents: [
        ManualContent(id: '$id.about.text', title: '', content: guide.about(l)),
      ],
    ),
    if (_steps.isNotEmpty)
      ManualSection(
        id: '$id.steps',
        title: l.planning_guideSectionSteps,
        icon: Icons.format_list_numbered_rounded,
        order: 1,
        contents: [
          for (final (i, step) in _steps.indexed)
            ManualContent(
              id: '$id.steps.$i',
              title: '',
              content: step.text(l),
              numberPrefix: '${i + 1}',
              order: i,
            ),
        ],
      ),
    if (blockNotes.isNotEmpty)
      ManualSection(
        id: '$id.blocks',
        title: guide.blocksTitle(l),
        icon: Icons.widgets_outlined,
        order: 2,
        contents: [
          for (final (i, n) in blockNotes.indexed)
            ManualContent(
              id: '$id.blocks.${n.feature.name}',
              title: n.title,
              content: n.body,
              order: i,
            ),
        ],
      ),
    if (_tips.isNotEmpty)
      ManualSection(
        id: '$id.tips',
        title: l.planning_guideSectionTips,
        icon: Icons.tips_and_updates_outlined,
        order: 3,
        contents: [
          for (final (i, tip) in _tips.indexed)
            ManualContent(
              id: '$id.tips.$i',
              title: '',
              content: tip.text(l),
              type: ManualContentType.tip,
              order: i,
            ),
        ],
      ),
    ];
  }

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return [
      for (final (i, f)
          in [
            for (final f in guide.faqs)
              if (_shown(f.needs)) f,
          ].indexed)
        FAQModel(
          id: '$id.faq.$i',
          question: f.question(l),
          answer: f.answer(l),
          order: i,
        ),
    ];
  }
}
