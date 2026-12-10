// Subscriptions phase 3, Task 4: insights already seen stay readable
// without Couples (made stays); new ones wait behind one Plus card and are
// never marked seen while locked or while the plan is still unknown.
import 'dart:async';

import 'package:attune/features/chat/presentation/providers/chat_experience_providers.dart';
import 'package:attune/features/chat/presentation/screens/chat_insights_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/subscription_harness.dart';

class _Repo implements ChatContextRepository {
  final viewed = <List<String>>[];

  @override
  Future<void> markInsightsViewed(List<String> insightIds) async =>
      viewed.add(insightIds);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _seen = ChatInsightItem(
  id: 'i-seen',
  type: 'relationship',
  body: 'You both reach out more in the evenings.',
  createdAt: DateTime(2026, 11, 1),
  viewedAt: DateTime(2026, 11, 2),
);
final _new = ChatInsightItem(
  id: 'i-new',
  type: 'relationship',
  body: 'Weekends feel calmer for you two.',
  createdAt: DateTime(2026, 12, 1),
  viewedAt: null,
);

Widget _app(
  SubsHarness h,
  _Repo repo,
  List<ChatInsightItem> items, {
  List<Override> extra = const [],
}) => h.app(
  const ChatInsightsView(relationshipId: 'rel-1', active: true),
  extra: [
    chatContextRepositoryProvider.overrideWithValue(repo),
    chatInsightsProvider('rel-1').overrideWith((ref) async => items),
    ...extra,
  ],
);

void main() {
  testWidgets('seen_insights_stay', (t) async {
    final repo = _Repo();
    await t.pumpWidget(_app(SubsHarness(), repo, [_seen]));
    await t.pumpAndSettle();
    expect(find.text(_seen.body), findsOneWidget);
    expect(find.text('New insights are part of Plus.'), findsNothing);
  });

  testWidgets('unseen_insights_card: held behind one card, never marked seen', (
    t,
  ) async {
    final repo = _Repo();
    await t.pumpWidget(_app(SubsHarness(), repo, [_new, _seen]));
    await t.pumpAndSettle();
    expect(find.text(_new.body), findsNothing);
    expect(find.text(_seen.body), findsOneWidget);
    expect(find.text('New insights are part of Plus.'), findsOneWidget);
    expect(find.text('See plans'), findsOneWidget);
    expect(repo.viewed, isEmpty);
  });

  testWidgets('only new ones, locked: the card, not the empty state', (
    t,
  ) async {
    final repo = _Repo();
    await t.pumpWidget(_app(SubsHarness(), repo, [_new]));
    await t.pumpAndSettle();
    expect(find.text('New insights are part of Plus.'), findsOneWidget);
    expect(
      find.text('No shared-pattern insights are ready yet.'),
      findsNothing,
    );
  });

  testWidgets('insights_trial_noted: the free month notes insights once', (t) async {
    final repo = _Repo();
    final h = SubsHarness(state: stateJson(tier: 'couples', source: 'trial'));
    await t.pumpWidget(_app(h, repo, [_new, _seen]));
    await t.pumpAndSettle();
    expect(h.trialUses, ['insights']);
  });

  testWidgets('with Couples: all shown and new ones marked seen', (t) async {
    final repo = _Repo();
    await t.pumpWidget(
      _app(SubsHarness(state: stateJson(tier: 'couples')), repo, [_new, _seen]),
    );
    await t.pumpAndSettle();
    expect(find.text(_new.body), findsOneWidget);
    expect(find.text('New insights are part of Plus.'), findsNothing);
    expect(repo.viewed, [
      ['i-new'],
    ]);
  });

  testWidgets('plan still loading: nothing is marked seen until it is known', (
    t,
  ) async {
    final repo = _Repo();
    final h = SubsHarness(state: stateJson(tier: 'couples'))
      ..readGate = Completer<void>();
    await t.pumpWidget(_app(h, repo, [_new]));
    await t.pumpAndSettle();
    expect(repo.viewed, isEmpty);
    h.readGate!.complete();
    await t.pumpAndSettle();
    expect(repo.viewed, [
      ['i-new'],
    ]);
  });

  testWidgets('flag off: everything as today', (t) async {
    final repo = _Repo();
    await t.pumpWidget(
      _app(SubsHarness(state: stateJson(enabled: false)), repo, [_new]),
    );
    await t.pumpAndSettle();
    expect(find.text(_new.body), findsOneWidget);
    expect(repo.viewed, [
      ['i-new'],
    ]);
  });
}
