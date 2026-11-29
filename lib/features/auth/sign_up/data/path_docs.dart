// The three topics behind Welcome's "Read more" (owner 2026-11-27): the
// manual's sheet, with its Documentation and FAQs tabs. Each says what the
// way of using Attune is, and what you get, in plain words; not the whole
// manual. Not listed in the manual itself.
//
// Every claim comes from the manual's own topics. A feature behind a flag
// is named only while that flag is on ([enabled]), so nobody reads about
// something they cannot find; an unread flag counts as off.
//
// AI is named (owner 2026-11-27, amending spec §2.1 for these sheets) in the
// consent step's own terms: only after you both agree, and never shown to
// the other.
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/features/chat/domain/services/chat_feature_flags.dart';
import 'package:flutter/material.dart';

/// "With my partner": the couple's private space.
class WithYourPartnerDocs implements DocumentationModule {
  const WithYourPartnerDocs({this.enabled = const {}});

  /// The feature flags that are on now.
  final Set<String> enabled;

  bool _on(List<String> flags) => flags.every(enabled.contains);

  @override
  String get id => 'path_withYourPartner';

  @override
  IconData get icon => Icons.favorite_outline;

  @override
  int get order => 0;

  @override
  String getTitle(BuildContext context) => 'With your partner';

  @override
  String getSubtitle(BuildContext context) =>
      'A private space for the two of you.';

