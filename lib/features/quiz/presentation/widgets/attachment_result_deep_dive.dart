// lib/features/quiz/presentation/widgets/attachment_result_deep_dive.dart
//
// Owner 2026-12-17: the attachment result opens a deep dive into THAT
// result, in three tabs: Deep dive, Scenarios, FAQs. The text is the
// owner-approved docs/superpowers/specs/2026-12-17-attachment-result-deep-dive-copy.md;
// every factual line traces to
// docs/superpowers/research/2026-12-17-attachment-education/sources.md
// (section numbers in the comments). "For example" lines are illustrative,
// not sourced. Built from blocks: each style has its own text; a lean result
// shows its nearest style's, its own scale line (from the scoring
// thresholds, so never "low on both" for a lean) and a "Your lean" part.
// Pairings describe patterns, never what a partner does wrong. Clinician
// review before launch.
import 'package:attune/app/documentations/user_manual/widgets/faq_widget.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/line_with_read_more.dart';

/// A titled paragraph of the Deep dive tab, or a pairing in Scenarios.
class DeepDiveBlock {
  const DeepDiveBlock(this.heading, this.text, {this.example});
  final String heading;
  final String text;

  /// An illustrative "For example" line under it, not a sourced fact.
  final String? example;
}

/// Everything the sheet shows for one result.
class AttachmentResultDeepDive {
  const AttachmentResultDeepDive({
    required this.deepDive,
    required this.everyday,
    required this.pairings,
    required this.faqs,
    this.everydayIntro,
  });
  final List<DeepDiveBlock> deepDive;

  /// "In everyday moments": each one an example.
  final List<String> everyday;

  /// Shown over the everyday moments ("Between all four styles" only).
  final String? everydayIntro;
  final List<DeepDiveBlock> pairings;
  final List<FAQModel> faqs;
}

// ── Shared lines ────────────────────────────────────────────────────────

// [5.1, 5.2, 5.4, 8.1, 8.2]
DeepDiveBlock _snapshot(AppLocalizations loc) => DeepDiveBlock(
  loc.quiz_deepDive_snapshot_block1_heading,
  loc.quiz_deepDive_snapshot_block1_text,
);

// [8.3] The link "help is here" sits under the list (FAQ answers are text).
FAQModel _controlFaq(AppLocalizations loc) => FAQModel(
  id: 'attach_result_faq_control',
  question: loc.quiz_deepDive_controlFaq_faq1_question,
  answer:
      loc.quiz_deepDive_controlFaq_faq1_answer,
  order: 99,
);

FAQModel _faq(String id, String q, String a, int order) =>
    FAQModel(id: 'attach_result_faq_$id', question: q, answer: a, order: order);

// ── The four styles ─────────────────────────────────────────────────────

class _Style {
  const _Style({
    required this.meaning,
    required this.deepDive,
    required this.everyday,
    required this.pairings,
    required this.faqs,
  });

  /// "What your result means" for the pure style.
  final String meaning;

  /// The Deep dive after "What your result means".
  final List<DeepDiveBlock> deepDive;
  final List<String> everyday;
  final List<DeepDiveBlock> pairings;
  final List<FAQModel> faqs;
}

_Style _secure(AppLocalizations loc) => _Style(
  // [2.3, 3, 4.1]
  meaning:
      loc.quiz_deepDive_secure_meaning,
  deepDive: [
    // [4.1]
    DeepDiveBlock(
      loc.quiz_deepDive_secure_block1_heading,
      loc.quiz_deepDive_secure_block1_text,
    ),
    DeepDiveBlock(
      loc.quiz_deepDive_secure_block2_heading,
      loc.quiz_deepDive_secure_block2_text,
    ),
    // [4.6, 6.2]
    DeepDiveBlock(
      loc.quiz_deepDive_secure_block3_heading,
      loc.quiz_deepDive_secure_block3_text,
    ),
  ],
  everyday: [
    loc.quiz_deepDive_secure_everyday1,
    loc.quiz_deepDive_secure_everyday2,
    loc.quiz_deepDive_secure_everyday3,
  ],
  pairings: [
    // [6.1]
    DeepDiveBlock(
      loc.quiz_deepDive_secure_pairing1_heading,
      loc.quiz_deepDive_secure_pairing1_text,
      example:
          loc.quiz_deepDive_secure_pairing1_example,
    ),
    // [6.2]
    DeepDiveBlock(
      loc.quiz_deepDive_secure_pairing2_heading,
      loc.quiz_deepDive_secure_pairing2_text,
      example:
          loc.quiz_deepDive_secure_pairing2_example,
    ),
    DeepDiveBlock(
      loc.quiz_deepDive_secure_pairing3_heading,
      loc.quiz_deepDive_secure_pairing3_text,
      example:
          loc.quiz_deepDive_secure_pairing3_example,
    ),
    // [4.4, 5.4]
    DeepDiveBlock(
      loc.quiz_deepDive_secure_pairing4_heading,
      loc.quiz_deepDive_secure_pairing4_text,
    ),
  ],
  faqs: [
    // [4.1]
    _faq(
      'secure_right',
      loc.quiz_deepDive_secure_faq1_question,
      loc.quiz_deepDive_secure_faq1_answer,
      1,
    ),
    // [5.1, 5.2]
    _faq(
      'secure_stop',
      loc.quiz_deepDive_secure_faq2_question,
      loc.quiz_deepDive_secure_faq2_answer,
      2,
    ),
    // [5.4, 6.2]
    _faq(
      'secure_help',
      loc.quiz_deepDive_secure_faq3_question,
      loc.quiz_deepDive_secure_faq3_answer,
      3,
    ),
  ],
);

