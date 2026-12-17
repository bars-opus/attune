// Healing's journey screen (owner 2026-12-17): the quizzes' header row
// (stage icon, title, description, a 1/5 count) above the stage circles,
// then notes about the current stage as semantic containers; the button
// reads "Continue", no arrow.
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/features/healing/data/models/healing_journey.dart';
import 'package:attune/features/healing/presentation/providers/healing_providers.dart';
import 'package:attune/features/healing/presentation/screens/healing_journey_screen.dart';
import 'package:attune/features/healing/presentation/widgets/healing_stage_notes.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_count.dart';
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/flow_harness.dart';
import 'w9e/support/healing_fakes.dart';

final _en = lookupAppLocalizations(const Locale('en'));

Future<void> _pump(WidgetTester t, int stage) async {
  final repo =
      FakeHealingRepository()..latest['ama'] = testJourney(stage: stage);
  await pumpFlowScreen(
    t,
    () => const HealingJourneyScreen(),
    // As healing_never_gates_dating_test: the test font's wide glyphs
    // need the room for the five stage labels.
    size: const Size(900, 1600),
    overrides: [
      healingRepositoryProvider.overrideWithValue(repo),
      healingAccountProvider.overrideWith((ref) => 'ama'),
    ],
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('the stage button reads Continue, with no arrow', (t) async {
    await _pump(t, 1);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.textContaining('→'), findsNothing);
  });

  testWidgets('the header row names the stage, with its count', (t) async {
    await _pump(t, 1);
    final row = t.widget<InfoRowWidget>(find.byType(InfoRowWidget));
    expect(row.title, 'Reflection');
    expect(
      row.subtitle,
      'Take a moment to reflect on what you learned from this relationship.',
    );
    expect(row.icon, Icons.psychology);
    final count = t.widget<QuizCount>(find.byType(QuizCount));
    expect((count.current, count.total), (1, 5));
    expect(find.bySemanticsLabel('Stage 1 of 5'), findsOneWidget);
    // Said once, in the header.
    expect(find.text('Stage 1 of 5'), findsNothing);
    // The header sits above the stage circles.
    expect(
      t.getRect(find.byType(InfoRowWidget)).bottom,
      lessThan(t.getTopLeft(find.text('Reflect')).dy),
    );
  });

  testWidgets('stage 1 notes: how it works, privacy, not therapy', (t) async {
    await _pump(t, 1);
    expect(find.byType(SemanticContainerWidget), findsNWidgets(3));
    expect(find.textContaining('leave any of them blank'), findsOneWidget);
    expect(find.textContaining('about 5 minutes'), findsOneWidget);
    expect(find.textContaining('No one is told'), findsOneWidget);
    expect(find.textContaining('not therapy'), findsOneWidget);
  });

  testWidgets('the notes follow the stage', (t) async {
    await _pump(t, 3);
    final row = t.widget<InfoRowWidget>(find.byType(InfoRowWidget));
    expect(row.title, 'Pattern awareness');
    expect(t.widget<QuizCount>(find.byType(QuizCount)).current, 3);
    expect(find.textContaining('self-report'), findsOneWidget);
    expect(find.textContaining('leave any of them blank'), findsNothing);
  });

  // Owner 2026-12-17: someone who never dated on Attune has no "former
  // partner" here, so no note says it.
  test('no stage note speaks of a former partner', () {
    for (final stage in [0, 1, 2, 3, 4, 5]) {
      for (final note in healingStageNotes(_en, stage)) {
        expect(note.text, isNot(contains('partner')), reason: 'stage $stage');
      }
    }
  });

  test('readiness says its 7 questions, its time and its 7-day retake', () {
    final first = healingStageNotes(_en, 5).first.text;
    expect(first, contains('7 questions'));
    expect(first, contains('about 2 minutes'));
    // The cooldown the app enforces, so the note cannot drift from it.
    expect(
      first,
      contains('every ${HealingJourney.readinessRetakeCooldown.inDays} days'),
    );
  });

  testWidgets('the stage icon is a Hero shared with the stage screen', (
    t,
  ) async {
    await _pump(t, 1);
    final row = t.widget<InfoRowWidget>(find.byType(InfoRowWidget));
    expect(row.iconHeroTag, healingStageIconHeroTag(1));
    expect(
      find.byWidgetPredicate(
        (w) => w is Hero && w.tag == healingStageIconHeroTag(1),
      ),
      findsOneWidget,
    );
  });
}
