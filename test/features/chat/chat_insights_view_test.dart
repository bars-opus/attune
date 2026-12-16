import 'package:attune/features/chat/presentation/providers/chat_experience_providers.dart';
import 'package:attune/features/chat/presentation/screens/chat_insights_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class _Repo implements ChatContextRepository {
  final viewed = <List<String>>[];

  @override
  Future<void> markInsightsViewed(List<String> insightIds) async =>
      viewed.add(insightIds);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _unread = ChatInsightItem(
  id: 'i1',
  type: 'relationship',
  body: 'You both reach out more in the evenings.',
  createdAt: DateTime(2026, 12, 1),
  viewedAt: null,
);

Widget _app(_Repo repo, {required bool active}) => ProviderScope(
  overrides: [
    chatContextRepositoryProvider.overrideWithValue(repo),
    chatInsightsProvider('rel-1').overrideWith((ref) async => [_unread]),
  ],
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: ChatInsightsView(relationshipId: 'rel-1', active: active),
    ),
  ),
);

void main() {
  testWidgets('built but not on screen: insights stay unread', (t) async {
    final repo = _Repo();
    await t.pumpWidget(_app(repo, active: false));
    await t.pumpAndSettle();
    expect(find.text(_unread.body), findsOneWidget);
    expect(repo.viewed, isEmpty);
  });

  testWidgets('shown: unread insights are marked read, once', (t) async {
    final repo = _Repo();
    await t.pumpWidget(_app(repo, active: false));
    await t.pumpAndSettle();
    await t.pumpWidget(_app(repo, active: true));
    await t.pumpAndSettle();
    await t.pumpWidget(_app(repo, active: true));
    await t.pumpAndSettle();
    expect(repo.viewed, [
      ['i1'],
    ]);
  });
}