_Style _anxious(AppLocalizations loc) => _Style(
  // [2.3, 3, 4.2]
  meaning:
      loc.quiz_deepDive_anxious_meaning,
  deepDive: [
    // [4.2]
    DeepDiveBlock(
      loc.quiz_deepDive_secure_block1_heading,
      loc.quiz_deepDive_anxious_block1_text,
    ),
    // [4.2, 6.2]
    DeepDiveBlock(
      loc.quiz_deepDive_anxious_block2_heading,
      loc.quiz_deepDive_anxious_block2_text,
    ),
    // [5.2, 5.4]
    DeepDiveBlock(
      loc.quiz_deepDive_anxious_block3_heading,
      loc.quiz_deepDive_anxious_block3_text,
    ),
  ],
  everyday: [
    loc.quiz_deepDive_anxious_everyday1,
    loc.quiz_deepDive_anxious_everyday2,
    loc.quiz_deepDive_anxious_everyday3,
  ],
  pairings: [
    // [6.2]
    DeepDiveBlock(
      loc.quiz_deepDive_anxious_pairing1_heading,
      loc.quiz_deepDive_anxious_pairing1_text,
      example:
          loc.quiz_deepDive_anxious_pairing1_example,
    ),
    // [6.3, 6.6]
    DeepDiveBlock(
      loc.quiz_deepDive_secure_pairing3_heading,
      loc.quiz_deepDive_anxious_pairing2_text,
      example:
          loc.quiz_deepDive_anxious_pairing2_example,
    ),
    // [6.4]
    DeepDiveBlock(
      loc.quiz_deepDive_anxious_pairing3_heading,
      loc.quiz_deepDive_anxious_pairing3_text,
    ),
    // [4.4]
    DeepDiveBlock(
      loc.quiz_deepDive_secure_pairing4_heading,
      loc.quiz_deepDive_anxious_pairing4_text,
    ),
  ],
  faqs: [
    // [4.2, 6.2]
    _faq(
      'anxious_needy',
      loc.quiz_deepDive_anxious_faq1_question,
      loc.quiz_deepDive_anxious_faq1_answer,
      1,
    ),
    // [4.2]
    _faq(
      'anxious_small',
      loc.quiz_deepDive_anxious_faq2_question,
      loc.quiz_deepDive_anxious_faq2_answer,
      2,
    ),
    // [5.1, 5.2, 5.4]
    _faq(
      'anxious_always',
      loc.quiz_deepDive_anxious_faq3_question,
      loc.quiz_deepDive_anxious_faq3_answer,
      3,
    ),
  ],
);

