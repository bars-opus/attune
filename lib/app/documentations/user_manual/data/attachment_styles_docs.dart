// lib/app/documentations/user_manual/data/attachment_styles_docs.dart
//
// "Attachment styles, a deep dive" (owner 2026-12-17): most people don't
// know what attachment styles are, so the attachment result teaches them,
// as a guide so it has FAQs and can be found again in the manual. The text
// is the owner-approved
// docs/superpowers/specs/2026-12-17-attachment-deep-dive-copy.md; every
// factual line traces to
// docs/superpowers/research/2026-12-17-attachment-education/sources.md
// (section numbers in the comments). "For example" lines are illustrative,
// not sourced. Plain text and bullets only (owner: boxes are hard to
// read). Clinician review before launch.

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';

/// The guide's id, for the result's link and the quiz guide's.
const attachmentStylesDocsId = 'attachmentStyles';

const _category = 'Attachment styles';

ManualContent _p(String id, String content, {String title = ''}) =>
    ManualContent(id: id, title: title, content: content);

ManualContent _example(String id, String content) =>
    ManualContent(id: id, title: '', content: '**For example:** $content');

class AttachmentStylesDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => 'Attachment styles, a deep dive';

  @override
  String get id => attachmentStylesDocsId;

  @override
  String getSubtitle(BuildContext context) =>
      'What the four styles are, how they meet, and how they change';

  @override
  IconData get icon => Icons.all_inclusive;

  @override
  int get order => 10;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    // [1.1, 1.2, 2.1]
    ManualSection(
      id: 'attach_styles_what',
      title: 'What attachment is',
      subtitle: 'Where the idea comes from',
      icon: Icons.favorite_border,
      category: _category,
      order: 1,
      contents: [
        _p(
          'attach_styles_what_bond',
          'Attachment is the bond we form with the people we rely on most. '
              'The idea comes from the psychiatrist John Bowlby, who saw '
              'that we are born wanting to stay close to someone who '
              'protects us: a safe place to come back to when we are '
              'scared, and a secure base to set out from when we are not.',
        ),
        _p(
          'attach_styles_what_models',
          'From many small moments of being looked after, or not, we build '
              'quiet expectations about closeness: whether we are worth '
              'caring for, and whether other people will be there. Bowlby '
              'called these working models, and we carry them into our '
              'adult relationships.',
        ),
        _p(
          'attach_styles_what_history',
          'In the 1970s, the psychologist Mary Ainsworth watched how '
              'one-year-olds reacted when a parent left the room for a few '
              'minutes and came back, and she found a few clear patterns. '
              'In 1987, Cindy Hazan and Phillip Shaver showed that adults '
              'in love relationships tend to follow similar patterns.',
        ),
      ],
    ),
    // [2.3, 3]
    ManualSection(
      id: 'attach_styles_measures',
      title: 'What your quiz measures',
      subtitle: 'Two sliding scales, not fixed types',
      icon: Icons.tune,
      category: _category,
      order: 2,
      contents: [
        _p(
          'attach_styles_measures_scales',
          'Today, researchers measure attachment on two sliding scales '
              'rather than as fixed types.',
        ),
        const ManualContent(
          id: 'attach_styles_measures_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            '**Worry about closeness:** how much you fear being rejected '
                'or left.',
            '**Comfort with closeness:** how easy it is to depend on '
                'someone, and to let them depend on you.',
          ],
        ),
        _p(
          'attach_styles_measures_corners',
          'The four attachment styles are four corners of that picture. '
              'Most people are not in a corner. That is why your result '
              'can say something like "Secure, leaning avoidant": it names '
              'the corner you are closest to and the way you lean.',
        ),
      ],
    ),
    ManualSection(
      id: 'attach_styles_four',
      title: 'The four styles',
      subtitle: 'Secure, anxious, avoidant and fearful-avoidant',
      icon: Icons.grid_view_outlined,
      category: _category,
      order: 3,
      contents: [
        // [4.1]
        _p(
          'attach_styles_secure',
          "You feel at ease being close and at ease being apart, and you "
              'generally trust that someone who cares about you will be '
              "there. Secure doesn't mean perfect: secure people still "
              'argue and get hurt, but they tend to come back to each '
              'other afterwards.',
          title: 'Secure',
        ),
        _example(
          'attach_styles_secure_example',
          'your partner says they need a quiet evening alone. You feel a '
              'flicker of disappointment, make plans with a friend, and '
              'look forward to seeing them tomorrow.',
        ),
        // [4.2]
        _p(
          'attach_styles_anxious',
          'You want a lot of closeness and reassurance, and you are quick '
              'to notice signs of distance. You may worry that your partner '
              "doesn't love you as much as you love them. Clear, warm "
              'reassurance tends to help a great deal.',
          title: 'Anxious (also called preoccupied)',
        ),
        _example(
          'attach_styles_anxious_example',
          'your partner replies "ok" instead of their usual message, and '
              'you spend the evening wondering whether they are upset with '
              'you.',
        ),
        // [4.3]
        _p(
          'attach_styles_avoidant',
          'You value your independence and rely mostly on yourself. '
              'Depending on someone, or being depended on, can feel '
              'uncomfortable. Under pressure, you may want to pull back, '
              'and practical help often feels more comforting than talking '
              'about feelings.',
          title: 'Avoidant (also called dismissive)',
        ),
        _example(
          'attach_styles_avoidant_example',
          "you're having a hard week at work but keep it to yourself, "
              'because asking for support feels like a burden.',
        ),
        // [4.4, 8.4]
        _p(
          'attach_styles_fearful',
          'You want closeness and are wary of it at the same time, so you '
              'may feel torn: drawn in, then pulling away just as things '
              'get close. This pattern is more common in people who had '
              'frightening or unpredictable experiences, but having it '
              "doesn't mean something bad happened to you, and many people "
              'with hard pasts are secure.',
          title: 'Fearful-avoidant',
        ),
        _example(
          'attach_styles_fearful_example',
          'you start writing an honest message about how you feel, then '
              'delete it in case it pushes your partner away.',
        ),
      ],
    ),
    // [4.5]
    ManualSection(
      id: 'attach_styles_common',
      title: 'How common each style is',
      subtitle: 'Roughly half or more of adults are mostly secure',
      icon: Icons.bar_chart,
      category: _category,
      order: 4,
      contents: [
        _p(
          'attach_styles_common_numbers',
          'In large studies, roughly half to about 60% of adults come out '
              'as mostly secure, and the rest are spread across the anxious '
              'and avoidant patterns. In one national survey of over 8,000 '
              'adults in the United States, 59% were secure, 25% avoidant '
              'and 11% anxious. The numbers shift with the questionnaire, '
              'the country, the age group and even the decade.',
        ),
      ],
    ),
    // [5]
    ManualSection(
      id: 'attach_styles_change',
      title: 'Your style can change',
      subtitle: 'Fairly stable, but not fixed',
      icon: Icons.trending_up,
      category: _category,
      order: 5,
      contents: [
        _p(
          'attach_styles_change_intro',
          "Attachment is fairly stable, but it isn't fixed.",
        ),
        const ManualContent(
          id: 'attach_styles_change_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            '**With time:** worry about closeness tends to be highest in '
                'young adulthood and to ease with age.',
            '**With a relationship:** across a study that followed people '
                'for decades, being in a relationship went along with less '
                'worry and more comfort with closeness at every stage of '
                'life.',
            '**With a partner who responds well:** when a partner handles '
                'insecure moments with care, people can slowly revise what '
                'they expect from closeness.',
            '**With help:** couples therapy, including Emotionally Focused '
                'Therapy, helps many couples, and in studies of it, worry '
                'and distance in the relationship eased as couples grew '
                'happier.',
          ],
        ),
      ],
    ),
    // [4.6, 6]
    ManualSection(
      id: 'attach_styles_pairings',
      title: 'When two styles meet',
      subtitle: 'Common patterns, not predictions',
      icon: Icons.people_outline,
      category: _category,
      order: 6,
      contents: [
        _p(
          'attach_styles_pairings_intro',
          "Most research looks at each partner's own scores, and both "
              "partners' worry and distance tend to lower how happy a "
              'relationship feels. Research on particular pairings is '
              'thinner, and the largest study so far, across 43 groups of '
              'couples, found that the mix of the two partners matters much '
              'less than how each person feels about the relationship '
              'itself. So read the pairings below as common patterns, not '
              'predictions.',
        ),
        // [6.1]
        _p(
          'attach_styles_secure_secure',
          'Both partners bring the strengths of security, which tends to '
              "make hard conversations easier to repair. It isn't a "
              'guarantee: what matters most is how you treat each other.',
          title: 'Secure with secure',
        ),
        _example(
          'attach_styles_secure_secure_example',
          'one of you forgets an anniversary dinner. The other says '
              "they're hurt, there's an apology and a rebooked dinner, and "
              "it's over by the weekend.",
        ),
        // [6.2]
        _p(
          'attach_styles_secure_anxious',
          'What calms anxious worry is commitment, warmth, and not hitting '
              'back in a disagreement. A secure partner is often well '
              "placed to offer that, though no partner can fix another's "
              'worry for them.',
          title: 'Secure with anxious',
        ),
        _example(
          'attach_styles_secure_anxious_example',
          'after a quiet day, one of you asks "Are we OK?" The other '
              'answers warmly and specifically, "Yes, I was just tired, and '
              'I loved our walk," and the worry eases.',
        ),
        _p(
          'attach_styles_secure_avoidant',
          'What calms avoidant discomfort is different: gentle requests '
              'that respect independence, room to think, and practical '
              'support.',
          title: 'Secure with avoidant',
        ),
        _example(
          'attach_styles_secure_avoidant_example',
          "one of you raises a problem gently, starting with what's going "
              'well, and gives the other time to think. They come back the '
              'next day ready to talk.',
        ),
        // [6.3]
        _p(
          'attach_styles_anxious_avoidant',
          'This pairing is common, and research has found that it can last '
              'a long time even when both partners are unhappy in it. It '
              'often comes with a painful cycle: one partner reaches for '
              'closeness, the other pulls back, and each reaction makes the '
              'other stronger. The popular book Attached calls this the '
              'anxious-avoidant trap. It is a pattern you can work on '
              'together, not a sign the relationship is doomed.',
          title: 'Anxious with avoidant',
        ),
        _example(
          'attach_styles_anxious_avoidant_example',
          'one of you texts more when the other goes quiet. The quieter '
              'one feels crowded and goes quieter still.',
        ),
        // [6.4]
        _p(
          'attach_styles_anxious_anxious',
          'Little research has looked at this pairing, so this is a likely '
              'pattern rather than a finding: both partners need a lot of '
              'reassurance, so good days can feel very close, and a small '
              'slight can spark worry on both sides at once.',
          title: 'Anxious with anxious',
        ),
        // [6.5]
        _p(
          'attach_styles_avoidant_avoidant',
          'Little research has looked at this pairing either, so this too '
              'is a likely pattern rather than a finding: life can run '
              'smoothly with lots of independence, but hard feelings may '
              'rarely get said, and the couple can drift apart.',
          title: 'Avoidant with avoidant',
        ),
        // [6.6]
        _p(
          'attach_styles_pursue_withdraw',
          'In any pairing, one of the most studied conflict patterns is '
              'when one partner presses for change while the other goes '
              'quiet or leaves the room. It is linked to unhappier '
              'relationships, and either partner can take either role, '
              'depending on whose concern is on the table. The therapist '
              'Sue Johnson calls it the Protest Polka and sees the pressing '
              'as a protest against feeling disconnected.',
          title: 'The pursue-and-withdraw cycle',
        ),
        _example(
          'attach_styles_pursue_withdraw_example',
          'one of you raises the chores again, the other says "Fine, '
              'whatever" and leaves the room, and next time the first '
              'raises it louder.',
        ),
      ],
    ),
    // [8]
    ManualSection(
      id: 'attach_styles_not',
      title: 'What attachment style is not',
      subtitle: 'Not a diagnosis, and never an excuse',
      icon: Icons.info_outline,
      category: _category,
      order: 7,
      contents: [
        const ManualContent(
          id: 'attach_styles_not_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            "**It isn't a diagnosis.** It describes patterns in how you "
                'handle closeness, and no style is bad.',
            "**It's a snapshot.** Your answers can shift from week to "
                'week, with age, and with different partners.',
            '**It never explains away harm.** Attachment can explain why '
                'closeness feels hard. It never excuses controlling, '
                'threatening or violent behaviour.',
          ],
        ),
        // A related topic opens in place: the Safety guide (owner
        // 2026-12-17).
        const ManualContent(
          id: 'attach_styles_not_safety',
          title: '',
          content: 'If you feel unsafe, help is here',
          type: ManualContentType.link,
          linkedModuleId: 'safety',
        ),
      ],
    ),
    ManualSection(
      id: 'attach_styles_sources',
      title: 'Sources',
      subtitle: 'The research and books behind this guide',
      icon: Icons.menu_book_outlined,
      category: _category,
      order: 8,
      contents: const [
        ManualContent(
          id: 'attach_styles_sources_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            'Bowlby, J. (1988). A Secure Base. Routledge.',
            'Ainsworth, M. D. S., Blehar, M. C., Waters, E., & Wall, S. '
                '(1978). Patterns of Attachment. Erlbaum.',
            'Hazan, C., & Shaver, P. (1987). Romantic love conceptualized '
                'as an attachment process. Journal of Personality and '
                'Social Psychology, 52(3), 511–524.',
            'Bartholomew, K., & Horowitz, L. M. (1991). Attachment styles '
                'among young adults: A test of a four-category model. '
                'Journal of Personality and Social Psychology, 61(2), '
                '226–244.',
            'Fraley, R. C., Hudson, N. W., Heffernan, M. E., & Segal, N. '
                '(2015). Are adult attachment styles categorical or '
                'dimensional? Journal of Personality and Social '
                'Psychology, 109(2), 354–368.',
            'Mickelson, K. D., Kessler, R. C., & Shaver, P. R. (1997). '
                'Adult attachment in a nationally representative sample. '
                'Journal of Personality and Social Psychology, 73(5).',
            'Fraley, R. C. (2002). Attachment stability from infancy to '
                'adulthood. Personality and Social Psychology Review, 6(2), '
                '123–151.',
            'Chopik, W. J., Edelstein, R. S., & Grimm, K. J. (2019). '
                'Longitudinal changes in attachment orientation over a '
                '59-year period. Journal of Personality and Social '
                'Psychology, 116(4), 598–611.',
            'Arriaga, X. B., Kumashiro, M., Simpson, J. A., & Overall, '
                'N. C. (2018). Revising working models across time. '
                'Personality and Social Psychology Review, 22(1), 71–96.',
            'Simpson, J. A., & Overall, N. C. (2014). Partner buffering of '
                'attachment insecurity. Current Directions in '
                'Psychological Science, 23(1), 54–59.',
            'Kirkpatrick, L. A., & Davis, K. E. (1994). Attachment style, '
                'gender, and relationship stability. Journal of '
                'Personality and Social Psychology, 66(3), 502–512.',
            'Joel, S., Eastwick, P. W., et al. (2020). Machine learning '
                'uncovers the most robust self-report predictors of '
                'relationship quality across 43 longitudinal couples '
                'studies. PNAS, 117(32), 19061–19071.',
            'Christensen, A., & Heavey, C. L. (1990). Gender and social '
                'structure in the demand/withdraw pattern of marital '
                'conflict. Journal of Personality and Social Psychology, '
                '59(1), 73–81.',
            'Spencer, C. M., Keilholtz, B. M., & Stith, S. M. (2021). The '
                'association between attachment styles and physical '
                'intimate partner violence. Family Process, 60(1), '
                '270–284.',
            'Mikulincer, M., & Shaver, P. R. (2016). Attachment in '
                'Adulthood (2nd ed.). Guilford Press.',
            'Levine, A., & Heller, R. S. F. (2010). Attached. '
                'Tarcher/Penguin. (Popular book.)',
            'Johnson, S. (2008). Hold Me Tight. (Popular book by the '
                'developer of Emotionally Focused Therapy.)',
          ],
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => const [
    // [3]
    FAQModel(
      id: 'faq_attach_styles_leaning',
      question: 'Why does my result say "leaning"?',
      answer:
          'Researchers measure attachment on two sliding scales, worry '
          'about closeness and comfort with closeness, and find no clear '
          'line between types. Most people sit somewhere between the four '
          'corners, so your result names the style you are closest to and '
          'the way you lean, rather than a made-up blend.',
      category: _category,
      order: 1,
    ),
    // [4.1, 4.6, 8.1]
    FAQModel(
      id: 'faq_attach_styles_better',
      question: 'Is one style better than the others?',
      answer:
          'No style is bad, and none of them is a diagnosis. On average, '
          'less worry and more comfort with closeness go along with '
          'happier relationships, but the effect is modest, and secure '
          'people still argue and get hurt.',
      category: _category,
      order: 2,
    ),
    // [8.2]
    FAQModel(
      id: 'faq_attach_styles_people',
      question: 'Can I have a different style with different people?',
      answer:
          'Yes. Researchers measure how people relate in general and with '
          'one particular person separately, because the two can differ. '
          'You might feel secure with a close friend and more anxious with '
          'a partner, and your answers can also shift from week to week.',
      category: _category,
      order: 3,
    ),
    // [6, 6.3]
    FAQModel(
      id: 'faq_attach_styles_fail',
      question: 'Does my style mean my relationship will fail?',
      answer:
          'No. The largest study so far, across 43 groups of couples, '
          'found that how each person feels about the relationship '
          'matters much more than the mix of styles. Even the '
          'anxious-with-avoidant pairing can last a long time, and its '
          'pursue-and-withdraw cycle is something couples can work on '
          'together.',
      category: _category,
      order: 4,
    ),
    // [5.1, 8.4]
    FAQModel(
      id: 'faq_attach_styles_childhood',
      question: 'Did my childhood decide my style?',
      answer:
          'Early experiences matter, but they don\'t decide it. Attachment '
          'is only fairly stable from childhood to adulthood, it keeps '
          'shifting with age and relationships, and many people who had '
          'hard childhoods are secure.',
      category: _category,
      order: 5,
    ),
    // [5.4, 6.2]
    FAQModel(
      id: 'faq_attach_styles_partner',
      question: 'Can a partner change my style?',
      answer:
          'A partner can help. When a partner handles insecure moments '
          'with care, people can slowly revise what they expect from '
          'closeness. But no partner can fix another person\'s worry or '
          'distance for them; it changes over time, from both sides.',
      category: _category,
      order: 6,
    ),
    // [1.3]
    FAQModel(
      id: 'faq_attach_styles_disorganised',
      question: 'Is fearful-avoidant the same as "disorganised"?',
      answer:
          'They are related, but not the same. "Disorganised" describes '
          'how some young children behave when a parent leaves and comes '
          'back, as watched in a research setting. Fearful-avoidant '
          'describes how an adult answers questions about closeness. The '
          'two are measured in different ways and shouldn\'t be treated as '
          'one thing.',
      category: _category,
      order: 7,
    ),
    // [8.3]
    FAQModel(
      id: 'faq_attach_styles_control',
      question: "Can attachment explain a partner's controlling behaviour?",
      answer:
          'No. Research finds only small links between insecure attachment '
          'and harming a partner, and most people with an insecure style '
          'never do. Attachment can explain why closeness feels hard, but '
          'it never excuses controlling, threatening or violent behaviour. '
          'If you feel unsafe, the Safety guide shows where to get help.',
      category: _category,
      order: 8,
    ),
    // [8.1]
    FAQModel(
      id: 'faq_attach_styles_diagnosis',
      question: 'Is my attachment style a diagnosis?',
      answer:
          'No. Attachment style describes patterns in how you handle '
          'closeness. The only attachment conditions doctors diagnose are '
          'rare ones in children, and they are something different.',
      category: _category,
      order: 9,
    ),
  ];
}
