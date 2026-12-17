// lib/app/documentations/user_manual/data/couple_map_docs.dart
//
// The couple map (Planning → Map; lib/features/couple_map; spec
// docs/superpowers/specs/2026-10-16-couple-map-design.md). Listed only while
// couple_map_enabled is on (DocumentationRegistry).

import 'package:flutter/material.dart';
import 'package:attune/app/documentations/user_manual/models/documentation_model.dart'
    show DocumentationModule;
import 'package:attune/app/documentations/user_manual/models/faq_model.dart';
import 'package:attune/app/documentations/user_manual/models/manual_content.dart';
import 'package:attune/app/documentations/user_manual/models/manual_section.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class CoupleMapDocs implements DocumentationModule {
  @override
  String getTitle(BuildContext context) => AppLocalizations.of(context)!.manual_coupleMapTitle;

  @override
  String get id => 'coupleMap';

  @override
  String getSubtitle(BuildContext context) =>
      AppLocalizations.of(context)!.manual_coupleMapSubtitle;

  @override
  IconData get icon => Icons.map_outlined;

  @override
  int get order => 4;

  @override
  List<ManualSection> getSections(BuildContext context) => [
    ManualSection(
      id: 'map_area',
      title: AppLocalizations.of(context)!.manual_mapAreaTitle,
      subtitle: AppLocalizations.of(context)!.manual_mapAreaSubtitle,
      icon: Icons.location_searching,
      category: 'Map',
      order: 1,
      contents: [
        ManualContent(
          id: 'map_area_how',
          title: AppLocalizations.of(context)!.manual_mapAreaHowTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_mapAreaHowContent,
        ),
        ManualContent(
          id: 'map_area_rough',
          title: AppLocalizations.of(context)!.manual_mapAreaRoughTitle,
          numberPrefix: '2',
          content: '',
          type: ManualContentType.bulletList,
          bulletPoints: [
            AppLocalizations.of(context)!.manual_mapAreaRoughBullet1,
            AppLocalizations.of(context)!.manual_mapAreaRoughBullet2,
            AppLocalizations.of(context)!.manual_mapAreaRoughBullet3,
          ],
        ),
        ManualContent(
          id: 'map_area_distance',
          title: AppLocalizations.of(context)!.manual_mapAreaDistanceTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_mapAreaDistanceContent,
        ),
      ],
    ),
    ManualSection(
      id: 'map_pause',
      title: AppLocalizations.of(context)!.manual_mapPauseTitle,
      subtitle: AppLocalizations.of(context)!.manual_mapPauseSubtitle,
      icon: Icons.pause_circle_outline,
      category: 'Map',
      order: 2,
      contents: [
        ManualContent(
          id: 'map_pause_how',
          title: AppLocalizations.of(context)!.manual_mapPauseHowTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_mapPauseHowContent,
        ),
        ManualContent(
          id: 'map_pause_silent',
          title: '',
          content:
              AppLocalizations.of(context)!.manual_mapPauseSilentContent,
          type: ManualContentType.important,
        ),
      ],
    ),
    ManualSection(
      id: 'map_pins',
      title: AppLocalizations.of(context)!.manual_mapPinsTitle,
      subtitle: AppLocalizations.of(context)!.manual_mapPinsSubtitle,
      icon: Icons.push_pin_outlined,
      category: 'Map',
      order: 3,
      contents: [
        ManualContent(
          id: 'map_pins_how',
          title: AppLocalizations.of(context)!.manual_mapPinsHowTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_mapPinsHowContent,
        ),
        ManualContent(
          id: 'map_pins_remove',
          title: AppLocalizations.of(context)!.manual_mapPinsRemoveTitle,
          numberPrefix: '2',
          content:
              AppLocalizations.of(context)!.manual_mapPinsRemoveContent,
        ),
        ManualContent(
          id: 'map_pins_home',
          title: AppLocalizations.of(context)!.manual_mapPinsHomeTitle,
          numberPrefix: '3',
          content:
              AppLocalizations.of(context)!.manual_mapPinsHomeContent,
        ),
      ],
    ),
    ManualSection(
      id: 'map_widget',
      title: AppLocalizations.of(context)!.manual_mapWidgetTitle,
      subtitle: AppLocalizations.of(context)!.manual_mapWidgetSubtitle,
      icon: Icons.widgets_outlined,
      category: 'Map',
      order: 4,
      contents: [
        ManualContent(
          id: 'map_widget_how',
          title: AppLocalizations.of(context)!.manual_mapWidgetHowTitle,
          numberPrefix: '1',
          content:
              AppLocalizations.of(context)!.manual_mapWidgetHowContent,
        ),
      ],
    ),
  ];

  @override
  List<FAQModel> getFAQs(BuildContext context) => [
    FAQModel(
      id: 'faq_map_history',
      question: AppLocalizations.of(context)!.manual_faqMapHistoryQuestion,
      answer:
          AppLocalizations.of(context)!.manual_faqMapHistoryAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryMap,
      order: 1,
    ),
    FAQModel(
      id: 'faq_map_end',
      question: AppLocalizations.of(context)!.manual_faqMapEndQuestion,
      answer: AppLocalizations.of(context)!.manual_faqMapEndAnswer,
      category: AppLocalizations.of(context)!.manual_faqCategoryMap,
      order: 2,
    ),
  ];
}
