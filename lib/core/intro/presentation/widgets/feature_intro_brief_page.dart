// lib/core/intro/presentation/widgets/feature_intro_brief_page.dart

import 'package:attune/app/documentations/user_manual/models/documentation_model.dart';
import 'package:attune/core/intro/presentation/widgets/intro_brief_layout.dart';
import 'package:flutter/material.dart';

/// Page 1 of FeatureIntroFlowScreen: icon, title, subtitle from the
/// module plus one feature-specific brief paragraph (the shared
/// [IntroBriefLayout]).
class FeatureIntroBriefPage extends StatelessWidget {
  const FeatureIntroBriefPage({
    super.key,
    required this.module,
    required this.briefParagraph,
  });

  final DocumentationModule module;
  final String briefParagraph;

  @override
  Widget build(BuildContext context) => IntroBriefLayout(
    icon: module.icon,
    title: 'Welcome\nTo ${module.getTitle(context)}',
    subtitle: module.getSubtitle(context),
    paragraph: briefParagraph,
  );
}
