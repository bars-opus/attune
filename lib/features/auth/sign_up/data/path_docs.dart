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
import 'package:attune/i10n/generated/app_localizations.dart';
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
  String getTitle(BuildContext context) =>
      AppLocalizations.of(context)!.auth_pathPartnerTitle;

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.auth_pathPartnerSubtitle;

  @override
  List<ManualSection> getSections(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return [
    ManualSection(
      id: 'path_partner_what',
      title: l.auth_pathPartnerWhatTitle,
      icon: Icons.favorite_outline,
      contents: [
        ManualContent(
          id: 'path_partner_what_text',
          title: '',
          content:
              l.auth_pathPartnerWhatText,
        ),
      ],
    ),
    ManualSection(
      id: 'path_partner_talk',
      title: l.auth_pathPartnerTalkTitle,
      icon: Icons.chat_bubble_outline,
      contents: [
        ManualContent(
          id: 'path_partner_talk_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            l.auth_pathPartnerChat,
            l.auth_pathPartnerGames,
            if (_on([
              ChatFeatureFlags.ephemeralVideo,
              ChatFeatureFlags.videoSharing,
            ]))
              l.auth_pathPartnerStreaks,
            if (_on([ChatFeatureFlags.appreciationNotes]))
              l.auth_pathPartnerNoticed,
            if (_on([ChatFeatureFlags.shareAWin]))
              l.auth_pathPartnerWinBullet,
          ],
        ),
      ],
    ),
    ManualSection(
      id: 'path_partner_plan',
      title: l.auth_pathPartnerPlanTitle,
      icon: Icons.event_note_outlined,
      contents: [
        ManualContent(
          id: 'path_partner_plan_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            l.auth_pathPartnerJournal,
            l.auth_pathPartnerCalendar,
            if (_on([ChatFeatureFlags.coupleMap]))
              l.auth_pathPartnerMap,
            l.auth_pathPartnerWidgets,
          ],
        ),
      ],
    ),
    ManualSection(
      id: 'path_partner_understand',
      title: l.auth_pathPartnerUnderstandTitle,
      icon: Icons.insights_outlined,
      contents: [
        ManualContent(
          id: 'path_partner_understand_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            l.auth_pathPartnerPulse,
            l.auth_pathPartnerMonthly,
            l.auth_pathPartnerHelpSay,
          ],
        ),
        ManualContent(
          id: 'path_partner_ai',
          title: '',
          content:
              l.auth_pathPartnerAiTip,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'path_partner_start',
      title: l.auth_pathPartnerStartTitle,
      icon: Icons.link_outlined,
      contents: [
        ManualContent(
          id: 'path_partner_start_text',
          title: '',
          content:
              l.auth_pathPartnerStartText,
        ),
        ManualContent(
          id: 'path_partner_invited',
          title: '',
          content:
              l.auth_pathPartnerInvitedTip,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ];
  }

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return [
    FAQModel(
      id: 'path_partner_faq_ready',
      question: l.auth_pathPartnerFaqReadyQ,
      answer:
          l.auth_pathPartnerFaqReadyA,
    ),
    FAQModel(
      id: 'path_partner_faq_journal',
      question: l.auth_pathPartnerFaqJournalQ,
      answer: l.auth_pathPartnerFaqJournalA,
    ),
    FAQModel(
      id: 'path_partner_faq_ai',
      question: l.auth_pathPartnerFaqAiQ,
      answer:
          l.auth_pathPartnerFaqAiA,
    ),
    if (_on([ChatFeatureFlags.coupleMap]))
      FAQModel(
        id: 'path_partner_faq_map',
        question: l.auth_pathPartnerFaqMapQ,
        answer:
            l.auth_pathPartnerFaqMapA,
      ),
    FAQModel(
      id: 'path_partner_faq_change',
      question: l.auth_pathPartnerFaqChangeQ,
      answer:
          l.auth_pathPartnerFaqChangeA,
    ),
    ];
  }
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
  String getTitle(BuildContext context) =>
      AppLocalizations.of(context)!.auth_pathMeetingTitle;

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.auth_pathMeetingSubtitle;

  @override
  List<ManualSection> getSections(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return [
    ManualSection(
      id: 'path_meeting_what',
      title: l.auth_pathMeetingWhatTitle,
      icon: Icons.waving_hand_outlined,
      contents: [
        ManualContent(
          id: 'path_meeting_what_text',
          title: '',
          content:
              l.auth_pathMeetingWhatText,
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
    ManualSection(
      id: 'path_meeting_how',
      title: l.auth_pathMeetingHowTitle,
      icon: Icons.route_outlined,
      contents: [
        ManualContent(
          id: 'path_meeting_how_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            l.auth_pathMeetingSetup,
            l.auth_pathMeetingAge,
            l.auth_pathMeetingIntros,
            l.auth_pathMeetingInterested,
            l.auth_pathMeetingChat,
          ],
        ),
      ],
    ),
    ManualSection(
      id: 'path_meeting_safe',
      title: l.auth_pathMeetingSafeTitle,
      icon: Icons.shield_outlined,
      contents: [
        ManualContent(
          id: 'path_meeting_safe_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            l.auth_pathMeetingSafeReport,
            l.auth_pathMeetingSafePause,
            l.auth_pathMeetingSafeLock,
          ],
        ),
      ],
    ),
    ];
  }

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return [
    FAQModel(
      id: 'path_meeting_faq_swipe',
      question: l.auth_pathMeetingFaqSwipeQ,
      answer:
          l.auth_pathMeetingFaqSwipeA,
    ),
    FAQModel(
      id: 'path_meeting_faq_see',
      question: l.auth_pathMeetingFaqSeeQ,
      answer:
          l.auth_pathMeetingFaqSeeA,
    ),
    FAQModel(
      id: 'path_meeting_faq_swap',
      question: l.auth_pathMeetingFaqSwapQ,
      answer:
          l.auth_pathMeetingFaqSwapA,
    ),
    FAQModel(
      id: 'path_meeting_faq_journal',
      question: l.auth_pathMeetingFaqJournalQ,
      answer:
          l.auth_pathMeetingFaqJournalA,
    ),
    FAQModel(
      id: 'path_meeting_faq_both',
      question: l.auth_pathMeetingFaqBothQ,
      answer:
          l.auth_pathMeetingFaqBothA,
    ),
    ];
  }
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
  String getTitle(BuildContext context) =>
      AppLocalizations.of(context)!.auth_pathJustTitle;

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.auth_pathJustSubtitle;

  @override
  List<ManualSection> getSections(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return [
    ManualSection(
      id: 'path_just_what',
      title: l.auth_pathJustWhatTitle,
      icon: Icons.self_improvement_outlined,
      contents: [
        ManualContent(
          id: 'path_just_what_text',
          title: '',
          content:
              l.auth_pathJustWhatText,
        ),
      ],
    ),
    ManualSection(
      id: 'path_just_get',
      title: l.auth_pathJustGetTitle,
      icon: Icons.auto_stories_outlined,
      contents: [
        ManualContent(
          id: 'path_just_get_list',
          title: '',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            l.auth_pathJustJournal,
            enabled.contains(ChatFeatureFlags.quizClinicalSignoff)
                ? l.auth_pathJustQuizzesAll
                : l.auth_pathJustQuizzesTwo,
            l.auth_pathJustHealing,
            l.auth_pathJustOpinions,
          ],
        ),
        ManualContent(
          id: 'path_just_support',
          title: '',
          content: l.auth_pathJustSupportTip,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ];
  }

  @override
  List<FAQModel> getFAQs(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return [
    FAQModel(
      id: 'path_just_faq_partner',
      question: l.auth_pathJustFaqPartnerQ,
      answer: l.auth_pathJustFaqPartnerA,
    ),
    FAQModel(
      id: 'path_just_faq_see',
      question: l.auth_pathJustFaqSeeQ,
      answer: l.auth_pathJustFaqSeeA,
    ),
    FAQModel(
      id: 'path_just_faq_later',
      question: l.auth_pathJustFaqLaterQ,
      answer:
          l.auth_pathJustFaqLaterA,
    ),
    FAQModel(
      id: 'path_just_faq_healing',
      question: l.auth_pathJustFaqHealingQ,
      answer:
          l.auth_pathJustFaqHealingA,
    ),
    ];
  }
}