_Style _avoidant(AppLocalizations loc) => _Style(
  // [2.3, 3, 4.3]
  meaning:
      loc.quiz_deepDive_avoidant_meaning,
  deepDive: [
    // [4.3]
    DeepDiveBlock(
      loc.quiz_deepDive_secure_block1_heading,
      loc.quiz_deepDive_avoidant_block1_text,
    ),
    // [4.3, 6.2]
    DeepDiveBlock(
      loc.quiz_deepDive_anxious_block2_heading,
      loc.quiz_deepDive_avoidant_block2_text,
    ),
    // [5.2, 5.4]
    DeepDiveBlock(
      loc.quiz_deepDive_avoidant_block3_heading,
      loc.quiz_deepDive_avoidant_block3_text,
    ),
  ],
  everyday: [
    loc.quiz_deepDive_avoidant_everyday1,
    loc.quiz_deepDive_avoidant_everyday2,
    loc.quiz_deepDive_avoidant_everyday3,
  ],
  pairings: [
    // [6.2]
    DeepDiveBlock(
      loc.quiz_deepDive_anxious_pairing1_heading,
      loc.quiz_deepDive_avoidant_pairing1_text,
      example:
          loc.quiz_deepDive_avoidant_pairing1_example,
    ),
    // [6.3, 6.6]
    DeepDiveBlock(
      loc.quiz_deepDive_secure_pairing2_heading,
      loc.quiz_deepDive_avoidant_pairing2_text,
      example:
          loc.quiz_deepDive_avoidant_pairing2_example,
    ),
    // [6.5]
    DeepDiveBlock(
      loc.quiz_deepDive_avoidant_pairing3_heading,
      loc.quiz_deepDive_avoidant_pairing3_text,
    ),
    // [4.4]
    DeepDiveBlock(
      loc.quiz_deepDive_secure_pairing4_heading,
      loc.quiz_deepDive_avoidant_pairing4_text,
    ),
  ],
  faqs: [
    // [4.3]
    _faq(
      'avoidant_care',
      loc.quiz_deepDive_avoidant_faq1_question,
      loc.quiz_deepDive_avoidant_faq1_answer,
      1,
    ),
    // [4.3]
    _faq(
      'avoidant_space',
      loc.quiz_deepDive_avoidant_faq2_question,
      loc.quiz_deepDive_avoidant_faq2_answer,
      2,
    ),
    // [5.2, 5.4, 5.5]
    _faq(
      'avoidant_closer',
      loc.quiz_deepDive_avoidant_faq3_question,
      loc.quiz_deepDive_avoidant_faq3_answer,
      3,
    ),
  ],
);

_Style _fearful(AppLocalizations loc) => _Style(
  // [2.2, 3, 4.4]
  meaning:
      loc.quiz_deepDive_fearful_meaning,
  deepDive: [
    // [4.4]
    DeepDiveBlock(
      loc.quiz_deepDive_secure_block1_heading,
      loc.quiz_deepDive_fearful_block1_text,
    ),
    // [8.4]
    DeepDiveBlock(
      loc.quiz_deepDive_fearful_block2_heading,
      loc.quiz_deepDive_fearful_block2_text,
    ),
    // [5.4, 5.5]
    DeepDiveBlock(
      loc.quiz_deepDive_avoidant_block3_heading,
      loc.quiz_deepDive_fearful_block3_text,
    ),
  ],
  everyday: [
    loc.quiz_deepDive_fearful_everyday1,
    loc.quiz_deepDive_fearful_everyday2,
    loc.quiz_deepDive_fearful_everyday3,
  ],
  pairings: [
    // [5.4, 6.2]
    DeepDiveBlock(
      loc.quiz_deepDive_anxious_pairing1_heading,
      loc.quiz_deepDive_fearful_pairing1_text,
    ),
    // [4.4]
    DeepDiveBlock(
      loc.quiz_deepDive_secure_pairing2_heading,
      loc.quiz_deepDive_fearful_pairing2_text,
    ),
    DeepDiveBlock(
      loc.quiz_deepDive_secure_pairing3_heading,
      loc.quiz_deepDive_avoidant_pairing4_text,
    ),
    DeepDiveBlock(
      loc.quiz_deepDive_fearful_pairing4_heading,
      loc.quiz_deepDive_fearful_pairing4_text,
    ),
  ],
  faqs: [
    // [8.4]
    _faq(
      'fearful_happened',
      loc.quiz_deepDive_fearful_faq1_question,
      loc.quiz_deepDive_fearful_faq1_answer,
      1,
    ),
    // [1.3]
    _faq(
      'fearful_disorganised',
      loc.quiz_deepDive_fearful_faq2_question,
      loc.quiz_deepDive_fearful_faq2_answer,
      2,
    ),
    // [5.4, 5.5]
    _faq(
      'fearful_change',
      loc.quiz_deepDive_fearful_faq3_question,
      loc.quiz_deepDive_fearful_faq3_answer,
      3,
    ),
  ],
);

// ── The leans ───────────────────────────────────────────────────────────

class _Lean {
  const _Lean(this.style, this.meaning, this.lean, this.faq);
  final _Style style;

  /// "What your result means", from the scoring thresholds
  /// (attachment_scoring_service: below 40 low, 40–60 the middle, above
  /// 60 high).
  final String meaning;

  /// "Your lean" [3, 4.4].
  final String lean;
  final FAQModel faq;
}

