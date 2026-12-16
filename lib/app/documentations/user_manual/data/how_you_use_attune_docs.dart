// lib/app/documentations/user_manual/data/how_you_use_attune_docs.dart
//
// "How you use Attune" (Spec 1 §3.7, §3.10, §3.12). Listed only while
// flow_signin_v2 and flow_paths_v2 are on (DocumentationRegistry).

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class HowYouUseAttuneDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_howYouUseAttuneTitle;

  @override
  String get id => 'howYouUseAttune';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_howYouUseAttuneSubtitle;

  @override
  IconData get icon => Icons.alt_route_outlined;

  @override
  int get order => 2;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'how_paths',
      title: AppLocalizations.of(context)!.manual_howPathsTitle,
      subtitle: AppLocalizations.of(context)!.manual_howPathsSubtitle,
      icon: Icons.alt_route_outlined,
      category: 'How you use Attune',
      order: 1,
      contents: [
        ManualContent(
          id: 'how_paths_list',
          title: AppLocalizations.of(context)!.manual_howPathsListTitle,
          numberPrefix: '1',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_howPathsListBullet1,
            AppLocalizations.of(context)!.manual_howPathsListBullet2,
            AppLocalizations.of(context)!.manual_howPathsListBullet3,
          ],
        ),
        ManualContent(
          id: 'how_paths_yours',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_howPathsYoursContent,
          type: ManualContentType.tip,
        ),
      ],
    ),
    ManualSection(
      id: 'how_change',
      title: AppLocalizations.of(context)!.manual_howChangeTitle,
      subtitle: AppLocalizations.of(context)!.manual_howChangeSubtitle,
      icon: Icons.swap_horiz_outlined,
      category: 'How you use Attune',
      order: 2,
      contents: [
        ManualContent(
          id: 'how_change_where',
          title: AppLocalizations.of(context)!.manual_howChangeWhereTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_howChangeWhereContent,
        ),
        ManualContent(
          id: 'how_change_shared',
          title: AppLocalizations.of(context)!.manual_howChangeSharedTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_howChangeSharedContent,
        ),
        ManualContent(
          id: 'how_change_invite',
          title: AppLocalizations.of(context)!.manual_howChangeInviteTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_howChangeInviteContent,
        ),
        ManualContent(
          id: 'how_change_dating',
          title: AppLocalizations.of(context)!.manual_howChangeDatingTitle,
          numberPrefix: '4',
          content:
              AppLocalizations.of(context)!.manual_howChangeDatingContent,
        ),
      ],
    ),
    ManualSection(
      id: 'how_reminder',
      title: AppLocalizations.of(context)!.manual_howReminderTitle,
      subtitle: AppLocalizations.of(context)!.manual_howReminderSubtitle,
      icon: Icons.alarm_outlined,
      category: 'How you use Attune',
      order: 3,
      contents: [
        ManualContent(
          id: 'how_reminder_set',
          title: AppLocalizations.of(context)!.manual_howReminderSetTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_howReminderSetContent,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    FAQModel(
      id: 'faq_how_told',
      question: AppLocalizations.of(context)!.manual_faqHowToldQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqHowToldAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryHowYouUseAttune,
      order: 1,
    ),
  ];
}
