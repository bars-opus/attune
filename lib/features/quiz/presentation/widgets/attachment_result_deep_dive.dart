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

/// The link's words on the attachment result.
const attachmentResultDeepDiveLink = 'A deep dive into your result';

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
const _snapshot = DeepDiveBlock(
  'This is a snapshot',
  'Your result is how you answered today, not a fixed label. Attachment is '
      'fairly stable, but it shifts with age, with relationships, and with a '
      'partner who responds with care, and you might answer differently '
      'about a different person. It isn\'t a diagnosis, and no style is bad.',
);

const _scenariosTop =
    'These are everyday examples, not predictions. People with any style can '
    'have warm, lasting relationships.';

// [8.3] The link "help is here" sits under the list (FAQ answers are text).
const _controlFaq = FAQModel(
  id: 'attach_result_faq_control',
  question: "Can attachment explain a partner's controlling behaviour?",
  answer:
      'No. Research finds only small links between insecure attachment and '
      'harming a partner, and most people with an insecure style never do. '
      'Attachment can explain why closeness feels hard, but it never excuses '
      'controlling, threatening or violent behaviour.',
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

final _secure = _Style(
  // [2.3, 3, 4.1]
  meaning:
      "You scored low on both of the things the quiz measures: you don't "
      "worry much about being rejected or left, and you're comfortable "
      'depending on someone and letting them depend on you.',
  deepDive: const [
    // [4.1]
    DeepDiveBlock(
      'How it tends to feel',
      'You feel at ease being close and at ease being apart, and you '
          'generally trust that someone who cares about you will be there.',
    ),
    DeepDiveBlock(
      "What it doesn't mean",
      "Secure doesn't mean perfect. Secure people still argue and get hurt; "
          'the difference is that they tend to come back to each other '
          'afterwards.',
    ),
    // [4.6, 6.2]
    DeepDiveBlock(
      'Why it helps',
      'On average, less worry and more comfort with closeness go along with '
          'happier relationships, though the effect is modest. Security can '
          "also make it easier to offer what calms a partner's worry or "
          'discomfort, such as warmth, steadiness and room to think.',
    ),
  ],
  everyday: const [
    'your partner says they need a quiet evening alone. You feel a flicker '
        'of disappointment, make plans with a friend, and look forward to '
        'seeing them tomorrow.',
    'after a disagreement about money, you say "I got sharp earlier, sorry. '
        'Can we try again?" and you both go back to the problem.',
    'your partner is away for a week. You text when you think of them, and '
        "you don't read anything into a slow reply.",
  ],
  pairings: const [
    // [6.1]
    DeepDiveBlock(
      'With a partner who is also secure',
      'Both of you bring the strengths of security, which tends to make hard '
          "conversations easier to repair. It isn't a guarantee: what matters "
          'most is how you treat each other.',
      example:
          'one of you forgets an anniversary dinner. The other says they\'re '
          "hurt, there's an apology and a rebooked dinner, and it's over by "
          'the weekend.',
    ),
    // [6.2]
    DeepDiveBlock(
      'With a partner who leans anxious',
      'What calms anxious worry is commitment, warmth, and not hitting back '
          'in a disagreement, and you may be well placed to offer that. You '
          "can't fix someone's worry for them, but clear, specific "
          'reassurance tends to help.',
      example:
          'after a quiet day, they ask "Are we OK?" You answer warmly and '
          'specifically, "Yes, I was just tired, and I loved our walk," and '
          'the worry eases.',
    ),
    DeepDiveBlock(
      'With a partner who leans avoidant',
      'What calms avoidant discomfort is different: gentle requests that '
          'respect independence, room to think, and practical support rather '
          'than a lot of talk about feelings.',
      example:
          "you raise a problem gently, starting with what's going well, and "
          'give them time to think. They come back the next day ready to '
          'talk.',
    ),
    // [4.4, 5.4]
    DeepDiveBlock(
      'With a partner who leans fearful-avoidant',
      'Little research looks at this pairing, so this is a likely pattern '
          'rather than a finding: someone who wants closeness and is wary of '
          'it may pull back just as things get close. Steady, patient care '
          'over time is what helps people revise what they expect from '
          'closeness.',
    ),
  ],
  faqs: [
    // [4.1]
    _faq(
      'secure_right',
      "Does secure mean I'm doing everything right?",
      'No. It means you tend to feel at ease with closeness and with time '
          'apart. Secure people still have hard days, argue and get hurt.',
      1,
    ),
    // [5.1, 5.2]
    _faq(
      'secure_stop',
      'Can I stop being secure?',
      'Attachment is fairly stable but not fixed, so your answers can shift, '
          'for example during a stressful time or in a relationship that '
          "feels uncertain. That's normal, and it can shift back.",
      2,
    ),
    // [5.4, 6.2]
    _faq(
      'secure_help',
      'Can being secure help my partner feel more secure?',
      'It can help. When a partner handles insecure moments with care, '
          'people can slowly revise what they expect from closeness. But no '
          "one can fix another person's worry or distance for them; it "
          'changes over time, from both sides.',
      3,
    ),
  ],
);

final _anxious = _Style(
  // [2.3, 3, 4.2]
  meaning:
      'You scored higher on worry about closeness and lower on discomfort '
      'with it: you want a lot of closeness, and you can worry about being '
      'rejected or left.',
  deepDive: const [
    // [4.2]
    DeepDiveBlock(
      'How it tends to feel',
      "You're quick to notice signs of distance, and you may worry that your "
          "partner doesn't love you as much as you love them. You can feel "
          'emotional highs and lows, and sometimes jealousy.',
    ),
    // [4.2, 6.2]
    DeepDiveBlock(
      'What helps',
      "Clear, warm reassurance tends to help a great deal, and so does a "
          "partner's visible commitment and not hitting back in a "
          'disagreement.',
    ),
    // [5.2, 5.4]
    DeepDiveBlock(
      'It can ease',
      'Worry about closeness tends to be highest in young adulthood and to '
          'ease with age, and being in a steady relationship goes along with '
          'less worry at every stage of life.',
    ),
  ],
  everyday: const [
    'your partner replies "ok" instead of their usual message, and you spend '
        'the evening wondering whether they are upset with you.',
    "you notice you check whether they've seen your message, and you feel "
        'calmer the moment they reply warmly.',
    'when they make plans with friends, part of you worries it means '
        "they'd rather be elsewhere, even though they invited you.",
  ],
  pairings: const [
    // [6.2]
    DeepDiveBlock(
      'With a secure partner',
      'Steady warmth and commitment from a partner tend to calm anxious '
          'worry.',
      example:
          'after a quiet day, you ask "Are we OK?" They answer warmly and '
          'specifically, and the worry eases.',
    ),
    // [6.3, 6.6]
    DeepDiveBlock(
      'With a partner who leans avoidant',
      'This pairing is common, and research has found it can last a long '
          'time even when both partners are unhappy in it. It often comes '
          'with a cycle: one reaches for closeness, the other pulls back, and '
          'each reaction makes the other stronger. It is a pattern you can '
          'work on together, not a sign the relationship is doomed.',
      example:
          'you text more when they go quiet. They feel crowded and go quieter '
          'still.',
    ),
    // [6.4]
    DeepDiveBlock(
      'With a partner who also leans anxious',
      'Little research has looked at this pairing, so this is a likely '
          'pattern rather than a finding: you both need a lot of reassurance, '
          'so good days can feel very close, and a small slight can spark '
          'worry on both sides at once.',
    ),
    // [4.4]
    DeepDiveBlock(
      'With a partner who leans fearful-avoidant',
      'Little research looks at this pairing either, so this is a likely '
          'pattern rather than a finding: your wish for closeness can meet '
          'someone who wants it too but pulls back when it arrives, which can '
          'feel confusing on both sides.',
    ),
  ],
  faqs: [
    // [4.2, 6.2]
    _faq(
      'anxious_needy',
      'Is it needy to want reassurance?',
      'No. Wanting closeness and reassurance is part of how attachment '
          "works, and research finds that a partner's warmth and commitment "
          'really do calm anxious worry.',
      1,
    ),
    // [4.2]
    _faq(
      'anxious_small',
      'Why do small things affect me so much?',
      'Being quick to notice signs of distance is a core part of the anxious '
          'pattern, so small signals can carry a lot of weight.',
      2,
    ),
    // [5.1, 5.2, 5.4]
    _faq(
      'anxious_always',
      'Will I always feel this way?',
      'Not necessarily. Worry about closeness tends to ease with age and in '
          'steady relationships, and couples therapy helps many people.',
      3,
    ),
  ],
);

final _avoidant = _Style(
  // [2.3, 3, 4.3]
  meaning:
      'You scored higher on discomfort with closeness and lower on worry: you '
      'value your independence, and depending on someone, or being depended '
      'on, can feel uncomfortable.',
  deepDive: const [
    // [4.3]
    DeepDiveBlock(
      'How it tends to feel',
      'You rely mostly on yourself, and under pressure you may want to pull '
          'back. Practical help often feels more comforting than talking '
          'about feelings.',
    ),
    // [4.3, 6.2]
    DeepDiveBlock(
      'What helps',
      'Requests that feel gentle and respect your independence tend to land '
          'better than pressure, and so does time to think before a hard '
          'conversation.',
    ),
    // [5.2, 5.4]
    DeepDiveBlock(
      'It can change',
      'Discomfort with closeness tends to ease slowly with age, and being in '
          'a relationship goes along with more comfort with closeness at '
          'every stage of life.',
    ),
  ],
  everyday: const [
    'your partner wants to talk about "where this is going", and you '
        'suddenly feel the urge to change the subject or get busy.',
    "you're having a hard week at work but keep it to yourself, because "
        'asking for support feels like a burden.',
    'you feel closer when your partner helps with something practical than '
        "when they ask how you're feeling.",
  ],
  pairings: const [
    // [6.2]
    DeepDiveBlock(
      'With a secure partner',
      'A partner who raises things gently and gives you room to think tends '
          'to make hard conversations easier.',
      example:
          "they raise a problem gently, starting with what's going well, and "
          'give you time. You come back the next day ready to talk.',
    ),
    // [6.3, 6.6]
    DeepDiveBlock(
      'With a partner who leans anxious',
      'This pairing is common and can last a long time, but it often comes '
          'with a cycle: one reaches for closeness, the other pulls back, and '
          'each reaction makes the other stronger. It is a pattern you can '
          'work on together, not a sign the relationship is doomed.',
      example:
          'they text more when you go quiet. You feel crowded and go quieter '
          'still.',
    ),
    // [6.5]
    DeepDiveBlock(
      'With a partner who also leans avoidant',
      'Little research has looked at this pairing, so this is a likely '
          'pattern rather than a finding: life can run smoothly with lots of '
          'independence, but hard feelings may rarely get said, and you can '
          'drift apart.',
    ),
    // [4.4]
    DeepDiveBlock(
      'With a partner who leans fearful-avoidant',
      'Little research looks at this pairing either, so this is a likely '
          'pattern rather than a finding: you may both step back when things '
          'get close, and hard feelings can go unsaid.',
    ),
  ],
  faqs: [
    // [4.3]
    _faq(
      'avoidant_care',
      "Does avoidant mean I don't care?",
      'No. It describes discomfort with depending on someone, not a lack of '
          'feeling. Many people with an avoidant pattern care deeply and show '
          'it in practical ways.',
      1,
    ),
    // [4.3]
    _faq(
      'avoidant_space',
      'Why do I want space when things get serious?',
      'Pulling back under pressure is a core part of the avoidant pattern, '
          'and requests that feel like pressure tend to make it stronger. For '
          'example: you might say "I need a little time, and I\'ll come back '
          'to this," so the pause doesn\'t feel like a door closing.',
      2,
    ),
    // [5.2, 5.4, 5.5]
    _faq(
      'avoidant_closer',
      'Can I become more comfortable with closeness?',
      'Yes, slowly. Comfort with closeness tends to grow with age and in '
          'steady relationships, and couples therapy helps many couples.',
      3,
    ),
  ],
);

final _fearful = _Style(
  // [2.2, 3, 4.4]
  meaning:
      'You scored higher on both things the quiz measures: you want '
      "closeness and worry about it, and you're also uncomfortable depending "
      'on someone.',
  deepDive: const [
    // [4.4]
    DeepDiveBlock(
      'How it tends to feel',
      'You want closeness and are wary of it at the same time, so you may '
          'feel torn: drawn in, then pulling away just as things get close.',
    ),
    // [8.4]
    DeepDiveBlock(
      'Where it can come from',
      'This pattern is more common in people who had frightening or '
          "unpredictable experiences, but having it doesn't mean something "
          'bad happened to you, and many people with hard pasts are secure.',
    ),
    // [5.4, 5.5]
    DeepDiveBlock(
      'It can change',
      'When a partner handles insecure moments with care, people can slowly '
          'revise what they expect from closeness, and couples therapy helps '
          'many people.',
    ),
  ],
  everyday: const [
    'a great weekend together leaves you feeling exposed, and on Monday you '
        'find yourself pulling away without quite knowing why.',
    'you want your partner to reassure you, but when they do, part of you '
        "doesn't trust it.",
    'you start writing an honest message about how you feel, then delete it '
        'in case it pushes them away.',
  ],
  pairings: const [
    // [5.4, 6.2]
    DeepDiveBlock(
      'With a secure partner',
      'Steady, patient care over time is what helps people revise what they '
          'expect from closeness.',
    ),
    // [4.4]
    DeepDiveBlock(
      'With a partner who leans anxious',
      'Little research looks at this pairing, so this is a likely pattern '
          'rather than a finding: their wish for closeness can meet your '
          'wariness, which can feel confusing on both sides.',
    ),
    DeepDiveBlock(
      'With a partner who leans avoidant',
      'Little research looks at this pairing either, so this is a likely '
          'pattern rather than a finding: you may both step back when things '
          'get close, and hard feelings can go unsaid.',
    ),
    DeepDiveBlock(
      'With a partner who also leans fearful-avoidant',
      'Again a likely pattern rather than a finding: you may both want '
          'closeness and both pull back from it, which can feel confusing on '
          'both sides.',
    ),
  ],
  faqs: [
    // [8.4]
    _faq(
      'fearful_happened',
      'Does this mean something bad happened to me?',
      'No. This pattern is more common after frightening or unpredictable '
          "experiences, but it doesn't prove anything happened, and many "
          'people with hard pasts are secure.',
      1,
    ),
    // [1.3]
    _faq(
      'fearful_disorganised',
      'Is fearful-avoidant the same as "disorganised"?',
      'They are related, but not the same. "Disorganised" describes how some '
          'young children behave when a parent leaves and comes back, as '
          'watched in a research setting. Fearful-avoidant describes how an '
          'adult answers questions about closeness.',
      2,
    ),
    // [5.4, 5.5]
    _faq(
      'fearful_change',
      'Can it change?',
      'Yes. A steady, caring relationship and support such as therapy can '
          'both help trust grow over time.',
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

final _leans = <String, _Lean>{
  'anxious_secure': _Lean(
    _secure,
    'You scored near the middle on worry about closeness and low on '
        'discomfort with it.',
    "You're closest to secure, with a little more worry about closeness "
        'than most secure people. You may notice distance more quickly, and '
        'reassurance helps you settle back into your steady self.',
    _faq(
      'lean_anxious',
      'What does "leaning anxious" add?',
      "You're mostly at ease with closeness, but in uncertain moments worry "
          'can rise, and warm reassurance tends to help.',
      4,
    ),
  ),
  'secure_avoidant': _Lean(
    _secure,
    'You scored low on worry about closeness and near the middle on '
        'discomfort with it.',
    "You're closest to secure, with a little more need for space than most "
        'secure people. You can be close when you choose to, and time to '
        'yourself helps you feel like yourself.',
    _faq(
      'lean_avoidant',
      'What does "leaning avoidant" add?',
      "You're mostly at ease with closeness, but you guard your "
          'independence, and gentle requests that respect it tend to land '
          'better than pressure.',
      4,
    ),
  ),
  'anxious_avoidant': _Lean(
    _anxious,
    'You scored high on worry about closeness and near the middle on '
        'discomfort with it.',
    "You're closest to anxious, and you also have some discomfort with "
        'closeness: part of you reaches for closeness, and part of you is '
        'wary of it.',
    _faq(
      'lean_fearful_from_anxious',
      'What does "leaning fearful-avoidant" add?',
      'Alongside worry about closeness, you may sometimes pull back from it. '
          'Noticing that push and pull is a useful first step.',
      4,
    ),
  ),
  'avoidant_anxious': _Lean(
    _avoidant,
    'You scored near the middle on worry about closeness and high on '
        'discomfort with it.',
    "You're closest to avoidant, and you also have some worry about "
        'closeness: you value your independence, and when something '
        'threatens a bond you care about, worry can rise quickly.',
    _faq(
      'lean_fearful_from_avoidant',
      'What does "leaning fearful-avoidant" add?',
      'Alongside needing space, you may sometimes worry about losing '
          'closeness. Both can be true at once.',
      4,
    ),
  ),
};

// ── Between all four styles ─────────────────────────────────────────────

final _between = AttachmentResultDeepDive(
  deepDive: const [
    // [3]
    DeepDiveBlock(
      'What your result means',
      'You scored near the middle on both things the quiz measures, so no '
          'single style stands out. Researchers find most people sit '
          'somewhere between the four corners rather than in one of them.',
    ),
    DeepDiveBlock(
      'How it tends to feel',
      'You may feel at ease with closeness some of the time, and a little '
          'worried or a little guarded at other times, depending on the '
          'person and the moment.',
    ),
    // [5.1, 5.2, 5.4]
    DeepDiveBlock(
      'It can move',
      'Attachment shifts with age, with relationships, and with a partner '
          'who responds with care, so your answers may lean one way or '
          'another over time.',
    ),
    _snapshot,
  ],
  everydayIntro:
      'Which of these feels most like you? You may recognise a little of '
      'several.',
  everyday: [
    _secure.everyday.first,
    _anxious.everyday.first,
    _avoidant.everyday[1],
    _fearful.everyday.last,
  ],
  pairings: const [
    // [6.6]
    DeepDiveBlock(
      'The pursue-and-withdraw cycle',
      'In any pairing, one of the most studied conflict patterns is when one '
          'partner presses for change while the other goes quiet. Either '
          'partner can take either role, depending on whose concern is on '
          'the table.',
    ),
  ],
  faqs: [
    // [3]
    _faq(
      'between_clear',
      "Why don't I have a clear style?",
      'Because attachment is measured on two sliding scales, and you sit '
          "near the middle of both. That's common and isn't a problem.",
      1,
    ),
    // [8.2]
    _faq(
      'between_retake',
      'Should I retake the quiz?',
      'You can retake it whenever you like. Your answers may shift with time '
          'and with different relationships, and the new result replaces the '
          'old one.',
      2,
    ),
    _controlFaq,
  ],
);

AttachmentResultDeepDive _fromStyle(_Style s, {_Lean? lean}) =>
    AttachmentResultDeepDive(
      deepDive: [
        DeepDiveBlock('What your result means', lean?.meaning ?? s.meaning),
        if (lean != null) DeepDiveBlock('Your lean', lean.lean),
        ...s.deepDive,
        _snapshot,
      ],
      everyday: s.everyday,
      pairings: s.pairings,
      faqs: [...s.faqs, if (lean != null) lean.faq, _controlFaq],
    );

/// The deep dive for a saved result type (attachment_scoring_service).
AttachmentResultDeepDive attachmentResultDeepDive(String resultType) =>
    switch (resultType) {
      'anxious' => _fromStyle(_anxious),
      'avoidant' => _fromStyle(_avoidant),
      'fearful' => _fromStyle(_fearful),
      'fearful_secure' => _between,
      final t when _leans.containsKey(t) => _fromStyle(
        _leans[t]!.style,
        lean: _leans[t],
      ),
      _ => _fromStyle(_secure),
    };

/// Every word for a result, for the wording test.
String attachmentResultDeepDiveText(String resultType) {
  final c = attachmentResultDeepDive(resultType);
  return [
    for (final b in [...c.deepDive, ...c.pairings]) ...[
      b.heading,
      b.text,
      if (b.example case final e?) e,
    ],
    _scenariosTop,
    if (c.everydayIntro case final i?) i,
    ...c.everyday,
    for (final f in c.faqs) ...[f.question, f.answer],
  ].join('\n');
}

/// The section's title, over the tabs.
const attachmentResultDeepDiveTitle = 'A deep dive into your result';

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
    final c = attachmentResultDeepDive(widget.type);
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
            const TextSpan(
              text: 'For example: ',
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
          paragraph(_scenariosTop),
          heading('In everyday moments'),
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
              line: 'If you feel unsafe,',
              linkLabel: 'help is here',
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
            attachmentResultDeepDiveTitle,
            textAlign: TextAlign.center,
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Gap(Spacing.md.h),
        SimpleTabs(
          controller: _tabs,
          tabs: const [
            AppTabItem(label: 'Deep dive', icon: Icons.all_inclusive),
            AppTabItem(label: 'Scenarios', icon: Icons.forum_outlined),
            AppTabItem(label: 'FAQs', icon: Icons.help_outline),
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
