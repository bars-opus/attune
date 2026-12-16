// The two journals' first-time intros (owner 2026-12-16), as Healing's: what
// the journal is, its guide, its FAQs, then the journal itself (and its own
// first questions). Shown once on this phone.
import 'package:attune/app/documentations/user_manual/data/couples_journal_docs.dart';
import 'package:attune/app/documentations/user_manual/data/reflection_journal_docs.dart';
import 'package:attune/core/intro/data/seen_feature_intro_store.dart';
import 'package:attune/core/intro/presentation/widgets/feature_intro_flow_gate.dart';
import 'package:flutter/widgets.dart';

/// The personal (Reflection) journal.
Widget personalJournalIntroGate({
  required Widget Function() buildFeature,
  SeenFeatureIntroStore? storeOverride,
}) => FeatureIntroFlowGate(
  module: ReflectionJournalDocs(),
  briefParagraph:
      'Your journal is private: your partner never sees what you write. '
      'Write when you want, as much or as little as you like. There are no '
      'streaks to keep.',
  launchLabel: 'Open my journal',
  buildFeature: buildFeature,
  storeOverride: storeOverride,
);

/// The couples journal (Planning, Calendar, Map).
Widget couplesJournalIntroGate({
  required Widget Function() buildFeature,
  SeenFeatureIntroStore? storeOverride,
}) => FeatureIntroFlowGate(
  module: CouplesJournalDocs(),
  briefParagraph:
      'One journal you both see, for your plans, dates and money. Either of '
      'you can add or change anything, and you both see every change. For '
      'thoughts just for you, use your personal journal.',
  launchLabel: 'Open our journal',
  buildFeature: buildFeature,
  storeOverride: storeOverride,
);