  @override
  List<ManualSection> getSections(BuildContext context) => [
    const ManualSection(
      id: 'path_partner_what',
      title: 'Attune for couples',
      icon: Icons.favorite_outline,
      contents: [
        ManualContent(
          id: 'path_partner_what_text',
          title: '',
          content:
              'You and your partner share a private space on Attune that only the two of you can see. It opens when your partner joins.',
        ),
      ],
    ),
    ManualSection(
      id: 'path_partner_talk',
      title: 'Talk and play',
      icon: Icons.chat_bubble_outline,
      contents: [
        ManualContent(
          id: 'path_partner_talk_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            '**Chat:** your own private chat, just the two of you.',
            '**Games:** This or That, Truth or Dare, 36 Questions and Paint Ball. No score is kept against you.',
            if (_on([
              ChatFeatureFlags.ephemeralVideo,
              ChatFeatureFlags.videoSharing,
            ]))
              '**Streaks:** a quick photo or video your partner sees once, then it\'s gone.',
            if (_on([ChatFeatureFlags.appreciationNotes]))
              '**"I noticed…":** small, specific thanks, kept in a private jar.',
            if (_on([ChatFeatureFlags.shareAWin]))
              '**Share a win:** good news, big or small, so your partner can ask about it.',
          ],
        ),
      ],
    ),
    ManualSection(
      id: 'path_partner_plan',
      title: 'Plan your life together',
      icon: Icons.event_note_outlined,
      contents: [
        ManualContent(
          id: 'path_partner_plan_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            '**Couples journal:** plans with checklists, date polls, countdowns, shared money and goals. Attune never ranks who paid more.',
            '**Calendar:** your dates and little rituals, suggested, never imposed.',
            if (_on([ChatFeatureFlags.coupleMap]))
              '**Your map:** roughly how far apart you are, only when you both turn it on. Never your address.',
            '**Home-screen widgets** on iPhone and Android: the distance between you, or the days until you\'re together, and your next plans.',
          ],
        ),
      ],
    ),
    const ManualSection(
      id: 'path_partner_understand',
      title: 'Understand each other',
      icon: Icons.insights_outlined,
      contents: [
        ManualContent(
          id: 'path_partner_understand_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            '**Pulse:** a weekly read on how connected you\'ve been.',
            '**Monthly readout:** a summary of your month, with where it came from. Never a judgment.',
            '**Help me say this:** better words for a hard message, only when you tap it.',
          ],
        ),
        ManualContent(
          id: 'path_partner_ai',
          title: '',
          content:
              'Some of these use AI. It reads your chat only after you both agree, and what it suggests to one of you is never shown to the other.',
          type: ManualContentType.tip,
        ),
      ],
    ),
    const ManualSection(
      id: 'path_partner_start',
      title: 'How it starts',
      icon: Icons.link_outlined,
      contents: [
        ManualContent(
          id: 'path_partner_start_text',
          title: '',
          content:
              'After you sign up, invite your partner with a link or a code. Until they join, your journal and quizzes already work for you.',
        ),
        ManualContent(
          id: 'path_partner_invited',
          title: '',
          content:
              'Already invited? Choose this, then tap **My partner already invited me**.',
          type: ManualContentType.tip,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    const FAQModel(
      id: 'path_partner_faq_ready',
      question: "What if my partner isn't ready to join?",
      answer:
          'Your journal and quizzes work on your own. Your invite stays ready, and you can send a new one any time.',
    ),
    const FAQModel(
      id: 'path_partner_faq_journal',
      question: 'Can my partner read my journal?',
      answer: 'No. Your own journal is only ever yours.',
    ),
    const FAQModel(
      id: 'path_partner_faq_ai',
      question: 'Does AI read our chat?',
      answer:
          'Only after you both agree. What it suggests to one of you is never shown to the other, and Help me say this works only when you tap it.',
    ),
    if (_on([ChatFeatureFlags.coupleMap]))
      const FAQModel(
        id: 'path_partner_faq_map',
        question: 'Can my partner see where I am?',
        answer:
            'Only a rough area, about a kilometre or more across, and only when you both turn the map on. You can pause it any time, and nobody is told.',
      ),
    const FAQModel(
      id: 'path_partner_faq_change',
      question: 'Can I change this later?',
      answer:
          'Yes, in Settings → How you use Attune. If your shared space is open, you pause or end it first. Nobody is told when you change it.',
    ),
  ];
}

/// "To meet someone": Attune's dating. [countries] is the sentence naming
/// where Dating is open, or null when that isn't known.
class MeetingSomeoneDocs implements DocumentationModule {
  const MeetingSomeoneDocs({this.countries});

  final String? countries;

  @override
  String get id => 'path_meetingSomeone';

  @override
  IconData get icon => Icons.waving_hand_outlined;

  @override
  int get order => 1;

  @override
  String getTitle(BuildContext context) => 'Meeting someone';

  @override
  String getSubtitle(BuildContext context) =>
      "A few introductions a day. Only when it's mutual.";

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'path_meeting_what',
      title: 'Attune for dating',
      icon: Icons.waving_hand_outlined,
      contents: [
        const ManualContent(
          id: 'path_meeting_what_text',
          title: '',
          content:
              'This is Attune\'s dating. Instead of swiping, you\'re introduced to a few people a day, chosen for what you both want. It\'s for adults who aren\'t married or in a relationship.',
        ),
        if (countries != null)
          ManualContent(
            id: 'path_meeting_where',
            title: '',
            content: countries!,
            type: ManualContentType.tip,
          ),
      ],
    ),
    const ManualSection(
      id: 'path_meeting_how',
      title: 'How it works',
      icon: Icons.route_outlined,
      contents: [
        ManualContent(
          id: 'path_meeting_how_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            '**Set up your profile:** twelve short steps, with 2 to 6 photos and 2 prompts.',
            '**Check your age:** a short video selfie before your first introduction. It\'s deleted straight away.',
            '**Get your introductions:** up to 3 people a day, at a time you choose. Each one says why you two were introduced and waits for you for seven days.',
            '**Interested or Not for me:** nobody is told you passed. It\'s a match only when you\'re both interested.',
            '**Chat:** after a match you chat in Attune. Your phone number and other contact details stay hidden until you both choose to swap them.',
          ],
        ),
      ],
    ),
    const ManualSection(
      id: 'path_meeting_safe',
      title: 'Staying safe',
      icon: Icons.shield_outlined,
      contents: [
        ManualContent(
          id: 'path_meeting_safe_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            'Report, block or unmatch any time. A person reviews every report.',
            'Pause Dating whenever you like. Nobody is told.',
            'Plain notifications, and a lock for Dating if you want one.',
          ],
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => const [
    FAQModel(
      id: 'path_meeting_faq_swipe',
      question: 'Is this swiping?',
      answer:
          'No. You get a few introductions a day, each saying why you two were introduced. No deck, no browsing, no counters.',
    ),
    FAQModel(
      id: 'path_meeting_faq_see',
      question: 'What do other people see about me?',
      answer:
          'Your photos and prompts. Nobody sees who you\'d like to meet, your exact location or your date of birth.',
    ),
    FAQModel(
      id: 'path_meeting_faq_swap',
      question: 'When can we swap numbers?',
      answer:
          'After you\'ve chatted for a few days, either of you can offer. Contact details are shared only when you both agree.',
    ),
    FAQModel(
      id: 'path_meeting_faq_journal',
      question: 'Is my journal used to introduce me?',
      answer:
          'No. Nothing from your journal, quizzes or Healing is used to introduce you, and it\'s never read by AI.',
    ),
    FAQModel(
      id: 'path_meeting_faq_both',
      question: 'Can I meet someone and share a space with a partner?',
      answer:
          'No. Dating and a shared space are never on at the same time.',
    ),
  ];
}

/// "Just for me": the person's own private space.
class JustForYouDocs implements DocumentationModule {
  const JustForYouDocs({this.enabled = const {}});

  /// The feature flags that are on now.
  final Set<String> enabled;

  @override
  String get id => 'path_justForYou';

  @override
  IconData get icon => Icons.self_improvement_outlined;

  @override
  int get order => 2;

  @override
  String getTitle(BuildContext context) => 'Just for you';

  @override
  String getSubtitle(BuildContext context) =>
      'A private journal, quizzes and Healing, single or not.';

  @override
  List<ManualSection> getSections(BuildContext context) => [
    const ManualSection(
      id: 'path_just_what',
      title: 'Attune for yourself',
      icon: Icons.self_improvement_outlined,
      contents: [
        ManualContent(
          id: 'path_just_what_text',
          title: '',
          content:
              'A private space for your own life, whether you\'re single, partnered or in between. Nobody else sees it.',
        ),
      ],
    ),
    ManualSection(
      id: 'path_just_get',
      title: 'What you get',
      icon: Icons.auto_stories_outlined,
      contents: [
        ManualContent(
          id: 'path_just_get_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            '**Your journal:** write any time. You may get a short reflection, drawn only from what you wrote. No streaks, no badges.',
            enabled.contains(ChatFeatureFlags.quizClinicalSignoff)
                ? '**Quizzes:** short ones on attachment, what feels loving to you, how you communicate and how you handle conflict.'
                : '**Quizzes:** short ones on attachment and on what feels loving to you.',
            '**Healing:** a gentle, step-by-step path after a relationship ends, at your own pace.',
            '**Opinions:** anonymous, honest thoughts from people going through the same things.',
          ],
        ),
        const ManualContent(
          id: 'path_just_support',
          title: '',
          content: 'Support resources are always free, whichever way you use Attune.',
          type: ManualContentType.tip,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => const [
    FAQModel(
      id: 'path_just_faq_partner',
      question: 'I have a partner. Can I still choose this?',
      answer: 'Yes. This space is only yours, whatever your relationship.',
    ),
    FAQModel(
      id: 'path_just_faq_see',
      question: 'Can anyone see my journal?',
      answer: 'No. Your journal is only ever yours.',
    ),
    FAQModel(
      id: 'path_just_faq_later',
      question: 'Can I invite a partner later?',
      answer:
          'Yes. Tap Invite a partner on your Me page. Your journal stays yours.',
    ),
    FAQModel(
      id: 'path_just_faq_healing',
      question: 'Is Healing therapy?',
      answer:
          'No. Healing is guided reflection, not therapy, treatment or a diagnosis.',
    ),
  ];
}