Map<String, _Lean> _leans(AppLocalizations loc) => <String, _Lean>{
  'anxious_secure': _Lean(
    _secure(loc),
    loc.quiz_deepDive_lean_anxiousSecure_meaning,
    loc.quiz_deepDive_lean_anxiousSecure_lean,
    _faq(
      'lean_anxious',
      loc.quiz_deepDive_lean_anxiousSecure_faq1_question,
      loc.quiz_deepDive_lean_anxiousSecure_faq1_answer,
      4,
    ),
  ),
  'secure_avoidant': _Lean(
    _secure(loc),
    loc.quiz_deepDive_lean_secureAvoidant_meaning,
    loc.quiz_deepDive_lean_secureAvoidant_lean,
    _faq(
      'lean_avoidant',
      loc.quiz_deepDive_lean_secureAvoidant_faq1_question,
      loc.quiz_deepDive_lean_secureAvoidant_faq1_answer,
      4,
    ),
  ),
  'anxious_avoidant': _Lean(
    _anxious(loc),
    loc.quiz_deepDive_lean_anxiousAvoidant_meaning,
    loc.quiz_deepDive_lean_anxiousAvoidant_lean,
    _faq(
      'lean_fearful_from_anxious',
      loc.quiz_deepDive_lean_anxiousAvoidant_faq1_question,
      loc.quiz_deepDive_lean_anxiousAvoidant_faq1_answer,
      4,
    ),
  ),
  'avoidant_anxious': _Lean(
    _avoidant(loc),
    loc.quiz_deepDive_lean_avoidantAnxious_meaning,
    loc.quiz_deepDive_lean_avoidantAnxious_lean,
    _faq(
      'lean_fearful_from_avoidant',
      loc.quiz_deepDive_lean_anxiousAvoidant_faq1_question,
      loc.quiz_deepDive_lean_avoidantAnxious_faq1_answer,
      4,
    ),
  ),
};

// ── Between all four styles ─────────────────────────────────────────────

AttachmentResultDeepDive _between(AppLocalizations loc) => AttachmentResultDeepDive(
  deepDive: [
    // [3]
    DeepDiveBlock(
      loc.quiz_deepDive_between_block1_heading,
      loc.quiz_deepDive_between_block1_text,
    ),
    DeepDiveBlock(
      loc.quiz_deepDive_secure_block1_heading,
      loc.quiz_deepDive_between_block2_text,
    ),
    // [5.1, 5.2, 5.4]
    DeepDiveBlock(
      loc.quiz_deepDive_between_block3_heading,
      loc.quiz_deepDive_between_block3_text,
    ),
    _snapshot(loc),
  ],
  everydayIntro:
      loc.quiz_deepDive_between_everydayIntro,
  everyday: [
    _secure(loc).everyday.first,
    _anxious(loc).everyday.first,
    _avoidant(loc).everyday[1],
    _fearful(loc).everyday.last,
  ],
  pairings: [
    // [6.6]
    DeepDiveBlock(
      loc.quiz_deepDive_between_pairing1_heading,
      loc.quiz_deepDive_between_pairing1_text,
    ),
  ],
  faqs: [
    // [3]
    _faq(
      'between_clear',
      loc.quiz_deepDive_between_faq1_question,
      loc.quiz_deepDive_between_faq1_answer,
      1,
    ),
    // [8.2]
    _faq(
      'between_retake',
      loc.quiz_deepDive_between_faq2_question,
      loc.quiz_deepDive_between_faq2_answer,
      2,
    ),
    _controlFaq(loc),
  ],
);

AttachmentResultDeepDive _fromStyle(
  AppLocalizations loc,
  _Style s, {
  _Lean? lean,
}) =>
    AttachmentResultDeepDive(
      deepDive: [
        DeepDiveBlock(
          loc.quiz_deepDive_between_block1_heading,
          lean?.meaning ?? s.meaning,
        ),
        if (lean != null) DeepDiveBlock(loc.quiz_deepDive_yourLeanHeading, lean.lean),
        ...s.deepDive,
        _snapshot(loc),
      ],
      everyday: s.everyday,
      pairings: s.pairings,
      faqs: [...s.faqs, if (lean != null) lean.faq, _controlFaq(loc)],
    );

/// The deep dive for a saved result type (attachment_scoring_service).
AttachmentResultDeepDive attachmentResultDeepDive(
  AppLocalizations loc,
  String resultType,
) {
  final leans = _leans(loc);
  return switch (resultType) {
    'anxious' => _fromStyle(loc, _anxious(loc)),
    'avoidant' => _fromStyle(loc, _avoidant(loc)),
    'fearful' => _fromStyle(loc, _fearful(loc)),
    'fearful_secure' => _between(loc),
    final t when leans.containsKey(t) => _fromStyle(
      loc,
      leans[t]!.style,
      lean: leans[t],
    ),
    _ => _fromStyle(loc, _secure(loc)),
  };
}

