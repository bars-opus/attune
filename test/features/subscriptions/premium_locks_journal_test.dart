// Subscriptions phase 3, Task 4: a new journal reflection or pattern needs
// Solo. The server answers {status: "premium"}; the entry shows the Solo
// card, a reflection already written stays, and the outbox treats the
// answer as done (never retried).
import 'package:attune/features/planning/presentation/widgets/note_text_block.dart';
import 'package:attune/features/reflection_journal/data/models/journal_analysis.dart';
import 'package:attune/features/reflection_journal/data/outbox/journal_outbox_backend.dart';
import 'package:attune/features/reflection_journal/data/outbox/journal_outbox_store.dart';
import 'package:attune/features/reflection_journal/presentation/providers/journal_sync.dart';
import 'package:attune/features/reflection_journal/presentation/providers/journal_support_providers.dart';
import 'package:attune/features/reflection_journal/presentation/providers/reflection_journal_providers.dart';
import 'package:attune/features/subscriptions/presentation/subscription_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../reflection_journal/support/fake_journal.dart';
import '../reflection_journal/support/journal_test_app.dart';
import 'support/subscription_harness.dart';

const _soloCard = 'Reflections are part of Solo.';

class _PremiumJournal extends FakeJournalRepository {
  _PremiumJournal() : super(now: DateTime.now());

  /// What the server answers: premium until the person holds Solo.
  String answer = 'premium';

  @override
  Future<JournalAnalysis> analyseEntry(String entryId) async {
    analysed.add(entryId);
    return JournalAnalysis.fromJson({'status': answer});
  }

  @override
  Future<({String status, String? summary, int entryCount})>
  getPatterns() async => (status: 'premium', summary: null, entryCount: 0);
}

Future<void> _type(WidgetTester t, String text) async {
  t
      .state<NoteTextBlockState>(find.byType(NoteTextBlock).first)
      .controller
      .replaceText(0, 0, text, TextSelection.collapsed(offset: text.length));
  await t.pump();
}

Future<void> _back(WidgetTester t) async {
  t.state<NavigatorState>(find.byType(Navigator).first).pop();
  await t.pumpAndSettle();
}

void main() {
  test('premium is read as such, and is not a reflection', () {
    final a = JournalAnalysis.fromJson(const {'status': 'premium'});
    expect(a.isPremium, isTrue);
    expect(a.isComplete, isFalse);
  });

  testWidgets('journal_premium_status_card', (t) async {
    final repo = _PremiumJournal();
    repo.addEntry(title: 'Tonight', text: '');
    await pumpJournal(t, repo: repo);
    await t.tap(find.text('Tonight'));
    await t.pumpAndSettle();
    expect(find.text(_soloCard), findsNothing);
    await _type(t, 'A long day, then a good talk');
    await _back(t);
    await t.tap(find.text('Tonight'));
    await t.pumpAndSettle();
    expect(find.text(_soloCard), findsOneWidget);
    expect(find.text('See plans'), findsOneWidget);
  });

  testWidgets('existing_reflection_still_shown', (t) async {
    final repo =
        _PremiumJournal()
          ..analysisFor = JournalAnalysis.fromJson(const {
            'status': 'completed',
            'tone': 'warm',
            'observation': 'An older reflection.',
            'confidence': 'low',
          });
    repo.addEntry(title: 'Sunday', text: '');
    await pumpJournal(t, repo: repo);
    await t.tap(find.text('Sunday'));
    await t.pumpAndSettle();
    await _type(t, 'Added a line');
    await _back(t);
    await t.tap(find.text('Sunday'));
    await t.pumpAndSettle();
    expect(find.text('An older reflection.'), findsOneWidget);
    expect(find.text(_soloCard), findsOneWidget);
  });

  testWidgets('patterns premium: the Solo card, not an error', (t) async {
    final repo = _PremiumJournal();
    repo.addEntry(title: 'One', text: 'x');
    await pumpJournal(t, repo: repo);
    await t.tap(find.text('Patterns'));
    await t.pumpAndSettle();
    expect(find.text('Patterns are part of Solo.'), findsOneWidget);
    expect(find.text('Something went wrong'), findsNothing);
  });

  test('the outbox treats premium as done: asked once, not retried', () async {
    final repo = _PremiumJournal();
    final answers = <String>[];
    final e = repo.addEntry(text: 'start');
    final s = JournalSync(
      store: JournalOutboxStore.forTesting(MemoryJournalOutboxBackend()),
      repo: repo,
      userId: fakeJournalUser,
      onAnalysis: (id, a) => answers.add(a.status),
    );
    addTearDown(s.dispose);
    await s.start();
    await s.saveTextNow(e.id, repo.blocks[e.id]!.first.id, 1, [
      {'insert': 'written\n'},
    ]);
    s.closed(e.id);
    await s.drain(quick: true);
    await s.drain(quick: true);
    await s.drain(quick: true);
    expect(answers, ['premium']);
    expect(repo.analysed, [e.id]);
  });

  test('solo_bought_brings_reflections_back: the Solo card goes, the entry '
      'is asked again and Patterns read again', () async {
    final h = SubsHarness(); // no plan
    final repo = _PremiumJournal();
    final c = ProviderContainer(
      overrides: [
        ...h.overrides(),
        reflectionJournalRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(c.dispose);
    c.listen(journalPremiumAnswersProvider, (_, __) {});
    await c.read(subscriptionStateProvider.future);
    c.read(journalPremiumAnswersProvider.notifier).mark('e1');
    final epoch = c.read(journalPatternsEpochProvider);

    // Bought in the paywall: the plan state is read again.
    h.state = stateJson(tier: 'solo');
    repo.answer = 'pending';
    c.invalidate(subscriptionStateProvider);
    await c.read(subscriptionStateProvider.future);
    await Future<void>.delayed(Duration.zero);

    expect(c.read(journalPremiumAnswersProvider), isEmpty);
    expect(repo.analysed, ['e1']);
    expect(c.read(journalPatternsEpochProvider), greaterThan(epoch));
  });
}
