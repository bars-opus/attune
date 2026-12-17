// The two journals' first-time intros (owner 2026-12-16), as Healing's: what
// the journal is, its guide, its FAQs, then the journal itself (and its own
// first questions). Shown once on this phone.
import 'package:attune/app/documentations/user_manual/data/couples_journal_docs.dart';
import 'package:attune/app/documentations/user_manual/data/reflection_journal_docs.dart';
import 'package:attune/core/intro/data/seen_feature_intro_store.dart';
import 'package:attune/core/intro/presentation/widgets/feature_intro_flow_gate.dart';
import 'package:flutter/widgets.dart';
import 'package:attune/core/localization/l10n_of.dart';

/// The personal (Reflection) journal.
Widget personalJournalIntroGate({
  required Widget Function() buildFeature,
  SeenFeatureIntroStore? storeOverride,
}) => Builder(
  builder:
      (context) => FeatureIntroFlowGate(
        module: ReflectionJournalDocs(),
        briefParagraph: l10nOf(context).app_personalJournalBrief,
        launchLabel: l10nOf(context).app_personalJournalOpen,
        buildFeature: buildFeature,
        storeOverride: storeOverride,
      ),
);

/// The couples journal (Planning, Calendar, Map).
Widget couplesJournalIntroGate({
  required Widget Function() buildFeature,
  SeenFeatureIntroStore? storeOverride,
}) => Builder(
  builder:
      (context) => FeatureIntroFlowGate(
        module: CouplesJournalDocs(),
        briefParagraph: l10nOf(context).app_couplesJournalBrief,
        launchLabel: l10nOf(context).app_couplesJournalOpen,
        buildFeature: buildFeature,
        storeOverride: storeOverride,
      ),
);