/// Every word for a result, for the wording test.
String attachmentResultDeepDiveText(AppLocalizations loc, String resultType) {
  final c = attachmentResultDeepDive(loc, resultType);
  return [
    for (final b in [...c.deepDive, ...c.pairings]) ...[
      b.heading,
      b.text,
      if (b.example case final e?) e,
    ],
    loc.quiz_deepDive_scenariosTop_value,
    if (c.everydayIntro case final i?) i,
    ...c.everyday,
    for (final f in c.faqs) ...[f.question, f.answer],
  ].join('\n');
}

/// Under the buttons on the result, in place of "What this means in
/// practice" (owner 2026-12-17): the app's tab bar (SimpleTabs), and the
/// chosen tab laid out in the page, which does the scrolling.
class AttachmentResultDeepDiveSection extends StatefulWidget {
  const AttachmentResultDeepDiveSection({super.key, required this.type});

  /// The saved result type, e.g. secure_avoidant.
  final String type;

  @override
  State<AttachmentResultDeepDiveSection> createState() =>
      _AttachmentResultDeepDiveSectionState();
}

class _AttachmentResultDeepDiveSectionState
    extends State<AttachmentResultDeepDiveSection>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this)
    ..addListener(_onTab);

  void _onTab() {
    if (!_tabs.indexIsChanging) setState(() {});
  }

  @override
  void dispose() {
    _tabs
      ..removeListener(_onTab)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final c = attachmentResultDeepDive(loc, widget.type);
    final tt = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final info =
        AppColors(Theme.of(context).brightness == Brightness.dark).info;
    final body = tt.bodyMedium?.copyWith(color: scheme.onSurface, height: 1.5);

    Widget heading(String text) => Padding(
      padding: EdgeInsets.only(top: Spacing.lg.h, bottom: Spacing.xs.h),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );

    Widget paragraph(String text) => Padding(
      padding: EdgeInsets.only(bottom: Spacing.sm.h),
      child: Text(text, style: body),
    );

    // Marked as an example, so it never reads as a finding.
    Widget example(String text) => Padding(
      padding: EdgeInsets.only(bottom: Spacing.sm.h),
      child: Text.rich(
        TextSpan(
          style: body?.copyWith(color: scheme.onSurfaceVariant),
          children: [
            TextSpan(
              text: loc.quiz_deepDiveForExample,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: text),
          ],
        ),
      ),
    );

    Widget block(DeepDiveBlock b) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(b.heading),
        paragraph(b.text),
        if (b.example case final e?) example(e),
      ],
    );

    final pages = <Widget>[
      // Deep dive
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final b in c.deepDive) block(b)],
      ),
      // Scenarios
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Gap(Spacing.md.h),
          paragraph(loc.quiz_deepDive_scenariosTop_value),
          heading(loc.quiz_deepDiveEverydayHeading),
          if (c.everydayIntro case final i?) paragraph(i),
          for (final e in c.everyday) example(e),
          for (final p in c.pairings) block(p),
        ],
      ),
      // FAQs
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Gap(Spacing.md.h),
          FAQWidget(faqs: c.faqs, groupByCategory: false, shrinkWrap: true),
          // The last FAQ's link (FAQ answers are plain text) [8.3].
          Padding(
            padding: EdgeInsets.symmetric(vertical: Spacing.md.h),
            child: LineWithReadMore(
              line: loc.quiz_deepDiveUnsafeLine,
              linkLabel: loc.quiz_deepDiveHelpIsHere,
              linkColor: info,
              style: body,
              color: scheme.onSurface,
              onReadMore:
                  () => GoRouter.maybeOf(
                    context,
                  )?.push(RouteNames.safetyResources),
            ),
          ),
        ],
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          // Centred (owner 2026-12-17).
          child: Text(
            loc.quiz_deepDiveTitle,
            textAlign: TextAlign.center,
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Gap(Spacing.md.h),
        SimpleTabs(
          controller: _tabs,
          tabs: [
            AppTabItem(
              label: loc.quiz_deepDiveTabDeepDive,
              icon: Icons.all_inclusive,
            ),
            AppTabItem(
              label: loc.quiz_deepDiveTabScenarios,
              icon: Icons.forum_outlined,
            ),
            AppTabItem(label: loc.manual_tabFaqs, icon: Icons.help_outline),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: KeyedSubtree(
            key: ValueKey(_tabs.index),
            child: pages[_tabs.index],
          ),
        ),
      ],
    );
  }
}
